# The third archetype survey: the list is settled; this is about what a kit is and where to start.
import sys, collections
sys.path.insert(0, "/home/claude/arche")
import data as D, data2 as E, data3 as G

def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

L = G.ledger(); KITS = G.kits()
vc = collections.Counter(p["verdict"] for p in L)
STAY = vc["Stays"] + vc["Stays, trimmed"] + vc["Stays, retool"]
setv = collections.Counter(p["verdict"] for p in L if p["kind"] == "Set line")
SET_STAY = setv["Stays"] + setv["Stays, trimmed"] + setv["Stays, retool"]
TO_WRITE = sum(x["to_write"] for x in KITS)
NOKEY = sum(1 for x in KITS if not x["keys"])
NOBEH = sum(1 for x in KITS if not x["beh"])
ENG = {a["name"]: a["engine"] for a in G.ARCH}

TODAY = {"Rad Syrup": "Today its stacks hit up to +80% harder the older they are.", "Fryer Oil": "Its rule today, fried cuts, was a loot rule and is cut."}
def the(n): return n if n in ("Flash", "Slow Burn", "Frenzy") else "the " + n
def rule_q(qid, fuel):
    today, opts = G.FUEL_RULE[fuel]; own = G.FUEL_OWN[fuel]
    return {"id": qid, "t": "%s's rule" % fuel,
            "ctx": "Its archetype is %s, whose engine is: %s %s" % (the(own), ENG[own][0].lower() + ENG[own][1:], TODAY.get(fuel, "Today it has no rule of its own.")),
            "opts": [o("r%d" % i, name, desc, i == 0) for i, (name, desc) in enumerate(opts)]}

SECTIONS = [
 {"id": "A", "title": "Each fuel's rule", "chip": "Fuel rules", "label": "Where this stands",
  "intro": ["You decided every fuel gets one rule of its own, and that its archetype is built on it. These are the seven rules. Each is one line with no numbers yet."],
  "today": [
   "Lard: Stacker. Napalm: Blanket. Thermite: Breaker. Ion Gel: Charger. Hooch: Flash. Rad Syrup: Slow Burn. Fryer Oil: Frenzy.",
   "Only Rad Syrup has a rule today. A rule belongs to the fuel, so every build that loads the fuel has it; the fuel's own archetype is the one that grows it.",
  ],
  "qs": [rule_q("A1", "Lard"), rule_q("A2", "Napalm"), rule_q("A3", "Thermite"), rule_q("A4", "Ion Gel"), rule_q("A5", "Hooch"), rule_q("A6", "Rad Syrup"), rule_q("A7", "Fryer Oil")]},
 {"id": "B", "title": "What a kit is", "chip": "The kit", "label": "The first pass",
  "intro": ["With the list settled I ran every piece through it once. A kit is what one archetype owns: a set, a keystone, exotics, behaviors. These decide its shape."],
  "today": [
   "%d of the 178 pieces stay in some form. %d set lines move to another archetype's set, %d exotics sit on a fuel that does not lean their way, %d lines are rewritten or become filler, %d are cut." % (STAY, vc["Moves"], vc["Out of place"], vc["Rewrite"] + vc["Goes"], vc["Cut"]),
   "%d of the fifteen archetypes have no keystone and %d have no behavior. The fifteen pure sets need %d new lines between them." % (NOKEY, NOBEH, TO_WRITE),
   "The sheet's Kits and Retool ledger tabs have all of it. Those verdicts follow the recommended answers below and change if you answer otherwise.",
  ],
  "qs": [
   {"id": "B1", "t": "A set's four lines",
    "ctx": "A set has lines at 2, 3 and 4 pieces and an effect at five. All four serve one archetype now.",
    "opts": [
     o("ladder", "A ladder: 2 keeps it running, 3 is the engine, 4 is the engine's big rule, five is the payoff", "Two pieces already steer you toward the way to play, and the full five cashes it in. Every set reads the same way.", True),
     o("engine", "Engine from the first line", "2, 3 and 4 all grow the engine; five is the payoff."),
     o("free", "No fixed order"),
    ]},
   {"id": "B2", "t": "Keystones",
    "ctx": "Seven today. Four have a home: Flashpoint (Flash), Fever Grip (Furnace), Feeding Frenzy (Frenzy), Reaction Chamber (Reactor). Gatling Drum would be a second for the Reactor. Can Opener and Double Distill fit no archetype.",
    "opts": [
     o("each", "One for each archetype: fifteen", "Each is that archetype's change to how you fire, as Flashpoint is Flash's. Eleven to write.", True),
     o("some", "Only where the way you fire really changes", "Perhaps eight or ten."),
     o("seven", "Keep seven, and rehome the three that have none"),
    ]},
   {"id": "B3", "t": "How a fuel's seven exotics are shared out",
    "ctx": "Each fuel has seven exotics, one a slot. You decided an exotic is one fuel's payoff for one archetype, and that a fuel leans to two or three.",
    "opts": [
     o("s3211", "Three for its own archetype, two and one for the two it leans to, one for the pairs", "Every any-fuel archetype then gets three exotics from the fuels that lean to it, and the Reactor and Combo share seven.", True),
     o("s421", "Four for its own, two for one lean, one for the pairs"),
     o("s7", "All seven for its own archetype", "The eight any-fuel archetypes get no exotics."),
    ]},
   {"id": "B4", "t": "Where each fuel leans",
    "ctx": "Proposed: Lard leans to Warden and Brawler. Napalm: Spreader, Warden. Thermite: Furnace, Hunter. Ion Gel: Breaker, Spreader. Hooch: Detonator, Furnace. Rad Syrup: Hunter, Stacker. Fryer Oil: Brawler, Detonator. Each any-fuel archetype is leaned to by two fuels.",
    "opts": [
     o("ok", "As drawn", "On this map 30 of the 49 exotics stay and 15 are out of place.", True),
     o("note", "With changes (in the note)"),
    ]},
   {"id": "B5", "t": "Behaviors",
    "ctx": "16 today, one a part, and a build can wear seven. %d archetypes have none; the Detonator has four." % NOBEH,
    "opts": [
     o("two", "Two for each archetype: one that needs its engine, one any build can borrow", "The second is a multiplier from that archetype's part of the sum: Marked is the Hunter's, and any build can wear it. A build wears its own and borrows from the rest, so all seven parts matter. Thirty behaviors.", True),
     o("one", "One for each archetype", "Fifteen. A build has one behavior that matters to it."),
     o("many", "Three or four for each archetype", "A pure build fills its parts with its own."),
    ]},
   {"id": "B6", "t": "Lanes",
    "ctx": "21 lanes, three a slot. Nine carry a bonus or rule of their own beyond handling: Stoker, Bloom, the Lance nozzle, Accumulator, Spool-Up Coil, Vent Cowl, Smoulder, Fan and the Flash igniter.",
    "opts": [
     o("handling", "Lanes are how the gun handles, and nothing more", "More flow or less fuel, wide or narrow, hot or cool, one tank or many. Each is marked with the families it suits. The nine extra lines move into sets, keystones or behaviors.", True),
     o("family", "Each family gets lanes of its own, bonuses allowed"),
     o("leave", "Leave lanes as they are"),
    ]},
  ]},
 {"id": "C", "title": "Sets and their homes", "chip": "Sets", "label": "The proposal",
  "intro": ["Eighteen sets, fifteen archetypes. This is which set serves which, going by what each set's lines already do."],
  "today": [
   "Stacker: Hellmouth. Blanket: Whole Hog. Hunter: Meltdown. Slow Burn: Slow Cooker. Flash: Last Call. Charger: Glacier Works. Furnace: Boiler Room. Frenzy: Deep Fryer. Spreader: Potluck. Detonator: Grease Fire. Reactor: Test Kitchen. Combo: Bandolier. Brawler: Oven Mitts. Warden: Walk-In Freezer. Breaker: Nutcracker.",
   "On this map %d of the 72 set lines stay in some form and %d move to another archetype's set (Deep Fryer's close lines go to Oven Mitts, Critical Mass to Hellmouth, Prime Cut to Meltdown)." % (SET_STAY, setv["Moves"]),
   "Three sets are left over, and each already bridges two archetypes.",
  ],
  "qs": [
   {"id": "C1", "t": "The fifteen homes",
    "ctx": "",
    "opts": [
     o("ok", "As drawn", "", True),
     o("note", "With changes (in the note)"),
    ]},
   {"id": "C2", "t": "The three hybrids", "many": True,
    "ctx": "Pick three. The first three are what the left-over sets already are. Each bridges engines from different parts of the sum, as you decided.",
    "opts": [
     o("brk_spr", "Breaker and Spreader (Tesla Coilworks, as it stands)", "Two shield lines and a chain: breaks that travel.", True),
     o("wrd_slb", "Warden and Slow Burn (Hot Plate, as it stands)", "Burning ground laid at the far end of the flame and left to burn.", True),
     o("rea_stk", "Reactor and Stacker (Moonshine Run, as it stands)", "Two fuels meeting on every other unit, and more flow after a swap.", True),
     o("stk_fur", "Stacker and Furnace", "Holding the trigger feeds both."),
     o("brw_fla", "Brawler and Flash", "Point-blank bursts."),
     o("frz_det", "Frenzy and Detonator", "Kills that feed kills."),
     o("hnt_cmb", "Hunter and Combo", "Prime the big one, then finish it."),
    ]},
   {"id": "C3", "t": "Pieces that fit no archetype",
    "ctx": "Can Opener, Double Distill, the Dregs behavior, and the five-piece effects that have no condition (Fresh Tank, Second Helping, Long Shot and One More Round, on seven sets).",
    "opts": [
     o("rewrite", "Rewrite each for an archetype, keeping the name where it still fits", "Can Opener could become the Breaker's keystone; a five-piece effect becomes its set's payoff.", True),
     o("cut", "Cut them and write new ones"),
    ]},
  ]},
 {"id": "D", "title": "The 42, and where to start", "chip": "Next", "label": "What comes next",
  "intro": ["Two pieces of writing are ahead: the 42 pair effects, and fifteen kits. These decide the order."],
  "today": [
   "You chose 42 pair effects, one for each order, each with a pop and a mark. The sheet has 21 one-line sketches, each in one order; the mirrors are not written.",
   "A kit is a fuel rule (for seven of them), a set, a keystone, its exotics, its behaviors and its pilot.",
  ],
  "qs": [
   {"id": "D1", "t": "How the 42 get written",
    "ctx": "",
    "opts": [
     o("grid", "A grid with a logic", "The fuel already burning decides the kind of mark; the fuel landing decides the kind of pop. Each of the 42 then gets its own name and twist. Learn seven marks and seven pops and you can read all 42.", True),
     o("hand", "Each one by hand, with no shared logic", "The most character, the most to learn."),
     o("mirror", "Start from the 21 sketches and write each one's mirror"),
    ]},
   {"id": "D2", "t": "When the 42 get written",
    "ctx": "Reactor and Combo depend on them; the other thirteen only meet them at base strength.",
    "opts": [
     o("after", "After the first kits: their own stage, their own survey", "", True),
     o("now", "Next, before any kit"),
     o("with", "Alongside the kits"),
    ]},
   {"id": "D3", "t": "The order of work on the kits",
    "ctx": "",
    "opts": [
     o("one", "One archetype end to end first, as the pattern", "Its fuel rule, set, keystone, exotics, behaviors and pilot, written and put to you. Then the rest, a family at a time.", True),
     o("layer", "A layer at a time", "All the fuel rules, then all the sets, then keystones, exotics, behaviors."),
     o("family", "A family at a time from the start"),
    ]},
   {"id": "D4", "t": "Which archetype goes first",
    "ctx": "",
    "opts": [
     o("stacker", "Stacker", "The plainest engine, on Lard, the first fuel anyone owns.", True),
     o("charger", "Charger", "Your Pent-Up build, and the furthest from working today."),
     o("furnace", "Furnace", "The best supplied today: the least to write, the most to check against."),
     o("note", "Another (in the note)"),
    ]},
   {"id": "D5", "t": "Anything else", "text": True, "ctx": "A verdict in the ledger you disagree with, a set you want elsewhere, a rule you would word differently."},
  ]},
]
