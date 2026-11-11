"""v0.9.33 itemization audit, by tier: ten builds (two a style) as a player would wear them at each tier.
  T1: Tuned (1 affix), from threat 2    T2: Tuned, from 6    T3: Mutated (2 affixes), from 12
  T4: Malevolent (3), with the keystone, from 16
Each with and without its set and its affixes (and at T4 its keystone); seeds 601-602. No keystone below T4.
    python3 tools/balance/tiers0933.py run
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
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
PICK = ["fry_cook", "deep_fryer_rad", "arc_lancer", "meltdown_lard", "hellmouth_napalm", "boiler_furnace", "glacier_ion", "frost_miser", "moonshine_juggler", "bandolier_ion"]
TIERS = {1: (2, 2.0), 2: (2, 6.0), 3: (3, 12.0), 4: (4, 16.0)}


def run():
    L.FPS = "30"
    sp = C.specs()
    jobs = []
    for bid in PICK:
        spec = dict(sp[bid]); key = tuple(spec["key"]) if spec.get("key") else None
        for tier, (q, start) in TIERS.items():
            base = dict(spec, key=key if tier >= 4 else None)
            vs = {"base": (base, q), "noset": (dict(base, set=""), q), "noaff": (base, 1)}
            if tier >= 4 and key:
                vs["nokey"] = (dict(base, key=None), q)
            for v, (s, qq) in vs.items():
                kit = B.build_kit(s, quality=qq, tier=tier)
                for sd in (601, 602):
                    j = job(f"tr_{bid}__t{tier}-{v}_{sd}", kit, sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=start,
                            upgrades={"workbench": 8}, tags={"build": bid, "variant": v, "tier": tier})
                    j["overrides"] = json.loads(json.dumps(R.RULES))
                    jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, "tiers0933"), RESULTS / "tiers0933_runs.csv")


if __name__ == "__main__":
    run()
