"""v0.8.3 prep: a pool of 60 lab builds (four per set) to judge exotics and affixes on.

The fifteen Showroom builds gave Rad Syrup and Fryer Oil one home each, and some keystones, lanes,
maps and affixes none at all. This pool spreads them out: every set gets its old build plus three new
ones, each new one with a different signature fuel, so every fuel is the signature of 8 or 9 builds;
homes cover all sixteen maps; keystones, lanes, tank-mod lanes and affixes start from the archetype
and are then tuned in the lab, round by round, keeping only changes worth +0.3 threat or more.

    python3 tools/balance/pool_builds.py init                 # 60 starting specs -> results/pool_state.json
    python3 tools/balance/pool_builds.py round key   [fps]    # keystone (or none) and tank-mod lane
    python3 tools/balance/pool_builds.py round lanes [fps]    # every lane in every non-keystone slot
    python3 tools/balance/pool_builds.py round aff   [fps]    # each affix added / dropped, each behavior: keeps the best 3
    python3 tools/balance/pool_builds.py final                # 3 seeds at 60 fps -> results/pool_final.csv
    python3 tools/balance/pool_builds.py report

Every run is the usual lab run: T4 Malevolent parts at 90% rolls, stills and tanks 8, from threat 20
at the build's home until the pig dies, seeds 601 and 602 (paired: spawns are seeded).
"""
from __future__ import annotations

import copy
import json
import os
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
from labcore import content, job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
STATE = Path(os.environ["POOL_STATE"]) if os.environ.get("POOL_STATE") else RESULTS / "pool_state.json"   # v0.9.9: a variant pool
SEEDS = [601, 602]
FINAL_SEEDS = [601, 602, 603]
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
KEEP = 0.3                        # a change has to be worth this much (two seeds are about +-0.3)
SHORT = {"fuel_lard": "lard", "fuel_napalm": "napalm", "fuel_thermite": "thermite", "fuel_ion": "ion",
         "fuel_hooch": "hooch", "fuel_rad": "rad", "fuel_fryer": "fryer"}
FUEL = {v: k for k, v in SHORT.items()}

# each set's old build stays; three new signature fuels per set (8 or 9 builds per fuel in all)
NEW_SIGS = {
    "grease": ["fryer", "napalm", "hooch"],
    "deep_fryer": ["lard", "thermite", "rad"],
    "pit_boss": ["ion", "fryer", "napalm"],
    "tesla": ["thermite", "rad", "fryer"],
    "meltdown": ["ion", "napalm", "lard"],
    "steeple": ["rad", "hooch", "ion"],
    "foundry": ["hooch", "fryer", "rad"],
    "hellmouth": ["thermite", "napalm", "ion"],
    "boiler_room": ["lard", "rad", "fryer"],
    "glacier": ["ion", "thermite", "rad"],
    "thrift_shop": ["napalm", "rad", "hooch"],
    "slow_cooker": ["fryer", "lard", "ion"],
    "moonshine_run": ["lard", "napalm", "fryer"],
    "bandolier": ["ion", "napalm", "lard"],
    "cocktail_hour": ["thermite", "fryer", "hooch"],
}
MAPS = {"balanced": ["outskirts", "junk_bazaar", "drive_in", "food_court"],
        "armor": ["rust_flats", "scrap_mountain", "tank_graveyard", "smelter_pits"],
        "shield": ["glow_crater", "reactor_row", "neon_strip", "static_fields"],
        "health": ["sewer_delta", "flesh_farms", "fungal_bog", "bloat_marsh"]}
THEMES = {"thermite": ["armor"], "ion": ["shield"], "napalm": ["health", "balanced"], "fryer": ["health", "balanced"],
          "lard": ["balanced", "health"], "hooch": ["balanced", "armor"], "rad": ["balanced", "shield", "health"]}
SECOND = {"armor": ["thermite", "lard", "ion"], "shield": ["ion", "lard", "thermite"],
          "health": ["lard", "napalm", "thermite"], "balanced": ["lard", "thermite", "ion"]}
LANES = {
    "Brawler": dict(line="gusher", nozzle="bloom", chassis="rack", pump="booster", igniter="flash", filter="distiller", shroud="vent"),
    "Lancer": dict(line="capillary", nozzle="lance", chassis="rack", pump="accumulator", igniter="stoker", filter="distiller", shroud="heatsink"),
    "Furnace": dict(line="spool", nozzle="lance", chassis="rack", pump="booster", igniter="smoulder", filter="distiller", shroud="insulated"),
    "Miser": dict(line="capillary", nozzle="fan", chassis="rack", pump="siphon", igniter="smoulder", filter="mesh", shroud="heatsink"),
    "Juggler": dict(line="gusher", nozzle="fan", chassis="carousel", pump="accumulator", igniter="flash", filter="catalyst", shroud="heatsink"),
}
MOD = {"Brawler": "jerrycan", "Lancer": "primer", "Furnace": "jerrycan", "Miser": "drip", "Juggler": "drip"}
FUEL_COUNT = {"Brawler": 2, "Lancer": 2, "Furnace": 2, "Miser": 2, "Juggler": 3}
KEYS = {
    "Brawler": [("line", "blood_line"), ("pump", "afterburner"), ("nozzle", "backdraft_ring"), ("tankmod", "shoggoth_bladder")],
    "Lancer": [("shroud", "fever_grip"), ("chassis", "gatling_drum"), ("filter", "double_distill"), ("igniter", "flashpoint")],
    "Furnace": [("pump", "afterburner"), ("igniter", "flashpoint"), ("filter", "double_distill"), ("shroud", "fever_grip")],
    "Miser": [("filter", "double_distill"), ("shroud", "fever_grip"), None, ("tankmod", "shoggoth_bladder")],
    "Juggler": [("chassis", "gatling_drum"), ("tankmod", "shoggoth_bladder"), ("line", "blood_line"), None],
}
THEME_AFF = {"health": "greasy", "armor": "molten", "shield": "ionized", "balanced": "pressurized"}
ARCH_AFF = {"Brawler": "pressurized", "Lancer": "sticky", "Furnace": "cooled", "Miser": "sticky", "Juggler": "sticky"}
AFFIXES = ["potent", "greasy", "pressurized", "cooled", "sticky", "smooth", "boggy", "recycling", "molten", "ionized", "bulging"]
BEHAVIORS = ["chill", "spread", "toxic", "volatile"]
ALL_KEYS = sorted({k for ks in KEYS.values() for k in ks if k}, key=str)


# ------------------------------------------------------------------ specs
def mounts(spec: dict) -> int:
    key = spec.get("key")
    lane = spec["lanes"]["chassis"]
    if key and key[0] == "chassis":
        m = 3                                    # the Gatling Drum: a T4 chassis' three mounts
    else:
        m = {"saddle": 1, "rack": 4, "carousel": 3}[lane]
    if spec["set"] == "bandolier" and m > 1:     # its 2-piece bonus: +1 mount (up to 4)
        m = min(4, m + 1)
    return m


def fits(spec: dict) -> bool:
    return len(spec["fuels"]) <= mounts(spec)


def init() -> dict:
    sets = content()["sets"]
    builds = {}
    used_maps = {t: 0 for t in MAPS}
    theme_turn = {f: 0 for f in THEMES}
    for name, spec in B.BUILDS.items():                       # the fifteen Showroom builds, as they are
        s = copy.deepcopy(spec)
        s.update(origin="ad", sig=SHORT[s["fuels"][0]], key=list(s["key"]) if s.get("key") else None)
        builds[name] = s
        for t, maps in MAPS.items():
            if s["dest"] in maps:
                used_maps[t] += 1
    for set_id, sigs in NEW_SIGS.items():
        arch = sets[set_id]["build"]
        orig_key = next((tuple(s["key"]) if s["key"] else None for s in builds.values() if s["set"] == set_id and s["origin"] == "ad"), None)
        cands = [k for k in KEYS[arch] if k != orig_key] + ([orig_key] if orig_key in KEYS[arch] else [])
        for i, sig in enumerate(sigs):
            themes = THEMES[sig]
            theme = themes[theme_turn[sig] % len(themes)]
            theme_turn[sig] += 1
            dest = MAPS[theme][used_maps[theme] % 4]
            used_maps[theme] += 1
            n = FUEL_COUNT[arch] + (1 if set_id == "bandolier" else 0)
            fuels = [sig] + [f for f in SECOND[theme] if f != sig][: n - 1]
            lanes = dict(LANES[arch])
            key = cands[i % len(cands)]
            aff = ["potent", THEME_AFF[theme]]
            aff.append(ARCH_AFF[arch] if ARCH_AFF[arch] not in aff else "sticky")
            s = dict(arch=arch, set=set_id, dest=dest, fuels=[FUEL[f] for f in fuels], lanes=lanes,
                     key=list(key) if key else None, mod=MOD[arch], aff=aff, origin="new", sig=sig)
            if not fits(s):                                   # e.g. a Gatling Drum on four fuels
                s["fuels"] = s["fuels"][: mounts(s)]
            builds[f"{set_id}_{sig}"] = s
    state = {"builds": builds, "log": []}
    STATE.write_text(json.dumps(state, indent=1))
    return state


def load() -> dict:
    return json.loads(STATE.read_text())


def save(state: dict) -> None:
    STATE.write_text(json.dumps(state, indent=1))


def kit(spec: dict, behavior: str = "") -> dict:
    s = dict(spec)
    s["key"] = tuple(spec["key"]) if spec.get("key") else None
    beh = {}
    if behavior:
        slot = "nozzle" if not s["key"] or s["key"][0] != "nozzle" else "line"
        beh = {slot: behavior}
    old = dict(B.QAFFIXES)
    B.QAFFIXES[4] = max(3, len(s["aff"]))
    try:
        return B.build_kit(s, behaviors=beh)
    finally:
        B.QAFFIXES.clear()
        B.QAFFIXES.update(old)


def _job(tag, bid, variant, spec, seed, behavior=""):
    return job(f"{tag}_{bid}__{variant}_{seed}", kit(spec, behavior), seed, dest=spec["dest"], cap=CAP,
               start_threat=B.START_THREAT, upgrades={"workbench": 8}, tags={"build": bid, "variant": variant})


# ------------------------------------------------------------------ rounds
def variants(kind: str, spec: dict) -> list:
    """(name, spec, behavior) for one round."""
    out = []
    if kind == "key":
        have = tuple(spec["key"]) if spec.get("key") else None
        for k in dict.fromkeys(KEYS[spec["arch"]] + [None]):
            if k == have:
                continue
            s = copy.deepcopy(spec)
            s["key"] = list(k) if k else None
            if fits(s):
                out.append(("key_" + ("none" if k is None else k[1]), s, ""))
        for m in ("jerrycan", "drip", "primer"):
            if m != spec["mod"]:
                s = copy.deepcopy(spec)
                s["mod"] = m
                out.append(("mod_" + m, s, ""))
        return out
    if kind == "lanes":
        lanes_for = {}
        for k, a in content()["archetypes"].items():
            lanes_for.setdefault(a["slot"], []).append(k)
        kslot = spec["key"][0] if spec.get("key") else ""
        for slot in L.SLOTS:
            if slot == kslot:
                continue
            for lane in lanes_for[slot]:
                if lane == spec["lanes"][slot]:
                    continue
                s = copy.deepcopy(spec)
                s["lanes"][slot] = lane
                if fits(s):
                    out.append((f"lane_{slot}_{lane}", s, ""))
        return out
    if kind == "aff":
        for a in AFFIXES:
            s = copy.deepcopy(spec)
            if a in spec["aff"]:
                s["aff"] = [x for x in spec["aff"] if x != a]
                out.append(("drop_" + a, s, ""))
            else:
                s["aff"] = list(spec["aff"]) + [a]
                out.append(("add_" + a, s, ""))
        for b in BEHAVIORS:
            out.append(("beh_" + b, copy.deepcopy(spec), b))
        return out
    raise SystemExit("unknown round " + kind)


def run_round(kind: str, fps: str = "60") -> None:
    os.environ["LAB_FPS"] = fps
    L.FPS = fps
    state = load()
    tag = f"pool_{kind}{len(state['log'])}"
    jobs = []
    for bid, spec in state["builds"].items():
        for sd in SEEDS:
            jobs.append(_job(tag, bid, "base", spec, sd))
        for name, s, beh in variants(kind, spec):
            for sd in SEEDS:
                jobs.append(_job(tag, bid, name, s, sd, beh))
    print(f"{tag}: {len(jobs)} runs at {fps} fps")
    rows = run_jobs(jobs, tag)
    save_rows(rows, RESULTS / f"{tag}_runs.csv")
    g = _gains(tag)
    changes = {}
    for bid, spec in state["builds"].items():
        gb = g[g["build"] == bid]
        vs = {n: (s, beh) for n, s, beh in variants(kind, spec)}
        if kind == "key":
            pick = {}
            for pre in ("key_", "mod_"):
                c = gb[gb["variant"].str.startswith(pre)].sort_values("gain", ascending=False)
                if len(c) and c.iloc[0]["gain"] >= KEEP:
                    pick[pre] = c.iloc[0]["variant"]
            new = copy.deepcopy(spec)
            if "key_" in pick:
                new["key"] = vs[pick["key_"]][0]["key"]
            if "mod_" in pick:
                new["mod"] = vs[pick["mod_"]][0]["mod"]
            if fits(new) and new != spec:
                changes[bid] = (new, sorted(pick.values()))
        elif kind == "lanes":
            new = copy.deepcopy(spec)
            took = []
            for slot in L.SLOTS:
                c = gb[gb["variant"].str.startswith(f"lane_{slot}_")].sort_values("gain", ascending=False)
                if len(c) and c.iloc[0]["gain"] >= KEEP:
                    new["lanes"][slot] = vs[c.iloc[0]["variant"]][0]["lanes"][slot]
                    took.append(c.iloc[0]["variant"])
            if took and fits(new):
                best = gb[gb["variant"].isin(took)].sort_values("gain", ascending=False).iloc[0]["variant"]
                changes[bid] = (new, took, vs[best][0])
        elif kind == "aff":
            # each affix's worth to this build: kept ones by dropping them, the others by adding them
            worth = {}
            for a in AFFIXES:
                r = gb[gb["variant"] == ("drop_" if a in spec["aff"] else "add_") + a]
                if len(r):
                    worth[a] = float(-r.iloc[0]["gain"] if a in spec["aff"] else r.iloc[0]["gain"])
            best3 = sorted(worth, key=lambda a: -worth[a])[:3]
            # swap only where the newcomer beats the one it replaces by KEEP
            new_aff = list(spec["aff"])
            for a in best3:
                if a in new_aff:
                    continue
                weakest = min(new_aff, key=lambda x: worth.get(x, 0.0))
                if worth[a] - worth.get(weakest, 0.0) >= KEEP:
                    new_aff[new_aff.index(weakest)] = a
            if new_aff != spec["aff"]:
                new = copy.deepcopy(spec)
                new["aff"] = new_aff
                changes[bid] = (new, [f"{a}:{worth.get(a, 0):+.2f}" for a in new_aff])
    if kind == "lanes" and changes:
        # several lanes at once can clash: check the combination against the best single change
        vjobs = []
        for bid, (new, took, single) in changes.items():
            if len(took) > 1:
                for sd in SEEDS:
                    vjobs.append(_job(tag + "v", bid, "combo", new, sd))
        if vjobs:
            vrows = run_jobs(vjobs, tag + "v")
            save_rows(vrows, RESULTS / f"{tag}v_runs.csv")
            vd = pd.DataFrame(vrows)
            vd["threat"] = vd["threat"].astype(float)
            vd["build"] = vd["id"].str.replace(f"{tag}v_", "", regex=False).str.split("__").str[0]
            combo = vd.groupby("build")["threat"].mean()
            base = g.drop_duplicates("build").set_index("build")["base"]
            for bid in list(changes):
                new, took, single = changes[bid]
                if len(took) > 1:
                    gb = g[(g["build"] == bid) & g["variant"].isin(took)].sort_values("gain", ascending=False)
                    if combo[bid] < base[bid] + float(gb.iloc[0]["gain"]):
                        changes[bid] = (single, [gb.iloc[0]["variant"] + " (the combination did worse)"], single)
        changes = {bid: (c[0], c[1]) for bid, c in changes.items()}
    for bid, (new, why) in changes.items():
        state["builds"][bid] = new
    state["log"].append({"round": kind, "tag": tag, "fps": fps, "changed": {bid: why for bid, (_, why) in changes.items()}})
    save(state)
    print(f"{tag}: changed {len(changes)} builds")
    for bid, (_, why) in changes.items():
        print(f"  {bid}: {why}")


def _gains(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    base = d[d["variant"] == "base"].set_index(["build", "seed"])["threat"]
    d["gain"] = d.apply(lambda r: r["threat"] - base.get((r["build"], r["seed"]), float("nan")), axis=1)
    g = d.groupby(["build", "variant"]).agg(gain=("gain", "mean"), threat=("threat", "mean")).reset_index()
    g["base"] = g["build"].map(d[d["variant"] == "base"].groupby("build")["threat"].mean())
    return g


def final() -> None:
    os.environ["LAB_FPS"] = "60"
    L.FPS = "60"
    state = load()
    jobs = [_job("pool_final", bid, "base", spec, sd) for bid, spec in state["builds"].items() for sd in FINAL_SEEDS]
    rows = run_jobs(jobs, "pool_final")
    save_rows(rows, RESULTS / "pool_final_runs.csv")
    report()


def report() -> None:
    state = load()
    p = RESULTS / "pool_final_runs.csv"
    lab = {}
    if p.exists():
        d = pd.read_csv(p)
        d["build"] = d["id"].str.replace("pool_final_", "", regex=False).str.split("__").str[0]
        lab = d.groupby("build")["threat"].mean().round(2).to_dict()
    rows = []
    for bid, s in state["builds"].items():
        rows.append(dict(build=bid, origin=s["origin"], arch=s["arch"], set=s["set"], sig=s["sig"],
                         fuels="+".join(SHORT[f] for f in s["fuels"]), home=s["dest"],
                         key=(s["key"][1] if s.get("key") else "-"), mod=s["mod"],
                         lanes=" ".join(f"{k[:2]}:{v}" for k, v in s["lanes"].items()), aff="/".join(s["aff"]),
                         lab=lab.get(bid)))
    df = pd.DataFrame(rows)
    df.to_csv(RESULTS / "pool_builds.csv", index=False)
    with pd.option_context("display.width", 250, "display.max_colwidth", 80, "display.max_rows", 100):
        print(df.drop(columns=["lanes"]).to_string(index=False))
    print("\nby signature fuel:", df["sig"].value_counts().to_dict())
    print("keystones:", df["key"].value_counts().to_dict())
    print("homes:", df["home"].value_counts().to_dict())


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "report"
    if cmd == "init":
        st = init()
        report()
    elif cmd == "round":
        run_round(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "60")
    elif cmd == "final":
        final()
    else:
        report()
