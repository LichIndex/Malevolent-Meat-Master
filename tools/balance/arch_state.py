"""LAB (archetypes): the State family, lab first. The Furnace (Boiler Room, any fuel: flown on Thermite and on Hooch) and the Frenzy
(Fryer Oil, Deep Fryer). Each piece is measured against the kit without it. Nothing here ships.
    python3 tools/balance/arch_state.py first
"""
from __future__ import annotations
import sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
import labcore as L  # noqa: E402
import score0986 as S  # noqa: E402
import arch_burst as U  # noqa: E402
RESULTS = S.RESULTS
SEEDS = (601, 602)
FOUR = SEEDS + (603, 604)
PLACES = U.PLACES
TH = {"forge": ("exo_thermite_pump_2", "pump"), "sink": ("exo_thermite_chassis_3", "chassis"), "cracked": ("exo_thermite_filter_2", "filter"),
      "spray": ("exo_thermite_igniter_3", "igniter"), "lance": ("exo_thermite_nozzle_3", "nozzle"), "smelter": ("exo_thermite_line_3", "line")}
HO = {"kick": ("exo_hooch_chassis_3", "chassis"), "redline": ("exo_hooch_pump_2", "pump"), "fireball": ("exo_hooch_nozzle_3", "nozzle"),
      "flashbang": ("exo_hooch_igniter_3", "igniter"), "door": ("exo_hooch_filter_2", "filter"), "rocket": ("exo_hooch_line_3", "line")}
FRY = {"seasoned": ("exo_fryer_line_3", "line"), "station": ("exo_fryer_chassis_3", "chassis"), "crispy": ("exo_fryer_pump_2", "pump"),
       "battered": ("exo_fryer_igniter_3", "igniter"), "tender": ("exo_fryer_filter_2", "filter"), "stiff": ("exo_fryer_shroud_1", "shroud")}
AFF = ["potent", "sticky", "recycling"]
U.KIT["furnace_th"] = dict(set="boiler_room", fuel="fuel_thermite", key=("key_fever_grip", "shroud"), aff=AFF, exo=TH,
                           muts={"pump": "marked", "igniter": "deadeye"}, bot=None)
U.KIT["furnace_ho"] = dict(U.KIT["furnace_th"], fuel="fuel_hooch", exo=HO)
U.KIT["furnace_la"] = dict(U.KIT["furnace_th"], fuel="fuel_lard", exo={})
U.KIT["frenzy"] = dict(set="deep_fryer", fuel="fuel_fryer", key=("key_feeding_frenzy", "nozzle"), aff=AFF, exo=FRY,
                       muts={"pump": "marked", "igniter": "deadeye"}, bot=None)
U.KIT["frenzy_ig"] = dict(U.KIT["frenzy"], key=("key_flashpoint", "igniter"))
FU = dict(cap2=0.25, heat3=1.2, cooker=1.0, fever=5.0)
FR = dict(frenzy=0.02, cap=1.0, free=1.0, kill_fuel=5.0, streak_x=1.0, cap4=2.5)
T5 = {"glacier": "low", "hellmouth": "hot", "whole_hog": "none", "meltdown": "far", "slow_cooker": "low", "boiler_room": "hot", "deep_fryer": "frenzy"}


def overrides(kind: str, n: dict, key=True, rule=True, s2=True, s3=True, s4=True, five=True, m2=None, m3=None, m4=None, keymech=None, keylines=None,
              rules=None, five_kind="frenzy") -> dict:
    ov = {"archetypes": dict(U.LANES_OFF), "rules": dict(rules or {}), "sets": {}, "exotics": {}, "keystones": {}, "fuels": {}}
    t5 = dict(T5)
    if kind.startswith("furnace"):
        if kind == "furnace_ho":
            ov["fuels"] = {"fuel_hooch": {"mechanics": {"go_up": 0.5}}}
        if kind == "furnace_la":
            ov["fuels"] = {"fuel_lard": {"mechanics": {"pour_fuel": 0.3, "pour_s": 2.5}}}
        ov["sets"]["boiler_room"] = {
            "2": dict({"_replace": True, "mechanics": dict(m2 or {})}, **({"stats": {"heat_cap_pct": n["cap2"]}} if s2 and m2 is None else {})),
            "3": {"_replace": True, "mechanics": (dict(m3) if m3 is not None else {"heat_damage": n["heat3"]}) if s3 else {}},
            "4": {"_replace": True, "mechanics": (dict(m4) if m4 is not None else {"pressure_cooker": n["cooker"]}) if s4 else {}}}
        if not five:
            t5["boiler_room"] = "none"
        if key and keymech is not None:
            ov["keystones"]["fever_grip"] = {"_replace": True, "mechanics": dict(keymech)}
        elif key and n["fever"] != 5.0:
            ov["keystones"]["fever_grip"] = {"mechanics": {"fever": n["fever"]}}
    else:
        ov["fuels"] = {"fuel_fryer": {"mechanics": dict({"frenzy": n["frenzy"], "frenzy_cap": n["cap"], "frenzy_free": n["free"]},
                                                           **({"streak_leak": n["leak"]} if n.get("leak") else {})) if rule else {}}}
        ov["sets"]["deep_fryer"] = {
            "2": {"_replace": True, "mechanics": (dict(m2) if m2 is not None else ({"streak_floor": n["floor"]} if n.get("floor") else {"kill_fuel": n["kill_fuel"]})) if s2 else {}},
            "3": {"_replace": True, "mechanics": (dict(m3) if m3 is not None else {"streak_x": n["streak_x"]}) if s3 else {}},
            "4": {"_replace": True, "mechanics": (dict(m4) if m4 is not None else {"frenzy_cap": n["cap4"]}) if s4 else {}}}
        t5["deep_fryer"] = five_kind if five else "none"
        if key:
            kid = U.KIT[kind]["key"][0].replace("key_", "")
            if kid == "feeding_frenzy":      # as today, less its close bonus (close lines are the Brawler's)
                km = dict(keymech) if keymech is not None else {"streak_per": 0.1, "streak_cap": 2.5}
                ov["keystones"][kid] = dict({"_replace": True, "mechanics": km}, **({"lines": keylines} if keylines is not None else {}))
            else:
                ov["keystones"][kid] = {"_replace": True, "mechanics": dict(keymech or {}), "lines": []}
    ov["rules"]["T5FX"] = t5
    return ov


def job(kind: str, label: str, seed: int, dest: str, n: dict, bot=None, muts="default", exo="", key=True, **kw) -> dict:
    j = L.job(f"{label}|{dest}|{seed}", U.kit(kind, key=bool(key), exo=exo, muts=muts), seed, dest=dest, cap=3000.0, start_threat=S.START,
              upgrades={"workbench": 14}, bot=bot, tags={})
    j["overrides"] = overrides(kind, n, key=bool(key), **kw)
    return j


def run(name: str, jobs: list) -> None:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"arch_state_{name}")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"arch_state_{name}_runs.csv", index=False)
    d = pd.read_csv(RESULTS / f"arch_state_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["place"] = p[0], p[1]
    d["units_s"] = d["units"] / d["time"]
    t = d.pivot_table(index="label", columns="place", values="threat", aggfunc="mean").round(1)
    for c in ("units_s", "uptime", "cooling", "dry", "streak_avg", "streak_full", "heat_avg", "heat_fire"):
        if c not in d:
            continue
        t[c] = d.groupby("label")[c].mean().round(2)
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(t.to_string())


def slate(kind: str, n: dict, s: int, dest: str, exos: list, tag: str) -> list:
    js = []
    def add(label, **kw):
        js.append(job(kind, tag + label, s, dest, n, **kw))
    add("kit")
    add("no_keystone", key=False)
    add("no_2", s2=False)
    add("no_3", s3=False)
    add("no_4", s4=False)
    add("no_five", five=False)
    add("no_behaviors", muts=None)
    if not kind.startswith("furnace"):
        add("no_rule", rule=False)
    for x in exos:
        add("exo_" + x, exo=x)
    return js


def first() -> None:
    """Both kits from pieces that exist, plus the Frenzy's streak as flow. Two seeds, two places."""
    js = []
    for s in SEEDS:
        js += U.today_jobs("boiler_room", s)
        js += U.today_jobs("deep_fryer", s)
        for dest in ("junk_bazaar", "sewer_delta"):
            js += slate("furnace_th", FU, s, dest, ["forge", "sink", "cracked"], "ft_")
            js += slate("furnace_ho", FU, s, dest, ["kick"], "fh_")
            js += slate("frenzy", FR, s, dest, ["seasoned", "station", "crispy", "battered", "tender"], "z_")
            js.append(job("frenzy", "z_flow_costs_fuel", s, dest, dict(FR, free=0.0)))
            js.append(job("frenzy", "z_key_today", s, dest, FR, keymech={"streak_per": 0.1, "streak_cap": 2.5, "near_pct": 2.2, "near_range": 280.0}))
    run("first", js)


def second() -> None:
    """The Furnace starved of fuel and the Frenzy pinned at its cap: fuel for the hot gun, a floor under the heat, a bigger engine line;
    a slower streak, so that what builds it and holds it can show."""
    js = []
    HF, FL = {"hot_fuel": 0.6}, {"hot_floor": 0.5}
    V2 = dict(m2={"hot_fuel": 0.6, "hot_floor": 0.5})
    SLOW = dict(FR, frenzy=0.01)
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def fu(label, n=FU, kind="furnace_ho", **kw):
                js.append(job(kind, label, s, dest, n, **kw))
            fu("fh_kit")
            fu("fh_2_hot_fuel60", m2=HF)
            fu("fh_2_hot_fuel90", m2={"hot_fuel": 0.9})
            fu("fh_2_floor50", m2=FL)
            fu("fh_2_floor70", m2={"hot_floor": 0.7})
            fu("fh_v2", **V2)
            fu("fh_v2_heat3", dict(FU, heat3=3.0), **V2)
            fu("fh_v2_heat3_no_4", dict(FU, heat3=3.0), s4=False, **V2)
            fu("fh_v2_heat3_no_key", dict(FU, heat3=3.0), key=False, **V2)
            fu("fh_v2_heat3_no_five", dict(FU, heat3=3.0), five=False, **V2)
            fu("fh_v2_heat3_kick", dict(FU, heat3=3.0), exo="kick", **V2)
            fu("fl_kit", kind="furnace_la")
            fu("fl_v2_heat3", dict(FU, heat3=3.0), kind="furnace_la", **V2)
            def fz(label, n=FR, **kw):
                js.append(job("frenzy", label, s, dest, n, **kw))
            fz("z_kit")
            fz("z_slow", SLOW)
            fz("z_slow_hold12", SLOW, rules={"STREAK_HOLD": 12.0})
            fz("z_slow_no_3", SLOW, s3=False)
            fz("z_slow_vent", SLOW, m2={"kill_vent": 0.02})
            fz("z_slower", dict(FR, frenzy=0.005))
            fz("z_slow_five100", SLOW, rules={"T5FX_STREAK": 100.0})
    run("second", js)


Z2 = dict(FR, frenzy=0.05, leak=0.05, floor=10.0)
F3 = dict(FU, heat3=5.0)
HOT2 = {"hot_fuel": 0.6}


def third() -> None:
    """The Furnace with fuel for the hot gun, its engine line sized up, piece by piece. The Frenzy with a streak that leaks (5% of itself a
    second), so that it follows the pace of the kills instead of climbing all run."""
    js = []
    for s in FOUR:
        for dest in PLACES:
            two = dest != "rust_flats"
            def fu(label, n=F3, **kw):
                js.append(job("furnace_ho", label, s, dest, n, **dict(dict(m2=HOT2), **kw)))
            fu("fh_heat5")
            fu("fh_heat8", dict(FU, heat3=8.0))
            if two:
                fu("fh_heat5_no_2", s2=False, m2=None)
                fu("fh_heat5_no_3", s3=False)
                fu("fh_heat5_no_4", s4=False)
                fu("fh_heat5_no_five", five=False)
                fu("fh_heat5_no_key", key=False)
                def fz(label, n=Z2, **kw):
                    js.append(job("frenzy", label, s, dest, n, **kw))
                fz("z2_kit")
                fz("z2_no_rule", rule=False)
                fz("z2_no_2", s2=False)
                fz("z2_no_3", s3=False)
                fz("z2_no_4", s4=False)
                fz("z2_no_five", five=False)
                fz("z2_no_key", key=False)
                fz("z2_leak10", dict(Z2, leak=0.1))
                fz("z2_tender", exo="tender")
    run("third", js)


Z3 = dict(FR, frenzy=0.02, leak=0.1)
VENT = {"kill_vent": 0.02}


def fourth() -> None:
    """The Frenzy with its jobs split: a kill vents heat (2), kills count double (3), the cap rises (4), and the five-piece only doubles
    volleys at a streak of 20. The streak leaks a tenth of itself a second and a point of it is worth 2% flow."""
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def fz(label, n=Z3, **kw):
                js.append(job("frenzy", label, s, dest, n, **dict(dict(m2=VENT, five_kind="frenzy2"), **kw)))
            fz("z3_kit")
            fz("z3_no_rule", rule=False)
            fz("z3_no_2", m2={})
            fz("z3_no_3", s3=False)
            fz("z3_no_4", s4=False)
            fz("z3_no_five", five=False)
            fz("z3_no_key", key=False)
            fz("z3_five_noheat", five_kind="frenzy")
            fz("z3_vent05", m2={"kill_vent": 0.05})
    run("fourth", js)


def fifth() -> None:
    """Between a streak pinned at its cap and one that never takes off: is there a middle?"""
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            for tag, per, leak in (("p3_l10", 0.03, 0.1), ("p4_l15", 0.04, 0.15), ("p5_l20", 0.05, 0.2), ("p4_l10", 0.04, 0.1)):
                n = dict(FR, frenzy=per, leak=leak)
                for lab, kw in (("kit", {}), ("no_2", dict(m2={})), ("no_3", dict(s3=False)), ("no_4", dict(s4=False))):
                    js.append(job("frenzy", f"z4_{tag}_{lab}", s, dest, n, **dict(dict(m2=VENT, five_kind="frenzy2"), **kw)))
    run("fifth", js)


def sixth() -> None:
    """Survey 12: Hooch's exotics on the Furnace; the Frenzy's leaking streak with Feeding Time's heat part, looking for the setting that sits
    at its cap about half the time."""
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            for x in ("redline", "fireball", "flashbang", "door", "rocket"):
                js.append(job("furnace_ho", "fh_exo_" + x, s, dest, F3, m2=HOT2, exo=x))
            for tag, per, leak, fl in (("p4_l10", 0.04, 0.1, 0), ("p3_l10", 0.03, 0.1, 0), ("p3_l10_f20", 0.03, 0.1, 20), ("p4_l15", 0.04, 0.15, 0),
                                       ("p4_l15_f20", 0.04, 0.15, 20), ("p5_l15", 0.05, 0.15, 0), ("p3_l07", 0.03, 0.07, 0), ("p2_l10_f20", 0.02, 0.1, 20)):
                n = dict(FR, frenzy=per, leak=leak)
                js.append(job("frenzy", "z5_" + tag, s, dest, n, m2={"streak_floor": float(fl)} if fl else {}))
    run("sixth", js)


Z6 = dict(FR, frenzy=0.03, leak=0.07)
FLOOR = {"streak_floor": 20.0}


def seventh() -> None:
    """Sizing. The Furnace with Redline, its heat line trimmed. The Frenzy: 3% flow a point, leaking 7% a second, a floor of 20 as its 2-piece."""
    js = []
    for s in FOUR:
        for dest in PLACES:
            for h in (5.0, 3.0, 2.0):
                js.append(job("furnace_ho", f"fh_redline_heat{int(h)}", s, dest, dict(FU, heat3=h), m2=HOT2, exo="redline"))
            def fz(label, n=Z6, **kw):
                js.append(job("frenzy", label, s, dest, n, **dict(dict(m2=FLOOR), **kw)))
            fz("z6_kit")
            fz("z6_tender", exo="tender")
            fz("z6_l06", dict(Z6, leak=0.06))
            if dest != "rust_flats":
                fz("z6_no_rule", rule=False)
                fz("z6_no_2", m2={})
                fz("z6_no_3", s3=False)
                fz("z6_no_4", s4=False)
                fz("z6_no_five", five=False)
                fz("z6_no_key", key=False)
    run("seventh", js)


def eighth() -> None:
    """Trims: the Furnace with Redline by Fever Grip's size; the Frenzy with Tenderise by its cap."""
    js = []
    for s in FOUR:
        for dest in PLACES:
            for f in (3.0, 2.0):
                js.append(job("furnace_ho", f"fh_redline_fever{int(f)}", s, dest, dict(F3, fever=f), m2=HOT2, exo="redline"))
            for tag, c in (("200", 2.0), ("175", 1.75)):
                js.append(job("frenzy", f"z6_tender_cap{tag}", s, dest, dict(Z6, cap4=c), m2={}, exo="tender"))
    run("eighth", js)


CH = {"far": 0.09, "hot": 0.1667, "low": 0.13, "swap": 0.12, "cold": 0.08, "sear": 0.1667, "seam": 0.1667, "plate": 0.06, "eureka": 0.05,
      "mitt": 0.1667, "prime": 0.09, "round": 0.1667, "frenzy": 0.1667, "frenzy2": 0.1667}


def ninth() -> None:
    """The Furnace with Redline trimmed by Blowoff's chance. The Frenzy with the heat part moved from the five-piece to the 2-piece."""
    js = []
    for s in FOUR:
        for dest in PLACES:
            for tag, c in (("10", 0.10), ("06", 0.06)):
                js.append(job("furnace_ho", f"fh_redline_blow{tag}", s, dest, F3, m2=HOT2, exo="redline", rules={"T5FX_KIND_CHANCE": dict(CH, hot=c)}))
            n = dict(Z6, cap4=1.75)
            js.append(job("frenzy", "z8_cool2", s, dest, n, m2={"streak_cool": 20.0}, five_kind="frenzy2", exo="tender"))
            if dest != "rust_flats":
                js.append(job("frenzy", "z8_cool2_no_2", s, dest, n, m2={}, five_kind="frenzy2", exo="tender"))
                js.append(job("frenzy", "z8_cool2_no_five", s, dest, n, m2={"streak_cool": 20.0}, five=False, exo="tender"))
    run("ninth2", js)


if __name__ == "__main__":
    globals()[sys.argv[1] if len(sys.argv) > 1 else "first"]()
