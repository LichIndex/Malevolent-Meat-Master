# The eighth archetype survey: the Burst family, flown first.
import sys
sys.path.insert(0, "/home/claude/arche")
import data8 as K

def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

SECTIONS = [
 {"id": "A", "title": "The Flash", "chip": "Flash", "label": "What flew",
  "intro": ["Hooch, Last Call, the Flashpoint keystone. Engine: the whole burn landing at once. Every figure is levels against the kit without that piece, at the balanced place and the health place. Nothing is released."],
  "today": [
   "As first flown it holds 34.6 and 32.2 with no exotic, 35.9 and 34.8 with Kick. Today's Last Call builds hold 32.7 and 31.6.",
   "Works: Flashpoint as today (4.2 and 5.1). The last quarter of the tank hitting three times as hard (4.0 and 3.9). Hooch going up: half of every stack's burn lands at once as well (1.9 and 1.3).",
   "Weak, with an alternative that works. Last Call 2: 60 free units after a pause (0.8, 0.4); 200 units (1.1, 2.2). Last Call 3: twice as hard on a mutant not touched for a second (nothing); the first second of a burst twice as hard (1.2, 2.4). Last Call 4: an execute at 15% or 30% (nothing); what lands at once lands twice over (1.6, 3.3).",
   "Exotics as today: Kick 1.3 and 2.6; Rocket Line 0.7 and 1.1; Redline, Door-Kicker and Fireball under the noise.",
   "Behaviors as today: Overkill and Volatile 0.4 and 1.6; Primed, Cull and Spread nothing.",
   "It was flown by today's pilot, which already fires in bursts.",
  ],
  "qs": [
   {"id": "A1", "t": "The Flash's rules",
    "ctx": "Hooch goes up. Flashpoint as today. Last Call 2: the first units after a pause take no fuel. 3: the first second of a burst hits twice as hard. 4: what lands at once lands twice over.",
    "opts": [
     o("take", "Take these five, sized in the lab to the target", "Each one flew at a level or more.", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "A2", "t": "Last Call's five-piece", "ctx": "",
    "opts": [
     o("lastcall", "Last Call: the last quarter of the tank hits three times as hard", "Flown: 4.0 and 3.9.", True),
     o("encore", "Encore: for a second after a kill, volleys hit twice as hard", "Flown: 0.8 and 2.0."),
    ]},
   {"id": "A3", "t": "The Flash's exotics", "ctx": "Redline is a heat piece and Fireball a kill piece: both sit with the archetypes Hooch leans to.",
    "opts": [
     o("two", "Kick and Rocket Line as today; I redraft and fly a third", "", True),
     o("one", "Kick only; I redraft and fly two"),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "A4", "t": "The Flash's behaviors", "ctx": "Each archetype has one of its own and one it lends.",
    "opts": [
     o("over", "It lends Overkill as today; I redraft and fly its own", "Primed, the natural fit, flew at nothing.", True),
     o("vol", "It lends Volatile as today; I redraft and fly its own", "Volatile flew the same as Overkill."),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "B", "title": "The Charger", "chip": "Charger", "label": "What flew",
  "intro": ["Ion Gel, Glacier Works, a new keystone. Engine: a charge that builds while you hold fire and is spent over seconds of fire."],
  "today": [
   "As first flown it holds 31.8 and 29.9 with no exotic, 35.2 and 33.6 with Pulse. Today's Glacier Works builds hold 34.6 and 33.6.",
   "Works: the charge itself (5.5 and 5.1): held fire fills it in 4 s, a full charge hits five times as hard and lasts 3 s of fire. Charged Ion Gel biting every pool as it bites shields (4.4 and 4.4). The Capacitor keystone (1.3 and 2.8): the gun fires only from a full charge, fires it out, and the charge hits twice as hard.",
   "Small at the balanced place, a level or two at the health place: the tank refills twice as fast while fire is held (0.6, 2.2); a kill gives charge back (1.7, 1.5 at three tenths); the charge lasts twice as long (0.9, 1.6).",
   "Nothing: overfilling a full tank, a charge that fills twice as fast, and today's Cold Start, whose charge is gone in 30 units.",
   "Exotics as today, all working: Pulse 3.4 and 3.7; Chain Lightning 2.9 and 1.8; Parallel Circuit 2.5 and 2.1.",
   "Behaviors as today: Pent-Up 0.7 and 1.5; Cull 0.4 and 1.9; Primed nothing. Its own pilot and today's fly it the same.",
  ],
  "qs": [
   {"id": "B1", "t": "The Charger's rules",
    "ctx": "Ion Gel holds a charge. Keystone: the Capacitor. Glacier Works 2: the tank refills faster while fire is held. 3: a kill gives charge back. 4: the charge lasts twice as long. Five: charged, Ion Gel bites every pool as it bites shields.",
    "opts": [
     o("take", "Take these six, sized in the lab to the target", "", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "B2", "t": "The Charger's exotics", "ctx": "",
    "opts": [
     o("three", "Pulse, Chain Lightning and Parallel Circuit, as they are today", "All three flew at two levels or more.", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "B3", "t": "The Charger's behaviors", "ctx": "",
    "opts": [
     o("pent", "Pent-Up is its own, as today; I redraft and fly the one it lends", "", True),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "C", "title": "Next", "chip": "Next", "label": "Where things stand",
  "intro": ["Survey 7's picks are in and both Volume kits are trimmed to the target."],
  "today": [
   "Stacker with Clarified: 34.9, 33.9 and 28.7 at the balanced, health and armor places. Blanket with Ferment: 35.8, 35.0 and 28.2.",
   "All four kits hold about 28 at the armor place, as today's builds do. None of these four fuels bites armor.",
   K.NOISE,
  ],
  "qs": [
   {"id": "C1", "t": "The next family", "ctx": "Flown first, as these were.",
    "opts": [
     o("range", "Range: Hunter and Slow Burn", "", True),
     o("state", "State: Furnace and Frenzy"),
     o("crowd", "Crowd: Spreader and Detonator"),
     o("ground", "Ground: Brawler and Warden"),
    ]},
   {"id": "C2", "t": "Anything else", "text": True, "ctx": "A piece to try, a number that looks wrong, a name you want."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")
