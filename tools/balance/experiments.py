"""Balance lab experiments. Each one turns into a list of jobs for
dev/balance_lab.tscn, runs them headless in parallel, and saves the rows to
tools/balance/results/<name>.csv.

    python3 tools/balance/experiments.py isolate     # every effect alone on a reference build
    python3 tools/balance/experiments.py sample      # random full builds, then the outliers re-tested
    python3 tools/balance/experiments.py all

The report is built by report.py from those CSVs.
"""
from __future__ import annotations

import json
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from labcore import (DESTS, FUELS, SLOTS, build, content, item, job, part, run_jobs, save_rows)  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = [101, 102, 103, 104, 105, 106]
CAP = 1500.0                     # 50 threat levels; nothing should get near it
HOME = {"fuel_lard": "outskirts", "fuel_napalm": "sewer_delta", "fuel_thermite": "rust_flats",
        "fuel_ion": "glow_crater", "fuel_hooch": "outskirts"}
TUNED, MUTATED, MALEVOLENT = 2, 3, 4

# The reference build: a mid-game kit of Tuned tier 1-2 parts, one tank, still level 5,
# tank level 4, Tire-Rubber Plate. Every isolation test changes one thing on it.
REF_PARTS = {"line": "line_gusher_t2", "nozzle": "nozzle_fan_t1", "chassis": "chassis_strap", "pump": "pump_booster_t1",
             "igniter": "igniter_smoulder_t1", "filter": "filter_distiller_t1", "shroud": "shroud_heatsink_t1"}
AFFIX_HOSTS = ["line", "filter", "igniter"]       # where stacked affixes go


def ref(fuel="fuel_lard", parts=None, affixes=None, behaviors=None, stills=None, quality=TUNED):
    """The reference build with overrides. affixes: slot -> [[id, value], ...]; behaviors: slot -> id."""
    p = dict(REF_PARTS)
    p.update(parts or {})
    spec = {}
    for slot in SLOTS:
        spec[slot] = item(p[slot], quality, (affixes or {}).get(slot, []), (behaviors or {}).get(slot, ""))
    return build(spec, [fuel], stills)


def mal_avg(aid: str) -> float:
    a = content()["affixes"][aid]
    return round((a["min"] + a["max"]) / 2.0 * content()["qualities"][MALEVOLENT]["power"], 3)


def affix_fuels(aid: str) -> list[str]:
    a = content()["affixes"][aid]
    return [a["fuel"]] if a.get("fuel") else FUELS


def base_potency(quality=TUNED) -> float:
    return part(REF_PARTS["filter"])["potency_pct"] * content()["qualities"][quality]["mult"]


# ======================================================================= isolation
def isolation_jobs() -> list[dict]:
    jobs = []
    c = content()

    def add(name, b, dest, **tags):
        for s in SEEDS:
            jobs.append(job(f"{name}#{s}", b, s, dest=dest, cap=CAP, tags=dict(tags, test=name)))

    # baselines: every fuel at every destination
    for f in FUELS:
        for d in DESTS:
            add(f"base|{f}|{d}", ref(f), d, kind="base", fuel=f, dest_=d)
    # calibration: a pure damage multiplier on the reference build (potency is additive,
    # so this extra potency multiplies stack damage by exactly m)
    p0 = base_potency()
    for f in FUELS:
        mults = [1.5, 2.0, 3.0, 4.5] if f == "fuel_lard" else [2.0]
        for m in mults:
            extra = round((m - 1.0) * (1.0 + p0), 4)
            add(f"calib|{f}|x{m}", ref(f, affixes={"filter": [["potent", extra]]}), HOME[f],
                kind="calib", fuel=f, mult=m)
    # affixes: three Malevolent average rolls stacked on line, filter, igniter
    for aid in c["affixes"]:
        v = mal_avg(aid)
        for f in affix_fuels(aid):
            aff = {slot: [[aid, v]] for slot in AFFIX_HOSTS}
            add(f"affix|{aid}|{f}", ref(f, affixes=aff), HOME[f], kind="affix", effect=aid, fuel=f, value=v)
    # behaviors: one part with the behavior, on every fuel
    for bid in c["behaviors"]:
        for f in FUELS:
            add(f"behavior|{bid}|{f}", ref(f, behaviors={"line": bid}), HOME[f], kind="behavior", effect=bid, fuel=f)
    # behavior pairs and all four, on lard
    bids = list(c["behaviors"])
    hosts = ["line", "filter", "igniter", "pump"]
    for i in range(len(bids)):
        for j in range(i + 1, len(bids)):
            add(f"behavior2|{bids[i]}+{bids[j]}|fuel_lard",
                ref("fuel_lard", behaviors={hosts[0]: bids[i], hosts[1]: bids[j]}), "outskirts",
                kind="behavior2", effect=f"{bids[i]}+{bids[j]}", fuel="fuel_lard")
    add("behavior4|all|fuel_lard", ref("fuel_lard", behaviors=dict(zip(hosts, bids))), "outskirts",
        kind="behavior4", effect="all four", fuel="fuel_lard")
    # sets at 2, 3 and 4 pieces, on their own fuel at home; Hellmouth (all fuels) on every fuel
    for sid, sd in c["sets"].items():
        fuels = [sd["fuel"]] if sd["fuel"] else FUELS
        for f in fuels:
            for n in (2, 3, 4):
                if sd["fuel"] == "" and n < 4 and f != "fuel_lard":
                    continue
                over = {part(pid)["slot"]: pid for pid in sd["pieces"][:n]}
                dest = HOME[f] if sd["fuel"] == "" else (sd["dest"] or HOME[f])
                add(f"set|{sid}{n}|{f}", ref(f, parts=over), dest, kind="set", effect=f"{sid} {n}pc", set=sid,
                    pieces=n, fuel=f)
    # nozzles (the reference uses the Fan Spreader)
    for nz in ["nozzle_bell", "nozzle_lance_t1", "nozzle_bloom_t2", "nozzle_bloom_t3"]:
        for f in ("fuel_lard", "fuel_hooch"):
            add(f"nozzle|{nz}|{f}", ref(f, parts={"nozzle": nz}), "outskirts", kind="nozzle", effect=nz, fuel=f)
    # still attachments: both matching sub-slots at level 3
    for aid, ad in c["attachments"].items():
        kinds = c["subslot_kinds"]
        att = [[aid, 3] if k == ad["kind"] else None for k in kinds]
        add(f"attach|{aid}|fuel_lard", ref("fuel_lard", stills={"fuel_lard": [5, 4, att]}), "outskirts",
            kind="attach", effect=aid, fuel="fuel_lard")
    return jobs


# ======================================================================= part upgrades
def parts_jobs() -> list[dict]:
    """Each slot's other parts on the reference build (lard, one tank): what a part upgrade is worth."""
    jobs = []
    c = content()
    for slot in ["line", "pump", "igniter", "filter", "shroud"]:
        for pid, pd in c["parts"].items():
            if pd["slot"] != slot or pid == REF_PARTS[slot]:
                continue
            name = f"part|{pid}|fuel_lard"
            for s in SEEDS:
                jobs.append(job(f"{name}#{s}", ref("fuel_lard", parts={slot: pid}), s, dest="outskirts", cap=CAP,
                                tags={"kind": "part", "effect": pid, "fuel": "fuel_lard", "slot": slot, "test": name,
                                      "tier": pd["tier"]}))
    return jobs


# ======================================================================= multi-tank context
MULTI_FUELS = ["fuel_hooch", "fuel_thermite", "fuel_lard"]


def multi_ref(parts=None, affixes=None, behaviors=None):
    """The reference kit on a Triple Cradle with three fuels: the pig rotates
    tanks, so heat and capacity start to matter (they never bind with one tank)."""
    p = dict(REF_PARTS, chassis="chassis_rack_t3")
    p.update(parts or {})
    spec = {slot: item(p[slot], TUNED, (affixes or {}).get(slot, []), (behaviors or {}).get(slot, "")) for slot in SLOTS}
    return build(spec, MULTI_FUELS)


def multi_jobs() -> list[dict]:
    jobs = []
    c = content()

    def add(name, b, **tags):
        for s in SEEDS:
            jobs.append(job(f"{name}#{s}", b, s, dest="outskirts", cap=CAP, tags=dict(tags, test=name)))

    add("mbase|multi|outskirts", multi_ref(), kind="mbase", fuel="multi")
    for aid in c["affixes"]:
        ad = c["affixes"][aid]
        if ad.get("fuel") and ad["fuel"] not in MULTI_FUELS:
            continue
        v = mal_avg(aid)
        add(f"maffix|{aid}|multi", multi_ref(affixes={slot: [[aid, v]] for slot in AFFIX_HOSTS}),
            kind="maffix", effect=aid, fuel="multi", value=v)
    for bid in c["behaviors"]:
        add(f"mbehavior|{bid}|multi", multi_ref(behaviors={"line": bid}), kind="mbehavior", effect=bid, fuel="multi")
    # stretch the calibration so the strongest effects are read inside its range, not extrapolated
    p0 = base_potency()
    for m in (8.0, 16.0):
        extra = round((m - 1.0) * (1.0 + p0), 4)
        for s in SEEDS:
            jobs.append(job(f"calib|fuel_lard|x{m}#{s}", ref("fuel_lard", affixes={"filter": [["potent", extra]]}), s,
                            dest="outskirts", cap=CAP, tags={"kind": "calib", "fuel": "fuel_lard", "mult": m,
                                                             "test": f"calib|fuel_lard|x{m}"}))
    return jobs


# ======================================================================= random builds
def _pick_quality(rng):
    return rng.choices([TUNED, MUTATED, MALEVOLENT], weights=[2, 4, 3])[0]


def _roll_affixes(rng, q):
    c = content()
    n = c["qualities"][q]["affixes"][0]
    pool = [a for a, d in c["affixes"].items() if d["min_quality"] <= q and d["weight"] > 0]
    out = []
    for aid in rng.sample(pool, min(n, len(pool))):
        d = c["affixes"][aid]
        out.append([aid, round(rng.uniform(d["min"], d["max"]) * c["qualities"][q]["power"], 3)])
    return out


def random_build(rng: random.Random) -> tuple[dict, dict]:
    """A late-game kit: tier 2+ parts at Tuned-Malevolent with real affix and behavior
    rolls, sometimes some set pieces, 1-3 tanks of distinct fuels, upgraded stills."""
    c = content()
    # late-game choices: lines tier 2+, other stat parts their best two, any nozzle or chassis
    min_tier = {"line": 2, "pump": 1, "igniter": 1, "filter": 1, "shroud": 1, "nozzle": 0, "chassis": 0}
    by_slot = {}
    for pid, pd in c["parts"].items():
        if pd["slot"] in SLOTS and pd["tier"] >= min_tier[pd["slot"]]:
            by_slot.setdefault(pd["slot"], []).append(pid)
    chosen = {slot: rng.choice(by_slot[slot]) for slot in SLOTS}
    # set pieces: 50% of builds chase one set (2-4 pieces)
    set_id, set_n = "", 0
    if rng.random() < 0.5:
        set_id = rng.choice(list(c["sets"]))
        set_n = rng.choice([2, 3, 4, 4])
        for pid in rng.sample(c["sets"][set_id]["pieces"], set_n):
            chosen[part(pid)["slot"]] = pid
    spec, behs = {}, []
    for slot in SLOTS:
        q = _pick_quality(rng)
        beh = ""
        if q >= MUTATED and rng.random() < 0.3:
            beh = rng.choice(list(c["behaviors"]))
            behs.append(beh)
        spec[slot] = item(chosen[slot], q, _roll_affixes(rng, q), beh)
    mounts = part(chosen["chassis"]).get("mounts", 1)
    fuels = rng.sample(FUELS, mounts)
    if set_id and c["sets"][set_id]["fuel"] and c["sets"][set_id]["fuel"] not in fuels:
        fuels[0] = c["sets"][set_id]["fuel"]          # set chasers run their set's fuel
    tanks = []
    for f in fuels:
        mod = None
        if rng.random() < 0.6:
            mid = rng.choice(["tankmod_jerrycan_t2", "tankmod_jerrycan_t3", "tankmod_jerrycan_t4"])
            q = _pick_quality(rng)
            mod = item(mid, q, _roll_affixes(rng, q))
        tanks.append((f, mod))
    stills = {}
    for f in fuels:
        att = []
        for k in content()["subslot_kinds"]:
            opts = [a for a, d in c["attachments"].items() if d["kind"] == k]
            att.append([rng.choice(opts), rng.randint(1, 4)])
        stills[f] = [rng.randint(6, 9), rng.randint(5, 8), att]
    armor = rng.choice(["armor_tire", "armor_fridge", "armor_hubcap"])
    b = build(spec, tanks, stills, armor)
    tags = {"set": set_id, "set_n": set_n, "fuels": "|".join(f.replace("fuel_", "") for f in fuels),
            "behaviors": "|".join(sorted(set(behs))), "nozzle": chosen["nozzle"], "chassis": chosen["chassis"]}
    return b, tags


def sample_jobs(n=300, seeds=(201, 202), seed=7, overrides=None, cap=1200.0) -> tuple[list[dict], dict]:
    """n random late-game builds x seeds. `overrides` (lab format) plays them under a
    proposed content change, e.g. after fixing the worst outlier, to hunt for the next."""
    rng = random.Random(seed)
    jobs, builds = [], {}
    for i in range(n):
        b, tags = random_build(rng)
        dest = rng.choice(DESTS)
        bid = f"rb{i:03d}"
        builds[bid] = {"build": b, "dest": dest, "tags": tags, "overrides": overrides or {}}
        for s in seeds:
            j = job(f"{bid}#{s}", b, s, dest=dest, cap=cap, tags=dict(tags, build=bid, dest_=dest))
            if overrides:
                j["overrides"] = overrides
            jobs.append(j)
    return jobs, builds


def verify_jobs(builds: dict, ids: list[str], seeds=(301, 302, 303, 304)) -> list[dict]:
    jobs = []
    for bid in ids:
        e = builds[bid]
        for s in seeds:
            j = job(f"{bid}#v{s}", e["build"], s, dest=e["dest"], cap=CAP,
                    tags=dict(e["tags"], build=bid, dest_=e["dest"], verify=1))
            if e.get("overrides"):
                j["overrides"] = e["overrides"]
            jobs.append(j)
    return jobs


# ======================================================================= main
def main(argv):
    RESULTS.mkdir(parents=True, exist_ok=True)
    what = argv[1] if len(argv) > 1 else "all"
    if what in ("isolate", "all"):
        jobs = isolation_jobs()
        print(f"isolation: {len(jobs)} runs")
        rows = run_jobs(jobs, "isolate")
        save_rows(rows, RESULTS / "isolate.csv")
    if what in ("parts", "all"):
        jobs = parts_jobs()
        print(f"part upgrades: {len(jobs)} runs")
        rows = run_jobs(jobs, "parts")
        save_rows(rows, RESULTS / "parts.csv")
    if what in ("multi", "all"):
        jobs = multi_jobs()
        print(f"multi-tank context: {len(jobs)} runs")
        rows = run_jobs(jobs, "multi")
        save_rows(rows, RESULTS / "multi.csv")
    if what in ("sample", "all"):
        n = int(argv[2]) if len(argv) > 2 else 300
        ov = json.loads(Path(argv[3]).read_text()) if len(argv) > 3 else None
        jobs, builds = sample_jobs(n, overrides=ov)
        (RESULTS / "sample_builds.json").write_text(json.dumps(builds))
        print(f"sample: {len(jobs)} runs")
        rows = run_jobs(jobs, "sample")
        save_rows(rows, RESULTS / "sample.csv")
    if what in ("verify", "all", "sample"):
        import pandas as pd
        builds = json.loads((RESULTS / "sample_builds.json").read_text())
        df = pd.read_csv(RESULTS / "sample.csv")
        df["build"] = df["id"].str.split("#").str[0]
        m = df.groupby("build")["threat"].mean().sort_values()
        ids = list(m.index[-12:]) + list(m.index[:3])
        jobs = verify_jobs(builds, ids, seeds=(301, 302, 303))
        print(f"verify: {len(jobs)} runs")
        rows = run_jobs(jobs, "verify")
        save_rows(rows, RESULTS / "verify.csv")


if __name__ == "__main__":
    main(sys.argv)
