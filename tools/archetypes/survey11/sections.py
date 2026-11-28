# The eleventh archetype survey: the Range family sized, and what a keystone's part costs.
def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

NOISE = "Four seeds a cell. Seeds differ by about three quarters of a level, so a difference under one level means nothing."
SECTIONS = [
 {"id": "A", "title": "The Hunter", "chip": "Hunter", "label": "What flew",
  "intro": ["Meltdown, flown on Hooch with Kick. Figures are levels at the balanced place and the health place, each piece against the kit without it. Nothing is released."],
  "today": [
   "With Trophy as its keystone it holds 35.5 and 35.8, and 28.8 at the armor place. That is on the target.",
   "Trophy: the gun hits harder for every elite or boss killed this run. At +1% a head up to +300% it adds 1.2 and 2.5 and the kit holds 36.4. At +0.5% a head it adds 0.3 and 1.9 and the kit holds 35.5. A run kills 150 to 240 elites.",
   "Long Barrel, the flame 40% longer and 40% narrower: 0.3 and 1.6.",
   "Under a level: Standoff, +100% with nothing within 250 px (0.5 and 0.9). The furthest mutant in the flame takes three times as much (0.3 and 0.9). Elites count as far off at any range (0.2 and 0.0). Can Opener's rule on a slot that costs nothing (-0.4 and 0.4).",
   "Pilots: far mutants first, elites first, and both together all flew within 0.4 of today's pilot. Today's pilot stays.",
   "A correction: far off starts at 450 px. Survey 10 said 300, which is what the set's text says and what it was before.",
   NOISE,
  ],
  "qs": [
   {"id": "A1", "t": "The Hunter's keystone",
    "ctx": "It sits on the igniter, where a keystone costs this kit nothing (section C).",
    "opts": [
     o("trophy", "Trophy: harder for every elite or boss killed this run", "Flown at two sizes: 36.4 with +1% a head, 35.5 with +0.5%. I size it with the kit.", True),
     o("barrel", "Long Barrel: the flame 40% longer and 40% narrower", "Flown: 0.3 and 1.6."),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "B", "title": "The Slow Burn", "chip": "Slow Burn", "label": "What flew",
  "intro": ["Rad Syrup, Slow Cooker, Radiation Sickness. The kit was reshaped: with working pieces around it, the aging no longer has to carry everything."],
  "today": [
   "It holds 35.4 at the balanced place with Slow Cooker's aging at +20% a second up to +200%. Survey 10 needed +200% a second up to +2,000%. Rad Syrup's own rule today is +12% up to +80%.",
   "At the health place it holds 30.8 and at the armor place 29.2. The other kits hold 33 to 36 at the health place.",
   "2-piece, a mutant alight with Rad Syrup walks 25% slower: 2.3 and 2.9.",
   "3-piece, Ripe, once the oldest Rad stack on a mutant is 4 seconds old Rad Syrup hits it twice as hard: 2.4 and 1.7.",
   "4-piece, the aging: 1.6 and 1.8 over Rad Syrup's own rule. Radiation Sickness: 4.7 and 3.6.",
   "Keystones, flown on top of the 2-piece and 3-piece with the aging at +50% a second. Marinade, everything on a mutant burns as old as its oldest stack: 1.2 and 1.5. Leftovers, a mutant that dies passes the age of its fire to the nearest mutant: 0.6 and 2.7. Thick Syrup, 8% slower for every second alight up to 60%: 0.8 and 1.3.",
   "Why the earlier pieces did nothing: a Rad stack already burns 4 to 13 seconds, longer than most mutants last. So a longer burn, or stacks that never run out, add nothing. What helps is more time on the walk in, or more age sooner.",
   "A pilot that stops firing on a mutant its aging will finish flew 0.4 and 1.1. Under a level at the balanced place, so today's pilot stays for now.",
   NOISE,
  ],
  "qs": [
   {"id": "B1", "t": "Slow Cooker's 2-piece", "ctx": "The piece that keeps it running. For this kit that means time, not fuel.",
    "opts": [
     o("slow", "A mutant alight with Rad Syrup walks 25% slower", "Flown: 2.3 and 2.9. At 40% it flew 3.6 and 3.6 alone.", True),
     o("thick", "Thick Syrup: 8% slower for every second alight, up to 60%", "Flown: 1.6 and 1.8 alone."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B2", "t": "Slow Cooker's 3-piece", "ctx": "The engine piece.",
    "opts": [
     o("ripe", "Ripe: from 4 seconds old, Rad Syrup hits the mutant twice as hard", "Flown: 2.4 and 1.7.", True),
     o("start", "Head start: Rad stacks start 2 seconds old", "Flown: 2.3 and 1.4 alone."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B3", "t": "The Slow Burn's keystone", "ctx": "On the igniter, like the Hunter's. All three flew on top of the kit above.",
    "opts": [
     o("marinade", "Marinade: everything on a mutant burns as old as its oldest stack", "Flown: 1.2 and 1.5.", True),
     o("leftovers", "Leftovers: a mutant that dies passes the age of its fire to the nearest", "Flown: 0.6 and 2.7. The strongest at the health place."),
     o("thick", "Thick Syrup: slower by the second", "Flown: 0.8 and 1.3."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B4", "t": "The health place", "ctx": "The Slow Burn holds 30.8 there, three levels under the other kits.",
    "opts": [
     o("leave", "Leave it: every kit is sized at the balanced place", "Each kit has places it is weaker at.", True),
     o("lift", "Look for a piece that lifts it there", "I fly candidates first. Leftovers already adds 2.7 there."),
    ]},
  ]},
 {"id": "C", "title": "What a keystone's part costs", "chip": "Keystones", "label": "What flew",
  "intro": ["Something the lab turned up while placing these two keystones. It touches every kit."],
  "today": [
   "A keystone's part has no lane, as its card says. The piece it replaces has one, and lanes still carry flow, cooling and reach.",
   "An empty keystone flown on each slot, at the balanced place. The Hunter loses nothing on the igniter, 0.3 on the nozzle, 0.5 on the filter, 1.3 on the pump, 2.2 on the line and 2.2 on the shroud. The Slow Burn loses nothing on the igniter, 0.3 on the nozzle, 2.6 on the filter, 2.9 on the pump, 3.6 on the line and 4.5 on the shroud.",
   "Making the keystone's part a T5 part changed nothing (31.6 against 31.0). The cost is the lane, not the tier.",
   "The agreed kits are sized with their keystones where they sit, so their numbers stand. The Capacitor and Mist sit on the shroud and pay this cost. I did not fly what they pay.",
  ],
  "qs": [
   {"id": "C1", "t": "The keystone's cost",
    "ctx": "",
    "opts": [
     o("keep", "Keep it: a keystone costs its slot's lane, and each sits where it was flown", "The Hunter's and the Slow Burn's on the igniter. Nothing agreed changes.", True),
     o("lane", "A keystone keeps its slot's lane", "Not flown on the four agreed kits. Those with a keystone on a costly slot would rise and need another trim."),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "D", "title": "What comes next", "chip": "Next", "label": "Where it stands",
  "intro": ["Six of fifteen archetypes have a kit at the target: Stacker, Blanket, Flash, Charger, Hunter, Slow Burn."],
  "today": [
   "Still open from earlier rounds: Gusher on the Stacker, the Flash's own behavior, and a pilot of its own for the Flash.",
  ],
  "qs": [
   {"id": "D1", "t": "The next family", "ctx": "Each is flown first, then surveyed.",
    "opts": [
     o("state", "State: the Furnace and the Frenzy", "One fuel each. Heat and streaks are already in the engine.", True),
     o("crowd", "Crowd: the Spreader and the Detonator"),
     o("ground", "Ground: the Brawler and the Warden"),
     o("two", "Two fuels: the Reactor and the Combo", "The 42 pair effects come with it."),
     o("target", "Target: the Breaker"),
    ]},
   {"id": "D2", "t": "The open pieces", "ctx": "Gusher, the Flash's behavior, the Flash's pilot.",
    "opts": [
     o("park", "Park them until every family has a kit", "Later families may hand them a piece.", True),
     o("now", "Redraft them before the next family"),
    ]},
   {"id": "D3", "t": "Anything else", "text": True, "ctx": "A piece to try, a number that looks wrong."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")
