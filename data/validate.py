#!/usr/bin/env python3
"""Validates data/matchups.draft.json against champions.json.  Run from the repo root."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ids = {c["id"] for c in json.loads((ROOT / "lolChampPicker" / "champions.json").read_text())["champions"]}
data = json.loads((ROOT / "data" / "matchups.draft.json").read_text())

errors, warnings = [], []


def check(path, who, opp, score):
    if who not in ids:
        errors.append(f"{path}: unknown champion id {who}")
    if opp not in ids:
        errors.append(f"{path}: unknown opponent id {opp}")
    if who == opp:
        errors.append(f"{path}: {who} listed against itself")
    if not isinstance(score, int) or isinstance(score, bool):
        errors.append(f"{path}: {who} vs {opp} score {score!r} is not an integer")
    elif not -5 <= score <= 5:
        errors.append(f"{path}: {who} vs {opp} score {score} outside ±5")
    elif score == 0 and path.startswith("team"):
        errors.append(f"{path}: {who} vs {opp} stored zero (should be omitted)")


for role, rows in data["lane"].items():
    for who, opps in rows.items():
        for opp, s in opps.items():
            check(f"lane.{role}", who, opp, s)
    # mirror check among champions that have rows
    for a, opps in rows.items():
        for b, s in opps.items():
            if b in rows and a in rows[b]:
                if s + rows[b][a] != 0:
                    warnings.append(f"lane.{role}: {a} vs {b} = {s} but {b} vs {a} = {rows[b][a]} (should sum to 0)")

for who, opps in data["team"].items():
    for opp, s in opps.items():
        check("team", who, opp, s)

print(f"lane rows: {sum(len(r) for r in data['lane'].values())}, team rows: {len(data['team'])}")
for w in warnings:
    print("WARN ", w)
for e in errors:
    print("ERROR", e)
print("OK" if not errors else f"{len(errors)} error(s)")
sys.exit(1 if errors else 0)
