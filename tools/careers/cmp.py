#!/usr/bin/env python3
"""cmp.py before after [names...]: a markdown table, before -> after, for the README and the report."""
import sys, os, importlib.util
B, A = sys.argv[1], sys.argv[2]
names = sys.argv[3:] or ["om_away", "grease_thermite", "glacier_napalm", "tesla_ion", "deep_fryer_fryer", "boiler_room_hooch", "last_call_rad", "freezer_ion"]
NICE = {"om_away": "Oven Mitts Greased Feed", "grease_thermite": "Grease Monkey Heat Sink", "glacier_napalm": "Glacier Works Ferment", "tesla_ion": "Coilworks EMP",
        "deep_fryer_fryer": "Fry Station Fried Stiff", "boiler_room_hooch": "Boiler Room Redline", "last_call_rad": "Last Call Radiation Sickness", "freezer_ion": "Walk-In Freezer Static Field"}
def rows(out):
    os.environ["OUT"] = out
    spec = importlib.util.spec_from_file_location("an_" + out, "/tmp/car/an.py"); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    res = {}
    for n in names:
        try:
            res[n] = m.summary(n)[0]
        except Exception as e:
            res[n] = None
    return res
b, a = rows(B), rows(A)
cols = [("first boss", "first boss"), ("5 pieces", "five pieces"), ("keystone", "keystone"), ("exotic", "exotic worn"), ("T4", "tier 4"), ("T5", "tier 5"), ("finished", "finished"), ("best", "best threat"), ("deaths", "deaths")]
print("| build | " + " | ".join(c[1] for c in cols) + " |")
print("|---|" + "---|" * len(cols))
for n in names:
    cells = []
    for k, _ in cols:
        x = b[n][k] if b[n] else "?"; y = a[n][k] if a[n] else "?"
        cells.append("%s → %s" % (x, y))
    print("| %s | %s |" % (NICE.get(n, n), " | ".join(cells)))
# ranges
def rng(res, k):
    v = [float(res[n][k]) for n in names if res[n] and res[n][k] not in ("-", "?")]
    miss = sum(1 for n in names if not res[n] or res[n][k] in ("-", "?"))
    return ("%.1f to %.1f" % (min(v), max(v)) if v else "none") + (" (%d never)" % miss if miss else "")
print()
for k, lab in cols[:7]:
    print("- %s: %s before, %s after" % (lab, rng(b, k), rng(a, k)))
