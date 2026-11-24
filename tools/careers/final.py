#!/usr/bin/env python3
"""final.py: the tables of the careers report (markdown)."""
import json, sys
import pandas as pd
sys.path.insert(0, "/tmp/car")
import os
NAMES = {"om_away": "Oven Mitts Greased Feed", "grease_thermite": "Grease Monkey Heat Sink", "glacier_napalm": "Glacier Works Ferment", "tesla_ion": "Coilworks EMP",
         "deep_fryer_fryer": "Fry Station Fried Stiff", "boiler_room_hooch": "Boiler Room Fireball", "last_call_rad": "Last Call Radiation Sickness", "freezer_ion": "Walk-In Freezer Static Field"}
HOME = {"om_away": "Rust Flats", "grease_thermite": "Outskirts", "glacier_napalm": "Sewer Delta", "tesla_ion": "Glow Crater", "deep_fryer_fryer": "Flesh Farms",
        "boiler_room_hooch": "Smelter Pits", "last_call_rad": "Drive-In", "freezer_ion": "Static Fields"}
os.environ["OUT"] = "b2"
import importlib, an
importlib.reload(an)
rows = []
for n in NAMES:
    if not (an.D / f"{n}.done").exists() or not (an.D / f"{n}.csv").exists():
        continue
    r, d, ev = an.summary(n)
    kits = [e for e in ev if e["ev"] == "kit"]
    K = kits[-1] if kits else {}
    led = [e for e in ev if e["ev"] == "ledger"][-1]
    # the T5 gate: hours between every slot at T4 and best threat 24
    f = lambda x: None if x == "-" else float(x)
    t4, th24 = f(r["T4"]), f(r["thr 24"])
    b = d.groupby("best").agg(t0=("t", "min"), t1=("t", "max"))
    b["hours"] = (b.t1 - b.t0) / 3600
    wall = b[b.index < d.best.max()].sort_values("hours", ascending=False).head(1)
    rows.append({"build": NAMES[n], "home": HOME[n], "first boss": r["first boss"], "5 pieces": r["5 pieces"], "keystone": r["keystone"], "T2": r["T2"], "T3": r["T3"], "T4": r["T4"],
                 "threat 24": r["thr 24"], "T5": r["T5"], "nothing left": r["nothing left"], "best": r["best"], "deaths": r["deaths"], "runs": r["runs"],
                 "T5 gate wait": "-" if t4 is None or th24 is None else "%.1f" % max(0.0, th24 - t4),
                 "exotic worn": "yes" if int(d.exotic.iloc[-1]) else "no", "exotic in stash": "yes" if any("exotic" in w for w in K.get("waiting", [])) else "no",
                 "lacks": ", ".join(K.get("lacks", [])), "cash end": "%.1f M" % (d.cash.iloc[-1] / 1e6), "favor end": "%dk" % (d.favor.iloc[-1] / 1000), "named end": "%dk" % (d.named.iloc[-1] / 1000),
                 "chem wasted": "%dk" % (led["chem"]["capped"] / 1000), "hours": r["hours"]})
T = pd.DataFrame(rows)
print(T[["build", "home", "first boss", "5 pieces", "keystone", "T4", "threat 24", "T5", "nothing left", "best", "deaths"]].to_markdown(index=False))
print()
print(T[["build", "T5 gate wait", "exotic worn", "exotic in stash", "lacks", "cash end", "favor end", "named end", "chem wasted", "hours"]].to_markdown(index=False))
