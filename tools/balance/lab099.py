"""v0.9.9: the Showroom's 60 builds under the itemization rework.

    python3 tools/balance/lab099.py base   PROP tag [seeds]   # every build's base kit       -> results/l099_<tag>_runs.csv
    python3 tools/balance/lab099.py exo    PROP tag           # each build's fuels' exotics, one per gun slot (not the
                                                              #   keystone's), built on the build's own lane there
    python3 tools/balance/lab099.py mut    PROP tag           # every behavior on one part (the nozzle, or the line)
    python3 tools/balance/lab099.py aff    PROP tag           # every affix the build doesn't carry, as a 4th on each part
    python3 tools/balance/lab099.py report tag BASE_TAG       # gains against the base (paired seeds)

A screen runs seed 601 and confirms each build's best 3 on 602 (`confirm` after the screen).
PROP is a lab overrides file applied to every run (base and variants alike).
"""
from __future__ import annotations

import json
import os
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import pool_builds as P  # noqa: E402
import pool_exotics as X  # noqa: E402
import rework_lab as R  # noqa: E402
from labcore import item, job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
GUN = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
KEEP = {"line": 3, "nozzle": 3, "chassis": 3, "pump": 2, "igniter": 3, "filter": 2, "shroud": 1}
LANES = {"nozzle": ["bloom", "lance", "fan"], "line": ["gusher", "capillary", "spool"], "igniter": ["flash", "smoulder", "stoker"],
         "filter": ["distiller", "mesh", "catalyst"], "pump": ["booster", "siphon", "accumulator"],
         "shroud": ["vent", "heatsink", "insulated"], "chassis": ["rack", "carousel", "saddle"]}
BEHAVIORS = ["chill", "spread", "toxic", "volatile", "fixated", "pent_up", "backfire", "marked", "overkill"]
if os.environ.get("LAB_BEH"):                    # a re-screen of a few behaviors (LAB_BEH=volatile,backfire)
    BEHAVIORS = os.environ["LAB_BEH"].split(",")


def exo_id(fuel: str, slot: str) -> str:
    return "exo_%s_%s_%d" % (fuel.replace("fuel_", ""), slot, KEEP[slot])


def _key_slot(spec: dict) -> str:
    k = spec.get("key")
    return k[0] if k and k[0] != "tankmod" else ""


def kit_exotic(spec: dict, ex: str, slot: str) -> dict:
    k = B.build_kit(spec)
    aff = k["parts"][slot][2]
    k["parts"][slot] = item(ex, 4, aff, "") + [{"lane": spec["lanes"][slot], "tier": 4}]
    return k


def kit_affix(spec: dict, aff_id: str) -> dict:
    k = B.build_kit(spec)
    v = B.affix_value(aff_id, B.ROLL, B.QPOWER[4])
    for slot in GUN:
        k["parts"][slot][2] = list(k["parts"][slot][2]) + [[aff_id, v]]
    return k


def mut_slot(spec: dict) -> str:
    return "line" if _key_slot(spec) == "nozzle" else "nozzle"


BOTPICK = RESULTS / "botpick_k2.json"         # each build's fuel discipline (botall099.py: the one it plays best)


def _bot(bid: str) -> dict | None:
    pick = json.loads(BOTPICK.read_text()) if BOTPICK.exists() else {}
    return pick.get(bid) or None


def _jobs(kits: list, prop: dict, tag: str) -> list:
    jobs = []
    for bid, raw, name, k, seed in kits:
        j = job(f"{tag}_{bid}__{name}_{seed}", k, seed, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT,
                upgrades={"workbench": 8}, bot=_bot(bid), tags={"build": bid, "variant": name})
        j["overrides"] = prop
        jobs.append(j)
    return jobs


def variants(state: dict, what: str) -> list:
    out = []
    for bid, raw in state.items():
        spec = X._spec(raw)
        if what == "exo":
            for fuel in spec["fuels"][:2]:              # the signature fuel and the second
                for slot in GUN:
                    if slot == _key_slot(spec):
                        continue
                    ex = exo_id(fuel, slot)
                    out.append((bid, raw, ex, kit_exotic(spec, ex, slot)))
        elif what == "mut":
            for b in BEHAVIORS:
                out.append((bid, raw, "mut_" + b, B.build_kit(spec, behaviors={mut_slot(spec): b})))
        elif what == "keyctl":                       # the keystone swapped for the slot's own lane (a set piece)
            ks = _key_slot(spec)
            if ks:
                out.append((bid, raw, "nokey", B.build_kit(spec, swap={ks: spec["lanes"][ks]})))
        elif what == "lane":                         # the lane pass: each slot's other two lanes (not the keystone's slot)
            for slot in GUN:
                if slot == _key_slot(spec):
                    continue
                for lane in LANES[slot]:
                    if lane != spec["lanes"][slot]:
                        out.append((bid, raw, f"lane_{slot}_{lane}", B.build_kit(spec, swap={slot: lane})))
        elif what == "keyalt":                       # another keystone on a style's builds (LAB_KEY=nozzle,backdraft_ring,Brawler)
            ks, kid, arch = os.environ["LAB_KEY"].split(",")
            if raw["arch"] == arch:
                s2 = dict(spec)
                s2["key"] = [ks, kid]
                out.append((bid, raw, "key_" + kid, B.build_kit(s2)))
        elif what == "affdrop":                      # each of its own affixes taken off every part
            for a in spec["aff"]:
                k = B.build_kit(spec)
                for slot in GUN:
                    k["parts"][slot][2] = [x for x in k["parts"][slot][2] if x[0] != a]
                out.append((bid, raw, "drop_" + a, k))
        elif what == "aff":
            content = L.content()["affixes"]
            only = os.environ.get("LAB_AFF", "")          # a re-screen of a few affixes (LAB_AFF=searing,far_reaching)
            for a in sorted(content):
                if only and a not in only.split(","):
                    continue
                if a not in spec["aff"]:
                    out.append((bid, raw, "aff_" + a, kit_affix(spec, a)))
    return out


def run(what: str, prop_path: str, tag: str, seeds: str = "601,602,603") -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    state = P.load()["builds"]
    kits = []
    with R._AffixRanges(prop):
        if what == "base":
            only = os.environ.get("LAB_ONLY", "")             # some builds only (LAB_ONLY=a,b)
            for s in [int(x) for x in seeds.split(",")]:
                for bid, raw in state.items():
                    if only and bid not in only.split(","):
                        continue
                    kits.append((bid, raw, "base", B.build_kit(X._spec(raw)), s))
        elif what in ("keyctl", "keyalt"):
            for bid, raw, name, k in variants(state, what):
                for s in [int(x) for x in seeds.split(",")]:
                    kits.append((bid, raw, name, k, s))
        else:
            for bid, raw, name, k in variants(state, what):
                kits.append((bid, raw, name, k, 601))
    jobs = _jobs(kits, prop, tag)
    print(f"{tag} {what}: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"l099_{tag}"), RESULTS / f"l099_{tag}_runs.csv")


def confirm(what: str, prop_path: str, tag: str, base_tag: str, top: int = 3) -> None:
    """Seed 602 for each build's best `top` variants of the screen `tag` (the base's 602 is in base_tag)."""
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    state = P.load()["builds"]
    g = gains(tag, base_tag, seeds=(601,))
    want = {}
    for bid, grp in g.groupby("build"):
        want[bid] = grp.sort_values("gain", ascending=False).head(top)["variant"].tolist()
    kits = []
    with R._AffixRanges(prop):
        for bid, raw, name, k in variants(state, what):
            if name in want.get(bid, []):
                kits.append((bid, raw, name, k, 602))
    jobs = _jobs(kits, prop, tag + "c")
    print(f"{tag} confirm: {len(jobs)} runs")
    save_rows(run_jobs(jobs, f"l099_{tag}c"), RESULTS / f"l099_{tag}c_runs.csv")


def _load(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"l099_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1].astype(int)
    return d


def base_table(base_tag: str) -> pd.DataFrame:
    d = _load(base_tag)
    return d.groupby("build").agg(threat=("threat", "mean"), uptime=("uptime", "mean"), cooling=("cooling", "mean"),
                                  dry=("dry", "mean"), max_hold=("max_hold", "max") if "max_hold" in d else ("threat", "size"))


def gains(tag: str, base_tag: str, seeds=(601, 602)) -> pd.DataFrame:
    b = _load(base_tag)
    v = pd.concat([_load(t) for t in (tag, tag + "c") if (RESULTS / f"l099_{t}_runs.csv").exists()])
    v = v[v["seed"].isin(seeds)]
    bm = b[b["seed"].isin(seeds)].groupby(["build", "seed"])["threat"].mean()
    v["gain"] = v.apply(lambda r: r["threat"] - bm.get((r["build"], r["seed"]), float("nan")), axis=1)
    g = v.groupby(["build", "variant"]).agg(gain=("gain", "mean"), n=("gain", "size")).reset_index()
    return g


if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd in ("base", "exo", "mut", "aff", "keyctl", "affdrop", "keyalt", "lane"):
        run(cmd, sys.argv[2], sys.argv[3], *(sys.argv[4:5]))
    elif cmd == "confirm":
        confirm(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5])
    elif cmd == "report":
        g = gains(sys.argv[2], sys.argv[3])
        best = g[g["n"] >= 2].sort_values("gain", ascending=False).groupby("build").head(1)
        print(best.to_string())
