"""v0.9.34 step 4 on: the forty builds at T5 under named rule sets, with and without layers.
    python3 tools/balance/layers0934.py state            # item0934_state.json: the free-lane state with each build's best keystone (k4)
    python3 tools/balance/layers0934.py run TAG variant[,..] layer[,..]     (layers: base noset noaff nokey)
    python3 tools/balance/layers0934.py report TAG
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
import rules0934  # noqa: E402
from labcore import job, run_jobs, save_rows, content  # noqa: E402
rules0934.apply()
RESULTS = Path(__file__).resolve().parent / "results"
STATE = RESULTS / "item0934_state.json"
EXO = json.loads((RESULTS / "exo0924_e1.json").read_text())
KEYMAP = {"fpE": ("igniter", "flashpoint"), "gat6": ("chassis", "gatling_drum"), "fev50": ("shroud", "fever_grip"), "double_distill": ("filter", "double_distill"),
          "blood_line": ("line", "blood_line"), "afterburner": ("pump", "afterburner"), "backdraft_ring": ("nozzle", "backdraft_ring")}


def aff(scale, keep=("bulging", "cooled", "searing")):
    """The affix ranges x scale (the kit carries the rolled values, so this is applied when the kit is made)."""
    return {"_aff": [scale, list(keep)]}


def merge(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            if isinstance(v, dict) and isinstance(out.get(k), dict):
                out[k] = merge(out[k], v)
            else:
                out[k] = copy.deepcopy(v)
    return out


LINES = [0.0, 0.3, 0.45, 0.65, 0.85, 1.0]
A5R = {"SET_TIER_LINES": LINES, "SET_PIECE_BONUS": [0.0, 0.03, 0.05, 0.08, 0.11, 0.14],
       "SET_BONUS_MULT": {"hellmouth": 0.0, "grease": 0.0, "deep_fryer": 0.3, "moonshine_run": 0.6, "glacier": 1.2, "meltdown": 1.2,
                          "slow_cooker": 1.4, "boiler_room": 1.6, "bandolier": 1.8, "tesla": 2.0}}
V = {
    "A0": {},
    "A1": aff(0.67),
    "A2": merge(aff(0.67), {"rules": {"SET_TIER_LINES": LINES, "SET_PIECE_BONUS": [0.0, 0.05, 0.08, 0.12, 0.16, 0.2]}}),
    "A3": merge(aff(0.67), {"rules": {"SET_TIER_LINES": LINES, "SET_PIECE_BONUS": [0.0, 0.02, 0.03, 0.05, 0.07, 0.09]}}),
    "A5": merge(aff(0.5), {"rules": {"SET_TIER_LINES": LINES, "SET_PIECE_BONUS": [0.0, 0.03, 0.05, 0.08, 0.11, 0.14],
                                    "SET_BONUS_MULT": {"hellmouth": 0.0, "grease": 0.0, "deep_fryer": 0.3, "moonshine_run": 0.6, "glacier": 1.2, "meltdown": 1.2,
                                                       "slow_cooker": 1.4, "boiler_room": 1.6, "bandolier": 1.8, "tesla": 2.0}}}),
    "A6": merge(aff(0.5), {"rules": dict(A5R, T5FX={"meltdown": "far", "tesla": "far", "boiler_room": "hot", "hellmouth": "hot", "glacier": "low", "slow_cooker": "low", "bandolier": "swap", "moonshine_run": "swap"})}),
    "A7": merge(aff(0.5), {"rules": dict(A5R, T5FX_CHANCE=0.1, T5FX={"meltdown": "far", "tesla": "far", "boiler_room": "hot", "hellmouth": "hot", "glacier": "low", "slow_cooker": "low", "bandolier": "swap", "moonshine_run": "swap"})}),
    "A8": merge(aff(0.5), {"rules": dict(A5R, T5FX_KIND_CHANCE={"far": 0.08, "hot": 0.08, "low": 0.03, "swap": 0.02}, T5FX={"meltdown": "far", "tesla": "far", "boiler_room": "hot", "hellmouth": "hot", "glacier": "low", "slow_cooker": "low", "bandolier": "swap", "moonshine_run": "swap"})}),
    "A9": merge(aff(0.5), {"rules": dict(A5R, FLARE_T5=0.08, T5FX_KIND_CHANCE={"far": 0.08, "hot": 0.10, "low": 0.02, "swap": 0.015}, T5FX={"meltdown": "far", "tesla": "far", "boiler_room": "hot", "hellmouth": "hot", "glacier": "low", "slow_cooker": "low", "bandolier": "swap", "moonshine_run": "swap"},
                                         SET_BONUS_MULT=dict(A5R["SET_BONUS_MULT"], bandolier=1.2, moonshine_run=0.3))}),
    "A4": merge(aff(0.5), {"rules": {"SET_TIER_LINES": LINES, "SET_PIECE_BONUS": [0.0, 0.03, 0.05, 0.08, 0.11, 0.14]}}),
}

V["X5"] = merge(V["A9"], {"rules": {"EXO_BONUS": 0.5}})
V["X10"] = merge(V["A9"], {"rules": {"EXO_BONUS": 1.0}})


def make_state():
    st = json.loads((RESULTS / "free0934_state.json").read_text())
    w = pd.read_csv(RESULTS / "keys0934_k4_summary.csv", index_col=0)
    ks = [c for c in w.columns if c in KEYMAP]
    for bid, spec in st["builds"].items():
        best = w.loc[bid, ks].astype(float).idxmax()
        spec["key"] = list(KEYMAP[best]) if float(w.loc[bid, best]) > 0.0 else None
    STATE.write_text(json.dumps(st, indent=1))
    print(pd.Series([(s["key"] or ["", "none"])[1] for s in st["builds"].values()]).value_counts().to_dict())


def kit(spec, layer, tier=5, quality=4, affs=None):
    if affs:
        a = content()["affixes"]
        saved = {k: (v["min"], v["max"]) for k, v in a.items()}
        for k, v in a.items():
            if k not in affs[1]:
                v["min"], v["max"] = float(v["min"]) * affs[0], float(v["max"]) * affs[0]
        try:
            return kit(spec, layer, tier, quality)
        finally:
            for k, (lo, hi) in saved.items():
                a[k]["min"], a[k]["max"] = lo, hi
    s = copy.deepcopy(spec)
    s["key"] = tuple(s["key"]) if s.get("key") else None
    if layer.startswith("g"):             # "g1_15": the build's affix 1 is a greater roll (x1.5) on every part
        idx, gm = int(layer[1]), int(layer.split("_")[1]) / 10.0
        target = s["aff"][idx] if idx < len(s["aff"]) else ""
        orig = B.affix_value
        B.affix_value = lambda aid, *a, **k: orig(aid, *a, **k) * (gm if aid == target else 1.0)
        try:
            return kit(spec, "base", tier, quality)
        finally:
            B.affix_value = orig
    swap = None
    if layer == "up":
        x = (EXO.get(spec.get("_id", "")) or {}).get("exotic", "")
        if x:
            swap = {x.split("_")[2]: x}
    if layer == "noset":
        s["set"] = ""
    if layer == "nokey":
        s["key"] = None
    old = dict(B.QAFFIXES); B.QAFFIXES[4] = max(3, len(s["aff"]))
    try:
        return B.build_kit(s, quality=1 if layer == "noaff" else quality, tier=tier, swap=swap)
    finally:
        B.QAFFIXES.clear(); B.QAFFIXES.update(old)


def run(tag, names, layers, seeds=(601, 602), only=None):
    L.FPS = "30"
    B.SET_ANY_LANE = True
    B.EXO_LANE = True
    st = json.loads(STATE.read_text())["builds"]
    jobs = []
    for bid, spec in st.items():
        if only and bid not in only:
            continue
        for v in names:
            vv = dict(V[v]); affs = vv.pop("_aff", None)
            r = merge(json.loads(json.dumps(R.RULES)), vv)
            for ly in layers:
                if ly == "nokey" and not spec.get("key"):
                    continue
                spec["_id"] = bid
                k = kit(spec, ly, affs=affs)
                rr = merge(r, {"rules": {"LAB_TEMPER": 10}}) if ly == "tmp" else r
                for sd in seeds:
                    j = job(f"{tag}_{bid}__{v}-{ly}_{sd}", k, sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT,
                            upgrades={"workbench": 8}, tags={"build": bid, "variant": v})
                    j["overrides"] = rr
                    jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, f"layers0934_{tag}"), RESULTS / f"layers0934_{tag}_runs.csv")


PICK = ["fry_cook", "deep_fryer_rad", "arc_lancer", "meltdown_lard", "hellmouth_napalm", "boiler_furnace", "glacier_ion", "frost_miser", "moonshine_juggler", "bandolier_ion"]
TIERS = {1: (2, 2.0), 2: (2, 6.0), 3: (3, 12.0), 4: (4, 16.0)}


def run_tiers(tag, names):
    """Ten builds as worn at T1 to T4 (no keystone below T4), with and without their set."""
    L.FPS = "30"
    B.SET_ANY_LANE = True
    st = json.loads(STATE.read_text())["builds"]
    jobs = []
    for bid in PICK:
        for v in names:
            vv = dict(V[v]); affs = vv.pop("_aff", None)
            r = merge(json.loads(json.dumps(R.RULES)), vv)
            for tier, (q, start) in TIERS.items():
                spec = dict(st[bid])
                if tier < 4:
                    spec["key"] = None
                for ly in ("base", "noset"):
                    k = kit(spec, ly, tier=tier, quality=q, affs=affs)
                    for sd in (601, 602):
                        j = job(f"{tag}_{bid}__{v}-t{tier}{ly}_{sd}", k, sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=start,
                                upgrades={"workbench": 8}, tags={"build": bid, "variant": v})
                        j["overrides"] = r
                        jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, f"layers0934_{tag}"), RESULTS / f"layers0934_{tag}_runs.csv")
    d = pd.read_csv(RESULTS / f"layers0934_{tag}_runs.csv")
    x = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["v"] = x.str.split("-").str[0]; d["tier"] = x.str.split("-").str[1].str[1].astype(int); d["ly"] = x.str.split("-").str[1].str[2:]
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1).str.split("__").str[0]
    m = d.pivot_table(index=["v", "tier", "build"], columns="ly", values="threat", aggfunc="mean")
    m["set_w"] = m["base"] - m["noset"]
    print(m.groupby(["v", "tier"])[["base", "set_w"]].mean().round(2).to_string())


def report(tag):
    d = pd.read_csv(RESULTS / f"layers0934_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1).str.split("__").str[0]
    x = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["v"] = x.str.split("-").str[0]; d["ly"] = x.str.split("-").str[1]
    st = json.loads(STATE.read_text())["builds"]
    m = d.pivot_table(index="build", columns=["v", "ly"], values="threat", aggfunc="mean")
    arch = pd.Series({b: st[b]["arch"] for b in m.index}); sets = pd.Series({b: st[b]["set"] for b in m.index})
    with pd.option_context("display.width", 250):
        for v in m.columns.levels[0]:
            mm = m[v]
            out = pd.DataFrame({"base": mm["base"]})
            for ly in mm.columns:
                if ly.startswith("no"):
                    out[ly[2:] + "_w"] = mm["base"] - mm[ly]
                elif ly != "base":
                    out[ly] = mm[ly] - mm["base"]
            print(v, "mean", out.mean().round(2).to_dict(), "sd", round(out["base"].std(), 2))
            print(out.groupby(arch).mean().round(2).to_string())
            if "set_w" in out:
                print(out.groupby(sets)["set_w"].mean().round(2).to_dict())
    m.round(3).to_csv(RESULTS / f"layers0934_{tag}_summary.csv")


if __name__ == "__main__":
    if sys.argv[1] == "state":
        make_state()
    elif sys.argv[1] == "tiers":
        run_tiers(sys.argv[2], sys.argv[3].split(","))
    elif sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3].split(","), sys.argv[4].split(","))
        report(sys.argv[2])
    else:
        report(sys.argv[2])
