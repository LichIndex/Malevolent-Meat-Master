# The sixth archetype survey: the two kits' tables from the lab, their dead pieces, and how to go on.
import sys
sys.path.insert(0, "/home/claude/arche")
import data6 as K

def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

SECTIONS = [
 {"id": "A", "title": "The two tables", "chip": "Tables", "label": "What the lab found",
  "intro": ["Both kits are built in the lab and sized to threat 35 at the balanced place, as you set. Nothing is released and the game is unchanged. The sheet's Kit tables tab has every flight and every number."],
  "today": K.FOUND6_SHORT,
  "qs": [
   {"id": "A1", "t": "The numbers on the two tables",
    "ctx": "Stacker: fuel back 20 for every 200 stacks (at most 75% of what was spent); Dig In up to x2.75 after 3 s; the keystone up to x2.75; Well Done x1.7 a step of 300 stacks. Blanket: +30% for every mutant alight, up to +600%; 40 fuel for every mutant lit; Ferment from 8 alight.",
    "opts": [
     o("ok", "Hold them as the lab's working numbers", "Nothing ships until every kit is done, and I fly both again whenever a rule changes.", True),
     o("note", "Change something (in the note)"),
    ]},
  ]},
 {"id": "B", "title": "The Stacker's dead pieces", "chip": "Stacker", "label": "What each is worth",
  "intro": ["Three of the Stacker's pieces are about flow or heat. Its gun is short of fuel, so they change nothing."],
  "today": [
   "Lard's pour (flow climbs while the trigger is held): 0 levels.",
   "Gusher (the pour climbs twice as high): 0. Banked Fire as the exotic (less heat on a stacked mutant): 0.",
   "Flown in its place: the pour as fuel. A held burst's units take 30% less fuel. Worth 1 to 3 levels.",
   "Today's pilot holds a level more than the Stacker's own (36.1 against 34.9).",
  ],
  "qs": [
   {"id": "B1", "t": "Lard's rule: what the pour is", "ctx": "You set Lard's rule in survey 3 as flow.",
    "opts": [
     o("fuel", "Fuel: the longer the trigger is held, the less fuel each unit takes", "Flown: 1 to 3 levels.", True),
     o("flow", "Flow, as agreed", "Flown: nothing."),
    ]},
   {"id": "B2", "t": "Gusher and Banked Fire", "ctx": "Clarified is worth 2 levels where there are shells. These two are worth nothing, so today there is one exotic every Stacker wears.",
    "opts": [
     o("redraft", "I redraft both, fly the candidates, and bring you the ones that work", "", True),
     o("keep", "Keep them as agreed"),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B3", "t": "The Stacker's pilot", "ctx": "The agreed pilot stays on the mutant carrying the most stacks and changes target only on a kill.",
    "opts": [
     o("teach", "Keep its own pilot, and teach it to break off for a mutant about to bite", "Not flown yet. I fly it next and show you whether it catches up.", True),
     o("today", "Fly the Stacker with today's pilot", "A level more, and nothing of its own."),
     o("asis", "Leave it as agreed"),
    ]},
  ]},
 {"id": "C", "title": "The Blanket's dead pieces", "chip": "Blanket", "label": "What each is worth",
  "intro": ["The Blanket holds 35 on two pieces: Whole Hog's five-piece (6 levels) and Ferment (5 at the balanced place). Five others are worth nothing or less."],
  "today": [
   "Sprinkler: a level worse than no keystone. It takes the Fan's slot, and a flame that swings off a mutant lands fewer stacks on it.",
   "Fresh Ground as worded: 20 units of fuel in a whole run, because a volley is one or two units. Sized as fuel for every mutant lit: about a level and a half.",
   "Catching, Seeps Through and Clings: nothing. The flame reaches those mutants a moment later anyway, and in a fight Napalm outlasts the gaps.",
   "Glob Launcher: about a level worse than no exotic. A splat reaches fewer mutants than the flame.",
   "Flown in their place: Mist as the keystone (0.6 to 1.5 levels over none) and Head Count as the 3-piece (0 to 1.4 over Catching). Both gains are close to the noise.",
  ],
  "qs": [
   {"id": "C1", "t": "The Blanket's keystone", "ctx": "",
    "opts": [
     o("mist", "Mist (igniter): fire hangs where it was sprayed and lights what walks in", "Flown: a little better than no keystone, and the Fan nozzle stays.", True),
     o("sprinkler", "Keep the Sprinkler", "Flown: a level worse than no keystone."),
     o("ring", "Ring Main (chassis): fire all round the pig at short reach", "Not flown yet."),
    ]},
   {"id": "C2", "t": "Fresh Ground: how it reads", "ctx": "",
    "opts": [
     o("each", "Every mutant lit that was not alight puts fuel back in the tank", "Flown: about a level and a half.", True),
     o("volley", "As worded: a volley that lights a new mutant costs no fuel", "Flown: nothing."),
    ]},
   {"id": "C3", "t": "Whole Hog's 3-piece", "ctx": "Head Count was an option for the 4-piece in survey 5.",
    "opts": [
     o("heads", "Head Count: an elite alight counts as three and a boss as ten", "Flown: 0 to 1.4 levels over Catching, and the T25 boss falls in 29 s where it took 32.", True),
     o("redraft", "Neither: I redraft it and fly candidates"),
     o("catching", "Keep Catching", "Flown: nothing."),
    ]},
   {"id": "C4", "t": "Clings, Glob Launcher and Seeps Through", "ctx": "Clings is Napalm's own rule from survey 3. The other two are exotics.",
    "opts": [
     o("redraft", "I redraft all three, fly the candidates, and bring you the ones that work", "", True),
     o("keep", "Keep them as agreed"),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "D", "title": "How we go on", "chip": "Next", "label": "What the two kits taught",
  "intro": ["Eight pieces picked from words alone were dead on arrival. None of that was a bad pick: nothing told either of us what a finished gun is short of until it flew."],
  "today": [
   "A finished gun is short of fuel long before flow or heat. A piece that 'keeps it running' has to feed the tank.",
   "A piece has to do something the gun's handling does not already do.",
   "The lab flies a rule in about a minute once it is written.",
  ],
  "qs": [
   {"id": "D1", "t": "The order of work from here", "ctx": "",
    "opts": [
     o("lab", "Lab first: I fly every option before it goes in a survey, and each comes with what it measured", "Fewer questions and no dead picks. You still choose.", True),
     o("words", "As now: words first, then the lab"),
    ]},
   {"id": "D2", "t": "The next family", "ctx": "Two kits at a time from here.",
    "opts": [
     o("burst", "Burst: Flash and Charger", "Both start from pieces that exist and fly today: the Flashpoint keystone and Pent-Up.", True),
     o("range", "Range: Hunter and Slow Burn"),
     o("state", "State: Furnace and Frenzy"),
     o("crowd", "Crowd: Spreader and Detonator"),
    ]},
   {"id": "D3", "t": "Anything else", "text": True, "ctx": "A number that looks wrong, a piece you want back, an idea for one of the dead ones."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")
