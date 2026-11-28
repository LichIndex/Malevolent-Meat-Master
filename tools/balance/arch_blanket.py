"""LAB (archetypes): the Blanket's kit (survey 5), flown against today's Whole Hog builds. Nothing here ships: the kit's rules are
in the engine switched off, and these jobs switch them on through the lab's overrides.
    python3 tools/balance/arch_blanket.py first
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
import arch_stacker as A  # noqa: E402
RESULTS = S.RESULTS
SEEDS = (601, 602)
PLACES = ("junk_bazaar", "sewer_delta", "rust_flats")
T5FX = dict(A.T5FX, whole_hog="wholehog", hellmouth="blow")
T5FX_KIND = dict(A.T5FX_KIND, wholehog=0.1667, blow=0.1667)
# first guesses: every one is a knob for the flights
N = dict(fresh=1.0, catching=2, catch_deg=20.0, catch_reach=0.25, dead_count=6.0, wh_per=0.05, wh_cap=1.0, arc=60.0, arc_s=2.0,
         ferment_n=8, seep=0.5, seep_n=3, seep_r=200.0, kindling=6, crowd=0.3, crowd_n=5)
LANES = {"line": "gusher", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "distiller", "shroud": "heatsink"}
AFF = ["potent", "recycling", "cooled"]
PILOT = {"blanket": True}
EXO = {"glob": ("exo_napalm_pump_2", "pump"), "ferment": ("exo_napalm_chassis_3", "chassis"), "seeps": ("exo_napalm_filter_2", "filter")}
MUTS = {"line": "dregs", "igniter": "primed"}          # two behaviors' slots, rewritten below as Kindling and Crowd-Pleaser


def overrides(n: dict, key=True, five=True, set2=True, set3=True, set4=True, clings=True, fuelmech=None, xmech=None, exo="") -> dict:
    ov = {"fuels": {"fuel_napalm": {"mechanics": (dict(fuelmech) if fuelmech is not None else ({"clings": 1.0} if clings else {}))}},
          "behaviors": {"dregs": {"dregs": 0.0, "kindling": n["kindling"]}, "primed": {"primer_units": 0.0, "primer_bonus": 0.0, "crowd": n["crowd"], "crowd_n": n["crowd_n"]}},
          # lanes are handling only
          "archetypes": {"fan": {"mechanics": {"fan_bonus": 0.0}}, "lance": {"mechanics": {"far_bonus": 0.0}}},
          "sets": {"whole_hog": {"2": {"_replace": True, "mechanics": {"fresh": n["fresh"], "fresh_fuel": n.get("fresh_fuel", 0.0)} if set2 else {}},
                                 "3": {"_replace": True, "mechanics": ({"heads": n["heads"], "heads_boss": n.get("heads_boss", 10)} if n.get("heads") else
                                                                       {"catching": n["catching"], "catch_deg": n["catch_deg"], "catch_reach": n["catch_reach"]}) if set3 else {}},
                                 "4": {"_replace": True, "mechanics": {"dead_count": n["dead_count"]} if set4 else {}}}},
          "rules": {"WHOLE_HOG_PER": n["wh_per"], "WHOLE_HOG_CAP": n["wh_cap"], "T5FX_KIND_CHANCE": T5FX_KIND, "T5FX": T5FX if five else dict(T5FX, whole_hog="none")},
          "exotics": {"exo_napalm_pump_2": {"mechanics": {"x_glob": 0.5, "x_glob_r": 150.0, "x_glob_mult": 1.0, "x_glob_stun": 0.0}, "stats": {}, "text": "GLOB LAUNCHER: a splat lights everything it lands on, at any range"},
                      "exo_napalm_chassis_3": {"mechanics": {"ferment_n": n["ferment_n"]}, "stats": {}, "text": "FERMENT: with enough mutants alight Napalm bites shells as it bites health"},
                      "exo_napalm_filter_2": {"mechanics": {"seep": n["seep"], "seep_n": n["seep_n"], "seep_r": n["seep_r"]}, "stats": {}, "text": "SEEPS THROUGH: Napalm landing on a mutant already alight seeps on to the nearest that is not"}}}
    if xmech is not None and exo:      # a candidate rule worn on that exotic's part
        ov["exotics"][EXO[exo][0]] = {"mechanics": dict(xmech), "stats": {}, "text": "LAB CANDIDATE"}
    if key == "mist":      # Mist, flown on the shroud (the igniter's keystone cannot be emptied by an override)
        ov["keystones"] = {"fever_grip": {"mechanics": {"fever": 0.0, "lock_mult": 1.0, "mist": n.get("mist", 4), "mist_s": n.get("mist_s", 2.0)}, "lines": []}}
    elif key:      # the Sprinkler takes Feeding Frenzy's place on the nozzle
        ov["keystones"] = {"feeding_frenzy": {"mechanics": {"near_pct": 0.0, "near_range": 0.0, "streak_per": 0.0, "streak_cap": 0.0, "sprinkler": n["arc"], "sprinkler_s": n["arc_s"]}, "lines": []}}
    return ov


def kit(muts: dict | None = None, key=True, exo="glob", lanes: dict | None = None, affs=None) -> dict:
    c = L.content()
    aff = [[x, B.affix_value(x, B.ROLL, B.QPOWER[4])] for x in (affs or AFF)]
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"]["whole_hog"]["pieces"]}
    extra = {"plus": True, "temper": 10}
    ln = dict(LANES, **(lanes or {}))
    xid, xslot = EXO[exo] if exo else ("", "")
    parts = {}
    kslot = "shroud" if key == "mist" else ("nozzle" if key else "")
    # five set pieces: the keystone's slot and the exotic's slot wear something else; with one of them missing a plain T5 part fills in
    plain = "" if (kslot and exo) else ("nozzle" if not kslot and exo else ("shroud" if kslot != "shroud" else "igniter"))
    if not kslot and not exo:
        plain = "nozzle"
    for slot in S.SLOTS:
        beh = (muts or {}).get(slot, "")
        if slot == kslot:
            parts[slot] = B.item("key_fever_grip" if key == "mist" else "key_feeding_frenzy", 4, aff, beh) + [{"temper": 10}]
        elif slot == xslot:
            parts[slot] = B.item(xid, 4, aff, beh) + [{"lane": ln[slot], "tier": 5, "temper": 10}]
        elif slot == plain or (not kslot and not exo and slot == "shroud"):
            parts[slot] = B.item(f"{slot}_{ln[slot]}_t5", 4, aff, beh) + [dict(extra)]
        else:
            parts[slot] = B.item(pieces[slot], 4, aff, beh) + [dict({"lane": ln[slot], "tier": 5}, **extra)]
    still = [10, 10, S.STILL[2]]
    return B.build(parts, [("fuel_napalm", None)], {"fuel_napalm": list(still)}, armor="armor_fridge")


def job(label: str, seed: int, dest: str, n: dict | None = None, pilot=True, muts="default", lanes=None, affs=None, exo="glob", key=True, **kw) -> dict:
    if muts == "default":
        muts = MUTS
    j = L.job(f"{label}|{dest}|{seed}", kit(muts, key=key, exo=exo, lanes=lanes, affs=affs), seed, dest=dest, cap=3000.0, start_threat=S.START,
              upgrades={"workbench": 14}, bot=(dict(PILOT) if pilot else None), tags={})
    j["overrides"] = overrides(n or N, key=key, exo=exo, **kw)
    return j


def run(name: str, jobs: list, by=("label",)) -> None:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"arch_blanket_{name}")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"arch_blanket_{name}_runs.csv", index=False)
    wide(name)


def wide(name: str) -> None:
    d = pd.read_csv(RESULTS / f"arch_blanket_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["place"] = p[0], p[1]
    d["units_s"] = d["units"] / d["time"]
    t = d.pivot_table(index="label", columns="place", values="threat", aggfunc="mean").round(1)
    for c, src in (("units_s", "units_s"), ("alight", "blk_avg"), ("peak", "blk_peak"), ("free", "blk_free"), ("caught", "blk_caught"), ("uptime", "uptime"), ("cone", "cone")):
        t[c] = d.groupby("label")[src].mean().round(1)
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(t.to_string())


def today_jobs(s: int) -> list:
    ads = S.ads()
    js = []
    for aid in ("whole_hog_napalm", "whole_hog_thermite"):
        for dest in PLACES + (ads[aid]["dest"],):
            j = S.job("today_" + aid, ads[aid], s)
            j["dest"] = dest
            j["id"] = f"today_{aid}|{dest}|{s}"
            js.append(j)
    return js


def first() -> None:
    js = []
    for s in SEEDS:
        js += today_jobs(s)
        for dest in PLACES:
            for x in ("glob", "ferment", "seeps", ""):
                js.append(job("kit_" + (x or "no_exotic"), s, dest, exo=x))
            js.append(job("ferment_todays_pilot", s, dest, exo="ferment", pilot=False))
            js.append(job("ferment_no_keystone", s, dest, exo="ferment", key=False))
            js.append(job("ferment_no_five", s, dest, exo="ferment", five=False))
            js.append(job("ferment_no_behaviors", s, dest, exo="ferment", muts=None))
            js.append(job("ferment_no_2", s, dest, exo="ferment", set2=False))
            js.append(job("ferment_no_3", s, dest, exo="ferment", set3=False))
            js.append(job("ferment_no_4", s, dest, exo="ferment", set4=False))
            js.append(job("ferment_no_clings", s, dest, exo="ferment", clings=False))
    run("first", js)


# second numbers: the first held 26 against today's 34. The payoff was a tenth of the size it needed, the fuel line gave back 20 units a run
# (a volley is one or two units), and the keystone's swing was narrower than the Fan lane it replaces.
N2 = dict(N, fresh=0.0, fresh_fuel=40.0, catching=3, wh_per=0.3, wh_cap=6.0, arc=120.0, arc_s=1.5, kindling=12, crowd=1.0)


def second() -> None:
    js = []
    for s in SEEDS:
        for dest in PLACES:
            js.append(job("n2_ferment", s, dest, N2, exo="ferment"))
            js.append(job("n2_glob", s, dest, N2, exo="glob"))
            js.append(job("n2_seeps", s, dest, N2, exo="seeps"))
            js.append(job("n2_fuel20", s, dest, dict(N2, fresh_fuel=20.0), exo="ferment"))
            js.append(job("n2_fuel80", s, dest, dict(N2, fresh_fuel=80.0), exo="ferment"))
            js.append(job("n2_hog15", s, dest, dict(N2, wh_per=0.15, wh_cap=3.0), exo="ferment"))
            js.append(job("n2_hog60", s, dest, dict(N2, wh_per=0.6, wh_cap=12.0), exo="ferment"))
            js.append(job("n2_arc60", s, dest, dict(N2, arc=60.0, arc_s=2.0), exo="ferment"))
            js.append(job("n2_arc180", s, dest, dict(N2, arc=180.0, arc_s=1.5), exo="ferment"))
            js.append(job("n2_no_keystone", s, dest, N2, exo="ferment", key=False))
            js.append(job("n2_todays_pilot", s, dest, N2, exo="ferment", pilot=False))
    run("second", js)


def final() -> None:
    """The Blanket at its second numbers with a Fan nozzle in the keystone's place: every exotic at three places, the keystones tried, and
    what each piece is worth."""
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            for x in ("ferment", "glob", "seeps", ""):
                js.append(job("exo_" + (x or "none"), s, dest, N2, exo=x, key=False))
            js.append(job("key_sprinkler60", s, dest, dict(N2, arc=60.0, arc_s=2.0), exo="ferment", key=True))
            js.append(job("key_mist_2s", s, dest, dict(N2, mist=4, mist_s=2.0), exo="ferment", key="mist"))
            js.append(job("key_mist_5s", s, dest, dict(N2, mist=4, mist_s=5.0), exo="ferment", key="mist"))
        for dest in ("junk_bazaar", "sewer_delta"):
            def add(label, **kw):
                js.append(job(label, s, dest, N2, exo="ferment", key=False, **kw))
            add("no_2", set2=False)
            add("no_3", set3=False)
            add("no_4", set4=False)
            add("no_five", five=False)
            add("no_behaviors", muts=None)
            add("no_clings", clings=False)
            add("todays_pilot", pilot=False)
    run("final", js)


def heads() -> None:
    """Catching is worth nothing (the Fan lights what is in reach anyway). Head Count in its place: an elite counts as three, a boss as ten."""
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            js.append(job("heads", s, dest, dict(N2, heads=3, heads_boss=10), exo="ferment", key=False))
            js.append(job("heads_mist", s, dest, dict(N2, heads=3, heads_boss=10, mist=4, mist_s=2.0), exo="ferment", key="mist"))
    run("heads", js)


# survey 6: Mist is the keystone, Head Count the 3-piece, Fresh Ground pays for every mutant lit.
N3 = dict(N2, heads=3, heads_boss=10, mist=4, mist_s=2.0)
GLOB_TODAY = {"x_glob": 0.5, "x_glob_r": 150.0, "x_glob_mult": 3.0, "x_glob_stun": 0.0}


def redraft() -> None:
    """Survey 6, C4: candidates for Napalm's rule (Clings) and for the two dead exotics (Glob Launcher, Seeps Through)."""
    js = []
    for s in SEEDS + (603, 604):
        for dest in ("junk_bazaar", "sewer_delta"):
            def add(label, exo="ferment", **kw):
                js.append(job(label, s, dest, N3, exo=exo, key="mist", **kw))
            add("ferment")
            add("none", exo="")
            add("rule_none", fuelmech={})
            add("rule_fuel2", fuelmech={"cling_fuel": 2.0})                      # every mutant alight trickles fuel back
            add("rule_fuel5", fuelmech={"cling_fuel": 5.0})
            add("rule_hold8", fuelmech={"cling_hold": 8})                        # with eight alight, Napalm does not run out
            add("rule_hold12", fuelmech={"cling_hold": 12})
            add("glob_today_x3", exo="glob", xmech=GLOB_TODAY)
            add("glob_light6", exo="glob", xmech={"glob_light": 6, "glob_s": 0.5, "glob_r": 150.0})     # the flame stays; globs light the far knots
            add("seeps_roast4", exo="seeps", xmech={"roast": 4, "roast_n": 8})   # with eight alight, each one takes stacks with no fuel spent
            add("seeps_roast10", exo="seeps", xmech={"roast": 10, "roast_n": 8})
    run("redraft", js)


def redraft2() -> None:
    """Round two, sized to show: Napalm lands double on what is already alight; the fire feeds itself at forty and eighty stacks a second."""
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            def add(label, exo="ferment", **kw):
                js.append(job(label, s, dest, N3, exo=exo, key="mist", **kw))
            add("ferment")
            add("none", exo="")
            add("rule_double", fuelmech={"cling_more": 1.0})
            add("rule_double_none", exo="", fuelmech={"cling_more": 1.0})
            add("seeps_roast40", exo="seeps", xmech={"roast": 40, "roast_n": 8})
            add("seeps_roast80", exo="seeps", xmech={"roast": 80, "roast_n": 8})
            add("glob_today_x3", exo="glob", xmech=GLOB_TODAY)
    run("redraft2", js)


def roast() -> None:
    """The fire feeding itself, sized up until it shows."""
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            for r in (160, 320):
                js.append(job(f"seeps_roast{r}", s, dest, N3, exo="seeps", key="mist", xmech={"roast": r, "roast_n": 8}))
    run("roast", js)


# survey 7: Napalm's rule lands double on what is already alight; Glob Launcher as today; Seeps Through is the fire feeding itself.
ROAST = {"roast": 160, "roast_n": 8}
DOUBLE = {"cling_more": 1.0}


def trim() -> None:
    """With the doubled rule the kit is over the target. Whole Hog comes down until Ferment holds 35 at the balanced place."""
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            for per in (0.15, 0.2):
                n = dict(N3, wh_per=per, wh_cap=per * 20)
                tag = f"hog{int(per * 100)}"
                js.append(job(f"{tag}_ferment", s, dest, n, exo="ferment", key="mist", fuelmech=DOUBLE))
                js.append(job(f"{tag}_none", s, dest, n, exo="", key="mist", fuelmech=DOUBLE))
                js.append(job(f"{tag}_glob", s, dest, n, exo="glob", key="mist", fuelmech=DOUBLE, xmech=GLOB_TODAY))
                js.append(job(f"{tag}_seeps", s, dest, n, exo="seeps", key="mist", fuelmech=DOUBLE, xmech=ROAST))
    run("trim", js)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "first"
    if cmd == "wide":
        wide(sys.argv[2])
    else:
        globals()[cmd]()
