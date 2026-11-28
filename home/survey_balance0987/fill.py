import json, sys
# The lab's figures as sentences for the survey (tools/balance/bal0987.py; the tables are in the project doc).
EVEN = ("the first boss is 0.9 to 3.6 million everywhere (4 times apart, where it is 223 times now) and every build kills it. With each mutator "
        "also held to three landings, the bosses at 30, 35 and 40 are within 2 to 4 times of each other as well. The same build then stops over "
        "2.7 levels from seed to seed (4.2 now, same seeds), and the 36 builds average 37.4 (36.9 now). Nutcracker Thermite goes from 30.0 to 35.5 "
        "and Bandolier Napalm from 33.4 to 40.2: those were the draw. Bandolier Thermite (29.4) and Boiler Room Hooch (30.0) stay at the bottom: "
        "those are the builds.")
N = {
 "boss25": "on six seeds the first boss (threat 25) had from 366 thousand to 81 million pools. At the four Armor places it had 57 to 81 million on three seeds and about half a million on two; everywhere else 0.4 to 23 million. The boss at 35 averaged 6 million on one seed and 3 billion on another.",
 "six": "the bottom three are Bandolier Thermite 29.0, Boiler Room Hooch 29.9 and Nutcracker Thermite 30.1. Bandolier Napalm, fourth weakest on the score's two seeds, holds 34.9 (from 29.4 to 46.0). The same build stops over a range of 5.5 levels from seed to seed on average, and up to 17.",
 "even": EVEN,
 "bando": "29.0 on six seeds: the weakest on average, and in the bottom three on every one. Tried on its set: the swap bonus at twice and four times its size, and lasting twice as long, changed nothing (it dies to the same boss). Molotov Mix, an unused mechanic (stacks deal 30% more for every different fuel burning on the mutant), was worth +0.6 and took the first boss from 38% left to 10% left.",
 "lastcall": "Flown home at threat 24, Last Call Rad's meat is worth 44,800: eighth of 36, a quarter over the middle build and 45% over the other three Rad builds. It holds 32.4 against a middle of 37.8.",
 "lcexo": "Neither adds anything. Last Call Rad's Dirty Bomb: 50,200 meat with it, 49,300 without, and nothing for depth (+0.1). Last Call Fryer's: 48,500 with, 51,700 without.",
 "mutx": "Worn alone, each at three times its number: Dregs +0.3 to +1.0, Toxic +0.2 to +0.5, Volatile +0.1 to +0.4. The other eight did not move at any size (Overkill, Culling, Opportunist, Deadeye, Primed, Backfire, Pent-Up, Steady Aim: +0.3 at most, each good to 0.2 either way). For scale: Fixated +1.0, Spreading +0.7, Chilling and Marked +0.6.",
 "anvil": "Beside the Fixated it needs: +0.1 as it is, +0.7 at three times its stacks.",
 "cracked": "On the seven Thermite builds: Cracked Open 33.2, Lance 34.4, Tempered 34.3, Heat Sink 34.2. A level short, as before. At twice its number (400%): 33.5.",
 "saddle": "All 26 Saddle builds flown on a Rack and a Carousel: 36.9, 36.7, 37.2. Level. Only the two Oven Mitts builds are held back (Rad 36.8 on the Saddle, 44.1 on a Rack, 46.2 on a Carousel; Lard 36.9, 38.6, 41.6), and on the Saddle they sit in the middle of the table.",
 "tiers": "Plain kits from threat 0: T1 Mutated dies at 12.5, T2 14.3, T3 16.1, T4 17.0, T4 Malevolent 18.5, T5 Malevolent 20.3. Lines: T2 at 6, T3 at 12, T4 at 16, Infested at 21, T5 at 24. Every plain kit reaches the next tier's line; none gets past the first boss, at 20.",
 "stacks": "Stack builds hold 36.0 and the rest 37.1: one level apart, where the gap in v0.9.66 was what suggested multipliers. Spreading now places over a tenth of the stacks on 7 builds (it placed none on finished builds then).",
 "frenzy": "It adds +0.2 on its three builds over six seeds: the same kit with a plain T5 nozzle in its place holds almost the same. A streak that holds 6 seconds: no change. A streak that never drains: no change.",
 "jelly": "On Hot Plate Napalm the Jelly Sieve is worth 16.4 threat levels over six seeds. The next best exotic is worth 7.1. With even bosses that build holds 50.9 and the next best build 43.8. It is the exotic you wear.",
 "score": "v0.9.86's fit used two seeds, so a build's number carried its home's luck with two draws. v0.9.87 fits it again on six.",
}
json.dump(N, open('/home/claude/survey_balance0987/numbers.json', 'w'), indent=1)
print("ok")
