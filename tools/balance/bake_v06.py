"""v0.6: write a tuning proposal (the lab's override JSON) into the game files.

    python3 tools/balance/bake_v06.py proposals_v06/final.json [--dry]

Handles the parts of a proposal the v0.6 pass used:
  rules       -> static var defaults in scripts/data/balance.gd, EndgameDB.INFESTED_FROM,
                 and DEST_GROWTH into world_db.gd's destination growth tables
  sets        -> content/sets/<id>.tres bonus sub-resources (stats + mechanics; text via "texts")
  archetypes  -> content/archetypes/<slot>_<id>.tres (primary_mult, lines, mechanics)
  keystones   -> content/keystones/<id>.tres (mechanics)
  fuels       -> content/fuels/<id>.tres (dmg and mechanics)
Player-facing strings are given explicitly in the proposal under "texts":
  {"sets": {"grease": {"2": "Lard stacks +60% damage"}}, "archetypes": {"lance": {"benefit": "..."}},
   "keystones": {"backdraft_ring": {"rule": "..."}}, "fuels": {"fuel_rad": {"description": "..."}}}
A .bak copy is kept next to every file it changes.
"""
from __future__ import annotations

import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DRY = "--dry" in sys.argv


def fmt(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, int):
        return str(v)
    if isinstance(v, float):
        s = repr(float(v))
        return s
    if isinstance(v, str):
        return json.dumps(v)
    if isinstance(v, list):
        return "[" + ", ".join(fmt(x) for x in v) + "]"
    if isinstance(v, dict):
        return "{" + ", ".join(f"{json.dumps(k)}: {fmt(x)}" for k, x in v.items()) + "}"
    raise ValueError(v)


def write(path: Path, text: str, old: str) -> None:
    if text == old:
        return
    print(f"  wrote {path.relative_to(ROOT)}")
    if DRY:
        return
    bak = path.with_suffix(path.suffix + ".bak")
    if not bak.exists():
        shutil.copy(path, bak)
    path.write_text(text)


def set_field(block: str, key: str, value) -> str:
    """Set `key = value` inside a .tres block; value None or 0 removes the line (Godot omits defaults)."""
    pat = re.compile(rf"^{re.escape(key)} = .*$", re.M)
    if value is None or (isinstance(value, (int, float)) and not isinstance(value, bool) and value == 0):
        return pat.sub("", block).replace("\n\n\n", "\n\n")
    line = f"{key} = {fmt(value) if not isinstance(value, str) or key in ('text', 'benefit', 'drawback', 'rule', 'cost_text', 'description', 'stat_1', 'stat_2', 'stat_3', 'stat_4') else value}"
    if isinstance(value, str):
        line = f"{key} = {json.dumps(value)}"
    if pat.search(block):
        return pat.sub(line, block, count=1)
    return block.rstrip("\n") + "\n" + line + "\n"


# ----------------------------------------------------------------------- rules
def bake_rules(rules: dict) -> None:
    p = ROOT / "scripts/data/balance.gd"
    s = old = p.read_text()
    for k, v in rules.items():
        if k == "DEST_GROWTH" or k.startswith("EndgameDB."):
            continue
        key = k.replace("Balance.", "")
        pat = re.compile(rf"^(static var {key} := ).*?(\s*#.*)?$", re.M)
        if not pat.search(s):
            raise SystemExit(f"rule {key} not found in balance.gd")
        s = pat.sub(lambda m: m.group(1) + fmt(v) + (m.group(2) or ""), s, count=1)
    write(p, s, old)
    if "EndgameDB.INFESTED_FROM" in rules:
        p = ROOT / "scripts/data/endgame_db.gd"
        s = old = p.read_text()
        s = re.sub(r"^static var INFESTED_FROM := \d+", f"static var INFESTED_FROM := {int(rules['EndgameDB.INFESTED_FROM'])}", s, flags=re.M)
        write(p, s, old)
    if "DEST_GROWTH" in rules:
        p = ROOT / "scripts/data/world_db.gd"
        s = old = p.read_text()
        for dest, pools in rules["DEST_GROWTH"].items():
            i = s.index(f'"{dest}": {{')
            j = s.index('"growth":', i)
            k = s.index("}", j)
            g = s[j:k + 1]
            for pool, val in pools.items():
                g = re.sub(rf'"{pool}": [0-9.]+', f'"{pool}": {val:.2f}', g)
            s = s[:j] + g + s[k + 1:]
        write(p, s, old)


# ----------------------------------------------------------------------- .tres helpers
def sub_blocks(text: str) -> dict:
    """id -> (start, end) of each [sub_resource ... id="X"] block."""
    out = {}
    for m in re.finditer(r'^\[sub_resource type="Resource" id="([^"]+)"\]\n', text, re.M):
        start = m.start()
        nxt = text.find("\n[", m.end())
        out[m.group(1)] = (start, len(text) if nxt < 0 else nxt + 1)
    return out


def bake_sets(sets: dict, texts: dict) -> None:
    for sid, tiers in sets.items():
        p = ROOT / f"content/sets/{sid}.tres"
        s = old = p.read_text()
        for tier in sorted(set(tiers) | set(texts.get(sid, {}))):
            ref = re.search(rf'^bonus_{tier} = SubResource\("([^"]+)"\)', s, re.M).group(1)
            blocks = sub_blocks(s)
            a, b = blocks[ref]
            block = s[a:b]
            o = tiers.get(tier, {})
            for k, v in o.get("mechanics", {}).items():
                block = set_field(block, k, v)
            for stat, amount in o.get("stats", {}).items():
                m1 = re.search(r'^stat_1 = "([^"]+)"', block, re.M)
                m2 = re.search(r'^stat_2 = "([^"]+)"', block, re.M)
                if m1 and m1.group(1) == stat:
                    block = set_field(block, "amount_1", float(amount))
                elif m2 and m2.group(1) == stat:
                    block = set_field(block, "amount_2", float(amount))
                elif not m1:
                    block = set_field(block, "stat_1", stat)
                    block = set_field(block, "amount_1", float(amount))
                elif not m2:
                    block = set_field(block, "stat_2", stat)
                    block = set_field(block, "amount_2", float(amount))
                else:
                    raise SystemExit(f"{sid} {tier}: no free stat line for {stat}")
            if tier in texts.get(sid, {}):
                block = set_field(block, "text", texts[sid][tier])
            s = s[:a] + block + s[b:]
        write(p, s, old)


def resource_section(text: str) -> tuple[int, int]:
    a = text.index("[resource]")
    return a, len(text)


def bake_simple(folder: str, entries: dict, texts: dict, name_of) -> None:
    for eid, o in entries.items():
        p = name_of(eid)
        s = old = p.read_text()
        a, b = resource_section(s)
        block = s[a:b]
        for k, v in o.items():
            if k == "mechanics":
                for mk, mv in v.items():
                    block = set_field(block, mk, mv)
            elif k == "lines":
                # rewrite stat_N / amount_N pairs in order (lines carry benefit flags the files infer from sign)
                for n in range(1, 5):
                    block = set_field(block, f"stat_{n}", None)
                    block = set_field(block, f"amount_{n}", None)
                    block = set_field(block, f"step_{n}", None)
                ben = [ln for ln in v if ln.get("benefit", True)]
                drw = [ln for ln in v if not ln.get("benefit", True)]
                for slots_, lst in (((1, 2), ben), ((3, 4), drw)):     # lines 1-2 benefits, 3-4 drawbacks
                    for slot_n, ln in zip(slots_, lst):
                        block = set_field(block, f"stat_{slot_n}", ln["stat"])
                        block = set_field(block, f"amount_{slot_n}", float(ln["amount"]))
                        if float(ln.get("step", 0.0)):
                            block = set_field(block, f"step_{slot_n}", float(ln["step"]))
            else:
                block = set_field(block, k, v)
        for tk, tv in texts.get(eid, {}).items():
            block = set_field(block, tk, tv)
        s = s[:a] + block
        write(p, s, old)


def main(argv):
    prop = json.loads(Path(argv[1]).read_text())
    texts = prop.get("texts", {})
    if "rules" in prop:
        bake_rules(prop["rules"])
    if "sets" in prop:
        bake_sets(prop["sets"], texts.get("sets", {}))
    arch_dir = ROOT / "content/archetypes"
    if "archetypes" in prop:
        bake_simple("archetypes", prop["archetypes"], texts.get("archetypes", {}),
                    lambda i: next(arch_dir.glob(f"*_{i}.tres")))
    if "keystones" in prop:
        bake_simple("keystones", prop["keystones"], texts.get("keystones", {}),
                    lambda i: ROOT / f"content/keystones/{i}.tres")
    if "fuels" in prop:
        fixed = {}
        for fid, o in prop["fuels"].items():
            o = dict(o)
            fixed[fid] = o
        bake_simple("fuels", fixed, texts.get("fuels", {}), lambda i: ROOT / f"content/fuels/{i}.tres")


if __name__ == "__main__":
    main(sys.argv)
