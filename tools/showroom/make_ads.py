"""v0.9.41: write the Showroom's builds into scripts/data/build_ads.gd from tools/showroom/builds0941.json
(build_search.py's picks and their lab figures) and the exotic table.
    python3 tools/showroom/make_ads.py
"""
from __future__ import annotations
import json
import re
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "balance"))
sys.path.insert(0, str(ROOT / "tools" / "exotics"))
import builds as B  # noqa: E402
OUT = Path(__file__).resolve().parent
SLOT_NAMES = {"line": "fuel line", "nozzle": "nozzle", "chassis": "chassis", "pump": "pump", "igniter": "igniter", "filter": "filter", "shroud": "shroud"}
FIVE = {"far": "Long Shot", "hot": "Blowoff", "low": "Second Helping", "swap": "Fresh Tank"}
# the brand each set's builds are sold under, and its pitch
BRAND = {
 "grease": ("Grease Monkey", "It starts as a spill and ends as a block party. Every kill is the next one's fuse."),
 "deep_fryer": ("Fry Station", "Get close, get them battered, and sell what's left by the crate."),
 "meltdown": ("Meltdown", "Long barrel, short temper. Two fuels meet on one mutant and the argument is loud."),
 "tesla": ("Coilworks", "Stand well back. It prefers to work from across the yard."),
 "boiler_room": ("Boiler Room", "Runs at a temperature the warranty calls 'ambitious' and likes it there."),
 "hellmouth": ("Hellmouth", "Found, not made. It wants the trigger held and it does not explain itself."),
 "glacier": ("Glacier Works", "A cool head, a full tank and all the time in the world."),
 "slow_cooker": ("Slow Cooker", "Set it, forget it, come back to dinner. Nothing here is in a hurry."),
 "bandolier": ("Bandolier", "Why choose a fuel? Wear all of them and let the mutants sort it out."),
 "moonshine_run": ("Moonshine Run", "A fresh tank is a fresh start, and this one starts fresh every two seconds."),
 "freezer": ("Walk-In Freezer", "Everything in the yard, kept at a brisk standstill."),
 "hot_plate": ("Hot Plate", "A little heat under everything, all the time."),
 "last_call": ("Last Call", "The bottom of the tank is where it does its best work."),
 "nutcracker": ("Nutcracker", "For the customer whose problems wear plating."),
 "oven_mitts": ("Oven Mitts", "Lets you handle the hot ones. Recommended for close company."),
 "potluck": ("Potluck", "Everyone brings a fuel. Nobody leaves hungry."),
 "test_kitchen": ("Test Kitchen", "Two fuels walk into a mutant. The results are peer-reviewed."),
 "whole_hog": ("Whole Hog", "Uses every part of the mutant, and then the next mutant."),
}
FUEL_LINE = {
 "fuel_lard": "Rendered Lard runs cool and sticks to flesh", "fuel_napalm": "Swamp Napalm sticks, spreads and burns the longest",
 "fuel_thermite": "Thermite Slurry runs hot and eats armor", "fuel_ion": "Ion Gel pops shields", "fuel_hooch": "Rocket Hooch burns hot, short and against everything",
 "fuel_rad": "Rad Syrup hits harder the longer it clings", "fuel_fryer": "Fryer Oil's kills come out fried and sell for more"}
TAG = {  # one line for each exotic rule
 "Rendering": "Nothing goes to waste, least of all them.", "Slip": "Mind the floor.", "Greased Feed": "It coughs. Stand clear.", "Gusher": "Never runs hot. Never runs out.",
 "Grease Bomb": "If it moves, light it. If it stops, stand back.", "Clarified": "Now gets under shields.", "Slick": "Everything it touches loses its footing.",
 "Never Dries": "Still burning from last Tuesday.", "Contagion": "Catching.", "Ferment": "Aged in the tank. Bites through plating.", "Glob Launcher": "Serving sizes have increased.",
 "Plague": "One gets it. Then they all get it.", "Seeps Through": "Shells are a suggestion.", "Tar Pit": "They check in. They don't check out.",
 "Smelter": "Armor is just fuel you haven't melted.", "Lance": "Thin, long and straight through.", "Heat Sink": "Burns its own fever.", "Forge Blast": "Hotter is better. Hottest is best.",
 "Spray": "One tin can opens the rest.", "Cracked Open": "Opens with a bang.", "Tempered": "Every plate it melts sharpens the next shot.",
 "Storm Line": "Weather included.", "Chain Lightning": "It keeps going after you stop aiming.", "Parallel Circuit": "Teaches your other fuel about shields.", "Pulse": "Hold. Hold. Now.",
 "EMP": "Pop one bubble, pop the room.", "Overload": "One shield goes and nobody moves.", "Static Field": "Keep your distance. It insists.",
 "Rocket Line": "Delivers to the thickest part of the crowd.", "Fireball": "Goes up. Takes the neighbours.", "Kick": "Mind the recoil. They won't.", "Redline": "The needle belongs in the red.",
 "Flashbang": "Every kill is a camera flash.", "Door-Kicker": "Knocks first. Loudly.", "Rocket Vent": "Overheating is a feature now.",
 "Half-Life": "It never quite goes away.", "Dirty Bomb": "Shares generously on the way out.", "Radiation Sickness": "They slow down. You don't.", "Dose": "It remembers every drop.",
 "Critical Mass": "Sixty stacks and counting down.", "Hard Glow": "Past half dead, it lights the rest.", "Glow": "Stand next to the glowing one. Go on.",
 "Seasoned Oil": "Ten thousand batches deep and still bubbling.", "Fry Basket": "Wide basket. Cooks the shell too.", "Fry Station": "The more you carry, the hotter it fries.",
 "Crispy": "Two seconds a side.", "Battered": "If it moves, batter it.", "Tenderise": "Softens the tough cuts for whatever comes next.", "Fried Stiff": "Golden brown and going nowhere.",
}
QUIP = "The exotic is the build. Accept no substitutes."


def gd(v, ind=2):
    if isinstance(v, str):
        return '"' + v.replace("\\", "\\\\").replace('"', '\\"') + '"'
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return ("%.2f" % v) if isinstance(v, float) else str(v)
    if isinstance(v, list):
        return "[" + ", ".join(gd(x) for x in v) + "]"
    if isinstance(v, dict):
        return "{" + ", ".join('"%s": %s' % (k, gd(x)) for k, x in v.items()) + "}"
    raise TypeError(v)


def exotic_table() -> dict:
    src = (ROOT / "scripts/data/exotic_table.gd").read_text()
    out = {}
    for m in re.finditer(r'"(exo_\w+)": \{"rule": "([^"]+)", "text": "((?:[^"\\]|\\.)*)"', src):
        out[m.group(1)] = (m.group(2), m.group(3).replace('\\"', '"'))
    return out


def exotic_name(xid: str) -> str:
    words = {"lard": ["Tallow", "Drippings", "Schmaltz"], "napalm": ["Bog", "Jelly", "Swamp-King"], "thermite": ["Slag", "Crucible", "Forge-Heart"],
             "ion": ["Static", "Capacitor", "Storm"], "hooch": ["Mash", "Moonshine", "Rocket"], "rad": ["Glowing", "Isotope", "Half-Life"],
             "fryer": ["Batter", "Crackling", "Deep-Fry"]}
    nouns = {"line": ["Vein", "Artery", "Aorta"], "nozzle": ["Spout", "Maw", "Throat"], "chassis": ["Cradle", "Throne", "Altar"],
             "pump": ["Plunger", "Bellows", "Heart"], "igniter": ["Wick", "Striker", "Crown"], "filter": ["Strainer", "Sieve", "Kidney"],
             "shroud": ["Mitt", "Mantle", "Carapace"]}
    _, w, slot, r = xid.split("_")
    return "%s %s" % (words[w][int(r) - 1], nouns[slot][int(r) - 1])


def make(b: dict, C: dict, X: dict) -> dict:
    sid = b["set"]
    s = C["sets"][sid]
    brand, pitch = BRAND[sid]
    xid, xslot = b["exo"]
    rule, rtext = X[xid]
    f0, rest = b["fuels"][0], b["fuels"][1:]
    fname = lambda f: C["fuels"][f]["name"]
    dest = C["destinations"][b["dest"]]["name"]
    bal = C.get("balance", {})
    five = ""
    if sid in ("grease", "deep_fryer"):
        five = " Five pieces: the FLARE-UP, a chance for a close volley to hit harder and cost no fuel."
    elif sid in {"meltdown": 1, "tesla": 1, "boiler_room": 1, "hellmouth": 1, "glacier": 1, "slow_cooker": 1, "bandolier": 1, "moonshine_run": 1}:
        kind = {"meltdown": "far", "tesla": "far", "boiler_room": "hot", "hellmouth": "hot", "glacier": "low", "slow_cooker": "low", "bandolier": "swap", "moonshine_run": "swap"}[sid]
        five = " Five pieces: %s." % FIVE[kind].upper()
    bon = s["bonus"]
    how = ["%s set, five pieces: %s; %s; %s.%s" % (s["name"], bon["2"]["text"], bon["3"]["text"], bon["4"]["text"], five)]
    if b.get("key"):
        k = C["keystones"][b["key"][1]]
        how.append("%s keystone (%s): %s. %s." % (k["name"], SLOT_NAMES[k["slot"]], k["rule"].rstrip("."), k["cost_text"].rstrip(".")))
    else:
        how.append("No keystone: every slot does its own lane's work.")
    how.append("%s, the exotic (%s): %s. %s." % (exotic_name(xid), SLOT_NAMES[xslot], rule.upper(), rtext.rstrip(".")))
    how.append("%s. With it, %s. Home: the %s." % (FUEL_LINE[f0], " and ".join(fname(f) for f in rest), dest))
    lanes = []
    for slot, lane in b["lanes"].items():
        if b.get("key") and slot == b["key"][0]:
            continue
        a = C["archetypes"][lane]
        lanes.append("%s %s (%s)" % (a["name"], SLOT_NAMES[slot], a["benefit"]))
    how.append("The pieces sit on: " + ", ".join(lanes) + ".")
    ad = {"id": b["id"], "product": "%s %s" % (brand, rule), "arch": b["arch"], "tagline": TAG[rule],
          "pitch": "%s This one runs %s and is built around the %s." % (pitch, fname(f0), exotic_name(xid)),
          "how": how, "set": sid, "dest": b["dest"], "fuels": b["fuels"], "lanes": b["lanes"], "key": b.get("key") or [], "aff": b["aff"],
          "lab": float(b["lab"]), "lab5": float(b["lab5"]), "upgrade": {"exotic": xid, "gain": float(b["exo_gain"]), "quip": QUIP}}
    return ad


def main() -> None:
    C = B.content()
    X = exotic_table()
    builds = json.load(open(OUT / (sys.argv[1] if len(sys.argv) > 1 else "builds0941.json")))
    order = ["Brawler", "Lancer", "Furnace", "Miser", "Juggler"]
    builds.sort(key=lambda b: (order.index(b["arch"]), b["set"], b["id"]))
    L = ["const ADS := ["]
    for b in builds:
        ad = make(b, C, X)
        L.append("\t{")
        L.append('\t\t"id": %s, "product": %s, "arch": %s,' % (gd(ad["id"]), gd(ad["product"]), gd(ad["arch"])))
        L.append('\t\t"tagline": %s,' % gd(ad["tagline"]))
        L.append('\t\t"pitch": %s,' % gd(ad["pitch"]))
        L.append('\t\t"how": [')
        for h in ad["how"]:
            L.append("\t\t\t%s," % gd(h))
        L.append("\t\t],")
        L.append('\t\t"set": %s, "dest": %s, "fuels": %s,' % (gd(ad["set"]), gd(ad["dest"]), gd(ad["fuels"])))
        L.append('\t\t"lanes": %s,' % gd(ad["lanes"]))
        L.append('\t\t"key": %s, "aff": %s,' % (gd(ad["key"]), gd(ad["aff"])))
        L.append('\t\t"lab": %s, "lab5": %s, "upgrade": %s,' % (gd(ad["lab"]), gd(ad["lab5"]), gd(ad["upgrade"])))
        L.append("\t},")
    L.append("]")
    p = ROOT / "scripts/data/build_ads.gd"
    src = p.read_text()
    i = src.index("const ADS := [")
    j = src.index("\n\n\nstatic func all()")
    p.write_text(src[:i] + "\n".join(L) + src[j:])
    json.dump([b["id"] for b in builds], open(OUT / "ad_ids0941.json", "w"))
    print(len(builds), "ads written")


if __name__ == "__main__":
    main()
