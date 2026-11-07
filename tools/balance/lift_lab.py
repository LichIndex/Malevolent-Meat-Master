"""v0.9.4: lifting the rest. Every Showroom build (with map bosses, the approved reaction trims, the
bot as it plays) at seeds 601-602, as the game stands ("base") and with a candidate ("lift": rules
and lane changes from a JSON file). Reports each archetype's average against Juggler's.

    python3 tools/balance/lift_lab.py run proposals/adopted_v089.json tag lift.json [base]
    python3 tools/balance/lift_lab.py report tag [base_from]
"""
from __future__ import annotations

import json
import os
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


def _merge(prop: dict, lift: dict) -> dict:
    ov = json.loads(json.dumps(prop))
    ov["rules"] = dict(ov.get("rules", {}), **lift.get("rules", {}))
    for tbl in ("archetypes", "keystones", "sets", "parts", "fuels", "behaviors"):
        if tbl in lift:
            ov.setdefault(tbl, {}).update(lift[tbl])
    return ov


def run(prop_path: str, tag: str, lift_path: str, with_base: str = "") -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    lift = json.loads(Path(lift_path).read_text())
    state = P.load()["builds"]
    jobs = []
    variants = [("lift", _merge(prop, lift))] + ([("base", prop)] if with_base else [])
    with R._AffixRanges(prop):
        keep = [x for x in os.environ.get("RX_BUILDS", "").split(",") if x]
        seeds = [int(x) for x in os.environ.get("RX_SEEDS", "601,602").split(",")]
        for bid, raw in state.items():
            if keep and bid not in keep:
                continue
            kit = B.build_kit(X._spec(raw))
            for name, ov in variants:
                for s in seeds:
                    j = job(f"{tag}_{bid}__{name}_{s}", kit, s, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT,
                            upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                    j["overrides"] = ov
                    jobs.append(j)
    print(f"{tag} lift lab: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"lift_{tag}"), RESULTS / f"lift_{tag}_runs.csv")


def _load(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"lift_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    return d


def report(tag: str, base_from: str = "") -> pd.DataFrame:
    d = _load(tag)
    if base_from:
        b = _load(base_from)
        d = pd.concat([d[d["variant"] != "base"], b[b["variant"] == "base"]], ignore_index=True)
    t = d.pivot_table(index="build", columns="variant", values="threat", aggfunc="mean")
    pool = P.load()["builds"]
    t["arch"] = [pool[b]["arch"] for b in t.index]
    t["fuels"] = [",".join(f.replace("fuel_", "") for f in pool[b]["fuels"]) for b in t.index]
    t["key"] = [(pool[b]["key"] or ["", ""])[1] for b in t.index]
    t["delta"] = t["lift"] - t["base"]
    with pd.option_context("display.width", 200, "display.max_rows", 80, "display.precision", 2):
        print(t.sort_values(["arch", "delta"])[["arch", "fuels", "key", "base", "lift", "delta"]].to_string())
        g = t.groupby("arch")[["base", "lift", "delta"]].mean()
        g["vs_juggler_base"] = g["base"] - g.loc["Juggler", "base"]
        g["vs_juggler_lift"] = g["lift"] - g.loc["Juggler", "lift"]
        print(g.to_string())
        print("best base %.2f, best lift %.2f" % (t["base"].max(), t["lift"].max()))
    t.to_csv(RESULTS / f"lift_{tag}.csv")
    return t


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5] if len(sys.argv) > 5 else "")
    else:
        report(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "")
