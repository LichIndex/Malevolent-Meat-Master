# Reports for v0.9.69 (survey open0969)

What the survey asked me to look at and report on, plus what the lab said about the rule changes and the proposals I did not build. Numbers are from `tools/balance/open0969.py`.

## G1. The 25 mechanics nothing gives

Each of these still works: the fight code reads it. No part, lane, set, keystone, exotic, behavior or affix in the game gives it any more. The repo's history does not go back far enough to name where each came from; where the name makes it plain I say so.

| Mechanic | What it does | Came from |
|---|---|---|
| Shatter (`shatter`) | Burning mutants below this share of their health die instantly (0-1) | not recorded |
| Primer (`primer_units`) | The first this-many units from a full tank deal primer_bonus extra stack damage | not recorded |
| Primer bonus (`primer_bonus`) | Extra stack damage of primed units | not recorded (a number for another rule) |
| All-rounder (`pool_floor`) | The tank's fuel deals at least this multiplier against health, shields and armor | not recorded |
| Blood Line (`blood_line`) | With the tank empty, keeps firing; every this-many units cost the pig 1 armor, then 1 HP | the old Blood Line keystone |
| Backdraft Ring (`ring_radius`) | Fires a 360-degree ring of fire this many pixels out instead of a cone | the old Backdraft Ring keystone |
| Afterburner (`afterburner`) | Firing never leaves the gun under 50% heat; flow climbs from 50% (x1) to 100% (this); above 75% heat units make half the heat; the slowdown above 80% does not apply | the old Afterburner keystone |
| Kill refill (`kill_refill`) | Units refilled for every kill this fuel makes | not recorded |
| Hit vent (`hit_vent`) | Each hit the pig takes vents this much heat as a burst around the pig | not recorded |
| Burning Man (`burning_man`) | With this many mutants close by, flow +30% and the pig takes 30% less damage | not recorded |
| Deadeye (`deadeye`) | The first unit to hit an elite each second applies this many stacks | not recorded |
| Running hot (`hot_bonus`) | Extra stack damage while above 50% heat | not recorded |
| Leftovers (`leftovers`) | An empty tank of this fuel refills this share at once (once every 20 s) | not recorded |
| Cocktail (`swap_mix`) | Swapping to a different fuel gives this much extra stack damage for 4 s, once per distinct fuel (up to 3) | likely the retired Cocktail Hour set |
| Molotov Mix (`molotov`) | Each swap leaves a 120 px pool of the last fuel, burning 1 stack per tick for 2 s | likely the retired Cocktail Hour set |
| Rack regen (`inactive_regen`) | Inactive tanks refill this much faster | not recorded |
| One-fuel focus (`fixated_set`) | Fixated without the behavior, at this much a second; with the behavior too, it builds 50% faster | not recorded |
| Anvil (`anvil`) | At full focus, every 10th unit applies this many stacks | not recorded |
| Blood burns hotter (`blood_mult`) | Units fired on the pig's blood (Blood Line) hit this many times as hard | the old Blood Line keystone |
| Molotov mix (`mix_bonus`) | Stacks deal this much more for every distinct fuel burning on the mutant (up to 4) | likely the retired Cocktail Hour set |
| Hit burst (`hit_burst`) | Each hit the pig takes bursts this many stacks onto mutants within 120 px | not recorded |
| Steady aim (`deadeye_pause`) | After 2 s not firing, your next unit applies this many stacks | not recorded |
| Dregs (`dregs`) | The last 25% of a tank deals this much more stack damage | not recorded |
| Leftovers wait (`leftovers_cd`) | Seconds between Leftovers refills (default 20) | not recorded |
| Slowed bonus (`slowed_bonus`) | Stacks deal this much more on slowed mutants | not recorded |

**For you to choose, one by one or as a group:** delete, keep and mark unused, or find it a home. Seven of them answer what the mutation audit asked for (something that matters against big targets or rewards how you fire): Deadeye, Steady aim, Anvil, Primer, Dregs, Slowed bonus, Shatter.

## H2. Automation, where every setting lives

Read from the code, not played.

| What | Where | Also shown |
|---|---|---|
| Instructions (goals for the 8-Ball and each cat; each can set its own start threat, truck call, kit, loot filter and feast) | 8-BALL tab, INSTRUCTIONS | |
| Orders (builds the 8-Ball farms, crafts and keeps a loadout for) | 8-BALL tab, ORDERS | Showroom ads place them |
| Loot filters (rules) | 8-BALL tab, LOOT FILTERS | Loadout tab has a button that opens the one in use |
| Runs: idle runs, start delay, picks, gauntlet, the Shoggoth's truck call conditions | 8-BALL tab, RUNS | the fight's TRUCK CALL button edits the same conditions |
| The crew: idle trips, farming, trip length | 8-BALL tab, THE CREW | Map tab marks crew farming |
| Workshop: crafting for orders, tempering, equip mode, stash size and trimming | 8-BALL tab, WORKSHOP | Loadout tab shows equip mode |
| Kitchen: the chef cat, feasts, the counter | 8-BALL tab, KITCHEN | |
| The Overseer (buys Production upgrades) | 8-BALL tab, THE OVERSEER | |
| Log | 8-BALL tab, LOG | |

Nothing is set in two different places with two different values. The settings that appear twice are one setting shown twice. If something still feels disjointed it is likely the number of pages (nine), not a split setting; that would be worth a note from you rather than a guess from me.

## E1 and E2. The Saddle Tank

Every Saddle Tank build (26 of 36) flown as it is, on a Rack and on a Carousel; two seeds; threat held.

| | Saddle | Rack | Carousel |
|---|---|---|---|
| Mean of the 26 | 32.5 | 33.6 | 34.3 |
| Oven Mitts Lard | 29.7 | 43.4 | 44.3 |
| Oven Mitts Rad | 28.8 | 42.5 | 44.2 |
| Hellmouth Napalm | 30.9 | 35.9 | 45.0 |
| Nutcracker Ion | 29.6 | 33.3 | 33.6 |
| Deep Fryer Fryer | 35.5 | 39.0 | 40.0 |
| Whole Hog Thermite | 31.7 | 32.9 | 34.0 |
| Freezer Napalm | 36.9 | 34.7 | 34.8 |
| Hellmouth Hooch | 35.0 | 32.7 | 32.7 |
| The other 18 | within 1.5 of each other | | |

Why: on a Saddle Tank those builds set off no fuel reactions at all (one mount). On a Rack, Oven Mitts Lard sets off about 4,800 Breaches and 3,900 Spatters a run and deals 18 times the damage; Hellmouth Napalm about 800 each of Burn-off, Flashover and Inferno. The Carousel beats the Rack where reactions are the gain because its swaps take 0.1 s, so there are more of them (Hellmouth Napalm: 1,870 Flashovers against 800). The 18 builds that do not move carry a second fuel that does not react usefully with the first, or are Flashpoint builds.

The "Carousel at about 70" from v0.9.67 was measured with a test value of the Oven Mitts boss rule (a cooked boss missing two bites in three). With the rule as shipped it is 44. Not a bug.

What this means for later, when balance is unparked: the Saddle Tank is not weak, it is a bet against reactions, and five ads are on the wrong side of that bet.

## H3. The game before T5

The lab's plain reference kit at each tier (no set, no keystone, no exotic; Lard and Thermite), four seeds, bosses on, flown to death.

| Kit | From threat 0 | From its usual head start | Bosses killed of met (from 0) |
|---|---|---|---|
| Starter gun | 6.4 | | 0 of 1 |
| T1, Mutated | 9.7 | 9.8 (from 1) | 0.8 of 1.5 |
| T2, Mutated | 12.0 | 12.0 (from 4) | 1 of 2 |
| T3, Mutated | 12.3 | 13.2 (from 8) | 1 of 2 |
| T3, Infested | 13.2 | 16.1 (from 10) | 1.2 of 2.2 |
| T4, Mutated | 14.6 | 16.8 (from 12) | 1.8 of 2.5 |
| T4, Infested | 17.2 | 19.1 (from 15) | 2 of 3 |
| T4, Malevolent, perfect rolls | 17.5 | 20.6 (from 18) | 2.2 of 3 |

Unlock lines: T2 at threat 6, T3 at 12, T4 at 16, T5 at 24; Infested from 21; bosses at 5, 10, 15, 20.

- The starter gun dies at the first boss every time (it holds 6.0 to 6.8) but that is past T2's line, so the first run still unlocks the next tier.
- A plain T2 kit lands exactly on T3's line (11.4 to 12.7): some runs unlock it and some do not.
- A plain T3 kit does not reach T4's line from a cold start; it does with a head start and good quality (16.0 to 16.3).
- Nothing plain reaches 21 or 24. Infested and T5 need a set, a keystone or an exotic. The finished T4 Showroom builds hold 22.2 to 33.6, so real builds do get there.
- Runs last 3 to 10 minutes at these tiers.

Whether those walls are where you want them is a balance question; this is only where they are.

## H4. Three ways of firing

All 36 finished builds, two seeds each.

| Pilot | Threat held | Bosses killed | Time firing |
|---|---|---|---|
| As now | 32.11 | 2.03 | 38% |
| Trigger down whenever heat allows (fires at mutants already doomed, and without waiting for a target in the cone) | 32.10 | 2.03 | 39% |
| The same, and running hot (stop at 95% heat, resume at 85%) | 31.82 | 1.97 | 40% |
| Saving for bosses (bank the tank to 80% for a boss on its way, push the heat on it, weigh it three times) | 32.07 | 2.01 | 38% |

No pilot is better. Note what the table also shows: the time firing barely changed, so these knobs do not make the pilot fire much more or less. Heat, fuel and targets in reach decide that. A real test of "fire less" would need a pilot that deliberately holds fire with targets in the cone, which none of these do. Five of the 288 runs stalled and were ended by the lab (two "held", two "held hot", one "boss saver").

## C and D. What the lab said about the three rule changes

Four seeds for Cracked Open, two for the mutations.

| Change | Result |
|---|---|
| Cracked Open, chain of 2, 4, 8 links | 29.8, 29.7, 30.1 against 29.8 with no chain (three kits). Lance on the same Hot Plate kit held 30.7 (two seeds). |
| Cracked Open, 4 links and 30% off a boss | 29.7 |
| Spreading with the boss clause | +1.5 on five builds (was -0.1): Hellmouth Napalm +6.2, Freezer Napalm +3.4, the rest -0.3 to -0.9 |
| Backfire on release, 12, 30 or 60 stacks | +0.6, +0.5, +0.7 on five builds; nearly all of it is Freezer Napalm (+3.2), and the size of the blast makes no difference |

Cracked Open has now been tried more than a dozen ways. What moves a Thermite build is a multiplier that is always on (Lance: +60% to everything in the line). Anything that acts on armor in the crowd does not. To reach the others it would have to stop being about breaking armor.

## D. Boss clauses for the other six mutations: proposals, not built

The survey asked for a clause on each. These need your yes or a better idea; none is in the game.

| Mutation | Today | Proposed clause |
|---|---|---|
| Toxic | A kill leaves a cloud: 2 stacks a tick for 2 s, 70 px | With a boss on the field the cloud forms on the boss instead of where the mutant died |
| Volatile | A burning kill explodes for 10% of that mutant's health nearby | A boss or elite in the blast also loses 0.5% of its own health |
| Overkill | Damage past a kill carries to the nearest burning mutant | With a boss on the field it carries to the boss |
| Chilling | Burning mutants are slowed 20% | A chilled boss or elite bites 20% slower |
| Marked | Hitting an elite marks it: +25% from every stack for 5 s | The mark multiplies instead of adding to the other bonuses (the same fault Cracked Open has) |
| Pent-Up | Each second not firing charges the next burst +20%, up to +100%, spent over 30 units | Against a boss the charge is spent over 90 units |

Three of them use the same idea as Spreading's clause (send it to the boss), which the lab says works on some builds and not others. Fixated is left alone, as answered.
