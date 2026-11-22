#!/usr/bin/env python3
"""After v0.9.86: balance, the ten items of the Issues Survey's G3, measured before anything is changed.

The kits are the score's (tools/balance/score0986.py): all 36 Showroom builds finished (five set pieces, the keystone,
the exotic, T5, Malevolent, the half-step, temper +10), flown from threat 20 to the pig's death with bosses on. Every
candidate change is tried with the lab's "overrides": no game file is edited by this tool.

  python3 tools/balance/bal0987.py mutx        each weak mutation made three times as strong, worn alone on every build
  python3 tools/balance/bal0987.py anvil       Anvil with the Fixated it needs
  python3 tools/balance/bal0987.py bandolier   Bandolier's two builds with candidate set rules
  python3 tools/balance/bal0987.py saddle      the five Saddle Tank builds on a Rack and on a Carousel
  python3 tools/balance/bal0987.py tiers       plain kits tier by tier from threat 0, against the unlock lines
  python3 tools/balance/bal0987.py haul        every build flown from threat 10 and called home by the Shoggoth at 24: what the meat is worth
  python3 tools/balance/bal0987.py cracked     Cracked Open against the other Thermite exotics, on the same builds
  python3 tools/balance/bal0987.py stacks      (no flights) who places the stacks and what a tick is multiplied by
  python3 tools/balance/bal0987.py report      every table again from the saved flights
"""
from __future__ import annotations

import json
import sys

import pandas as pd

import score0986 as S
from score0986 import L, RESULTS, SEEDS

pd.set_option("display.width", 220)
pd.set_option("display.max_rows", 200)
SEEDS4 = (601, 602, 603, 604)


def picks() -> dict:
    return json.loads((RESULTS / "score0986_best_muts.json").read_text())


def run(name: str, jobs: list) -> pd.DataFrame:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"bal0987_{name}")
    d = pd.DataFrame(rows)
    d.drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"bal0987_{name}_runs.csv", index=False)
    return load(name)


def load(name: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"bal0987_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["ad"] = p[0], p[1]
    return d


def fulljob(label: str, a: dict, seed: int, ov: dict | None = None, **kw) -> dict:
    j = S.job(label, a, seed, muts=S.full_muts(a, picks()), **kw)
    if ov:
        j["overrides"] = ov
    return j


# ------------------------------------------------------------------ 3. the mutations worth little on finished builds
MUTX = {
    "backfire": {"backfire": 36},
    "primed": {"primer_bonus": 1.8},
    "steady": {"deadeye_pause": 36},
    "cull": {"shatter": 0.3},
    "deadeye": {"deadeye": 12},
    "pent_up": {"pent_up": 0.6, "pent_cap": 3.0},
    "volatile": {"explode_pct": 0.3, "explode_big": 0.015},
    "opportunist": {"slowed_bonus": 0.9},
    "toxic": {"cloud_stacks": 12},
    "overkill": {"overkill": 6.0},
    "dregs": {"dregs": 2.4},
}


def mutx() -> None:
    js = []
    for a in S.ads().values():
        slot = S.free_slots(a)[0]
        for m, ov in MUTX.items():
            for s in SEEDS:
                j = S.job("x3_" + m, a, s, muts={slot: m})
                j["overrides"] = {"behaviors": {m: ov}}
                js.append(j)
    run("mutx", js)
    mutx_table()


def mutx_table() -> pd.DataFrame:
    b = S.load("base").groupby(["ad", "seed"])["threat"].mean()
    one = S.load("muts")
    one["gain"] = [r.threat - b[(r.ad, r.seed)] for r in one.itertuples()]
    d = load("mutx")
    d["gain"] = [r.threat - b[(r.ad, r.seed)] for r in d.itertuples()]
    t = pd.DataFrame({"as it is": one.groupby("label")["gain"].mean()})
    x = d.groupby("label")["gain"].agg(["mean", "sem"])
    x.index = [i[3:] for i in x.index]
    t["three times as strong"] = x["mean"]
    t["either way"] = x["sem"]
    t["what was tripled"] = pd.Series({m: ", ".join(f"{k} {v}" for k, v in ov.items()) for m, ov in MUTX.items()})
    t = t.dropna(subset=["three times as strong"]).sort_values("three times as strong", ascending=False)
    print(t.round(2).to_string())
    return t


def anvil() -> None:
    js = []
    for a in S.ads().values():
        fs = S.free_slots(a)
        for s in SEEDS:
            js.append(S.job("fix_anvil", a, s, muts={fs[0]: "fixated", fs[1]: "anvil"}))
            j = S.job("fix_anvil3", a, s, muts={fs[0]: "fixated", fs[1]: "anvil"})
            j["overrides"] = {"behaviors": {"anvil": {"anvil": 12}}}
            js.append(j)
    run("anvil", js)
    anvil_table()


def anvil_table() -> None:
    one = S.load("muts")
    fx = one[one.label == "fixated"].groupby(["ad", "seed"])["threat"].mean()
    d = load("anvil")
    d["gain"] = [r.threat - fx[(r.ad, r.seed)] for r in d.itertuples()]
    print("Anvil beside Fixated, over Fixated alone:")
    print(d.groupby("label")["gain"].agg(["mean", "sem"]).round(2).to_string())


# ------------------------------------------------------------------ 1. Bandolier
BANDO = {
    "as_it_is": None,
    "swap_100": {"sets": {"bandolier": {"3": {"mechanics": {"swap_bonus": 1.0}}}}},
    "swap_200": {"sets": {"bandolier": {"3": {"mechanics": {"swap_bonus": 2.0}}}}},
    "swap_6s": {"sets": {"bandolier": {"3": {"mechanics": {"swap_bonus_seconds": 6.0}}}}},
    "swap_100_6s": {"sets": {"bandolier": {"3": {"mechanics": {"swap_bonus": 1.0, "swap_bonus_seconds": 6.0}}}}},
    "mix_15": {"sets": {"bandolier": {"4": {"mechanics": {"mix_bonus": 0.15}}}}},
    "mix_30": {"sets": {"bandolier": {"4": {"mechanics": {"mix_bonus": 0.3}}}}},
    "molotov": {"sets": {"bandolier": {"4": {"mechanics": {"molotov": 1.0}}}}},
    "cocktail_30": {"sets": {"bandolier": {"4": {"mechanics": {"swap_mix": 0.3}}}}},
    "cocktail_60": {"sets": {"bandolier": {"4": {"mechanics": {"swap_mix": 0.6}}}}},
    "rack_regen": {"sets": {"bandolier": {"2": {"mechanics": {"inactive_regen": 1.0}}}}},
}


def bandolier() -> None:
    js = []
    for a in S.ads().values():
        if a.get("set") != "bandolier":
            continue
        for lab, ov in BANDO.items():
            for s in SEEDS4:
                js.append(fulljob(lab, a, s, ov))
    run("bandolier", js)
    bandolier_table()


def bandolier_table() -> None:
    d = load("bandolier")
    t = d.pivot_table(index="label", columns="ad", values="threat", aggfunc="mean")
    t["both"] = t.mean(axis=1)
    t["over as it is"] = t["both"] - t.loc["as_it_is", "both"]
    print(t.sort_values("both", ascending=False).round(2).to_string())
    print("(the middle of the 36 finished builds: %.1f)" % S.load("full")["threat"].mean())


# ------------------------------------------------------------------ 5. the Saddle Tank builds
SADDLE5 = ["oven_mitts_lard", "oven_mitts_rad", "hellmouth_napalm", "nutcracker_ion", "deep_fryer_fryer"]


def saddle() -> None:
    js = []
    for a in S.ads().values():
        if a["lanes"]["chassis"] != "saddle":
            continue
        for ch in ("rack", "carousel"):
            a2 = dict(a)
            a2["lanes"] = dict(a["lanes"], chassis=ch)
            for s in SEEDS:
                js.append(fulljob(ch, a2, s))
    run("saddle", js)
    saddle_table()


def saddle_table() -> None:
    f = S.load("full").groupby("ad")["threat"].mean()
    d = load("saddle")
    t = d.pivot_table(index="ad", columns="label", values="threat", aggfunc="mean")
    t.insert(0, "saddle", f.reindex(t.index))
    t["best other"] = t[["rack", "carousel"]].max(axis=1) - t["saddle"]
    print(t.sort_values("best other", ascending=False).round(1).to_string())
    print("mean: saddle %.1f, rack %.1f, carousel %.1f" % (t.saddle.mean(), t.rack.mean(), t.carousel.mean()))


# ------------------------------------------------------------------ 7. the tier walls
def tiers() -> None:
    a = S.ads()["whole_hog_thermite"]
    kits = {"t1_mutated": (1, 2), "t2_mutated": (2, 2), "t3_mutated": (3, 2), "t3_infested": (3, 3), "t4_mutated": (4, 2), "t4_infested": (4, 3),
            "t4_malevolent": (4, 4), "t5_infested": (5, 3), "t5_malevolent": (5, 4)}
    js = []
    for lab, (tier, q) in kits.items():
        for s in SEEDS4:
            j = S.job(lab, a, s, tier=tier, q=q, plus=False, temper=0, set_n=0, key=False, exo=False)
            j["start_threat"] = 0.0
            js.append(j)
    run("tiers", js)
    tiers_table()


def tiers_table() -> None:
    d = load("tiers")
    t = d.groupby("label")["threat"].agg(["mean", "min", "max"])
    print(t.round(1).to_string())
    print("unlock lines: T2 at threat 6, T3 at 12, T4 at 16, T5 at 24; Infested from 21; the first boss at 20")


# ------------------------------------------------------------------ 2. Last Call: what the meat is worth
def haul() -> None:
    js = []
    for a in S.ads().values():
        for s in SEEDS:
            j = fulljob("haul", a, s)
            j["remote"] = True
            j["start_threat"] = 10.0
            j["truck_at"] = 24.0
            js.append(j)
    run("haul", js)
    haul_table()


def haul_table() -> None:
    d = load("haul")
    g = d.groupby("ad").agg(meat=("meat_value", "mean"), threat=("threat", "mean"), end=("end", lambda x: "|".join(sorted(set(x)))))
    g["set"] = [S.ads()[a]["set"] for a in g.index]
    g["first fuel"] = [S.ads()[a]["fuels"][0].replace("fuel_", "") for a in g.index]
    print(g.sort_values("meat", ascending=False).round(1).to_string())
    print("middle of the 36: %.0f" % g.meat.median())


# ------------------------------------------------------------------ 4. Cracked Open
THERMITE_EXO = {"exo_thermite_filter_2": "Cracked Open", "exo_thermite_nozzle_3": "Lance", "exo_thermite_shroud_1": "Tempered",
                "exo_thermite_igniter_3": "Spray", "exo_thermite_chassis_3": "Heat Sink"}
CRACK_NOW = {"x_crackstun": 2.0, "x_crackstun_stun": 2.0, "x_crackstun_r": 160.0, "x_crackstun_links": 4.0, "x_crackstun_boss": 0.15, "x_crackstun_at": 0.5}      # (an override replaces the lot)
CRACK = {
    "cracked": None,
    "cracked_400": {"exotics": {"exo_thermite_filter_2": {"mechanics": dict(CRACK_NOW, x_crackstun=4.0)}}},
    "cracked_boss": {"exotics": {"exo_thermite_filter_2": {"mechanics": dict(CRACK_NOW, x_crackstun_bossopen=1.0)}}},
    "cracked_all": {"exotics": {"exo_thermite_filter_2": {"mechanics": dict(CRACK_NOW, x_crackstun_all=1.0)}}},
}


def cracked() -> None:
    js = []
    for a in S.ads().values():
        if a["fuels"][0] != "fuel_thermite":
            continue
        kslot = (a.get("key") or ("", ""))[0]
        for xid, name in THERMITE_EXO.items():
            if xid.split("_")[2] == kslot:
                continue
            a2 = dict(a)
            a2["upgrade"] = dict(a.get("upgrade") or {}, exotic=xid)
            for lab, ov in (CRACK.items() if xid == "exo_thermite_filter_2" else [(name.lower().replace(" ", "_"), None)]):
                for s in SEEDS:
                    js.append(fulljob(lab, a2, s, ov))
    run("cracked", js)
    cracked_table()


def cracked_table() -> None:
    d = load("cracked")
    t = d.pivot_table(index="ad", columns="label", values="threat", aggfunc="mean")
    t.loc["mean"] = t.mean()
    print(t.round(1).to_string())


# ------------------------------------------------------------------ 8. stacks: who places them, and what multiplies a tick
def stacks() -> None:
    d = S.load("full")
    rows = []
    for r in d.itertuples():
        kv = {}
        for part in str(r.dmg_src).split("|"):
            if "=" in part:
                k, v = part.split("=")
                kv[k] = float(v)
        burn = kv.get("burn", 0.0)
        tot = float(r.dmg) or 1.0
        placed = {k[5:]: v for k, v in kv.items() if k.startswith("burn:")}
        ps = sum(placed.values()) or 1.0
        rows.append({"ad": r.ad, "threat": r.threat, "stacks share": burn / tot,
                     "tick x": kv.get("tick_final", 0.0) / kv["tick_base"] if kv.get("tick_base") else float("nan"),
                     "flash x": kv.get("flash_final", 0.0) / kv["flash_base"] if kv.get("flash_base") else float("nan"),
                     **{"by " + k: v / ps for k, v in placed.items()}})
    t = pd.DataFrame(rows).groupby("ad").mean().fillna(0.0)
    print(t.sort_values("stacks share", ascending=False).round(2).to_string())
    st = t[t["stacks share"] > 0.5]
    print("\n%d builds deal over half their damage with stacks. A tick's multiplier: under x1.05 on %d of them, x1.05 to x2 on %d, over x2 on %d."
          % (len(st), (st["tick x"] < 1.05).sum(), ((st["tick x"] >= 1.05) & (st["tick x"] < 2)).sum(), (st["tick x"] >= 2).sum()))
    for c in [c for c in t.columns if c.startswith("by ")]:
        print("  %s: over a tenth of the stacks on %d builds (most: %s, %.0f%%)" % (c, (st[c] > 0.1).sum(), st[c].idxmax(), 100 * st[c].max()))
    fl = t[t["flash x"] > 0]
    print("%d builds use Flashpoint: a volley's multiplier x%.1f to x%.1f" % (len(fl), fl["flash x"].min(), fl["flash x"].max()))
    print("threat held: stack builds %.1f, the rest %.1f" % (st.threat.mean(), t[t["stacks share"] <= 0.5].threat.mean()))


# ------------------------------------------------------------------ more seeds: how much of a build's figure is the draw
MORE = (603, 604, 605, 606)


def seeds() -> None:
    """The finished kits on four more seeds. A seed fixes which mutators land when and which mutant each boss is, for
    every build alike; the score's flights had two."""
    run("seeds", [fulljob("full", a, s) for a in S.ads().values() for s in MORE])
    seeds_table()


def _bosses(d: pd.DataFrame) -> pd.DataFrame:
    rows = []
    for r in d.itertuples():
        for f in str(r.boss_fights).split("|"):
            x = f.split(":")
            if len(x) >= 7:
                rows.append({"ad": r.ad, "dest": r.dest, "seed": r.seed, "at": float(x[0]), "pools": float(x[1]), "won": int(x[5]), "left": float(x[6])})
    return pd.DataFrame(rows)


def seeds_table() -> None:
    import numpy as np
    d = pd.concat([S.load("full"), load("seeds")], ignore_index=True)
    t = d.pivot_table(index="ad", columns="seed", values="threat", aggfunc="mean")
    t["two seeds"] = t[[601, 602]].mean(axis=1)
    t["six seeds"] = t[[601, 602, 603, 604, 605, 606]].mean(axis=1)
    t["low"] = t[[601, 602, 603, 604, 605, 606]].min(axis=1)
    t["high"] = t[[601, 602, 603, 604, 605, 606]].max(axis=1)
    t["dest"] = [S.ads()[a]["dest"] for a in t.index]
    print(t.sort_values("six seeds").round(1).to_string())
    print("one build over six seeds: %.1f levels from its lowest to its highest, on average; builds' six-seed means run from %.1f to %.1f"
          % ((t.high - t.low).mean(), t["six seeds"].min(), t["six seeds"].max()))
    b = _bosses(d)
    b["lg"] = np.log10(b.pools)
    print("\nA boss's pools (log10), by the threat it came at and the seed:")
    print(b.pivot_table(index="at", columns="seed", values="lg", aggfunc="mean").round(2).to_string())
    print("\nThe boss at 25: pools from %.3g to %.3g; killed in %.0f%% of fights" % (b[b["at"] == 25].pools.min(), b[b["at"] == 25].pools.max(), 100 * b[b["at"] == 25].won.mean()))
    th = {dd: None for dd in set(d.dest)}
    print(b[b["at"] == 25].pivot_table(index="dest", columns="seed", values="lg", aggfunc="mean").round(2).to_string())


# ------------------------------------------------------------------ even bosses, capped mutators (lab knobs, off in the game)
EVEN = {"even": {"rules": {"BOSS_EVEN": 1}}, "even_cap3": {"rules": {"BOSS_EVEN": 1, "MUTATOR_MAX": 3}}, "cap3": {"rules": {"MUTATOR_MAX": 3}}}
EVEN_SEEDS = (601, 602, 603, 604)


def even() -> None:
    """The finished kits with a boss the same size whatever mutant it is drawn as, and with each mutator landing at
    most three times: what the draw does to where a kit stops, and what is left when it is taken out."""
    run("even", [fulljob(lab, a, s, ov) for a in S.ads().values() for s in EVEN_SEEDS for lab, ov in EVEN.items()])
    even_table()


def even_table() -> None:
    import numpy as np
    now = pd.concat([S.load("full"), load("seeds")], ignore_index=True)
    now = now[now.seed.isin(EVEN_SEEDS)].copy()
    now["label"] = "as it is"
    d = pd.concat([now, load("even")], ignore_index=True)
    m = d.pivot_table(index="ad", columns="label", values="threat", aggfunc="mean")
    sd = d.pivot_table(index="ad", columns="label", values="threat", aggfunc=lambda x: x.max() - x.min())
    m["dest"] = [S.ads()[a]["dest"] for a in m.index]
    print(m.sort_values("as it is").round(1).to_string())
    print("\nmean of the 36:  " + ", ".join("%s %.1f" % (c, m[c].mean()) for c in m.columns if c != "dest"))
    print("lowest build:    " + ", ".join("%s %.1f" % (c, m[c].min()) for c in m.columns if c != "dest"))
    print("highest build:   " + ", ".join("%s %.1f" % (c, m[c].max()) for c in m.columns if c != "dest"))
    print("one build, lowest seed to highest (mean over builds): " + ", ".join("%s %.1f" % (c, sd[c].mean()) for c in sd.columns))
    for lab in sorted(set(d.label)):
        b = _bosses(d[d.label == lab])
        print("%s: " % lab + "; ".join("boss at %d: %.3g to %.3g (x%.0f), killed %.0f%%" % (at, g.pools.min(), g.pools.max(), g.pools.max() / g.pools.min(), 100 * g.won.mean())
                                      for at, g in b[b.pools > 0].groupby("at") if len(g) >= 8))


def report() -> None:
    for name, fn in (("mutx", mutx_table), ("anvil", anvil_table), ("bandolier", bandolier_table), ("saddle", saddle_table), ("tiers", tiers_table),
                     ("haul", haul_table), ("cracked", cracked_table)):
        if (RESULTS / f"bal0987_{name}_runs.csv").exists():
            print(f"\n=== {name}")
            fn()
    print("\n=== stacks")
    stacks()


if __name__ == "__main__":
    {"mutx": mutx, "anvil": anvil, "bandolier": bandolier, "saddle": saddle, "tiers": tiers, "haul": haul, "cracked": cracked,
     "stacks": stacks, "seeds": seeds, "seeds_table": seeds_table, "even": even, "even_table": even_table, "report": report}[sys.argv[1]]()
