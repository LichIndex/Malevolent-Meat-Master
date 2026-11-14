"""LAB (v0.9.43): the Shoggoth's logic. The same builds, flown with different pilot knobs.
Endgame: the 36 Showroom builds at T5 from threat 20. Mid-game: every third build at T3, plain rolls, from threat 8.
    python3 tools/balance/pilot0943.py run NAME '{"aim_rate": 720}' [NAME2 '{...}' ...]
    python3 tools/balance/pilot0943.py report BASE NAME [NAME ...]
"""
from __future__ import annotations
import json
import os
import sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
sys.path.insert(0, str(ROOT / "tools" / "showroom"))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import build_search as BS  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = tuple(int(x) for x in os.environ.get("LAB_SEEDS", "601,602").split(","))
NUMS = json.loads((RESULTS / "bal0942_final_numbers.json").read_text())


def make_jobs(name: str, knobs: dict) -> list:
    builds = json.load(open(BS.OUT / "builds0942.json"))
    jobs = []
    for i, b in enumerate(builds):
        if b["set"] in ("potluck", "test_kitchen") and not os.environ.get("LAB_ALL"):       # (their runs take a minute each)
            continue
        for s in SEEDS:
            j = job(f"{name}_end_{b['id']}_{s}", BS.kit(b, 5, False), s, dest=b["dest"], cap=BS.CAP, start_threat=B.START_THREAT,
                    upgrades={"workbench": 8}, bot=knobs or None, tags={"bench": "end", "build": b["id"], "s": s})
            j["overrides"] = BS.overrides(b, NUMS)
            jobs.append(j)
        if i % 6 == 0:                # early game: a starter kit from the first second
            k1 = B.build_kit(dict(b, aff=[], set=None, key=None, exo=None, fuels=b["fuels"][:1]), quality=0, tier=1, swap={})
            for s in SEEDS:
                j = job(f"{name}_early_{b['id']}_{s}", k1, s, dest="outskirts", cap=BS.CAP, start_threat=0.0, bot=knobs or None,
                        tags={"bench": "early", "build": b["id"], "s": s})
                j["overrides"] = {"rules": dict(BS.RULES)}
                jobs.append(j)
        if i % 3 == 0 or (os.environ.get("LAB_ALL") is None and i % 3 == 1 and b["set"] in ()):
            k = B.build_kit(dict(b, aff=b["aff"][:1]), quality=2, tier=3, swap={})
            for s in SEEDS:
                j = job(f"{name}_mid_{b['id']}_{s}", k, s, dest=b["dest"], cap=BS.CAP, start_threat=8.0, bot=knobs or None,
                        tags={"bench": "mid", "build": b["id"], "s": s})
                j["overrides"] = {"rules": dict(BS.RULES)}
                jobs.append(j)
    return jobs


def run(name: str, knobs: dict) -> None:
    L.FPS = "30"
    jobs = make_jobs(name, knobs)
    print(f"{name}: {len(jobs)} runs", flush=True)
    save_rows(run_jobs(jobs, f"pilot_{name}", quiet=True), RESULTS / f"pilot_{name}_runs.csv")


COLS = ["threat", "uptime", "dry", "cooling", "swaps", "contacts", "bosses", "retargets", "blind", "toggles"]


def report(base: str, names: list) -> None:
    b = pd.read_csv(RESULTS / f"pilot_{base}_runs.csv")
    key = lambda d: d["bench"] + "|" + d["build"] + "|" + d["s"].astype(str)
    b["k"] = key(b)
    print("%-10s %-4s %s" % (base, "", "  ".join("%s %.2f" % (c, b[c].mean()) for c in COLS if c in b)))
    for bench in sorted(set(b["bench"])):
        bb = b[b["bench"] == bench]
        print("  base %s: threat %.2f, bosses %.2f" % (bench, bb["threat"].mean(), bb["bosses"].mean()))
    for n in names:
        d = pd.read_csv(RESULTS / f"pilot_{n}_runs.csv")
        d["k"] = key(d)
        m = d.merge(b[["k", "threat"]], on="k", suffixes=("", "_b"))
        m["gain"] = m["threat"] - m["threat_b"]
        g = m.groupby("bench")["gain"].agg(["mean", "min", "max"]).round(2)
        se = m.groupby("bench")["gain"].sem().round(2)
        print("%-10s %s | %s" % (n, "  ".join("%s %+.2f (se %.2f)" % (bn, g.loc[bn, "mean"], se[bn]) for bn in g.index),
                                 "  ".join("%s %.2f" % (c, d[c].mean()) for c in COLS[1:] if c in d)))
        if "early" in set(d["bench"]):
            e = d[d["bench"] == "early"]
            print("           early: " + "  ".join("%s %.2f" % (c, e[c].mean()) for c in COLS if c in e))


if __name__ == "__main__":
    if sys.argv[1] == "run":
        for i in range(2, len(sys.argv), 2):
            run(sys.argv[i], json.loads(sys.argv[i + 1]))
    else:
        report(sys.argv[2], sys.argv[3:])
