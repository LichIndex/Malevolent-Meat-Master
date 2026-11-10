"""v0.9.32 lab: the forty Showroom builds at T5 (v0.9.28's crafted tier). Every build in ads0924_state.json
as the game assembles it, under relab0924's RULES and the v0.9.28 map rules (they're in the game now):
  t4    the control: lane parts and set pieces at T4, seeds 601-603
  t5    the same build at T5 (keystones and exotics stay T4: there are no T5 ones), seeds 601-603
and, on seeds 601-602, at T5: with its exotic upgrade (exo0924_e1's pick), with its best behavior, and
without its set, keystone or affixes.
    python3 tools/balance/t5lab0932.py run TAG
    python3 tools/balance/t5lab0932.py report TAG      # -> results/t5lab0932_TAG.json, printed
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
import confirm0924 as C  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
SEEDS_BASE = (601, 602, 603)
SEEDS_ABL = (601, 602)


def _kit(spec: dict, tier: int, behavior: str = "", swap: dict | None = None, quality: int = 4) -> dict:
    s = dict(spec)
    s["key"] = tuple(spec["key"]) if spec.get("key") else None
    beh = {}
    if behavior:
        slot = "nozzle" if not s["key"] or s["key"][0] != "nozzle" else "line"
        beh = {slot: behavior}
    old = dict(B.QAFFIXES)
    B.QAFFIXES[4] = max(3, len(s["aff"]))
    try:
        return B.build_kit(s, quality=quality, tier=tier, behaviors=beh, swap=swap)
    finally:
        B.QAFFIXES.clear()
        B.QAFFIXES.update(old)


def variants(bid: str, spec: dict, exo: dict, beh: dict) -> dict:
    out = {"t4": _kit(spec, 4), "t5": _kit(spec, 5)}
    x = (exo.get(bid) or {}).get("exotic", "")
    if x:
        out["up"] = _kit(spec, 5, swap={x.split("_")[2]: x})
    if beh.get(bid):
        out["mut"] = _kit(spec, 5, max(sorted(beh[bid]), key=lambda k: beh[bid][k]))
    out["noset"] = _kit(dict(spec, set=""), 5)
    if spec["key"]:
        out["nokey"] = _kit(dict(spec, key=None), 5)
    out["noaff"] = _kit(spec, 5, quality=1)
    return out


def run(tag: str, only: str = "") -> None:
    L.FPS = "30"
    exo = json.loads((RESULTS / "exo0924_e1.json").read_text())
    beh = C.behaviors()
    jobs = []
    for bid, spec in C.specs().items():
        vs = variants(bid, spec, exo, beh)
        if only == "t3":
            vs = {"t3": _kit(spec, 3)}
        elif only == "t5":                       # a T5 candidate: the tier table as it is on disk now
            vs = {"t5": _kit(spec, 5)}
        elif only == "aff4":                     # a T5 candidate: a fourth affix line on every T5 part
            pref = ["potent", "pressurized", "recycling", "sticky", "catalytic", "cooled", "bulging", "searing"]
            extra = next(a for a in pref if a not in spec["aff"])
            sp4 = dict(spec, aff=list(spec["aff"]) + [extra])
            vs = {"t5": _kit(sp4, 5)}
        for name, kit in vs.items():
            for s in (SEEDS_BASE if name in ("t3", "t4", "t5") else SEEDS_ABL):
                j = job(f"{tag}_{bid}__{name}_{s}", kit, s, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                j["overrides"] = R.RULES
                jobs.append(j)
    print(f"{tag}: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"t5lab0932_{tag}"), RESULTS / f"t5lab0932_{tag}_runs.csv")


def report(tag: str) -> dict:
    d = pd.read_csv(RESULTS / f"t5lab0932_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    sp = C.specs()
    out = {}
    for bid, g in d.groupby("build"):
        t4 = g[g["variant"] == "t4"].set_index("seed")["threat"].astype(float)
        t5 = g[g["variant"] == "t5"].set_index("seed")["threat"].astype(float)
        row = {"arch": sp[bid]["arch"], "set": sp[bid]["set"], "key": (sp[bid]["key"] or ("", ""))[1],
               "key_slot": (sp[bid]["key"] or ("", ""))[0], "dest": sp[bid]["dest"],
               "t4": round(float(t4.mean()), 2), "t5": round(float(t5.mean()), 2), "t5_gain": round(float(t5.mean() - t4.mean()), 2)}
        for v, col in (("noset", "set"), ("nokey", "keystone"), ("noaff", "affixes"), ("up", "exotic"), ("mut", "behavior")):
            e = g[g["variant"] == v]
            if not e.empty:
                diff = sum(float(r["threat"]) - float(t5[str(r["seed"])]) for _, r in e.iterrows()) / len(e)
                row[col] = round(-diff if v in ("noset", "nokey", "noaff") else diff, 2)
        out[bid] = row
    (RESULTS / f"t5lab0932_{tag}.json").write_text(json.dumps(out, indent=1))
    df = pd.DataFrame(out).T
    for c in ("t4", "t5", "t5_gain", "set", "keystone", "affixes", "exotic", "behavior"):
        if c in df:
            df[c] = pd.to_numeric(df[c], errors="coerce")
    df = df.sort_values("t5", ascending=False)
    with pd.option_context("display.width", 220, "display.max_rows", 80):
        print(df.to_string())
        for c in ("t4", "t5", "t5_gain"):
            print("%s: mean %.2f  sd %.2f  min %.2f  max %.2f" % (c, df[c].mean(), df[c].std(), df[c].min(), df[c].max()))
        for c in ("set", "keystone", "affixes", "exotic", "behavior"):
            if c in df:
                col = df[c].dropna()
                print("at T5 %s is worth: mean %.2f  sd %.2f  min %.2f  max %.2f (%d builds)" % (c, col.mean(), col.std(), col.min(), col.max(), len(col)))
        print("\nby style:")
        print(df.groupby("arch")[["t4", "t5", "t5_gain"]].mean().round(2).to_string())
        print("\nby keystone (worth at T5, and the T5 gain):")
        print(df.groupby("key")[["keystone", "t5_gain"]].agg(["mean", "count"]).round(2).to_string())
        print("\nby keystone slot (T5 gain):")
        print(df.groupby("key_slot")["t5_gain"].agg(["mean", "count"]).round(2).to_string())
    return out


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "")
    else:
        report(sys.argv[2])
