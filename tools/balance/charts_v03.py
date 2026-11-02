"""Charts for BALANCE_REPORT.md (v0.3): every effect's strength in v0.2 and
v0.3 against its budget, from results/v02/effects.csv and results/effects.csv.

    python3 tools/balance/charts_v03.py
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

R = Path(__file__).resolve().parent / "results"
OLD, NEW = pd.read_csv(R / "v02" / "effects.csv"), pd.read_csv(R / "effects.csv")
ROWS = [  # (group, label, category, effect)
    ("Behavior (one roll)", "Spreading", "behavior", "spread"),
    ("Behavior (one roll)", "Toxic", "behavior", "toxic"),
    ("Behavior (one roll)", "Volatile", "behavior", "volatile"),
    ("Behavior (one roll)", "Chilling", "behavior", "chill"),
    ("Two behaviors", "Spreading + Toxic", "behavior combo", "spread+toxic"),
    ("Two behaviors", "Spreading + Volatile", "behavior combo", "spread+volatile"),
    ("Two behaviors", "Toxic + Volatile", "behavior combo", "toxic+volatile"),
    ("Set, 4 pieces", "Foundry Rig", "set 4pc", "foundry 4pc"),
    ("Set, 4 pieces", "Grease Fire", "set 4pc", "grease 4pc"),
    ("Set, 4 pieces", "Glacier Works", "set 4pc", "glacier 4pc"),
    ("Set, 4 pieces", "Hellmouth", "set 4pc", "hellmouth 4pc"),
    ("Set, 4 pieces", "Tesla Coilworks", "set 4pc", "tesla 4pc"),
    ("Set, 3 pieces", "Grease Fire", "set 3pc", "grease 3pc"),
    ("Set, 3 pieces", "Glacier Works", "set 3pc", "glacier 3pc"),
    ("Nozzle vs Fan Spreader", "Pinhole Jet", "nozzle", "nozzle_pinhole"),
    ("Nozzle vs Fan Spreader", "Rusty Bell", "nozzle", "nozzle_bell"),
    ("Nozzle vs Fan Spreader", "Leaf Blower Horn", "nozzle", "nozzle_blower"),
    ("Nozzle vs Fan Spreader", "Shower Rose", "nozzle", "nozzle_shower"),
    ("Affix (per roll)", "Greasy", "affix", "greasy"),
]
BUDGET = {"behavior": (1.25, 2.0), "behavior combo": (1.5, 3.0), "set 4pc": (1.6, 3.0), "set 3pc": (1.25, 1.8),
          "nozzle": (0.85, 1.25), "affix": (1.05, 1.2)}


def stat(df, cat, eff):
    g = df[(df["category"] == cat) & (df["effect"] == eff)]["score"]
    return (g.min(), g.median(), g.max()) if len(g) else (np.nan,) * 3


fig, ax = plt.subplots(figsize=(9, 8.6), dpi=130)
y, ticks, labels, prev = 0.0, [], [], None
for grp, lab, cat, eff in ROWS:
    if grp != prev:
        y -= 0.9
        ax.text(0.27, y, grp, fontsize=9, fontweight="bold", color="#555", va="center")
        y -= 0.8
        prev = grp
    lo, hi = BUDGET[cat]
    ax.add_patch(plt.Rectangle((lo, y - 0.32), hi - lo, 0.64, color="#d8d8d8", zorder=0, lw=0))
    o, n = stat(OLD, cat, eff), stat(NEW, cat, eff)
    ax.plot([o[0], o[2]], [y, y], color="#b0b0b0", lw=1.6, zorder=1)
    ax.plot([n[0], n[2]], [y, y], color="#d0582a", lw=2.2, zorder=2)
    ax.scatter([o[1]], [y], s=34, color="white", edgecolor="#8a8a8a", lw=1.4, zorder=3)
    ax.scatter([n[1]], [y], s=40, color="#d0582a", zorder=4)
    ax.text(300, y, f"×{n[1]:.1f}", fontsize=8.5, va="center", ha="right", color="#d0582a", fontweight="bold")
    ticks.append(y)
    labels.append(lab)
    y -= 1.0
ax.set_xscale("log", base=2)
ax.set_xlim(0.25, 340)
ax.set_xticks([0.25, 0.5, 1, 2, 4, 8, 16, 32, 64, 128])
ax.set_xticklabels(["×¼", "×½", "×1", "×2", "×4", "×8", "×16", "×32", "×64", "×128"], fontsize=8)
ax.set_yticks(ticks)
ax.set_yticklabels(labels, fontsize=8.5)
ax.axvline(1, color="#888", lw=0.8, zorder=0)
ax.grid(axis="x", color="#eee", zorder=0)
for s in ("top", "right", "left"):
    ax.spines[s].set_visible(False)
ax.tick_params(axis="y", length=0)
ax.set_title("The outliers came down from ×8–130 to ×1.6–2.9 (right column: v0.3)", loc="left", fontsize=11, fontweight="bold")
ax.scatter([], [], s=34, color="white", edgecolor="#8a8a8a", lw=1.4, label="v0.2 (median; line = range over fuels)")
ax.scatter([], [], s=40, color="#d0582a", label="v0.3, final build")
ax.add_patch(plt.Rectangle((0, 0), 0, 0, color="#d8d8d8", label="budget"))
ax.legend(loc="lower right", bbox_to_anchor=(0.93, 0.0), fontsize=8, frameon=False)
ax.set_xlabel("equivalent damage on the reference build (log scale)", fontsize=8.5)
fig.tight_layout()
out = R / "charts" / "effects_v02_v03.png"
fig.savefig(out)
print("wrote", out)
plt.close(fig)

# Long play: every career's best threat over game hours, v0.2 beside v0.3 (first 15 runs).
CAREERS = {"v0.2": pd.read_csv(R / "careers_v02.csv"), "v0.3": pd.read_csv(R / "careers.csv")}
fig, axes = plt.subplots(1, 2, figsize=(10, 4.4), dpi=130, sharey=True)
for ax, (name, c) in zip(axes, CAREERS.items()):
    c = c[c["run"] <= 15]
    hit = 0
    for _, g in c.groupby(["strategy", "seed"]):
        g = g.sort_values("run")
        hit += g["best_threat"].max() >= 20
        ax.plot(g["hours"], g["best_threat"], color="#d0582a" if name == "v0.3" else "#9a9a9a", lw=1.2, alpha=0.75)
    n = c.groupby(["strategy", "seed"]).ngroups
    ax.axhline(20, color="#666", lw=0.8, ls="--")
    ax.set_title(f"{name}: {hit} of {n} careers reached threat 20", loc="left", fontsize=10, fontweight="bold")
    ax.set_xlabel("game hours (runs + 4 min in the Smokehouse each)", fontsize=8.5)
    ax.grid(axis="y", color="#eee")
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    ax.tick_params(labelsize=8)
axes[0].set_ylabel("best threat reached", fontsize=8.5)
fig.tight_layout()
out = R / "charts" / "careers_v02_v03.png"
fig.savefig(out)
print("wrote", out)
