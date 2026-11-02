"""Turns balance-lab results into numbers you can tune with.

Metric: the threat level a bot-played build survives to (elapsed / 30 s).
Mutant pools grow ~12-24% per threat level, so threat is a log scale of
power. The calibration runs (a pure damage multiplier on the reference
build) convert a threat gain into an "equivalent damage multiplier":
    mult = exp(delta_threat / slope)

Every test shares seeds with its baseline, so differences are paired
(same spawn sequence) and the noise mostly cancels.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
import pandas as pd
from scipy import stats

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results"
HOME = {"fuel_lard": "outskirts", "fuel_napalm": "sewer_delta", "fuel_thermite": "rust_flats",
        "fuel_ion": "glow_crater", "fuel_hooch": "outskirts"}
# Tuning bands. Two checks, both in equivalent damage (x):
#  1. against its peers: no more than 1.25x above / 0.8x below its category's median;
#  2. against a budget: what one effect of that rarity should be worth on the reference
#     build. These budgets are the design targets - edit them as the game's intent changes.
BAND_STRONG = 1.25
BAND_WEAK = 0.80
ALPHA = 0.05
BUDGET = {
    "affix": (1.05, 1.20),              # per Malevolent average roll
    "affix (3 tanks)": (1.05, 1.20),
    "behavior": (1.25, 2.0),            # a rare roll (30% on Mutated+ parts)
    "behavior (3 tanks)": (1.25, 2.0),
    "behavior combo": (1.5, 3.0),
    "set 2pc": (1.10, 1.40),
    "set 3pc": (1.25, 1.80),
    "set 4pc": (1.60, 3.00),            # "huge": usually a fuel transformation
    "nozzle": (0.85, 1.25),             # sidegrades of the Fan Spreader
    "attach": (1.05, 1.40),             # two still sub-slots at level 3
    "part": (0.0, 99.0),                # part swaps are reported, not flagged (tiers differ on purpose)
}


def load_isolation(path=RESULTS / "isolate.csv") -> pd.DataFrame:
    df = pd.read_csv(path)
    if path == RESULTS / "isolate.csv":
        for extra in ("multi.csv", "parts.csv"):
            if (RESULTS / extra).exists():
                df = pd.concat([df, pd.read_csv(RESULTS / extra)], ignore_index=True)
    df["test"] = df["id"].str.split("#").str[0]
    return df


def _ctx_of(test: str, dest: str) -> str:
    parts = test.split("|")
    return f"{parts[-1]}|{dest}"


def calibrate(df: pd.DataFrame) -> dict:
    """Pooled slope (threat per e-fold of damage) from the calibration runs."""
    base = df[df["kind"] == "base"].groupby(["fuel", "dest"])["threat"].mean()
    xs, ys, per = [], [], {}
    for (fuel, mult), g in df[df["kind"] == "calib"].groupby(["fuel", "mult"]):
        b = base[(fuel, HOME[fuel])]
        d = g["threat"].mean() - b
        xs.append(math.log(mult))
        ys.append(d)
        per.setdefault(fuel, []).append((mult, d))
    xs, ys = np.array(xs), np.array(ys)
    slope = float((xs * ys).sum() / (xs * xs).sum())          # through the origin
    # the lard curve, made monotone, for converting big gains (response bends at high multipliers)
    curve = sorted([(0.0, 0.0)] + [(d, math.log(m)) for m, d in per.get("fuel_lard", [])])
    mono, best = [], -1e9
    for d, lm in curve:
        if d > best:
            mono.append((d, lm))
            best = d
    return {"slope": slope, "points": per, "threat_per_doubling": slope * math.log(2), "curve": mono}


def to_mult(delta: float, cal: dict, per: float = 1.0) -> float:
    """Equivalent damage multiplier of a threat gain. The calibration is close to
    linear in log-damage all the way to x16 (x16 measured +11.6 threat, the fit
    says +11.5), so one pooled slope converts every gain."""
    return math.exp(delta / per / cal["slope"])


def paired(df: pd.DataFrame, test: str, base_test: str) -> dict:
    a = df[df["test"] == test].set_index("seed")["threat"]
    b = df[df["test"] == base_test].set_index("seed")["threat"]
    common = a.index.intersection(b.index)
    d = (a[common] - b[common]).values
    n = len(d)
    mean = float(d.mean()) if n else float("nan")
    se = float(d.std(ddof=1) / math.sqrt(n)) if n > 1 else float("nan")
    p = float(stats.ttest_1samp(d, 0.0).pvalue) if n > 1 and d.std() > 0 else (1.0 if n else float("nan"))
    return {"delta": mean, "se": se, "p": p, "n": n, "threat": float(a.mean()), "base": float(b.mean())}


def effect_table(df: pd.DataFrame, cal: dict) -> pd.DataFrame:
    """One row per isolation test with its paired gain over the matching baseline."""
    rows = []
    slope = cal["slope"]
    first = df.groupby("test").first()
    for test, r in first.iterrows():
        kind = r["kind"]
        if kind in ("base", "calib", "mbase"):
            continue
        fuel = r["fuel"]
        dest = r["dest"]
        base_test = f"mbase|multi|{dest}" if kind.startswith("m") else f"base|{fuel}|{dest}"
        if base_test not in first.index:
            continue
        st = paired(df, test, base_test)
        per = 3.0 if kind in ("affix", "maffix") else 1.0          # affix tests stack three rolls
        rows.append({
            "test": test, "kind": kind, "effect": r.get("effect", ""), "fuel": fuel, "dest": dest,
            "threat": st["threat"], "base": st["base"], "delta": st["delta"], "se": st["se"], "p": st["p"], "n": st["n"],
            "mult": to_mult(st["delta"], cal), "mult_per_roll": to_mult(st["delta"], cal, per),
            "value": r.get("value", float("nan")),
        })
    return pd.DataFrame(rows)


def flag(et: pd.DataFrame) -> pd.DataFrame:
    """Compares every effect with the median of its category and marks the
    ones outside the band (only when the difference is statistically real)."""
    et = et.copy()
    key = np.where(et["kind"].isin(["affix", "maffix"]), "mult_per_roll", "mult")
    et["score"] = [r[k] for (_, r), k in zip(et.iterrows(), key)]
    et["category"] = et["kind"].replace({"behavior2": "behavior combo", "behavior4": "behavior combo",
                                         "maffix": "affix (3 tanks)", "mbehavior": "behavior (3 tanks)"})
    et.loc[et["kind"] == "set", "category"] = "set " + et.loc[et["kind"] == "set", "test"].str.extract(r"(\d)\|")[0] + "pc"
    et["budget_lo"] = et["category"].map(lambda c: BUDGET.get(c, (0, 99))[0])
    et["budget_hi"] = et["category"].map(lambda c: BUDGET.get(c, (0, 99))[1])
    # peers: the category median, unless the median itself is off budget (then the budget's middle)
    med = et.groupby("category")["score"].median()

    def peer_ref(c):
        lo, hi = BUDGET.get(c, (0, 99))
        m = med[c]
        return m if lo <= m <= hi else math.sqrt(lo * hi)
    et["vs_median"] = et["score"] / et["category"].map(peer_ref)
    sig = et["p"] < ALPHA
    above = et["score"] > et["budget_hi"]
    below = et["score"] < et["budget_lo"]
    et["flag"] = ""
    et.loc[sig & (above | ((et["vs_median"] >= BAND_STRONG) & ~below)), "flag"] = "STRONG"
    et.loc[(below | (sig & (et["vs_median"] <= BAND_WEAK))) & ~above, "flag"] = "WEAK"
    et.loc[(et["kind"] != "nozzle") & (et["delta"].abs() < 1e-9), "flag"] = "NO EFFECT"
    return et


def baseline_matrix(df: pd.DataFrame) -> pd.DataFrame:
    b = df[df["kind"] == "base"]
    return b.pivot_table(index="fuel", columns="dest", values="threat", aggfunc="mean")


def suggest(et: pd.DataFrame, cal: dict, content: dict) -> list[dict]:
    """A first guess at a new value for every flagged effect: scale its
    magnitude so its gain lands on the category median (gains are roughly
    linear in log-damage for small changes). Verify with an override run."""
    out = []
    for _, r in et[et["flag"].isin(["STRONG", "WEAK"])].iterrows():
        lo, hi = r["budget_lo"], r["budget_hi"]
        target = math.sqrt(lo * hi) if (r["score"] > hi or r["score"] < lo) else r["score"] / r["vs_median"]
        if r["kind"] in ("affix", "maffix"):
            aid = r["effect"]
            ad = content["affixes"][aid]
            have = math.log(r["score"]) if r["score"] > 0 else 0.0
            want = math.log(target)
            k = want / have if have > 1e-6 else float("nan")
            out.append({"test": r["test"], "what": f"affix {aid} roll range", "now": f"{ad['min']} .. {ad['max']}",
                        "suggest": f"{round(ad['min'] * k, 3)} .. {round(ad['max'] * k, 3)}", "scale": round(k, 2)})
        else:
            out.append({"test": r["test"], "what": f"{r['kind']} {r['effect']}", "now": f"x{r['score']:.2f}",
                        "suggest": f"aim for x{target:.2f} (x{target / r['score']:.2f} of current power)",
                        "scale": round(target / r["score"], 2)})
    return out


def load_content() -> dict:
    p = HERE / "work" / "content.json"
    return json.loads(p.read_text())


# ======================================================================= random builds
def load_samples() -> tuple[pd.DataFrame, dict]:
    df = pd.read_csv(RESULTS / "sample.csv")
    df["build"] = df["id"].str.split("#").str[0]
    builds = json.loads((RESULTS / "sample_builds.json").read_text())
    vpath = RESULTS / "verify.csv"
    if vpath.exists():
        v = pd.read_csv(vpath)
        v["build"] = v["id"].str.split("#").str[0]
        df = pd.concat([df, v], ignore_index=True)
    return df, builds


def build_features(builds: dict, content: dict) -> pd.DataFrame:
    """One row per random build: what it is made of, in terms a regression can use."""
    rows = []
    aff = content["affixes"]
    for bid, e in builds.items():
        b = e["build"]
        fuels = [t[0] for t in b["tanks"]]
        f = {"build": bid, "dest": e["dest"], "n_tanks": len(fuels)}
        for fu in ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch"]:
            f["has_" + fu.replace("fuel_", "")] = int(fu in fuels)
        for aid in aff:
            f["aff_" + aid] = 0.0
        behs = set()
        quality = []
        for slot, spec in b["parts"].items():
            quality.append(spec[1])
            for a in spec[2]:
                ad = aff[a[0]]
                if ad.get("fuel") and ad["fuel"] not in fuels:
                    continue                                 # a fuel-specific roll for a fuel not mounted
                f["aff_" + a[0]] += float(a[1])
            if spec[3]:
                behs.add(spec[3])
        for bid2 in content["behaviors"]:
            f["beh_" + bid2] = int(bid2 in behs)
        f["n_behaviors"] = len(behs)
        f["quality_avg"] = float(np.mean(quality))
        sid, n = e["tags"]["set"], int(e["tags"]["set_n"])
        for s in content["sets"]:
            for tier in (2, 3, 4):
                f[f"set_{s}{tier}"] = int(sid == s and n >= tier)
        f["set"] = sid
        f["set_n"] = n
        f["nozzle"] = b["parts"]["nozzle"][0]
        f["line"] = b["parts"]["line"][0]
        rows.append(f)
    return pd.DataFrame(rows)


def sample_summary(df: pd.DataFrame) -> pd.DataFrame:
    g = df.groupby("build").agg(threat=("threat", "mean"), sd=("threat", "std"), n=("threat", "size"),
                                capped=("end", lambda x: int((x == "cap").sum())), peak_dps=("peak_dps", "first"),
                                flow=("flow", "first"), cone=("cone", "first"), range=("range", "first"),
                                fuels=("fuels", "first"), sets=("sets", "first"), behaviors=("behaviors", "first"),
                                dest=("dest", "first"))
    return g.reset_index()


def regress(summary: pd.DataFrame, feats: pd.DataFrame) -> tuple[pd.DataFrame, pd.DataFrame, float]:
    """Ordinary least squares: threat ~ raw firepower + destination + fuels + every effect.
    The coefficients say what each effect is worth inside full builds; the
    residuals point at builds that beat what their parts should add up to."""
    d = summary.merge(feats, on=["build", "dest"])
    d["log_dps"] = np.log(d["peak_dps"].clip(lower=1))
    d["log_range"] = np.log(d["range"].clip(lower=1))
    d["log_cone"] = np.log(d["cone"].clip(lower=1))
    X = pd.get_dummies(d[["dest"]], drop_first=True).astype(float)
    cols = ["log_dps", "log_range", "log_cone", "n_tanks", "quality_avg"]
    cols += [c for c in d.columns if c.startswith(("has_", "beh_", "set_")) and d[c].std() > 0]
    cols += [c for c in d.columns if c.startswith("aff_") and d[c].std() > 0]
    X = pd.concat([X, d[cols].astype(float)], axis=1)
    X.insert(0, "const", 1.0)
    y = d["threat"].values
    beta, *_ = np.linalg.lstsq(X.values, y, rcond=None)
    pred = X.values @ beta
    resid = y - pred
    dof = max(1, len(y) - X.shape[1])
    s2 = float((resid ** 2).sum() / dof)
    cov = s2 * np.linalg.pinv(X.values.T @ X.values)
    se = np.sqrt(np.diag(cov))
    coef = pd.DataFrame({"feature": X.columns, "coef": beta, "se": se})
    coef["t"] = coef["coef"] / coef["se"]
    d["pred"] = pred
    d["resid"] = resid
    r2 = 1.0 - float((resid ** 2).sum() / ((y - y.mean()) ** 2).sum())
    return coef, d, r2


# ======================================================================= careers
DEATH_TRIGGERED = ("spread", "toxic", "volatile")


def career_summary(c: pd.DataFrame, milestones=(10, 15, 20, 25, 30)) -> pd.DataFrame:
    """Per strategy (mean over seeds): game hours to reach each threat milestone,
    the best threat at the end, deaths, and when a death-triggered behavior was first equipped."""
    rows = []
    for (strat, seed), g in c.groupby(["strategy", "seed"]):
        g = g.sort_values("run")
        r = {"strategy": strat, "seed": seed, "runs": int(g["run"].max()), "hours": float(g["hours"].max()),
             "best": int(g["best_threat"].max()), "deaths": int((g["end"] == "dead").sum()),
             "cash_end": int(g["cash"].iloc[-1]), "sales": int(g["sales_cash"].iloc[-1])}
        for m in milestones:
            hit = g[g["best_threat"] >= m]
            r[f"h{m}"] = float(hit["hours"].iloc[0]) if len(hit) else float("nan")
        beh = g["behaviors"].fillna("")
        dt = g[beh.apply(lambda s: any(b in s.split("|") for b in DEATH_TRIGGERED))]
        r["first_death_trigger_run"] = int(dt["run"].iloc[0]) if len(dt) else None
        r["fuels_end"] = g["fuels"].iloc[-1]
        r["sets_end"] = g["sets"].iloc[-1]
        rows.append(r)
    return pd.DataFrame(rows)
