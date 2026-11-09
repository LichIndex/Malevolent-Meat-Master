"""v0.9.24: writes the forty Showroom ads from the re-pick lab's state (tools/balance/results/ads0924_state.json),
the lab's numbers (lab0924_<tag>.json: "lab" per build) and the affix round's behavior gains, through
make_ads' copy and lines. The twenty retired sets' ads are gone; the rest keep their ids and copy.
    python3 tools/showroom/make_ads0924.py <state.json> <lab.json> [beh_gains.json] [exo_picks.json]
exo_picks.json is the exotic round's (exo0924_<tag>.json: {build: {exotic, slot, gain}}); without it the v0.9.9 picks.
"""
from __future__ import annotations
import json
import re
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
import make_ads as M  # noqa: E402
import ad_copy  # noqa: E402


def main(state_path: str, lab_path: str, beh_path: str = "", exo_path: str = "") -> None:
    state = json.loads(Path(state_path).read_text())["builds"]
    lab = json.loads(Path(lab_path).read_text())
    beh = json.loads(Path(beh_path).read_text()) if beh_path else {}
    old = json.loads((HERE / "pool_v089.json").read_text())
    ups = json.loads((HERE / "ad_pool_a099.json").read_text())
    if exo_path:
        ups = {k: {"upgrade": {"exotic": v["exotic"], "gain": v["gain"]}} for k, v in json.loads(Path(exo_path).read_text()).items() if v.get("exotic")}
    labn = {k: float(lab[k]["lab"]) for k in state}
    order = sorted(state, key=lambda k: (M.ARCH_ORDER.index(state[k]["arch"]), -labn[k], k))
    blocks = []
    for k in order:
        b = dict(state[k])
        b.pop("mod", None)
        L = {"lab": labn[k], "upgrade": dict(ups.get(k, {}).get("upgrade") or {})}
        relab = {k: {"lab": labn[k], "upgrade_gain": float(lab[k].get("upgrade_gain", -9.0)), "mut_gain": float(lab[k].get("mut_gain", -9.0))}}
        blocks.append(M.ad_block(k, b, {k: L}, {k: beh.get(k, {})}, relab))
    block = "const ADS := [\n" + "\n".join(blocks) + "\n]\n"
    gd = ROOT / "scripts/data/build_ads.gd"
    src = gd.read_text()
    new, n = re.subn(r"const ADS := \[\n.*?\n\]\n", lambda _: block, src, count=1, flags=re.S)
    assert n == 1
    gd.write_text(new)
    print(f"{len(order)} ads written")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "", sys.argv[4] if len(sys.argv) > 4 else "")
