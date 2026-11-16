"""LAB (v0.9.72): every Showroom build flown again on the game as it stands.
    python3 tools/balance/ads0972.py fly        # 36 builds x (T5, T4, T5 without exotic / keystone / set / affixes) x 3 seeds
    python3 tools/balance/ads0972.py fill       # builds0972.json: lab figures, what each part is worth, the channels
"""
from __future__ import annotations
import json, sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
sys.path.insert(0, str(ROOT / "tools" / "showroom"))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import build_search as BS  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
NUMS = json.loads((RESULTS / "bal0942_final_numbers.json").read_text())
SRC, OUT = BS.OUT / "builds0970.json", BS.OUT / "builds0972.json"
SEEDS = (601, 602, 603)
VARIANTS = ("t5", "t4", "noexo", "nokey", "noset", "noaff")
CHANNELS = ("burn:gun", "burn:set", "burn:exotic", "burn:reaction", "burn:gear", "burn:spread", "flash", "blast", "reaction", "exotic", "set", "gear", "overkill")


def fly() -> list:
    jobs = []
    for b in json.load(open(SRC)):
        for v in VARIANTS:
            if v == "nokey" and not b.get("key"):
                continue
            sp = dict(b)
            if v == "noset":
                sp["set"] = None
            if v == "noaff":
                sp["aff"] = []
            k = BS.kit(sp, 4 if v == "t4" else 5, v == "noexo")
            if v == "nokey":
                slot = b["key"][0]
                k["parts"][slot] = B.item(f"{slot}_{b['lanes'][slot]}_t5", 4, k["parts"][slot][2], "")
            for s in SEEDS:
                j = L.job(f"{v}|{b['id']}|{s}|b", k, s, dest=b["dest"], cap=3000.0, start_threat=16.0, upgrades={"workbench": 8}, tags={})
                j["overrides"] = BS.overrides(b if v != "noexo" else dict(b, exo=None), NUMS)
                jobs.append(j)
    return jobs


def channels(rows: pd.DataFrame) -> list:
    tot: dict = {}
    for s in rows["dmg_src"].dropna():
        for kv in str(s).split("|"):
            k, _, v = kv.partition("=")
            if k in CHANNELS:
                tot[k] = tot.get(k, 0.0) + float(v)
    al = sum(tot.values())
    out = [[k, int(round(100.0 * v / al))] for k, v in sorted(tot.items(), key=lambda kv: -kv[1])] if al > 0 else []
    return [c for c in out if c[1] >= 5][:4]


def fill() -> None:
    d = pd.read_csv(RESULTS / "ads0972_fly_runs.csv").drop_duplicates("id", keep="last")
    p = d["id"].str.split("|", expand=True)
    d["v"], d["build"] = p[0], p[1]
    print("ends:", d["end"].value_counts().to_dict(), "runs:", len(d))
    g = d.groupby(["build", "v"])["threat"].mean().unstack()
    builds = json.load(open(SRC))
    rows = []
    for b in builds:
        r = g.loc[b["id"]]
        was = (b["lab5"], b["lab"])
        b["lab5"], b["lab"], b["exo_gain"] = round(float(r["t5"]), 1), round(float(r["t4"]), 1), round(float(r["t5"] - r["noexo"]), 1)
        b["parts"] = {"exotic": round(float(r["t5"] - r["noexo"]), 2), "keystone": round(float(r["t5"] - r["nokey"]), 2) if b.get("key") and "nokey" in r and pd.notna(r["nokey"]) else 0.0,
                      "set": round(float(r["t5"] - r["noset"]), 2), "affixes": round(float(r["t5"] - r["noaff"]), 2)}
        b["channels"] = channels(d[(d.build == b["id"]) & (d.v == "t5")])
        rows.append(dict(id=b["id"], lab=b["lab"], lab5=b["lab5"], was5=was[0], d5=round(b["lab5"] - was[0], 1), **b["parts"], ch=" ".join(f"{k}:{v}" for k, v in b["channels"])))
    json.dump(builds, open(OUT, "w"), indent=1)
    t = pd.DataFrame(rows).sort_values("lab5")
    with pd.option_context("display.width", 250, "display.max_rows", 100):
        print(t.to_string(index=False))
    m = t[["exotic", "keystone", "set", "affixes"]].mean()
    print("means:", m.round(2).to_dict())
    print("T4 mean %.1f (%.1f to %.1f), T5 mean %.1f (%.1f to %.1f)" % (t.lab.mean(), t.lab.min(), t.lab.max(), t.lab5.mean(), t.lab5.min(), t.lab5.max()))


if __name__ == "__main__":
    if sys.argv[1] == "fill":
        fill()
    else:
        L.FPS = "30"
        js = fly()
        print(len(js), "runs", flush=True)
        L.save_rows(L.run_jobs(js, "ads0972_fly", quiet=True), RESULTS / "ads0972_fly_runs.csv")
