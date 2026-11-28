# Itemization and auto-equip: findings and a proposal (v0.9.79)

**For discussion. Nothing here is built.** Written 2026-11-20 from the v0.9.79 logs (mmm_2026-11-19_18-16-36, career_2026-11-20_12-29-41: 18 hours, 498 runs on the 8-Ball) and a read of the code that dresses the pig. Earlier work it builds on: `mechanics-deep-dive-v0923`, `itemization-audit-v0933`, `itemization-program-v0934`, `design-decisions-v0963-survey1` (the EQUIP BEST picker).

## 1. What the session shows

Health first: no script errors, 60 hitches, 466 runs out, 29 died, 3 abandoned.

**The kit was finished by hand in about a minute, after 12 hours of the 8-Ball farming for it.**
- From 22:37 to 06:12 the 8-Ball flew 355 runs for ORDER: New Kitchen. Every one of them reads "The Food Court isn't open yet, so better rolls at Sewer Delta".
- Through those hours the pig wore T4 Mutated parts (one T5) and the bank went from 2.4 million Sprinkles to 7 million.
- At 06:12 the player opened Refine and, in about a minute, forged the worn parts up to T5, raised them to Malevolent, forged half-steps and rolled behaviors. Tempering followed.
- Before that the build was forced home around threat 20 to 22. After it, around 28 to 30.
- The 8-Ball could not have done this. Its crafting makes new parts, re-forges lanes, rolls behaviors and tempers. Nothing automatic calls forge up, quality up, the half-step, reroll or optimize.

**The order waited on a map and nobody went to open it.** A step of the order drops at the Food Court, which needs Reels reputation 1 after a new truck. The planner skips a step whose place is locked and falls back to "better rolls". 436 of the session's 498 runs were that fallback.

**START: HIGH brought the one-minute runs back, by choice.** The order wants Malevolent parts, which drop past threat 21. With the v0.9.76 start (six under where the build stops) the runs started at 14 to 16 and were forced home at 20 to 22, so they never reached a Malevolent drop. At 22:36 the player set the order's START to HIGH. The next 355 runs started at 21 to 23: 271 of the session's runs were under a minute, with a dozen or so kills in the ones sampled.

**The 8-Ball and the player fought over the kit, twice.**
- 22:33 to 22:35: three near-identical Test Kitchen orders were made, marked, removed and remade (15 custom builds deleted in the session). In 70 seconds the 8-Ball re-forged two Bunsen Nozzles from lance to fan for one order and back to lance for the next.
- 06:14: while the player was hand-crafting, the 8-Ball's run start took off the Malevolent Test Rack T5 they had just made and put on a Revolver Rig Prime +10 and a Mutated Litmus Filter, most likely because the Test Rack had just been re-forged to a lane the order did not name.
- The player removed the order and pressed EQUIP BEST on MOST POWER. It put on a Gantry Rack and the Litmus Filter ("power x1.06"), then a Hydrant Trunk Prime ("x1.14"). Each time the player put their own part back by hand.
- At 06:37 they set the picker to a saved loadout, which is the one choice that holds still.

**Drops barely figure.** 8,485 parts dropped; 8,272 were scrapped on the way home (97.5%). The stash sat at the 1,000-part stop. All seven parts worn at the end were old stash parts raised at Refine. Tempering is 61% of all Sprinkles ever spent.

## 2. How the pig gets dressed today

**Ten things can change what is worn:**

| # | What | When |
|---|---|---|
| 1 | You equip a part | by hand |
| 2 | EQUIP BEST, with a five-way picker (the 8-Ball's order, most power, best for the place, a Showroom build, a saved loadout) | the button |
| 3 | The build marked WEAR | before every 8-Ball run, when cats are sent, when cat loot comes home |
| 4 | EQUIP BEST AFTER EACH RUN (old saves) | as 3, for the first order |
| 5 | An instruction's kit: AUTO KIT or a saved loadout | for that goal's runs, then put back |
| 6 | PUT IT ON / WEAR IT in the Showroom | the button |
| 7 | An order's saved loadout, kept up to date by the 8-Ball | you apply it |
| 8 | One exotic at a time | sends the other back to the stash |
| 9 | Armor first (v0.9.77) | before an 8-Ball run |
| 10 | Fuels for the place, and an order's fuels | with 2, 3 and 5 |

**Five different rules decide what "better" means:**

| Rule | Used by | Sees | Does not see |
|---|---|---|---|
| Sheet power (peak DPS x fire time x fuel x mix x reach) | MOST POWER, the "+12%" on stash rows, AUTO KIT, "holds about threat N" | stats, tier, half-step, temper | set bonuses, keystones, behaviors, exotics |
| Order rank: lane, then tier, then set piece, then the order's musts, then quality, then a sought behavior, then affix count | WEAR, orders, PUT IT ON | what the order names | temper, roll sizes, power (only as a tie-break) |
| Tier, then quality | the loot filter's ONLY UPGRADES | two numbers | everything else |
| Tier, then quality, then main stat | list order, defaults | three numbers | everything else |
| Tier, then quality, then temper | KEEP GOING's stash trim | three numbers | everything else |

The sheet says the finished kit holds about threat 24 at the Sewer Delta. The career's best there is 35. That gap is the part of the kit the sheet cannot see.

## 3. Where it rubs

1. **Nobody owns the kit.** Ten ways in, and several of them act without a click. The player's idea of the kit ("these seven parts are mine, make them better") is not something the game can be told, short of a saved loadout.
2. **"Best" has five meanings and none is the player's.** MOST POWER cannot see a set. The order rank puts lane and tier ahead of a +10 temper. Neither agreed with the kit the player built by hand.
3. **An order is doing two jobs.** It is the definition of a build (lanes, set, musts, rolls) and a shopping list for the 8-Ball. Editing one remakes the other, with locks, a loadout and a filter each time.
4. **The hands replace; the player improves in place.** Everything automatic looks for a different part. The player took the parts already worn and raised them. Refine can raise a part's tier, quality, lane, affixes, behavior and temper (not its piece or a greater roll, and not a keystone or an exotic), so "find a better part" is the slow road and "raise this one" is the fast one.
5. **So drops are raw stock.** A drop matters when it is a piece you lack. After that it is 97.5% scrap, and the order's "better rolls" farming is waiting for luck that Refine sells.
6. **Refine is eight buttons a part.** Forge up, the half-step, quality up, re-forge, reroll, optimize, behavior, temper: dozens of clicks to finish a kit that the player could plainly afford.

## 4. Proposal: one build, worked on in place

**A. MY BUILD.** One build is yours at a time: a Showroom build, a custom one, or "what I am wearing now" taken as a build. It names each slot's piece or lane. It replaces the five-way picker, the WEAR mark, EQUIP BEST AFTER EACH RUN and the per-order loadouts as the answer to "what should I be wearing".

**B. One switch for what the hands may do to it.**
- OFF: nothing automatic touches the kit.
- IMPROVE IN PLACE: the 8-Ball raises the parts you wear (tier, half-step, quality, behaviors, temper) as Sprinkles and materials allow, over THE HANDS KEEP. It never changes which part is in a slot.
- IMPROVE AND SWAP: as above, and a part of the same piece and lane that scores higher goes on.

**C. A slot you fill by hand is pinned** until you unpin it. Nothing automatic changes a pinned slot.

**D. One score.** A kit "holds threat N" and a part is "+0.4" against what is worn, on one scale that includes sets, keystones, behaviors and temper, fitted to lab runs (the ablation tables exist: sets about 1.0 to 1.6 levels, keystones 0.06 to 2.5, temper about 0.7). It replaces the five rules above: the stash label, MOST POWER, ONLY UPGRADES, the trim.

**E. Every automatic change is one line with an undo:** "THE 8-BALL: Test Rack to Revolver Rig. UNDO."

**F. One button to raise a part, and one for the kit:** BRING TO TOP, with the total cost shown, in place of eight.

**G. An order becomes "get me MY BUILD":** the pieces, then raise them. "Better rolls" farming goes; reroll and optimize are things the hands can buy. A step whose map is locked plans opening the map.

## 5. Questions to settle (for a survey)

1. Who may change the kit: the three levels in B, or something else?
2. Pins: per slot (C), or one lock on the whole kit?
3. One build at a time (A), or keep several orders on the 8-Ball's list?
4. Should the 8-Ball spend on forge up, quality up, the half-step, reroll and optimize? With what limit beyond THE HANDS KEEP?
5. The score: "holds threat N" from the lab (D), or a simpler ladder the player can work out by eye?
6. Drops at the top: leave them as raw stock and drop fewer parts and more materials, or give drops something only a drop has that can be moved onto a worn part?
7. Tier, half-step, quality and temper are four ladders on one part. Keep all four, or fold the half-step into temper?
8. An order's roll and must conditions: keep them as things to farm, make them things to buy, or drop them?
9. BRING TO TOP (F): a button a part, a button for the kit, or both?
10. What felt unclear in play that is not on this list?

## 6. Fixes that need no decision

- A step whose map is locked should plan opening it (the Food Court through Reels reputation), in place of 436 runs of "better rolls".
- The 8-Ball should not re-forge a part's lane back and forth between two orders that share it.
- A deep order and the v0.9.76 start disagree: an order that needs threat 21 starts six under where the build stops and never gets there. The player's fix was START: HIGH. The run should start under the mark and stay out past 21 only if the build's mark allows it, and say so when it cannot.

## What was not checked

- Whether MOST POWER's picks at 06:16 were worse than the player's kit in the lab. The sheet said x1.06 and x1.14 better; the player disagreed. Not flown.
- What the minute of hand-crafting cost. The bank fell from 7.07 million to 6.43 million in ten minutes, tempering included.
- Which of the order's steps needs the Food Court.
