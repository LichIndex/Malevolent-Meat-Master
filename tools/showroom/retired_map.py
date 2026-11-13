"""v0.9.41: map every Showroom build id from before the rebuild to a new build of the same set (RETIRED_ADS in build_ads.gd).
    python3 tools/showroom/retired_map.py    (reads the old ids from tools/showroom/old_ads0940.json)"""
import json
import re
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent
p = ROOT / "scripts/data/build_ads.gd"
s = p.read_text()
new = json.load(open(OUT / "ad_ids0941.json"))
builds = {b["id"]: b for b in json.load(open(OUT / "builds0941.json"))}
old = json.load(open(OUT / "old_ads0940.json"))          # {"ads": {id: set}, "retired": {id: survivor id}}
m = {}


def target(sid, word=""):
    c = [b for b in new if builds[b]["set"] == sid]
    for b in c:
        if word and b.endswith("_" + word):
            return b
    return c[0]


for i, st in old["ads"].items():
    if i in new:
        continue
    word = next((w for w in ["lard", "napalm", "thermite", "ion", "hooch", "rad", "fryer"] if i.endswith("_" + w)), "")
    m[i] = target(st, word)
for o, t in old["retired"].items():
    if o not in new:
        m[o] = m.get(t, t if t in new else target(old["ads"].get(t, "grease")))
lines = ["## v0.9.41: every build from before the Showroom was rebuilt (and the five retired sets' builds before those),",
         "## each to a new build of the same set (the same first fuel where there is one), so an old save's orders keep a build.",
         "const RETIRED_ADS := {"]
items = sorted(m.items())
for k in range(0, len(items), 4):
    lines.append("\t" + ", ".join('"%s": "%s"' % (a, b) for a, b in items[k:k + 4]) + ",")
lines.append("}")
i = s.index("## v0.9.41: every build from before") if "## v0.9.41: every build from before" in s else s.index("## v0.9.24: the twenty ads of the five retired sets")
j = s.index("\n\n\n", s.index("const RETIRED_ADS := {"))
p.write_text(s[:i] + "\n".join(lines) + s[j:])
print(len(m), "old ids mapped")
