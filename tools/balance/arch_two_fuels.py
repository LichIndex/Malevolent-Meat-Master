"""LAB (archetypes): the Two-Fuels family, lab first. Reactor (Test Kitchen), Combo (Bandolier), and the 42-cell ordered pair grid.
Nothing here ships: all new rules live in scripts/run/run_arch_rules.gd and stay inert without lab overrides.
    $env:GODOT="C:\\Game Dev\\Godot\\Godot_v4.7.2-stable_win64_console.exe"; python tools/balance/arch_two_fuels.py first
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
ALL_FUELS = ("fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch", "fuel_rad", "fuel_fryer")

# Survey 3 B6: lanes are handling only
LANES_OFF = {
    "bloom": {"mechanics": {"near_pct": 0.0, "near_range": 0.0}},
    "stoker": {"mechanics": {"stoker": 0.0, "stoker_cap": 0.0}},
    "fan": {"mechanics": {"fan_bonus": 0.0}},
    "lance": {"mechanics": {"far_bonus": 0.0}},
    "carousel": {"mechanics": {"swap_bonus": 0.0, "swap_bonus_seconds": 0.0}},
    "flash": {"mechanics": {"flash_bonus": 0.0}},
}

T5_BASE = {
    "glacier": "low", "hellmouth": "hot", "whole_hog": "none",
    "meltdown": "far", "slow_cooker": "low", "boiler_room": "hot",
    "deep_fryer": "frenzy", "oven_mitts": "mitt", "freezer": "cold",
    "potluck": "plate", "grease": "none", "nutcracker": "temper",
    "test_kitchen": "eureka", "bandolier": "swap", "moonshine_run": "swap",
}

KEY_AT = {
    "line": "key_can_opener", "filter": "key_double_distill", "nozzle": "key_feeding_frenzy",
    "shroud": "key_fever_grip", "igniter": "key_flashpoint", "chassis": "key_gatling_drum",
    "pump": "key_reaction_chamber",
}

FUEL_RULES = {
    "fuel_lard": {"pour_fuel": 0.3, "pour_s": 2.5},
    "fuel_napalm": {"clings": 1.0, "cling_more": 1.0},
    "fuel_thermite": {"br_eats_soft": 0.6},
    "fuel_ion": {"chg": 3.0, "chg_fill": 4.0, "chg_spend": 3.0},
    "fuel_hooch": {"go_up": 0.5},
    "fuel_rad": {"age_bonus": 0.12, "age_cap": 0.8},
    "fuel_fryer": {"frenzy": 0.03, "frenzy_cap": 1.0, "frenzy_free": 1.0, "streak_leak": 0.07},
}

# One pair exotic per fuel (Survey 3 B3)
PAIR_EXO = {
    "slick":    ("exo_lard_shroud_1",     "shroud",  "fuel_lard",     {"rx_fuel_pair": 0.65, "rx_slick_fuel": 10.0}),
    "never":    ("exo_napalm_line_3",     "line",    "fuel_napalm",   {"rx_fuel_pair": 0.55, "rx_never_hold": 1.0, "rx_never_mult": 0.25}),
    "smelter":  ("exo_thermite_line_3",   "line",    "fuel_thermite", {"rx_fuel_pair": 0.50, "rx_smelt_fuel": 10.0, "rx_smelt_shred": 0.05}),
    "parallel": ("exo_ion_chassis_3",     "chassis", "fuel_ion",      {"rx_fuel_pair": 0.40, "rx_parallel": 1.0}),
    "chaser":   ("exo_hooch_filter_2",    "filter",  "fuel_hooch",    {"rx_fuel_pair": 0.50, "rx_chaser": 0.65, "rx_chaser_units": 45.0, "rx_chaser_min_s": 0.8}),
    "glow":     ("exo_rad_shroud_1",      "shroud",  "fuel_rad",      {"rx_fuel_pair": 0.40, "rx_rad_age": 0.5}),
    "tender":   ("exo_fryer_filter_2",    "filter",  "fuel_fryer",    {"rx_fuel_pair": 0.60, "rx_tender": 0.65}),
}

_ads = None


def ads() -> dict:
    global _ads
    if _ads is None:
        L.WORK.mkdir(parents=True, exist_ok=True)
        path = L.WORK / "ads0986.json"
        if not path.exists():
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


DEFAULT_LANES_2 = {
    "line": "gusher", "nozzle": "fan", "chassis": "carousel",
    "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink",
}
DEFAULT_LANES_3 = dict(DEFAULT_LANES_2, chassis="rack")


def build_two_kit(fuels: list[str], set_id: str, key_slot="", exo="", muts=None, aff_ids=None, lanes_override=None) -> dict:
    c = L.content()
    aff = [[x, affix_value(x, ROLL, QPOWER[4])] for x in (aff_ids or AFF)]
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"][set_id]["pieces"]}
    base_lanes = dict(DEFAULT_LANES_3 if len(fuels) >= 3 else DEFAULT_LANES_2)
    if lanes_override:
        base_lanes.update(lanes_override)
    mm = dict(muts or {})
    xid, xslot, _, _ = PAIR_EXO[exo] if exo else ("", "", "", {})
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
            parts[slot] = L.item(xid, 4, aff, beh) + [{"lane": base_lanes[slot], "tier": 5, "temper": 10}]
        elif slot in plain:
            parts[slot] = L.item(f"{slot}_{base_lanes[slot]}_t5", 4, aff, beh) + [{"plus": True, "temper": 10}]
        else:
            parts[slot] = L.item(pieces[slot], 4, aff, beh) + [{"lane": base_lanes[slot], "tier": 5, "plus": True, "temper": 10}]
    still = [10, 10, STILL[2]]
    return L.build(parts, [(f, None) for f in fuels], {f: list(still) for f in fuels}, armor="armor_fridge")


def tjob(label: str, seed: int, dest: str, fuels: list[str], set_id: str,
         m2=None, s2_stats=None, m3=None, m4=None, five="none",
         key_slot="", keymech=None, keylines=None, exo="", xmech=None, xstats=None,
         use_fuel_rules=True, pair_grid=1, muts=None, behmech=None, bot=None, rules=None, lanes_override=None) -> dict:
    actual_kslot = key_slot
    m4_eff = dict(m4 or {})
    if exo and PAIR_EXO[exo][1] == key_slot:
        actual_kslot = ""
        if keymech:
            m4_eff.update(keymech)
    b = build_two_kit(fuels, set_id, key_slot=actual_kslot, exo=exo, muts=muts, lanes_override=lanes_override)
    j = L.job(f"{label}|{dest}|{seed}", b, seed, dest=dest, cap=3000.0, start_threat=START,
              upgrades={"workbench": 14}, bot=bot, tags={})
    t5 = dict(T5_BASE, **{set_id: five})
    f_ov = {f: {"mechanics": dict(FUEL_RULES[f]) if use_fuel_rules else {}} for f in fuels}
    ov = {
        "archetypes": dict(LANES_OFF),
        "rules": dict({"T5FX": t5, "PAIR_GRID": pair_grid, "SET_BONUS_MULT": dict({
            "hellmouth": 0.0, "grease": 0.0, "deep_fryer": 0.3, "moonshine_run": 0.0,
            "glacier": 1.2, "meltdown": 1.2, "slow_cooker": 1.4, "boiler_room": 1.6,
            "bandolier": 0.0, "tesla": 2.0, "hot_plate": 1.0, "nutcracker": 0.5,
            "whole_hog": 1.0, "last_call": 1.0, "freezer": 0.0, "potluck": 0.0,
            "test_kitchen": 0.0, "oven_mitts": 0.0
        })}, **(rules or {})),
        "sets": {
            set_id: {
                "2": dict({"_replace": True, "mechanics": dict(m2 or {})},
                          **({"stats": dict(s2_stats)} if s2_stats else {})),
                "3": {"_replace": True, "mechanics": dict(m3 or {})},
                "4": {"_replace": True, "mechanics": m4_eff},
            }
        },
        "exotics": {},
        "fuels": f_ov,
        "keystones": {},
    }
    if behmech is not None:
        ov["behaviors"] = {"dregs": dict({"dregs": 0.0}, **behmech)}
    if actual_kslot:
        kname = KEY_AT[actual_kslot].replace("key_", "")
        ov["keystones"][kname] = {"_replace": True, "mechanics": dict(keymech or {}), "lines": list(keylines or [])}
    if exo:
        xid, _, _, def_xm = PAIR_EXO[exo]
        ov["exotics"][xid] = {
            "mechanics": dict(xmech if xmech is not None else def_xm),
            "stats": dict(xstats or ({"flow_pct": 0.35} if PAIR_EXO[exo][1] == "line" else {})),
            "text": "LAB PAIR EXOTIC",
        }
    j["overrides"] = ov
    return j


def run_stage(name: str, jobs: list) -> None:
    RESULTS.mkdir(parents=True, exist_ok=True)
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"arch_two_fuels_{name}")
    csv_path = RESULTS / f"arch_two_fuels_{name}_runs.csv"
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
        stats_by[lab]["swaps_m"].append(float(r["swaps"]) * 60.0 / t)
    places = [p for p in PLACES if any(p in v for v in by_label.values())]
    hdr = f"{'label':<34}" + "".join(f"{p:>13}" for p in places) + f"{'units_s':>9}{'uptime':>8}{'dry':>7}{'cool':>7}{'swp/m':>7}"
    print(hdr)
    print("-" * len(hdr))
    for lab in sorted(by_label.keys()):
        line = f"{lab:<34}"
        for p in places:
            vals = by_label[lab].get(p, [])
            line += f"{statistics.mean(vals):>13.1f}" if vals else f"{'-':>13}"
        for k, w in (("units_s", 9), ("uptime", 8), ("dry", 7), ("cooling", 7), ("swaps_m", 7)):
            vals = stats_by[lab][k]
            line += f"{statistics.mean(vals):>{w}.2f}" if vals else f"{'-':>{w}}"
        print(line)


def first() -> None:
    """Today's Test Kitchen, Bandolier, and Moonshine Run builds; base 42-pair grid vs old reactions;
    and first full candidate kits + ablations for Reactor (Reaction Chamber vs Gatling Drum) and Combo."""
    RX_M2 = {"rx_pop_fuel": 8.0, "rx_pop_fuel_cap": 60.0, "rx_pop_cool": 0.04}
    RX_M3 = {"rx_pop_mult": 1.2, "rx_cd": 0.5, "rx_pair_cd": 1.0}
    RX_M4 = {"rx_pop_mult": 1.2, "rx_cd": 0.5, "rx_pair_cd": 1.0, "rx_chain": 3.0, "rx_chain_r": 180.0}
    RX_BEH = {"rx_catalytic": 0.5, "rx_mix_hit": 0.35}
    RX_CHAMBER = {"rx_chamber_pop": 1.2, "rx_chamber_cd": 0.6, "rx_chamber_s": 2.5}
    RX_GATLING = {"gatling": 1.0, "gatling_mult": 0.65}

    CB_M2 = {"cb_fast_swap": 1.0, "cb_swap_free": 0.55, "cb_swap_free_s": 2.0, "cb_swap_cool": 0.4}
    CB_M3 = {"cb_mark_pow": 1.5, "cb_mark_dur": 0.5}
    CB_M4 = {"cb_mark_pow": 1.5, "cb_mark_dur": 0.5, "cb_primer": 1.0, "cb_primer_n": 50.0, "cb_mark_spread": 140.0}
    CB_BEH = {"cb_follow": 0.35, "cb_primed": 0.35}
    CB_KEY = {"cb_distill": 1.0, "cb_prime_need": 1.2, "cb_distill_s": 3.0, "cb_stall": 0.25, "cb_stall_after": 4.0}

    js = []
    for s in SEEDS:
        js += today_jobs("test_kitchen", s)
        js += today_jobs("bandolier", s)
        js += today_jobs("moonshine_run", s)
        for dest in PLACES:
            # Base two-fuel comparison (no set rules): Old reactions vs New 42-pair grid
            js.append(tjob("plain_old_react", s, dest, ["fuel_napalm", "fuel_hooch"], "test_kitchen", pair_grid=0))
            js.append(tjob("plain_grid42", s, dest, ["fuel_napalm", "fuel_hooch"], "test_kitchen", pair_grid=1))

            # Reactor — Reaction Chamber (2 fuels, alternating pilot) vs Gatling Drum (2 & 3 fuels)
            def rx(label, fuels=["fuel_napalm", "fuel_hooch"], bot={"reactor": True}, key_slot="pump",
                   keymech=RX_CHAMBER, keylines=[{"stat": "heat_pct", "amount": 0.15, "step": 0.0, "benefit": False}],
                   muts={"igniter": "dregs", "shroud": "marked"}, behmech=RX_BEH, **kw):
                base = dict(m2=RX_M2, m3=RX_M3, m4=RX_M4, five="cascade", key_slot=key_slot,
                            keymech=keymech, keylines=keylines, muts=muts, behmech=behmech, bot=bot)
                js.append(tjob("rx_" + label, s, dest, fuels, "test_kitchen", **dict(base, **kw)))

            rx("chamber_napho")
            rx("chamber_thion", fuels=["fuel_thermite", "fuel_ion"])
            rx("chamber_today_bot", bot=None)
            rx("gatling_2f", key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.6, "step": 0.0, "benefit": False}], bot=None)
            rx("gatling_3f", fuels=["fuel_fryer", "fuel_hooch", "fuel_thermite"], key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.6, "step": 0.0, "benefit": False}], bot=None)
            if dest != "rust_flats":
                rx("no_2", m2={})
                rx("no_34", m3={}, m4={})
                rx("no_4", m4=RX_M3)
                rx("no_five", five="none")
                rx("no_key", key_slot="", keymech={}, keylines=[])
                rx("no_beh", muts=None, behmech=None)
                rx("exo_chaser", exo="chaser")
                rx("exo_never", exo="never")

            # Combo — Prime with Tank 0, Swap, Finish with Tank 1
            def cb(label, fuels=["fuel_thermite", "fuel_hooch"], bot={"combo": True}, key_slot="filter",
                   keymech=CB_KEY, muts={"pump": "dregs", "igniter": "marked"}, behmech=CB_BEH, **kw):
                base = dict(m2=CB_M2, m3=CB_M3, m4=CB_M4, five="finisher", key_slot=key_slot,
                            keymech=keymech, muts=muts, behmech=behmech, bot=bot)
                js.append(tjob("cb_" + label, s, dest, fuels, "bandolier", **dict(base, **kw)))

            cb("th_ho")
            cb("rad_ion", fuels=["fuel_rad", "fuel_ion"])
            cb("lard_fry", fuels=["fuel_lard", "fuel_fryer"])
            cb("today_bot", bot=None)
            if dest != "rust_flats":
                cb("no_2", m2={})
                cb("no_34", m3={}, m4={})
                cb("no_4", m4=CB_M3)
                cb("no_five", five="none")
                cb("no_key", key_slot="", keymech={})
                cb("no_beh", muts=None, behmech=None)
                cb("exo_smelter", exo="smelter")
                cb("exo_chaser", exo="chaser")
    run_stage("first", js)


def grid42() -> None:
    """Fly all 42 ordered (fa, fb) fuel pairs at junk_bazaar across 2 seeds on the sized two-fuel Combo primer->finisher rig
    to verify every cell of the 42-pair matrix executes cleanly, records reactions, and holds a tight, healthy band."""
    LANES_2 = dict(DEFAULT_LANES_2, pump="booster")
    CB_M2 = {"cb_fast_swap": 1.0, "cb_swap_free": 0.55, "cb_swap_free_s": 2.0, "cb_swap_cool": 0.45}
    CB_M3 = {"cb_mark_pow": 0.75, "cb_mark_dur": 0.5}
    CB_M4 = {"cb_mark_pow": 0.75, "cb_mark_dur": 0.5, "cb_primer": 0.65, "cb_primer_n": 50.0, "cb_mark_spread": 140.0}
    CB_KEY = {"cb_distill": 0.55, "cb_prime_need": 1.2, "cb_distill_s": 3.0, "cb_stall": 0.25, "cb_stall_after": 4.0}
    CB_BEH = {"cb_follow": 0.20, "cb_primed": 0.20}
    js = []
    for s in SEEDS:
        for fa in ALL_FUELS:
            for fb in ALL_FUELS:
                if fa == fb:
                    continue
                sa = fa.replace("fuel_", "")
                sb = fb.replace("fuel_", "")
                js.append(tjob(f"p_{sa}_to_{sb}", s, "junk_bazaar", [fa, fb], "bandolier",
                               m2=CB_M2, m3=CB_M3, m4=CB_M4, five="finisher", key_slot="filter", keymech=CB_KEY,
                               muts={"pump": "dregs", "igniter": "marked"}, behmech=CB_BEH, bot={"combo": True},
                               lanes_override=LANES_2))
    run_stage("grid42_v2", js)


def second() -> None:
    """Sized Reactor and Combo below the Threat-36 ceiling (Booster pump instead of Siphon so cooling/fuel lines matter,
    trimmed PAIR_POP_BASE=0.12, linear Cascade, gated Gatling pair cadence), testing all 7 pair exotics and full ablations."""
    LANES_2 = dict(DEFAULT_LANES_2, pump="booster")
    LANES_3 = dict(LANES_2, chassis="rack")

    RX_M2 = {"rx_pop_fuel": 8.0, "rx_pop_fuel_cap": 55.0, "rx_pop_cool": 0.05}
    RX_M3 = {"rx_pop_mult": 0.9, "rx_cd": 0.55, "rx_pair_cd": 1.0}
    RX_M4 = {"rx_pop_mult": 0.9, "rx_cd": 0.55, "rx_pair_cd": 1.0, "rx_chain": 3.0, "rx_chain_r": 190.0, "rx_rebound": 1.0}
    RX_BEH = {"rx_catalytic": 0.4, "rx_mix_hit": 0.25}
    RX_CHAMBER = {"rx_chamber_pop": 1.0, "rx_chamber_cd": 0.65, "rx_chamber_s": 2.5}
    RX_GATLING = {"gatling": 1.0, "gatling_mult": 0.35, "rx_gat_cd": 0.85}

    CB_M2 = {"cb_fast_swap": 1.0, "cb_swap_free": 0.55, "cb_swap_free_s": 2.2, "cb_swap_cool": 0.45}
    CB_M3 = {"cb_mark_pow": 1.1, "cb_mark_dur": 0.5}
    CB_M4 = {"cb_mark_pow": 1.1, "cb_mark_dur": 0.5, "cb_primer": 0.9, "cb_primer_n": 50.0, "cb_mark_spread": 140.0}
    CB_BEH = {"cb_follow": 0.25, "cb_primed": 0.25}
    CB_KEY = {"cb_distill": 0.75, "cb_prime_need": 1.2, "cb_distill_s": 3.0, "cb_stall": 0.25, "cb_stall_after": 4.0}

    js = []
    for s in SEEDS:
        for dest in PLACES:
            js.append(tjob("plain_grid42_b", s, dest, ["fuel_napalm", "fuel_hooch"], "test_kitchen",
                           pair_grid=1, lanes_override=LANES_2))

            def rx(label, fuels=["fuel_napalm", "fuel_hooch"], bot={"reactor": True}, key_slot="pump",
                   keymech=RX_CHAMBER, keylines=[], muts={"igniter": "dregs", "shroud": "marked"}, behmech=RX_BEH, **kw):
                lo = LANES_3 if len(fuels) >= 3 else LANES_2
                base = dict(m2=RX_M2, m3=RX_M3, m4=RX_M4, five="cascade", key_slot=key_slot,
                            keymech=keymech, keylines=keylines, muts=muts, behmech=behmech, bot=bot, lanes_override=lo)
                js.append(tjob("rx_" + label, s, dest, fuels, "test_kitchen", **dict(base, **kw)))

            rx("no_exo")
            rx("th_ion_no_exo", fuels=["fuel_thermite", "fuel_ion"])
            rx("exo_chaser", exo="chaser")
            rx("exo_never", exo="never")
            rx("exo_smelter", fuels=["fuel_thermite", "fuel_hooch"], exo="smelter")
            rx("exo_parallel", fuels=["fuel_thermite", "fuel_ion"], exo="parallel")
            rx("exo_slick", fuels=["fuel_lard", "fuel_hooch"], exo="slick")
            rx("exo_glow", fuels=["fuel_rad", "fuel_hooch"], exo="glow")
            rx("exo_tender", fuels=["fuel_fryer", "fuel_hooch"], exo="tender")
            rx("gatling_2f", key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.8, "step": 0.0, "benefit": False}], bot=None)
            rx("gatling_3f", fuels=["fuel_fryer", "fuel_hooch", "fuel_thermite"], key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.8, "step": 0.0, "benefit": False}], bot=None)
            if dest != "rust_flats":
                rx("no_2", m2={})
                rx("no_34", m3={}, m4={})
                rx("no_4", m4=RX_M3)
                rx("no_five", five="none")
                rx("no_key", key_slot="", keymech={})
                rx("no_beh", muts=None, behmech=None)
                rx("today_bot", bot=None)

            def cb(label, fuels=["fuel_thermite", "fuel_hooch"], bot={"combo": True}, key_slot="filter",
                   keymech=CB_KEY, muts={"pump": "dregs", "igniter": "marked"}, behmech=CB_BEH, **kw):
                base = dict(m2=CB_M2, m3=CB_M3, m4=CB_M4, five="finisher", key_slot=key_slot,
                            keymech=keymech, muts=muts, behmech=behmech, bot=bot, lanes_override=LANES_2)
                js.append(tjob("cb_" + label, s, dest, fuels, "bandolier", **dict(base, **kw)))

            cb("th_ho_no_exo")
            cb("rad_ion_no_exo", fuels=["fuel_rad", "fuel_ion"])
            cb("lard_fry_no_exo", fuels=["fuel_lard", "fuel_fryer"])
            cb("exo_smelter", exo="smelter")
            cb("exo_chaser", exo="chaser")
            cb("exo_parallel", fuels=["fuel_rad", "fuel_ion"], exo="parallel")
            cb("exo_glow", fuels=["fuel_rad", "fuel_ion"], exo="glow")
            cb("exo_slick", fuels=["fuel_lard", "fuel_fryer"], exo="slick")
            cb("exo_tender", fuels=["fuel_lard", "fuel_fryer"], exo="tender")
            cb("exo_never", fuels=["fuel_napalm", "fuel_hooch"], exo="never")
            if dest != "rust_flats":
                cb("no_2", m2={})
                cb("no_34", m3={}, m4={})
                cb("no_4", m4=CB_M3)
                cb("no_five", five="none")
                cb("no_key", key_slot="", keymech={})
                cb("no_beh", muts=None, behmech=None)
                cb("today_bot", bot=None)
    run_stage("second", js)


def third() -> None:
    """Trimmed Reactor and Combo (4 seeds across all 3 places) with capped Inferno/Spatter/Thermal Shock shares so
    every fuel pair lands tightly around Threat 35 with its pair exotic and ~33 without exotic, plus piece ablations."""
    LANES_2 = dict(DEFAULT_LANES_2, pump="booster")
    LANES_3 = dict(LANES_2, chassis="rack")

    RX_M2 = {"rx_pop_fuel": 8.0, "rx_pop_fuel_cap": 50.0, "rx_pop_cool": 0.05}
    RX_M3 = {"rx_pop_mult": 0.75, "rx_cd": 0.6, "rx_pair_cd": 1.0}
    RX_M4 = {"rx_pop_mult": 0.75, "rx_cd": 0.6, "rx_pair_cd": 1.0, "rx_chain": 3.0, "rx_chain_r": 190.0, "rx_rebound": 1.0}
    RX_BEH = {"rx_catalytic": 0.35, "rx_mix_hit": 0.25}
    RX_CHAMBER = {"rx_chamber_pop": 1.25, "rx_chamber_cd": 0.65, "rx_chamber_s": 2.5}
    RX_GATLING = {"gatling": 1.0, "gatling_mult": 0.38, "rx_gat_cd": 0.85}

    CB_M2 = {"cb_fast_swap": 1.0, "cb_swap_free": 0.55, "cb_swap_free_s": 2.0, "cb_swap_cool": 0.45}
    CB_M3 = {"cb_mark_pow": 0.75, "cb_mark_dur": 0.5}
    CB_M4 = {"cb_mark_pow": 0.75, "cb_mark_dur": 0.5, "cb_primer": 0.65, "cb_primer_n": 50.0, "cb_mark_spread": 140.0}
    CB_BEH = {"cb_follow": 0.20, "cb_primed": 0.20}
    CB_KEY = {"cb_distill": 0.55, "cb_prime_need": 1.2, "cb_distill_s": 3.0, "cb_stall": 0.25, "cb_stall_after": 4.0}

    js = []
    for s in FOUR:
        for dest in PLACES:
            def rx(label, fuels=["fuel_napalm", "fuel_hooch"], bot={"reactor": True}, key_slot="pump",
                   keymech=RX_CHAMBER, keylines=[], muts={"igniter": "dregs", "shroud": "marked"}, behmech=RX_BEH, **kw):
                lo = LANES_3 if len(fuels) >= 3 else LANES_2
                base = dict(m2=RX_M2, m3=RX_M3, m4=RX_M4, five="cascade", key_slot=key_slot,
                            keymech=keymech, keylines=keylines, muts=muts, behmech=behmech, bot=bot, lanes_override=lo)
                js.append(tjob("rx_" + label, s, dest, fuels, "test_kitchen", **dict(base, **kw)))

            rx("nap_ho_no_exo")
            rx("th_ion_no_exo", fuels=["fuel_thermite", "fuel_ion"])
            rx("exo_chaser", exo="chaser")
            rx("exo_never", exo="never")
            rx("exo_smelter", fuels=["fuel_thermite", "fuel_hooch"], exo="smelter")
            rx("exo_parallel", fuels=["fuel_thermite", "fuel_ion"], exo="parallel")
            rx("exo_slick", fuels=["fuel_lard", "fuel_hooch"], exo="slick")
            rx("exo_glow", fuels=["fuel_rad", "fuel_hooch"], exo="glow")
            rx("exo_tender", fuels=["fuel_fryer", "fuel_hooch"], exo="tender")
            rx("gatling_2f", key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.65, "step": 0.0, "benefit": False}], bot=None)
            rx("gatling_3f", fuels=["fuel_fryer", "fuel_hooch", "fuel_thermite"], key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.45, "step": 0.0, "benefit": False}], bot=None)
            if dest != "rust_flats":
                rx("no_2", m2={})
                rx("no_34", m3={}, m4={})
                rx("no_4", m4=RX_M3)
                rx("no_five", five="none")
                rx("no_key", key_slot="", keymech={})
                rx("no_beh", muts=None, behmech=None)
                rx("today_bot", bot=None)

            def cb(label, fuels=["fuel_thermite", "fuel_hooch"], bot={"combo": True}, key_slot="filter",
                   keymech=CB_KEY, muts={"pump": "dregs", "igniter": "marked"}, behmech=CB_BEH, **kw):
                base = dict(m2=CB_M2, m3=CB_M3, m4=CB_M4, five="finisher", key_slot=key_slot,
                            keymech=keymech, muts=muts, behmech=behmech, bot=bot, lanes_override=LANES_2)
                js.append(tjob("cb_" + label, s, dest, fuels, "bandolier", **dict(base, **kw)))

            cb("th_ho_no_exo")
            cb("rad_ion_no_exo", fuels=["fuel_rad", "fuel_ion"])
            cb("lard_fry_no_exo", fuels=["fuel_lard", "fuel_fryer"])
            cb("exo_smelter", exo="smelter")
            cb("exo_chaser", exo="chaser")
            cb("exo_parallel", fuels=["fuel_rad", "fuel_ion"], exo="parallel")
            cb("exo_glow", fuels=["fuel_rad", "fuel_ion"], exo="glow")
            cb("exo_slick", fuels=["fuel_lard", "fuel_fryer"], exo="slick")
            cb("exo_tender", fuels=["fuel_lard", "fuel_fryer"], exo="tender")
            cb("exo_never", fuels=["fuel_napalm", "fuel_hooch"], exo="never")
            if dest != "rust_flats":
                cb("no_2", m2={})
                cb("no_34", m3={}, m4={})
                cb("no_4", m4=CB_M3)
                cb("no_five", five="none")
                cb("no_key", key_slot="", keymech={})
                cb("no_beh", muts=None, behmech=None)
                cb("today_bot", bot=None)
    run_stage("third", js)


def fourth() -> None:
    """Final 4-seed sizing & verification for Reactor and Combo across all 3 places:
    - Reactor keystone (Reaction Chamber) on nozzle (keeps Booster pump & collides with zero pair exotics) + Gatling Drum check
    - Combo keystone (Double Distill) on igniter (keeps Distiller filter & collides with zero pair exotics)
    - All 7 pair exotics and full piece-by-piece ablations on the ~33.5 no-exotic base."""
    LANES_2 = dict(DEFAULT_LANES_2, pump="booster")
    LANES_3 = dict(LANES_2, chassis="rack")

    RX_M2 = {"rx_pop_fuel": 8.0, "rx_pop_fuel_cap": 50.0, "rx_pop_cool": 0.05}
    RX_M3 = {"rx_pop_mult": 0.85, "rx_cd": 0.6, "rx_pair_cd": 1.0}
    RX_M4 = {"rx_pop_mult": 0.85, "rx_cd": 0.6, "rx_pair_cd": 1.0, "rx_chain": 3.0, "rx_chain_r": 190.0, "rx_rebound": 1.0}
    RX_BEH = {"rx_catalytic": 0.35, "rx_mix_hit": 0.20}
    RX_CHAMBER = {"rx_chamber_pop": 1.1, "rx_chamber_cd": 0.65, "rx_chamber_s": 2.5}
    RX_NOZ_LINES = [{"stat": "cone_pct", "amount": 0.5, "step": 0.0, "benefit": True}]
    RX_GATLING = {"gatling": 1.0, "gatling_mult": 0.42, "rx_gat_cd": 0.8}

    CB_M2 = {"cb_fast_swap": 1.0, "cb_swap_free": 0.50, "cb_swap_free_s": 2.0, "cb_swap_cool": 0.40}
    CB_M3 = {"cb_mark_pow": 0.65, "cb_mark_dur": 0.5}
    CB_M4 = {"cb_mark_pow": 0.65, "cb_mark_dur": 0.5, "cb_primer": 0.55, "cb_primer_n": 55.0, "cb_mark_spread": 140.0}
    CB_BEH = {"cb_follow": 0.20, "cb_primed": 0.20}
    CB_KEY = {"cb_distill": 0.65, "cb_prime_need": 1.2, "cb_distill_s": 3.0, "cb_stall": 0.20, "cb_stall_after": 5.5}

    js = []
    for s in FOUR:
        for dest in PLACES:
            def rx(label, fuels=["fuel_napalm", "fuel_hooch"], bot={"reactor": True}, key_slot="nozzle",
                   keymech=RX_CHAMBER, keylines=RX_NOZ_LINES, muts={"igniter": "dregs", "pump": "marked"}, behmech=RX_BEH, **kw):
                lo = LANES_3 if len(fuels) >= 3 else LANES_2
                base = dict(m2=RX_M2, m3=RX_M3, m4=RX_M4, five="cascade", key_slot=key_slot,
                            keymech=keymech, keylines=keylines, muts=muts, behmech=behmech, bot=bot, lanes_override=lo)
                js.append(tjob("rx_" + label, s, dest, fuels, "test_kitchen", **dict(base, **kw)))

            rx("nap_ho_no_exo")
            rx("th_ion_no_exo", fuels=["fuel_thermite", "fuel_ion"])
            rx("exo_chaser", exo="chaser")
            rx("exo_never", exo="never")
            rx("exo_smelter", fuels=["fuel_thermite", "fuel_hooch"], exo="smelter")
            rx("exo_parallel", fuels=["fuel_thermite", "fuel_ion"], exo="parallel")
            rx("exo_slick", fuels=["fuel_lard", "fuel_hooch"], exo="slick")
            rx("exo_glow", fuels=["fuel_rad", "fuel_hooch"], exo="glow")
            rx("exo_tender", fuels=["fuel_fryer", "fuel_hooch"], exo="tender")
            rx("gatling_2f", key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.55, "step": 0.0, "benefit": False}], bot=None)
            rx("gatling_3f", fuels=["fuel_fryer", "fuel_hooch", "fuel_thermite"], key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.35, "step": 0.0, "benefit": False}], bot=None)
            rx("no_2", m2={})
            rx("no_34", m3={}, m4={})
            rx("no_4", m4=RX_M3)
            rx("no_five", five="none")
            rx("no_key", key_slot="", keymech={}, keylines=[])
            rx("no_beh", muts=None, behmech=None)
            rx("today_bot", bot=None)

            def cb(label, fuels=["fuel_thermite", "fuel_hooch"], bot={"combo": True}, key_slot="igniter",
                   keymech=CB_KEY, muts={"pump": "dregs", "nozzle": "marked"}, behmech=CB_BEH, **kw):
                base = dict(m2=CB_M2, m3=CB_M3, m4=CB_M4, five="finisher", key_slot=key_slot,
                            keymech=keymech, muts=muts, behmech=behmech, bot=bot, lanes_override=LANES_2)
                js.append(tjob("cb_" + label, s, dest, fuels, "bandolier", **dict(base, **kw)))

            cb("th_ho_no_exo")
            cb("rad_ion_no_exo", fuels=["fuel_rad", "fuel_ion"])
            cb("lard_fry_no_exo", fuels=["fuel_lard", "fuel_fryer"])
            cb("exo_smelter", exo="smelter")
            cb("exo_chaser", exo="chaser")
            cb("exo_parallel", fuels=["fuel_rad", "fuel_ion"], exo="parallel")
            cb("exo_glow", fuels=["fuel_rad", "fuel_ion"], exo="glow")
            cb("exo_slick", fuels=["fuel_lard", "fuel_fryer"], exo="slick")
            cb("exo_tender", fuels=["fuel_lard", "fuel_fryer"], exo="tender")
            cb("exo_never", fuels=["fuel_napalm", "fuel_hooch"], exo="never")
            cb("no_2", m2={})
            cb("no_34", m3={}, m4={})
            cb("no_4", m4=CB_M3)
            cb("no_five", five="none")
            cb("no_key", key_slot="", keymech={})
            cb("no_beh", muts=None, behmech=None)
            cb("today_bot", bot=None)
    run_stage("fourth", js)


def fifth() -> None:
    """Locked 4-seed verification for Reactor and Combo across all 3 places:
    - Clean single-mutation slot (no extra shipped `marked`), capped `rx_pop_cool_cap`, Reaction Chamber on `pump`,
      Double Distill on `igniter`, all 7 pair exotics, Gatling Drum 2-fuel & 3-fuel check, and full ablations."""
    LANES_2 = dict(DEFAULT_LANES_2, pump="booster")
    LANES_3 = dict(LANES_2, chassis="rack")

    RX_M2 = {"rx_pop_fuel": 8.0, "rx_pop_fuel_cap": 50.0, "rx_pop_cool": 0.04, "rx_pop_cool_cap": 0.12}
    RX_M3 = {"rx_pop_mult": 0.90, "rx_cd": 0.55, "rx_pair_cd": 1.0}
    RX_M4 = {"rx_pop_mult": 0.90, "rx_cd": 0.55, "rx_pair_cd": 1.0, "rx_chain": 3.0, "rx_chain_r": 195.0, "rx_rebound": 1.0}
    RX_BEH = {"rx_catalytic": 0.40, "rx_mix_hit": 0.25}
    RX_CHAMBER = {"rx_chamber_pop": 1.6, "rx_chamber_cd": 0.55, "rx_chamber_s": 2.5}
    RX_PUMP_LINES = [{"stat": "flow_pct", "amount": 0.15, "step": 0.0, "benefit": True}]
    RX_GATLING = {"gatling": 1.0, "gatling_mult": 0.58, "rx_gat_cd": 0.75}

    CB_M2 = {"cb_fast_swap": 1.0, "cb_swap_free": 0.55, "cb_swap_free_s": 2.0, "cb_swap_cool": 0.45}
    CB_M3 = {"cb_mark_pow": 0.75, "rx_noop": 0.0, "cb_mark_dur": 0.5}
    CB_M3.pop("rx_noop", None)
    CB_M4 = {"cb_mark_pow": 0.75, "cb_mark_dur": 0.5, "cb_primer": 0.65, "cb_primer_n": 50.0, "cb_mark_spread": 145.0}
    CB_BEH = {"cb_follow": 0.25, "cb_primed": 0.25}
    CB_KEY = {"cb_distill": 0.75, "cb_prime_need": 1.0, "cb_distill_s": 2.8, "cb_stall": 0.20, "cb_stall_after": 5.0}

    js = []
    for s in FOUR:
        for dest in PLACES:
            def rx(label, fuels=["fuel_napalm", "fuel_hooch"], bot={"reactor": True}, key_slot="pump",
                   keymech=RX_CHAMBER, keylines=RX_PUMP_LINES, muts={"igniter": "dregs"}, behmech=RX_BEH, **kw):
                lo = LANES_3 if len(fuels) >= 3 else LANES_2
                base = dict(m2=RX_M2, m3=RX_M3, m4=RX_M4, five="cascade", key_slot=key_slot,
                            keymech=keymech, keylines=keylines, muts=muts, behmech=behmech, bot=bot, lanes_override=lo)
                js.append(tjob("rx_" + label, s, dest, fuels, "test_kitchen", **dict(base, **kw)))

            rx("nap_ho_no_exo")
            rx("th_ion_no_exo", fuels=["fuel_thermite", "fuel_ion"])
            rx("exo_chaser", exo="chaser")
            rx("exo_never", exo="never")
            rx("exo_smelter", fuels=["fuel_thermite", "fuel_hooch"], exo="smelter")
            rx("exo_parallel", fuels=["fuel_thermite", "fuel_ion"], exo="parallel")
            rx("exo_slick", fuels=["fuel_lard", "fuel_hooch"], exo="slick")
            rx("exo_glow", fuels=["fuel_rad", "fuel_hooch"], exo="glow")
            rx("exo_tender", fuels=["fuel_fryer", "fuel_hooch"], exo="tender")
            rx("gatling_2f", key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.35, "step": 0.0, "benefit": False}], bot=None)
            rx("gatling_3f", fuels=["fuel_fryer", "fuel_hooch", "fuel_thermite"], key_slot="chassis", keymech=RX_GATLING,
               keylines=[{"stat": "heat_pct", "amount": 0.10, "step": 0.0, "benefit": False}], bot=None)
            rx("no_2", m2={})
            rx("no_34", m3={}, m4={})
            rx("no_4", m4=RX_M3)
            rx("no_five", five="none")
            rx("no_key", key_slot="", keymech={}, keylines=[])
            rx("no_beh", muts=None, behmech=None)
            rx("today_bot", bot=None)

            def cb(label, fuels=["fuel_thermite", "fuel_hooch"], bot={"combo": True}, key_slot="igniter",
                   keymech=CB_KEY, muts={"pump": "dregs"}, behmech=CB_BEH, **kw):
                base = dict(m2=CB_M2, m3=CB_M3, m4=CB_M4, five="finisher", key_slot=key_slot,
                            keymech=keymech, muts=muts, behmech=behmech, bot=bot, lanes_override=LANES_2)
                js.append(tjob("cb_" + label, s, dest, fuels, "bandolier", **dict(base, **kw)))

            cb("th_ho_no_exo")
            cb("rad_ion_no_exo", fuels=["fuel_rad", "fuel_ion"])
            cb("lard_fry_no_exo", fuels=["fuel_lard", "fuel_fryer"])
            cb("exo_smelter", exo="smelter")
            cb("exo_chaser", exo="chaser")
            cb("exo_parallel", fuels=["fuel_rad", "fuel_ion"], exo="parallel")
            cb("exo_glow", fuels=["fuel_rad", "fuel_ion"], exo="glow")
            cb("exo_slick", fuels=["fuel_lard", "fuel_fryer"], exo="slick")
            cb("exo_tender", fuels=["fuel_lard", "fuel_fryer"], exo="tender")
            cb("exo_never", fuels=["fuel_napalm", "fuel_hooch"], exo="never")
            cb("no_2", m2={})
            cb("no_34", m3={}, m4={})
            cb("no_4", m4=CB_M3)
            cb("no_five", five="none")
            cb("no_key", key_slot="", keymech={})
            cb("no_beh", muts=None, behmech=None)
            cb("today_bot", bot=None)
    run_stage("fifth", js)


def sixth() -> None:
    """Combo final trim on its natural Siphon pump (`DEFAULT_LANES_2`, without Booster's +35% flow pushing no-exo into the Threat-36 wall),
    4 seeds across all 3 places."""
    CB_M2 = {"cb_fast_swap": 1.0, "cb_swap_free": 0.55, "cb_swap_free_s": 2.0, "cb_swap_cool": 0.45}
    CB_M3 = {"cb_mark_pow": 0.85, "cb_mark_dur": 0.5}
    CB_M4 = {"cb_mark_pow": 0.85, "cb_mark_dur": 0.5, "cb_primer": 0.75, "cb_primer_n": 50.0, "cb_mark_spread": 145.0}
    CB_BEH = {"cb_follow": 0.25, "cb_primed": 0.25}
    CB_KEY = {"cb_distill": 0.85, "cb_prime_need": 1.0, "cb_distill_s": 2.8, "cb_stall": 0.20, "cb_stall_after": 5.0}

    js = []
    for s in FOUR:
        for dest in PLACES:
            def cb(label, fuels=["fuel_thermite", "fuel_hooch"], bot={"combo": True}, key_slot="igniter",
                   keymech=CB_KEY, muts={"pump": "dregs"}, behmech=CB_BEH, **kw):
                base = dict(m2=CB_M2, m3=CB_M3, m4=CB_M4, five="finisher", key_slot=key_slot,
                            keymech=keymech, muts=muts, behmech=behmech, bot=bot, lanes_override=DEFAULT_LANES_2)
                js.append(tjob("cb_" + label, s, dest, fuels, "bandolier", **dict(base, **kw)))

            cb("th_ho_no_exo")
            cb("rad_ion_no_exo", fuels=["fuel_rad", "fuel_ion"])
            cb("lard_fry_no_exo", fuels=["fuel_lard", "fuel_fryer"])
            cb("exo_smelter", exo="smelter")
            cb("exo_chaser", exo="chaser")
            cb("exo_parallel", fuels=["fuel_rad", "fuel_ion"], exo="parallel")
            cb("exo_glow", fuels=["fuel_rad", "fuel_ion"], exo="glow")
            cb("exo_slick", fuels=["fuel_lard", "fuel_fryer"], exo="slick")
            cb("exo_tender", fuels=["fuel_lard", "fuel_fryer"], exo="tender")
            cb("exo_never", fuels=["fuel_napalm", "fuel_hooch"], exo="never")
            cb("no_2", m2={})
            cb("no_34", m3={}, m4={})
            cb("no_4", m4=CB_M3)
            cb("no_five", five="none")
            cb("no_key", key_slot="", keymech={})
            cb("no_beh", muts=None, behmech=None)
            cb("today_bot", bot=None)
    run_stage("sixth", js)


if __name__ == "__main__":
    globals()[sys.argv[1] if len(sys.argv) > 1 else "first"]()
