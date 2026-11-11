"""v0.6 balance lab: endgame build parity, the progression ladder and the farm.

    python3 tools/balance/builds.py builds [tag] [seeds] [overrides.json]   # every build in BUILDS, run to death at its home map
    python3 tools/balance/builds.py calib [tag]                             # damage calibration on the endgame reference
    python3 tools/balance/builds.py ladder [tag]                            # stage kits (starter .. ideal): the threat each one holds
    python3 tools/balance/builds.py farm [tag]                              # fresh T4 kits farming threat 22+
    python3 tools/balance/builds.py report [tag]                            # tables from saved CSVs

A BUILD is a whole endgame loadout around one set: four set pieces in their
slots (each on the lane the build wants), lane parts in the other three slots,
one keystone, tank mods, fuels and a home map. Every part is T4 Malevolent with
three affixes at 90% of their Malevolent range, so the builds differ only in
what they are, not in how lucky their rolls were. Infrastructure is the same for
all of them (stills 8 / tanks 8, attachments level 3, Fridge-Door Cuirass).

Runs start at START_THREAT and play until the pig dies. Spawns and Infested
mutators come from their own seeded generators (run.gd, v0.6), so every build
meets the same horde on a seed and the comparison is paired.

Power: threat reached is a log scale of power. `calib` measures how many threat
levels x1.2 damage buys at this depth; the report turns each build's paired
gap to the median into a power ratio. The spec: every build within 20% of the
others (max / min power <= 1.2).
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
from labcore import SLOTS, build, content, item, job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
THREAT_INTERVAL = 30.0
START_THREAT = 20.0
SEEDS = [601, 602, 603, 604, 605, 606]
STILL = [8, 8, [["drip_feeder", 3], ["drip_feeder", 3], ["potency_mixer", 3], ["thickener", 3]]]
ROLL = 0.9                                   # affix rolls at 90% of the Malevolent range
PLUS = True                                  # v0.9.24: every lab part wears the half-step (T4+)
EXO_LANE = False      # v0.9.34: an exotic is built on the build's lane for its slot (as a player crafts it)
SET_ANY_LANE = False                         # v0.9.24: set pieces only where their fixed lane is the build's (True: the old way)

# name -> archetype, set, home map, fuels (first = signature), lanes per slot (set slots take the set piece on
# that lane), keystone (slot, id), tank-mod lane, affixes on every part
BUILDS = {
    "grease_bomber":   dict(arch="Brawler", set="grease", dest="outskirts", fuels=["fuel_lard", "fuel_hooch"],
                            lanes=dict(nozzle="bloom", shroud="vent", filter="distiller", chassis="rack", line="gusher", pump="booster", igniter="flash"),
                            key=("line", "blood_line"), mod="jerrycan", aff=["greasy", "potent", "recycling"]),
    "fry_cook":        dict(arch="Brawler", set="deep_fryer", dest="sewer_delta", fuels=["fuel_fryer", "fuel_lard"],
                            lanes=dict(nozzle="bloom", filter="distiller", igniter="flash", shroud="vent", line="gusher", pump="booster", chassis="rack"),
                            key=("pump", "afterburner"), mod="jerrycan", aff=["potent", "sticky", "recycling"]),
    "pit_boss_ring":   dict(arch="Brawler", set="pit_boss", dest="outskirts", fuels=["fuel_lard", "fuel_thermite", "fuel_ion"],
                            lanes=dict(chassis="rack", pump="booster", shroud="vent", line="gusher", nozzle="bloom", igniter="flash", filter="distiller"),
                            key=("nozzle", "backdraft_ring"), mod="jerrycan", aff=["potent", "sticky", "recycling"]),
    "arc_lancer":      dict(arch="Lancer", set="tesla", dest="glow_crater", fuels=["fuel_ion", "fuel_lard"],
                            lanes=dict(filter="distiller", igniter="stoker", pump="accumulator", line="capillary", nozzle="lance", chassis="rack", shroud="heatsink"),
                            key=("shroud", "fever_grip"), mod="primer", aff=["ionized", "potent", "recycling"]),
    "meltdown_sniper": dict(arch="Lancer", set="meltdown", dest="glow_crater", fuels=["fuel_rad", "fuel_ion"],
                            lanes=dict(nozzle="lance", igniter="stoker", filter="distiller", pump="accumulator", line="capillary", chassis="rack", shroud="heatsink"),
                            key=("chassis", "gatling_drum"), mod="primer", aff=["potent", "sticky", "recycling"]),
    "steeple_marksman": dict(arch="Lancer", set="steeple", dest="rust_flats", fuels=["fuel_thermite", "fuel_lard"],
                            lanes=dict(nozzle="lance", pump="accumulator", chassis="rack", igniter="stoker", line="capillary", filter="distiller", shroud="heatsink"),
                            key=("shroud", "fever_grip"), mod="primer", aff=["molten", "potent", "recycling"]),
    "foundry_furnace": dict(arch="Furnace", set="foundry", dest="rust_flats", fuels=["fuel_thermite", "fuel_lard"],
                            lanes=dict(chassis="rack", pump="booster", shroud="insulated", nozzle="lance", line="spool", igniter="smoulder", filter="distiller"),
                            key=("filter", "double_distill"), mod="jerrycan", aff=["molten", "potent", "recycling"]),
    "hellmouth_furnace": dict(arch="Furnace", set="hellmouth", dest="outskirts", fuels=["fuel_hooch", "fuel_thermite"],
                            lanes=dict(line="spool", nozzle="fan", igniter="smoulder", shroud="insulated", chassis="rack", pump="booster", filter="distiller"),
                            key=("pump", "afterburner"), mod="jerrycan", aff=["potent", "sticky", "recycling"]),
    "boiler_furnace":  dict(arch="Furnace", set="boiler_room", dest="outskirts", fuels=["fuel_hooch", "fuel_lard"],
                            lanes=dict(shroud="insulated", pump="booster", line="spool", filter="distiller", nozzle="lance", chassis="rack", igniter="smoulder"),
                            key=("igniter", "flashpoint"), mod="jerrycan", aff=["potent", "pressurized", "recycling"]),
    "frost_miser":     dict(arch="Miser", set="glacier", dest="sewer_delta", fuels=["fuel_napalm", "fuel_lard"],
                            lanes=dict(line="capillary", nozzle="fan", igniter="smoulder", filter="mesh", chassis="rack", pump="siphon", shroud="heatsink"),
                            key=None, mod="drip", aff=["boggy", "potent", "recycling"]),   # v0.6: Shoggoth Bladder tested -1.5 here
    "thrift_miser":    dict(arch="Miser", set="thrift_shop", dest="outskirts", fuels=["fuel_lard"],
                            lanes=dict(filter="mesh", line="capillary", chassis="saddle", igniter="smoulder", nozzle="fan", pump="siphon", shroud="heatsink"),
                            key=("shroud", "fever_grip"), mod="drip", aff=["greasy", "potent", "recycling"]),
    "slow_cooker":     dict(arch="Miser", set="slow_cooker", dest="sewer_delta", fuels=["fuel_napalm", "fuel_lard"],
                            lanes=dict(igniter="smoulder", shroud="heatsink", pump="siphon", line="capillary", nozzle="fan", chassis="rack", filter="mesh"),
                            key=("filter", "double_distill"), mod="drip", aff=["potent", "sticky", "recycling"]),
    "moonshine_juggler": dict(arch="Juggler", set="moonshine_run", dest="outskirts", fuels=["fuel_hooch", "fuel_lard", "fuel_thermite"],
                            lanes=dict(line="gusher", pump="accumulator", filter="catalyst", nozzle="fan", chassis="carousel", igniter="flash", shroud="heatsink"),
                            key=("chassis", "gatling_drum"), mod="drip", aff=["potent", "sticky", "recycling"]),
    # v0.6: a 4-fuel generalist belongs on the mixed Outskirts
    "bandolier_juggler": dict(arch="Juggler", set="bandolier", dest="outskirts", fuels=["fuel_thermite", "fuel_lard", "fuel_ion", "fuel_napalm"],
                            lanes=dict(chassis="rack", shroud="heatsink", line="gusher", igniter="flash", nozzle="fan", pump="accumulator", filter="catalyst"),
                            key=("tankmod", "shoggoth_bladder"), mod="drip", aff=["potent", "sticky", "recycling"]),
    "cocktail_juggler": dict(arch="Juggler", set="cocktail_hour", dest="glow_crater", fuels=["fuel_ion", "fuel_lard", "fuel_thermite"],
                            lanes=dict(chassis="carousel", nozzle="fan", pump="accumulator", filter="catalyst", line="gusher", igniter="flash", shroud="heatsink"),
                            key=("line", "blood_line"), mod="primer", aff=["potent", "sticky", "recycling"]),
}
MOD_AFF = ["bulging", "recycling", "potent"]


def affix_value(aid: str, roll: float = ROLL, quality_power: float = 1.6) -> float:
    a = content()["affixes"][aid]
    lo, hi = float(a["min"]), float(a["max"])
    if hi <= 0.0:                          # heat affixes: more negative is better
        v = hi + roll * (lo - hi)
    else:
        v = lo + roll * (hi - lo)
    return round(v * quality_power, 3)


def affixes(ids, roll=ROLL) -> list:
    return [[a, affix_value(a, roll)] for a in ids]


def set_piece(set_id: str, slot: str) -> str:
    c = content()
    for p in c["sets"][set_id]["pieces"]:
        if c["set_pieces"][p]["slot"] == slot:
            return p
    return ""


QPOWER = {1: 0.8, 2: 1.0, 3: 1.25, 4: 1.6}
QAFFIXES = {1: 0, 2: 1, 3: 2, 4: 3}


def build_kit(spec: dict, quality=4, roll=ROLL, tier=4, behaviors=None, still=None, armor="armor_fridge",
              swap: dict | None = None, slot_quality: dict | None = None) -> dict:
    """The loadout for one BUILDS entry. swap: slot -> lane or 'key_<id>' (variants for local search).
    slot_quality: slot -> quality for some slots (their affixes follow that quality's count and strength)."""
    lanes = dict(spec["lanes"])
    key_slot, key_id = spec.get("key") or ("", "")
    if key_slot == "tankmod":          # v0.9.7: tank mods are gone; a keystone that sat on a tank is dropped
        key_slot, key_id = "", ""
    swap = swap or {}
    aff = [[x, affix_value(x, roll, QPOWER[quality])] for x in spec["aff"][:QAFFIXES[quality]]] if quality >= 2 else []
    nset = content()["sets"][spec["set"]]["pieces"] if spec.get("set") else []
    set_slots = {content()["set_pieces"][p]["slot"]: p for p in nset}
    parts = {}
    for slot in SLOTS:
        beh = (behaviors or {}).get(slot, "")
        want = swap.get(slot)
        if slot_quality and slot in slot_quality:
            q = int(slot_quality[slot])
            aff_s = [[x, affix_value(x, roll, QPOWER[q])] for x in spec["aff"][:QAFFIXES[q]]]
            base_it = _slot_item(spec, slot, want, key_slot, key_id, set_slots := {content()["set_pieces"][p]["slot"]: p for p in (content()["sets"][spec["set"]]["pieces"] if spec.get("set") else [])}, lanes, q, aff_s, beh, tier)
            parts[slot] = base_it
            continue
        if want and want.startswith(("key_", "exo_")):   # v0.7.8: exotics too
            parts[slot] = item(want, quality, aff, beh) + ([{"lane": lanes[slot]}] if want.startswith("exo_") and EXO_LANE else [])
            continue
        lane = want or lanes[slot]
        if slot == key_slot and not want:
            parts[slot] = item("key_" + key_id, quality, aff, beh) + [{"plus": PLUS}]
        elif slot in set_slots and (SET_ANY_LANE or content()["set_pieces"][set_slots[slot]].get("lane", lane) == lane):
            # v0.9.24: a set piece's lane is fixed, so a piece is worn only where its lane is the build's
            parts[slot] = item(set_slots[slot], quality, aff, beh) + [dict({"tier": tier, "plus": PLUS}, **({"lane": lane} if SET_ANY_LANE else {}))]
        else:
            parts[slot] = item(f"{slot}_{lane}_t{tier}", quality, aff, beh) + [{"plus": PLUS}]
    tanks = [(f, None) for f in spec["fuels"]]          # v0.9.7: tank mods are gone (the chassis gives the capacity)
    stills = {f: list(still or STILL) for f in spec["fuels"]}
    return build(parts, tanks, stills, armor=armor)


def _slot_item(spec, slot, want, key_slot, key_id, set_slots, lanes, quality, aff, beh, tier):
    if want and want.startswith(("key_", "exo_")):   # v0.7.8: exotics too
        return item(want, quality, aff, beh)
    lane = want or lanes[slot]
    if slot == key_slot and not want:
        return item("key_" + key_id, quality, aff, beh) + [{"plus": PLUS}]
    if slot in set_slots and (SET_ANY_LANE or content()["set_pieces"][set_slots[slot]].get("lane", lane) == lane):
        return item(set_slots[slot], quality, aff, beh) + [{"tier": tier, "plus": PLUS}]
    return item(f"{slot}_{lane}_t{tier}", quality, aff, beh) + [{"plus": PLUS}]


def builds_jobs(seeds=SEEDS, names=None, overrides=None, start=START_THREAT, tag="b") -> list:
    jobs = []
    for name, spec in BUILDS.items():
        if names and name not in names:
            continue
        b = build_kit(spec)
        for seed in seeds:
            j = job(f"{tag}_{name}_{seed}", b, seed, dest=spec["dest"], cap=start * THREAT_INTERVAL + 2400.0,
                    start_threat=start, upgrades={"workbench": 8},
                    tags={"build": name, "arch": spec["arch"], "set": spec["set"]})
            if overrides:
                j["overrides"] = overrides
            jobs.append(j)
    return jobs


def variant_jobs(variants: dict, seeds=SEEDS, base_ov=None, start=START_THREAT, tag="v") -> list:
    """variants: name -> {"build": id, "swap": {slot: lane | "key_<id>"}, "fuels": [...], "dest": ..., "overrides": {...},
    "behaviors": {slot: behavior id} (v0.6.4)}."""
    jobs = []
    for name, v in variants.items():
        spec = dict(BUILDS[v["build"]])
        if "fuels" in v:
            spec["fuels"] = v["fuels"]
        if "aff" in v:
            spec["aff"] = v["aff"]
        if "key" in v:
            spec["key"] = tuple(v["key"]) if v["key"] else ("", "")
        b = build_kit(spec, swap=v.get("swap"), roll=float(v.get("roll", ROLL)), slot_quality=v.get("slot_quality"),
                      quality=int(v.get("quality", 4)), behaviors=v.get("behaviors"))   # v0.6.4: {"nozzle": "spread", ...}
        ov = json.loads(json.dumps(base_ov or {}))
        for tbl, entries in (v.get("overrides") or {}).items():
            if tbl == "rules":
                ov.setdefault("rules", {}).update(entries)
            else:
                ov.setdefault(tbl, {}).update(entries)
        for seed in seeds:
            j = job(f"{tag}_{name}_{seed}", b, seed, dest=v.get("dest", spec["dest"]), cap=start * THREAT_INTERVAL + 2400.0,
                    start_threat=start, upgrades={"workbench": 8},
                    tags={"build": name, "base": v["build"], "arch": spec["arch"], "set": spec["set"]})
            if ov:
                j["overrides"] = ov
            jobs.append(j)
    return jobs


def calib_jobs(ref="grease_bomber", mults=(1.0, 1.2, 1.44, 0.833), seeds=SEEDS, base_ov=None, start=None) -> list:
    """Pure damage multipliers on one build's fuels: threat gained per x1.2 damage at this depth."""
    c = content()
    spec = BUILDS[ref]
    b = build_kit(spec)
    start = start if start is not None else START_THREAT
    jobs = []
    for m in mults:
        ov = json.loads(json.dumps(base_ov or {}))
        if m != 1.0:
            ov.setdefault("fuels", {})
            for f in spec["fuels"]:
                ov["fuels"].setdefault(f, {})["dmg"] = round(float(c["fuels"][f]["dmg"]) * m, 4)
        for seed in seeds:
            j = job(f"cal_{ref}_{m}_{seed}", b, seed, dest=spec["dest"], cap=start * THREAT_INTERVAL + 2400.0,
                    start_threat=start, upgrades={"workbench": 8}, tags={"build": ref, "mult": m})
            if ov:
                j["overrides"] = ov
            jobs.append(j)
    return jobs


# ======================================================================= the ladder
REF_LANES = dict(line="gusher", nozzle="lance", chassis="rack", pump="booster", igniter="smoulder", filter="distiller",
                 shroud="heatsink")
# stage -> tier, quality, affix roll, fuels, still spec, armor, start threat
LADDER = {
    "S0_starter": (0, 1, 0.0, ["fuel_lard"], [1, 0, []], "armor_none", 0.0),
    "S1_t1": (1, 2, 0.5, ["fuel_lard", "fuel_thermite"], [3, 2, []], "armor_poncho", 1.0),
    "S2_t2": (2, 2, 0.5, ["fuel_lard", "fuel_thermite"], [5, 4, [["drip_feeder", 1]]], "armor_hubcap", 4.0),
    "S3_t3": (3, 2, 0.5, ["fuel_lard", "fuel_thermite"], [6, 6, [["drip_feeder", 2], ["drip_feeder", 1], ["potency_mixer", 1]]], "armor_tire", 8.0),
    "S3m_t3": (3, 3, 0.6, ["fuel_lard", "fuel_thermite"], [6, 6, [["drip_feeder", 2], ["drip_feeder", 1], ["potency_mixer", 1]]], "armor_tire", 10.0),
    "S4_t4": (4, 2, 0.5, ["fuel_lard", "fuel_thermite"], STILL, "armor_fridge", 12.0),
    "S4m_t4": (4, 3, 0.6, ["fuel_lard", "fuel_thermite"], STILL, "armor_fridge", 15.0),
    "S5_ideal": (4, 4, 0.9, ["fuel_lard", "fuel_thermite"], STILL, "armor_fridge", 18.0),
}
LADDER_AFF = ["potent", "sticky", "recycling"]


def ladder_kit(stage: str) -> tuple:
    tier, q, roll, fuels, still, armor, start = LADDER[stage]
    nq = {1: 0, 2: 1, 3: 2, 4: 3}[q]
    pw = {1: 0.8, 2: 1.0, 3: 1.25, 4: 1.6}[q]
    aff = [[a, affix_value(a, roll, pw)] for a in LADDER_AFF[:nq]]
    parts = {}
    if tier > 0:
        for slot in SLOTS:
            parts[slot] = item(f"{slot}_{REF_LANES[slot]}_t{tier}", q, aff)
    mods = [(f, None) for f in fuels]                    # v0.9.7: no tank mods
    if tier == 0:
        mods = [fuels[0]]
    return build(parts, mods, {f: list(still) for f in fuels}, armor=armor), start


LADDER_START_V06 = {"S0_starter": 0.0, "S1_t1": 0.0, "S2_t2": 3.0, "S3_t3": 6.0, "S3m_t3": 8.0, "S4_t4": 8.0,
                    "S4m_t4": 10.0, "S5_ideal": 12.0, "S6_build": 14.0}


def ladder_jobs(rulesets: dict, seeds=(701, 702, 703, 704), dest="outskirts", starts=None) -> list:
    jobs = []
    for rname, rules in rulesets.items():
        for stage in list(LADDER) + (["S6_build"] if starts else []):
            if stage == "S6_build":
                spec = BUILDS["grease_bomber"]
                b, start = build_kit(spec), 14.0
            else:
                b, start = ladder_kit(stage)
            if starts:
                start = starts.get(stage, start)
            for seed in seeds:
                j = job(f"lad_{rname}_{stage}_{seed}", b, seed, dest=dest, cap=start * THREAT_INTERVAL + 3000.0,
                        start_threat=start, upgrades={"workbench": 4}, tags={"stage": stage, "rules": rname})
                if rules:
                    j["overrides"] = {"rules": rules}
                jobs.append(j)
    return jobs


def kit_jobs(paths: list, dests: list, seeds, start: float, tag="k") -> list:
    """v0.6.4: replay careers' own kits (progression_lab.gd kits=..., careers.py writes them to work/)
    on any maps, played to death from `start` like the builds."""
    jobs = []
    for p in paths:
        kit = json.loads(Path(p).read_text())
        name = Path(p).stem
        b = {k: kit[k] for k in ("parts", "tanks", "stills", "armor")}
        car = kit.get("career", {})
        for dest in dests:
            for seed in seeds:
                j = job(f"{tag}_{name}_{dest}_{seed}", b, seed, dest=dest, cap=start * THREAT_INTERVAL + 2400.0,
                        start_threat=start, upgrades=kit.get("upgrades", {"workbench": 8}),
                        tags={"kit": name, "map": dest, "strategy": car.get("strategy", ""), "home": car.get("home", "")})
                jobs.append(j)
    return jobs


def ladder_report(path) -> None:
    d = pd.read_csv(path)
    g = d.pivot_table(index="stage", columns="rules", values="threat", aggfunc="mean")
    print(g.round(2).to_string())


# ======================================================================= analysis
def calibration(path) -> float:
    """Threat levels per doubling of damage, from a calib CSV (least squares through the means)."""
    d = pd.read_csv(path)
    g = d.groupby("mult")["threat"].mean()
    xs = [math.log2(m) for m in g.index]
    ys = list(g.values)
    mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
    slope = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)
    return slope


def parity(path, levels_per_doubling: float) -> pd.DataFrame:
    """Per build: mean threat, paired gap to the per-seed median of all builds, and the power ratio."""
    d = pd.read_csv(path)
    piv = d.pivot_table(index="seed", columns="build", values="threat")
    med_seed = piv.median(axis=1)
    gaps = piv.sub(med_seed, axis=0)
    out = pd.DataFrame({
        "threat": piv.mean(), "gap": gaps.mean(), "se": gaps.std() / math.sqrt(len(piv)),
        "min": piv.min(), "max": piv.max()})
    out["power"] = 2.0 ** (out["gap"] / levels_per_doubling)
    meta = d.groupby("build").agg(arch=("arch", "first"), set=("set", "first"), dest=("dest", "first"),
                                  uptime=("uptime", "mean"), cooling=("cooling", "mean"), dry=("dry", "mean"),
                                  fuels=("fuels", "first"))
    out = out.join(meta).sort_values("gap", ascending=False)
    return out


def report(tag="b0", calib_tag=None) -> None:
    cp = RESULTS / f"calib_{calib_tag or tag}.csv"
    lpd = calibration(cp) if cp.exists() else 3.4
    print(f"calibration: {lpd:.2f} threat levels per doubling of damage ({lpd * math.log2(1.2):.2f} per x1.2)")
    bp = RESULTS / f"builds_{tag}.csv"
    if bp.exists():
        p = parity(bp, lpd)
        print(p.round(2).to_string())
        spread = p["power"].max() / p["power"].min()
        print(f"power spread max/min = x{spread:.2f}  (spec: <= x1.20)")


def main(argv):
    RESULTS.mkdir(parents=True, exist_ok=True)
    what = argv[1] if len(argv) > 1 else "report"
    tag = argv[2] if len(argv) > 2 else "b0"
    if what == "builds":
        nseeds = int(argv[3]) if len(argv) > 3 else len(SEEDS)
        ov = json.loads(Path(argv[4]).read_text()) if len(argv) > 4 and argv[4] != "-" else None
        names = argv[5].split(",") if len(argv) > 5 and argv[5] not in ("", "all") else None
        start = float(argv[6]) if len(argv) > 6 else START_THREAT
        seeds = [601 + i for i in range(nseeds)]
        rows = run_jobs(builds_jobs(seeds, names, ov, start=start, tag=tag), f"builds_{tag}")
        save_rows(rows, RESULTS / f"builds_{tag}.csv")
        report(tag)
    elif what == "variants":
        vs = json.loads(Path(argv[3]).read_text())
        ov = json.loads(Path(argv[4]).read_text()) if len(argv) > 4 and argv[4] != "-" else None
        start = float(argv[5]) if len(argv) > 5 else START_THREAT
        nseeds = int(argv[6]) if len(argv) > 6 else len(SEEDS)
        rows = run_jobs(variant_jobs(vs, [601 + i for i in range(nseeds)], ov, start, tag=tag), f"var_{tag}")
        save_rows(rows, RESULTS / f"var_{tag}.csv")
        d = pd.read_csv(RESULTS / f"var_{tag}.csv")
        print(d.groupby("build").agg(threat=("threat", "mean"), lo=("threat", "min"), hi=("threat", "max"),
                                     cooling=("cooling", "mean"), uptime=("uptime", "mean")).round(2).sort_values("threat").to_string())
    elif what == "ladder":
        rs = json.loads(Path(argv[3]).read_text()) if len(argv) > 3 else {"R0": {}}
        rows = run_jobs(ladder_jobs(rs, starts=LADDER_START_V06 if (len(argv) > 4 and argv[4] == "v06") else None), f"ladder_{tag}")
        save_rows(rows, RESULTS / f"ladder_{tag}.csv")
        ladder_report(RESULTS / f"ladder_{tag}.csv")
    elif what == "kits":                 # v0.6.4: builds.py kits tag "work/careers_x_*_end.json" outskirts,rust_flats 14 4
        import glob
        paths = sorted(glob.glob(argv[3]))
        dests = argv[4].split(",") if len(argv) > 4 else ["outskirts", "rust_flats"]
        start = float(argv[5]) if len(argv) > 5 else 14.0
        nseeds = int(argv[6]) if len(argv) > 6 else 4
        rows = run_jobs(kit_jobs(paths, dests, [601 + i for i in range(nseeds)], start, tag=tag), f"kits_{tag}")
        save_rows(rows, RESULTS / f"kits_{tag}.csv")
        d = pd.read_csv(RESULTS / f"kits_{tag}.csv")
        print(d.pivot_table(index="kit", columns="map", values="threat", aggfunc="mean").round(2).to_string())
    elif what == "calib":
        ov = json.loads(Path(argv[3]).read_text()) if len(argv) > 3 and argv[3] != "-" else None
        start = float(argv[4]) if len(argv) > 4 else None
        ref = argv[5] if len(argv) > 5 else "grease_bomber"
        rows = run_jobs(calib_jobs(ref=ref, base_ov=ov, start=start), f"calib_{tag}")
        save_rows(rows, RESULTS / f"calib_{tag}.csv")
        print(f"levels per doubling: {calibration(RESULTS / f'calib_{tag}.csv'):.2f}")
    else:
        report(tag, argv[3] if len(argv) > 3 else None)


if __name__ == "__main__":
    main(sys.argv)
