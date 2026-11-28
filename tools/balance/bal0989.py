#!/usr/bin/env python3
"""v0.9.89: the three reports the Next Steps Survey asked for (D1 Oven Mitts, D2 Boiler Room Hooch, D4 the walls).
Nothing here changes the game: every candidate is a lab override, and a report waits for a yes.

  python3 tools/balance/bal0989.py om         Oven Mitts taken apart: its keystone, set, exotic and mutations, six seeds
  python3 tools/balance/bal0989.py om2        the levers found, at lower numbers
  python3 tools/balance/bal0989.py ks_a .. ks_d   the kit search for Boiler Room Hooch (as for Bandolier Thermite in v0.9.88)
  python3 tools/balance/bal0989.py walls      the 36 finished kits with one thing changed at a time: no bosses, bosses half
                                              the size, a bite every 3 s, every mutant half as tough
  python3 tools/balance/bal0989.py walls_table   how the flights ended (the last 30 seconds of each)
  python3 tools/balance/bal0989.py walls2        the same flights with no Infested mutators, and with each landing once
"""
from __future__ import annotations

import itertools
import sys

import pandas as pd

import bal0987 as B
import bal0988 as B8
import score0986 as S
from score0986 import L, RESULTS, SEEDS

SIX = B8.SIX


def run(name: str, jobs: list) -> pd.DataFrame:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"bal0989_{name}")
    d = pd.DataFrame(rows)
    d.drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"bal0989_{name}_runs.csv", index=False)
    return load(name)


def load(name: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"bal0989_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["ad"] = p[0], p[1]
    return d


def table(d: pd.DataFrame, by: list | str = "label") -> pd.DataFrame:
    t = d.groupby(by)["threat"].agg(["mean", "min", "max", "count"])
    with pd.option_context("display.width", 250, "display.max_rows", 300, "display.max_colwidth", 120):
        print(t.round(1).to_string())
    return t


# ------------------------------------------------------------------ D1: Oven Mitts taken apart
OM = ("oven_mitts_rad", "oven_mitts_lard")
# the mutations as they were in v0.9.87, and Feeding Frenzy as it was
OLD_BEH = {"opportunist": {"slowed_bonus": 0.3}, "overkill": {"overkill": 2.0}, "deadeye": {"deadeye": 4}, "pent_up": {"pent_up": 0.2, "pent_cap": 1.0},
           "volatile": {"explode_pct": 0.1, "explode_big": 0.005}, "steady": {"deadeye_pause": 12}, "primed": {"primer_units": 25, "primer_bonus": 0.6},
           "cull": {"shatter": 0.1}, "toxic": {"cloud_stacks": 4}, "anvil": {"anvil": 4}, "backfire": {"backfire": 12, "backfire_secs": 0.0}}
FF_OLD = {"keystones": {"feeding_frenzy": {"lines": [B8._line("cone_pct", 0.8)], "mechanics": {"near_pct": 0.0, "near_range": 0.0}}}, "rules": {"STREAK_HOLD": 2.0}}


def om() -> None:
    js = []
    for aid in OM:
        a = S.ads()[aid]
        for s in SIX:
            js.append(B.fulljob("om_now", a, s))
            js.append(B.fulljob("om_frenzy_as_it_was", a, s, FF_OLD))
            js.append(B.fulljob("om_plain_nozzle", a, s, key=False))
            js.append(B.fulljob("om_no_exotic", a, s, exo=False))
            for n in (0, 2, 3, 4):
                js.append(B.fulljob(f"om_set_{n}_pieces", a, s, set_n=n))
            js.append(S.job("om_no_mutations", a, s))
            js.append(B.fulljob("om_mutations_as_they_were", a, s, {"behaviors": OLD_BEH, "rules": {"LANDED_FULL": 0, "FLASH_KILLS": 0}}))
            js.append(B.fulljob("om_all_as_it_was", a, s, {"behaviors": OLD_BEH, "keystones": FF_OLD["keystones"],
                                                         "rules": {"LANDED_FULL": 0, "FLASH_KILLS": 0, "STREAK_HOLD": 2.0}}))
    run("om", js)
    om_table()


def om_table() -> None:
    d = load("om")
    t = d.groupby(["label", "ad"])["threat"].mean().unstack()
    t["both"] = t.mean(axis=1)
    t["against now"] = t["both"] - t.loc["om_now", "both"]
    with pd.option_context("display.width", 250):
        print(t.sort_values("both").round(1).to_string())
    print("picks:", {aid: B.picks()[aid] for aid in OM})
    print("sets:", {aid: d[d.ad == aid]["ns"].iloc[0] for aid in OM})


# The levers the first pass found: the set's third bonus (Cooked: a boss carrying 30 stacks misses three bites in five,
# and a cooked mutant does no damage at the truck, one every 3 s) and its five-piece effect (Hot Handle: a close
# volley hits double and stuns 0.3 s, 16.67% a T5 piece).
T5FX_DEF = {"far": {"mult": 2.0, "reach": 1.25}, "hot": {"when": "hot", "mult": 2.0, "stun": 0.3}, "low": {"mult": 2.0, "free": 1.0},
            "swap": {"mult": 2.0, "noheat": 1.0}, "cold": {"target": "cold", "mult": 2.0, "stun": 0.02}, "sear": {"target": "sear", "mult": 2.0, "stun": 0.7},
            "seam": {"target": "seam", "mult": 3.0, "stun": 0.3}, "plate": {"target": "plate", "mult": 2.0, "noheat": 1.0},
            "eureka": {"target": "eureka", "mult": 2.0, "noheat": 1.0}, "mitt": {"target": "close", "mult": 2.0, "stun": 0.3},
            "prime": {"target": "elite", "mult": 2.0}, "round": {"when": "round", "mult": 2.0, "noheat": 1.0}}
T5FX_KIND_CHANCE = {"far": 0.09, "hot": 0.1667, "low": 0.13, "swap": 0.12, "cold": 0.08, "sear": 0.1667, "seam": 0.1667, "plate": 0.06,
                    "eureka": 0.05, "mitt": 0.1667, "prime": 0.09, "round": 0.1667}


def _cooked(**m) -> dict:
    return {"sets": {"oven_mitts": {"3": {"mechanics": m}}}}


OM2 = {"om2_boss_misses_2_in_5": _cooked(om_boss=0.4), "om2_boss_misses_1_in_5": _cooked(om_boss=0.2), "om2_boss_never_misses": _cooked(om_boss=0.0),
       "om2_cooked_one_every_6_s": _cooked(om_cooked_cd=6.0),
       "om2_hot_handle_no_stun": {"rules": {"T5FX_DEF": dict(T5FX_DEF, mitt={"target": "close", "mult": 2.0})}},
       "om2_hot_handle_half_as_often": {"rules": {"T5FX_KIND_CHANCE": dict(T5FX_KIND_CHANCE, mitt=0.0833)}}}


def om2(only: str = "") -> None:
    js = []
    for aid in OM:
        a = S.ads()[aid]
        for s in SIX:
            for lab, ov in OM2.items():
                if not only or lab in only.split("+"):
                    js.append(B.fulljob(lab, a, s, ov))
    run("om2" + ("_" + only.replace("+", "_")[:40] if only else ""), js)
    om2_table()


def om2_table() -> None:
    import glob
    d = pd.concat([load("om")] + [load(f.split("bal0989_")[1].replace("_runs.csv", "")) for f in glob.glob(str(RESULTS / "bal0989_om2*_runs.csv"))], ignore_index=True)
    t = d.groupby(["label", "ad"])["threat"].mean().unstack()
    t["both"] = t.mean(axis=1)
    t["against now"] = t["both"] - t.loc["om_now", "both"]
    with pd.option_context("display.width", 250):
        print(t.sort_values("both").round(1).to_string())


# ------------------------------------------------------------------ D2: the kit search (a build's exotic, keystone, second fuel, lanes)
FUELS = ["lard", "napalm", "thermite", "ion", "hooch", "rad", "fryer"]


def _exotics(fuel: str) -> list:
    c = L.content()
    return sorted(x for x in c["exotics"] if x.startswith(f"exo_{fuel}_")) if "exotics" in c else [f"exo_{fuel}_{s}" for s in
        ("line_3", "nozzle_3", "chassis_3", "pump_2", "igniter_3", "filter_2", "shroud_1")]


def ks_variant(a: dict, fuel: str, exo: str = "", key: str = "", second: tuple = (), lanes: dict | None = None) -> tuple:
    """The ad with some of its choices changed, and a label that says which (no '|' and no ',' in it)."""
    a2 = dict(a)
    bits = []
    if exo:
        a2["upgrade"] = dict(a.get("upgrade") or {}, exotic=exo)
        bits.append("x=" + exo.replace(f"exo_{fuel}_", ""))
    if key:
        a2["key"] = [B8.KEY_SLOT[key], key]
        bits.append("k=" + key)
    if second:
        a2["fuels"] = [f"fuel_{fuel}"] + ["fuel_" + f for f in second]
        bits.append("f=" + "+".join(second))
    if lanes:
        a2["lanes"] = dict(a["lanes"], **lanes)
        bits.append("l=" + "+".join(f"{k}:{v}" for k, v in lanes.items()))
    return a2, ("ks;" + ";".join(bits)) if bits else "ks;now"


def _ks_parse(lab: str, fuel: str) -> dict:
    kw = {}
    for b in lab.split(";")[1:]:
        if b.startswith("x="):
            kw["exo"] = f"exo_{fuel}_" + b[2:]
        elif b.startswith("k="):
            kw["key"] = b[2:]
        elif b.startswith("f="):
            kw["second"] = tuple(b[2:].split("+"))
        elif b.startswith("l="):
            kw["lanes"] = dict(x.split(":") for x in b[2:].split("+"))
    return kw


def _ks_jobs(aid: str, fuel: str, variants: list, seeds: tuple) -> list:
    a = S.ads()[aid]
    js = []
    seen = set()
    for kw in variants:
        a2, lab = ks_variant(a, fuel, **kw)
        xs = (a2.get("upgrade") or {}).get("exotic", "").split("_")
        if len(xs) > 2 and xs[2] == (a2.get("key") or ["", ""])[0]:
            continue                      # the exotic and the keystone want the same slot
        if lab in seen:
            continue
        seen.add(lab)
        for s in seeds:
            js.append(B.fulljob(lab, a2, s))
    return js


def _ks_best(name: str, fuel: str, n: int) -> list:
    t = load(name).groupby("label")["threat"].mean().sort_values(ascending=False)
    return [_ks_parse(l, fuel) for l in t.index[:n]]


def ks_table(name: str) -> None:
    d = load(name)
    t = d.groupby("label")["threat"].agg(["mean", "min", "max", "count"]).sort_values("mean", ascending=False)
    with pd.option_context("display.width", 250, "display.max_rows", 200, "display.max_colwidth", 120):
        print(t.round(1).head(22).to_string())
        print("...", len(t), "kits; as it is:", t.loc["ks;now", "mean"].round(1) if "ks;now" in t.index else "not flown here")


KS = {"brh": ("boiler_room_hooch", "hooch")}


def ks_a(tag: str = "brh") -> None:
    """Every exotic of the build's fuel with every keystone (the fuels and lanes it has), two seeds."""
    aid, fuel = KS[tag]
    run(f"{tag}_a", _ks_jobs(aid, fuel, [{}] + [{"exo": x, "key": k} for x in _exotics(fuel) for k in B8.KEY_SLOT], SEEDS))
    ks_table(f"{tag}_a")


def ks_b(tag: str = "brh") -> None:
    """The three best of that with every other second fuel, and with a third fuel on top where it has the mounts, two seeds."""
    aid, fuel = KS[tag]
    others = [f for f in FUELS if f != fuel]
    n = len(S.ads()[aid]["fuels"]) - 1
    vs = []
    for kw in _ks_best(f"{tag}_a", fuel, 3):
        for combo in itertools.combinations(others, max(1, n)):
            vs.append(dict(kw, second=combo))
    run(f"{tag}_b", _ks_jobs(aid, fuel, vs, SEEDS))
    ks_table(f"{tag}_b")


def ks_c(tag: str = "brh") -> None:
    """The best of that with each slot's other lanes, one slot at a time, two seeds."""
    aid, fuel = KS[tag]
    a = S.ads()[aid]
    vs = []
    for kw in _ks_best(f"{tag}_b", fuel, 1):
        for slot, ls in B8.LANES.items():
            for l in ls:
                if l != a["lanes"][slot]:
                    vs.append(dict(kw, lanes={slot: l}))
    run(f"{tag}_c", _ks_jobs(aid, fuel, vs, SEEDS))
    ks_table(f"{tag}_c")


def ks_d(tag: str = "brh") -> None:
    """The kit as it is, the best found, and the best lanes of stage c taken together, on six seeds."""
    aid, fuel = KS[tag]
    best = _ks_best(f"{tag}_c", fuel, 2) + _ks_best(f"{tag}_b", fuel, 1)
    t = load(f"{tag}_c").groupby("label")["threat"].mean()
    base = _ks_best(f"{tag}_b", fuel, 1)[0]
    base_mean = load(f"{tag}_b").groupby("label")["threat"].mean().max()
    lanes = {}
    for lab, v in t.items():
        kw = _ks_parse(lab, fuel)
        (slot, lane), = kw.get("lanes", {"": ""}).items()
        if slot and v > base_mean + 0.3 and v > lanes.get(slot, ("", 0))[1]:
            lanes[slot] = (lane, v)
    if len(lanes) > 1:
        best.append(dict(base, lanes={k: v[0] for k, v in lanes.items()}))
    run(f"{tag}_d", _ks_jobs(aid, fuel, [{}] + best, SIX))
    ks_table(f"{tag}_d")


def ks_e(tag: str = "brh") -> None:
    """v0.9.90: the best kit found without its exotic, six seeds (the Showroom's figure for the build before the exotic)."""
    aid, fuel = KS[tag]
    a2, _lab = ks_variant(S.ads()[aid], fuel, **_ks_best(f"{tag}_d", fuel, 1)[0])
    run(f"{tag}_e", [B.fulljob("ks;best;no_exotic", a2, s, exo=False) for s in SIX])
    ks_table(f"{tag}_e")


# ------------------------------------------------------------------ D4: what stops a finished kit
WALLS = {"w_now": None,
         "w_no_bosses": {"rules": {"BOSS_FROM": 999.0}},
         "w_bosses_half_the_size": {"rules": {"BOSS_POOL_MULT": 7.0}},
         "w_a_bite_every_3_s": {"rules": {"BITE_EVERY": 3.0}},
         "w_every_mutant_half_as_tough": {"rules": {"MUTANT_POOL_MULT": 0.2}}}


# The Infested rule: a mutator a level past threat 21, each landing three times at the most (the last at threat 36).
# (MUTATOR_MAX 0 would mean no limit: to land none, the Infested line is put out of reach.)
WALLS2 = {"w2_no_mutators": {"rules": {"EndgameDB.INFESTED_FROM": 999}},
          "w2_each_mutator_once": {"rules": {"MUTATOR_MAX": 1}}}


def walls2() -> None:
    js = []
    for a in S.ads().values():
        for s in SEEDS:
            for lab, ov in WALLS2.items():
                js.append(B.fulljob(lab, a, s, ov))
    run("walls2", js)
    walls2_table()


def walls2_table() -> None:
    d = pd.concat([_wall(load("walls")), _wall(load("walls2"))])
    d = d[d.label.isin(["w_now"] + list(WALLS2))]
    def grp(a: str) -> str:
        if a.startswith("oven_mitts"):
            return "Oven Mitts (2)"
        if a in ("hot_plate_napalm", "freezer_napalm", "bandolier_napalm", "hellmouth_napalm"):
            return "four Napalm builds"
        return "the other 30"
    d["g"] = d["ad"].map(grp)
    with pd.option_context("display.width", 250):
        print(d.pivot_table(index="g", columns="label", values="threat", aggfunc="mean").round(1).to_string())
        print(d.groupby("label")[["threat", "mutators", "boss_up", "w_firing", "w_cooling", "w_alive", "w_at_truck", "w_kills", "w_hearts"]].mean().round(2).to_string())
        print(d.pivot_table(index="ad", columns="label", values="threat", aggfunc="mean").round(1).sort_values("w_now").to_string())


def walls() -> None:
    js = []
    for a in S.ads().values():
        for s in SEEDS:
            for lab, ov in WALLS.items():
                js.append(B.fulljob(lab, a, s, ov))
    run("walls", js)
    walls_table()


def _wall(d: pd.DataFrame) -> pd.DataFrame:
    """The lab's "wall" column and the last boss fight, as columns."""
    cols = ["w_secs", "w_firing", "w_dry", "w_cooling", "w_alive", "w_at_truck", "w_kills", "w_hearts", "w_boss"]
    w = d["wall"].fillna("").astype(str).str.split(":", expand=True)
    out = d.copy()
    for i, c in enumerate(cols):
        out[c] = pd.to_numeric(w[i], errors="coerce") if i in w.columns else float("nan")
    last = []
    for bf in d["boss_fights"].fillna("").astype(str):
        f = [x.split(":") for x in bf.split("|") if x]
        if not f:
            last.append((-1, -1.0, -1.0, 0, 0))
            continue
        v = f[-1]
        last.append((int(v[5]), float(v[0]), float(v[6]), len(f), sum(int(x[5]) for x in f)))
    out["boss_up"] = [x[0] == 0 for x in last]
    out["last_boss_at"] = [x[1] for x in last]
    out["boss_left"] = [x[2] for x in last]
    out["bosses_met"] = [x[3] for x in last]
    out["bosses_killed"] = [x[4] for x in last]
    return out


def walls_table() -> None:
    d = _wall(load("walls"))
    g = d.groupby("label")
    t = pd.DataFrame({"holds": g["threat"].mean(), "dies with a boss up": g["boss_up"].mean(), "bosses killed": g["bosses_killed"].mean(),
                      "firing": g["w_firing"].mean(), "dry": g["w_dry"].mean(), "cooling": g["w_cooling"].mean(),
                      "alive": g["w_alive"].mean(), "at the truck": g["w_at_truck"].mean(), "kills": g["w_kills"].mean(), "hearts lost": g["w_hearts"].mean()})
    t["against now"] = t["holds"] - t.loc["w_now", "holds"]
    with pd.option_context("display.width", 250):
        print(t.round(2).to_string())
    n = d[d.label == "w_now"]
    print("\nas it is, by how the run ended (the last 30 seconds):")
    print(n.groupby("boss_up")[["threat", "w_firing", "w_dry", "w_cooling", "w_alive", "w_at_truck", "w_kills", "w_hearts", "boss_left"]].mean().round(2).to_string())
    by = d.groupby(["ad", "label"])["threat"].mean().unstack()
    for c in by.columns:
        if c != "w_now":
            by[c] = by[c] - by["w_now"]
    with pd.option_context("display.width", 250, "display.max_rows", 100):
        print(by.sort_values("w_now").round(1).to_string())


if __name__ == "__main__":
    a = sys.argv[1]
    {"om": om, "om_table": om_table, "om2": om2, "om2_table": om2_table, "ks_a": ks_a, "ks_b": ks_b, "ks_c": ks_c, "ks_d": ks_d, "ks_e": ks_e, "walls": walls, "walls_table": walls_table, "walls2": walls2, "walls2_table": walls2_table,
     "ks_a_table": lambda: ks_table("brh_a"), "ks_b_table": lambda: ks_table("brh_b"), "ks_c_table": lambda: ks_table("brh_c"),
     "ks_d_table": lambda: ks_table("brh_d")}[a](*sys.argv[2:])
