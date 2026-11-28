"""LAB (archetypes): the Crowd family, lab first. The Spreader (Potluck) and the Detonator (Grease), any fuel. Nothing here ships.
    python3 tools/balance/arch_crowd.py first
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
import arch_state as ST  # noqa: E402
RESULTS = S.RESULTS
SEEDS, FOUR, PLACES = ST.SEEDS, ST.FOUR, U.PLACES
AFF = ["potent", "sticky", "recycling"]
MUTS = {"pump": "marked", "igniter": "deadeye"}
FUEL_RULE = {"fuel_napalm": {"clings": 1.0, "cling_more": 1.0}, "fuel_lard": {"pour_fuel": 0.3, "pour_s": 2.5}, "fuel_hooch": {"go_up": 0.5},
             "fuel_fryer": {"frenzy": 0.03, "frenzy_cap": 1.0, "frenzy_free": 1.0, "streak_leak": 0.07}}
for _f in FUEL_RULE:
    _t = _f.replace("fuel_", "")
    U.KIT["spreader_" + _t] = dict(set="potluck", fuel=_f, key=("key_flashpoint", "igniter"), aff=AFF, exo={}, muts=MUTS, bot=None)
    U.KIT["detonator_" + _t] = dict(set="grease", fuel=_f, key=("key_flashpoint", "igniter"), aff=AFF, exo={}, muts=MUTS, bot=None)
NA = {"contagion": ("exo_napalm_nozzle_3", "nozzle"), "plague": ("exo_napalm_igniter_3", "igniter"), "ferment": ("exo_napalm_chassis_3", "chassis"),
      "never": ("exo_napalm_line_3", "line")}
U.KIT["spreader_napalm"]["exo"] = NA
U.KIT["detonator_hooch"]["exo"] = ST.HO
SP = dict(pass2=5.0, touch2=10.0, pass3=10.0, touch3=40.0, zero=0.5, reach=150.0)
DE = dict(n3=2, r3=30.0, n4=6, r4=120.0)


def overrides(kind: str, n: dict, s2=True, s3=True, s4=True, five=True, m2=None, m3=None, m4=None, keymech=None) -> dict:
    fuel = U.KIT[kind]["fuel"]
    ov = {"archetypes": dict(U.LANES_OFF), "rules": {}, "sets": {}, "exotics": {}, "fuels": {fuel: {"mechanics": dict(FUEL_RULE[fuel])}},
          "keystones": {"flashpoint": {"_replace": True, "mechanics": dict(keymech or {}), "lines": []}}}
    t5 = dict(ST.T5, potluck="plate" if five else "none", grease="none")
    if kind.startswith("spreader"):
        ov["sets"]["potluck"] = {"2": {"_replace": True, "mechanics": {"pk_pass": n["pass2"], "pk_touch": n["touch2"]} if s2 else {}},
                                 "3": {"_replace": True, "mechanics": {"pk_pass": n["pass3"], "pk_touch": n["touch3"]} if s3 else {}},
                                 "4": {"_replace": True, "mechanics": {"pk_zero": n["zero"], "pk_zero_reach": n["reach"]} if s4 else {}}}
    else:
        ov["sets"]["grease"] = {"2": {"_replace": True, "mechanics": dict(m2 or {}) if s2 else {}},
                                "3": {"_replace": True, "mechanics": {"explode_stacks": n["n3"], "explode_radius": n["r3"]} if s3 else {}},
                                "4": {"_replace": True, "mechanics": {"explode_stacks": n["n4"], "explode_radius": n["r4"]} if s4 else {}}}
    sid = "potluck" if kind.startswith("spreader") else "grease"
    for tier, m in (("2", m2), ("3", m3), ("4", m4)):
        if m is not None:
            ov["sets"][sid][tier] = {"_replace": True, "mechanics": dict(m)}
    ov["rules"]["T5FX"] = t5
    return ov


def job(kind: str, label: str, seed: int, dest: str, n: dict, key=True, exo="", **kw) -> dict:
    if exo and U.KIT[kind]["exo"][exo][1] == "igniter":
        key = False                      # the exotic takes the igniter: the keystone's rule rides in the 4-piece for this flight
    j = L.job(f"{label}|{dest}|{seed}", U.kit(kind, key=key, exo=exo, muts="default"), seed, dest=dest, cap=3000.0, start_threat=S.START,
              upgrades={"workbench": 14}, bot=None, tags={})
    j["overrides"] = overrides(kind, n, **kw)
    return j


def run(name: str, jobs: list) -> None:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"arch_crowd_{name}")
    pd.DataFrame(rows).drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"arch_crowd_{name}_runs.csv", index=False)
    d = pd.read_csv(RESULTS / f"arch_crowd_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["place"] = p[0], p[1]
    d["units_s"] = d["units"] / d["time"]
    t = d.pivot_table(index="label", columns="place", values="threat", aggfunc="mean").round(1)
    for c in ("units_s", "uptime", "dry"):
        t[c] = d.groupby("label")[c].mean().round(2)
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(t.to_string())


def first() -> None:
    """Both kits from pieces that exist, on two fuels each, with an empty keystone on the igniter; then the same pieces five times the size."""
    js = []
    for s in SEEDS:
        js += U.today_jobs("potluck", s)
        js += U.today_jobs("grease", s)
        for dest in ("junk_bazaar", "sewer_delta"):
            for f in ("napalm", "lard"):
                k = "spreader_" + f
                js.append(job(k, f"sp_{f}_kit", s, dest, SP))
                for lab, kw in (("no_2", dict(s2=False)), ("no_3", dict(s3=False)), ("no_4", dict(s4=False)), ("no_five", dict(five=False))):
                    js.append(job(k, f"sp_{f}_{lab}", s, dest, SP, **kw))
                js.append(job(k, f"sp_{f}_x5", s, dest, dict(SP, pass2=25.0, pass3=50.0)))
                js.append(job(k, f"sp_{f}_x5_reach", s, dest, dict(SP, pass2=25.0, pass3=50.0, touch3=120.0)))
            for f in ("hooch", "fryer"):
                k = "detonator_" + f
                js.append(job(k, f"de_{f}_kit", s, dest, DE))
                js.append(job(k, f"de_{f}_no_3", s, dest, DE, s3=False))
                js.append(job(k, f"de_{f}_no_4", s, dest, DE, s4=False))
                js.append(job(k, f"de_{f}_x10", s, dest, dict(DE, n3=20, n4=60)))
                js.append(job(k, f"de_{f}_x40", s, dest, dict(DE, n3=80, n4=240)))
    run("first", js)


def second() -> None:
    """New engines. Detonator: a mutant that dies blasts a share of its full health into what stands near it. Spreader: every burning
    mutant shares part of its stacks with its neighbours, and moved stacks put fuel back."""
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def de(label, f="hooch", **kw):
                js.append(job("detonator_" + f, label, s, dest, DE, **kw))
            for tag, hp in (("10", 0.1), ("25", 0.25), ("50", 0.5)):
                de(f"de_boom{tag}", m2={}, m3={"boom_hp": hp, "boom_r": 100.0}, m4={})
            de("de_boom25_r200", m2={}, m3={"boom_hp": 0.25, "boom_r": 100.0}, m4={"boom_r": 200.0})
            de("de_boom25_fuel", m2={"boom_fuel": 3.0}, m3={"boom_hp": 0.25, "boom_r": 100.0}, m4={})
            de("de_boom25_fuel_r200", m2={"boom_fuel": 3.0}, m3={"boom_hp": 0.25, "boom_r": 100.0}, m4={"boom_r": 200.0})
            de("de_fryer_boom25_fuel_r200", f="fryer", m2={"boom_fuel": 3.0}, m3={"boom_hp": 0.25, "boom_r": 100.0}, m4={"boom_r": 200.0})
            def sp(label, f="napalm", **kw):
                js.append(job("spreader_" + f, label, s, dest, SP, **kw))
            for tag, sh in (("10", 0.1), ("25", 0.25), ("50", 0.5)):
                sp(f"sp_share{tag}", m2={}, m3={"pk_share": sh, "pk_share_r": 100.0})
            sp("sp_share25_fuel", m2={"pk_fuel": 0.05}, m3={"pk_share": 0.25, "pk_share_r": 100.0})
            sp("sp_share25_fuel2", m2={"pk_fuel": 0.2}, m3={"pk_share": 0.25, "pk_share_r": 100.0})
            sp("sp_share25_fuel_no_4", m2={"pk_fuel": 0.05}, m3={"pk_share": 0.25, "pk_share_r": 100.0}, m4={})
            sp("sp_lard_share25_fuel", f="lard", m2={"pk_fuel": 0.05}, m3={"pk_share": 0.25, "pk_share_r": 100.0})
    run("second", js)


def third() -> None:
    """Sizes: how big must a blast be to chain, and how much sharing and fuel does the Spreader take?"""
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            for tag, hp in (("100", 1.0), ("200", 2.0), ("400", 4.0)):
                js.append(job("detonator_hooch", f"de_boom{tag}_fuel_r200", s, dest, DE, m2={"boom_fuel": 3.0}, m3={"boom_hp": hp, "boom_r": 100.0}, m4={"boom_r": 200.0}))
            js.append(job("detonator_hooch", "de_boom200_fuel_r100", s, dest, DE, m2={"boom_fuel": 3.0}, m3={"boom_hp": 2.0, "boom_r": 100.0}, m4={}))
            js.append(job("detonator_hooch", "de_boom200_elite5_r200", s, dest, DE, m2={"boom_fuel": 3.0}, m3={"boom_hp": 2.0, "boom_r": 100.0}, m4={"boom_r": 200.0, "boom_elite": 0.2}))
            for tag, m3 in (("s50_r100", {"pk_share": 0.5, "pk_share_r": 100.0}), ("s50_r150_n8", {"pk_share": 0.5, "pk_share_r": 150.0, "pk_share_n": 8.0}),
                            ("s100_r150_n8", {"pk_share": 1.0, "pk_share_r": 150.0, "pk_share_n": 8.0})):
                js.append(job("spreader_napalm", "sp_" + tag, s, dest, SP, m2={"pk_fuel": 0.2}, m3=m3))
            js.append(job("spreader_napalm", "sp_s50_r150_n8_no_4", s, dest, SP, m2={"pk_fuel": 0.2}, m3={"pk_share": 0.5, "pk_share_r": 150.0, "pk_share_n": 8.0}, m4={}))
            js.append(job("spreader_napalm", "sp_s50_r150_n8_no_five", s, dest, SP, m2={"pk_fuel": 0.2}, m3={"pk_share": 0.5, "pk_share_r": 150.0, "pk_share_n": 8.0}, five=False))
    run("third", js)


def DET(hp=1.0):
    return dict(m2={"boom_fuel": 3.0}, m3={"boom_hp": hp, "boom_r": 100.0}, m4={"boom_r": 200.0})


SPR = dict(m2={"pk_fuel": 0.2}, m3={"pk_share": 0.5, "pk_share_r": 100.0}, m4={})
REACH = {"pk_share_r": 150.0, "pk_share_n": 8.0}


def fourth() -> None:
    """Survey 13: the rest of both kits. Detonator: its fuel line, keystones that carry it where mutants are big, Hooch's exotics. Spreader:
    a 4-piece, a keystone, Napalm's exotics."""
    js = []
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def de(label, **kw):
                js.append(job("detonator_hooch", "de_" + label, s, dest, DE, **dict(DET(), **kw)))
            de("base")
            de("no_2", m2={})
            de("key_exec20", keymech={"boom_exec": 0.2})
            de("key_exec35", keymech={"boom_exec": 0.35})
            de("key_chain50", keymech={"boom_chain": 0.5})
            de("key_elite3", keymech={"boom_elite": 3.0})
            for x in ("fireball", "flashbang", "kick", "door"):
                de("exo_" + x, exo=x)
            def sp(label, **kw):
                js.append(job("spreader_napalm", "sp_" + label, s, dest, SP, **dict(SPR, **kw)))
            sp("base")
            sp("4_reach", m4=REACH)
            sp("4_hot", m4={"pk_hot": 1.0})
            sp("key_carrier50", keymech={"carrier": 0.5, "carrier_n": 2.0})
            sp("key_carrier100", keymech={"carrier": 1.0, "carrier_n": 3.0})
            sp("no_five", five=False)
            for x in ("contagion", "ferment", "never", "plague"):
                sp("exo_" + x, exo=x)
    run("fourth", js)


def fifth() -> None:
    """Detonator: a first-kill piece and a blast at half health, for the place where mutants are big. Spreader: the whole kit, sized."""
    js = []
    HOT = {"pk_hot": 1.0}
    CAR = {"carrier": 1.0, "carrier_n": 3.0}
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            def de(label, **kw):
                js.append(job("detonator_hooch", "de_" + label, s, dest, DE, **dict(DET(), **kw)))
            de("2_weakest100", m2={"weakest": 1.0})
            de("2_weakest300", m2={"weakest": 3.0})
            de("key_half25", keymech={"boom_half": 0.25})
            de("key_half50", keymech={"boom_half": 0.5})
            de("weakest300_half50", m2={"weakest": 3.0}, keymech={"boom_half": 0.5})
            de("weakest300_half50_fireball", m2={"weakest": 3.0}, m4={"boom_r": 200.0, "boom_half": 0.5}, exo="fireball")
    for s in FOUR:
        for dest in PLACES:
            def sp(label, share, **kw):
                js.append(job("spreader_napalm", "sp_" + label, s, dest, SP, **dict(dict(m2={"pk_fuel": 0.2}, m3={"pk_share": share, "pk_share_r": 100.0}, m4=dict(REACH, **HOT)), **kw)))
            sp("full50_plague", 0.5, m4=dict(REACH, **HOT, **CAR), exo="plague")
            sp("full25_plague", 0.25, m4=dict(REACH, **HOT, **CAR), exo="plague")
            sp("full25", 0.25, keymech=CAR)
            if dest != "rust_flats":
                sp("full25_no_2", 0.25, keymech=CAR, m2={})
                sp("full25_no_reach", 0.25, keymech=CAR, m4=HOT)
                sp("full25_no_hot", 0.25, keymech=CAR, m4=REACH)
                sp("full25_no_key", 0.25)
    run("fifth", js)


def sixth() -> None:
    """Sizing, four seeds. Detonator: first-kill piece, blast, reach, the blast at half health on the igniter keystone, Fireball's slot is the
    nozzle. Spreader with Plague: the share between a quarter and a half."""
    js = []
    W, HALF = {"weakest": 3.0}, {"boom_half": 0.5}
    for s in FOUR:
        for dest in PLACES:
            def de(label, hp, exo="fireball", **kw):
                base = dict(m2=W, m3={"boom_hp": hp, "boom_r": 100.0}, m4={"boom_r": 200.0}, keymech=HALF)
                js.append(job("detonator_hooch", "de_" + label, s, dest, DE, exo=exo, **dict(base, **kw)))
            de("b100", 1.0)
            de("b75", 0.75)
            de("b50", 0.5)
            if dest != "rust_flats":
                de("b75_no_exo", 0.75, exo="")
                de("b75_no_2", 0.75, m2={})
                de("b75_no_3", 0.75, m3={})
                de("b75_no_4", 0.75, m4={})
                de("b75_no_key", 0.75, keymech={})
            for tag, sh in (("35", 0.35), ("40", 0.4)):
                js.append(job("spreader_napalm", f"sp_full{tag}_plague", s, dest, SP, exo="plague", m2={"pk_fuel": 0.2}, m3={"pk_share": sh, "pk_share_r": 100.0},
                              m4=dict(REACH, pk_hot=1.0, carrier=1.0, carrier_n=3.0)))
    run("sixth", js)


import arch_range as RG  # noqa: E402


def kick(floor: float) -> dict:
    return {"exo_hooch_chassis_3": {"mechanics": {"x_kick": 36.0, "x_kick_stun": 0.4, "x_kick_floor": floor}}}


def seventh() -> None:
    """Survey 14: Kick with a floor between kicks, on the fast gun that broke it and on the two kits sized with it."""
    js = []
    for s in FOUR:
        for dest in ("junk_bazaar", "sewer_delta"):
            for fl in (0.0, 2.0, 3.0, 5.0):
                j = job("detonator_hooch", f"de_kick_floor{int(fl)}", s, dest, DE, exo="kick", m2={"weakest": 3.0}, m3={"boom_hp": 0.75, "boom_r": 100.0},
                        m4={"boom_r": 200.0}, keymech={"boom_half": 0.5})
                j["overrides"]["exotics"].update(kick(fl))
                js.append(j)
            for fl in (3.0, 5.0):
                j = RG.job("hunter_s@igniter", f"hu_kick_floor{int(fl)}", s, dest, RG.H2, exo="kick", keymech={"trophy": 0.005, "trophy_cap": 3.0})
                j["overrides"]["exotics"].update(kick(fl))
                js.append(j)
            for fl in (0.0, 3.0, 5.0):
                j = U.job("flash", f"fl_kick_floor{int(fl)}", s, dest, dict(U.fmix(0.3, 0.3, 1.0), flash_close=0.8), exo="kick", muts={"pump": "overkill"})
                j["overrides"]["exotics"].update(kick(fl))
                js.append(j)
    run("seventh", js)


def eighth() -> None:
    """Kick, gentler: a floor of 1 or 1.5 s between kicks, or the stacks as today and a mutant stunned by a kick left alone for 2 or 3 s."""
    js = []
    V = (("floor1", {"x_kick_floor": 1.0}), ("floor15", {"x_kick_floor": 1.5}), ("rest2", {"x_kick_rest": 2.0}), ("rest3", {"x_kick_rest": 3.0}))
    for s in FOUR:
        for dest in ("junk_bazaar", "sewer_delta"):
            for tag, m in V:
                x = {"exo_hooch_chassis_3": {"mechanics": dict({"x_kick": 36.0, "x_kick_stun": 0.4}, **m)}}
                j = job("detonator_hooch", f"de_kick_{tag}", s, dest, DE, exo="kick", m2={"weakest": 3.0}, m3={"boom_hp": 0.75, "boom_r": 100.0},
                        m4={"boom_r": 200.0}, keymech={"boom_half": 0.5})
                j["overrides"]["exotics"].update(x)
                js.append(j)
                j = RG.job("hunter_s@igniter", f"hu_kick_{tag}", s, dest, RG.H2, exo="kick", keymech={"trophy": 0.005, "trophy_cap": 3.0})
                j["overrides"]["exotics"].update(x)
                js.append(j)
                j = U.job("flash", f"fl_kick_{tag}", s, dest, dict(U.fmix(0.3, 0.3, 1.0), flash_close=0.8), exo="kick", muts={"pump": "overkill"})
                j["overrides"]["exotics"].update(x)
                js.append(j)
    run("eighth", js)


REST2 = {"exo_hooch_chassis_3": {"mechanics": {"x_kick": 36.0, "x_kick_stun": 0.4, "x_kick_rest": 2.0}}}
for _slot, _kid in RG.KEY_AT.items():
    U.KIT["spreader_napalm@" + _slot] = dict(U.KIT["spreader_napalm"], key=(_kid, _slot))


def ninth() -> None:
    """Kick with no stun again for 2 s: the Hunter and the Flash sized back up. The Spreader's Carrier as a keystone on each free slot,
    with Plague on the igniter."""
    js = []
    CAR = {"carrier": 1.0, "carrier_n": 3.0}
    for s in FOUR:
        for dest in PLACES:
            for tag, t in (("10", 0.01), ("15", 0.015)):
                j = RG.job("hunter_s@igniter", f"hu_rest2_trophy{tag}", s, dest, RG.H2, exo="kick", keymech={"trophy": t, "trophy_cap": 3.0})
                j["overrides"]["exotics"].update(REST2)
                js.append(j)
            for tag, c in (("120", 1.2), ("180", 1.8)):
                j = U.job("flash", f"fl_rest2_close{tag}", s, dest, dict(U.fmix(0.3, 0.3, 1.0), flash_close=c), exo="kick", muts={"pump": "overkill"})
                j["overrides"]["exotics"].update(REST2)
                js.append(j)
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            for slot, kid in RG.KEY_AT.items():
                if slot == "igniter":
                    continue
                kind = "spreader_napalm@" + slot
                j = L.job(f"sp_carrier_at_{slot}|{dest}|{s}", U.kit(kind, key=True, exo="plague", muts="default"), s, dest=dest, cap=3000.0,
                          start_threat=S.START, upgrades={"workbench": 14}, bot=None, tags={})
                j["overrides"] = overrides("spreader_napalm", SP, m2={"pk_fuel": 0.2}, m3={"pk_share": 0.35, "pk_share_r": 100.0}, m4=dict(REACH, pk_hot=1.0))
                j["overrides"]["keystones"][kid.replace("key_", "")] = {"_replace": True, "mechanics": dict(CAR), "lines": []}
                js.append(j)
            js.append(job("spreader_napalm", "sp_carrier_as_set_line", s, dest, SP, exo="plague", m2={"pk_fuel": 0.2}, m3={"pk_share": 0.35, "pk_share_r": 100.0},
                          m4=dict(REACH, pk_hot=1.0, **CAR)))
    run("ninth", js)


U.KIT["brawler_lard"] = dict(set="oven_mitts", fuel="fuel_lard", key=("key_flashpoint", "igniter"), aff=AFF, exo={}, muts=MUTS, bot=None)
U.KIT["warden_napalm"] = dict(set="freezer", fuel="fuel_napalm", key=("key_flashpoint", "igniter"), aff=AFF, exo={}, muts=MUTS, bot=None)


def gjob(kind: str, label: str, seed: int, dest: str, m2: dict, m3: dict, m4: dict, five: str, keymech=None, exo="") -> dict:
    """A kit whose three set lines are given outright (the Ground family)."""
    k = U.KIT[kind]
    j = L.job(f"{label}|{dest}|{seed}", U.kit(kind, key=not (exo and k["exo"][exo][1] == "igniter"), exo=exo, muts="default"), seed, dest=dest, cap=3000.0, start_threat=S.START,
              upgrades={"workbench": 14}, bot=None, tags={})
    ov = {"archetypes": dict(U.LANES_OFF), "rules": {"T5FX": dict(dict(ST.T5, oven_mitts="none", freezer="none"), **{k["set"]: five})}, "exotics": {},
          "fuels": {k["fuel"]: {"mechanics": dict(FUEL_RULE[k["fuel"]])}},
          "keystones": {"flashpoint": {"_replace": True, "mechanics": dict(keymech or {}), "lines": []}},
          "sets": {k["set"]: {t: {"_replace": True, "mechanics": dict(m)} for t, m in (("2", m2), ("3", m3), ("4", m4))}}}
    j["overrides"] = ov
    return j


OM = ({"om_heal": 1.0}, {"om_cooked": 30.0, "om_cooked_cd": 3.0, "om_boss": 0.2}, {"om_wind": 3.0})
FZ = ({"fz_chill": 0.06, "fz_cap": 0.4}, {"fz_freeze": 2.0, "fz_freeze_cd": 6.0}, {"fz_shatter": 0.25, "fz_radius": 100.0, "fz_kill": 0.15})


def ground1() -> None:
    """The Ground family from pieces that exist. Brawler: Oven Mitts as today, then a close bonus in its 2-piece. Warden: Freezer as today,
    each line against the kit without it, then every line bigger."""
    js = []
    for s in SEEDS:
        js += U.today_jobs("oven_mitts", s)
        js += U.today_jobs("freezer", s)
        for dest in ("junk_bazaar", "sewer_delta"):
            def br(label, m2, m3=OM[1], m4=OM[2], five="mitt"):
                js.append(gjob("brawler_lard", "br_" + label, s, dest, m2, m3, m4, five))
            br("today", OM[0])
            for n in (1.5, 3.0, 6.0):
                br(f"near{int(n * 100)}", {"near_pct": n, "near_range": 280.0})
            br("near300_no_3", {"near_pct": 3.0, "near_range": 280.0}, m3={})
            br("near300_no_4", {"near_pct": 3.0, "near_range": 280.0}, m4={})
            br("near300_no_five", {"near_pct": 3.0, "near_range": 280.0}, five="none")
            def wa(label, m2=FZ[0], m3=FZ[1], m4=FZ[2], five="cold"):
                js.append(gjob("warden_napalm", "wa_" + label, s, dest, m2, m3, m4, five))
            wa("today")
            wa("no_2", m2={})
            wa("no_3", m3={})
            wa("no_4", m4={})
            wa("no_five", five="none")
            wa("big", m2={"fz_chill": 0.12, "fz_cap": 0.7}, m3={"fz_freeze": 3.0, "fz_freeze_cd": 4.0}, m4={"fz_shatter": 1.0, "fz_radius": 200.0, "fz_kill": 0.3})
    run("ground1", js)


U.KIT["warden_lard"] = dict(U.KIT["warden_napalm"], fuel="fuel_lard")
FZ_BIG = ({"fz_chill": 0.12, "fz_cap": 0.7}, {"fz_freeze": 3.0, "fz_freeze_cd": 4.0}, {"fz_shatter": 1.0, "fz_radius": 200.0, "fz_kill": 0.3})
FZ_MID = ({"fz_chill": 0.09, "fz_cap": 0.55}, {"fz_freeze": 2.5, "fz_freeze_cd": 5.0}, {"fz_shatter": 0.5, "fz_radius": 150.0, "fz_kill": 0.2})


def ground2() -> None:
    """The Hunter at Trophy +1.25%. The Warden with fuel (a kill puts fuel back, on the keystone) and on Lard. The Brawler with an engine that
    grows while a mutant stands close, and fuel back while one does."""
    js = []
    for s in FOUR:
        for dest in PLACES:
            j = RG.job("hunter_s@igniter", "hu_rest2_trophy125", s, dest, RG.H2, exo="kick", keymech={"trophy": 0.0125, "trophy_cap": 3.0})
            j["overrides"]["exotics"].update(REST2)
            js.append(j)
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            js.append(gjob("warden_napalm", "wa_big_killfuel5", s, dest, *FZ_BIG, "cold", keymech={"kill_fuel": 5.0}))
            js.append(gjob("warden_napalm", "wa_big_killfuel15", s, dest, *FZ_BIG, "cold", keymech={"kill_fuel": 15.0}))
            js.append(gjob("warden_napalm", "wa_mid_killfuel15", s, dest, *FZ_MID, "cold", keymech={"kill_fuel": 15.0}))
            js.append(gjob("warden_lard", "wa_lard_big", s, dest, *FZ_BIG, "cold"))
            def br(label, m2, m3, m4=OM[1]):
                js.append(gjob("brawler_lard", "br_" + label, s, dest, m2, m3, m4, "mitt"))
            NEAR = {"near_pct": 3.0, "near_range": 280.0}
            br("fuel50_near300", {"close_fuel": 0.5, "brawl_r": 200.0}, NEAR)
            br("fuel80_near300", {"close_fuel": 0.8, "brawl_r": 200.0}, NEAR)
            br("fuel50_brawl20", {"close_fuel": 0.5}, {"brawl": 0.2, "brawl_cap": 3.0, "brawl_r": 200.0})
            br("fuel50_brawl50", {"close_fuel": 0.5}, {"brawl": 0.5, "brawl_cap": 6.0, "brawl_r": 200.0})
            br("fuel80_brawl50", {"close_fuel": 0.8}, {"brawl": 0.5, "brawl_cap": 6.0, "brawl_r": 200.0})
            br("fuel80_brawl50_r350", {"close_fuel": 0.8}, {"brawl": 0.5, "brawl_cap": 6.0, "brawl_r": 350.0})
    run("ground2", js)


LA = {"x_pump": ("exo_lard_pump_2", "pump"), "x_chassis": ("exo_lard_chassis_3", "chassis"), "x_filter": ("exo_lard_filter_2", "filter"),
      "x_line": ("exo_lard_line_3", "line"), "x_nozzle": ("exo_lard_nozzle_3", "nozzle")}
U.KIT["brawler_lard"]["exo"] = LA
U.KIT["warden_napalm"]["exo"] = dict(NA, tar=("exo_napalm_shroud_1", "shroud"))


def ground3() -> None:
    """The Brawler: a keystone, a higher cap, a little more fuel, Lard's exotics. The Warden: Napalm's exotics and bigger lines."""
    js = []
    BR = ({"close_fuel": 0.5}, {"brawl": 0.5, "brawl_cap": 6.0, "brawl_r": 200.0}, OM[1])
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            js.append(gjob("brawler_lard", "br_base", s, dest, *BR, "mitt"))
            js.append(gjob("brawler_lard", "br_key_near220", s, dest, *BR, "mitt", keymech={"near_pct": 2.2, "near_range": 280.0}))
            js.append(gjob("brawler_lard", "br_cap10", s, dest, BR[0], {"brawl": 0.5, "brawl_cap": 10.0, "brawl_r": 200.0}, BR[2], "mitt"))
            js.append(gjob("brawler_lard", "br_fuel60", s, dest, {"close_fuel": 0.6}, BR[1], BR[2], "mitt"))
            for x in LA:
                js.append(gjob("brawler_lard", "br_" + x, s, dest, *BR, "mitt", exo=x))
            for x in ("tar", "never", "ferment"):
                js.append(gjob("warden_napalm", "wa_big_" + x, s, dest, *FZ_BIG, "cold", exo=x))
            js.append(gjob("warden_napalm", "wa_bigger", s, dest, {"fz_chill": 0.2, "fz_cap": 0.85}, {"fz_freeze": 4.0, "fz_freeze_cd": 4.0}, FZ_BIG[2], "cold"))
    run("ground3", js)


def ground4() -> None:
    """The Brawler sized: a close bonus on the keystone, Slip, and Brawl trimmed; each piece against the kit without it. The Warden with
    smaller lines and an exotic."""
    js = []
    KEY = {"near_pct": 2.2, "near_range": 280.0}
    def BRW(rate, cap):
        return ({"close_fuel": 0.5}, {"brawl": rate, "brawl_cap": cap, "brawl_r": 200.0}, OM[1])
    for s in FOUR:
        for dest in PLACES:
            js.append(gjob("brawler_lard", "br_slip_brawl20", s, dest, *BRW(0.2, 3.0), "mitt", keymech=KEY, exo="x_nozzle"))
            js.append(gjob("brawler_lard", "br_slip_brawl35", s, dest, *BRW(0.35, 4.5), "mitt", keymech=KEY, exo="x_nozzle"))
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            b = BRW(0.2, 3.0)
            js.append(gjob("brawler_lard", "br20_no_2", s, dest, {}, b[1], b[2], "mitt", keymech=KEY, exo="x_nozzle"))
            js.append(gjob("brawler_lard", "br20_no_3", s, dest, b[0], {"brawl_r": 200.0}, b[2], "mitt", keymech=KEY, exo="x_nozzle"))
            js.append(gjob("brawler_lard", "br20_no_4", s, dest, b[0], b[1], {}, "mitt", keymech=KEY, exo="x_nozzle"))
            js.append(gjob("brawler_lard", "br20_no_five", s, dest, *b, "none", keymech=KEY, exo="x_nozzle"))
            js.append(gjob("brawler_lard", "br20_no_key", s, dest, *b, "mitt", exo="x_nozzle"))
            js.append(gjob("brawler_lard", "br20_no_exo", s, dest, *b, "mitt", keymech=KEY))
            js.append(gjob("warden_napalm", "wa_mid_tar", s, dest, *FZ_MID, "cold", exo="tar"))
            js.append(gjob("warden_napalm", "wa_mid_never", s, dest, *FZ_MID, "cold", exo="never"))
            js.append(gjob("warden_napalm", "wa_today_never", s, dest, *FZ, "cold", exo="never"))
            js.append(gjob("warden_napalm", "wa_mid", s, dest, *FZ_MID, "cold"))
    run("ground4", js)


U.KIT["warden_lard"]["exo"] = dict(LA, slick=("exo_lard_shroud_1", "shroud"))


def ground5() -> None:
    """The Brawler trimmed to the target. The Warden on Lard with Lard's ground-control exotics."""
    js = []
    for s in FOUR:
        for dest in PLACES:
            for tag, near, rate, cap in (("near100_brawl20", 1.0, 0.2, 3.0), ("near220_brawl10", 2.2, 0.1, 1.5), ("near100_brawl10", 1.0, 0.1, 1.5)):
                js.append(gjob("brawler_lard", "br_slip_" + tag, s, dest, {"close_fuel": 0.5}, {"brawl": rate, "brawl_cap": cap, "brawl_r": 200.0}, OM[1], "mitt",
                               keymech={"near_pct": near, "near_range": 280.0}, exo="x_nozzle"))
    for s in SEEDS:
        for dest in ("junk_bazaar", "sewer_delta"):
            for tag, fz in (("big", FZ_BIG), ("mid", FZ_MID)):
                js.append(gjob("warden_lard", f"wl_{tag}_feed", s, dest, *fz, "cold", exo="x_chassis"))
                js.append(gjob("warden_lard", f"wl_{tag}_slick", s, dest, *fz, "cold", exo="slick"))
    run("ground5", js)


def ground6() -> None:
    """The Warden on Lard with fuel: Rendering (a death with Lard on it puts fuel back), on big and middle lines; four seeds."""
    js = []
    for s in FOUR:
        for dest in PLACES:
            js.append(gjob("warden_lard", "wl_mid_rendering", s, dest, *FZ_MID, "cold", exo="x_line"))
            js.append(gjob("warden_lard", "wl_today_rendering", s, dest, *FZ, "cold", exo="x_line"))
    run("ground6", js)


if __name__ == "__main__":
    globals()[sys.argv[1] if len(sys.argv) > 1 else "first"]()
