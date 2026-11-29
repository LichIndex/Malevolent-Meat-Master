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
STAGE_TAG = "score0102"
L.FPS = "30"
_ads = None
_muts = None


def mut_ids() -> list[str]:
    global _muts
    if _muts is None:
        _muts = sorted(L.content()["behaviors"].keys())
    return _muts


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
    print(f"{name}: {len(jobs)} runs", flush=True)
    rows = L.run_jobs(jobs, f"{STAGE_TAG}_{name}")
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
        for m in mut_ids():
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
    all_m = mut_ids()
    out = {}
    for aid, a in ads().items():
        sc = {m: 0.5 * own[(aid, m)] + 0.5 * arch[(a["arch"], m)] for m in all_m}
        out[aid] = sorted(all_m, key=lambda m: -sc[m])[:n]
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


MORE = (603, 604, 605, 606)


def more() -> None:
    """v0.9.87: four more seeds of the finished kits, bare and fully mutated, and of the layers. A seed fixes which
    mutators land when and which mutant each boss is, for every build alike: with two seeds a build's figure carried
    its home's luck with those two draws (a boss at an Armor place was ten times the size)."""
    run("base2", [job("base", a, s) for a in ads().values() for s in MORE])
    picks = json.loads((RESULTS / "score0986_best_muts.json").read_text())
    run("full2", [job("full", a, s, muts=full_muts(a, picks)) for a in ads().values() for s in MORE])
    layers(MORE, "layers2")


def layers(seeds=None, name: str = "layers") -> None:
    picks = json.loads((RESULTS / "score0986_best_muts.json").read_text())
    js = []
    for a in ads().values():
        m = full_muts(a, picks)
        for s in (seeds or SEEDS):
            js.append(job("noset", a, s, muts=m, set_n=0))
            js.append(job("set3", a, s, muts=m, set_n=3))
            js.append(job("set4", a, s, muts=m, set_n=4))
            js.append(job("nokey", a, s, muts=m, key=False))
            js.append(job("noexo", a, s, muts=m, exo=False))
    run(name, js)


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


def remote() -> None:
    """The fully mutated kits flown by the Shoggoth, three runs in a row with its memory kept, each starting where the
    8-Ball would start it: where it is forced home (its mark), against where the pig dies with no truck."""
    import csv as _csv, time as _time
    picks = json.loads((RESULTS / "score0986_best_muts.json").read_text())
    chains = []
    all_jobs = []
    for a in ads().values():
        ch = []
        for i in range(3):
            j = job("remote", a, 941 + i, muts=full_muts(a, picks))
            j["id"] = f"remote{i}|{a['id']}|{941 + i}"
            j["start_threat"] = 0.0
            j["cap"] = 3000.0 - i
            j["remote"] = True
            j["shog_keep"] = i > 0
            j["eb_best"] = 60
            j["truck_at"] = 0.0
            ch.append(j)
            all_jobs.append(j)
        chains.append(ch)
    procs = min(len(chains), max(1, L.PROCS // 2))
    chunks = [[] for _ in range(procs)]
    for idx, ch in enumerate(chains):
        chunks[idx % procs].extend(ch)
    L.WORK.mkdir(parents=True, exist_ok=True)
    name = f"{STAGE_TAG}_remote"
    print(f"remote: {len(all_jobs)} runs across {procs} chain procs", flush=True)
    running = []
    t0 = _time.time()
    for k, ch in enumerate(chunks):
        if not ch:
            continue
        jp = L.WORK / f"{name}.jobs{k}.json"
        op = L.WORK / f"{name}.part{k}.csv"
        jp.write_text(json.dumps(ch))
        log = open(L.WORK / f"{name}.log{k}.txt", "a")
        cmd = [L.GODOT, "--headless", "--path", str(ROOT), "--fixed-fps", L.FPS, "res://dev/balance_lab.tscn", "--",
               f"jobs={jp}", f"out={op}", f"save=user://lab_save_{name}_{k}.json"]
        running.append((subprocess.Popen(cmd, stdout=log, stderr=subprocess.STDOUT), op))
    while any(p.poll() is None for p, _ in running):
        _time.sleep(4)
    rows = []
    for _, op in running:
        if op.exists():
            with open(op) as f:
                rows.extend(_csv.DictReader(f))
    d = pd.DataFrame(rows)
    d.to_csv(RESULTS / "score0986_remote_runs.csv", index=False)
    print(f"remote finished ({len(rows)} rows in {_time.time() - t0:.0f}s)", flush=True)


# ----------------------------------------------------------------------- the fit
STAGES = ["base", "muts", "full", "layers", "ladder", "base2", "full2", "layers2"]      # (the "2" stages: four more seeds, v0.9.87)


def rows() -> pd.DataFrame:
    fs = []
    for st in STAGES:
        f = RESULTS / f"score0986_{st}_runs.csv"
        if f.exists():
            d = load(st)
            d["stage"] = st.rstrip("2")
            fs.append(d)
    d = pd.concat(fs, ignore_index=True)
    d = d[d["end"] == "dead"].copy()
    kf = d["kf"].astype(str).str.split("|", expand=True)
    d["sheet"] = pd.to_numeric(kf[5], errors="coerce")
    # (the mutation flights were made before the sheet's column was right: a mutation does not change the sheet, so
    # they take their build's own figure from the flights without one)
    base_sheet = d[d.stage == "base"].groupby("ad")["sheet"].mean()
    miss = d["sheet"].isna()
    d.loc[miss, "sheet"] = [base_sheet.get(a, float("nan")) for a in d.loc[miss, "ad"]]
    d = d[d["sheet"] > 0].copy()
    d["logs"] = d["sheet"].map(math.log)
    feats = []
    for r in d.itertuples():
        a = ads()[r.ad]
        f = {}
        for sc in str(r.sets).split("|"):
            if ":" in sc:
                sid, n = sc.split(":")
                if int(n) >= 2:
                    f[f"set{min(int(n), 5)}:{sid}"] = 1.0
        if r.label != "nokey" and a.get("key"):
            f[f"key:{a['key'][1]}"] = 1.0
        xid = (a.get("upgrade") or {}).get("exotic", "")
        if r.label != "noexo" and xid:
            f[f"exo:{xid}"] = 1.0
        for b in str(r.behaviors).split("|"):
            if b and b != "nan":
                f[f"beh:{b}"] = 1.0
        feats.append(f)
    d["feats"] = feats
    return d


def design(d: pd.DataFrame):
    """Stage 1. Every build has its own base (a column each), so what a set, a keystone, an exotic and a mutation add
    is read inside a build: the same kit with and without it. A pooled fit credits a part with its build's strength."""
    import numpy as np
    names = sorted({k for f in d.feats for k in f})
    groups = sorted({k.split(":")[0] for k in names})
    adids = sorted(set(d.ad))
    cols = ["logs"] + ["ad:" + a for a in adids] + [g + ":*" for g in groups] + names
    ix = {c: i for i, c in enumerate(cols)}
    X = np.zeros((len(d), len(cols)))
    X[:, 0] = d.logs.values
    for i, (aid, f) in enumerate(zip(d.ad, d.feats)):
        X[i, ix["ad:" + aid]] = 1.0
        for k in f:
            X[i, ix[k]] = 1.0
            X[i, ix[k.split(":")[0] + ":*"]] += 1.0
    pen = np.array([0.0] + [1e-6] * len(adids) + [0.0] * len(groups) + [1.0] * len(names))
    return X, cols, pen


def solve(X, y, pen, lam):
    import numpy as np
    A = X.T @ X + lam * np.diag(pen)
    return np.linalg.solve(A + 1e-9 * np.eye(len(pen)), X.T @ y)


def tidy(w: dict) -> dict:
    """What goes to the game: a mutation, a keystone and an exotic never count against a kit, and a set never loses
    worth with another piece. (A figure under nothing is the lab's noise: two flights a cell.)"""
    out = {}
    for k, v in w.items():
        g = k.split(":")[0]
        if g in ("beh", "key", "exo"):
            out[k] = max(0.0, v)
    for sid in sorted({k.split(":")[1] for k in w if k.startswith("set") and not k.endswith(":*")}):
        w3 = max(0.0, w.get(f"set3:{sid}", 0.0))
        w4 = max(w3, w.get(f"set4:{sid}", w3))
        w5 = max(w4, w.get(f"set5:{sid}", w4))
        out[f"set3:{sid}"], out[f"set4:{sid}"], out[f"set5:{sid}"] = w3, w4, w5
    return out


INSIDE = ("beh", "key", "exo")          # read inside a build: one part, there or not


LINE = (0.65, -0.12)                    # the game's own line from power to toughness held (Balance.CREW_HOLD_SLOPE, _ICPT;
#                                         v0.7.0, on plain kits that stop under threat 20). It stays: a kit with no set,
#                                         keystone, exotic or mutation reads as it always did, and the fit is what the
#                                         rest of a finished kit adds to it.


def pooled(d: pd.DataFrame, y, lam: float):
    """The rest of the fit: what the sets add over the game's own line, each set's count a column, pooled over the
    builds. No slope and no intercept of its own. (A set's columns take its builds' strength with them: a build is
    its set, and that is what tells a Showroom build's own level.)"""
    import numpy as np
    names = sorted({k for f in d.feats for k in f if k.split(":")[0] not in INSIDE})
    groups = sorted({k.split(":")[0] for k in names})
    cols = [g + ":*" for g in groups] + names
    ix = {c: i for i, c in enumerate(cols)}
    X = np.zeros((len(d), len(cols)))
    for i, f in enumerate(d.feats):
        for k in f:
            if k in ix:
                X[i, ix[k]] = 1.0
                X[i, ix[k.split(":")[0] + ":*"]] += 1.0
    pen = np.array([0.0] * len(groups) + [1.0] * len(names))
    return solve(X, y - (LINE[0] * d.logs.values + LINE[1]), pen, lam), cols


def model(d: pd.DataFrame, lam: float):
    """Two passes. First inside a build (every build its own column): what a mutation, a keystone and an exotic add
    is the same kit with it and without. Then the line and the sets, pooled, on what those leave.
    Returns the slope, the intercept, the tidied worths (in toughness), the groups' means, and the worths as read."""
    import numpy as np
    X, cols, pen = design(d)
    th = solve(X, d.tough.values, pen, lam)
    g1 = {c[:-2]: float(th[i]) for i, c in enumerate(cols) if c.endswith(":*") and c[:-2] in INSIDE}
    raw = {c: g1[c.split(":")[0]] + float(th[i]) for i, c in enumerate(cols) if c.split(":")[0] in INSIDE and not c.endswith(":*")}
    ins = {k: max(0.0, v) for k, v in raw.items()}
    off = np.array([sum(ins.get(k, max(0.0, g1[k.split(":")[0]])) for k in f if k.split(":")[0] in INSIDE) for f in d.feats])
    th2, cols2 = pooled(d, d.tough.values - off, lam)
    grp = {c[:-2]: float(th2[i]) for i, c in enumerate(cols2) if c.endswith(":*")}
    raw.update({c: grp[c.split(":")[0]] + float(th2[i]) for i, c in enumerate(cols2) if ":" in c and not c.endswith(":*")})
    w = tidy(raw)
    grp = {g: max(0.0, v) for g, v in grp.items()}
    grp.update({g: max(0.0, v) for g, v in g1.items()})
    return LINE[0], LINE[1], w, grp, raw


def tell(d: pd.DataFrame, slope, icpt, w, grp):
    """The game's own sum for each flight (in toughness)."""
    return [slope * r.logs + icpt + sum(w.get(k, grp.get(k.split(":")[0], 0.0)) for k in r.feats) for r in d.itertuples()]


def measured(d: pd.DataFrame) -> dict:
    """What the lab measured directly, in threat levels: the same finished kit with a thing and without it, averaged
    over the builds that carry it. For the guide and for balance; the score's own weights are fitted (model)."""
    m = d[d.stage.isin(["full", "layers"])].groupby(["ad", "label"])["threat"].mean().unstack()
    A = ads()
    m["set"] = [A[a]["set"] for a in m.index]
    m["key"] = [(A[a].get("key") or ["", ""])[1] for a in m.index]
    m["exo"] = [(A[a].get("upgrade") or {}).get("exotic", "") for a in m.index]
    out = {"key": {}, "exo": {}, "set": {}, "beh": {}}
    for k, g in m.groupby("key"):
        if k:
            out["key"][k] = [round(float((g.full - g.nokey).mean()), 2), int(len(g))]
    for k, g in m.groupby("exo"):
        if k:
            out["exo"][k] = [round(float((g.full - g.noexo).mean()), 2), int(len(g))]
    for k, g in m.groupby("set"):
        out["set"][k] = [round(float((g.set3 - g.noset).mean()), 2), round(float((g.set4 - g.noset).mean()), 2), round(float((g.full - g.noset).mean()), 2)]
    t = mut_table()
    for k, g in t.groupby("label"):
        out["beh"][k] = [round(float(g["gain"].mean()), 2), int(g["ad"].nunique())]
    return out


def fit(lam: float = 6.0, write: bool = True) -> None:
    import numpy as np
    d = rows()
    y = d.tough.values
    per_level = (d.tough / d.threat).values            # the toughness a threat level adds, there and then
    slope, icpt, w, grp, raw = model(d, lam)
    res = (y - np.array(tell(d, slope, icpt, w, grp))) / per_level
    th0 = np.linalg.lstsq(np.c_[np.ones(len(d)), d.logs.values], y, rcond=None)[0]
    sheet_only = ((y - th0[0] - th0[1] * d.logs.values) / per_level).std()
    fin = d.stage.isin(["base", "full"]).values
    rms = lambda x: float(np.sqrt(np.mean(np.square(x))))
    print(f"{len(d)} flights; the game's line ({slope:.2f}, {icpt:.2f}); off by {rms(res):.2f} levels over every flight (middle {res.mean():+.2f}), "
          f"{rms(res[fin]):.2f} over the finished kits (middle {res[fin].mean():+.2f}; a line of the sheet alone: {sheet_only:.2f})")
    # a build the lab has not seen: leave each out, fit, and tell its flights from the rest
    errs = []
    for aid in sorted(set(d.ad)):
        m = (d.ad == aid).values
        s2, i2, w2, g2, _ = model(d[~m], lam)
        errs.extend(((y[m] - np.array(tell(d[m], s2, i2, w2, g2))) / per_level[m]).tolist())
    print(f"a build left out and told from the rest: off by {rms(errs):.2f} levels")
    lv = 1.0 / float(np.median(per_level))             # threat levels a unit of toughness is worth
    print(f"a unit of log power is {slope * lv:.2f} threat levels; in levels (as the lab read it, before tidying):")
    for g in sorted(grp):
        ks = sorted([k for k in raw if k.split(":")[0] == g], key=lambda k: -raw[k])
        print(f"  {g}: any {grp[g] * lv:+.2f};  " + ", ".join(f"{k.split(':')[1]} {raw[k] * lv:+.2f}" for k in ks))
    if not write:
        return
    under = 0.0
    f = RESULTS / "score0986_remote_runs.csv"
    if f.exists():
        r = load("remote")
        last = r[r.label == "remote2"].set_index("ad")
        full_t = d[d.stage == "full"].groupby("ad")["threat"].mean()
        diffs = [full_t[a] - float(last.loc[a, "eb_hold"]) for a in full_t.index if a in last.index and float(last.loc[a, "eb_hold"]) > 0]
        under = float(np.median(diffs)) if diffs else 0.0
        print(f"the Shoggoth is forced home {under:.2f} levels under where the pig dies (median of {len(diffs)} builds)")
    q = lambda v: round(v / slope, 4)                   # the game keeps them as logs of a power multiplier
    sets = {}
    for sid in sorted({k.split(":")[1] for k in w if k.startswith("set")}):
        w3, w4, w5 = w[f"set3:{sid}"], w[f"set4:{sid}"], w[f"set5:{sid}"]
        sets[sid] = [q(w3 * 0.5), q(w3), q(w4), q(w5)]
    any3 = grp.get("set3", 0.0)
    any4 = max(any3, grp.get("set4", any3))
    any5 = max(any4, grp.get("set5", any4))

    def table(g):
        return {k.split(":")[1]: q(v) for k, v in sorted(w.items()) if k.split(":")[0] == g}

    def gd(x):
        return json.dumps(x, sort_keys=True)

    lab = measured(d)

    out = f'''class_name ScoreFit
## v0.9.86: the score's fit: what the sheet cannot see of a kit (set mechanics, keystones, exotics,
## mutations), as multipliers on its power, and the line from power to the threat it holds.
## WRITTEN BY tools/balance/score0986.py fit, from the lab's flights of finished Showroom builds. Not by hand.
## Every W_ value is a natural log of a power multiplier (0.1 is about +10% power).

const FITTED := "{pd.Timestamp.now().strftime("%Y-%m-%d")}"
const RUNS := {len(d)}
const SLOPE := {slope:.4f}                # log(toughness where the pig dies) = SLOPE x log(power) + ICPT: the game's own line
const ICPT := {icpt:.4f}                # (Balance.CREW_HOLD_SLOPE and _ICPT, v0.7.0); the fit is the W_ tables, on top of it
const UNDER := {under:.2f}                   # the Shoggoth is forced home this far under where the pig would die
const SPREAD := {rms(res[fin]):.2f}                  # the fit's spread on the Showroom's finished builds, in threat levels (one standard deviation)
const SPREAD_NEW := {rms(errs):.2f}              # and on a build the lab has not flown (each build left out in turn)
const W_SET := {gd(sets)}                    # set -> [2 pieces, 3, 4, 5]
const W_SET_ANY := {gd([q(any3 * 0.5), q(any3), q(any4), q(any5)])}
const W_KEY := {gd(table("key"))}
const W_KEY_ANY := {q(grp.get("key", 0.0)):.4f}
const W_EXO := {gd(table("exo"))}
const W_EXO_ANY := {q(grp.get("exo", 0.0)):.4f}
const W_BEH := {gd(table("beh"))}
const W_BEH_ANY := {q(grp.get("beh", 0.0)):.4f}
## What the lab measured directly, in threat levels: the same finished kit with the thing and without, and the builds
## it was flown on. (The guide shows these. The W_ tables are the score's fitted weights.)
const LAB_BEH := {gd(lab["beh"])}
const LAB_KEY := {gd(lab["key"])}
const LAB_EXO := {gd(lab["exo"])}
const LAB_SET := {gd(lab["set"])}                    # set -> [3 pieces, 4, 5], over none
'''
    src = (ROOT / "scripts" / "data" / "score_fit.gd").read_text()
    tail = src[src.index("\n\n## The log of what the sheet cannot see"):]
    (ROOT / "scripts" / "data" / "score_fit.gd").write_text(out + tail)
    print("wrote scripts/data/score_fit.gd")

def deepstart() -> None:
    """The finished kits again, each started ten levels under where it died from threat 20 (the 8-Ball starts a kit
    about there): how much deeper a late start gets, with fewer mutators landed on the way."""
    picks = json.loads((RESULTS / "score0986_best_muts.json").read_text())
    f = load("full").groupby("ad")["threat"].mean()
    js = []
    for a in ads().values():
        for sd in SEEDS:
            j = job("deep", a, sd, muts=full_muts(a, picks))
            j["start_threat"] = float(max(20, int(f[a["id"]]) - 10))
            js.append(j)
    run("deepstart", js)
    d = load("deepstart").groupby("ad")["threat"].mean()
    t = pd.DataFrame({"from 20": f, "from ten under": d, "gain": d - f})
    print(t.round(2).to_string())
    print("mean gain %.2f" % (d - f).mean())


def export(n: int = 8) -> None:
    """The kits the game's own test checks the score against: every n-th finished kit by how far it got, with the threat the lab flew it to."""
    picks = json.loads((RESULTS / "score0986_best_muts.json").read_text())
    fl = [load("full")] + ([load("full2")] if (RESULTS / "score0986_full2_runs.csv").exists() else [])
    f = pd.concat(fl, ignore_index=True).groupby("ad")["threat"].mean().sort_values()
    step = max(1, len(f) // n)
    out = {}
    for aid in list(f.index)[::step][:n]:
        a = ads()[aid]
        j = job("full", a, SEEDS[0], muts=full_muts(a, picks))
        out[aid] = {"job": {k: j[k] for k in ("parts", "tanks", "stills", "armor", "upgrades", "dest") if k in j}, "threat": round(float(f[aid]), 2),
                    "key": (a.get("key") or ["", ""])[1], "exo": (a.get("upgrade") or {}).get("exotic", ""), "set": a.get("set", "")}
    path = ROOT / "tests" / "data" / "score_kits.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(out, indent=1))
    print("wrote", path, list(out))


if __name__ == "__main__":
    cmds = {"base": base, "muts": muts, "mut_table": mut_table, "full": full, "layers": layers, "ladder": ladder, "remote": remote,
            "fit": fit, "export": export, "deepstart": deepstart, "more": more, "try": lambda: [fit(l, False) for l in (2.0, 6.0, 15.0)]}
    cmds[sys.argv[1]]()
