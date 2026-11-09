"""v0.9.24 (the parts): the forty Showroom ads re-picked under the new rules. pool_builds' rounds
(affixes, keystone, lanes) on a state seeded from the game's own ads, each round keeping a change worth
KEEP or more on two seeds. Lanes are tried only in the slots a build fills with lane parts (a set piece's
lane is fixed now, and the pieces sit where their lane is the build's). Every job carries the round's
rule overrides (RULES), so the picks are made under the balance the report proposes.
    python3 tools/balance/relab0924.py init
    python3 tools/balance/relab0924.py round aff|key|lanes
    python3 tools/balance/relab0924.py state          # the specs as build_ads.gd wants them (lanes, key, aff)
"""
from __future__ import annotations
import copy
import json
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
import lab0924 as X  # noqa: E402
import pool_builds as P  # noqa: E402
from labcore import content, job  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
STATE = RESULTS / "ads0924_state.json"
RULES = json.loads((Path(__file__).resolve().parent / "proposals" / "p3_0924.json").read_text())

P.STATE = STATE
P.AFFIXES = ["potent", "pressurized", "sticky", "recycling", "cooled", "bulging", "catalytic", "searing"]
P.BEHAVIORS = ["chill", "spread", "toxic", "volatile", "marked", "overkill"]
P.KEYS = {
    "Brawler": [("line", "blood_line"), ("pump", "afterburner"), ("nozzle", "backdraft_ring"), ("igniter", "flashpoint")],
    "Lancer": [("shroud", "fever_grip"), ("chassis", "gatling_drum"), ("filter", "double_distill"), ("igniter", "flashpoint")],
    "Furnace": [("pump", "afterburner"), ("igniter", "flashpoint"), ("filter", "double_distill"), ("shroud", "fever_grip")],
    "Miser": [("filter", "double_distill"), ("shroud", "fever_grip"), ("line", "blood_line"), ("igniter", "flashpoint")],
    "Juggler": [("chassis", "gatling_drum"), ("line", "blood_line"), ("pump", "afterburner"), ("igniter", "flashpoint")],
}


def _set_slots(spec: dict) -> set:
    """The slots a set piece fills: its fixed lane is the build's lane there."""
    if not spec.get("set"):
        return set()
    out = set()
    for pid in content()["sets"][spec["set"]]["pieces"]:
        pc = content()["set_pieces"][pid]
        if spec["lanes"].get(pc["slot"]) == pc.get("lane"):
            out.add(pc["slot"])
    return out


_variants = P.variants


def variants(kind: str, spec: dict) -> list:
    out = []
    for name, s, beh in _variants(kind, spec):
        if name.startswith("mod_"):
            continue
        if kind == "lanes":
            slot = name.split("_")[1]
            if slot in _set_slots(spec):
                continue
        if kind == "key" and s.get("set") and len(_set_slots(s) - ({s["key"][0]} if s.get("key") else set())) < 4:
            continue                              # a keystone that would take a set slot the build needs
        out.append((name, s, beh))
    return out


P.variants = variants
_job0 = P._job


def _job(tag, bid, variant, spec, seed, behavior=""):
    j = _job0(tag, bid, variant, spec, seed, behavior)
    j["overrides"] = RULES
    return j


P._job = _job


def init() -> None:
    builds = {}
    for bid, spec in X.ads().items():
        s = dict(spec)
        s["key"] = list(spec["key"]) if spec["key"] else None
        s["mod"] = ""
        builds[bid] = s
    STATE.write_text(json.dumps({"builds": builds, "log": []}, indent=1))
    print(f"{len(builds)} ads -> {STATE}")


def state() -> None:
    st = json.loads(STATE.read_text())
    for bid, s in st["builds"].items():
        print(bid, json.dumps({"lanes": s["lanes"], "key": s["key"] or [], "aff": s["aff"]}))
    for e in st["log"]:
        print(e["round"], e["tag"], len(e["changed"]), "changed")


if __name__ == "__main__":
    if sys.argv[1] == "init":
        init()
    elif sys.argv[1] == "round":
        P.run_round(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "30")
    else:
        state()
