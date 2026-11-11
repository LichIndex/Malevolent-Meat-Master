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
RESULTS = Path(__file__).resolve().parent / "results"
KEYS = [("pump", "afterburner"), ("nozzle", "backdraft_ring"), ("line", "blood_line"), ("filter", "double_distill"),
        ("shroud", "fever_grip"), ("igniter", "flashpoint"), ("chassis", "gatling_drum")]
EXTRA = {}          # name -> (slot, id) for prototype keystones


def kit(spec, key):
    s = dict(spec); s["key"] = key
    old = dict(B.QAFFIXES); B.QAFFIXES[4] = max(3, len(s["aff"]))
    try:
        return B.build_kit(s, tier=5)
    finally:
        B.QAFFIXES.clear(); B.QAFFIXES.update(old)


def run(tag, state="free0934_state.json", rules=None, any_lane=True, only=None):
    L.FPS = "30"
    B.SET_ANY_LANE = any_lane
    st = json.loads((RESULTS / state).read_text())["builds"]
    r = json.loads(json.dumps(R.RULES))
    r.setdefault("rules", {})["SET_FREE_LANE"] = bool(any_lane)
    if rules:
        r.setdefault("rules", {}).update(rules)
    jobs = []
    for bid, spec in st.items():
        for key in [None] + KEYS + list(EXTRA.values()):
            if only and key and key[1] not in only:
                continue
            name = key[1] if key else "none"
            for sd in (601, 602):
                j = job(f"{tag}_{bid}__{name}_{sd}", kit(spec, key), sd, dest=spec["dest"], cap=X.CAP + 1200.0, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                j["overrides"] = r
                jobs.append(j)
    print(len(jobs), "runs")
    save_rows(run_jobs(jobs, f"keys0934_{tag}"), RESULTS / f"keys0934_{tag}_runs.csv")


if __name__ == "__main__":
    run(sys.argv[2], *(sys.argv[3:4]))
