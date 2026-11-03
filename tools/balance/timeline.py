"""v0.6: career milestones from the long-play bots, in hours at the controls.

    python3 tools/balance/timeline.py results/careers_v06.csv [results/other.csv ...]

Milestones (first run that ends with it true), play hours (runs + hub time,
without the offline breaks between sessions):

  t6 / t12 / t18 / t22   best threat reached 6, 12, 18, 22
  T4 kit                 every equipped gun slot and every mounted tank's mod is T4
  top tier               T4 kit AND best threat 22 (the user's "highest tier of gear":
                         a full T4 kit and the 22+ maps open)
  75%                    top tier, every slot Mutated or better and all but two Malevolent
                         (the lab measured that kit at 70-79% of the ideal's power)
  optimized (90%)        top tier and every slot Malevolent (81-91% of the ideal with
                         average affix rolls; Optimize / Recalibrate close the rest)
  farm                   optimized minus top tier: hours to assemble it once the T4 kit is in hand
  from 22                optimized minus t22: hours of 22+ play to assemble it (the farm phase as
                         the brief puts it; a career that upgrades on the way up spends part of it
                         before its T4 kit is complete)
"""
from __future__ import annotations

import sys

import pandas as pd


def milestones(g: pd.DataFrame) -> dict:
    g = g.sort_values("run")
    out = {}

    def first(mask):
        hit = g[mask]
        return float(hit["play_h"].iloc[0]) if len(hit) else float("nan")
    for t in (6, 12, 18, 22):
        out[f"t{t}"] = first(g["best_threat"] >= t)
    full = g["t4_slots"] >= g["kit_slots"]
    out["T4 kit"] = first(full)
    top = full & (g["best_threat"] >= 22)
    out["top tier"] = first(top)
    opt75 = top & (g["mut_slots"] >= g["kit_slots"]) & (g["mal_slots"] >= g["kit_slots"] - 2)
    out["75%"] = first(opt75)
    opt = top & (g["mal_slots"] >= g["kit_slots"])
    out["optimized"] = first(opt)
    out["farm"] = out["optimized"] - out["top tier"]
    out["from 22"] = out["optimized"] - out["t22"]
    out["best"] = int(g["best_threat"].max())
    out["runs"] = int(g["run"].max())
    out["hours"] = float(g["play_h"].max())
    return out


def table(path: str) -> pd.DataFrame:
    d = pd.read_csv(path)
    rows = {}
    for (s, seed), g in d.groupby(["strategy", "seed"]):
        rows[f"{s}#{seed}"] = milestones(g)
    t = pd.DataFrame(rows).T
    return t


def main(argv):
    for p in argv[1:]:
        t = table(p)
        print(f"== {p}")
        print(t.round(2).to_string())
        med = t.median(numeric_only=True)
        print("median:", {k: round(float(v), 2) for k, v in med.items()})
        for k in ("t22", "top tier"):
            col = t[k].dropna()
            if len(col):
                print(f"  {k}: fastest {col.min():.2f} h, median {col.median():.2f} h, slowest {col.max():.2f} h,"
                      f" median/fastest x{col.median() / col.min():.2f}, reached by {len(col)}/{len(t)}")


if __name__ == "__main__":
    main(sys.argv)
