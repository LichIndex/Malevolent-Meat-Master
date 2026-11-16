"""LAB (v0.9.73): the Shoggoth's habits against the game as it stands (bosses on one bite clock, the v0.9.70
mutations, Cracked Open, the crawl fix). The same kits and seeds, one habit of the pilot changed at a time.
    python3 tools/balance/pilot0973.py sweep NAME [variant ...]   # END (36 Showroom builds, T5, from threat 21) and MID (the ladder's kits)
    python3 tools/balance/pilot0973.py table NAME                 # the table from results/pilot0973_NAME_runs.csv
    python3 tools/balance/pilot0973.py remote NAME [variant ...]  # the Shoggoth with its truck: does it get home?
"""
from __future__ import annotations
import json, sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
sys.path.insert(0, str(ROOT / "tools" / "showroom"))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import build_search as BS  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
NUMS = json.loads((RESULTS / "bal0942_final_numbers.json").read_text())
END_SEEDS = (603, 604)
MID_SEEDS = (603, 604, 605)
MID = ["S0_starter", "S1_t1", "S2_t2", "S3_t3", "S3m_t3", "S4_t4", "S4m_t4", "S5_ideal"]
VARIANTS = {
    "base": {},
    "burst30": {"panic_burst": 0.3}, "burst60": {"panic_burst": 0.6},
    "reload20": {"reload_frac": 0.2}, "reload70": {"reload_frac": 0.7},
    "bank60": {"boss_bank": 0.6}, "bank100": {"boss_bank": 1.0},
    "boss_push": {"boss_push": True}, "boss_w6": {"boss_w": 6.0, "elite_w": 2.0},
    "panic150": {"panic_dist": 150.0}, "panic320": {"panic_dist": 320.0},
    "resume60": {"heat_resume": 0.6}, "dumb_heat": {"smart_heat": False}, "no_redline": {"redline": False},
    "stick30": {"stick": 0.3}, "pile": {"pile_aware": True}, "flush30": {"doomed_w": 0.3}, "doom70": {"doom_frac": 0.7},
    "react0": {"react_bonus": 0.0}, "react6": {"react_bonus": 6.0}, "swap12": {"swap_gain": 1.2},
    "dry25": {"dry_swap_min": 0.25}, "multi30": {"multi_reload": 0.3, "dry_swap_min": 0.25}, "panic_live": {"panic_live": True},
}
# round two: the habits written for this release (each a knob on LabBot)
VARIANTS2 = {"calm3": {"panic_calm": 3.0}, "calm8": {"panic_calm": 8.0}}


def jobs_for(name: str, knobs: dict, end=True, mid=True) -> list:
    out = []
    if end:
        for b in json.load(open(BS.OUT / "builds0972.json")):
            for s in END_SEEDS:
                j = L.job(f"{name}__E_{b['id']}__{s}", BS.kit(b, 5, False), s, dest=b["dest"], cap=3000.0, start_threat=21.0,
                          upgrades={"workbench": 8}, bot=knobs or None, tags={})
                j["overrides"] = BS.overrides(b, NUMS)
                out.append(j)
    if mid:
        for st in MID:
            kit, start = B.ladder_kit(st)
            for s in MID_SEEDS:
                out.append(L.job(f"{name}__M_{st}__{s}", kit, s, dest="outskirts", cap=3000.0, start_threat=start,
                                 upgrades={"workbench": B.LADDER[st][0]}, bot=knobs or None, tags={}))
    return out


def load(tag: str) -> pd.DataFrame:
    d = pd.concat([pd.read_csv(p) for p in sorted(RESULTS.glob(f"pilot0973_{tag}*_runs.csv"))]).drop_duplicates("id", keep="last")
    p = d["id"].str.split("__", expand=True)
    d["variant"], d["kit"], d["s"] = p[0], p[1], p[2]
    d["bench"] = d["kit"].str[0].map({"E": "end", "M": "mid"})
    d["killed"] = pd.to_numeric(d["bosses"], errors="coerce").fillna(0)
    return d


def table(tag: str, base="base") -> None:
    d = load(tag)
    print("runs:", len(d), "ends:", d["end"].value_counts().to_dict())
    rows = []
    for v in d.variant.unique():
        r = {"variant": v}
        for bench in ("end", "mid"):
            x = d[(d.variant == v) & (d.bench == bench)].set_index(["kit", "s"])
            b0 = d[(d.variant == base) & (d.bench == bench)].set_index(["kit", "s"])
            j = x.join(b0, rsuffix="_0", how="inner")
            if len(j) == 0:
                continue
            diff = j.threat - j.threat_0
            r[bench], r[bench + "_gain"], r[bench + "_se"], r[bench + "_boss"] = x.threat.mean(), diff.mean(), diff.std() / max(1, len(diff)) ** 0.5, (j.killed - j.killed_0).mean()
            r[bench + "_n"] = len(j)
        x = d[d.variant == v]
        r.update(uptime=x.uptime.mean(), dry=x.dry.mean(), cool=x.cooling.mean(), swaps=x.swaps.mean())
        rows.append(r)
    t = pd.DataFrame(rows).set_index("variant")
    with pd.option_context("display.width", 250, "display.max_rows", 200):
        print(t.round(2).to_string())


def sweep(tag: str, which: list) -> None:
    L.FPS = "30"
    allv = dict(VARIANTS, **VARIANTS2)
    jobs = []
    for v in (which or list(VARIANTS)):
        jobs += jobs_for(v, allv[v])
    print(len(jobs), "runs", flush=True)
    L.save_rows(L.run_jobs(jobs, f"pilot0973_{tag}", quiet=True), RESULTS / f"pilot0973_{tag}_runs.csv")


REMOTE = {"shipped": {}, "bm8": {"rules": {"REMOTE_BOSS_MARGIN": 8.0}}, "bm24": {"rules": {"REMOTE_BOSS_MARGIN": 24.0}}, "bm32": {"rules": {"REMOTE_BOSS_MARGIN": 32.0}},
          "am0": {"rules": {"REMOTE_AUTO_MARGIN": 0.0}}, "am4": {"rules": {"REMOTE_AUTO_MARGIN": 4.0}}, "am_4": {"rules": {"REMOTE_AUTO_MARGIN": -4.0}},
          "watch": {"truck_at": 0.0}, "noboss": {"remote_call": {"boss": False}}, "hp7": {"remote_call": {"hp_at": 7}}, "hp3": {"remote_call": {"hp_at": 3}}}
REMOTE_ADS = ["bandolier_thermite", "oven_mitts_rad", "last_call_rad", "nutcracker_ion", "test_kitchen_rad", "boiler_room_lard", "tesla_hooch", "grease_thermite",
              "moonshine_run_lard", "whole_hog_napalm", "freezer_ion", "deep_fryer_lard"]


def remote_jobs(name: str, o: dict, bot=None) -> list:
    out = []

    def add(j):
        j["remote"] = True
        if "remote_call" in o:
            j["remote_call"] = o["remote_call"]
        if "truck_at" in o:
            j["truck_at"] = o["truck_at"]
        if "rules" in o:
            j.setdefault("overrides", {}).setdefault("rules", {}).update(o["rules"])
        out.append(j)
    for st in MID:
        kit, _start = B.ladder_kit(st)
        for s in (901, 902, 903):
            add(L.job(f"{name}__M_{st}__{s}", kit, s, dest="outskirts", cap=3000.0, start_threat=0.0, upgrades={"workbench": B.LADDER[st][0]}, bot=bot, tags={}))
    bs = {b["id"]: b for b in json.load(open(BS.OUT / "builds0972.json"))}
    for bid in REMOTE_ADS:
        b = bs[bid]
        for tier in (4, 5):
            for s in (901, 902):
                j = L.job(f"{name}__E{tier}_{bid}__{s}", BS.kit(b, tier, False), s, dest=b["dest"], cap=3000.0, start_threat=16.0, upgrades={"workbench": 8}, bot=bot, tags={})
                j["overrides"] = BS.overrides(b, NUMS)
                add(j)
    return out


def truth_jobs(name="truth", bot=None, seeds=(901, 902), ads=None) -> list:
    """No truck: where each kit dies and how each boss fight went (the ladder from threat 0, every ad at T4 and T5 from 16)."""
    out = []
    for st in MID:
        kit, _start = B.ladder_kit(st)
        for s in (901, 902, 903):
            out.append(L.job(f"{name}__M_{st}__{s}", kit, s, dest="outskirts", cap=3000.0, start_threat=0.0, upgrades={"workbench": B.LADDER[st][0]}, bot=bot, tags={}))
    for b in json.load(open(BS.OUT / "builds0972.json")):
        if ads is not None and b["id"] not in ads:
            continue
        for tier in (4, 5):
            for s in seeds:
                j = L.job(f"{name}__E{tier}_{b['id']}__{s}", BS.kit(b, tier, False), s, dest=b["dest"], cap=3000.0, start_threat=16.0, upgrades={"workbench": 8}, bot=bot, tags={})
                j["overrides"] = BS.overrides(b, NUMS)
                out.append(j)
    return out


def fights(d: pd.DataFrame) -> pd.DataFrame:
    rows = []
    for _, r in d.iterrows():
        fs = [f.split(":") for f in str(r.get("boss_fights", "")).split("|") if ":" in f]
        for i, f in enumerate(fs):
            rows.append(dict(id=r["id"], kit=r["id"].split("__")[1], i=i, n=len(fs), threat=float(f[0]), pools=float(f[1]), hit=float(f[2]), truck=float(f[3]), end=float(f[4]),
                             won=int(f[5]), left=float(f[6]), hearts=float(f[7]), died=r["end"] == "dead", run_threat=r["threat"]))
    return pd.DataFrame(rows)


def learned_c() -> dict:
    """kit -> what the Shoggoth would remember of it: the median, over the no-truck runs (seeds 901-903), of what it learned in a run"""
    d = pd.read_csv(RESULTS / "pilot0973_series_runs.csv.gz")
    out = {}
    for _, r in d.iterrows():
        v = []
        for f in str(r["boss_fights"]).split("|"):
            x = f.split(":")
            if len(x) >= 9 and int(x[5]) == 1 and float(x[2]) >= 0 and float(x[4]) - float(x[2]) >= 3.0:
                v.append(float(x[8]) / (float(x[4]) - float(x[2])) / float(r["peak_dps"]))
        if v:
            out.setdefault(r["id"].split("__")[1], []).append(v[-1])
    return {k: float(pd.Series(v).median()) for k, v in out.items()}


def valid_jobs(name: str, remote: bool, warm: bool, o: dict | None = None, seeds_m=(911, 912, 913), seeds_e=(911, 912)) -> list:
    """Every kit on seeds the rules were not tuned on: with no truck (the truth), with the Shoggoth cold, with what it remembers."""
    mem = learned_c() if warm else {}
    out = []
    for j in truth_jobs(name, seeds=seeds_e):
        kit, s = j["id"].split("__")[1], int(j["id"].split("__")[2])
        if kit.startswith("M"):
            if s not in (901, 902, 903):
                continue
            s2 = seeds_m[s - 901]
            j["id"] = f"{name}__{kit}__{s2}"
            j["seed"] = s2
        if remote:
            j["remote"] = True
            if warm and kit in mem:
                j["shog_c"] = mem[kit]
            for k, v in (o or {}).items():
                if k == "rules":
                    j.setdefault("overrides", {}).setdefault("rules", {}).update(v)
                else:
                    j[k] = v
        out.append(j)
    return out


def vtable(tag: str) -> None:
    """Each way of calling the truck against the same kit and seed flown with no truck."""
    d = pd.concat([pd.read_csv(p) for p in sorted(RESULTS.glob(f"pilot0973_{tag}*_runs.csv"))]).drop_duplicates("id", keep="last")
    p = d["id"].str.split("__", expand=True)
    d["variant"], d["kit"], d["s"] = p[0], p[1], p[2]
    d["bench"] = d["kit"].str.extract(r"^(M|E4|E5)")[0]
    t = d[d.variant == "truth"].set_index(["kit", "s"])
    rows = []
    for v in [x for x in d.variant.unique() if x != "truth"]:
        x = d[d.variant == v].set_index(["kit", "s"]).join(t[["threat", "meat_value"]], rsuffix="_t", how="inner")
        x["home"] = (x["end"] == "extracted").astype(float)
        x["gap"] = x.threat_t - x.threat
        x["start"] = x.bench.map({"M": 0.0, "E4": 16.0, "E5": 16.0})
        x["got"] = (x.threat - x.start).clip(lower=0) ** 1.3 * (0.25 + 0.75 * x.home)
        x["ideal"] = (x.threat_t - 0.2 - x.start).clip(lower=0) ** 1.3
        x["kept"] = x.meat_value * (0.25 + 0.75 * x.home)
        x["why"] = x["called"].fillna("none").str.replace(r"[\d\.\(\)]+", "", regex=True).str.replace("hearts down", "").str.strip()
        for bench, g in list(x.groupby("bench")) + [("all", x)]:
            rows.append(dict(variant=v, bench=bench, n=len(g), home=g.home.mean(), left_at=g.threat.mean(), dies_at=g.threat_t.mean(), early=(g.gap > 2.5).mean(),
                             eff=g.got.sum() / g.ideal.sum(), kept=g.kept.mean(), kept_share=g.kept.sum() / g.meat_value_t.sum()))
        print(v)
        print(x.groupby(["why", "end"]).size().unstack(fill_value=0).to_string())
    with pd.option_context("display.width", 250, "display.max_rows", 300):
        print(pd.DataFrame(rows).set_index(["variant", "bench"]).round(2).to_string())


def remote(tag: str, which: list) -> None:
    L.FPS = "30"
    jobs = []
    for v in (which or list(REMOTE)):
        jobs += remote_jobs(v, REMOTE[v])
    print(len(jobs), "runs", flush=True)
    L.save_rows(L.run_jobs(jobs, f"pilot0973_{tag}", quiet=True), RESULTS / f"pilot0973_{tag}_runs.csv")


def remote_table(tag: str) -> None:
    d = pd.concat([pd.read_csv(p) for p in sorted(RESULTS.glob(f"pilot0973_{tag}*_runs.csv"))]).drop_duplicates("id", keep="last")
    p = d["id"].str.split("__", expand=True)
    d["variant"], d["kit"], d["s"] = p[0], p[1], p[2]
    d["bench"] = d["kit"].str.extract(r"^(M|E4|E5)")[0]
    d["home"] = (d["end"] == "extracted").astype(float)
    d["why"] = d["called"].fillna("none").str.replace(r"[\d\.\(\)]+", "", regex=True).str.strip()
    d["kept"] = d.meat_value * (0.25 + 0.75 * d.home)
    with pd.option_context("display.width", 250, "display.max_rows", 300):
        g = d.groupby(["variant", "bench"]).agg(n=("home", "size"), home=("home", "mean"), threat=("threat", "mean"), auto_at=("auto_at", "mean"), hp=("hp", "mean"), kept=("kept", "mean"), mins=("time", lambda t: t.mean() / 60.0))
        print(g.round(2).to_string())
        print(d.groupby("variant").agg(home=("home", "mean"), threat=("threat", "mean"), kept=("kept", "mean")).round(2).to_string())
        print(d.groupby(["variant", "why", "end"]).size().unstack(fill_value=0).to_string())
        x = d[d.variant == d.variant.iloc[0]]
        print(x.groupby("kit").agg(home=("home", "mean"), threat=("threat", "mean"), auto_at=("auto_at", "mean"), model=("model_hold", "mean"), why=("why", "first")).round(1).to_string())


if __name__ == "__main__":
    if sys.argv[1] == "remote":
        remote(sys.argv[2], sys.argv[3:])
    elif sys.argv[1] == "vtable":
        vtable(sys.argv[2])
    elif sys.argv[1] == "rtable":
        remote_table(sys.argv[2])
    elif sys.argv[1] == "chain":
        # six builds, five runs each in a row in one process, the memory kept between them as in a career
        L.FPS = "30"
        bs = {b["id"]: b for b in json.load(open(BS.OUT / "builds0972.json"))}
        js = []
        for bid in ("tesla_hooch", "deep_fryer_lard", "oven_mitts_rad", "bandolier_thermite", "freezer_ion", "grease_thermite"):
            for i, s in enumerate((931, 932, 933, 934, 935)):
                j = L.job(f"chain__{bid}__{i}", BS.kit(bs[bid], 5, False), s, dest=bs[bid]["dest"], cap=3000.0 - i, start_threat=16.0, upgrades={"workbench": 8}, tags={})
                j["overrides"] = BS.overrides(bs[bid], NUMS)
                j["remote"] = True
                j["shog_keep"] = True
                js.append(j)
        rows = L.run_jobs(js, "pilot0973_chain", procs=1, quiet=True)
        L.save_rows(rows, RESULTS / "pilot0973_chain_runs.csv")
        d = pd.read_csv(RESULTS / "pilot0973_chain_runs.csv")
        d["build"], d["run"] = d["id"].str.split("__").str[1], d["id"].str.split("__").str[2].astype(int) + 1
        with pd.option_context("display.width", 200):
            print(d.sort_values(["build", "run"])[["build", "run", "end", "threat", "called", "shog_c", "meat_value"]].to_string(index=False))
    elif sys.argv[1] == "valid":
        L.FPS = "30"
        js = []
        for v in sys.argv[3:]:
            if v == "final":      # fresh seeds, the code as it ships
                kw = dict(seeds_m=(921, 922, 923), seeds_e=(921, 922))
                js += valid_jobs("truth", False, False, **kw) + valid_jobs("cold", True, False, **kw) + valid_jobs("warm", True, True, **kw)
            elif v == "truth":
                js += valid_jobs("truth", False, False)
            elif v == "old":      # the truck calls as v0.9.72 shipped them
                js += valid_jobs("old", True, False, {"remote_call": {"crowd": False}, "rules": {"REMOTE_BOSS_MARGIN": 16.0}})
            elif v == "cold":
                js += valid_jobs("cold", True, False)
            elif v == "warm":
                js += valid_jobs("warm", True, True)
        print(len(js), "runs", flush=True)
        L.save_rows(L.run_jobs(js, f"pilot0973_{sys.argv[2]}", quiet=True), RESULTS / f"pilot0973_{sys.argv[2]}_runs.csv")
    elif sys.argv[1] == "truth":
        L.FPS = "30"
        js = truth_jobs("series", bot={"run_series": True}, seeds=(901, 902, 903))
        print(len(js), "runs", flush=True)
        L.save_rows(L.run_jobs(js, "pilot0973_series", quiet=True), RESULTS / "pilot0973_series_runs.csv.gz")
    elif sys.argv[1] == "sweep":
        sweep(sys.argv[2], sys.argv[3:])
    elif sys.argv[1] == "table":
        table(sys.argv[2], *(sys.argv[3:4]))
