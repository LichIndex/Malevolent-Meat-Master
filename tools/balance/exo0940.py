"""LAB (exotics0940): the 49 reworked exotics, measured.
For each fuel, Showroom builds that burn it wear each of its exotics three ways: not at all (base), as it is
now (old, with the flat exotic bonus) and reworked (new: the rule only, no flat bonus). A build's own keystone
taken off (nokey) is the yardstick: a reworked exotic should be worth about what a keystone is.
    python3 tools/balance/exo0940.py run TAG [numbers.json]
    python3 tools/balance/exo0940.py report TAG
"""
from __future__ import annotations
import json
import subprocess
import sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = (601, 602)
SLOTS = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
KEEP = {"line": 3, "nozzle": 3, "chassis": 3, "pump": 2, "igniter": 3, "filter": 2, "shroud": 1}
WORD = {"fuel_lard": "lard", "fuel_napalm": "napalm", "fuel_thermite": "thermite", "fuel_ion": "ion", "fuel_hooch": "hooch", "fuel_rad": "rad", "fuel_fryer": "fryer"}
CAP = 1500.0
N_BUILDS = 2

# the first numbers (survey text); slot order as SLOTS
NEW = {
    "lard": [{"x_render": 2}, {"x_slide": 0.25}, {"x_grease": 4}, {"x_gusher": 1.0}, {"x_bomb": 3, "x_bomb_share": 0.15, "x_bomb_r": 100},
             {"x_clar": 2.0}, {"x_slip": 40}],
    "napalm": [{"x_fresh": 1}, {"x_contagion": 1}, {"x_ferment": 0.02}, {"x_glob": 0.5}, {"x_plague": 1.0}, {"x_seep": 0.6}, {"x_tar": 0.05}],
    "thermite": [{"x_smelt": 10}, {"x_lance": 0.5}, {"x_sink": 1.0}, {"x_melt": 6}, {"x_meltthru": 0.3}, {"x_wound": 0.4}, {"x_plate": 1}],
    "ion": [{"x_cap": 1}, {"x_arc": 5}, {"x_parallel": 1.0}, {"x_pulse": 0.01}, {"x_emp": 0.3}, {"x_ground": 2.0}, {"x_faraday": 10}],
    "hooch": [{"x_chaser": 0.4}, {"x_fireball": 1.0}, {"x_blow": 8}, {"x_redline": 2.0}, {"x_wl": 3}, {"x_door": 0.5}, {"x_rvent": 10}],
    "rad": [{"x_half": 0.5}, {"x_dirty": 3}, {"x_lead": 0.1}, {"x_dose": 0.01}, {"x_crit": 100}, {"x_hard": 1.0}, {"x_glow": 2.0}],
    "fryer": [{"x_season": 0.005}, {"x_basket": 1.0}, {"x_station": 0.01}, {"x_crisp": 4}, {"x_batter": 0.02, "fried": 0.5}, {"x_tender": 0.5},
              {"x_guard": 5}],
}


def ads() -> list:
    p = L.WORK / "ads.json"
    L.WORK.mkdir(parents=True, exist_ok=True)
    if not p.exists():
        subprocess.run([L.GODOT, "--headless", "--path", str(L.ROOT), "res://dev/ads_dump.tscn", "--", f"out={p}"], check=True, capture_output=True)
    return json.loads(p.read_text())["ads"]


def spec_of(ad: dict) -> dict:
    return {"lanes": ad["lanes"], "key": ad.get("key"), "set": ad.get("set"), "aff": ad["aff"], "fuels": ad["fuels"], "mod": "bulk", "dest": ad["dest"]}


def kit(ad: dict, swap=None) -> dict:
    return B.build_kit(spec_of(ad), quality=4, tier=5, swap=swap or {})


def builds_for(fuel: str, slot: str, all_ads: list) -> list:
    """Builds that burn the fuel (as their first fuel, then as any) whose keystone isn't in that slot."""
    first = [a for a in all_ads if a["fuels"][0] == fuel and (not a.get("key") or a["key"][0] != slot)]
    other = [a for a in all_ads if fuel in a["fuels"][1:] and (not a.get("key") or a["key"][0] != slot)]
    slow = {"bandolier_juggler", "bandolier_ion", "bandolier_napalm", "bandolier_lard"}
    pick = [a for a in first + other if a["id"] not in slow]
    return pick[:N_BUILDS]


def overrides(xid: str, mech: dict) -> dict:
    bonus = {"stats": {}, "mechanics": mech}
    if xid == "exo_napalm_igniter_3":
        bonus["transform"] = {"name": "Plague Napalm", "color": "a8c84a", "heat_mult": 1.0}
    return {"exotics": {xid: bonus}, "rules": {"EXO_BONUS": 0.0}}


def make_jobs(tag: str, numbers: dict) -> list:
    all_ads = ads()
    jobs = []
    seen = set()

    def add(jid, k, ad, seed, variant, ov=None, exo=""):
        if jid in seen:
            return
        seen.add(jid)
        j = job(jid, k, seed, dest=ad["dest"], cap=CAP, start_threat=B.START_THREAT, upgrades={"workbench": 8},
                tags={"build": ad["id"], "variant": variant, "exo": exo})
        if ov:
            j["overrides"] = ov
        jobs.append(j)

    for fuel, w in WORD.items():
        for si, slot in enumerate(SLOTS):
            xid = f"exo_{w}_{slot}_{KEEP[slot]}"
            mech = numbers[w][si]
            for ad in builds_for(fuel, slot, all_ads):
                for s in SEEDS:
                    add(f"{tag}_{ad['id']}__base_{s}", kit(ad), ad, s, "base")
                    if ad.get("key"):
                        add(f"{tag}_{ad['id']}__nokey_{s}", kit(ad, {ad["key"][0]: ad["lanes"][ad["key"][0]]}), ad, s, "nokey")
                    add(f"{tag}_{ad['id']}__old-{xid}_{s}", kit(ad, {slot: xid}), ad, s, "old", exo=xid)
                    add(f"{tag}_{ad['id']}__new-{xid}_{s}", kit(ad, {slot: xid}), ad, s, "new", overrides(xid, mech), exo=xid)
                    add(f"{tag}_{ad['id']}__blank-{xid}_{s}", kit(ad, {slot: xid}), ad, s, "blank", overrides(xid, {}), exo=xid)
    return jobs


def run(tag: str, numbers: dict, only=None) -> None:
    L.FPS = "30"
    jobs = make_jobs(tag, numbers)
    if tag == "r2":                      # round 2: the rework and its bare control only
        jobs = [j for j in jobs if j["tags"]["variant"] in ("base", "new", "blank")]
    elif tag != "r1":                    # after that: the rework only (base and bare come from round 2)
        jobs = [j for j in jobs if j["tags"]["variant"] == "new"]
    if only:
        jobs = [j for j in jobs if j["tags"]["variant"] in ("base", "nokey") or any(o in j["tags"]["exo"] for o in only)]
    print(f"{tag}: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"exo0940_{tag}"), RESULTS / f"exo0940_{tag}_runs.csv")


def report(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"exo0940_{tag}_runs.csv")
    if tag not in ("r1", "r2"):
        r2 = pd.read_csv(RESULTS / "exo0940_r2_runs.csv")
        r2 = r2[r2["variant"].isin(["base", "blank"])].copy()
        r2["id"] = r2["id"].str.replace("r2_", tag + "_", n=1)
        d = pd.concat([r2, d], ignore_index=True)
    d = d.drop_duplicates("id", keep="last")
    d["xid"] = d["id"].str.extract(r"__(?:old|new|blank)-(exo_[a-z]+_[a-z]+_\d)_", expand=False).fillna("")
    base = d[d["variant"] == "base"].set_index(["build", "seed"])["threat"]
    rows = []
    nk = d[d["variant"] == "nokey"]
    key_worth = [float(base[(r["build"], r["seed"])]) - float(r["threat"]) for _, r in nk.iterrows()]
    for (xid, variant), g in d[d["variant"].isin(["old", "new", "blank"])].groupby(["xid", "variant"]):
        gains = [float(r["threat"]) - float(base[(r["build"], r["seed"])]) for _, r in g.iterrows()]
        fired = str(g["ns"].dropna().tolist()[0])[:60] if variant == "new" and len(g["ns"].dropna()) else ""
        rows.append({"exo": xid, "variant": variant, "gain": sum(gains) / len(gains), "lo": min(gains), "hi": max(gains), "n": len(gains), "fired": fired})
    df = pd.DataFrame(rows)
    piv = df.pivot(index="exo", columns="variant", values="gain").round(2)
    if "blank" in piv:
        piv["rule"] = (piv["new"] - piv["blank"]).round(2)
    if "old" not in piv:
        piv["old"] = float("nan")
    piv["lo"] = df[df["variant"] == "new"].set_index("exo")["lo"].round(1)
    piv["hi"] = df[df["variant"] == "new"].set_index("exo")["hi"].round(1)
    piv["fired"] = df[df["variant"] == "new"].set_index("exo")["fired"]
    with pd.option_context("display.width", 250, "display.max_rows", 100, "display.max_colwidth", 90):
        print(piv.to_string())
        print("\nbase threat: mean %.2f over %d runs" % (base.mean(), len(base)))
        if key_worth:
            print("keystone worth (base minus the same build without it): mean %.2f, min %.2f, max %.2f over %d runs" % (
                sum(key_worth) / len(key_worth), min(key_worth), max(key_worth), len(key_worth)))
        print("old exotics: mean %.2f; new: mean %.2f" % (piv["old"].mean(), piv["new"].mean()))
    piv.to_csv(RESULTS / f"exo0940_{tag}_report.csv")
    return piv


if __name__ == "__main__":
    if sys.argv[1] == "run":
        nums = json.loads(Path(sys.argv[3]).read_text()) if len(sys.argv) > 3 else NEW
        run(sys.argv[2], nums, only=sys.argv[4].split(",") if len(sys.argv) > 4 else None)
    else:
        report(sys.argv[2])
