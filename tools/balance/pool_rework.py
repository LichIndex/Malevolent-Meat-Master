"""v0.8.6: the rework proposal re-tested on the 60-build pool (rework_lab.py did it on the 15 ads).

    python3 tools/balance/pool_rework.py exo  proposals/x.json tag   # reworked exotics in their best 3 pool builds
    python3 tools/balance/pool_rework.py aff  proposals/x.json tag   # reworked affixes / behaviors in every pool build
    python3 tools/balance/pool_rework.py lane proposals/x.json tag   # a lane retune (the Vent Cowl) in every pool build
    python3 tools/balance/pool_rework.py report tag

All at 30 fps (it tracks 60 within the seed noise) against the exotic screen's runs (pool_exo_p083):
the same builds, seeds and code, so its bases and controls are reused; what it lacks is run.

exo:  each exotic the proposal changes, in the 3 pool builds where it gained most (its p083 placement),
      seeds 601 and 602. New gain = against p083's base; own part = against p083's control (a plain T4
      part on its lane; for a tank mod the build itself, see below). Tank-mod exotics' p083 controls
      put the plain mod on every tank, so their "own" there is inflated in multi-tank builds: for them
      this reports the gain over the build's own mod.
aff:  every pool build with the reworked affix as a 4th on every gun part (where it isn't carried) and
      every carrier as it is, both under the proposal, seed 601 (the base is p083's, 601).
lane: every pool build whose shroud isn't a keystone: on Vent, with and without the proposal, seed 601.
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
import pool_exotics as X  # noqa: E402
import rework_lab as R  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
BASE_TAG = "p083"


def _j(tag, bid, variant, kit, spec, seed, ov=None):
    j = job(f"{tag}_{bid}__{variant}_{seed}", kit, seed, dest=spec["dest"], cap=CAP, start_threat=B.START_THREAT,
            upgrades={"workbench": 8}, tags={"build": bid, "variant": variant})
    if ov:
        j["overrides"] = ov
    return j


def _have(tag=BASE_TAG) -> set:
    d = X._read(tag)
    return set(zip(d["build"], d["variant"], d["seed"].astype(str)))


def exo_jobs(prop: dict, tag: str) -> list:
    full = P.load()
    state = full["builds"]
    allg = pd.read_csv(RESULTS / f"pool_exotics_{BASE_TAG}_all.csv")
    var, ctl = X.plan(full)
    lanes = X._lanes()
    have = _have()
    jobs, seen = [], set()
    for ex, ch in prop.get("exotics", {}).items():
        ov = {"exotics": {ex: ch}}
        rows = allg[allg["exotic"] == ex].sort_values("gain", ascending=False).head(3)
        slot = ex.split("_")[2]
        for _, r in rows.iterrows():
            bid, how = r["build"], r["how"]
            spec = state[bid]
            k = var.get((bid, ex, how))
            if k is None:
                continue
            for s in ("601", "602"):
                jobs.append(_j(tag, bid, f"{ex}~{how}", k, spec, int(s), ov))
                # what p083 lacks for this pairing: its base, its control
                if (bid, "base", s) not in have and ("base", bid, s) not in seen:
                    jobs.append(_j(tag + "x", bid, "base", B.build_kit(X._spec(spec)), spec, int(s)))
                    seen.add(("base", bid, s))
                lane = lanes.get(ex, "")
                ck = (bid, slot, lane)
                if ck in ctl and (bid, f"ctl~{slot}~{lane}", s) not in have and (ck, s) not in seen:
                    jobs.append(_j(tag + "x", bid, f"ctl~{slot}~{lane}", ctl[ck], spec, int(s)))
                    seen.add((ck, s))
    return jobs


def aff_jobs(prop: dict, tag: str) -> list:
    state = P.load()["builds"]
    jobs = []
    with R._AffixRanges(prop):
        for bid, raw in state.items():
            spec = dict(raw)
            for a in prop.get("affixes", {}):
                if a in spec["aff"]:
                    jobs.append(_j(tag, bid, f"carrier_{a}", P.kit(spec), spec, 601, prop))
                else:
                    s2 = dict(spec, aff=list(spec["aff"]) + [a])
                    jobs.append(_j(tag, bid, f"add_{a}", P.kit(s2), spec, 601, prop))
            for b in prop.get("behaviors", {}):
                jobs.append(_j(tag, bid, f"beh_{b}", P.kit(spec, b), spec, 601, prop))
    return jobs


def lane_jobs(prop: dict, tag: str, lane: str = "vent", slot: str = "shroud") -> list:
    state = P.load()["builds"]
    jobs = []
    for bid, raw in state.items():
        spec = X._spec(raw)
        if spec["key"] and spec["key"][0] == slot:
            continue
        on = spec["lanes"][slot] == lane
        kit = B.build_kit(spec) if on else B.build_kit(spec, swap={slot: lane})
        if not on:
            jobs.append(_j(tag, bid, "lane", kit, raw, 601))
        jobs.append(_j(tag, bid, "laneR", kit, raw, 601, prop))
    return jobs


def _runs(tag: str) -> pd.DataFrame:
    parts = [X._read(BASE_TAG)]
    extra = [p.name[len("pool_rework_"):-len("_runs.csv")] for p in RESULTS.glob("pool_rework_*x_runs.csv")]
    for t in [tag] + extra:
        p = RESULTS / f"pool_rework_{t}_runs.csv"
        if p.exists():
            d = pd.read_csv(p)
            d["build"] = d["id"].str.replace(f"{t}_", "", n=1, regex=False).str.split("__").str[0]
            d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
            d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
            d["src"] = t
            parts.append(d)
    out = pd.concat(parts, ignore_index=True)
    out["seed"] = out["seed"].astype(str)
    out["src"] = out["src"].fillna(BASE_TAG)
    out.loc[out["src"].str.endswith("x"), "src"] = BASE_TAG          # extra bases and controls count as p083's
    return out


def report(tag: str) -> pd.DataFrame:
    d = _runs(tag)
    lanes = X._lanes()
    state = P.load()["builds"]
    base = d[(d["variant"] == "base")].groupby(["build", "seed"])["threat"].mean()
    ctl = d[d["variant"].str.startswith("ctl~")].groupby(["build", "variant", "seed"])["threat"].mean()
    old = d[(d["src"] == BASE_TAG) & d["variant"].str.startswith("exo_")].groupby(["build", "variant", "seed"])["threat"].mean()
    new = d[(d["src"] == tag)]
    rows = []
    for (bid, v), g in new[new["variant"].str.startswith("exo_")].groupby(["build", "variant"]):
        ex = v.split("~")[0]
        slot = ex.split("_")[2]
        lane = lanes.get(ex, "")
        same = (slot == "tankmod") or lane == state[bid]["lanes"].get(slot)
        for s, t in zip(g["seed"], g["threat"]):
            b = base.get((bid, s))
            c = b if same else ctl.get((bid, f"ctl~{slot}~{lane}", s))
            o = old.get((bid, v, s))
            rows.append(dict(exotic=ex, build=bid, seed=s, new_gain=t - b if b is not None else None,
                             new_own=t - c if c is not None else None,
                             old_gain=o - b if (o is not None and b is not None) else None,
                             old_own=o - c if (o is not None and c is not None) else None))
    r = pd.DataFrame(rows)
    if r.empty:
        print("no exotic rows")
        return r
    s = r.groupby(["exotic", "build"])[["old_own", "new_own", "old_gain", "new_gain"]].mean().reset_index()
    best = s.sort_values("new_own", ascending=False).groupby("exotic").head(1).set_index("exotic")
    best["rank"] = best.index.str.rsplit("_", n=1).str[1].astype(int)
    band = {1: (0.3, 0.8), 2: (0.5, 1.3), 3: (0.8, 2.0)}
    best["band"] = best["rank"].map(lambda k: "%.1f-%.1f" % band[k])
    best["verdict"] = best.apply(lambda q: "under" if q["new_own"] < band[q["rank"]][0] else ("over" if q["new_own"] > band[q["rank"]][1] else "in"), axis=1)
    best.to_csv(RESULTS / f"pool_rework_{tag}.csv")
    with pd.option_context("display.width", 220, "display.max_rows", 200):
        print(best.round(2).to_string())
    return best


def aff_report(tag: str) -> pd.DataFrame:
    d = _runs(tag)
    base = d[(d["variant"] == "base") & (d["seed"] == "601")].groupby("build")["threat"].mean()
    new = d[d["src"] == tag]
    new = new[~new["variant"].str.startswith("exo_")]
    new = new.assign(gain=new.apply(lambda q: q["threat"] - base.get(q["build"], float("nan")), axis=1))
    s = new.groupby("variant")["gain"].agg(["mean", "count", lambda x: int((x >= 0.3).sum()), "max"]).round(2)
    s.columns = ["mean", "builds", "helped", "max"]
    s.to_csv(RESULTS / f"pool_rework_{tag}_aff.csv")
    print(s.to_string())
    return s


def main(argv):
    cmd = argv[1]
    L.FPS = "30"
    if cmd in ("exo", "aff", "lane"):
        prop = json.loads(Path(argv[2]).read_text())
        tag = argv[3]
        jobs = {"exo": exo_jobs, "aff": aff_jobs, "lane": lane_jobs}[cmd](prop, tag)
        mine = [j for j in jobs if j["id"].startswith(tag + "_")]
        extra = [j for j in jobs if not j["id"].startswith(tag + "_")]
        print(f"{tag} {cmd}: {len(mine)} runs, plus {len(extra)} missing bases/controls, at 30 fps")
        if extra:
            save_rows(run_jobs(extra, f"pool_rework_{tag}x"), RESULTS / f"pool_rework_{tag}x_runs.csv")
        save_rows(run_jobs(mine, f"pool_rework_{tag}"), RESULTS / f"pool_rework_{tag}_runs.csv")
    elif cmd == "report":
        report(argv[2])
    elif cmd == "affreport":
        aff_report(argv[2])


if __name__ == "__main__":
    main(sys.argv)
