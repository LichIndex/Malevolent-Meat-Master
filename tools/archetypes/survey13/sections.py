# The thirteenth archetype survey: the Crowd family's engines.
def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

SECTIONS = [
 {"id": "A", "title": "The Detonator", "chip": "Detonator", "label": "What flew",
  "intro": ["Grease, any fuel: flown on Hooch with no keystone and no exotic. Figures are levels at the balanced place and the health place. Two seeds, so treat a difference under a level and a half as nothing. Nothing is released."],
  "today": [
   "From today's pieces it held 27.3 and 24.9. Grease's kill blasts land a few stacks, and they are worth nothing even at 40 times the size.",
   "New engine: a mutant that dies blasts a share of its own full health into everything near it. What the blast kills blasts too, a tick later.",
   "Blast of 25% within 100 px: 28.2 and 25.2. 100% within 200 px: 33.5 and 28.1. 200% within 200 px: 35.6 and 28.2. 400%: 36.1 and 28.5.",
   "Reach is worth as much as size: 200% within 100 px holds 33.2 against 35.6 at 200 px.",
   "A kill putting 3 fuel back: 0.3 and 0.4 on the small blast. Not flown apart on the big one.",
   "On Fryer Oil the small-blast kit held two levels less than on Hooch.",
   "It is weak at the health place: big mutants, few chains.",
  ],
  "qs": [
   {"id": "A1", "t": "The Detonator's engine",
    "ctx": "Grease 3 would be the blast, Grease 4 its reach.",
    "opts": [
     o("hp", "A death blasts a share of the dead mutant's full health into what stands near it", "Flown: 35.6 at 200% within 200 px. I size it with the rest of the kit.", True),
     o("stacks", "Keep today's blasts of stacks", "Flown: nothing at any size."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "A2", "t": "The health place", "ctx": "It holds 28 there with the blast as flown. Other kits hold 31 to 36.",
    "opts": [
     o("lift", "Look for a piece that carries it there: a keystone or a five-piece", "I fly candidates first. An elite's blast counting for more is one.", True),
     o("leave", "Leave it: a Detonator is bad against a few big mutants by design"),
    ]},
  ]},
 {"id": "B", "title": "The Spreader", "chip": "Spreader", "label": "What flew",
  "intro": ["Potluck, any fuel: flown on Napalm with no keystone and no exotic. Two seeds."],
  "today": [
   "From today's pieces it held 26.7 and 24.8. Potluck passes 5 or 10 stacks a second, against a gun that lands hundreds. The gun was also dry: it fired a fifth of the time.",
   "New engine: every burning mutant shares part of its stacks each second with its nearest neighbours. A shared stack is not shared again.",
   "Sharing alone did little: 25% within 100 px held 27.2 and 26.6. The gun was still dry.",
   "With fuel back for every stack that moves (one unit for five stacks): 25% holds 29.9 and 31.3, 50% holds 30.7 and 34.1, 50% to the 8 nearest within 150 px holds 32.4 and 34.9, and 100% holds 34.2 and 35.8.",
   "In that kit Patient Zero is worth 0.5 and 0.8, and Heaped Plate 0.4 and 1.2. Both are under the noise now.",
   "On Lard the first sharing kit held two and a half levels less than on Napalm at the balanced place.",
  ],
  "qs": [
   {"id": "B1", "t": "The Spreader's engine", "ctx": "Potluck 3 would be the sharing.",
    "opts": [
     o("share", "Every burning mutant shares part of its stacks each second with its nearest neighbours", "Flown: 34.2 and 35.8 at 100% to the 8 nearest within 150 px. I size it with the kit.", True),
     o("today", "Keep today's passing of a few stacks", "Flown: 26.7, and 27.7 at five times the size."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B2", "t": "Potluck's 2-piece", "ctx": "The piece that keeps it running.",
    "opts": [
     o("fuel", "Stacks that move put fuel back", "Flown at the balanced place: without it the sharing is worth half a level, with it three.", True),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B3", "t": "Patient Zero and Heaped Plate", "ctx": "Potluck's 4-piece and five-piece. Neither does anything once every mutant shares.",
    "opts": [
     o("redraft", "Redraft both and fly the candidates", "Heaped Plate was due a retool anyway: it counts stacks on one mutant, a Stacker's measure.", True),
     o("keep", "Keep both as today"),
    ]},
   {"id": "B4", "t": "Anything else", "text": True, "ctx": "A piece to try, a number that looks wrong."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")
