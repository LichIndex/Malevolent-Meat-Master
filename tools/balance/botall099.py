"""v0.9.9: every Showroom build under two fuel disciplines (the old trickle, and wait-for-10%), 3 seeds;
each build keeps the one it plays best (balance the build, not the pilot).
    python3 tools/balance/botall099.py run PROP tag | pick tag"""
import json, sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B, labcore as L, pool_builds as P, pool_exotics as X
from labcore import job, run_jobs, save_rows
RESULTS = Path(__file__).resolve().parent / "results"
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
POL = {"trickle": {"dry_swap_min": 0.0, "multi_reload": 0.0}, "q10": {"dry_swap_min": 0.1, "multi_reload": 0.1}}
def run(prop, tag):
    L.FPS = "30"
    st = P.load()["builds"]
    pr = json.loads(Path(prop).read_text())
    jobs = []
    for bid, raw in st.items():
        k = B.build_kit(X._spec(raw))
        for pn, bot in POL.items():
            for s in (601, 602, 603):
                j = job(f"{tag}_{bid}__{pn}_{s}", k, s, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT, upgrades={"workbench": 8}, bot=bot)
                j["overrides"] = pr
                jobs.append(j)
    save_rows(run_jobs(jobs, f"botall_{tag}"), RESULTS / f"botall_{tag}_runs.csv")
def pick(tag):
    d = pd.read_csv(RESULTS / f"botall_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1).str.split("__").str[0]
    d["pol"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    t = d.pivot_table(index="build", columns="pol", values="threat", aggfunc="mean")
    t["best"] = t.idxmax(axis=1)
    print(t.round(2).to_string()); print(t.mean(numeric_only=True).round(2).to_string()); print(t["best"].value_counts().to_dict())
    out = {b: POL[p] for b, p in t["best"].items()}
    (RESULTS / f"botpick_{tag}.json").write_text(json.dumps(out, indent=1))
if __name__ == "__main__":
    run(sys.argv[2], sys.argv[3]) if sys.argv[1] == "run" else pick(sys.argv[2])
