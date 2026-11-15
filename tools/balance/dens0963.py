"""v0.9.63 density lab: python3 dens.py <tree> <tag> [rules-json]
ladder: each kit from its start threat until it dies. flow: the showroom kit for 120 s from each threat."""
import json, os, sys
from pathlib import Path
tree = Path(sys.argv[1]); tag = sys.argv[2]
rules = json.loads(sys.argv[3]) if len(sys.argv) > 3 else None
only = sys.argv[4] if len(sys.argv) > 4 else "both"
os.environ.setdefault("GODOT", str(Path.home() / "godot/Godot_v4.7.2-stable_linux.x86_64"))
os.environ.setdefault("LAB_WORK", f"/tmp/dens0963/work_{tag}")
os.environ.setdefault("LAB_FPS", "30")
sys.path.insert(0, str(tree / "tools" / "balance"))
import labcore as L, builds as B
jobs = []
if only in ("both", "ladder"):
    jobs += B.ladder_jobs({tag: rules}, seeds=(701, 702))
if only in ("both", "flow"):
    kit = B.ladder_kit("S5_ideal")[0]
    for T in (0, 3, 6, 9, 12, 15, 18):
        for seed in (801, 802):
            j = L.job(f"flow_{tag}_{T}_{seed}", kit, seed, cap=T * 30.0 + 120.0, start_threat=float(T),
                      upgrades={"workbench": 4}, tags={"stage": f"flow{T:02d}", "rules": tag})
            if rules:
                j["overrides"] = {"rules": rules}
            jobs.append(j)
rows = L.run_jobs(jobs, tag, quiet=True)
out = []
for r in rows:
    st = r["tags"]["stage"]
    T0 = float(st[4:]) if st.startswith("flow") else B.LADDER[st][6]
    mins = max(0.05, (r["time"] - T0 * 30.0) / 60.0) if r["time"] > T0 * 30.0 else max(0.05, r["time"] / 60.0)
    out.append({k: r.get(k) for k in ("id", "end", "time", "threat", "kills", "raw", "scrap", "bits", "chem", "salvage", "meat_value", "peak_enemies", "contacts", "hp", "elites", "wall_ms")} | {"stage": st, "mins": mins})
json.dump(out, open(os.path.join(os.path.dirname(os.environ["LAB_WORK"]), f"{tag}.json"), "w"))
import collections
agg = collections.defaultdict(list)
for o in out: agg[o["stage"]].append(o)
print(f"{'stage':11} {'thr':>5} {'min':>5} {'kill/m':>7} {'raw/m':>8} {'value/m':>9} {'salv/m':>6} {'scrap/m':>7} {'chem/m':>6} {'peak':>4} {'hits':>4}")
for st in sorted(agg):
    a = agg[st]; n = len(a)
    f = lambda k: sum(float(x[k] or 0) / x["mins"] for x in a) / n
    print(f"{st:11} {sum(x['threat'] for x in a)/n:5.1f} {sum(x['mins'] for x in a)/n:5.1f} {f('kills'):7.1f} {f('raw'):8.1f} {f('meat_value'):9.0f} {f('salvage'):6.2f} {f('scrap'):7.1f} {f('chem'):6.2f} {max(int(x['peak_enemies']) for x in a):4d} {sum(float(x['contacts'] or 0) for x in a)/n:4.1f}")
