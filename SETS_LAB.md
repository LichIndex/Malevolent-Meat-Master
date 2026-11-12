# The twelve candidate sets in the lab (v0.9.38)

All twelve candidates from the sets scan were prototyped and measured on a lab branch (`work/sets-lab-0938`).

**Outcome (v0.9.39):** eight shipped at the numbers in "Rounds four to six" below (Hot Plate, Nutcracker, Walk-In Freezer with Shatter at 25%, Potluck, Test Kitchen, Oven Mitts, Whole Hog, Last Call). Pilot Light, Carving Station and Trophy Wall are held; One Pot was dropped. Worn as real pieces, the shipped sets reproduce the lab's figures on four builds; the Freezer at 25% measures about 0.5 lower at four pieces than at 30%.

**Short version.** Three candidates are worth a set at the first or second numbers tried (Oven Mitts, Nutcracker, Walk-In Freezer). Two do nothing as surveyed and needed a different rule to work at all (Test Kitchen, Hot Plate). The two with no damage do what they say (Whole Hog triples materials; Last Call's Encore adds half again to a run's meat). The rest work but are weak, uneven or unsafe at these numbers, each for a reason the lab could name.

## How it was measured

- **Builds.** Ten Showroom builds, two per style, at T5 Malevolent with near-perfect rolls, the way the ads' own numbers were made. My baseline for the ten averages threat 29.3; their ads say 29.6.
- **Runs.** Each run starts at threat 20 on the build's home map and goes until the pig dies. Four seeds a build, each compared with the same build on the same seed. About 3,400 runs.
- **Three rounds.** Round 1: the numbers from the survey text. Round 2: second numbers, where the first were clearly off. Round 3: a second form of Test Kitchen. Rounds 2 and 3 used nine builds (Bandolier Juggler takes 38 s a run against 3 s for the others).
- **The haul.** For the sets with no damage: runs from threat 16 that start the truck at threat 21, counting what comes home.
- **Precision.** A set's figure at four pieces is good to about ±0.1 to ±0.5 threat (one standard error).

## A correction to the scan

The scan said four set pieces displace four lane parts. That stopped being true in v0.9.34: a set piece sits on the build's own lane. **What a new set displaces is the build's own set.** A build has six set slots beside its keystone, and the ads' lab kits fill all six with one set (the per-piece bonus counts four of them, the T5 effect counts every piece).

Giving slots to another set costs, on average over the ten builds:

| Slots given away | Own set left | Cost in threat |
|---|---|---|
| 2 | 4 pieces | −0.7 |
| 3 | 3 pieces | −1.8 |
| 4 | 2 pieces | −2.7 |

So this is the yardstick: **a new set has to add +0.7 at two pieces, +1.8 at three or +2.7 at four just to leave a build where it was.** The figures below are what each candidate adds, before that cost.

## Results

"First" and "second" are the two sets of numbers tried. Worth is threat added at 2 / 3 / 4 pieces, averaged over the nine builds that ran in every round. The last two columns are at four pieces; where two figures are given they are the first numbers, then the second.

| Set | First numbers | Second numbers | On Flashpoint builds | Lowest and highest build |
|---|---|---|---|---|
| Walk-In Freezer | 2.5 / 2.4 / **3.7** | 0.6 / 0.7 / 1.4 | 1.8, then 0.6 | 0.7 to 6.5, then 0.3 to 3.1 |
| Oven Mitts | 0.0 / 2.1 / **2.3** | 0.0 / 1.7 / 2.1 | 0.1 | 0.1 to 5.7 |
| Nutcracker | 0.0 / 0.9 / 1.6 | 0.0 / 0.9 / **2.0** | 2.2, then 3.0 | 0.3 to 3.7 |
| Potluck | 0.2 / 0.3 / 1.0 | 0.4 / 0.3 / **2.0 or more** | 0.0 | 0.0 to 5.8 |
| Trophy Wall | **2.2** / 1.9 / 1.9 | 1.7 / 1.1 / 0.8 | 2.2, then 0.8 | 0.1 to 2.5 |
| One Pot | −2.5 / −0.9 / −0.5 | −1.7 / 1.0 / 1.2 | 0.6, then 2.1 | −4.4 to 3.0, then −2.7 to 5.0 |
| Pilot Light | 1.0 / 0.8 / 1.0 | 1.0 / 0.7 / 1.1 | 0.7, then 0.8 | 0.1 to 2.8 |
| Carving Station | 0.2 / 0.3 / 0.6 | 0.2 / 0.7 / 1.0 | 0.2 | 0.1 to 2.6 |
| Test Kitchen (as surveyed) | 0.0 / 0.0 / 0.0 | 0.3 / −0.1 / 0.1 | 0.0 | −0.9 to 0.6 |
| Test Kitchen (second form) | 0.5 / 0.1 / 0.5 | 0.9 / 0.7 / 0.9 | 0.0 | −0.1 to 3.3 |
| Hot Plate (as surveyed) | 0.1 / −0.1 / 0.0 | | 0.2 | −0.1 to 0.2 |
| Hot Plate (second form) | 0.1 / 0.2 / 0.5 | 0.2 / 0.4 / 0.9 | 0.5, then 0.7 | 0.0 to 2.2 |
| Whole Hog | 0 / 0 / 0 (by design) | | | |
| Last Call | 0 / 0 / 0 (by design) | | | |

## What the lab found, set by set

**Test Kitchen.** As surveyed it adds nothing. Shorter waits, waits per fuel pair and chained reactions all leave the runs almost identical, because the waits were never the limit: most reactions act once on each stack (Burn-off, Tar), so the stacks they could act on are already used. Spatter had to be left out of all three lines: sped up or chained, it copied a pack's stacks back and forth and doubled them every second without end (the first run of it never finished). The second form gives a reaction a payout: 10% or 25% of everything burning on the mutant lands at once. At 25% that is +0.9 at four pieces, +3 on the two Lard and Napalm builds with a Reaction Chamber, and nothing on Flashpoint builds or on builds whose pilot rarely swaps.

**Hot Plate.** As surveyed (missed fuel leaves a patch) it adds nothing, because at threat 20 and up nothing misses: nine patches a run. A pilot told to paint the ground when it had no target found no such moments. The second form lets the far end of the cone burn whatever the volley hit: +0.5, and +0.9 with patches twice as strong and a third wider.

**Oven Mitts.** The third line carries it: a mutant carrying 12 or more stacks does no damage when it arrives. In a run, 247 of 254 arrivals did nothing. Raising the bar to 30 stacks barely changed that. It is worth +2.1 at three pieces, so it works as the three-piece partner it was designed to be. It does nothing for Flashpoint builds, whose mutants carry no stacks. The armor line and Flare-back added nothing measurable. It changes what ends a run: with ordinary arrivals harmless, the pig dies to bosses and to whatever arrives unlit.

**Carving Station.** Weak: +0.6, and +1.0 with every number raised (double damage under 35%, the kill's whole burn passed on, Carve at 25%). About 170 mutants a run were carved. At depth the health bar's last quarter is a small share of a mutant's life; the shells are the long part.

**Whole Hog.** No threat, as designed. In a run that leaves at threat 21, four pieces bring home 3.0 times the materials, 1.55 times the exotic material, 1.65 times the crates and twice the keystones (1.2 a run against 0.6). Two pieces alone bring 2.6 times the materials. Nobody died wearing it at that depth.

**Last Call.** Two pieces (the window pays ×4) add 6% to a run's meat: the window is ten seconds. Four pieces with Encore add 49% to the meat and 25% to the materials for 30 more seconds. Three of forty Encore runs died, all on the weakest build of the ten.

**Trophy Wall.** The first numbers assumed elites were rare. They aren't at depth: 43% of kills from threat 20 are elites, about 350 a run. At 2% each the bonus hit its cap within seconds and two pieces were worth +2.2. At 0.1% each, two pieces are still worth +1.7. Open Season (bosses every four levels) added nothing measurable; the four-piece figure is the same as the three-piece or lower.

**Pilot Light.** About +1.0 at any piece count: the two-piece line (a free flame for 2 s after you let go) does all of it. Braziers and Standing Order added nothing on top, even at 60% of flow.

**Potluck.** +1.0 at four pieces. With stronger numbers it reaches +2.0, but on the two Lard and Napalm builds with a Reaction Chamber it ran away: eight runs were still alive at threats 30 to 36 when the lab cut them for crawling. The cause is the third line (passed stacks set off reactions) feeding Patient Zero. Nothing on Flashpoint builds.

**Nutcracker.** Steady: +1.6, and +2.0 with a 35% and 80% burst. It is the one damage candidate that is better on Flashpoint builds (+3.0) than on the others. In the haul runs its two-piece line doubled the materials.

**One Pot.** Worn with one fuel and the other mounts empty. Negative at the first numbers (−0.5, and −4.4 on a Napalm build that loses its Lard). At doubled numbers +1.2 on average, from −2.7 to +5.0. Every Showroom build is made for two to four fuels, so the set is paying them to be something else.

**Walk-In Freezer.** Too strong at the first numbers: +3.7, and +6.5 on the best build. A slow that grows to 60% is survival, not control: mutants don't arrive. Halved (a 35% cap, shorter freezes) it is +1.4 and less uneven (0.3 to 3.1).

## Against the yardstick

- **Would hold a build level as a three-piece partner (+1.8 needed):** Oven Mitts (+2.1), and Walk-In Freezer at the first numbers.
- **Close at four pieces (+2.7 needed):** Oven Mitts (+2.3), Nutcracker (+2.0), Potluck (+2.0, with the runaway). None reaches it except the Freezer at numbers that are too strong elsewhere.
- **Pay for themselves at two pieces (+0.7 needed):** Pilot Light (+1.0) and Trophy Wall (+1.7 at the second numbers). Walk-In Freezer halved is about level (+0.6).
- **Bought with threat, paid in haul:** Whole Hog at two pieces costs 0.7 threat for 2.6 times the materials; at four, 2.7 threat for everything above.

## Rounds four to six: toward the yardstick

After the second survey (nine sets kept, Pilot Light and Carving Station held, One Pot dropped), three more rounds: bracketing numbers for each kept set, new lines where the old ones did nothing, then the proposed numbers run exactly as proposed. About 2,800 more runs (6,200 in all). Worth is threat added at 2 / 3 / 4 pieces; the yardstick is 0.7 / 1.8 / 2.7.

| Set | Proposed lines | Measured as proposed | Note |
|---|---|---|---|
| Hot Plate | The far end of the flame leaves a patch (80 px, 4 s) burning 32 / 64 / 96 stacks a second; from 3, a 30% slow on it; at 4, touching patches last together. Per-piece bonus ×1.0. | 0.7 / 1.3 / 2.7 | The evenest of the nine: 2.7 on Flashpoint builds, 2.7 on the rest. |
| Nutcracker | 2: shells drop their material, +40% vs shields and armor. 3: a broken shell bursts for 60% of itself. 4: 120%, and bursts chain. Per-piece bonus ×0.5. | 0.6 / 1.7 / 2.9 | Best on Flashpoint builds (4.5 against 2.1). |
| Walk-In Freezer | 2: burning mutants slow 6% a second to 40%. 3: at full chill, frozen 2 s (every 6 s). 4: a frozen mutant that dies bursts for 30% of its health; under 15% it breaks. | 0.8 / 1.3 / 3.2 | Half a level over at four pieces (±0.4). 0.4 to 6.3 by build. |
| Potluck | 2: a burning mutant passes 5 stacks a second to each mutant touching it. 3: 10, within 40 px. 4: the mutant with the most stacks shares half of them a second within 150 px; a shared stack isn't shared again. | 0.8 / 1.6 / 2.4 | The runaway is gone. Still 0.0 on Flashpoint builds and +7.2 on one Napalm build. |
| Test Kitchen | A reaction lands 5% / 14% / 23% of everything burning on the mutant at once; from 3, waits halved and per fuel pair; at 4, it goes off on the two nearest burning mutants too. Never Spatter. | 0.9 / 1.9 / 2.8 on the five builds that react; 0.2 / 0.2 / 0.8 over all nine | Nothing on a build whose fuels don't react. +6.2 on a three-fuel Reaction Chamber build. |
| Oven Mitts | 2: the pig heals 1 HP each threat level. 3: a mutant carrying 30 stacks does no damage when it arrives. 4: Second Wind, once a run: a killing hit leaves 3 HP and full armor and lights everything near the truck. | 0.0 / 1.8 / 2.8 | The heal measured nothing, like the armor line before it. On Flashpoint builds 0.0 / 0.0 / 0.4. |
| Whole Hog | As measured, with the plain per-piece bonus at ×1.0. | The bonus gives back 0.5 / 0.4 / 0.8 | Wearing it then costs about 0.2 / 1.3 / 1.9 threat. At ×2.0 two pieces would cost nothing. |
| Last Call | 2: the horn sounds 15 s before the truck and its window pays ×4. 3: no heat while the engine catches. 4: Encore. Per-piece bonus ×1.0. | Meat ×1.16 / ×1.16 / ×1.66 | The no-heat line changed nothing in the haul. Three of forty Encore runs died, on the weakest build. |
| Trophy Wall | Bosses only: +25% for each boss killed this run; a boss kill refills tanks and armor; bosses at the truck strike half as often. | From threat 20: 0.5 / 0.1 / 0.3. From threat 10: 2.0 / 1.2 / 1.6 | Worth depends on how many bosses a run meets (2.7 from threat 10, under one from 20). The two new lines added nothing. |

**Still true of all of it:** a robot played every run, every kit was a finished T5 kit, and no build wore an exotic or a behavior. The per-piece bonus figures for Nutcracker and Hot Plate are measured with the bonus on. One Potluck run (of 36 at four pieces) was cut by the lab at threat 37 for crawling.

## What the lab did not show

- **A robot played every run.** It aims at the most urgent mutants, swaps to the better tank and never plays to a set: it doesn't pack a crowd for Potluck, sweep ahead for Hot Plate or juggle for Test Kitchen. A pilot that swapped every 1.5 s changed the baseline by 0.08 and Test Kitchen by nothing, so that one is not the pilot's fault.
- **Depth only.** Every run starts at threat 20 with a finished kit. Trophy Wall's elite counts and Hot Plate's "nothing misses" are facts about depth; both sets may behave differently in a first-hour run.
- **Two passes of numbers.** The second numbers are second guesses, not tuned values. No set has been landed on the yardstick.
- **Ten builds, nine in the later rounds.** No build wore an exotic or a behavior.
- **Nose to Tail's "a tier above"** was counted as crates only. Past threat 16 salvage is already T4, so a tier above would be the first T5 that drops. That is a decision, not a lab result.
- **Nothing a player would see.** No names on screen, no pieces, no effects, no guide text, and no tests on the prototype code.
