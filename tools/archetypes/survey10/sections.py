# The tenth archetype survey: the Range family after its second pass.
def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

NOISE = "Four seeds a cell unless it says two. Seeds differ by about three quarters of a level, so a difference under one level means nothing."
SECTIONS = [
 {"id": "A", "title": "The Hunter", "chip": "Hunter", "label": "What flew",
  "intro": ["Meltdown, any fuel. Engine: damage on elites and bosses, from range. Figures are levels at the balanced place and the health place, each piece against the kit without it. Nothing is released."],
  "today": [
   "Flown on Hooch with Kick it holds 34.1 and 33.3, and 28.8 at the armor place. Today's Meltdown builds hold 33.7 and 34.3 at the balanced place. On Rad Syrup the same kit holds 4 levels less.",
   "Works: every stack on an elite or a boss hits five times as hard (1.9 and 2.0). Everything beyond 300 px takes four times the damage, moved from the Lance nozzle to the set (1.9 and 3.5). Meltdown's far effect as today (2.2 and 3.1). A volley that lands on an elite gives half its fuel back (1.1 and 1.1).",
   "Nothing: the Can Opener keystone as today (0.1 and 0.0).",
   "A pilot that goes for the biggest mutant first flew a level worse than today's pilot.",
   NOISE,
  ],
  "qs": [
   {"id": "A1", "t": "The Hunter's rules",
    "ctx": "Meltdown 2: a volley that lands on an elite or a boss gives fuel back. 3: stacks on elites and bosses hit harder. 4: everything far off takes more. Five: the far effect, as today.",
    "opts": [
     o("take", "Take these four, sized in the lab to the target", "Each one flew at a level or more.", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "A2", "t": "The Hunter's keystone", "ctx": "Can Opener is worth nothing in this kit.",
    "opts": [
     o("redraft", "I redraft it and fly the candidates", "", True),
     o("keep", "Keep Can Opener as today"),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "A3", "t": "The Hunter's pilot", "ctx": "Every archetype gets its own pilot. The first one tried flew worse.",
    "opts": [
     o("today", "Today's pilot, until a Hunter's pilot beats it", "I keep flying candidates.", True),
     o("biggest", "The biggest mutant first, as flown", "A level worse."),
    ]},
  ]},
 {"id": "B", "title": "The Slow Burn", "chip": "Slow Burn", "label": "What flew",
  "intro": ["Rad Syrup, Slow Cooker. Engine: how long a stack has been burning. This one took the most work, and it only reaches the target with aging far past what Rad Syrup has today."],
  "today": [
   "A Rad stack hits a seventh as hard as a Hooch stack, and today its aging adds 12% a second up to 80%. From today's pieces the kit held 26.",
   "With Slow Cooker's 4-piece growing the aging to +200% a second up to +2,000%, it holds 30.8 and 27.5, and 35.2 and 31.6 with Radiation Sickness (two seeds). At +500% a second it holds 34.5 and 29.7, and 37.8 and 33.1 with Radiation Sickness.",
   "Works as today: Radiation Sickness (4.2 and 3.5), Dose (4.3 and 4.1), Hard Glow (1.9 and 1.7), and Slow Cooker's low-tank effect as its five-piece (4.3 and 2.5).",
   "Nothing: the idle refill (the five-piece already makes fire free when the tank is low), the outside-the-flame bonus, Rad stacks not running out outside the flame, and Half-Life, which costs a level for sitting on the flow part.",
   "A pilot that aims for what is not yet alight flew the same as today's.",
  ],
  "qs": [
   {"id": "B1", "t": "Where the Slow Burn's aging comes from", "ctx": "Survey 3 set Rad Syrup's rule as 'ages, as today'. As today is too little to build on.",
    "opts": [
     o("set", "Slow Cooker's 4-piece grows it: Rad Syrup's own rule stays as today", "Flown: 35.2 and 31.6 with Radiation Sickness at +200% a second up to +2,000%. Other Rad guns are unchanged.", True),
     o("rule", "Rad Syrup's own rule grows, for every Rad gun", "Not flown on other kits. It would lift the Hunter and any build with Rad in a tank."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B2", "t": "The Slow Burn's exotics", "ctx": "",
    "opts": [
     o("three", "Radiation Sickness, Dose and Hard Glow, as they are today", "Flown: about 4, 4 and 2 levels.", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "B3", "t": "Slow Cooker's other lines", "ctx": "The five-piece works. The 2-piece and 3-piece flown are worth nothing, and there is no keystone yet.",
    "opts": [
     o("redraft", "Keep the five-piece; I redraft the 2-piece, the 3-piece and a keystone and fly them", "", True),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B4", "t": "Anything else", "text": True, "ctx": "A piece to try, a number that looks wrong."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")
