"""v0.9.24 (the parts): the re-picked ads confirmed under the proposed rules. Every build in
ads0924_state.json as the game assembles it (base, seeds 601-603), then on seeds 601-602: with its
exotic upgrade (ad_pool_a099's pick) in that slot, with its best behavior (the affix round's beh_ runs)
on the nozzle, and without its set, keystone or affixes. The job overrides are relab0924's RULES, so
the numbers are the ones the Showroom will print under the proposed balance.
    python3 tools/balance/confirm0924.py run TAG
    python3 tools/balance/confirm0924.py report TAG     # -> results/lab0924_TAG.json (+ beh_TAG.json)
"""
from __future__ import annotations
import json
import sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import lab0924 as X  # noqa: E402
import relab0924 as R  # noqa: E402
import pool_builds as P  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
UPS = Path(__file__).resolve().parent.parent / "showroom" / "ad_pool_a099.json"
SEEDS_BASE = (601, 602, 603)
SEEDS_ABL = (601, 602)


def specs() -> dict:
    st = json.loads(R.STATE.read_text())["builds"]
    out = {}
    for bid, s in st.items():
        s = dict(s)
        s["key"] = tuple(s["key"]) if s.get("key") else None
        out[bid] = s
    return out


def behaviors() -> dict:
    """build -> {behavior: gain} from the affix round's beh_ runs."""
    g = P._gains("pool_aff0")
    g = g[g["variant"].str.startswith("beh_")]
    out = {}
    for b, gb in g.groupby("build"):
        out[b] = {r["variant"][4:]: round(float(r["gain"]), 2) for _, r in gb.iterrows()}
    return out


def variants(bid: str, spec: dict, ups: dict, beh: dict) -> dict:
    out = {"base": P.kit(spec)}
    exo = (ups.get(bid, {}).get("upgrade") or {}).get("exotic", "")
    if exo:
        slot = exo.split("_")[2]
        old = dict(B.QAFFIXES)
        B.QAFFIXES[4] = max(3, len(spec["aff"]))
        try:
            out["up"] = B.build_kit(spec, swap={slot: exo})
        finally:
            B.QAFFIXES.clear()
            B.QAFFIXES.update(old)
    if beh.get(bid):
        best = max(sorted(beh[bid]), key=lambda k: beh[bid][k])
        out["mut"] = P.kit(spec, best)
    out["noset"] = P.kit(dict(spec, set=""))
    if spec["key"]:
        out["nokey"] = P.kit(dict(spec, key=None))
    out["noaff"] = B.build_kit(spec, quality=1)
    return out


def run(tag: str) -> None:
    L.FPS = "30"
    ups = json.loads(UPS.read_text())
    exo = RESULTS / "exo0924_e1.json"                   # the exotic round's picks, when it has run
    if not exo.exists() and (RESULTS / "exo0924_e1_runs.csv").exists():
        import exo0924
        exo0924.report("e1")
    if exo.exists():
        ups = {b: {"upgrade": {"exotic": v["exotic"]}} for b, v in json.loads(exo.read_text()).items()}
    beh = behaviors()
    jobs = []
    for bid, spec in specs().items():
        for name, kit in variants(bid, spec, ups, beh).items():
            for s in (SEEDS_BASE if name == "base" else SEEDS_ABL):
                j = job(f"{tag}_{bid}__{name}_{s}", kit, s, dest=spec["dest"], cap=X.CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                j["overrides"] = R.RULES
                jobs.append(j)
    print(f"{tag}: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"lab0924_{tag}"), RESULTS / f"lab0924_{tag}_all_runs.csv")


def report(tag: str) -> dict:
    d = pd.read_csv(RESULTS / f"lab0924_{tag}_all_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    sp = specs()
    beh = behaviors()
    out = {}
    for bid, g in d.groupby("build"):
        base = g[g["variant"] == "base"].set_index("seed")["threat"]
        row = {"arch": sp[bid]["arch"], "set": sp[bid]["set"], "key": (sp[bid]["key"] or ("", ""))[1], "lab": round(float(base.mean()), 2)}
        for v, col in (("noset", "noset"), ("nokey", "nokey"), ("noaff", "noaff"), ("up", "upgrade_gain"), ("mut", "mut_gain")):
            e = g[g["variant"] == v]
            if not e.empty:
                diff = sum(float(r["threat"]) - float(base[str(r["seed"])]) for _, r in e.iterrows()) / len(e)
                row[col] = round(-diff if v in ("noset", "nokey", "noaff") else diff, 2)
        if beh.get(bid):
            row["mut"] = max(sorted(beh[bid]), key=lambda k: beh[bid][k])
        out[bid] = row
    (RESULTS / f"lab0924_{tag}.json").write_text(json.dumps(out, indent=1))
    (RESULTS / f"beh_{tag}.json").write_text(json.dumps(beh, indent=1))
    df = pd.DataFrame(out).T
    for c in ("lab", "noset", "nokey", "noaff", "upgrade_gain", "mut_gain"):
        if c in df:
            df[c] = pd.to_numeric(df[c], errors="coerce")
    df = df.sort_values("lab", ascending=False)
    with pd.option_context("display.width", 200, "display.max_rows", 80):
        print(df.to_string())
        print("\nlab: mean %.2f  sd %.2f  min %.2f  max %.2f" % (df["lab"].mean(), df["lab"].std(), df["lab"].min(), df["lab"].max()))
        for c, name in (("noset", "the set"), ("nokey", "the keystone"), ("noaff", "the affixes"), ("upgrade_gain", "the exotic"), ("mut_gain", "the behavior")):
            if c in df:
                col = df[c].dropna()
                print("%s is worth: mean %.2f  sd %.2f  min %.2f  max %.2f (%d builds)" % (name, col.mean(), col.std(), col.min(), col.max(), len(col)))
        print("\nby style:")
        print(df.groupby("arch")["lab"].agg(["mean", "min", "max"]).round(2).to_string())
        print("\nby set:")
        print(df.groupby("set")["lab"].agg(["mean", "min", "max"]).round(2).to_string())
        print("\nby keystone (worth):")
        print(df[df["key"] != ""].groupby("key")["nokey"].agg(["mean", "min", "max", "count"]).round(2).to_string())
    return out


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2])
    else:
        report(sys.argv[2])
