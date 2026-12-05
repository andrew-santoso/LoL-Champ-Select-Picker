#!/usr/bin/env python3
"""A/B test of the recommendation prompt against known-answer matchups.

Version A: current app prompt (reads it from OpenAIRecommendationProvider.swift), one score.
Version B: three sub-scores (score_lane/score_team/score_comp); weights applied here, in code.

Reads the API key from lolChampPicker/Secrets.swift. Never prints it.
Run from the repo root:  python3 data/eval_prompts.py
"""
import json
import re
import sys
import textwrap
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "lolChampPicker"
MODEL = "gpt-6-luna"
VERSIONS = sys.argv[1] if len(sys.argv) > 1 else "AB"
EFFORTS = sys.argv[2].split(",") if len(sys.argv) > 2 else ["medium", "high"]

CHAMPS = json.loads((SRC / "champions.json").read_text())["champions"]
NAME = {c["id"]: c["name"] for c in CHAMPS}
POOL5 = ["Ziggs", "Lux", "Mel", "Chogath", "Brand"]


def api_key():
    m = re.search(r'openAIKey\s*=\s*"([^"]+)"', (SRC / "Secrets.swift").read_text())
    if not m or "PASTE_YOUR" in m.group(1):
        sys.exit("No real key in Secrets.swift")
    return m.group(1)


def prompt_a():
    text = (SRC / "OpenAIRecommendationProvider.swift").read_text()
    m = re.search(r'systemPrompt = """\n(.*?)\n\s*"""', text, re.S)
    return textwrap.dedent(m.group(1))


PROMPT_B = """You are an expert League of Legends solo queue draft analyst.

TASK
Given the enemy team and the player's champion pool for one role, evaluate every pool champion for this game. Assume the player is equally skilled with every champion in the pool.

INPUT
You receive the role, the pool (as champion_id and name), and the revealed enemy champions. If the player marked a lane opponent, that enemy is labelled "(lane opponent)".

HOW TO EVALUATE EACH CANDIDATE
Score every pool champion on three separate dimensions. Each is 1-10 on the scale below. Do not combine them into one number.
- score_lane: the matchup against the marked lane opponent, covering trading, early pressure, kill threat, and scaling. If no lane opponent is marked, set score_lane to 0.
- score_team: the matchups against the other revealed enemy champions, covering what they do to the candidate and what the candidate does to them.
- score_comp: overall fit with the enemy composition, covering damage profile, teamfight effectiveness, reaching targets, survivability, crowd control, and being kited.
For jungle, consider early invades, neutral objective contests, and counterganking instead of treating the enemy jungler as a lane opponent.

Before scoring a candidate, consider each revealed enemy champion explicitly, both what the candidate does well against it and where it is vulnerable.

SCORING
Use this absolute scale for each dimension:
9-10: exceptional draft fit
7-8: favorable
5-6: neutral or mixed
3-4: unfavorable
1-2: severely countered
Several champions may receive the same score. Never spread scores out just to separate the ranking.

RULES
- Assume Silver to Gold solo queue.
- Only use enemy champions that are listed. Do not assume unrevealed picks.
- Do not state patch numbers, win rates, or other statistics. If you are unsure about a matchup, say so in the reason and score it 5-6 instead of inventing details.
- champion_id must match the pool list exactly. Return every pool champion exactly once.
- Give 2-3 concise reasons per champion, most important first. Each reason must name the specific enemy champion it is about.
"""

SCHEMA_A = {
    "type": "object",
    "properties": {"picks": {"type": "array", "items": {
        "type": "object",
        "properties": {
            "champion_id": {"type": "string"},
            "score": {"type": "integer"},
            "reasons": {"type": "array", "items": {"type": "string"}},
        },
        "required": ["champion_id", "score", "reasons"],
        "additionalProperties": False}}},
    "required": ["picks"], "additionalProperties": False,
}
SCHEMA_B = {
    "type": "object",
    "properties": {"picks": {"type": "array", "items": {
        "type": "object",
        "properties": {
            "champion_id": {"type": "string"},
            "reasons": {"type": "array", "items": {"type": "string"}},
            "score_comp": {"type": "integer"},
            "score_lane": {"type": "integer"},
            "score_team": {"type": "integer"},
        },
        "required": ["champion_id", "reasons", "score_comp", "score_lane", "score_team"],
        "additionalProperties": False}}},
    "required": ["picks"], "additionalProperties": False,
}


def user_prompt(case):
    pool = ", ".join(f"{i} ({NAME[i]})" for i in case["pool"])
    enemies = ", ".join(
        f"{NAME[e]} (lane opponent)" if e == case.get("lane") else NAME[e] for e in case["enemies"])
    note = "" if case.get("lane") else "\nNo lane opponent is marked."
    return f"Role: Mid\nMy pool: {pool}\nEnemy team: {enemies}{note}"


def rank_of(order, cid):
    return order.index(cid) if cid in order else 99


# --- test cases -----------------------------------------------------------
def c(n, desc, enemies, lane, check, pool=POOL5):
    return {"n": n, "desc": desc, "enemies": enemies, "lane": lane, "check": check, "pool": pool}


CASES = [
    c(1, "Zed lane: Cho'Gath above Ziggs and Brand", ["Zed", "Leona", "LeeSin", "Jinx", "Janna"], "Zed",
      lambda o: rank_of(o, "Chogath") < rank_of(o, "Ziggs") and rank_of(o, "Chogath") < rank_of(o, "Brand")),
    c(2, "Fizz lane: Ziggs and Lux in bottom two", ["Fizz", "Malphite", "Vi", "Ashe", "Lulu"], "Fizz",
      lambda o: rank_of(o, "Ziggs") >= len(o) - 2 and rank_of(o, "Lux") >= len(o) - 2),
    c(3, "Sion lane: Ziggs above Cho'Gath", ["Sion", "Jax", "LeeSin", "Caitlyn", "Thresh"], "Sion",
      lambda o: rank_of(o, "Ziggs") < rank_of(o, "Chogath")),
    c(4, "Nasus lane: Ziggs or Lux first", ["Nasus", "Hecarim", "Ashe", "Leona", "Sejuani"], "Nasus",
      lambda o: o[0] in ("Ziggs", "Lux")),
    c(5, "Xerath lane: Cho'Gath in bottom two", ["Xerath", "Vi", "Caitlyn", "Nautilus", "Jhin"], "Xerath",
      lambda o: rank_of(o, "Chogath") >= len(o) - 2),
    c(6, "Yasuo lane: Ziggs below Cho'Gath", ["Yasuo", "LeeSin", "Sivir", "Leona", "Jinx"], "Yasuo",
      lambda o: rank_of(o, "Ziggs") > rank_of(o, "Chogath")),
    c(7, "No lane, assassin heavy: Cho'Gath first", ["Zed", "Talon", "Khazix", "Rengar", "Leona"], None,
      lambda o: o[0] == "Chogath"),
    c(8, "No lane, all tanks: Brand in top two", ["Ornn", "Malphite", "Sejuani", "Shen", "Sion"], None,
      lambda o: rank_of(o, "Brand") <= 1),
    c(9, "Pool of two: only those two, once each", ["Zed", "Leona", "Jinx", "Janna", "LeeSin"], "Zed",
      lambda o: sorted(o) == ["Brand", "Lux"], pool=["Lux", "Brand"]),
    c(10, "Two enemies: reasons name no unlisted champion", ["Zed", "Leona"], None,
      lambda o: True),  # judged separately via invented-name scan
]


def post(key, body):
    data = json.dumps(body, sort_keys=True).encode()
    for attempt in range(4):
        req = urllib.request.Request(
            "https://api.openai.com/v1/chat/completions", data=data,
            headers={"Authorization": f"Bearer {key}", "Content-Type": "application/json"})
        try:
            t = time.time()
            with urllib.request.urlopen(req, timeout=180) as r:
                return json.load(r), time.time() - t
        except urllib.error.HTTPError as e:
            msg = e.read().decode()[:400]
            if e.code in (429, 500, 502, 503) and attempt < 3:
                time.sleep(3 * (attempt + 1))
                continue
            return {"error": f"HTTP {e.code}: {msg}"}, 0
        except Exception as e:  # network/timeouts
            if attempt < 3:
                time.sleep(3)
                continue
            return {"error": repr(e)}, 0


def run_one(job):
    key, version, effort, case, system = job
    schema = SCHEMA_A if version == "A" else SCHEMA_B
    body = {
        "model": MODEL,
        "reasoning_effort": effort,
        "messages": [{"role": "system", "content": system}, {"role": "user", "content": user_prompt(case)}],
        "response_format": {"type": "json_schema",
                            "json_schema": {"name": "recommendations", "strict": True, "schema": schema}},
    }
    resp, secs = post(key, body)
    out = {"version": version, "effort": effort, "case": case["n"], "secs": round(secs, 1)}
    if "error" in resp:
        out["error"] = resp["error"]
        return out
    try:
        picks = json.loads(resp["choices"][0]["message"]["content"])["picks"]
    except Exception as e:
        out["error"] = f"parse: {e!r}"
        return out
    pool = case["pool"]
    out["returned_ids"] = [p["champion_id"] for p in picks]
    norm = {re.sub(r"[^a-z0-9]", "", i.lower()): i for i in pool}
    norm.update({re.sub(r"[^a-z0-9]", "", NAME[i].lower()): i for i in pool})
    for p in picks:
        p["champion_id"] = norm.get(re.sub(r"[^a-z0-9]", "", p["champion_id"].lower()), p["champion_id"])
    picks = [p for p in picks if p["champion_id"] in pool]
    seen, dedup = set(), []
    for p in picks:
        if p["champion_id"] not in seen:
            seen.add(p["champion_id"])
            dedup.append(p)
    if version == "B":
        for p in dedup:
            if case.get("lane"):
                p["final"] = 0.4 * p["score_lane"] + 0.4 * p["score_team"] + 0.2 * p["score_comp"]
            else:
                p["final"] = 0.6 * p["score_team"] + 0.4 * p["score_comp"]
        dedup.sort(key=lambda p: -p["final"])  # stable: ties keep returned order
    order = [p["champion_id"] for p in dedup]
    out["order"] = order
    out["scores"] = [(p["champion_id"], round(p["final"], 1) if version == "B" else p["score"]) for p in dedup]
    out["complete"] = sorted(order) == sorted(pool)
    out["passed"] = bool(case["check"](order)) and out["complete"]
    # invented-champion scan for case 10 (and report for all)
    allowed = {NAME[i] for i in pool} | {NAME[e] for e in case["enemies"]}
    text = " ".join(r for p in dedup for r in p["reasons"])
    invented = sorted({n for n in NAME.values() if n not in allowed
                       and re.search(rf"\b{re.escape(n)}\b", text)})
    out["invented"] = invented
    if case["n"] == 10:
        out["passed"] = out["complete"] and not invented
    return out


def main():
    key = api_key()
    systems = {"A": prompt_a(), "B": PROMPT_B}
    jobs = [(key, v, e, case, systems[v]) for _ in range(2) for v in VERSIONS for e in EFFORTS for case in CASES]
    with ThreadPoolExecutor(max_workers=8) as ex:
        results = list(ex.map(run_one, jobs))
    (ROOT / "data" / "eval_results.json").write_text(json.dumps(results, indent=2))

    print(f"model={MODEL}, 1 run per cell\n")
    for v in VERSIONS:
        for e in EFFORTS:
            rs = [r for r in results if r["version"] == v and r["effort"] == e]
            ok = sum(1 for r in rs if r.get("passed"))
            errs = sum(1 for r in rs if "error" in r)
            avg = sum(r["secs"] for r in rs if "error" not in r) / max(1, len(rs) - errs)
            marks = " ".join(f"{r['case']}:{'P' if r.get('passed') else ('E' if 'error' in r else 'F')}" for r in rs)
            print(f"Version {v} @ {e:<6}  {ok}/{len(rs)} passed, {errs} errors, avg {avg:.0f}s")
            per = {}
            for r in rs:
                per.setdefault(r["case"], []).append(r.get("passed", False))
            print("     per case (passes of 2): " + " ".join(f"{k}:{sum(v)}" for k, v in sorted(per.items())))
    print("\nDetail (order best->worst, with scores):")
    for case in CASES:
        print(f"\n#{case['n']} {case['desc']}")
        for v in VERSIONS:
            for e in EFFORTS:
                r = next(x for x in results if x["version"] == v and x["effort"] == e and x["case"] == case["n"])
                if "error" in r:
                    print(f"  {v}/{e}: ERROR {r['error'][:200]}")
                else:
                    extra = f"  invented={r['invented']}" if r["invented"] else ""
                    print(f"  {v}/{e}: {'PASS' if r['passed'] else 'FAIL'}  "
                          + ", ".join(f"{i}={s}" for i, s in r["scores"]) + extra)


if __name__ == "__main__":
    main()
