"""v0.8.6: builds around the items nothing uses (Brian: "find other items with similarly lacking
synergies and great builds out of what useful interactions they could have").

Each synergy build groups items that measured near zero across the 60-build pool, around the one
interaction they could share (big tanks on a fuel-hungry gun, a gun kept hot, slow burns, kill
chains, tank rotation, elite hunting, shield and armour breaking, heat-bound guns). Every build is
run as designed and once without each of its items (an exotic -> a plain T4 part on the same lane,
an exotic tank mod -> the plain mod of that lane, an affix -> dropped, a behavior -> none), seeds 601
and 602 at 30 fps. An item's part = the build minus the build without it. The build's own level
says whether it's a build worth playing (the pool's median is about 24.8).

    python3 tools/balance/synergy.py run [tag]
    python3 tools/balance/synergy.py report [tag]
"""
from __future__ import annotations

import copy
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402
import labcore as L  # noqa: E402
from labcore import build, content, item, job, run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
SEEDS = [601, 602]
CAP = B.START_THREAT * B.THREAT_INTERVAL + 2400.0
F = lambda s: "fuel_" + s

STD = dict(line="gusher", nozzle="bloom", chassis="rack", pump="booster", igniter="flash", filter="distiller", shroud="vent")

# name: the spec (lanes / set / affixes as the pool builds have them) plus
#   exo   slot -> exotic id (in place of the set piece or part there)
#   mods  per tank: a mod lane or an exotic id
#   beh   slot -> behavior
#   items what to take out one at a time: ("exo", slot) / ("mod", tank index) / ("aff", id) / ("beh", slot) / ("lane", slot, other lane)
SYN = {
    "firehose": dict(  # big tanks and refills on a fuel-hungry three-tank gun
        why="capacity and refill items on a gun that drains its tanks: Gusher flow, Booster, Pressurized, three tanks",
        fuels=["napalm", "lard", "hooch"], set="grease", key=None, dest="outskirts",
        lanes=dict(STD), mods=["drip", "drip", "drip"], aff=["pressurized", "bulging", "boggy", "recycling"],
        exo={"chassis": "exo_napalm_chassis_1", "line": "exo_napalm_line_1"},
        items=[("exo", "chassis"), ("exo", "line"), ("aff", "bulging"), ("aff", "boggy"), ("aff", "recycling")]),
    "one_big_tank": dict(  # one Saddle tank that never runs dry
        why="one Saddle tank kept firing: Rack refill, Artery's free units, Siphon, Coarse Mesh, Drip, Boggy, Recycling",
        fuels=["napalm"], set="foundry", key=None, dest="fungal_bog",
        lanes=dict(STD, line="capillary", chassis="saddle", pump="siphon", filter="mesh", shroud="insulated"),
        mods=["drip"], aff=["potent", "boggy", "recycling"],
        exo={"chassis": "exo_napalm_chassis_2", "line": "exo_napalm_line_2"},
        items=[("exo", "chassis"), ("exo", "line"), ("lane", "pump", "booster"), ("lane", "filter", "distiller"),
               ("aff", "boggy"), ("aff", "recycling")]),
    "running_hot": dict(  # a gun kept above half heat on purpose
        why="the hot-heat payoffs: Bellows (+40% above 50% heat), the Fever Grip, the Boiler Room set",
        fuels=["hooch", "thermite"], set="boiler_room", key=("shroud", "fever_grip"), dest="junk_bazaar",
        lanes=dict(STD, chassis="carousel", pump="siphon"), mods=["primer", "primer"], aff=["pressurized", "potent", "sticky"],
        exo={"pump": "exo_hooch_pump_2"},
        items=[("key", "shroud"), ("exo", "pump")]),
    "afterburner": dict(  # flow x1.6 above 75% heat, with the Pressure Cooker's safe 3 s at 100%
        why="the Afterburner kept above 75% heat: Hooch's Pressure Cooker (3 s safe at 100%, +50% flow), Bellows' hot bonus on the igniter side",
        fuels=["hooch", "thermite"], set="boiler_room", key=("pump", "afterburner"), dest="junk_bazaar",
        lanes=dict(STD, chassis="carousel"), mods=["primer", "primer"], aff=["pressurized", "potent", "sticky"],
        exo={"shroud": "exo_hooch_shroud_3"},
        items=[("key", "pump"), ("exo", "shroud")]),
    "bottomless": dict(  # never dry: Blood Line pays for Double Distill's double cost
        why="Blood Line fires on blood once dry, one blood unit per unit whatever Double Distill charges: +130% damage that never runs out",
        fuels=["thermite"], set="foundry", key=("line", "blood_line"), dest="rust_flats",
        lanes=dict(STD, chassis="saddle", shroud="insulated"), mods=["drip"], aff=["potent", "sticky", "recycling"],
        exo={"filter": "key_double_distill", "shroud": "exo_thermite_shroud_2"},
        items=[("key", "line"), ("exo", "filter"), ("exo", "shroud")]),
    "ring_of_fire": dict(  # the Backdraft Ring with things for a ring to do
        why="the Backdraft Ring's 390 px ring: Strikers' kill blasts, a slowing cooler shroud for its +30% heat, Chill, a dense map",
        fuels=["lard", "napalm"], set="pit_boss", key=("nozzle", "backdraft_ring"), dest="flesh_farms",
        lanes=dict(STD), mods=["jerrycan", "jerrycan"], aff=["potent", "sticky", "pressurized"],
        exo={"igniter": "exo_lard_igniter_2", "shroud": "exo_napalm_shroud_2"}, beh={"nozzle": "chill"},
        items=[("key", "nozzle"), ("exo", "igniter"), ("exo", "shroud"), ("beh", "nozzle")]),
    "butcher": dict(  # Jugs judged by raw meat per run
        why="meat, not threat: Jug tank mods (+20% raw meat from kills) on every tank of a long-lived, kill-heavy gun",
        fuels=["lard", "napalm", "fryer"], set="grease", key=None, dest="flesh_farms",
        lanes=dict(STD), mods=["exo_lard_tankmod_1", "exo_napalm_tankmod_1", "exo_fryer_tankmod_1"], aff=["potent", "pressurized", "sticky"],
        items=[("mod", 0), ("mod", 1), ("mod", 2), ("mods", "all")]),
    "slow_burn": dict(  # long burns, aging stacks, slowed mutants
        why="burns that last and grow: Wick, Smoulder, Half-Life and Reliquary aging, a chilling Insulated shroud, Rad Syrup",
        fuels=["rad", "napalm"], set="meltdown", key=None, dest="reactor_row",
        lanes=dict(STD, line="capillary", nozzle="lance", igniter="smoulder", shroud="insulated"),
        mods=["exo_rad_tankmod_3", "exo_napalm_tankmod_3"], aff=["sticky", "potent", "smooth"],
        exo={"igniter": "exo_rad_igniter_1", "shroud": "exo_rad_shroud_2", "nozzle": "exo_rad_nozzle_1"},
        items=[("exo", "igniter"), ("exo", "shroud"), ("exo", "nozzle"), ("mod", 0), ("mod", 1), ("aff", "smooth")]),
    "chain_reaction": dict(  # every kill sets off the next
        why="kills that kill: the shatter filter (dies under 8%), Strikers, Volatile, Toxic, on a dense health map",
        fuels=["lard", "napalm"], set="grease", key=None, dest="flesh_farms",
        lanes=dict(STD, filter="mesh"), mods=["jerrycan", "jerrycan"], aff=["potent", "pressurized", "sticky"],
        exo={"filter": "exo_lard_filter_3", "igniter": "exo_napalm_igniter_2"}, beh={"nozzle": "volatile", "line": "toxic"},
        items=[("exo", "filter"), ("exo", "igniter"), ("beh", "nozzle"), ("beh", "line")]),
    "rotation": dict(  # swapping full tanks on purpose
        why="tank rotation: the Carousel primer chassis, swap-flow pumps, Primer Cells, Cocktail Hour; the bot swaps every 4 s",
        fuels=["lard", "napalm", "thermite"], set="cocktail_hour", key=None, dest="drive_in",
        lanes=dict(STD, chassis="carousel", pump="accumulator"), mods=["primer", "primer", "primer"], aff=["potent", "pressurized", "bulging"],
        exo={"chassis": "exo_lard_chassis_3", "pump": "exo_napalm_pump_3"}, bot={"rotate_every": 4.0},
        items=[("exo", "chassis"), ("exo", "pump"), ("aff", "bulging"), ("bot", "rotate_every")]),
    "elite_hunter": dict(  # heat dial 3: elites everywhere
        why="elite damage at heat dial 3: the Drip mods' +30% and 2-stack deadeye, the Steeple set's DEADEYE",
        fuels=["thermite", "ion"], set="steeple", key=None, dest="rust_flats", dial=3,
        lanes=dict(STD, line="capillary", nozzle="lance", shroud="heatsink"),
        mods=["exo_thermite_tankmod_2", "exo_ion_tankmod_2"], aff=["potent", "sticky", "molten"],
        items=[("mod", 0), ("mod", 1)]),
    "breaker": dict(  # an armour map
        why="shield and armour breaking on Rust Flats: the breaker filter (+25% vs both), Molten, Ionized",
        fuels=["thermite", "ion"], set="tesla", key=None, dest="rust_flats",
        lanes=dict(STD), mods=["jerrycan", "jerrycan"], aff=["molten", "ionized", "potent"],
        exo={"filter": "exo_thermite_filter_1"},
        items=[("exo", "filter"), ("aff", "molten"), ("aff", "ionized")]),
    "cool_running": dict(  # a gun bound by its heat
        why="heat as the limit: Gusher, Fan and Booster all add heat; Cooled, Smooth and the cooler Heatsink shroud",
        fuels=["hooch", "lard"], set="pit_boss", key=None, dest="food_court",
        lanes=dict(STD, nozzle="fan", shroud="heatsink"), mods=["drip", "drip"], aff=["cooled", "smooth", "pressurized"],
        exo={"shroud": "exo_hooch_shroud_1"},
        items=[("exo", "shroud"), ("aff", "cooled"), ("aff", "smooth")]),
}
# Double Distill also where tanks are big and refill fast
SYN["firehose"]["exo"]["filter"] = "key_double_distill"
SYN["firehose"]["items"].insert(2, ("exo", "filter"))
# the Shoggoth Bladder (a refill per kill, no regen) where kills come in chains
SYN["chain_reaction"]["mods"][0] = "key_shoggoth_bladder"
SYN["chain_reaction"]["items"].append(("mod", 0))


def _lane_of(exo: str) -> str:
    import json
    return json.loads((RESULTS / "exotic_lanes.json").read_text())[exo]


def kit(spec: dict, drop=None) -> dict:
    """The build's loadout, without one item (drop) when given."""
    s = copy.deepcopy(spec)
    exo = dict(s.get("exo", {}))
    mods = list(s["mods"])
    beh = dict(s.get("beh", {}))
    aff = list(s["aff"])
    lanes = dict(s["lanes"])
    key = s["key"]
    plain = lambda m: _lane_of(m) if m.startswith("exo_") else (s.get("mod_plain", "jerrycan") if m.startswith("key_") else m)
    if drop:
        kind = drop[0]
        if kind == "exo":
            ex = exo.pop(drop[1])
            if not ex.startswith("key_"):
                lanes[drop[1]] = _lane_of(ex)
        elif kind == "key":
            key = None
        elif kind == "mod":
            mods[drop[1]] = plain(mods[drop[1]])
        elif kind == "mods":
            mods = [plain(m) for m in mods]
        elif kind == "aff":
            aff = [a for a in aff if a != drop[1]]
        elif kind == "beh":
            beh.pop(drop[1], None)
        elif kind == "lane":
            lanes[drop[1]] = drop[2]
    for slot, ex in exo.items():
        if not ex.startswith("key_"):
            lanes[slot] = _lane_of(ex)
    bspec = dict(fuels=[F(f) for f in s["fuels"]], set=s["set"], key=key, lanes=lanes, mod="drip", aff=aff, dest=s["dest"])
    old = dict(B.QAFFIXES)
    B.QAFFIXES[4] = max(3, len(aff))
    try:
        k = B.build_kit(bspec, behaviors=beh, swap=exo)
    finally:
        B.QAFFIXES.clear()
        B.QAFFIXES.update(old)
    mod_aff = [[x, B.affix_value(x, B.ROLL, B.QPOWER[4])] for x in B.MOD_AFF[:B.QAFFIXES[4]]]
    tanks = []
    for i, f in enumerate(s["fuels"]):
        m = mods[i] if i < len(mods) else mods[-1]
        tanks.append([F(f), item(m if m.startswith(("exo_", "key_")) else f"tankmod_{m}_t4", 4, mod_aff)])
    k["tanks"] = tanks
    return k


def _bot(spec: dict, drop=None) -> dict:
    b = dict(spec.get("bot", {}))
    if drop and drop[0] == "bot":
        b.pop(drop[1], None)
    return b


def jobs(tag: str) -> list:
    out = []
    for name, spec in SYN.items():
        variants = [("base", None)] + [("no_" + "_".join(str(x) for x in it), it) for it in spec["items"]]
        for v, drop in variants:
            k = kit(spec, drop)
            for sd in SEEDS:
                out.append(job(f"{tag}_{name}__{v}_{sd}", k, sd, dest=spec["dest"], dial=spec.get("dial", 0), cap=CAP,
                               start_threat=B.START_THREAT, upgrades={"workbench": 8}, bot=_bot(spec, drop) or None,
                               tags={"build": name, "variant": v}))
    return out


def report(tag: str) -> pd.DataFrame:
    d = pd.read_csv(RESULTS / f"synergy_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    base = d[d["variant"] == "base"].groupby(["build", "seed"])[["threat", "raw"]].mean()
    d["part"] = d.apply(lambda r: base.loc[(r["build"], r["seed"]), "threat"] - r["threat"], axis=1)
    d["meat_pct"] = d.apply(lambda r: base.loc[(r["build"], r["seed"]), "raw"] / max(1.0, r["raw"]) - 1.0, axis=1)
    rows = []
    for name, spec in SYN.items():
        b = d[(d["build"] == name) & (d["variant"] == "base")]
        rows.append(dict(build=name, item="(the build)", part=b["threat"].mean(), meat_pct=b["raw"].mean(), dry=b["dry"].mean(), why=spec["why"]))
        for it in spec["items"]:
            v = "no_" + "_".join(str(x) for x in it)
            x = d[(d["build"] == name) & (d["variant"] == v)]
            label = {"exo": lambda: spec["exo"][it[1]], "mod": lambda: spec["mods"][it[1]], "aff": lambda: it[1],
                     "beh": lambda: spec["beh"][it[1]], "lane": lambda: f"{spec['lanes'][it[1]]} lane ({it[1]})",
                     "bot": lambda: "rotating the tanks", "key": lambda: "key_" + spec["key"][1],
                     "mods": lambda: "every tank's mod"}[it[0]]()
            rows.append(dict(build=name, item=label, part=x["part"].mean(), meat_pct=x["meat_pct"].mean(), dry=x["dry"].mean(), why=""))
    r = pd.DataFrame(rows)
    r.to_csv(RESULTS / f"synergy_{tag}.csv", index=False)
    with pd.option_context("display.width", 220, "display.max_colwidth", 80, "display.max_rows", 100):
        print(r.drop(columns=["why"]).round(2).to_string(index=False))
    return r


if __name__ == "__main__":
    cmd = sys.argv[1]
    tag = sys.argv[2] if len(sys.argv) > 2 else "s086"
    L.FPS = "30"
    if cmd == "run":
        js = jobs(tag)
        print(f"synergy {tag}: {len(js)} runs at 30 fps")
        save_rows(run_jobs(js, f"synergy_{tag}"), RESULTS / f"synergy_{tag}_runs.csv")
        report(tag)
    else:
        report(tag)
