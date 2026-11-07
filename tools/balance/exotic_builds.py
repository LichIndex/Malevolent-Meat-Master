"""v0.8.1: a build for every exotic. Each of the 168 exotics (7 fuels x 8 slots x 3 ranks) is tried in
every lab build (builds.py BUILDS, the Showroom's fifteen) that loads its fuel, two ways:

  slot - worn in its own slot. When that slot holds one of the build's set pieces, the set piece
         moves to the build's first plain lane slot (a set has a piece for every slot, on the lane
         the build wants there), so the build keeps its 4-piece bonus. Not tried in the build's
         keystone slot (that would drop the keystone).
  mod  - fitted as the tank mod on the tank that loads its fuel (exotics reshape their fuel
         wherever it's loaded). Not tried where that tank's mod is the build's keystone.

Every part is T4 Malevolent with 90% rolls, as in builds.py; runs start at threat 20 at the build's
home and play until the pig dies, on paired seeds, so a variant's gain over its build's baseline is
threat levels on the same hordes.

    python3 tools/balance/exotic_builds.py run [tag] [seeds]     # e.g. run x081 601,602
    python3 tools/balance/exotic_builds.py report [tag]          # best build per exotic -> results/exotic_builds_<tag>.csv/.md
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
from labcore import SLOTS, build, content, item, job, run_jobs, save_rows  # noqa: E402
from builds import BUILDS, MOD_AFF, QAFFIXES, QPOWER, ROLL, START_THREAT, STILL, THREAT_INTERVAL, affix_value  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
FUELS = ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch", "fuel_rad", "fuel_fryer"]
EXO_SLOTS = SLOTS + ["tankmod"]
RANKS = [1, 2, 3]


def exo_id(fuel: str, slot: str, rank: int) -> str:
    return "exo_%s_%s_%d" % (fuel.replace("fuel_", ""), slot, rank)


def set_piece_for(set_id: str, slot: str) -> str:
    c = content()
    for p in c["sets"][set_id]["pieces"]:
        if c["set_pieces"][p]["slot"] == slot:
            return p
    return ""


def kit(spec: dict, exo: str = "", exo_slot: str = "", how: str = "", fuel: str = "", quality=4, tier=4) -> dict | None:
    """The build's endgame kit (as builds.build_kit), with an exotic worn in exo_slot (how='slot') or
    fitted as the mod on fuel's tank (how='mod'). None when the placement isn't possible."""
    lanes = dict(spec["lanes"])
    key_slot, key_id = spec.get("key") or ("", "")
    aff = [[x, affix_value(x, ROLL, QPOWER[quality])] for x in spec["aff"][:QAFFIXES[quality]]]
    c = content()
    pieces = c["sets"][spec["set"]]["pieces"] if spec.get("set") else []
    set_slots = {c["set_pieces"][p]["slot"]: p for p in pieces}
    # the build's own set slots are the first 4 of its lanes that have a set piece (builds.py lists
    # set slots first); keep exactly the set slots build_kit would use
    if how == "slot":
        if exo_slot == key_slot or exo_slot == "tankmod":
            return None
        if exo_slot in set_slots:
            free = [s for s in SLOTS if s != key_slot and s not in set_slots and s != exo_slot]
            if not free:
                return None
            moved = set_piece_for(spec["set"], free[0])
            if not moved:
                return None
            del set_slots[exo_slot]
            set_slots[free[0]] = moved
    parts = {}
    for slot in SLOTS:
        if how == "slot" and slot == exo_slot:
            parts[slot] = item(exo, quality, aff, "")
        elif slot == key_slot:
            parts[slot] = item("key_" + key_id, quality, aff, "")
        elif slot in set_slots:
            parts[slot] = item(set_slots[slot], quality, aff, "") + [{"lane": lanes[slot], "tier": tier}]
        else:
            parts[slot] = item(f"{slot}_{lanes[slot]}_t{tier}", quality, aff, "")
    mod_aff = [[x, affix_value(x, ROLL, QPOWER[quality])] for x in MOD_AFF[:QAFFIXES[quality]]]
    tanks = []
    placed = how != "mod"
    for i, f in enumerate(spec["fuels"]):
        if i == 0 and key_slot == "tankmod":
            if how == "mod" and f == fuel:
                return None
            tanks.append((f, item("key_" + key_id, quality, mod_aff)))
        elif how == "mod" and f == fuel and not placed:
            tanks.append((f, item(exo, quality, mod_aff)))
            placed = True
        else:
            tanks.append((f, item(f"tankmod_{spec['mod']}_t{tier}", quality, mod_aff)))
    if not placed:
        return None
    stills = {f: list(STILL) for f in spec["fuels"]}
    return build(parts, tanks, stills, armor="armor_fridge")


def jobs_for(seeds, tag) -> list:
    jobs = []
    cap = START_THREAT * THREAT_INTERVAL + 2400.0
    for name, spec in BUILDS.items():
        for seed in seeds:
            jobs.append(job(f"{tag}_{name}__base_{seed}", kit(spec), seed, dest=spec["dest"], cap=cap, start_threat=START_THREAT,
                            upgrades={"workbench": 8}, tags={"build": name, "exotic": "", "how": "base"}))
        for fuel in spec["fuels"]:
            for slot in EXO_SLOTS:
                for r in RANKS:
                    ex = exo_id(fuel, slot, r)
                    for how in ("slot", "mod"):
                        k = kit(spec, ex, slot, how, fuel)
                        if k is None:
                            continue
                        for seed in seeds:
                            jobs.append(job(f"{tag}_{name}__{ex}__{how}_{seed}", k, seed, dest=spec["dest"], cap=cap, start_threat=START_THREAT,
                                            upgrades={"workbench": 8}, tags={"build": name, "exotic": ex, "how": how}))
    return jobs


def report(tag: str) -> None:
    rows = pd.read_csv(RESULTS / f"exotic_builds_{tag}_runs.csv")
    rows["build"] = rows["id"].str.split("__").str[0].str.replace(f"{tag}_", "", n=1, regex=False)
    parts = rows["id"].str.split("__")
    rows["exotic"] = parts.apply(lambda p: p[1] if len(p) > 2 else "")
    rows["how"] = parts.apply(lambda p: p[-1].rsplit("_", 1)[0] if len(p) > 2 else "base")
    rows["threat"] = rows["threat"].astype(float)
    base = rows[rows["how"] == "base"].set_index(["build", "seed"])["threat"]
    var = rows[rows["how"] != "base"].copy()
    var["gain"] = var.apply(lambda r: r["threat"] - base.get((r["build"], r["seed"]), float("nan")), axis=1)
    g = var.groupby(["exotic", "build", "how"]).agg(gain=("gain", "mean"), threat=("threat", "mean"), n=("gain", "size")).reset_index()
    g.to_csv(RESULTS / f"exotic_builds_{tag}_all.csv", index=False)
    best = g.sort_values("gain", ascending=False).groupby("exotic").head(1).sort_values("exotic")
    best["fuel"] = best["exotic"].str.split("_").str[1]
    best["slot"] = best["exotic"].str.split("_").str[2]
    best["rank"] = best["exotic"].str.split("_").str[3].astype(int)
    best.to_csv(RESULTS / f"exotic_builds_{tag}.csv", index=False)
    print(best.to_string(index=False))
    print("\nexotics with a positive best gain: %d of %d" % (int((best["gain"] > 0).sum()), len(best)))


def main(argv):
    cmd = argv[1] if len(argv) > 1 else "run"
    tag = argv[2] if len(argv) > 2 else "x081"
    if cmd == "run":
        seeds = [int(s) for s in (argv[3] if len(argv) > 3 else "601,602").split(",")]
        jobs = jobs_for(seeds, tag)
        print(f"{len(jobs)} runs", flush=True)
        rows = run_jobs(jobs, f"exotic_builds_{tag}")
        save_rows(rows, RESULTS / f"exotic_builds_{tag}_runs.csv")
        report(tag)
    elif cmd == "report":
        report(tag)
    elif cmd == "count":
        print(len(jobs_for([601], tag)))


if __name__ == "__main__":
    main(sys.argv)
