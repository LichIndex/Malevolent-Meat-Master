"""v0.9.34 itemization lab: the forty builds at a tier under named rule sets.
    python3 tools/balance/item0934.py run TAG variant[,variant] [tier=5] [seeds=601,602]
VARIANTS: name -> {Balance var: value}
"""
from __future__ import annotations
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import lab0924 as X  # noqa: E402
import relab0924 as R  # noqa: E402
import confirm0924 as C  # noqa: E402
import t5lab0932 as T  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
VARIANTS = {
    "now": {},
    "f3": {"FRONT_N": 3}, "f5": {"FRONT_N": 5}, "f8": {"FRONT_N": 8},
    "f6": {"FRONT_N": 6}, "f6far": {"FRONT_N": 6, "FAR_FROM": 450.0}, "f8far": {"FRONT_N": 8, "FAR_FROM": 450.0}, "far450": {"FAR_FROM": 450.0},
    "u4": {"FRONT_N": 4, "FRONT_UNION": True, "FAR_FROM": 450.0}, "u6": {"FRONT_N": 6, "FRONT_UNION": True, "FAR_FROM": 450.0}, "s40": {"FRONT_N": 4, "FRONT_SHARE": 0.4, "FAR_FROM": 450.0},
    "s20": {"FRONT_N": 3, "FRONT_SHARE": 0.2}, "s33": {"FRONT_N": 3, "FRONT_SHARE": 0.33},
}


def run(tag, names, tier=5, seeds=(601, 602), only=None):
    L.FPS = "30"
    jobs = []
    for bid, spec in C.specs().items():
        if only and bid not in only:
            continue
        kit = T._kit(spec, tier)
        for v in names:
            for sd in seeds:
                j = job(f"{tag}_{bid}__{v}_{sd}", kit, sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": v})
                r = json.loads(json.dumps(R.RULES)); r.setdefault("rules", {}).update(VARIANTS[v])
                j["overrides"] = r
                jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, f"item0934_{tag}"), RESULTS / f"item0934_{tag}_runs.csv")


if __name__ == "__main__":
    a = sys.argv
    run(a[2], a[3].split(","), int(a[4]) if len(a) > 4 else 5, tuple(int(x) for x in a[5].split(",")) if len(a) > 5 else (601, 602))
