"""LAB (v0.9.65): how each Showroom build scales its damage.
For each of the 36 builds: five stages of gear (what a player wears on the way up), the finished build with one
piece taken away at a time, and the finished build with +20% fuel damage (what a fifth more damage is worth in
threat). Every run is flown to the pig's death by the Shoggoth's pilot and records what the mutants took, by how
it landed (Enemy.ledger).
    python3 tools/balance/dmg0965.py run        # about 860 runs
    python3 tools/balance/dmg0965.py report     # writes results/dmg0965_report.md and prints it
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
# stage -> (tier, quality, affixes kept, set and keystone worn, start threat, workbench)
STAGES = {"1 T1 plain": (1, 1, 0, False, 0.0, 1), "2 T2 plain": (2, 2, 1, False, 0.0, 2), "3 T3 set+key": (3, 2, 1, True, 4.0, 4),
          "4 T4 set+key": (4, 3, 2, True, 8.0, 6)}
START5 = 16.0          # the finished build starts here (well under what any of them holds), so a run measures the build, not its start
CUTS = ["full", "no exotic", "no set", "no keystone", "no affixes", "no reactions", "bare", "dmg x1.2"]


def stage_kit(b: dict, stage: str) -> tuple:
    tier, q, naff, worn, start, wb = STAGES[stage]
    sp = dict(b, aff=b["aff"][:naff], exo=None)
    if not worn:
        sp["set"] = None
        sp["key"] = None
    return B.build_kit(sp, quality=q, tier=tier, swap={}), start, wb


def cut_job(b: dict, cut: str, s: int, bosses: bool = False) -> dict:
    sp = dict(b)
    no_exo = cut in ("no exotic", "bare")
    if cut in ("no set", "bare"):
        sp["set"] = None
    if cut in ("no keystone", "bare"):
        sp["key"] = None
    if cut in ("no affixes", "bare"):
        sp["aff"] = []
    j = L.job(f"5{'b' if bosses else ''}|{cut}|{b['id']}|{s}", BS.kit(sp, 5, no_exo), s, dest=b["dest"], cap=3000.0, start_threat=START5, upgrades={"workbench": 8}, tags={})
    j["overrides"] = BS.overrides(sp if not no_exo else dict(sp, exo=None), NUMS)
    if not bosses:
        j["overrides"]["rules"]["TUNE_BOSSES"] = 0.0
    if cut == "no reactions":
        j["overrides"]["rules"]["TUNE_REACTIONS"] = 0.0
    if cut == "dmg x1.2":
        fuels = B.content()["fuels"]
        j["overrides"].setdefault("fuels", {})
        for f in b["fuels"]:
            j["overrides"]["fuels"].setdefault(f, {})["dmg"] = round(float(fuels[f]["dmg"]) * 1.2, 4)
    return j


def run(only_set: str = "") -> None:
    """only_set: fly one set's builds again (after a fix); the report takes those rows over the first run's."""
    L.FPS = "30"
    builds = [b for b in json.load(open(BS.OUT / "builds0942.json")) if not only_set or b["set"] == only_set]
    jobs = []
    for b in builds:
        slow = b["set"] in ("potluck", "test_kitchen")           # (their runs take a minute each: one seed)
        for s in SEEDS[:1] if slow else SEEDS:
            for stage in STAGES:
                kit, start, wb = stage_kit(b, stage)
                for bosses in (False, True):
                    j = L.job(f"{stage}{'b' if bosses else ''}|stage|{b['id']}|{s}", kit, s, dest=b["dest"], cap=3000.0, start_threat=start, upgrades={"workbench": wb}, tags={})
                    j["overrides"] = {"rules": dict(BS.RULES, **({} if bosses else {"TUNE_BOSSES": 0.0}))}
                    jobs.append(j)
            for cut in CUTS:
                jobs.append(cut_job(b, cut, s))
            jobs.append(cut_job(b, "full", s, True))
    print(len(jobs), "runs", flush=True)
    tag = "dmg0965" + ("_" + only_set if only_set else "")
    L.save_rows(L.run_jobs(jobs, tag, quiet=True), RESULTS / f"{tag}_runs.csv")


def load() -> pd.DataFrame:
    import glob
    files = [RESULTS / "dmg0965_runs.csv"] + sorted(glob.glob(str(RESULTS / "dmg0965_*_runs.csv")))
    d = pd.concat([pd.read_csv(f) for f in files]).drop_duplicates("id", keep="last")
    p = d["id"].str.split("|", expand=True)
    d["stage"], d["kind"], d["build"], d["s"] = p[0], p[1], p[2], p[3]
    d["boss"] = d["stage"].str.endswith("b")
    d["stage"] = d["stage"].str.rstrip("b").str[:1].astype(int)
    d["dps"] = d["dmg"] / d["t_fire"].clip(lower=1.0)             # what the mutants took for each second the gun fired
    for k in ("burn", "flash", "blast", "exotic", "reaction", "overkill"):
        d[k] = d["dmg_src"].fillna("").map(lambda t, k=k: sum(float(x.split(":")[1]) for x in str(t).split("|") if x.startswith(k + ":"))) / d["dmg"].clip(lower=1.0)
    return d


def report() -> None:
    import numpy as np
    d = load()
    builds = {b["id"]: b for b in json.load(open(BS.OUT / "builds0942.json"))}
    out = []
    w = out.append
    nb = d[~d.boss]
    st = nb[(nb.kind == "stage") | (nb.kind == "full")].groupby(["build", "stage"]).agg(threat=("threat", "mean"), dps=("dps", "mean"), sheet=("peak_dps", "mean"))
    stb = d[d.boss & ((d.kind == "stage") | (d.kind == "full"))].groupby(["build", "stage"]).threat.mean()
    cuts = nb[nb.stage == 5].groupby(["build", "kind"]).agg(threat=("threat", "mean"), dps=("dps", "mean"))
    src = nb[(nb.stage == 5) & (nb.kind == "full")].groupby("build")[["burn", "flash", "blast", "exotic", "reaction", "overkill"]].mean()
    rows = []
    for bid, b in builds.items():
        if (bid, 5) not in st.index:
            continue
        r = {"build": bid, "arch": b["arch"], "set": b["set"], "fuels": "+".join(f[5:] for f in b["fuels"])}
        for s_ in (1, 2, 3, 4, 5):
            if (bid, s_) in st.index:
                r[f"t{s_}"] = st.loc[(bid, s_), "threat"]; r[f"d{s_}"] = st.loc[(bid, s_), "dps"]; r[f"s{s_}"] = st.loc[(bid, s_), "sheet"]
                r[f"b{s_}"] = stb.get((bid, s_), np.nan)
        for c in CUTS[1:]:
            if (bid, c) in cuts.index:
                r["c_" + c] = cuts.loc[(bid, c), "threat"] - r["t5"]; r["x_" + c] = cuts.loc[(bid, c), "dps"] / r["d5"]
        for k in src.columns:
            r[k] = src.loc[bid, k] if bid in src.index else np.nan
        rows.append(r)
    t = pd.DataFrame(rows)
    t["double"] = np.log2(t.d5 / t.d1)
    t["beyond"] = t.d5 / t.s5
    t.to_csv(RESULTS / "dmg0965_table.csv", index=False)
    f1 = lambda v: "" if pd.isna(v) else f"{v:.1f}"
    def big(v):
        return "" if pd.isna(v) else (f"{v / 1e6:.1f}M" if v >= 1e6 else f"{v / 1e3:.0f}k" if v >= 1e3 else f"{v:.0f}")
    w("## 1. Threat held, stage by stage (no bosses)\n")
    w("| Build | Style | Fuels | T1 plain | T2 plain | T3 set+key | T4 set+key | Finished |\n|---|---|---|---|---|---|---|---|")
    for _, r in t.sort_values("t5", ascending=False).iterrows():
        w(f"| {r.build} | {r.arch} | {r.fuels} | {f1(r.t1)} | {f1(r.t2)} | {f1(r.t3)} | {f1(r.t4)} | {f1(r.t5)} |")
    w("\n## 2. Damage for each second of fire (what the mutants took), and the sheet's DPS\n")
    w("| Build | T1 | T2 | T3 | T4 | Finished | Doublings T1 to finished | Sheet DPS finished | Real / sheet |\n|---|---|---|---|---|---|---|---|---|")
    for _, r in t.sort_values("d5", ascending=False).iterrows():
        w(f"| {r.build} | {big(r.d1)} | {big(r.d2)} | {big(r.d3)} | {big(r.d4)} | {big(r.d5)} | {r.double:.1f} | {big(r.s5)} | x{r.beyond:.1f} |")
    w("\n## 3. The finished build with one thing taken away: threat lost (and the damage left)\n")
    w("| Build | Finished | No exotic | No set | No keystone | No affixes | No reactions | Bare lanes | +20% fuel damage |\n|---|---|---|---|---|---|---|---|---|")
    def cx(r, c):
        a, x = r.get("c_" + c), r.get("x_" + c)
        return "" if pd.isna(a) else f"{a:+.1f} (x{x:.2f})"
    for _, r in t.sort_values("t5", ascending=False).iterrows():
        w(f"| {r.build} | {f1(r.t5)} | {cx(r, 'no exotic')} | {cx(r, 'no set')} | {cx(r, 'no keystone')} | {cx(r, 'no affixes')} | {cx(r, 'no reactions')} | {cx(r, 'bare')} | {cx(r, 'dmg x1.2')} |")
    w("\n## 4. How the finished build's damage lands (share)\n")
    w("| Build | Burning stacks | Flashpoint | Blasts and pools | Exotic's own | Reactions | Overkill carried |\n|---|---|---|---|---|---|---|")
    pc = lambda v: "" if pd.isna(v) or v < 0.005 else f"{100 * v:.0f}%"
    for _, r in t.sort_values("t5", ascending=False).iterrows():
        w(f"| {r.build} | {pc(r.burn)} | {pc(r.flash)} | {pc(r.blast)} | {pc(r.exotic)} | {pc(r.reaction)} | {pc(r.overkill)} |")
    w("\n## 5. With bosses, as played: threat held\n")
    w("| Build | T1 | T2 | T3 | T4 | Finished | Finished, no bosses |\n|---|---|---|---|---|---|---|")
    for _, r in t.sort_values("b5", ascending=False).iterrows():
        w(f"| {r.build} | {f1(r.b1)} | {f1(r.b2)} | {f1(r.b3)} | {f1(r.b4)} | {f1(r.b5)} | {f1(r.t5)} |")
    w("\n## 6. By style (means)\n")
    g = t.groupby("arch").agg(n=("build", "size"), t1=("t1", "mean"), t3=("t3", "mean"), t4=("t4", "mean"), t5=("t5", "mean"), b5=("b5", "mean"), double=("double", "mean"),
                              exo=("c_no exotic", "mean"), set_=("c_no set", "mean"), key=("c_no keystone", "mean"), aff=("c_no affixes", "mean"), rx=("c_no reactions", "mean"), x12=("c_dmg x1.2", "mean"))
    w("| Style | Builds | T1 | T3 | T4 | Finished | With bosses | Doublings | Exotic | Set | Keystone | Affixes | Reactions | +20% dmg |\n|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    for a, r in g.iterrows():
        w(f"| {a} | {int(r.n)} | {r.t1:.1f} | {r.t3:.1f} | {r.t4:.1f} | {r.t5:.1f} | {r.b5:.1f} | {r.double:.1f} | {r.exo:+.1f} | {r.set_:+.1f} | {r.key:+.1f} | {r.aff:+.1f} | {r.rx:+.1f} | {r.x12:+.2f} |")
    text = "\n".join(out)
    (RESULTS / "dmg0965_report.md").write_text(text)
    print(text)
    print("\nALL:", t[["t1", "t2", "t3", "t4", "t5", "b5", "double", "beyond", "c_no exotic", "c_no set", "c_no keystone", "c_no affixes", "c_no reactions", "c_bare", "c_dmg x1.2"]].describe().round(2).loc[["mean", "std", "min", "max"]].to_string())


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2] if len(sys.argv) > 2 else "")
    elif sys.argv[1] == "report":
        report()
