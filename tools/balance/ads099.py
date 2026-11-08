"""v0.9.9: the Showroom's ads from the lab099 runs.

    python3 tools/balance/ads099.py  BASE EXO MUT REPICK REPICK_STATE OUTDIR
        # MUT: a screen, or several (mu,mv: a later one's behaviors replace the earlier's); REPICK: the base run
        # on the re-picked affixes (repick099.py's REPICK_STATE)

Writes into OUTDIR (tools/showroom of the game repo):
  ad_pool_a099.json   {build: {"lab", "upgrade": {"exotic", "gain"}}}   the best exotic (confirmed on 2 seeds)
  ad_mut_m099.json    {build: {behavior: gain}}                         every behavior (the confirmed ones on 2 seeds)
  ad_relab_b099.json  {build: {"lab", "upgrade_gain", "mut_gain", "old"}}
  aff_pick_f099.json  {build: [its three affixes]}                     re-picked where that measured better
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
KEEP = 0.3                       # a re-pick has to measure this much better (3 seeds are about +-0.3)


def main(base: str, exo: str, mut: str, repick: str, repick_state: str, outdir: str) -> None:
    out = Path(outdir)
    st = P.load()["builds"]
    b = X._load(base)
    lab = b.groupby("build")["threat"].mean()
    # survey X4: a build takes its re-picked affixes only where they measured better by more than KEEP (3 seeds)
    rp = X._load(repick).groupby("build")["threat"].mean()
    rps = json.loads(Path(repick_state).read_text())["builds"]
    old = json.loads((RESULTS / "ad_relab_b097.json").read_text())
    ge = X.gains(exo, base)
    # MUT can list several screens (mu,mv,...): a later one's behaviors replace the earlier ones' (a re-screen)
    gm = pd.concat([X.gains(t, base).assign(_o=i) for i, t in enumerate(mut.split(","))])
    gm = gm.sort_values("_o").drop_duplicates(["build", "variant"], keep="last").drop(columns="_o")
    # Backfire's measured gains are the pilot's habit (holding fire into the lockout), not the blast: no ad seeks it
    gm = gm[gm["variant"] != "mut_backfire"]
    pool, muts, relab, affs = {}, {}, {}, {}
    for bid in st:
        picked = bid in rp and float(rp[bid]) - float(lab[bid]) > KEEP
        labn = float(rp[bid]) if picked else float(lab[bid])
        affs[bid] = list(rps[bid]["aff"]) if picked else list(st[bid]["aff"])
        e = ge[(ge["build"] == bid) & (ge["n"] >= 2)].sort_values("gain", ascending=False)
        up = {}
        ug = -9.0
        if not e.empty:
            up = {"exotic": e.iloc[0]["variant"], "gain": round(float(e.iloc[0]["gain"]), 2)}
            ug = float(e.iloc[0]["gain"])
        pool[bid] = {"lab": round(labn, 2), "upgrade": up}
        m = gm[gm["build"] == bid].copy()
        m["beh"] = m["variant"].str.replace("mut_", "", n=1)
        # a behavior confirmed on two seeds counts with its 2-seed mean; the rest with the screen's
        muts[bid] = {r["beh"]: round(float(r["gain"]), 2) for _, r in m.iterrows()}
        conf = m[m["n"] >= 2].sort_values("gain", ascending=False)
        mg = float(conf.iloc[0]["gain"]) if not conf.empty else -9.0
        relab[bid] = {"lab": round(labn, 2), "upgrade_gain": round(ug, 2), "mut_gain": round(mg, 2),
                      "old": float(old.get(bid, {}).get("lab", 0.0)), "repicked": picked}
    (out / "ad_pool_a099.json").write_text(json.dumps(pool, indent=1))
    (out / "ad_mut_m099.json").write_text(json.dumps(muts, indent=1))
    (out / "ad_relab_b099.json").write_text(json.dumps(relab, indent=1))
    (out / "aff_pick_f099.json").write_text(json.dumps(affs, indent=1))
    t = pd.DataFrame({bid: {"arch": st[bid]["arch"], "lab": relab[bid]["lab"], "up": pool[bid]["upgrade"].get("exotic", ""),
                            "up_gain": relab[bid]["upgrade_gain"], "mut": max(muts[bid], key=muts[bid].get) if muts[bid] else "",
                            "mut_gain": relab[bid]["mut_gain"], "aff": ",".join(affs[bid]), "repicked": relab[bid]["repicked"]}
                      for bid in st}).T
    t.to_csv(RESULTS / "ads099.csv")
    for c in ("up_gain", "mut_gain", "lab"):
        t[c] = t[c].astype(float)
    print(t.sort_values("lab").to_string())
    print(t.groupby("arch")[["lab", "up_gain", "mut_gain"]].mean().round(2))
    print(f"overall {t['lab'].mean():.2f}; re-picked {int(t['repicked'].sum())}")


if __name__ == "__main__":
    main(*sys.argv[1:7])
