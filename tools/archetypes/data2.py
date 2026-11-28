"""Draft 2 of the archetype rubric: the list after survey 1, the fuels, a sketch of the 21 pairs, sets against the new list."""
import collections
import data as D

K, C = D.K, D.C
MERGED = "Warden"            # Warden and Trapper are one after survey 1 (C8, C9); the name is a survey 2 question
CUT = "Cut in survey 1"

# ------------------------------------------------------------------ survey 1: what was asked, what was picked
S1 = [
 ("A1", "What makes something an archetype", "The one part of the damage sum it grows, and how you play to grow it", True, "Each fuel should also have an archetype based around its rules."),
 ("A2", "How many engines in one build", "One engine, plus multipliers from other parts of the sum", True, ""),
 ("A3", "Standing close, standing far", "Close is its own archetype (the Brawler); far belongs to the Hunter", False, ""),
 ("A4", "Loot and survival lines", "Cut them", False, ""),
 ("A5", "Plain stat lines", "Only on affixes and still tuning", True, ""),
 ("A6", "How weak a weakness may be", "Weak, not helpless", True, ""),
 ("B1", "Stacker: deep or wide", "Both", False, "There should be one deep archetype and one wide archetype."),
 ("B2", "Reactor and Combo", "Two", True, ""),
 ("B3", "Combo: how fuels pair", "Each of the 21 pairs gets its own named effect", False, ""),
 ("B4", "Charger: what the charge is spent on", "Seconds of fire", True, ""),
 ("B5", "Spreader and Detonator", "Two", True, ""),
 ("C1", "Furnace", "Keep", True, ""),
 ("C2", "Frenzy", "Keep", True, "The tick rate of burns can never increase, only the rate at which stacks are applied."),
 ("C3", "Detonator", "Keep", True, ""),
 ("C4", "Flash", "Keep", True, ""),
 ("C5", "Slow Burn", "Keep", True, "A natural synergy with long-range play: the further away it is applied, the more benefit it gives."),
 ("C6", "Breaker", "Keep", True, ""),
 ("C7", "Hunter", "Keep", True, ""),
 ("C8", "Warden", "Fold it into the Trapper", False, ""),
 ("C9", "Trapper", "Fold it into the Warden", True, ""),
 ("D1", "How many archetypes", "As many as play differently: 12 to 14", True, ""),
 ("D2", "The families of two", "Use them: each gets a set, and they share what keeps them running", True, ""),
 ("D3", "What each kind of item is for", "Set: engine. Keystone: how you fire. Exotic: a fuel's payoff. Behaviors: small payoffs. Lanes, affixes, tuning: keep it running. Some sets are hybrids on purpose", False, ""),
 ("D4", "Fuels and archetypes", "Each fuel leans to two or three archetypes", True, ""),
 ("D5", "The caps", "Keep the caps; only affixes and tuning add to a capped sum", True, ""),
 ("D6", "Who flies it", "Every archetype gets a pilot that plays it the way it is meant to be played", True, ""),
]
DECIDED = [
 "An archetype is the one part of the damage sum it grows, and how you play to grow it. Each fuel also gets an archetype built around its own rules.",
 "A build has one engine, plus multipliers from other parts of the sum.",
 "Standing close is its own archetype, the Brawler. Standing far belongs to the Hunter.",
 "Loot and survival lines are cut.",
 "Plain stat lines (stack damage, burn, fuel, cooling) live only on affixes and still tuning.",
 "A weakness means holding a few threat levels lower, never being helpless.",
 "There is one deep stacker (the Stacker) and one wide one (working name: the Blanket).",
 "Reactor and Combo are two archetypes. So are Spreader and Detonator.",
 "Each of the 21 fuel pairs gets its own named effect.",
 "A Charger's charge is spent over seconds of fire.",
 "Furnace, Frenzy, Detonator, Flash, Slow Burn, Breaker and Hunter stay. Warden and Trapper become one.",
 "The burn tick never speeds up. Only the rate at which stacks are applied can.",
 "Slow Burn goes with long range: the further out fire is applied, the more it gives.",
 "12 to 14 archetypes. The list now stands at 15.",
 "Families share what keeps them running; each archetype has its own set.",
 "A set is the engine, a keystone changes how you fire, an exotic is one fuel's payoff, behaviors are small payoffs; lanes, affixes and tuning keep it running. Some sets are hybrids on purpose.",
 "Each fuel leans to two or three archetypes.",
 "The caps stay, and only affixes and tuning add to a capped sum.",
 "Every archetype gets its own pilot.",
]
RULES2 = D.RULES[:3] + [
 ("Nothing over a cap", "Stack damage (+350%), burn duration (+200%), regen (+300%) and capacity (+300%) are capped. Only affixes and still tuning add to them, so no set line, keystone or exotic can push a build over."),
] + D.RULES[4:] + [
 ("The tick is fixed", "Burns never tick faster. Anything that makes a build 'faster' raises the stacks applied a second."),
 ("No loot, no survival", "Sets, keystones, exotics and behaviors scale damage. Loot and survival lines are cut."),
 ("A pilot for each", "Each archetype's way to play is also the rule the Shoggoth flies it by."),
]

# ------------------------------------------------------------------ the fifteen
def A(**k): return k
ARCH = [
 A(name="Stacker", by="You", family="Volume", line="Bury one mutant in stacks.", engine="The number of stacks on one mutant.", watch="The stack count on your target.",
   grows="Flow, extra stacks, burns long enough that stacks pile up instead of running out.", runs="Fuel and cooling to never let off the trigger.",
   pays="Bonuses for the stacks on it.", play="Hold the trigger on one target and stay on it.", good="Bosses, elites, anything slow and tough.", bad="Wide, fast crowds.",
   own="Lard", lean="Rad Syrup", s1="B1: the deep one.", open="Which fuel is its own (A3, A8)."),
 A(name="Blanket", by="You", family="Volume", line="Everything on the field is burning.", engine="How much of the field is alight: the wide stacker.", watch="How many mutants are burning.",
   grows="A wide flame, flow, reach.", runs="Fuel for sweeping without a pause.", pays="A bonus for every mutant alight (survey 2, B1).",
   play="Sweep a wide flame across everyone and never dwell.", good="Swarms, wide waves.", bad="One big target: few stacks on any one mutant.",
   own="Napalm", lean="", s1="B1 note: one deep archetype and one wide one. New in draft 2.", open="What it pays for, and its name (B1)."),
 A(name="Hunter", by="Claude", family="Range", line="One line of fire, one big target.", engine="Damage on elites and bosses, from range.", watch="The elite's bar.",
   grows="Elite and boss bonuses, far bonuses, a long narrow flame.", runs="Distance, and something to keep the small ones off the truck.", pays="Marks, Long Shot, Sear.",
   play="Stand back with a narrow flame and track the biggest thing on the field.", good="Bosses and elite packs.", bad="Swarms.",
   own="", lean="Thermite, Rad Syrup", s1="C7 keep. A3: far belongs to the Hunter.", open="Whether Slow Burn shares 'far' with it (B2)."),
 A(name="Slow Burn", by="Claude", family="Range", line="Light them far out. They are done by the time they arrive.", engine="How long a stack has been burning.", watch="How much of the far field is lit.",
   grows="Burn duration, Rad Syrup's aging, reach: the further out fire lands, the longer it works.", runs="Very little: it fires in sweeps.", pays="Aging, sickness that worsens with time, bonuses outside the cone.",
   play="A long flame. Light everything as it appears, then go back to the far edge.", good="Long approaches, low fuel.", bad="Rushers, and anything that appears close.",
   own="Rad Syrup", lean="", s1="C5 keep, with your note on long range.", open="How it stands with the Hunter (B2)."),
 A(name="Flash", by="Claude", family="Burst", line="Nothing lingers. All of it, now.", engine="The whole burn landing at once.", watch="Nothing: it is the twitch build.",
   grows="Stack damage and burn duration (a longer burn lands as a bigger hit).", runs="Fuel for short heavy bursts.", pays="Kills on the spot, and whatever a kill sets off.",
   play="Short bursts at whatever is closest.", good="Fast mutants, things about to bite.", bad="No fire left behind.",
   own="Hooch", lean="", s1="C4 keep.", open="Whether the tick rule touches it (B6)."),
 A(name="Charger", by="You", family="Burst", line="Wait, then let it all go.", engine="A charge that builds while you hold fire.", watch="The charge.",
   grows="Charge rate and cap, stored pressure, a loaded first shot.", runs="Regen and cooling while idle.", pays="Seconds of charged fire.",
   play="Hold fire while they walk in. Release when the pack is in the cone.", good="Waves with gaps, a boss with an opening.", bad="Constant pressure with no pause.",
   own="Ion Gel", lean="", s1="B4: the charge is spent over seconds of fire.", open="Which fuel is its own (A6)."),
 A(name="Furnace", by="Claude", family="State", line="Ride the redline.", engine="The gun's heat.", watch="The heat gauge.",
   grows="Damage for heat, a bigger heat cap.", runs="A way to shed heat without a lockout.", pays="Blowoff, Pressure Cooker, vents that burn what is near.",
   play="Hold the gun between 80% and full. Let go to vent, never lock out.", good="Long fights where the gun stays hot.", bad="A lockout; anything that cools the gun.",
   own="", lean="Hooch, Thermite", s1="C1 keep.", open=""),
 A(name="Frenzy", by="Claude", family="State", line="Every kill makes the gun pour faster.", engine="A kill streak.", watch="The streak.",
   grows="What each kill adds to the streak, and how long it holds.", runs="Enough small mutants to keep the streak alive; fuel back on a kill.", pays="The streak (survey 2, B5: more stacks a second, since the tick cannot speed up).",
   play="Stay in the crowd and never stop killing. Pick the weakest first.", good="Swarms.", bad="A boss, a lull, a few tough elites.",
   own="Fryer Oil", lean="", s1="C2 keep. Your note: the tick never speeds up, only the rate stacks are applied.", open="What a streak raises (B5)."),
 A(name="Spreader", by="You", family="Crowd", line="Light one. The crowd does the rest.", engine="Fire moving from mutant to mutant while they live.", watch="How many are burning.",
   grows="How many stacks pass a second and how far; chains.", runs="A crowd thick enough to pass it on.", pays="Everything burning at once.",
   play="Soak the thickest knot, then move to the next knot.", good="Dense crowds.", bad="A lone boss, elites far apart.",
   own="", lean="Napalm", s1="B5: its own archetype.", open=""),
 A(name="Detonator", by="Claude", family="Crowd", line="Deaths set off deaths.", engine="What a kill does to the mutants around it.", watch="The chain.",
   grows="Blast size and reach; thresholds that kill early.", runs="A first kill; damage past a kill carried on.", pays="Chains through a pack; blasts sized by the dead mutant's health.",
   play="Kill the weakest in a pack first and let the pack fall.", good="Packs of mixed sizes.", bad="A lone boss; the first kill of a tough pack.",
   own="", lean="Hooch", s1="C3 keep. B5: its own archetype.", open=""),
 A(name="Reactor", by="You", family="Two fuels", line="Two fuels, reactions without end.", engine="How often the pair's effect goes off, and how hard.", watch="The reactions.",
   grows="Reaction power, shorter waits, fuel that changes more often.", runs="Two or three stills, mounts, fast swaps.", pays="The effect's burst (survey 2, C1: its 'pop').",
   play="Alternate fuels on a beat, or fire every tank at once.", good="Mixed places and crowds.", bad="Flow split between tanks; double heat on a Gatling Drum.",
   own="", lean="Any two", s1="B2: its own archetype.", open="How it shares the 21 pairs with Combo (C1)."),
 A(name="Combo", by="You", family="Two fuels", line="One fuel opens them up. The other cashes in.", engine="A state one fuel leaves on a mutant that makes another fuel hit harder.", watch="The state on your target.",
   grows="How strong the state is, how long it lasts.", runs="Two stills and a swap quick enough to land the second fuel while the state holds.", pays="The second fuel (survey 2, C1: the effect's 'mark').",
   play="Prime with one fuel, swap, finish with the other.", good="Bosses, armored and shielded places.", bad="Crowds that die or walk past before the second fuel lands.",
   own="", lean="Any two", s1="B2: its own archetype. B3: each of the 21 pairs gets its own named effect.", open="One system or two, order, who gets it (C1 to C3)."),
 A(name="Brawler", by="You", family="Ground", line="In their faces.", engine="Bonuses on what is close.", watch="The front rank.",
   grows="Close bonuses. Today only the strongest one counts, so it needs an engine that grows (survey 2, B3).", runs="Something to stop the bites: survival lines are cut (survey 2, B4).", pays="Flare-up, Hot Handle.",
   play="Stand in the crowd and fire at the nearest.", good="Rushers, crowds on top of you.", bad="Taking hits; things that stay far.",
   own="", lean="Fryer Oil", s1="A3: close is its own archetype.", open="Its engine and what keeps it standing (B3, B4)."),
 A(name=MERGED, by="Claude", family="Ground", line="Nothing reaches the truck.", engine="Time in the fire: slows, stuns, freezes, and fire on the ground they have to cross.", watch="The front of the crowd.",
   grows="Stronger and wider holds; patches that last and join.", runs="Fire on most of the field.", pays="Opportunist, Cold Snap, shatter, slows on the patch.",
   play="Burn the approach and keep the whole front held. Kill at leisure.", good="Fast mutants, long holds, crowds on a known path.", bad="Raw killing speed. A boss takes half.",
   own="", lean="Lard, Ion Gel", s1="C8 and C9: Warden and Trapper fold into each other.", open="Its name and what it pays for (B7)."),
 A(name="Breaker", by="Claude", family="Target", line="Crack the shell. The crack is the weapon.", engine="Shields and armor breaking.", watch="Shell bars.",
   grows="Bite on shells; what a break does.", runs="Mutants with shells.", pays="A break stuns, wounds for good, or throws stacks.",
   play="Aim at the shelled ones first.", good="Armor and shield places.", bad="Bare-health places. By survey 1 it must still finish them, a few levels lower.",
   own="Thermite", lean="Ion Gel", s1="C6 keep, as it is.", open="Its family (B8)."),
]
NAMES = [a["name"] for a in ARCH]
FAMC = {"Volume": "FCE5CD", "Range": "D9D2E9", "Burst": "FFF2CC", "State": "F4CCCC", "Crowd": "D9EAD3", "Two fuels": "CFE2F3", "Ground": "D0E0E3", "Target": "EAD1DC"}
FAM = {a["name"]: a["family"] for a in ARCH}

# ------------------------------------------------------------------ the pieces, retagged
def retag(p):
    def m(x):
        return {"Trapper": MERGED, "Close stance": "Brawler", "Loot": CUT, "Survival": CUT}.get(x, x)
    q = dict(p); q["fit"] = m(p["fit"]); q["also"] = [m(x) for x in p["also"] if m(x) not in (q["fit"], CUT)]
    q["also"] = list(dict.fromkeys(q["also"]))
    if p["name"] == "Fan": q["fit"], q["also"], q["note"] = "Blanket", ["Spreader"], "The widest plain flame"
    if p["name"] == "Fry Basket": q["also"] = ["Blanket"]
    if p["name"] == "Lance (nozzle)": q["also"] = ["Slow Burn"]
    if q["fit"] == CUT: q["role"] = "Cut"
    return q
def pieces():
    return [retag(p) for p in D.pieces()]

# ------------------------------------------------------------------ the fuels
REACT = {"fuel_lard": ("Spatter", "part of its stacks jumps to the nearest mutant"), "fuel_napalm": ("Burn-off", "its stacks burn out in half the time for more damage"),
         "fuel_hooch": ("Flashover", "everything its stacks had left lands at once"), "fuel_thermite": ("Breach", "other fuels ignore their weakness to armor for a while"),
         "fuel_ion": ("Static jolt", "a short stun"), "fuel_rad": ("Fallout", "the arriving fuel's stacks age like Rad Syrup's for a while"),
         "fuel_fryer": ("Hot oil", "other fuels hit health harder for a while")}
OWNRULE = {"fuel_rad": "Ages: a stack hits up to +80% harder the older it is.", "fuel_fryer": "Fried cuts: what it kills is worth more. A loot rule, so cut by survey 1 (A4)."}
# fuel: (own archetype, why, leans, a rule it could have)
FUELPLAN = {
 "fuel_lard": ("Stacker", "The coolest fuel (0.6 heat) and the first one owned: the one you can pour without stopping.", "Warden (three of its exotics slow or trip)", "Pours: the longer the trigger is held on Lard, the faster it flows."),
 "fuel_napalm": ("Blanket", "The longest burn (x1.6): what it touches stays lit, so the whole field can be alight at once.", "Spreader (Contagion, Plague)", "Clings: its stacks outlast everything, so a sweep keeps the field lit."),
 "fuel_hooch": ("Flash", "The hardest hit and the shortest burn (x1.4, x0.6), and its reaction already lands everything at once.", "Detonator (Fireball, Flashbang), Furnace (the hottest fuel)", "Goes up: a share of every Hooch stack lands at once."),
 "fuel_thermite": ("Breaker", "x2.0 on armor, and four of its seven exotics are about armor breaking.", "Furnace (Forge Blast, Heat Sink), Hunter (Lance)", "Eats plate: armor it has burned stays soft."),
 "fuel_ion": ("Charger", "Its still is a Capacitor Stack and its tank a battery: a fuel that holds a charge. Pulse already charges and fires.", "Breaker (x2.2 on shields), Warden (its reaction is a stun)", "Holds a charge: an idle Ion tank charges, and the charge goes out with the next seconds of fire."),
 "fuel_rad": ("Slow Burn", "The only fuel with a rule of its own today, and the rule is time: it ages.", "Stacker (Dose, Critical Mass), Hunter (a boss lives long enough to age it)", "Ages (as today)."),
 "fuel_fryer": ("Frenzy", "Its exotics pay for kills (Seasoned Oil, Fry Station) and its own rule was about what it kills.", "Brawler (Battered: time in the oil)", "Seasons: each kill with it makes the oil pour faster for a while."),
}
def fuels():
    P = pieces(); out = []
    for fid in ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch", "fuel_rad", "fuel_fryer"]:
        fd = C["fuels"][fid]; nm = K["fuels"][fid]
        ex = [(p["name"], p["fit"]) for p in P if p["kind"] == "Exotic" and p["source"] == nm]
        c = collections.Counter(f for _, f in ex)
        lean = ", ".join("%s %d" % (k, v) for k, v in c.most_common())
        own, why, leans, rule = FUELPLAN[fid]
        out.append(dict(id=fid, name=nm, nums="Hit x%s, burn x%s, heat x%s. Bite: health x%s, shield x%s, armor x%s" % (fd["dmg"], fd["burn"], fd["heat"], fd["mult_health"], fd["mult_shield"], fd["mult_armor"]),
                        rule=OWNRULE.get(fid, "None: only its numbers."), react="%s: %s." % REACT[fid], exo=lean, exo_list=", ".join("%s (%s)" % e for e in ex), own=own, why=why, leans=leans, sketch=rule))
    return out

# ------------------------------------------------------------------ the 21 pairs: a sketch
# (first fuel, second fuel, today, name, what happens)
PAIRS = [
 ("Lard", "Napalm", "Tar: slowed 30% for 3 s, and every burn on it lasts longer", "Tar", "As today: the Lard and the gel set into tar. Slowed hard, and fire sticks to it longer."),
 ("Lard", "Hooch", "Only the two reactions (Spatter, Flashover)", "Chip-Pan", "Hooch on hot fat: the Lard on it goes up at once in a ball of fire around it."),
 ("Thermite", "Lard", "Only the two reactions (Breach, Spatter)", "Basting", "Thermite opens the plates and Lard runs in under them: Lard bites that armor as if it were bare."),
 ("Lard", "Ion Gel", "Only the two reactions (Spatter, Static jolt)", "Live Wire", "Grease conducts: an Ion jolt runs through every greased mutant near it."),
 ("Lard", "Rad Syrup", "Only the two reactions (Spatter, Fallout)", "Marrow", "The Rad sinks into the fat and stays: Rad stacks on it do not run out while the Lard burns."),
 ("Lard", "Fryer Oil", "Only the two reactions (Spatter, Hot oil)", "Double Dip", "Fat on fat: the Lard already on it lands again as Fryer Oil."),
 ("Napalm", "Hooch", "Inferno: a flashover throws half the Napalm onto 3 mutants nearby", "Inferno", "As today: the Hooch blows the burning gel onto everything around."),
 ("Napalm", "Thermite", "Only the two reactions (Burn-off, Breach)", "Weld", "The gel glues Thermite to the plate: Thermite on it does not run out while the Napalm burns."),
 ("Napalm", "Ion Gel", "Only the two reactions (Burn-off, Static jolt)", "Ball Lightning", "Ion sparks the gel's vapour: a burst sized by the Napalm stacks on it, shields first."),
 ("Napalm", "Rad Syrup", "Only the two reactions (Burn-off, Fallout)", "Hot Smoke", "The smoke carries the Rad: a mutant burning with both sheds Rad onto those near it."),
 ("Napalm", "Fryer Oil", "Only the two reactions (Burn-off, Hot oil)", "Boil-Over", "Oil on burning gel boils over: the Napalm splashes onto everything close, and they stagger."),
 ("Thermite", "Hooch", "Only the two reactions (Breach, Flashover)", "Breaching Charge", "Your example. Thermite softens the plate and Hooch blows it off: a share of its armor gone at once, and the blast hits those near."),
 ("Hooch", "Ion Gel", "Only the two reactions (Flashover, Static jolt)", "Arc Flash", "A spark in Hooch vapour: everything around it is stunned and the Hooch on it lands at once."),
 ("Hooch", "Rad Syrup", "Only the two reactions (Flashover, Fallout)", "Spiked", "The Hooch carries the Rad into the blood: Rad on it ages at once."),
 ("Fryer Oil", "Hooch", "Only the two reactions (Hot oil, Flashover)", "Flambe", "Hooch lights the oil: every mutant near it with Fryer Oil on it flashes."),
 ("Thermite", "Ion Gel", "Thermal shock: 20% of the shield and armor left, at once", "Thermal Shock", "As today: hot plate, cold charge. Shield and armor break together."),
 ("Thermite", "Rad Syrup", "Only the two reactions (Breach, Fallout)", "Hot Core", "With the plate softened the Rad reaches the core: Rad ignores its armor and ages faster."),
 ("Thermite", "Fryer Oil", "Only the two reactions (Breach, Hot oil)", "Quench", "Hot plate plunged in oil goes brittle: its armor takes more from everything for a while."),
 ("Rad Syrup", "Ion Gel", "Isotope arc: a jolt carries half the Rad stacks to the nearest mutant", "Ionized", "Your example. Rad makes it reactive: each Rad stack on it makes Ion Gel hit it harder. Today's Isotope arc spreads the Rad instead."),
 ("Fryer Oil", "Ion Gel", "Only the two reactions (Hot oil, Static jolt)", "Spitting Oil", "Sparks in hot oil: it spits, stunning the mutant and whatever touches it."),
 ("Rad Syrup", "Fryer Oil", "Only the two reactions (Fallout, Hot oil)", "Baked In", "The oil's heat bakes the Rad in: its Rad stacks jump to full age."),
]

# ------------------------------------------------------------------ the 18 sets against the new list: a first fit
SETFIT = {
 "bandolier": ("Combo", "Three of four lines already serve two-fuel play. Its five-piece has no condition."),
 "boiler_room": ("Furnace", "All four lines already."),
 "deep_fryer": ("Frenzy", "Fryer Oil's own archetype. Today it is a loot line, two close lines and a stack line: the furthest from its home."),
 "freezer": (MERGED, "All four lines already."),
 "glacier": ("Charger", "Cold Start is its one Charger line; the cooling and the slow would move."),
 "grease": ("Detonator", "Two lines already; a plain line and a close line would change."),
 "hellmouth": ("Stacker", "The 4-piece is the purest Stacker line in the game. The +220% plain line goes (survey 1), the five-piece is a Furnace's."),
 "hot_plate": ("Blanket", "Fire over a wide area. It would be a second Warden set otherwise, now that Warden and Trapper are one."),
 "last_call": ("Flash", "Emptied by the cut. The name suits one last burst."),
 "meltdown": ("Hunter", "Two lines already; Critical Mass is a Stacker's."),
 "moonshine_run": ("Hybrid: Reactor and Combo", "Still Hot serves both. A candidate for one of the hybrids."),
 "nutcracker": ("Breaker", "All four lines already; the 2-piece's drops go with the loot lines."),
 "oven_mitts": ("Brawler", "Emptied by the cut. Its five-piece, Hot Handle, is already a close effect."),
 "potluck": ("Spreader", "Three lines already; Heaped Plate is a Stacker's."),
 "slow_cooker": ("Slow Burn", "Three lines already. Its engine is the capped burn sum, so it needs new payoffs."),
 "tesla": ("Hybrid: Breaker and Spreader", "It is one already: two Breaker lines and a chain."),
 "test_kitchen": ("Reactor", "All four lines already."),
 "whole_hog": ("Hybrid: Hunter and Frenzy", "Emptied by the cut. Prime Cut is a Hunter's; the name suits a Frenzy."),
}

if __name__ == "__main__":
    P = pieces()
    c = collections.Counter(p["fit"] for p in P)
    print(len(P), c.most_common())
    for f in fuels(): print(f["name"], "|", f["exo"], "| own", f["own"])
    assert len(PAIRS) == 21 and len({frozenset(p[:2]) for p in PAIRS}) == 21
    print(collections.Counter(v[0] for v in SETFIT.values()))
    assert sum(1 for x in S1 if not x[3]) == 6, sum(1 for x in S1 if not x[3])
