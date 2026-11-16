"""LAB (v0.9.70, survey four0970): the boss clauses, the seven new mutations, Cracked Open for good.
    python3 tools/balance/night0970.py explore        # four seeds, ten finished builds, every mutation; Cracked Open's size
    python3 tools/balance/night0970.py final          # six seeds: the ten builds, Spreading on all 36, T3 and T4 kits, bosses off
    python3 tools/balance/night0970.py report NAME    # one line a mutation
Overrides for a second try go in TRY (label -> (mutation, mechanics)).
"""
from __future__ import annotations
import json, sys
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
BUILDS = {b["id"]: b for b in json.load(open(BS.OUT / "builds0969.json"))}
OLD = {b["id"]: b for b in json.load(open(BS.OUT / "builds0942.json"))}
PANEL = ["deep_fryer_fryer", "oven_mitts_lard", "boiler_room_lard", "hellmouth_napalm", "freezer_napalm", "tesla_ion", "potluck_fryer", "moonshine_run_lard", "grease_napalm", "glacier_napalm"]
MUTS = ["toxic", "volatile", "overkill", "chill", "marked", "pent_up", "spread", "backfire", "fixated", "cull", "primed", "deadeye", "steady", "dregs", "opportunist"]
TRY: dict = json.loads((RESULTS / "night0970_try.json").read_text()) if (RESULTS / "night0970_try.json").exists() else {}


def free_slots(b: dict) -> list:
    return [x for x in BS.SLOTS if x != b["exo"][1] and not (b.get("key") and x == b["key"][0])]


def job(label: str, b: dict, s: int, muts: list | None = None, mech: dict | None = None, exo_mech: dict | None = None, spec: dict | None = None, bosses: bool = True) -> dict:
    sp = dict(b, **(spec or {}))
    k = BS.kit(sp, 5, False)
    for i, m in enumerate(muts or []):
        k["parts"][free_slots(sp)[i]][3] = m
    j = L.job(f"{label}|{b['id']}|{s}|{'b' if bosses else 'n'}", k, s, dest=sp["dest"], cap=3000.0, start_threat=16.0, upgrades={"workbench": 8}, tags={})
    j["overrides"] = BS.overrides(sp, NUMS)
    if mech:
        j["overrides"]["behaviors"] = mech
    if exo_mech:
        j["overrides"]["exotics"][sp["exo"][0]]["mechanics"] = dict(j["overrides"]["exotics"][sp["exo"][0]]["mechanics"], **exo_mech)
    if not bosses:
        j["overrides"]["rules"]["TUNE_BOSSES"] = 0.0
    return j


def mut_jobs(builds: list, seeds, bosses=True, muts=None) -> list:
    out = []
    for s in seeds:
        for bid in builds:
            b = BUILDS[bid]
            out.append(job("base", b, s, bosses=bosses))
            for m in (muts or MUTS):
                out.append(job(m, b, s, [m], bosses=bosses))
            if muts is None:
                out.append(job("anvil+fixated", b, s, ["anvil", "fixated"], bosses=bosses))
                for lab, (m, mech) in TRY.items():
                    out.append(job(lab, b, s, m.split("+"), {m.split("+")[0]: mech}, bosses=bosses))
    return out


def crack_jobs(seeds) -> list:
    out = []
    hosts = [OLD["hot_plate_thermite"], OLD["glacier_thermite"], BUILDS["whole_hog_thermite"]]
    for s in seeds:
        for b in hosts:
            out.append(job("crack: none", b, s, exo_mech={"x_crackstun": 0.0, "x_crackstun_at": 0.0, "x_crackstun_links": 0.0}))
            out.append(job("crack: as shipped", b, s))
            for x in (["exo_thermite_nozzle_3", "nozzle"], ["exo_thermite_shroud_1", "shroud"], ["exo_thermite_pump_2", "pump"]):
                if not (b.get("key") and b["key"][0] == x[1]):
                    out.append(job(f"other {x[0][13:]}", b, s, spec={"exo": x}))
    return out


def explore(seeds=(611, 612, 613, 614)) -> list:
    return mut_jobs(PANEL, seeds) + crack_jobs(seeds)


def retry(seeds=(611, 612, 613, 614)) -> list:
    """Only the TRY variants (and Cracked Open's, when night0970_crack.json lists sizes)."""
    out = []
    for s in seeds:
        for bid in PANEL:
            b = BUILDS[bid]
            for lab, (m, mech) in TRY.items():
                out.append(job(lab, b, s, m.split("+"), {m.split("+")[0]: mech}))
    p = RESULTS / "night0970_crack.json"
    if p.exists():
        for s in seeds:
            for b in [OLD["hot_plate_thermite"], OLD["glacier_thermite"], BUILDS["whole_hog_thermite"]]:
                for lab, mech in json.loads(p.read_text()).items():
                    out.append(job(lab, b, s, exo_mech=mech))
    return out


def final(seeds=(621, 622, 623, 624, 625, 626)) -> list:
    out = mut_jobs(PANEL, seeds) + crack_jobs(seeds)
    rest = [b for b in BUILDS if b not in PANEL]
    out += mut_jobs(rest, seeds, muts=["spread"])                       # A8: Spreading on every build
    out += mut_jobs(PANEL[:5], seeds[:2], bosses=False, muts=MUTS)      # A9: what each does with no boss
    for stage in ("S3m_t3", "S4m_t4"):                                  # A9: T3 and T4 kits
        for s in seeds:
            for m in ["base"] + MUTS:
                kit_, start = B.ladder_kit(stage)
                if m != "base":
                    kit_["parts"]["nozzle"][3] = m
                out.append(L.job(f"{m}|{stage}|{s}|b", kit_, s, dest="outskirts", cap=3000.0, start_threat=start, upgrades={"workbench": 4}, tags={}))
    return out


def report(name: str) -> None:
    d = pd.read_csv(RESULTS / f"night0970_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["build"], d["boss"] = p[0], p[1], p[3]
    print("ends:", d["end"].value_counts().to_dict())
    for (boss, kind), g in d.groupby(["boss", d["build"].str.startswith("S")]):
        th = g.groupby(["build", "label"])["threat"].mean().unstack("label")
        if "base" not in th:
            crack = th
            print(f"\n[{'bosses' if boss == 'b' else 'no bosses'}] no base:"); print(crack.round(1).to_string()); continue
        cr = th[[c for c in th.columns if c.startswith(("crack", "other"))]].dropna(how="all")
        mu = th[[c for c in th.columns if not c.startswith(("crack", "other"))]].dropna(subset=["base"])
        dl = mu.sub(mu["base"], axis=0).drop(columns="base")
        print(f"\n[{'bosses' if boss == 'b' else 'no bosses'}{', ladder kits' if kind else ''}] {len(mu)} builds, base {mu['base'].mean():.1f}, top with a mutation {mu.max().max():.1f}")
        rows = []
        for c in dl.columns:
            v = dl[c].dropna()
            if len(v):
                rows.append((c, len(v), v.mean(), v.min(), v.max(), int((v >= 1).sum()), int((v <= -1).sum()), mu[c].max()))
        for r in sorted(rows, key=lambda r: -r[2]):
            print(f"  {r[0]:22} n={r[1]:2}  mean {r[2]:+.2f}  min {r[3]:+.1f}  max {r[4]:+.1f}  up>=1: {r[5]:2}  down<=-1: {r[6]:2}  best build {r[7]:.1f}")
        if len(cr):
            print("  Cracked Open hosts:"); print(cr.round(1).to_string()); print(cr.mean().round(2).to_string())


if __name__ == "__main__":
    if sys.argv[1] == "report":
        report(sys.argv[2])
    else:
        L.FPS = "30"
        js = globals()[sys.argv[1]]()
        print(len(js), "runs", flush=True)
        L.save_rows(L.run_jobs(js, "night0970_" + sys.argv[1], quiet=True), RESULTS / f"night0970_{sys.argv[1]}_runs.csv")
