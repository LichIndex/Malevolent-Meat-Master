#!/usr/bin/env python3
"""an.py name...: a summary of careers in /tmp/car/b1 (the CSV of runs and the JSONL of events)."""
import json, re, sys
from pathlib import Path
import pandas as pd

import os
D = Path("/tmp/car") / os.environ.get("OUT", "b1")
pd.set_option("display.width", 250); pd.set_option("display.max_columns", 60); pd.set_option("display.max_colwidth", 80)


def load(name):
    d = pd.read_csv(D / f"{name}.csv")
    ev = [json.loads(l) for l in open(D / f"{name}.jsonl")]
    return d, ev


def h(t):
    return "-" if t is None else "%.1f" % (t / 3600.0)


def first(ev, kind, **kw):
    for e in ev:
        if e["ev"] == kind and all(e.get(k) == v for k, v in kw.items()):
            return e["t"]
    return None


def why_cat(w):
    w = str(w).lower()
    if "every piece is in" in w or "is finished" in w:
        m = re.search(r"next, .*?, (a tier|a temper|a quality|an affix's roll|the half-step|an affix)", w)
        return "cash for " + (m.group(1) if m else "the kit")
    if "reputation" in w:
        return "reputation" + (" (to open a place)" if "to open" in w else "")
    if "blueprint" in w and "reach threat" in w:
        return "a still blueprint"
    if "favor" in w:
        return "favor"
    if "black ichor" in w:
        return "Black Ichor"
    if "trophies" in w or "trophy" in w:
        return "trophies"
    if "place materials" in w:
        return "place materials"
    if re.search(r"^\d+ ", w):
        return "a material"
    if "lowest reputation" in w or "no faction turf" in w:
        return "no build yet"
    return w[:40]


def summary(name):
    d, ev = load(name)
    end = [e for e in ev if e["ev"] == "end"]
    row = {"career": name, "hours": round(d.t.iloc[-1] / 3600, 1), "runs": len(d), "deaths": int((d.end == "dead").sum()),
           "stops": int(d.stops.iloc[-1]), "best": int(d.best.iloc[-1])}
    row["ordered"] = h(first(ev, "ordered"))
    row["piece 1"] = h(first(ev, "set", **{"pieces worn": 1}))
    row["5 pieces"] = h(first(ev, "set", **{"pieces worn": 5}))
    row["keystone"] = h(first(ev, "keystone"))
    row["exotic"] = h(first(ev, "exotic"))
    for t in (2, 3, 4):
        row["T%d" % t] = h(first(ev, "tier", **{"every slot at": t}))
    t5 = d[d.tier_mean >= 4.85]           # (the keystone stays at T4: six parts at T5 is the top)
    row["T5"] = h(t5.t.iloc[0]) if len(t5) else "-"
    for lv in (6, 10, 15, 20, 24, 30, 35):
        row["thr %d" % lv] = h(first(ev, "threat", level=lv))
    row["finished"] = h(first(ev, "finished"))
    # the hands run out of things to do: the first run whose status says nothing more can be raised
    idle = d[d.status.astype(str).str.contains("nothing more can be raised|is finished") & (d.tier_mean >= 4.85)]
    row["nothing left"] = h(idle.t.iloc[0]) if len(idle) else "-"
    row["first boss"] = h(d[d.bosses > 0].t.iloc[0]) if (d.bosses > 0).any() else "-"
    row["cash end"] = int(d.cash.iloc[-1])
    return row, d, ev


def detail(name):
    row, d, ev = summary(name)
    print("=" * 100)
    print(name, row)
    # time by what the run was for
    d["cat"] = d.why.map(why_cat)
    d["dur"] = d.t.diff().fillna(d.t.iloc[0])
    by = d.groupby("cat").agg(runs=("run", "size"), hours=("dur", lambda s: s.sum() / 3600), first_h=("t", lambda s: s.min() / 3600), last_h=("t", lambda s: s.max() / 3600)).sort_values("hours", ascending=False)
    print(by.round(1).to_string())
    # where
    print(d.groupby("dest").agg(runs=("run", "size"), hours=("dur", lambda s: s.sum() / 3600), deepest=("threat", "max"), deaths=("end", lambda s: (s == "dead").sum())).sort_values("hours", ascending=False).round(1).head(8).to_string())
    # plateaus of best threat
    b = d.groupby("best").agg(t0=("t", "min"), t1=("t", "max"), runs=("run", "size"))
    b["hours"] = (b.t1 - b.t0) / 3600
    print("longest stays at a best threat:", b.sort_values("hours", ascending=False).head(4).round(1)[["runs", "hours"]].to_dict("index"))
    for e in ev:
        if e["ev"] in ("stop", "nothing", "goal_paused", "paused"):
            print("  %5.1f h  %s  %s" % (e["t"] / 3600, e["ev"], str(e.get("notice", e.get("goal", "")))[:110]), "|", str(e.get("status", ""))[:160])
    led = [e for e in ev if e["ev"] == "ledger"]
    if led:
        L = led[-1]
        for res in ("cash", "chem"):
            ins = sorted(L[res]["in"].items(), key=lambda x: -x[1])[:6]
            outs = sorted(L[res]["out"].items(), key=lambda x: -x[1])[:8]
            print(" ", res, "in:", ", ".join("%s %s" % (k, f"{int(v):,}") for k, v in ins))
            print(" ", res, "out:", ", ".join("%s %s" % (k, f"{int(v):,}") for k, v in outs), "| capped", int(L[res].get("capped", 0)))
        print("  named in:", {k: int(v) for k, v in L["named_in"].items()}, "held", sum(L["named_held"].values()))
    pl = [e for e in ev if e["ev"] == "plan"]
    if pl:
        print("  the plan at the end (tier %s):" % pl[-1]["tier"])
        for s in pl[-1]["steps"]:
            print("     ", s[:150])
    print("  goals at the end:", (end := [e for e in ev if e["ev"] == "end"]) and end[-1].get("status"))
    kits = [e for e in ev if e["ev"] == "kit"]
    if kits:
        K = kits[-1]
        print("  worn at the end:")
        for sl, line in K["worn"].items():
            print("     %-8s %s" % (sl, line))
        print("  tanks:", K["tanks"], "| waiting in the stash:", K["waiting"], "| lacks:", K["lacks"])
    last = d.iloc[-1]
    print("  kit at the end: tier min %s mean %s, set %s, keystone %s, exotic %s, status: %s" % (last.tier_min, last.tier_mean, last.set_worn, last.key, last.exotic, last.status))


if __name__ == "__main__":
    names = sys.argv[1:] or sorted(p.stem for p in D.glob("*.csv"))
    if names and names[0] == "table":
        names = names[1:] or sorted(p.stem for p in D.glob("*.csv"))
        print(pd.DataFrame([summary(n)[0] for n in names]).to_string(index=False))
    else:
        for n in names:
            detail(n)
