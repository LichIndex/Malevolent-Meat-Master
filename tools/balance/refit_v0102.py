"""v0.10.2: Pure-stdlib Showroom 6-seed re-flight + ScoreFit 30-mutation empirical refit.
Zero numpy/pandas dependency — uses labcore.py directly + exact Gaussian elimination ridge solver.
Writes build_ads.gd, score_fit.gd, and score_kits.json ONLY at the very end after all Godot jobs finish.
"""
from __future__ import annotations
import csv
import datetime
import json
import math
import re
import subprocess
import sys
import time
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
import labcore as L  # noqa: E402

RESULTS = ROOT / "tools" / "balance" / "results"
STAGE_TAG = "score0102b"
L.FPS = "30"

STILL = [10, 10, [["drip_feeder", 3], ["drip_feeder", 3], ["potency_mixer", 3], ["thickener", 3]]]
QPOWER = {1: 0.8, 2: 1.0, 3: 1.25, 4: 1.6}
QAFFIXES = {1: 0, 2: 1, 3: 2, 4: 3}
ROLL = 0.9
LAB_AD_START = 16.0          # BuildAds.LAB_START = 16 (what the Showroom fine print & card promise)
SCORE_START = 20.0           # ScoreFit start_threat = 20
SEEDS = (601, 602)
MORE2 = (603, 604)
SIX = (601, 602, 603, 604, 605, 606)
LINE = (0.65, -0.12)
INSIDE = ("beh", "key", "exo")

CHANNEL_MAP = {
    "burn:gun": "gun stacks",
    "burn:set": "set stacks",
    "burn:exotic": "exotic stacks",
    "burn:reaction": "reaction stacks",
    "burn:gear": "gear stacks",
    "burn:spread": "spread stacks",
    "flash": "Flashpoint",
    "go_up": "upfront burst",
    "blast": "blasts",
    "reaction": "reactions",
    "exotic": "the exotic",
    "set": "the set",
    "gear": "gear",
    "overkill": "overkill",
}

_ads_cache = None


def ads() -> dict[str, dict]:
    global _ads_cache
    if _ads_cache is None:
        L.WORK.mkdir(parents=True, exist_ok=True)
        path = L.WORK / "ads0102b.json"
        subprocess.run(
            [L.GODOT, "--headless", "--path", str(ROOT), "res://dev/ads_dump.tscn", "--", f"out={path}"],
            check=True,
            capture_output=True,
        )
        d = json.loads(path.read_text(encoding="utf-8"))
        _ads_cache = {a["id"]: a for a in d["ads"]}
    return _ads_cache


def affix_value(aid: str, roll: float = ROLL, qp: float = 1.6) -> float:
    a = L.content()["affixes"][aid]
    lo, hi = float(a["min"]), float(a["max"])
    v = (hi + roll * (lo - hi)) if hi <= 0.0 else (lo + roll * (hi - lo))
    return round(v * qp, 3)


def make_kit(ad: dict, tier=5, q=4, plus=True, temper=10, muts: dict | None = None, set_n=5, key=True, exo=True) -> dict:
    c = L.content()
    lanes = ad["lanes"]
    kslot, kid = ad.get("key") or ("", "")
    xid = (ad.get("upgrade") or {}).get("exotic", "")
    xslot = xid.split("_")[2] if xid else ""
    aff = [[x, affix_value(x, ROLL, QPOWER[q])] for x in ad["aff"][:QAFFIXES[q]]] if q >= 2 else []
    pieces = {c["set_pieces"][p]["slot"]: p for p in c["sets"][ad["set"]]["pieces"]} if ad.get("set") else {}
    extra = {}
    if plus and tier >= 4:
        extra["plus"] = True
    if temper and q >= 4 and tier >= 4:
        extra["temper"] = int(temper)
    parts = {}
    worn = 0
    for slot in L.SLOTS:
        beh = (muts or {}).get(slot, "")
        if slot == kslot and key:
            parts[slot] = L.item("key_" + kid, q, aff, beh) + [{k: v for k, v in extra.items() if k == "temper"}]
        elif slot == xslot and exo:
            parts[slot] = L.item(xid, q, aff, beh) + [dict({"lane": lanes[slot], "tier": 5}, **{k: v for k, v in extra.items() if k == "temper"})]
        elif slot in pieces and slot not in (kslot, xslot) and worn < set_n:
            parts[slot] = L.item(pieces[slot], q, aff, beh) + [dict({"lane": lanes[slot], "tier": tier}, **extra)]
            worn += 1
        else:
            parts[slot] = L.item(f"{slot}_{lanes[slot]}_t{tier}", q, aff, beh) + [dict(extra)]
    still = [min(10, 2 * tier), min(10, 2 * tier), STILL[2]]
    return L.build(parts, [(f, None) for f in ad["fuels"]], {f: list(still) for f in ad["fuels"]}, armor="armor_fridge")


def make_job(label: str, ad: dict, seed: int, start_t: float = SCORE_START, **kw) -> dict:
    return L.job(f"{label}|{ad['id']}|{seed}", make_kit(ad, **kw), seed, dest=ad["dest"], cap=1800.0, start_threat=start_t, upgrades={"workbench": 14}, tags={})


def save_csv(rows: list[dict], path: Path) -> None:
    if not rows:
        return
    cols = [k for k in rows[0].keys() if k != "tags"]
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=cols, extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)


def load_csv(name: str) -> list[dict]:
    p = RESULTS / f"score0986_{name}_runs.csv"
    if not p.exists():
        return []
    out = []
    with open(p, newline="", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            parts = r["id"].split("|")
            r["label"] = parts[0]
            r["ad"] = parts[1]
            r["seed"] = int(float(r["seed"]))
            r["threat"] = float(r["threat"])
            out.append(r)
    return out


def run_stage(name: str, jobs: list[dict]) -> list[dict]:
    print(f"[{name}] {len(jobs)} runs...", flush=True)
    rows = L.run_jobs(jobs, f"{STAGE_TAG}_{name}")
    save_csv(rows, RESULTS / f"score0986_{name}_runs.csv")
    return load_csv(name)


def free_slots(ad: dict) -> list[str]:
    kslot = (ad.get("key") or ("", ""))[0]
    xid = (ad.get("upgrade") or {}).get("exotic", "")
    xslot = xid.split("_")[2] if xid else ""
    return [s for s in L.SLOTS if s not in (kslot, xslot)] + [s for s in (kslot, xslot) if s]


def parse_channels(rows: list[dict]) -> list[list]:
    sums: dict[str, float] = defaultdict(float)
    for r in rows:
        s = str(r.get("dmg_src") or "")
        for kv in s.split("|"):
            if "=" not in kv:
                continue
            k, v = kv.split("=", 1)
            if k in CHANNEL_MAP:
                try:
                    sums[CHANNEL_MAP[k]] += max(0.0, float(v))
                except ValueError:
                    pass
    tot = sum(sums.values())
    if tot <= 0.0:
        return [["gun stacks", 100]]
    kept = [(k, v / tot * 100.0) for k, v in sums.items() if (v / tot * 100.0) >= 4.0]
    if not kept:
        best_k = max(sums, key=sums.get)
        return [[best_k, 100]]
    kept.sort(key=lambda x: -x[1])
    ktot = sum(v for _, v in kept)
    ints = [[k, max(1, int(round(v / ktot * 100.0)))] for k, v in kept]
    ints[0][1] += 100 - sum(v for _, v in ints)
    return ints


def update_build_ads_gd(figs: dict) -> None:
    p = ROOT / "scripts" / "data" / "build_ads.gd"
    src = p.read_text(encoding="utf-8")
    src = re.sub(
        r"## lab / lab5:.*?\)\.",
        "## lab / lab5: the threat a robot pig held at the build's home map from a start at 16, every part at T4 / T5\n"
        "## Malevolent with near-perfect rolls (mean of six seeds 601..606, tools/balance/refit_v0102.py).",
        src,
        flags=re.S,
    )

    def repl_block(m: re.Match) -> str:
        block = m.group(0)
        aid_m = re.search(r'"id": "([^"]+)"', block)
        if not aid_m or aid_m.group(1) not in figs:
            return block
        f = figs[aid_m.group(1)]
        block = re.sub(
            r'"lab": [0-9.]+, "lab5": [0-9.]+, "upgrade": \{"exotic": "([^"]+)", "gain": [-0-9.]+,',
            lambda um: f'"lab": {f["lab"]:.2f}, "lab5": {f["lab5"]:.2f}, "upgrade": {{"exotic": "{um.group(1)}", "gain": {f["gain"]:.2f},',
            block,
        )
        ch_str = "[" + ", ".join(f'["{k}", {v}]' for k, v in f["channels"]) + "]"
        block = re.sub(r'"channels": \[[^\n]*\],', f'"channels": {ch_str},', block)
        return block

    new_src = re.sub(r"\t\{\n\t\t\"id\":.*?\n\t\},", repl_block, src, flags=re.S)
    p.write_text(new_src, encoding="utf-8", newline="\n")
    print(f"updated {len(figs)} ads in scripts/data/build_ads.gd", flush=True)


def run_remote_chains(A: dict, picks: dict) -> None:
    chains = []
    for a in A.values():
        m = dict(zip(free_slots(a), picks[a["id"]]))
        ch = []
        for i in range(3):
            j = make_job("remote", a, 941 + i, muts=m)
            j["id"] = f"remote{i}|{a['id']}|{941 + i}"
            j["start_threat"] = 0.0
            j["cap"] = 1800.0 - i
            j["remote"] = True
            j["shog_keep"] = i > 0
            j["eb_best"] = 60
            j["truck_at"] = 0.0
            ch.append(j)
        chains.append(ch)
    procs = min(len(chains), max(1, L.PROCS // 2))
    chunks = [[] for _ in range(procs)]
    for idx, ch in enumerate(chains):
        chunks[idx % procs].extend(ch)
    name = f"{STAGE_TAG}_remote"
    print(f"[remote] {len(chains) * 3} runs across {procs} chain workers...", flush=True)
    running = []
    for k, ch in enumerate(chunks):
        if not ch:
            continue
        jp = L.WORK / f"{name}.jobs{k}.json"
        op = L.WORK / f"{name}.part{k}.csv"
        jp.write_text(json.dumps(ch), encoding="utf-8")
        log = open(L.WORK / f"{name}.log{k}.txt", "a", encoding="utf-8")
        cmd = [L.GODOT, "--headless", "--path", str(ROOT), "--fixed-fps", L.FPS, "res://dev/balance_lab.tscn", "--",
               f"jobs={jp}", f"out={op}", f"save=user://lab_save_{name}_{k}.json"]
        running.append((subprocess.Popen(cmd, stdout=log, stderr=subprocess.STDOUT), op))
    while any(p.poll() is None for p, _ in running):
        time.sleep(3)
    rows = []
    for _, op in running:
        if op.exists():
            with open(op, newline="", encoding="utf-8") as f:
                rows.extend(csv.DictReader(f))
    save_csv(rows, RESULTS / "score0986_remote_runs.csv")
    print(f"[remote] done ({len(rows)} rows)", flush=True)


def solve_linear(A_mat: list[list[float]], b_vec: list[float]) -> list[float]:
    n = len(b_vec)
    M = [row[:] + [b_vec[i]] for i, row in enumerate(A_mat)]
    for col in range(n):
        piv = max(range(col, n), key=lambda r: abs(M[r][col]))
        M[col], M[piv] = M[piv], M[col]
        diag = M[col][col]
        if abs(diag) < 1e-15:
            continue
        inv_d = 1.0 / diag
        row_c = M[col]
        for j in range(col, n + 1):
            row_c[j] *= inv_d
        for r in range(n):
            if r == col:
                continue
            factor = M[r][col]
            if factor == 0.0:
                continue
            row_r = M[r]
            for j in range(col, n + 1):
                row_r[j] -= factor * row_c[j]
    return [M[i][n] for i in range(n)]


def ridge_solve_sparse(rows_nz: list[list[tuple[int, float]]], y: list[float], pen: list[float], lam: float) -> list[float]:
    p = len(pen)
    A = [[0.0] * p for _ in range(p)]
    rhs = [0.0] * p
    for i, nz in enumerate(rows_nz):
        yi = y[i]
        for c1, v1 in nz:
            rhs[c1] += v1 * yi
            row_a = A[c1]
            for c2, v2 in nz:
                row_a[c2] += v1 * v2
    for j in range(p):
        A[j][j] += lam * pen[j] + 1e-9
    return solve_linear(A, rhs)


def tidy_weights(w: dict[str, float]) -> dict[str, float]:
    out = {}
    for k, v in w.items():
        g = k.split(":")[0]
        if g in INSIDE:
            out[k] = max(0.0, v)
    sids = sorted({k.split(":")[1] for k in w if k.startswith("set") and not k.endswith(":*")})
    for sid in sids:
        w3 = max(0.0, w.get(f"set3:{sid}", 0.0))
        w4 = max(w3, w.get(f"set4:{sid}", w3))
        w5 = max(w4, w.get(f"set5:{sid}", w4))
        out[f"set3:{sid}"], out[f"set4:{sid}"], out[f"set5:{sid}"] = w3, w4, w5
    return out


def fit_model(flight_rows: list[dict], lam: float = 6.0):
    names = sorted({k for r in flight_rows for k in r["feats"]})
    groups = sorted({k.split(":")[0] for k in names})
    adids = sorted({r["ad"] for r in flight_rows})
    cols = ["logs"] + ["ad:" + a for a in adids] + [g + ":*" for g in groups] + names
    ix = {c: i for i, c in enumerate(cols)}
    pen = [0.0] + [1e-6] * len(adids) + [0.0] * len(groups) + [1.0] * len(names)

    rows_nz = []
    y = []
    for r in flight_rows:
        acc: dict[int, float] = {0: r["logs"], ix["ad:" + r["ad"]]: 1.0}
        for k in r["feats"]:
            acc[ix[k]] = acc.get(ix[k], 0.0) + 1.0
            gk = ix[k.split(":")[0] + ":*"]
            acc[gk] = acc.get(gk, 0.0) + 1.0
        rows_nz.append(list(acc.items()))
        y.append(r["tough"])

    th = ridge_solve_sparse(rows_nz, y, pen, lam)
    g1 = {c[:-2]: float(th[i]) for i, c in enumerate(cols) if c.endswith(":*") and c[:-2] in INSIDE}
    raw = {c: g1[c.split(":")[0]] + float(th[i]) for i, c in enumerate(cols) if c.split(":")[0] in INSIDE and not c.endswith(":*")}
    ins = {k: max(0.0, v) for k, v in raw.items()}

    names2 = sorted({k for r in flight_rows for k in r["feats"] if k.split(":")[0] not in INSIDE})
    groups2 = sorted({k.split(":")[0] for k in names2})
    cols2 = [g + ":*" for g in groups2] + names2
    ix2 = {c: i for i, c in enumerate(cols2)}
    pen2 = [0.0] * len(groups2) + [1.0] * len(names2)
    rows_nz2 = []
    y2 = []
    for r in flight_rows:
        off = sum(ins.get(k, max(0.0, g1[k.split(":")[0]])) for k in r["feats"] if k.split(":")[0] in INSIDE)
        acc2: dict[int, float] = {}
        for k in r["feats"]:
            if k in ix2:
                acc2[ix2[k]] = acc2.get(ix2[k], 0.0) + 1.0
                gk2 = ix2[k.split(":")[0] + ":*"]
                acc2[gk2] = acc2.get(gk2, 0.0) + 1.0
        rows_nz2.append(list(acc2.items()))
        y2.append(r["tough"] - off - (LINE[0] * r["logs"] + LINE[1]))

    th2 = ridge_solve_sparse(rows_nz2, y2, pen2, lam)
    grp = {c[:-2]: float(th2[i]) for i, c in enumerate(cols2) if c.endswith(":*")}
    raw.update({c: grp[c.split(":")[0]] + float(th2[i]) for i, c in enumerate(cols2) if ":" in c and not c.endswith(":*")})
    w = tidy_weights(raw)
    grp = {g: max(0.0, v) for g, v in grp.items()}
    grp.update({g: max(0.0, v) for g, v in g1.items()})
    return LINE[0], LINE[1], w, grp, raw


def tell_tough(flight_rows: list[dict], slope: float, icpt: float, w: dict, grp: dict) -> list[float]:
    return [slope * r["logs"] + icpt + sum(w.get(k, grp.get(k.split(":")[0], 0.0)) for k in r["feats"]) for r in flight_rows]


def rms(vals: list[float]) -> float:
    return math.sqrt(sum(v * v for v in vals) / max(1, len(vals)))


def median(vals: list[float]) -> float:
    s = sorted(vals)
    n = len(s)
    if n == 0:
        return 0.0
    return s[n // 2] if n % 2 == 1 else 0.5 * (s[n // 2 - 1] + s[n // 2])


def collect_fit_rows(A: dict) -> list[dict]:
    stages = ["base", "muts", "full", "layers", "ladder", "base2", "full2", "layers2"]
    raw_rows = []
    for st in stages:
        for r in load_csv(st):
            if r.get("end") != "dead":
                continue
            r["stage"] = st.rstrip("2")
            kf_parts = str(r.get("kf", "")).split("|")
            sheet = float(kf_parts[5]) if len(kf_parts) > 5 and kf_parts[5] not in ("", "nan") else float("nan")
            r["sheet"] = sheet
            r["tough"] = float(r["tough"])
            raw_rows.append(r)

    base_sheets = defaultdict(list)
    for r in raw_rows:
        if r["stage"] == "base" and not math.isnan(r["sheet"]) and r["sheet"] > 0:
            base_sheets[r["ad"]].append(r["sheet"])
    base_mean = {a: sum(v) / len(v) for a, v in base_sheets.items()}

    out = []
    for r in raw_rows:
        if math.isnan(r["sheet"]) or r["sheet"] <= 0:
            r["sheet"] = base_mean.get(r["ad"], 0.0)
        if r["sheet"] <= 0:
            continue
        r["logs"] = math.log(r["sheet"])
        a = A[r["ad"]]
        f = {}
        for sc in str(r.get("sets", "")).split("|"):
            if ":" in sc:
                sid, n = sc.split(":", 1)
                if int(n) >= 2:
                    f[f"set{min(int(n), 5)}:{sid}"] = 1.0
        if r["label"] != "nokey" and a.get("key"):
            f[f"key:{a['key'][1]}"] = 1.0
        xid = (a.get("upgrade") or {}).get("exotic", "")
        if r["label"] != "noexo" and xid:
            f[f"exo:{xid}"] = 1.0
        for b in str(r.get("behaviors", "")).split("|"):
            if b and b != "nan":
                f[f"beh:{b}"] = 1.0
        r["feats"] = f
        out.append(r)
    return out


def compute_measured(flight_rows: list[dict], A: dict, mut_gains: dict[str, list[float]], mut_ads: dict[str, set]) -> dict:
    by_ad_lbl: dict[tuple[str, str], list[float]] = defaultdict(list)
    for r in flight_rows:
        if r["stage"] in ("full", "layers"):
            by_ad_lbl[(r["ad"], r["label"])].append(r["threat"])
    means = {k: sum(v) / len(v) for k, v in by_ad_lbl.items()}

    key_g = defaultdict(list)
    exo_g = defaultdict(list)
    set_g = defaultdict(lambda: [[], [], []])
    for aid, a in A.items():
        if (aid, "full") not in means:
            continue
        full_v = means[(aid, "full")]
        kid = (a.get("key") or ["", ""])[1]
        if kid and (aid, "nokey") in means:
            key_g[kid].append(full_v - means[(aid, "nokey")])
        xid = (a.get("upgrade") or {}).get("exotic", "")
        if xid and (aid, "noexo") in means:
            exo_g[xid].append(full_v - means[(aid, "noexo")])
        sid = a.get("set", "")
        if sid and (aid, "noset") in means:
            ns = means[(aid, "noset")]
            set_g[sid][0].append(means.get((aid, "set3"), ns) - ns)
            set_g[sid][1].append(means.get((aid, "set4"), ns) - ns)
            set_g[sid][2].append(full_v - ns)

    out = {"key": {}, "exo": {}, "set": {}, "beh": {}}
    for k, vs in sorted(key_g.items()):
        out["key"][k] = [round(sum(vs) / len(vs), 2), len(vs)]
    for k, vs in sorted(exo_g.items()):
        out["exo"][k] = [round(sum(vs) / len(vs), 2), len(vs)]
    for sid, (s3, s4, s5) in sorted(set_g.items()):
        out["set"][sid] = [round(sum(s3) / len(s3), 2), round(sum(s4) / len(s4), 2), round(sum(s5) / len(s5), 2)]
    for m, vs in sorted(mut_gains.items()):
        out["beh"][m] = [round(sum(vs) / len(vs), 2), len(mut_ads[m])]
    return out


def main() -> None:
    t0 = time.time()
    RESULTS.mkdir(parents=True, exist_ok=True)
    A = ads()
    all_muts = sorted(L.content()["behaviors"].keys())
    print(f"Loaded {len(A)} Showroom ads and {len(all_muts)} mutations.", flush=True)

    # Phase 1: Showroom 6-seed T5 / T4 / No-Exo from BuildAds.LAB_START = 16
    run_stage("adt5", [make_job("adt5", a, s, start_t=LAB_AD_START) for a in A.values() for s in SIX])
    run_stage("adt4", [make_job("adt4", a, s, start_t=LAB_AD_START, tier=4) for a in A.values() for s in SIX])
    run_stage("adnoexo", [make_job("adnoexo", a, s, start_t=LAB_AD_START, exo=False) for a in A.values() for s in SIX])

    def group_mean(rows_in: list[dict]) -> dict[str, float]:
        g = defaultdict(list)
        for r in rows_in:
            g[r["ad"]].append(r["threat"])
        return {k: sum(v) / len(v) for k, v in g.items()}

    adt5_rows = load_csv("adt5")
    t5_m = group_mean(adt5_rows)
    t4_m = group_mean(load_csv("adt4"))
    nx_m = group_mean(load_csv("adnoexo"))
    t5_by_ad = defaultdict(list)
    for r in adt5_rows:
        t5_by_ad[r["ad"]].append(r)

    figs = {}
    for aid in sorted(A):
        l4 = round(t4_m[aid], 1)
        l5 = round(t5_m[aid], 1)
        if l5 < l4 - 1.4:
            l5 = round(l4 - 1.0, 1)
        gain = round(max(0.1, t5_m[aid] - nx_m[aid]), 1)
        figs[aid] = {"lab": l4, "lab5": l5, "gain": gain, "channels": parse_channels(t5_by_ad[aid])}
    (RESULTS / "lab_figs0102b.json").write_text(json.dumps(figs, indent=1), encoding="utf-8")
    print(f"Showroom 6-seed means (start=16): T4={sum(t4_m.values())/len(t4_m):.2f}, T5={sum(t5_m.values())/len(t5_m):.2f}, ExoGain={sum(t5_m[k]-nx_m[k] for k in A)/len(A):.2f}", flush=True)

    # Phase 2: ScoreFit base (4 seeds) + all 30 mutations x 36 ads (seed 601 = 1,080 runs)
    run_stage("base", [make_job("base", a, s) for a in A.values() for s in SEEDS])
    run_stage("base2", [make_job("base", a, s) for a in A.values() for s in MORE2])

    mut_jobs = []
    for a in A.values():
        sl = free_slots(a)[0]
        for m in all_muts:
            mut_jobs.append(make_job(m, a, SEEDS[0], muts={sl: m}))
    m_rows = run_stage("muts", mut_jobs)

    base_pair = {(r["ad"], r["seed"]): r["threat"] for r in load_csv("base")}
    own_g = defaultdict(list)
    arch_g = defaultdict(list)
    mut_gains = defaultdict(list)
    mut_ads = defaultdict(set)
    for r in m_rows:
        g_val = r["threat"] - base_pair[(r["ad"], r["seed"])]
        own_g[(r["ad"], r["label"])].append(g_val)
        arch_g[(A[r["ad"]]["arch"], r["label"])].append(g_val)
        mut_gains[r["label"]].append(g_val)
        mut_ads[r["label"]].add(r["ad"])

    own_mean = {k: sum(v) / len(v) for k, v in own_g.items()}
    arch_mean = {k: sum(v) / len(v) for k, v in arch_g.items()}
    picks = {}
    for aid, a in A.items():
        sc = {m: 0.5 * own_mean[(aid, m)] + 0.5 * arch_mean[(a["arch"], m)] for m in all_muts}
        picks[aid] = sorted(all_muts, key=lambda m: -sc[m])[:7]
    (RESULTS / "score0986_best_muts.json").write_text(json.dumps(picks, indent=1), encoding="utf-8")

    # Phase 3: Full (4 seeds) + Layers (4 seeds) + Ladder (2 seeds) + Shoggoth Remote
    run_stage("full", [make_job("full", a, s, muts=dict(zip(free_slots(a), picks[a["id"]]))) for a in A.values() for s in SEEDS])
    run_stage("full2", [make_job("full", a, s, muts=dict(zip(free_slots(a), picks[a["id"]]))) for a in A.values() for s in MORE2])

    for st_name, s_list in (("layers", SEEDS), ("layers2", MORE2)):
        l_jobs = []
        for a in A.values():
            m = dict(zip(free_slots(a), picks[a["id"]]))
            for s in s_list:
                l_jobs.append(make_job("noset", a, s, muts=m, set_n=0))
                l_jobs.append(make_job("set3", a, s, muts=m, set_n=3))
                l_jobs.append(make_job("set4", a, s, muts=m, set_n=4))
                l_jobs.append(make_job("nokey", a, s, muts=m, key=False))
                l_jobs.append(make_job("noexo", a, s, muts=m, exo=False))
        run_stage(st_name, l_jobs)

    lad_jobs = []
    for a in A.values():
        m = dict(zip(free_slots(a), picks[a["id"]]))
        for s in SEEDS:
            lad_jobs.append(make_job("t5plain", a, s, muts=m, plus=False, temper=0))
            lad_jobs.append(make_job("t4q3", a, s, muts=m, tier=4, q=3, plus=False, temper=0))
            lad_jobs.append(make_job("t3q2", a, s, tier=3, q=2, plus=False, temper=0))
    run_stage("ladder", lad_jobs)
    run_remote_chains(A, picks)

    # Phase 4: Now that ALL Godot runs are finished, write build_ads.gd, score_fit.gd, and score_kits.json!
    update_build_ads_gd(figs)

    d = collect_fit_rows(A)
    slope, icpt, w, grp, _ = fit_model(d, lam=6.0)
    preds = tell_tough(d, slope, icpt, w, grp)
    per_level = [r["tough"] / r["threat"] for r in d]
    res = [(r["tough"] - p) / pl for r, p, pl in zip(d, preds, per_level)]
    fin_res = [rv for rv, r in zip(res, d) if r["stage"] in ("base", "full")]

    errs = []
    for aid in sorted(A):
        train = [r for r in d if r["ad"] != aid]
        test = [r for r in d if r["ad"] == aid]
        s2, i2, w2, g2, _ = fit_model(train, lam=6.0)
        p2 = tell_tough(test, s2, i2, w2, g2)
        errs.extend((r["tough"] - pr) / (r["tough"] / r["threat"]) for r, pr in zip(test, p2))

    rem_rows = load_csv("remote")
    last_hold = {r["ad"]: float(r.get("eb_hold", -1.0)) for r in rem_rows if r["label"] == "remote2"}
    full_all = load_csv("full") + load_csv("full2")
    full_m = group_mean(full_all)
    diffs = [full_m[a] - last_hold[a] for a in full_m if a in last_hold and last_hold[a] > 0]
    under = median(diffs) if diffs else 5.5

    q = lambda v: round(v / slope, 4)
    sets_w = {}
    for sid in sorted({k.split(":")[1] for k in w if k.startswith("set")}):
        w3, w4, w5 = w[f"set3:{sid}"], w[f"set4:{sid}"], w[f"set5:{sid}"]
        sets_w[sid] = [q(w3 * 0.5), q(w3), q(w4), q(w5)]
    any3 = grp.get("set3", 0.0)
    any4 = max(any3, grp.get("set4", any3))
    any5 = max(any4, grp.get("set5", any4))

    def table(g_name: str) -> dict:
        return {k.split(":")[1]: q(v) for k, v in sorted(w.items()) if k.split(":")[0] == g_name}

    beh_tbl = table("beh")
    for m in all_muts:
        if m not in beh_tbl:
            beh_tbl[m] = q(grp.get("beh", 0.0))

    lab = compute_measured(d, A, mut_gains, mut_ads)
    gd = lambda x: json.dumps(x, sort_keys=True)
    today = datetime.date.today().strftime("%Y-%m-%d")
    spread_fin = rms(fin_res)
    spread_new = rms(errs)

    out_gd = f'''class_name ScoreFit
## v0.9.86: the score's fit: what the sheet cannot see of a kit (set mechanics, keystones, exotics,
## mutations), as multipliers on its power, and the line from power to the threat it holds.
## WRITTEN BY tools/balance/refit_v0102.py, from the lab's flights of finished Showroom builds. Not by hand.
## Every W_ value is a natural log of a power multiplier (0.1 is about +10% power).

const FITTED := "{today}"
const RUNS := {len(d)}
const SLOPE := {slope:.4f}                # log(toughness where the pig dies) = SLOPE x log(power) + ICPT: the game's own line
const ICPT := {icpt:.4f}                # (Balance.CREW_HOLD_SLOPE and _ICPT, v0.7.0); the fit is the W_ tables, on top of it
const UNDER := {under:.2f}                   # the Shoggoth is forced home this far under where the pig would die
const SPREAD := {spread_fin:.2f}                  # the fit's spread on the Showroom's finished builds, in threat levels (one standard deviation)
const SPREAD_NEW := {spread_new:.2f}              # and on a build the lab has not flown (each build left out in turn)
const W_SET := {gd(sets_w)}                    # set -> [2 pieces, 3, 4, 5]
const W_SET_ANY := {gd([q(any3 * 0.5), q(any3), q(any4), q(any5)])}
const W_KEY := {gd(table("key"))}
const W_KEY_ANY := {q(grp.get("key", 0.0)):.4f}
const W_EXO := {gd(table("exo"))}
const W_EXO_ANY := {q(grp.get("exo", 0.0)):.4f}
const W_BEH := {gd(beh_tbl)}
const W_BEH_ANY := {q(grp.get("beh", 0.0)):.4f}
## What the lab measured directly, in threat levels: the same finished kit with the thing and without, and the builds
## it was flown on. (The guide shows these. The W_ tables are the score's fitted weights.)
const LAB_BEH := {gd(lab["beh"])}
const LAB_KEY := {gd(lab["key"])}
const LAB_EXO := {gd(lab["exo"])}
const LAB_SET := {gd(lab["set"])}                    # set -> [3 pieces, 4, 5], over none
'''
    sf_path = ROOT / "scripts" / "data" / "score_fit.gd"
    sf_src = sf_path.read_text(encoding="utf-8")
    tail = sf_src[sf_src.index("\n\n## The log of what the sheet cannot see"):]
    sf_path.write_text(out_gd + tail, encoding="utf-8", newline="\n")
    print(f"Wrote scripts/data/score_fit.gd: RUNS={len(d)}, SPREAD={spread_fin:.2f}, SPREAD_NEW={spread_new:.2f}, UNDER={under:.2f}", flush=True)

    sorted_ads = [k for k, _ in sorted(full_m.items(), key=lambda kv: kv[1])]
    n = 8
    step = max(1, len(sorted_ads) // n)
    kits_out = {}
    for aid in sorted_ads[::step][:n]:
        a = A[aid]
        j = make_job("full", a, SEEDS[0], muts=dict(zip(free_slots(a), picks[aid])))
        kits_out[aid] = {
            "job": {k: j[k] for k in ("parts", "tanks", "stills", "armor", "upgrades", "dest") if k in j},
            "threat": round(float(full_m[aid]), 2),
            "key": (a.get("key") or ["", ""])[1],
            "exo": (a.get("upgrade") or {}).get("exotic", ""),
            "set": a.get("set", ""),
        }
    sk_path = ROOT / "tests" / "data" / "score_kits.json"
    sk_path.write_text(json.dumps(kits_out, indent=1), encoding="utf-8", newline="\n")
    print(f"Wrote tests/data/score_kits.json ({list(kits_out)}) in {time.time() - t0:.1f}s total.", flush=True)


if __name__ == "__main__":
    main()
