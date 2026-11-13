"""LAB (v0.9.41): size every exotic in the finished structure (five set pieces, a keystone, the exotic).
Worth = the build with the exotic minus the same build with its lane's plain T5 part in that slot.
    python3 tools/balance/exo_size.py run TAG numbers.json      (base runs are shared under the tag 'z')
    python3 tools/balance/exo_size.py next TAG numbers.json out.json     (scale each rule toward TARGET)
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
import struct0940 as ST  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
TARGET = 2.8
SEEDS = (601, 602)
RULES = {"EXO_BONUS": 0.0, "SET_FIVE": 5}
# the number that sets each rule's strength, and how sharply the rule answers to it (stuns answer hard)
KNOB = {"x_floor_armor": 1, "x_slip1": .4, "x_gout_len": .6, "x_gusher": 1, "x_bomb_share": 1, "x_floor_shield": 1, "x_slickall": .6,
        "x_fresh_per": 1, "x_contagion": 1, "x_floor": 1, "x_glob_mult": 1, "x_plague": 1, "x_seep": 1, "x_tar": .6,
        "x_armor_mult": 1, "x_lance": 1, "x_sink_bonus": 1, "x_forge": 1, "x_spray": 1, "x_crackstun_stun": .4, "x_temper": 1,
        "x_storm": 1, "x_arc_mult": 1, "x_parallel": 1, "x_pulse": 1, "x_emp": 1, "x_overload_stun": .4, "x_field": 1,
        "x_autorocket": 1, "x_fireball": 1, "x_kick": 1, "x_redline": 1, "x_killstun": .3, "x_doorblast": 1, "x_rvent": 1,
        "x_half": .3, "x_dirty_share": 1, "x_sick": .6, "x_dose": 1, "x_crit_share": 1, "x_hardglow": 1, "x_aura": 1,
        "x_season": 1, "x_station": 1, "x_crisp_bonus": 1, "x_batter": 1, "x_tender": 1, "x_stiff": .6}
DEFAULT = {"x_gout_len": 2.0, "x_crackstun_stun": 2.0, "x_overload_stun": 1.0, "x_dirty_share": 0.34, "x_crit_share": 1.0, "x_crisp_bonus": 1.5,
           "x_bomb_share": 0.25, "x_glob_mult": 2.5, "x_sink_bonus": 1.0, "x_arc_mult": 6.0}
CAPS = {"x_plague": 1.0, "x_half": 0.95, "x_slickall": 0.6, "x_stiff": 0.6, "x_tar": 0.1, "x_dirty_share": 1.0, "x_sick": 0.25}
INT = {"x_contagion", "x_storm", "x_field", "x_autorocket", "x_kick", "x_doorblast", "x_rvent", "x_hardglow", "x_aura"}


def knob_of(mech: dict) -> str:
    for k in KNOB:
        if k in mech or (k in DEFAULT and any(k.startswith(m) for m in mech)):
            if k in mech:
                return k
    for k in DEFAULT:                         # a knob left at its default
        root = "_".join(k.split("_")[:2])
        if root in mech:
            return k
    raise KeyError(str(mech))


def kit_with(ad: dict, slot: str, xid: str | None) -> dict:
    kit = B.build_kit(X.spec_of(ad), quality=4, tier=5, swap={slot: xid} if xid else {})
    if not xid:
        ST.plain(kit, ad, slot)
    else:                                     # the exotic is built on the build's own lane, at T5
        kit["parts"][slot] = list(kit["parts"][slot][:4]) + [{"lane": ad["lanes"][slot], "tier": 5}]
    return kit


def make_jobs(tag: str, numbers: dict) -> list:
    all_ads = X.ads()
    jobs, seen = [], set()
    for fuel, w in X.WORD.items():
        for si, slot in enumerate(X.SLOTS):
            xid = f"exo_{w}_{slot}_{X.KEEP[slot]}"
            mech = numbers[w][si]
            for ad in X.builds_for(fuel, slot, all_ads):
                for s in SEEDS:
                    bid = f"z_{ad['id']}__plain-{slot}_{s}"
                    if bid not in seen:
                        seen.add(bid)
                        j = job(bid, kit_with(ad, slot, None), s, dest=ad["dest"], cap=X.CAP, start_threat=B.START_THREAT, upgrades={"workbench": 8},
                                tags={"build": ad["id"], "variant": "plain", "xid": "", "slot": slot})
                        j["overrides"] = {"rules": RULES}
                        jobs.append(j)
                    ov = {"rules": RULES, "exotics": {xid: {"stats": {}, "mechanics": mech}}}
                    if xid == "exo_napalm_igniter_3":
                        ov["exotics"][xid]["transform"] = {"name": "Plague Napalm", "color": "a8c84a", "heat_mult": 1.0}
                    j = job(f"{tag}_{ad['id']}__new-{xid}_{s}", kit_with(ad, slot, xid), s, dest=ad["dest"], cap=X.CAP, start_threat=B.START_THREAT,
                            upgrades={"workbench": 8}, tags={"build": ad["id"], "variant": "new", "xid": xid, "slot": slot})
                    j["overrides"] = ov
                    jobs.append(j)
    return jobs


def run(tag: str, numbers: dict) -> None:
    L.FPS = "30"
    jobs = make_jobs(tag, numbers)
    base = [j for j in jobs if j["id"].startswith("z_")]
    new = [j for j in jobs if not j["id"].startswith("z_")]
    if not (RESULTS / "exosize_z_runs.csv").exists():
        save_rows(run_jobs(base, "exosize_z"), RESULTS / "exosize_z_runs.csv")
    save_rows(run_jobs(new, f"exosize_{tag}"), RESULTS / f"exosize_{tag}_runs.csv")


def worth(tag: str) -> pd.DataFrame:
    z = pd.read_csv(RESULTS / "exosize_z_runs.csv").drop_duplicates("id", keep="last")
    d = pd.read_csv(RESULTS / f"exosize_{tag}_runs.csv").drop_duplicates("id", keep="last")
    base = {(r["build"], r["slot"], int(r["seed"])): float(r["threat"]) for _, r in z.iterrows()}
    d["gain"] = [float(r["threat"]) - base[(r["build"], r["slot"], int(r["seed"]))] for _, r in d.iterrows()]
    g = d.groupby("xid")["gain"].agg(["mean", "min", "max"]).round(2)
    g.to_csv(RESULTS / f"exosize_{tag}_report.csv")
    return g


def nxt(tag: str, numbers: dict, out: str) -> None:
    g = worth(tag)
    for fuel, w in X.WORD.items():
        for si, slot in enumerate(X.SLOTS):
            xid = f"exo_{w}_{slot}_{X.KEEP[slot]}"
            mech = numbers[w][si]
            k = knob_of(mech)
            cur = float(mech.get(k, DEFAULT.get(k, 1.0)))
            got = max(0.3, float(g.loc[xid, "mean"]))
            f = min(2.0, max(0.5, (TARGET / got) ** float(KNOB[k])))
            if abs(got - TARGET) < 0.6:
                f = 1.0
            v = cur * f
            if k.startswith("x_floor"):                  # a floor's strength is what it adds over x1.0... keep it above x1.0
                v = max(1.0, 1.0 + (cur - 1.0) * f) if cur > 1.0 else cur * f
            if k in CAPS:
                v = min(CAPS[k], v)
            mech[k] = int(round(v)) if k in INT else round(v, 4)
    json.dump(numbers, open(out, "w"))
    with pd.option_context("display.max_rows", 100):
        print(g.to_string())
    print("mean %.2f, under 1.5: %d, over 4: %d" % (g["mean"].mean(), (g["mean"] < 1.5).sum(), (g["mean"] > 4).sum()))


if __name__ == "__main__":
    nums = json.loads(Path(sys.argv[3]).read_text())
    if sys.argv[1] == "run":
        run(sys.argv[2], nums)
    else:
        nxt(sys.argv[2], nums, sys.argv[4])
