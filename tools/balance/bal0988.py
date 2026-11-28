#!/usr/bin/env python3
"""v0.9.88, the balance release: everything flown again under the new rules (even bosses, a mutator three times at most),
which are the game's own now; "before" is the two rules switched back with a lab override.

  python3 tools/balance/bal0988.py full6      the 36 finished kits on six seeds
  python3 tools/balance/bal0988.py look       the second look: Bandolier, Feeding Frenzy, the Jelly Sieve, Cracked Open
  python3 tools/balance/bal0988.py muts       each mutation worn alone, as it is and (the weak ones) three times as strong
  python3 tools/balance/bal0988.py tuned      the weak mutations at the numbers picked for them (TUNED below)
  python3 tools/balance/bal0988.py report     every table again
"""
from __future__ import annotations

import json
import sys

import numpy as np
import pandas as pd

import bal0987 as B
import score0986 as S
from score0986 import L, RESULTS, SEEDS

SIX = (601, 602, 603, 604, 605, 606)
FOUR = (601, 602, 603, 604)


def run(name: str, jobs: list) -> pd.DataFrame:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"bal0988_{name}")
    d = pd.DataFrame(rows)
    d.drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"bal0988_{name}_runs.csv", index=False)
    return load(name)


def load(name: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"bal0988_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["ad"] = p[0], p[1]
    return d


# ------------------------------------------------------------------ the finished kits, six seeds
def full6() -> None:
    run("full6", [B.fulljob("full", a, s) for a in S.ads().values() for s in SIX])
    full6_table()


def full6_table() -> None:
    d = load("full6")
    old = pd.concat([S.load("full"), B.load("seeds")], ignore_index=True)
    t = pd.DataFrame({"before": old.groupby("ad")["threat"].mean(), "now": d.groupby("ad")["threat"].mean(),
                      "low": d.groupby("ad")["threat"].min(), "high": d.groupby("ad")["threat"].max()})
    t["dest"] = [S.ads()[a]["dest"] for a in t.index]
    print(t.sort_values("now").round(1).to_string())
    r_old = old.groupby("ad")["threat"].agg(lambda x: x.max() - x.min())
    print("mean of the 36: %.1f (before %.1f); one build over six seeds, lowest to highest: %.1f (before %.1f); builds from %.1f to %.1f"
          % (t.now.mean(), t.before.mean(), (t.high - t.low).mean(), r_old.mean(), t.now.min(), t.now.max()))
    b = B._bosses(d)
    b = b[b.pools > 0]
    print("; ".join("boss at %d: %.3g to %.3g (x%.1f), killed %.0f%%" % (at, g.pools.min(), g.pools.max(), g.pools.max() / g.pools.min(), 100 * g.won.mean())
                    for at, g in b.groupby("at") if len(g) >= 8))


# ------------------------------------------------------------------ the second look
CRACK = {"cracked": None,
         "cracked_400": {"exotics": {"exo_thermite_filter_2": {"mechanics": dict(B.CRACK_NOW, x_crackstun=4.0)}}},
         "cracked_600": {"exotics": {"exo_thermite_filter_2": {"mechanics": dict(B.CRACK_NOW, x_crackstun=6.0)}}},
         "cracked_800": {"exotics": {"exo_thermite_filter_2": {"mechanics": dict(B.CRACK_NOW, x_crackstun=8.0)}}}}


def look() -> None:
    A = S.ads()
    js = []
    for a in A.values():
        if a.get("set") == "bandolier":
            for lab in ("as_it_is", "mix_30", "mix_15", "molotov", "swap_200"):
                for s in FOUR:
                    js.append(B.fulljob("bando_" + lab, a, s, B.BANDO[lab]))
        if (a.get("key") or ["", ""])[1] == "feeding_frenzy":
            for s in FOUR:
                js.append(S.job("ff_no_keystone", a, s, muts=S.full_muts(a, B.picks()), key=False))
                js.append(B.fulljob("ff_no_drain", a, s, {"rules": {"STREAK_HOLD": 600.0}}))
                js.append(B.fulljob("ff_as_it_is", a, s))
        if a["fuels"][0] == "fuel_napalm":
            kslot = (a.get("key") or ("", ""))[0]
            for s in FOUR:
                js.append(S.job("jelly_none", a, s, muts=S.full_muts(a, B.picks()), exo=False))
                js.append(B.fulljob("jelly_own", a, s))
                if kslot != "filter":
                    a2 = dict(a)
                    a2["upgrade"] = dict(a.get("upgrade") or {}, exotic="exo_napalm_filter_2")
                    js.append(B.fulljob("jelly_sieve", a2, s))
        if a["fuels"][0] == "fuel_thermite":
            kslot = (a.get("key") or ("", ""))[0]
            for xid, name in (("exo_thermite_filter_2", "cracked"), ("exo_thermite_nozzle_3", "lance"), ("exo_thermite_shroud_1", "tempered")):
                if xid.split("_")[2] == kslot:
                    continue
                a2 = dict(a)
                a2["upgrade"] = dict(a.get("upgrade") or {}, exotic=xid)
                for lab, ov in (CRACK.items() if name == "cracked" else [(name, None)]):
                    for s in SEEDS:
                        js.append(B.fulljob("th_" + lab, a2, s, ov))
    run("look", js)
    look_table()


def look_table() -> None:
    d = load("look")
    for pre, title in (("bando_", "Bandolier's set rules"), ("ff_", "Feeding Frenzy"), ("jelly_", "The Jelly Sieve on the Napalm builds"), ("th_", "Thermite exotics")):
        x = d[d.label.str.startswith(pre)].copy()
        x["label"] = x.label.str[len(pre):]
        t = x.pivot_table(index="ad", columns="label", values="threat", aggfunc="mean")
        t.loc["mean"] = t.mean()
        print("\n" + title)
        print(t.round(1).to_string())


# ------------------------------------------------------------------ the mutations
WEAK = dict(B.MUTX)
STRONG = ["fixated", "spread", "marked", "chill"]


def muts() -> None:
    js = []
    for a in S.ads().values():
        fs = S.free_slots(a)
        for s in SEEDS:
            js.append(S.job("none", a, s))
            for m in list(WEAK) + STRONG:
                js.append(S.job(m, a, s, muts={fs[0]: m}))
            for m, ov in WEAK.items():
                j = S.job("x3_" + m, a, s, muts={fs[0]: m})
                j["overrides"] = {"behaviors": {m: ov}}
                js.append(j)
            js.append(S.job("fix_anvil", a, s, muts={fs[0]: "fixated", fs[1]: "anvil"}))
    run("muts", js)
    muts_table()


def _gain(d: pd.DataFrame, base_label: str = "none") -> pd.DataFrame:
    b = d[d.label == base_label].groupby(["ad", "seed"])["threat"].mean()
    x = d[d.label != base_label].copy()
    x["gain"] = [r.threat - b[(r.ad, r.seed)] for r in x.itertuples()]
    return x.groupby("label")["gain"].agg(["mean", "sem"])


def muts_table() -> pd.DataFrame:
    d = load("muts")
    g = _gain(d)
    t = pd.DataFrame({"as it is": g["mean"], "either way": g["sem"]})
    x3 = g[g.index.str.startswith("x3_")]
    t = t[~t.index.str.startswith("x3_")]
    t["three times"] = pd.Series({i[3:]: v for i, v in x3["mean"].items()})
    fa = d[d.label == "fix_anvil"].set_index(["ad", "seed"])["threat"] - d[d.label == "fixated"].set_index(["ad", "seed"])["threat"]
    print(t.sort_values("as it is", ascending=False).round(2).to_string())
    print("Anvil (12 stacks) beside Fixated, over Fixated alone: %+.2f (%.2f either way)" % (fa.mean(), fa.sem()))
    print("with no mutation the 36 builds die at %.1f" % d[d.label == "none"]["threat"].mean())
    return t


# the numbers picked from the table above, flown before they ship (mutation -> what changes). Three need no
# new flight: at three times their number Opportunist (+90%), Overkill (6x) and Steady Aim (36 stacks)
# already measured about half a level in the table above.
TUNED: dict = {
    "toxic": {"cloud_stacks": 20},
    "deadeye": {"deadeye": 20},
    "primed": {"primer_units": 50, "primer_bonus": 1.8},
    "cull": {"shatter": 0.4},
    "pent_up": {"pent_up": 1.0, "pent_cap": 3.0},
    "volatile": {"explode_pct": 0.3, "explode_big": 0.03},
    "backfire": {"backfire": 120},
}
SHIP: dict = {"opportunist": {"slowed_bonus": 0.9}, "overkill": {"overkill": 6.0}, "steady": {"deadeye_pause": 36}}


def tuned() -> None:
    js = []
    for a in S.ads().values():
        fs = S.free_slots(a)
        for s in SEEDS:
            for m, ov in TUNED.items():
                j = S.job("t_" + m, a, s, muts={fs[0]: m})
                j["overrides"] = {"behaviors": {m: ov}}
                js.append(j)
            # Opportunist at +90% beside Chilling (which slows everything that burns), and Chilling alone is in "muts"
            j = S.job("t_chill_opp", a, s, muts={fs[0]: "chill", fs[1]: "opportunist"})
            j["overrides"] = {"behaviors": {"opportunist": SHIP["opportunist"]}}
            js.append(j)
    run("tuned", js)
    tuned_table()


def tuned_table() -> None:
    m = load("muts")
    d = pd.concat([m[m.label == "none"], load("tuned")], ignore_index=True)
    g = _gain(d)
    g["what"] = [", ".join(f"{k} {v}" for k, v in TUNED.get(i[2:], {}).items()) for i in g.index]
    print(g.round(2).to_string())
    flash = {k for k, a in S.ads().items() if (a.get("key") or ("", ""))[1] == "flashpoint"}
    b = m[m.label == "none"].groupby(["ad", "seed"])["threat"].mean()
    x = pd.concat([m[m.label != "none"], load("tuned")], ignore_index=True)
    x["gain"] = [r.threat - b[(r.ad, r.seed)] for r in x.itertuples()]
    x["flash"] = x["ad"].isin(flash)
    t = x.groupby(["label", "flash"])["gain"].mean().unstack()
    t.columns = ["other builds", "Flashpoint builds"]
    print(t.round(2).to_string())


# ------------------------------------------------------------------ landed stacks at full strength
# Backfire's and Toxic's stacks are bare (the tank's damage, none of the kit's bonuses). With the lab rule
# LANDED_FULL they hit like a fired stack. Flown at the numbers they have and a little over.
LANDED = {"lf_backfire12": ("backfire", {"backfire": 12}), "lf_backfire36": ("backfire", {"backfire": 36}),
          "lf_toxic4": ("toxic", {"cloud_stacks": 4}), "lf_toxic8": ("toxic", {"cloud_stacks": 8})}


def landed() -> None:
    js = []
    for a in S.ads().values():
        fs = S.free_slots(a)
        for s in SEEDS:
            for lab, (m, ov) in LANDED.items():
                j = S.job(lab, a, s, muts={fs[0]: m})
                j["overrides"] = {"behaviors": {m: ov}, "rules": {"LANDED_FULL": 1}}
                js.append(j)
    run("landed", js)
    landed_table()


def landed_table() -> None:
    m = load("muts")
    d = pd.concat([m[m.label == "none"], load("landed")], ignore_index=True)
    print(_gain(d).round(2).to_string())


# ------------------------------------------------------------------ the proposed numbers on six seeds
# What the Follow-up Survey proposes, on seeds 603 to 606 as well (601 and 602 are in "muts" and "tuned" under
# the labels on the right). Toxic at 6 full-strength stacks a tick is new on all six.
FINAL = {
    "opportunist": ({"slowed_bonus": 0.9}, "x3_opportunist"), "overkill": ({"overkill": 6.0}, "x3_overkill"),
    "steady": ({"deadeye_pause": 36}, "x3_steady"), "cull": ({"shatter": 0.3}, "x3_cull"),
    "primed": ({"primer_bonus": 1.8}, "x3_primed"), "toxic": ({"cloud_stacks": 20}, "t_toxic"),
    "deadeye": ({"deadeye": 20}, "t_deadeye"), "pent_up": ({"pent_up": 1.0, "pent_cap": 3.0}, "t_pent_up"),
    "volatile": ({"explode_pct": 0.3, "explode_big": 0.03}, "t_volatile"),
}
MORE = tuple(s for s in SIX if s not in SEEDS)


def six() -> None:
    js = []
    for a in S.ads().values():
        fs = S.free_slots(a)
        for s in MORE:
            js.append(S.job("none", a, s))
            for m, (ov, _old) in FINAL.items():
                j = S.job("f_" + m, a, s, muts={fs[0]: m})
                j["overrides"] = {"behaviors": {m: ov}}
                js.append(j)
        for s in SIX:
            j = S.job("f_toxic6", a, s, muts={fs[0]: "toxic"})
            j["overrides"] = {"behaviors": {"toxic": {"cloud_stacks": 6}}, "rules": {"LANDED_FULL": 1}}
            js.append(j)
    run("six", js)
    six_table()


def six_table() -> pd.DataFrame:
    m, t, x = load("muts"), load("tuned"), load("six")
    old = pd.concat([m, t], ignore_index=True)
    parts = [x, old[old.label == "none"]]
    for k, (_ov, was) in FINAL.items():
        o = old[old.label == was].copy()
        o["label"] = "f_" + k
        parts.append(o)
    d = pd.concat(parts, ignore_index=True)
    b = d[d.label == "none"].groupby(["ad", "seed"])["threat"].mean()
    y = d[d.label != "none"].copy()
    y["gain"] = [r.threat - b[(r.ad, r.seed)] for r in y.itertuples()]
    g = y.groupby("label")["gain"].agg(["mean", "sem", "count"])
    two = y[y.seed.isin(SEEDS)].groupby("label")["gain"].mean()
    four = y[~y.seed.isin(SEEDS)].groupby("label")["gain"].mean()
    g["two seeds"] = two
    g["the other four"] = four
    print(g.sort_values("mean", ascending=False).round(2).to_string())
    return g


# ------------------------------------------------------------------ D3: the Jelly Sieve brought down
# Follow-up Survey D3: down until Hot Plate Napalm is level with the next best build (Oven Mitts Rad, 44.1).
SIEVE = {"sieve_150_80": (1.5, 0.8), "sieve_100_80": (1.0, 0.8), "sieve_75_80": (0.75, 0.8), "sieve_50_80": (0.5, 0.8),
         "sieve_50_40": (0.5, 0.4), "sieve_35_80": (0.35, 0.8), "sieve_25_40": (0.25, 0.4),
         "sieve_25_80": (0.25, 0.8), "sieve_20_40": (0.2, 0.4), "sieve_15_40": (0.15, 0.4), "sieve_25_0": (0.25, 0.0)}


def sieve(only: tuple = ()) -> None:
    a = S.ads()["hot_plate_napalm"]
    js = []
    for lab, (seep, bare) in SIEVE.items():
        if only and lab not in only:
            continue
        for s in SIX:
            js.append(B.fulljob(lab, a, s, {"exotics": {"exo_napalm_filter_2": {"mechanics": {"x_seep": seep, "x_seep_health": bare}}}}))
    run("sieve", js)
    sieve_table()


def sieve_table() -> None:
    d = load("sieve")
    print(d.groupby("label")["threat"].agg(["mean", "min", "max", "count"]).round(1).to_string())


# ------------------------------------------------------------------ the mutations as decided (Follow-up Survey M)
# The game's content now holds the numbers; LANDED_FULL and FLASH_KILLS are the game's rules. So a job wears the
# mutation with no override. "none" is the same kit as before (in "muts" and "six").
BACKFIRE_TRY = {"bf_1s": 1.0, "bf_2s": 2.0, "bf_3s": 3.0}


def backfire(seeds: tuple = SEEDS) -> None:
    js = []
    for a in S.ads().values():
        fs = S.free_slots(a)
        for s in seeds:
            for lab, secs in BACKFIRE_TRY.items():
                j = S.job(lab, a, s, muts={fs[0]: "backfire"})
                j["overrides"] = {"behaviors": {"backfire": {"backfire": 0, "backfire_secs": secs}}}
                js.append(j)
    run("backfire", js)
    after_table("backfire")


def backfire2() -> None:
    """5 seconds' worth on six seeds, and 3 seconds' on the four seeds it has not flown."""
    js = []
    for a in S.ads().values():
        fs = S.free_slots(a)
        for lab, secs, seeds in (("bf_5s", 5.0, SIX), ("bf_3s", 3.0, MORE)):
            for s in seeds:
                j = S.job(lab, a, s, muts={fs[0]: "backfire"})
                j["overrides"] = {"behaviors": {"backfire": {"backfire": 0, "backfire_secs": secs}}}
                js.append(j)
    run("backfire2", js)
    y = pd.concat([load("backfire"), load("backfire2")], ignore_index=True)
    y.to_csv(RESULTS / "bal0988_backfire_all_runs.csv", index=False)
    after_table("backfire_all")


def flash() -> None:
    """Toxic 7 (full-strength stacks), Volatile and Overkill with flash kills counting, on six seeds."""
    js = []
    for a in S.ads().values():
        fs = S.free_slots(a)
        for s in SIX:
            for m in ("toxic", "volatile", "overkill"):
                js.append(S.job("k_" + m, a, s, muts={fs[0]: m}))
    run("flash", js)
    after_table("flash")


def after_table(name: str) -> pd.DataFrame:
    m, x = load("muts"), load("six")
    base = pd.concat([m[m.label == "none"], x[x.label == "none"]], ignore_index=True)
    b = base.groupby(["ad", "seed"])["threat"].mean()
    y = load(name).copy()
    y["gain"] = [r.threat - b[(r.ad, r.seed)] for r in y.itertuples()]
    flashb = {k for k, a in S.ads().items() if (a.get("key") or ("", ""))[1] == "flashpoint"}
    y["flash"] = y["ad"].isin(flashb)
    g = y.groupby("label")["gain"].agg(["mean", "sem", "count"])
    f = y.groupby(["label", "flash"])["gain"].mean().unstack()
    g["other builds"] = f[False]
    g["Flashpoint builds"] = f[True]
    print(g.round(2).to_string())
    return g


# ------------------------------------------------------------------ D2: Feeding Frenzy reworked
# Follow-up Survey D2: about +2.5 over a plain T5 nozzle on its three builds. The Bloom lane it replaces gives
# cone x2, +220% within 280 px and -20% heat; the keystone is a T4 nozzle with cone +80% and the streak.
def _line(stat: str, amount: float, benefit: bool = True) -> dict:
    return {"stat": stat, "amount": amount, "step": 0.0, "benefit": benefit}


BLOOM = {"lines": [_line("cone_pct", 1.0), _line("heat_pct", -0.2)], "mechanics": {"near_pct": 2.2, "near_range": 280.0}}
FRENZY = {
    "ff2_now": None,
    "ff2_bloom": {"keystones": {"feeding_frenzy": BLOOM}},
    "ff2_bloom_hold6": {"keystones": {"feeding_frenzy": BLOOM}, "rules": {"STREAK_HOLD": 6.0}},
    "ff2_bloom_keep": {"keystones": {"feeding_frenzy": BLOOM}, "rules": {"STREAK_HOLD": 600.0}},
    "ff2_wide_500": {"keystones": {"feeding_frenzy": {"lines": [_line("cone_pct", 1.0)], "mechanics": {"streak_per": 0.2, "streak_cap": 5.0}}}, "rules": {"STREAK_HOLD": 6.0}},
    "ff2_bloom_500": {"keystones": {"feeding_frenzy": {"lines": BLOOM["lines"], "mechanics": dict(BLOOM["mechanics"], streak_per=0.2, streak_cap=5.0)}},
                      "rules": {"STREAK_HOLD": 6.0}},
}


def frenzy(more: dict | None = None) -> None:
    js = []
    for a in S.ads().values():
        if (a.get("key") or ["", ""])[1] != "feeding_frenzy":
            continue
        for s in SIX:
            js.append(S.job("ff2_plain", a, s, muts=S.full_muts(a, B.picks()), key=False))
            for lab, ov in dict(FRENZY, **(more or {})).items():
                js.append(B.fulljob(lab, a, s, ov))
    run("frenzy", js)
    frenzy_table()


def frenzy_table() -> None:
    d = load("frenzy")
    t = d.pivot_table(index="ad", columns="label", values="threat", aggfunc="mean")
    t.loc["mean"] = t.mean()
    t.loc["over plain"] = t.loc["mean"] - t.loc["mean", "ff2_plain"]
    print(t.round(1).T.to_string())


# ------------------------------------------------------------------ D5: Cracked Open, new rules
# Follow-up Survey D5. Its number does nothing because it acts after the armor is off, and at an Armor place the
# armor is the wall. These rules act while the armor is still on. (An exotic's mechanics override replaces the lot.)
CRACK2 = {
    "th2_cracked": None,
    "th2_boss_at_once": dict(B.CRACK_NOW, x_crackstun_at=1.0),                                   # a boss is cracked at Thermite's first touch
    "th2_boss_at_once_100": dict(B.CRACK_NOW, x_crackstun_at=1.0, x_crackstun=1.0),
    "th2_all_quarter": dict(B.CRACK_NOW, x_crackstun_all=1.0, x_crackstun_at=0.75),              # anything armored, once a quarter of its armor is off
    "th2_all_touch_100": dict(B.CRACK_NOW, x_crackstun_all=1.0, x_crackstun_at=1.0, x_crackstun=1.0),   # anything armored, at first touch, +100%
    "th2_all_touch_50": dict(B.CRACK_NOW, x_crackstun_all=1.0, x_crackstun_at=1.0, x_crackstun=0.5),
    # more damage did nothing (even a boss cracked for the whole fight): what holds these builds is being reached.
    # So the stun: longer, wider, further along the chain.
    "th2_stun4": dict(B.CRACK_NOW, x_crackstun_stun=4.0),
    "th2_wide240": dict(B.CRACK_NOW, x_crackstun_r=240.0),
    "th2_links8": dict(B.CRACK_NOW, x_crackstun_links=8.0),
    "th2_stun4_wide240": dict(B.CRACK_NOW, x_crackstun_stun=4.0, x_crackstun_r=240.0),
    "th2_stun4_wide240_links8": dict(B.CRACK_NOW, x_crackstun_stun=4.0, x_crackstun_r=240.0, x_crackstun_links=8.0),
}


def crack2(seeds: tuple = SEEDS) -> None:
    js = []
    for a in S.ads().values():
        if a["fuels"][0] != "fuel_thermite":
            continue
        kslot = (a.get("key") or ("", ""))[0]
        for xid, name in (("exo_thermite_filter_2", "cracked"), ("exo_thermite_nozzle_3", "th2_lance"), ("exo_thermite_shroud_1", "th2_tempered")):
            if xid.split("_")[2] == kslot:
                continue
            a2 = dict(a)
            a2["upgrade"] = dict(a.get("upgrade") or {}, exotic=xid)
            labs = CRACK2.items() if name == "cracked" else [(name, None)]
            for lab, mech in labs:
                ov = {"exotics": {"exo_thermite_filter_2": {"mechanics": mech}}} if mech else None
                for s in seeds:
                    js.append(B.fulljob(lab, a2, s, ov))
    run("crack2", js)
    crack2_table()


def crack2_table() -> None:
    d = load("crack2")
    t = d.pivot_table(index="ad", columns="label", values="threat", aggfunc="mean")
    t.loc["mean"] = t.mean()
    print(t.round(1).T.to_string())


# ------------------------------------------------------------------ D1: a better kit for Bandolier Thermite
# Follow-up Survey D1: search second fuel, lanes, keystone and exotic; the best goes in the Showroom.
KEY_SLOT = {"can_opener": "line", "double_distill": "filter", "feeding_frenzy": "nozzle", "fever_grip": "shroud", "flashpoint": "igniter",
            "gatling_drum": "chassis", "reaction_chamber": "pump"}
TH_EXO = ["exo_thermite_line_3", "exo_thermite_nozzle_3", "exo_thermite_chassis_3", "exo_thermite_pump_2", "exo_thermite_igniter_3",
          "exo_thermite_filter_2", "exo_thermite_shroud_1"]
OTHER_FUELS = ["napalm", "hooch", "ion", "rad", "lard", "fryer"]
LANES = {"line": ["capillary", "gusher", "spool"], "nozzle": ["bloom", "fan", "lance"], "chassis": ["carousel", "rack", "saddle"],
         "pump": ["accumulator", "booster", "siphon"], "igniter": ["flash", "smoulder", "stoker"], "filter": ["catalyst", "distiller", "mesh"],
         "shroud": ["heatsink", "insulated", "vent"]}


def bt_variant(a: dict, exo: str = "", key: str = "", fuels: tuple = (), lanes: dict | None = None) -> tuple:
    """The ad with some of its choices changed, and a label that says which (no '|' in it)."""
    a2 = dict(a)
    bits = []
    if exo:
        a2["upgrade"] = dict(a.get("upgrade") or {}, exotic=exo)
        bits.append("x=" + exo.replace("exo_thermite_", ""))
    if key:
        a2["key"] = [KEY_SLOT[key], key]
        bits.append("k=" + key)
    if fuels:
        a2["fuels"] = ["fuel_thermite"] + ["fuel_" + f for f in fuels]
        bits.append("f=" + "+".join(fuels))
    if lanes:
        a2["lanes"] = dict(a["lanes"], **lanes)
        bits.append("l=" + ",".join(f"{k}:{v}" for k, v in lanes.items()))
    return a2, "bt;" + ";".join(bits) if bits else "bt;now"


def _bt_jobs(variants: list, seeds: tuple) -> list:
    a = S.ads()["bandolier_thermite"]
    js = []
    for kw in variants:
        a2, lab = bt_variant(a, **kw)
        xs = (a2.get("upgrade") or {}).get("exotic", "").split("_")
        if len(xs) > 2 and xs[2] == (a2.get("key") or ["", ""])[0]:
            continue                      # the exotic and the keystone want the same slot
        for s in seeds:
            js.append(B.fulljob(lab, a2, s))
    return js


def _bt_parse(lab: str) -> dict:
    kw = {}
    for b in lab.split(";")[1:]:
        if b.startswith("x="):
            kw["exo"] = "exo_thermite_" + b[2:]
        elif b.startswith("k="):
            kw["key"] = b[2:]
        elif b.startswith("f="):
            kw["fuels"] = tuple(b[2:].split("+"))
        elif b.startswith("l="):
            kw["lanes"] = dict(x.split(":") for x in b[2:].split(","))
    return kw


def _bt_best(name: str, n: int) -> list:
    d = load(name)
    t = d.groupby("label")["threat"].mean().sort_values(ascending=False)
    return [_bt_parse(l) for l in t.index[:n]]


def bando_a() -> None:
    """Every Thermite exotic with every keystone (the fuels and lanes it has), two seeds."""
    run("bando_a", _bt_jobs([{}] + [{"exo": x, "key": k} for x in TH_EXO for k in KEY_SLOT], SEEDS))
    bando_table("bando_a")


def bando_b() -> None:
    """The two best of that with every pair of other fuels, two seeds."""
    import itertools
    vs = []
    for kw in _bt_best("bando_a", 2):
        for pair in itertools.combinations(OTHER_FUELS, 2):
            vs.append(dict(kw, fuels=pair))
    run("bando_b", _bt_jobs(vs, SEEDS))
    bando_table("bando_b")


def bando_c() -> None:
    """The best of that with each slot's other lanes, one slot at a time, two seeds."""
    a = S.ads()["bandolier_thermite"]
    vs = []
    for kw in _bt_best("bando_b", 1):
        for slot, ls in LANES.items():
            for l in ls:
                if l != a["lanes"][slot]:
                    vs.append(dict(kw, lanes={slot: l}))
    run("bando_c", _bt_jobs(vs, SEEDS))
    bando_table("bando_c")


def bando_d() -> None:
    """The kit as it is and the best three found, on six seeds."""
    import itertools
    best = _bt_best("bando_c", 2) + _bt_best("bando_b", 1)
    # the best lane of each slot from stage c, taken together
    d = load("bando_c")
    t = d.groupby("label")["threat"].mean()
    base = _bt_best("bando_b", 1)[0]
    base_mean = load("bando_b").groupby("label")["threat"].mean().max()
    lanes = {}
    for lab, v in t.items():
        kw = _bt_parse(lab)
        (slot, lane), = kw.get("lanes", {"": ""}).items()
        if slot and v > base_mean + 0.3 and v > lanes.get(slot, ("", 0))[1]:
            lanes[slot] = (lane, v)
    if lanes:
        best.append(dict(base, lanes={k: v[0] for k, v in lanes.items()}))
    run("bando_d", _bt_jobs([{}] + best, SIX))
    bando_table("bando_d")


def bando_table(name: str) -> None:
    d = load(name)
    t = d.groupby("label")["threat"].agg(["mean", "min", "max", "count"]).sort_values("mean", ascending=False)
    with pd.option_context("display.width", 250, "display.max_rows", 200, "display.max_colwidth", 120):
        print(t.round(1).head(25).to_string())
        print("...", len(t), "kits; as it is:", t.loc["bt;now", "mean"].round(1) if "bt;now" in t.index else "not flown here")


# ------------------------------------------------------------------ before it ships (Recipe Survey A3, C1, D4; the Jelly Sieve)
GROW = {"health": {"health": 1.24, "armor": 1.14, "shield": 1.13}, "armor": {"health": 1.12, "armor": 1.29, "shield": 1.11}}


def _theme(a: dict) -> str:
    return str(L.content()["destinations"][a["dest"]].get("theme", ""))


def final6() -> None:
    """The 36 finished kits on six seeds under the release's rules and numbers."""
    run("final6", [B.fulljob("full", a, s) for a in S.ads().values() for s in SIX])
    final6_table()


def final6_table() -> None:
    d = load("final6")
    t = pd.DataFrame({"now": d.groupby("ad")["threat"].mean(), "low": d.groupby("ad")["threat"].min(), "high": d.groupby("ad")["threat"].max()})
    t["dest"] = [S.ads()[a]["dest"] for a in t.index]
    t["theme"] = [_theme(S.ads()[a]) for a in t.index]
    print(t.sort_values("now").round(1).to_string())
    print(t.groupby("theme")["now"].agg(["mean", "min", "max", "count"]).round(1).to_string())
    print("mean of the 36: %.1f; from %.1f to %.1f" % (t.now.mean(), t.now.min(), t.now.max()))


def grease() -> None:
    """Grease Fire with Flashpoint: the splash on a flash kill switched back off."""
    ads = [a for a in S.ads().values() if a["set"] == "grease" and (a.get("key") or ["", ""])[1] == "flashpoint"]
    run("grease", [B.fulljob("splash_off", a, s, {"rules": {"FLASH_SPLASH": 0}}) for a in ads for s in SIX])
    grease_table()


def grease_table() -> None:
    d, f = load("grease"), load("final6")
    t = pd.DataFrame({"splash off": d.groupby("ad")["threat"].mean(), "splash on": f[f.ad.isin(d.ad.unique())].groupby("ad")["threat"].mean()})
    t["gain"] = t["splash on"] - t["splash off"]
    print(t.round(2).to_string())


def level() -> None:
    """The Health and Armor places' builds at the levelled growth (Recipe Survey C1)."""
    js = []
    for a in S.ads().values():
        th = _theme(a)
        if th in GROW:
            for s in SIX:
                js.append(B.fulljob("lev_" + th, a, s, {"rules": {"DEST_GROWTH": {a["dest"]: GROW[th]}}}))
    run("level", js)
    level_table()


def level_table() -> None:
    d, f = load("level"), load("final6")
    t = pd.DataFrame({"levelled": d.groupby("ad")["threat"].mean(), "now": f[f.ad.isin(d.ad.unique())].groupby("ad")["threat"].mean()})
    t["change"] = t["levelled"] - t["now"]
    t["theme"] = [_theme(S.ads()[a]) for a in t.index]
    t["dest"] = [S.ads()[a]["dest"] for a in t.index]
    print(t.sort_values(["theme", "levelled"]).round(1).to_string())
    print(t.groupby("theme")[["now", "levelled", "change"]].mean().round(2).to_string())


SIEVE2 = {"sv_10_40": (0.1, 0.4), "sv_15_20": (0.15, 0.2), "sv_10_20": (0.1, 0.2), "sv_05_20": (0.05, 0.2), "sv_05_0": (0.05, 0.0), "sv_25_40": (0.25, 0.4)}


def sieve2() -> None:
    """The Jelly Sieve around the level picked (0.15 / 0.4 is the game's and flies in final6)."""
    a = S.ads()["hot_plate_napalm"]
    run("sieve2", [B.fulljob(lab, a, s, {"exotics": {"exo_napalm_filter_2": {"mechanics": {"x_seep": seep, "x_seep_health": bare}}}})
                   for lab, (seep, bare) in SIEVE2.items() for s in SIX])
    sieve2_table()


def sieve2_table() -> None:
    d, f = load("sieve2"), load("final6")
    print(d.groupby("label")["threat"].agg(["mean", "min", "max", "count"]).round(1).to_string())
    t = f.groupby("ad")["threat"].mean().sort_values(ascending=False)
    print("the game's (0.15 / 0.4): %.1f; the best five: %s" % (t["hot_plate_napalm"], ", ".join("%s %.1f" % (k, v) for k, v in t.head(5).items())))


def bt_ad() -> None:
    """Bandolier Thermite's new kit bare (no mutations) at T4 and T5: the Showroom's lab figures."""
    a = S.ads()["bandolier_thermite"]
    run("bt_ad", [S.job("t5", a, s) for s in SIX] + [S.job("t4", a, s, tier=4) for s in SIX])
    d = load("bt_ad")
    print(d.groupby("label")["threat"].agg(["mean", "min", "max", "count"]).round(1).to_string())


def lab_all() -> None:
    """Every Showroom build bare (no mutations) at T4 and T5 on two seeds: the Showroom's lab figures under today's rules."""
    run("lab_all", [S.job("t5", a, s) for a in S.ads().values() for s in SEEDS] + [S.job("t4", a, s, tier=4) for a in S.ads().values() for s in SEEDS])
    lab_all_table()


def lab_all_table() -> None:
    d = load("lab_all")
    t = d.groupby(["ad", "label"])["threat"].mean().unstack()
    t["was t4"] = [S.ads()[a].get("lab", float("nan")) for a in t.index]
    t["was t5"] = [S.ads()[a].get("lab5", float("nan")) for a in t.index]
    print(t.round(1).to_string())
    print("means: T4 %.1f (was %.1f), T5 %.1f (was %.1f)" % (t["t4"].mean(), t["was t4"].mean(), t["t5"].mean(), t["was t5"].mean()))
    json.dump({a: {"lab": round(float(r["t4"]), 1), "lab5": round(float(r["t5"]), 1)} for a, r in t.iterrows()}, open(RESULTS / "bal0988_lab_all.json", "w"), indent=1)


def lab_lev() -> None:
    """The Health and Armor places' builds bare again, once the levelled growth is the game's (WorldDB): their lab figures."""
    ads = [a for a in S.ads().values() if _theme(a) in GROW]
    run("lab_lev", [S.job("t5", a, s) for a in ads for s in SEEDS] + [S.job("t4", a, s, tier=4) for a in ads for s in SEEDS])
    d = pd.concat([load("lab_all"), load("lab_lev")], ignore_index=True)
    d = d.drop_duplicates(subset=["ad", "label", "seed"], keep="last")
    t = d.groupby(["ad", "label"])["threat"].mean().unstack()
    old = load("lab_all").groupby(["ad", "label"])["threat"].mean().unstack()
    t["t4 before levelling"], t["t5 before levelling"] = old["t4"], old["t5"]
    print(t.round(1).to_string())
    print("means: T4 %.1f, T5 %.1f" % (t["t4"].mean(), t["t5"].mean()))
    json.dump({a: {"lab": round(float(r["t4"]), 1), "lab5": round(float(r["t5"]), 1)} for a, r in t.iterrows()}, open(RESULTS / "bal0988_lab_all.json", "w"), indent=1)


def report() -> None:
    for name, fn in (("full6", full6_table), ("look", look_table), ("muts", muts_table), ("tuned", tuned_table), ("landed", landed_table), ("six", six_table)):
        if (RESULTS / f"bal0988_{name}_runs.csv").exists():
            print(f"\n=== {name}")
            fn()


if __name__ == "__main__":
    {"full6": full6, "look": look, "muts": muts, "tuned": tuned, "report": report, "full6_table": full6_table, "look_table": look_table,
     "muts_table": muts_table, "tuned_table": tuned_table, "landed": landed, "landed_table": landed_table, "six": six, "six_table": six_table, "sieve": sieve, "sieve_table": sieve_table, "backfire": backfire, "backfire2": backfire2, "flash": flash, "frenzy": frenzy, "frenzy_table": frenzy_table,
     "crack2": crack2, "crack2_table": crack2_table, "bando_a": bando_a, "bando_b": bando_b, "bando_c": bando_c, "bando_d": bando_d,
     "backfire_table": lambda: after_table("backfire"), "flash_table": lambda: after_table("flash"),
     "final6": final6, "final6_table": final6_table, "grease": grease, "grease_table": grease_table, "level": level, "level_table": level_table,
     "sieve2": sieve2, "sieve2_table": sieve2_table, "bt_ad": bt_ad, "lab_all": lab_all, "lab_all_table": lab_all_table, "lab_lev": lab_lev}[sys.argv[1]]()
