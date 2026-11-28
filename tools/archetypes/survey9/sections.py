# The ninth archetype survey: the Burst family's sizes and its three redrafts.
def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

NOISE = "Four seeds a cell. Seeds differ by about three quarters of a level, so a difference under one level means nothing."
SECTIONS = [
 {"id": "A", "title": "The Burst family, sized", "chip": "Burst", "label": "What flew",
  "intro": ["Your survey 8 picks are in the lab kits. Figures are levels at the balanced place and the health place. A candidate's worth is against the kit without it. Nothing is released."],
  "today": [
   "The Charger is on the target: 35.2 and 33.0 with Pulse, 32.4 and 29.9 with no exotic. A full charge hits five times as hard and a kill gives three tenths of it back.",
   "The Flash is a level over: 36.2 and 35.1 with Kick, 34.8 and 33.6 with no exotic. That is with its three new lines already cut to the smallest size that still shows: 200 free units after a pause, the first second of a burst and what lands at once each 30% harder, the last quarter of the tank twice as hard.",
   "For the Flash's third exotic: a mutant under half its health takes Hooch twice as hard (0.4 and 1.5); Rocket Vent as today (0.3 and 0.9); the first second of a burst at half the fuel (nothing).",
   "For the Flash's own behavior: a kill puts 20 fuel back (0.5 and 0.3); a mutant under half health takes it half again as hard (nothing). Neither shows.",
   "For the behavior the Charger lends: the first second of a burst hits half again as hard (0.6 and 1.7); a mutant under half health takes it half again as hard (nothing).",
   NOISE,
  ],
  "qs": [
   {"id": "A1", "t": "The Flash, a level over the target", "ctx": "Its Flashpoint keystone is worth 4 to 5 levels by itself, as it ships today.",
    "opts": [
     o("keystone", "Trim Flashpoint's bonus up close from +180% to +80%", "Flown: 35.8 and 34.0 with Kick, 33.2 and 31.9 with no exotic. The set lines stay big enough to feel.", True),
     o("lines", "Trim the set lines further", "Each would then be worth under a level."),
     o("leave", "Leave it a level over"),
    ]},
   {"id": "A2", "t": "The Flash's third exotic", "ctx": "Kick and Rocket Line are in.",
    "opts": [
     o("low", "Backdraft: a mutant under half its health takes Hooch twice as hard", "Flown: 0.4 and 1.5. It shows at the health place only.", True),
     o("vent", "Rocket Vent, as today", "Flown: 0.3 and 0.9. It is a heat piece."),
     o("open", "Leave it open; nothing flown is good enough"),
    ]},
   {"id": "A3", "t": "The Flash's own behavior", "ctx": "Primed, and both candidates flown, are worth nothing.",
    "opts": [
     o("open", "Leave it open and keep flying candidates", "", True),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "A4", "t": "The behavior the Charger lends", "ctx": "",
    "opts": [
     o("front", "Head Start: the first second of a burst hits half again as hard", "Flown: 0.6 and 1.7. Any build that fires in bursts can borrow it.", True),
     o("open", "Leave it open"),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "B", "title": "The Range family, first pass", "chip": "Range", "label": "Not ready to ask",
  "intro": ["The Hunter and the Slow Burn have had a first pass. Neither is ready for choices: this is where they stand."],
  "today": [
   "Built from pieces that exist today, on Rad Syrup, both hold 26 at the balanced place. Today's Meltdown builds hold 34 and today's Slow Cooker builds 32 and 34.",
   "Rad Syrup is the reason. A Rad stack hits a seventh as hard as a Hooch stack, and its aging adds at most 80%. The two exotics that multiply it, Dose and Radiation Sickness, are each worth 4 levels.",
   "Sized up, the Slow Burn reaches 29.5 with aging at +100% a second up to +1,200%, and 32.7 with Radiation Sickness at half that aging.",
   "The Hunter holds 4 levels more on Hooch than on Rad Syrup (30.2 against 26.5). With its elite and far lines sized up it reaches 32.5, and 32.9 with Kick at the first sizes.",
   "Most of the pieces flown are under the noise in both kits. Two of Slow Cooker's lines flew exactly as nothing, which I have not looked into.",
   "Next: a second pass with new engine pieces for both, then choices for you.",
  ],
  "qs": [
   {"id": "B1", "t": "Anything else", "text": True, "ctx": "A piece to try for the Hunter or the Slow Burn, a number that looks wrong."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")
