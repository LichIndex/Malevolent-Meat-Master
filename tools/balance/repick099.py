"""v0.9.9 (survey X4): re-pick each Showroom build's three affixes from the affix screens.

    python3 tools/balance/repick099.py AFF AFFDROP [AFF_RESCREEN] OUT_STATE
        # AFF: every affix the build doesn't carry, as a 4th (lab099 aff); AFFDROP: each of its own three
        # taken off (lab099 affdrop); AFF_RESCREEN: re-screens of some affixes that replace AFF's rows
        # (an,ac: the pooled conditional affixes, Catalytic at a third)

Ranks each affix by what it adds as a 4th, or costs to lose, and keeps the top three. Writes a copy of
results/pool_state.json with the new picks (run the base on it with POOL_STATE=OUT_STATE to measure).
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lab099 as X  # noqa: E402
import pool_builds as P  # noqa: E402


def picks(aff: str, drop: str, rescreen: str = "") -> dict:
    st = P.load()["builds"]
    ga = X.gains(aff, "f1", seeds=(601,))
    for t in [x for x in rescreen.split(",") if x]:     # re-screens, in order (an,ac)
        gn = X.gains(t, "f1", seeds=(601,))
        ga = pd.concat([ga[~ga["variant"].isin(gn["variant"].unique())], gn])
    gd = X.gains(drop, "f1", seeds=(601,))
    out = {}
    for bid in st:
        val = {}
        for _, r in ga[ga["build"] == bid].iterrows():
            val[r["variant"].replace("aff_", "", 1)] = float(r["gain"])
        for _, r in gd[gd["build"] == bid].iterrows():
            val[r["variant"].replace("drop_", "", 1)] = -float(r["gain"])
        out[bid] = [a for a, _ in sorted(val.items(), key=lambda kv: -kv[1])[:3]] or st[bid]["aff"]
    return out


def main(aff: str, drop: str, *rest: str) -> None:
    rescreen, out = (rest[0], rest[1]) if len(rest) == 2 else ("", rest[0])
    state = P.load()
    pk = picks(aff, drop, rescreen)
    n = 0
    for bid, b in state["builds"].items():
        if set(pk[bid]) != set(b["aff"]):
            n += 1
        b["aff"] = pk[bid]
    Path(out).write_text(json.dumps(state, indent=1))
    print(f"{n} of {len(pk)} builds re-picked -> {out}")


if __name__ == "__main__":
    main(*sys.argv[1:])
