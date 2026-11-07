"""v0.8.2: what every affix and behavior is worth in the fifteen endgame builds.

    python3 tools/balance/affix_lab.py run [tag] [seeds] [overrides.json]   # e.g. run a082 601,602
    python3 tools/balance/affix_lab.py report [tag]

Each build (builds.py BUILDS, the Showroom's fifteen) is run as it stands, then once per affix it
doesn't already carry, with that affix added as a FOURTH affix on every gun part (T4 Malevolent,
90% roll, as the build's own three). The gain is the affix's marginal worth on a finished kit: seven
Malevolent rolls of it on top of a realistic kit. Behaviors (Chilling, Spreading, Toxic, Volatile)
are put on one part (the nozzle; mechanics take the strongest copy, so one part is enough).

Runs start at threat 20 at the build's home and play until the pig dies, on paired seeds.
An overrides file (the lab's override format) applies to every run, base and variant alike, so a
proposed retune can be measured the same way.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
from labcore import run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
AFFIXES = ["boggy", "bulging", "cooled", "greasy", "ionized", "molten", "potent", "pressurized", "recycling", "smooth", "sticky"]
BEHAVIORS = ["chill", "spread", "toxic", "volatile"]


def jobs_for(seeds, tag, overrides=None) -> list:
    old = dict(B.QAFFIXES)
    B.QAFFIXES[4] = 4                      # let a variant carry a fourth affix
    try:
        v = {}
        for name, spec in B.BUILDS.items():
            v[f"{name}__base"] = {"build": name}
            for a in AFFIXES:
                if a in spec["aff"]:
                    continue
                v[f"{name}__aff_{a}"] = {"build": name, "aff": list(spec["aff"]) + [a]}
            for b in BEHAVIORS:
                v[f"{name}__beh_{b}"] = {"build": name, "behaviors": {"nozzle": b}}
            if overrides:
                for k in v:
                    if k.startswith(name + "__"):
                        v[k]["overrides"] = overrides
        return B.variant_jobs(v, seeds=seeds, tag=tag)
    finally:
        B.QAFFIXES.clear()
        B.QAFFIXES.update(old)


def report(tag: str) -> pd.DataFrame:
    rows = pd.read_csv(RESULTS / f"affix_lab_{tag}_runs.csv")
    rows["name"] = rows["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.rsplit("_", n=1).str[0]
    rows["build"] = rows["name"].str.split("__").str[0]
    rows["what"] = rows["name"].str.split("__").str[1]
    base = rows[rows["what"] == "base"].set_index(["build", "seed"])["threat"]
    var = rows[rows["what"] != "base"].copy()
    var["gain"] = var.apply(lambda r: r["threat"] - base.get((r["build"], r["seed"]), float("nan")), axis=1)
    g = var.groupby(["what", "build"])["gain"].mean().reset_index()
    g.to_csv(RESULTS / f"affix_lab_{tag}_all.csv", index=False)
    s = g.groupby("what")["gain"].agg(["mean", "median", "min", "max", "count"]).sort_values("mean")
    s["helps"] = g[g["gain"] >= 0.3].groupby("what")["build"].nunique()
    s["helps"] = s["helps"].fillna(0).astype(int)
    s.to_csv(RESULTS / f"affix_lab_{tag}.csv")
    print(s.round(2).to_string())
    return s


def main(argv):
    cmd = argv[1] if len(argv) > 1 else "run"
    tag = argv[2] if len(argv) > 2 else "a082"
    if cmd == "run":
        seeds = [int(s) for s in (argv[3] if len(argv) > 3 else "601,602").split(",")]
        ov = json.loads(Path(argv[4]).read_text()) if len(argv) > 4 else None
        jobs = jobs_for(seeds, tag, ov)
        print(f"{len(jobs)} runs", flush=True)
        rows = run_jobs(jobs, f"affix_lab_{tag}")
        save_rows(rows, RESULTS / f"affix_lab_{tag}_runs.csv")
        report(tag)
    elif cmd == "report":
        report(tag)
    elif cmd == "count":
        print(len(jobs_for([601], tag)))


if __name__ == "__main__":
    main(sys.argv)
