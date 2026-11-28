"""LAB (archetypes): the Target family, lab first. The Breaker (Thermite Slurry, Nutcracker; Ion Gel leans here).
Nothing here ships: all new rules live in scripts/run/run_arch_rules.gd and stay inert without lab overrides.
    $env:GODOT="C:\\Game Dev\\Godot\\Godot_v4.7.2-stable_win64_console.exe"; python tools/balance/arch_target.py first
"""
from __future__ import annotations
import collections
import json
import statistics
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
import labcore as L  # noqa: E402

L.FPS = "30"
RESULTS = ROOT / "tools" / "balance" / "results"
SEEDS = (601, 602)
FOUR = (601, 602, 603, 604)
PLACES = ("junk_bazaar", "sewer_delta", "rust_flats")
START = 20.0
ROLL = 0.9
QPOWER = {1: 0.8, 2: 1.0, 3: 1.25, 4: 1.6}
QAFFIXES = {1: 0, 2: 1, 3: 2, 4: 3}
STILL = [10, 10, [["drip_feeder", 3], ["drip_feeder", 3], ["potency_mixer", 3], ["thickener", 3]]]
AFF = ["potent", "sticky", "recycling"]
MUTS = {"pump": "marked", "igniter": "deadeye"}

LANES_OFF = {
    "bloom": {"mechanics": {"near_pct": 0.0, "near_range": 0.0}},
    "stoker": {"mechanics": {"stoker": 0.0, "stoker_cap": 0.0}},
    "fan": {"mechanics": {"fan_bonus": 0.0}},
    "lance": {"mechanics": {"far_bonus": 0.0}},
}
T5_BASE = {
    "glacier": "low", "hellmouth": "hot", "whole_hog": "none",
    "meltdown": "far", "slow_cooker": "low", "boiler_room": "hot",
    "deep_fryer": "frenzy", "oven_mitts": "mitt", "freezer": "cold",
    "potluck": "plate", "grease": "none", "nutcracker": "seam",
}
KEY_AT = {
    "line": "key_can_opener", "filter": "key_double_distill", "nozzle": "key_feeding_frenzy",
    "shroud": "key_fever_grip", "igniter": "key_flashpoint", "chassis": "key_gatling_drum",
    "pump": "key_reaction_chamber",
}
TH_EXO = {
    "smelter": ("exo_thermite_line_3", "line"),
    "lance": ("exo_thermite_nozzle_3", "nozzle"),
    "sink": ("exo_thermite_chassis_3", "chassis"),
    "forge": ("exo_thermite_pump_2", "pump"),
    "spray": ("exo_thermite_igniter_3", "igniter"),
    "cracked": ("exo_thermite_filter_2", "filter"),
    "tempered": ("exo_thermite_shroud_1", "shroud"),
}
ION_EXO = {
    "storm": ("exo_ion_line_3", "line"),
    "chain": ("exo_ion_nozzle_3", "nozzle"),
    "parallel": ("exo_ion_chassis_3", "chassis"),
    "pulse": ("exo_ion_pump_2", "pump"),
    "emp": ("exo_ion_igniter_3", "igniter"),
    "overload": ("exo_ion_filter_2", "filter"),
    "field": ("exo_ion_shroud_1", "shroud"),
}
ION_RULE = {"chg": 3.0, "chg_fill": 4.0, "chg_spend": 3.0}

_ads = None


def ads() -> dict:
    global _ads
    if _ads is None:
        L.WORK.mkdir(parents=True, exist_ok=True)
        path = L.WORK / "ads0986.json"
        subprocess.run([L.GODOT, "--headless", "--path", str(ROOT), "res://dev/ads_dump.tscn", "--", f"out={path}"],
                       check=True, capture_output=True)
        d = json.loads(path.read_text())
        _ads = {a["id"]: a for a in d["ads"]}
    return _ads


def affix_value(aid: str, roll: float = ROLL, quality_power: float = 1.6) -> float:
    a = L.content()["affixes"][aid]
    lo, hi = float(a["min"]), float(a["max"])
    v = (hi + roll * (lo - hi)) if hi <= 0.0 else (lo + roll * (hi - lo))
    return round(v * quality_power, 3)


def ad_kit(ad: dict, tier=5, q=4, plus=True, temper=10) -> dict:
    c = L.content()
    lanes = ad["lanes"]
    kslot, kid = ad.get("key") or ("", "")
    xid = (ad.get("upgrade") or {}).get("exotic", "")
    xslot = xid.split("_")[2] if xid else ""
    aff = [[x, affix_value(x, ROLL, QPOWER[q])] for x in ad["aff"][:QAFFIXES[q]]] if q >= 2 else []
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"][ad["set"]]["pieces"]} if ad.get("set") else {}
    extra = {"plus": True, "temper": int(temper)} if plus else {"temper": int(temper)}
    parts = {}
    worn = 0
    for slot in L.SLOTS:
        if slot == kslot:
            parts[slot] = L.item("key_" + kid, q, aff, "") + [{"temper": int(temper)}]
        elif slot == xslot:
            parts[slot] = L.item(xid, q, aff, "") + [{"lane": lanes[slot], "tier": 5, "temper": int(temper)}]
        elif slot in pieces and slot not in (kslot, xslot) and worn < 5:
            parts[slot] = L.item(pieces[slot], q, aff, "") + [dict({"lane": lanes[slot], "tier": tier}, **extra)]
            worn += 1
        else:
            parts[slot] = L.item(f"{slot}_{lanes[slot]}_t{tier}", q, aff, "") + [dict(extra)]
    still = [10, 10, STILL[2]]
    return L.build(parts, [(f, None) for f in ad["fuels"]], {f: list(still) for f in ad["fuels"]}, armor="armor_fridge")


def today_jobs(prefix: str, seed: int, places=PLACES) -> list:
    js = []
    for aid, ad in ads().items():
        if aid.startswith(prefix):
            for dest in places:
                j = L.job(f"today_{aid}|{dest}|{seed}", ad_kit(ad), seed, dest=dest, cap=3000.0,
                          start_threat=START, upgrades={"workbench": 14}, tags={})
                js.append(j)
    return js


def build_kit(fuel: str, set_id="nutcracker", key_slot="igniter", exo="", muts="default", aff_ids=None) -> dict:
    c = L.content()
    aff = [[x, affix_value(x, ROLL, QPOWER[4])] for x in (aff_ids or AFF)]
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"][set_id]["pieces"]}
    lanes = {c["set_pieces"][p]["slot"]: c["set_pieces"][p].get("lane", "") for p in c["sets"][set_id]["pieces"]}
    mm = MUTS if muts == "default" else (muts or {})
    exo_map = TH_EXO if fuel == "fuel_thermite" else ION_EXO
    xid, xslot = exo_map[exo] if exo else ("", "")
    kslot = key_slot if (key_slot and key_slot != xslot) else ""
    kid = KEY_AT[kslot] if kslot else ""
    used = [s for s in (kslot, xslot) if s]
    plain = [s for s in L.SLOTS if s not in used][-(2 - len(used)):] if len(used) < 2 else []
    parts = {}
    for slot in L.SLOTS:
        beh = mm.get(slot, "")
        if slot == kslot:
            parts[slot] = L.item(kid, 4, aff, beh) + [{"temper": 10}]
        elif slot == xslot:
            parts[slot] = L.item(xid, 4, aff, beh) + [{"lane": lanes[slot], "tier": 5, "temper": 10}]
        elif slot in plain:
            parts[slot] = L.item(f"{slot}_{lanes[slot]}_t5", 4, aff, beh) + [{"plus": True, "temper": 10}]
        else:
            parts[slot] = L.item(pieces[slot], 4, aff, beh) + [{"tier": 5, "plus": True, "temper": 10}]
    still = [10, 10, STILL[2]]
    return L.build(parts, [(fuel, None)], {fuel: list(still)}, armor="armor_fridge")


def bjob(label: str, seed: int, dest: str, fuel="fuel_thermite", m2=None, s2_stats=None, m3=None, m4=None,
         five="seam", key_slot="igniter", keymech=None, exo="", xmech=None, fuel_rule=None, muts="default",
         behmech=None, bot=None, rules=None) -> dict:
    exo_map = TH_EXO if fuel == "fuel_thermite" else ION_EXO
    # If exotic takes the keystone slot, ride keystone mechanics on 4-piece for comparison (same convention as arch_crowd.py)
    actual_kslot = key_slot
    m4_eff = dict(m4 or {})
    if exo and exo_map[exo][1] == key_slot:
        actual_kslot = ""
        if keymech:
            m4_eff.update(keymech)
    b = build_kit(fuel, "nutcracker", key_slot=actual_kslot, exo=exo, muts=muts)
    j = L.job(f"{label}|{dest}|{seed}", b, seed, dest=dest, cap=3000.0, start_threat=START,
              upgrades={"workbench": 14}, bot=bot, tags={})
    t5 = dict(T5_BASE, nutcracker=five)
    ov = {
        "archetypes": dict(LANES_OFF),
        "rules": dict({"T5FX": t5}, **(rules or {})),
        "sets": {
            "nutcracker": {
                "2": dict({"_replace": True, "mechanics": dict(m2 or {})},
                          **({"stats": dict(s2_stats)} if s2_stats else {})),
                "3": {"_replace": True, "mechanics": dict(m3 or {})},
                "4": {"_replace": True, "mechanics": m4_eff},
            }
        },
        "exotics": {},
        "fuels": {fuel: {"mechanics": dict(fuel_rule or {})}},
        "keystones": {},
    }
    if behmech is not None:
        ov["behaviors"] = {"dregs": dict({"dregs": 0.0}, **behmech)}
    if actual_kslot:
        kname = KEY_AT[actual_kslot].replace("key_", "")
        ov["keystones"][kname] = {"_replace": True, "mechanics": dict(keymech or {}), "lines": []}
    if xmech is not None and exo:
        ov["exotics"][exo_map[exo][0]] = {"mechanics": dict(xmech), "stats": {}, "text": "LAB CANDIDATE"}
    j["overrides"] = ov
    return j


def run_stage(name: str, jobs: list) -> None:
    RESULTS.mkdir(parents=True, exist_ok=True)
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"arch_target_{name}")
    csv_path = RESULTS / f"arch_target_{name}_runs.csv"
    L.save_rows(rows, csv_path)
    print_table(rows)


def print_table(rows: list[dict]) -> None:
    by_label = collections.defaultdict(lambda: collections.defaultdict(list))
    stats_by = collections.defaultdict(lambda: collections.defaultdict(list))
    for r in rows:
        parts = str(r["id"]).split("|")
        lab, place = parts[0], parts[1]
        by_label[lab][place].append(float(r["threat"]))
        t = max(1.0, float(r["time"]))
        stats_by[lab]["units_s"].append(float(r.get("units", 0)) / t)
        stats_by[lab]["uptime"].append(float(r["uptime"]))
        stats_by[lab]["dry"].append(float(r["dry"]))
        stats_by[lab]["cooling"].append(float(r["cooling"]))
    places = [p for p in PLACES if any(p in v for v in by_label.values())]
    hdr = f"{'label':<32}" + "".join(f"{p:>14}" for p in places) + f"{'units_s':>10}{'uptime':>9}{'dry':>8}{'cool':>8}"
    print(hdr)
    print("-" * len(hdr))
    for lab in sorted(by_label.keys()):
        line = f"{lab:<32}"
        for p in places:
            vals = by_label[lab].get(p, [])
            line += f"{statistics.mean(vals):>14.1f}" if vals else f"{'-':>14}"
        for k, w in (("units_s", 10), ("uptime", 9), ("dry", 8), ("cooling", 8)):
            vals = stats_by[lab][k]
            line += f"{statistics.mean(vals):>{w}.2f}" if vals else f"{'-':>{w}}"
        print(line)


NC2_STATS = {"breaker_pct": 0.4}
NC3 = {"nc_burst": 0.6, "nc_radius": 120.0}
NC4 = {"nc_burst": 1.2, "nc_chain": 1.0}


def first() -> None:
    """Today's Nutcracker builds and pieces on Thermite and Ion Gel, measured piece by piece with every existing exotic."""
    js = []
    for s in SEEDS:
        js += today_jobs("nutcracker", s)
        for dest in PLACES:
            js.append(bjob("th_today", s, dest, s2_stats=NC2_STATS, m3=NC3, m4=NC4))
            if dest != "rust_flats":
                js.append(bjob("th_no_2", s, dest, m3=NC3, m4=NC4))
                js.append(bjob("th_no_3", s, dest, s2_stats=NC2_STATS, m4=NC4))
                js.append(bjob("th_no_34", s, dest, s2_stats=NC2_STATS))
                js.append(bjob("th_no_4", s, dest, s2_stats=NC2_STATS, m3=NC3))
                js.append(bjob("th_no_five", s, dest, s2_stats=NC2_STATS, m3=NC3, m4=NC4, five="none"))
                js.append(bjob("th_no_beh", s, dest, s2_stats=NC2_STATS, m3=NC3, m4=NC4, muts=None))
                js.append(bjob("th_can_line", s, dest, s2_stats=NC2_STATS, m3=NC3, m4=NC4,
                               key_slot="line", keymech={"pierce": 1.3}))
                js.append(bjob("th_can_ig", s, dest, s2_stats=NC2_STATS, m3=NC3, m4=NC4,
                               key_slot="igniter", keymech={"pierce": 1.3}))
                for x in ("cracked", "spray", "smelter", "tempered", "lance", "sink", "forge"):
                    js.append(bjob("th_exo_" + x, s, dest, s2_stats=NC2_STATS, m3=NC3, m4=NC4, exo=x))
            js.append(bjob("ion_today", s, dest, fuel="fuel_ion", s2_stats=NC2_STATS, m3=NC3, m4=NC4,
                           fuel_rule=ION_RULE))
            if dest != "rust_flats":
                js.append(bjob("ion_no_rule", s, dest, fuel="fuel_ion", s2_stats=NC2_STATS, m3=NC3, m4=NC4))
                for x in ("emp", "overload", "parallel", "field", "pulse"):
                    js.append(bjob("ion_exo_" + x, s, dest, fuel="fuel_ion", s2_stats=NC2_STATS, m3=NC3, m4=NC4,
                                   fuel_rule=ION_RULE, exo=x))
    run_stage("first", js)


def second() -> None:
    """Candidate mechanics for every Breaker slot: fuel line (2), Eats plate (fuel rule), shell burst & chain/half (3 & 4),
    five-piece (Seam vs Exposed), keystone (Can Opener shells vs Torch vs Wound), behaviors, and Thermite/Ion exotics."""
    BASE = dict(
        fuel_rule={"br_eats": 1.0},
        m2={"br_shell_fuel": 0.5},
        m3={"br_burst": 1.0, "br_radius": 150.0},
        m4={"br_burst": 2.0, "br_radius": 200.0, "br_chain": 1.0},
        five="seam",
        keymech={"br_can": 1.0},
    )
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def add(label, **kw):
                js.append(bjob(label, s, dest, **dict(BASE, **kw)))
            add("base")
            # Fuel rule (Eats plate)
            add("rule_none", fuel_rule={})
            add("rule_eats200", fuel_rule={"br_eats": 2.0})
            add("rule_eats_shells", fuel_rule={"br_eats": 1.0, "br_eats_shells": 1.0})
            add("rule_eats_all", fuel_rule={"br_eats": 1.0, "br_eats_all": 1.0})
            # 2-piece (Keeps it running)
            add("no_2", m2={})
            add("2_shell65", m2={"br_shell_fuel": 0.65})
            add("2_break25", m2={"br_break_fuel": 25.0})
            add("2_break50", m2={"br_break_fuel": 50.0})
            add("2_both", m2={"br_shell_fuel": 0.4, "br_break_fuel": 20.0})
            # 3 & 4-piece (Engine & Big rule)
            add("no_34", m3={}, m4={})
            add("no_4", m4={})
            add("burst_small", m3={"br_burst": 0.6, "br_radius": 150.0}, m4={"br_burst": 1.2, "br_radius": 200.0, "br_chain": 1.0})
            add("burst_no_self", m3={"br_burst": 1.0, "br_radius": 150.0, "br_self": 0.0},
                m4={"br_burst": 2.0, "br_radius": 200.0, "br_chain": 1.0, "br_self": 0.0})
            add("4_with_half", m4={"br_burst": 2.0, "br_radius": 200.0, "br_chain": 1.0, "br_half": 0.5})
            # Five-piece (Seam vs Exposed)
            add("no_five", five="none")
            add("five_cracked", five="cracked")
            # Keystone
            add("no_key", keymech={})
            add("key_line", key_slot="line", keymech={"br_can": 1.0})
            add("key_torch", keymech={"br_can": 1.5, "br_torch_narrow": 0.4})
            add("key_wound", keymech={"br_wound_key": 1.5})
            # Behaviors (worn alone in dregs slot)
            add("beh_none", muts=None)
            add("beh_shrapnel", muts={"pump": "dregs"}, behmech={"br_shrapnel": 25.0})
            add("beh_sunder", muts={"pump": "dregs"}, behmech={"br_sunder": 0.6})
            add("beh_pry", muts={"pump": "dregs"}, behmech={"br_pry": 0.25})
            # Exotics on top of base
            for x in ("cracked", "spray", "smelter", "tempered"):
                add("exo_" + x, exo=x)
            # Ion Gel lean check on same Breaker kit
            js.append(bjob("ion_base", s, dest, fuel="fuel_ion", fuel_rule=ION_RULE,
                           m2=BASE["m2"], m3=BASE["m3"], m4=BASE["m4"], five="seam", keymech={"br_can": 1.0}))
            for x in ("emp", "overload"):
                js.append(bjob("ion_exo_" + x, s, dest, fuel="fuel_ion", fuel_rule=ION_RULE,
                               m2=BASE["m2"], m3=BASE["m3"], m4=BASE["m4"], five="seam", keymech={"br_can": 1.0}, exo=x))
    run_stage("second", js)


def third() -> None:
    """Slag Feed (2-piece fuel surge on break + shell hit), White-Hot (five-piece decaying shell-break temper),
    Eats plate soft (Thermite rule), Can Opener on chassis (zero slot collision), and all 5 Breaker exotics."""
    M2 = {"br_shell_fuel": 0.5, "br_forge_s": 6.0, "br_forge_fuel": 0.75, "br_break_fuel": 25.0}
    M3 = {"br_burst": 1.0, "br_radius": 150.0}
    M4 = {"br_burst": 2.0, "br_radius": 200.0, "br_chain": 1.0, "br_half": 0.5}
    KEY = {"br_can": 1.0}
    RULE = {"br_eats_soft": 1.0}
    js = []
    for s in SEEDS:
        for dest in PLACES:
            def th(label, **kw):
                base = dict(fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis", keymech=KEY)
                js.append(bjob(label, s, dest, **dict(base, **kw)))
            th("th_kit")
            th("th_kit_cap6", rules={"TEMPER_PER": 1.0, "TEMPER_CAP": 6.0})
            th("th_kit_can15", keymech={"br_can": 1.5})
            th("th_kit_cap6_can15", keymech={"br_can": 1.5}, rules={"TEMPER_PER": 1.2, "TEMPER_CAP": 6.0})
            if dest != "rust_flats":
                th("th_no_rule", fuel_rule={})
                th("th_no_2", m2={})
                th("th_no_34", m3={}, m4={})
                th("th_no_4", m4={})
                th("th_no_five", five="none")
                th("th_five_seam", five="seam")
                th("th_no_key", key_slot="", keymech={})
                # Exotics on chassis-keystone kit (zero slot collision!)
                th("th_exo_spray", exo="spray")
                th("th_exo_cracked_shipped", exo="cracked")
                th("th_exo_cracked_jump", exo="cracked",
                   xmech={"br_crack_jump": 1.5, "br_crack_jump_links": 3.0, "br_crack_jump_r": 160.0, "br_crack_jump_stun": 1.5})
                th("th_exo_tempered_5s", exo="tempered",
                   xmech={"br_exo_temper": 1.5, "br_exo_temper_s": 5.0})
                th("th_exo_smelter", exo="smelter")
                # Ion Gel lean check
                js.append(bjob("ion_kit", s, dest, fuel="fuel_ion", fuel_rule=ION_RULE,
                               m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis", keymech=KEY))
                js.append(bjob("ion_exo_emp", s, dest, fuel="fuel_ion", fuel_rule=ION_RULE,
                               m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis", keymech=KEY, exo="emp"))
                js.append(bjob("ion_exo_overload", s, dest, fuel="fuel_ion", fuel_rule=ION_RULE,
                               m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis", keymech=KEY, exo="overload"))
    run_stage("third", js)


def fourth() -> None:
    """Trimming the no-exotic kit into the 32.5-33.5 band so exotics lift it to 35.0 at junk_bazaar,
    and measuring every piece, behavior, and Thermite/Ion Gel exotic in the responsive band."""
    M2 = {"br_shell_fuel": 0.45, "br_forge_s": 4.5, "br_forge_fuel": 0.65, "br_break_fuel": 20.0}
    M3 = {"br_burst": 0.8, "br_radius": 150.0}
    M4 = {"br_burst": 1.6, "br_radius": 200.0, "br_chain": 1.0, "br_half": 0.5}
    KEY = {"br_can": 1.0}
    RULE = {"br_eats_soft": 0.8}
    R_LOW = {"TEMPER_PER": 0.35, "TEMPER_CAP": 1.4, "TEMPER_LEAK": 0.22}
    R_MID = {"TEMPER_PER": 0.50, "TEMPER_CAP": 2.0, "TEMPER_LEAK": 0.20}
    CRACK_JUMP = {"br_crack_jump": 1.5, "br_crack_jump_links": 3.0, "br_crack_jump_r": 160.0, "br_crack_jump_stun": 1.5}
    TEMP_EXO = {"br_exo_temper": 1.2, "br_exo_temper_s": 5.0}
    js = []
    for s in SEEDS:
        for dest in PLACES:
            def th(label, rules=R_LOW, **kw):
                base = dict(fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis", keymech=KEY, rules=rules)
                js.append(bjob(label, s, dest, **dict(base, **kw)))
            # Compare two trim bands (no exotic vs Cracked Open / Spray / Tempered)
            th("low_none", R_LOW)
            th("low_cracked", R_LOW, exo="cracked", xmech=CRACK_JUMP)
            th("low_spray", R_LOW, exo="spray", xmech={"x_spray": 2.5, "x_spray_r": 160.0})
            th("low_tempered", R_LOW, exo="tempered", xmech=TEMP_EXO)
            th("mid_none", R_MID)
            th("mid_cracked", R_MID, exo="cracked", xmech=CRACK_JUMP)
            th("mid_spray", R_MID, exo="spray", xmech={"x_spray": 2.5, "x_spray_r": 160.0})
            th("mid_tempered", R_MID, exo="tempered", xmech=TEMP_EXO)
            if dest != "rust_flats":
                th("low_spray_shipped", R_LOW, exo="spray")
                th("low_cracked_shipped", R_LOW, exo="cracked")
                # Piece-by-piece ablation on low_cracked
                def abl(label, **kw):
                    th("abl_" + label, R_LOW, **dict(dict(exo="cracked", xmech=CRACK_JUMP), **kw))
                abl("no_rule", fuel_rule={})
                abl("no_2", m2={})
                abl("no_34", m3={}, m4={})
                abl("no_4", m4={})
                abl("no_five", five="none")
                abl("no_key", key_slot="", keymech={})
                abl("no_beh", muts=None)
                # Breaker's two candidate behaviors (own: Shrapnel; lend: Sunder) replacing Marked+Deadeye
                js.append(bjob("low_beh_both", s, dest, fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper",
                               key_slot="chassis", keymech=KEY, rules=R_LOW, exo="cracked", xmech=CRACK_JUMP,
                               muts={"pump": "dregs", "igniter": "dregs"},
                               behmech={"br_shrapnel": 20.0, "br_sunder": 0.4}))
                js.append(bjob("low_beh_shrapnel", s, dest, fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper",
                               key_slot="chassis", keymech=KEY, rules=R_LOW, muts={"pump": "dregs"},
                               behmech={"br_shrapnel": 25.0}))
                js.append(bjob("low_beh_sunder", s, dest, fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper",
                               key_slot="chassis", keymech=KEY, rules=R_LOW, muts={"pump": "dregs"},
                               behmech={"br_sunder": 0.5}))
                # Ion Gel lean check in the same band
                def ion(label, **kw):
                    base_i = dict(fuel="fuel_ion", fuel_rule=ION_RULE, m2=M2, m3=M3, m4=M4, five="temper",
                                  key_slot="chassis", keymech=KEY, rules=R_LOW)
                    js.append(bjob(label, s, dest, **dict(base_i, **kw)))
                ion("ion_low_none")
                ion("ion_low_emp_shipped", exo="emp")
                ion("ion_low_emp_big", exo="emp", xmech={"x_emp": 1.5, "x_emp_r": 180.0})
                ion("ion_low_overload_shipped", exo="overload")
                ion("ion_low_overload_big", exo="overload", xmech={"x_overload": 2.5, "x_overload_r": 160.0, "x_overload_stun": 1.5})
    run_stage("fourth", js)


def fifth() -> None:
    """Four-seed final sizing across all three places (junk_bazaar, sewer_delta, rust_flats), plus full piece-by-piece
    ablation, both Breaker behaviors (Shrapnel + Sunder), and all 5 Breaker exotics (3 Thermite + 2 Ion Gel)."""
    M2 = {"br_shell_fuel": 0.45, "br_forge_s": 4.0, "br_forge_fuel": 0.65, "br_break_fuel": 20.0}
    M3 = {"br_burst": 0.75, "br_radius": 150.0}
    M4 = {"br_burst": 1.5, "br_radius": 200.0, "br_chain": 1.0, "br_half": 0.5}
    KEY = {"br_can": 1.0}
    RULE = {"br_eats_soft": 0.75}
    RULES = {"TEMPER_PER": 0.25, "TEMPER_CAP": 1.0, "TEMPER_LEAK": 0.22}
    BEH_BOTH = {"br_shrapnel": 30.0, "br_shrapnel_n": 4.0, "br_shrapnel_r": 400.0, "br_sunder": 0.5}
    X_CRACKED = {"br_crack_jump": 2.0, "br_crack_jump_links": 3.0, "br_crack_jump_r": 180.0, "br_crack_jump_stun": 1.5}
    X_SPRAY = {"br_spray_stacks": 80.0, "br_spray_r": 350.0}
    X_TEMPERED = {"br_exo_temper": 0.8, "br_exo_temper_s": 4.5}
    X_EMP = {"br_emp": 0.75, "br_emp_r": 320.0, "br_emp_stun": 1.5}
    X_OVERLOAD = {"br_overload": 1.5, "br_overload_r": 180.0, "br_overload_stun": 1.5, "br_overload_s": 6.0}
    js = []
    for s in FOUR:
        for dest in PLACES:
            def th(label, muts={"pump": "dregs"}, behmech=BEH_BOTH, **kw):
                base = dict(fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis",
                            keymech=KEY, rules=RULES, muts=muts, behmech=behmech)
                js.append(bjob(label, s, dest, **dict(base, **kw)))
            th("th_no_exo")
            th("th_exo_cracked", exo="cracked", xmech=X_CRACKED)
            th("th_exo_spray", exo="spray", xmech=X_SPRAY)
            th("th_exo_tempered", exo="tempered", xmech=X_TEMPERED)
            # Ion Gel lean (2 Breaker exotics: EMP, Overload)
            def ion(label, **kw):
                base_i = dict(fuel="fuel_ion", fuel_rule=ION_RULE, m2=M2, m3=M3, m4=M4, five="temper",
                              key_slot="chassis", keymech=KEY, rules=RULES, muts={"pump": "dregs"}, behmech=BEH_BOTH)
                js.append(bjob(label, s, dest, **dict(base_i, **kw)))
            ion("ion_no_exo")
            ion("ion_exo_emp", exo="emp", xmech=X_EMP)
            ion("ion_exo_overload", exo="overload", xmech=X_OVERLOAD)
            if dest != "rust_flats":
                # Full piece-by-piece worth on 4 seeds against th_exo_cracked
                def abl(label, **kw):
                    th("abl_" + label, **dict(dict(exo="cracked", xmech=X_CRACKED), **kw))
                abl("no_rule", fuel_rule={})
                abl("no_2", m2={})
                abl("no_34", m3={}, m4={})
                abl("no_4", m4={})
                abl("no_five", five="none")
                abl("no_key", key_slot="", keymech={})
                abl("no_beh", muts=None, behmech=None)
                abl("beh_shrapnel_only", behmech={"br_shrapnel": 30.0, "br_shrapnel_n": 4.0, "br_shrapnel_r": 400.0})
                abl("beh_sunder_only", behmech={"br_sunder": 0.5})
    run_stage("fifth", js)


def sixth() -> None:
    """Final 4-seed verification with non-cascading Cracked Open, molten Spray, Tempered, EMP, Overload,
    and full piece-by-piece ablations centered on Threat 35 at junk_bazaar."""
    M2 = {"br_shell_fuel": 0.45, "br_forge_s": 4.5, "br_forge_fuel": 0.65, "br_break_fuel": 20.0}
    M3 = {"br_burst": 0.8, "br_radius": 150.0}
    M4 = {"br_burst": 1.6, "br_radius": 200.0, "br_chain": 1.0, "br_half": 0.5}
    KEY = {"br_can": 1.0}
    RULE = {"br_eats_soft": 0.8}
    RULES = {"TEMPER_PER": 0.30, "TEMPER_CAP": 1.2, "TEMPER_LEAK": 0.22}
    BEH_BOTH = {"br_shrapnel": 35.0, "br_shrapnel_n": 4.0, "br_shrapnel_r": 400.0, "br_sunder": 0.5}
    X_CRACKED = {"br_crack_jump": 1.5, "br_crack_jump_links": 2.0, "br_crack_jump_r": 180.0, "br_crack_jump_stun": 1.5}
    X_SPRAY = {"br_spray_stacks": 120.0, "br_spray_mult": 2.0, "br_spray_r": 350.0}
    X_TEMPERED = {"br_exo_temper": 1.0, "br_exo_temper_s": 4.5}
    X_EMP = {"br_emp": 0.75, "br_emp_r": 320.0, "br_emp_stun": 1.5}
    X_OVERLOAD = {"br_overload": 1.5, "br_overload_r": 180.0, "br_overload_stun": 1.5, "br_overload_s": 6.0}
    js = []
    for s in FOUR:
        for dest in PLACES:
            def th(label, muts={"pump": "dregs", "igniter": "marked"}, behmech=BEH_BOTH, **kw):
                base = dict(fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis",
                            keymech=KEY, rules=RULES, muts=muts, behmech=behmech)
                js.append(bjob(label, s, dest, **dict(base, **kw)))
            th("th_no_exo")
            th("th_exo_cracked", exo="cracked", xmech=X_CRACKED)
            th("th_exo_spray", exo="spray", xmech=X_SPRAY)
            th("th_exo_tempered", exo="tempered", xmech=X_TEMPERED)
            def ion(label, **kw):
                base_i = dict(fuel="fuel_ion", fuel_rule=ION_RULE, m2=M2, m3=M3, m4=M4, five="temper",
                              key_slot="chassis", keymech=KEY, rules=RULES, muts={"pump": "dregs", "igniter": "marked"}, behmech=BEH_BOTH)
                js.append(bjob(label, s, dest, **dict(base_i, **kw)))
            ion("ion_no_exo")
            ion("ion_exo_emp", exo="emp", xmech=X_EMP)
            ion("ion_exo_overload", exo="overload", xmech=X_OVERLOAD)
            if dest != "rust_flats":
                def abl(label, **kw):
                    th("abl_" + label, **dict(dict(exo="cracked", xmech=X_CRACKED), **kw))
                abl("no_rule", fuel_rule={})
                abl("no_2", m2={})
                abl("no_34", m3={}, m4={})
                abl("no_4", m4={})
                abl("no_five", five="none")
                abl("no_key", key_slot="", keymech={})
                abl("no_beh", muts=None, behmech=None)
    run_stage("sixth", js)


def seventh() -> None:
    """Final 4-seed table for Breaker: non-executing area Cracked Open, molten Spray, Tempered, EMP, Overload,
    and clean piece-by-piece ablations against the sized kit."""
    M2 = {"br_shell_fuel": 0.45, "br_forge_s": 4.5, "br_forge_fuel": 0.65, "br_break_fuel": 20.0}
    M3 = {"br_burst": 0.75, "br_radius": 150.0}
    M4 = {"br_burst": 1.5, "br_radius": 200.0, "br_chain": 1.0, "br_half": 0.5}
    KEY = {"br_can": 1.0}
    RULE = {"br_eats_soft": 0.75}
    RULES = {"TEMPER_PER": 0.25, "TEMPER_CAP": 1.0, "TEMPER_LEAK": 0.22}
    BEH_BOTH = {"br_shrapnel": 35.0, "br_shrapnel_n": 4.0, "br_shrapnel_r": 400.0, "br_sunder": 0.5}
    X_CRACKED = {"br_crack_jump": 2.0, "br_crack_jump_r": 180.0, "br_crack_jump_stun": 2.0}
    X_SPRAY = {"br_spray_stacks": 140.0, "br_spray_mult": 2.0, "br_spray_r": 350.0}
    X_TEMPERED = {"br_exo_temper": 1.1, "br_exo_temper_s": 5.0}
    X_EMP = {"br_emp": 0.65, "br_emp_r": 320.0, "br_emp_stun": 1.5}
    X_OVERLOAD = {"br_overload": 1.3, "br_overload_r": 180.0, "br_overload_stun": 1.5, "br_overload_s": 6.0}
    js = []
    for s in FOUR:
        for dest in PLACES:
            def th(label, muts={"pump": "dregs", "igniter": "marked"}, behmech=BEH_BOTH, **kw):
                base = dict(fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis",
                            keymech=KEY, rules=RULES, muts=muts, behmech=behmech)
                js.append(bjob(label, s, dest, **dict(base, **kw)))
            th("th_no_exo")
            th("th_exo_cracked", exo="cracked", xmech=X_CRACKED)
            th("th_exo_spray", exo="spray", xmech=X_SPRAY)
            th("th_exo_tempered", exo="tempered", xmech=X_TEMPERED)
            def ion(label, **kw):
                base_i = dict(fuel="fuel_ion", fuel_rule=ION_RULE, m2=M2, m3=M3, m4=M4, five="temper",
                              key_slot="chassis", keymech=KEY, rules=RULES, muts={"pump": "dregs", "igniter": "marked"}, behmech=BEH_BOTH)
                js.append(bjob(label, s, dest, **dict(base_i, **kw)))
            ion("ion_no_exo")
            ion("ion_exo_emp", exo="emp", xmech=X_EMP)
            ion("ion_exo_overload", exo="overload", xmech=X_OVERLOAD)
            if dest != "rust_flats":
                def abl(label, **kw):
                    th("abl_" + label, **dict(dict(exo="cracked", xmech=X_CRACKED), **kw))
                abl("no_rule", fuel_rule={})
                abl("no_2", m2={})
                abl("no_34", m3={}, m4={})
                abl("no_4", m4={})
                abl("no_five", five="none")
                abl("no_key", key_slot="", keymech={})
                abl("no_beh", muts=None, behmech=None)
    run_stage("seventh", js)


def eighth() -> None:
    """Final 4-seed verification slate for Breaker: extending Slag Feed window on multi-breaks so 3 & 4 never shorten
    fuel uptime, all 5 Breaker exotics (Tempered, Spray, Cracked Open; EMP, Overload), and full piece-by-piece ablations."""
    M2 = {"br_shell_fuel": 0.45, "br_forge_s": 3.0, "br_forge_max": 8.0, "br_forge_fuel": 0.65, "br_break_fuel": 20.0}
    M3 = {"br_burst": 0.8, "br_radius": 150.0}
    M4 = {"br_burst": 1.6, "br_radius": 200.0, "br_chain": 1.0, "br_half": 0.5}
    KEY = {"br_can": 1.0}
    RULE = {"br_eats_soft": 0.75}
    RULES = {"TEMPER_PER": 0.22, "TEMPER_CAP": 0.9, "TEMPER_LEAK": 0.22}
    BEH_BOTH = {"br_shrapnel": 35.0, "br_shrapnel_n": 4.0, "br_shrapnel_r": 400.0, "br_sunder": 0.5}
    X_CRACKED = {"br_crack_jump": 1.5, "br_crack_jump_r": 180.0, "br_crack_jump_stun": 2.0}
    X_SPRAY = {"br_spray_stacks": 160.0, "br_spray_mult": 2.5, "br_spray_r": 350.0}
    X_TEMPERED = {"br_exo_temper": 0.9, "br_exo_temper_s": 4.5}
    X_EMP = {"br_emp": 0.65, "br_emp_r": 320.0, "br_emp_stun": 1.5}
    X_OVERLOAD = {"br_overload": 1.2, "br_overload_r": 180.0, "br_overload_stun": 1.5, "br_overload_s": 6.0}
    js = []
    for s in FOUR:
        for dest in PLACES:
            def th(label, muts={"pump": "dregs", "igniter": "marked"}, behmech=BEH_BOTH, **kw):
                base = dict(fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis",
                            keymech=KEY, rules=RULES, muts=muts, behmech=behmech)
                js.append(bjob(label, s, dest, **dict(base, **kw)))
            th("th_no_exo")
            th("th_exo_tempered", exo="tempered", xmech=X_TEMPERED)
            th("th_exo_spray", exo="spray", xmech=X_SPRAY)
            th("th_exo_cracked", exo="cracked", xmech=X_CRACKED)
            def ion(label, **kw):
                base_i = dict(fuel="fuel_ion", fuel_rule=ION_RULE, m2=M2, m3=M3, m4=M4, five="temper",
                              key_slot="chassis", keymech=KEY, rules=RULES, muts={"pump": "dregs", "igniter": "marked"}, behmech=BEH_BOTH)
                js.append(bjob(label, s, dest, **dict(base_i, **kw)))
            ion("ion_no_exo")
            ion("ion_exo_emp", exo="emp", xmech=X_EMP)
            ion("ion_exo_overload", exo="overload", xmech=X_OVERLOAD)
            if dest != "rust_flats":
                def abl(label, **kw):
                    th("abl_" + label, **dict(dict(exo="tempered", xmech=X_TEMPERED), **kw))
                abl("no_rule", fuel_rule={})
                abl("no_2", m2={})
                abl("no_34", m3={}, m4={})
                abl("no_4", m4={})
                abl("no_five", five="none")
                abl("no_key", key_slot="", keymech={})
                abl("no_beh", muts=None, behmech=None)
    run_stage("eighth", js)


def ninth() -> None:
    """Confirm 3 & 4's true load-bearing worth across all 3 places (including rust_flats) on the no-exotic base,
    as data7.py prescribes (below the Threat-36 compression ceiling)."""
    M2 = {"br_shell_fuel": 0.45, "br_forge_s": 3.0, "br_forge_max": 8.0, "br_forge_fuel": 0.65, "br_break_fuel": 20.0}
    M3 = {"br_burst": 1.0, "br_radius": 150.0}
    M4 = {"br_burst": 2.0, "br_radius": 200.0, "br_chain": 1.0, "br_half": 0.5}
    KEY = {"br_can": 1.0}
    RULE = {"br_eats_soft": 0.6}
    RULES = {"TEMPER_PER": 0.20, "TEMPER_CAP": 0.8, "TEMPER_LEAK": 0.25}
    BEH_BOTH = {"br_shrapnel": 35.0, "br_shrapnel_n": 4.0, "br_shrapnel_r": 400.0, "br_sunder": 0.35}
    X_CRACKED = {"br_crack_jump": 1.5, "br_crack_jump_r": 180.0, "br_crack_jump_stun": 2.0}
    X_SPRAY = {"br_spray_stacks": 160.0, "br_spray_mult": 2.5, "br_spray_r": 350.0}
    X_TEMPERED = {"br_exo_temper": 1.0, "br_exo_temper_s": 4.5}
    js = []
    for s in FOUR:
        for dest in PLACES:
            def th(label, muts={"pump": "dregs", "igniter": "marked"}, behmech=BEH_BOTH, **kw):
                base = dict(fuel_rule=RULE, m2=M2, m3=M3, m4=M4, five="temper", key_slot="chassis",
                            keymech=KEY, rules=RULES, muts=muts, behmech=behmech)
                js.append(bjob(label, s, dest, **dict(base, **kw)))
            th("kit_no_exo")
            th("exo_tempered", exo="tempered", xmech=X_TEMPERED)
            th("exo_spray", exo="spray", xmech=X_SPRAY)
            th("exo_cracked", exo="cracked", xmech=X_CRACKED)
            th("no_rule", fuel_rule={})
            th("no_2", m2={})
            th("no_34", m3={}, m4={})
            th("no_4", m4=M3)
            th("no_five", five="none")
            th("no_key", key_slot="", keymech={})
            th("no_beh", muts=None, behmech=None)
    run_stage("ninth", js)


if __name__ == "__main__":
    globals()[sys.argv[1] if len(sys.argv) > 1 else "first"]()
