"""v0.8.3 prep: every exotic in every pool build that loads its fuel (tools/balance/pool_builds.py).

Same placements as exotic_builds.py (x081b): a gun-slot exotic in its own slot in place of the build's
part (never the keystone's slot), a tank-mod exotic as the mod on the tank that loads its fuel. Its
own part is measured against a control: the same build with a plain T4 part on the exotic's lane there.

Two passes, to fit the machine:
  screen  - every variant and control on seed 601 at 30 fps (30 fps tracks 60 within the seed noise:
            mean difference +0.02, r = 0.98 over the 60 pool builds)
  confirm - seed 602 for each exotic's best 3 builds from the screen, their baselines and controls

    python3 tools/balance/pool_exotics.py screen  [tag]
    python3 tools/balance/pool_exotics.py confirm [tag]
    python3 tools/balance/pool_exotics.py report  [tag]    # -> results/pool_exotics_<tag>.csv
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import exotic_builds as E  # noqa: E402
import labcore as L  # noqa: E402
import pool_builds as P  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0


def _spec(s: dict) -> dict:
    s = dict(s)
    s["key"] = tuple(s["key"]) if s.get("key") else None
    return s


def _lanes() -> dict:
    return json.loads((RESULTS / "exotic_lanes.json").read_text())


def _j(tag, bid, variant, kit, spec, seed, tags):
    return job(f"{tag}_{bid}__{variant}_{seed}", kit, seed, dest=spec["dest"], cap=CAP, start_threat=B.START_THREAT,
               upgrades={"workbench": 8}, tags=dict(tags, build=bid, variant=variant))


def plan(state: dict) -> tuple[dict, dict]:
    """variants {(bid, exotic, how): kit} and controls {(bid, slot, lane): kit}."""
    lanes = _lanes()
    var, ctl = {}, {}
    for bid, raw in state["builds"].items():
        spec = _spec(raw)
        key_slot = spec["key"][0] if spec["key"] else ""
        for fuel in spec["fuels"]:
            for slot in E.EXO_SLOTS:
                for r in E.RANKS:
                    ex = E.exo_id(fuel, slot, r)
                    how = "mod" if slot == "tankmod" else "slot"
                    k = E.kit(spec, ex, slot, how, fuel)
                    if k is None:
                        continue
                    var[(bid, ex, how)] = k
                    lane = lanes.get(ex, "")
                    if not lane:
                        continue
                    if slot == "tankmod":
                        if lane != spec["mod"]:
                            ctl[(bid, "tankmod", lane)] = B.build_kit(spec, swap={"tankmod": lane})
                    elif slot != key_slot and lane != spec["lanes"][slot]:
                        ctl[(bid, slot, lane)] = B.build_kit(spec, swap={slot: lane})
    return var, ctl


def screen(tag: str) -> None:
    L.FPS = "30"
    state = P.load()
    var, ctl = plan(state)
    jobs = []
    for bid, raw in state["builds"].items():
        jobs.append(_j(tag, bid, "base", B.build_kit(_spec(raw)), raw, 601, {}))
    for (bid, ex, how), k in var.items():
        jobs.append(_j(tag, bid, f"{ex}~{how}", k, state["builds"][bid], 601, {"exotic": ex, "how": how}))
    for (bid, slot, lane), k in ctl.items():
        jobs.append(_j(tag, bid, f"ctl~{slot}~{lane}", k, state["builds"][bid], 601, {}))
    print(f"{tag} screen: {len(var)} variants, {len(ctl)} controls, {len(jobs)} runs at 30 fps")
    rows = run_jobs(jobs, f"pool_exo_{tag}")
    save_rows(rows, RESULTS / f"pool_exo_{tag}_runs.csv")


def confirm(tag: str, top: int = 3) -> None:
    L.FPS = "30"
    state = P.load()
    var, ctl = plan(state)
    g = gains(tag, seeds=["601"])
    lanes = _lanes()
    pick = g.sort_values("gain", ascending=False).groupby("exotic").head(top)
    jobs, seen = [], set()
    for _, r in pick.iterrows():
        bid, ex, how = r["build"], r["exotic"], r["how"]
        spec = state["builds"][bid]
        if ("base", bid) not in seen:
            jobs.append(_j(tag, bid, "base", B.build_kit(_spec(spec)), spec, 602, {}))
            seen.add(("base", bid))
        jobs.append(_j(tag, bid, f"{ex}~{how}", var[(bid, ex, how)], spec, 602, {"exotic": ex, "how": how}))
        slot = ex.split("_")[2]
        lane = lanes.get(ex, "")
        ck = (bid, slot, lane)
        if ck in ctl and ck not in seen:
            jobs.append(_j(tag, bid, f"ctl~{slot}~{lane}", ctl[ck], spec, 602, {}))
            seen.add(ck)
    print(f"{tag} confirm: {len(jobs)} runs at 30 fps")
    rows = run_jobs(jobs, f"pool_exo_{tag}_c")
    save_rows(rows, RESULTS / f"pool_exo_{tag}_c_runs.csv")


def _read(tag: str) -> pd.DataFrame:
    parts = [pd.read_csv(RESULTS / f"pool_exo_{tag}_runs.csv")]
    p = RESULTS / f"pool_exo_{tag}_c_runs.csv"
    if p.exists():
        parts.append(pd.read_csv(p))
    d = pd.concat(parts, ignore_index=True)
    d["build"] = d["id"].str.replace(f"{tag}_", "", regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    return d


def gains(tag: str, seeds=None) -> pd.DataFrame:
    """Per (build, exotic, how): gain over the base and own part over the control, averaged over the
    seeds both were run on."""
    d = _read(tag)
    if seeds:
        d = d[d["seed"].isin(seeds)]
    lanes = _lanes()
    t = d.set_index(["build", "variant", "seed"])["threat"]
    pool = P.load()["builds"]
    rows = []
    for _, r in d[d["variant"].str.startswith("exo_")].iterrows():
        ex, how = r["variant"].split("~")
        b = t.get((r["build"], "base", r["seed"]))
        if b is None:
            continue
        slot = ex.split("_")[2]
        lane = lanes.get(ex, "")
        state = pool[r["build"]]
        same_lane = (slot == "tankmod" and lane == state["mod"]) or (slot != "tankmod" and lane == state["lanes"].get(slot))
        c = b if same_lane else t.get((r["build"], f"ctl~{slot}~{lane}", r["seed"]))
        rows.append(dict(build=r["build"], exotic=ex, how=how, seed=r["seed"], gain=r["threat"] - b,
                         own=(r["threat"] - c) if c is not None else float("nan")))
    g = pd.DataFrame(rows)
    return g.groupby(["build", "exotic", "how"]).agg(gain=("gain", "mean"), own=("own", "mean"), n=("gain", "size")).reset_index()


def report(tag: str) -> None:
    g = gains(tag)
    g.to_csv(RESULTS / f"pool_exotics_{tag}_all.csv", index=False)
    conf = g[g["n"] >= 2]
    best = conf.sort_values("gain", ascending=False).groupby("exotic").head(1)
    helps = g.groupby("exotic").apply(lambda x: int(((x["gain"] >= 0.3) & (x["own"] >= 0.3)).sum()), include_groups=False)
    best = best.set_index("exotic")
    best["builds_own_0.3"] = helps
    best["tried_in"] = g.groupby("exotic").size()
    best["rank"] = best.index.str.rsplit("_", n=1).str[1].astype(int)
    best["fuel"] = best.index.str.split("_").str[1]
    best["slot"] = best.index.str.split("_").str[2]
    best = best.sort_values(["fuel", "slot", "rank"])
    best.to_csv(RESULTS / f"pool_exotics_{tag}.csv")
    with pd.option_context("display.max_rows", 200, "display.width", 200):
        print(best[["build", "gain", "own", "builds_own_0.3", "tried_in"]].round(2).to_string())
    band = {1: (0.3, 0.8), 2: (0.5, 1.3), 3: (0.8, 2.0)}
    best["verdict"] = best.apply(lambda r: "under" if r["own"] < band[r["rank"]][0] else ("over" if r["own"] > band[r["rank"]][1] else "in"), axis=1)
    print("\nown part of the best home vs the rank's band:", best["verdict"].value_counts().to_dict())


if __name__ == "__main__":
    cmd = sys.argv[1]
    tag = sys.argv[2] if len(sys.argv) > 2 else "p083"
    {"screen": screen, "confirm": confirm, "report": report}[cmd](tag)
