"""v0.9.33 lab: the flare-up (a crit for the Brawler sets). Every piece of Grease Fire or Deep Fryer adds
to the chance that a unit landing within FLARE_RANGE flares (its burn lands x FLARE_MULT): FLARE_LOW a
piece below T5, FLARE_T5 a piece at T5. The eight Brawler builds at T4 and T5 under each setting, seeds
601-603, from threat 20 with today's rules; the T5 target is the other styles' gain (about +1.0 over T4).
    python3 tools/balance/flare0933.py run TAG [variant ...]
    python3 tools/balance/flare0933.py report TAG
"""
from __future__ import annotations
import json
import sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import lab0924 as X  # noqa: E402
import relab0924 as R  # noqa: E402
import confirm0924 as C  # noqa: E402
import t5lab0932 as T  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = (601, 602, 603)
# name -> (FLARE_LOW, FLARE_T5, FLARE_MULT, FLARE_RANGE)
VARIANTS = {
    "off": (0.0, 0.0, 2.0, 220.0),
    "a03": (0.0, 0.03, 2.0, 220.0),
    "a05": (0.0, 0.05, 2.0, 220.0),
    "a08": (0.0, 0.08, 2.0, 220.0),
    "b05": (0.01, 0.05, 2.0, 220.0),     # a taste of it below T5 (1% a piece)
    "w05": (0.0, 0.05, 2.0, 300.0),      # a wider range
    "m05": (0.0, 0.05, 3.0, 220.0),      # a bigger flare
    # a flare gives the volley's fuel back (5th value: the share)
    "r03": (0.0, 0.03, 2.0, 220.0, 1.0),
    "r05": (0.0, 0.05, 2.0, 220.0, 1.0),
    "r08": (0.0, 0.08, 2.0, 220.0, 1.0),
    "f05": (0.0, 0.05, 1.0, 220.0, 1.0),   # fuel only: no extra damage
    "rb5": (0.01, 0.05, 2.0, 220.0, 1.0),  # with 1% a piece below T5
    # one roll a volley (the code's form from here on)
    "v04": (0.0, 0.04, 2.0, 220.0, 1.0),
    "v06": (0.0, 0.06, 2.0, 220.0, 1.0),
    "v08": (0.0, 0.08, 2.0, 220.0, 1.0),
    "vd6": (0.0, 0.06, 2.0, 220.0, 0.0),   # damage only
    "vf6": (0.0, 0.06, 1.0, 220.0, 1.0),   # fuel only
    "vb6": (0.01, 0.06, 2.0, 220.0, 1.0),  # with 1% a piece below T5
}


def rules(v: str) -> dict:
    lo, t5, mult, rng = VARIANTS[v][:4]
    ref = VARIANTS[v][4] if len(VARIANTS[v]) > 4 else 0.0
    r = json.loads(json.dumps(R.RULES))
    r.setdefault("rules", {}).update({"FLARE_LOW": lo, "FLARE_T5": t5, "FLARE_MULT": mult, "FLARE_RANGE": rng, "FLARE_REFUND": ref})
    return r


def run(tag: str, only: list[str]) -> None:
    L.FPS = "30"
    sp = C.specs()
    jobs = []
    for bid, spec in sp.items():
        if spec["arch"] != "Brawler":
            continue
        for v in (only or list(VARIANTS)):
            for tier in ((4, 5) if v in ("off", "b05", "rb5", "vb6") else (5,)):
                kit = T._kit(spec, tier)
                for s in SEEDS:
                    j = job(f"{tag}_{bid}__{v}-t{tier}_{s}", kit, s, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT,
                            upgrades={"workbench": 8}, tags={"build": bid, "variant": v, "tier": tier})
                    j["overrides"] = rules(v)
                    jobs.append(j)
    print(f"{tag}: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"flare0933_{tag}"), RESULTS / f"flare0933_{tag}_runs.csv")


def report(tag: str) -> None:
    d = pd.read_csv(RESULTS / f"flare0933_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["vt"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["rate"] = d["flares"] / d["flare_tries"].clip(lower=1)
    m = d.pivot_table(index="build", columns="vt", values="threat", aggfunc="mean")
    if "off-t4" not in m:
        m["off-t4"] = pd.read_csv(RESULTS / "flare0933_a_summary.csv", index_col=0)["t4"]
    base = m["off-t4"]
    out = pd.DataFrame({c: (m[c] - base) for c in m.columns if c != "off-t4"})
    out.insert(0, "t4", base)
    with pd.option_context("display.width", 220):
        print(out.round(2).to_string())
        print("\nmean gain over T4:")
        print(out.drop(columns=["t4"]).mean().round(2).to_string())
        print("\nflare rate seen, and the share of landings in range (per variant):")
        g = d.groupby("vt").agg(rate=("rate", "mean"), tries=("flare_tries", "mean"), flares=("flares", "mean"))
        print(g.round(3).to_string())
    out.round(3).to_csv(RESULTS / f"flare0933_{tag}_summary.csv")


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3:])
    else:
        report(sys.argv[2])
