"""v0.8.9: the 60-build pool with the adopted changes, against the pool as it was (both run here,
seeds 601 and 602 at 30 fps, so only the content differs).

    python3 tools/balance/pool_confirm.py run proposals/adopted_v089.json tag
    python3 tools/balance/pool_confirm.py report tag
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import pool_builds as P  # noqa: E402
import pool_exotics as X  # noqa: E402
import rework_lab as R  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
SEEDS = [601, 602]


def run(prop_path: str, tag: str) -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    state = P.load()["builds"]
    jobs = []
    for bid, raw in state.items():
        kit = B.build_kit(X._spec(raw))
        with R._AffixRanges(prop):          # the kits roll their affixes from the new ranges
            kit_after = B.build_kit(X._spec(raw))
        for s in SEEDS:
            for v, ov, k in (("before", None, kit), ("after", prop, kit_after)):
                j = job(f"{tag}_{bid}__{v}_{s}", k, s, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": v})
                if ov:
                    j["overrides"] = ov
                jobs.append(j)
    print(f"{tag} confirm: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"pool_confirm_{tag}"), RESULTS / f"pool_confirm_{tag}_runs.csv")


def report(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"pool_confirm_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    t = d.pivot_table(index="build", columns="variant", values="threat", aggfunc="mean")
    t["change"] = t["after"] - t["before"]
    state = P.load()["builds"]
    t["keystone"] = [str((state[b].get("key") or ["", ""])[1]) for b in t.index]
    t["affixes"] = [",".join(state[b]["aff"]) for b in t.index]
    t.to_csv(RESULTS / f"pool_confirm_{tag}.csv")
    for v in ("before", "after"):
        print("%s: min %.2f  median %.2f  max %.2f  spread %.2f" % (v, t[v].min(), t[v].median(), t[v].max(), t[v].max() - t[v].min()))
    print("mean change %+.2f; moved 0.5+: %d up, %d down" % (t["change"].mean(), int((t["change"] >= 0.5).sum()), int((t["change"] <= -0.5).sum())))
    with pd.option_context("display.width", 200, "display.max_rows", 80):
        print(t.sort_values("change").round(2).to_string())
    return t


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3])
    else:
        report(sys.argv[2])
