"""LAB (archetypes): the Range family, lab first. The Hunter (Meltdown) and the Slow Burn (Rad Syrup, Slow Cooker), first from pieces that
exist, each measured against the kit without it. Nothing here ships.
    python3 tools/balance/arch_range.py first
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
PLACES = U.PLACES
RAD = {"dose": ("exo_rad_pump_2", "pump"), "sick": ("exo_rad_chassis_3", "chassis"), "hard": ("exo_rad_filter_2", "filter"), "glow": ("exo_rad_shroud_1", "shroud"),
       "half": ("exo_rad_line_3", "line"), "dirty": ("exo_rad_nozzle_3", "nozzle"), "crit": ("exo_rad_igniter_3", "igniter")}
U.KIT["hunter"] = dict(set="meltdown", fuel="fuel_rad", key=("key_can_opener", "line"), aff=["potent", "sticky", "recycling"], exo=RAD,
                       muts={"pump": "marked", "igniter": "deadeye"}, bot=None)
U.KIT["slow"] = dict(set="slow_cooker", fuel="fuel_rad", key=("", ""), aff=["potent", "sticky", "recycling"], exo=RAD,
                     muts={"pump": "marked", "igniter": "toxic"}, bot=None)
RAD_RULE = {"age_bonus": 0.12, "age_cap": 0.8}
HOOCH = {"kick": ("exo_hooch_chassis_3", "chassis")}
U.KIT["hunter_hooch"] = dict(set="meltdown", fuel="fuel_hooch", key=("key_can_opener", "line"), aff=["potent", "sticky", "recycling"], exo=HOOCH,
                             muts={"pump": "marked", "igniter": "deadeye"}, bot=None)
BLANK_KEY = ("key_fever_grip", "shroud")      # a candidate keystone flies on the shroud, in Fever Grip's place (its own rule switched off)
U.KIT["hunter_k"] = dict(U.KIT["hunter_hooch"], key=BLANK_KEY)
U.KIT["slow_k"] = dict(U.KIT["slow"], key=BLANK_KEY)
KEY_AT = {"line": "key_can_opener", "filter": "key_double_distill", "nozzle": "key_feeding_frenzy", "shroud": "key_fever_grip",
          "igniter": "key_flashpoint", "chassis": "key_gatling_drum", "pump": "key_reaction_chamber"}
for _slot, _kid in KEY_AT.items():
    U.KIT["hunter_s@" + _slot] = dict(U.KIT["hunter_hooch"], key=(_kid, _slot))
    U.KIT["slow_s@" + _slot] = dict(U.KIT["slow"], key=(_kid, _slot))
H = dict(elite_fuel=0.5, elite_bonus=1.0, far_bonus=1.1)
SB = dict(idle_regen=1.5, outside3=0.45, outside4=0.7)


def overrides(kind: str, n: dict, key=True, rule=True, s2=True, s3=True, s4=True, five=True, xmech=None, exo="", behmech=None, keymech=None,
              m2=None, m3=None) -> dict:
    ov = {"archetypes": dict(U.LANES_OFF), "rules": {}, "sets": {}, "exotics": {}, "keystones": {},
          "fuels": {"fuel_rad": {"mechanics": dict(RAD_RULE, **{k: n[k] for k in ("age_bonus", "age_cap") if k in n}) if rule else {}}}}
    if "rad_burn" in n:                # LAB: Rad Syrup burns this long (1.4 s as shipped), standing in for a set line that lengthens it
        ov["fuels"]["fuel_rad"]["burn"] = n["rad_burn"]
    if kind.startswith("hunter_"):
        ov["fuels"] = {"fuel_hooch": {"mechanics": {"go_up": 0.5} if rule else {}}}
    t5 = {"glacier": "low", "hellmouth": "hot", "whole_hog": "none", "meltdown": "far", "slow_cooker": "low"}
    if kind.startswith("hunter"):
        ov["sets"]["meltdown"] = {"2": {"_replace": True, "mechanics": {"elite_fuel": n["elite_fuel"]} if s2 else {}},
                                  "3": {"_replace": True, "mechanics": {"elite_bonus": n["elite_bonus"]} if s3 else {}},
                                  "4": {"_replace": True, "mechanics": {"far_bonus": n["far_bonus"]} if s4 else {}}}
        if not five:
            t5["meltdown"] = "none"
    else:
        m3_old = {"outside_hold": 1.0, "outside_bonus": n["outside3"]} if n.get("hold3") else {"outside_bonus": n["outside3"]}
        m4 = {"age_bonus": n["age4"], "age_cap": n["cap4"]} if n.get("age4") else {"outside_bonus": n["outside4"], "simmer": 1.0}
        if m3 is not None:
            m3x = dict(m3)
        else:
            m3x = m3
        ov["sets"]["slow_cooker"] = {"2": {"_replace": True, "mechanics": (dict(m2) if m2 is not None else {"idle_regen": n["idle_regen"]}) if s2 else {}},
                                     "3": {"_replace": True, "mechanics": (m3x if m3 is not None else m3_old) if s3 else {}},
                                     "4": {"_replace": True, "mechanics": m4 if s4 else {}}}
        if not five:
            t5["slow_cooker"] = "none"
    ov["rules"]["T5FX"] = t5
    if xmech is not None and exo:
        ov["exotics"][RAD[exo][0]] = {"mechanics": dict(xmech), "stats": {}, "text": "LAB CANDIDATE"}
    if behmech is not None:
        ov["behaviors"] = {"dregs": dict({"dregs": 0.0}, **behmech)}
    if kind in ("hunter_k", "slow_k"):
        ov["keystones"]["fever_grip"] = {"mechanics": dict({"fever": 0.0, "lock_mult": 1.0}, **(keymech or {})), "lines": []}
    if kind.split("@")[0] in ("hunter_s", "slow_s"):      # a candidate keystone on any slot: that slot's keystone, emptied
        ov["keystones"][U.KIT[kind]["key"][0].replace("key_", "")] = {"_replace": True, "mechanics": dict(keymech or {}), "lines": []}
    return ov


def job(kind: str, label: str, seed: int, dest: str, n: dict, bot=None, muts="default", exo="", key=True, key5=False, **kw) -> dict:
    k = U.KIT[kind]
    has_key = bool(key and k["key"][0])
    U.KEY5 = key5
    j = L.job(f"{label}|{dest}|{seed}", U.kit(kind, key=has_key, exo=exo, muts=muts), seed, dest=dest, cap=3000.0, start_threat=S.START,
              upgrades={"workbench": 14}, bot=bot, tags={})
    U.KEY5 = False
    j["overrides"] = overrides(kind, n, key=has_key, exo=exo, **kw)
    if key5:
        j["overrides"]["rules"]["KEY_SCALES"] = True
    return j


def slate(kind: str, n: dict, s: int, dest: str, exos: list, behs: list, pilots: dict, tag: str) -> list:
    js = []
    def add(label, **kw):
        js.append(job(kind, tag + label, s, dest, n, **kw))
    add("kit")
    add("no_rule", rule=False)
    if U.KIT[kind]["key"][0]:
        add("no_keystone", key=False)
    add("no_2", s2=False)
    add("no_3", s3=False)
    add("no_4", s4=False)
    add("no_five", five=False)
    add("no_behaviors", muts=None)
    for name, b in pilots.items():
        add("pilot_" + name, bot=b)
    for x in exos:
        add("exo_" + x, exo=x)
    for b in behs:
        add("beh_" + b, muts={"pump": b})
    return js


def run(name: str, jobs: list) -> None:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"arch_range_{name}")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"arch_range_{name}_runs.csv", index=False)
    d = pd.read_csv(RESULTS / f"arch_range_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["place"] = p[0], p[1]
    d["units_s"] = d["units"] / d["time"]
    t = d.pivot_table(index="label", columns="place", values="threat", aggfunc="mean").round(1)
    for c, src in (("units_s", "units_s"), ("uptime", "uptime"), ("range", "range"), ("cone", "cone")):
        t[c] = d.groupby("label")[src].mean().round(1)
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(t.to_string())


BEHS = ["marked", "deadeye", "steady", "overkill", "cull", "toxic", "volatile", "backfire", "chill", "pent_up", "fixated"]


def hunter1() -> None:
    js = []
    for s in SEEDS:
        js += U.today_jobs("meltdown", s)
        for dest in ("junk_bazaar", "sewer_delta"):
            js += slate("hunter", H, s, dest, ["dose", "sick", "hard", "glow"], BEHS, {"biggest": {"stacker": True, "stacker_boss": True}}, "h_")
    run("hunter1", js)


def slow1() -> None:
    js = []
    for s in SEEDS:
        js += U.today_jobs("slow_cooker", s)
        for dest in ("junk_bazaar", "sewer_delta"):
            js += slate("slow", SB, s, dest, ["half", "sick", "glow", "dose", "hard"], BEHS, {"unlit": {"blanket": True}}, "s_")
    run("slow1", js)


def second() -> None:
    """Both kits held 26 from pieces that exist, nine under the target. Can the engines be sized up to it? The Hunter also on Hooch."""
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def add(kind, label, n, **kw):
                js.append(job(kind, label, s, dest, n, **kw))
            add("slow", "s_age", dict(SB, age_bonus=0.5, age_cap=6.0))
            add("slow", "s_burn4", dict(SB, rad_burn=5.6))
            add("slow", "s_age_burn4", dict(SB, age_bonus=0.5, age_cap=6.0, rad_burn=5.6))
            add("slow", "s_age_burn4_sick", dict(SB, age_bonus=0.5, age_cap=6.0, rad_burn=5.6), exo="sick")
            add("slow", "s_age2_burn4", dict(SB, age_bonus=1.0, age_cap=12.0, rad_burn=5.6))
            add("hunter", "h_elite4", dict(H, elite_bonus=4.0))
            add("hunter", "h_far3", dict(H, far_bonus=3.0))
            add("hunter", "h_elite4_far3", dict(H, elite_bonus=4.0, far_bonus=3.0))
            add("hunter", "h_elite4_far3_dose", dict(H, elite_bonus=4.0, far_bonus=3.0), exo="dose")
            add("hunter_hooch", "hh_kit", H)
            add("hunter_hooch", "hh_elite4_far3", dict(H, elite_bonus=4.0, far_bonus=3.0))
            add("hunter_hooch", "hh_no_3", H, s3=False)
            add("hunter_hooch", "hh_no_4", H, s4=False)
            add("hunter_hooch", "hh_no_five", H, five=False)
            add("hunter_hooch", "hh_no_keystone", H, key=False)
            add("hunter_hooch", "hh_kick", H, exo="kick")
    run("second", js)


def third() -> None:
    """Second pass with engine pieces. Slow Burn: Rad stacks do not run out outside the flame (3), and the set grows the aging (4).
    Hunter: on Hooch, its elite and far lines sized up, Kick worn."""
    SB2 = dict(SB, hold3=1, age4=0.5, cap4=6.0)
    H2 = dict(H, elite_bonus=4.0, far_bonus=3.0)
    js = []
    for s in SEEDS + (603, 604):
        for dest in PLACES:
            js.append(job("slow", "s_kit", s, dest, SB2))
            js.append(job("slow", "s_sick", s, dest, SB2, exo="sick"))
            js.append(job("hunter_hooch", "h_kick", s, dest, H2, exo="kick"))
            js.append(job("hunter_hooch", "h_none", s, dest, H2))
        for dest in ("junk_bazaar", "sewer_delta"):
            def sl(label, n=SB2, **kw):
                js.append(job("slow", "s_" + label, s, dest, n, **kw))
            sl("no_rule", rule=False)
            sl("no_2", s2=False)
            sl("no_3", s3=False)
            sl("no_4", s4=False)
            sl("no_five", five=False)
            sl("dose", exo="dose")
            sl("hard", exo="hard")
            sl("age_big", dict(SB2, age4=1.0, cap4=12.0))
            sl("pilot_unlit", bot={"blanket": True})
            def hu(label, n=H2, **kw):
                js.append(job("hunter_hooch", "h_" + label, s, dest, n, **kw))
            hu("no_rule", rule=False)
            hu("no_2", s2=False)
            hu("no_3", s3=False)
            hu("no_4", s4=False)
            hu("no_five", five=False)
            hu("no_keystone", key=False)
            hu("pilot_biggest", bot={"stacker": True, "stacker_boss": True})
    run("third", js)


def fourth() -> None:
    """Can aging carry the Slow Burn at all? Much stronger aging, with and without the exotics that lengthen or multiply it."""
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            for tag, a, c in (("age2", 2.0, 20.0), ("age5", 5.0, 50.0)):
                n = dict(SB, hold3=1, age4=a, cap4=c)
                js.append(job("slow", f"s_{tag}", s, dest, n))
                js.append(job("slow", f"s_{tag}_half", s, dest, n, exo="half"))
                js.append(job("slow", f"s_{tag}_sick", s, dest, n, exo="sick"))
    run("fourth", js)


H2 = dict(H, elite_bonus=4.0, far_bonus=3.0)
SB3 = dict(SB, age4=2.0, cap4=20.0)
FOUR = SEEDS + (603, 604)
HK = {"standoff250": {"standoff": 1.0, "standoff_px": 250.0}, "standoff400": {"standoff": 1.0, "standoff_px": 400.0},
      "trophy": {"trophy": 0.05, "trophy_cap": 2.0}, "furthest": {"furthest": 2.0}, "elite_far": {"elite_far": 1.0},
      "barrel": {"long_barrel": 0.4, "long_narrow": 0.4}}
HP = {"far3": {"far_w": 3.0}, "elite3": {"elite_w": 3.0, "boss_w": 3.0}, "far3_elite3": {"far_w": 3.0, "elite_w": 3.0, "boss_w": 3.0}}
SM = {"slow25": {"chill": 0.25}, "slow40": {"chill": 0.4}, "age_slow": {"age_slow": 0.08, "age_slow_cap": 0.6}, "start2": {"age_start": 2.0},
      "oldest": {"age_oldest": 1.0}, "pass": {"age_pass": 1.0}, "ripe": {"ripe": 1.0, "ripe_s": 4.0}, "speed": {"age_speed": 1.0}}


def fifth() -> None:
    """Survey 10: the Hunter's keystone and pilot, Slow Cooker's 2-piece, 3-piece and a keystone. Every candidate alone, against the kit without it."""
    js = []
    for s in FOUR:
        for dest in ("junk_bazaar", "sewer_delta"):
            js.append(job("hunter_hooch", "h_can_opener", s, dest, H2, exo="kick"))
            js.append(job("hunter_hooch", "h_plain_line", s, dest, H2, exo="kick", key=False))
            js.append(job("hunter_k", "h_blank", s, dest, H2, exo="kick"))
            for name, m in HK.items():
                js.append(job("hunter_k", "h_key_" + name, s, dest, H2, exo="kick", keymech=m))
            for name, b in HP.items():
                js.append(job("hunter_k", "h_pilot_" + name, s, dest, H2, exo="kick", bot=b))
            js.append(job("slow_k", "s_blank", s, dest, SB3, exo="sick", m2={}, m3={}))
            for name, m in SM.items():
                js.append(job("slow_k", "s_" + name, s, dest, SB3, exo="sick", m2={}, m3=m))
            js.append(job("slow_k", "s_pilot_age", s, dest, SB3, exo="sick", m2={}, m3={}, bot={"age_aware": True}))
            js.append(job("slow", "s_no_key_part", s, dest, SB3, exo="sick", m2={}, m3={}))
    run("fifth", js)


def sixth() -> None:
    """What a keystone's part costs, slot by slot: a keystone is a T4 part, the set piece it replaces a T5 one. Empty keystones on every slot."""
    js = []
    for s in FOUR:
        for dest in ("junk_bazaar",):
            js.append(job("hunter_hooch", "h_none", s, dest, H2, exo="kick", key=False))
            js.append(job("slow", "s_none", s, dest, SB3, exo="sick", m2={}, m3={}))
            for slot in KEY_AT:
                if slot == "chassis":
                    continue
                js.append(job("hunter_s@" + slot, "h_at_" + slot, s, dest, H2, exo="kick"))
                js.append(job("slow_s@" + slot, "s_at_" + slot, s, dest, SB3, exo="sick", m2={}, m3={}))
    run("sixth", js)


KIT_A = dict(m2={"chill": 0.25}, m3={"age_oldest": 1.0}, keymech={"age_pass": 1.0})
KIT_B = dict(m2={"chill": 0.25}, m3={"age_oldest": 1.0}, keymech={"ripe": 1.0, "ripe_s": 4.0})


def seventh() -> None:
    """With a keystone's part as good as the piece it replaces: the Hunter's keystone candidates, and the Slow Burn's whole kit, piece by piece
    and with the aging trimmed."""
    js = []
    for s in FOUR:
        for dest in ("junk_bazaar", "sewer_delta"):
            def hu(label, kind="hunter_k", **kw):
                js.append(job(kind, "h_" + label, s, dest, H2, exo="kick", **kw))
            hu("k5_blank", key5=True)
            hu("k5_can_opener", kind="hunter_hooch", key5=True)
            hu("k5_trophy5", key5=True, keymech={"trophy": 0.05, "trophy_cap": 2.0})
            hu("k5_trophy1", key5=True, keymech={"trophy": 0.01, "trophy_cap": 3.0})
            hu("k5_barrel", key5=True, keymech={"long_barrel": 0.4, "long_narrow": 0.4})
            hu("ig_trophy1", kind="hunter_s@igniter", keymech={"trophy": 0.01, "trophy_cap": 3.0})
            def sl(label, n=SB3, **kw):
                js.append(job("slow_k", "s_" + label, s, dest, n, exo="sick", key5=True, **kw))
            sl("k5_blank", m2={}, m3={})
            sl("A", **KIT_A)
            sl("A_no_2", **dict(KIT_A, m2={}))
            sl("A_no_3", **dict(KIT_A, m3={}))
            sl("A_no_key", **dict(KIT_A, keymech={}))
            sl("B", **KIT_B)
            sl("A_age1", dict(SB, age4=1.0, cap4=10.0), **KIT_A)
            sl("A_age05", dict(SB, age4=0.5, cap4=5.0), **KIT_A)
            sl("A_age025", dict(SB, age4=0.25, cap4=2.5), **KIT_A)
    run("seventh", js)


def aged(rate: float) -> dict:
    return dict(SB, age4=rate, cap4=rate * 10.0)


def eighth() -> None:
    """Both keystones on the igniter, where a keystone's part costs these kits nothing. The Hunter trimmed; the Slow Burn's whole kit with the
    aging trimmed, each piece against the kit without it."""
    js = []
    T1 = {"trophy": 0.01, "trophy_cap": 3.0}
    for s in FOUR:
        for dest in PLACES:
            two = dest != "rust_flats"
            def hu(label, n=H2, **kw):
                js.append(job("hunter_s@igniter", "h_" + label, s, dest, n, exo="kick", **kw))
            hu("trophy1", keymech=T1)
            hu("trophy1_far2", dict(H2, far_bonus=2.0), keymech=T1)
            hu("trophy1_elite3", dict(H2, elite_bonus=3.0), keymech=T1)
            def sl(label, n, **kw):
                js.append(job("slow_s@igniter", "s_" + label, s, dest, n, exo="sick", **kw))
            sl("A_age1", aged(1.0), **KIT_A)
            sl("A_age075", aged(0.75), **KIT_A)
            sl("A_age05", aged(0.5), **KIT_A)
            if two:
                hu("blank")
                hu("barrel", keymech={"long_barrel": 0.4, "long_narrow": 0.4})
                hu("can_opener", keymech={"pierce": 1.3})
                hu("trophy05", keymech={"trophy": 0.005, "trophy_cap": 3.0})
                sl("A075_no_2", aged(0.75), **dict(KIT_A, m2={}))
                sl("A075_no_3", aged(0.75), **dict(KIT_A, m3={}))
                sl("A075_no_key", aged(0.75), **dict(KIT_A, keymech={}))
                sl("B075_ripe", aged(0.75), **KIT_B)
                sl("C075_age_slow", aged(0.75), **dict(KIT_A, keymech={"age_slow": 0.08, "age_slow_cap": 0.6}))
    run("eighth", js)


RIPE = {"ripe": 1.0, "ripe_s": 4.0}
DK = {"none": {}, "oldest": {"age_oldest": 1.0}, "pass": {"age_pass": 1.0}, "age_slow": {"age_slow": 0.08, "age_slow_cap": 0.6}}


def ninth() -> None:
    """The Slow Burn with slow as its 2-piece and Ripe as its 3-piece: which keystone on top, and where the aging has to sit. The Hunter's
    trimmed Trophy at the armor place."""
    js = []
    for s in FOUR:
        for dest in PLACES:
            for name, m in DK.items():
                js.append(job("slow_s@igniter", "s_D05_" + name, s, dest, aged(0.5), exo="sick", m2={"chill": 0.25}, m3=RIPE, keymech=m))
            for name in ("none", "oldest"):
                js.append(job("slow_s@igniter", "s_D035_" + name, s, dest, aged(0.35), exo="sick", m2={"chill": 0.25}, m3=RIPE, keymech=DK[name]))
        js.append(job("hunter_s@igniter", "h_trophy05", s, "rust_flats", H2, exo="kick", keymech={"trophy": 0.005, "trophy_cap": 3.0}))
    run("ninth", js)


def tenth() -> None:
    """Sizing the Slow Burn: slow, Ripe, Marinade, and the aging trimmed to the target; its 2-piece and 3-piece against the kit without them."""
    js = []
    OLD = DK["oldest"]
    for s in FOUR:
        for dest in PLACES:
            for tag, r in (("025", 0.25), ("02", 0.2)):
                js.append(job("slow_s@igniter", f"s_E{tag}", s, dest, aged(r), exo="sick", m2={"chill": 0.25}, m3=RIPE, keymech=OLD))
            if dest != "rust_flats":
                js.append(job("slow_s@igniter", "s_E025_no_2", s, dest, aged(0.25), exo="sick", m2={}, m3=RIPE, keymech=OLD))
                js.append(job("slow_s@igniter", "s_E025_no_3", s, dest, aged(0.25), exo="sick", m2={"chill": 0.25}, m3={}, keymech=OLD))
                js.append(job("slow_s@igniter", "s_E025_no_4", s, dest, aged(0.25), exo="sick", m2={"chill": 0.25}, m3=RIPE, keymech=OLD, s4=False))
                js.append(job("slow_s@igniter", "s_E025_no_exo", s, dest, aged(0.25), m2={"chill": 0.25}, m3=RIPE, keymech=OLD))
    run("tenth", js)


if __name__ == "__main__":
    globals()[sys.argv[1] if len(sys.argv) > 1 else "hunter1"]()
