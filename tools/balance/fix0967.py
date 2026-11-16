"""LAB (v0.9.67): fixes for the under performers (survey fixes0967). Each target build, finished (T5), with bosses,
flown to the pig's death; one change at a time, then the chosen changes together on four seeds.
    python3 tools/balance/fix0967.py explore      # two seeds: every candidate
    python3 tools/balance/fix0967.py report NAME  # threat held by label, against "base"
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
SLOTS = BS.SLOTS
RANK = {"line": 3, "nozzle": 3, "chassis": 3, "pump": 2, "igniter": 3, "filter": 2, "shroud": 1}
BUILDS = {b["id"]: b for b in json.load(open(BS.OUT / "builds0942.json"))}
START5 = 16.0


def exos(fuel: str, key_slot: str) -> list:
    return [[f"exo_{fuel[5:]}_{s}_{RANK[s]}", s] for s in SLOTS if s != key_slot]


def job(label: str, bid: str, s: int, spec: dict | None = None, sets: dict | None = None, bosses: bool = True) -> dict:
    sp = dict(BUILDS[bid], **(spec or {}))
    if "lanes_" in sp:
        sp["lanes"] = dict(sp["lanes"], **sp.pop("lanes_"))
    j = L.job(f"{label}|{bid}|{s}|{'b' if bosses else 'n'}", BS.kit(sp, 5, False), s, dest=sp["dest"], cap=3000.0, start_threat=START5, upgrades={"workbench": 8}, tags={})
    j["overrides"] = BS.overrides(sp, NUMS)
    if sets:
        j["overrides"]["sets"] = sets
    if not bosses:
        j["overrides"]["rules"]["TUNE_BOSSES"] = 0.0
    return j


def om(cd: float, boss: float) -> dict:
    return {"oven_mitts": {"3": {"mechanics": {"om_cooked_cd": cd, "om_boss": boss}}}}


def tesla(share: float) -> dict:
    return {"tesla": {"4": {"mechanics": {"chain_self": share}}}}


def meltdown(two: float, three: float) -> dict:
    return {"meltdown": {"2": {"stats": {"elite_pct": two}}, "3": {"stats": {"elite_pct": three}}}}


TARGETS = ["bandolier_thermite", "oven_mitts_rad", "oven_mitts_lard", "tesla_ion", "tesla_hooch", "meltdown_ion", "meltdown_hooch", "potluck_hooch", "hot_plate_thermite", "glacier_thermite"]


def explore(seeds=(601, 602)) -> list:
    jobs = []
    for s in seeds:
        for bid in TARGETS:
            jobs.append(job("base", bid, s))
        for bid in ("oven_mitts_rad", "oven_mitts_lard"):
            for cd, boss in ((3.0, 0.5), (6.0, 0.5), (3.0, 0.67)):
                jobs.append(job(f"om cd{cd:g} boss{boss:g}", bid, s, sets=om(cd, boss)))
            for cd in (3.0, 6.0):
                jobs.append(job(f"om cd{cd:g} boss0.5", bid, s, sets=om(cd, 0.5), bosses=False))
            jobs.append(job("base", bid, s, bosses=False))
        jobs.append(job("om cd3 boss0.5 +thermite tank", "oven_mitts_lard", s, spec={"lanes_": {"chassis": "rack"}}, sets=om(3.0, 0.5)))
        for bid in ("tesla_ion", "tesla_hooch"):
            for sh in (0.1, 0.25, 0.5):
                jobs.append(job(f"arc back {sh:g}", bid, s, sets=tesla(sh)))
        for bid in ("meltdown_ion", "meltdown_hooch"):
            for a, b_ in ((0.35, 0.35), (0.5, 0.5)):
                jobs.append(job(f"elite {a:g}+{b_:g}", bid, s, sets=meltdown(a, b_)))
        for fuels, tag in ((["fuel_thermite", "fuel_hooch", "fuel_ion"], "hooch"), (["fuel_thermite", "fuel_napalm", "fuel_ion"], "napalm")):
            for x in exos("fuel_thermite", "chassis"):
                jobs.append(job(f"{tag} {x[0]}", "bandolier_thermite", s, spec={"fuels": fuels, "exo": x}))
        for bid in ("potluck_hooch", "hot_plate_thermite", "glacier_thermite"):
            b = BUILDS[bid]
            for x in exos(b["fuels"][0], b["key"][0]):
                jobs.append(job(f"{x[0]}", bid, s, spec={"exo": x}))
    return jobs


def round2(seeds=(601, 602)) -> list:
    jobs = []
    rack = {"lanes_": {"chassis": "rack"}}
    for s in seeds:
        for bid in ("meltdown_ion", "meltdown_hooch"):
            jobs.append(job("base", bid, s))
            for x in (0.3, 0.6, 1.0):
                jobs.append(job(f"boss bonus {x:g}", bid, s, sets={"meltdown": {"3": {"mechanics": {"elite_bonus": x}}}}))
        for bid in ("tesla_ion", "tesla_hooch"):
            jobs.append(job("base", bid, s))
            for sh in (0.1, 0.25, 0.5):
                jobs.append(job(f"arc back {sh:g}", bid, s, sets=tesla(sh)))
        for bid in ("oven_mitts_rad", "oven_mitts_lard"):
            jobs.append(job("base", bid, s))
            jobs.append(job("tank only", bid, s, spec=rack))
            jobs.append(job("tank + cd3", bid, s, spec=rack, sets=om(3.0, 0.0)))
            jobs.append(job("tank + cd3 boss0.33", bid, s, spec=rack, sets=om(3.0, 0.33)))
            jobs.append(job("tank + cd3 boss0.5", bid, s, spec=rack, sets=om(3.0, 0.5)))
            jobs.append(job("cd3 boss0.75", bid, s, sets=om(3.0, 0.75)))
            jobs.append(job("tank + cd3 boss0.33", bid, s, spec=rack, sets=om(3.0, 0.33), bosses=False))
        jobs.append(job("base", "bandolier_thermite", s))
        for fuels in (["fuel_thermite", "fuel_napalm", "fuel_ion"], ["fuel_thermite", "fuel_napalm", "fuel_lard"], ["fuel_thermite", "fuel_lard", "fuel_ion"], ["fuel_thermite", "fuel_napalm", "fuel_hooch"],
                      ["fuel_thermite", "fuel_fryer", "fuel_ion"], ["fuel_thermite", "fuel_rad", "fuel_ion"], ["fuel_thermite", "fuel_napalm", "fuel_rad"]):
            for x in (["exo_thermite_nozzle_3", "nozzle"], ["exo_thermite_igniter_3", "igniter"]):
                jobs.append(job(f"{'+'.join(f[5:] for f in fuels)} {x[0]}", "bandolier_thermite", s, spec={"fuels": fuels, "exo": x}))
        jobs.append(job("base", "potluck_hooch", s))
        for fuels in (["fuel_hooch", "fuel_lard", "fuel_napalm"], ["fuel_hooch", "fuel_napalm", "fuel_thermite"], ["fuel_hooch", "fuel_fryer", "fuel_lard"], ["fuel_hooch", "fuel_fryer", "fuel_thermite"],
                      ["fuel_hooch", "fuel_ion", "fuel_thermite"], ["fuel_hooch", "fuel_rad", "fuel_thermite"], ["fuel_hooch", "fuel_lard", "fuel_ion"]):
            for x in (["exo_hooch_pump_2", "pump"], ["exo_hooch_shroud_1", "shroud"]):
                jobs.append(job(f"{'+'.join(f[5:] for f in fuels)} {x[0]}", "potluck_hooch", s, spec={"fuels": fuels, "exo": x}))
        jobs.append(job("base", "hot_plate_thermite", s))
        for key in (["line", "can_opener"], ["filter", "double_distill"], ["igniter", "flashpoint"], ["pump", "reaction_chamber"]):
            for x in (["exo_thermite_nozzle_3", "nozzle"], ["exo_thermite_pump_2", "pump"]):
                if x[1] != key[0]:
                    jobs.append(job(f"key {key[1]} {x[0]}", "hot_plate_thermite", s, spec={"key": key, "exo": x}))
    return jobs


MELT = {"meltdown": {"3": {"mechanics": {"elite_bonus": 1.0}}}}


def round3(seeds=(601, 602)) -> list:
    jobs = []
    for s in seeds:
        for bid, sets in (("tesla_hooch", tesla(0.5)), ("meltdown_ion", MELT), ("tesla_ion", tesla(0.5)), ("meltdown_hooch", MELT)):
            b = BUILDS[bid]
            jobs.append(job("base", bid, s))
            for x in exos(b["fuels"][0], b["key"][0]):
                jobs.append(job(f"set fix + {x[0]}", bid, s, spec={"exo": x}, sets=sets))
    return jobs


OM = om(3.0, 0.6)
RACK = {"lanes_": {"chassis": "rack"}}
# the chosen fix for each build: (kit changes, set changes)
FINAL = {
    "bandolier_thermite": ({"fuels": ["fuel_thermite", "fuel_napalm", "fuel_hooch"], "exo": ["exo_thermite_igniter_3", "igniter"]}, None),
    "oven_mitts_rad": (None, OM), "oven_mitts_lard": (None, OM),   # a second tank overshoots: 40+ (om2, om3)
    "tesla_ion": (None, tesla(0.5)), "tesla_hooch": ({"exo": ["exo_hooch_chassis_3", "chassis"]}, tesla(0.5)),
    "meltdown_ion": ({"exo": ["exo_ion_pump_2", "pump"]}, MELT), "meltdown_hooch": (None, MELT),
    "potluck_hooch": ({"fuels": ["fuel_hooch", "fuel_napalm", "fuel_thermite"], "exo": ["exo_hooch_shroud_1", "shroud"]}, None),
    "hot_plate_thermite": ({"exo": ["exo_thermite_nozzle_3", "nozzle"]}, None),
    "glacier_thermite": ({"exo": ["exo_thermite_shroud_1", "shroud"]}, None),
}


def confirm(seeds=(611, 612, 613, 614)) -> list:
    jobs = []
    for s in seeds:
        for bid, (spec, sets) in FINAL.items():
            jobs.append(job("base", bid, s))
            jobs.append(job("fixed", bid, s, spec=spec, sets=sets))
        for bid in ("oven_mitts_rad", "oven_mitts_lard"):
            jobs.append(job("fixed", bid, s, spec=RACK, sets=OM, bosses=False))
    return jobs


def om2(seeds=(611, 612, 613, 614)) -> list:
    jobs = []
    for s in seeds:
        for bid in ("oven_mitts_rad", "oven_mitts_lard"):
            jobs.append(job("base", bid, s))
            jobs.append(job("tank cd6 boss0.2", bid, s, spec=RACK, sets=om(6.0, 0.2)))
            jobs.append(job("tank cd10 boss0.2", bid, s, spec=RACK, sets=om(10.0, 0.2)))
            jobs.append(job("tank cd10 boss0", bid, s, spec=RACK, sets=om(10.0, 0.0)))
        jobs.append(job("no tank cd3 boss0.67", "oven_mitts_rad", s, sets=om(3.0, 0.67)))
        jobs.append(job("no tank cd6 boss0.67", "oven_mitts_rad", s, sets=om(6.0, 0.67)))
    return jobs


def om3(seeds=(611, 612, 613, 614)) -> list:
    jobs = []
    for s in seeds:
        for bid in ("oven_mitts_lard", "oven_mitts_rad"):
            jobs.append(job("base", bid, s))
            jobs.append(job("carousel cd3 boss0.67", bid, s, spec={"lanes_": {"chassis": "carousel"}}, sets=om(3.0, 0.67)))
        jobs.append(job("rack cd3 boss0.67", "oven_mitts_lard", s, spec=RACK, sets=om(3.0, 0.67)))
        jobs.append(job("no tank cd3 boss0.67", "oven_mitts_lard", s, sets=om(3.0, 0.67)))
    return jobs


def om4(seeds=(611, 612, 613, 614)) -> list:
    jobs = []
    for s in seeds:
        for bid in ("oven_mitts_lard", "oven_mitts_rad"):
            jobs.append(job("base", bid, s))
            for x in (0.55, 0.6):
                jobs.append(job(f"no tank cd3 boss{x:g}", bid, s, sets=om(3.0, x)))
    return jobs


def haul(seeds=(601, 602, 603)) -> list:
    """Last Call pays at the truck: every build flown by the Shoggoth, truck called at threat 22."""
    jobs = []
    for b in json.load(open(BS.OUT / "builds0967.json")):
        if b["id"] in ("last_call_rad", "last_call_fryer", "test_kitchen_rad", "moonshine_run_rad", "potluck_fryer", "boiler_room_hooch", "grease_thermite", "deep_fryer_fryer"):
            for s in seeds:
                j = L.job(f"haul|{b['id']}|{s}|b", BS.kit(b, 5, False), s, dest=b["dest"], cap=3000.0, start_threat=START5, upgrades={"workbench": 8}, tags={})
                j["overrides"] = BS.overrides(b, NUMS)
                j["remote"] = True
                j["truck_at"] = 22.0
                jobs.append(j)
    return jobs


OLD = {b["id"]: b for b in json.load(open(BS.OUT / "builds0942.json"))}
NEW = {b["id"]: b for b in json.load(open(BS.OUT / "builds0967.json"))} if (BS.OUT / "builds0967.json").exists() else {}


def xjob(label: str, b: dict, s: int, mech: dict | None = None, spec: dict | None = None) -> dict:
    sp = dict(b, **(spec or {}))
    j = L.job(f"{label}|{b['id']}|{s}|b", BS.kit(sp, 5, False), s, dest=sp["dest"], cap=3000.0, start_threat=START5, upgrades={"workbench": 8}, tags={})
    j["overrides"] = BS.overrides(sp, NUMS)
    if mech:
        j["overrides"]["exotics"][sp["exo"][0]]["mechanics"] = dict(j["overrides"]["exotics"][sp["exo"][0]]["mechanics"], **mech)
    return j


def round5(seeds=(601, 602)) -> list:
    """v0.9.68: Cracked Open's numbers (on the three kits that wore it), and Last Call Rad's kit."""
    jobs = []
    for s in seeds:
        for bid in ("hot_plate_thermite", "glacier_thermite", "bandolier_thermite"):
            b = OLD[bid]
            jobs.append(xjob("base", b, s))
            for bonus, secs in ((2.0, 12.0), (2.0, 20.0), (3.0, 6.0), (3.0, 12.0), (4.0, 12.0), (4.0, 20.0)):
                jobs.append(xjob(f"crack +{bonus * 100:.0f}% {secs:g}s", b, s, {"x_crackstun": bonus, "x_crackstun_s": secs}))
        b = NEW["last_call_rad"]
        jobs.append(xjob("base", b, s))
        for x in exos("fuel_rad", "chassis"):
            jobs.append(xjob(x[0], b, s, spec={"exo": x}))
        for key, x in ((["pump", "reaction_chamber"], ["exo_rad_chassis_3", "chassis"]), (["igniter", "flashpoint"], ["exo_rad_chassis_3", "chassis"]), (["filter", "double_distill"], ["exo_rad_chassis_3", "chassis"]),
                       (["pump", "reaction_chamber"], ["exo_rad_nozzle_3", "nozzle"]), (["line", "can_opener"], ["exo_rad_chassis_3", "chassis"])):
            jobs.append(xjob(f"key {key[1]} {x[0]}", b, s, spec={"key": key, "exo": x}))
    return jobs


def round6(seeds=(611, 612, 613, 614)) -> list:
    jobs = []
    for s in seeds:
        for bid in ("hot_plate_thermite", "glacier_thermite", "bandolier_thermite"):
            b = OLD[bid]
            jobs.append(xjob("base", b, s))
            for cut in (0.15, 0.3, 0.5):
                jobs.append(xjob(f"cut {cut:g}", b, s, {"x_crackstun_cut": cut}))
    return jobs


LCR = {"key": ["igniter", "flashpoint"], "exo": ["exo_rad_chassis_3", "chassis"]}


def confirm2(seeds=(611, 612, 613, 614)) -> list:
    jobs = []
    for s in seeds:
        jobs.append(xjob("base", NEW["last_call_rad"], s))
        jobs.append(xjob("fixed", NEW["last_call_rad"], s, spec=LCR))
        for bid in ("glacier_thermite", "hot_plate_thermite"):
            jobs.append(xjob("base", OLD[bid], s))
            jobs.append(xjob("fixed", OLD[bid], s, {"x_crackstun_s": 12.0}))
    return jobs


def write_builds() -> None:
    """builds0967.json: the Showroom's builds with the chosen kits (figures filled in by `refresh`)."""
    out = []
    for bid, b in BUILDS.items():
        sp = dict(b)
        spec = (FINAL.get(bid) or (None, None))[0] or {}
        spec = dict(spec)
        if "lanes_" in spec:
            sp["lanes"] = dict(sp["lanes"], **spec.pop("lanes_"))
        sp.update(spec)
        out.append(sp)
    json.dump(out, open(BS.OUT / "builds0967.json", "w"), indent=1)


def refresh(seeds=(601, 602)) -> list:
    """Every Showroom build as the game now has it (no set overrides): T5, T4 and T5 without its exotic."""
    jobs = []
    only = (None if sys.argv[2] == "all" else sys.argv[2].split(",")) if len(sys.argv) > 2 else None
    allnew = len(sys.argv) > 2 and sys.argv[2] == "all"        # v0.9.68: refresh ID,ID from builds0968.json
    for b in json.load(open(BS.OUT / ("builds0969.json" if (only or allnew) else "builds0967.json"))):
        if only and b["id"] not in only:
            continue
        for v in ("t5", "t4", "noexo"):
            for s in seeds:
                j = L.job(f"{v}|{b['id']}|{s}|b", BS.kit(b, 4 if v == "t4" else 5, v == "noexo"), s, dest=b["dest"], cap=3000.0, start_threat=START5, upgrades={"workbench": 8}, tags={})
                j["overrides"] = BS.overrides(b if v != "noexo" else dict(b, exo=None), NUMS)
                jobs.append(j)
    return jobs


def fill() -> None:
    d = pd.read_csv(RESULTS / "fix0967_refresh_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["v"], d["build"] = p[0], p[1]
    g = d.groupby(["build", "v"])["threat"].mean().unstack()
    builds = json.load(open(BS.OUT / "builds0967.json"))
    for b in builds:
        r = g.loc[b["id"]]
        b["lab5"], b["lab"], b["exo_gain"] = round(float(r["t5"]), 1), round(float(r["t4"]), 1), round(float(r["t5"] - r["noexo"]), 1)
    json.dump(builds, open(BS.OUT / "builds0967.json", "w"), indent=1)
    t = pd.DataFrame([dict(id=b["id"], lab=b["lab"], lab5=b["lab5"], exo=b["exo_gain"]) for b in builds]).sort_values("lab5")
    print(t.to_string(index=False))
    print("T5 mean %.1f  min %.1f  max %.1f" % (t.lab5.mean(), t.lab5.min(), t.lab5.max()))


def report(name: str) -> None:
    d = pd.read_csv(RESULTS / f"fix0967_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["build"], d["s"], d["boss"] = p[0], p[1], p[2], p[3]
    for (bid, boss), g in d.groupby(["build", "boss"]):
        base = g[g.label == "base"].threat.mean()
        print(f"\n{bid} ({'bosses' if boss == 'b' else 'no bosses'}): base {base:.1f}")
        t = g[g.label != "base"].groupby("label").agg(threat=("threat", "mean"), lo=("threat", "min"), hi=("threat", "max"), killed=("bosses", "mean"), met=("bosses_seen", "mean"), negated=("negated", "mean")).sort_values("threat", ascending=False)
        for lab, r in t.iterrows():
            print(f"   {lab:42} {r.threat:5.1f} ({r.threat - base:+.1f})  {r.lo:.1f}..{r.hi:.1f}  bosses {r.killed:.1f}/{r.met:.1f}  negated {r.negated:.0f}")


if __name__ == "__main__":
    if sys.argv[1] == "report":
        report(sys.argv[2])
    elif sys.argv[1] == "builds":
        write_builds()
    elif sys.argv[1] == "fill":
        fill()
    else:
        L.FPS = "30"
        jobs = {"explore": explore, "round2": round2, "round3": round3, "confirm": confirm, "refresh": refresh, "om2": om2, "om3": om3, "om4": om4, "haul": haul, "round5": round5, "round6": round6, "confirm2": confirm2}[sys.argv[1]]()
        print(len(jobs), "runs", flush=True)
        L.save_rows(L.run_jobs(jobs, "fix0967_" + sys.argv[1], quiet=True), RESULTS / f"fix0967_{sys.argv[1]}_runs.csv")
