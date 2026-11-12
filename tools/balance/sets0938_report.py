"""LAB (sets0938): tables from the rounds.  python3 tools/balance/sets0938_report.py r1 [base]"""
import sys, json
import pandas as pd
from pathlib import Path
R = Path(__file__).resolve().parent / "results"
FLASH = {"grease_hooch", "boiler_room_fryer", "moonshine_run_lard"}


def load(tag):
    d = pd.read_csv(R / f"sets0938_{tag}.csv")
    p = d["id"].str.split("__")
    d["build"] = p.str[0].str.split("_", n=1).str[1]
    d["set"] = p.str[1]
    d["cfg"] = p.str[2].str.rsplit("_", n=1).str[0]
    return d


def paired(tag, base="base", col="threat"):
    d = load(tag); b = load(base)
    bm = b.set_index(["build", "seed"])[col]
    d["base"] = [bm.get((x, s), float("nan")) for x, s in zip(d["build"], d["seed"])]
    d["delta"] = d[col] - d["base"]
    return d


def main(argv):
    tag = argv[1]; base = argv[2] if len(argv) > 2 else "base"
    d = paired(tag, base)
    pd.set_option("display.width", 250)
    t = d.pivot_table(index="set", columns="cfg", values="delta", aggfunc="mean").round(2)
    se = d.groupby(["set", "cfg"])["delta"].agg(lambda x: x.std() / len(x) ** 0.5).unstack().round(2)
    print("mean change in threat against the build's own six pieces (paired by build and seed)\n", t.to_string())
    print("\nstandard error\n", se.to_string())
    print("\nby build, four new pieces\n", d[d.cfg == "n4"].pivot_table(index="set", columns="build", values="delta", aggfunc="mean").round(1).to_string())
    d["flash"] = d["build"].isin(FLASH)
    print("\nfour new pieces: Flashpoint builds against the rest\n", d[d.cfg == "n4"].pivot_table(index="set", columns="flash", values="delta", aggfunc="mean").round(2).to_string())
    print("\nruns", len(d), "missing base", int(d["base"].isna().sum()))


if __name__ == "__main__":
    main(sys.argv)
