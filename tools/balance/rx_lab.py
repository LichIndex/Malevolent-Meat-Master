"""v0.9.4: FUEL REACTIONS in the lab. Every pool build (the 60 Showroom ads, as they stand with map
bosses: ad_relab b093) at seeds 601-602, with reactions on and the bot as it plays (swaps when
another tank is clearly better or dry), with reactions on and the bot rotating its tanks every
ROT s (as a player leaning on reactions would), and with reactions off and rotating (what rotating
costs by itself). Reactions off with the usual bot is the re-lab (b093 base, same seeds).

    python3 tools/balance/rx_lab.py run proposals/adopted_v089.json tag [rules.json] [on,on_rot]
    python3 tools/balance/rx_lab.py report tag [rot_from]
(a run of only some variants takes the rest, off_rot, from rot_from's runs: reactions off don't change)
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
ROT = 1.0
BASE = "b093"


def run(prop_path: str, tag: str, rules_path: str = "", only: str = "") -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    rules = json.loads(Path(rules_path).read_text()) if rules_path else {}
    state = P.load()["builds"]
    jobs = []
    variants = [("on", {}, {}), ("on_rot", {"rotate_every": ROT}, {}), ("off_rot", {"rotate_every": ROT}, {"TUNE_REACTIONS": 0.0})]
    if only:
        variants = [v for v in variants if v[0] in only.split(",")]
    with R._AffixRanges(prop):
        keep = [x for x in os.environ.get("RX_BUILDS", "").split(",") if x]
        for bid, raw in state.items():
            if len(raw["fuels"]) < 2 or (keep and bid not in keep):
                continue
            kit = B.build_kit(X._spec(raw))
            for name, bot, extra in variants:
                for s in (601, 602):
                    j = job(f"{tag}_{bid}__{name}_{s}", kit, s, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT,
                            upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                    ov = json.loads(json.dumps(prop))
                    ov["rules"] = dict(ov.get("rules", {}), **rules, **extra)
                    j["overrides"] = ov
                    if bot:
                        j["bot"] = bot
                    jobs.append(j)
    print(f"{tag} reactions lab: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"rx_{tag}"), RESULTS / f"rx_{tag}_runs.csv")


def _base() -> pd.DataFrame:
    c = pd.read_csv(RESULTS / f"ad_relab_{BASE}_runs.csv")
    c["build"] = c["id"].str.replace(f"{BASE}_", "", n=1, regex=False).str.split("__").str[0]
    c["variant"] = c["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    c["seed"] = c["id"].str.rsplit("_", n=1).str[1]
    return c[(c["variant"] == "base") & c["seed"].isin(["601", "602"])]


def report(tag: str, rot_from: str = "") -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"rx_{tag}_runs.csv")
    if rot_from:
        o = pd.read_csv(RESULTS / f"rx_{rot_from}_runs.csv")
        o = o[o["id"].str.contains("__off_rot_")].copy()
        o["id"] = o["id"].str.replace(f"{rot_from}_", f"{tag}_", n=1, regex=False)
        d = pd.concat([d, o], ignore_index=True)
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    base = _base().groupby("build")["threat"].mean()
    t = d.pivot_table(index="build", columns="variant", values="threat", aggfunc="mean")
    t["off"] = base
    t["gain_on"] = t["on"] - t["off"]
    t["gain_rot"] = t["on_rot"] - t["off"]
    t["rot_cost"] = t["off_rot"] - t["off"]
    t["rx_rot"] = t["on_rot"] - t["off_rot"]
    pool = P.load()["builds"]
    t["arch"] = [pool[b]["arch"] for b in t.index]
    t["nf"] = [len(pool[b]["fuels"]) for b in t.index]
    t["key"] = [(pool[b]["key"] or ["", ""])[1] for b in t.index]
    # how often each reaction went off (on_rot), per run
    rx = {}
    for _, r in d[d["variant"] == "on_rot"].iterrows():
        for part in str(r.get("reactions", "") or "").split("|"):
            if ":" in part:
                k, v = part.split(":")
                rx[k] = rx.get(k, 0) + int(v)
    with pd.option_context("display.width", 200, "display.max_rows", 80, "display.precision", 2):
        print(t.sort_values("gain_rot", ascending=False)[["arch", "nf", "key", "off", "on", "on_rot", "off_rot", "gain_on", "gain_rot", "rot_cost", "rx_rot"]].to_string())
        print(t.groupby("arch")[["gain_on", "gain_rot", "rx_rot"]].mean().to_string())
        print(t.groupby("key")[["gain_on", "gain_rot", "rx_rot"]].mean().to_string())
        n = max(1, int((d["variant"] == "on_rot").sum()))
        print({k: round(v / n, 1) for k, v in sorted(rx.items(), key=lambda kv: -kv[1])})
    t.to_csv(RESULTS / f"rx_{tag}.csv")
    return t


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3], sys.argv[4] if len(sys.argv) > 4 else "", sys.argv[5] if len(sys.argv) > 5 else "")
    else:
        report(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "")
