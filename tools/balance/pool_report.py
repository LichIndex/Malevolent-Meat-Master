"""v0.8.6: the comprehensive balance pass over the 60-build pool, summed up.

Reads the pool's rounds (tools/balance/results/) and prints, and writes as CSVs:
  builds    the 60 builds' lab threat (3 seeds) by signature fuel, set and archetype
  affixes   each affix added as a 4th on every gun part (or dropped where carried), each behavior on
            the nozzle, across all 60 builds (pool_aff2): mean gain, builds helped, the best builds
  lanes     every lane swapped into every non-keystone slot of every build (pool_lanes1): how many
            builds' best it is, its mean gain where tried, where it's a must-have or never wanted
  exotics   pool_exotics_<tag>.csv (pool_exotics.py report): own part in its best build vs its band
  keys/sets pool_<kind>_<tag>.csv (pool_items.py report), when they are there

    python3 tools/balance/pool_report.py [tag]      # tag of the exotic/item runs (p083)
"""
from __future__ import annotations

import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pool_builds as P  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
HELP = 0.3
BAND_AFF = (0.6, 1.5)           # an affix's mean gain where it's added (the proposal's band)
BAND_EXO = {1: (0.3, 0.8), 2: (0.5, 1.3), 3: (0.8, 2.0)}


def builds() -> pd.DataFrame:
    b = pd.read_csv(RESULTS / "pool_builds.csv")
    print("== the 60 builds (lab threat, 3 seeds at 60 fps)")
    print("spread: %.2f .. %.2f (median %.2f)" % (b["lab"].min(), b["lab"].max(), b["lab"].median()))
    for col in ("sig", "set", "arch"):
        g = b.groupby(col)["lab"].agg(["mean", "min", "max", "count"]).round(2).sort_values("mean")
        print("\nby %s:\n%s" % (col, g.to_string()))
    return b


def affixes() -> pd.DataFrame:
    g = P._gains("pool_aff2")
    g = g[g["variant"] != "base"]
    g["kind"] = g["variant"].str.split("_").str[0]
    g["item"] = g["variant"].str.split("_", n=1).str[1]
    rows = []
    for item, d in g.groupby("item"):
        add = d[d["kind"].isin(["add", "beh"])]
        drop = d[d["kind"] == "drop"]
        best = add.sort_values("gain", ascending=False).head(3)
        rows.append(dict(item=item, behavior=item in P.BEHAVIORS, added_in=len(add), mean_add=add["gain"].mean(),
                         helped=int((add["gain"] >= HELP).sum()), max_add=add["gain"].max(),
                         carried_by=len(drop), mean_drop_loss=-drop["gain"].mean() if len(drop) else float("nan"),
                         best=", ".join(f"{r.build} {r.gain:+.2f}" for r in best.itertuples())))
    a = pd.DataFrame(rows).sort_values("mean_add", ascending=False)
    a["verdict"] = a["mean_add"].apply(lambda v: "under" if v < BAND_AFF[0] else ("over" if v > BAND_AFF[1] else "in"))
    a.to_csv(RESULTS / "pool_report_affixes.csv", index=False)
    print("\n== affixes and behaviors across the pool (added where not carried)")
    with pd.option_context("display.width", 250, "display.max_colwidth", 90):
        print(a.round(2).to_string(index=False))
    return a


def lanes() -> pd.DataFrame:
    g = P._gains("pool_lanes1")
    g = g[g["variant"].str.startswith("lane_")]
    g["slot"] = g["variant"].str.split("_").str[1]
    g["lane"] = g["variant"].str.split("_", n=2).str[2]
    state = P.load()
    cur = {(bid, slot): lane for bid, s in state["builds"].items() for slot, lane in s["lanes"].items()}
    rows = []
    for (slot, lane), d in g.groupby(["slot", "lane"]):
        wearers = [bid for (bid, sl), ln in cur.items() if sl == slot and ln == lane]
        rows.append(dict(slot=slot, lane=lane, worn_by=len(wearers), tried_in=len(d), mean_swap=d["gain"].mean(),
                         better_in=int((d["gain"] >= HELP).sum()), worse_in=int((d["gain"] <= -HELP).sum()),
                         best=d.sort_values("gain", ascending=False).head(2).apply(lambda r: f"{r['build']} {r['gain']:+.2f}", axis=1).str.cat(sep=", ")))
    t = pd.DataFrame(rows).sort_values(["slot", "worn_by"], ascending=[True, False])
    t.to_csv(RESULTS / "pool_report_lanes.csv", index=False)
    print("\n== lanes (worn_by = pool builds that ended on it; mean_swap = gain swapping it in where it isn't)")
    with pd.option_context("display.width", 250, "display.max_colwidth", 90, "display.max_rows", 100):
        print(t.round(2).to_string(index=False))
    return t


def exotics(tag: str) -> pd.DataFrame | None:
    p = RESULTS / f"pool_exotics_{tag}.csv"
    if not p.exists():
        return None
    b = pd.read_csv(p)
    b["verdict"] = b.apply(lambda r: "under" if r["own"] < BAND_EXO[r["rank"]][0] else ("over" if r["own"] > BAND_EXO[r["rank"]][1] else "in"), axis=1)
    b["dead"] = b["own"] < 0.1
    print("\n== exotics (own part in the best of their pool builds)")
    print(b["verdict"].value_counts().to_dict(), "| own < 0.1 in every build:", int(b["dead"].sum()))
    print(pd.crosstab(b["fuel"], b["verdict"]).to_string())
    print(pd.crosstab(b["slot"], b["verdict"]).to_string())
    return b


def items(kind: str, tag: str) -> pd.DataFrame | None:
    p = RESULTS / f"pool_{kind}_{tag}.csv"
    if not p.exists():
        print(f"\n== {kind}: not yet ({p.name})")
        return None
    d = pd.read_csv(p)
    print(f"\n== {kind}")
    with pd.option_context("display.width", 250, "display.max_colwidth", 90):
        print(d.round(2).to_string(index=False))
    return d


if __name__ == "__main__":
    tag = sys.argv[1] if len(sys.argv) > 1 else "p083"
    builds()
    affixes()
    lanes()
    exotics(tag)
    items("keys", tag)
    items("sets", tag)
