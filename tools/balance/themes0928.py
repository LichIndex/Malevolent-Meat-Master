"""v0.9.28 (the climb): what a theme's map rule does to a build's hold. Ten of the Showroom's builds
(ads0924_state.json), each as the game assembles it, on one place of every theme (the Outskirts: Two
fronts; Rust Flats: Plates; Glow Crater: Radiation; Sewer Delta: Flood), seed 601, from threat 20 with
the v0.9.24 rules. Run it with LAB_ROOT pointing at a v0.9.27 tree for the control (no rules) and at a v0.9.28 tree for
the rules; `report` reads both CSVs when they're in results/.
    python3 tools/balance/themes0928.py run TAG          # -> results/themes0928_TAG_runs.csv
    python3 tools/balance/themes0928.py report CTRL TAG  # -> results/themes0928.json, printed
"""
from __future__ import annotations
import json
import sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import lab0924 as X  # noqa: E402
import relab0924 as R  # noqa: E402
import pool_builds as P  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
DESTS = ["outskirts", "rust_flats", "glow_crater", "sewer_delta"]
BUILDS = ["fry_cook", "grease_napalm", "arc_lancer", "meltdown_sniper", "hellmouth_furnace", "boiler_furnace", "frost_miser", "slow_cooker", "bandolier_juggler", "moonshine_juggler"]
SEEDS = tuple(int(x) for x in __import__("os").environ.get("LAB_SEEDS", "601").split(","))


def specs() -> dict:
    st = json.loads(R.STATE.read_text())["builds"]
    out = {}
    for bid, s in st.items():
        s = dict(s)
        s["key"] = tuple(s["key"]) if s.get("key") else None
        out[bid] = s
    return out


def run(tag: str) -> None:
    L.FPS = "30"
    import os
    if os.environ.get("LAB_ROOT"):
        L.ROOT = Path(os.environ["LAB_ROOT"])          # the game tree to play in (v0.9.27 for the control)
        L._content = None
    sp = specs()
    picks = [b for b in BUILDS if b in sp]
    for b in sp:
        if len(picks) >= 10:
            break
        if b not in picks:
            picks.append(b)
    jobs = []
    for bid in picks:
        kit = P.kit(sp[bid])
        for dest in DESTS:
            for s in SEEDS:
                j = job(f"{tag}_{bid}__{dest}_{s}", kit, s, dest=dest, cap=X.CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "dest": dest})
                j["overrides"] = R.RULES
                jobs.append(j)
    print(f"{tag}: {len(jobs)} runs at 30 fps ({', '.join(picks)})")
    save_rows(run_jobs(jobs, f"themes0928_{tag}"), RESULTS / f"themes0928_{tag}_runs.csv")


def _table(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"themes0928_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["dest"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    return d


def report(ctrl: str, tag: str) -> dict:
    c = _table(ctrl)
    t = _table(tag)
    col = "threat" if "threat" in t.columns else "max_threat"
    out = {"control": ctrl, "rules": tag, "dests": {}, "builds": {}}
    for dest in DESTS:
        cc = c[c["dest"] == dest][col].astype(float)
        tt = t[t["dest"] == dest][col].astype(float)
        out["dests"][dest] = {"control": round(cc.mean(), 2), "rules": round(tt.mean(), 2), "delta": round(tt.mean() - cc.mean(), 2),
                              "sd_rules": round(tt.std(), 2), "n": int(len(tt))}
    for b in sorted(t["build"].unique()):
        row = {}
        for dest in DESTS:
            cv = c[(c["build"] == b) & (c["dest"] == dest)][col].astype(float).mean()
            tv = t[(t["build"] == b) & (t["dest"] == dest)][col].astype(float).mean()
            row[dest] = round(tv - cv, 2)
        out["builds"][b] = row
    (RESULTS / "themes0928.json").write_text(json.dumps(out, indent=1))
    print(json.dumps(out, indent=1))
    return out


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2])
    else:
        report(sys.argv[2], sys.argv[3])
