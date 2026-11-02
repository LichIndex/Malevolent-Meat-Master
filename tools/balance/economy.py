"""Economy check for long-play careers: where the Energy Sprinkles came from,
how fast careers reach each threat milestone, and how the meat pipeline
(raw cuts -> sauce -> smoker -> truck counter) keeps up.

    python3 tools/balance/economy.py results/careers.csv [results/careers_v02.csv]

The first file is the career run to check; the optional second one is shown
side by side as the reference (milestone hours only).

Income sources: truck sales of cooked meat (stats.sales_cash), the shoggoth
(raw meat at a discount), long-haired cats. meat_share = truck sales / everything
earned (spent + still in the bank), so it also works for old careers. Scrapping parts gives materials
only since v0.3, so it is not a money source. Careers recorded before v0.3
don't have the per-source columns; for those only truck sales are known.
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
import pandas as pd

MILESTONES = (10, 15, 20, 25)


def load(path: str) -> pd.DataFrame:
    d = pd.read_csv(path)
    for col in ("cat_cash", "shoggoth_cash", "cuts_sold", "run_cuts", "cooked_stock", "smoker_cap", "counter", "kitchen"):
        if col not in d.columns:
            d[col] = np.nan
    d["spent"] = d[["spent_gear", "spent_stills", "spent_upgrades", "spent_kitchen"]].sum(axis=1)
    return d.sort_values(["strategy", "seed", "run"])


def per_career(d: pd.DataFrame) -> pd.DataFrame:
    rows = []
    for (strat, seed), g in d.groupby(["strategy", "seed"]):
        last = g.iloc[-1]
        sales = float(last["sales_cash"])
        cats = float(last["cat_cash"]) if not np.isnan(last["cat_cash"]) else np.nan
        shog = float(last["shoggoth_cash"]) if not np.isnan(last["shoggoth_cash"]) else np.nan
        income = sales + (0 if np.isnan(cats) else cats) + (0 if np.isnan(shog) else shog)
        r = {"strategy": strat, "seed": seed, "runs": int(last["run"]), "hours": float(last["hours"]),
             "best": int(g["best_threat"].max()), "deaths": int((g["end"] == "dead").sum()),
             "income": income,
             # everything earned = everything spent + what's left in the bank; for pre-v0.3 careers
             # the gap between this and truck sales was mostly scrapped salvage
             "earned": float(last["spent"]) + float(last["cash"]),
             "meat_share": sales / (float(last["spent"]) + float(last["cash"])) if float(last["spent"]) + float(last["cash"]) > 0 else np.nan,
             "cats_share": (cats / income) if income > 0 and not np.isnan(cats) else np.nan,
             "shoggoth_share": (shog / income) if income > 0 and not np.isnan(shog) else np.nan,
             "spent": float(last["spent"]), "bank": float(last["cash"]),
             "cuts_sold": last["cuts_sold"], "smoker_cap": last["smoker_cap"], "counter": last["counter"]}
        for m in MILESTONES:
            hit = g[g["best_threat"] >= m]
            r[f"h{m}"] = float(hit["hours"].iloc[0]) if len(hit) else np.nan
        rows.append(r)
    return pd.DataFrame(rows)


def pipeline(d: pd.DataFrame) -> pd.DataFrame:
    """Median per run index: raw cuts collected, cooked stock waiting, smoker size, sales per run."""
    d = d.copy()
    d["sales_run"] = d.groupby(["strategy", "seed"])["sales_cash"].diff().fillna(d["sales_cash"])
    d["spent_run"] = d.groupby(["strategy", "seed"])["spent"].diff().fillna(d["spent"])
    cols = ["hours", "threat", "best_threat", "run_cuts", "smoker_cap", "cooked_stock", "sales_run", "spent_run", "cash"]
    return d.groupby("run")[cols].median()


def main(argv):
    d = load(argv[1])
    pc = per_career(d)
    pd.set_option("display.width", 200)
    print("Per career:")
    print(pc.to_string(index=False, float_format=lambda v: f"{v:.2f}"))
    print("\nMedians: income share meat %.0f%%, cats %.0f%%, shoggoth %.0f%%" % (
        100 * pc["meat_share"].median(), 100 * pc["cats_share"].median(), 100 * pc["shoggoth_share"].median()))
    ms = {f"h{m}": pc[f"h{m}"].median() for m in MILESTONES}
    reach = {f"h{m}": int(pc[f"h{m}"].notna().sum()) for m in MILESTONES}
    print("Milestone hours (median of careers that got there):", {k: round(v, 2) for k, v in ms.items()},
          "reached by", reach, "of", len(pc))
    if len(argv) > 2:
        ref = per_career(load(argv[2]))
        print("Reference:", {f"h{m}": round(ref[f"h{m}"].median(), 2) for m in MILESTONES},
              "reached by", {f"h{m}": int(ref[f"h{m}"].notna().sum()) for m in MILESTONES}, "of", len(ref))
    print("\nPipeline by run (medians):")
    print(pipeline(d).to_string(float_format=lambda v: f"{v:.1f}"))


if __name__ == "__main__":
    main(sys.argv)
