"""Synergy model: what each set, keystone and exotic feeds, needs and breaks, read from the game's own rules
(v0.9.99). Every combination is scored by how its three pieces feed each other and where one cancels another.

Tags (the vocabulary):
  close     wants mutants close (front rank / within ~220-280 px)
  far       wants mutants far (beyond 300 px, the far end of the flame, outside the cone)
  hot       wants the gun hot (above half heat, or overheating)
  cool      keeps the gun cool or makes no heat (works against "hot")
  linger    needs stacks to stay on a mutant and burn over time (counts, ages, spreads, burn time)
  flash     lands every burn at once: nothing lingers (Flashpoint)
  tanks     needs or rewards several tanks / fuels at once
  swap      rewards swapping tanks
  allfire   fires every tank at once: no swaps happen (Gatling Drum)
  react     fuel reactions
  shells    works on shields and armor (breaks, bites, bursts)
  bitefix   lifts a fuel's bad bite on shields/armor (the job Can Opener does for every fuel)
  kills     triggers on kills / deaths
  crowd     spreads damage or stacks across a crowd
  single    piles onto one target (elites, bosses, the biggest mutant)
  cc        slows, stuns or freezes
  wantcc    pays off on slowed / stunned / frozen mutants
  amp       "+X% from everything" on a mutant: multiplies every channel
  stacks    multiplies stack damage
  narrow    narrows the cone
  wide      widens the cone
  econ      pays in loot or money, not damage
  survive   keeps the pig alive, not damage
"""

# ------------------------------------------------------------------ the pieces
# provides: what it pushes; needs: what must be true for it to pay off (a list of tags, any one of which counts)
SETS = {
    "bandolier":     {"provides": ["tanks", "swap"], "needs": ["tanks"], "channel": "stacks",
                      "why": "+1 mount; swapping gives +50% stack damage; Fresh Tank five"},
    "boiler_room":   {"provides": ["hot", "stacks"], "needs": ["hot"], "channel": "stacks",
                      "why": "stacks +1.2% per 1% heat; Pressure Cooker at 100% heat; Blowoff at 50%+ heat"},
    "deep_fryer":    {"provides": ["close", "stacks"], "needs": ["close"], "channel": "stacks",
                      "why": "+150% within 220 px; Battered close; Flare-up close"},
    "freezer":       {"provides": ["cc", "kills", "wantcc"], "needs": ["linger", "wantcc"], "channel": "blasts",
                      "why": "burning mutants slow and freeze; Shatter on frozen kills; Cold Snap x2 on slowed/stunned"},
    "glacier":       {"provides": ["cool", "cc"], "needs": [], "channel": "stacks",
                      "why": "gun cools 50% faster; burning slows 30%; Cold Start pays for idle time"},
    "grease":        {"provides": ["kills", "crowd", "close", "stacks"], "needs": [], "channel": "blasts",
                      "why": "kills splash and explode; Flare-up close"},
    "hellmouth":     {"provides": ["stacks", "hot", "linger"], "needs": ["hot"], "channel": "stacks",
                      "why": "+220% all fuels; stacks stop expiring in the cone; Blowoff at 50%+ heat"},
    "hot_plate":     {"provides": ["far", "cc", "crowd"], "needs": ["far"], "channel": "patches",
                      "why": "burning patches at the far end; Sear on the far half of the reach"},
    "last_call":     {"provides": ["econ", "cool"], "needs": [], "channel": "econ",
                      "why": "horn windows pay x4; no heat while the truck starts; One More Round"},
    "meltdown":      {"provides": ["far", "single", "linger"], "needs": ["linger", "single"], "channel": "stacks",
                      "why": "+25% vs elites, stacks x2 on them; +20% beyond 300 px; Critical Mass at 30+ stacks; ages Rad faster"},
    "moonshine_run": {"provides": ["swap", "tanks"], "needs": ["swap"], "channel": "stacks",
                      "why": "swap time -25%, swap flow burst, Still Hot (the fuel fired before)"},
    "nutcracker":    {"provides": ["shells", "crowd"], "needs": ["shells"], "channel": "blasts",
                      "why": "+40% vs shells; shell breaks burst and chain; Seam x3 while a shell is up"},
    "oven_mitts":    {"provides": ["survive", "close", "cc"], "needs": ["linger"], "channel": "survive",
                      "why": "Cooked: 30+ stacks and a mutant can't bite; Hot Handle close"},
    "potluck":       {"provides": ["crowd", "linger"], "needs": ["linger"], "channel": "spread",
                      "why": "burning mutants pass stacks; Patient Zero shares half; Heaped Plate at 20+ stacks"},
    "slow_cooker":   {"provides": ["linger", "stacks"], "needs": ["linger"], "channel": "stacks",
                      "why": "+25% burn time; stacks outside the cone +45%/+25%; Simmer; Second Helping"},
    "tesla":         {"provides": ["crowd", "shells", "far"], "needs": [], "channel": "chain",
                      "why": "+30% vs shields, stun on a break; Arc chains every hit to 6; Long Shot"},
    "test_kitchen":  {"provides": ["react", "crowd"], "needs": ["tanks", "linger"], "channel": "reactions",
                      "why": "reactions land 5-23% of everything burning; chain reactions; Eureka"},
    "whole_hog":     {"provides": ["econ", "single"], "needs": [], "channel": "econ",
                      "why": "kills drop materials; elites and bosses drop twice; Prime Cut x2 on elites"},
}

KEYS = {
    "can_opener":       {"provides": ["bitefix", "shells"], "needs": [], "channel": "all",
                         "why": "every fuel takes its best multiplier on everything, +30%"},
    "double_distill":   {"provides": ["stacks"], "needs": [], "channel": "stacks",
                         "why": "every stack x2, 25% more fuel a unit"},
    "feeding_frenzy":   {"provides": ["kills", "close", "wide"], "needs": ["kills", "close"], "channel": "stacks",
                         "why": "kill streak up to +250%; Bloom: cone x2, +220% within 280 px"},
    "fever_grip":       {"provides": ["hot"], "needs": ["hot"], "channel": "stacks",
                         "why": "+25% stack damage per 5% heat, heat cap +40%"},
    "flashpoint":       {"provides": ["flash", "close"], "needs": [], "channel": "flashpoint",
                         "why": "a stack's whole burn lands at once (x1.4, x2.8 close); nothing lingers"},
    "gatling_drum":     {"provides": ["allfire", "tanks"], "needs": ["tanks"], "channel": "stacks",
                         "why": "every unit fires from every tank at once (x0.6 each)"},
    "reaction_chamber": {"provides": ["react"], "needs": ["tanks", "react"], "channel": "reactions",
                         "why": "reactions +300%"},
}

# exotics by rule name
EXOS = {
    # Fryer Oil
    "Fry Station":   {"provides": ["stacks"], "needs": [], "why": "Fryer +90% and more per raw cut"},
    "Tenderise":     {"provides": ["shells", "amp"], "needs": ["shells"], "why": "a shell Fryer touched takes +400% from every fuel"},
    "Battered":      {"provides": ["single", "stacks"], "needs": ["linger"], "why": "the longer in the oil, the harder (+600%)"},
    "Seasoned Oil":  {"provides": ["kills", "stacks"], "needs": ["kills"], "why": "every Fryer kill +6% Fryer damage this run"},
    "Fry Basket":    {"provides": ["wide", "bitefix"], "needs": [], "why": "cone +25%, Fryer bites shells x1.4"},
    "Crispy":        {"provides": ["amp", "kills"], "needs": ["linger"], "why": "1.5 s in the oil: +400% from everything, shatters"},
    "Fried Stiff":   {"provides": ["cc"], "needs": [], "why": "slowed 60% for 3 s"},
    # Rocket Hooch
    "Kick":          {"provides": ["crowd", "cc"], "needs": [], "why": "every 50 units: 36 stacks and a stun on the cone"},
    "Door-Kicker":   {"provides": ["shells", "crowd", "cc"], "needs": ["shells"], "why": "a shell Hooch breaks blows in: 50 stacks nearby"},
    "Flashbang":     {"provides": ["kills", "cc"], "needs": ["kills"], "why": "a Hooch kill staggers and leaves 4 stacks nearby"},
    "Rocket Line":   {"provides": ["crowd", "cc", "far"], "needs": [], "why": "every 3 s: 80 stacks and a stun on the thickest knot"},
    "Fireball":      {"provides": ["kills", "crowd"], "needs": ["kills", "linger"], "why": "a Hooch death throws 75% of its Hooch around"},
    "Redline":       {"provides": ["hot", "stacks"], "needs": ["hot"], "why": "past half heat up to +300%; heats 25% faster"},
    "Rocket Vent":   {"provides": ["crowd", "cc", "hot"], "needs": ["hot"], "why": "an overheat dumps 160 stacks and a 2 s stun"},
    # Ion Gel
    "Parallel Circuit": {"provides": ["bitefix", "tanks", "shells"], "needs": ["tanks"], "why": "Ion bites everything like shields; your other fuel bites shields x3"},
    "Overload":      {"provides": ["shells", "amp", "cc"], "needs": ["shells"], "why": "a popped shield stuns 110 px; +100% from everything"},
    "EMP":           {"provides": ["shells", "crowd"], "needs": ["shells"], "why": "a popped shield deals 40% of it around, shields first"},
    "Storm Line":    {"provides": ["crowd", "cc"], "needs": [], "why": "every 3 s: 60 stacks and a stun within 320 px"},
    "Chain Lightning": {"provides": ["crowd", "cc", "far"], "needs": [], "why": "arcs to 10 more mutants at x14, stun"},
    "Pulse":         {"provides": ["stacks", "cc", "wide"], "needs": [], "why": "charges 2 s, fires a double cone +150%"},
    "Static Field":  {"provides": ["close", "crowd", "cc"], "needs": [], "why": "every 2.5 s: 35 stacks and a stun within 300 px of the pig"},
    # Rendered Lard
    "Greased Feed":  {"provides": ["cc"], "needs": [], "why": "every 4 s: 12 stacks, a stun and a 60% slow on the cone"},
    "Clarified":     {"provides": ["bitefix"], "needs": [], "why": "Lard bites shields x2, armor x1"},
    "Grease Bomb":   {"provides": ["kills", "crowd"], "needs": ["kills", "linger"], "why": "a Lard death bursts what it carried"},
    "Rendering":     {"provides": ["bitefix", "kills"], "needs": [], "why": "Lard bites armor x2, shields x1; Lard deaths refill"},
    "Slip":          {"provides": ["cc"], "needs": [], "why": "1.5 s stun, again every 3 s"},
    "Gusher":        {"provides": ["cool", "bitefix"], "needs": [], "why": "Lard adds no heat, flows +100%, bites shells x1"},
    "Slick":         {"provides": ["cc", "amp"], "needs": [], "why": "anything hit: 50% slow, +30% from everything"},
    # Swamp Napalm
    "Ferment":       {"provides": ["bitefix"], "needs": [], "why": "Napalm bites shells x1.3"},
    "Seeps Through": {"provides": ["shells", "linger"], "needs": ["linger"], "why": "burns the health under a shell at 15%; +40% on bare"},
    "Plague":        {"provides": ["kills", "crowd", "linger"], "needs": ["kills", "linger"], "why": "a Napalm death passes all its stacks on"},
    "Never Dries":   {"provides": ["linger", "single", "stacks"], "needs": ["linger"], "why": "new stacks reset the burn; +3% a stack, up to +200%"},
    "Contagion":     {"provides": ["crowd", "linger"], "needs": ["linger"], "why": "a burning mutant passes 4 stacks a second to those touching"},
    "Glob Launcher": {"provides": ["stacks", "crowd", "cc"], "needs": [], "why": "twice a second a x3 glob on a 150 px splat"},
    "Tar Pit":       {"provides": ["cc", "survive"], "needs": ["linger"], "why": "6% slow a stack, up to 55%; stuck mutants miss"},
    # Rad Syrup
    "Radiation Sickness": {"provides": ["amp", "cc", "single"], "needs": [], "why": "sickens every 2 s: slower and +48% from everything, to +200%"},
    "Hard Glow":     {"provides": ["amp", "cc", "crowd"], "needs": ["linger"], "why": "under half health: stun, +100% from everything, 80 stacks nearby"},
    "Critical Mass": {"provides": ["crowd", "single"], "needs": ["linger"], "why": "at 60 Rad stacks: everything left bursts around"},
    "Half-Life":     {"provides": ["linger"], "needs": ["linger"], "why": "Rad burns x4 as long and ages x2 as fast"},
    "Dirty Bomb":    {"provides": ["kills", "crowd"], "needs": ["kills", "linger"], "why": "a Rad death throws 34% of its stacks and 110 fresh onto 3"},
    "Dose":          {"provides": ["single", "stacks"], "needs": [], "why": "every Rad stack ever landed: +10% Rad on it, to +400%"},
    "Glow":          {"provides": ["crowd", "linger"], "needs": ["linger"], "why": "passes 8 stacks a second to mutants within 90 px"},
    # Thermite Slurry
    "Heat Sink":     {"provides": ["hot", "stacks"], "needs": ["hot"], "why": "above half heat burns heat for fuel, +50%"},
    "Cracked Open":  {"provides": ["shells", "amp", "cc", "single"], "needs": ["shells"], "why": "armor it breaks: stun 160 px, +200% from everything for good"},
    "Spray":         {"provides": ["shells", "crowd"], "needs": ["shells"], "why": "armor it breaks sprays 150% onto armor nearby"},
    "Smelter":       {"provides": ["shells", "amp", "stacks"], "needs": ["shells"], "why": "Thermite +100%; broken armor: refill, 40 stacks, +300% from everything"},
    "Lance":         {"provides": ["narrow", "far", "shells", "stacks"], "needs": [], "why": "cone x0.67, reach +40%, +60%, armor x3.5"},
    "Forge Blast":   {"provides": ["hot", "stacks"], "needs": ["hot"], "why": "the hotter the gun, up to +200%; heats 20% faster"},
    "Tempered":      {"provides": ["shells", "stacks"], "needs": ["shells"], "why": "each armor broken: the next 160 units +220%"},
}

# fuels: what the fuel itself brings
FUEL = {
    "fuel_fryer":    {"provides": ["hot"], "why": "heat 1.3"},
    "fuel_hooch":    {"provides": ["hot"], "why": "heat 1.5, short burn (0.6)", "short": True},
    "fuel_ion":      {"provides": ["shells"], "why": "shields x2.2"},
    "fuel_lard":     {"provides": ["cool"], "why": "heat 0.6"},
    "fuel_napalm":   {"provides": ["linger"], "why": "burn 1.6"},
    "fuel_rad":      {"provides": ["linger"], "why": "burn 1.4, ages"},
    "fuel_thermite": {"provides": ["shells", "hot"], "why": "armor x2.0, heat 1.2"},
}

# ------------------------------------------------------------------ what cancels what
# (a, b, severity, reason): a is a tag one piece provides, b a tag another piece needs or provides
HARD, SOFT = "hard", "soft"
CONFLICTS = [
    # Flashpoint leaves nothing on a mutant
    ("flash", "linger", HARD, "Flashpoint lands every burn at once, so nothing lingers for {b} to use"),
    ("flash", "react", HARD, "Flashpoint leaves no fuel on a mutant for another to react with ({b})"),
    # heat
    ("cool", "hot", SOFT, "{a} keeps the gun cool, {b} wants it hot"),
    # Gatling never swaps
    ("allfire", "swap", HARD, "Gatling Drum fires every tank at once, so {b}'s swap bonuses never happen"),
    # one fix twice
    ("bitefix", "bitefix", HARD, "Can Opener already gives every fuel its best bite: {b}'s bite fix does nothing"),
    # range
    ("close", "far", SOFT, "{a} wants mutants close, {b} wants them far"),
    ("narrow", "close", SOFT, "{a} narrows the cone, {b} wants a wide front"),
    ("narrow", "wide", SOFT, "{a} narrows the cone, {b} widens it"),
]

# what feeds what (a provides, b needs or shares)
FEEDS = [
    ("hot", "hot", 2, "both run hot"),
    ("linger", "linger", 2, "long burns feed each other"),
    ("kills", "kills", 2, "kills set off kills"),
    ("crowd", "crowd", 1, "both spread through a crowd"),
    ("shells", "shells", 2, "both work the shells"),
    ("bitefix", "shells", 1, "a better bite breaks shells sooner"),
    ("cc", "wantcc", 3, "its slows and stuns turn on the other's bonus"),
    ("tanks", "tanks", 2, "both want several fuels"),
    ("react", "react", 3, "reactions on reactions"),
    ("single", "single", 1, "both pile onto one target"),
    ("close", "close", 2, "both fight up close"),
    ("far", "far", 2, "both fight at range"),
    ("amp", "stacks", 1, "\"from everything\" multiplies the stacks"),
    ("amp", "react", 1, "\"from everything\" multiplies the reactions"),
    ("swap", "swap", 2, "both reward swaps"),
    ("cc", "far", 1, "slows keep them at range longer"),
]

# ------------------------------------------------------------------ scoring
import csv, json, collections
C = json.load(open("/tmp/combo/combo.json"))
CORE_COOL = {"glacier"}            # the one strong cooler: a hard clash with a build that needs heat


def piece(kind, id_):
    if kind == "set":
        d = dict(SETS[id_]); d["name"] = C["sets"][id_]["name"]
    elif kind == "key":
        d = dict(KEYS[id_]); d["name"] = C["keystones"][id_]["name"]
    else:
        x = C["exotics"][id_]
        d = dict(EXOS[x["rule"]]); d["name"] = x["name"]
        fu = FUEL[x["fuel"]]
        d["fuel"] = x["fuel"]
        d["fuel_provides"] = fu["provides"]
        d["short"] = fu.get("short", False)
    d["kind"] = kind
    d["id"] = id_
    return d


def judge(s, k, e):
    P = [piece("set", s), piece("key", k), piece("exo", e)]
    feeds, clashes = [], []
    score = 0
    for i in range(3):
        for j in range(3):
            if i == j:
                continue
            A, B = P[i], P[j]
            prov = set(A["provides"]) | set(A.get("fuel_provides", []))
            for a, b, sev, why in CONFLICTS:
                if a not in A["provides"]:
                    continue
                if a == b and j < i:
                    continue
                hit = None
                if b in B["needs"]:
                    hit = sev if B["needs"][0] == b else SOFT
                elif b in B["provides"]:
                    hit = SOFT if a != b else sev
                if not hit:
                    continue
                if a == "bitefix":
                    hit = HARD if B["provides"] == ["bitefix"] or A["provides"] == ["bitefix"] else SOFT
                if a == "cool":
                    hit = HARD if A["id"] in CORE_COOL and b in B["needs"][:1] else SOFT
                clashes.append((hit, why.format(a=A["name"], b=B["name"])))
            if i < j:
                for a, b, w, why in FEEDS:
                    for X, Y in ((A, B), (B, A)):
                        px = set(X["provides"]) | (set(X.get("fuel_provides", [])) if a in ("hot", "shells", "linger") else set())
                        if a in px and (b in Y["needs"] or b in Y["provides"]):
                            ww = w + (1 if b in Y["needs"] else 0)
                            score += ww
                            feeds.append((ww, "%s + %s: %s" % (X["name"], Y["name"], why)))
                            break
    # specials
    S, K, X = P
    if s == "meltdown" and X.get("fuel") == "fuel_rad":
        score += 2; feeds.append((2, "Meltdown ages Rad Syrup 25% faster"))
    if k == "gatling_drum" and s == "bandolier":
        score += 4; feeds.append((4, "Bandolier's extra mount is one more tank for Gatling Drum to fire"))
    if k == "gatling_drum" and s == "test_kitchen":
        score += 3; feeds.append((3, "Gatling Drum fires every fuel at once: reactions on every mutant"))
    if X.get("short") and ("linger" in S["needs"][:1]):
        clashes.append((SOFT, "%s is Rocket Hooch, whose burn is short: %s wants long burns" % (X["name"], S["name"])))
    if s in ("last_call", "whole_hog"):
        feeds.append((0, "%s pays in loot and money, not damage" % S["name"]))
    # dedupe
    seen = set(); fl = []
    for w, t in sorted(feeds, key=lambda t: -t[0]):
        if t not in seen:
            seen.add(t); fl.append((w, t))
    cl = sorted(set(clashes), key=lambda t: (t[0] != HARD, t[1]))
    hard = any(c[0] == HARD for c in cl)
    soft = sum(1 for c in cl if c[0] == SOFT)
    if hard:
        verdict = "Skip: one piece cancels another"
    elif soft and score < 2 * soft:
        verdict = "Weak: works against itself"
    elif score >= 8:
        verdict = "Strong: feeds itself"
    elif score >= 4:
        verdict = "Some links"
    else:
        verdict = "Little link"
    return {"score": score - 2 * soft, "raw": score, "verdict": verdict, "feeds": fl, "clashes": cl}


if __name__ == "__main__":
    R = list(csv.DictReader(open("/tmp/combo/combos.csv")))
    name2 = {}
    for s, v in C["sets"].items(): name2[("set", v["name"])] = s
    for k, v in C["keystones"].items(): name2[("key", v["name"])] = k
    for e, v in C["exotics"].items(): name2[("exo", v["name"])] = e
    out = []
    for r in R:
        j = judge(name2[("set", r["Set"])], name2[("key", r["Keystone"])], name2[("exo", r["Exotic"])])
        out.append(j)
    json.dump(out, open("/tmp/combo/synergy.json", "w"))
    print(collections.Counter(o["verdict"] for o in out))
    cross = collections.Counter((o["verdict"], r["Status"]) for o, r in zip(out, R))
    for k, v in sorted(cross.items()): print(k, v)
