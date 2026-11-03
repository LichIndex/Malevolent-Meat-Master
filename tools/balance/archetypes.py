"""v0.4 balance lab: archetype lanes, keystones and the endgame farm.

    python3 tools/balance/archetypes.py lanes        # each lane / keystone swapped into an endgame kit, run to death
    python3 tools/balance/archetypes.py farm         # Infested runs with a farming build: loot per run and per hour
    python3 tools/balance/archetypes.py report       # tables from the saved CSVs

lanes: the reference is an all-T4 Tuned kit on the first lane of every slot
(Gusher, Lance, Rack, Booster, Smoulder, Distiller, Heatsink, Jerrycan), two
tanks (Rendered Lard + Thermite Slurry), started at threat 12 and played until
the pig dies. Each variant swaps ONE slot to another lane (or a keystone), so
the threat it reaches compares straight against the reference. ~2.95 threat
levels = twice the damage (BALANCE_REPORT.md), so a lane within +-1.5 levels
of the reference is a fair trade. The bite test reads the same rows: a lane's
drawback should show up in uptime, time spent cooling or time dry.

farm: an Infested-ready build (T4 Mutated, good affixes, Workbench maxed)
started at threat 24, so the run is Infested from level 26 on. It reports
run length, salvage per run, quality mix, Mutagen and keystones, which
farm_model() turns into "runs until the optimal build".
"""
from __future__ import annotations

import math
import random
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
from labcore import SLOTS, build, content, item, job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
THREAT_INTERVAL = 30.0
START = 12.0
SEEDS = [301, 302, 303]
REF_LANES = {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder",
             "filter": "distiller", "shroud": "heatsink", "tankmod": "jerrycan"}
FUELS = ["fuel_lard", "fuel_thermite"]
STILLS = {"fuel_lard": [6, 4, []], "fuel_thermite": [6, 4, []]}


def lane_part(lane: str, tier: int = 4) -> str:
    a = content()["archetypes"][lane]
    return f"{a['slot']}_{lane}_t{tier}"


def kit(swap: dict | None = None, quality=2, affixes=None, behaviors=None, tankmod=None, fuels=None) -> dict:
    """The reference endgame kit; swap: slot -> part id."""
    swap = swap or {}
    parts = {}
    for slot in SLOTS:
        base = swap.get(slot, lane_part(REF_LANES[slot]))
        parts[slot] = item(base, quality, (affixes or {}).get(slot, []), (behaviors or {}).get(slot, ""))
    mod = tankmod or lane_part(REF_LANES["tankmod"])
    tanks = [(f, item(mod, quality, (affixes or {}).get("tankmod", []))) for f in (fuels or FUELS)]
    stills = {f: [6, 4, []] for f in (fuels or FUELS)}
    return build(parts, tanks, stills, armor="armor_fridge")


def lanes_jobs() -> list:
    c = content()
    variants = {"reference": {}}
    for lane, a in c["archetypes"].items():
        if REF_LANES[a["slot"]] == lane:
            continue
        variants[f"lane_{lane}"] = {a["slot"]: lane_part(lane)}
    for kid, k in c["keystones"].items():
        variants[f"key_{kid}"] = {k["slot"]: "key_" + kid}
    jobs = []
    for name, swap in variants.items():
        tankmod = None
        sw = dict(swap)
        if "tankmod" in sw:
            tankmod = sw.pop("tankmod")
        b = kit(sw, tankmod=tankmod)
        slot = next(iter(swap), "")
        for seed in SEEDS:
            jobs.append(job(f"{name}_{seed}", b, seed, dest="outskirts", cap=START * THREAT_INTERVAL + 1800.0,
                            start_threat=START, upgrades={"workbench": 5},
                            tags={"variant": name, "slot": slot}))
    return jobs


def farm_jobs() -> list:
    """A strong farming build: Mutated T4 parts with two good affixes each, Workbench maxed."""
    aff = {"line": [["sticky", 0.3], ["bulging", 0.25]], "filter": [["sticky", 0.3], ["molten", 0.3]],
           "igniter": [["sticky", 0.3], ["kindling", 0.3]], "nozzle": [["sticky", 0.3]], "pump": [["sticky", 0.3]],
           "chassis": [["bulging", 0.25]], "shroud": [["cooled", -0.18]], "tankmod": [["bulging", 0.25]]}
    c = content()
    aff = {s: [a for a in v if a[0] in c["affixes"]] for s, v in aff.items()}
    b = kit({}, quality=3, affixes=aff, fuels=["fuel_lard", "fuel_thermite", "fuel_ion"])
    jobs = []
    # call the truck at threat 29 or 32 (the extraction countdown still has to be survived);
    # "deep" plays to death to show how far the build can go
    for push in (29, 32, 0):
        for seed in [401, 402, 403]:
            name = f"farm_{push or 'deep'}"
            jobs.append(job(f"{name}_{seed}", b, seed, dest="outskirts", cap=24 * THREAT_INTERVAL + 2400.0,
                            extract_at=push * THREAT_INTERVAL if push else 0.0,
                            start_threat=24.0, upgrades={"workbench": 5}, tags={"variant": name}))
    return jobs


# ======================================================================= tuning sweep
def L(stat, amount, benefit=True, step=0.0):
    return {"stat": stat, "amount": amount, "step": step, "benefit": benefit}


# name -> (swap {slot: part}, overrides, fuels)
TUNE = {
    "reference": ({}, {}, None),
    "lance_115_b25": ({}, {"archetypes": {"lance": {"primary_mult": 1.15}}}, None),
    "lance_115_b15": ({}, {"archetypes": {"lance": {"primary_mult": 1.15, "lines": [L("burn_pct", 0.15), L("cone_pct", -0.6, False)]}}}, None),
    "fan_100_c50_p15": ({"nozzle": "nozzle_fan_t4"}, {"archetypes": {"fan": {"primary_mult": 1.0, "lines": [L("cone_pct", 0.5), L("potency_pct", 0.15)]}}}, None),
    "fan_110_c40": ({"nozzle": "nozzle_fan_t4"}, {"archetypes": {"fan": {"primary_mult": 1.1, "lines": [L("cone_pct", 0.4)]}}}, None),
    "bloom_095_n100": ({"nozzle": "nozzle_bloom_t4"}, {"archetypes": {"bloom": {"primary_mult": 0.95, "mechanics": {"near_pct": 1.0, "near_range": 240.0}}}}, None),
    "bloom_100_n120": ({"nozzle": "nozzle_bloom_t4"}, {"archetypes": {"bloom": {"primary_mult": 1.0, "mechanics": {"near_pct": 1.2, "near_range": 260.0}}}}, None),
    "ring_300_p50": ({"nozzle": "key_backdraft_ring"}, {"keystones": {"backdraft_ring": {"lines": [L("heat_pct", 0.25, False), L("potency_pct", 0.5, False)], "mechanics": {"ring_radius": 300.0}}}}, None),
    "ring_400": ({"nozzle": "key_backdraft_ring"}, {"keystones": {"backdraft_ring": {"lines": [L("heat_pct", 0.3, False)], "mechanics": {"ring_radius": 400.0}}}}, None),
    "gatling_noheat": ({"chassis": "key_gatling_drum"}, {"keystones": {"gatling_drum": {"lines": []}}}, None),
    "single_thermite": ({}, {}, ["fuel_thermite"]),
    "saddle_thermite": ({"chassis": "chassis_saddle_t4"}, {}, ["fuel_thermite"]),
    "single_lard": ({}, {}, ["fuel_lard"]),
    "flash_p50": ({"igniter": "igniter_flash_t4"}, {"archetypes": {"flash": {"lines": [L("potency_pct", 0.5), L("burn_pct", -0.3, False)]}}}, None),
    "mesh_f30": ({"filter": "filter_mesh_t4"}, {"archetypes": {"mesh": {"mechanics": {"free_unit": 0.3}}}}, None),
    "catalyst_b45": ({"filter": "filter_catalyst_t4"}, {"archetypes": {"catalyst": {"lines": [L("breaker_pct", 0.45), L("mult_health_pct", -0.15, False)]}}}, None),
    "distill_p130": ({"filter": "key_double_distill"}, {"keystones": {"double_distill": {"lines": [L("potency_pct", 1.3, False), L("heat_pct", 0.3, False)]}}}, None),
}


LANCE_B = {"lance": {"primary_mult": 1.15, "lines": [L("burn_pct", 0.15), L("cone_pct", -0.6, False)]}}


def _merge(base: dict, ov: dict) -> dict:
    out = {k: dict(v) for k, v in base.items()}
    for tbl, entries in ov.items():
        out.setdefault(tbl, {})
        for k, v in entries.items():
            out[tbl][k] = v
    return out


NEW_NOZZLES = dict(LANCE_B, fan={"primary_mult": 1.1, "lines": [L("cone_pct", 0.4), L("potency_pct", 0.15)]},
                   bloom={"primary_mult": 1.05, "mechanics": {"near_pct": 1.2, "near_range": 260.0}})
SADDLE_C = {"saddle": {"lines": [L("capacity_pct", 1.0), L("regen_pct", 1.0)]}}

# round b: every variant on top of the new Lance (range x1.15, +15% burn)
TUNE_B = {name: (swap, _merge({"archetypes": LANCE_B}, ov), fuels) for name, (swap, ov, fuels) in {
    "ref_b": ({}, {}, None),
    "fan_110_c40_p15": ({"nozzle": "nozzle_fan_t4"}, {"archetypes": {"fan": {"primary_mult": 1.1, "lines": [L("cone_pct", 0.4), L("potency_pct", 0.15)]}}}, None),
    "fan_115_c40": ({"nozzle": "nozzle_fan_t4"}, {"archetypes": {"fan": {"primary_mult": 1.15, "lines": [L("cone_pct", 0.4)]}}}, None),
    "bloom_105_n120": ({"nozzle": "nozzle_bloom_t4"}, {"archetypes": {"bloom": {"primary_mult": 1.05, "mechanics": {"near_pct": 1.2, "near_range": 260.0}}}}, None),
    "ring_460_h30": ({"nozzle": "key_backdraft_ring"}, {"keystones": {"backdraft_ring": {"lines": [L("heat_pct", 0.3, False)], "mechanics": {"ring_radius": 460.0}}}}, None),
    "gatling_v2": ({"chassis": "key_gatling_drum"}, {"keystones": {"gatling_drum": {"lines": []}}}, None),
    "saddle_lard_f10": ({"chassis": "chassis_saddle_t4"}, {"archetypes": {"saddle": {"mechanics": {"pool_floor": 1.0}}}}, ["fuel_lard"]),
    "saddle_lard_f08": ({"chassis": "chassis_saddle_t4"}, {"archetypes": {"saddle": {"mechanics": {"pool_floor": 0.8}}}}, ["fuel_lard"]),
    "saddle_hooch": ({"chassis": "chassis_saddle_t4"}, {}, ["fuel_hooch"]),
    "single_hooch": ({}, {}, ["fuel_hooch"]),
    "catalyst_075_b35": ({"filter": "filter_catalyst_t4"}, {"archetypes": {"catalyst": {"primary_mult": 0.75, "lines": [L("breaker_pct", 0.35), L("mult_health_pct", -0.15, False)]}}}, None),
    "flash_p50": ({"igniter": "igniter_flash_t4"}, {"archetypes": {"flash": {"lines": [L("potency_pct", 0.5), L("burn_pct", -0.3, False)]}}}, None),
}.items()}


TUNE_C = {name: (swap, _merge({"archetypes": NEW_NOZZLES}, ov), fuels) for name, (swap, ov, fuels) in {
    "ref_c": ({}, {}, None),
    "saddle_c100_lard": ({"chassis": "chassis_saddle_t4"}, {"archetypes": SADDLE_C}, ["fuel_lard"]),
    "saddle_c100_thermite": ({"chassis": "chassis_saddle_t4"}, {"archetypes": SADDLE_C}, ["fuel_thermite"]),
    "saddle_c150_lard": ({"chassis": "chassis_saddle_t4"}, {"archetypes": {"saddle": {"lines": [L("capacity_pct", 1.5), L("regen_pct", 1.5)]}}}, ["fuel_lard"]),
    "gatling_v3": ({"chassis": "key_gatling_drum"}, {"keystones": {"gatling_drum": {"lines": []}}}, None),
    "gatling_v3_h30": ({"chassis": "key_gatling_drum"}, {"keystones": {"gatling_drum": {"lines": [L("heat_pct", 0.3, False)]}}}, None),
    "ring_520_h20": ({"nozzle": "key_backdraft_ring"}, {"keystones": {"backdraft_ring": {"lines": [L("heat_pct", 0.2, False)], "mechanics": {"ring_radius": 520.0}}}}, None),
}.items()}


TUNE_D = {name: (swap, _merge({"archetypes": NEW_NOZZLES}, ov), fuels) for name, (swap, ov, fuels) in {
    "gatling_v3_h60": ({"chassis": "key_gatling_drum"}, {"keystones": {"gatling_drum": {"lines": [L("heat_pct", 0.6, False)]}}}, None),
    "gatling_v3_h100": ({"chassis": "key_gatling_drum"}, {"keystones": {"gatling_drum": {"lines": [L("heat_pct", 1.0, False)]}}}, None),
    "saddle_c150_f08": ({"chassis": "chassis_saddle_t4"}, {"archetypes": {"saddle": {"lines": [L("capacity_pct", 1.5), L("regen_pct", 1.5)], "mechanics": {"pool_floor": 0.8}}}}, ["fuel_lard"]),
    "saddle_c150_f10": ({"chassis": "chassis_saddle_t4"}, {"archetypes": {"saddle": {"lines": [L("capacity_pct", 1.5), L("regen_pct", 1.5)], "mechanics": {"pool_floor": 1.0}}}}, ["fuel_lard"]),
    "ring_560_h20": ({"nozzle": "key_backdraft_ring"}, {"keystones": {"backdraft_ring": {"lines": [L("heat_pct", 0.2, False)], "mechanics": {"ring_radius": 560.0}}}}, None),
    "ring_600_h30": ({"nozzle": "key_backdraft_ring"}, {"keystones": {"backdraft_ring": {"lines": [L("heat_pct", 0.3, False)], "mechanics": {"ring_radius": 600.0}}}}, None),
}.items()}


TUNE_E = {name: (swap, _merge({"archetypes": NEW_NOZZLES}, ov), fuels) for name, (swap, ov, fuels) in {
    "saddle_c200_lard": ({"chassis": "chassis_saddle_t4"}, {"archetypes": {"saddle": {"lines": [L("capacity_pct", 2.0), L("regen_pct", 2.0)]}}}, ["fuel_lard"]),
    "saddle_c250_lard": ({"chassis": "chassis_saddle_t4"}, {"archetypes": {"saddle": {"lines": [L("capacity_pct", 2.5), L("regen_pct", 2.5)]}}}, ["fuel_lard"]),
    "saddle_c200_thermite": ({"chassis": "chassis_saddle_t4"}, {"archetypes": {"saddle": {"lines": [L("capacity_pct", 2.0), L("regen_pct", 2.0)]}}}, ["fuel_thermite"]),
    "saddle_c200_hooch": ({"chassis": "chassis_saddle_t4"}, {"archetypes": {"saddle": {"lines": [L("capacity_pct", 2.0), L("regen_pct", 2.0)]}}}, ["fuel_hooch"]),
}.items()}


def tune_jobs(names=None, seeds=SEEDS, table=None) -> list:
    jobs = []
    for name, (swap, ov, fuels) in (table or TUNE).items():
        if names and name not in names:
            continue
        b = kit(dict(swap), fuels=fuels)
        for seed in seeds:
            j = job(f"{name}_{seed}", b, seed, dest="outskirts", cap=START * THREAT_INTERVAL + 1800.0,
                    start_threat=START, upgrades={"workbench": 5}, tags={"variant": name})
            if ov:
                j["overrides"] = ov
            jobs.append(j)
    return jobs


def tune_report(path) -> None:
    d = pd.read_csv(path)
    g = d.groupby("variant").agg(threat=("threat", "mean"), lo=("threat", "min"), hi=("threat", "max"),
                                 uptime=("uptime", "mean"), cooling=("cooling", "mean"), fuels=("fuels", "first"))
    print(g.round(2).sort_values("threat").to_string())


# ======================================================================= farm model
def farm_model(rows: pd.DataFrame, trials=4000, target_q=3, malevolent_slots=3, seed=7) -> dict:
    """Monte Carlo: Infested runs until every gun slot + one tank mod has its target
    lane at T4 and quality >= target_q, with `malevolent_slots` of them Malevolent.
    Drop counts and the quality mix come from the farm rows."""
    rng = random.Random(seed)
    per_run = rows["sal_t4"].mean()            # only T4 drops count toward the endgame build
    q = [0, 0, 0, 0, 0]
    for s in rows["sal_q"]:
        for i, v in enumerate(str(s).split("|")):
            q[i] += int(v)
    tot = sum(q) or 1
    qp = [v / tot for v in q]
    slots = SLOTS + ["tankmod"]
    feat_w = 4.0
    results = []
    for _ in range(trials):
        have = {s: -1 for s in slots}
        runs = 0
        featured = None
        while True:
            runs += 1
            # the player picks the featured slot (60 Shards) for the slot they still need most
            need = [s for s in slots if have[s] < target_q]
            featured = need[0] if need else None
            n = max(1, int(round(rng.gauss(per_run, per_run * 0.2))))
            for _ in range(n):
                w = [feat_w if s == featured else 1.0 for s in slots]
                slot = rng.choices(slots, w)[0]
                if rng.random() > 1.0 / 3.0:          # wrong lane
                    continue
                qual = rng.choices(range(5), qp)[0]
                have[slot] = max(have[slot], qual)
            done = all(v >= target_q for v in have.values()) and sum(1 for v in have.values() if v >= 4) >= malevolent_slots
            if done or runs > 200:
                break
        results.append(runs)
    results.sort()
    return {"per_run": per_run, "quality_mix": qp, "median_runs": results[len(results) // 2],
            "p80_runs": results[int(len(results) * 0.8)], "mean_runs": sum(results) / len(results)}


def farm_economy(rows: pd.DataFrame, qmix: list) -> dict:
    """Materials, Mutagen and Shards an Infested run brings home (loot + scrapping its T4 drops),
    against what the reroll ladder charges on a T4 part (numbers from game_state.gd)."""
    c = content()
    t4_mat = c["tier_material_cost"][4]                    # 80
    qm = [q["mult"] for q in c["qualities"]]
    mean_q = sum(p * m for p, m in zip(qmix, qm))
    drops = rows["sal_t4"].mean()
    scrap_mats = drops * (round(t4_mat * 0.5 * mean_q) + 1 + 2 * 4)    # half the materials x quality, + Scrap Metal
    mut_scrap = drops * (qmix[3] * 1 + qmix[4] * 5)
    per_run = {"bits+scrap+chem (loot)": rows["bits"].mean() + rows["scrap"].mean() + rows["chem"].mean(),
               "materials from scrapping": scrap_mats, "mutagen (elites)": rows["mutagen"].mean(),
               "mutagen (scrapping)": mut_scrap, "T4 drops": drops}
    cash0 = 12000 * 0.5
    rung = [{"cash": cash0}, {"cash": cash0, "mat": 10 * t4_mat}, {"cash": cash0, "mat": 10 * t4_mat, "shards": 3 * t4_mat}]
    perfect = {"cash": 0.0, "mat": 0.0, "shards": 0.0}
    for r in rung:                                          # recalibrate = 2x the rung
        for k, v in r.items():
            perfect[k] += 2 * v
        for n in range(3):                                  # 3 Optimize steps, +30% each
            perfect["mat"] += 5 * t4_mat * min(2.0, 1.3 ** n)
    esc = sum(min(2.0, 1.3 ** n) for n in range(9))
    blind = {k: round(v * esc) for k, v in rung[0].items()}
    return {"per_run": per_run, "perfect_part": {k: round(v) for k, v in perfect.items()}, "blind_affix": blind}


# ======================================================================= report
def report() -> None:
    lp = RESULTS / "lanes_v04.csv"
    if lp.exists():
        d = pd.read_csv(lp)
        g = d.groupby("variant").agg(threat=("threat", "mean"), time=("time", "mean"), uptime=("uptime", "mean"),
                                     cooling=("cooling", "mean"), dry=("dry", "mean"), tanks=("fuels", "first"),
                                     slot=("slot", "first"))
        ref = g.loc["reference"]
        g["d_threat"] = g["threat"] - ref["threat"]
        g["d_cool"] = g["cooling"] - ref["cooling"]
        g["d_dry"] = g["dry"] - ref["dry"]
        g = g.sort_values(["slot", "d_threat"])
        print(f"reference: threat {ref['threat']:.2f}, uptime {ref['uptime']:.2f}, cooling {ref['cooling']:.2f}, dry {ref['dry']:.2f}")
        print(g[["slot", "threat", "d_threat", "uptime", "d_cool", "d_dry"]].round(2).to_string())
    fp = RESULTS / "farm_v04.csv"
    if fp.exists():
        d = pd.read_csv(fp)
        d["minutes"] = (d["time"] - 24 * THREAT_INTERVAL) / 60.0
        print(d[["id", "end", "threat", "minutes", "salvage", "sal_q", "sal_t4", "sal_keys", "mutagen", "mutators", "bits", "scrap", "chem"]].to_string())
        # drops before the pig dies are what an extracting player would have brought home, so every row counts
        ok = d
        mins = ok["minutes"].mean() + 2.0                 # + a couple of minutes at the Smokehouse between runs
        for label, tq, mal in (("playable (every slot Mutated+, 3 Malevolent)", 3, 3), ("optimal (every slot Malevolent)", 4, 8)):
            m = farm_model(ok, target_q=tq, malevolent_slots=mal)
            print(f"farm model, {label}: {m['per_run']:.1f} T4 drops/run, median {m['median_runs']} runs, p80 {m['p80_runs']}"
                  f" -> {m['median_runs'] * mins / 60:.1f} h (p80 {m['p80_runs'] * mins / 60:.1f} h) at {mins:.1f} min a run;"
                  f" quality mix {[round(x, 3) for x in m['quality_mix']]}")
        econ = farm_economy(ok, m["quality_mix"])
        print("  per Infested run:", {k: round(v) for k, v in econ["per_run"].items()})
        print("  perfecting one T4 part (3 affixes via the Library, 3 Optimize steps each):", econ["perfect_part"])
        print("  rerolling one affix blind until a wanted id (~9 tries):", econ["blind_affix"])


def lanes_markdown(path=RESULTS / "lanes_v04.csv", before=RESULTS / "lanes_v04_before.csv") -> str:
    """The lane table for BALANCE_REPORT.md: depth against the reference, before and after tuning."""
    def table(p):
        d = pd.read_csv(p)
        g = d.groupby("variant").agg(threat=("threat", "mean"), slot=("slot", "first"), cooling=("cooling", "mean"),
                                     uptime=("uptime", "mean"))
        g["d"] = g["threat"] - g.loc["reference", "threat"]
        return g
    now = table(path)
    old = table(before) if Path(before).exists() else None
    c = content()
    rows = ["| Slot | Lane / keystone | Before | After | Cooling share | Uptime |", "|---|---|---|---|---|---|"]
    order = SLOTS + ["tankmod"]
    def key(v):
        slot = now.loc[v, "slot"] if isinstance(now.loc[v, "slot"], str) else ""
        return (order.index(slot) if slot in order else -1, v.startswith("key_"), v)
    for v in sorted(now.index, key=key):
        name = "Reference" if v == "reference" else (c["keystones"][v[4:]]["name"] + " (keystone)" if v.startswith("key_")
                                                       else c["archetypes"][v[5:]]["name"])
        slot = now.loc[v, "slot"] if isinstance(now.loc[v, "slot"], str) else ""
        b = f"{old.loc[v, 'd']:+.1f}" if old is not None and v in old.index and v != "reference" else ("27.2" if v == "reference" and old is not None else "")
        a = f"{now.loc[v, 'd']:+.1f}" if v != "reference" else f"{now.loc[v, 'threat']:.1f}"
        rows.append(f"| {slot} | {name} | {b} | {a} | {now.loc[v, 'cooling']:.2f} | {now.loc[v, 'uptime']:.2f} |")
    return "\n".join(rows)


def main(argv):
    RESULTS.mkdir(parents=True, exist_ok=True)
    what = argv[1] if len(argv) > 1 else "report"
    if what == "lanes":
        rows = run_jobs(lanes_jobs(), "lanes_v04")
        save_rows(rows, RESULTS / "lanes_v04.csv")
        report()
    elif what == "farm":
        rows = run_jobs(farm_jobs(), "farm_v04")
        save_rows(rows, RESULTS / "farm_v04.csv")
        report()
    elif what == "tune":
        tag = argv[2] if len(argv) > 2 else "tune_v04"
        names = argv[3].split(",") if len(argv) > 3 else None
        table = {"b": TUNE_B, "c": TUNE_C, "d": TUNE_D, "e": TUNE_E}.get(tag[-1], TUNE)
        rows = run_jobs(tune_jobs(names, table=table), tag)
        save_rows(rows, RESULTS / f"{tag}.csv")
        tune_report(RESULTS / f"{tag}.csv")
    elif what == "recheck":                       # re-run some variants after a content edit, and fold them into lanes_v04.csv
        names = set(argv[2].split(","))
        jobs = [j for j in lanes_jobs() if j["tags"]["variant"] in names]
        for j in jobs:
            j["id"] = "re_" + j["id"]
        rows = run_jobs(jobs, "lanes_v04_recheck")
        save_rows(rows, RESULTS / "lanes_v04_recheck.csv")
        main_rows = pd.read_csv(RESULTS / "lanes_v04.csv")
        new_rows = pd.read_csv(RESULTS / "lanes_v04_recheck.csv")
        main_rows = main_rows[~main_rows["variant"].isin(names)]
        pd.concat([main_rows, new_rows], ignore_index=True).to_csv(RESULTS / "lanes_v04.csv", index=False)
        report()
    elif what == "markdown":
        print(lanes_markdown())
    else:
        report()


if __name__ == "__main__":
    main(sys.argv)
