# Three lab reports for v0.9.89: Oven Mitts, Boiler Room Hooch, the walls

Next Steps Survey D1, D2 and D4. **Nothing here is applied to the game.** One number is proposed (D1) and
waits for a yes.

How it was flown: the balance lab on the v0.9.88 rules, every build finished (five set pieces, keystone,
exotic, T5, its mutations). "Holds" is the threat a flight dies at. Six seeds a figure where it says so, two
otherwise; two seeds move a figure by about half a level. Scripts: `tools/balance/bal0989.py`; results:
`tools/balance/results/bal0989_*_runs.csv`.

## D1. What lifts Oven Mitts

Both Oven Mitts builds hold 47.4, ten levels over the other builds' 37. Six seeds each.

| What was changed | Lard | Rad | both | against now |
|---|---:|---:|---:|---:|
| As it is | 46.6 | 48.3 | 47.4 | |
| Mutations as they were in v0.9.87 | 44.9 | 47.1 | 46.0 | -1.4 |
| Hot Handle (five pieces) half as often | 44.9 | 43.9 | 44.4 | -3.1 |
| **A boss misses 2 bites in 5** | 43.0 | 44.9 | 43.9 | -3.5 |
| A plain nozzle for Feeding Frenzy | 43.7 | 43.2 | 43.4 | -4.0 |
| Hot Handle without its stun | 43.8 | 42.5 | 43.2 | -4.3 |
| Feeding Frenzy as it was in v0.9.87 | 42.4 | 43.0 | 42.7 | -4.7 |
| **A boss misses 1 bite in 5** | 40.7 | 42.4 | 41.6 | -5.9 |
| Four pieces of the set | 42.3 | 40.7 | 41.5 | -6.0 |
| Mutations and Feeding Frenzy both as in v0.9.87 | 40.4 | 41.5 | 40.9 | -6.5 |
| Cooked lands one stack every 6 s (it is 3) | 42.5 | 39.3 | 40.9 | -6.6 |
| A boss never misses | 39.9 | 41.7 | 40.8 | -6.6 |
| No exotic | 40.8 | 40.2 | 40.5 | -7.0 |
| No mutations | 39.7 | 39.2 | 39.4 | -8.0 |
| Three pieces of the set | 38.8 | 37.1 | 37.9 | -9.5 |
| Two pieces of the set | 28.1 | 28.5 | 28.3 | -19.1 |
| None | 27.7 | 28.3 | 28.0 | -19.5 |

What it says:

- **The set is the lift: 19 levels.** With two pieces or none the builds hold 28. The third bonus (COOKED) is
  worth 9.6, the fourth (SECOND WIND) 3.6, the five-piece Hot Handle 5.9.
- **Inside COOKED, the boss's missed bites are worth 6.6.** A boss carrying the stacks misses 3 bites in 5.
  With a boss that never misses the builds hold 40.8.
- **It is a build that does not die, not one that kills.** In its last 30 seconds it fires 23% of the time and
  kills 5 mutants, with 13 at the truck and a boss up; it loses 3 hearts. With a bite every 3 s in place of
  1.5 it never dies at all (all four flights reached threat 100, where the lab stops).
- v0.9.88's mutation and Feeding Frenzy changes lifted it too: 1.4 and 4.7.

**The number proposed: a boss carrying the stacks misses 1 bite in 5** (`om_boss` 0.6 to 0.2). Both builds:
41.6 (Lard 40.7, Rad 42.4). The set's text changes with it. 2 in 5 gives 43.9, if 42 is too low a target.
Not applied.

## D2. A kit search for Boiler Room Hooch

As it is, Boiler Room Fireball holds 29.8 (six seeds, 28.7 to 30.6): the lowest of the 36.
Its kit: Fever Grip (shroud keystone), Rocket Throat (the nozzle exotic), Hooch with Thermite; Spool line,
Bloom nozzle, Saddle chassis, Booster pump, Smoulder igniter, Distiller filter, Insulated shroud.

The search, a step at a time, each keeping the best of the step before:

| Step | Kits flown | The best | Holds |
|---|---:|---|---:|
| Exotic and keystone | 43 | Moonshine Bellows (the pump exotic, REDLINE) with Feeding Frenzy | 33.1 |
| The second fuel | 18 | Lard (every other fuel: 33.1) | 33.8 |
| One lane changed | 14 | a Siphon pump 34.5; a Catalyst filter 34.2 | 34.5 |
| Six seeds | 5 | both lanes 34.4; Siphon alone 34.3; Catalyst alone 33.4; neither 32.8 | 34.4 |

**The best kit found: 34.4** (32.2 to 35.7 over six seeds), 4.6 over what it has. Moonshine Bellows in place of
Rocket Throat, Feeding Frenzy in place of Fever Grip, Lard beside the Hooch in place of Thermite, a Siphon
pump, a Catalyst filter. The Siphon pump alone does as much as both lanes (34.3).

- It would sit among the six lowest (they hold 33.0 to 34.3), no longer alone at the bottom.
- The kit loses the Fireball: the ad's name and pitch are about Rocket Throat. A new kit needs a new ad.
- Not flown: two lanes changed at once beyond the pair above, other affixes, other mutations.
- Not applied.

## D4. What kills a finished kit at its wall

72 flights as the game is (36 builds, two seeds), each with a record of its last 30 seconds; then the same 72
again with one thing changed: no bosses, bosses half the size, a bite every 3 s, every mutant half as tough,
each Infested mutator landing once in place of three times, no Infested mutators.

Every flight ends with the pig dead. There are three different walls.

| Builds | as it is | no bosses | bosses half the size | a bite every 3 s | every mutant half as tough | each mutator once | no mutators |
|---|---:|---:|---:|---:|---:|---:|---:|
| The other 30 | 36.6 | 36.7 | 36.7 | 37.7 | 38.0 | 37.8 | 38.8 |
| Four Napalm builds | 43.5 | 51.1 | 45.2 | 47.5 | 45.4 | 43.8 | 43.6 |
| Oven Mitts (2 builds) | 49.2 | 55.3 | 49.1 | 100.0 | 49.5 | 48.8 | 50.9 |

The last 30 seconds, as the game is:

| Builds | dies at | a boss up | firing | cooling | tank dry | holding fire | mutants alive | at the truck | kills | hearts lost |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| The other 30 | 36.6 | 37% | 49% | 17% | 5% | 29% | 19.5 | 1.0 | 16.3 | 10.5 |
| Four Napalm builds | 43.5 | 100% | 44% | 21% | 6% | 30% | 20.4 | 4.4 | 15.9 | 15.2 |
| Oven Mitts (2 builds) | 49.2 | 100% | 23% | 0% | 17% | 60% | 20.8 | 13.1 | 4.8 | 3.0 |

"Holding fire" is the gun neither firing, cooling nor dry: the Shoggoth turning to a new target, or with
nothing in reach. The record does not say which. "Hearts lost" is net of what was healed.

### The other 30: the crowd

- **Not the boss.** A boss is up in 37% of their deaths (the threat-35 boss, with 71% of its pools left). Take
  every boss out of the game and they hold 0.1 higher. When the boss is not there the crowd kills them at the
  same threat.
- **No one thing moves it far.** Every mutant half as tough: +1.4. A bite every 3 s: +1.1. No Infested
  mutators at all: +2.2 on average. The first two are a doubling of something, and each buys one or two
  levels.
- **What it looks like.** The field is at its cap of 20 mutants. The gun fires half the time, cools for a
  sixth of it, and kills 16 in the 30 seconds. One mutant at a time gets to the truck, and the pig loses 10
  hearts.
- What I take from it, not tested further: the wall is where the crowd's pools outgrow what the gun can
  burn, and past that point a kit lasts one or two levels whatever is changed. The Infested mutators are a
  part of it (2.2 levels), not the cause.
- **The mutators matter by build, not across the board**: from 8 levels to the good (Grease Napalm, Meltdown
  Ion, Bandolier Thermite, Nutcracker Ion, Freezer Ion: +6 to +8 without them) to 4 to the bad (Potluck,
  Slow Cooker Thermite, Glacier Thermite: -3 to -4). My guess for the losers is Swarm's extra bodies feeding
  builds that live on kills; not tested.

### The four Napalm builds: the threat-40 boss

- Hot Plate, Freezer, Bandolier and Hellmouth with Napalm hold 43.5 and **always die with a boss up**: the one
  that came at threat 40, with 62% of its pools left.
- With no bosses they hold 51.1 (+7.6). With bosses half the size, +1.7.
- Napalm does a quarter damage to shields and armor, which is the likely reason: a boss's shield and armor
  pools are more than these builds burn through. I did not fly one against a boss with health alone to prove
  it. The crowd alone does not stop them until 51.

### Oven Mitts: the bite clock

- Above, D1. They hold 49.2 here (two seeds), always with a boss up, and with a bite every 3 s they never die.

### By build

Holds as it is, and what each change does to it. Two seeds a cell, so half a level either way is noise.

| Build | as it is | no bosses | bosses half | bite every 3 s | mutants half as tough | no mutators |
|---|---:|---:|---:|---:|---:|---:|
| boiler room hooch | 30.1 | -0.4 | +0.3 | +0.7 | +1.1 | +5.1 |
| boiler room lard | 33.0 | +0.1 | +0.3 | +2.0 | +1.7 | +4.1 |
| nutcracker ion | 33.3 | +0.8 | +0.5 | +3.7 | +3.7 | +6.1 |
| hot plate thermite | 33.6 | +0.1 | +0.2 | +1.3 | +0.8 | +4.5 |
| last call rad | 33.9 | -0.8 | -1.1 | +1.2 | +1.3 | +1.1 |
| bandolier thermite | 34.3 | -0.1 | +0.0 | +0.8 | +1.0 | +6.6 |
| whole hog thermite | 34.8 | +0.1 | +0.1 | +1.7 | +1.6 | -2.6 |
| nutcracker thermite | 35.0 | +0.4 | +0.8 | +1.6 | +1.1 | +4.6 |
| slow cooker thermite | 36.0 | -0.1 | +0.3 | +0.7 | +1.6 | -3.6 |
| meltdown hooch | 36.3 | +0.2 | -0.2 | +1.4 | +1.5 | +4.1 |
| glacier thermite | 36.4 | +0.1 | -0.3 | +1.2 | +1.4 | -3.4 |
| whole hog napalm | 36.4 | +1.4 | +0.1 | +1.5 | +2.1 | +1.2 |
| test kitchen rad | 37.0 | -0.3 | -0.1 | +1.1 | +0.6 | +0.9 |
| last call fryer | 37.0 | +0.0 | -0.6 | -0.1 | +0.7 | +1.2 |
| tesla hooch | 37.1 | +0.2 | -0.1 | +0.4 | +1.0 | +3.5 |
| grease napalm | 37.1 | +0.1 | +0.6 | +1.3 | +1.4 | +8.3 |
| glacier napalm | 37.2 | +0.8 | +0.3 | +0.9 | +2.2 | +0.0 |
| tesla ion | 37.3 | +0.6 | -0.2 | +2.0 | +2.8 | +4.1 |
| moonshine run rad | 37.3 | -0.2 | +0.6 | +1.0 | +1.4 | +0.2 |
| meltdown ion | 37.4 | -0.0 | -0.1 | +0.6 | +0.6 | +7.5 |
| grease thermite | 37.6 | -0.1 | -0.2 | +0.9 | +1.3 | +3.6 |
| hellmouth hooch | 37.9 | -0.3 | +0.0 | +0.7 | +0.0 | +1.3 |
| freezer ion | 38.2 | +0.3 | +0.7 | +0.7 | +2.2 | +6.1 |
| slow cooker lard | 38.3 | +1.1 | +0.4 | +1.0 | +1.9 | -0.3 |
| potluck hooch | 38.4 | -0.1 | -0.1 | +1.6 | +0.6 | -3.1 |
| potluck fryer | 38.5 | +0.6 | +0.3 | +0.9 | +1.2 | -4.1 |
| deep fryer fryer | 39.2 | +1.7 | +0.1 | +1.3 | +4.7 | +2.4 |
| deep fryer lard | 39.3 | -0.0 | -0.4 | +0.7 | +1.3 | +2.8 |
| moonshine run lard | 39.3 | -0.2 | +0.9 | +0.9 | +1.0 | +1.8 |
| test kitchen fryer | 39.9 | -0.5 | +0.2 | +0.5 | +0.1 | +4.0 |
| hot plate napalm | 42.9 | +7.3 | +2.5 | +4.6 | +2.7 | -0.2 |
| freezer napalm | 43.1 | +8.6 | +2.2 | +3.8 | +1.9 | +2.7 |
| bandolier napalm | 43.6 | +9.6 | +0.3 | +2.4 | +0.3 | +0.1 |
| hellmouth napalm | 44.3 | +5.2 | +2.0 | +5.3 | +2.7 | -2.2 |
| oven mitts rad | 48.3 | +3.3 | -0.2 | +51.7 | +1.2 | +1.3 |
| oven mitts lard | 50.0 | +9.0 | +0.2 | +50.0 | -0.6 | +2.3 |

### What was not measured

- What the gun is doing in the 29% of the time it holds fire.
- Two changes at once.
- Any change to the game: this is a report.
