"""LAB (v0.9.69, survey open0969): things nobody had measured. Report only; nothing here changes the game.
    python3 tools/balance/open0969.py saddle     # E1/E2: every Saddle Tank build on a Saddle, a Rack and a Carousel
    python3 tools/balance/open0969.py pilots     # H4: three ways of firing
    python3 tools/balance/open0969.py ladder     # H3: a typical kit at each tier
    python3 tools/balance/open0969.py report NAME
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
BUILDS = {b["id"]: b for b in json.load(open(BS.OUT / "builds0968.json"))}


def job(label: str, b: dict, s: int, spec: dict | None = None, bot: dict | None = None, tier: int = 5, start: float = 16.0, rules: dict | None = None) -> dict:
    sp = dict(b, **(spec or {}))
    if "lanes_" in sp:
        sp["lanes"] = dict(sp["lanes"], **sp.pop("lanes_"))
    j = L.job(f"{label}|{b['id']}|{s}", BS.kit(sp, tier, False), s, dest=sp["dest"], cap=3000.0, start_threat=start, upgrades={"workbench": 8}, tags={})
    j["overrides"] = BS.overrides(sp, NUMS)
    if rules:
        j["overrides"]["rules"].update(rules)
    if bot:
        j["bot"] = bot
    return j


def saddle(seeds=(601, 602)) -> list:
    out = []
    for s in seeds:
        for b in BUILDS.values():
            if b["lanes"]["chassis"] != "saddle":
                continue
            out.append(job("saddle", b, s))
            out.append(job("rack", b, s, {"lanes_": {"chassis": "rack"}}))
            out.append(job("carousel", b, s, {"lanes_": {"chassis": "carousel"}}))
    return out


PILOTS = {
    "now": {},
    "held": {"fire_on_aim": False, "doomed_w": 1.0},                                    # the trigger down whenever the heat allows
    "held hot": {"fire_on_aim": False, "doomed_w": 1.0, "adaptive_heat": False, "heat_stop": 0.95, "heat_resume": 0.85},
    "boss saver": {"boss_bank": 0.8, "boss_push": True, "boss_w": 3.0},                  # bank fuel for a boss on its way, push the heat on it
}


def pilots(seeds=(601, 602)) -> list:
    return [job(name, b, s, bot=knobs) for s in seeds for b in BUILDS.values() for name, knobs in PILOTS.items()]


def ladder(seeds=(701, 702, 703, 704)) -> list:
    """The reference kit at each tier (builds.LADDER), from the start of a run and from its own usual start."""
    out = []
    for stage in B.LADDER:
        kit_, start = B.ladder_kit(stage)
        for s in seeds:
            for lab, st in (("from 0", 0.0), ("own start", start)):
                if lab == "own start" and start == 0.0:
                    continue
                out.append(L.job(f"{lab}|{stage}|{s}", kit_, s, dest="outskirts", cap=3000.0, start_threat=st, upgrades={"workbench": 4}, tags={}))
    return out


OLD = {b["id"]: b for b in json.load(open(BS.OUT / "builds0942.json"))}
PANEL = ["deep_fryer_fryer", "boiler_room_lard", "freezer_napalm", "tesla_ion", "hellmouth_napalm"]


def design(seeds=(611, 612, 613, 614)) -> list:
    """C1: Cracked Open's chain (links, the boss's share) on the kits that wear or wore it. D2/D4: Spreading's
    boss clause and Backfire's new trigger on five finished builds."""
    out = []
    hosts = [OLD["hot_plate_thermite"], OLD["glacier_thermite"], BUILDS["whole_hog_thermite"]]
    for s in seeds:
        for b in hosts:
            for lab, mech in (("crack: no chain", {}), ("crack: 2 links", {"x_crackstun_links": 2.0, "x_crackstun_boss": 0.15}), ("crack: 4 links", {"x_crackstun_links": 4.0, "x_crackstun_boss": 0.15}),
                              ("crack: 8 links", {"x_crackstun_links": 8.0, "x_crackstun_boss": 0.15}), ("crack: 4 links boss 30%", {"x_crackstun_links": 4.0, "x_crackstun_boss": 0.3})):
                j = job(lab, b, s)
                m = j["overrides"]["exotics"][b["exo"][0]]["mechanics"] = dict(j["overrides"]["exotics"][b["exo"][0]]["mechanics"])
                m.pop("x_crackstun_cut", None)
                m.update(mech)
                out.append(j)
    for s in seeds[:2]:
        for bid in PANEL:
            b = BUILDS[bid]
            out.append(job("plain", b, s))
            for lab, mut, mech in (("spread", "spread", None), ("backfire 12", "backfire", {"backfire": 12}), ("backfire 30", "backfire", {"backfire": 30}), ("backfire 60", "backfire", {"backfire": 60})):
                j = job(lab, b, s)
                slot = [x for x in BS.SLOTS if x != b["exo"][1] and not (b.get("key") and x == b["key"][0])][0]
                j["parts"][slot][3] = mut
                if mech:
                    j["overrides"]["behaviors"] = {mut: mech}
                out.append(j)
    return out


def src(row) -> dict:
    return {kv.split("=")[0]: float(kv.split("=")[1]) for kv in str(row.dmg_src).split("|") if "=" in kv}


def report(name: str) -> None:
    d = pd.read_csv(RESULTS / f"open0969_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["build"] = p[0], p[1]
    cols = ["threat", "bosses", "bosses_seen", "uptime", "cooling", "dry", "swaps", "contacts", "negated", "time"]
    g = d.groupby(["build", "label"])[cols].mean()
    th = g["threat"].unstack("label")
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(th.round(1).to_string())
        print("\nmean"); print(th.mean().round(2).to_string())
        print("\nby label"); print(d.groupby("label")[cols].mean().round(2).to_string())
        print("\nends"); print(d.groupby("label")["end"].value_counts().to_string())


if __name__ == "__main__":
    if sys.argv[1] == "report":
        report(sys.argv[2])
    else:
        L.FPS = "30"
        js = globals()[sys.argv[1]]()
        print(len(js), "runs", flush=True)
        L.save_rows(L.run_jobs(js, "open0969_" + sys.argv[1], quiet=True), RESULTS / f"open0969_{sys.argv[1]}_runs.csv")
