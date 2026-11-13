"""v0.9.41: the Showroom's builds, from scratch. A build is five pieces of one set, a keystone and an exotic.
For every set the lab tries each fuel, then each keystone its style feeds, then that fuel's exotics, and keeps
the two best builds with different first fuels.
    python3 tools/showroom/build_search.py stage1|stage2|stage3|final NUMBERS.json
    python3 tools/showroom/build_search.py pick       (writes tools/showroom/builds0941.json)
"""
from __future__ import annotations
import json
import sys
from pathlib import Path
import pandas as pd
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
OUT = Path(__file__).resolve().parent
RES = OUT / "results0941"
RES.mkdir(exist_ok=True)
SLOTS = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
KEEP = {"line": 3, "nozzle": 3, "chassis": 3, "pump": 2, "igniter": 3, "filter": 2, "shroud": 1}
WORD = {"fuel_lard": "lard", "fuel_napalm": "napalm", "fuel_thermite": "thermite", "fuel_ion": "ion", "fuel_hooch": "hooch", "fuel_rad": "rad", "fuel_fryer": "fryer"}
FUELS = list(WORD)
RULES = {"EXO_BONUS": 0.0, "SET_FIVE": 5}
AFF = ["potent", "recycling", "sticky"]
CAP = 1500.0
# the sets outside the styles take the style their bonuses lean on
STYLE_OF = {"freezer": "Miser", "hot_plate": "Furnace", "last_call": "Juggler", "nutcracker": "Lancer", "oven_mitts": "Brawler", "potluck": "Juggler",
            "test_kitchen": "Juggler", "whole_hog": "Brawler"}
FALLBACK = {"chassis": "saddle", "nozzle": "bloom", "igniter": "smoulder"}
PARTNER = {"armor": ["fuel_thermite", "fuel_hooch"], "shield": ["fuel_ion", "fuel_hooch"], "health": ["fuel_lard", "fuel_fryer"],
           "balanced": ["fuel_hooch", "fuel_thermite"]}


def C() -> dict:
    return B.content()


def style_of(sid: str) -> str:
    return C()["sets"][sid].get("build") or STYLE_OF[sid]


def lanes_of(style: str) -> dict:
    out = {}
    for slot in SLOTS:
        cands = sorted([(v["order"], k) for k, v in C()["archetypes"].items() if v["slot"] == slot and style in v["feeds"]])
        out[slot] = cands[0][1] if cands else FALLBACK[slot]
    return out


def keys_of(style: str) -> list:
    out = [(v["slot"], k) for k, v in C()["keystones"].items() if style in v["feeds"]]
    return out or [(C()["keystones"][k]["slot"], k) for k in ("can_opener", "double_distill", "flashpoint")]


def dest_of(sid: str) -> str:
    return C()["sets"][sid].get("dest") or "junk_bazaar"


def fuels_for(sid: str, f0: str) -> list:
    theme = C()["destinations"][dest_of(sid)]["theme"]
    partner = [f for f in PARTNER[theme] if f != f0][0]
    out = [f0, partner]
    if style_of(sid) == "Juggler":
        third = [f for f in ["fuel_thermite", "fuel_ion", "fuel_lard", "fuel_napalm"] if f not in out][0]
        out.append(third)
    return out


def spec(sid: str, f0: str, key: tuple | None, exo: tuple | None) -> dict:
    """exo: (xid, slot)."""
    st = style_of(sid)
    return {"set": sid, "arch": st, "lanes": lanes_of(st), "key": list(key) if key else None, "fuels": fuels_for(sid, f0), "aff": AFF,
            "mod": "bulk", "dest": dest_of(sid), "exo": list(exo) if exo else None}


def kit(sp: dict, tier=5, no_exo=False) -> dict:
    swap = {}
    if sp.get("exo") and not no_exo:
        swap[sp["exo"][1]] = sp["exo"][0]
    k = B.build_kit(sp, quality=4, tier=tier, swap=swap)
    if sp.get("exo"):
        slot = sp["exo"][1]
        if no_exo:                      # the seventh slot holds a plain part of the build's lane
            k["parts"][slot] = B.item(f"{slot}_{sp['lanes'][slot]}_t{tier}", 4, k["parts"][slot][2], "")
        else:
            k["parts"][slot] = list(k["parts"][slot][:4]) + [{"lane": sp["lanes"][slot], "tier": 5}]
    else:                               # no exotic picked yet: leave one non-key slot plain so five set pieces are worn
        free = [s for s in SLOTS if not sp.get("key") or s != sp["key"][0]][-1]
        k["parts"][free] = B.item(f"{free}_{sp['lanes'][free]}_t{tier}", 4, k["parts"][free][2], "")
    return k


def overrides(sp: dict, numbers: dict) -> dict:
    ov = {"rules": dict(RULES)}
    if sp.get("exo"):
        xid = sp["exo"][0]
        w, slot = xid.split("_")[1], xid.split("_")[2]
        ov["exotics"] = {xid: {"stats": {}, "mechanics": numbers[w][SLOTS.index(slot)]}}
        if xid == "exo_napalm_igniter_3":
            ov["exotics"][xid]["transform"] = {"name": "Plague Napalm", "color": "a8c84a", "heat_mult": 1.0}
    return ov


def run_specs(tag: str, specs: list, numbers: dict, seeds=(601,), tier=5, no_exo=False) -> pd.DataFrame:
    L.FPS = "30"
    jobs = []
    for name, sp in specs:
        for s in seeds:
            j = job(f"{tag}_{name}_{s}", kit(sp, tier, no_exo), s, dest=sp["dest"], cap=CAP, start_threat=B.START_THREAT, upgrades={"workbench": 8},
                    tags={"name": name})
            j["overrides"] = overrides(sp if not no_exo else dict(sp, exo=None), numbers)
            jobs.append(j)
    print(f"{tag}: {len(jobs)} runs")
    rows = run_jobs(jobs, f"sr0941_{tag}", quiet=True)
    save_rows(rows, RES / f"{tag}_runs.csv")
    d = pd.DataFrame([{"name": r["id"][len(tag) + 1:].rsplit("_", 1)[0], "threat": float(r["threat"])} for r in rows])
    return d.groupby("name")["threat"].mean()


def stage1(numbers: dict) -> None:
    specs = []
    for sid in C()["sets"]:
        k = keys_of(style_of(sid))[0]
        for f0 in FUELS:
            specs.append((f"{sid}|{f0}", spec(sid, f0, k, None)))
    g = run_specs("s1", specs, numbers)
    g.to_csv(RES / "s1.csv")
    print(g.round(1).to_string())


def top_fuels(n=3) -> dict:
    g = pd.read_csv(RES / "s1.csv").set_index("name")["threat"]
    out = {}
    for sid in C()["sets"]:
        rows = sorted([(v, k.split("|")[1]) for k, v in g.items() if k.split("|")[0] == sid], reverse=True)
        out[sid] = [f for _, f in rows[:n]]
    return out


def stage2(numbers: dict) -> None:
    specs = []
    for sid, fuels in top_fuels().items():
        for f0 in fuels:
            for k in keys_of(style_of(sid)):
                specs.append((f"{sid}|{f0}|{k[1]}", spec(sid, f0, k, None)))
    g = run_specs("s2", specs, numbers)
    g.to_csv(RES / "s2.csv")
    print(g.round(1).to_string())


def best_keys() -> dict:
    g = pd.read_csv(RES / "s2.csv").set_index("name")["threat"]
    out = {}
    for name, v in g.items():
        sid, f0, kid = name.split("|")
        if (sid, f0) not in out or v > out[(sid, f0)][0]:
            out[(sid, f0)] = (v, kid)
    return out


def stage3(numbers: dict) -> None:
    worth = pd.read_csv(ROOT / "tools/balance/results/exosize_final_report.csv").set_index("xid")["mean"]
    specs = []
    for (sid, f0), (_, kid) in best_keys().items():
        kslot = C()["keystones"][kid]["slot"]
        w = WORD[f0]
        cands = sorted([(float(worth.get(f"exo_{w}_{s}_{KEEP[s]}", 0.0)), s) for s in SLOTS if s != kslot], reverse=True)[:3]
        for _, s in cands:
            xid = f"exo_{w}_{s}_{KEEP[s]}"
            specs.append((f"{sid}|{f0}|{kid}|{xid}", spec(sid, f0, (kslot, kid), (xid, s))))
    g = run_specs("s3", specs, numbers)
    g.to_csv(RES / "s3.csv")
    print(g.round(1).to_string())


def pick() -> list:
    g = pd.read_csv(RES / "s3.csv").set_index("name")["threat"]
    best = {}
    for name, v in g.items():
        sid, f0, kid, xid = name.split("|")
        if (sid, f0) not in best or v > best[(sid, f0)][0]:
            best[(sid, f0)] = (v, kid, xid)
    out = []
    used_exo = {}
    for sid in C()["sets"]:
        rows = sorted([(v, f0, kid, xid) for (s, f0), (v, kid, xid) in best.items() if s == sid], reverse=True)
        taken = []
        for v, f0, kid, xid in rows:
            if len(taken) == 2:
                break
            taken.append((f0, kid, xid))
        for f0, kid, xid in taken:
            kslot = C()["keystones"][kid]["slot"]
            sp = spec(sid, f0, (kslot, kid), (xid, xid.split("_")[2]))
            sp["id"] = f"{sid}_{WORD[f0]}"
            out.append(sp)
    json.dump(out, open(OUT / "builds0941.json", "w"), indent=1)
    print(len(out), "builds")
    return out


def final(numbers: dict) -> None:
    builds = json.load(open(OUT / "builds0941.json"))
    specs = [(b["id"], b) for b in builds]
    t5 = run_specs("f5", specs, numbers, seeds=(601, 602), tier=5)
    t4 = run_specs("f4", specs, numbers, seeds=(601, 602), tier=4)
    nx = run_specs("fx", specs, numbers, seeds=(601, 602), tier=5, no_exo=True)
    for b in builds:
        b["lab5"] = round(float(t5[b["id"]]), 1)
        b["lab"] = round(float(t4[b["id"]]), 1)
        b["exo_gain"] = round(float(t5[b["id"]] - nx[b["id"]]), 1)
    json.dump(builds, open(OUT / "builds0941.json", "w"), indent=1)
    print(pd.DataFrame(builds)[["id", "lab", "lab5", "exo_gain"]].to_string())


def final42(numbers: dict, seeds=(601, 602, 603)) -> None:
    """v0.9.42: the Showroom's builds measured again under the balance pass, and what each part of a build is
    worth: every build whole at T5 and T4, and at T5 without its exotic, its keystone, its set, its affixes."""
    L.FPS = "30"
    builds = json.load(open(OUT / "builds0941.json"))
    jobs = []
    for b in builds:
        for v in ("t5", "t4", "noexo", "nokey", "noset", "noaff"):
            sp = dict(b)
            if v == "noset":
                sp["set"] = None
            if v == "noaff":
                sp["aff"] = []
            k = kit(sp, 4 if v == "t4" else 5, v == "noexo")
            if v == "nokey" and b.get("key"):
                slot = b["key"][0]
                k["parts"][slot] = B.item(f"{slot}_{b['lanes'][slot]}_t5", 4, k["parts"][slot][2], "")
            for s_ in seeds:
                j = job(f"g42_{b['id']}__{v}_{s_}", k, s_, dest=b["dest"], cap=CAP, start_threat=B.START_THREAT, upgrades={"workbench": 8},
                        tags={"build": b["id"], "variant": v, "s": s_})
                j["overrides"] = overrides(b if v != "noexo" else dict(b, exo=None), numbers)
                jobs.append(j)
    print(f"final42: {len(jobs)} runs", flush=True)
    rows = run_jobs(jobs, "sr0942_final", quiet=True)
    save_rows(rows, RES / "final42_runs.csv")
    report42()


def report42() -> None:
    d = pd.read_csv(RES / "final42_runs.csv").drop_duplicates("id", keep="last")
    g = d.groupby(["build", "variant"])["threat"].mean().unstack()
    builds = json.load(open(OUT / "builds0941.json"))
    for b in builds:
        r = g.loc[b["id"]]
        b["lab5"] = round(float(r["t5"]), 1)
        b["lab"] = round(float(r["t4"]), 1)
        b["exo_gain"] = round(float(r["t5"] - r["noexo"]), 1)
        b["parts"] = {"exotic": round(float(r["t5"] - r["noexo"]), 2), "keystone": round(float(r["t5"] - r["nokey"]), 2),
                      "set": round(float(r["t5"] - r["noset"]), 2), "affixes": round(float(r["t5"] - r["noaff"]), 2)}
    json.dump(builds, open(OUT / "builds0942.json", "w"), indent=1)
    t = pd.DataFrame([dict(id=b["id"], lab=b["lab"], lab5=b["lab5"], **b["parts"]) for b in builds])
    with pd.option_context("display.width", 200, "display.max_rows", 100):
        print(t.to_string())
    m = t[["exotic", "keystone", "set", "affixes"]].mean()
    print("means:", m.round(2).to_dict(), "shares:", (m / m.sum() * 100).round(0).to_dict())
    print("T4 mean %.1f, T5 mean %.1f" % (t["lab"].mean(), t["lab5"].mean()))


if __name__ == "__main__":
    nums = json.loads(Path(sys.argv[2]).read_text()) if len(sys.argv) > 2 else {}
    if sys.argv[1] == "final42":
        final42(nums)
        sys.exit(0)
    if sys.argv[1] == "report42":
        report42()
        sys.exit(0)
    if sys.argv[1] != "diversify":
        {"stage1": stage1, "stage2": stage2, "stage3": stage3, "final": final}.get(sys.argv[1], lambda n: pick())(nums)


def diversify(numbers: dict, want=(("fuel_rad", 4), ("fuel_fryer", 4), ("fuel_hooch", 5), ("fuel_lard", 5))) -> None:
    """Every fuel leads at least a few builds: the weakest build of an over-served fuel gives its place (same set)
    to the best build of an under-served one."""
    builds = json.load(open(OUT / "builds0941.json"))
    s1 = pd.read_csv(RES / "s1.csv").set_index("name")["threat"]
    worth = pd.read_csv(ROOT / "tools/balance/results/exosize_final_report.csv").set_index("xid")["mean"]
    from collections import Counter
    swaps = []
    for fuel, n in want:
        cnt = Counter(b["fuels"][0] for b in builds)
        need = n - cnt[fuel]
        if need <= 0:
            continue
        over = [f for f, c in cnt.most_common() if c > 5]
        cands = []
        for sid in C()["sets"]:
            mine = [b for b in builds if b["set"] == sid]
            if any(b["fuels"][0] == fuel for b in mine):
                continue
            loser = sorted([b for b in mine if b["fuels"][0] in over and not b.get("fixed")], key=lambda b: b.get("lab5", 0.0))
            if loser:
                cands.append((float(s1.get(f"{sid}|{fuel}", 0.0)), sid, loser[0]["id"]))
        for _, sid, lid in sorted(cands, reverse=True)[:need]:
            swaps.append((sid, fuel, lid))
            for b in builds:
                if b["id"] == lid:
                    b["fuels"] = [fuel] + b["fuels"][1:]      # (placeholder so the counts move on)
                    b["fixed"] = True
    print("swaps:", swaps)
    # keystone, then exotic, for each new (set, fuel)
    specs = []
    for sid, fuel, _ in swaps:
        for k in keys_of(style_of(sid)):
            specs.append((f"{sid}|{fuel}|{k[1]}", spec(sid, fuel, k, None)))
    g2 = run_specs("d2", specs, numbers)
    specs = []
    bestk = {}
    for name, v in g2.items():
        sid, fuel, kid = name.split("|")
        if (sid, fuel) not in bestk or v > bestk[(sid, fuel)][0]:
            bestk[(sid, fuel)] = (v, kid)
    for (sid, fuel), (_, kid) in bestk.items():
        kslot = C()["keystones"][kid]["slot"]
        w = WORD[fuel]
        for _, s in sorted([(float(worth.get(f"exo_{w}_{s}_{KEEP[s]}", 0.0)), s) for s in SLOTS if s != kslot], reverse=True)[:3]:
            xid = f"exo_{w}_{s}_{KEEP[s]}"
            specs.append((f"{sid}|{fuel}|{kid}|{xid}", spec(sid, fuel, (kslot, kid), (xid, s))))
    g3 = run_specs("d3", specs, numbers)
    best = {}
    for name, v in g3.items():
        sid, fuel, kid, xid = name.split("|")
        if (sid, fuel) not in best or v > best[(sid, fuel)][0]:
            best[(sid, fuel)] = (v, kid, xid)
    new = []
    for sid, fuel, lid in swaps:
        _, kid, xid = best[(sid, fuel)]
        sp = spec(sid, fuel, (C()["keystones"][kid]["slot"], kid), (xid, xid.split("_")[2]))
        sp["id"] = f"{sid}_{WORD[fuel]}"
        new.append((lid, sp))
    specs = [(sp["id"], sp) for _, sp in new]
    t5 = run_specs("df5", specs, numbers, seeds=(601, 602), tier=5)
    t4 = run_specs("df4", specs, numbers, seeds=(601, 602), tier=4)
    nx = run_specs("dfx", specs, numbers, seeds=(601, 602), tier=5, no_exo=True)
    for lid, sp in new:
        sp["lab5"] = round(float(t5[sp["id"]]), 1)
        sp["lab"] = round(float(t4[sp["id"]]), 1)
        sp["exo_gain"] = round(float(t5[sp["id"]] - nx[sp["id"]]), 1)
        builds = [sp if b["id"] == lid else b for b in builds]
    for b in builds:
        b.pop("fixed", None)
    json.dump(builds, open(OUT / "builds0941.json", "w"), indent=1)
    print(pd.DataFrame(builds)[["id", "lab", "lab5", "exo_gain"]].to_string())
    print(Counter(b["fuels"][0] for b in builds))


if __name__ == "__main__" and sys.argv[1] == "diversify":
    diversify(json.loads(Path(sys.argv[2]).read_text()))
