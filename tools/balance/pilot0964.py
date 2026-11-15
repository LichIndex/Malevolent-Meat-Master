"""LAB (v0.9.64): does the Shoggoth play fuel reactions well? The Showroom builds that carry two or more
fuels, T5 from threat 20, flown with the tank habits changed one at a time.
    python3 tools/balance/pilot0964.py            # writes results/pilot0964_runs.csv and prints the table
"""
from __future__ import annotations
import json, os, sys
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
SEEDS = (603, 604, 605, 606)
VARIANTS = {"base": {}, "react1": {"react_bonus": 1.0}, "react3": {"react_bonus": 3.0}, "react3_fast": {"react_bonus": 3.0, "react_cd": 0.5},
            "react3_slow": {"react_bonus": 3.0, "react_cd": 2.0}, "rotate1": {"rotate": 1.0}}


def main() -> None:
    L.FPS = "30"
    builds = [b for b in json.load(open(BS.OUT / "builds0942.json")) if len(b["fuels"]) >= 2 and b["set"] not in ("potluck", "test_kitchen")]
    jobs = []
    for name, knobs in VARIANTS.items():
        for b in builds:
            for s in SEEDS:
                j = L.job(f"{name}__{b['id']}__{s}", BS.kit(b, 5, False), s, dest=b["dest"], cap=BS.CAP, start_threat=B.START_THREAT,
                          upgrades={"workbench": 8}, bot=knobs or None, tags={"variant": name, "build": b["id"], "s": s})
                j["overrides"] = BS.overrides(b, NUMS)
                jobs.append(j)
    print(len(builds), "builds,", len(jobs), "runs", flush=True)
    rows = L.run_jobs(jobs, "pilot0964", quiet=True)
    L.save_rows(rows, RESULTS / "pilot0964_runs.csv")
    d = pd.read_csv(RESULTS / "pilot0964_runs.csv")
    d["variant"] = d["id"].str.split("__").str[0]
    d["build"] = d["id"].str.split("__").str[1]
    d["s"] = d["id"].str.split("__").str[2]
    d["rx"] = d["reactions"].fillna("").map(lambda t: sum(int(p.split(":")[1]) for p in str(t).split("|") if ":" in p)) / (d["time"] / 60.0)
    base = d[d.variant == "base"].set_index(["build", "s"])
    print(f"{'variant':12} {'threat':>7} {'gain':>6} {'se':>5} {'react/min':>9} {'swaps':>6}")
    for v in VARIANTS:
        x = d[d.variant == v].set_index(["build", "s"])
        diff = x.threat - base.threat
        print(f"{v:12} {x.threat.mean():7.2f} {diff.mean():+6.2f} {diff.std() / len(diff) ** 0.5:5.2f} {x.rx.mean():9.1f} {x.swaps.mean():6.1f}")
    t = d.pivot_table(index="build", columns="variant", values="threat").round(2)
    print(t[list(VARIANTS)].to_string())


PAIRS = [("fuel_lard", "fuel_napalm"), ("fuel_thermite", "fuel_ion"), ("fuel_lard", "fuel_thermite"), ("fuel_ion", "fuel_rad"),
         ("fuel_napalm", "fuel_hooch"), ("fuel_lard", "fuel_ion"), ("fuel_fryer", "fuel_lard")]
PLAIN = {"base": {}, "react1": {"react_bonus": 1.0}, "react3": {"react_bonus": 3.0}, "react3_slow": {"react_bonus": 3.0, "react_cd": 2.0}, "rotate1": {"rotate": 1.0}}


def plain() -> None:
    """Plain two-tank kits (no set, no keystone): the ladder's T3 kit from threat 8 and its T4 kit from 12, with each pair of fuels."""
    L.FPS = "30"
    jobs = []
    for a, b in PAIRS:
        for tier, src in ((3, "S3_t3"), (4, "S4_t4")):
            st = list(B.LADDER[src])
            st[3] = [a, b]
            name = f"P{tier}_{a[5:]}_{b[5:]}"
            B.LADDER[name] = tuple(st)
            kit, start = B.ladder_kit(name)
            for v, knobs in PLAIN.items():
                for s in SEEDS:
                    jobs.append(L.job(f"{v}__{name}__{s}", kit, s, dest="outskirts", cap=3000.0, start_threat=start, upgrades={"workbench": tier},
                                      bot=knobs or None, tags={"variant": v, "build": name, "s": s}))
    print(len(jobs), "runs", flush=True)
    L.save_rows(L.run_jobs(jobs, "pilot0964p", quiet=True), RESULTS / "pilot0964_plain_runs.csv")
    d = pd.read_csv(RESULTS / "pilot0964_plain_runs.csv")
    d["variant"] = d["id"].str.split("__").str[0]
    d["build"] = d["id"].str.split("__").str[1]
    d["s"] = d["id"].str.split("__").str[2]
    d["rx"] = d["reactions"].fillna("").map(lambda t: sum(int(p.split(":")[1]) for p in str(t).split("|") if ":" in p)) / (d["time"] / 60.0)
    base = d[d.variant == "base"].set_index(["build", "s"])
    print(f"{'variant':12} {'threat':>7} {'gain':>6} {'se':>5} {'react/min':>9} {'swaps':>6}")
    for v in PLAIN:
        x = d[d.variant == v].set_index(["build", "s"])
        diff = x.threat - base.threat
        print(f"{v:12} {x.threat.mean():7.2f} {diff.mean():+6.2f} {diff.std() / len(diff) ** 0.5:5.2f} {x.rx.mean():9.1f} {x.swaps.mean():6.1f}")
    d["pair"] = d["build"].str[3:]
    print(d.pivot_table(index="pair", columns="variant", values="threat")[list(PLAIN)].round(2).to_string())
    print(d.pivot_table(index="pair", columns="variant", values="rx")[list(PLAIN)].round(1).to_string())


REMOTE = {"shipped": {}, "bm8": {"rules": {"REMOTE_BOSS_MARGIN": 8.0}}, "bm12": {"rules": {"REMOTE_BOSS_MARGIN": 12.0}}, "bm16": {"rules": {"REMOTE_BOSS_MARGIN": 16.0}}, "bm8_m3": {"rules": {"REMOTE_BOSS_MARGIN": 8.0, "REMOTE_AUTO_MARGIN": 3.0}}, "bm12_m3": {"rules": {"REMOTE_BOSS_MARGIN": 12.0, "REMOTE_AUTO_MARGIN": 3.0}}, "bm12_m4": {"rules": {"REMOTE_BOSS_MARGIN": 12.0, "REMOTE_AUTO_MARGIN": 4.0}}, "noboss": {"remote_call": {"boss": False}}, "noboss_hp7": {"remote_call": {"boss": False, "hp_at": 7}}, "bm0": {"rules": {"REMOTE_BOSS_MARGIN": -6.0}}, "bm_10": {"rules": {"REMOTE_BOSS_MARGIN": -12.0}}, "hp3": {"remote_call": {"hp_at": 3}}, "hp7": {"remote_call": {"hp_at": 7}}, "any": {"remote_call": {"any": True}},
          "margin1": {"rules": {"REMOTE_AUTO_MARGIN": 1.0}}, "margin3": {"rules": {"REMOTE_AUTO_MARGIN": 3.0}}, "margin4": {"rules": {"REMOTE_AUTO_MARGIN": 4.0}}}


def remote(which=None) -> None:
    """The Shoggoth as the game flies it (AUTO truck, its call conditions), the ladder's kits from threat 0: does it get home?"""
    L.FPS = "30"
    jobs = []
    for v, o in REMOTE.items():
        if which and v not in which:
            continue
        for stage in B.LADDER:
            if stage.startswith("P"):
                continue
            kit, _start = B.ladder_kit(stage)
            for s in (901, 902, 903, 904, 905, 906):
                j = L.job(f"{v}__{stage}__{s}", kit, s, dest="outskirts", cap=3000.0, start_threat=0.0, upgrades={"workbench": B.LADDER[stage][0]}, tags={})
                j["remote"] = True
                if "remote_call" in o:
                    j["remote_call"] = o["remote_call"]
                if "rules" in o:
                    j["overrides"] = {"rules": o["rules"]}
                jobs.append(j)
    print(len(jobs), "runs", flush=True)
    L.save_rows(L.run_jobs(jobs, "pilot0964r", quiet=True), RESULTS / "pilot0964_remote_runs.csv")
    d = pd.read_csv(RESULTS / "pilot0964_remote_runs.csv")
    d["variant"] = d["id"].str.split("__").str[0]
    d["stage"] = d["id"].str.split("__").str[1]
    d["home"] = (d["end"] == "extracted").astype(float)
    d["why"] = d["called"].fillna("none").str.replace(r"[\d\.\(\)]+", "", regex=True).str.strip()
    g = d.groupby("variant").agg(home=("home", "mean"), threat=("threat", "mean"), hp=("hp", "mean"), raw=("raw", "mean"), value=("meat_value", "mean"), mins=("time", lambda t: t.mean() / 60.0))
    g["value_min"] = d.groupby("variant").apply(lambda x: (x.meat_value * x.home).sum() / (x.time.sum() / 60.0))
    print(g.round(2).to_string())
    print(d.pivot_table(index="stage", columns="variant", values="home").round(2).to_string())
    print(d[d.variant == "shipped"].groupby(["stage"]).agg(home=("home", "mean"), threat=("threat", "mean"), hp=("hp", "mean")).round(1).to_string())
    print(d[d.variant == "shipped"].groupby(["why", "end"]).size().to_string())


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "remote":
        remote(sys.argv[2:])
        sys.exit(0)
    plain() if len(sys.argv) > 1 and sys.argv[1] == "plain" else main()
