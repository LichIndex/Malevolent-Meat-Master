"""v0.9.9: which fuel discipline for the lab pilot (and the Shoggoth): a few policies on the builds the
change moved most, 3 seeds each.   python3 tools/balance/botpick099.py run tag | report tag"""
import json, sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B, labcore as L, pool_builds as P, pool_exotics as X
from labcore import job, run_jobs, save_rows
RESULTS = Path(__file__).resolve().parent / "results"
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
BUILDS = ["bandolier_lard", "cocktail_juggler", "bandolier_ion", "meltdown_napalm", "bandolier_juggler", "moonshine_run_lard",
          "cocktail_hour_hooch", "grease_napalm", "thrift_shop_hooch", "bandolier_napalm", "slow_cooker", "arc_lancer"]
POL = {"trickle": {"dry_swap_min": 0.0, "multi_reload": 0.0}, "q25": {}, "q10": {"dry_swap_min": 0.1, "multi_reload": 0.1},
       "swap25_trickle": {"dry_swap_min": 0.25, "multi_reload": 0.0}}
def run(tag):
    L.FPS = "30"
    st = P.load()["builds"]
    jobs = []
    for bid in BUILDS:
        raw = st[bid]
        k = B.build_kit(X._spec(raw))
        for pn, bot in POL.items():
            for s in (601, 602, 603):
                j = job(f"{tag}_{bid}__{pn}_{s}", k, s, dest=raw["dest"], cap=CAP, start_threat=B.START_THREAT, upgrades={"workbench": 8}, bot=bot or None)
                j["overrides"] = {}
                jobs.append(j)
    save_rows(run_jobs(jobs, f"bot_{tag}"), RESULTS / f"bot_{tag}_runs.csv")
def report(tag):
    d = pd.read_csv(RESULTS / f"bot_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1).str.split("__").str[0]
    d["pol"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    t = d.pivot_table(index="build", columns="pol", values="threat", aggfunc="mean").round(2)
    print(t.to_string()); print(t.mean().round(2).to_string())
if __name__ == "__main__":
    (run if sys.argv[1] == "run" else report)(sys.argv[2])
