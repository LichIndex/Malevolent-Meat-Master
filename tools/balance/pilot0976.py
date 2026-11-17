"""LAB (v0.9.76): where the 8-Ball starts its runs. Builds flown run after run in one process with the Shoggoth's
memory kept, as in a career, each run starting where the 8-Ball would start it: the old rule (your best there
minus 3) against the new one (three minutes of threat under where the build stops).
    python3 tools/balance/pilot0976.py chain NAME [old|new ...] [hurt|auto]
    python3 tools/balance/pilot0976.py table NAME
"""
from __future__ import annotations
import json, sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
sys.path.insert(0, str(ROOT / "tools" / "showroom"))
import labcore as L  # noqa: E402
import build_search as BS  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
NUMS = json.loads((RESULTS / "bal0942_final_numbers.json").read_text())
BUILDS = ("tesla_hooch", "deep_fryer_lard", "oven_mitts_rad", "bandolier_thermite", "freezer_ion", "grease_thermite")
RUNS = 10
BEST = 55


def jobs(rule: str, truck: str, tier: int) -> list:
    bs = {b["id"]: b for b in json.load(open(BS.OUT / "builds0972.json"))}
    out = []
    for bid in BUILDS:
        for i in range(RUNS):
            j = L.job(f"{rule}_{truck}_T{tier}__{bid}__{i}", BS.kit(bs[bid], tier, False), 941 + i, dest=bs[bid]["dest"], cap=3000.0 - i,
                      start_threat=0.0, upgrades={"workbench": 8}, tags={})
            j["overrides"] = BS.overrides(bs[bid], NUMS)
            j["remote"] = True
            j["shog_keep"] = i > 0            # the first run of a build starts with nothing remembered
            j["eb_best"] = BEST
            j["eb_old"] = rule == "old"
            j["truck_at"] = 0.0 if truck == "hurt" else -1.0
            out.append(j)
    return out


def table(tag: str) -> None:
    d = pd.read_csv(RESULTS / f"pilot0976_{tag}_runs.csv")
    p = d["id"].str.split("__")
    d["arm"], d["build"], d["run"] = p.str[0], p.str[1], p.str[2].astype(int) + 1
    d["time"] = d["time"] - d["eb_start"] * 30.0        # (the run's clock counts the threat it skipped)
    d["died"] = d["end"] != "extracted"
    d["short"] = d["time"] < 90
    with pd.option_context("display.width", 220, "display.max_rows", 400):
        print(d.sort_values(["arm", "build", "run"])[["arm", "build", "run", "eb_start", "end", "time", "threat", "called", "eb_hold", "kills", "salvage", "meat_value"]].to_string(index=False))
        g = d.groupby("arm").agg(runs=("id", "count"), died=("died", "mean"), short=("short", "mean"), time=("time", "median"),
                                 kills=("kills", "median"), salvage=("salvage", "mean"), meat=("meat_value", "mean"))
        g["meat_per_min"] = d.groupby("arm").apply(lambda x: x["meat_value"].sum() / (x["time"].sum() / 60.0))
        g["salvage_per_min"] = d.groupby("arm").apply(lambda x: x["salvage"].sum() / (x["time"].sum() / 60.0))
        print(g.round(2).to_string())
        late = d[d["run"] > 3]
        print("runs 4 on:")
        print(late.groupby("arm").agg(died=("died", "mean"), short=("short", "mean"), time=("time", "median"), salvage=("salvage", "mean")).round(2).to_string())


if __name__ == "__main__":
    if sys.argv[1] == "chain":
        L.FPS = "30"
        rules = [a for a in sys.argv[3:] if a in ("old", "new")] or ["old", "new"]
        trucks = [a for a in sys.argv[3:] if a in ("hurt", "auto")] or ["hurt"]
        tiers = [int(a[1:]) for a in sys.argv[3:] if a in ("T4", "T5")] or [5]
        js = [j for r in rules for t in trucks for tr in tiers for j in jobs(r, t, tr)]
        print(len(js), "runs", flush=True)
        # one process an arm and build would lose the order: a chain is one process
        rows = []
        import concurrent.futures as cf
        groups = {}
        for j in js:
            groups.setdefault(j["id"].rsplit("__", 1)[0], []).append(j)
        with cf.ThreadPoolExecutor(2) as ex:
            for r in ex.map(lambda kv: L.run_jobs(kv[1], "pilot0976_" + kv[0], procs=1, quiet=True), groups.items()):
                rows += r
        L.save_rows(rows, RESULTS / f"pilot0976_{sys.argv[2]}_runs.csv")
    table(sys.argv[2])
