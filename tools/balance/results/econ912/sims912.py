"""Economy analysis of the full-spend career sims (dev/progression_lab.gd spend=full econ=...).

    python3 sims.py <careers dir> <out.json>

Per career: stocks after every run, the ledger (cumulative earned/spent by source and sink) and
the Smokehouse sinks still left. Summaries at play-hour marks and over the late game.
"""
import json
import sys
from collections import defaultdict
from pathlib import Path

RES = ["cash", "scrap", "bits", "chem", "shards", "mutagen", "favor", "exo", "ing", "flux", "cuts"]
EXO = ["exo_tallow", "exo_amber", "exo_slag", "exo_crystal", "exo_copper", "exo_isotope", "exo_crackling"]
MARKS = [1, 2, 3, 4, 6, 8, 10, 12]


def load(path):
    rows = [json.loads(l) for l in open(path) if l.strip()]
    return rows


def stock(r, res):
    if res == "cash":
        return r["cash"]
    if res in ("scrap", "bits", "chem"):
        return r["mats"][res]
    if res in ("shards", "mutagen", "flux"):
        return r.get(res, 0)
    if res == "cuts":
        return sum(r["meat"])
    if res == "favor":
        return sum(r["favor"].values())
    if res == "exo":
        return sum(r["exo"].values())
    if res == "ing":
        return sum(r["ing"].values())
    if res in EXO:
        return r["exo"].get(res, 0)
    return 0


def ledger_tot(r, res):
    """earned, spent, capped, in{}, out{} from the cumulative ledger (exo and ing summed)."""
    keys = [res]
    if res == "exo":
        keys = EXO
    if res == "ing":
        keys = [k for k in r["ledger"] if k not in RES and k not in EXO and k != "favor" and k != "cuts" and k != "flux"]
    e = s = c = 0.0
    din = defaultdict(float)
    dout = defaultdict(float)
    for k in keys:
        L = r["ledger"].get(k)
        if not L:
            continue
        for t, v in L["in"].items():
            e += v
            din[t] += v
        for t, v in L["out"].items():
            s += v
            dout[t] += v
        c += L.get("capped", 0.0)
    return e, s, c, dict(din), dict(dout)


def at_mark(rows, h):
    best = None
    for r in rows:
        if r["ph"] <= h + 1e-9:
            best = r
    return best


def main(d, out):
    careers = {}
    for p in sorted(Path(d).glob("c_*.jsonl")):
        rows = load(p)
        if rows:
            careers[p.stem[2:]] = rows
    res_out = {"careers": {}, "marks": {}, "late": {}}
    for name, rows in careers.items():
        last = rows[-1]
        c = {"runs": last["run"], "play_h": last["ph"], "best": last["best"], "series": [], "contracts": last.get("contracts", 0),
             "farm": last.get("farm", False), "chef": {k: last.get("chef", {}).get(k) for k in ("brews", "sauced", "moves", "fed", "contracts_done", "paid")}, "bot": last.get("bot", {})}
        for r in rows:
            pt = {"run": r["run"], "ph": r["ph"], "best": r["best"], "meat": r["meat"], "left_cash": r["left"].get("cash", 0.0),
                  "maxed": r["maxed"], "q": r["q"], "tier": r["tier"], "crew": r["crew"], "exotics": r["exotics"], "stash": r["stash"]}
            for res in RES:
                e, s, cap, _, _ = ledger_tot(r, res)
                pt[res] = stock(r, res)
                pt[res + "_earned"] = e
                pt[res + "_spent"] = s
                pt[res + "_capped"] = cap
            c["series"].append(pt)
        c["final"] = {}
        for res in RES:
            e, s, cap, din, dout = ledger_tot(last, res)
            c["final"][res] = {"now": stock(last, res), "earned": e, "spent": s, "capped": cap, "in": din, "out": dout}
        c["left"] = last["left"]
        c["up"] = last["up"]
        res_out["careers"][name] = c
    # marks: mean over careers that reached the mark
    for h in MARKS:
        agg = defaultdict(list)
        for name, rows in careers.items():
            if rows[-1]["ph"] < h - 0.25:
                continue
            r = at_mark(rows, h)
            if r is None:
                continue
            agg["best"].append(r["best"])
            agg["left_cash"].append(r["left"].get("cash", 0.0))
            agg["maxed"].append(r["maxed"])
            agg["meat_counter"].append(r["meat"][3])
            agg["meat_sauced"].append(r["meat"][1])
            agg["meat_raw"].append(r["meat"][0])
            for res in RES:
                e, s, cap, _, _ = ledger_tot(r, res)
                agg[res].append(stock(r, res))
                agg[res + "_earned"].append(e)
                agg[res + "_spent"].append(s)
        res_out["marks"][h] = {k: (sum(v) / len(v) if v else None) for k, v in agg.items()}
        res_out["marks"][h]["n"] = len(agg["best"])
    # late game: per play-hour rates over each career's last 3 play hours
    for name, rows in careers.items():
        last = rows[-1]
        t0 = last["ph"] - 3.0
        first = rows[0]
        for r in rows:
            if r["ph"] >= t0:
                first = r
                break
        span = max(0.1, last["ph"] - first["ph"])
        lr = {"span_h": span, "from_h": first["ph"], "to_h": last["ph"]}
        for res in RES:
            e1, s1, _, _, _ = ledger_tot(last, res)
            e0, s0, _, _, _ = ledger_tot(first, res)
            lr[res] = {"earn_per_h": (e1 - e0) / span, "spend_per_h": (s1 - s0) / span,
                       "stock_per_h": (stock(last, res) - stock(first, res)) / span}
        res_out["late"][name] = lr
    json.dump(res_out, open(out, "w"), indent=1)
    # print a quick view
    print("careers:", {k: (v["runs"], round(v["play_h"], 1), v["best"]) for k, v in res_out["careers"].items()})
    for h, m in res_out["marks"].items():
        if m["n"]:
            print(f"h{h} n={m['n']} best={m['best']:.1f} maxed={m['maxed']:.1f} left◆={m['left_cash']:,.0f} counter={m['meat_counter']:.0f} sauced={m['meat_sauced']:.0f}")
            print("   " + "  ".join(f"{res}:{m[res]:,.0f}/{m[res+'_earned']:,.0f}e/{m[res+'_spent']:,.0f}s" for res in RES))
    for name, lr in res_out["late"].items():
        print(name, f"late {lr['from_h']:.1f}-{lr['to_h']:.1f}h:", "  ".join(f"{res} +{lr[res]['earn_per_h']:,.0f}/-{lr[res]['spend_per_h']:,.0f}" for res in RES))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
