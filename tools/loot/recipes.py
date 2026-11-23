#!/usr/bin/env python3
"""The loot overhaul's recipe table, drawn from the game's own data.

  python3 tools/loot/recipes.py dump     the game's parts, places and bosses -> tools/loot/dump.json (needs GODOT)
  python3 tools/loot/recipes.py table    the recipe table as markdown (stdout)
  python3 tools/loot/recipes.py json     the same as data -> tools/loot/recipes.json (what the game will read)

Everything the page proposes is in the tables at the top of this file: names, who drops what, amounts.
"""
import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
DUMP = HERE / "dump.json"

# ---------------------------------------------------------------- the proposal
KINDS = {  # the game's id -> (mutant, material)
    "skitter": ("Creeper", "Creeper Sinew"),
    "shambler": ("Drudge", "Drudge Knuckle"),
    "glowbag": ("Leaker", "Leaker Gland"),
    "scrapper": ("Platehide", "Platehide Scute"),
    "hulk": ("Behemoth", "Behemoth Tusk"),
}
KIND_ORDER = ["skitter", "shambler", "glowbag", "scrapper", "hulk"]
DROP_ONE_IN = {"skitter": 20, "shambler": 20, "glowbag": 15, "scrapper": 15, "hulk": 5}
SLOT_KIND = {"line": "skitter", "nozzle": "shambler", "chassis": "hulk", "pump": "glowbag", "igniter": "shambler", "filter": "skitter", "shroud": "scrapper"}
SLOT_COMMON = {"chassis": "Scrap", "pump": "Scrap", "shroud": "Scrap", "line": "Bits", "nozzle": "Bits", "igniter": "Chemicals", "filter": "Chemicals"}
COMMONS = {1: 6, 2: 15, 3: 35, 4: 80, 5: 180}

PLACE_MAT = {
    "outskirts": "Smokehouse Ash", "junk_bazaar": "Bazaar Trinket", "drive_in": "Scorched Reel", "food_court": "Mall Token",
    "rust_flats": "Baron's Rivet", "scrap_mountain": "Prayer Gear", "tank_graveyard": "Tread Link", "smelter_pits": "Pit Clinker",
    "glow_crater": "Crater Glass", "reactor_row": "Reactor Rod", "neon_strip": "Neon Tube", "static_fields": "Fulgurite",
    "sewer_delta": "Sewer Pearl", "flesh_farms": "Rancher's Brand", "fungal_bog": "Bog Cap", "bloat_marsh": "Bloat Bladder",
}
TROPHY = {
    "outskirts": "Gristle's Jawbone", "junk_bazaar": "The King's Purse", "drive_in": "The Second Head", "food_court": "The Bottomless Stomach",
    "rust_flats": "Colossus Rivet", "scrap_mountain": "Titan Bolt", "tank_graveyard": "The Hog's Snout Plate", "smelter_pits": "Golem Core",
    "glow_crater": "The Glowing Femur", "reactor_row": "The Choirmaster's Baton", "neon_strip": "The Velvet Rope", "static_fields": "The Storm Rod",
    "sewer_delta": "The Matriarch's Crown", "flesh_farms": "The Prize Ribbon", "fungal_bog": "The Mother Spore", "bloat_marsh": "The Bloat Cork",
}
RARE = "Black Ichor"

# a set with no home today
SET_HOME = {"hellmouth": "neon_strip"}

KEY_THEME = {"can_opener": "armor", "fever_grip": "armor", "double_distill": "balanced", "gatling_drum": "balanced",
             "flashpoint": "shield", "reaction_chamber": "shield", "feeding_frenzy": "health"}

MUT_KIND = {
    "skitter": ["opportunist", "steady", "deadeye"],
    "shambler": ["dregs", "primed", "pent_up"],
    "glowbag": ["toxic", "volatile", "spread", "chill"],
    "scrapper": ["anvil", "marked", "backfire"],
    "hulk": ["cull", "overkill", "fixated"],
}

# amounts. A unit is 1 trophy : 3 of a place's material : 9 of a mutant's.
SET_STEP = {1: (0, 1, 0), 2: (0, 2, 0), 3: (0, 3, 9), 4: (0, 6, 18), 5: (3, 9, 27)}    # tier -> trophies, place, mutant
LANE_STEP = {1: 0, 2: 0, 3: 3, 4: 6, 5: 9}                                               # tier -> mutant
KEYSTONE = (5, 15, 45, 1)                                                                 # trophies, place, mutant, rare
MARK = (1, 3, 9)
MUTATION = 9
GREATER = 1

# drops
PER_FIVE = (1, 3, 9)                      # each five threat levels: trophies, place, mutant
DEPTH = [(30, 2), (40, 3)]                # from this threat every drop is this many
ICHOR = [(0, 4), (30, 2), (40, 1)]        # a boss drops Black Ichor one time in N, from this threat
CAT_HOUR = (1, 3)                         # a cat's trip, each hour: place, mutant

THEME_NAME = {"balanced": "Balanced", "armor": "Armor", "shield": "Shield", "health": "Health"}
MARK_TEXT = {"armor": "+10% against armor", "shield": "+10% against shields", "health": "+10% against health", "balanced": "+4% against all three"}
GROWTH_NOW = {"balanced": (17, 17, 17), "armor": (12, 28, 10), "shield": (18, 10, 24), "health": (20, 12, 10)}
GROWTH_NEW = {"balanced": (17, 17, 17), "armor": (12, 29, 11), "shield": (18, 10, 24), "health": (24, 14, 13)}


def dump() -> None:
    godot = os.environ.get("GODOT", "godot")
    subprocess.run([godot, "--headless", "--path", str(ROOT), "res://dev/recipe_dump.tscn", "--", f"out={DUMP}"], check=True, capture_output=True)
    print("wrote", DUMP)


def data() -> dict:
    return json.loads(DUMP.read_text())


def home(d: dict, sid: str) -> str:
    return SET_HOME.get(sid) or d["sets"][sid]["dest"]


def cum(step: dict, base: int, top: int = 5) -> tuple:
    out = [0, 0, 0]
    for t in range(base, top + 1):
        for i, v in enumerate(step[t]):
            out[i] += v
    return tuple(out)


def yield_run(start: int, end: int, mutant_per_five: float = 9.0) -> tuple:
    """Trophies, place and mutant materials of a run from one threat to another (every boss on the way killed)."""
    def mult(th: int) -> int:
        m = 1
        for at, k in DEPTH:
            if th >= at:
                m = k
        return m
    tro = sum(mult(b) for b in range(5, end + 1, 5) if b > start)
    pl = sum(0.6 * mult(l) for l in range(start, end))
    mu = sum(mutant_per_five / 5.0 * mult(l) for l in range(start, end))
    return tro, pl, mu


def bill(d: dict, sid: str, marks: int = 5, muts: int = 7) -> dict:
    base = min(p["tier"] for p in d["sets"][sid]["pieces"])
    t, p, m = cum(SET_STEP, base)
    return {"trophy_home": 5 * t, "place_home": 5 * p, "mutant": 5 * m + KEYSTONE[2] + marks * MARK[2] + muts * MUTATION,
            "trophy_key": KEYSTONE[0], "place_key": KEYSTONE[1], "trophy_mark": marks * MARK[0], "place_mark": marks * MARK[1], "rare": KEYSTONE[3], "base": base}


def log_growth(g: tuple) -> float:
    import math
    return sum(math.log(1 + x / 100.0) for x in g) / 3.0


def table() -> str:
    d = data()
    places = d["places"]
    by_id = {p["id"]: p for p in places}
    L = []
    A = L.append
    A("## 1. The materials (48 kinds)")
    A("")
    A("| Family | Kinds | Dropped by |")
    A("|---|---|---|")
    A("| Commons | 3 | every mutant, as now (Scrap, Bits, Chemicals) |")
    A("| Mutant materials | 5 | that kind of mutant, anywhere, at any depth |")
    A("| Place materials | 16 | elites at that place |")
    A("| Boss trophies | 16 | that place's boss |")
    A(f"| {RARE} | 1 | bosses, now and then |")
    A("| Exotic materials | 7 | as now |")
    A("")
    A("**Mutant materials.** A bigger mutant drops its material more often, so the five come out about even where no kind is favoured.")
    A("")
    A("| Mutant | Material | Drops one time in | Favoured at |")
    A("|---|---|---|---|")
    for k in KIND_ORDER:
        fav = [p["name"] for p in places if k in p["roster"]]
        A(f"| {KINDS[k][0]} | {KINDS[k][1]} | {DROP_ONE_IN[k]} | {', '.join(fav) if fav else 'nowhere in particular'} |")
    A("")
    A("**Places, their material and their boss's trophy.**")
    A("")
    A("| Place | Theme | Material (elites) | Boss | Trophy |")
    A("|---|---|---|---|---|")
    for p in places:
        A(f"| {p['name']} | {THEME_NAME[p['theme']]} | {PLACE_MAT[p['id']]} | {p['boss']} | {TROPHY[p['id']]} |")
    A("")
    A("## 2. What a run drops")
    A("")
    A("- **No parts drop**, from anything.")
    A("- **Every five threat levels: 1 trophy, 3 of the place's material, about 9 mutant materials.**")
    A("  - The trophy is the boss. A boss comes every five levels (5, 10, 15 and on).")
    A("  - The place's material: the next elite killed carries one, three times in every five levels.")
    A("  - Mutant materials: each kill has the chance in the table above. In a run's first fifteen levels, with fewer mutants, it is about 5 rather than 9 (my estimate from the lab's kill counts).")
    A("- **Depth gives more.** From threat 30 every one of these drops is two; from threat 40, three.")
    A(f"- **{RARE}:** a boss drops one, one time in four; from threat 30 one time in two; from threat 40 every time.")
    A("- Scrap, Bits and Chemicals drop as now. Exotic materials as now.")
    A("")
    A("| A run | Trophies | Place material | Mutant materials |")
    A("|---|---|---|---|")
    for name, s, e, mp in (("From 0 to threat 15", 0, 15, 5.0), ("From 20 to threat 30", 20, 30, 9.0), ("From 20 to threat 35", 20, 35, 9.0), ("From 20 to threat 45", 20, 45, 9.0)):
        t, p, m = yield_run(s, e, mp)
        A(f"| {name} | {t} | {p:.0f} | {m:.0f} |")
    A("")
    A("## 3. The recipes")
    A("")
    A("A part is built at T1 and raised one tier at a time (the Workbench can do several steps at once, for every step's price). Each step asks that tier's recipe and uses up the part, which keeps its quality, affixes, mutation, temper and mark. Refine no longer raises a tier. Scrapping a built part gives back half of everything that went into it.")
    A("")
    A("**The slot decides the common and the mutant material.**")
    A("")
    A("| Slot | Common | Mutant material |")
    A("|---|---|---|")
    for s in d["slots"]:
        A(f"| {s.capitalize()} | {SLOT_COMMON[s]} | {KINDS[SLOT_KIND[s]][1]} |")
    A("")
    A("**Each step.** Sprinkles as now. A set piece also needs its blueprint, bought with favor as now.")
    A("")
    A("| Tier | Common | Lane part | Set piece |")
    A("|---|---|---|---|")
    for t in range(1, 6):
        lane = f"{LANE_STEP[t]} mutant" if LANE_STEP[t] else "nothing more"
        tr, pl, mu = SET_STEP[t]
        bits = ([f"{tr} trophies"] if tr else []) + [f"{pl} place"] + ([f"{mu} mutant"] if mu else [])
        A(f"| T{t} | {COMMONS[t]} | {lane} | {', '.join(bits)} |")
    A("")
    A("\"Place\" is the material of the set's home, \"trophies\" its home's boss's, \"mutant\" the slot's.")
    A("")
    A("**The rest.**")
    A("")
    A("| To make | It takes |")
    A("|---|---|")
    A(f"| A keystone | {KEYSTONE[0]} trophies from bosses of its theme (any mix), {KEYSTONE[1]} place materials from that theme's places (any mix), {KEYSTONE[2]} of its slot's mutant material, {KEYSTONE[3]} {RARE} |")
    A("| An exotic | as now: the faction's blueprint and the exotic material |")
    A(f"| A boss's mark, set into one part | {MARK[0]} of that boss's trophy, {MARK[1]} of its place's material, {MARK[2]} of the part's slot's mutant material |")
    A(f"| A mutation | {MUTATION} of its mutant material (below), and Chemicals as now |")
    A(f"| A greater roll, set into one affix | {GREATER} {RARE} |")
    A("| Quality, affixes, temper, lane, the half step | Refine, as now |")
    A("")
    A("**Keystones by theme.**")
    A("")
    A("| Theme | Keystones | Its four bosses |")
    A("|---|---|---|")
    for th in d["themes"]:
        ks = [d["keystones"][k]["name"] for k, v in KEY_THEME.items() if v == th]
        bs = [p["boss"] for p in places if p["theme"] == th]
        A(f"| {THEME_NAME[th]} | {', '.join(ks)} | {', '.join(bs)} |")
    A("")
    A("**A boss's mark** goes on a lane part or a set piece, one a part; a second mark on a part replaces the first, and the same boss's mark counts once in a kit.")
    A("")
    A("| The boss's theme | Its mark |")
    A("|---|---|")
    for th in d["themes"]:
        A(f"| {THEME_NAME[th]} | {MARK_TEXT[th]} |")
    A("")
    A("**Mutations.**")
    A("")
    A("| Material | Mutations |")
    A("|---|---|")
    for k in KIND_ORDER:
        A(f"| {KINDS[k][1]} | {', '.join(d['behaviors'][b]['name'] for b in MUT_KIND[k])} |")
    A("")
    A("## 4. The sets and where they send you")
    A("")
    A("| Set | Home | Material | Trophy at T5 |")
    A("|---|---|---|---|")
    for sid in sorted(d["sets"], key=lambda s: d["sets"][s]["name"]):
        s = d["sets"][sid]
        h = home(d, sid)
        star = " *" if sid in SET_HOME else ""
        A(f"| {s['name']} | {by_id[h]['name']}{star} | {PLACE_MAT[h]} | {TROPHY[h]} |")
    A("")
    A("\\* Hellmouth has no home today. This gives it one.")
    A("")
    A("## 5. What a finished build costs")
    A("")
    A("Five set pieces at T5, a keystone, an exotic, a mark on each of the five set pieces, a mutation on all seven parts. Quality, affixes and temper are Refine's, as now, and are not counted.")
    A("")
    t, p, m = cum(SET_STEP, 1)
    A("| For | Trophies | Place materials | Mutant materials |")
    A("|---|---|---|---|")
    A(f"| The five set pieces, T1 to T5 | {5 * t} (the home's boss) | {5 * p} (the home's) | {5 * m} |")
    A(f"| The keystone | {KEYSTONE[0]} (its theme's bosses) | {KEYSTONE[1]} (its theme's places) | {KEYSTONE[2]} |")
    A(f"| Five marks | 5 (the bosses marked) | 15 (their places) | {5 * MARK[2]} |")
    A(f"| Seven mutations | | | {7 * MUTATION} |")
    tot_t, tot_p, tot_m = 5 * t + KEYSTONE[0] + 5, 5 * p + KEYSTONE[1] + 15, 5 * m + KEYSTONE[2] + 5 * MARK[2] + 7 * MUTATION
    ry = yield_run(20, 35)
    A("")
    A(f"- In all: **{tot_t} trophies, {tot_p} place materials, {tot_m} mutant materials**, and one {RARE}.")
    A(f"- A run from threat 20 to 35 brings {ry[0]} trophies, {ry[1]:.0f} place materials and {ry[2]:.0f} mutant materials. So that build is about **{max(tot_p / ry[1], tot_m / ry[2]):.0f} such runs**, split over its places. The trophies are in hand after {tot_t / ry[0]:.0f}.")
    A("- The first two tiers ask for no mutant material and the first four for no trophy, so nothing waits on a boss a new kit cannot beat.")
    A("- **These amounts are a first setting.** What a finished build takes in today's game has not been measured. The unattended careers measure both, and one number scales every amount until the two agree. That is reported before release.")
    return "\n".join(L)


def places_table() -> str:
    L = ["| Theme | Health / armor / shield a level, now | Proposed | Toughness a level, now | Proposed |", "|---|---|---|---|---|"]
    for th in ("balanced", "armor", "shield", "health"):
        a, b = GROWTH_NOW[th], GROWTH_NEW[th]
        L.append(f"| {THEME_NAME[th]} | {a[0]}% / {a[1]}% / {a[2]}% | {b[0]}% / {b[1]}% / {b[2]}% | {100 * log_growth(a):.1f} | {100 * log_growth(b):.1f} |")
    return "\n".join(L)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "table"
    if cmd == "dump":
        dump()
    elif cmd == "table":
        print(table())
    elif cmd == "places":
        print(places_table())
    elif cmd == "json":
        d = data()
        out = {"kinds": KINDS, "drop_one_in": DROP_ONE_IN, "slot_kind": SLOT_KIND, "place_mat": PLACE_MAT, "trophy": TROPHY, "rare": RARE,
               "set_home": {s: home(d, s) for s in d["sets"]}, "key_theme": KEY_THEME, "mut_kind": MUT_KIND, "set_step": SET_STEP, "lane_step": LANE_STEP,
               "keystone": KEYSTONE, "mark": MARK, "mutation": MUTATION, "greater": GREATER, "per_five": PER_FIVE, "depth": DEPTH, "ichor": ICHOR, "cat_hour": CAT_HOUR}
        (HERE / "recipes.json").write_text(json.dumps(out, indent=1))
        print("wrote", HERE / "recipes.json")
