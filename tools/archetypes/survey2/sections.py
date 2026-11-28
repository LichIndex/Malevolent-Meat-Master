# The second archetype survey: what the answers to the first one opened.
import sys
sys.path.insert(0, "/home/claude/arche")
import data as D, data2 as E

def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

def fuel(qid, name, ctx, opts):
    return {"id": qid, "t": "%s's own archetype" % name, "ctx": ctx, "opts": opts}

P = E.pieces()
def n_ok(sid):
    home = E.SETFIT[sid][0]; homes = [h for h in E.NAMES if h in home]
    return sum(1 for n in (2, 3, 4, 5) if next(x for x in P if x["name"] == "%s %d" % (D.C["sets"][sid]["name"], n))["fit"] in homes)
FITS3 = sum(1 for sid in E.SETFIT if n_ok(sid) >= 3)

SECTIONS = [
 {"id": "A", "title": "The fuels", "chip": "Fuels", "label": "The fuels today",
  "intro": ["Your note on survey 1: each fuel should have an archetype based around its rules. This section is about what that means and which archetype is whose."],
  "today": [
   "Only Rad Syrup has a rule of its own: its stacks age. Fryer Oil's rule was a loot rule, which you cut. The other five fuels are numbers and a reaction.",
   "Each fuel has seven exotics. Thermite's lean hard one way (four of the seven are about armor breaking). Napalm's point six ways.",
   "The sheet's Fuels tab has each fuel's numbers, reaction and exotics, and the archetype proposed for it.",
  ],
  "qs": [
   {"id": "A1", "t": "What 'an archetype for each fuel' means",
    "ctx": "You also chose that each fuel leans to two or three archetypes.",
    "opts": [
     o("own", "Seven of the fifteen are a fuel's own", "In its own archetype the fuel's rule is the engine: Rad Syrup ages, and Slow Burn is the archetype of things that grow with time. The other eight archetypes work with any fuel, and each fuel still leans to one or two of them.", True),
     o("more", "Seven more archetypes, one a fuel, beside the fifteen", "A Napalm build, a Hooch build and so on, each with an engine of its own. Twenty-two in all."),
     o("every", "Every archetype is built for one fuel", "About two archetypes a fuel, and none that works with any fuel."),
    ]},
   {"id": "A2", "t": "A rule for every fuel",
    "ctx": "If a fuel's archetype is built around its rules, five fuels have no rule to build on.",
    "opts": [
     o("rule", "Every fuel gets one rule of its own, and its archetype is built on it", "As aging is Rad Syrup's. For example: Lard pours faster the longer the trigger is held; an idle Ion Gel tank holds a charge. The sheet has one line for each.", True),
     o("nums", "A fuel's rules are its numbers and its pair effects; no new rules"),
     o("exo", "A fuel's rules are its seven exotics", "The exotics carry the fuel's archetype; the fuel itself stays plain."),
    ]},
   fuel("A3", "Lard", "The coolest fuel (heat x0.6) and the first one owned. Three of its seven exotics slow or trip (Slip, Slick, Greased Feed).", [
     o("stacker", "Stacker", "The fuel you can pour without stopping.", True),
     o("warden", "Warden", "Slippery: most of its exotics already hold mutants in place."),
     o("spreader", "Spreader", "Its reaction already splashes onto the nearest mutant."),
   ]),
   fuel("A4", "Napalm", "The longest burn (x1.6) and the best bite on health (x1.35).", [
     o("blanket", "Blanket (the wide stacker)", "What it touches stays lit, so one sweep keeps the whole field alight.", True),
     o("slow", "Slow Burn", "The longest burn belongs with the archetype of long burns."),
     o("spreader", "Spreader", "Contagion and Plague are already its."),
   ]),
   fuel("A5", "Thermite", "x2.0 on armor, and hot (x1.2). Four of its seven exotics are about armor breaking; two pay for heat.", [
     o("breaker", "Breaker", "", True),
     o("furnace", "Furnace", "Forge Blast and Heat Sink are already its."),
     o("hunter", "Hunter", "Lance: a long narrow flame that eats plate."),
   ]),
   fuel("A6", "Ion Gel", "x2.2 on shields. Its still is a Capacitor Stack and its tank a battery. Its reaction is a stun, and Pulse already charges for 2 s and fires at once.", [
     o("charger", "Charger", "A fuel that holds a charge.", True),
     o("breaker", "Breaker", "The shield half of breaking, as Thermite is the armor half."),
     o("warden", "Warden", "Stuns: its reaction, Static Field, Storm Line."),
   ]),
   fuel("A7", "Hooch", "The hardest hit and the shortest burn (x1.4, x0.6), and the hottest fuel (x1.5). Its reaction lands everything at once.", [
     o("flash", "Flash", "", True),
     o("detonator", "Detonator", "Fireball and Flashbang are already its."),
     o("furnace", "Furnace", "The hottest fuel; Redline and Rocket Vent are already its."),
   ]),
   fuel("A8", "Rad Syrup", "The weakest hit (x0.19) and the only fuel with a rule: a stack hits up to +80% harder the older it is.", [
     o("slow", "Slow Burn", "", True),
     o("stacker", "Stacker", "Dose and Critical Mass count the stacks on a mutant."),
     o("hunter", "Hunter", "A boss lives long enough to age it."),
   ]),
   fuel("A9", "Fryer Oil", "A weak, hot, short burn (hit x0.85, heat x1.3, burn x0.8). Its exotics pay for kills (Seasoned Oil, Fry Station) and for time in the oil (Battered, Crispy).", [
     o("frenzy", "Frenzy", "", True),
     o("brawler", "Brawler", "Time in the oil is time up close."),
     o("combo", "Combo", "Tenderise and Crispy soften a mutant for every other fuel: the fuel that primes."),
   ]),
  ]},
 {"id": "B", "title": "The list, redrawn", "chip": "The list", "label": "What survey 1 changed",
  "intro": ["Your answers added two archetypes, joined two and cut two. Each change left a question."],
  "today": [
   "Fifteen: Stacker, Blanket. Hunter, Slow Burn. Flash, Charger. Furnace, Frenzy. Spreader, Detonator. Reactor, Combo. Brawler, Warden. Breaker.",
   "New: the Blanket (your wide stacker) and the Brawler (close as its own archetype). Warden and Trapper are one. Loot and survival are gone.",
   "Of today's pieces the Blanket has 1, Flash 2, Frenzy 4, the Brawler 5.",
  ],
  "qs": [
   {"id": "B1", "t": "The wide stacker: what it is paid for",
    "ctx": "Working name: the Blanket. Leave a better name in the note.",
    "opts": [
     o("count", "The number of mutants alight", "Every stack hits harder for each mutant burning. Ten alight beats one, whatever is on them.", True),
     o("total", "The total stacks alive on the field", "It counts stacks, not mutants: nearer to the Stacker."),
     o("cone", "The mutants in the flame right now", "It pays for how many each volley touches: a wide flame is all of it."),
    ]},
   {"id": "B2", "t": "Slow Burn and the Hunter",
    "ctx": "You gave far to the Hunter, and noted that Slow Burn gains the further out it is applied.",
    "opts": [
     o("family", "Two archetypes in one family, sharing reach", "The Hunter gets the far bonuses and the one big target. Slow Burn needs no far bonus: fire lit far out has simply burned and aged longer by the time they arrive.", True),
     o("bonus", "Slow Burn gets a far rule of its own", "A stack lasts longer, or ages faster, the further out it landed."),
     o("fold", "Fold Slow Burn into the Hunter", "One long-range archetype."),
    ]},
   {"id": "B3", "t": "The Brawler's engine",
    "ctx": "Today the game keeps only the strongest close bonus, so a second close piece does nothing. An engine has to be able to grow.",
    "opts": [
     o("crowd", "How many mutants are close", "The more of them in your face, the harder it hits. It wants to be surrounded.", True),
     o("near", "How close the nearest one is", "Point-blank hits hardest. One mutant at arm's length is enough."),
     o("time", "How long you have held your ground", "A bonus that builds while mutants stay close, and resets when the front clears."),
    ]},
   {"id": "B4", "t": "What keeps a Brawler standing",
    "ctx": "Survival lines are cut, and the Brawler lives where the bites are.",
    "opts": [
     o("stagger", "It staggers what is in its face", "Short stuns on the nearest mutants: the Warden's tools at arm's length, which is why the two share a family.", True),
     o("kills", "A kill up close buys a moment", "After a close kill the next bite misses."),
     o("none", "Nothing", "It trades hearts for damage and holds lower for it."),
    ]},
   {"id": "B5", "t": "What a Frenzy's streak raises",
    "ctx": "Your rule: the tick never speeds up, only the rate stacks are applied. Today Feeding Frenzy raises stack damage, +10% a kill.",
    "opts": [
     o("flow", "Flow: each kill makes the gun pour faster", "More stacks a second, up to a cap, draining when the kills stop.", True),
     o("dmg", "Stack damage, as today"),
     o("both", "Half of each"),
    ]},
   {"id": "B6", "t": "How far the tick rule reaches",
    "ctx": "Nothing makes burns tick faster. Three things today deliver a burn's damage sooner without touching the tick: Flashpoint (the whole burn at once), Flashover (what is left, at once) and Burn-off (half the time, more a tick).",
    "opts": [
     o("tick", "Only a faster tick is ruled out", "All three stay.", True),
     o("burnoff", "Burn-off goes too", "Nothing may shorten a burn to hurry its damage. Landing it all at once is a different thing, and stays."),
    ]},
   {"id": "B7", "t": "Warden and Trapper as one",
    "ctx": "Slow, stun, freeze and fire on the ground are one archetype now. Today slows don't add: the strongest wins, so one slow is as good as five.",
    "opts": [
     o("held", "The Warden: paid for every second a mutant has been held", "Slows, freezes and burning ground all count as holding. The longer it is held, the harder it is hit.", True),
     o("ground", "The Trapper: the ground is the engine", "Patches grow, join and last; slowing is something the ground does."),
     o("ice", "The Freezer: freeze and shatter", "Holding builds toward a freeze, and the shatter is the damage."),
    ]},
   {"id": "B8", "t": "The families",
    "ctx": "Volume: Stacker, Blanket. Range: Hunter, Slow Burn. Burst: Flash, Charger. State: Furnace, Frenzy. Crowd: Spreader, Detonator. Two fuels: Reactor, Combo. Ground: Brawler, Warden. The Breaker stands alone.",
    "opts": [
     o("ok", "As drawn", "", True),
     o("target", "The Breaker joins the Hunter (Target), and Slow Burn joins Volume"),
     o("note", "Something else (in the note)"),
    ]},
   {"id": "B9", "t": "Fifteen",
    "ctx": "You picked 12 to 14. Your answers made 15.",
    "opts": [
     o("ok", "Fifteen is fine", "", True),
     o("trim", "Trim one (say which in the note)"),
    ]},
  ]},
 {"id": "C", "title": "The 21 pairs", "chip": "Pairs", "label": "Today",
  "intro": ["You chose a named effect for every pair of fuels. Three things decide what kind of thing those effects are."],
  "today": [
   "Each fuel has one reaction that any second fuel sets off (seven), and four pairs have an effect of their own: Tar, Inferno, Thermal shock, Isotope arc.",
   "The sheet's Fuel pairs tab sketches a name and one line for all 21, yours among them: Breaching Charge (Thermite, then Hooch) and Ionized (Rad Syrup, then Ion Gel).",
  ],
  "qs": [
   {"id": "C1", "t": "One system or two",
    "ctx": "Reactor and Combo both live on what two fuels do together. The Reactor wants it to happen often; the Combo wants what it leaves to be strong.",
    "opts": [
     o("one", "One system: each pair's effect has a pop and a mark", "The pop is the burst when the second fuel lands, and the Reactor grows it. The mark is the state it leaves, and the Combo grows it. The seven single-fuel reactions go.", True),
     o("two", "Two systems", "The seven reactions stay, for the Reactor. The 21 pair effects are added, for the Combo."),
     o("same", "One system, one thing", "No pop and mark. Reactor and Combo grow the same effect, one by how often and one by how hard."),
    ]},
   {"id": "C2", "t": "Whether order matters",
    "ctx": "Your examples have an order: Thermite softens, then Hooch blows it apart.",
    "opts": [
     o("fixed", "21 effects, each with a fixed order", "One fuel primes, the other finishes. Thermite then Hooch is Breaching Charge; Hooch then Thermite is nothing special. Which tank goes first becomes a decision.", True),
     o("either", "21 effects, either order", "Whichever lands second sets it off. Easiest to learn, and firing every tank at once works fully."),
     o("both", "42: each order is its own effect"),
    ]},
   {"id": "C3", "t": "Who gets them",
    "ctx": "",
    "opts": [
     o("base", "Any gun with the two fuels, at a base strength", "Reactor and Combo pieces grow them. Every other archetype gets a reason to carry a second fuel.", True),
     o("only", "Only Reactor and Combo builds", "Their set or keystone switches the pairs on."),
    ]},
   {"id": "C4", "t": "Pairs you already have a picture for", "text": True, "ctx": "Any of the 21 where you know what should happen, or a sketch in the sheet you would throw out."},
  ]},
 {"id": "D", "title": "Sets, after the cuts", "chip": "Sets", "label": "Where the sets stand",
  "intro": ["Nothing gets assigned or rewritten yet. These only settle how many sets there are and what a hybrid is."],
  "today": [
   "The cut empties three sets: Whole Hog, Last Call and Oven Mitts keep only their five-piece effects.",
   "%d of the 18 sets already have three or four lines for one archetype of the new list." % FITS3,
   "Fifteen archetypes; eighteen sets, each dropping at its own place.",
  ],
  "qs": [
   {"id": "D1", "t": "Loot riders on damage pieces",
    "ctx": "Nutcracker 2 (broken shells drop Chemicals and Scrap), Deep Fryer 2 (kills drop +25% raw meat) and the Deep-Fry Crown (fried cuts are worth +50%) carry a loot rider. Fryer Oil's own rule is fried cuts.",
    "opts": [
     o("cut", "They go too", "The same rule as the loot sets: these pieces scale damage and nothing else.", True),
     o("keep", "Small riders may stay as flavour"),
    ]},
   {"id": "D2", "t": "The three emptied sets",
    "ctx": "",
    "opts": [
     o("reuse", "Keep the names and places; write them new lines for archetypes that have no set", "A first fit: Oven Mitts for the Brawler, Last Call for Flash, Whole Hog as a hybrid.", True),
     o("remove", "Remove the three sets", "Fifteen sets, one an archetype."),
     o("later", "Decide when sets are assigned"),
    ]},
   {"id": "D3", "t": "How many sets",
    "ctx": "",
    "opts": [
     o("18", "Eighteen, as today: fifteen pure and three hybrids", "Every place keeps its set.", True),
     o("15", "Fifteen pure; hybrids later, if at all"),
     o("more", "More: some archetypes get a second set"),
    ]},
   {"id": "D4", "t": "What a hybrid set bridges",
    "ctx": "You chose hybrids on purpose. By your one-engine rule, a second engine only helps if it multiplies the first.",
    "opts": [
     o("mult", "Two engines from different parts of the sum", "They multiply: a Hunter with a Frenzy's streak, a Breaker whose breaks chain like a Spreader's. Never two that share a sum.", True),
     o("fam", "The two archetypes of a family", "They already share what keeps them running."),
     o("later", "Case by case, once the pure sets are written"),
    ]},
   {"id": "D5", "t": "Anything else", "text": True, "ctx": "A name to change, an archetype that reads wrong in the sheet, something the list still lacks."},
  ]},
]
