"""LAB (structure0940): the finished build is five set pieces, a keystone and an exotic.
Each build is run whole and with one category taken away, to see what each is worth.
    python3 tools/balance/struct0940.py run TAG
    python3 tools/balance/struct0940.py report TAG
"""
from __future__ import annotations
import json
import sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import exo0940 as X  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = (601, 602)
BUILDS = ["deep_fryer_lard", "grease_bomber", "meltdown_napalm", "slow_cooker", "hellmouth_furnace", "boiler_furnace", "tesla_rad", "arc_lancer",
          "glacier_thermite", "moonshine_run_fryer", "fry_cook", "hellmouth_ion"]
W = X.WORD


def exotics() -> pd.DataFrame:
    return pd.read_csv(RESULTS / "exo0940_summary.csv")


def pick_exotic(ad: dict, ex: pd.DataFrame, forced_slot: str = "") -> tuple:
    """The build's exotic: its first fuel's, in the slot (not the keystone's) whose rule measured best."""
    fuel = ad["fuels"][0]
    key_slot = ad["key"][0] if ad.get("key") else ""
    g = ex[ex["id"].str.startswith(f"exo_{W[fuel]}_")]
    g = g[g["slot"] != key_slot]
    if forced_slot:
        g = g[g["slot"] == forced_slot]
    r = g.sort_values("rule", ascending=False).iloc[0]
    return r["id"], r["slot"], json.loads(r["numbers"])


def plain(kit: dict, ad: dict, slot: str, quality=4, tier=5) -> None:
    """Put the build's own lane part (no set, no keystone, no exotic) in a slot."""
    aff = kit["parts"][slot][2]
    kit["parts"][slot] = B.item(f"{slot}_{ad['lanes'][slot]}_t{tier}", quality, aff, "")


def variant(ad: dict, name: str, xid: str, xslot: str) -> dict:
    spec = X.spec_of(ad)
    quality, tier = 4, 5
    if name == "no_aff":
        spec = dict(spec, aff=[])
    if name == "q0":
        quality = 0
    if name == "t4":
        tier = 4
    swap = {} if name in ("old6", "no_exo") else {xslot: xid}
    if name == "no_set":
        spec = dict(spec, set=None)
    kit = B.build_kit(spec, quality=quality, tier=tier, swap=swap)
    if name == "no_exo":
        plain(kit, ad, xslot, quality, tier)
    if name == "no_key" and ad.get("key"):
        plain(kit, ad, ad["key"][0], quality, tier)
    return kit


VARIANTS = ["end", "no_exo", "no_key", "no_set", "no_aff", "q0", "t4", "old6"]


def make_jobs(tag: str) -> list:
    ads = {a["id"]: a for a in X.ads()}
    ex = exotics()
    jobs = []
    for bid in BUILDS:
        ad = ads[bid]
        xid, xslot, mech = pick_exotic(ad, ex)
        for v in VARIANTS:
            ov = {"rules": {"EXO_BONUS": 0.0, "SET_FIVE": 5}, "exotics": {xid: {"stats": {}, "mechanics": mech}}}
            if xid == "exo_napalm_igniter_3":
                ov["exotics"][xid]["transform"] = {"name": "Plague Napalm", "color": "a8c84a", "heat_mult": 1.0}
            if v == "old6":
                ov = {"rules": {"SET_FIVE": 0}}
            for s in SEEDS:
                j = job(f"{tag}_{bid}__{v}_{s}", variant(ad, v, xid, xslot), s, dest=ad["dest"], cap=X.CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": v, "xid": xid})
                j["overrides"] = ov
                jobs.append(j)
    return jobs


def run(tag: str) -> None:
    L.FPS = "30"
    jobs = make_jobs(tag)
    print(f"{tag}: {len(jobs)} runs")
    save_rows(run_jobs(jobs, f"struct0940_{tag}"), RESULTS / f"struct0940_{tag}_runs.csv")


def report(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"struct0940_{tag}_runs.csv").drop_duplicates("id", keep="last")
    p = d.pivot_table(index="build", columns="variant", values="threat", aggfunc="mean")
    out = pd.DataFrame({"end": p["end"], "old6": p["old6"]})
    for v in ["no_exo", "no_key", "no_set", "no_aff", "q0", "t4"]:
        out[v.replace("no_", "") if v.startswith("no_") else v] = p["end"] - p[v]
    out["xid"] = d.groupby("build")["xid"].first()
    with pd.option_context("display.width", 220):
        print(out.round(2).to_string())
        print(out.drop(columns=["xid"]).mean().round(2).to_string())
    out.to_csv(RESULTS / f"struct0940_{tag}_report.csv")
    return out


if __name__ == "__main__":
    (run if sys.argv[1] == "run" else report)(sys.argv[2])
