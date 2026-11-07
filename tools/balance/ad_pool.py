"""v0.9.0 prep: the Showroom's 60 ads are the 60 pool builds. Under the v0.8.9 balance this works
out each one's lab number (threat held at its home map from a start at 20, every part T4 Malevolent,
affixes at 90% of their range; mean of seeds 601-603 at 30 fps) and its exotic upgrade: the best of
its 3 strongest exotics in the p083 screen (gun slots only, not its keystone's slot), re-run on seeds
601 and 602 with the adopted changes.

    python3 tools/balance/ad_pool.py run proposals/adopted_v089.json tag
    python3 tools/balance/ad_pool.py report tag          # -> results/ad_pool_<tag>.json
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
GUN = {"line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"}
CONFIRM = "c089b"          # the pool under the adopted changes, seeds 601 and 602


def candidates(state: dict, n: int = 3) -> dict:
    allg = pd.read_csv(RESULTS / "pool_exotics_p083_all.csv")
    out = {}
    for bid, raw in state["builds"].items():
        key_slot = (raw.get("key") or ["", ""])[0]
        g = allg[(allg["build"] == bid) & (allg["how"] == "slot")].copy()
        g["slot"] = g["exotic"].str.split("_").str[2]
        g = g[g["slot"].isin(GUN) & (g["slot"] != key_slot)]
        out[bid] = g.sort_values("gain", ascending=False).head(n)["exotic"].tolist()
    return out


def run(prop_path: str, tag: str) -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    full = P.load()
    state = full["builds"]
    with R._AffixRanges(prop):
        var, _ = X.plan(full)
        bases = {bid: B.build_kit(X._spec(raw)) for bid, raw in state.items()}
    cands = candidates(full)
    jobs = []
    for bid, raw in state.items():
        j = job(f"{tag}_{bid}__base_603", bases[bid], 603, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT,
                upgrades={"workbench": 8}, tags={"build": bid, "variant": "base"})
        j["overrides"] = prop
        jobs.append(j)
        for ex in cands[bid]:
            k = var.get((bid, ex, "slot"))
            if k is None:
                continue
            for s in (601, 602):
                j = job(f"{tag}_{bid}__{ex}_{s}", k, s, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": ex})
                j["overrides"] = prop
                jobs.append(j)
    print(f"{tag} ad pool: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"ad_pool_{tag}"), RESULTS / f"ad_pool_{tag}_runs.csv")


def report(tag: str) -> dict:
    d = pd.read_csv(RESULTS / f"ad_pool_{tag}_runs.csv")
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
        b603 = float(g[g["variant"] == "base"]["threat"].mean())
        lab = (float(after[(bid, "601")]) + float(after[(bid, "602")]) + b603) / 3.0
        best, gain = "", -99.0
        for ex, e in g[g["variant"] != "base"].groupby("variant"):
            gg = sum(float(r["threat"]) - float(after[(bid, str(r["seed"]))]) for _, r in e.iterrows()) / len(e)
            if gg > gain:
                best, gain = ex, gg
        out[bid] = {"lab": round(lab, 2), "upgrade": {"exotic": best, "gain": round(gain, 2)} if best else {}}
    (RESULTS / f"ad_pool_{tag}.json").write_text(json.dumps(out, indent=1))
    df = pd.DataFrame([(k, v["lab"], v["upgrade"].get("exotic", ""), v["upgrade"].get("gain", 0.0)) for k, v in out.items()],
                      columns=["build", "lab", "upgrade", "gain"]).sort_values("lab", ascending=False)
    with pd.option_context("display.width", 160, "display.max_rows", 80):
        print(df.to_string(index=False))
    return out


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3])
    else:
        report(sys.argv[2])
