"""v0.9.24 (the parts): the exotic round. Every state build tries the one exotic of each of its fuels in
every gun slot but the keystone's (ExoticDB.KEEP_RANK ranks), seeds 601-602, against its base; the best
gain of 0.1 or more is the ad's exotic upgrade.
    python3 tools/balance/exo0924.py run TAG
    python3 tools/balance/exo0924.py report TAG      # -> results/exo0924_TAG.json {build: {exotic, slot, gain}}
"""
from __future__ import annotations
import json
import sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import confirm0924 as C  # noqa: E402
import pool_builds as P  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = (601, 602)
SLOTS = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
KEEP_RANK = {"line": 3, "nozzle": 3, "chassis": 3, "pump": 2, "igniter": 3, "filter": 2, "shroud": 1}
WORD = {"fuel_lard": "lard", "fuel_napalm": "napalm", "fuel_thermite": "thermite", "fuel_ion": "ion", "fuel_hooch": "hooch", "fuel_rad": "rad", "fuel_fryer": "fryer"}


def exo_kit(spec: dict, slot: str, exo: str) -> dict:
    old = dict(B.QAFFIXES)
    B.QAFFIXES[4] = max(3, len(spec["aff"]))
    try:
        return B.build_kit(spec, swap={slot: exo})
    finally:
        B.QAFFIXES.clear()
        B.QAFFIXES.update(old)


def run(tag: str) -> None:
    L.FPS = "30"
    jobs = []
    for bid, spec in C.specs().items():
        key_slot = spec["key"][0] if spec["key"] else ""
        vs = {"base": P.kit(spec)}
        for f in spec["fuels"]:
            for slot in SLOTS:
                if slot == key_slot:
                    continue
                exo = f"exo_{WORD[f]}_{slot}_{KEEP_RANK[slot]}"
                vs[exo] = exo_kit(spec, slot, exo)
        for name, kit in vs.items():
            for s in SEEDS:
                jobs.append(job(f"{tag}_{bid}__{name}_{s}", kit, s, dest=spec["dest"], cap=C.X.CAP, start_threat=B.START_THREAT,
                                upgrades={"workbench": 8}, tags={"build": bid, "variant": name}))
    print(f"{tag}: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"exo0924_{tag}"), RESULTS / f"exo0924_{tag}_runs.csv")


def report(tag: str) -> dict:
    d = pd.read_csv(RESULTS / f"exo0924_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    out = {}
    rows = []
    for bid, g in d.groupby("build"):
        base = g[g["variant"] == "base"].set_index("seed")["threat"]
        best = None
        for v, e in g[g["variant"] != "base"].groupby("variant"):
            gain = sum(float(r["threat"]) - float(base[str(r["seed"])]) for _, r in e.iterrows()) / len(e)
            rows.append((bid, v, round(gain, 2)))
            if best is None or gain > best[1]:
                best = (v, gain)
        if best and best[1] >= 0.1:
            out[bid] = {"exotic": best[0], "slot": best[0].split("_")[2], "gain": round(best[1], 2)}
        else:
            out[bid] = {"exotic": "", "slot": "", "gain": round(best[1], 2) if best else 0.0}
    (RESULTS / f"exo0924_{tag}.json").write_text(json.dumps(out, indent=1))
    df = pd.DataFrame(rows, columns=["build", "exotic", "gain"])
    with pd.option_context("display.width", 200, "display.max_rows", 100):
        picks = pd.DataFrame(out).T
        print(picks.to_string())
        g = picks["gain"].astype(float)
        print("\nbest exotic gain: mean %.2f min %.2f max %.2f; %d of %d builds keep one" % (g.mean(), g.min(), g.max(), int((picks["exotic"] != "").sum()), len(picks)))
        print("\nby exotic (mean gain where tried):")
        print(df.groupby("exotic")["gain"].agg(["mean", "max", "count"]).round(2).sort_values("mean", ascending=False).to_string())
    return out


if __name__ == "__main__":
    (run if sys.argv[1] == "run" else report)(sys.argv[2])
