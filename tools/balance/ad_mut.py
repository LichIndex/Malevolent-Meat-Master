"""v0.9.1 prep: which mutation (part behavior) each of the 60 Showroom ads should seek. Under the
v0.8.9 balance, each pool build wears each behavior on one part (the nozzle, or the line when the
nozzle is its keystone; behaviors don't stack, so one part is the whole effect), seeds 601 and 602
at 30 fps, against the same builds without one (pool_confirm c089b "after").

    python3 tools/balance/ad_mut.py run proposals/adopted_v089.json tag
    python3 tools/balance/ad_mut.py report tag          # -> results/ad_mut_<tag>.json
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
CONFIRM = "c089b"


def run(prop_path: str, tag: str) -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    state = P.load()["builds"]
    jobs = []
    with R._AffixRanges(prop):
        for bid, raw in state.items():
            spec = X._spec(raw)
            slot = "nozzle" if not spec["key"] or spec["key"][0] != "nozzle" else "line"
            for b in P.BEHAVIORS:
                kit = B.build_kit(spec, behaviors={slot: b})
                for s in (601, 602):
                    j = job(f"{tag}_{bid}__{b}_{s}", kit, s, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT,
                            upgrades={"workbench": 8}, tags={"build": bid, "variant": b})
                    j["overrides"] = prop
                    jobs.append(j)
    print(f"{tag} ad mutations: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"ad_mut_{tag}"), RESULTS / f"ad_mut_{tag}_runs.csv")


def report(tag: str) -> dict:
    d = pd.read_csv(RESULTS / f"ad_mut_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    c = pd.read_csv(RESULTS / f"pool_confirm_{CONFIRM}_runs.csv")
    c["build"] = c["id"].str.replace(f"{CONFIRM}_", "", n=1, regex=False).str.split("__").str[0]
    c["variant"] = c["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    c["seed"] = c["id"].str.rsplit("_", n=1).str[1]
    after = c[c["variant"] == "after"].set_index(["build", "seed"])["threat"]
    out = {}
    for bid, g in d.groupby("build"):
        gains = {}
        for b, e in g.groupby("variant"):
            gains[b] = round(sum(float(r["threat"]) - float(after[(bid, str(r["seed"]))]) for _, r in e.iterrows()) / len(e), 2)
        out[bid] = gains
    (RESULTS / f"ad_mut_{tag}.json").write_text(json.dumps(out, indent=1))
    df = pd.DataFrame(out).T
    df["best"] = df.idxmax(axis=1)
    df["gain"] = df[P.BEHAVIORS].max(axis=1)
    with pd.option_context("display.width", 160, "display.max_rows", 80):
        print(df.sort_values("gain", ascending=False).to_string())
        print(df["best"].value_counts().to_string())
    return out


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3])
    else:
        report(sys.argv[2])
