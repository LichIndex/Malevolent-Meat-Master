"""LAB (archetypes): Closing all 7 remaining open pieces across the Archetype Lab:
1. Stacker's Gusher (`exo_lard_pump_2`)
2. Spreader's Contagion (`exo_napalm_nozzle_3`)
3. Flash's own behavior (`fl_flashburn`) & pilot (`flash_pilot`)
4. Detonator's 5-piece (`blastwave`) & exotic (`Fireball`, `exo_hooch_nozzle_3`)
5. Warden's keystone (`wd_*` on `Freezer`)
6. Gatling Drum's home (`Moonshine Run` + `Test Kitchen`, 2-fuel & 3-fuel)
7. Kick stun-lock fix (`x_kick_rest = 2.0`) across Flash, Hunter, and Detonator

Pure Python stdlib + `labcore.py` (no pandas needed).
    $env:GODOT="C:\\Game Dev\\Godot\\Godot_v4.7.2-stable_win64_console.exe"; python tools/balance/arch_open_pieces.py first
"""
from __future__ import annotations
import collections
import statistics
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
import labcore as L  # noqa: E402
from arch_two_fuels import (  # noqa: E402
    ALL_FUELS, DEFAULT_LANES_2, DEFAULT_LANES_3, FOUR, FUEL_RULES, KEY_AT,
    LANES_OFF, PLACES, QPOWER, ROLL, SEEDS, START, STILL, T5_BASE, affix_value, print_table,
)

L.FPS = "30"
RESULTS = ROOT / "tools" / "balance" / "results"


def make_1f_kit(fuel: str, set_id: str, key_slot="", exo_id="", exo_slot="", muts=None, aff_ids=None, lanes_override=None) -> dict:
    c = L.content()
    aff = [[x, affix_value(x, ROLL, QPOWER[4])] for x in (aff_ids or ["potent", "sticky", "recycling"])]
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"][set_id]["pieces"]}
    lanes = {c["set_pieces"][p]["slot"]: c["set_pieces"][p].get("lane", "") for p in c["sets"][set_id]["pieces"]}
    if lanes_override:
        lanes.update(lanes_override)
    mm = dict(muts or {})
    kslot = key_slot if (key_slot and key_slot != exo_slot) else ""
    kid = KEY_AT[kslot] if kslot else ""
    used = [s for s in (kslot, exo_slot) if s]
    plain = [s for s in L.SLOTS if s not in used][-(2 - len(used)):] if len(used) < 2 else []
    parts = {}
    for slot in L.SLOTS:
        beh = mm.get(slot, "")
        if slot == kslot:
            parts[slot] = L.item(kid, 4, aff, beh) + [{"temper": 10}]
        elif slot == exo_slot:
            parts[slot] = L.item(exo_id, 4, aff, beh) + [{"lane": lanes[slot], "tier": 5, "temper": 10}]
        elif slot in plain:
            parts[slot] = L.item(f"{slot}_{lanes[slot]}_t5", 4, aff, beh) + [{"plus": True, "temper": 10}]
        else:
            parts[slot] = L.item(pieces[slot], 4, aff, beh) + [{"lane": lanes[slot], "tier": 5, "plus": True, "temper": 10}]
    still = [10, 10, STILL[2]]
    return L.build(parts, [(fuel, None)], {fuel: list(still)}, armor="armor_fridge")


def make_mf_kit(fuels: list[str], set_id: str, key_slot="", exo_id="", exo_slot="", muts=None, aff_ids=None, lanes_override=None) -> dict:
    c = L.content()
    aff = [[x, affix_value(x, ROLL, QPOWER[4])] for x in (aff_ids or ["potent", "sticky", "recycling"])]
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"][set_id]["pieces"]}
    lanes = dict(DEFAULT_LANES_3 if len(fuels) >= 3 else DEFAULT_LANES_2)
    if lanes_override:
        lanes.update(lanes_override)
    mm = dict(muts or {})
    kslot = key_slot if (key_slot and key_slot != exo_slot) else ""
    kid = KEY_AT[kslot] if kslot else ""
    used = [s for s in (kslot, exo_slot) if s]
    plain = [s for s in L.SLOTS if s not in used][-(2 - len(used)):] if len(used) < 2 else []
    parts = {}
    for slot in L.SLOTS:
        beh = mm.get(slot, "")
        if slot == kslot:
            parts[slot] = L.item(kid, 4, aff, beh) + [{"temper": 10}]
        elif slot == exo_slot:
            parts[slot] = L.item(exo_id, 4, aff, beh) + [{"lane": lanes[slot], "tier": 5, "temper": 10}]
        elif slot in plain:
            parts[slot] = L.item(f"{slot}_{lanes[slot]}_t5", 4, aff, beh) + [{"plus": True, "temper": 10}]
        else:
            parts[slot] = L.item(pieces[slot], 4, aff, beh) + [{"lane": lanes[slot], "tier": 5, "plus": True, "temper": 10}]
    still = [10, 10, STILL[2]]
    return L.build(parts, [(f, None) for f in fuels], {f: list(still) for f in fuels}, armor="armor_fridge")


def ojob(label: str, seed: int, dest: str, fuels: list[str], set_id: str,
         m2=None, m3=None, m4=None, five="none", key_slot="", keymech=None, keylines=None,
         exo_id="", exo_slot="", xmech=None, muts=None, beh_ov=None, bot=None,
         aff_ids=None, lanes_override=None, arch_extra=None, rules=None) -> dict:
    actual_kslot = key_slot
    m4_eff = dict(m4 or {})
    if exo_slot and exo_slot == key_slot:
        actual_kslot = ""
        if keymech:
            m4_eff.update(keymech)
    if len(fuels) == 1:
        b = make_1f_kit(fuels[0], set_id, key_slot=actual_kslot, exo_id=exo_id, exo_slot=exo_slot,
                        muts=muts, aff_ids=aff_ids, lanes_override=lanes_override)
    else:
        b = make_mf_kit(fuels, set_id, key_slot=actual_kslot, exo_id=exo_id, exo_slot=exo_slot,
                        muts=muts, aff_ids=aff_ids, lanes_override=lanes_override)
    j = L.job(f"{label}|{dest}|{seed}", b, seed, dest=dest, cap=3000.0, start_threat=START,
              upgrades={"workbench": 14}, bot=bot, tags={})
    t5 = dict(T5_BASE, **{set_id: five})
    t5_chance = {
        "far": 0.09, "hot": 0.1667, "low": 0.13, "swap": 0.12, "cold": 0.08, "sear": 0.1667,
        "seam": 0.1667, "plate": 0.06, "eureka": 0.05, "mitt": 0.1667, "prime": 0.09, "round": 0.1667,
        "welldone": 0.1667, "wholehog": 0.1667, "frenzy": 0.1667, "frenzy2": 0.1667,
        "cracked": 0.1667, "temper": 0.1667, "cascade": 0.1667, "finisher": 0.1667, "blastwave": 0.1667,
    }
    ov = {
        "archetypes": dict(LANES_OFF, **(arch_extra or {})),
        "rules": dict({"T5FX": t5, "T5FX_KIND_CHANCE": t5_chance, "SET_BONUS_MULT": {
            "hellmouth": 0.0, "grease": 0.0, "deep_fryer": 0.3, "moonshine_run": 0.0,
            "glacier": 1.2, "meltdown": 1.2, "slow_cooker": 1.4, "boiler_room": 1.6,
            "bandolier": 0.0, "tesla": 2.0, "hot_plate": 1.0, "nutcracker": 0.5,
            "whole_hog": 1.0, "last_call": 1.0, "freezer": 0.0, "potluck": 0.0,
            "test_kitchen": 0.0, "oven_mitts": 0.0,
        }}, **(rules or {})),
        "sets": {set_id: {
            "2": {"_replace": True, "mechanics": dict(m2 or {})},
            "3": {"_replace": True, "mechanics": dict(m3 or {})},
            "4": {"_replace": True, "mechanics": m4_eff},
        }},
        "fuels": {f: {"mechanics": dict(FUEL_RULES[f])} for f in fuels},
        "exotics": {},
        "keystones": {},
    }
    if set_id == "hellmouth":
        # Keep shipped Hellmouth 4 (`endless_burn: 1.0`) unless explicitly replaced
        ov["sets"]["hellmouth"]["4"] = {"mechanics": m4_eff} if not m4_eff else {"_replace": True, "mechanics": m4_eff}
    if beh_ov:
        ov["behaviors"] = dict(beh_ov)
    if actual_kslot:
        kname = KEY_AT[actual_kslot].replace("key_", "")
        ov["keystones"][kname] = {"_replace": True, "mechanics": dict(keymech or {}), "lines": list(keylines or [])}
    if exo_id and xmech is not None:
        ov["exotics"][exo_id] = {"mechanics": dict(xmech), "stats": {}, "text": "LAB CANDIDATE"}
    j["overrides"] = ov
    return j


def run_stage(name: str, jobs: list) -> None:
    RESULTS.mkdir(parents=True, exist_ok=True)
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"arch_open_{name}")
    L.save_rows(rows, RESULTS / f"arch_open_{name}_runs.csv")
    print_table(rows)


def first() -> None:
    """First full sizing pass across all 7 open pieces (2 seeds across junk_bazaar & sewer_delta, plus rust_flats checks):
    1. Stacker's Gusher vs Clarified vs None
    2. Spreader's Contagion vs Plague vs Never Dries vs None
    3. Flash's Flashburn behavior + Flash snap-burst pilot + Kick (x_kick_rest=2.0)
    4. Detonator's Blastwave 5-piece + Fireball exotic + Kick (x_kick_rest=2.0)
    5. Warden's Cryo Tap keystone + Lard exotics (Greased Feed, Slick, Slip)
    6. Gatling Drum's home on Moonshine Run (2-fuel & 3-fuel) and Test Kitchen
    7. Hunter + Kick (x_kick_rest=2.0) regression check."""
    KICK_REST2 = {"x_kick": 36.0, "x_kick_stun": 0.4, "x_kick_rest": 2.0}
    STK_LANES = {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"}
    STK_PILOT = {"stacker": True, "stacker_boss": True, "adaptive_heat": False, "heat_stop": 0.97, "heat_panic_stop": 0.97, "heat_resume": 0.3}
    STK_ARCH = {"lance": {"mechanics": {"far_bonus": 0.0}, "lines": [{"stat": "cone_pct", "amount": -0.6, "step": 0.0, "benefit": False}]}}

    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            # --- 1. Stacker's Gusher (`exo_lard_pump_2`)
            def stk(label, exo_id="", exo_slot="", xmech=None):
                js.append(ojob("stk_" + label, s, dest, ["fuel_lard"], "hellmouth",
                               m2={"drip": 200.0, "drip_fuel": 20.0, "drip_cap": 0.75},
                               m3={"dig_in": 1.75, "dig_in_s": 3.0}, m4={}, five="welldone",
                               key_slot="shroud", keymech={"grip": 0.4, "grip_cap": 1.75},
                               exo_id=exo_id, exo_slot=exo_slot, xmech=xmech,
                               muts={"line": "anvil", "nozzle": "fixated"},
                               beh_ov={"anvil": {"anvil": 0.0, "anvil_top": 12.0}, "fixated": {"fixated_own": 1.0}},
                               bot=STK_PILOT, aff_ids=["potent", "pressurized", "cooled"],
                               lanes_override=STK_LANES, arch_extra=STK_ARCH,
                               rules={"WELL_DONE_STEP": 300, "WELL_DONE_MULT": 0.5, "WELL_DONE_STEPS": 4}))

            stk("none")
            stk("clarified", "exo_lard_filter_2", "filter", {"clar2": 100.0})
            stk("gusher_a", "exo_lard_pump_2", "pump", {"st_gush_every": 250.0, "st_gush_mult": 0.45, "st_gush_r": 180.0, "st_gush_fuel": 0.25, "st_gush_min": 100.0})
            stk("gusher_b", "exo_lard_pump_2", "pump", {"st_gush_every": 200.0, "st_gush_mult": 0.65, "st_gush_r": 190.0, "st_gush_fuel": 0.30, "st_gush_min": 80.0})

            # --- 2. Spreader's Contagion (`exo_napalm_nozzle_3`, Carrier on chassis)
            def spr(label, exo_id="", exo_slot="", xmech=None):
                js.append(ojob("spr_" + label, s, dest, ["fuel_napalm"], "potluck",
                               m2={"pk_fuel": 0.2}, m3={"pk_share": 0.35, "pk_share_r": 100.0},
                               m4={"pk_share_r": 150.0, "pk_share_n": 8.0, "pk_hot": 1.0}, five="plate",
                               key_slot="chassis", keymech={"carrier": 1.0, "carrier_n": 3.0},
                               exo_id=exo_id, exo_slot=exo_slot, xmech=xmech,
                               muts={"pump": "marked", "shroud": "deadeye"}))

            spr("none")
            spr("plague", "exo_napalm_igniter_3", "igniter", None)
            spr("ctg_a", "exo_napalm_nozzle_3", "nozzle", {"sp_contagion": 0.55, "sp_contagion_bite": 0.85, "sp_contagion_hop": 0.35, "sp_contagion_r": 160.0, "sp_contagion_n": 4.0})
            spr("ctg_b", "exo_napalm_nozzle_3", "nozzle", {"sp_contagion": 0.80, "sp_contagion_bite": 1.0, "sp_contagion_hop": 0.45, "sp_contagion_r": 175.0, "sp_contagion_n": 5.0})

            # --- 3. Flash's own behavior (`fl_flashburn`) & pilot (`flash_pilot`)
            def fls(label, close=0.9, fb=0.45, pilot=True, exo="kick"):
                xm = KICK_REST2 if exo == "kick" else None
                xid, xsl = ("exo_hooch_chassis_3", "chassis") if exo == "kick" else (("", "") if not exo else ("exo_hooch_line_3", "line"))
                muts = {"pump": "overkill", "line": "dregs"} if fb > 0 else {"pump": "overkill"}
                beh_ov = {"dregs": {"dregs": 0.0, "fl_flashburn": fb, "fl_pause_need": 0.9, "fl_burst_s": 1.05}} if fb > 0 else None
                js.append(ojob("fl_" + label, s, dest, ["fuel_hooch"], "last_call",
                               m2={"opener": 200.0, "opener_s": 1.0}, m3={"front": 0.3, "front_s": 1.0},
                               m4={"flash_x": 0.3, "lastcall": 1.0, "lastcall_frac": 0.25}, five="none",
                               key_slot="igniter", keymech={"flashpoint": 1.0, "flash_close": close},
                               exo_id=xid, exo_slot=xsl, xmech=xm, muts=muts, beh_ov=beh_ov,
                               bot={"flash_pilot": True} if pilot else None))

            fls("base_today", close=1.2, fb=0.0, pilot=False)
            fls("pilot_only", close=1.2, fb=0.0, pilot=True)
            fls("full_c08_fb45", close=0.8, fb=0.45, pilot=True)
            fls("full_c10_fb50", close=1.0, fb=0.50, pilot=True)
            fls("full_no_exo", close=0.9, fb=0.45, pilot=True, exo="")
            fls("full_rocket", close=0.9, fb=0.45, pilot=True, exo="rocket")

            # --- 4. Detonator's 5-piece (`blastwave`) & exotic (`Fireball`, `exo_hooch_nozzle_3`)
            def det(label, w=2.0, hp=0.45, half=0.35, five="blastwave", exo="fireball", fb_val=0.55):
                xid, xsl, xm = "", "", None
                if exo == "fireball":
                    xid, xsl = "exo_hooch_nozzle_3", "nozzle"
                    xm = {"dt_fireball": fb_val, "dt_fireball_r": 185.0, "dt_fireball_stacks": 20.0, "dt_fb_units": 50.0, "dt_fb_direct": 30.0}
                elif exo == "kick":
                    xid, xsl, xm = "exo_hooch_chassis_3", "chassis", KICK_REST2
                js.append(ojob("de_" + label, s, dest, ["fuel_hooch"], "grease",
                               m2={"weakest": w}, m3={"boom_hp": hp, "boom_r": 100.0}, m4={"boom_r": 200.0},
                               five=five, key_slot="igniter", keymech={"boom_half": half},
                               exo_id=xid, exo_slot=xsl, xmech=xm, muts={"pump": "marked", "shroud": "deadeye"}))

            det("trimmed_no_exo_no_5", five="none", exo="")
            det("trimmed_no_exo", exo="")
            det("trimmed_no_5", five="none")
            det("full_fb55", fb_val=0.55)
            det("full_fb85", fb_val=0.85)
            det("full_kick", exo="kick")

            # --- 5. Warden's Cryo Tap keystone (`Freezer` on Lard)
            FZ_M2 = {"fz_chill": 0.09, "fz_cap": 0.55}
            FZ_M3 = {"fz_freeze": 2.5, "fz_freeze_cd": 5.0}
            FZ_M4 = {"fz_shatter": 0.5, "fz_radius": 150.0, "fz_kill": 0.2}
            WD_KEY_A = {"wd_chill_fuel": 0.55, "wd_freeze_fuel": 12.0, "wd_chill_mult": 0.55, "wd_chill_bite": 0.75}
            WD_KEY_B = {"wd_chill_fuel": 0.65, "wd_freeze_fuel": 15.0, "wd_chill_mult": 0.80, "wd_chill_bite": 0.90}

            def wrd(label, km=WD_KEY_A, exo=""):
                exo_map = {
                    "": ("", ""),
                    "gout": ("exo_lard_chassis_3", "chassis"),
                    "slick": ("exo_lard_shroud_1", "shroud"),
                    "slip": ("exo_lard_nozzle_3", "nozzle"),
                }
                xid, xsl = exo_map[exo]
                js.append(ojob("wd_" + label, s, dest, ["fuel_lard"], "freezer",
                               m2=FZ_M2, m3=FZ_M3, m4=FZ_M4, five="cold",
                               key_slot="igniter" if km else "", keymech=km,
                               exo_id=xid, exo_slot=xsl, xmech=None,
                               muts={"pump": "marked", "filter": "deadeye"}))

            wrd("no_key_gout", km={}, exo="gout")
            wrd("keyA_no_exo", km=WD_KEY_A, exo="")
            wrd("keyA_gout", km=WD_KEY_A, exo="gout")
            wrd("keyA_slick", km=WD_KEY_A, exo="slick")
            wrd("keyA_slip", km=WD_KEY_A, exo="slip")
            wrd("keyB_gout", km=WD_KEY_B, exo="gout")
            wrd("keyB_slick", km=WD_KEY_B, exo="slick")

            # --- 6. Gatling Drum's home (`Moonshine Run` rotary hybrid & `Test Kitchen`, 2-fuel & 3-fuel)
            GT_KEY = {"gatling": 1.0, "gatling_mult": 0.62, "gt_heat_share": 0.30, "gt_cost_share": 0.60, "rx_gat_cd": 0.65}
            MR_M2 = {"gt_spin_fuel": 0.35, "gt_spin_s": 2.5, "rx_pop_fuel": 6.0, "rx_pop_fuel_cap": 45.0, "rx_pop_cool": 0.03, "rx_pop_cool_cap": 0.10}
            MR_M3 = {"gt_barrel_mult": 0.40, "rx_pop_mult": 0.65, "rx_pair_cd": 1.0}
            MR_M4 = {"gt_barrel_mult": 0.40, "rx_pop_mult": 0.65, "rx_pair_cd": 1.0, "gt_spin_mult": 0.55, "gt_spin_s": 2.5, "rx_chain": 2.0, "rx_chain_r": 185.0, "rx_rebound": 1.0}
            MR_BEH = {"dregs": {"dregs": 0.0, "rx_catalytic": 0.30, "fixated_own": 1.0}}

            def gat(label, fuels, exo_id="", exo_slot="", xmech=None, **kw):
                base = dict(m2=MR_M2, m3=MR_M3, m4=MR_M4, five="cascade", key_slot="chassis", keymech=GT_KEY,
                            keylines=[], exo_id=exo_id, exo_slot=exo_slot, xmech=xmech,
                            muts={"igniter": "dregs"}, beh_ov=MR_BEH, rules={"PAIR_GRID": 1})
                js.append(ojob("gt_" + label, s, dest, fuels, "moonshine_run", **dict(base, **kw)))

            gat("2f_napho", ["fuel_napalm", "fuel_hooch"])
            gat("2f_napho_chaser", ["fuel_napalm", "fuel_hooch"], "exo_hooch_filter_2", "filter", {"rx_fuel_pair": 0.50})
            gat("3f_fryhoth", ["fuel_fryer", "fuel_hooch", "fuel_thermite"])
            gat("3f_smelter", ["fuel_fryer", "fuel_hooch", "fuel_thermite"], "exo_thermite_line_3", "line", {"rx_fuel_pair": 0.50, "rx_smelt_fuel": 10.0, "rx_smelt_shred": 0.05})
            gat("2f_no_2", ["fuel_napalm", "fuel_hooch"], m2={})
            gat("2f_no_34", ["fuel_napalm", "fuel_hooch"], m3={}, m4={})
            gat("2f_no_five", ["fuel_napalm", "fuel_hooch"], five="none")

            # --- 7. Hunter + Kick (`x_kick_rest=2.0`) verification
            js.append(ojob("hu_kick_rest2", s, dest, ["fuel_hooch"], "meltdown",
                           m2={"elite_fuel": 0.5}, m3={"elite_burn": 4.0}, m4={"far_bonus": 3.0}, five="far",
                           key_slot="igniter", keymech={"trophy": 0.0125, "trophy_cap": 3.0},
                           exo_id="exo_hooch_chassis_3", exo_slot="chassis", xmech=KICK_REST2,
                           muts={"pump": "marked", "shroud": "deadeye"}))
    run_stage("first", js)


def second() -> None:
    """4-seed verification across all 3 places (`junk_bazaar`, `sewer_delta`, `rust_flats`) for all 7 open pieces,
    with capped Gen-2 Contagion, trimmed Warden fuel below Lard's pour cliff, trimmed Detonator base + Blastwave + Fireball,
    trimmed Stacker Gusher, Flash own behavior + pilot ablations, and zero-swap Gatling Drum on Moonshine Run & Test Kitchen."""
    KICK_REST2 = {"x_kick": 36.0, "x_kick_stun": 0.4, "x_kick_rest": 2.0}
    STK_LANES = {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"}
    STK_PILOT = {"stacker": True, "stacker_boss": True, "adaptive_heat": False, "heat_stop": 0.97, "heat_panic_stop": 0.97, "heat_resume": 0.3}
    STK_ARCH = {"lance": {"mechanics": {"far_bonus": 0.0}, "lines": [{"stat": "cone_pct", "amount": -0.6, "step": 0.0, "benefit": False}]}}

    js = []
    for s in FOUR:
        for dest in PLACES:
            # 1. Stacker's Gusher (`exo_lard_pump_2`)
            def stk(label, exo_id="", exo_slot="", xmech=None):
                js.append(ojob("stk_" + label, s, dest, ["fuel_lard"], "hellmouth",
                               m2={"drip": 200.0, "drip_fuel": 20.0, "drip_cap": 0.75},
                               m3={"dig_in": 1.75, "dig_in_s": 3.0}, m4={}, five="welldone",
                               key_slot="shroud", keymech={"grip": 0.4, "grip_cap": 1.75},
                               exo_id=exo_id, exo_slot=exo_slot, xmech=xmech,
                               muts={"line": "anvil", "nozzle": "fixated"},
                               beh_ov={"anvil": {"anvil": 0.0, "anvil_top": 12.0}, "fixated": {"fixated_own": 1.0}},
                               bot=STK_PILOT, aff_ids=["potent", "pressurized", "cooled"],
                               lanes_override=STK_LANES, arch_extra=STK_ARCH,
                               rules={"WELL_DONE_STEP": 300, "WELL_DONE_MULT": 0.5, "WELL_DONE_STEPS": 4}))

            stk("none")
            stk("clarified", "exo_lard_filter_2", "filter", {"clar2": 100.0})
            stk("gusher", "exo_lard_pump_2", "pump", {"st_gush_every": 300.0, "st_gush_mult": 0.22, "st_gush_r": 175.0, "st_gush_fuel": 0.20, "st_gush_min": 100.0})

            # 2. Spreader's Contagion (`exo_napalm_nozzle_3`, capped at Gen-2 via FLAG_CONTAGION)
            def spr(label, exo_id="", exo_slot="", xmech=None, share=0.25):
                js.append(ojob("spr_" + label, s, dest, ["fuel_napalm"], "potluck",
                               m2={"pk_fuel": 0.2}, m3={"pk_share": share, "pk_share_r": 100.0},
                               m4={"pk_share_r": 150.0, "pk_share_n": 8.0, "pk_hot": 1.0}, five="plate",
                               key_slot="chassis", keymech={"carrier": 1.0, "carrier_n": 3.0},
                               exo_id=exo_id, exo_slot=exo_slot, xmech=xmech,
                               muts={"pump": "marked", "shroud": "deadeye"}))

            spr("none")
            spr("plague", "exo_napalm_igniter_3", "igniter", None)
            spr("contagion", "exo_napalm_nozzle_3", "nozzle",
                {"sp_contagion": 0.45, "sp_contagion_bite": 0.75, "sp_contagion_hop": 0.30, "sp_contagion_r": 160.0, "sp_contagion_n": 4.0})

            # 3. Flash's own behavior (`fl_flashburn`) & pilot (`flash_pilot`) + Kick (`x_kick_rest=2.0`)
            def fls(label, close=0.90, fb=0.55, pilot=True, exo="kick"):
                xm = KICK_REST2 if exo == "kick" else None
                xid, xsl = ("exo_hooch_chassis_3", "chassis") if exo == "kick" else ("", "")
                muts = {"pump": "overkill", "line": "dregs"} if fb > 0 else {"pump": "overkill"}
                beh_ov = {"dregs": {"dregs": 0.0, "fl_flashburn": fb, "fl_pause_need": 0.9, "fl_burst_s": 1.05}} if fb > 0 else None
                js.append(ojob("fl_" + label, s, dest, ["fuel_hooch"], "last_call",
                               m2={"opener": 200.0, "opener_s": 1.0}, m3={"front": 0.3, "front_s": 1.0},
                               m4={"flash_x": 0.3, "lastcall": 1.0, "lastcall_frac": 0.25}, five="none",
                               key_slot="igniter", keymech={"flashpoint": 1.0, "flash_close": close},
                               exo_id=xid, exo_slot=xsl, xmech=xm, muts=muts, beh_ov=beh_ov,
                               bot={"flash_pilot": True} if pilot else None))

            fls("full_kick")
            fls("no_own_beh", fb=0.0)
            fls("today_pilot", pilot=False)
            fls("no_exo", exo="")

            # 4. Detonator's 5-piece (`blastwave`) & exotic (`Fireball`, `exo_hooch_nozzle_3`)
            def det(label, five="blastwave", exo="fireball"):
                xid, xsl, xm = "", "", None
                if exo == "fireball":
                    xid, xsl = "exo_hooch_nozzle_3", "nozzle"
                    xm = {"dt_fireball": 0.35, "dt_fireball_r": 180.0, "dt_fireball_stacks": 18.0, "dt_fb_units": 55.0, "dt_fb_direct": 25.0}
                elif exo == "kick":
                    xid, xsl, xm = "exo_hooch_chassis_3", "chassis", KICK_REST2
                js.append(ojob("de_" + label, s, dest, ["fuel_hooch"], "grease",
                               m2={"weakest": 1.5}, m3={"boom_hp": 0.35, "boom_r": 100.0}, m4={"boom_r": 200.0},
                               five=five, key_slot="igniter", keymech={"boom_half": 0.25},
                               exo_id=xid, exo_slot=xsl, xmech=xm, muts={"pump": "marked", "shroud": "deadeye"}))

            det("full_fireball")
            det("full_kick", exo="kick")
            det("no_exo", exo="")
            det("no_five", five="none")
            det("no_exo_no_five", five="none", exo="")

            # 5. Warden's keystone (`wd_*` on `Freezer`, sized cleanly below Lard's pour cliff)
            FZ_M2 = {"fz_chill": 0.09, "fz_cap": 0.55}
            FZ_M3 = {"fz_freeze": 2.5, "fz_freeze_cd": 5.0}
            FZ_M4 = {"fz_shatter": 0.5, "fz_radius": 150.0, "fz_kill": 0.2}
            WD_KEY = {"wd_chill_fuel": 0.28, "wd_freeze_fuel": 6.0, "wd_chill_mult": 0.25}

            def wrd(label, km=WD_KEY, exo=""):
                exo_map = {
                    "": ("", ""),
                    "gout": ("exo_lard_chassis_3", "chassis"),
                    "slick": ("exo_lard_shroud_1", "shroud"),
                    "slip": ("exo_lard_nozzle_3", "nozzle"),
                }
                xid, xsl = exo_map[exo]
                js.append(ojob("wd_" + label, s, dest, ["fuel_lard"], "freezer",
                               m2=FZ_M2, m3=FZ_M3, m4=FZ_M4, five="cold",
                               key_slot="igniter" if km else "", keymech=km,
                               exo_id=xid, exo_slot=xsl, xmech=None,
                               muts={"pump": "marked", "filter": "deadeye"}))

            wrd("no_exo", exo="")
            wrd("exo_gout", exo="gout")
            wrd("exo_slick", exo="slick")
            wrd("exo_slip", exo="slip")
            wrd("no_key_gout", km={}, exo="gout")

            # 6. Gatling Drum's rotary home (`Moonshine Run` & `Test Kitchen`, zero-swap rotary pilot)
            GT_KEY = {"gatling": 1.0, "gatling_mult": 0.54, "gt_heat_share": 0.30, "gt_cost_share": 0.60, "rx_gat_cd": 0.65}
            MR_M2 = {"gt_spin_fuel": 0.35, "gt_spin_s": 2.5, "rx_pop_fuel": 6.0, "rx_pop_fuel_cap": 45.0, "rx_pop_cool": 0.03, "rx_pop_cool_cap": 0.10}
            MR_M3 = {"gt_barrel_mult": 0.35, "rx_pop_mult": 0.55, "rx_pair_cd": 1.0}
            MR_M4 = {"gt_barrel_mult": 0.35, "rx_pop_mult": 0.55, "rx_pair_cd": 1.0, "gt_spin_mult": 0.45, "gt_spin_s": 2.5, "rx_chain": 2.0, "rx_chain_r": 185.0, "rx_rebound": 1.0}
            MR_BEH = {"dregs": {"dregs": 0.0, "rx_catalytic": 0.30, "fixated_own": 1.0}}

            def gat(label, fuels, set_id="moonshine_run", exo_id="", exo_slot="", xmech=None, **kw):
                base = dict(m2=MR_M2, m3=MR_M3, m4=MR_M4, five="cascade", key_slot="chassis", keymech=GT_KEY,
                            keylines=[], exo_id=exo_id, exo_slot=exo_slot, xmech=xmech,
                            muts={"igniter": "dregs"}, beh_ov=MR_BEH, rules={"PAIR_GRID": 1})
                js.append(ojob("gt_" + label, s, dest, fuels, set_id, **dict(base, **kw)))

            gat("2f_no_exo", ["fuel_napalm", "fuel_hooch"])
            gat("2f_exo_chaser", ["fuel_napalm", "fuel_hooch"], exo_id="exo_hooch_filter_2", exo_slot="filter", xmech={"rx_fuel_pair": 0.50})
            gat("3f_exo_smelter", ["fuel_fryer", "fuel_hooch", "fuel_thermite"], exo_id="exo_thermite_line_3", exo_slot="line",
                xmech={"rx_fuel_pair": 0.50, "rx_smelt_fuel": 10.0, "rx_smelt_shred": 0.05})
            gat("tk_2f_gatling", ["fuel_napalm", "fuel_hooch"], set_id="test_kitchen",
                m2={"rx_pop_fuel": 8.0, "rx_pop_fuel_cap": 50.0, "rx_pop_cool": 0.04, "rx_pop_cool_cap": 0.12},
                m3={"rx_pop_mult": 0.90, "rx_cd": 0.55, "rx_pair_cd": 1.0},
                m4={"rx_pop_mult": 0.90, "rx_cd": 0.55, "rx_pair_cd": 1.0, "rx_chain": 3.0, "rx_chain_r": 195.0, "rx_rebound": 1.0})
            if dest != "rust_flats":
                gat("2f_no_2", ["fuel_napalm", "fuel_hooch"], m2={})
                gat("2f_no_34", ["fuel_napalm", "fuel_hooch"], m3={}, m4={})
                gat("2f_no_five", ["fuel_napalm", "fuel_hooch"], five="none")

            # 7. Hunter + Kick (`x_kick_rest=2.0`) 4-seed verification
            js.append(ojob("hu_kick_rest2", s, dest, ["fuel_hooch"], "meltdown",
                           m2={"elite_fuel": 0.5}, m3={"elite_burn": 4.0}, m4={"far_bonus": 3.0}, five="far",
                           key_slot="igniter", keymech={"trophy": 0.0125, "trophy_cap": 3.0},
                           exo_id="exo_hooch_chassis_3", exo_slot="chassis", xmech=KICK_REST2,
                           muts={"pump": "marked", "shroud": "deadeye"}))
    run_stage("second", js)


def third() -> None:
    """Locked 4-seed Threat-35 verification across all 3 destinations for all 7 open pieces."""
    KICK_REST2 = {"x_kick": 36.0, "x_kick_stun": 0.4, "x_kick_rest": 2.0}
    STK_LANES = {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"}
    STK_PILOT = {"stacker": True, "stacker_boss": True, "adaptive_heat": False, "heat_stop": 0.97, "heat_panic_stop": 0.97, "heat_resume": 0.3}
    STK_ARCH = {"lance": {"mechanics": {"far_bonus": 0.0}, "lines": [{"stat": "cone_pct", "amount": -0.6, "step": 0.0, "benefit": False}]}}

    js = []
    for s in FOUR:
        for dest in PLACES:
            # 1. Stacker's Gusher (`exo_lard_pump_2`)
            js.append(ojob("stk_gusher", s, dest, ["fuel_lard"], "hellmouth",
                           m2={"drip": 200.0, "drip_fuel": 20.0, "drip_cap": 0.75},
                           m3={"dig_in": 1.75, "dig_in_s": 3.0}, m4={}, five="welldone",
                           key_slot="shroud", keymech={"grip": 0.4, "grip_cap": 1.75},
                           exo_id="exo_lard_pump_2", exo_slot="pump",
                           xmech={"st_gush_every": 320.0, "st_gush_mult": 0.13, "st_gush_r": 175.0, "st_gush_fuel": 0.20, "st_gush_min": 100.0},
                           muts={"line": "anvil", "nozzle": "fixated"},
                           beh_ov={"anvil": {"anvil": 0.0, "anvil_top": 12.0}, "fixated": {"fixated_own": 1.0}},
                           bot=STK_PILOT, aff_ids=["potent", "pressurized", "cooled"],
                           lanes_override=STK_LANES, arch_extra=STK_ARCH,
                           rules={"WELL_DONE_STEP": 300, "WELL_DONE_MULT": 0.5, "WELL_DONE_STEPS": 4}))

            # 2. Spreader's Contagion (`exo_napalm_nozzle_3`)
            js.append(ojob("spr_contagion", s, dest, ["fuel_napalm"], "potluck",
                           m2={"pk_fuel": 0.2}, m3={"pk_share": 0.25, "pk_share_r": 100.0},
                           m4={"pk_share_r": 150.0, "pk_share_n": 8.0, "pk_hot": 1.0}, five="plate",
                           key_slot="chassis", keymech={"carrier": 1.0, "carrier_n": 3.0},
                           exo_id="exo_napalm_nozzle_3", exo_slot="nozzle",
                           xmech={"sp_contagion": 0.25, "sp_contagion_hop": 0.18, "sp_contagion_r": 155.0, "sp_contagion_n": 4.0},
                           muts={"pump": "marked", "shroud": "deadeye"}))

            # 3. Flash's own behavior + pilot (`close=1.0`, `fb=0.55`)
            js.append(ojob("fl_full_kick", s, dest, ["fuel_hooch"], "last_call",
                           m2={"opener": 200.0, "opener_s": 1.0}, m3={"front": 0.3, "front_s": 1.0},
                           m4={"flash_x": 0.3, "lastcall": 1.0, "lastcall_frac": 0.25}, five="none",
                           key_slot="igniter", keymech={"flashpoint": 1.0, "flash_close": 1.0},
                           exo_id="exo_hooch_chassis_3", exo_slot="chassis", xmech=KICK_REST2,
                           muts={"pump": "overkill", "line": "dregs"},
                           beh_ov={"dregs": {"dregs": 0.0, "fl_flashburn": 0.55, "fl_pause_need": 0.9, "fl_burst_s": 1.05}},
                           bot={"flash_pilot": True}))

            # 4. Detonator's Blastwave 5-piece + Fireball exotic
            def det(label, five="blastwave", exo="fireball"):
                xid, xsl, xm = "", "", None
                if exo == "fireball":
                    xid, xsl = "exo_hooch_nozzle_3", "nozzle"
                    xm = {"dt_fireball": 0.24, "dt_fireball_r": 175.0, "dt_fireball_stacks": 16.0, "dt_fb_units": 60.0, "dt_fb_direct": 22.0}
                elif exo == "kick":
                    xid, xsl, xm = "exo_hooch_chassis_3", "chassis", KICK_REST2
                js.append(ojob("de_" + label, s, dest, ["fuel_hooch"], "grease",
                               m2={"weakest": 1.5}, m3={"boom_hp": 0.30, "boom_r": 100.0}, m4={"boom_r": 200.0},
                               five=five, key_slot="igniter", keymech={"boom_half": 0.25},
                               exo_id=xid, exo_slot=xsl, xmech=xm, muts={"pump": "marked", "shroud": "deadeye"}))

            det("full_fireball")
            det("full_kick", exo="kick")
            det("no_exo", exo="")
            det("no_five", five="none")

            # 5. Warden's keystone (`wd_*` on `Freezer`)
            FZ_M2 = {"fz_chill": 0.09, "fz_cap": 0.55}
            FZ_M3 = {"fz_freeze": 2.5, "fz_freeze_cd": 5.0}
            FZ_M4 = {"fz_shatter": 0.5, "fz_radius": 150.0, "fz_kill": 0.2}
            WD_KEY = {"wd_chill_fuel": 0.40, "wd_freeze_fuel": 10.0, "wd_chill_mult": 0.35, "wd_chill_bite": 0.55}
            for exo, (xid, xsl) in (("", ("", "")), ("gout", ("exo_lard_chassis_3", "chassis")),
                                    ("slick", ("exo_lard_shroud_1", "shroud")), ("slip", ("exo_lard_nozzle_3", "nozzle"))):
                js.append(ojob("wd_" + (exo or "no_exo"), s, dest, ["fuel_lard"], "freezer",
                               m2=FZ_M2, m3=FZ_M3, m4=FZ_M4, five="cold", key_slot="igniter", keymech=WD_KEY,
                               exo_id=xid, exo_slot=xsl, muts={"pump": "marked", "filter": "deadeye"}))

            # 6. Gatling Drum's home (`Moonshine Run` & `Test Kitchen`)
            GT_KEY = {"gatling": 1.0, "gatling_mult": 0.42, "gt_heat_share": 0.40, "gt_cost_share": 0.65, "rx_gat_cd": 0.70}
            MR_M2 = {"gt_spin_fuel": 0.30, "gt_spin_s": 2.5, "rx_pop_fuel": 6.0, "rx_pop_fuel_cap": 45.0, "rx_pop_cool": 0.03, "rx_pop_cool_cap": 0.10}
            MR_M3 = {"gt_barrel_mult": 0.30, "rx_pop_mult": 0.45, "rx_pair_cd": 1.0}
            MR_M4 = {"gt_barrel_mult": 0.30, "rx_pop_mult": 0.45, "rx_pair_cd": 1.0, "gt_spin_mult": 0.35, "gt_spin_s": 2.5, "rx_chain": 2.0, "rx_chain_r": 185.0, "rx_rebound": 1.0}
            MR_BEH = {"dregs": {"dregs": 0.0, "rx_catalytic": 0.25, "fixated_own": 1.0}}

            def gat(label, fuels, set_id="moonshine_run", exo_id="", exo_slot="", xmech=None, **kw):
                base = dict(m2=MR_M2, m3=MR_M3, m4=MR_M4, five="cascade", key_slot="chassis", keymech=GT_KEY,
                            keylines=[], exo_id=exo_id, exo_slot=exo_slot, xmech=xmech,
                            muts={"igniter": "dregs"}, beh_ov=MR_BEH, rules={"PAIR_GRID": 1})
                js.append(ojob("gt_" + label, s, dest, fuels, set_id, **dict(base, **kw)))

            gat("2f_no_exo", ["fuel_napalm", "fuel_hooch"])
            gat("2f_exo_chaser", ["fuel_napalm", "fuel_hooch"], exo_id="exo_hooch_filter_2", exo_slot="filter", xmech={"rx_fuel_pair": 0.50})
            gat("3f_exo_smelter", ["fuel_fryer", "fuel_hooch", "fuel_thermite"], exo_id="exo_thermite_line_3", exo_slot="line",
                xmech={"rx_fuel_pair": 0.50, "rx_smelt_fuel": 10.0, "rx_smelt_shred": 0.05})
            gat("tk_2f_gatling", ["fuel_napalm", "fuel_hooch"], set_id="test_kitchen",
                m2={"rx_pop_fuel": 8.0, "rx_pop_fuel_cap": 50.0, "rx_pop_cool": 0.04, "rx_pop_cool_cap": 0.12},
                m3={"rx_pop_mult": 0.90, "rx_cd": 0.55, "rx_pair_cd": 1.0},
                m4={"rx_pop_mult": 0.90, "rx_cd": 0.55, "rx_pair_cd": 1.0, "rx_chain": 3.0, "rx_chain_r": 195.0, "rx_rebound": 1.0})
    run_stage("third", js)


if __name__ == "__main__":
    globals()[sys.argv[1] if len(sys.argv) > 1 else "first"]()
