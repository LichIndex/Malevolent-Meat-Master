"""LAB (archetypes): the Burst family, lab first. The Flash (Hooch, Last Call) and the Charger (Ion Gel, Glacier Works): every candidate
piece is flown before it is offered. Nothing here ships.
    python3 tools/balance/arch_burst.py flash1
"""
from __future__ import annotations
import sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import score0986 as S  # noqa: E402
RESULTS = S.RESULTS
SEEDS = (601, 602)
PLACES = ("junk_bazaar", "sewer_delta", "rust_flats")
# lanes are handling only: the bonuses these sets' lanes carry are switched off
LANES_OFF = {"bloom": {"mechanics": {"near_pct": 0.0, "near_range": 0.0}}, "stoker": {"mechanics": {"stoker": 0.0, "stoker_cap": 0.0}},
             "fan": {"mechanics": {"fan_bonus": 0.0}}, "lance": {"mechanics": {"far_bonus": 0.0}}}
KEY5 = False            # LAB: the keystone's part is a T5 part with its half step, like the set pieces (with the rule KEY_SCALES)
KIT = {
    "flash": dict(set="last_call", fuel="fuel_hooch", key=("key_flashpoint", "igniter"), aff=["potent", "sticky", "recycling"],
                  exo={"kick": ("exo_hooch_chassis_3", "chassis"), "door": ("exo_hooch_filter_2", "filter"), "fireball": ("exo_hooch_nozzle_3", "nozzle"),
                       "rocket": ("exo_hooch_line_3", "line"), "redline": ("exo_hooch_pump_2", "pump"), "vent": ("exo_hooch_shroud_1", "shroud")},
                  muts={"line": "primed", "pump": "overkill"}, bot=None),
    "charger": dict(set="glacier", fuel="fuel_ion", key=("key_fever_grip", "shroud"), aff=["potent", "recycling", "bulging"],
                    exo={"pulse": ("exo_ion_pump_2", "pump"), "parallel": ("exo_ion_chassis_3", "chassis"), "chain": ("exo_ion_nozzle_3", "nozzle"),
                         "storm": ("exo_ion_line_3", "line")},
                    muts={"line": "pent_up", "igniter": "primed"}, bot={"charger": True}),
}
# first numbers, every one a knob
F = dict(go_up=0.5, opener=60.0, fresh_hit=1.0, front=0.0, exec=0.15, overkill=0.0, lastcall=2.0, encore=0.0)
C = dict(chg=2.0, chg_fill=4.0, chg_spend=3.0, chg_regen=1.0, chg_over=0.0, chg_kill=0.1, chg_fast=0.0, spend4=6.0, pent4=False, bite5=True, cap_gate=1.0)


def overrides(kind: str, n: dict, key=True, rule=True, s2=True, s3=True, s4=True, five=True, xmech=None, exo="", behmech=None) -> dict:
    k = KIT[kind]
    ov = {"archetypes": dict(LANES_OFF), "rules": {}, "sets": {}, "exotics": {}, "fuels": {}, "keystones": {}}
    if behmech is not None:          # a candidate behavior, worn in Dregs's place
        ov["behaviors"] = {"dregs": dict({"dregs": 0.0}, **behmech)}
    if kind == "flash":
        ov["fuels"]["fuel_hooch"] = {"mechanics": {"go_up": n["go_up"]} if rule else {}}
        m3 = {"front": n["front"], "front_s": 1.0} if n["front"] > 0 else {"fresh_hit": n["fresh_hit"], "fresh_s": 1.0}
        m4 = {"overkill": n["overkill"]} if n["overkill"] > 0 else ({"flash_x": n["flash_x"]} if n.get("flash_x", 0) > 0 else {"exec": n["exec"]})
        m5 = {"encore": n["encore"], "encore_s": 1.0} if n["encore"] > 0 else {"lastcall": n["lastcall"], "lastcall_frac": 0.25}
        m4 = dict(m4, **(m5 if five else {}))            # Last Call has no five-piece entry of its own: the payoff rides on the 4-piece in the lab
        ov["sets"]["last_call"] = {"2": {"_replace": True, "mechanics": {"opener": n["opener"], "opener_s": 1.0} if s2 else {}},
                                   "3": {"_replace": True, "mechanics": m3 if s3 else {}},
                                   "4": {"_replace": True, "mechanics": (m4 if s4 else (m5 if five else {}))}}
        if not key:
            ov["keystones"]["flashpoint"] = {}
        elif "flash_close" in n:      # Flashpoint's bonus up close (+180% as shipped)
            ov["keystones"]["flashpoint"] = {"mechanics": {"flash_close": n["flash_close"]}}
    else:
        ov["fuels"]["fuel_ion"] = {"mechanics": {"chg": n["chg"], "chg_fill": n["chg_fill"], "chg_spend": n["chg_spend"]} if rule else {}}
        m2 = {"chg_over": n["chg_over"]} if n["chg_over"] > 0 else {"chg_regen": n["chg_regen"]}
        m3 = {"chg_fast": n["chg_fast"]} if n["chg_fast"] > 0 else {"chg_kill": n["chg_kill"]}
        m4 = {"pent_set": 0.6, "pent_cap": 2.0} if n["pent4"] else {"chg_spend": n["spend4"]}
        m5 = {"chg_bite": 1.0} if n["bite5"] else {}
        ov["sets"]["glacier"] = {"2": {"_replace": True, "mechanics": m2 if s2 else {}},
                                 "3": {"_replace": True, "mechanics": m3 if s3 else {}},
                                 "4": {"_replace": True, "mechanics": dict(m4 if s4 else {}, **(m5 if five else {}))}}
        ov["rules"]["T5FX"] = {"glacier": "none", "hellmouth": "hot", "whole_hog": "none"}
        if key:      # the Capacitor, flown on the shroud
            ov["keystones"]["fever_grip"] = {"mechanics": {"fever": 0.0, "lock_mult": 1.0, "cap_gate": n["cap_gate"]}, "lines": []}
    if xmech is not None and exo:
        ov["exotics"][k["exo"][exo][0]] = {"mechanics": dict(xmech), "stats": {}, "text": "LAB CANDIDATE"}
    return ov


def kit(kind: str, key=True, exo="", muts="default") -> dict:
    k = KIT[kind]
    c = L.content()
    aff = [[x, B.affix_value(x, B.ROLL, B.QPOWER[4])] for x in k["aff"]]
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"][k["set"]]["pieces"]}
    lanes = {c["set_pieces"][p]["slot"]: c["set_pieces"][p].get("lane", "") for p in c["sets"][k["set"]]["pieces"]}
    mm = k["muts"] if muts == "default" else (muts or {})
    kid, kslot = k["key"] if key else ("", "")
    xid, xslot = k["exo"][exo] if exo else ("", "")
    # five set pieces: the keystone's part and the exotic's part wear something else; where one is missing a plain T5 part of the same lane fills in
    used = [s for s in (kslot, xslot) if s]
    plain = [s for s in S.SLOTS if s not in used][-(2 - len(used)):] if len(used) < 2 else []
    parts = {}
    for slot in S.SLOTS:
        beh = mm.get(slot, "")
        if slot == kslot:
            parts[slot] = B.item(kid, 4, aff, beh) + [{"tier": 5, "plus": True, "temper": 10} if KEY5 else {"temper": 10}]
        elif slot == xslot:
            parts[slot] = B.item(xid, 4, aff, beh) + [{"lane": lanes[slot], "tier": 5, "temper": 10}]
        elif slot in plain:
            parts[slot] = B.item(f"{slot}_{lanes[slot]}_t5", 4, aff, beh) + [{"plus": True, "temper": 10}]
        else:
            parts[slot] = B.item(pieces[slot], 4, aff, beh) + [{"tier": 5, "plus": True, "temper": 10}]
    still = [10, 10, S.STILL[2]]
    return B.build(parts, [(k["fuel"], None)], {k["fuel"]: list(still)}, armor="armor_fridge")


def job(kind: str, label: str, seed: int, dest: str, n: dict, pilot=True, muts="default", exo="", key=True, **kw) -> dict:
    k = KIT[kind]
    j = L.job(f"{label}|{dest}|{seed}", kit(kind, key=key, exo=exo, muts=muts), seed, dest=dest, cap=3000.0, start_threat=S.START,
              upgrades={"workbench": 14}, bot=(dict(k["bot"]) if (pilot and k["bot"]) else None), tags={})
    j["overrides"] = overrides(kind, n, key=key, exo=exo, **kw)
    return j


def wide(name: str) -> None:
    d = pd.read_csv(RESULTS / f"arch_burst_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["place"] = p[0], p[1]
    d["units_s"] = d["units"] / d["time"]
    t = d.pivot_table(index="label", columns="place", values="threat", aggfunc="mean").round(1)
    for c, src in (("units_s", "units_s"), ("uptime", "uptime"), ("flow", "flow"), ("peak_dps", "peak_dps")):
        t[c] = d.groupby("label")[src].mean().round(1)
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(t.to_string())


def run(name: str, jobs: list) -> None:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"arch_burst_{name}")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"arch_burst_{name}_runs.csv", index=False)
    wide(name)


def today_jobs(prefix: str, s: int) -> list:
    ads = S.ads()
    js = []
    for aid in [a for a in ads if a.startswith(prefix)]:
        for dest in PLACES:
            j = S.job("today_" + aid, ads[aid], s)
            j["dest"] = dest
            j["id"] = f"today_{aid}|{dest}|{s}"
            js.append(j)
    return js


def slate(kind: str, n: dict, s: int, dest: str, alts: dict, exos: list, tag="") -> list:
    js = []
    def add(label, nn=None, **kw):
        js.append(job(kind, tag + label, s, dest, nn or n, **kw))
    add("kit")
    add("no_rule", rule=False)
    add("no_keystone", key=False)
    add("no_2", s2=False)
    add("no_3", s3=False)
    add("no_4", s4=False)
    add("no_five", five=False)
    add("no_behaviors", muts=None)
    add("todays_pilot", pilot=False)
    for label, ch in alts.items():
        add(label, dict(n, **ch))
    for x in exos:
        add("exo_" + x, exo=x)
    return js


def flash2() -> None:
    """Again, with the execute fixed: it had dealt endless damage, which the Overkill behavior then carried on to everything nearby."""
    js = []
    for s in SEEDS:
        for dest in PLACES:
            js += slate("flash", F, s, dest, {"alt3_front": dict(front=1.0), "alt5_encore": dict(encore=1.0)},
                        ["kick", "door", "fireball", "rocket", "redline"])
    run("flash2", js)


def charger2() -> None:
    """Sized up: the first numbers held 31 against today's 34. A bigger charge; the keystone's gate goes with the rule."""
    n = dict(C, chg=4.0)
    js = []
    for s in SEEDS:
        for dest in PLACES:
            js += [j for j in slate("charger", n, s, dest, {"alt2_overfill": dict(chg_over=1.0), "alt3_fast": dict(chg_fast=1.0), "alt4_cold_start": dict(pent4=True),
                                                           "chg6": dict(chg=6.0), "chg3": dict(chg=3.0)},
                                    ["pulse", "parallel", "chain"]) if not j["id"].startswith("no_rule")]
            js.append(job("charger", "no_rule_no_keystone", s, dest, n, rule=False, key=False))
            js.append(job("charger", "no_keystone_own_pilot", s, dest, n, key=False))
            js.append(job("charger", "no_keystone_todays_pilot", s, dest, n, key=False, pilot=False))
    run("charger2", js)


def flash3() -> None:
    """Two more seeds of the second slate."""
    js = []
    for s in (603, 604):
        for dest in PLACES:
            js += slate("flash", F, s, dest, {"alt3_front": dict(front=1.0), "alt5_encore": dict(encore=1.0)},
                        ["kick", "door", "fireball", "rocket", "redline"])
    run("flash3", js)


def charger3() -> None:
    n = dict(C, chg=4.0)
    js = []
    for s in (603, 604):
        for dest in PLACES:
            js += [j for j in slate("charger", n, s, dest, {"alt2_overfill": dict(chg_over=1.0), "alt3_fast": dict(chg_fast=1.0), "alt4_cold_start": dict(pent4=True)},
                                    ["pulse", "parallel", "chain"]) if not j["id"].startswith("no_rule")]
            js.append(job("charger", "no_rule_no_keystone", s, dest, n, rule=False, key=False))
    run("charger3", js)


def round2() -> None:
    """The weak slots again: a bigger opener, two more 4-pieces, and each behavior by itself."""
    n = dict(C, chg=4.0)
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def fl(label, nn=None, **kw):
                js.append(job("flash", "fl_" + label, s, dest, nn or F, **kw))
            fl("opener200", dict(F, opener=200.0))
            fl("alt4_twice", dict(F, flash_x=1.0))
            fl("alt4_exec30", dict(F, exec=0.3))
            for b in ("primed", "overkill", "cull", "volatile", "marked", "spread"):
                fl("beh_" + b, muts={"line": b})
            def ch(label, nn=None, **kw):
                js.append(job("charger", "ch_" + label, s, dest, nn or n, **kw))
            ch("kill30", dict(n, chg_kill=0.3))
            for b in ("pent_up", "primed", "cull", "marked", "overkill", "opportunist"):
                ch("beh_" + b, muts={"line": b})
    run("round2", js)


# survey 8: the rules as taken. Sizes to settle: the opener at 200 units; the front, the double and the last call trimmed until Kick holds 35.
def fmix(front: float, twice: float, last: float) -> dict:
    return dict(F, opener=200.0, front=front, flash_x=twice, lastcall=last)
C2 = dict(C, chg=4.0, chg_kill=0.3)


def size() -> None:
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            for tag, n in (("f_50_50_150", fmix(0.5, 0.5, 1.5)), ("f_50_50_100", fmix(0.5, 0.5, 1.0)), ("f_30_30_100", fmix(0.3, 0.3, 1.0))):
                js.append(job("flash", tag + "_kick", s, dest, n, exo="kick", muts={"pump": "overkill"}))
                js.append(job("flash", tag + "_none", s, dest, n, muts={"pump": "overkill"}))
            for tag, n in (("c_chg4", C2), ("c_chg3", dict(C2, chg=3.0))):
                js.append(job("charger", tag + "_pulse", s, dest, n, exo="pulse", muts={"line": "pent_up"}))
                js.append(job("charger", tag + "_none", s, dest, n, muts={"line": "pent_up"}))
    run("size", js)


def close() -> None:
    """The Flash is a level over with Kick. Flashpoint's bonus up close, trimmed."""
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            for c in (1.2, 0.8):
                n = dict(fmix(0.3, 0.3, 1.0), flash_close=c)
                js.append(job("flash", f"close{int(c * 100)}_kick", s, dest, n, exo="kick", muts={"pump": "overkill"}))
                js.append(job("flash", f"close{int(c * 100)}_none", s, dest, n, muts={"pump": "overkill"}))
    run("close", js)


def redraft() -> None:
    """Survey 8: a third exotic and an own behavior for the Flash, a behavior for the Charger to lend. Each against the first-flown kit without it."""
    js = []
    for s in SEEDS + (603, 604):
        for dest in ("junk_bazaar", "sewer_delta"):
            js.append(job("flash", "fx_short_half", s, dest, F, exo="door", xmech={"short_cost": 0.5, "short_s": 1.0}))     # the first second of a burst takes half the fuel
            js.append(job("flash", "fx_low_double", s, dest, F, exo="door", xmech={"low_hit": 1.0}))                       # a mutant under half health takes it twice as hard
            js.append(job("flash", "fx_rocket_vent", s, dest, F, exo="vent"))                                              # as today
            js.append(job("flash", "fb_kill_fuel", s, dest, F, muts={"pump": "dregs"}, behmech={"kill_fuel": 20.0}))       # a kill puts 20 fuel back
            js.append(job("flash", "fb_low_half", s, dest, F, muts={"pump": "dregs"}, behmech={"low_hit": 0.5}))
            js.append(job("charger", "cb_front", s, dest, dict(C, chg=4.0), muts={"line": "dregs"}, behmech={"front": 0.5, "front_s": 1.0}))   # the first second of a burst hits half again as hard
            js.append(job("charger", "cb_low_half", s, dest, dict(C, chg=4.0), muts={"line": "dregs"}, behmech={"low_hit": 0.5}))
    run("redraft", js)


def flash1() -> None:
    js = []
    for s in SEEDS:
        js += today_jobs("last_call", s)
        for dest in ("junk_bazaar", "sewer_delta"):
            js += slate("flash", F, s, dest, {"alt3_front": dict(front=1.0), "alt4_overkill": dict(overkill=6.0), "alt5_encore": dict(encore=1.0)},
                        ["kick", "door", "fireball", "rocket", "redline"])
    run("flash1", js)


def charger1() -> None:
    js = []
    for s in SEEDS:
        js += today_jobs("glacier", s)
        for dest in ("junk_bazaar", "sewer_delta"):
            js += slate("charger", C, s, dest, {"alt2_overfill": dict(chg_over=1.0), "alt3_fast": dict(chg_fast=1.0), "alt4_cold_start": dict(pent4=True)},
                        ["pulse", "parallel", "chain", "storm"])
    run("charger1", js)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "flash1"
    if cmd == "wide":
        wide(sys.argv[2])
    else:
        globals()[cmd]()
