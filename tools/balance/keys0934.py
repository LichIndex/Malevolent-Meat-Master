"""v0.9.34 step 3: every keystone on every build. The forty builds (free-lane state) at T5 with each of the
seven keystones and with none, seeds 601-602.
    python3 tools/balance/keys0934.py run TAG [state.json] [rules.json]
"""
from __future__ import annotations
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import lab0924 as X  # noqa: E402
import relab0924 as R  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
import rules0934  # noqa: E402
rules0934.apply()
RESULTS = Path(__file__).resolve().parent / "results"
KEYS = [("pump", "afterburner"), ("nozzle", "backdraft_ring"), ("line", "blood_line"), ("filter", "double_distill"),
        ("shroud", "fever_grip"), ("igniter", "flashpoint"), ("chassis", "gatling_drum")]
def ln(stat, amount, benefit=True):
    return {"stat": stat, "amount": amount, "step": 0.0, "benefit": benefit}


def bore(mult, rest, cone=-0.6, rng=1.3):
    return ("nozzle", "backdraft_ring", {"backdraft_ring": {"primary_mult": rng, "lines": [ln("cone_pct", cone, False)],
            "mechanics": {"ring_radius": 0.0, "focus_mult": mult, "focus_rest": rest}}})


# name -> (slot, id, {keystone overrides}) for prototype keystones (Bore Sight rides on the unused Backdraft Ring)
EXTRA = {}
def mech(slot, kid, **m):
    return (slot, kid, {kid: {"mechanics": m}})


PROTO = {"bore25": bore(2.5, 0.5), "bore35": bore(3.5, 0.5), "bore30w": bore(3.0, 1.0, cone=-0.4),
         "gat8": mech("chassis", "gatling_drum", gatling=0.8), "gat7": mech("chassis", "gatling_drum", gatling=0.7),
         "fpA": mech("igniter", "flashpoint", flashpoint=0.875, flash_close=0.8), "fpB": mech("igniter", "flashpoint", flashpoint=0.875, flash_close=1.5),
         "lt15": ("shroud", "fever_grip", {"fever_grip": {"lines": [], "mechanics": {"fever": 0.0, "lock_mult": 1.0, "long_mult": 1.5, "long_near": 0.3}}}),
         "lt25": ("shroud", "fever_grip", {"fever_grip": {"lines": [], "mechanics": {"fever": 0.0, "lock_mult": 1.0, "long_mult": 2.5, "long_near": 0.4}}}),
         "fpC": mech("igniter", "flashpoint", flashpoint=0.875, flash_close=2.5), "fpD": mech("igniter", "flashpoint", flashpoint=1.0, flash_close=2.0),
         "fev50": mech("shroud", "fever_grip", fever=5.0), "ab50": mech("pump", "afterburner", afterburner=5.0),
         "gat6": mech("chassis", "gatling_drum", gatling=0.6), "fpE": mech("igniter", "flashpoint", flashpoint=0.875, flash_close=2.0),
         # v0.9.34: three new keystones, prototyped on the slots of the three they replace
         "rc3": ("pump", "afterburner", {"afterburner": {"primary_mult": 1.0, "lines": [ln("react_pct", 3.0), ln("heat_pct", 0.2, False)], "mechanics": {"afterburner": 0.0, "lock_mult": 1.0}}}),
         "rc6": ("pump", "afterburner", {"afterburner": {"primary_mult": 1.0, "lines": [ln("react_pct", 6.0), ln("heat_pct", 0.2, False)], "mechanics": {"afterburner": 0.0, "lock_mult": 1.0}}}),
         "co10": ("line", "blood_line", {"blood_line": {"lines": [ln("flow_pct", -0.15, False)], "mechanics": {"blood_line": 0.0, "blood_mult": 0.0, "pierce": 1.0}}}),
         "co13": ("line", "blood_line", {"blood_line": {"lines": [], "mechanics": {"blood_line": 0.0, "blood_mult": 0.0, "pierce": 1.3}}}),
         "ff5": ("nozzle", "backdraft_ring", {"backdraft_ring": {"lines": [ln("cone_pct", 0.8)], "mechanics": {"ring_radius": 0.0, "streak_per": 0.05, "streak_cap": 1.5}}}),
         "ff10": ("nozzle", "backdraft_ring", {"backdraft_ring": {"lines": [ln("cone_pct", 0.8)], "mechanics": {"ring_radius": 0.0, "streak_per": 0.1, "streak_cap": 2.5}}}),
         "bl3": mech("line", "blood_line", blood_mult=3.0),
         "fev25": mech("shroud", "fever_grip", fever=2.5), "fev35": mech("shroud", "fever_grip", fever=3.5),
         "ab26": mech("pump", "afterburner", afterburner=2.6), "ab34": mech("pump", "afterburner", afterburner=3.4)}


def kit(spec, key):
    s = dict(spec); s["key"] = key
    old = dict(B.QAFFIXES); B.QAFFIXES[4] = max(3, len(s["aff"]))
    try:
        return B.build_kit(s, tier=5)
    finally:
        B.QAFFIXES.clear(); B.QAFFIXES.update(old)


def run(tag, state="item0934_state.json", rules=None, any_lane=True, only=None, builds_only=None):
    L.FPS = "30"
    B.SET_ANY_LANE = any_lane
    st = json.loads((RESULTS / state).read_text())["builds"]
    r = json.loads(json.dumps(R.RULES))
    r.setdefault("rules", {})["SET_FREE_LANE"] = bool(any_lane)
    if rules:
        r.setdefault("rules", {}).update(rules)
    jobs = []
    for bid, spec in st.items():
        cands = [("none", None, {})] + [(k[1], k, {}) for k in KEYS] + [(n, (e[0], e[1]), e[2]) for n, e in EXTRA.items()]
        for name, key, kov in cands:
            if only and name not in only:
                continue
            if builds_only and bid not in builds_only:
                continue
            for sd in (601, 602):
                j = job(f"{tag}_{bid}__{name}_{sd}", kit(spec, key), sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                rr = json.loads(json.dumps(r))
                if kov:
                    rr.setdefault("keystones", {}).update(kov)
                j["overrides"] = rr
                jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, f"keys0934_{tag}"), RESULTS / f"keys0934_{tag}_runs.csv")


if __name__ == "__main__":
    if len(sys.argv) > 3 and sys.argv[3] == "proto":       # run TAG proto name,name [build,build]
        names = sys.argv[4].split(",")
        EXTRA.update({n: PROTO[n] for n in names})
        run(sys.argv[2], only=names, builds_only=sys.argv[5].split(",") if len(sys.argv) > 5 else None)
    else:
        run(sys.argv[2], *(sys.argv[3:4]))
