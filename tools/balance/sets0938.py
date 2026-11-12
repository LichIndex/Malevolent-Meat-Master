"""LAB (sets0938): the twelve candidate sets on ten Showroom builds at T5, under the shipped v0.9.38 rules.

    python3 tools/balance/sets0938.py dump                       # content.json and ads.json from the game
    python3 tools/balance/sets0938.py sanity                     # are a carrier set's pieces the same parts as the build's own?
    python3 tools/balance/sets0938.py run TAG SETS CONFIGS [SEEDS] [BUILDS]
        SETS: all | base | comma list of set ids      CONFIGS: comma list of old6,n4,n3,n2 (new pieces; the rest are the build's own)
    python3 tools/balance/sets0938.py haul TAG SETS [SEEDS]      # runs that start the truck: what comes home
    python3 tools/balance/sets0938.py report TAG

A candidate set has no content files: its mechanics ride on a carrier set (Hellmouth's pieces, or Tesla's on a
Hellmouth build) whose own lines, per-piece bonus and T5 effect are switched off for the job.
"""
from __future__ import annotations
import csv, json, os, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GODOT = os.environ.get("GODOT", "/opt/godot/Godot_v4.7.2-stable_linux.x86_64")
WORK = Path(os.environ.get("LAB_WORK", "/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad/sets0938/work"))
RESULTS = Path(__file__).resolve().parent / "results"
PROCS = int(os.environ.get("LAB_PROCS", "2"))
SLOTS = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
STILL = [8, 8, [["drip_feeder", 3], ["drip_feeder", 3], ["potency_mixer", 3], ["thickener", 3]]]
START = float(os.environ.get("LAB_START", "20"))
CAP = START * 30.0 + 3600.0
BUILDS = ["deep_fryer_thermite", "grease_hooch", "meltdown_napalm", "arc_lancer", "hellmouth_furnace", "boiler_room_fryer",
          "glacier_rad", "slow_cooker", "bandolier_juggler", "moonshine_run_lard"]

# The candidates: mechanics switched on at 2, 3 and 4 pieces (first guesses; run_newsets.gd reads them).
SETS = {
    "test_kitchen": {2: {"tk_cd": 0.5}, 3: {"tk_pair": 1}, 4: {"tk_chain": 2, "tk_chain_reach": 150}},
    "hot_plate": {2: {"hp_patch": 1, "hp_radius": 60, "hp_seconds": 3}, 3: {"hp_patch": 2, "hp_slow": 0.3}, 4: {"hp_join": 1}},
    "hot_plate_b": {2: {"hp_patch": 1, "hp_radius": 60, "hp_seconds": 3, "hp_always": 1}, 3: {"hp_patch": 2, "hp_slow": 0.3}, 4: {"hp_join": 1}},
    "oven_mitts": {2: {"om_delay": 1.0}, 3: {"om_cooked": 12}, 4: {"om_flareback": 6, "om_fb_cd": 8, "om_fb_radius": 180}},
    "carving": {2: {"cv_low": 0.25, "cv_low_bonus": 1.0}, 3: {"cv_pass": 0.5}, 4: {"cv_carve": 0.12, "cv_carve_boss": 0.04}},
    "whole_hog": {2: {"wh_mats": 1}, 3: {"wh_hoard": 1}, 4: {"wh_tail": 1}},
    "last_call": {2: {"lc_meat": 4}, 3: {"lc_noheat": 1}, 4: {"lc_encore": 1}},
    "trophy": {2: {"tw_elite": 0.02, "tw_cap": 1.0}, 3: {"tw_boss": 0.15}, 4: {"tw_open": 1}},
    "pilot": {2: {"pl_linger": 2.0, "pl_linger_flow": 0.2}, 3: {"pl_brazier": 6, "pl_brazier_life": 8, "pl_radius": 90}, 4: {"pl_order": 0.25}},
    "potluck": {2: {"pk_pass": 1}, 3: {"pk_react": 1}, 4: {"pk_zero": 0.1, "pk_zero_reach": 120}},
    "nutcracker": {2: {"nc_drop": 1}, 3: {"nc_burst": 0.2, "nc_radius": 120}, 4: {"nc_burst": 0.5, "nc_chain": 1}},
    "one_pot": {2: {"op_cap": 0.25}, 3: {"op_dmg": 0.3}, 4: {"op_floor": 1}},
    "freezer": {2: {"fz_chill": 0.1, "fz_cap": 0.6}, 3: {"fz_freeze": 1.5, "fz_freeze_cd": 6}, 4: {"fz_shatter": 0.3, "fz_radius": 100, "fz_kill": 0.15}},
}
SETS.update({
    "test_kitchen_b": {2: {"tk_cd": 0.25}, 3: {"tk_pair": 1}, 4: {"tk_chain": 4, "tk_chain_reach": 200}},
    "test_kitchen_j": {2: {"tk_cd": 0.5}, 3: {"tk_pair": 1}, 4: {"tk_chain": 2, "tk_chain_reach": 150}},     # the first guess, with a pilot that swaps every 1.5 s
    "test_kitchen_c": {2: {"tk_pop": 0.1}, 3: {"tk_pair": 1, "tk_cd": 0.5}, 4: {"tk_chain": 2, "tk_chain_reach": 150}},
    "test_kitchen_d": {2: {"tk_pop": 0.25}, 3: {"tk_pair": 1, "tk_cd": 0.5}, 4: {"tk_chain": 2, "tk_chain_reach": 150}},
    "hot_plate_c": {2: {"hp_patch": 2, "hp_radius": 80, "hp_seconds": 4, "hp_always": 1}, 3: {"hp_patch": 4, "hp_slow": 0.3}, 4: {"hp_join": 1}},
    "oven_mitts_b": {2: {"om_delay": 1.0}, 3: {"om_cooked": 30}, 4: {"om_flareback": 6, "om_fb_cd": 5, "om_fb_radius": 180}},
    "carving_b": {2: {"cv_low": 0.35, "cv_low_bonus": 1.5}, 3: {"cv_pass": 1.0}, 4: {"cv_carve": 0.25, "cv_carve_boss": 0.08}},
    "trophy_b": {2: {"tw_elite": 0.001, "tw_cap": 1.0}, 3: {"tw_boss": 0.15}, 4: {"tw_open": 1}},
    "pilot_b": {2: {"pl_linger": 2.0, "pl_linger_flow": 0.2}, 3: {"pl_brazier": 4, "pl_brazier_life": 10, "pl_radius": 100}, 4: {"pl_order": 0.6}},
    "potluck_b": {2: {"pk_pass": 2}, 3: {"pk_react": 1}, 4: {"pk_zero": 0.25, "pk_zero_reach": 150}},
    "nutcracker_b": {2: {"nc_drop": 1}, 3: {"nc_burst": 0.35, "nc_radius": 120}, 4: {"nc_burst": 0.8, "nc_chain": 1}},
    "one_pot_b": {2: {"op_cap": 0.5}, 3: {"op_dmg": 0.6}, 4: {"op_floor": 1}},
    "freezer_b": {2: {"fz_chill": 0.05, "fz_cap": 0.35}, 3: {"fz_freeze": 0.75, "fz_freeze_cd": 8}, 4: {"fz_shatter": 0.2, "fz_radius": 100, "fz_kill": 0.1}},
})
SETS.update({      # round 4: toward the yardstick (+0.7 / +1.8 / +2.7 at 2 / 3 / 4 pieces)
    "nut1": {2: {"nc_drop": 1, "_stats": {"breaker_pct": 0.25}}, 3: {"nc_burst": 0.45, "nc_radius": 120}, 4: {"nc_burst": 1.0, "nc_chain": 1}},
    "nut2": {2: {"nc_drop": 1, "_stats": {"breaker_pct": 0.4}}, 3: {"nc_burst": 0.6, "nc_radius": 120}, 4: {"nc_burst": 1.2, "nc_chain": 1}},
    "fz1": {2: {"fz_chill": 0.05, "fz_cap": 0.35}, 3: {"fz_freeze": 1.5, "fz_freeze_cd": 6}, 4: {"fz_shatter": 0.3, "fz_radius": 100, "fz_kill": 0.15}},
    "fz2": {2: {"fz_chill": 0.06, "fz_cap": 0.4}, 3: {"fz_freeze": 2.0, "fz_freeze_cd": 6}, 4: {"fz_shatter": 0.4, "fz_radius": 100, "fz_kill": 0.2}},
    "tk1": {2: {"tk_pop": 0.1}, 3: {"tk_pop": 0.2, "tk_pair": 1, "tk_cd": 0.5}, 4: {"tk_pop": 0.3, "tk_chain": 2, "tk_chain_reach": 150}},
    "tk2": {2: {"tk_pop": 0.15}, 3: {"tk_pop": 0.3, "tk_pair": 1, "tk_cd": 0.5}, 4: {"tk_pop": 0.45, "tk_chain": 2, "tk_chain_reach": 150}},
    "hp1": {2: {"hp_patch": 4, "hp_radius": 80, "hp_seconds": 4, "hp_always": 1}, 3: {"hp_patch": 8, "hp_slow": 0.3}, 4: {"hp_patch": 12, "hp_join": 1}},
    "hp2": {2: {"hp_patch": 8, "hp_radius": 80, "hp_seconds": 4, "hp_always": 1}, 3: {"hp_patch": 16, "hp_slow": 0.3}, 4: {"hp_patch": 24, "hp_join": 1}},
    "pk1": {2: {"pk_pass": 2, "pk_touch": 10}, 3: {"pk_pass": 4, "pk_touch": 40}, 4: {"pk_zero": 0.25, "pk_zero_reach": 150}},
    "pk2": {2: {"pk_pass": 4, "pk_touch": 10}, 3: {"pk_pass": 8, "pk_touch": 40}, 4: {"pk_zero": 0.4, "pk_zero_reach": 150}},
    "pk3": {2: {"pk_pass": 4, "pk_touch": 10}, 3: {"pk_pass": 8, "pk_touch": 40}, 4: {"pk_zero": 0.4, "pk_zero_reach": 150}},
    "pk4": {2: {"pk_pass": 6, "pk_touch": 10}, 3: {"pk_pass": 12, "pk_touch": 40}, 4: {"pk_zero": 0.6, "pk_zero_reach": 150}},
    "om1": {2: {"om_heal": 1}, 3: {"om_cooked": 30}, 4: {"om_wind": 3}},
    "om2": {2: {"om_heal": 1}, 3: {"om_cooked": 12}, 4: {"om_wind": 3}},
    "tw1": {2: {"tw_boss": 0.25, "tw_cap": 1.0}, 3: {"tw_feast": 2}, 4: {"tw_guard": 1.0}},
    "wh_p1": dict(SETS["whole_hog"]), "wh_p2": dict(SETS["whole_hog"]),
    "lc1": {2: {"lc_meat": 4, "lc_window": 15}, 3: {"lc_noheat": 1}, 4: {"lc_encore": 1}},
})
SETS.update({      # round 6: the proposed numbers, measured as proposed
    "nutF": {2: {"nc_drop": 1, "_stats": {"breaker_pct": 0.4}}, 3: {"nc_burst": 0.6, "nc_radius": 120}, 4: {"nc_burst": 1.2, "nc_chain": 1}},
    "fzF": {2: {"fz_chill": 0.06, "fz_cap": 0.4}, 3: {"fz_freeze": 2.0, "fz_freeze_cd": 6}, 4: {"fz_shatter": 0.3, "fz_radius": 100, "fz_kill": 0.15}},
    "tkF": {2: {"tk_pop": 0.05}, 3: {"tk_pop": 0.14, "tk_pair": 1, "tk_cd": 0.5}, 4: {"tk_pop": 0.23, "tk_chain": 2, "tk_chain_reach": 150}},
    "hpF": {2: {"hp_patch": 8, "hp_radius": 80, "hp_seconds": 4, "hp_always": 1}, 3: {"hp_patch": 16, "hp_slow": 0.3}, 4: {"hp_patch": 24, "hp_join": 1}},
    "pkF": {2: {"pk_pass": 5, "pk_touch": 10}, 3: {"pk_pass": 10, "pk_touch": 40}, 4: {"pk_zero": 0.5, "pk_zero_reach": 150}},
})
PIECE = {"wh_p1": 1.0, "wh_p2": 2.0, "nutF": 0.5, "hpF": 1.0}        # candidate -> the plain per-piece bonus's size (SET_BONUS_MULT; 0 = none)
JUGGLE = {"juggle": 1.5}
BOT = {"hot_plate": {"paint": True}, "test_kitchen_b": JUGGLE, "test_kitchen_j": JUGGLE}
RULES4 = {"trophy": {"BOSS_EVERY": 4}, "trophy_b": {"BOSS_EVERY": 4}}         # rules a set's 4-piece changes
ONE_FUEL = {"one_pot", "one_pot_b"}                         # worn with the build's first fuel only (the other mounts left empty)

_content = None
_ads = None


def content():
    global _content
    if _content is None:
        _content = json.loads((WORK.parent / "content.json").read_text())
    return _content


def ads():
    global _ads
    if _ads is None:
        d = json.loads((WORK.parent / "ads.json").read_text())
        _ads = {a["id"]: a for a in d["ads"]}
    return _ads


def dump():
    WORK.parent.mkdir(parents=True, exist_ok=True)
    for scene, arg in (("res://dev/balance_lab.tscn", f"dump={WORK.parent / 'content.json'}"), ("res://dev/ads_dump.tscn", f"out={WORK.parent / 'ads.json'}")):
        subprocess.run([GODOT, "--headless", "--path", str(ROOT), scene, "--", arg], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300)


def affix_value(aid, roll=0.9, power=1.6):
    a = content()["affixes"][aid]
    lo, hi = float(a["min"]), float(a["max"])
    v = hi + roll * (lo - hi) if hi <= 0.0 else lo + roll * (hi - lo)
    return round(v * power, 3)


def piece(set_id, slot):
    c = content()
    for p in c["sets"][set_id]["pieces"]:
        if c["set_pieces"][p]["slot"] == slot:
            return p
    raise KeyError((set_id, slot))


def carrier_of(ad):
    return "tesla" if ad["set"] == "hellmouth" else "hellmouth"


def kit(ad, n_new=0, fuels=None, tier=5, all_carrier=False):
    """The lab kit: every slot T5 Malevolent on the build's lane, three affixes at 90%; the keystone in its
    slot; the other six slots set pieces: n_new of the carrier's (never the nozzle), the rest the build's own."""
    aff = [[x, affix_value(x)] for x in ad["aff"][:3]]
    key_slot, key_id = ad.get("key") or ("", "")
    free = [s for s in SLOTS if s != key_slot]
    order = [s for s in ["filter", "igniter", "pump", "shroud", "line", "chassis", "nozzle"] if s in free]
    new_slots = set(free if all_carrier else order[:n_new])
    car = carrier_of(ad)
    parts = {}
    for s in SLOTS:
        if s == key_slot:
            parts[s] = ["key_" + key_id, 4, aff, "", {"plus": True}]
        else:
            sid = car if s in new_slots else ad["set"]
            parts[s] = [piece(sid, s), 4, aff, "", {"lane": ad["lanes"][s], "tier": tier, "plus": True}]
    fl = fuels or ad["fuels"]
    return {"parts": parts, "tanks": [[f, None] for f in fl], "stills": {f: list(STILL) for f in fl}, "armor": "armor_fridge"}


def overrides(ad, set_id, n_new, blank_old=False):
    """The carrier set's lines replaced by the candidate's (cumulative to n_new pieces), its per-piece bonus and
    T5 effect off."""
    car = carrier_of(ad)
    c = content()
    ov = {"sets": {car: {}}, "rules": {}}
    for t in (2, 3, 4):
        mech = dict(SETS[set_id][t]) if set_id else {}
        stats = mech.pop("_stats", {})
        ov["sets"][car][str(t)] = {"_replace": True, "mechanics": mech, "stats": stats}
    if blank_old:
        ov["sets"][ad["set"]] = {str(t): {"_replace": True, "mechanics": {}} for t in (2, 3, 4)}
    bal = json.loads((WORK.parent / "ads.json").read_text())["rules"]
    mult = dict(bal["SET_BONUS_MULT"]); mult[car] = float(PIECE.get(set_id, 0.0))
    fx = {k: v for k, v in bal["T5FX"].items() if k != car}
    if blank_old:
        mult[ad["set"]] = 0.0
        fx.pop(ad["set"], None)
    ov["rules"]["SET_BONUS_MULT"] = mult
    ov["rules"]["T5FX"] = fx
    if set_id in RULES4 and n_new >= 4:
        ov["rules"].update(RULES4[set_id])
    return ov


def job(jid, k, seed, dest, ov=None, bot=None, start=START, cap=CAP, extract_at=0.0):
    j = dict(k)
    j.update({"id": jid, "seed": int(seed), "dest": dest, "dial": 0, "cap": float(cap), "extract_at": float(extract_at),
              "start_threat": float(start), "upgrades": {"workbench": 8}})
    if ov:
        j["overrides"] = ov
    if bot:
        j["bot"] = bot
    return j


def run_jobs(jobs, name):
    WORK.mkdir(parents=True, exist_ok=True)
    done = set()                       # resume: whatever any earlier part file holds isn't run again
    for op0 in WORK.glob(f"{name}.part*.csv"):
        with open(op0) as f:
            done |= {r["id"] for r in csv.DictReader(f)}
    todo = [j for j in jobs if j["id"] not in done]
    stamp = int(time.time())
    chunks = [[] for _ in range(PROCS)]
    for i, j in enumerate(todo):
        chunks[i % PROCS].append(j)
    running = []
    t0 = time.time()
    for k, ch in enumerate(chunks):
        if not ch:
            continue
        jp = WORK / f"{name}.jobs{stamp}_{k}.json"; op = WORK / f"{name}.part{stamp}_{k}.csv"
        jp.write_text(json.dumps(ch))
        log = open(WORK / f"{name}.log{k}.txt", "a")
        cmd = [GODOT, "--headless", "--path", str(ROOT), "--fixed-fps", "30", "res://dev/balance_lab.tscn", "--",
               f"jobs={jp}", f"out={op}", f"save=user://lab_save_{name}_{k}.json"]
        running.append((subprocess.Popen(cmd, stdout=log, stderr=subprocess.STDOUT), op))
    while any(p.poll() is None for p, _ in running):
        time.sleep(10)
    rows = {}
    for op in sorted(WORK.glob(f"{name}.part*.csv")):
        with open(op) as f:
            for r in csv.DictReader(f):
                rows[r["id"]] = r
    ids = {j["id"] for j in jobs}
    rows = [r for i, r in rows.items() if i in ids]
    RESULTS.mkdir(exist_ok=True)
    out = RESULTS / f"sets0938_{name}.csv"
    if rows:
        with open(out, "w", newline="") as f:
            keys = max((list(r.keys()) for r in rows), key=len)
            w = csv.DictWriter(f, fieldnames=keys); w.writeheader(); w.writerows(rows)
    print(f"{name}: {len(rows)}/{len(jobs)} rows in {time.time() - t0:.0f}s -> {out}")
    return rows


def jobs_for(sets, configs, seeds, builds, tag):
    out = []
    for b in builds:
        ad = ads()[b]
        for cfg in configs:
            for sid in (sets if not cfg.startswith("old6") else [""]):
                n = 0 if cfg.startswith("old6") else int(cfg[1:])
                fuels = ad["fuels"][:1] if sid in ONE_FUEL else None
                k = kit(ad, n, fuels)
                ov = overrides(ad, sid, n)
                for sd in seeds:
                    out.append(job(f"{tag}_{b}__{sid or 'base'}__{cfg}_{sd}", k, sd, ad["dest"], ov, JUGGLE if cfg == "old6j" else BOT.get(sid)))
    return out


def main(argv):
    cmd = argv[1]
    if cmd == "dump":
        dump(); return
    if cmd == "sanity":
        js = []
        for b in BUILDS:
            ad = ads()[b]
            for sd in (601, 602):
                js.append(job(f"san_{b}__own_{sd}", kit(ad, 0), sd, ad["dest"], overrides(ad, "", 0, blank_old=True)))
                js.append(job(f"san_{b}__car_{sd}", kit(ad, 0, all_carrier=True), sd, ad["dest"], overrides(ad, "", 0, blank_old=True)))
        run_jobs(js, "sanity"); return
    if cmd == "run":
        tag, sets, cfgs = argv[2], argv[3], argv[4].split(",")
        seeds = [int(x) for x in argv[5].split(",")] if len(argv) > 5 else [601, 602]
        builds = argv[6].split(",") if len(argv) > 6 else BUILDS
        names = list(SETS) if sets == "all" else ([] if sets == "base" else sets.split(","))
        js = jobs_for(names, cfgs, seeds, builds, tag)
        print(len(js), "runs")
        run_jobs(js, tag); return
    if cmd == "haul":
        # a run that starts the truck: from threat 16, the truck called at threat 21 (the horn 20 s later)
        tag, sets = argv[2], argv[3]
        seeds = [int(x) for x in argv[4].split(",")] if len(argv) > 4 else [601, 602]
        names = [""] + (list(SETS) if sets == "all" else sets.split(","))
        js = []
        for b in BUILDS:
            ad = ads()[b]
            for sid in names:
                for cfg in (["old6"] if sid == "" else ["n4", "n3", "n2"]):
                    n = 0 if cfg == "old6" else int(cfg[1:])
                    for sd in seeds:
                        js.append(job(f"{tag}_{b}__{sid or 'base'}__{cfg}_{sd}", kit(ad, n), sd, ad["dest"], overrides(ad, sid, n), BOT.get(sid),
                                      start=16.0, cap=16.0 * 30.0 + 900.0, extract_at=21.0 * 30.0))
        print(len(js), "runs")
        run_jobs(js, tag); return
    raise SystemExit(__doc__)


if __name__ == "__main__":
    main(sys.argv)
