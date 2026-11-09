"""v0.9.24 (the parts): what a build is worth, layer by layer, under the new itemization.
The forty Showroom ads as the game assembles them (every part T4+ Malevolent at 90% rolls, four or more
set pieces on their own fixed lanes, lane parts elsewhere, the keystone), from threat 20 at the home map
until the pig dies, seeds 601-603: the base. Then each ad without its set (lane parts in every slot),
without its keystone (the lane part of that slot), and Scavenged (no affixes), seeds 601-602: the
set's, the keystone's and the affixes' worth, as threat levels.
    python3 tools/balance/lab0924.py run TAG [base|ablate|all] [overrides.json]
    python3 tools/balance/lab0924.py report TAG
"""
from __future__ import annotations
import json
import sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
from labcore import content, job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
SEEDS_BASE = (601, 602, 603)
SEEDS_ABL = (601, 602)


def ads() -> dict:
    out = {}
    for a in content()["ads"]:
        out[a["id"]] = dict(arch=a["arch"], set=a.get("set", ""), dest=a["dest"], fuels=list(a["fuels"]), lanes=dict(a["lanes"]),
                            key=tuple(a["key"]) if a.get("key") else None, aff=list(a["aff"]))
    return out


def variants(spec: dict) -> dict:
    out = {"base": B.build_kit(spec)}
    noset = dict(spec, set="")
    out["noset"] = B.build_kit(noset)
    if spec["key"]:
        out["nokey"] = B.build_kit(dict(spec, key=None))
    out["noaff"] = B.build_kit(spec, quality=1)
    return out


def run(tag: str, mode: str = "all", prop_path: str = "") -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text()) if prop_path else {}
    jobs = []
    for bid, spec in ads().items():
        for name, kit in variants(spec).items():
            if mode == "base" and name != "base":
                continue
            if mode == "ablate" and name == "base":
                continue
            for s in (SEEDS_BASE if name == "base" else SEEDS_ABL):
                j = job(f"{tag}_{bid}__{name}_{s}", kit, s, dest=spec["dest"], cap=CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                if prop:
                    j["overrides"] = prop
                jobs.append(j)
    print(f"{tag} ({mode}): {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"lab0924_{tag}"), RESULTS / f"lab0924_{tag}_{mode}_runs.csv")


def report(tag: str) -> dict:
    frames = [pd.read_csv(p) for p in RESULTS.glob(f"lab0924_{tag}_*_runs.csv")]
    d = pd.concat(frames, ignore_index=True)
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    specs = ads()
    out = {}
    for bid, g in d.groupby("build"):
        base = g[g["variant"] == "base"].set_index("seed")["threat"]
        row = {"arch": specs[bid]["arch"], "set": specs[bid]["set"], "key": (specs[bid]["key"] or ("", ""))[1], "lab": round(float(base.mean()), 2)}
        for v in ("noset", "nokey", "noaff"):
            e = g[g["variant"] == v]
            if not e.empty:
                row[v] = round(float(sum(float(base[str(r["seed"])]) - float(r["threat"]) for _, r in e.iterrows()) / len(e)), 2)
        out[bid] = row
    (RESULTS / f"lab0924_{tag}.json").write_text(json.dumps(out, indent=1))
    df = pd.DataFrame(out).T
    df["lab"] = df["lab"].astype(float)
    df = df.sort_values("lab", ascending=False)
    with pd.option_context("display.width", 180, "display.max_rows", 80):
        print(df.to_string())
        print("\nlab: mean %.2f  sd %.2f  min %.2f  max %.2f" % (df["lab"].mean(), df["lab"].std(), df["lab"].min(), df["lab"].max()))
        for v, name in (("noset", "the set"), ("nokey", "the keystone"), ("noaff", "the affixes")):
            if v in df:
                col = pd.to_numeric(df[v], errors="coerce").dropna()
                if len(col):
                    print("%s is worth: mean %.2f  sd %.2f  min %.2f  max %.2f levels (%d builds)" % (name, col.mean(), col.std(), col.min(), col.max(), len(col)))
        print("\nby style:")
        print(df.groupby("arch")["lab"].agg(["mean", "min", "max"]).round(2).to_string())
        print("\nby set:")
        print(df.groupby("set")["lab"].agg(["mean", "min", "max"]).round(2).to_string())
        if "nokey" in df:
            print("\nby keystone (worth):")
            print(df[df["key"] != ""].groupby("key")["nokey"].agg(["mean", "count"]).round(2).to_string())
    return out


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "all", sys.argv[4] if len(sys.argv) > 4 else "")
    else:
        report(sys.argv[2])
