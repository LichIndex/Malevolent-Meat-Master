# The fifth archetype survey, sections A to C: the Blanket's kit.
import sys
sys.path.insert(0, "/home/claude/arche")
import data5 as J

def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}
def ch(key):
    return [o(i, name, text, r) for i, name, text, r in J.CH[key][1]]

ABC = [
 {"id": "A", "title": "The Blanket's set: Whole Hog", "chip": "The set", "label": "Whole Hog today",
  "intro": ["The Blanket is the wide stacker: its engine is the number of mutants alight, and it is paid for every one of them. Whole Hog was a loot set, so all four of its lines are new. As before, nothing has a number yet."],
  "today": [
   "2, 3 and 4 pieces were loot lines and are cut.",
   "Five pieces: Prime Cut, x2 on elites and bosses. A Hunter's payoff: it moves to Meltdown.",
   "Napalm's rule is decided: it clings. A mutant lit with Napalm stays alight, so with Napalm the count only falls when mutants die.",
  ],
  "qs": [
   {"id": "A1", "t": "2 pieces: what keeps a Blanket running", "ctx": "A Blanket sweeps without a pause, so its limit is fuel and heat.", "opts": ch("set2")},
   {"id": "A2", "t": "3 pieces: the engine", "ctx": "The engine is how many mutants are alight. The flame only reaches so far and so wide.", "opts": ch("set3")},
   {"id": "A3", "t": "4 pieces: the engine's big rule", "ctx": "Every kill takes one off the count, so a Blanket that is winning pays itself less. Wildfire is listed for completeness: it does Clings' job a second time and reads like Hellmouth's rule without the cone.", "opts": ch("set4")},
   {"id": "A4", "t": "Five pieces: the payoff", "ctx": "You decided the Blanket is paid for the number of mutants alight. This is the shape of that pay.", "opts": ch("set5")},
  ]},
 {"id": "B", "title": "Keystone, exotics, behaviors", "chip": "The rest", "label": "What the Blanket has today",
  "intro": ["The Blanket is new, so almost all of this is new too."],
  "today": [
   "Of today's 178 pieces only the Fan nozzle fits it, and a lane is handling only now.",
   "Napalm's seven exotics point six ways today. Three become the Blanket's. " + J.OTHER_NAPALM,
  ],
  "qs": [
   {"id": "B1", "t": "The keystone", "ctx": "A keystone takes its slot's lane and changes how you fire.", "opts": ch("key")},
   {"id": "B2", "t": "The three exotics",
    "ctx": "Glob Launcher: as today without the x3; a splat lights everything it lands on, at any range. Ferment: while enough mutants are alight, Napalm bites shields and armor as well as health. Seeps Through: Napalm that lands on a mutant already alight seeps on to the nearest one that is not.",
    "opts": [o("ok", "As drafted", "", True), o("note", "With changes (in the note)")]},
   {"id": "B3", "t": "Its own behavior", "ctx": "The one that needs the engine.", "opts": ch("own")},
   {"id": "B4", "t": "The behavior it lends", "ctx": "A multiplier from its part of the sum (mutants reached) that any build can borrow.", "opts": ch("lend")},
  ]},
 {"id": "C", "title": "The pilot", "chip": "Pilot", "label": "How it is flown",
  "intro": ["The Stacker's pilot stays on one mutant. The Blanket's does the opposite."],
  "today": ["Draft: it never dwells on one mutant."],
  "qs": [
   {"id": "C1", "t": "What the Blanket's pilot aims at", "ctx": "", "opts": ch("pilot")},
  ]},
]
