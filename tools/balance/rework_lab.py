"""v0.8.2: trying exotic, affix and behavior reworks before they ship.

    python3 tools/balance/rework_lab.py exo proposals/rework_v082.json [tag]   # reworked exotics
    python3 tools/balance/rework_lab.py alt [tag]                              # the 6 unwearable exotics in two lab-only builds
    python3 tools/balance/rework_lab.py pools [tag]                            # Ionized/Molten/Greasy on their own kind of map
    python3 tools/balance/rework_lab.py drop [tag]                             # what Potent and Recycling are worth (taken off)
    python3 tools/balance/rework_lab.py lanes proposals/x.json [tag]           # a lane retune (e.g. the Vent Cowl) in every build

exo: each exotic the proposal changes is run, reworked, in the three builds where it gained most in
x081b (its old placement there), on seeds 601 and 602. Its new gain is against x081b's baselines and
its own share against x081b's controls (a plain T4 part on the same lane): the same code and seeds,
so those runs are reused. Rad Syrup and Fryer Oil exotics also run in the alt builds below.

alt: two lab-only builds that free the slots Rad Syrup's and Fryer Oil's only builds give their
keystones: Meltdown Sniper with the Fever Grip on the shroud (the chassis free) and Fry Cook with
the Blood Line on the line (the pump free). Every Rad / Fryer exotic is tried there, as it is now
and (with a proposal) reworked, with its own baseline and controls.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import exotic_builds as E  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = [601, 602]
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
ALT = {
    "meltdown_alt": dict(B.BUILDS["meltdown_sniper"], key=("shroud", "fever_grip")),
    "fry_alt": dict(B.BUILDS["fry_cook"], key=("line", "blood_line")),
}


def _job(jid, kit, spec, seed, ov=None, tags=None):
    j = job(jid, kit, seed, dest=spec["dest"], cap=CAP, start_threat=B.START_THREAT, upgrades={"workbench": 8}, tags=tags or {})
    if ov:
        j["overrides"] = ov
    return j


def _x081() -> pd.DataFrame:
    return pd.read_csv(RESULTS / "exotic_builds_x081b_all.csv")


def exo_jobs(prop: dict, tag: str) -> list:
    allv = _x081()
    jobs = []
    for ex in prop.get("exotics", {}):
        ov = {"exotics": {ex: prop["exotics"][ex]}}
        rows = allv[allv["exotic"] == ex].sort_values("gain", ascending=False).drop_duplicates("build").head(3)
        slot = ex.split("_")[2]
        fuel = "fuel_" + ex.split("_")[1]
        for _, r in rows.iterrows():
            spec = B.BUILDS[r["build"]]
            k = E.kit(spec, ex, slot, r["how"], fuel)
            if k is None:
                continue
            for s in SEEDS:
                jobs.append(_job(f"{tag}_{r['build']}__{ex}__{r['how']}_{s}", k, spec, s, ov, {"build": r["build"], "exotic": ex}))
    return jobs


def alt_jobs(tag: str, prop: dict | None = None) -> list:
    lanes = json.loads((RESULTS / "exotic_lanes.json").read_text())
    jobs = []
    want = {}
    for name, spec in ALT.items():
        for s in SEEDS:
            jobs.append(_job(f"{tag}_{name}__base_{s}", E.kit(spec), spec, s))
        for fuel in spec["fuels"][:1]:                     # the build's signature fuel (Rad / Fryer)
            for slot in E.EXO_SLOTS:
                for r in E.RANKS:
                    ex = E.exo_id(fuel, slot, r)
                    for how in ("slot", "mod"):
                        k = E.kit(spec, ex, slot, how, fuel)
                        if k is None:
                            continue
                        for s in SEEDS:
                            jobs.append(_job(f"{tag}_{name}__{ex}__{how}_{s}", k, spec, s))
                            if prop and ex in prop.get("exotics", {}):
                                jobs.append(_job(f"{tag}_{name}__{ex}__{how}R_{s}", k, spec, s, {"exotics": {ex: prop["exotics"][ex]}}))
                    lane = lanes.get(ex, "")
                    if lane and slot != "tankmod" and lane != spec["lanes"].get(slot) and slot != spec["key"][0]:
                        want[f"{name}__ctl_{slot}_{lane}"] = (name, {slot: lane})
                    elif lane and slot == "tankmod" and lane != spec["mod"]:
                        want[f"{name}__ctl_tankmod_{lane}"] = (name, {"tankmod": lane})
    for key, (name, swap) in want.items():
        spec = ALT[name]
        kit = B.build_kit(spec, swap=swap)
        for s in SEEDS:
            jobs.append(_job(f"{tag}_{key}_{s}", kit, spec, s))
    return jobs


def pools_jobs(tag: str, prop: dict | None = None) -> list:
    jobs = []
    old = dict(B.QAFFIXES)
    B.QAFFIXES[4] = 4
    rng = _AffixRanges(prop)
    rng.__enter__()
    try:
        for name, spec in B.BUILDS.items():
            for aff, dest in (("ionized", "glow_crater"), ("molten", "rust_flats"), ("greasy", "sewer_delta")):
                for variant in ("base", aff):
                    sp = dict(spec, dest=dest)
                    if variant != "base":
                        if aff in spec["aff"]:
                            continue
                        sp["aff"] = list(spec["aff"]) + [aff]
                    kit = B.build_kit(sp)
                    for s in SEEDS:
                        jobs.append(_job(f"{tag}_{name}__{dest}__{variant}_{s}", kit, sp, s, prop))
    finally:
        rng.__exit__()
        B.QAFFIXES.clear()
        B.QAFFIXES.update(old)
    return jobs


def drop_jobs(tag: str) -> list:
    jobs = []
    for name, spec in B.BUILDS.items():
        for variant in ("base", "potent", "recycling"):
            sp = dict(spec)
            if variant != "base":
                if variant not in spec["aff"]:
                    continue
                sp["aff"] = [a for a in spec["aff"] if a != variant]
            kit = B.build_kit(sp)
            for s in SEEDS:
                jobs.append(_job(f"{tag}_{name}__drop_{variant}_{s}", kit, sp, s))
    return jobs


def lanes_jobs(prop: dict, tag: str, lane: str = "vent") -> list:
    """Every build whose lane slot isn't its keystone's: as it is ("cur"), as it is under the proposal
    ("curR"), with that lane in the slot ("lane") and with the lane under the proposal ("laneR")."""
    jobs = []
    slot = ""
    for spec in B.BUILDS.values():
        for sl, ln in spec["lanes"].items():
            if ln == lane:
                slot = sl
    for name, spec in B.BUILDS.items():
        if (spec.get("key") or ("", ""))[0] == slot:
            continue
        variants = [("cur", None, None), ("curR", None, prop)]
        if spec["lanes"][slot] != lane:
            variants += [("lane", {slot: lane}, None), ("laneR", {slot: lane}, prop)]
        for variant, swap, ov in variants:
            kit = B.build_kit(spec, swap=swap)
            for s in SEEDS:
                jobs.append(_job(f"{tag}_{name}__{variant}_{s}", kit, spec, s, ov))
    return jobs


class _AffixRanges:
    """Rolls in a job are numbers the lab computes from the content's ranges, so a proposal that
    changes a range must change those numbers too: patch the dumped content while jobs are made."""

    def __init__(self, prop):
        from labcore import content
        self.c = content()["affixes"]
        self.prop = (prop or {}).get("affixes", {})
        self.keep = {}

    def __enter__(self):
        for a, ch in self.prop.items():
            self.keep[a] = dict(self.c[a])
            for k in ("min", "max", "stat"):
                if k in ch:
                    self.c[a][k] = ch[k]
        return self

    def __exit__(self, *exc):
        for a, v in self.keep.items():
            self.c[a].clear()
            self.c[a].update(v)


def affix_jobs(prop: dict, tag: str) -> list:
    """Each build as it is and with Bulging as a fourth affix / Toxic or Volatile on the nozzle, all
    under the proposal (it changes those effects for the base too: tank mods roll Bulging)."""
    old = dict(B.QAFFIXES)
    B.QAFFIXES[4] = 4
    try:
      with _AffixRanges(prop):
        v = {}
        for name, spec in B.BUILDS.items():
            v[f"{name}__base"] = {"build": name, "overrides": prop}
            for a in prop.get("affixes", {}):
                if a not in spec["aff"]:
                    v[f"{name}__aff_{a}"] = {"build": name, "aff": list(spec["aff"]) + [a], "overrides": prop}
            for b in prop.get("behaviors", {}):
                v[f"{name}__beh_{b}"] = {"build": name, "behaviors": {"nozzle": b}, "overrides": prop}
        return B.variant_jobs(v, seeds=SEEDS, tag=tag)
    finally:
        B.QAFFIXES.clear()
        B.QAFFIXES.update(old)


def _split(rows: pd.DataFrame, tag: str) -> pd.DataFrame:
    rows = rows.copy()
    rows["name"] = rows["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.rsplit("_", n=1).str[0]
    rows["build"] = rows["name"].str.split("__").str[0]
    rows["what"] = rows["name"].str.split("__", n=1).str[1]
    return rows


def main(argv):
    cmd = argv[1]
    if cmd == "exo":
        prop = json.loads(Path(argv[2]).read_text())
        tag = argv[3] if len(argv) > 3 else "r082"
        jobs = exo_jobs(prop, tag) + alt_jobs(tag + "a", prop)
        print(f"{len(jobs)} runs", flush=True)
        rows = run_jobs(jobs, f"rework_{tag}")
        save_rows(rows, RESULTS / f"rework_{tag}_runs.csv")
    elif cmd == "alt":
        tag = argv[2] if len(argv) > 2 else "alt082"
        jobs = alt_jobs(tag)
        print(f"{len(jobs)} runs", flush=True)
        save_rows(run_jobs(jobs, f"rework_{tag}"), RESULTS / f"rework_{tag}_runs.csv")
    elif cmd in ("pools", "drop"):
        tag = argv[2] if len(argv) > 2 else cmd + "082"
        prop = json.loads(Path(argv[3]).read_text()) if len(argv) > 3 else None
        jobs = pools_jobs(tag, prop) if cmd == "pools" else drop_jobs(tag)
        print(f"{len(jobs)} runs", flush=True)
        save_rows(run_jobs(jobs, f"rework_{tag}"), RESULTS / f"rework_{tag}_runs.csv")
    elif cmd == "lanes":
        prop = json.loads(Path(argv[2]).read_text())
        tag = argv[3] if len(argv) > 3 else "lane082"
        jobs = lanes_jobs(prop, tag)
        print(f"{len(jobs)} runs", flush=True)
        save_rows(run_jobs(jobs, f"rework_{tag}"), RESULTS / f"rework_{tag}_runs.csv")
    elif cmd == "affix":
        prop = json.loads(Path(argv[2]).read_text())
        tag = argv[3] if len(argv) > 3 else "aff082"
        jobs = affix_jobs(prop, tag)
        print(f"{len(jobs)} runs", flush=True)
        save_rows(run_jobs(jobs, f"rework_{tag}"), RESULTS / f"rework_{tag}_runs.csv")
    elif cmd == "count":
        prop = json.loads(Path(argv[2]).read_text())
        print(len(exo_jobs(prop, "x")), len(alt_jobs("y", prop)), len(pools_jobs("p")), len(drop_jobs("d")))


if __name__ == "__main__":
    main(sys.argv)
