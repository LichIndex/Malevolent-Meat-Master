"""LAB (v0.9.42): every exotic's worth in the finished structure, on a bench of four builds and three seeds.
Worth = the build with the exotic minus the same build with its lane's plain T5 part in that slot.
    python3 tools/balance/bal0942.py run TAG numbers.json [xid-substring ...]
    python3 tools/balance/bal0942.py report TAG [TAG ...]      (later tags win, exotic by exotic)
"""
from __future__ import annotations
import json
import sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
sys.path.insert(0, str(ROOT / "tools" / "showroom"))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import build_search as BS  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = tuple(int(x) for x in __import__("os").environ.get("LAB_SEEDS", "601,602,603").split(","))
N_BUILDS = 4
TARGET = 2.8
SKIP_SETS = {"bandolier"}
# the five-piece effects as they were when the base runs were made (the tuning rounds hold them still)
OLD_T5 = {"FLARE_T5": 0.08, "T5FX_ROUND_WINDOW": 8.0,
          "T5FX_DEF": {"far": {"target": "far", "mult": 2.5}, "hot": {"when": "hot", "mult": 2.0, "noheat": 1.0},
                       "low": {"when": "low", "mult": 2.0, "free": 1.0}, "swap": {"when": "swap", "mult": 2.0, "free": 1.0}},
          "T5FX_KIND_CHANCE": {"far": 0.08, "hot": 0.10, "low": 0.02, "swap": 0.015}}
import os
HOLD_T5 = os.environ.get("LAB_OLD_T5", "1") == "1"
BASE = os.environ.get("LAB_BASE", "y")


JUGGLERS = {"bandolier", "last_call", "moonshine_run", "potluck", "test_kitchen"}
_S2 = None


def best_key(sid: str, fuel: str, slot: str):
    """The keystone the build search liked best for the set and fuel (else for the set), not in the exotic's slot."""
    global _S2
    if _S2 is None:
        _S2 = pd.read_csv(BS.RES / "s2.csv").set_index("name")["threat"]
    ok = [k for k in BS.keys_of(BS.style_of(sid)) if k[0] != slot and k[1] != "reaction_chamber"]
    if not ok:
        return None
    def score(k):
        v = _S2.get(f"{sid}|{fuel}|{k[1]}")
        if v is not None:
            return float(v) + 100.0
        vs = [float(x) for n, x in _S2.items() if n.split("|")[0] == sid and n.split("|")[2] == k[1]]
        return sum(vs) / len(vs) if vs else 0.0
    return sorted(ok, key=score, reverse=True)[0]


def bench(fuel: str, slot: str) -> list:
    """Four two-fuel builds that lead with the fuel: the sets it does best in, two a style at most, each with
    the keystone the build search liked (never in the exotic's slot). The three-fuel Juggler sets are left out:
    their builds fire the lead fuel a third of the time or less."""
    s1 = pd.read_csv(BS.RES / "s1.csv").set_index("name")["threat"]
    ranked = sorted([(float(v), k.split("|")[0]) for k, v in s1.items() if k.split("|")[1] == fuel], reverse=True)
    out, per_style = [], {}
    for _, sid in ranked:
        if sid in JUGGLERS:
            continue
        st = BS.style_of(sid)
        if per_style.get(st, 0) >= 2:
            continue
        key = best_key(sid, fuel, slot)
        if key is None:
            continue
        per_style[st] = per_style.get(st, 0) + 1
        out.append((sid, key))
        if len(out) == N_BUILDS:
            break
    return out


def all_xids() -> list:
    return [(f, w, slot, f"exo_{w}_{slot}_{BS.KEEP[slot]}") for f, w in BS.WORD.items() for slot in BS.SLOTS]


def make_jobs(tag: str, numbers: dict, only=None) -> tuple:
    base, new = [], []
    for fuel, w, slot, xid in all_xids():
        if only and not any(o in xid for o in only):
            continue
        for sid, key in bench(fuel, slot):
            sp = BS.spec(sid, fuel, key, (xid, slot))
            for s in SEEDS:
                tags = {"xid": xid, "build": f"{sid}|{key[1]}", "s": s}
                jb = job(f"{BASE}_{xid}_{sid}_{s}", BS.kit(sp, 5, True), s, dest=sp["dest"], cap=BS.CAP, start_threat=B.START_THREAT,
                         upgrades={"workbench": 8}, tags=tags)
                jb["overrides"] = BS.overrides(dict(sp, exo=None), numbers)
                if HOLD_T5:
                    jb["overrides"]["rules"].update(OLD_T5)
                base.append(jb)
                jn = job(f"{tag}_{xid}_{sid}_{s}", BS.kit(sp, 5, False), s, dest=sp["dest"], cap=BS.CAP, start_threat=B.START_THREAT,
                         upgrades={"workbench": 8}, tags=tags)
                jn["overrides"] = BS.overrides(sp, numbers)
                if HOLD_T5:
                    jn["overrides"]["rules"].update(OLD_T5)
                new.append(jn)
    return base, new


def run(tag: str, numbers: dict, only=None) -> None:
    L.FPS = "30"
    base, new = make_jobs(tag, numbers, only)
    zp = RESULTS / f"bal0942_{BASE}_runs.csv"
    have = set(pd.read_csv(zp)["id"]) if zp.exists() else set()
    todo = [j for j in base if j["id"] not in have]
    if todo:
        rows = run_jobs(todo, f"bal0942_{BASE}_{tag}", quiet=True)
        old = pd.read_csv(zp) if zp.exists() else None
        save_rows(rows, RESULTS / "bal0942_ztmp.csv")
        d = pd.read_csv(RESULTS / "bal0942_ztmp.csv")
        (pd.concat([old, d]) if old is not None else d).to_csv(zp, index=False)
    z = pd.read_csv(zp)
    stuck = set(z[z["wall_ms"].astype(float) > 100000]["id"])          # a base that hung: its pair tells nothing
    new = [j for j in new if BASE + "_" + j["id"][len(tag) + 1:] not in stuck]
    print(f"{tag}: {len(new)} runs", flush=True)
    save_rows(run_jobs(new, f"bal0942_{tag}", quiet=True), RESULTS / f"bal0942_{tag}_runs.csv")


def worth(tags: list) -> pd.DataFrame:
    z = pd.read_csv(RESULTS / f"bal0942_{BASE}_runs.csv").drop_duplicates("id", keep="last")
    base = {(r["xid"], r["build"], int(r["s"])): float(r["threat"]) for _, r in z.iterrows()}
    rows = {}
    for t in tags:
        d = pd.read_csv(RESULTS / f"bal0942_{t}_runs.csv").drop_duplicates("id", keep="last")
        for xid, g in d.groupby("xid"):
            gains = {}
            for _, r in g.iterrows():
                if float(r["wall_ms"]) > 100000:
                    continue
                gains.setdefault(r["build"].split("|")[0], []).append(float(r["threat"]) - base[(r["xid"], r["build"], int(r["s"]))])
            per = {b: sum(v) / len(v) for b, v in gains.items()}
            allg = [x for v in gains.values() for x in v]
            rows[xid] = {"xid": xid, "tag": t, "mean": round(sum(allg) / len(allg), 2), "lo_build": round(min(per.values()), 1),
                         "hi_build": round(max(per.values()), 1), "n": len(allg),
                         "stuck": int((g["wall_ms"].astype(float) > 110000).sum()),
                         "builds": " ".join("%s:%+.1f" % (b[:9], v) for b, v in per.items())}
    return pd.DataFrame(list(rows.values())).set_index("xid").sort_index()


def report(tags: list) -> pd.DataFrame:
    g = worth(tags)
    with pd.option_context("display.width", 250, "display.max_rows", 100, "display.max_colwidth", 80):
        print(g.to_string())
    m = g["mean"]
    print("mean %.2f  min %.2f  max %.2f | outside %.1f±1: %d, outside ±2: %d" % (
        m.mean(), m.min(), m.max(), TARGET, ((m - TARGET).abs() > 1).sum(), ((m - TARGET).abs() > 2).sum()))
    g.to_csv(RESULTS / f"bal0942_{tags[-1]}_report.csv")
    return g


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], json.loads(Path(sys.argv[3]).read_text()), sys.argv[4:] or None)
    else:
        report(sys.argv[2:])
