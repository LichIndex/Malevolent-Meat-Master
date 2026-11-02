"""Charts and tables for BALANCE_REPORT.md, built from tools/balance/results/.

    python3 tools/balance/report.py

Writes results/charts/*.png and results/report_data.json (every number the
report quotes). The prose in BALANCE_REPORT.md is written by hand from these.
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import analyze as A  # noqa: E402

CHARTS = A.RESULTS / "charts"
# the dataviz reference palette (light mode), fixed order
SERIES = ["#2a78d6", "#eb6834", "#1baf7a", "#eda100", "#e87ba4", "#008300", "#6250d6", "#e34948"]
INK, INK2, GRID, SURFACE = "#0b0b0b", "#52514e", "#e4e3df", "#fcfcfb"
FLAG_COLORS = {"STRONG": "#e34948", "WEAK": "#2a78d6", "NO EFFECT": "#8f8d87", "": "#b9b7b0"}


def _style(ax, title):
    ax.set_facecolor(SURFACE)
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    for s in ("left", "bottom"):
        ax.spines[s].set_color(GRID)
    ax.tick_params(colors=INK2, labelsize=9)
    ax.grid(axis="x", color=GRID, linewidth=0.8)
    ax.set_axisbelow(True)
    ax.set_title(title, loc="left", color=INK, fontsize=12, fontweight="bold", pad=10)


def effects_chart(et: pd.DataFrame, path: Path):
    order = ["affix", "affix (3 tanks)", "behavior", "behavior (3 tanks)", "behavior combo", "set 2pc", "set 3pc",
             "set 4pc", "nozzle", "attach", "part"]
    et = et[et["category"].isin(order)].copy()
    et["category"] = pd.Categorical(et["category"], order)
    et = et.sort_values(["category", "score"], ascending=[False, True])
    fig, ax = plt.subplots(figsize=(9, max(6, 0.19 * len(et))), dpi=130)
    fig.patch.set_facecolor(SURFACE)
    y = np.arange(len(et))
    cols = [FLAG_COLORS.get(f, FLAG_COLORS[""]) for f in et["flag"]]
    ax.barh(y, np.log2(et["score"].clip(lower=0.05)), color=cols, height=0.7)
    ax.set_ylim(-1, len(et))
    ax.set_yticks(y)
    ax.set_yticklabels([t.replace("fuel_", "") for t in et["test"]], fontsize=6.5, color=INK2)
    ax.axvline(0, color=INK2, linewidth=0.8)
    ticks = [-2, -1, 0, 1, 2, 3, 4, 6, 8]
    ax.set_xticks(ticks)
    ax.set_xticklabels([f"x{2 ** t:g}" for t in ticks])
    ax.set_xlabel("equivalent damage multiplier (per roll for affixes)", color=INK2, fontsize=9)
    _style(ax, "Every effect alone on the reference build")
    handles = [plt.Rectangle((0, 0), 1, 1, color=FLAG_COLORS[k]) for k in ("STRONG", "WEAK", "NO EFFECT", "")]
    ax.legend(handles, ["too strong", "too weak", "no effect", "in band"], loc="lower right", fontsize=8, frameon=False)
    fig.tight_layout()
    fig.savefig(path)
    plt.close(fig)


def sample_chart(d: pd.DataFrame, path: Path, label_ids: list[str]):
    fig, ax = plt.subplots(figsize=(7, 6), dpi=130)
    fig.patch.set_facecolor(SURFACE)
    spread = d["beh_spread"] == 1
    ax.scatter(d.loc[~spread, "pred"], d.loc[~spread, "threat"], s=18, color=SERIES[0], label="no Spreading", alpha=0.8,
               edgecolors=SURFACE, linewidths=0.6)
    ax.scatter(d.loc[spread, "pred"], d.loc[spread, "threat"], s=18, color=SERIES[1], label="has Spreading", alpha=0.8,
               edgecolors=SURFACE, linewidths=0.6)
    lo, hi = d[["pred", "threat"]].min().min() - 1, d[["pred", "threat"]].max().max() + 1
    ax.plot([lo, hi], [lo, hi], color=INK2, linewidth=0.8, linestyle="--")
    for bid in label_ids:
        r = d[d["build"] == bid]
        if len(r):
            ax.annotate(bid, (r["pred"].iloc[0], r["threat"].iloc[0]), fontsize=7, color=INK2,
                        xytext=(4, 3), textcoords="offset points")
    ax.set_xlabel("threat predicted from the build's parts", color=INK2, fontsize=9)
    ax.set_ylabel("threat reached", color=INK2, fontsize=9)
    ax.grid(axis="y", color=GRID, linewidth=0.8)
    _style(ax, "Random late-game builds (proposal v2 applied): reached vs predicted")
    ax.legend(fontsize=8, frameon=False, loc="upper left")
    fig.tight_layout()
    fig.savefig(path)
    plt.close(fig)


def careers_chart(c: pd.DataFrame, path: Path, runs: int = 15):
    """Every career as its own line (first `runs` runs); careers that never passed threat 10 in blue."""
    c = c[c["run"] <= runs]
    fig, ax = plt.subplots(figsize=(8, 5), dpi=130)
    fig.patch.set_facecolor(SURFACE)
    stuck_n = took_n = 0
    for (strat, seed), g in c.groupby(["strategy", "seed"]):
        g = g.sort_values("run")
        stuck = g["best_threat"].max() < 10
        stuck_n += stuck
        took_n += not stuck
        ax.plot(g["hours"], g["best_threat"], color=SERIES[0] if stuck else "#b9b7b0",
                linewidth=2.2 if stuck else 1.3, alpha=1.0 if stuck else 0.9)
    ax.axhline(20, color=INK2, linewidth=0.8, linestyle="--")
    ax.set_xlabel("game hours (run time + 4 min in the hub per run)", color=INK2, fontsize=9)
    ax.set_ylabel("best threat reached", color=INK2, fontsize=9)
    ax.grid(axis="y", color=GRID, linewidth=0.8)
    _style(ax, f"Long-play bots: {took_n} careers took off, {stuck_n} stalled (first {runs} runs)")
    fig.tight_layout()
    fig.savefig(path)
    plt.close(fig)


def main():
    CHARTS.mkdir(parents=True, exist_ok=True)
    data = {}
    if (A.RESULTS / "isolate.csv").exists():
        df = A.load_isolation()
        cal = A.calibrate(df)
        et = A.flag(A.effect_table(df, cal))
        et.to_csv(A.RESULTS / "effects.csv", index=False)
        effects_chart(et, CHARTS / "effects.png")
        data["calibration"] = {"slope": cal["slope"], "threat_per_doubling": cal["threat_per_doubling"]}
        data["baselines"] = A.baseline_matrix(df).round(2).to_dict()
        data["effects"] = et.round(3).to_dict(orient="records")
    if (A.RESULTS / "sample.csv").exists():
        s, builds = A.load_samples()
        summ = A.sample_summary(s)
        feats = A.build_features(builds, A.load_content())
        coef, d, r2 = A.regress(summ, feats)
        d.to_csv(A.RESULTS / "sample_fit.csv", index=False)
        coef.to_csv(A.RESULTS / "sample_coef.csv", index=False)
        top = d.sort_values("resid", ascending=False).head(8)["build"].tolist()
        sample_chart(d, CHARTS / "sample.png", top)
        data["sample"] = {"r2": r2, "n_builds": int(len(d))}
    if (A.RESULTS / "careers.csv").exists():
        c = pd.read_csv(A.RESULTS / "careers.csv")
        careers_chart(c, CHARTS / "careers.png")
    (A.RESULTS / "report_data.json").write_text(json.dumps(data, indent=1, default=float))
    print("charts in", CHARTS)


if __name__ == "__main__":
    main()
