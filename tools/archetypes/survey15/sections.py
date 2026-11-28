# The fifteenth archetype survey: the Ground family.
def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

SECTIONS = [
 {"id": "A", "title": "The Brawler", "chip": "Brawler", "label": "What flew",
  "intro": ["Oven Mitts on Lard, with Slip and today's pilot. Figures are levels at the balanced place and the health place. Four seeds unless it says two. Nothing is released."],
  "today": [
   "It holds 35.2 and 32.8, and 33.0 at the armor place. On the target.",
   "From today's pieces it held 27.0 and 23.8 (two seeds). A fixed close bonus did not fix that: +600% within 280 px held 29.9. The gun fired a fifth of the time.",
   "2-piece, Close Fuel, with a mutant within 200 px half of a volley's fuel comes back. It is a cliff: at half the kit is fine, at 80% it runs away to 45, because Lard's own rule already makes held fire cheap.",
   "3-piece, Brawl, the gun hits +10% harder for every second a mutant has stood within 200 px, up to +150%, and loses it twice as fast with none there. It beats a fixed close bonus by 2.9 and 2.0 (two seeds).",
   "4-piece, Cooked as today. Five, Hot Handle as today. Keystone, a close bonus of +220% within 280 px, which is the bonus Feeding Frenzy gave up.",
   "Rough worth of each piece, two seeds against a bigger kit: Close Fuel 6, Brawl 5.5, Hot Handle 5.5, the keystone 4.5, Slip 4, Cooked 3.5.",
   "Lard's exotics on a smaller kit, two seeds: Greased Feed 5.7 and 5.9, Slip 3.4 and 2.6, Clarified 2.7 and 0.1, Gusher 2.5 and -0.1. Rendering, which puts fuel back on a death, ran away to 44.2 on top of Close Fuel.",
  ],
  "qs": [
   {"id": "A1", "t": "The Brawler's rules",
    "ctx": "Oven Mitts 2: Close Fuel. 3: Brawl. 4: Cooked. Five: Hot Handle. Keystone: the close bonus.",
    "opts": [
     o("take", "Take these five, as sized", "On the target at 35.2.", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "A2", "t": "Cooked", "ctx": "Survey 2 cut survival lines, and asked for something to stop the bites. Cooked is both: a mutant carrying 30 stacks does no damage when it reaches you.",
    "opts": [
     o("keep", "Keep Cooked as the 4-piece", "Flown: worth about 3.5.", True),
     o("redraft", "Redraft the 4-piece: I fly candidates"),
    ]},
   {"id": "A3", "t": "The Brawler's exotics on Lard", "ctx": "The Stacker has Clarified.",
    "opts": [
     o("slip", "Slip and Greased Feed, as today", "Flown: 3.4 and 2.6, 5.7 and 5.9. I size the kit again with Greased Feed.", True),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "B", "title": "The Warden", "chip": "Warden", "label": "What flew",
  "intro": ["Freezer on Lard, with Rendering and today's pilot. No keystone yet. Four seeds unless it says two."],
  "today": [
   "It holds 35.5 and 34.3, and 30.6 at the armor place. On the target, and even across the places.",
   "Freezer's four lines all work as today (two seeds): the chill 3.5 and 4.9, the freeze 1.2 and 2.1, Shatter 0.2 and 1.6, the five-piece 0.7 and 2.1. As today the kit held 27.2.",
   "The lines sized up half way: chill 9% a second up to 55%, a 2.5 second freeze every 5 seconds, Shatter at 50% within 150 px, a frozen mutant under 20% health breaks.",
   "What it lacked was fuel. The gun fired a fifth of the time, and with bigger lines alone it stuck at 33.5 whatever else was added. Rendering, a death with Lard on it puts fuel back, lifts the half-way kit to 35.5. With Greased Feed or Slick instead it held about 29 (two seeds).",
   "On Napalm it was uneven: 33.5 at the balanced place against 36 to 42 at the health place. On Lard it is even.",
   "Two seeds, little or nothing: Greased Feed 0.7, Slick 0.5, Tar Pit on Napalm 0.2 at the balanced place and 6 at the health place, a kill putting fuel back on Napalm.",
  ],
  "qs": [
   {"id": "B1", "t": "The Warden's rules",
    "ctx": "Freezer 2: the chill. 3: the freeze. 4: Shatter. Five: as today. All at the half-way sizes.",
    "opts": [
     o("take", "Take these four, as sized", "On the target at 35.5 with Rendering.", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "B2", "t": "The Warden's fuel and its keystone", "ctx": "Its fuel now rests on one exotic, and it has no keystone.",
    "opts": [
     o("key", "I draft and fly a keystone that feeds it, so the exotic is a choice again", "Then the kit is sized again around it.", True),
     o("exo", "Leave it: Rendering is the Warden's exotic, and the keystone is drafted on its own"),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "C", "title": "What comes next", "chip": "Next", "label": "Where it stands",
  "intro": ["Twelve of fifteen archetypes have a kit on the target."],
  "today": [
   "Since survey 14: Kick keeps its stacks and cannot stun the same mutant again for 2 seconds. The Flash is back on the target at 35.3 and the Hunter at 35.1. The Spreader's Carrier sits on the chassis, where it costs nothing.",
   "Still open: the Detonator's five-piece and exotic, Contagion, Gusher, the Flash's own behavior and pilot.",
   "Left: Target (Breaker) and Two fuels (Reactor, Combo).",
  ],
  "qs": [
   {"id": "C1", "t": "The next family", "ctx": "Flown first, then surveyed.",
    "opts": [
     o("target", "Target: the Breaker", "One archetype. Two fuels and its 42 pair effects come last.", True),
     o("two", "Two fuels: the Reactor and the Combo"),
    ]},
   {"id": "C2", "t": "Anything else", "text": True, "ctx": "A piece to try, a number that looks wrong."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")
