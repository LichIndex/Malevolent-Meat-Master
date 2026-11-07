"""v0.8.3 prep: keystones and set bonuses across the 60-build pool (tools/balance/pool_builds.py).

keys - each of the 8 keystones in every pool build, in its own slot. Where the build already has a
       keystone in that slot it's swapped; anywhere else it's added (a second keystone takes the
       place of a set piece, and every build keeps at least 4). A keystone's own part is the build
       with it minus the build with a plain part there: the tuned build itself, or for its own
       keystone's slot the build with no keystone ("nokey").
sets - each of the 15 sets in every pool build, worn in every slot but the keystone's on the build's
       lanes. A set's own part is the build with it minus the build with no set at all ("noset":
       plain T4 parts on the same lanes).

Screened on seed 601 at 30 fps, then each item's best 4 builds confirmed on seed 602.

    python3 tools/balance/pool_items.py screen  keys|sets [tag]
    python3 tools/balance/pool_items.py confirm keys|sets [tag]
    python3 tools/balance/pool_items.py report  keys|sets [tag]
"""
from __future__ import annotations

import copy
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import pool_builds as P  # noqa: E402
from labcore import content, item, job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
TOP = 4


def _spec(s: dict) -> dict:
    s = copy.deepcopy(s)
    s["key"] = tuple(s["key"]) if s.get("key") else None
    return s


def _keys() -> dict:
    return {k: v["slot"] for k, v in content()["keystones"].items()}


def plan(kind: str, state: dict) -> dict:
    """{(bid, variant): (kit, control_variant)}; control None = the item's gain is its own part."""
    out = {}
    keys = _keys()
    for bid, raw in state["builds"].items():
        spec = _spec(raw)
        out[(bid, "base")] = (B.build_kit(spec), None)
        if kind == "keys":
            nk = dict(spec, key=None)
            out[(bid, "nokey")] = (B.build_kit(nk), None)
            own = spec["key"]
            for kid, slot in keys.items():
                if own and own[1] == kid:
                    out[(bid, "key~" + kid)] = (B.build_kit(spec), "nokey")
                    continue
                if own and own[0] == slot:                        # swap the build's keystone
                    s = dict(spec, key=(slot, kid))
                    if not P.fits(dict(raw, key=[slot, kid])):
                        continue
                    out[(bid, "key~" + kid)] = (B.build_kit(s), "nokey")
                    continue
                if slot == "chassis" and len(spec["fuels"]) > 3:  # the Gatling Drum's three mounts
                    continue
                if slot == "tankmod":
                    k = B.build_kit(spec)
                    mod_aff = k["tanks"][0][1][2] if k["tanks"][0][1] else []
                    k["tanks"][0][1] = item("key_" + kid, 4, mod_aff)
                else:
                    k = B.build_kit(spec, swap={slot: "key_" + kid})
                out[(bid, "key~" + kid)] = (k, "base")
        elif kind == "sets":
            out[(bid, "noset")] = (B.build_kit(dict(spec, set=None)), None)
            for sid in content()["sets"]:
                k = B.build_kit(spec) if sid == spec["set"] else B.build_kit(dict(spec, set=sid))
                out[(bid, "set~" + sid)] = (k, "noset")
        else:
            raise SystemExit("keys or sets")
    return out


def _j(tag, bid, variant, kit, spec, seed):
    return job(f"{tag}_{bid}__{variant}_{seed}", kit, seed, dest=spec["dest"], cap=CAP, start_threat=B.START_THREAT,
               upgrades={"workbench": 8}, tags={"build": bid, "variant": variant})


def screen(kind: str, tag: str) -> None:
    L.FPS = "30"
    state = P.load()
    pl = plan(kind, state)
    jobs = [_j(tag, bid, v, k, state["builds"][bid], 601) for (bid, v), (k, _) in pl.items()]
    print(f"{tag} {kind} screen: {len(jobs)} runs at 30 fps")
    rows = run_jobs(jobs, f"pool_{kind}_{tag}")
    save_rows(rows, RESULTS / f"pool_{kind}_{tag}_runs.csv")


def _read(kind: str, tag: str) -> pd.DataFrame:
    parts = [pd.read_csv(RESULTS / f"pool_{kind}_{tag}_runs.csv")]
    p = RESULTS / f"pool_{kind}_{tag}_c_runs.csv"
    if p.exists():
        parts.append(pd.read_csv(p))
    d = pd.concat(parts, ignore_index=True)
    d["build"] = d["id"].str.replace(f"{tag}_", "", regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    return d


def gains(kind: str, tag: str, seeds=None) -> pd.DataFrame:
    state = P.load()
    pl = plan(kind, state)
    d = _read(kind, tag)
    if seeds:
        d = d[d["seed"].isin(seeds)]
    t = d.set_index(["build", "variant", "seed"])["threat"]
    rows = []
    for _, r in d[d["variant"].str.contains("~")].iterrows():
        ctl = pl.get((r["build"], r["variant"]), (None, None))[1]
        b = t.get((r["build"], "base", r["seed"]))
        c = t.get((r["build"], ctl, r["seed"])) if ctl else b
        if b is None or c is None:
            continue
        rows.append(dict(build=r["build"], item=r["variant"].split("~")[1], seed=r["seed"],
                         gain=r["threat"] - b, own=r["threat"] - c))
    g = pd.DataFrame(rows)
    return g.groupby(["build", "item"]).agg(gain=("gain", "mean"), own=("own", "mean"), n=("own", "size")).reset_index()


def confirm(kind: str, tag: str) -> None:
    L.FPS = "30"
    state = P.load()
    pl = plan(kind, state)
    g = gains(kind, tag, seeds=["601"])
    pick = g.sort_values("own", ascending=False).groupby("item").head(TOP)
    want = set()
    for _, r in pick.iterrows():
        v = ("key~" if kind == "keys" else "set~") + r["item"]
        want |= {(r["build"], v), (r["build"], "base")}
        ctl = pl[(r["build"], v)][1]
        if ctl:
            want.add((r["build"], ctl))
    jobs = [_j(tag, bid, v, pl[(bid, v)][0], state["builds"][bid], 602) for bid, v in sorted(want)]
    print(f"{tag} {kind} confirm: {len(jobs)} runs at 30 fps")
    rows = run_jobs(jobs, f"pool_{kind}_{tag}_c")
    save_rows(rows, RESULTS / f"pool_{kind}_{tag}_c_runs.csv")


def report(kind: str, tag: str) -> None:
    g = gains(kind, tag)
    g.to_csv(RESULTS / f"pool_{kind}_{tag}_all.csv", index=False)
    first = gains(kind, tag, seeds=["601"])
    s = first.groupby("item").agg(mean_own=("own", "mean"), median_own=("own", "median"),
                                  helps=("own", lambda x: int((x >= 0.3).sum())), tried=("own", "size"))
    best = g[g["n"] >= 2].sort_values("own", ascending=False).groupby("item").head(1).set_index("item")
    s["best_build"] = best["build"]
    s["best_own_2seeds"] = best["own"].round(2)
    state = P.load()["builds"]
    if kind == "keys":
        s["worn_in_pool"] = pd.Series([b["key"][1] for b in state.values() if b.get("key")]).value_counts()
    else:
        s["worn_in_pool"] = pd.Series([b["set"] for b in state.values()]).value_counts()
    s = s.fillna({"worn_in_pool": 0}).sort_values("mean_own", ascending=False)
    s.to_csv(RESULTS / f"pool_{kind}_{tag}.csv")
    with pd.option_context("display.width", 200, "display.max_rows", 100):
        print(s.round(2).to_string())


if __name__ == "__main__":
    cmd, kind = sys.argv[1], sys.argv[2]
    tag = sys.argv[3] if len(sys.argv) > 3 else "p083"
    {"screen": screen, "confirm": confirm, "report": report}[cmd](kind, tag)
