"""v0.9.4: which reaction carries a build? For the builds reactions lift most (rx_r1, gain_rot >= 2),
each reaction its fuels can set off is turned off on its own (the bot rotating every ROT s, seeds
601-602), and the threat lost against rx_r1's on_rot is that reaction's share.

    python3 tools/balance/rx_ablate.py run proposals/adopted_v089.json tag
    python3 tools/balance/rx_ablate.py report tag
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
ROT = 1.0
OFF = {   # reaction -> the rules that make it do nothing (it still goes off and is counted)
    "spatter": {"SPATTER_SHARE": 0.0},
    "breach": {"BREACH_SECONDS": 0.0},
    "jolt": {"JOLT_STUN": 0.0},
    "burnoff": {"BURNOFF_DMG": 1.0, "BURNOFF_TIME": 1.0},
    "flashover": {"FLASHOVER_MULT": 1.0},
    "fallout": {"FALLOUT_SECONDS": 0.0},
    "hot_oil": {"HOT_OIL_BONUS": 0.0},
    "shock": {"SHOCK_SHARE": 0.0},
    "tar": {"TAR_SLOW": 0.0, "TAR_EXTEND": 0.0},
    "inferno": {"INFERNO_SHARE": 0.0},
}
OWN = {"fuel_lard": "spatter", "fuel_thermite": "breach", "fuel_ion": "jolt", "fuel_napalm": "burnoff",
       "fuel_hooch": "flashover", "fuel_rad": "fallout", "fuel_fryer": "hot_oil"}
COMBOS = {"shock": ("fuel_thermite", "fuel_ion"), "tar": ("fuel_lard", "fuel_napalm"), "inferno": ("fuel_napalm", "fuel_hooch")}


def relevant(fuels: list) -> list:
    out = [OWN[f] for f in fuels if f in OWN]
    out += [c for c, (a, b) in COMBOS.items() if a in fuels and b in fuels]
    return out


def top_builds(src: str = "r1", bar: float = 2.0) -> list:
    t = pd.read_csv(RESULTS / f"rx_{src}.csv", index_col=0)
    return list(t[t["gain_rot"] >= bar].sort_values("gain_rot", ascending=False).index)


def run(prop_path: str, tag: str) -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    state = P.load()["builds"]
    jobs = []
    with R._AffixRanges(prop):
        for bid in top_builds():
            raw = state[bid]
            kit = B.build_kit(X._spec(raw))
            for rx in relevant(raw["fuels"]):
                for s in (601, 602):
                    j = job(f"{tag}_{bid}__no_{rx}_{s}", kit, s, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT,
                            upgrades={"workbench": 8}, tags={"build": bid, "variant": "no_" + rx})
                    ov = json.loads(json.dumps(prop))
                    ov["rules"] = dict(ov.get("rules", {}), **OFF[rx])
                    j["overrides"] = ov
                    j["bot"] = {"rotate_every": ROT}
                    jobs.append(j)
    print(f"{tag} reaction ablation: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"rxa_{tag}"), RESULTS / f"rxa_{tag}_runs.csv")


def report(tag: str, src: str = "r1") -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"rxa_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    t = d.pivot_table(index="build", columns="variant", values="threat", aggfunc="mean")
    base = pd.read_csv(RESULTS / f"rx_{src}.csv", index_col=0)
    for c in list(t.columns):
        t[c] = base.loc[t.index, "on_rot"] - t[c]          # threat this reaction is worth
    t.insert(0, "gain_rot", base.loc[t.index, "gain_rot"])
    with pd.option_context("display.width", 220, "display.max_rows", 80, "display.precision", 2):
        print(t.sort_values("gain_rot", ascending=False).to_string())
        print(t.drop(columns=["gain_rot"]).mean().sort_values(ascending=False).to_string())
    t.to_csv(RESULTS / f"rxa_{tag}.csv")
    return t


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3])
    else:
        report(sys.argv[2])
