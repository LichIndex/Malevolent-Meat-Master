"""v0.9.42: the README's tables for the balance pass, from the lab's files.
    python3 tools/balance/readme0942.py > /tmp/readme_tables.md
"""
import json
import re
import sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "tools/balance/results"
S = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
FUEL = {"lard": "Rendered Lard", "napalm": "Swamp Napalm", "thermite": "Thermite Slurry", "ion": "Ion Gel", "hooch": "Rocket Hooch", "rad": "Rad Syrup", "fryer": "Fryer Oil"}
readme = (ROOT / "README.md").read_text()
names = {}
for w, title in FUEL.items():
    blk = readme.split("**%s**" % title, 1)[1].split("\n\n**", 1)[0]
    for row in re.findall(r"\| (\w+) \| ([^|]+) \| ([^|]+) \|", blk):
        if row[0].lower() in S:
            names[(w, row[0].lower())] = row[1].strip()
table = (ROOT / "scripts/data/exotic_table.gd").read_text()
rules = {m[0]: (m[1], m[2]) for m in re.findall(r'"(exo_\w+)": \{"rule": "([^"]+)", "text": "((?:[^"\\]|\\.)*)"', table)}
sys.path.insert(0, str(ROOT / "tools/balance"))
import bal0942 as M  # noqa: E402
M.BASE = "f"
worth = M.worth(["fin"])
changed = set(sys.argv[1:])
print("**The 49 exotics after the pass** (worth: threat levels the exotic adds, the mean of four builds and three seeds; low and high are the weakest and strongest of the four builds)\n")
for w, title in FUEL.items():
    print("**%s**\n" % title)
    print("| Slot | Exotic | Rule | What it does | Worth | Low | High |")
    print("|---|---|---|---|---|---|---|")
    for slot in S:
        xid = [k for k in rules if k.startswith("exo_%s_%s_" % (w, slot))][0]
        r = worth.loc[xid]
        print("| %s | %s | %s | %s. | %+.1f | %+.1f | %+.1f |" % (slot.capitalize(), names[(w, slot)], rules[xid][0], rules[xid][1].replace('\\"', '"'), r["mean"], r["lo_build"], r["hi_build"]))
    print()
m = worth["mean"]
print("All 49: mean %+.2f, weakest %+.2f, strongest %+.2f." % (m.mean(), m.min(), m.max()))
