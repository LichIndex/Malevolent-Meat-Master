"""v0.7.0: fit the cat crew's hold model (GameState.kit_factors / hold_for_power) on the lab.

The ladder's stage kits (S0..S5, results/ladder_heat0610.csv) plus S1, S3 and S4m each with one
slot put back to its starter part, played to death on the Outskirts (4 seeds each). For every
kit the game reports its peak DPS, fire time (heat), fuel supply, fuel mix and reach; a least
squares fit of log(toughness at the threat it held) on their logs gives the exponents and the
slope in Balance.CREW_*.

    python3 tools/balance/crew_fit.py run        # the 84 runs (about 3 minutes on 2 cores)
    python3 tools/balance/crew_fit.py fit        # the fit, and the shipped model against the runs
"""
from __future__ import annotations

import collections
import copy
import csv
import json
import math
import subprocess
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds  # noqa: E402
from labcore import GODOT, ROOT, THREAT_INTERVAL, WORK, job, run_jobs  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
STAGES = ["S1_t1", "S3_t3", "S4m_t4"]
DROPS = ["", "nozzle", "shroud", "chassis", "line", "igniter", "pump"]
FACTORS = ["dps", "duty", "fuel", "mix", "reach"]


def variant_jobs(seeds=(701, 702, 703, 704)) -> list:
    jobs = []
    for st in STAGES:
        b, start = builds.ladder_kit(st)
        for d in DROPS:
            v = copy.deepcopy(b)
            if d:
                v["parts"].pop(d, None)
            for seed in seeds:
                jobs.append(job(f"cv_{st}_{d or 'full'}_{seed}", v, seed, dest="outskirts", cap=start * THREAT_INTERVAL + 3000.0,
                                start_threat=max(0.0, start - 3.0), upgrades={"workbench": 4}, tags={"stage": st, "drop": d or "full"}))
    return jobs


def metric_jobs() -> list:
    jobs = [j for j in variant_jobs(seeds=(1,))]
    for st in builds.LADDER:
        b, _ = builds.ladder_kit(st)
        jobs.append(job(f"m_{st}_full", b, 1, tags={"stage": st, "drop": "full"}))
    return jobs


def metrics() -> dict:
    WORK.mkdir(parents=True, exist_ok=True)
    jp = WORK / "crew_metrics_jobs.json"
    jp.write_text(json.dumps(metric_jobs()))
    out = subprocess.run([GODOT, "--headless", "--path", str(ROOT), "res://dev/crew_metrics.tscn", "--", f"jobs={jp}"],
                         capture_output=True, text=True, timeout=600).stdout
    m = {}
    for line in out.splitlines():
        if line.startswith("CREW "):
            d = json.loads(line[5:])
            m[d["key"]] = d
    return m


def held() -> list:
    rows = list(csv.DictReader(open(RESULTS / "crew_fit.csv")))
    by = collections.defaultdict(list)
    for r in rows:
        by[r["id"][3:r["id"].rfind("_")]].append(float(r["threat"]))
    out = [(k, sum(v) / len(v)) for k, v in sorted(by.items())]
    lad = collections.defaultdict(list)
    for r in csv.DictReader(open(RESULTS / "ladder_heat0610.csv")):
        lad[r["stage"]].append(float(r["threat"]))
    out += [(st + "_full", sum(v) / len(v)) for st, v in sorted(lad.items())]
    return out


def log_tough(t: float, g=1.17, curve=((11, 1.19), (99, 1.1))) -> float:
    m, prev = 0.0, 0.0
    for top, f in curve:
        if t <= prev:
            break
        m += math.log(f) * (min(t, top) - prev)
        prev = top
    return t * math.log(g) + m


def inv(y: float) -> float:
    lo, hi = 0.0, 120.0
    for _ in range(60):
        mid = (lo + hi) / 2
        lo, hi = (mid, hi) if log_tough(mid) < y else (lo, mid)
    return lo


def fit() -> None:
    m = metrics()
    data = [(k, h) for k, h in held() if k in m]
    x = np.array([[math.log(m[k][f]) for f in FACTORS] + [1.0] for k, _ in data])
    y = np.array([log_tough(h) for _, h in data])
    c, *_ = np.linalg.lstsq(x, y, rcond=None)
    print("fit: slope %.3f, intercept %.3f, exponents (per log DPS): %s" % (c[0], c[-1], {f: round(float(c[i] / c[0]), 2) for i, f in enumerate(FACTORS) if i}))
    errs = []
    print("%-18s %6s %6s" % ("kit", "held", "model"))
    for k, h in data:
        errs.append(m[k]["hold"] - h)
        print("%-18s %6.1f %6.1f" % (k, h, m[k]["hold"]))
    print("shipped model: %.2f levels rms, %.2f at worst, over %d kits" % ((sum(e * e for e in errs) / len(errs)) ** 0.5, max(map(abs, errs)), len(errs)))


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "fit"
    if cmd == "run":
        rows = run_jobs(variant_jobs(), "crewfit")
        parts = sorted(WORK.glob("crewfit.part*.csv"))
        lines = []
        for p in parts:
            ls = p.read_text().splitlines()
            lines += ls if not lines else ls[1:]
        (RESULTS / "crew_fit.csv").write_text("\n".join(lines) + "\n")
        print(len(rows), "runs ->", RESULTS / "crew_fit.csv")
    else:
        fit()
