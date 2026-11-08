"""v0.9.9: what an exotic and the best behavior add, by style, against the I4 target.

    python3 tools/balance/upgrades099.py BASE EXO MUT[,MUT2,...]

Each build's best exotic and best behavior among the ones confirmed on two seeds (601 and 602, paired
with the base). A later MUT screen's behaviors replace an earlier one's (a re-screen).
Target (I4): each adds +0.5 to +2.0 in every style, and no style gains more than 1.5 times another.
"""
from __future__ import annotations

import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lab099 as X  # noqa: E402
import pool_builds as P  # noqa: E402


def best(g: pd.DataFrame, st: dict) -> pd.DataFrame:
    c = g[g["n"] >= 2].sort_values("gain", ascending=False).groupby("build").head(1).copy()
    c["arch"] = c["build"].map(lambda b: st[b]["arch"])
    return c


def muts(tags: str, base: str) -> pd.DataFrame:
    gm = pd.concat([X.gains(t, base).assign(_o=i) for i, t in enumerate(tags.split(","))])
    return gm.sort_values("_o").drop_duplicates(["build", "variant"], keep="last").drop(columns="_o")


def table(c: pd.DataFrame, what: str) -> pd.DataFrame:
    t = c.groupby("arch")["gain"].agg(["mean", "min", "max"]).round(2)
    t.columns = [f"{what} mean", f"{what} min", f"{what} max"]
    return t


def main(base: str, exo: str, mut: str) -> None:
    st = P.load()["builds"]
    e = best(X.gains(exo, base), st)
    m = best(muts(mut, base), st)
    t = table(e, "exotic").join(table(m, "behavior"))
    print(t.to_string())
    for what, c in (("exotic", e), ("behavior", m)):
        a = c.groupby("arch")["gain"].mean()
        print(f"{what}: overall {c['gain'].mean():.2f}; styles {a.min():.2f} to {a.max():.2f} (x{a.max() / a.min():.2f});"
              f" builds under +0.5: {int((c['gain'] < 0.5).sum())}, over +2.0: {int((c['gain'] > 2.0).sum())}")
    print(m["variant"].value_counts().to_string())


if __name__ == "__main__":
    main(*sys.argv[1:4])
