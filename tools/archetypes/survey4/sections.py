# The fourth archetype survey: the Stacker's kit, the first one written end to end.
import sys
sys.path.insert(0, "/home/claude/arche")
import data4 as H

def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}
def ch(key):
    return [o(i, name, text, r) for i, name, text, r in H.CH[key][1]]

SECTIONS = [
 {"id": "A", "title": "The Stacker's set: Hellmouth", "chip": "The set", "label": "Hellmouth today",
  "intro": ["A set is a ladder now: 2 pieces keep it running, 3 is the engine, 4 is the engine's big rule, five is the payoff. Hellmouth's 4-piece is already the Stacker's big rule. The other three lines are new. Nothing here has a number yet: the lab sizes them."],
  "today": [
   "2 pieces: all fuels +220% stack damage. A plain stat line, so it goes.",
   "3 pieces: +20% burn duration and +30% stack damage. Plain stats, so it goes.",
   "4 pieces: stacks stop expiring while the mutant stays in the cone. It stays: on a mutant you stay on, the count only climbs.",
   "Five pieces: Blowoff, a Furnace's payoff. It leaves; Boiler Room already has it.",
  ],
  "qs": [
   {"id": "A1", "t": "2 pieces: what keeps a Stacker running", "ctx": "A Stacker never lets off the trigger, so its limit is heat and fuel.", "opts": ch("set2")},
   {"id": "A2", "t": "3 pieces: the engine", "ctx": "The engine is the number of stacks on one mutant. The tick is fixed, so 'more' means more stacks landed.", "opts": ch("set3")},
   {"id": "A3", "t": "Five pieces: the payoff", "ctx": "The two 'for the stacks on it' lines that move here are Critical Mass (from Meltdown) and Battered (from Deep Fryer). Both names are also an exotic's, so the options carry new ones.", "opts": ch("set5")},
   {"id": "A4", "t": "How a five-piece effect works, for every set",
    "ctx": "Today each T5 piece among the five adds a chance, and a volley that rolls it hits x2. The Stacker's set is the pattern for the rest.",
    "opts": [
     o("always", "Always on with five pieces; each T5 piece among them makes it stronger", "The payoff is a rule you can count on, and better pieces still matter.", True),
     o("roll", "A roll each volley, as today", "Each T5 piece adds to the chance."),
     o("flat", "Always on, at one strength", "Five pieces of any tier give all of it."),
    ]},
  ]},
 {"id": "B", "title": "Keystone, exotics, behaviors", "chip": "The rest", "label": "What the Stacker has today",
  "intro": ["The rest of the kit: the keystone that changes how you fire, the four exotics, and the two behaviors."],
  "today": [
   "Lard's rule is decided: it pours. Its flow climbs while the trigger is held.",
   "The Stacker has no keystone. One exotic is worn at a time; Lard has three for the Stacker and Rad Syrup has one.",
   "Its behaviors today are Anvil and Fixated, and Anvil does nothing without Fixated.",
  ],
  "qs": [
   {"id": "B1", "t": "The keystone", "ctx": "A keystone takes its slot's lane and changes how you fire. Today one unit puts one stack on every mutant in the flame.", "opts": ch("key")},
   {"id": "B2", "t": "The four exotics",
    "ctx": "Gusher: Lard's pour climbs twice as high. Clarified: on a mutant carrying enough Lard, Lard bites its shield and armor as well as its health. Drip Tray (today's Rendering): every so many Lard stacks landed on one mutant put fuel back in the tank. Dose (Rad Syrup): as today. Rendering needs a new name because fuel back on a kill is now Fryer Oil's rule, Renders.",
    "opts": [
     o("ok", "As drafted", "", True),
     o("note", "With changes (in the note)"),
    ]},
   {"id": "B3", "t": "The behavior it lends", "ctx": "Each archetype has one behavior any build can borrow: a multiplier from its own part of the sum.", "opts": ch("lend")},
   {"id": "B4", "t": "Its own behavior: Anvil",
    "ctx": "Draft: every tenth unit lands a dozen stacks on the mutant carrying the most of yours. It no longer needs Fixated.",
    "opts": [
     o("ok", "As drafted", "", True),
     o("note", "With changes (in the note)"),
    ]},
  ]},
 {"id": "C", "title": "The pilot, and proving the pattern", "chip": "Pilot", "label": "Where this goes next",
  "intro": ["Every archetype gets a pilot that plays it as meant. And once this kit is agreed, something has to show that a kit made by these rules works."],
  "today": [
   "Today one pilot flies every build: it sweeps toward whatever is most urgent.",
   "Three pieces of this kit multiply the stacks landed (Lard's pour, the 3-piece, the keystone). They have to be sized together, and none has a number yet.",
  ],
  "qs": [
   {"id": "C1", "t": "What the Stacker's pilot aims at", "ctx": "Draft: hold the trigger and do not let go until the target dies or the gun is about to lock out; change target only on a kill.", "opts": ch("pilot")},
   {"id": "C2", "t": "Once this kit is agreed",
    "ctx": "",
    "opts": [
     o("lab", "Build the Stacker in the lab only and fly it before the other kits are written", "No release. It shows whether a kit made by these rules holds about what today's builds hold, and what the numbers want to be. The other fourteen are written knowing that, and you review the numbers before anything ships.", True),
     o("words", "Write all fifteen kits in words first, then build them together"),
     o("each", "Build each kit in the lab as it is agreed, and release them all together at the end"),
    ]},
   {"id": "C3", "t": "The kit after this one",
    "ctx": "You chose a family at a time after the first.",
    "opts": [
     o("blanket", "The Blanket, which finishes the Volume family", "", True),
     o("charger", "The Charger"),
     o("furnace", "The Furnace"),
     o("note", "Another (in the note)"),
    ]},
  ]},
 {"id": "D", "title": "The hybrids", "chip": "Hybrids", "label": "Two answers that don't add up",
  "intro": ["One thing from survey 3 needs settling before more sets are written."],
  "today": [
   "In survey 2 you set eighteen sets: fifteen pure and three hybrids.",
   "In survey 3, asked for three bridges, you picked all seven: Breaker and Spreader, Warden and Slow Burn, Reactor and Stacker, Stacker and Furnace, Brawler and Flash, Frenzy and Detonator, Hunter and Combo.",
   "Three sets are left over once each archetype has one: Tesla Coilworks, Hot Plate and Moonshine Run, which already are the first three.",
  ],
  "qs": [
   {"id": "D1", "t": "How many hybrid sets",
    "ctx": "",
    "opts": [
     o("seven", "Seven, in two waves: twenty-two sets in the end", "The three that exist come first. The other four are new sets (28 new parts, with names, art and a place to drop), written after everything else.", True),
     o("three", "Three, as the sets stand; the other four bridges come from lend behaviors", "A Stacker who wants a Furnace's heat borrows the Furnace's lend behavior rather than wearing a hybrid set. Eighteen sets, no new parts."),
     o("other", "Three, but a different three (in the note)"),
    ]},
   {"id": "D2", "t": "Anything else", "text": True, "ctx": "A line in the kit you would word differently, a piece that is missing, a name to change."},
  ]},
]
