"""v0.9.24 (the parts): set and keystone worth on the state builds under the game's current rules
(no overrides): base, noset and nokey on seeds 601-602. For tuning the set mechanics and the
keystone redesigns by set / by keystone.
    python3 tools/balance/sets0924.py run TAG
    python3 tools/balance/sets0924.py report TAG
"""
from __future__ import annotations
import sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import confirm0924 as C  # noqa: E402
import pool_builds as P  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = (601, 602)


def run(tag: str) -> None:
    L.FPS = "30"
    jobs = []
    for bid, spec in C.specs().items():
        vs = {"base": P.kit(spec), "noset": P.kit(dict(spec, set=""))}
        if spec["key"]:
            vs["nokey"] = P.kit(dict(spec, key=None))
        for name, kit in vs.items():
            for s in SEEDS:
                jobs.append(job(f"{tag}_{bid}__{name}_{s}", kit, s, dest=spec["dest"], cap=C.X.CAP, start_threat=B.START_THREAT,
                                upgrades={"workbench": 8}, tags={"build": bid, "variant": name}))
    print(f"{tag}: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"sets0924_{tag}"), RESULTS / f"sets0924_{tag}_runs.csv")


def report(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"sets0924_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    sp = C.specs()
    rows = []
    for bid, g in d.groupby("build"):
        base = g[g["variant"] == "base"].set_index("seed")["threat"]
        r = {"build": bid, "arch": sp[bid]["arch"], "set": sp[bid]["set"], "key": (sp[bid]["key"] or ("", ""))[1], "lab": round(float(base.mean()), 2)}
        for v in ("noset", "nokey"):
            e = g[g["variant"] == v]
            if not e.empty:
                r[v] = round(sum(float(base[str(x["seed"])]) - float(x["threat"]) for _, x in e.iterrows()) / len(e), 2)
        rows.append(r)
    df = pd.DataFrame(rows).set_index("build")
    with pd.option_context("display.width", 200, "display.max_rows", 100):
        print("lab mean %.2f sd %.2f min %.2f max %.2f" % (df["lab"].mean(), df["lab"].std(), df["lab"].min(), df["lab"].max()))
        print("set worth mean %.2f; keystone worth mean %.2f" % (df["noset"].mean(), df["nokey"].mean()))
        print("\nby set (set worth):")
        print(df.groupby("set")["noset"].agg(["mean", "min", "max", "count"]).round(2).to_string())
        print("\nby keystone (keystone worth):")
        print(df[df["key"] != ""].groupby("key")["nokey"].agg(["mean", "min", "max", "count"]).round(2).to_string())
        print()
        print(df.sort_values("lab", ascending=False).to_string())
    df.to_csv(RESULTS / f"sets0924_{tag}.csv")
    return df


if __name__ == "__main__":
    (run if sys.argv[1] == "run" else report)(sys.argv[2])
