"""v0.8.2 proposal check: the Maws (rank II nozzles) against the Spread behavior.

The Spread behavior (2 mutants, 30% of the stacks) is the same mechanic as a Maw, and merged mechanics
keep the bigger number. So a Maw's worth depends on whether the gun also rolled Spread. Each Maw
variant runs in its best build with and without a Spread behavior on the line part, against a plain
part on the Maw's lane (the control) in the same state.

    python3 tools/balance/maw_lab.py [tag]
"""
from __future__ import annotations

import copy
import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import exotic_builds as E  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = [601, 602]
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
HOMES = {"moonshine_juggler": "exo_lard_nozzle_2", "slow_cooker": "exo_napalm_nozzle_2", "meltdown_sniper": "exo_ion_nozzle_2"}
VARIANTS = {"now": None,
            "s40": {"spread_targets": 2, "spread_share": 0.4},
            "t4s15": {"spread_targets": 4, "spread_share": 0.15},
            "t4s20": {"spread_targets": 4, "spread_share": 0.2}}


def _spread(kit: dict) -> dict:
    k = copy.deepcopy(kit)
    k["parts"]["line"][3] = "spread"
    return k


def jobs(tag: str) -> list:
    lanes = json.loads((RESULTS / "exotic_lanes.json").read_text())
    out = []
    for name, ex in HOMES.items():
        spec = B.BUILDS[name]
        fuel = "fuel_" + ex.split("_")[1]
        kits = {"base": E.kit(spec), "ctl": B.build_kit(spec, swap={"nozzle": lanes[ex]})}
        for v, mech in VARIANTS.items():
            kits[v] = E.kit(spec, ex, "nozzle", "slot", fuel)
        for v, k in kits.items():
            ov = None
            if v in VARIANTS and VARIANTS[v]:
                ov = {"exotics": {ex: {"mechanics": dict(VARIANTS[v])}}}
            for sp in (False, True):
                kk = _spread(k) if sp else k
                for s in SEEDS:
                    j = job(f"{tag}_{name}__{v}{'_S' if sp else ''}_{s}", kk, s, dest=spec["dest"], cap=CAP,
                            start_threat=B.START_THREAT, upgrades={"workbench": 8},
                            tags={"build": name, "variant": v, "spread": int(sp)})
                    if ov:
                        j["overrides"] = ov
                    out.append(j)
    return out


def report(tag: str) -> None:
    d = pd.read_csv(RESULTS / f"maw_{tag}_runs.csv")
    parts = d["id"].str.split("__", expand=True)
    d["build"] = parts[0].str.replace(f"{tag}_", "", regex=False)
    d["v"] = parts[1].str.rsplit("_", n=1).str[0]
    g = d.groupby(["build", "v"])["threat"].mean().unstack()
    for sp in ("", "_S"):
        print("\nwith the Spread behavior on the line" if sp else "\nno Spread behavior")
        rows = {}
        for b in g.index:
            r = {}
            for v in VARIANTS:
                r[v + " own"] = round(g.loc[b, v + sp] - g.loc[b, "ctl" + sp], 2)
            r["Spread alone"] = round(g.loc[b, "base_S"] - g.loc[b, "base"], 2) if sp else None
            rows[b] = r
        print(pd.DataFrame(rows).T.to_string())


if __name__ == "__main__":
    tag = sys.argv[1] if len(sys.argv) > 1 else "m082"
    if len(sys.argv) > 2 and sys.argv[2] == "report":
        report(tag)
    else:
        rows = run_jobs(jobs(tag), f"maw_{tag}")
        save_rows(rows, RESULTS / f"maw_{tag}_runs.csv")
        report(tag)
