# The first archetype survey (after v0.9.99). No mockups: every question is words.
def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

def kfc(qid, name, line, ctx, fold_into, rec="keep", extra=None):
    opts = [o("keep", "Keep it", "", rec == "keep"), o("fold", "Fold it into " + fold_into, "", rec == "fold"), o("cut", "Cut it", "", rec == "cut")]
    if extra:
        opts.insert(1, extra)
    return {"id": qid, "t": "%s: %s" % (name, line), "ctx": ctx, "opts": opts}

SECTIONS = [
 {"id": "A", "title": "What an archetype is", "chip": "The idea", "label": "From the sheet",
  "intro": ["Before the list, the idea itself. The sheet starts from one sum, and calls the part of it a build grows its engine."],
  "today": [
   "Damage = fire leaving the gun x how hard a stack hits x how long it burns x mutants it reaches x what the mutant takes x the bite on its shield, armor or health x how long it stays in the fire. Plus what two fuels do together, and damage sized by the mutant itself.",
   "Of today's 18 sets, 5 have all four lines working for one archetype. The other 13 mix two or three.",
   "31 of today's 178 pieces fit any build: plain stack damage, fuel, cooling, and five-piece effects with no condition.",
   "The draft has 14 archetypes in seven families of two: your five and nine more.",
  ],
  "qs": [
   {"id": "A1", "t": "What makes something an archetype",
    "ctx": "You described archetypes by what they grow (stacks, reactions, a charge, spread, fuel pairs).",
    "opts": [
     o("engine", "The one part of the damage sum it grows, and how you play to grow it", "Stacker: stacks on a mutant, by holding the trigger on it. Charger: a charge, by waiting. Two builds that grow the same thing the same way are one archetype.", True),
     o("play", "How you play, whatever it grows", "Hold, wait, swap, sweep, stand close. Two engines played the same way would be one archetype."),
     o("fuel", "A fuel and its rules", "A Napalm archetype, a Hooch archetype, and so on."),
    ]},
   {"id": "A2", "t": "How many engines in one build",
    "ctx": "Sweep 2 found that two pieces growing the same thing mostly share a sum and thin each other. Bonuses from different parts of the sum multiply.",
    "opts": [
     o("one_plus", "One engine, plus multipliers from other parts of the sum", "A Stacker may stand close or carry Marked: those multiply. It does not also try to be a Furnace.", True),
     o("one", "One engine and nothing else", "Every other piece only keeps the engine running. The purest, and the narrowest."),
     o("two", "Two engines is fine", "Hybrids like a Furnace Stacker are builds in their own right."),
    ]},
   {"id": "A3", "t": "Standing close, standing far",
    "ctx": "Close bonuses (Bloom, Deep Fryer, the flare-up, Flashpoint up close) multiply with every engine. Far bonuses do too.",
    "opts": [
     o("stance", "A stance: any archetype can be built close or far", "Close and far are a second choice on top of the archetype. The old Brawler becomes 'a close Frenzy' or 'a close Flash'.", True),
     o("both", "Their own archetypes: a Brawler and a Lancer"),
     o("close", "Close is its own archetype (the Brawler); far belongs to the Hunter"),
    ]},
   {"id": "A4", "t": "Loot and survival lines",
    "ctx": "Whole Hog and Last Call are loot sets. Oven Mitts is a survival set. None of them is a way to scale damage, and each takes the place of a damage set.",
    "opts": [
     o("side", "Not archetypes: they move off the sets to somewhere any build can take them", "Where exactly (the armor, a trinket, the truck) is a later question. Sets are for engines.", True),
     o("arch", "They are archetypes: a Scavenger and a Survivor", "A build may choose to earn more or live longer instead of holding higher."),
     o("cut", "Cut them"),
    ]},
   {"id": "A5", "t": "Plain stat lines (stack damage, burn, fuel, cooling)",
    "ctx": "Hellmouth's 2-piece is +220% stack damage against a +350% cap. Lines like it are why finished kits overshoot the caps.",
    "opts": [
     o("affix", "Only on affixes and still tuning", "Set lines, keystones, exotics and behaviors always do an archetype's work. Plain stats are how a build is topped up to its caps and nothing more.", True),
     o("one", "A set may carry one plain line, sized to stay under the cap"),
     o("leave", "Leave them where they are"),
    ]},
   {"id": "A6", "t": "How weak a weakness may be",
    "ctx": "Every archetype in the draft names what it is weak to: a Spreader to a lone boss, a Hunter to a swarm, a Breaker to bare health.",
    "opts": [
     o("slow", "Weak, not helpless", "Every archetype can finish every place. Where it is weak it holds a few threat levels lower.", True),
     o("hard", "Hard counters are fine", "Some archetypes simply lose at some places, and that is why you own more than one build."),
     o("none", "No weakness that matters", "Every archetype holds about the same everywhere."),
    ]},
  ]},
 {"id": "B", "title": "Your five", "chip": "Yours", "label": "How they stand today",
  "intro": ["The five you named, with the one question each of them raised when I tried to write it down."],
  "today": [
   "Stacker: 18 pieces fit, but no set is a Stacker set. Its four set lines sit in four different sets.",
   "Reactor: 13 pieces, two keystones and Test Kitchen. No exotic and no behavior touches reactions.",
   "Charger: 6 pieces. Pent-Up's charge is spent in 30 units, a quarter of a second on a finished gun, and Primed measured +0.2 threat.",
   "Spreader: 8 pieces. Most spread rules only pass to mutants carrying fewer, so two of them overlap.",
   "Combo: 5 pieces, though 11 more lean its way. Every fuel has a reaction that any second fuel sets off, and 4 of the 21 fuel pairs have a named effect.",
  ],
  "qs": [
   {"id": "B1", "t": "Stacker: deep or wide",
    "ctx": "'As many stacks as possible' can mean stacks piled on one mutant, or stacks everywhere at once.",
    "opts": [
     o("deep", "Deep: stacks piled on one mutant", "It pays per stack on the target. Stacks everywhere is the Slow Burn's and the Spreader's ground.", True),
     o("wide", "Wide: the most stacks alive on the whole field"),
     o("both", "Both, in one archetype"),
    ]},
   {"id": "B2", "t": "Reactor and Combo: one archetype or two",
    "ctx": "Reactor: the reaction itself is the damage, so you want the fuel on a mutant to change as often as it can. Combo: one fuel leaves a state, and the second fuel hits harder for it, so you prime, swap and finish.",
    "opts": [
     o("two", "Two", "They ask different things of you: a Reactor alternates on a beat or fires every tank at once; a Combo sets up, then cashes in.", True),
     o("one", "One: a two-fuel archetype"),
    ]},
   {"id": "B3", "t": "Combo: how fuels pair",
    "ctx": "Your examples: Thermite softens a mutant and Hooch blows it apart; Rad Syrup makes it reactive to Ion Gel.",
    "opts": [
     o("state", "Every fuel leaves one state, and every other fuel cashes it in its own way", "Seven states, seven ways to cash in: any two fuels make a pair, and each pair reads differently (softened then blown apart; softened then electrified).", True),
     o("pairs", "Each of the 21 pairs gets its own named effect", "The richest, and 21 effects to write, balance and show."),
     o("few", "A few signature pairs, as today", "Four named pairs now; perhaps seven, one a fuel."),
    ]},
   {"id": "B4", "t": "Charger: what the charge is spent on",
    "ctx": "Today a full charge (+300%) is gone in 30 units.",
    "opts": [
     o("secs", "Seconds of fire", "A charged gun fires hot for two or three seconds, then you wait again. A rhythm of wait and burn.", True),
     o("shot", "One shot", "The whole charge in the first volley. A sniper's rhythm."),
     o("units", "A number of units, as today, but more of them"),
    ]},
   {"id": "B5", "t": "Spreader and Detonator: one archetype or two",
    "ctx": "Spreader: fire moves between mutants while they live (Potluck, Contagion, Glow, chains). Detonator: a death sets off the mutants around it (Grease Fire, Volatile, Fireball, Dirty Bomb).",
    "opts": [
     o("two", "Two", "A Spreader soaks a knot and moves on. A Detonator hunts the first kill. Spread wants mutants alive; blasts want them dead.", True),
     o("one", "One: a crowd archetype"),
    ]},
  ]},
 {"id": "C", "title": "The nine I added", "chip": "Added", "label": "Why these",
  "intro": ["Each of these grows a part of the damage sum that none of your five does. Keep, fold or cut each one."],
  "today": [
   "Volume: Stacker, Slow Burn. Burst: Flash, Charger. State: Furnace, Frenzy. Crowd: Spreader, Detonator. Two fuels: Reactor, Combo. Target: Breaker, Hunter. Field: Warden, Trapper.",
   "The sheet's Archetypes tab has each one's engine, how it plays, what it is weak to and what is missing today.",
  ],
  "qs": [
   kfc("C1", "Furnace", "ride the redline", "Its engine is the gun's heat. You hold the gun near full and vent without locking out. 14 pieces, its own set and a keystone today.", "the Stacker"),
   kfc("C2", "Frenzy", "every kill makes the next one faster", "Its engine is a kill streak. You stay in the crowd and never stop killing. Weak to bosses and lulls. 4 pieces today.", "the Detonator"),
   kfc("C3", "Detonator", "deaths set off deaths", "Its engine is what a kill does to its neighbours, with blasts sized by the dead mutant's health. 12 pieces today.", "the Spreader"),
   kfc("C4", "Flash", "nothing lingers, all of it now", "Its engine is the whole burn landing at once. Short bursts at whatever is closest; no fire left behind. Only Flashpoint builds it today.", "the Charger"),
   kfc("C5", "Slow Burn", "paint it and walk away", "Its engine is how long a stack lasts and what it does after you stop aiming. You sweep the field and keep it lit. 9 pieces today.", "the Stacker"),
   kfc("C6", "Breaker", "the crack is the weapon", "Its engine is shields and armor breaking. Strong where there are shells; at a bare-health place the engine is off. 15 pieces today.", "the Combo",
       extra=o("bare", "Keep it, but give it something to break at every place", "For example a 'crust' its own fuel bakes onto bare health.")),
   kfc("C7", "Hunter", "one line of fire, one big target", "Its engine is damage on elites and bosses from range, with a narrow flame. Weak to swarms. 7 pieces today.", "the Stacker"),
   kfc("C8", "Warden", "nothing reaches the truck", "Its engine is slow, stun and freeze: time in the fire. Today slows don't add (the strongest wins), so it would need payoffs that grow. 14 pieces today.", "the Trapper"),
   kfc("C9", "Trapper", "burn the ground they have to cross", "Its engine is fire that stays where you put it: Hot Plate's patches, clouds, fields. 4 pieces today.", "the Warden", rec="fold"),
  ]},
 {"id": "D", "title": "The shape of the whole", "chip": "Shape", "label": "What the rubric will be used for",
  "intro": ["Once the list is settled, every set, keystone, exotic and behavior is tested against it and retooled, moved or cut. These decide how."],
  "today": [
   "Keystones exist for Frenzy, Furnace, Flash and Reactor (two). Ten archetypes have none.",
   "On the finished ad kits, burn duration is over its cap on 28 of 36, regen on 26, capacity on 29.",
  ],
  "qs": [
   {"id": "D1", "t": "How many archetypes in the end",
    "ctx": "",
    "opts": [
     o("many", "As many as play differently: 12 to 14", "Each needs a set, a keystone and exotics, so this is the most work.", True),
     o("eight", "About 8"),
     o("six", "About 6, each built deep"),
    ]},
   {"id": "D2", "t": "The families of two",
    "ctx": "Volume, Burst, State, Crowd, Two fuels, Target, Field.",
    "opts": [
     o("share", "Use them: the two in a family each get a set, and share what keeps them running", "A Reactor and a Combo both want mounts and fast swaps; a Stacker and a Slow Burn both want long burns. Lanes serve the family, sets serve the archetype.", True),
     o("alone", "No families: every archetype stands alone"),
     o("merge", "A family is one archetype with two ways to build it", "Seven archetypes."),
    ]},
   {"id": "D3", "t": "What each kind of item is for",
    "ctx": "Today a set's four lines often serve three archetypes.",
    "opts": [
     o("split", "Set: the engine. Keystone: changes how you fire. Exotic: one fuel's payoff for one archetype. Behaviors: small payoffs. Lanes, affixes, tuning: keep it running", "All four lines of a set work for one archetype. A keystone is the archetype's rule change (as Flashpoint is for Flash).", True),
     o("hybrid", "The same, but some sets are hybrids on purpose", "Two lines for one archetype and two for a neighbour, for builds that bridge."),
     o("free", "No fixed jobs: any item may do anything, as long as it names its archetype"),
    ]},
   {"id": "D4", "t": "Fuels and archetypes",
    "ctx": "Seven fuels, each with seven exotics today.",
    "opts": [
     o("lean", "Each fuel leans to two or three archetypes", "Rad Syrup to Stacker and Slow Burn; Hooch to Flash and Furnace. A fuel's exotics are its payoffs for those archetypes.", True),
     o("all", "Every fuel works in every archetype"),
     o("own", "Each archetype owns one fuel"),
    ]},
   {"id": "D5", "t": "The caps",
    "ctx": "You said a build should not go over a cap.",
    "opts": [
     o("keep", "Keep the caps; only affixes and tuning add to a capped sum", "A build picks the affixes that take each stat to its cap and no further. Nothing else in the kit can push it over.", True),
     o("loose", "Keep the caps; anything may add, and a build is just made not to overshoot"),
     o("drop", "Drop the caps for falling returns", "Each extra +10% is worth a little less than the last. Nothing is ever wasted, and nothing is ever finished."),
    ]},
   {"id": "D6", "t": "Who flies it",
    "ctx": "A Charger has to wait, a Combo has to prime and swap, a Furnace has to vent. The Shoggoth holds the trigger and aims at the crowd.",
    "opts": [
     o("pilot", "Every archetype gets a pilot that plays it the way it is meant to be played", "Each archetype's 'how you play it' becomes the Shoggoth's rule for that build.", True),
     o("hand", "Some archetypes are for playing by hand only"),
     o("same", "One pilot for all; archetypes must work when the trigger is simply held"),
    ]},
   {"id": "D7", "t": "Archetypes I missed, and anything else", "text": True, "ctx": "A way to play you want that is not on the list, a name you would change, a pair you would split or join."},
  ]},
]
