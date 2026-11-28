"""LAB (archetypes): the Stacker's kit, flown against today's Hellmouth builds. Nothing here ships: the kit's rules are in
the engine switched off, and these jobs switch them on through the lab's overrides.
    python3 tools/balance/arch_stacker.py first        # the kit as first sized, against today's two Hellmouth ads
    python3 tools/balance/arch_stacker.py table NAME   # the table for a finished stage
"""
from __future__ import annotations
import copy, json, sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import score0986 as S  # noqa: E402
RESULTS = S.RESULTS
SEEDS = (601, 602)
T5FX = {"meltdown": "far", "tesla": "far", "boiler_room": "hot", "hellmouth": "welldone", "glacier": "low", "slow_cooker": "low", "bandolier": "swap", "moonshine_run": "swap",
        "freezer": "cold", "hot_plate": "sear", "nutcracker": "seam", "potluck": "plate", "test_kitchen": "eureka", "oven_mitts": "mitt", "whole_hog": "prime", "last_call": "round"}
T5FX_KIND = {"far": 0.09, "hot": 0.1667, "low": 0.13, "swap": 0.12, "cold": 0.08, "sear": 0.1667, "seam": 0.1667, "plate": 0.06, "eureka": 0.05, "mitt": 0.1667, "prime": 0.09,
             "round": 0.1667, "welldone": 0.1667}
# the numbers, first guesses: every one is a knob for the flights
N = dict(pour=0.5, pour_s=4.0, banked=0.05, banked_cap=0.5, dig_in=1.0, dig_in_s=6.0, grip=0.1, grip_cap=1.0, wd_step=300, wd_mult=0.4, wd_steps=4, anvil_top=12.0, pour_x=2.0)
LANES = {"line": "gusher", "nozzle": "lance", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"}
AFF = ["potent", "pressurized", "cooled"]
PILOT = {"stacker": True, "adaptive_heat": False, "heat_stop": 0.97, "heat_panic_stop": 0.97, "heat_resume": 0.3}


EXO = {"gusher": ("exo_lard_pump_2", "pump"), "clarified": ("exo_lard_filter_2", "filter"), "drip": ("exo_lard_line_3", "line"), "banked": ("exo_lard_line_3", "line")}


def overrides(n: dict, key=True, set_lines=True, five=True, exo="gusher", xmech=None) -> dict:
    ov = {"fuels": {"fuel_lard": {"mechanics": {"pour": n["pour"], "pour_s": n["pour_s"], "pour_fuel": n.get("pour_fuel", 0.0)}}},
          "behaviors": {"anvil": {"anvil": 0.0, "anvil_top": n["anvil_top"]}, "fixated": {"fixated_own": 1.0}},
          # lanes are handling only: the Lance nozzle keeps its narrow, long flame and loses its burn and far lines
          "archetypes": {"lance": {"mechanics": {"far_bonus": 0.0}, "lines": [{"stat": "cone_pct", "amount": -0.6, "step": 0.0, "benefit": False}]},
                         "fan": {"mechanics": {"fan_bonus": 0.0}}},
          "sets": {"hellmouth": {"2": {"_replace": True}, "3": {"_replace": True}}},
          "rules": {"WELL_DONE_STEP": n["wd_step"], "WELL_DONE_MULT": n["wd_mult"], "WELL_DONE_STEPS": n["wd_steps"], "T5FX_KIND_CHANCE": T5FX_KIND,
                    "T5FX": T5FX if five else dict(T5FX, hellmouth="none")}}
    if set_lines:
        ov["sets"]["hellmouth"]["2"]["mechanics"] = {"banked": n["banked"], "banked_cap": n["banked_cap"]}
        if n.get("set2") == "drip":            # the 2-piece feeds the tank instead of easing the heat
            ov["sets"]["hellmouth"]["2"]["mechanics"] = {"drip": n.get("drip", 200.0), "drip_fuel": n.get("drip_fuel", 20.0), "drip_cap": n.get("drip_cap", 0.0)}
        if n.get("set2") == "both":            # fuel back for depth (as Lard's own rule would give it) and Banked Fire as the 2-piece
            ov["sets"]["hellmouth"]["2"]["mechanics"] = {"drip": n.get("drip", 200.0), "drip_fuel": n.get("drip_fuel", 20.0), "banked": n["banked"], "banked_cap": n["banked_cap"]}
        ov["sets"]["hellmouth"]["3"]["mechanics"] = {"dig_in": n["dig_in"], "dig_in_s": n["dig_in_s"]} if n.get("dig", True) else {}
        if n.get("dig_keep"):
            ov["sets"]["hellmouth"]["3"]["mechanics"]["dig_keep"] = 1.0
    if n.get("fire_regen"):                    # the tank refills this many times its rate while it fires (the Siphon gives 1)
        ov["archetypes"]["siphon"] = {"mechanics": {"fire_regen": float(n["fire_regen"])}}
    if key:
        ov["keystones"] = {"fever_grip": {"mechanics": {"fever": 0.0, "lock_mult": 1.0, "grip": n["grip"], "grip_cap": n["grip_cap"]}, "lines": []}}
    ov["exotics"] = {"exo_lard_pump_2": {"mechanics": {"pour_x": n["pour_x"]}, "stats": {}, "text": "GUSHER: Lard's pour climbs twice as high"},
                     "exo_lard_filter_2": {"mechanics": {"clar2": n.get("clar2", 100.0)}, "stats": {}, "text": "CLARIFIED: on a mutant carrying enough Lard, Lard bites its shield and armor as it bites health"},
                     "exo_lard_line_3": {"mechanics": {"drip": n.get("drip", 200.0), "drip_fuel": n.get("drip_fuel", 20.0)}, "stats": {}, "text": "DRIP TRAY: every so many Lard stacks on one mutant put fuel back"}}
    if exo == "banked":                         # survey 5, D1: Banked Fire is the exotic, Drip Tray the 2-piece
        ov["exotics"]["exo_lard_line_3"] = {"mechanics": {"banked": n["banked"], "banked_cap": n["banked_cap"]}, "stats": {}, "text": "BANKED FIRE: less heat while you hold on a mutant carrying your stacks"}
    if xmech is not None and exo:               # a candidate rule worn on that exotic's part
        ov["exotics"][EXO[exo][0]] = {"mechanics": dict(xmech), "stats": {}, "text": "LAB CANDIDATE"}
    return ov


def kit(muts: dict | None = None, key=True, exo="gusher", lanes: dict | None = None, affs=None) -> dict:
    c = L.content()
    aff = [[x, B.affix_value(x, B.ROLL, B.QPOWER[4])] for x in (affs or AFF)]
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"]["hellmouth"]["pieces"]}
    extra = {"plus": True, "temper": 10}
    parts = {}
    ln = dict(LANES, **(lanes or {}))
    xid, xslot = EXO[exo] if exo else ("", "")
    for slot in S.SLOTS:
        beh = (muts or {}).get(slot, "")
        if slot == "shroud" and key:
            parts[slot] = B.item("key_fever_grip", 4, aff, beh) + [{"temper": 10}]
        elif slot == xslot:
            parts[slot] = B.item(xid, 4, aff, beh) + [{"lane": ln[slot], "tier": 5, "temper": 10}]
        elif slot == "shroud" or (slot == "pump" and not exo):
            parts[slot] = B.item(f"{slot}_{ln[slot]}_t5", 4, aff, beh) + [dict(extra)]
        else:
            parts[slot] = B.item(pieces[slot], 4, aff, beh) + [dict({"lane": ln[slot], "tier": 5}, **extra)]
    still = [10, 10, S.STILL[2]]
    return B.build(parts, [("fuel_lard", None)], {"fuel_lard": list(still)}, armor="armor_fridge")


def job(label: str, seed: int, dest: str, n: dict | None = None, pilot=True, muts=None, lanes=None, bot=None, affs=None, **kw) -> dict:
    b = (dict(PILOT, **(bot or {})) if pilot else None)
    j = L.job(f"{label}|{dest}|{seed}", kit(muts, key=kw.get("key", True), exo=kw.get("exo", "gusher"), lanes=lanes, affs=affs), seed, dest=dest, cap=3000.0, start_threat=S.START,
              upgrades={"workbench": 14}, bot=b, tags={})
    j["overrides"] = overrides(n or N, **kw)
    return j


def run(name: str, jobs: list) -> None:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"arch_stacker_{name}")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"arch_stacker_{name}_runs.csv", index=False)
    table(name)


def table(name: str) -> None:
    d = pd.read_csv(RESULTS / f"arch_stacker_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["place"] = p[0], p[1]
    g = d.groupby(["label", "place"]).agg(threat=("threat", "mean"), sd=("threat", "std"), uptime=("uptime", "mean"), cooling=("cooling", "mean"), dry=("dry", "mean"),
                                          locks=("locks", "mean"), peak=("stk_peak", "mean"), extra=("stk_extra", "mean"), flow=("flow", "mean"), dps=("peak_dps", "mean"),
                                          wall=("wall_ms", "mean"), end=("end", lambda x: "|".join(sorted(set(x)))))
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(g.round(2).to_string())


MUTS = {"line": "anvil", "nozzle": "fixated"}


def first() -> None:
    js = []
    ads = S.ads()
    for s in SEEDS:
        for aid in ("hellmouth_hooch", "hellmouth_napalm"):
            j = S.job("today_" + aid, ads[aid], s)
            j["id"] = f"today_{aid}|{ads[aid]['dest']}|{s}"
            js.append(j)
        for dest in ("junk_bazaar",):
            js.append(job("stacker", s, dest))
            js.append(job("stacker_oldpilot", s, dest, pilot=False))
            js.append(job("stacker_behaviors", s, dest, muts=MUTS))
            js.append(job("stacker_nokey", s, dest, key=False))
            js.append(job("stacker_nolines", s, dest, set_lines=False))
            js.append(job("stacker_nofive", s, dest, five=False))
    run("first", js)


PLACES = ("junk_bazaar", "sewer_delta", "rust_flats")
BIG = dict(N, pour=1.0, dig_in=2.0, grip=0.2, grip_cap=2.0, wd_mult=0.8)


def second() -> None:
    """What limits the first kit: the exotic (Lard bites shells at a quarter), the pilot (it left the boss alone), the place, the numbers."""
    js = []
    ads = S.ads()
    for s in SEEDS:
        for dest in PLACES:
            for aid in ("hellmouth_hooch", "hellmouth_napalm"):
                j = S.job("today_" + aid, ads[aid], s)
                j["dest"] = dest
                j["id"] = f"today_{aid}|{dest}|{s}"
                js.append(j)
            bb = {"stacker_boss": True}
            js.append(job("gusher", s, dest, muts=MUTS))
            js.append(job("gusher_boss", s, dest, muts=MUTS, bot=bb))
            js.append(job("clarified_boss", s, dest, muts=MUTS, bot=bb, exo="clarified"))
            js.append(job("drip_boss", s, dest, muts=MUTS, bot=bb, exo="drip"))
            js.append(job("clarified_boss_fan", s, dest, muts=MUTS, bot=bb, exo="clarified", lanes={"nozzle": "fan"}))
            js.append(job("clarified_boss_big", s, dest, BIG, muts=MUTS, bot=bb, exo="clarified"))
            js.append(job("gusher_boss_big", s, dest, BIG, muts=MUTS, bot=bb))
    run("second", js)


SWEEP = {
 "s1_fast": dict(N, dig_in_s=2.0, grip=0.5, grip_cap=1.0, pour_s=2.0, wd_step=100),
 "s2_double": dict(N, dig_in_s=2.0, grip=0.5, grip_cap=2.0, pour_s=2.0, wd_step=100, dig_in=2.0, pour=1.0, wd_mult=0.8),
 "s3_six": dict(N, dig_in_s=2.0, grip=0.5, grip_cap=2.0, pour_s=2.0, wd_step=100, dig_in=2.0, pour=1.0, wd_mult=0.8, wd_steps=6),
 "s4_banked": dict(N, dig_in_s=2.0, grip=0.5, grip_cap=2.0, pour_s=2.0, wd_step=100, dig_in=2.0, pour=1.0, wd_mult=1.0, wd_steps=6, banked=0.1, banked_cap=0.8),
 "s5_four": dict(N, dig_in_s=2.0, grip=1.0, grip_cap=4.0, pour_s=2.0, wd_step=100, dig_in=4.0, pour=1.0, wd_mult=1.0, wd_steps=6, banked=0.1, banked_cap=0.8),
}


def sweep() -> None:
    js = []
    bb = {"stacker_boss": True}
    for s in SEEDS:
        for dest in PLACES:
            for name, n in SWEEP.items():
                js.append(job(name + "_clar", s, dest, n, muts=MUTS, bot=bb, exo="clarified"))
                js.append(job(name + "_gush", s, dest, n, muts=MUTS, bot=bb))
    run("sweep", js)


def worth() -> None:
    """What each piece of the kit is worth at the second numbers (s2_double), with Clarified worn."""
    n = SWEEP["s2_double"]
    js = []
    bb = {"stacker_boss": True}
    for s in SEEDS + (603, 604):
        for dest in ("junk_bazaar", "sewer_delta"):
            js.append(job("full", s, dest, n, muts=MUTS, bot=bb, exo="clarified"))
            js.append(job("no_keystone", s, dest, n, muts=MUTS, bot=bb, exo="clarified", key=False))
            js.append(job("no_2_and_3", s, dest, n, muts=MUTS, bot=bb, exo="clarified", set_lines=False))
            js.append(job("no_five", s, dest, n, muts=MUTS, bot=bb, exo="clarified", five=False))
            js.append(job("no_behaviors", s, dest, n, bot=bb, exo="clarified"))
            js.append(job("no_exotic", s, dest, n, muts=MUTS, bot=bb, exo=""))
            js.append(job("no_pour", s, dest, dict(n, pour=0.0), muts=MUTS, bot=bb, exo="clarified"))
            js.append(job("todays_pilot", s, dest, n, muts=MUTS, pilot=False, exo="clarified"))
            js.append(job("agreed_pilot", s, dest, n, muts=MUTS, exo="clarified"))
    run("worth", js)


def limit() -> None:
    """What limits the kit at the second numbers: the crowd (a wider flame), the ramp lost on every kill (a kill keeps it), and how much of
    Well Done is depth (a step of 300 needs a mutant that lives)."""
    n = SWEEP["s2_double"]
    js = []
    bb = {"stacker_boss": True}
    fan = {"nozzle": "fan"}
    for s in SEEDS + (603, 604):
        for dest in ("junk_bazaar", "sewer_delta"):
            js.append(job("keep", s, dest, dict(n, dig_keep=1), muts=MUTS, bot=bb, exo="clarified"))
            js.append(job("fan", s, dest, n, muts=MUTS, bot=bb, exo="clarified", lanes=fan))
            js.append(job("fan_keep", s, dest, dict(n, dig_keep=1), muts=MUTS, bot=bb, exo="clarified", lanes=fan))
            js.append(job("deep", s, dest, dict(n, wd_step=300), muts=MUTS, bot=bb, exo="clarified"))
            js.append(job("deep_keep", s, dest, dict(n, wd_step=300, dig_keep=1), muts=MUTS, bot=bb, exo="clarified"))
    run("limit", js)


def fuel() -> None:
    """Is the kit bound by fuel? The pour doubles the flow and the stacks landed do not change: count the units fired."""
    n = SWEEP["s2_double"]
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar",):
            js.append(job("full", s, dest, n, muts=MUTS, bot=bb, exo="clarified"))
            js.append(job("no_pour", s, dest, dict(n, pour=0.0), muts=MUTS, bot=bb, exo="clarified"))
            js.append(job("pour_x4", s, dest, dict(n, pour=4.0), muts=MUTS, bot=bb, exo="clarified"))
            js.append(job("drip", s, dest, n, muts=MUTS, bot=bb, exo="drip"))
            js.append(job("gusher", s, dest, n, muts=MUTS, bot=bb, exo="gusher"))
    print(f"fuel: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_fuel")
    d = pd.DataFrame(rows).drop(columns=["tags"], errors="ignore")
    d.to_csv(RESULTS / "arch_stacker_fuel_runs.csv", index=False)
    d["label"] = d["id"].str.split("|", expand=True)[0]
    for c in ("threat", "time", "units", "uptime", "dry", "stk_extra", "locks"):
        d[c] = pd.to_numeric(d[c])
    d["units_s"] = d["units"] / d["time"]
    print(d.groupby("label")[["threat", "time", "units", "units_s", "uptime", "dry", "stk_extra", "locks"]].mean().round(2).to_string())


AFFS = {"a0_potent_flow_cool": ["potent", "pressurized", "cooled"], "a1_potent_regen_cool": ["potent", "recycling", "cooled"], "a2_potent_regen_tank": ["potent", "recycling", "bulging"],
        "a3_regen_tank_cool": ["recycling", "bulging", "cooled"], "a4_potent_regen_flow": ["potent", "recycling", "pressurized"]}


def summary(name: str, by=("label",)) -> None:
    d = pd.read_csv(RESULTS / f"arch_stacker_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["place"] = p[0], p[1]
    d["units_s"] = d["units"] / d["time"]
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(d.groupby(list(by))[["threat", "time", "units_s", "uptime", "dry", "cooling", "stk_extra", "stk_peak", "locks"]].mean().round(2).to_string())


def affixes() -> None:
    """The first kit wore flow affixes on a gun the tank cannot feed. Which three affixes fit a Stacker, and does the pour matter once it is fed?"""
    n = SWEEP["s2_double"]
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS:
        for name, a in AFFS.items():
            js.append(job(name, s, "junk_bazaar", n, muts=MUTS, bot=bb, exo="clarified", affs=a))
            js.append(job(name + "_nopour", s, "junk_bazaar", dict(n, pour=0.0), muts=MUTS, bot=bb, exo="clarified", affs=a))
    print(f"affixes: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_affixes")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / "arch_stacker_affixes_runs.csv", index=False)
    summary("affixes")


def fed() -> None:
    """The kit is bound by fuel (440 units a second of flow, 40 a second of tank). Feed it two ways and fly it again."""
    n = SWEEP["s2_double"]
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def add(label, nn, **kw):
                js.append(job(label, s, dest, nn, bot=bb, exo="clarified", **dict({"muts": MUTS}, **kw)))
            add("tank_x3", dict(n, fire_regen=3.0))
            add("tank_x3_deep", dict(n, fire_regen=3.0, wd_step=300))
            add("set2_drip", dict(n, set2="drip"))
            d = dict(n, set2="drip", wd_step=300)
            add("set2_drip_deep", d)
            add("deep_no_keystone", d, key=False)
            add("deep_no_dig_in", dict(d, dig=False))
            add("deep_no_five", d, five=False)
            add("deep_no_behaviors", d, muts=None)
            add("deep_no_2_piece", dict(d, set2="none", banked=0.0))
    print(f"fed: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_fed")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / "arch_stacker_fed_runs.csv", index=False)
    summary("fed", by=("label", "place"))


def fed2() -> None:
    """Fed from depth: is heat the next limit (Banked Fire on top), does the pour matter yet, and what do smaller numbers hold?"""
    n = dict(SWEEP["s2_double"], wd_step=300)
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def add(label, nn, **kw):
                js.append(job(label, s, dest, nn, bot=bb, exo="clarified", **dict({"muts": MUTS}, **kw)))
            add("both", dict(n, set2="both"))
            add("both_no_pour", dict(n, set2="both", pour=0.0))
            add("both_fuel_x2", dict(n, set2="both", drip_fuel=40.0))
            add("first_fed", dict(N, set2="drip"))
            add("first_fed_both", dict(N, set2="both"))
            add("fast_fed", dict(SWEEP["s1_fast"], set2="drip", wd_step=300))
    print(f"fed2: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_fed2")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / "arch_stacker_fed2_runs.csv", index=False)
    summary("fed2", by=("label", "place"))


def today() -> None:
    """What today's 36 finished ad kits hold on this code, each at its own place: the band a new kit is sized against."""
    ads = S.ads()
    js = []
    for s in SEEDS:
        for aid, ad in ads.items():
            j = S.job("today_" + aid, ad, s)
            j["id"] = f"{aid}|{ad['dest']}|{s}"
            js.append(j)
    print(f"today: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_today")
    d = pd.DataFrame(rows).drop(columns=["tags"], errors="ignore")
    d.to_csv(RESULTS / "arch_stacker_today_runs.csv", index=False)
    p = d["id"].str.split("|", expand=True)
    d["ad"], d["place"] = p[0], p[1]
    d["threat"] = pd.to_numeric(d["threat"])
    g = d.groupby(["ad", "place"])["threat"].mean().sort_values()
    with pd.option_context("display.max_rows", 200):
        print(g.round(1).to_string())
    print("min", round(g.min(), 1), "q25", round(g.quantile(.25), 1), "median", round(g.median(), 1), "q75", round(g.quantile(.75), 1), "max", round(g.max(), 1))
    print(d.groupby("place")["threat"].mean().round(1).to_string())


def mix(k: float, **kw) -> dict:
    """Numbers between the first set (k = 0) and the second (k = 1), with the fuel line as the 2-piece (survey 5, D1) and a ceiling on it."""
    a, b = N, SWEEP["s2_double"]
    n = {x: a[x] + (b[x] - a[x]) * k for x in ("pour", "pour_s", "dig_in", "dig_in_s", "grip", "grip_cap", "wd_mult")}
    return dict(dict(N, **n, wd_step=300, wd_steps=4, set2="drip", drip=200.0, drip_fuel=20.0, drip_cap=0.6), **kw)


def size() -> None:
    """Sizing to 35 at the balanced place (survey 5, D2): how big, and how high the fuel line's ceiling."""
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS:
        for dest in PLACES:
            for k in (0.25, 0.5, 0.75, 1.0):
                for cap in (0.5, 0.75):
                    js.append(job(f"k{int(k * 100)}_cap{int(cap * 100)}", s, dest, mix(k, drip_cap=cap), muts=MUTS, bot=bb, exo="clarified"))
    print(f"size: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_size")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / "arch_stacker_size_runs.csv", index=False)
    wide("size")


# the Stacker's third numbers: between the first and second sets, sized to 35 at the balanced place with Clarified worn
S3 = dict(N, pour=0.9, pour_s=2.5, dig_in=1.75, dig_in_s=3.0, grip=0.4, grip_cap=1.75, wd_mult=0.7, wd_step=300, wd_steps=4, set2="drip", drip=200.0, drip_fuel=20.0, drip_cap=0.75,
          banked=0.05, banked_cap=0.5, anvil_top=12.0)


def final() -> None:
    """The Stacker at its third numbers: every exotic at three places, and what each piece is worth."""
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            for x in ("clarified", "gusher", "banked", ""):
                js.append(job("exo_" + (x or "none"), s, dest, S3, muts=MUTS, bot=bb, exo=x))
        for dest in ("junk_bazaar", "sewer_delta"):
            def add(label, nn, **kw):
                js.append(job(label, s, dest, nn, bot=bb, exo="clarified", **dict({"muts": MUTS}, **kw)))
            add("no_keystone", S3, key=False)
            add("no_dig_in", dict(S3, dig=False))
            add("no_five", S3, five=False)
            add("no_behaviors", S3, muts=None)
            add("no_2_piece", dict(S3, set2="none", banked=0.0))
            add("no_pour", dict(S3, pour=0.0))
            js.append(job("todays_pilot", s, dest, S3, muts=MUTS, pilot=False, exo="clarified"))
    print(f"final: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_final")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / "arch_stacker_final_runs.csv", index=False)
    wide("final")


def fix() -> None:
    """Lard's pour, Gusher and Banked Fire are worth nothing at the third numbers: the gun is bound by fuel, so more flow and less heat
    change nothing. The pour as fuel: a held burst's units take less fuel."""
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS + (603, 604):
        for dest in ("junk_bazaar", "sewer_delta"):
            for pf in (0.3, 0.5):
                n = dict(S3, pour=0.0, pour_fuel=pf)
                js.append(job(f"pourfuel{int(pf * 100)}_clarified", s, dest, n, muts=MUTS, bot=bb, exo="clarified"))
                js.append(job(f"pourfuel{int(pf * 100)}_gusher", s, dest, n, muts=MUTS, bot=bb, exo="gusher"))
                js.append(job(f"pourfuel{int(pf * 100)}_none", s, dest, n, muts=MUTS, bot=bb, exo=""))
                js.append(job(f"pourfuel{int(pf * 100)}_banked", s, dest, n, muts=MUTS, bot=bb, exo="banked"))
    print(f"fix: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_fix2")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / "arch_stacker_fix2_runs.csv", index=False)
    wide("fix2")


# survey 6: Lard's pour is fuel. The fourth numbers are the third with the pour as fuel.
S4 = dict(S3, pour=0.0, pour_fuel=0.3)


def redraft() -> None:
    """Survey 6, B2 and B3: candidates for Gusher and for the line's exotic (Banked Fire's place), and the pilot taught to break off."""
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS + (603, 604):
        for dest in ("junk_bazaar", "sewer_delta"):
            def add(label, exo, xmech=None, bot=bb, pilot=True):
                js.append(job(label, s, dest, S4, muts=MUTS, bot=bot, exo=exo, xmech=xmech, pilot=pilot))
            add("none", "")
            add("clarified", "clarified")
            add("gusher_flow", "gusher", {"pour": 1.0, "pour_s": 2.5})                       # the flow rule Lard gave up, worn as the exotic
            add("pump_banked", "gusher", {"banked": 0.05, "banked_cap": 0.5})                 # Banked Fire's rule on a part that keeps its lane
            add("line_banked", "banked", {"banked": 0.05, "banked_cap": 0.5})                 # on its own part, which gives up the flow lane
            add("pump_carry", "gusher", {"carry": 0.5, "carry_cap": 1200.0})                  # a kill hands half its stacks to the next mutant
            add("line_carry", "banked", {"carry": 0.5, "carry_cap": 1200.0})
            add("pilot_bite15", "clarified", bot=dict(bb, stacker_bite=1.5))
            add("pilot_bite30", "clarified", bot=dict(bb, stacker_bite=3.0))
            add("pilot_today", "clarified", pilot=False)
    print(f"redraft: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_redraft")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / "arch_stacker_redraft_runs.csv", index=False)
    wide("redraft")


def redraft2() -> None:
    """Round two. The first candidates each added less than half again to the damage, which is under one level. These are sized to show."""
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            def add(label, exo, xmech=None):
                js.append(job(label, s, dest, S4, muts=MUTS, bot=bb, exo=exo, xmech=xmech))
            add("none", "")
            add("clarified", "clarified")
            add("pump_splash2", "gusher", {"splash": 2, "splash_r": 200.0})         # the volley also lands on the two mutants nearest your target
            add("pump_splash4", "gusher", {"splash": 4, "splash_r": 200.0})
            add("pump_deep2", "gusher", {"deep_n": 1000, "deep_mult": 2.0})          # a plain x2 at depth, for scale
    print(f"redraft2: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_redraft2")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / "arch_stacker_redraft2_runs.csv", index=False)
    wide("redraft2")


def trim() -> None:
    """With the pour as fuel the kit is a little over the target. Well Done comes down until Clarified holds 35 at the balanced place."""
    bb = {"stacker_boss": True}
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            for wm in (0.5, 0.6):
                n = dict(S4, wd_mult=wm)
                js.append(job(f"wd{int(wm * 100)}_clarified", s, dest, n, muts=MUTS, bot=bb, exo="clarified"))
                js.append(job(f"wd{int(wm * 100)}_none", s, dest, n, muts=MUTS, bot=bb, exo=""))
    print(f"trim: {len(js)} runs")
    rows = L.run_jobs(js, "arch_stacker_trim")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / "arch_stacker_trim_runs.csv", index=False)
    wide("trim")


def wide(name: str) -> None:
    d = pd.read_csv(RESULTS / f"arch_stacker_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["place"] = p[0], p[1]
    d["units_s"] = d["units"] / d["time"]
    t = d.pivot_table(index="label", columns="place", values="threat", aggfunc="mean").round(1)
    t["units_s"] = d.groupby("label")["units_s"].mean().round(0)
    t["peak"] = d.groupby("label")["stk_peak"].mean().round(0)
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(t.to_string())


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "first"
    if cmd == "table":
        table(sys.argv[2])
    else:
        globals()[cmd]()
