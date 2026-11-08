"""v0.9.9: the Showroom's ads from the lab099 runs.

    python3 tools/balance/ads099.py  BASE EXO MUT AFF AFFDROP OUTDIR      # MUT: a screen, or several (mu,mv)

Writes into OUTDIR (tools/showroom of the game repo):
  ad_pool_a099.json   {build: {"lab", "upgrade": {"exotic", "gain"}}}   the best exotic (confirmed on 2 seeds)
  ad_mut_m099.json    {build: {behavior: gain}}                         every behavior (the confirmed ones on 2 seeds)
  ad_relab_b099.json  {build: {"lab", "upgrade_gain", "mut_gain", "old"}}
  aff_pick_f099.json  {build: [three affixes worth hunting]}            by what each adds (or costs to lose)
and prints the upgrade and behavior tables for the report.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lab099 as X  # noqa: E402
import pool_builds as P  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"


def main(base: str, exo: str, mut: str, aff: str, affdrop: str, outdir: str) -> None:
    out = Path(outdir)
    st = P.load()["builds"]
    b = X._load(base)
    lab = b.groupby("build")["threat"].mean()
    old = json.loads((RESULTS / "ad_relab_b097.json").read_text())
    ge = X.gains(exo, base)
    # MUT can list several screens (mu,mv,...): a later one's behaviors replace the earlier ones' (a re-screen)
    gm = pd.concat([X.gains(t, base).assign(_o=i) for i, t in enumerate(mut.split(","))])
    gm = gm.sort_values("_o").drop_duplicates(["build", "variant"], keep="last").drop(columns="_o")
    ga = X.gains(aff, base, seeds=(601,))
    gd = X.gains(affdrop, base, seeds=(601,))
    pool, muts, relab, affs = {}, {}, {}, {}
    for bid in st:
        e = ge[(ge["build"] == bid) & (ge["n"] >= 2)].sort_values("gain", ascending=False)
        up = {}
        ug = -9.0
        if not e.empty:
            up = {"exotic": e.iloc[0]["variant"], "gain": round(float(e.iloc[0]["gain"]), 2)}
            ug = float(e.iloc[0]["gain"])
        pool[bid] = {"lab": round(float(lab[bid]), 2), "upgrade": up}
        m = gm[gm["build"] == bid].copy()
        m["beh"] = m["variant"].str.replace("mut_", "", n=1)
        # a behavior confirmed on two seeds counts with its 2-seed mean; the rest with the screen's
        muts[bid] = {r["beh"]: round(float(r["gain"]), 2) for _, r in m.iterrows()}
        conf = m[m["n"] >= 2].sort_values("gain", ascending=False)
        mg = float(conf.iloc[0]["gain"]) if not conf.empty else -9.0
        relab[bid] = {"lab": round(float(lab[bid]), 2), "upgrade_gain": round(ug, 2), "mut_gain": round(mg, 2),
                      "old": float(old.get(bid, {}).get("lab", 0.0))}
        # affixes worth hunting: what each adds as a 4th (the others) or costs to lose (its own three)
        val = {}
        for _, r in ga[ga["build"] == bid].iterrows():
            val[r["variant"].replace("aff_", "", 1)] = float(r["gain"])
        for _, r in gd[gd["build"] == bid].iterrows():
            val[r["variant"].replace("drop_", "", 1)] = -float(r["gain"])
        affs[bid] = [a for a, _ in sorted(val.items(), key=lambda kv: -kv[1])[:3]] or st[bid]["aff"]
    (out / "ad_pool_a099.json").write_text(json.dumps(pool, indent=1))
    (out / "ad_mut_m099.json").write_text(json.dumps(muts, indent=1))
    (out / "ad_relab_b099.json").write_text(json.dumps(relab, indent=1))
    (out / "aff_pick_f099.json").write_text(json.dumps(affs, indent=1))
    t = pd.DataFrame({bid: {"arch": st[bid]["arch"], "lab": relab[bid]["lab"], "up": pool[bid]["upgrade"].get("exotic", ""),
                            "up_gain": relab[bid]["upgrade_gain"], "mut": max(muts[bid], key=muts[bid].get) if muts[bid] else "",
                            "mut_gain": relab[bid]["mut_gain"], "aff": ",".join(affs[bid])} for bid in st}).T
    t.to_csv(RESULTS / "ads099.csv")
    for c in ("up_gain", "mut_gain", "lab"):
        t[c] = t[c].astype(float)
    print(t.sort_values("lab").to_string())
    print(t.groupby("arch")[["lab", "up_gain", "mut_gain"]].mean().round(2))
    best = gm.copy()
    best["beh"] = best["variant"].str.replace("mut_", "", n=1)
    best["arch"] = best["build"].map(lambda x: st[x]["arch"])
    print(best.pivot_table(index="arch", columns="beh", values="gain", aggfunc="mean").round(2).to_string())


if __name__ == "__main__":
    main(*sys.argv[1:7])
