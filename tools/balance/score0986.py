"""LAB (v0.9.86): the score. Finished Showroom builds flown to the pig's death, for the fit of "holds threat N".
A finished kit: five set pieces, the keystone and the exotic at T5, Malevolent, the half-step, temper +10,
the ad's affixes at 90% of their range, stills at 10 / 10, the Fridge-Door Cuirass. Bosses on, start threat 20.
    python3 tools/balance/score0986.py base            # every ad, no mutations
    python3 tools/balance/score0986.py muts            # every ad with each mutation on one part
    python3 tools/balance/score0986.py full            # every ad with its seven best mutations
    python3 tools/balance/score0986.py layers          # the fully mutated kit without its set, keystone, exotic
    python3 tools/balance/score0986.py ladder          # the fully mutated kit at lower gear
    python3 tools/balance/score0986.py fit             # the fit, written to scripts/data/score_fit.json
"""
from __future__ import annotations
import json, math, subprocess, sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
SLOTS = L.SLOTS
STILL = [10, 10, [["drip_feeder", 3], ["drip_feeder", 3], ["potency_mixer", 3], ["thickener", 3]]]
START = 20.0
SEEDS = (601, 602)
L.FPS = "30"
_ads = None


def ads() -> dict:
    global _ads
    if _ads is None:
        L.WORK.mkdir(parents=True, exist_ok=True)
        path = L.WORK / "ads0986.json"
        subprocess.run([L.GODOT, "--headless", "--path", str(ROOT), "res://dev/ads_dump.tscn", "--", f"out={path}"], check=True, capture_output=True)
        d = json.loads(path.read_text())
        _ads = {a["id"]: a for a in d["ads"]}
    return _ads


def kit(ad: dict, tier=5, q=4, plus=True, temper=10, muts: dict | None = None, set_n=5, key=True, exo=True) -> dict:
    """muts: slot -> behavior. set_n: how many of the set's pieces are worn (the rest are lane parts)."""
    c = L.content()
    lanes = ad["lanes"]
    kslot, kid = ad.get("key") or ("", "")
    xid = (ad.get("upgrade") or {}).get("exotic", "")
    xslot = xid.split("_")[2] if xid else ""
    aff = [[x, B.affix_value(x, B.ROLL, B.QPOWER[q])] for x in ad["aff"][:B.QAFFIXES[q]]] if q >= 2 else []
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"][ad["set"]]["pieces"]} if ad.get("set") else {}
    extra = {}
    if plus and tier >= 4:
        extra["plus"] = True
    if temper and q >= 4 and tier >= 4:
        extra["temper"] = int(temper)
    parts = {}
    worn = 0
    for slot in SLOTS:
        beh = (muts or {}).get(slot, "")
        if slot == kslot and key:
            parts[slot] = B.item("key_" + kid, q, aff, beh) + [{k: v for k, v in extra.items() if k == "temper"}]
        elif slot == xslot and exo:
            parts[slot] = B.item(xid, q, aff, beh) + [dict({"lane": lanes[slot], "tier": 5}, **{k: v for k, v in extra.items() if k == "temper"})]
        elif slot in pieces and slot not in (kslot, xslot) and worn < set_n:
            parts[slot] = B.item(pieces[slot], q, aff, beh) + [dict({"lane": lanes[slot], "tier": tier}, **extra)]
            worn += 1
        else:
            parts[slot] = B.item(f"{slot}_{lanes[slot]}_t{tier}", q, aff, beh) + [dict(extra)]
    still = [min(10, 2 * tier), min(10, 2 * tier), STILL[2]]
    return B.build(parts, [(f, None) for f in ad["fuels"]], {f: list(still) for f in ad["fuels"]}, armor="armor_fridge")


def job(label: str, ad: dict, seed: int, **kw) -> dict:
    j = L.job(f"{label}|{ad['id']}|{seed}", kit(ad, **kw), seed, dest=ad["dest"], cap=3000.0, start_threat=START, upgrades={"workbench": 14}, tags={})
    return j


def run(name: str, jobs: list) -> pd.DataFrame:
    print(f"{name}: {len(jobs)} runs")
    rows = L.run_jobs(jobs, f"score0986_{name}")
    d = pd.DataFrame(rows)
    d.drop(columns=["tags"], errors="ignore").to_csv(RESULTS / f"score0986_{name}_runs.csv", index=False)
    return d


def load(name: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"score0986_{name}_runs.csv")
    p = d["id"].str.split("|", expand=True)
    d["label"], d["ad"] = p[0], p[1]
    return d


def base() -> None:
    d = run("base", [job("base", a, s) for a in ads().values() for s in SEEDS])
    d = load("base")
    g = d.groupby("ad").agg(threat=("threat", "mean"), sd=("threat", "std"), wall=("wall_ms", "mean"), end=("end", lambda x: "|".join(sorted(set(x)))))
    g["lab5"] = [ads()[a].get("lab5", float("nan")) for a in g.index]
    with pd.option_context("display.width", 200, "display.max_rows", 100):
        print(g.round(2).to_string())
    print("mean threat %.2f (the ads' lab5: %.2f); wall %.1f s a run" % (g.threat.mean(), g.lab5.mean(), d.wall_ms.mean() / 1000.0))


MUTS = ["anvil", "backfire", "chill", "cull", "deadeye", "dregs", "fixated", "marked", "opportunist", "overkill", "pent_up", "primed", "spread", "steady", "toxic", "volatile"]


def free_slots(ad: dict) -> list:
    kslot = (ad.get("key") or ("", ""))[0]
    xid = (ad.get("upgrade") or {}).get("exotic", "")
    xslot = xid.split("_")[2] if xid else ""
    return [s for s in SLOTS if s not in (kslot, xslot)] + [s for s in (kslot, xslot) if s]


def muts() -> None:
    """Every ad's finished kit with one mutation on one part (the base stage is the kit without)."""
    js = []
    for a in ads().values():
        slot = free_slots(a)[0]
        for m in MUTS:
            for s in SEEDS:
                js.append(job(m, a, s, muts={slot: m}))
    run("muts", js)
    mut_table()


def mut_table() -> pd.DataFrame:
    b = load("base").groupby(["ad", "seed"])["threat"].mean()
    d = load("muts")
    d["gain"] = [r.threat - b[(r.ad, r.seed)] for r in d.itertuples()]
    d["arch"] = [ads()[a]["arch"] for a in d.ad]
    t = d.pivot_table(index="label", columns="arch", values="gain", aggfunc="mean")
    t["all"] = d.groupby("label")["gain"].mean()
    t["se"] = d.groupby("label")["gain"].sem()
    with pd.option_context("display.width", 200):
        print(t.sort_values("all", ascending=False).round(2).to_string())
    return d


def best_muts(n=7) -> dict:
    """For each ad, its n best mutations: half its own two flights, half its style's average."""
    d = mut_table()
    own = d.groupby(["ad", "label"])["gain"].mean()
    arch = d.groupby(["arch", "label"])["gain"].mean()
    out = {}
    for aid, a in ads().items():
        sc = {m: 0.5 * own[(aid, m)] + 0.5 * arch[(a["arch"], m)] for m in MUTS}
        out[aid] = sorted(MUTS, key=lambda m: -sc[m])[:n]
    (RESULTS / "score0986_best_muts.json").write_text(json.dumps(out, indent=1))
    return out


def full_muts(ad: dict, picks: dict) -> dict:
    return dict(zip(free_slots(ad), picks[ad["id"]]))


def full() -> None:
    picks = best_muts()
    run("full", [job("full", a, s, muts=full_muts(a, picks)) for a in ads().values() for s in SEEDS])
    b = load("base").groupby("ad")["threat"].mean()
    f = load("full").groupby("ad")["threat"].mean()
    t = pd.DataFrame({"no mutations": b, "seven mutations": f, "gain": f - b, "picks": pd.Series({k: " ".join(v) for k, v in picks.items()})})
    with pd.option_context("display.width", 250, "display.max_rows", 100, "display.max_colwidth", 90):
        print(t.round(2).to_string())
    print("mean: %.2f without, %.2f with seven" % (b.mean(), f.mean()))


def layers() -> None:
    picks = json.loads((RESULTS / "score0986_best_muts.json").read_text())
    js = []
    for a in ads().values():
        m = full_muts(a, picks)
        for s in SEEDS:
            js.append(job("noset", a, s, muts=m, set_n=0))
            js.append(job("set3", a, s, muts=m, set_n=3))
            js.append(job("nokey", a, s, muts=m, key=False))
            js.append(job("noexo", a, s, muts=m, exo=False))
    run("layers", js)


def ladder() -> None:
    picks = json.loads((RESULTS / "score0986_best_muts.json").read_text())
    js = []
    for a in ads().values():
        m = full_muts(a, picks)
        for s in SEEDS:
            js.append(job("t5plain", a, s, muts=m, plus=False, temper=0))
            js.append(job("t4q3", a, s, muts=m, tier=4, q=3, plus=False, temper=0))
            js.append(job("t3q2", a, s, tier=3, q=2, plus=False, temper=0))
    run("ladder", js)


if __name__ == "__main__":
    {"base": base, "muts": muts, "mut_table": mut_table, "full": full, "layers": layers, "ladder": ladder}[sys.argv[1]]()
