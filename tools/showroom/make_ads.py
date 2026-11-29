"""v0.9.41: write the Showroom's builds into scripts/data/build_ads.gd from tools/showroom/builds0996.json (v0.9.96: the lab figures flown again; v0.9.90: Boiler Room Hooch's new kit; v0.9.88: Bandolier Thermite's; pass another file to use it)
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
BRAND = {  # v0.9.69: every pitch rewritten against the sets as they are now
 "grease": ("Grease Monkey", "One goes up, and the blast lights the ones beside it. Sold to people who like a crowd."),
 "deep_fryer": ("Fry Station", "Works at arm's length and nowhere else. The closer they get, the worse it goes for them, and the meat sells itself."),
 "meltdown": ("Meltdown", "A long barrel with a grudge against anything big. Elites and bosses get the gun's full attention, twice over."),
 "tesla": ("Coilworks", "One hit, seven mutants. And when there is only one left standing, the arc comes back for it."),
 "boiler_room": ("Boiler Room", "The hotter it runs the harder it hits, and at the top of the gauge it gets three seconds the warranty does not mention."),
 "hellmouth": ("Hellmouth", "Found, not made. Nothing it lights goes out while you keep it in the flame."),
 "glacier": ("Glacier Works", "Cools in half the time and hits hardest after a rest. For the patient."),
 "slow_cooker": ("Slow Cooker", "Paint them once and look away. It does its best work on whatever you are not aiming at."),
 "bandolier": ("Bandolier", "A fourth tank and no time lost changing between them. Every swap hits harder than the last shot did."),
 "moonshine_run": ("Moonshine Run", "Bigger tanks, faster hands, and every second shot carries a taste of the fuel before it."),
 "freezer": ("Walk-In Freezer", "They slow, they stop, and the ones that die frozen take a piece of the neighbours with them."),
 "hot_plate": ("Hot Plate", "Leaves the ground burning where your flame ends, and keeps it burning for as long as you feed it."),
 "last_call": ("Last Call", "Earns its keep in the last half minute. A longer horn, a cold gun while the engine turns over, and then the horn again."),
 "nutcracker": ("Nutcracker", "Break one shell and the ones next to it crack. Break those and it keeps going."),
 "oven_mitts": ("Oven Mitts", "For when they reach you anyway. The well-done ones cannot bite, and one killing blow a run does not count."),
 "potluck": ("Potluck", "Light one and it passes the plate. The hungriest mutant in the yard feeds everything near it."),
 "test_kitchen": ("Test Kitchen", "Two fuels on one mutant is an experiment. This set publishes the results on the two beside it."),
 "whole_hog": ("Whole Hog", "Every kill drops its materials and every boss pays twice. It fights for the haul."),
}
FUEL_LINE = {
 "fuel_lard": "Rendered Lard runs cool and sticks to flesh", "fuel_napalm": "Swamp Napalm sticks, spreads and burns the longest",
 "fuel_thermite": "Thermite Slurry runs hot and eats armor", "fuel_ion": "Ion Gel pops shields", "fuel_hooch": "Rocket Hooch burns hot, short and against everything",
 "fuel_rad": "Rad Syrup hits harder the longer it clings", "fuel_fryer": "Fryer Oil's kills come out fried and sell for more"}
TAG = {  # one line for each exotic rule
 "Rendering": "The big ones fill the tank back up.", "Slip": "Mind the floor.", "Greased Feed": "Every four seconds it clears its throat.", "Gusher": "Never runs hot. Never runs out.",
 "Grease Bomb": "If it moves, light it. If it stops, stand back.", "Clarified": "Now gets under shields.", "Slick": "Whatever you hit loses its footing and its nerve.",
 "Never Dries": "Still burning from last Tuesday.", "Contagion": "Catching.", "Ferment": "Aged in the tank until it eats plating.", "Glob Launcher": "Serving sizes have increased.",
 "Plague": "One gets it. Then they all get it.", "Seeps Through": "Burns what is under the shell first.", "Tar Pit": "Stuck fast, and swinging at nothing.",
 "Smelter": "Armor is just fuel you haven't melted.", "Lance": "Narrow, long, and through the plating.", "Heat Sink": "Past half heat it burns the fever, not the fuel.", "Forge Blast": "Hotter is better. Hottest is best.",
 "Spray": "The armor it melts lands on the next one.", "Cracked Open": "One plate goes and the rest follow.", "Tempered": "Every plate it breaks sharpens the next tank.",
 "Storm Line": "Weather included.", "Chain Lightning": "It keeps going after you stop aiming.", "Parallel Circuit": "Teaches your other fuel about shields.", "Pulse": "Two seconds of nothing, then all of it.",
 "EMP": "Pop one shield and the room hears about it.", "Overload": "One shield goes and nobody moves.", "Static Field": "Personal space, enforced every two and a half seconds.",
 "Rocket Line": "Delivers to the thickest part of the crowd.", "Fireball": "The dead ones do the rest.", "Kick": "Fifty units in, the tank has an opinion.", "Redline": "The needle belongs in the red.",
 "Flashbang": "Every kill is a camera flash.", "Door-Kicker": "Knocks first. Loudly.", "Rocket Vent": "Overheat forward.",
 "Half-Life": "It never quite goes away.", "Dirty Bomb": "Leaves everything it had to three neighbours.", "Radiation Sickness": "One dose. It only gets worse for them.", "Dose": "It remembers every drop.",
 "Critical Mass": "Sixty stacks and counting down.", "Hard Glow": "Past half dead, it lights the rest.", "Glow": "Stand next to the glowing one. Go on.",
 "Seasoned Oil": "Ten thousand batches deep and still bubbling.", "Fry Basket": "Wide basket. Cooks the shell too.", "Fry Station": "The more you carry, the hotter it fries.",
 "Crispy": "Two seconds a side.", "Battered": "If it moves, batter it.", "Tenderise": "Softens the tough cuts for whatever comes next.", "Fried Stiff": "Golden, crisp and not going anywhere.",
}
QUIP = "The exotic is the build. Accept no substitutes."
# v0.9.69: how to fire a build, by its keystone (and a second line by what else it carries)
FIRE = {
 "flashpoint": "Short volleys at whatever is closest. The whole burn lands at once, and double on the six nearest.",
 "gatling_drum": "Every tank fires at once and the gun heats twice as fast. Fire in bursts and let it cool between them.",
 "reaction_chamber": "Keep changing tanks on the same mutants. The reactions are the damage.",
 "fever_grip": "Run it hot and never to the top. Damage climbs with the heat, and a lockout lasts twice as long.",
 "feeding_frenzy": "Keep the kills coming inside 280 px. Six seconds without one and the streak drains.",
 "can_opener": "Hold the flame on one target until it drops. Stacks pile up, and the fuel bites every pool alike.",
 "double_distill": "Hold the flame and watch the tank. Every stack hits double and every unit costs a quarter more.",
}
FIRE_MORE = {"lance": " Stand off: it pays beyond 450 px.", "bloom": " Let them come inside 280 px first."}
CHANNEL_NAMES = {"burn:gun": "gun stacks", "burn:set": "set stacks", "burn:exotic": "exotic stacks", "burn:reaction": "reaction stacks", "burn:gear": "gear stacks", "burn:spread": "spread stacks",
                 "flash": "Flashpoint", "blast": "blasts", "reaction": "reactions", "exotic": "the exotic", "set": "the set", "gear": "gear", "overkill": "overkill"}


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
    home_dest = dest if dest.startswith("The ") else ("the " + dest)
    how.append("%s. With it, %s. Home: %s." % (FUEL_LINE[f0], " and ".join(fname(f) for f in rest), home_dest))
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
          "lab": float(b["lab"]), "lab5": float(b["lab5"]), "upgrade": {"exotic": xid, "gain": float(b["exo_gain"]), "quip": QUIP},
          "fire": FIRE[b["key"][1]] + FIRE_MORE.get(b["lanes"]["nozzle"], ""),
          "channels": [[CHANNEL_NAMES.get(k, k), int(v)] for k, v in b.get("channels", [])]}
    return ad


def main() -> None:
    C = B.content()
    X = exotic_table()
    builds = json.load(open(OUT / (sys.argv[1] if len(sys.argv) > 1 else "builds0996.json")))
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
        L.append('\t\t"fire": %s, "channels": %s,' % (gd(ad["fire"]), gd(ad["channels"])))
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
