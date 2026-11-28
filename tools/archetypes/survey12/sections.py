# The twelfth archetype survey: the State family's first pass.
def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

SECTIONS = [
 {"id": "A", "title": "The Furnace", "chip": "Furnace", "label": "What flew",
  "intro": ["Boiler Room, any fuel: flown on Hooch with Fever Grip and today's pilot, no exotic. Figures are levels at the balanced place and the health place, each piece against the kit without it. Four seeds unless it says two. Nothing is released."],
  "today": [
   "It holds 35.0 and 33.5, and 28.9 at the armor place. On the target, with no exotic yet.",
   "From today's pieces alone it held 31.7 and 26.0 (two seeds). It was starved: the gun fired 28% of the time and sat at half heat. A Furnace has to be short of cooling, not short of fuel.",
   "2-piece, Hot Fuel, the hotter the gun the less fuel a unit takes, 60% less at full heat: 2.1 and 4.7. The gun now sits at three quarters heat.",
   "3-piece, stacks +5% for every 1% of heat (today +1.2%): 1.6 and 1.9.",
   "4-piece, Pressure Cooker as today: 1.8 and 2.3. Five, Blowoff as today: 3.9 and 4.4. Fever Grip as today: 1.7 and 6.8.",
   "Also flown as the 2-piece: the gun does not cool under half heat with mutants about (1.1 and 5.1, two seeds). With Hot Fuel as well it adds nothing.",
   "Other fuels, two seeds: on Thermite the first kit held 25.5 and 22.9, and on Lard a near-final kit held 30.5 and 30.9. Kick adds nothing here (0.2 and 0.0).",
   "Today's two Boiler Room builds hold 37.7 and 37.9 on the same code. They carry plain damage lines, which the kits do not.",
  ],
  "qs": [
   {"id": "A1", "t": "The Furnace's rules",
    "ctx": "Boiler Room 2: Hot Fuel. 3: stacks hit harder the hotter the gun. 4: Pressure Cooker. Five: Blowoff. Keystone: Fever Grip.",
    "opts": [
     o("take", "Take these five, as sized", "On the target at 35.0.", True),
     o("note", "Change something (in the note)"),
    ]},
   {"id": "A2", "t": "The Furnace's exotic",
    "ctx": "It takes any fuel, so its exotic is its fuel's. The Hunter was sized the same way, with Hooch's Kick.",
    "opts": [
     o("fly", "I fly Hooch's exotics on it and trim the kit around the best fit", "Kick is not it: 0.2 and 0.0.", True),
     o("none", "Size it with no exotic", "Any exotic worn then lifts it over the target."),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "B", "title": "The Frenzy", "chip": "Frenzy", "label": "What flew",
  "intro": ["Fryer Oil, Deep Fryer, Feeding Frenzy. This one is not at the target yet, and it needs a decision about the streak before I size it. Two seeds unless it says four."],
  "today": [
   "Fryer Oil's rule, each point of streak makes the gun pour faster. If the added flow takes fuel it is worth nothing (0.8 and 0.2): the gun is already short of fuel. If the added flow is free it is most of the kit.",
   "Today's streak never drains in a finished run. A kill lands more often than every 6 seconds, so it averages 1,000 points and sits at any cap 91% of the time. That kit holds 33.8 and 36.0, and 37.0 with Tenderise, but it is a flat +250% flow and two of its set lines do nothing.",
   "A streak that leaks a share of itself every second follows the pace of the kills. Three settings flown. The two at 10% flew with the double-only five-piece.",
   "Leaks 5% a second, a point is 5% flow: still at its cap 92% of the time. 34.1 and 35.6 (four seeds).",
   "Leaks 10%, a point is 4%: at its cap 11% of the time. 29.8 and 31.3. Here kills counting double is worth 3.8 and 6.4, and the higher cap 0.7 and 3.4.",
   "Leaks 10%, a point is 2%: it never takes off. 28.0 and 27.8.",
   "Five-piece, Feeding Time, at a streak of 20 a volley may land double and make no heat: 5.6 and 6.7 in the kit that sits at its cap (four seeds). Without the heat part, in the kit that never takes off: 1.1 and 1.9.",
   "Feeding Frenzy as today, less its bonus up close: 3.3 and 4.2 (four seeds).",
   "Nothing: a kill puts fuel back, a kill vents heat (0.7 and 0.2), the streak holding twice as long.",
  ],
  "qs": [
   {"id": "B1", "t": "The Frenzy's streak",
    "ctx": "This is the decision. A streak that is always full is not a state to play around.",
    "opts": [
     o("leak", "It leaks: the streak follows the pace of the kills", "I size it in the lab so it sits at its cap about half the time, and bring the kit to the target.", True),
     o("today", "As today: it holds 6 seconds after a kill", "Flown: full 91% of the time. A flat bonus, on the target already."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B2", "t": "Fryer Oil's rule", "ctx": "Survey 3 set it as: the streak raises flow.",
    "opts": [
     o("free", "The streak makes the gun pour faster, and the added flow takes no fuel", "Flown: with the fuel cost it is worth nothing.", True),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B3", "t": "Deep Fryer's five-piece", "ctx": "Deep Fryer has no five-piece effect of its own today.",
    "opts": [
     o("heat", "Feeding Time: at a streak of 20, a volley may land double and make no heat", "Flown: 5.6 and 6.7.", True),
     o("double", "Feeding Time, double only", "Flown: 1.1 and 1.9. The gun then needs a piece that sheds heat, and none flown does."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B4", "t": "Feeding Frenzy", "ctx": "Today the streak adds 10% damage a point up to +250%, on a wide close nozzle. Close bonuses are the Brawler's.",
    "opts": [
     o("today", "As today, less the bonus up close", "Flown: 3.3 and 4.2. The streak then raises both flow and damage.", True),
     o("redraft", "Redraft it: I fly candidates"),
    ]},
  ]},
 {"id": "C", "title": "Two corrections", "chip": "Corrections", "label": "What I had wrong",
  "intro": ["Both turned up while reading the five-piece table for this family. No agreed number changes."],
  "today": [
   "Second Helping, the five-piece of Slow Cooker and Glacier Works. I called it the low-tank effect. In the game it has no tank condition: a volley may be free and land double at any tank level. A note in the code says under half a tank, but the rule and the card do not.",
   "Last Call does have a five-piece effect in the game, One More Round. Survey 8 said it had none. The lab's table had left it out. The Last Call you picked replaces it.",
  ],
  "qs": [
   {"id": "C1", "t": "Slow Cooker's five-piece", "ctx": "You kept it 'as today' when I had described it as a low-tank effect.",
    "opts": [
     o("keep", "Keep it as it is in the game: any tank level", "The Slow Burn is sized with it: 35.4.", True),
     o("low", "Make it need a tank under half", "Not flown. I fly it and size the Slow Burn again."),
    ]},
  ]},
 {"id": "D", "title": "What comes next", "chip": "Next", "label": "Where it stands",
  "intro": ["Seven of fifteen archetypes have a kit at the target. The Frenzy is finished once the streak is decided."],
  "today": ["Parked until every family has a kit: Gusher, the Flash's own behavior, and a pilot for the Flash."],
  "qs": [
   {"id": "D1", "t": "The next family", "ctx": "Flown first, then surveyed, with the Frenzy finished alongside.",
    "opts": [
     o("crowd", "Crowd: the Spreader and the Detonator", "", True),
     o("ground", "Ground: the Brawler and the Warden"),
     o("two", "Two fuels: the Reactor and the Combo", "The 42 pair effects come with it."),
     o("target", "Target: the Breaker"),
    ]},
   {"id": "D2", "t": "Anything else", "text": True, "ctx": "A piece to try, a number that looks wrong."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")
