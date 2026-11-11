"""v0.9.34: the forty builds under the rules as shipped (lab overrides standing in for the game branch's content).
    python3 tools/balance/final0934.py keys      # every keystone on every build at T5 (seeds 601-602) -> final0934_state.json
    python3 tools/balance/final0934.py lab       # T4 and T5, seeds 601-603 -> final0934_lab.json
The three new keystones ride on the old ids' slots: afterburner = Reaction Chamber, blood_line = Can Opener,
backdraft_ring = Feeding Frenzy.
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
import layers0934 as Y  # noqa: E402  (applies rules0934)
import keys0934 as K  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
STATE = RESULTS / "final0934_state.json"
NEWKEYS = {}
for n in ("rc6", "co13", "ff10"):
    NEWKEYS.update(K.PROTO[n][2])
FINAL = Y.merge(Y.V["A9"], {"rules": {"EXO_BONUS": 1.0}, "keystones": NEWKEYS})
AFFS = FINAL.pop("_aff")
KEYS = [("pump", "afterburner"), ("nozzle", "backdraft_ring"), ("line", "blood_line"), ("filter", "double_distill"),
        ("shroud", "fever_grip"), ("igniter", "flashpoint"), ("chassis", "gatling_drum")]
RENAME = {"afterburner": "reaction_chamber", "blood_line": "can_opener", "backdraft_ring": "feeding_frenzy"}


def rules():
    return Y.merge(json.loads(json.dumps(R.RULES)), FINAL)


def keys():
    L.FPS = "30"; B.SET_ANY_LANE = True; B.EXO_LANE = True
    st = json.loads(Y.STATE.read_text())
    jobs = []
    for bid, spec in st["builds"].items():
        for key in [None] + KEYS:
            s = dict(spec); s["key"] = list(key) if key else None
            k = Y.kit(s, "base", affs=AFFS)
            for sd in (601, 602):
                j = job(f"fk_{bid}__{key[1] if key else 'none'}_{sd}", k, sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT, upgrades={"workbench": 8})
                j["overrides"] = rules(); jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, "final0934_keys"), RESULTS / "final0934_keys_runs.csv")
    d = pd.read_csv(RESULTS / "final0934_keys_runs.csv")
    d["build"] = d["id"].str.replace("fk_", "", n=1).str.split("__").str[0]; d["v"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    m = d.pivot_table(index="build", columns="v", values="threat", aggfunc="mean")
    ks = [c for c in m.columns if c != "none"]
    w = m[ks].sub(m["none"], axis=0)
    best = w.idxmax(axis=1)
    slot = {k[1]: k[0] for k in KEYS}
    for bid, spec in st["builds"].items():
        spec["key"] = [slot[best[bid]], best[bid]] if float(w.loc[bid, best[bid]]) > 0 else None
    STATE.write_text(json.dumps(st, indent=1))
    arch = pd.Series({b: s["arch"] for b, s in st["builds"].items()})
    print(w.mean().round(2).to_dict()); print(best.value_counts().to_dict()); print(pd.crosstab(arch, best).to_string())
    w.round(3).to_csv(RESULTS / "final0934_keys_summary.csv")


def lab():
    L.FPS = "30"; B.SET_ANY_LANE = True; B.EXO_LANE = True
    st = json.loads(STATE.read_text())["builds"]
    jobs = []
    for bid, spec in st.items():
        for tier in (4, 5):
            k = Y.kit(spec, "base", tier=tier, affs=AFFS)
            for sd in (601, 602, 603):
                j = job(f"fl_{bid}__t{tier}_{sd}", k, sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT, upgrades={"workbench": 8})
                j["overrides"] = rules(); jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, "final0934_lab"), RESULTS / "final0934_lab_runs.csv")
    d = pd.read_csv(RESULTS / "final0934_lab_runs.csv")
    d["build"] = d["id"].str.replace("fl_", "", n=1).str.split("__").str[0]; d["t"] = d["id"].str.split("__").str[1].str[:2]
    m = d.pivot_table(index="build", columns="t", values="threat", aggfunc="mean")
    out = {b: {"lab": round(float(m.loc[b, "t4"]), 2), "lab5": round(float(m.loc[b, "t5"]), 2)} for b in m.index}
    (RESULTS / "final0934_lab.json").write_text(json.dumps(out, indent=1))
    arch = pd.Series({b: st[b]["arch"] for b in m.index})
    print(m.mean().round(2).to_dict(), m.std().round(2).to_dict()); print(m.groupby(arch).mean().round(2).to_string())


if __name__ == "__main__":
    {"keys": keys, "lab": lab}[sys.argv[1]]()
