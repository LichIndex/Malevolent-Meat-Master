"""v0.9.9: a Showroom relab against the targets set in the balance-intent survey.

    python3 tools/balance/targets099.py RUNS_CSV [OLD_RUNS_CSV]

Targets: overall average about 25 (+-0.5); every style within 0.75 of the overall; no build more
than 2 under or 3.5 over it; a keystone build within 1 of the no-keystone average.
"""
from __future__ import annotations

import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pool_builds as P  # noqa: E402

TARGET = 25.0


def table(path: str) -> pd.DataFrame:
    d = pd.read_csv(path)
    tag = d["id"].iloc[0].split("_")[0]
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d = d[d["variant"] == "base"]
    agg = {"threat": ("threat", "mean"), "uptime": ("uptime", "mean"), "cooling": ("cooling", "mean"), "dry": ("dry", "mean")}
    if "max_hold" in d:
        agg["max_hold"] = ("max_hold", "max")
    g = d.groupby("build").agg(**agg)
    st = P.load()["builds"]
    g["arch"] = [st[b]["arch"] for b in g.index]
    g["set"] = [st[b]["set"] for b in g.index]
    g["key"] = [(st[b]["key"][1] if st[b]["key"] and st[b]["key"][0] != "tankmod" else "-") for b in g.index]
    g["sig"] = [st[b]["fuels"][0].replace("fuel_", "") for b in g.index]
    return g


def report(path: str, old: str = "") -> None:
    g = table(path)
    o = table(old) if old else None
    ov = g["threat"].mean()
    print(f"overall {ov:.2f} (target {TARGET} +-0.5){'' if o is None else f'  was {o.threat.mean():.2f}'}")
    for col in ("arch", "key", "sig", "set"):
        a = g.groupby(col)["threat"].agg(["mean", "min", "max", "size"]).round(2)
        if o is not None:
            a["was"] = o.groupby(col)["threat"].mean().round(2)
        if col == "arch":
            a["off"] = (a["mean"] - ov).round(2)
            a["ok"] = a["off"].abs() <= 0.75
        if col == "key":
            none = a.loc["-", "mean"] if "-" in a.index else ov
            a["vs_none"] = (a["mean"] - none).round(2)
        print(a.sort_values("mean").to_string())
        print()
    lo, hi = ov - 2.0, ov + 3.5
    out = g[(g["threat"] < lo) | (g["threat"] > hi)].sort_values("threat")
    print(f"builds outside {lo:.1f}-{hi:.1f}: {len(out)}")
    print(out[["arch", "set", "key", "threat"] + (["max_hold"] if "max_hold" in g else [])].round(2).to_string())
    if "max_hold" in g:
        print(f"\nlongest hold: {g['max_hold'].max():.1f} s ({g['max_hold'].idxmax()})")


if __name__ == "__main__":
    report(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "")
