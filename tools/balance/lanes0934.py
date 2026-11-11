"""v0.9.34 step 2b: lane balance by slot. Ten builds (two a style, free-lane state) at T5; in one slot, each
named variant puts a lane there under archetype overrides. Seeds 601-602.
    python3 tools/balance/lanes0934.py run TAG slot name[,name...]
    python3 tools/balance/lanes0934.py report TAG
V: name -> (lane, {archetype overrides})
"""
from __future__ import annotations
import copy, json, sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import lab0924 as X  # noqa: E402
import relab0924 as R  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
PICK = ["fry_cook", "deep_fryer_rad", "arc_lancer", "meltdown_lard", "hellmouth_napalm", "boiler_furnace", "glacier_ion", "frost_miser", "moonshine_juggler", "bandolier_ion"]
BASE = {}     # archetype overrides every variant carries (the lanes already settled)


def ln(stat, amount, benefit=True):
    return {"stat": stat, "amount": amount, "step": 0.0, "benefit": benefit}


V = {
    # nozzle
    "bloom": ("bloom", {}),
    "bloom16": ("bloom", {"bloom": {"mechanics": {"near_pct": 1.6, "near_range": 280.0}}}),
    "lance": ("lance", {}),
    "lanceA": ("lance", {"lance": {"primary_mult": 1.2, "lines": [ln("burn_pct", 0.4), ln("cone_pct", -0.6, False)], "mechanics": {"far_bonus": 1.0}}}),
    "lanceB": ("lance", {"lance": {"primary_mult": 1.2, "lines": [ln("burn_pct", 0.4), ln("cone_pct", -0.5, False)], "mechanics": {"far_bonus": 2.0}}}),
    "fan": ("fan", {}),
    "fanA": ("fan", {"fan": {"lines": [ln("cone_pct", 0.5), ln("potency_pct", 0.9), ln("heat_pct", 0.1, False)]}}),
    "fanB": ("fan", {"fan": {"lines": [ln("cone_pct", 0.8), ln("potency_pct", 1.4)]}}),
    "lanceC": ("lance", {"lance": {"primary_mult": 1.2, "lines": [ln("burn_pct", 0.4), ln("cone_pct", -0.6, False)], "mechanics": {"far_bonus": 1.5}}}),
    "lanceD": ("lance", {"lance": {"primary_mult": 1.2, "lines": [ln("burn_pct", 0.4), ln("cone_pct", -0.6, False)], "mechanics": {"far_bonus": 2.5}}}),
    "fanC": ("fan", {"fan": {"lines": [ln("cone_pct", 0.5), ln("flow_pct", 0.2), ln("burn_pct", 0.2)]}}),
    "fanD": ("fan", {"fan": {"lines": [ln("cone_pct", 0.5), ln("flow_pct", 0.4)]}}),
    "lanceE": ("lance", {"lance": {"primary_mult": 1.2, "lines": [ln("burn_pct", 0.4), ln("cone_pct", -0.6, False)], "mechanics": {"far_bonus": 1.25}}}),
    "fanE": ("fan", {"fan": {"lines": [ln("cone_pct", 0.5), ln("heat_pct", 0.1, False)], "mechanics": {"near_pct": 0.4, "near_range": 2000.0}}}),
    "fanF": ("fan", {"fan": {"lines": [ln("cone_pct", 0.5), ln("heat_pct", 0.1, False)], "mechanics": {"near_pct": 0.7, "near_range": 2000.0}}}),
    # pump
    "booster": ("booster", {}),
    "booster13": ("booster", {"booster": {"primary_mult": 1.3}}),
    "siphon": ("siphon", {}),
    "siphonA": ("siphon", {"siphon": {"primary_mult": 0.7, "mechanics": {"fire_regen": 0.6}}}),
    "siphonB": ("siphon", {"siphon": {"primary_mult": 1.0, "mechanics": {"fire_regen": 0.8}}}),
    "accum": ("accumulator", {}),
    "accumA": ("accumulator", {"accumulator": {"primary_mult": 0.7, "mechanics": {"accum_bonus": 1.0, "accum_seconds": 3.0}}}),
    "accumB": ("accumulator", {"accumulator": {"primary_mult": 1.0, "mechanics": {"accum_bonus": 1.5, "accum_seconds": 3.0}}}),
    "siphonC": ("siphon", {"siphon": {"primary_mult": 1.0, "lines": [ln("range_pct", 0.1)], "mechanics": {"fire_regen": 1.5}}}),
    "siphonD": ("siphon", {"siphon": {"primary_mult": 1.2, "lines": [ln("range_pct", 0.1)], "mechanics": {"fire_regen": 1.0}}}),
    "accumC": ("accumulator", {"accumulator": {"primary_mult": 1.0, "mechanics": {"accum_bonus": 1.25, "accum_seconds": 3.0}}}),
    "smoulder": ("smoulder", {}), "stoker": ("stoker", {}), "flash": ("flash", {}),
    "flashA": ("flash", {"flash": {"primary_mult": 0.5, "lines": [ln("burn_pct", -0.3, False)], "mechanics": {"flash_bonus": 0.5}}}),
    "flashB": ("flash", {"flash": {"primary_mult": 0.5, "lines": [ln("burn_pct", -0.3, False)], "mechanics": {"flash_bonus": 0.9}}}),
    "fanG": ("fan", {"fan": {"lines": [ln("cone_pct", 0.5), ln("heat_pct", 0.1, False)], "mechanics": {"fan_bonus": 0.8}}}),
    "fanH": ("fan", {"fan": {"lines": [ln("cone_pct", 0.5), ln("heat_pct", 0.1, False)], "mechanics": {"fan_bonus": 1.1}}}),
}


def run(tag, slot, names):
    L.FPS = "30"
    B.SET_ANY_LANE = True
    st = json.loads((RESULTS / "free0934_state.json").read_text())["builds"]
    jobs = []
    for bid in PICK:
        spec = st[bid]
        if spec.get("key") and spec["key"][0] == slot:
            continue
        for name in names:
            lane, ov = V[name]
            s = copy.deepcopy(spec); s["lanes"][slot] = lane; s["key"] = tuple(s["key"]) if s.get("key") else None
            old = dict(B.QAFFIXES); B.QAFFIXES[4] = max(3, len(s["aff"]))
            kit = B.build_kit(s, tier=5)
            B.QAFFIXES.clear(); B.QAFFIXES.update(old)
            r = json.loads(json.dumps(R.RULES)); r.setdefault("rules", {}).update({"SET_FREE_LANE": True, "FAR_FROM": 450.0})
            arch = json.loads(json.dumps(BASE)); arch.update(ov)
            if arch:
                r["archetypes"] = arch
            for sd in (601, 602):
                j = job(f"{tag}_{bid}__{name}_{sd}", kit, sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                j["overrides"] = r
                jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, f"lanes0934_{tag}"), RESULTS / f"lanes0934_{tag}_runs.csv")


def report(tag):
    d = pd.read_csv(RESULTS / f"lanes0934_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1).str.split("__").str[0]
    d["v"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    m = d.pivot_table(index="build", columns="v", values="threat", aggfunc="mean")
    with pd.option_context("display.width", 220):
        print(m.round(2).to_string())
        print(m.mean().round(2).to_string())
        print("wins:", m.idxmax(axis=1).value_counts().to_dict())


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3], sys.argv[4].split(","))
    report(sys.argv[2])
