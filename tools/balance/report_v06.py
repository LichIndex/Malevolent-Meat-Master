"""v0.6: markdown tables for BALANCE_REPORT.md from the saved CSVs.

    python3 tools/balance/report_v06.py timeline results/careers_v06.csv [results/base_v06.csv]
    python3 tools/balance/report_v06.py builds results/builds_final.csv results/calib_final.csv [results/builds_k1b.csv]
    python3 tools/balance/report_v06.py ladder results/ladder_final.csv
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
from builds import BUILDS, calibration, parity  # noqa: E402
from timeline import table as tl_table  # noqa: E402

NAMES = {
    "grease_bomber": "Grease Bomber", "fry_cook": "Fry Cook", "pit_boss_ring": "Pit Boss Ring",
    "arc_lancer": "Arc Lancer", "meltdown_sniper": "Meltdown Sniper", "steeple_marksman": "Steeple Marksman",
    "foundry_furnace": "Foundry Furnace", "hellmouth_furnace": "Hellmouth Furnace", "boiler_furnace": "Boiler Furnace",
    "frost_miser": "Frost Miser", "thrift_miser": "Thrift Miser", "slow_cooker": "Slow Cooker",
    "moonshine_juggler": "Moonshine Juggler", "bandolier_juggler": "Bandolier Juggler", "cocktail_juggler": "Cocktail Juggler",
}
DEST = {"outskirts": "Outskirts", "rust_flats": "Rust Flats", "glow_crater": "Glow Crater", "sewer_delta": "Sewer Delta"}


def fmt_h(x):
    return "-" if (x is None or (isinstance(x, float) and math.isnan(x))) else f"{x:.1f}"


def timeline_md(path: str, base: str | None = None) -> str:
    t = tl_table(path)
    cols = ["t6", "t12", "t18", "t22", "T4 kit", "top tier", "75%", "optimized", "farm", "from 22", "best"]
    out = ["| Career | " + " | ".join(cols) + " |", "|---" * (len(cols) + 1) + "|"]
    for k, r in t.iterrows():
        out.append(f"| {k} | " + " | ".join(fmt_h(r[c]) if c != "best" else str(int(r[c])) for c in cols) + " |")
    med = t[cols].median(numeric_only=True)
    mean = t[cols].mean(numeric_only=True)
    out.append("| **median** | " + " | ".join(f"**{fmt_h(med[c])}**" for c in cols) + " |")
    out.append("| **mean** | " + " | ".join(f"**{fmt_h(mean[c])}**" for c in cols) + " |")
    if base:
        b = tl_table(base)
        bm = b[cols].median(numeric_only=True)
        out.append("| v0.5 numbers (median) | " + " | ".join(fmt_h(bm[c]) for c in cols) + " |")
    return "\n".join(out)


def builds_md(path: str, calib: str, before: str | None = None) -> str:
    lpd = calibration(calib)
    p = parity(path, lpd)
    b = parity(before, lpd) if before else None
    out = [f"Calibration: {lpd:.2f} threat levels per doubling of damage at this depth "
           f"(x1.2 damage = {lpd * math.log2(1.2):.2f} levels).", "",
           "| Build | Archetype | Set | Map | Fuels | Threat | vs median | Power | " + ("Before | " if b is not None else "") + "Cooling | Uptime |",
           "|---|---|---|---|---|---|---|---|" + ("---|" if b is not None else "") + "---|---|"]
    for k, r in p.iterrows():
        bef = f"{b.loc[k, 'power']:.2f} |" if b is not None and k in b.index else ("- |" if b is not None else "")
        out.append(f"| {NAMES.get(k, k)} | {r['arch']} | {r['set']} | {DEST.get(r['dest'], r['dest'])} | {r['fuels'].replace('|', ' + ')} | "
                   f"{r['threat']:.1f} | {r['gap']:+.2f} ± {r['se']:.2f} | x{r['power']:.2f} | {bef} {r['cooling']:.2f} | {r['uptime']:.2f} |")
    spread = p["power"].max() / p["power"].min()
    out.append("")
    out.append(f"Spread: strongest / weakest = **x{spread:.2f}** (spec x1.20). Within +-10% of the median: "
               f"{int(((p['power'] >= 0.909) & (p['power'] <= 1.1)).sum())} of {len(p)}.")
    return "\n".join(out)


def main(argv):
    what = argv[1]
    if what == "timeline":
        print(timeline_md(argv[2], argv[3] if len(argv) > 3 else None))
    elif what == "builds":
        print(builds_md(argv[2], argv[3], argv[4] if len(argv) > 4 else None))


if __name__ == "__main__":
    main(sys.argv)
