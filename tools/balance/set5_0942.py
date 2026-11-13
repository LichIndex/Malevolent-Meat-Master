"""LAB (v0.9.42): what each set's five-piece bonus is worth, and the chance that sizes the eight new ones.
Each Showroom build runs with the five-piece bonus off (SET_FIVE 99) and on; the sets outside the styles
run at several chances a piece.
    python3 tools/balance/set5_0942.py run TAG numbers.json [chance ...]
    python3 tools/balance/set5_0942.py report TAG
"""
from __future__ import annotations
import json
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
import os
SEEDS = tuple(int(x) for x in os.environ.get("LAB_SEEDS", "601,602,603").split(","))
NEW = {"freezer": "cold", "hot_plate": "sear", "nutcracker": "seam", "potluck": "plate", "test_kitchen": "eureka", "oven_mitts": "mitt",
       "whole_hog": "prime", "last_call": "round"}
OLD_CHANCE = {"far": 0.08, "hot": 0.10, "low": 0.02, "swap": 0.015}


def chances(c) -> dict:
    d = dict(OLD_CHANCE)
    for sid, kind in NEW.items():
        d[kind] = float(c[sid]) if isinstance(c, dict) else float(c)
    return d


def make_jobs(tag: str, numbers: dict, levels: list, builds_file="builds0941.json") -> list:
    builds = json.load(open(BS.OUT / builds_file))
    jobs = []
    for b in builds:
        new = b["set"] in NEW
        variants = [("off", 99, 0.0)] + ([(f"c{c}", 5, c) for c in levels] if new else [("on", 5, 0.0)])
        for name, five, c in variants:
            for s in SEEDS:
                j = job(f"{tag}_{b['id']}__{name}_{s}", BS.kit(b, 5, False), s, dest=b["dest"], cap=BS.CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": b["id"], "set": b["set"], "variant": name, "s": s})
                ov = BS.overrides(b, numbers)
                ov["rules"]["SET_FIVE"] = five
                ov["rules"]["T5FX_KIND_CHANCE"] = chances(c)
                j["overrides"] = ov
                jobs.append(j)
    return jobs


def run(tag: str, numbers: dict, levels: list) -> None:
    L.FPS = "30"
    jobs = make_jobs(tag, numbers, levels)
    print(f"{tag}: {len(jobs)} runs", flush=True)
    save_rows(run_jobs(jobs, f"set5_{tag}", quiet=True), RESULTS / f"set5_{tag}_runs.csv")


def report(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"set5_{tag}_runs.csv").drop_duplicates("id", keep="last")
    off = {(r["build"], int(r["s"])): float(r["threat"]) for _, r in d[d["variant"] == "off"].iterrows()}
    d = d[d["variant"] != "off"].copy()
    d["gain"] = [float(r["threat"]) - off[(r["build"], int(r["s"]))] for _, r in d.iterrows()]
    g = d.groupby(["set", "variant"])["gain"].mean().round(2).unstack()
    with pd.option_context("display.width", 200):
        print(g.to_string())
    if "on" in g:
        print("the styles' sets: mean %.2f" % g["on"].dropna().mean())
    g.to_csv(RESULTS / f"set5_{tag}_report.csv")
    return g


def run_var(tag: str, numbers: dict, rules: dict, sets=None, builds_file="builds0941.json") -> None:
    """One variant for every build (or the builds of some sets): the rules given, five pieces on."""
    L.FPS = "30"
    builds = json.load(open(BS.OUT / builds_file))
    jobs = []
    for b in builds:
        if sets and b["set"] not in sets:
            continue
        for s in SEEDS:
            j = job(f"{tag}_{b['id']}__on_{s}", BS.kit(b, 5, False), s, dest=b["dest"], cap=BS.CAP, start_threat=B.START_THREAT,
                    upgrades={"workbench": 8}, tags={"build": b["id"], "set": b["set"], "variant": tag, "s": s})
            ov = BS.overrides(b, numbers)
            ov["rules"].update(rules)
            j["overrides"] = ov
            jobs.append(j)
    print(f"{tag}: {len(jobs)} runs", flush=True)
    save_rows(run_jobs(jobs, f"set5_{tag}", quiet=True), RESULTS / f"set5_{tag}_runs.csv")


def report_var(tags: list, off_tag="s1") -> None:
    o = pd.read_csv(RESULTS / f"set5_{off_tag}_runs.csv").drop_duplicates("id", keep="last")
    off = {(r["build"], int(r["s"])): float(r["threat"]) for _, r in o[o["variant"] == "off"].iterrows()}
    cols = {}
    for t in tags:
        d = pd.read_csv(RESULTS / f"set5_{t}_runs.csv").drop_duplicates("id", keep="last")
        d["gain"] = [float(r["threat"]) - off[(r["build"], int(r["s"]))] for _, r in d.iterrows()]
        cols[t] = d.groupby("set")["gain"].mean().round(2)
    g = pd.DataFrame(cols)
    with pd.option_context("display.width", 200):
        print(g.to_string())


if __name__ == "__main__":
    if sys.argv[1] == "var":
        run_var(sys.argv[2], json.loads(Path(sys.argv[3]).read_text()), json.loads(sys.argv[4]), sys.argv[5].split(",") if len(sys.argv) > 5 else None)
    elif sys.argv[1] == "rvar":
        report_var(sys.argv[2:])
    elif sys.argv[1] == "run":
        run(sys.argv[2], json.loads(Path(sys.argv[3]).read_text()), [float(x) for x in sys.argv[4:]] or [0.05])
    else:
        report(sys.argv[2])
