"""Draft 3: the list settled by survey 2, and the rubric applied to today's pieces (a first pass, under the
set homes, fuel leans and kit shape that survey 3 asks about)."""
import collections
import data as D, data2 as E

C, K = D.C, D.K
SHORT = {"Rendered Lard": "Lard", "Swamp Napalm": "Napalm", "Thermite Slurry": "Thermite", "Rocket Hooch": "Hooch"}

S2 = [
 ("A1", "What 'an archetype for each fuel' means", "Seven of the fifteen are a fuel's own; the other eight work with any fuel", True),
 ("A2", "A rule for every fuel", "Every fuel gets one rule of its own, and its archetype is built on it", True),
 ("A3", "Lard's own archetype", "Stacker", True), ("A4", "Napalm's own archetype", "Blanket", True), ("A5", "Thermite's own archetype", "Breaker", True),
 ("A6", "Ion Gel's own archetype", "Charger", True), ("A7", "Hooch's own archetype", "Flash", True), ("A8", "Rad Syrup's own archetype", "Slow Burn", True),
 ("A9", "Fryer Oil's own archetype", "Frenzy", True),
 ("B1", "The wide stacker: what it is paid for", "The number of mutants alight", True),
 ("B2", "Slow Burn and the Hunter", "Two archetypes in one family, sharing reach; Slow Burn needs no far bonus", True),
 ("B3", "The Brawler's engine", "How many mutants are close", True),
 ("B4", "What keeps a Brawler standing", "It staggers what is in its face", True),
 ("B5", "What a Frenzy's streak raises", "Flow: each kill makes the gun pour faster", True),
 ("B6", "How far the tick rule reaches", "Only a faster tick is ruled out", True),
 ("B7", "Warden and Trapper as one", "The Warden: paid for every second a mutant has been held", True),
 ("B8", "The families", "As drawn", True), ("B9", "Fifteen", "Fifteen is fine", True),
 ("C1", "One system or two", "One system: each pair's effect has a pop and a mark; the seven single-fuel reactions go", True),
 ("C2", "Whether order matters", "42: each order is its own effect", False),
 ("C3", "Who gets them", "Any gun with the two fuels, at a base strength", True),
 ("D1", "Loot riders on damage pieces", "They go too", True),
 ("D2", "The three emptied sets", "Keep the names and places; write them new lines", True),
 ("D3", "How many sets", "Eighteen: fifteen pure and three hybrids", True),
 ("D4", "What a hybrid set bridges", "Two engines from different parts of the sum", True),
]
DECIDED2 = [
 "Seven of the fifteen are a fuel's own archetype. The other eight work with any fuel.",
 "Lard: Stacker. Napalm: Blanket. Thermite: Breaker. Ion Gel: Charger. Hooch: Flash. Rad Syrup: Slow Burn. Fryer Oil: Frenzy.",
 "Every fuel gets one rule of its own, and its archetype is built on it.",
 "The Blanket is paid for the number of mutants alight.",
 "Hunter and Slow Burn share a family and reach. Slow Burn has no far bonus: fire lit far out has simply burned longer when they arrive.",
 "The Brawler's engine is how many mutants are close. It stays standing by staggering what is in its face.",
 "A Frenzy's streak raises flow.",
 "The tick rule rules out only a faster tick.",
 "The Warden is paid for every second a mutant has been held: slowed, stunned, frozen or standing in burning ground.",
 "The families stand as drawn, and fifteen is the number.",
 "Two fuels are one system: each pair's effect has a pop (the Reactor grows it) and a mark (the Combo grows it). The seven single-fuel reactions go.",
 "Order matters: 42 effects, one for each order of each pair.",
 "Any gun with two fuels has its pairs at a base strength.",
 "Loot riders on damage pieces go too.",
 "Whole Hog, Last Call and Oven Mitts keep their names and places and get new lines.",
 "Eighteen sets: fifteen pure and three hybrids. A hybrid bridges two engines from different parts of the sum.",
]

# ------------------------------------------------------------------ the fifteen, settled
UPD = {
 "Stacker": dict(s2="Lard is its own fuel.", own="Lard"),
 "Blanket": dict(engine="The number of mutants alight.", pays="Every stack hits harder for each mutant burning.", s2="Paid for the number of mutants alight. Napalm is its own fuel.", own="Napalm"),
 "Hunter": dict(s2="Shares the Range family and reach with Slow Burn. It keeps the far bonuses.", own=""),
 "Slow Burn": dict(s2="No far bonus of its own: fire lit far out has burned and aged longer when they arrive. Rad Syrup is its own fuel.", own="Rad Syrup"),
 "Flash": dict(s2="The tick rule leaves it alone. Hooch is its own fuel.", own="Hooch"),
 "Charger": dict(s2="Ion Gel is its own fuel.", own="Ion Gel"),
 "Furnace": dict(s2="Works with any fuel.", own=""),
 "Frenzy": dict(engine="A kill streak that makes the gun pour faster.", pays="Flow: more stacks a second, up to a cap, draining when the kills stop.", s2="The streak raises flow. Fryer Oil is its own fuel.", own="Fryer Oil"),
 "Spreader": dict(s2="Works with any fuel.", own=""),
 "Detonator": dict(s2="Works with any fuel.", own=""),
 "Reactor": dict(engine="How often a pair's effect goes off, and how big its pop is.", pays="The pop: the burst when the second fuel lands.", s2="One system with the Combo; it grows the pop. 42 effects, one for each order. Every two-fuel gun has them at a base strength.", own=""),
 "Combo": dict(engine="The mark a pair's effect leaves, which makes the next fuel hit harder.", pays="The mark: the state the pair leaves on the mutant.", s2="One system with the Reactor; it grows the mark. 42 effects, one for each order.", own=""),
 "Brawler": dict(engine="How many mutants are close.", grows="What each close mutant adds, and how far 'close' reaches.", runs="It staggers what is in its face: short stuns on the nearest.", s2="Engine: how many are close. It stays standing by staggering them.", own=""),
 "Warden": dict(engine="Every second a mutant has been held: slowed, stunned, frozen, or standing in burning ground.", pays="The longer it is held, the harder it is hit.", s2="Paid for every second a mutant has been held. The name stays Warden.", own=""),
 "Breaker": dict(s2="Thermite is its own fuel. It stands alone as a family.", own="Thermite"),
}
ARCH = []
for a in E.ARCH:
    b = dict(a); b.update(UPD[a["name"]]); ARCH.append(b)
NAMES = E.NAMES; FAM = E.FAM; FAMC = E.FAMC

# ------------------------------------------------------------------ proposals survey 3 asks about
FUEL_OWN = {"Lard": "Stacker", "Napalm": "Blanket", "Thermite": "Breaker", "Ion Gel": "Charger", "Hooch": "Flash", "Rad Syrup": "Slow Burn", "Fryer Oil": "Frenzy"}     # decided
FUEL_LEAN = {"Lard": ["Warden", "Brawler"], "Napalm": ["Spreader", "Warden"], "Thermite": ["Furnace", "Hunter"], "Ion Gel": ["Breaker", "Spreader"],
             "Hooch": ["Detonator", "Furnace"], "Rad Syrup": ["Hunter", "Stacker"], "Fryer Oil": ["Brawler", "Detonator"]}                                                  # proposed
SPLIT = (3, 2, 1, 1)          # a fuel's seven exotics: own, first lean, second lean, one pair piece (proposed)
# each fuel's rule: (the rule today, [options, the first is recommended])
FUEL_RULE = {
 "Lard": ("None: only its numbers.", [("Pours", "The longer the trigger is held on Lard, the faster it flows; it falls back when you let go."),
                                       ("Sticks", "Each Lard stack on a mutant makes the next one there last a little longer."),
                                       ("Runs cool", "Lard makes no heat at all.")]),
 "Napalm": ("None: only its numbers.", [("Clings", "A mutant lit with Napalm stays alight: its last Napalm stack does not run out."),
                                         ("Smothers", "Napalm hits harder for each mutant it is burning on."),
                                         ("Drips", "A mutant burning with Napalm lights whatever walks into it.")]),
 "Thermite": ("None: only its numbers.", [("Eats plate", "Armor that Thermite has burned stays soft: every fuel bites it better for the rest of that mutant's life."),
                                           ("Melts through", "When Thermite breaks armor, what was left of its stacks keeps burning on the health beneath at full bite."),
                                           ("Runs hot", "Thermite hits harder on armor the hotter the gun is.")]),
 "Ion Gel": ("None: only its numbers.", [("Holds a charge", "An Ion Gel tank that is not firing charges up; the charge goes out as extra hit over the next seconds of fire."),
                                          ("Overloads", "Ion Gel on a shield builds a charge that goes off when the shield breaks."),
                                          ("Arcs", "Every so many units, an Ion stack jumps to one more mutant.")]),
 "Hooch": ("None: only its numbers.", [("Goes up", "Half of every Hooch stack lands at once; the rest burns as usual."),
                                        ("Touchy", "Hooch already on a mutant goes off when more Hooch lands: what was left lands at once."),
                                        ("Proof", "Hooch from a full tank hits hardest, and weaker as the tank drains.")]),
 "Rad Syrup": ("Ages: a stack hits up to +80% harder the older it is.", [("Ages (as today)", "A stack hits harder the older it is."),
                                                                            ("Ages without a ceiling", "As today, but the bonus keeps climbing, more slowly, for as long as the stack lives."),
                                                                            ("Builds up", "A mutant keeps a dose: every Rad stack that has ever landed on it counts.")]),
 "Fryer Oil": ("Fried cuts: what it kills is worth more (a loot rule, now cut).", [("Seasons", "Each kill with Fryer Oil makes it pour faster for a while."),
                                                                                    ("Crisps", "A mutant long enough in the oil turns crispy and dies at a quarter of its health."),
                                                                                    ("Renders", "What Fryer Oil kills puts fuel back in the tank.")]),
}
SET_HOME = {
 "bandolier": ["Combo"], "boiler_room": ["Furnace"], "deep_fryer": ["Frenzy"], "freezer": ["Warden"], "glacier": ["Charger"], "grease": ["Detonator"],
 "hellmouth": ["Stacker"], "hot_plate": ["Warden", "Slow Burn"], "last_call": ["Flash"], "meltdown": ["Hunter"], "moonshine_run": ["Reactor", "Stacker"],
 "nutcracker": ["Breaker"], "oven_mitts": ["Brawler"], "potluck": ["Spreader"], "slow_cooker": ["Slow Burn"], "tesla": ["Breaker", "Spreader"],
 "test_kitchen": ["Reactor"], "whole_hog": ["Blanket"],
}
HOME_WHY = {
 "bandolier": "Mounts, a swap bonus and Quick Draw: the tools for priming with one fuel and finishing with another.",
 "boiler_room": "All four lines are already a Furnace's.",
 "deep_fryer": "Fryer Oil's own archetype is Frenzy. Its close lines go to the Brawler's set.",
 "freezer": "All four lines already hold mutants.",
 "glacier": "Cold Start is the one Charger line in any set.",
 "grease": "Its 3 and 4 are kill blasts.",
 "hellmouth": "Its 4-piece (stacks never run out in the cone) is the purest Stacker line in the game.",
 "hot_plate": "A hybrid as it stands: burning ground is the Warden's, and it is laid at the far end of the flame and left to burn, which is Slow Burn's way.",
 "last_call": "Emptied by the cut. The name suits one last burst.",
 "meltdown": "Its 2 and 3 are about elites and bosses.",
 "moonshine_run": "A hybrid as it stands: Still Hot makes two fuels meet on every other unit (Reactor), and its swap line is flow (Stacker).",
 "nutcracker": "All four lines are already a Breaker's.",
 "oven_mitts": "Emptied by the cut. Its five-piece, Hot Handle, is already a close effect, and Deep Fryer's close lines can move here.",
 "potluck": "Its 2, 3 and 4 pass fire between mutants.",
 "slow_cooker": "Burn length and stacks that work outside the cone.",
 "tesla": "A hybrid as it stands: two shield lines (Breaker) and a chain (Spreader).",
 "test_kitchen": "All four lines are already a Reactor's.",
 "whole_hog": "Emptied by the cut. Going the whole hog: everything on the field burning.",
}
# (set, tier): (verdict, why)
V = {
 ("bandolier", 2): ("Stays", ""), ("bandolier", 3): ("Stays, retool", "Its bonus sits in the shared plain sum. As a Combo line it should grow the mark."), ("bandolier", 4): ("Stays", ""),
 ("bandolier", 5): ("Rewrite", "No condition today, and its no-heat perk fits nothing. It becomes the Combo's payoff."),
 ("boiler_room", 2): ("Goes", "Heat cap and stack damage are plain stats."), ("boiler_room", 3): ("Stays, retool", "It shares one sum with Fever Grip, the keystone it sits beside."),
 ("boiler_room", 4): ("Stays, trimmed", "The +60% stack damage goes."), ("boiler_room", 5): ("Stays", ""),
 ("deep_fryer", 2): ("Cut", "A loot rider and a plain stat."), ("deep_fryer", 3): ("Moves", "A Brawler line: to Oven Mitts, retooled to count how many are close."),
 ("deep_fryer", 4): ("Moves", "Pays for stacks on close mutants: to the Brawler's or the Stacker's kit."), ("deep_fryer", 5): ("Moves", "Flare-up is a close payoff: to the Brawler."),
 ("freezer", 2): ("Stays", ""), ("freezer", 3): ("Stays", ""), ("freezer", 4): ("Stays", ""), ("freezer", 5): ("Stays", ""),
 ("glacier", 2): ("Goes", "Cooling is a plain stat."), ("glacier", 3): ("Moves", "A slow: the Warden's."),
 ("glacier", 4): ("Stays, retool", "Cold Start is Pent-Up by another name. The charge has to be spent over seconds."), ("glacier", 5): ("Rewrite", "No condition today. It becomes the Charger's payoff."),
 ("grease", 2): ("Goes", "Plain stack damage."), ("grease", 3): ("Stays", ""), ("grease", 4): ("Stays, trimmed", "The +60% stack damage goes."), ("grease", 5): ("Moves", "Flare-up is a close payoff: to the Brawler."),
 ("hellmouth", 2): ("Goes", "+220% plain stack damage."), ("hellmouth", 3): ("Goes", "Plain burn and stack damage."), ("hellmouth", 4): ("Stays", ""), ("hellmouth", 5): ("Moves", "Blowoff is a Furnace payoff."),
 ("hot_plate", 2): ("Stays", ""), ("hot_plate", 3): ("Stays", ""), ("hot_plate", 4): ("Stays", ""), ("hot_plate", 5): ("Stays", ""),
 ("last_call", 2): ("Cut", "Loot."), ("last_call", 3): ("Cut", "Only while the truck is starting."), ("last_call", 4): ("Cut", "Loot."), ("last_call", 5): ("Rewrite", "Pays for 15 s after the threat rises. It becomes the Flash's payoff."),
 ("meltdown", 2): ("Stays, trimmed", "Three small lines. The aging is Slow Burn's; the elite and far lines stay."), ("meltdown", 3): ("Stays", ""),
 ("meltdown", 4): ("Moves", "Critical Mass pays for stacks on one mutant: to the Stacker."), ("meltdown", 5): ("Stays, retool", "Long Shot has no condition. Its reach suits a Hunter; it needs the big target."),
 ("moonshine_run", 2): ("Stays, trimmed", "The capacity goes; the swap time stays."), ("moonshine_run", 3): ("Stays", ""), ("moonshine_run", 4): ("Stays, trimmed", "The +30% stack damage goes."),
 ("moonshine_run", 5): ("Rewrite", "No condition today."),
 ("nutcracker", 2): ("Stays, trimmed", "The drops go."), ("nutcracker", 3): ("Stays", ""), ("nutcracker", 4): ("Stays", ""), ("nutcracker", 5): ("Stays", ""),
 ("oven_mitts", 2): ("Cut", "Survival."), ("oven_mitts", 3): ("Cut", "Survival."), ("oven_mitts", 4): ("Cut", "Survival."), ("oven_mitts", 5): ("Stays", ""),
 ("potluck", 2): ("Stays", ""), ("potluck", 3): ("Stays", "2 and 3 are one rule at two strengths."), ("potluck", 4): ("Stays", ""),
 ("potluck", 5): ("Stays, retool", "Heaped Plate counts stacks on one mutant, a Stacker's measure. As a Spreader payoff it should count how many are burning from spread."),
 ("slow_cooker", 2): ("Goes", "Burn is a plain stat, and the idle regen is a Charger's."), ("slow_cooker", 3): ("Stays, retool", "It sits in the shared per-mutant sum."),
 ("slow_cooker", 4): ("Stays, trimmed", "The +57% stack damage goes."), ("slow_cooker", 5): ("Rewrite", "No condition today. It becomes Slow Burn's payoff."),
 ("tesla", 2): ("Stays", ""), ("tesla", 3): ("Stays, retool", "Bug: it cuts longer stuns short."), ("tesla", 4): ("Stays", ""), ("tesla", 5): ("Rewrite", "No condition today."),
 ("test_kitchen", 2): ("Stays, retool", "'Reaction' becomes the pair's pop."), ("test_kitchen", 3): ("Stays, retool", "'Reaction' becomes the pair's pop."),
 ("test_kitchen", 4): ("Stays, retool", "'Reaction' becomes the pair's pop."), ("test_kitchen", 5): ("Stays, retool", "'Reaction' becomes the pair's pop."),
 ("whole_hog", 2): ("Cut", "Loot."), ("whole_hog", 3): ("Cut", "Loot."), ("whole_hog", 4): ("Cut", "Loot."), ("whole_hog", 5): ("Moves", "Prime Cut is a Hunter payoff."),
}
KEYV = {
 "Flashpoint": ("Flash", "Stays, trimmed", "Its close bonus (x2.8 up close) is the Brawler's."),
 "Fever Grip": ("Furnace", "Stays", ""),
 "Feeding Frenzy": ("Frenzy", "Stays, retool", "The streak raises flow now, and the Bloom nozzle under it is the Brawler's."),
 "Reaction Chamber": ("Reactor", "Stays, retool", "Reaction power becomes the size of the pop."),
 "Gatling Drum": ("Reactor", "Open", "A second Reactor keystone. Survey 3 asks whether each archetype has one."),
 "Can Opener": ("", "No archetype", "It removes the choice of fuel. The nearest home is the Breaker."),
 "Double Distill": ("", "No archetype", "A plain x2 on everything."),
}
BEHV = {"Anvil": ("Stays, retool", "Dead without Fixated."), "Primed": ("Stays, retool", "Measured +0.2 threat: its 25 units are a quarter of a second."),
        "Pent-Up": ("Stays, retool", "The charge has to be spent over seconds."), "Opportunist": ("Stays, retool", "It sits in the shared per-mutant sum."),
        "Dregs": ("No archetype", "A tank-level quirk no archetype asks for.")}
LANE_OPEN = {"Spool-Up Coil", "Lance (nozzle)", "Bloom", "Accumulator", "Stoker", "Vent Cowl", "Smoulder", "Fan", "Flash (igniter)"}
AFF_OPEN = {"Catalytic": "Reaction power is an engine, not a plain stat.", "Searing": "A heat line, not a plain stat."}

def ledger():
    out = []
    setid = {sd["name"]: sid for sid, sd in C["sets"].items()}
    for p in E.pieces():
        q = dict(p); q["source"] = SHORT.get(p["source"], p["source"])
        k = p["kind"]
        if k == "Set line":
            sid = setid[p["source"]]; n = int(p["name"].rsplit(" ", 1)[1])
            q["home"] = " and ".join(SET_HOME[sid]); q["verdict"], q["why"] = V[(sid, n)]
        elif k == "Keystone":
            q["home"], q["verdict"], q["why"] = KEYV[p["name"]]
        elif k == "Exotic":
            f = q["source"]; own = FUEL_OWN[f]; ok = [own] + FUEL_LEAN[f] + ["Reactor", "Combo"]
            q["home"] = "%s: %s; leans %s" % (f, own, ", ".join(FUEL_LEAN[f]))
            if p["fit"] == own: q["verdict"], q["why"] = "Stays", "%s's own archetype." % f
            elif p["fit"] in ("Reactor", "Combo"): q["verdict"], q["why"] = "Stays, retool", "A two-fuel piece: it becomes %s's part in the pairs." % f
            elif p["fit"] in ok: q["verdict"], q["why"] = "Stays", "%s leans to the %s." % (f, p["fit"])
            elif p["fit"] == "Any build": q["verdict"], q["why"] = "Rewrite", "A plain bite fix. It becomes a %s piece." % own
            else: q["verdict"], q["why"] = "Out of place", "A %s piece on a fuel that does not lean there. Retool it toward the %s, or hand the idea to a fuel that leans to the %s." % (p["fit"], own, p["fit"])
        elif k == "Behavior":
            q["home"] = p["fit"] if p["fit"] in NAMES else ""
            q["verdict"], q["why"] = BEHV.get(p["name"], ("Stays", ""))
        elif k == "Lane":
            q["home"] = p["fit"] if p["fit"] in NAMES else "Any"
            if p["name"] in LANE_OPEN: q["verdict"], q["why"] = "Open", "It carries a damage line of its own. Survey 3 asks whether lanes may."
            else: q["verdict"], q["why"] = "Stays", "It keeps the gun running."
        else:
            q["home"] = "Any"
            if p["name"] in AFF_OPEN: q["verdict"], q["why"] = "Open", AFF_OPEN[p["name"]]
            else: q["verdict"], q["why"] = "Stays", "Filler, up to its cap."
        out.append(q)
    return out

def kits():
    L = ledger(); out = []
    sets_by_home = collections.defaultdict(list)
    for sid, homes in SET_HOME.items():
        for h in homes: sets_by_home[h].append(sid)
    ex_target = collections.Counter()
    for f, own in FUEL_OWN.items():
        ex_target[own] += SPLIT[0]; ex_target[FUEL_LEAN[f][0]] += SPLIT[1]; ex_target[FUEL_LEAN[f][1]] += SPLIT[2]
    for a in ARCH:
        n = a["name"]
        pure = [sid for sid in sets_by_home[n] if len(SET_HOME[sid]) == 1]
        hyb = [sid for sid in sets_by_home[n] if len(SET_HOME[sid]) == 2]
        sname = lambda sid: C["sets"][sid]["name"]
        stays = [p["name"] for p in L if p["kind"] == "Set line" and pure and p["source"] == sname(pure[0]) and p["verdict"].startswith("Stays")]
        incoming = [p["name"] for p in L if p["kind"] == "Set line" and p["verdict"] == "Moves" and (p["fit"] == n or n in p["also"]) and p["fit"] == n]
        keys = [p["name"] for p in L if p["kind"] == "Keystone" and p["home"] == n]
        exo_ok = [p["name"] for p in L if p["kind"] == "Exotic" and p["fit"] == n and p["verdict"].startswith("Stays")]
        beh = [p["name"] for p in L if p["kind"] == "Behavior" and p["fit"] == n]
        tgt = ex_target[n] if n not in ("Reactor", "Combo") else None
        # a set has slots at 2, 3, 4 and five pieces: a five-piece effect coming in only fits the five-piece slot
        tier = lambda nm: int(nm.rsplit(" ", 1)[1])
        free = {2, 3, 4, 5} - {tier(x) for x in stays}
        for x in incoming:
            if tier(x) == 5:
                free.discard(5)
            else:
                low = sorted(f for f in free if f != 5)
                if low: free.discard(low[0])
        out.append(dict(name=n, family=a["family"], fuel=a["own"] or "Any", set=sname(pure[0]) if pure else "", hybrid=", ".join(sname(s) for s in hyb),
                        stays=stays, incoming=incoming, to_write=len(free), keys=keys, exo=exo_ok, exo_target=tgt, beh=beh))
    return out

if __name__ == "__main__":
    L = ledger()
    print(collections.Counter(p["verdict"] for p in L).most_common())
    for k in ["Set line", "Keystone", "Exotic", "Behavior", "Lane", "Affix", "Still tuning"]:
        print(k, collections.Counter(p["verdict"] for p in L if p["kind"] == k).most_common())
    for x in kits():
        print("%-10s set %-16s stays %d in %d write %d | keys %s | exo %d/%s %s | beh %s | hyb %s" % (x["name"], x["set"], len(x["stays"]), len(x["incoming"]), x["to_write"], x["keys"], len(x["exo"]), x["exo_target"], x["exo"], x["beh"], x["hybrid"]))
    tgt = sum(x["exo_target"] or 0 for x in kits()); print("exotic targets", tgt, "+7 pair pieces")
    assert sum(1 for x in S2 if not x[3]) == 1
