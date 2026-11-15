"""LAB (v0.9.68): the audit of the nine mutations (Spreading, Toxic, Volatile, Overkill, Backfire, Chilling, Marked,
Fixated, Pent-Up) and of the stacks gear places. Ten finished Showroom builds, each with one mutation on one
part, and with three of them turned up five times; bosses on, flown to the pig's death, two seeds.
    python3 tools/balance/mut0968.py run
    python3 tools/balance/mut0968.py report
"""
from __future__ import annotations
import json, sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
sys.path.insert(0, str(ROOT / "tools" / "showroom"))
import labcore as L  # noqa: E402
import build_search as BS  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
NUMS = json.loads((RESULTS / "bal0942_final_numbers.json").read_text())
BUILDS = {b["id"]: b for b in json.load(open(BS.OUT / "builds0968.json"))}
PANEL = ["deep_fryer_fryer", "oven_mitts_lard", "boiler_room_lard", "hellmouth_napalm", "freezer_napalm", "tesla_ion", "potluck_fryer", "moonshine_run_lard", "grease_napalm", "glacier_napalm"]
MUTS = ["spread", "toxic", "volatile", "overkill", "backfire", "chill", "marked", "fixated", "pent_up"]
BIG = {"spread x5": ("spread", {"spread_share": 1.0}), "toxic x5": ("toxic", {"cloud_stacks": 10}), "volatile x5": ("volatile", {"explode_pct": 0.5})}


def job(label: str, b: dict, s: int, mut: str = "", mech: dict | None = None) -> dict:
    k = BS.kit(b, 5, False)
    if mut:
        slot = [x for x in BS.SLOTS if x != b["exo"][1] and not (b.get("key") and x == b["key"][0])][0]
        k["parts"][slot][3] = mut
    j = L.job(f"{label}|{b['id']}|{s}", k, s, dest=b["dest"], cap=3000.0, start_threat=16.0, upgrades={"workbench": 8}, tags={})
    j["overrides"] = BS.overrides(b, NUMS)
    if mech:
        j["overrides"]["behaviors"] = {mut: mech}
    return j


def jobs(seeds=(601, 602)) -> list:
    out = []
    for s in seeds:
        for bid in PANEL:
            b = BUILDS[bid]
            out.append(job("base", b, s))
            for m in MUTS:
                out.append(job(m, b, s, m))
            for lab, (m, mech) in BIG.items():
                out.append(job(lab, b, s, m, mech))
    return out


def backfire_jobs(seeds=(601, 602)) -> list:
    """Backfire with the pilot told not to ride the heat into the lockout."""
    out = []
    for s in seeds:
        for bid in PANEL:
            j = job("backfire no ride", BUILDS[bid], s, "backfire")
            j["bot"] = {"ride_backfire": False}
            out.append(j)
    return out


def src(row) -> dict:
    return {kv.split("=")[0]: float(kv.split("=")[1]) for kv in str(row.dmg_src).split("|") if "=" in kv}


def report() -> None:
    d = pd.read_csv(RESULTS / "mut0968_runs.csv")
    stuck = d[d.end == "stuck"]["id"].str.split("|", expand=True)[0].value_counts().to_dict()
    d = pd.concat([d, pd.read_csv(RESULTS / "mut0968_backfire_runs.csv")])
    p = d["id"].str.split("|", expand=True)
    d["label"], d["build"] = p[0], p[1]
    rows = []
    for _, r in d.iterrows():
        sr = src(r)
        tot = float(r.dmg) or 1.0
        rows.append(dict(label=r.label, build=r.build, threat=r.threat, spread=100 * sr.get("burn:spread", 0) / tot, gear=100 * sr.get("burn:gear", 0) / tot,
                         blast=100 * sr.get("blast", 0) / tot, overkill=100 * sr.get("overkill", 0) / tot, gun=100 * sr.get("burn:gun", 0) / tot, flash=100 * sr.get("flash", 0) / tot))
    t = pd.DataFrame(rows)
    g = t.groupby(["build", "label"]).mean()
    base = g.xs("base", level="label")
    out = ["# The mutation audit (v0.9.68)\n", "Threat held against the same build without the mutation (two seeds), and the share of all damage down the channel the mutation feeds.\n"]
    th = g["threat"].unstack("label")
    delta = th.sub(th["base"], axis=0).drop(columns="base")
    order = MUTS[:5] + ["backfire no ride"] + MUTS[5:] + ["toxic x5", "volatile x5"]      # (spread x5: most runs stuck, see below)
    out.append("## Threat gained, by build\n")
    out.append("| Build | base | " + " | ".join(order) + " |")
    out.append("|---|---|" + "---|" * len(order))
    for bid in PANEL:
        out.append(f"| {bid} | {th.loc[bid, 'base']:.1f} | " + " | ".join(f"{delta.loc[bid, m]:+.1f}" for m in order) + " |")
    out.append("| **mean** | | " + " | ".join(f"**{delta[m].mean():+.2f}**" for m in order) + " |")
    out.append("| builds moved by a point or more | | " + " | ".join(str(int((delta[m].abs() >= 1.0).sum())) for m in order) + " |")
    out.append("\n## Share of all damage down the mutation's own channel (mean of the ten builds, percent)\n")
    out.append("| Mutation | channel | without | with |")
    out.append("|---|---|---|---|")
    for m, ch in (("spread", "spread"), ("spread x5", "spread"), ("toxic", "gear"), ("toxic x5", "gear"), ("volatile", "blast"), ("volatile x5", "blast"), ("overkill", "overkill"), ("backfire", "gear")):
        out.append(f"| {m} | {ch} | {base[ch].mean():.2f} | {g.xs(m, level='label')[ch].mean():.2f} |")
    out.append("\n## Stacks by who placed them, the ten builds as they are (percent of all damage)\n")
    out.append("| Build | gun stacks | gear stacks | Flashpoint | blasts |")
    out.append("|---|---|---|---|---|")
    for bid in PANEL:
        r = base.loc[bid]
        out.append(f"| {bid} | {r.gun:.0f} | {r.gear:.1f} | {r.flash:.0f} | {r.blast:.1f} |")
    out.append(f"\nRuns the lab ended as stuck (a run that stops making progress): {stuck}. Spreading at five times its share copies a dead mutant's whole burn onto two more, the stacks multiply, and the run slows to a crawl; its threat figures are left out.")
    out.append("\n'backfire' is flown the way the pilot flew it until v0.9.68: riding the heat into the lockout to set it off. 'backfire no ride' is the same part with the pilot cooling as usual.")
    (RESULTS / "mut0968_report.md").write_text("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    if sys.argv[1] == "report":
        report()
    elif sys.argv[1] == "backfire":
        L.FPS = "30"
        L.save_rows(L.run_jobs(backfire_jobs(), "mut0968_bf", quiet=True), RESULTS / "mut0968_backfire_runs.csv")
    else:
        L.FPS = "30"
        js = jobs()
        print(len(js), "runs", flush=True)
        L.save_rows(L.run_jobs(js, "mut0968", quiet=True), RESULTS / "mut0968_runs.csv")
