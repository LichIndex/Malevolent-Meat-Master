"""v0.9.34 step 2: free lanes. The forty builds at T5 re-pick their lanes with set pieces free of their
fixed lane (builds.SET_ANY_LANE): every non-keystone slot tries its other two lanes, and a change worth
KEEP on two seeds is kept. State: results/free0934_state.json (a copy of the ads' state).
    python3 tools/balance/free0934.py init | round | final
"""
from __future__ import annotations
import json, shutil, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import relab0924 as R  # noqa: E402
import pool_builds as P  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
STATE = RESULTS / "free0934_state.json"
P.STATE = STATE
B.SET_ANY_LANE = True
import rules0934
rules0934.apply()


def variants(kind, spec):
    return [(n, s, b) for n, s, b in R._variants(kind, spec) if not n.startswith("mod_")]


P.variants = variants


def kit(spec, behavior=""):
    s = dict(spec)
    s["key"] = tuple(spec["key"]) if spec.get("key") else None
    old = dict(B.QAFFIXES)
    B.QAFFIXES[4] = max(3, len(s["aff"]))
    try:
        return B.build_kit(s, tier=5)
    finally:
        B.QAFFIXES.clear(); B.QAFFIXES.update(old)


P.kit = kit

if __name__ == "__main__":
    if sys.argv[1] == "init":
        shutil.copy(RESULTS / "ads0924_state.json", STATE)
        st = json.loads(STATE.read_text()); st["log"] = []; STATE.write_text(json.dumps(st, indent=1))
    elif sys.argv[1] == "init2":       # a second pass from the first round's picks, under the settled lanes
        pass
    elif sys.argv[1] == "round":
        P.run_round("lanes", "30")
    elif sys.argv[1] == "final":
        P.final()
