"""LAB (v0.9.66): the five damage channels. For each of the 36 Showroom builds, finished (T5, exotic):
  - what lands down each channel (burning stacks, Flashpoint, blasts, the exotic's own, reactions), and for
    burning stacks whose stacks they were (gun, gear, spreading, set, exotic, reactions);
  - what the multipliers make of a stack's own damage; which pools the damage goes into; what bosses take and
    how; what is wasted past a mutant's death;
  - the channel dial: each channel the build uses, doubled, and what that is worth in threat.
With bosses (as played) and without. Two seeds.
    python3 tools/balance/dmg0966.py run
    python3 tools/balance/dmg0966.py report
"""
from __future__ import annotations
import json, os, sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
sys.path.insert(0, str(ROOT / "tools" / "showroom"))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import build_search as BS  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
NUMS = json.loads((RESULTS / "bal0942_final_numbers.json").read_text())
SEEDS = (601, 602)
CH = ["burn", "flash", "blast", "exotic", "reaction", "set", "gear"]      # (set, gear: an execute or a shell cut that a set or a part does itself)
NAMES = ["stacks", "flashpoint", "blasts", "exotic", "reactions", "set", "gear"]
START5 = 16.0


def job(b: dict, tag: str, s: int, bosses: bool, ch: dict | None = None) -> dict:
    j = L.job(f"{'b' if bosses else 'n'}|{tag}|{b['id']}|{s}", BS.kit(b, 5, False), s, dest=b["dest"], cap=3000.0, start_threat=START5, upgrades={"workbench": 8}, tags={})
    j["overrides"] = BS.overrides(b, NUMS)
    if not bosses:
        j["overrides"]["rules"]["TUNE_BOSSES"] = 0.0
    if ch:
        j["ch_mult"] = ch
    return j


def parse(t) -> dict:
    out = {}
    for x in str(t).split("|"):
        if "=" in x:
            k, v = x.rsplit("=", 1)
            out[k] = float(v)
    return out


def run(step: str) -> None:
    L.FPS = "30"
    builds = json.load(open(BS.OUT / "builds0942.json"))
    jobs = []
    if step == "base":
        for b in builds:
            for s in (SEEDS[:1] if b["set"] in ("potluck", "test_kitchen") else SEEDS):
                for bosses in (False, True):
                    jobs.append(job(b, "full", s, bosses))
    else:                                    # the dial: every channel that carried 5% or more of a build's damage, doubled
        d = load()
        base = d[d.tag == "full"]
        for b in builds:
            rows = base[base.build == b["id"]]
            if rows.empty:
                continue
            tot = sum(rows[c].sum() for c in CH)
            used = [c for c in CH[:5] if rows[c].sum() >= 0.05 * tot]
            for s in (SEEDS[:1] if b["set"] in ("potluck", "test_kitchen") else SEEDS):
                for bosses in (False, True):
                    for c in used:
                        jobs.append(job(b, "x2 " + c, s, bosses, {c: 2.0}))
    print(len(jobs), "runs", flush=True)
    L.save_rows(L.run_jobs(jobs, "dmg0966_" + step, quiet=True), RESULTS / f"dmg0966_{step}_runs.csv")


def load() -> pd.DataFrame:
    import glob
    d = pd.concat([pd.read_csv(f) for f in sorted(glob.glob(str(RESULTS / "dmg0966_*_runs.csv")))]).drop_duplicates("id", keep="last")
    p = d["id"].str.split("|", expand=True)
    d["boss"], d["tag"], d["build"], d["s"] = p[0] == "b", p[1], p[2], p[3]
    led = d["dmg_src"].map(parse)
    keys = sorted({k for x in led for k in x})
    for k in keys:
        d[k] = led.map(lambda x, k=k: x.get(k, 0.0))
    for c in CH:
        if c not in d:
            d[c] = 0.0
    return d


def report() -> None:
    import numpy as np
    d = load()
    for c in ("burn:gun", "burn:gear", "burn:spread", "burn:set", "burn:exotic", "burn:reaction", "tick_base", "tick_aged", "tick_final", "flash_base", "flash_final", "waste", "left_on_dead",
              "pool/shield", "pool/armor", "pool/health") + tuple("boss/" + c for c in CH) + tuple("raw/" + c for c in CH):
        if c not in d:
            d[c] = 0.0
    builds = {b["id"]: b for b in json.load(open(BS.OUT / "builds0942.json"))}
    full = d[d.tag == "full"]
    rows = []
    for bid, b in builds.items():
        r = {"build": bid, "arch": b["arch"], "set": b["set"]}
        for boss, pre in ((True, "b_"), (False, "n_")):
            x = full[(full.build == bid) & (full.boss == boss)]
            if x.empty:
                continue
            tot = sum(x[c].sum() for c in CH)
            r[pre + "threat"] = x.threat.mean()
            for c in CH:
                r[pre + c] = x[c].sum() / tot
            if boss:
                r["tanks"] = x.fuels.iloc[0].replace("|", "+")
                bt = x["burn"].sum()
                for o in ("gun", "gear", "spread", "set", "exotic", "reaction"):
                    r["o_" + o] = x["burn:" + o].sum() / bt if bt > 0 else np.nan
                r["amp"] = x.tick_final.sum() / x.tick_base.sum() if x.tick_base.sum() > 0 else np.nan
                r["aged"] = x.tick_aged.sum() / x.tick_base.sum() if x.tick_base.sum() > 0 else np.nan
                r["famp"] = x.flash_final.sum() / x.flash_base.sum() if x.flash_base.sum() > 0 else np.nan
                pt = x["pool/shield"].sum() + x["pool/armor"].sum() + x["pool/health"].sum()
                for p_ in ("shield", "armor", "health"):
                    r["p_" + p_] = x["pool/" + p_].sum() / pt
                raw = sum(x["raw/" + c].sum() for c in CH)
                r["waste"] = x.waste.sum() / raw
                r["eff"] = tot / raw                      # damage that came off pools for each point of raw damage (the fuels' pool multipliers, less waste)
                bd = sum(x["boss/" + c].sum() for c in CH)
                r["boss_share"] = bd / tot
                for c in CH:
                    r["bc_" + c] = x["boss/" + c].sum() / bd if bd > 0 else np.nan
                r["bosses"] = x.bosses.mean()
                r["bosses_seen"] = x.bosses_seen.mean()
                r["mins"] = x.time.mean() / 60.0
                r["dmg"] = tot / len(x)
            for c in CH:
                y = d[(d.tag == "x2 " + c) & (d.build == bid) & (d.boss == boss)]
                if not y.empty:
                    r[pre + "x2_" + c] = y.threat.mean() - x.threat.mean()
        rows.append(r)
    t = pd.DataFrame(rows)
    t["main"] = t[["b_" + c for c in CH]].idxmax(axis=1).str[2:]
    t.to_csv(RESULTS / "dmg0966_table.csv", index=False)
    pc = lambda v: "" if pd.isna(v) or v < 0.005 else f"{100 * v:.0f}%"
    f1 = lambda v: "" if pd.isna(v) else f"{v:.1f}"
    sg = lambda v: "" if pd.isna(v) else f"{v:+.1f}"
    x2 = lambda v: "" if pd.isna(v) else f"x{v:.2f}"
    out = []
    w = out.append
    t = t.sort_values(["main", "b_threat"], ascending=[True, False])
    w("## 1. The channels, as played (bosses on)\n")
    w("| Build | Tanks | Threat held | Stacks | Flashpoint | Blasts | Exotic's own | Reactions | Set's own | Gear's own |\n|---|---|---|---|---|---|---|---|---|---|")
    for _, r in t.iterrows():
        w(f"| {r.build} | {r.tanks} | {f1(r.b_threat)} | {pc(r.b_burn)} | {pc(r.b_flash)} | {pc(r.b_blast)} | {pc(r.b_exotic)} | {pc(r.b_reaction)} | {pc(r.b_set)} | {pc(r.b_gear)} |")
    w("\n## 2. Burning stacks: whose stacks did the damage, and what the multipliers made of them\n")
    w("| Build | Stacks' share of all damage | Gun | Gear | Spreading | Set | Exotic | Reactions | Multipliers on a tick | of which aging |\n|---|---|---|---|---|---|---|---|---|---|")
    for _, r in t[t.b_burn >= 0.05].iterrows():
        w(f"| {r.build} | {pc(r.b_burn)} | {pc(r.o_gun)} | {pc(r.o_gear)} | {pc(r.o_spread)} | {pc(r.o_set)} | {pc(r.o_exotic)} | {pc(r.o_reaction)} | {x2(r.amp)} | {x2(r.aged)} |")
    w("\n## 3. Flashpoint: what the multipliers make of a volley\n")
    w("| Build | Flashpoint's share | Multipliers on a volley |\n|---|---|---|")
    for _, r in t[t.b_flash >= 0.05].iterrows():
        w(f"| {r.build} | {pc(r.b_flash)} | {x2(r.famp)} |")
    w("\n## 4. Where the damage goes: pools, bosses, waste\n")
    w("| Build | Shield | Armor | Health | Off pools per point of raw | Raw past a death | Share into bosses | Bosses killed / met | Boss damage lands as |\n|---|---|---|---|---|---|---|---|---|")
    for _, r in t.iterrows():
        bl = ", ".join(f"{n} {100 * r['bc_' + c]:.0f}%" for c, n in zip(CH, NAMES) if not pd.isna(r["bc_" + c]) and r["bc_" + c] >= 0.05)
        w(f"| {r.build} | {pc(r.p_shield)} | {pc(r.p_armor)} | {pc(r.p_health)} | {r.eff:.2f} | {pc(r.waste)} | {pc(r.boss_share)} | {r.bosses:.1f} / {r.bosses_seen:.1f} | {bl} |")
    w("\n## 5. The dial: a channel doubled, threat gained (with bosses / without)\n")
    w("| Build | Threat held (with / without) | Stacks x2 | Flashpoint x2 | Blasts x2 | Exotic's own x2 | Reactions x2 |\n|---|---|---|---|---|---|---|")
    def dz(r, c):
        a, b_ = r.get("b_x2_" + c), r.get("n_x2_" + c)
        return "" if pd.isna(a) and pd.isna(b_) else f"{sg(a)} / {sg(b_)}"
    for _, r in t.iterrows():
        w(f"| {r.build} | {f1(r.b_threat)} / {f1(r.n_threat)} | {dz(r, 'burn')} | {dz(r, 'flash')} | {dz(r, 'blast')} | {dz(r, 'exotic')} | {dz(r, 'reaction')} |")
    w("\n## 6. By main channel (means)\n")
    g = t.groupby("main").agg(n=("build", "size"), b=("b_threat", "mean"), nb=("n_threat", "mean"), boss_share=("boss_share", "mean"), killed=("bosses", "mean"), seen=("bosses_seen", "mean"),
                              waste=("waste", "mean"), eff=("eff", "mean"), shield=("p_shield", "mean"), armor=("p_armor", "mean"), health=("p_health", "mean"))
    w("| Main channel | Builds | Threat with bosses | Without | Share into bosses | Bosses killed / met | Raw past a death | Off pools per raw | Shield | Armor | Health |\n|---|---|---|---|---|---|---|---|---|---|---|")
    for m, r in g.iterrows():
        w(f"| {m} | {int(r.n)} | {r.b:.1f} | {r.nb:.1f} | {pc(r.boss_share)} | {r.killed:.1f} / {r.seen:.1f} | {pc(r.waste)} | {r.eff:.2f} | {pc(r.shield)} | {pc(r.armor)} | {pc(r.health)} |")
    text = "\n".join(out)
    (RESULTS / "dmg0966_report.md").write_text(text)
    print(text)
    num = t[["b_threat", "n_threat", "boss_share", "bosses", "waste", "eff", "amp", "famp", "p_shield", "p_armor", "p_health", "o_gun"]]
    print("\ncorr with threat held (bosses on):", num.corr()["b_threat"].round(2).to_dict())
    xs = [c for c in t.columns if "_x2_" in c]
    print("dial means:", t[xs].mean().round(2).to_dict())
    print("dial by main:", t.groupby("main")[xs].mean().round(2).to_string())


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2])
    elif sys.argv[1] == "report":
        report()
