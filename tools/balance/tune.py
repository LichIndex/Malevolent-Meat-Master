"""The balance tuning loop.

    python3 tools/balance/tune.py score                    # 1. score every effect, flag outliers, suggest values
    python3 tools/balance/tune.py try proposals.json       # 2. re-test just those effects with the proposed values
    python3 tools/balance/tune.py apply proposals.json     # 3. write the values into content/effects/*.tres
    python3 tools/balance/tune.py sweep variants.json      # compare several candidate values at once (one fuel)

`score` reads results/isolate.csv (made by `experiments.py isolate`) and
writes results/effects.csv plus results/suggestions.json. `try` re-runs only
the affected isolation tests with the proposal applied in memory (no file is
edited) and prints before/after. `apply` edits effect files (affix roll
ranges and behavior mechanics; set bonuses are edited in the Inspector, see
CONTENT_GUIDE.md) and keeps a .bak of every file it changes.

proposals.json uses the balance lab's override format:
    {"affixes":   {"recycling": {"min": 0.4, "max": 1.0}},
     "behaviors": {"volatile": {"explode_stacks": 5}},
     "sets":      {"hellmouth": {"4": {"mechanics": {"endless_burn": 1}}}}}
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import pandas as pd

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import analyze as A  # noqa: E402
import experiments as E  # noqa: E402
import labcore as L  # noqa: E402

ROOT = HERE.parents[1]
pd.set_option("display.width", 200)
pd.set_option("display.max_rows", 300)


def score(quiet=False):
    df = A.load_isolation()
    cal = A.calibrate(df)
    et = A.flag(A.effect_table(df, cal))
    et.to_csv(A.RESULTS / "effects.csv", index=False)
    sug = A.suggest(et, cal, L.content())
    (A.RESULTS / "suggestions.json").write_text(json.dumps(sug, indent=2))
    if not quiet:
        print(f"calibration: {cal['threat_per_doubling']:.2f} threat levels per doubling of damage "
              f"(1 threat level = x{2 ** (1 / cal['threat_per_doubling']):.2f} damage)")
        cols = ["test", "category", "delta", "se", "p", "score", "vs_median", "flag"]
        print(et.sort_values(["category", "score"])[cols].to_string(index=False, float_format=lambda v: f"{v:.3f}"))
        print("\nsuggestions:")
        for s in sug:
            print(f"  {s['what']}: {s['now']} -> {s['suggest']}")
    return df, cal, et


def _affected(prop: dict, tests: list[str]) -> list[str]:
    out = []
    for t in tests:
        kind, eff = t.split("|")[0], t.split("|")[1]
        if kind == "affix" and eff in prop.get("affixes", {}):
            out.append(t)
        elif kind.startswith("behavior") and any(b in eff for b in prop.get("behaviors", {})):
            out.append(t)
        elif kind == "nozzle" and eff in prop.get("parts", {}):
            out.append(t)
        elif kind == "set" and any(pid in prop.get("parts", {}) for pid in L.content()["sets"].get(
                re.sub(r"\d+$", "", eff), {}).get("pieces", [])[:int(eff[-1])]):
            out.append(t)
        elif kind == "base" and eff in prop.get("fuels", {}):
            out.append(t)
        elif kind == "set":
            for sid, tiers in prop.get("sets", {}).items():
                if eff.startswith(sid) and int(eff[len(sid):]) >= min(int(k) for k in tiers):
                    out.append(t)
    return out


def try_proposal(path: str, prop: dict | None = None, fuels: list[str] | None = None, name: str | None = None,
                 report=True) -> pd.DataFrame:
    prop = prop if prop is not None else json.loads(Path(path).read_text())
    df, cal, et = score(quiet=True)
    c = L.content()
    for aid, ch in prop.get("affixes", {}).items():
        c["affixes"][aid].update(ch)                      # affix tests embed the rolled value
    jobs = E.isolation_jobs()
    tests = sorted({j["tags"]["test"] for j in jobs})
    hit = set(_affected(prop, tests))
    if fuels:   # a sweep: single-effect tests on the given fuels (sets on their own fuel)
        def fuel_of(t):
            return t.split("|")[1] if t.startswith("base|") else t.split("|")[-1]
        hit = {t for t in hit if t.split("|")[0] in ("set", "base") or
               (fuel_of(t) in fuels and t.split("|")[0] in ("affix", "behavior", "nozzle"))}
    todo = []
    for j in jobs:
        if j["tags"]["test"] in hit:
            j = dict(j)
            j["id"] = j["id"].replace("#", "~try#")
            j["tags"] = dict(j["tags"], test=j["tags"]["test"] + "~try")
            j["overrides"] = {k: v for k, v in prop.items() if k in ("behaviors", "sets", "affixes", "parts", "fuels")}
            todo.append(j)
    if not todo:
        print("nothing in the isolation suite uses those effects")
        return pd.DataFrame()
    name = name or "try_" + Path(path).stem
    rows = L.run_jobs(todo, name)
    tried = pd.DataFrame([{**{k: v for k, v in r.items() if k != "tags"}, **r["tags"]} for r in rows])
    tried["test"] = tried["id"].str.split("#").str[0]
    both = pd.concat([df, tried], ignore_index=True)
    out = []
    if report:
        print(f"\n{'test':38s} {'before':>18s} {'after':>18s}")
    for t in sorted(hit):
        bt = t if t.startswith("base|") else f"base|{t.split('|')[-1]}|{df[df['test'] == t]['dest'].iloc[0]}"
        b = A.paired(both, t, bt)
        a = A.paired(both, t + "~try", bt)
        per = 3.0 if t.startswith("affix") else 1.0
        mb = A.to_mult(b["delta"], cal, per)
        ma = A.to_mult(a["delta"], cal, per)
        out.append({"test": t, "before": b["delta"], "before_x": mb, "after": a["delta"], "after_x": ma, "after_se": a["se"]})
        if report:
            print(f"{t:38s} {b['delta']:+6.2f} thr (x{mb:.2f}) {a['delta']:+6.2f} thr (x{ma:.2f})")
    return pd.DataFrame(out)


def sweep(path: str, fuels=("fuel_lard",)):
    """variants.json = {"label": proposal, ...}; each runs the affected tests on one fuel."""
    variants = json.loads(Path(path).read_text())
    allr = []
    for label, prop in variants.items():
        safe = re.sub(r"[^a-zA-Z0-9]+", "_", label)
        r = try_proposal("", prop=prop, fuels=list(fuels), name=f"sweep_{Path(path).stem}_{safe}", report=False)
        r["variant"] = label
        allr.append(r)
    res = pd.concat(allr, ignore_index=True)
    res.to_csv(A.RESULTS / f"sweep_{Path(path).stem}.csv", index=False)
    print(res[["variant", "test", "before_x", "after_x", "after", "after_se"]].to_string(index=False, float_format=lambda v: f"{v:.2f}"))


def apply(path: str):
    prop = json.loads(Path(path).read_text())
    edits = {}
    for aid, ch in prop.get("affixes", {}).items():
        edits[aid] = {("roll_min" if k == "min" else "roll_max" if k == "max" else k): v for k, v in ch.items()}
    for bid, ch in prop.get("behaviors", {}).items():
        edits.setdefault(bid, {}).update(ch)
    for eid, ch in edits.items():
        f = ROOT / "content" / "effects" / f"{eid}.tres"
        if not f.exists():
            print(f"  skip {eid}: no content/effects/{eid}.tres")
            continue
        text = f.read_text()
        f.with_suffix(".tres.bak").write_text(text)
        for key, val in ch.items():
            line = f"{key} = {val}"
            old = re.search(rf"^{key} = (.*)$", text, flags=re.M)
            if old:
                prev = old.group(1)
                text = text[:old.start()] + line + text[old.end():]
                # keep the player-facing description honest when it quotes the number
                desc = re.search(r'^description = "(.*)"$', text, flags=re.M)
                if desc and re.findall(rf"\b{re.escape(prev)}\b", desc.group(1)).__len__() == 1:
                    new_desc = re.sub(rf"\b{re.escape(prev)}\b", str(val), desc.group(1))
                    text = text[:desc.start()] + f'description = "{new_desc}"' + text[desc.end():]
            else:
                text = text.rstrip("\n") + "\n" + line + "\n"
            print(f"  {eid}: {key} = {val}")
        f.write_text(text)
        desc = re.search(r'^description = "(.*)"$', text, flags=re.M)
        if desc:
            print(f"    check the player-facing text still matches: \"{desc.group(1)}\"")
    if prop.get("sets"):
        print("  set bonuses are edited in the Inspector (content/sets/*.tres); see CONTENT_GUIDE.md")
    print("Re-run: godot --headless --path . res://tests/content_test.tscn, then tune.py score after a fresh isolate run.")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "score"
    if cmd == "score":
        score()
    elif cmd == "try":
        try_proposal(sys.argv[2])
    elif cmd == "apply":
        apply(sys.argv[2])
    elif cmd == "sweep":
        sweep(sys.argv[2], tuple(sys.argv[3].split(",")) if len(sys.argv) > 3 else ("fuel_lard",))
    else:
        print(__doc__)
