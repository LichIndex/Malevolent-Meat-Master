"""v0.9.33 itemization audit: the forty builds at T5 under v0.9.33's rules.
  base: as the lab builds them (affix rolls at 90% of the range), seeds 601-603, with the condition counters
  r0 / r50 / r100: affix rolls at the bottom, middle and top of the range (seeds 601-602)
  tmp: every part tempered +10 (seeds 601-602)
    python3 tools/balance/audit0933.py run | report
"""
from __future__ import annotations
import json, sys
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
VARS = {"base": (0.9, 0, (601, 602, 603)), "r0": (0.0, 0, (601, 602)), "r50": (0.5, 0, (601, 602)), "r100": (1.0, 0, (601, 602)), "tmp": (0.9, 10, (601, 602))}


def run(only):
    L.FPS = "30"
    jobs = []
    for bid, spec in C.specs().items():
        for v, (roll, temper, seeds) in VARS.items():
            if only and v not in only:
                continue
            old = B.ROLL
            B.ROLL = roll
            # affix_value's default was bound at import: pass through build_kit's roll
            s = dict(spec); s["key"] = tuple(spec["key"]) if spec.get("key") else None
            oq = dict(B.QAFFIXES); B.QAFFIXES[4] = max(3, len(s["aff"]))
            kit = B.build_kit(s, quality=4, roll=roll, tier=5)
            B.QAFFIXES.clear(); B.QAFFIXES.update(oq); B.ROLL = old
            for sd in seeds:
                j = job(f"au_{bid}__{v}_{sd}", kit, sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": v})
                r = json.loads(json.dumps(R.RULES)); r.setdefault("rules", {})["LAB_TEMPER"] = temper
                j["overrides"] = r
                jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, "audit0933"), RESULTS / "audit0933_runs.csv")


if __name__ == "__main__":
    run(sys.argv[2:])
