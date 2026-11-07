"""v0.9.3: re-measure the 60 Showroom ads with map bosses in the game (the lab branch has the game's
v0.9.3 code merged in). For each ad: its build at seeds 601-603 (the new lab number, the mean),
its exotic upgrade and its mutation at 601-602 (their gains against the new base at the same seeds).
The upgrade and mutation picks stay what ad_pool (a089) and ad_mut (m089) chose.

    python3 tools/balance/ad_relab.py run proposals/adopted_v089.json tag [base|full]
    python3 tools/balance/ad_relab.py report tag [old_lab.json]   # -> results/ad_relab_<tag>.json
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import pool_builds as P  # noqa: E402
import pool_exotics as X  # noqa: E402
import rework_lab as R  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
MIN_MUT = 0.2


def _picks() -> tuple[dict, dict]:
    ups = json.loads((RESULTS / "ad_pool_a089.json").read_text())
    muts = json.loads((RESULTS / "ad_mut_m089.json").read_text())
    up = {k: v["upgrade"]["exotic"] for k, v in ups.items() if v.get("upgrade")}
    mu = {}
    for k, g in muts.items():
        m = max(sorted(g), key=lambda x: g[x])
        if float(g[m]) >= MIN_MUT:
            mu[k] = m
    return up, mu


def run(prop_path: str, tag: str, mode: str = "full") -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    full = P.load()
    state = full["builds"]
    up, mu = _picks()
    jobs = []
    with R._AffixRanges(prop):
        var, _ = X.plan(full)
        for bid, raw in state.items():
            spec = X._spec(raw)
            base = B.build_kit(spec)
            kits = [("base", base, (601, 602, 603))]
            if mode == "full":
                k = var.get((bid, up.get(bid, ""), "slot"))
                if k is not None:
                    kits.append(("up", k, (601, 602)))
                if bid in mu:
                    slot = "nozzle" if not spec["key"] or spec["key"][0] != "nozzle" else "line"
                    kits.append(("mut", B.build_kit(spec, behaviors={slot: mu[bid]}), (601, 602)))
            for name, kit, seeds in kits:
                for s in seeds:
                    j = job(f"{tag}_{bid}__{name}_{s}", kit, s, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT,
                            upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                    j["overrides"] = prop
                    jobs.append(j)
    print(f"{tag} re-lab ({mode}): {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"ad_relab_{tag}"), RESULTS / f"ad_relab_{tag}_runs.csv")


def report(tag: str, old: str = "") -> dict:
    d = pd.read_csv(RESULTS / f"ad_relab_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    up, mu = _picks()
    old_lab = json.loads(Path(old).read_text()) if old else {}
    out = {}
    for bid, g in d.groupby("build"):
        base = g[g["variant"] == "base"].set_index("seed")["threat"]
        row = {"lab": round(float(base.mean()), 2)}
        for v, key, pick in (("up", "upgrade_gain", up.get(bid)), ("mut", "mut_gain", mu.get(bid))):
            e = g[g["variant"] == v]
            if pick and not e.empty:
                row[key] = round(float(sum(float(r["threat"]) - float(base[str(r["seed"])]) for _, r in e.iterrows()) / len(e)), 2)
        if bid in old_lab:
            row["old"] = old_lab[bid]["lab"]
        out[bid] = row
    (RESULTS / f"ad_relab_{tag}.json").write_text(json.dumps(out, indent=1))
    df = pd.DataFrame(out).T.sort_values("lab", ascending=False)
    if "old" in df:
        df["drop"] = df["lab"] - df["old"]
    with pd.option_context("display.width", 160, "display.max_rows", 80):
        print(df.to_string())
        print(df.describe().to_string())
    return out


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3], sys.argv[4] if len(sys.argv) > 4 else "full")
    else:
        report(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "")
