# The fourteenth archetype survey: the Crowd family's kits.
def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

SECTIONS = [
 {"id": "A", "title": "The Detonator", "chip": "Detonator", "label": "What flew",
  "intro": ["Grease on Hooch, today's pilot. Figures are levels at the balanced place and the health place, each piece against the kit without it. Four seeds unless it says two. Nothing is released."],
  "today": [
   "It holds 35.6 and 35.8, and 27.8 at the armor place. On the target, and no longer weak at the health place.",
   "2-piece, First Kill, the mutant with the least health left in the flame takes the volley +300%: 1.1 and 4.9. This is what carries it where mutants are big.",
   "3-piece, the blast, a death lands 75% of the dead mutant's full health on everything within reach: 3.8 and 1.8. At 100% the kit holds 35.7, at 50% 34.6.",
   "4-piece, the blast reaches 200 px, not 100: 2.5 and 1.4.",
   "Keystone, Short Fuse, a mutant blasts once at half the size when it falls under half health: 1.8 and 3.8.",
   "Under the noise, two seeds: a kill puts fuel back, a blast finishes a mutant it leaves under 20% or 35%, each link of a chain blasts half again as hard, an elite's blast three times the size (1.7 and -0.7).",
   "Exotics, two seeds: Fireball, Flashbang and Door-Kicker add nothing. Kick holds 41.2 and 40.2, which is section C.",
   "The five-piece is empty: Grease has no five-piece effect of its own.",
  ],
  "qs": [
   {"id": "A1", "t": "The Detonator's rules",
    "ctx": "Grease 2: First Kill. 3: the blast. 4: its reach. Keystone: Short Fuse.",
    "opts": [
     o("take", "Take these four, as sized", "On the target at 35.6 and 35.8.", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "A2", "t": "Its five-piece and its exotic", "ctx": "Both are open. Nothing flown fills either.",
    "opts": [
     o("redraft", "I draft and fly candidates for both", "The kit is on the target without them, so they come with a trim.", True),
     o("empty", "Leave both empty for now"),
    ]},
  ]},
 {"id": "B", "title": "The Spreader", "chip": "Spreader", "label": "What flew",
  "intro": ["Potluck on Napalm with Plague, today's pilot. Four seeds."],
  "today": [
   "It holds 35.1 and 36.3, and 27.8 at the armor place. On the target.",
   "2-piece, stacks that move put fuel back: 4.0 and 4.9 (on the 25% kit with no exotic).",
   "3-piece, every burning mutant shares 35% of its stacks a second with the 4 nearest within 100 px. At 25% the kit holds 34.6, at 50% 36.0.",
   "The other pieces, measured on the 25% kit with no exotic. Reach, to the 8 nearest within 150 px: 1.4 and -0.1. Shared stacks hit twice as hard: 1.4 and 0.5. Carrier, a volley's stacks also land on the 3 nearest mutants: 2.0 and 1.4.",
   "Exotics on a smaller kit, two seeds: Plague 3.3 and 2.8, Never Dries 1.9 and 2.5, Contagion nothing. Ferment adds 5.3 and 2.4 but it is the Blanket's.",
   "Heaped Plate as today: 0.2 and 0.7. Nothing.",
   "One thing to know: Plague sits on the igniter, where I had the keystone. With Plague worn, Carrier flew as a set line. On another slot a keystone costs its lane, and I have not flown what that costs this kit.",
  ],
  "qs": [
   {"id": "B1", "t": "The Spreader's rules",
    "ctx": "Potluck 2: moved stacks put fuel back. 3: the sharing. 4: its reach. Five: shared stacks hit twice as hard. Keystone: Carrier.",
    "opts": [
     o("take", "Take these five, as sized", "On the target at 35.1. I place Carrier on a slot and size again.", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "B2", "t": "The Spreader's exotics on Napalm", "ctx": "The Blanket has Ferment, Glob Launcher and Seeps Through.",
    "opts": [
     o("plague", "Plague and Never Dries as today; Contagion redrafted", "Flown: 3.3 and 2.8, 1.9 and 2.5, and nothing.", True),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "C", "title": "Kick", "chip": "Kick", "label": "What flew",
  "intro": ["Hooch's exotic: every 50 units of Hooch, everything in the cone takes 36 extra stacks and a 0.4 second stun."],
  "today": [
   "On the Detonator it holds 41.2 and 40.2, eight to twelve levels over the kit without it (two seeds).",
   "On the Furnace it added nothing. The Hunter was sized with it.",
   "The difference is flow. The Furnace pours 13 units a second, so it kicks every four seconds. The Detonator's gun pours about 40, so it kicks nearly every second and mutants spend much of the run stunned.",
  ],
  "qs": [
   {"id": "C1", "t": "Kick", "ctx": "It is one of the Flash's three exotics.",
    "opts": [
     o("cap", "Give it a floor between kicks; I fly the size", "So that a fast gun cannot keep a crowd stunned.", True),
     o("leave", "Leave it as today", "Then it is the Detonator's best piece by far."),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "D", "title": "What comes next", "chip": "Next", "label": "Where it stands",
  "intro": ["Ten of fifteen archetypes have a kit on the target."],
  "today": ["Left: Ground (Brawler, Warden), Two fuels (Reactor, Combo), Target (Breaker)."],
  "qs": [
   {"id": "D1", "t": "The next family", "ctx": "Flown first, then surveyed.",
    "opts": [
     o("ground", "Ground: the Brawler and the Warden", "", True),
     o("two", "Two fuels: the Reactor and the Combo", "The 42 pair effects come with it."),
     o("target", "Target: the Breaker"),
    ]},
   {"id": "D2", "t": "Anything else", "text": True, "ctx": "A piece to try, a number that looks wrong."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")
