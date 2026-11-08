"""v0.9.9 (lab): how much each Showroom build leans on holding the trigger.

Runs the 60 Showroom builds' base kits (b097 rules, seeds 601-603) twice: as they are (the bot reports the
longest stretch it fired without letting go), and with a hold budget: a virtual heat bar that fills in
`budget` seconds of fire from cold and empties at the build's own cooling rate, which the bot vents on as
it does on real heat. The drop between the two is the build's exposure to a hold limit of that length.

    python3 tools/balance/hold_lab.py run proposals/adopted_v089.json tag [budget]
    python3 tools/balance/hold_lab.py report tag
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ad_relab as A  # noqa: E402
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import pool_builds as P  # noqa: E402
import pool_exotics as X  # noqa: E402
import rework_lab as R  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"


def run(prop_path: str, tag: str, budget: float = 15.0) -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    state = P.load()["builds"]
    jobs = []
    with R._AffixRanges(prop):
        for bid, raw in state.items():
            kit = B.build_kit(X._spec(raw))
            for name, bot in (("free", {}), (f"h{int(budget)}", {"hold_budget": budget})):
                for s in (601, 602, 603):
                    j = job(f"{tag}_{bid}__{name}_{s}", kit, s, dest=raw["dest"], cap=A.CAP, start_threat=B.START_THREAT,
                            upgrades={"workbench": 8}, bot=bot or None, tags={"build": bid, "variant": name})
                    j["overrides"] = prop
                    jobs.append(j)
    print(f"{tag} hold lab: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"hold_{tag}"), RESULTS / f"hold_{tag}_runs.csv")


def report(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"hold_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    g = d.groupby(["build", "variant"]).agg(threat=("threat", "mean"), uptime=("uptime", "mean"),
                                            cooling=("cooling", "mean"), max_hold=("max_hold", "max")).unstack("variant")
    g.columns = [f"{a}_{b}" for a, b in g.columns]
    lim = [c for c in g.columns if c.startswith("threat_h")][0]
    g["loss"] = g["threat_free"] - g[lim]
    out = g.round(3)
    out.to_csv(RESULTS / f"hold_{tag}.csv")
    print(out.sort_values("loss", ascending=False).to_string())
    return out


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3], float(sys.argv[4]) if len(sys.argv) > 4 else 15.0)
    else:
        report(sys.argv[2])
