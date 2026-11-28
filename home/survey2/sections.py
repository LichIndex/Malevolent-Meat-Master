# The pace numbers survey's questions (before v0.9.91). Every figure is from test careers flown on a copy of the game.
def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

SECTIONS = [
 {"id": "A", "title": "The first hour", "chip": "Start", "label": "What the flights showed",
  "intro": ["You chose the first boss at about half an hour. v0.9.90 put it at about an hour. I flew three numbers to close the rest, each on three builds for two hours. None of them does."],
  "today": [
   "v0.9.90: the first boss dies at hour 1.0 (Oven Mitts), 1.3 (Last Call) and 0.9 (Glacier Works).",
   "The Showroom after 5 runs, not 12: the build is ordered at 12 minutes, not 25. First boss: 1.0, 1.2, 0.8.",
   "That, and a tier 1 part at ◆270 (it is ◆450): 0.8, 1.1, 0.7.",
   "The Showroom after 5 runs and the first boss's pools at 60%: 1.0, 1.1, 0.8. At 40%: 0.8, 1.1, 0.8.",
   "Why: the boss dies about when the build's five pieces are on, and the pieces wait on runs (their home's material, their blueprints' favor), not on Sprinkles or on the boss's size.",
  ],
  "qs": [
   {"id": "A1", "t": "The first boss",
    "ctx": "Half an hour is not reachable with a number. What is left is a choice between about an hour and a little under.",
    "opts": [
     o("both", "The Showroom after 5 runs and a tier 1 part at ◆270: first boss at 0.7 to 1.1 hours", "The build is on the list 13 minutes sooner, and the first tier costs ◆1,260 less.", True),
     o("show", "The Showroom after 5 runs only", "No quicker to the first boss; MY BUILD has a name 13 minutes sooner."),
     o("all", "Both, and the first boss's pools at 40%", "Not flown together. Each alone moved it by 0.2 hours at most."),
     o("leave", "Leave the numbers: about an hour, as v0.9.90 has it"),
    ]},
   {"id": "A2", "t": "What a plain mutant drops",
    "ctx": "A mutant drops by its pools: armor drops Scrap, a shield drops Chemicals, a mutant with neither drops Bits. Under threat 5 nearly all have neither. Flown with a plain mutant dropping any of the three at even odds, a truck's first two hours brought (kept and turned away at the Shed): Oven Mitts 4,749 Scrap, 3,670 Bits, 2,516 Chemicals (it was 1,664, 7,139 and 641); Last Call 1,162, 926 and 1,947 (it was 295, 2,580 and 950).",
    "opts": [
     o("even", "Bits, Scrap or Chemicals at even odds", "As flown. Armored and shielded mutants drop as before.", True),
     o("half", "Bits half the time, Scrap and Chemicals a quarter each", "Not flown."),
     o("leave", "Leave it: v0.9.90's quicker start already brings 227 to 660 Chemicals in two hours"),
    ]},
  ]},
 {"id": "B", "title": "The middle", "chip": "Middle", "label": "What the flights showed",
  "intro": ["In v0.9.90 a tier step waits hours after its tier opens, because the Overseer spends each run's Sprinkles before the hands do. Your survey answer was to leave that after the first tier. I flew the stronger option to see, and it came out against it."],
  "today": [
   "Flown three ways with every other number on this page in: no saving (your answer), the next step kept back when three runs pay for it, and when six do. In the last two the exotic also waits until every part is at tier 3. The six-run flight also had C1's cheaper last tempers.",
   "Oven Mitts, tier 3 / tier 4 / tier 5 worn: no saving 8.0 / 9.8 / 11.8. Three runs: 4.3 / 7.0 / 11.8. Six runs: 4.3 / 6.9 / 9.9.",
   "Boiler Room: no saving 4.3 / 8.4 / 9.7. Three runs: 3.6 / 5.7 / 7.7. Six runs: 3.4 / 5.8 / 9.1.",
   "Finished: Boiler Room at hour 12.0 with no saving, 13.1 with three runs, 14.6 with six. Oven Mitts at 15.7 with no saving and not by hour 16 with either.",
   "Smokehouse upgrades bought by hour 8: 114 and 137 with no saving, 79 and 100 with three runs, 62 and 51 with six.",
   "The longest stretch with no step on the kit is 1.2 to 1.8 hours in all three, because the cheap tempers below fill the gaps.",
   "An earlier flight that kept back every step whatever it cost bought four Smokehouse upgrades in seven hours.",
  ],
  "qs": [
   {"id": "B1", "t": "Whose Sprinkles: the kit's next step, or the Smokehouse",
    "ctx": "Keeping the next step back gets tiers on two to four hours sooner and the build finished one to two and a half hours later. The Smokehouse is what pays for the end.",
    "opts": [
     o("none", "No saving past the first tier, as you answered", "Finished soonest in both builds flown. The middle's gaps are filled by tempers.", True),
     o("r3", "The next step is kept back when three runs pay for it, and the exotic waits for tier 3", "Tiers and depth sooner: Boiler Room at threat 30 at hour 7.5, not 9.5. Finished about an hour later."),
     o("r6", "When six runs pay for it", "Tier 5 soonest for the weaker build. Finished latest."),
    ]},
  ]},
 {"id": "C", "title": "The end", "chip": "End", "label": "What the flights showed",
  "intro": ["Tier 5's gate at threat 22 (your C1) is in every flight here. The three numbers you asked to see are tempering's costs, the amounts tiers 4 and 5 ask, and what favor buys."],
  "today": [
   "v0.9.90: seven parts to +10 cost ◆9,519,727, all of it after tier 5. Finished at hour 15.6 (Boiler Room) and 18.1 (Oven Mitts).",
   "With the table below and no saving: ◆2,009,700. Finished at hour 12.0 and 15.7.",
   "Tempers are bought along the road: Boiler Room had spent ◆5,600 on them by hour 4 and ◆58,600 by hour 8. In v0.9.90 it had spent nothing by hour 8.",
   "With three-run saving, Coilworks finished at hour 11.7 (14.3 in v0.9.90) and Boiler Room at 13.1.",
  ],
  "qs": [
   {"id": "C1", "t": "Tempering",
    "ctx": "Tier 2 holds +4, tier 3 +6, tier 4 +8, tier 5 +10. Any quality can be tempered. The hands temper a part before its next tier step when the temper costs less, and before working its rolls. A level's Sprinkles: +1 to +4 are 300, 400, 600 and 800; +5 and +6 are 2,000 and 3,000; +7 and +8 are 8,000 and 12,000; +9 and +10 are 100,000 and 160,000. That is ◆287,100 a part (it was ◆1,359,961). Materials as today.",
    "opts": [
     o("flown", "This table", "◆2.0 million a build. The last two levels are about two hours at the end.", True),
     o("cheap", "The same with +9 and +10 at 60,000 and 100,000", "◆1.3 million a build. Flown only together with six-run saving, so I cannot say what it does alone; by the Sprinkles, about half an hour to an hour sooner."),
     o("dear", "The same with +9 and +10 at 160,000 and 250,000", "◆3.1 million a build. Not flown. The last stretch would be about three hours."),
    ]},
   {"id": "C2", "t": "What tiers 4 and 5 and the exotic ask",
    "ctx": "A set piece's step to tier 4 asks 1 trophy and 9 of its home's material (it asks none and 6). To tier 5: 5 trophies and 18 (it asks 3 and 9). The exotic asks 5 trophies and 20 of the material of its faction's turf (it asks none). Mutant materials as today. Flown: of about 195 runs between hour 2 and hour 16, a career flew 7 to 33 for a named material. In v0.9.90 it flew 4 to 14.",
    "opts": [
     o("flown", "These amounts", "About one late run in six is a hunt at a named place, for most builds.", True),
     o("more", "Half as much again: tier 4 asks 2 and 14, tier 5 asks 8 and 27, the exotic 8 and 30", "Not flown. By the drop rates, about one late run in four."),
     o("leave", "Leave the amounts as v0.9.90 has them"),
    ]},
   {"id": "C3", "t": "What favor buys",
    "ctx": "A faction sells its place's material for 200 favor and its boss's trophy for 1,000, on the Map's place panel, once you have beaten that boss. The hands buy what MY BUILD's bill is short of and keep the favor its blueprints still ask. Flown: the hands bought 6 to 23 materials a career. It is small because a short bill is at the set's home, and the favor is where the career farms: a career still held 62,900 to 116,200 favor at hour 16.",
    "opts": [
     o("flown", "200 and 1,000", "A small help with a short bill. It does not empty the favor.", True),
     o("cheap", "50 and 250", "Not flown. Four times as much bought: most of a short bill, where there is favor at that place."),
     o("out", "Leave favor buying out"),
    ]},
  ]},
]
