# Test careers on v0.9.89: is the progression well designed?

Flown 23 November 2026 on the v0.9.89 build (commit 3e195f0). Nothing in the game was changed for this report.

## The short answer

The middle of a career is well paced. The start and the end are not.

- **Hours 0 to 4: nothing happens.** About 120 runs of 90 seconds with the starter kit, and the truck leaves before the first boss. The first boss dies between hour 3.3 and hour 5.8.
- **Hours 4 to 13: everything happens.** Set, keystone, tier 2 to tier 5, threat 4 to about 30. A milestone every half hour to an hour. Income grows 300 times over.
- **Hours 13 to 20: tempering.** The same ◆9.5 million in every career. Threat moves by 1 to 5.
- **From hour 16 to 24 on: nothing left to buy.** Sprinkles pile up at about ◆1 million an hour.
- **Broken all the way through:** 7 careers of 8 paid for the build's exotic and never put it on, and 26 of the 36 Showroom builds are never called finished.

## What was flown

**Eight careers from a fresh save**, one build each, 22 to 26 game hours, 3,379 runs. Nobody at the screen: the Shoggoth drives every run and calls the truck (AUTO), the Magic 8-Ball picks every run and builds, the Overseer buys the Smokehouse, the chef runs the kitchen. Every setting is the game's default (THE HANDS KEEP ◆5,000). The "player" does only what no hand does: hires them, orders the build in the Showroom when it opens (hour 0.4), hires cats, picks a still's attachments.

Also flown:

- Two 30-hour careers of Oven Mitts Greased Feed, one away and one with every cat high-fived.
- A 9-hour career where the player crafts by hand from the first minute (THE HANDS KEEP 0, CRAFT WHAT I CAN before every run).
- A 9-hour career with the truck set to threat 6, so every run meets the first boss.
- A 12-hour career that goes on from Oven Mitts' end save with a second build ordered as MY BUILD.

The tool is new: `dev/career_lab` runs real runs with the visuals off and the game's own hands, at about 100 game hours an hour of machine time. It is in the working tree and not in a release yet.

## The shape of a career

Median of the eight careers, in two-hour blocks.

| hours | best threat | Sprinkles an hour | runs that killed a boss | what happens |
|:--|--:|--:|--:|:--|
| 0 to 2 | 4 | 3,100 | 0% | the starter kit; the truck leaves at threat 3 |
| 2 to 4 | 6 | 5,300 | 0% | the same kit, a little quality on it |
| 4 to 6 | 13 | 16,000 | 43% | the first boss dies; set pieces, keystone |
| 6 to 8 | 22 | 93,000 | 94% | five pieces, tier 2 and 3 |
| 8 to 10 | 24 | 194,000 | 96% | tier 3 and 4 |
| 10 to 12 | 27 | 467,000 | 97% | tier 4 and 5 |
| 12 to 14 | 30 | 728,000 | 100% | six parts at tier 5; tempering starts |
| 14 to 20 | 31 | 890,000 to 960,000 | 100% | tempering |
| 20 on | 32 | 950,000 | 100% | nothing left to buy |

## Hours to each milestone

| build | home | first boss killed | 5 set pieces | keystone | all at T4 | best threat 24 | six parts at T5 | nothing left to raise | best threat | deaths |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Oven Mitts Greased Feed | Rust Flats | 3.7 | 4.6 | 4.6 | 10.3 | 12.6 | 12.8 | 18.8 | 29 | 0 |
| Grease Monkey Heat Sink | Outskirts | 5.1 | 7.2 | 7.6 | 12.3 | 8.3 | 14.0 | 20.4 | 36 | 8 |
| Glacier Works Ferment | Sewer Delta | 3.3 | 4.9 | 4.7 | 9.9 | 10.8 | 11.6 | 17.8 | 31 | 10 |
| Coilworks EMP | Glow Crater | 4.1 | 6.7 | 6.6 | 10.7 | 7.3 | 12.2 | 17.4 | 34 | 23 |
| Fry Station Fried Stiff | Flesh Farms | 4.3 | 5.5 | 4.9 | 6.4 | 7.0 | 10.1 | 16.4 | 33 | 11 |
| Boiler Room Fireball | Smelter Pits | 5.8 | 6.6 | 6.8 | 12.8 | 19.6 | 19.8 | 23.9 | 25 | 12 |
| Last Call Radiation Sickness | Drive-In | 4.4 | 5.7 | 5.2 | 13.4 | 13.9 | 14.5 | 21.5 | 28 | 25 |
| Walk-In Freezer Static Field | Static Fields | 4.1 | 7.0 | 6.4 | 11.9 | 8.7 | 13.4 | 20.3 | 42 | 4 |

The keystone stays at tier 4, so "six parts at T5" is the top of the kit.

## 1. The start: four hours where nothing happens

In the first four hours the eight careers flew 970 runs. 951 of them left on the truck's first rule and 7 killed a boss. Best threat stayed at 4 for 3.1 to 3.9 hours in every career. Four things cause it, and each one showed up in the numbers.

**The truck leaves before the first boss.** With a kit the Shoggoth has not yet beaten a boss with, AUTO leaves two threat levels under what the sheet says the kit holds. For the starter kit that is threat 2 to 4. The first boss comes at threat 5. So the kit never meets a boss, and the Shoggoth never learns what the kit can do.

**The 8-Ball flies for things those runs cannot get.** Of the 1,027 runs flown before a career's first boss kill, 790 were flown for something out of reach:

- 639 for trophies or Black Ichor, which only a boss drops.
- 151 for a still blueprint that needs a threat the truck leaves before. Fry Station flew 107 runs to "reach threat 12 at the Flesh Farms"; they ended at threat 3.7 on average.

**The first Sprinkles do not go to the build.** The first two hours bring ◆7,600 to ◆11,200. ◆3,750 goes on the four armors and then the ◆5,000 reserve fills. At hour 2 the kit is untouched in every career. By hour 4 the hands had spent ◆1,560 to ◆3,770 on the kit and ◆4,800 to ◆20,000 on the Smokehouse. In four careers of eight all seven starter parts were still on at hour 4, five of them with quality bought: money spent on parts the build throws away. A build's whole first tier costs ◆5,400 (twelve parts at ◆450).

**The slot that shapes the fire waits for bosses.** The keystone's slot keeps its starter part until the keystone is built, and the keystone costs 5 trophies and a Black Ichor: boss kills. In the hand-crafting career, two to five set pieces around a starter nozzle killed the first boss in 8 runs of 57.

Two variants show what does and does not help.

- **A player who crafts by hand at once:** first boss at hour 1.5 and five pieces at hour 2.2, against 3.7 and 4.6 left alone. Then it stalled. A new part made the kit a "new build" to the Shoggoth, the truck went back to leaving at threat 4.3, and the last 84 runs (hour 5 to hour 9) all left on that rule and killed no boss. Best threat stayed at 11. In that career my "player" also overspent on still attachments, so its Sprinkle figures are soft; the truck calls are not.
- **The truck at threat 6:** worse. No boss killed in the first six hours, 12 deaths in 154 runs, first kill at hour 6.1. The starter kit cannot kill the first boss, so meeting it sooner does nothing by itself. The kit has to come first.

Being at the screen does not shorten the start. With every cat high-fived the first boss died at hour 5.5, the same as away.

## 2. The middle: this part works

From the first boss kill to six parts at tier 5 takes 5.8 to 10.1 hours in seven careers (14.0 in Boiler Room). In that stretch:

- Something new arrives every half hour to an hour: a set bonus, the keystone, a tier.
- Places open on time. Once bosses die, no career waited more than about two hours on a still blueprint or half an hour on reputation for a place.
- The pig dies in 0% to 7% of runs.
- Named materials never hold anything up.

**One gate bites: tier 5 at best threat 24.** Strong builds pass threat 24 before they have tier 4 and never notice it. Weak builds sit at threat 22 or 23 with everything at tier 4:

| build | hours with everything at T4, waiting for threat 24 |
|:--|--:|
| Boiler Room Fireball | 6.8 |
| Oven Mitts Greased Feed, this batch | 2.3 |
| Oven Mitts Greased Feed, the earlier 30-hour career (same seed) | 6.9 |
| Glacier Works, Fry Station, Last Call | 0.5 to 0.9 |
| Grease Monkey, Coilworks, Walk-In Freezer | none |

While it waits the 8-Ball farms Sprinkles for tempers. Its line never says that the next tier waits on threat 24, and it gets there only when the tempers lift the kit over.

## 3. The end: one sink, then none

**Tempering is the whole late game.** It cost ◆9,519,727 in every career. With income flat at ◆0.7 to ◆1.2 million an hour, that is hours 12 to 20, for 1 to 5 threat levels.

**Then the hands have nothing to do.** Between hour 16.4 and hour 23.9 every career reached "nothing more can be raised". What was left over at the end:

| build | Sprinkles | favor | named materials | Chemicals turned away at the shed's cap |
|:--|--:|--:|--:|--:|
| Oven Mitts Greased Feed (22 h) | 5.0 M | 168,000 | 61,000 | 229,000 |
| Grease Monkey Heat Sink | 9.2 M | 175,000 | 64,000 | 808,000 |
| Glacier Works Ferment | 13.5 M | 206,000 | 74,000 | 1,021,000 |
| Coilworks EMP | 17.8 M | 201,000 | 68,000 | 1,403,000 |
| Fry Station Fried Stiff | 16.5 M | 95,000 | 77,000 | 949,000 |
| Boiler Room Fireball | 2.5 M | 180,000 | 59,000 | 153,000 |
| Last Call Radiation Sickness (23 h) | 1.6 M | 133,000 | 47,000 | 157,000 |
| Walk-In Freezer Static Field | 9.9 M | 183,000 | 61,000 | 896,000 |

**Named materials are free after hour 7.** A whole build, every part to tier 5 with its keystone, costs about 570 named materials. From hour 8 runs bring about 2,400 an hour. The only time materials gate anything is the keystone's trophies and Black Ichor before the first boss dies. This bears on the amounts question still open from the Next Steps Survey (C1): one scale for every recipe is the wrong lever, because the early cost is a boss and the late cost is ten minutes.

**Favor has nothing to buy.** A build spends 30 on each set blueprint and 360 on the exotic's.

**Chemicals are short early and wasted late.** The shed holds 150 at the start and a part costs 30. By the end hundreds of thousands are turned away.

**The second build takes under four hours.** Going on from Oven Mitts' end save (◆5.0 million, 61,000 materials, best threat 29) with Coilworks EMP ordered: both still blueprints by hour 0.2, the keystone and two set pieces by hour 0.3, five set pieces at hour 3.1, every part at tier 5 +10 at hour 3.7. Only Sprinkles for tempers paced it. Then nothing was left again, and ◆17.4 million sat unspent by hour 12.

## 4. What is broken

**The exotic is built and never worn (7 careers of 8).** A Showroom build is five set pieces, a keystone and an exotic, one slot each. The hands put a set piece in the exotic's slot and a plain part in another. The exotic then scores as a loss (-0.1 to -5.6, since wearing it drops the fifth piece), stays in the stash at the quality it was crafted at, and is never raised. Walk-In Freezer was the exception by luck: the plain part landed in the exotic's slot, the exotic went on at hour 8.0, and that career went deepest (threat 42). Four chassis exotics were also built on their own lane (Carousel) and not on the build's.

**26 of the 36 builds are never called finished.** They sit on the Saddle Tank lane, which has one tank, and the ad names two fuels. The 8-Ball says "it still lacks" the second fuel for ever (seven careers of seven on that lane). Last Call, on the three-tank lane, said MY BUILD IS FINISHED at hour 21.5. The v0.9.89 rule that the wish list takes over when MY BUILD is finished never fires for those 26.

**The Shoggoth forgets a build each time a piece is added.** Its memory is kept by what the kit is made of: the count of set pieces, the mutations, the keystone. Each new piece is a build it "knows nothing of", and it goes back to the careful rule. Late in a career that costs a run or two. Early it is the stall in section 1.

**Ordering a second build re-forges the first one.** When Coilworks became MY BUILD, the hands changed the lane of two of Oven Mitts' five set pieces to suit it, and one of them is worn in the Coilworks kit.

## 5. At the screen against away

Oven Mitts Greased Feed, 30 hours each, same seed.

| | away | every cat high-fived |
|:--|--:|--:|
| first boss killed | 5.5 h | 5.5 h |
| six parts at T5 | 18.4 h | 11.6 h |
| best threat | 29 | 31 |
| Sprinkles from cats | 7.1 M | 8.8 M |
| named materials from cats | 19,900 | 25,700 |

The gap at tier 5 is mostly the threat-24 gate (the same away career flown again reached tier 5 at hour 12.8). After hour 8 the High-Five Machine does most of what the player's hand would. Being there is worth about a quarter more from the cats and nothing in the first six hours.

## 6. What I would change

Nothing here is applied. These are for a survey.

**The start**

1. MY BUILD's first tier (twelve parts, ◆5,400) comes before the reserve, the third and fourth armor and the Overseer.
2. No quality bought on a part the build is going to replace.
3. A plain part of the build's lane in the keystone's slot until the keystone is built.
4. The Shoggoth keeps what it knows when a piece is added to the same build.
5. The 8-Ball does not fly for boss drops, or for a threat the truck leaves before, until the kit has killed a boss. It flies for what the next pieces cost and says so.

**The end**

6. The exotic's slot is left free of set pieces; the exotic is built on the build's lane, raised with the rest and worn.
7. A one-tank build is not short of its second fuel.
8. Tier 5 at threat 22, or the 8-Ball's line says the tier waits on threat 24.
9. Something for the piles: the wish list starts by itself when nothing more can be raised, and tier 4 and tier 5 cost far more named materials than they do.
10. A second build leaves another build's set pieces on their lanes.

## Method and limits

- The Shoggoth drives every run. Nothing here says how the game plays by hand, where a player may well beat the first boss sooner than the Shoggoth does.
- One seed a build. The same career flown twice differed by hours at the threat-24 gate (12.6 and 18.2), so a single figure is good to about two hours. Where all eight careers agree, the pattern is solid.
- Eight of the 36 builds were flown, spread over the four chains of places.
- Run data (one row a run, one line an event) is kept outside the project; the tool and the analysis scripts can make it again.
