#!/usr/bin/env python3
"""Generates matchups.draft.json (mid-lane pool pilot) and low_confidence.md.

Scores are -5...+5 from the row champion's point of view (positive = good for the
row champion). Zero entries are omitted. Lane weight is applied in app code.

Lane scores are hand-judged per pair (Mel's lane row is derived from Lolalytics
Emerald+ patch 16.23 win rates). Team scores are ARCHETYPE-based: each candidate
has a rule set (assassins, engage, dive bruisers, tanks, ...) applied to groups
of enemy champions. They are not researched pair by pair.

Run:  python3 data/generate.py   (from the repo root)
"""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CHAMPS = json.loads((ROOT / "lolChampPicker" / "champions.json").read_text())
VERSION = CHAMPS["version"]


def key(s: str) -> str:
    return re.sub(r"[^a-z0-9]", "", s.lower())


BY_KEY = {}
for c in CHAMPS["champions"]:
    BY_KEY[key(c["id"])] = c["id"]
    BY_KEY[key(c["name"])] = c["id"]
BY_KEY["wukong"] = "MonkeyKing"
BY_KEY["nunuwillump"] = "Nunu"


def cid(name: str) -> str:
    k = key(name)
    if k not in BY_KEY:
        raise SystemExit(f"Unknown champion name in generator: {name!r}")
    return BY_KEY[k]


def names(csv: str):
    return [n.strip() for n in csv.split(",") if n.strip()]


def table(groups):
    """groups: list of (score, 'A, B, C'); later groups override earlier ones."""
    out = {}
    for score, csv in groups:
        for n in names(csv):
            out[cid(n)] = score
    return out


# --------------------------------------------------------------------------
# Archetype groups used by team rules
# --------------------------------------------------------------------------
ASSASSINS_PHYS = "Zed, Talon, Khazix, Rengar, Qiyana, Naafiri, Evelynn, Shaco, Nocturne, Kayn, Briar"
ASSASSINS_AP = "Akali, Katarina, Fizz, LeBlanc, Ekko, Diana"
HOOK_PICK = "Pyke, Blitzcrank, Thresh"
ENGAGE_HARD = "Leona, Nautilus, Alistar, Rakan, Amumu, Malphite, Sejuani, Zac, Jarvan IV, Vi, Hecarim, Rell, Wukong, Ornn, Maokai, Skarner, Gragas, Nunu, Poppy"
DIVE_BRUISERS = ("Camille, Irelia, Riven, Fiora, Jax, Renekton, Pantheon, Xin Zhao, Lee Sin, Olaf, Warwick, Viego, "
                 "Kled, Yasuo, Yone, Gwen, Ambessa, Bel'Veth, Nilah, Master Yi, Rek'Sai, Tryndamere, Zaahen, Aatrox")
IMMOBILE = ("Xerath, Vel'Koz, Karthus, Heimerdinger, Singed, Teemo, Zilean, Soraka, Sona, Yuumi, Malzahar, "
            "Kog'Maw, Ashe, Jinx, Sivir, Aphelios, Jhin, Cassiopeia, Ryze, Brand, Zyra, Seraphine")
BRUISER_SLOW = "Sion, Nasus, Garen, Darius, Mordekaiser, Illaoi, Urgot, Yorick, Dr. Mundo, Shen, Trundle, Chogath"
MOBILE_ADC = "Ezreal, Lucian, Kai'Sa, Vayne, Samira, Zeri, Kalista, Tristana"
TANKS = ("Malphite, Ornn, Sion, Maokai, Rammus, Shen, Zac, Sejuani, Cho'Gath, Poppy, Tahm Kench, Braum, "
         "Skarner, Galio, Volibear, Trundle, Singed, Dr. Mundo, Nasus, Garen, Darius, Mordekaiser, Illaoi, Yorick, Urgot")
ANTIHEAL = "Soraka, Aatrox, Vladimir, Warwick, Swain, Yuumi, Sylas, Illaoi, Sona, Dr. Mundo"
PROJECTILE_CARRIES = ("Ezreal, Lucian, Kai'Sa, Smolder, Caitlyn, Jhin, Varus, Tristana, Miss Fortune, Corki, "
                      "Jinx, Ashe, Aphelios, Draven, Kalista, Senna, Sivir")
SKILLSHOT_MAGES = "Lux, Ziggs, Jayce, Zyra, Karma, Syndra, Veigar, Morgana"

# --------------------------------------------------------------------------
# TEAM rules (enemy champion elsewhere on the enemy team -> score for my pick)
# --------------------------------------------------------------------------
TEAM = {
    "Ziggs": [
        (-2, ASSASSINS_PHYS), (-2, ASSASSINS_AP), (-2, HOOK_PICK),
        (-3, "Zed, Talon, Khazix, Rengar, Qiyana, Naafiri, Evelynn, Shaco, Pyke"),
        (-2, ENGAGE_HARD), (-3, "Leona, Nautilus, Blitzcrank"),
        (-1, "Ornn, Maokai, Skarner, Gragas, Nunu, Poppy"),
        (-1, DIVE_BRUISERS),
        (1, IMMOBILE), (2, "Kog'Maw"), (-1, "Caitlyn"), (1, BRUISER_SLOW),
        (-1, MOBILE_ADC), (0, "Tristana"),
    ],
    "Lux": [
        (-2, ASSASSINS_PHYS), (-2, ASSASSINS_AP), (-3, "Pyke, Blitzcrank"), (-2, "Thresh"),
        (-3, "Zed, Talon, Khazix, Rengar, Qiyana, Naafiri, Evelynn, Shaco"),
        (-1, ENGAGE_HARD), (-2, "Leona, Nautilus, Alistar, Rakan, Zac, Vi, Hecarim"),
        (-1, DIVE_BRUISERS),
        (1, IMMOBILE), (2, "Kog'Maw"), (1, BRUISER_SLOW), (1, "Caitlyn"),
        (-1, MOBILE_ADC),
    ],
    "Mel": [
        (1, PROJECTILE_CARRIES), (2, "Ezreal"), (1, SKILLSHOT_MAGES),
        (-2, ASSASSINS_PHYS), (-2, ASSASSINS_AP), (-3, "Khazix, Rengar, Talon, Naafiri, Qiyana, Evelynn, Zed, Shaco, Pyke"),
        (-2, "Leona, Nautilus, Alistar, Rakan, Zac, Jarvan IV, Vi, Hecarim"),
        (-1, "Thresh, Amumu, Malphite, Sejuani, Rell, Wukong"),
        (-1, DIVE_BRUISERS), (-2, "Nasus"),
    ],
    "Chogath": [
        (-2, "Xerath, Vel'Koz, Ziggs, Jayce, Caitlyn, Varus, Vayne, Fiora, Gwen"),
        (-1, "Corki, Ezreal, Jhin, Ashe, Kog'Maw, Kayle, Hwei, Lux, Karma, Zyra, Brand, Karthus, "
             "Heimerdinger, Teemo, Jax, Camille"),
        (1, "Zed, Talon, Khazix, Rengar, Qiyana, Naafiri, Master Yi, Tryndamere"),
    ],
    "Brand": [
        (-2, ASSASSINS_PHYS), (-2, ASSASSINS_AP), (-2, HOOK_PICK),
        (-3, "Zed, Talon, Khazix, Rengar, Qiyana, Naafiri, Evelynn, Shaco, Pyke"),
        (-1, ENGAGE_HARD), (-2, "Leona, Nautilus, Blitzcrank, Alistar, Rakan, Zac, Vi, Hecarim"),
        (-1, DIVE_BRUISERS),
        (1, IMMOBILE), (1, TANKS), (1, ANTIHEAL), (2, "Soraka"),
        (-1, MOBILE_ADC),
    ],
}

# --------------------------------------------------------------------------
# LANE scores (mid). score: "Opponents..."  Positive = good for the row champ.
# --------------------------------------------------------------------------
LANE = {
    "Ziggs": [
        (-4, "Fizz, Qiyana, Zed, Akali, Talon, Irelia"),
        (-3, "Katarina, Yone, Gwen, Riven, Yasuo, Sylas, Diana, LeBlanc, Vex, Aurora, Naafiri, Pantheon, Locke"),
        (-2, "Ahri, Ekko, Lissandra, Zoe, Syndra, Taliyah, Akshan, Jayce, Galio, Malzahar"),
        (-1, "Annie, Swain, Neeko, Vel'Koz, Azir, Mel, Morgana, Lucian, Kai'Sa"),
        (1, "Vladimir, Veigar, Corki, Ryze, Kog'Maw, Garen, Gangplank, Brand, Smolder"),
        (2, "Sion, Malphite, Kayle, Cho'Gath"),
        (3, "Nasus"),
    ],
    "Lux": [
        (-3, "Fizz, Qiyana, Zed, Akali, Talon, Irelia"),
        (-2, "Katarina, Yone, Gwen, Riven, Yasuo, Sylas, Diana, LeBlanc, Vex, Aurora, Naafiri, Pantheon, Locke"),
        (-1, "Ekko, Galio, Lissandra, Syndra, Taliyah, Akshan, Jayce, Neeko, Mel, Morgana, Lucian, Kai'Sa"),
        (1, "Vladimir, Viktor, Kassadin, Veigar, Corki, Ryze, Garen, Gangplank, Sion, Kayle, Malphite, Smolder, Brand"),
        (2, "Cho'Gath, Nasus, Kog'Maw"),
    ],
    # Mel: derived from Lolalytics Emerald+ 16.23 Mel-vs-X win rates (see low_confidence.md)
    "Mel": [
        (-4, "Aurelion Sol"),
        (-3, "Nasus, Kog'Maw, Gwen"),
        (-2, "Riven, Xerath, Pantheon, Sion"),
        (-1, "Twitch, Cho'Gath, Fizz, Vel'Koz, Galio, Neeko, Vladimir, Annie, Gragas, Yasuo"),
        (1, "Zoe, Veigar, Sylas, Hwei, Zed, Akali, Aurora, Malzahar, Brand, Twisted Fate, Lux, Ziggs, "
            "Orianna, Lissandra, Ryze, Locke"),
        (2, "Cassiopeia, LeBlanc, Garen, Ahri, Morgana, Irelia, Vex, Kayle"),
        (3, "Akshan, Qiyana, Gangplank, Tristana, Malphite, Corki"),
        (4, "Ezreal, Smolder, Lucian, Kai'Sa"),
    ],
    "Brand": [
        (-3, "Fizz, Qiyana, Zed, Akali, Talon, Irelia"),
        (-2, "Katarina, Yone, Riven, Yasuo, Sylas, Diana, LeBlanc, Vex, Aurora, Naafiri, Pantheon, Locke"),
        (-1, "Ahri, Ekko, Galio, Lissandra, Zoe, Syndra, Taliyah, Akshan, Jayce, Vel'Koz, Azir, Anivia, "
             "Xerath, Gwen, Ziggs, Lux, Mel, Morgana, Ezreal, Lucian, Kai'Sa"),
        (1, "Kassadin, Veigar, Ryze, Kog'Maw"),
        (2, "Sion, Garen, Kayle, Nasus, Cho'Gath"),
    ],
    "Chogath": [
        (-3, "Xerath, Jayce"),
        (-2, "Viktor, Zoe, Vel'Koz, Syndra, Azir, Anivia, Cassiopeia, LeBlanc, Corki, Ziggs, Lux, Brand, Ezreal"),
        (-1, "Ahri, Vladimir, Twisted Fate, Hwei, Aurelion Sol, Sylas, Orianna, Veigar, Malzahar, Taliyah, "
             "Vex, Akshan, Aurora, Kog'Maw, Kayle, Gangplank, Tristana, Smolder"),
        (1, "Riven, Swain, Mel, Nasus, Gragas, Garen"),
    ],
}

POOL = ["Ziggs", "Lux", "Mel", "Chogath", "Brand"]

# Low-confidence markers (go into low_confidence.md)
OFF_META = "Nasus, Kog'Maw, Sion, Twitch, Gragas, Garen, Morgana, Kayle, Gangplank, Tristana, Malphite, Ezreal, Smolder, Lucian, Kai'Sa"
MEL_SMALL_SAMPLE = ("Nasus, Kog'Maw, Gwen, Riven, Pantheon, Sion, Twitch, Cho'Gath, Neeko, Gragas, Brand, Ziggs, "
                    "Cassiopeia, Garen, Morgana, Kayle, Gangplank, Tristana, Malphite, Corki, Smolder, Lucian, Kai'Sa, "
                    "Locke")


def build():
    lane_mid = {}
    for champ, groups in LANE.items():
        t = table(groups)
        t.pop(cid(champ), None)
        lane_mid[cid(champ)] = dict(sorted(t.items()))
    team = {}
    for champ, groups in TEAM.items():
        t = table(groups)
        t.pop(cid(champ), None)
        team[cid(champ)] = {k: v for k, v in sorted(t.items()) if v != 0}
    return {
        "version": VERSION,
        "status": "draft",
        "lane": {"mid": lane_mid},
        "team": team,
    }


def write_low_confidence():
    lines = ["# Low-confidence pairs (review these first)", ""]
    lines += ["## Whole rows / sources", ""]
    lines += [
        "- **Mel (lane row):** taken from Lolalytics Emerald+ patch 16.23 win rates, not from my own judgement. "
        "Mel's own win rate is low overall, so the scale is relative. Entries below ~300 games are small samples.",
        "- **Mel (team row):** guess from her kit (W reflects projectiles; weak to dive). Least reliable row.",
        "- **Locke (as an opponent, every row):** a 2026 champion I know only from launch guides. "
        "Penalties are assumed from 'AP assassin' (Fizz/Zed-like).",
        "- **Team scores, all rows:** archetype-based (assassin, engage, dive bruiser, poke, tank, anti-heal). "
        "Not researched pair by pair. Look for champions that don't fit their group, e.g. Gwen, Ambessa, Zaahen, "
        "Yunara, Aurora, Vex, Akshan, Smolder, Briar.",
        "",
        "## Lane opponents with thin or off-meta data (all five rows)", "",
        "- " + OFF_META,
        "",
        "## Mel lane scores with fewer than ~300 games", "",
        "- " + MEL_SMALL_SAMPLE,
        "",
        "## Lane rows not covered", "",
        "Lane scores were written only for opponents in the agreed 67-champion mid list. Anything else defaults to 0.",
    ]
    (ROOT / "data" / "low_confidence.md").write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    out = build()
    (ROOT / "data" / "matchups.draft.json").write_text(json.dumps(out, indent=2, sort_keys=False) + "\n")
    write_low_confidence()
    n_lane = sum(len(v) for v in out["lane"]["mid"].values())
    n_team = sum(len(v) for v in out["team"].values())
    print(f"wrote matchups.draft.json: {n_lane} lane entries, {n_team} team entries")
