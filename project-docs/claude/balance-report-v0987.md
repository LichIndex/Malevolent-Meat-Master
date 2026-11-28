# Balance report at v0.9.87: the ten items, measured

22 November 2026. G3 of the Issues Survey put balance back on the table. **Nothing here is applied**: this is what the lab measured, on the score's kits (all 36 Showroom builds finished and fully mutated, flown from threat 20 to the pig's death with bosses on). The questions are in the Balance Survey (`survey/balance0987`). Tool: `tools/balance/bal0987.py`; every candidate change was a lab override, no game file was edited. About 2,000 flights, on top of the score's.

## The short of it

1. **Where a kit stops is a boss, and bosses are uneven.** A boss's size follows the mutant it is drawn as and the place's growth, and Armored Season compounds on top. The same build on six seeds stops over a range of 5.5 levels on average, and up to 17.
2. **So most of the ten cannot be judged by where a kit dies today.** A change in damage shows only when it carries a kit over a wall. Tripling a weak mutation moves most of them by nothing; so does a Feeding Frenzy streak that never drains.
3. **What can be said now:** two builds are weak whatever the draw (Bandolier Thermite, Boiler Room Hooch); a third (Nutcracker Thermite) was the draw. Hot Plate Napalm's exotic, the Jelly Sieve, is worth twice any other. Last Call does what it says. The Saddle Tank is level. Stack builds are level with Flashpoint builds. Cracked Open is a level short. Anvil works at three times its number.
4. **My recommendation:** make bosses even and cap the mutators first, fly everything again, and decide the rest from that.

## A. Bosses

### A boss's size is the draw

- `_spawn_boss` draws one of the place's mutants and multiplies its pools. The five kinds start with 16 (Creeper), 40 (Drudge), 75 (Leaker), 105 (Platehide) and 340 (Behemoth): 21 times apart.
- Each pool then grows at the place's own rate. At an Armor place armor grows 28% a level and health 12%, so at threat 25 a Behemoth boss is about 157 times a Creeper boss.
- Flown, on six seeds, the first boss (threat 25) had from 366 thousand to 81 million pools.

| Boss at 25, pools | seed 601 | 602 | 603 | 604 | 605 | 606 |
|---|---|---|---|---|---|---|
| The four Armor places | 57M | 81M | 0.37M | 18M (0.5M at one) | 0.54M | 57M |
| Everywhere else | 2.7M to 7.6M | 3.9M to 23M | 1.1M to 2.0M | 1.8M to 6.3M | 0.4M to 6.3M | 2.7M to 7.6M |

Deeper it is wider: the boss at 35 averaged 6 million pools on one seed and 3 billion on another; one at 40 had 200 billion.

### Armored Season compounds

- Each landing adds 6 points to armor's growth. At an Armor place at threat 30: armor x4 after one, x15 after two, x52 after three.
- A mutator lands every level from 22 (each of the five once, then at random), so by threat 40 Armored Season has landed about four times.

### Places are not equally hard

| Theme | Pools grow a level (health / armor / shield) | Average |
|---|---|---|
| Health (Sewer Delta, Flesh Farms, Fungal Bog, Bloat Marsh) | 20% / 12% / 10% | 13.9% |
| Armor (Rust Flats, Scrap Mountain, Tank Graveyard, Smelter Pits) | 12% / 28% / 10% | 16.4% |
| Balanced | 17% / 17% / 17% | 17.0% |
| Shield | 18% / 10% / 24% | 17.2% |

By the game's own toughness measure a Health place's mutants at threat 40 are about a third as tough as a Balanced place's. 184 of the 217 logged runs were at Sewer Delta.

### Six seeds

The score's flights had two seeds. A seed fixes which mutators land when and which mutant each boss is, for every build alike.

- **One build, six seeds: 5.5 levels from its lowest to its highest on average.** Bandolier Napalm 29.4 to 46.0; Hot Plate Napalm 38.2 to 54.2; Oven Mitts Lard 36.3 to 47.8.
- **Six-seed means run from 29.0 to 44.5.**

| Weakest (six seeds) | | Strongest | |
|---|---|---|---|
| Bandolier Thermite | 29.0 (28.0 to 29.7) | Hot Plate Napalm | 44.5 (38.2 to 54.2) |
| Boiler Room Hooch | 29.9 (28.5 to 30.6) | Hellmouth Napalm | 41.4 |
| Nutcracker Thermite | 30.1 (27.8 to 35.8) | Deep Fryer Lard | 40.8 |
| Last Call Rad | 32.4 | Deep Fryer Fryer | 40.4 |
| Hot Plate Thermite | 33.3 | Walk-In Freezer Tar Pit | 40.4 |

- **Bandolier Napalm is not weak** (34.9; it was 29.9 on the first two seeds). The v0.9.86 notes called it one of the four weakest: that was the two seeds.
- The three at the bottom are there on every seed as bosses are; with even bosses only two of them stay (below).

### With even bosses (lab knobs, off in the game)

Two knobs were added for measuring (`Balance.BOSS_EVEN`, `Balance.MUTATOR_MAX`; off in the game). Even: a boss's pools are the same whatever mutant it is drawn as, the middle (geometric mean) of what the place's mutants would make. Cap: a mutator lands at most three times a run. All 36 builds, four seeds:

| | As it is | Mutators capped | Even bosses | Both |
|---|---|---|---|---|
| The 36 builds, mean | 36.9 | 36.3 | 38.1 | 37.4 |
| One build, lowest seed to highest | 4.2 | 3.1 | 3.8 | 2.7 |
| The boss at 25, smallest to biggest | 223 times | 223 times | 4 times | 4 times |
| The boss at 35 | 116,000 times | 14,000 times | 42 times | 4 times |
| The boss at 40 | 5,700 times | too few fights | 53 times | 2 times |
| The first boss killed | 90% | 90% | 100% | 100% |

- With both, the bosses at 25, 30, 35 and 40 are each within two to four times of one another: a wall of a known height at each step. The first is 0.9 to 3.6 million everywhere.
- **What was the draw:** Nutcracker Thermite 30.0 to 35.5; Bandolier Napalm 33.4 to 40.2; both Oven Mitts builds 39.7 to 43.8 and 39.8 to 42.9.
- **What is the build:** Bandolier Thermite 28.7 to 29.4 and Boiler Room Hooch 29.5 to 30.0 stay at the bottom.
- **At the top, Hot Plate Napalm runs away:** 50.9, where the next build holds 43.8. Its exotic, the Jelly Sieve, measures +16.4 levels on six seeds; the next best exotic +7.1.
- Capping the mutators alone lowers the mean a little (36.3): Swarm landing again makes mutants and bosses thinner, and the cap stops that too.

## B. The ten items

### 1. Bandolier Thermite

- 28.0 on two seeds, 29.0 on six: the weakest on average, and in the bottom three on every seed. On the three seeds where the first boss was small it killed it and still stopped at 29.2 to 29.4.
- Set rules tried on both Bandolier builds, four seeds:

| Change | Both builds | Over as it is |
|---|---|---|
| Molotov Mix 30% on the four-piece bonus (stacks deal 30% more for every different fuel burning on the mutant) | 31.6 | +0.6 |
| Molotov pools on a swap | 31.3 | +0.2 |
| Molotov Mix 15% | 31.1 | +0.1 |
| Swap bonus +100%, +200%, for 6 s, both | 30.9 to 31.0 | 0.0 |
| Cocktail 30%, 60%; Rack regen | 31.0 to 31.1 | 0.0 |

- Molotov Mix 30% took the first boss from 38% left to 10% left on Thermite and killed it in three fights of four (two of four as it is).
- The swap bonus does nothing at any size: the build dies to the same boss either way.

### 2. Last Call Rad and its exotic

Every build flown from threat 10 and called home by the Shoggoth at 24: what the meat was worth.

| | Meat value | Rank of 36 |
|---|---|---|
| Deep Fryer Fryer | 65,500 | 1 |
| Last Call Fryer | 47,500 | 4 |
| Last Call Rad | 44,800 | 8 |
| The middle build | 35,800 | |
| The other three Rad builds | 30,600 to 31,400 | 30 to 32 |

- Last Call Rad brings home a quarter more than the middle build and 45% more than the other Rad builds, and holds 32.4 against a middle of 37.8.
- **Its exotic adds nothing.** Dirty Bomb: 50,200 with, 49,300 without (four seeds, 6,000 either way); +0.1 levels of depth on six seeds. Last Call Fryer's exotic: 48,500 with, 51,700 without.

### 3. The mutations worth little on finished builds

One mutation worn alone on every build, two seeds, in threat levels (each good to about 0.2 either way).

| Mutation | As it is | Three times as strong | What was tripled |
|---|---|---|---|
| Dregs | +0.3 | +1.0 | the bonus (+240%) |
| Toxic | +0.2 | +0.5 | the cloud's stacks (12) |
| Volatile | +0.1 | +0.4 | the blast (30%, 1.5% on a boss) |
| Overkill | +0.3 | +0.4 | the carry (x6) |
| Culling | +0.2 | +0.3 | the line (30% health) |
| Opportunist | +0.1 | +0.3 | the bonus (+90%) |
| Deadeye | +0.2 | +0.2 | the stacks (12) |
| Primed | +0.1 | +0.2 | the bonus (+180%) |
| Backfire | +0.1 | +0.2 | the stacks (36) |
| Pent-Up | +0.1 | +0.2 | the charge (+60% a second to +300%) |
| Steady Aim | -0.1 | 0.0 | the stacks (36) |

- Only Dregs, Toxic and Volatile answer to being tripled. The rest do not move a kit at any size: their damage does not reach the boss that stops it. (Steady Aim never fires for the lab's pilot, who does not stop for two seconds.)
- For scale: Fixated +1.0, Spreading +0.7, Chilling +0.6, Marked +0.6 as they are.
- **Anvil** beside the Fixated it needs: +0.1 as it is; +0.7 at 12 stacks.

### 4. Cracked Open

The seven Thermite-first builds with each Thermite exotic in turn, two seeds:

| Exotic | Mean |
|---|---|
| Lance | 34.4 |
| Tempered | 34.3 (six builds) |
| Heat Sink | 34.2 (six builds) |
| Cracked Open, 400% | 33.5 |
| Cracked Open, every boss cracked at once (lab knob) | 33.5 |
| Cracked Open | 33.2 |

About a level short, as in v0.9.70. Doubling its number is worth 0.3.

### 5. The Saddle Tank builds

All 26 Saddle builds on a Rack and on a Carousel, two seeds: Saddle 36.9, Rack 36.7, Carousel 37.2. Level.

| Held back by the Saddle | Saddle | Rack | Carousel |
|---|---|---|---|
| Oven Mitts Rad | 36.8 | 44.1 | 46.2 |
| Oven Mitts Lard | 36.9 | 38.6 | 41.6 |
| Freezer Ion | 37.0 | 39.3 | 39.7 |
| Boiler Room Hooch | 28.6 | 30.3 | 30.8 |

In v0.9.69 five builds lost a lot to the Saddle. Finished and mutated, only the two Oven Mitts builds still do, and on the Saddle they are in the middle of the table. Hot Plate Thermite and Hot Plate Napalm are better on the Saddle by 2 to 3.

### 6. The pool of 60

Not flown. It needs the build search (thousands of flights), and its answer moves with every balance change and with what a build costs after the loot overhaul.

### 7. The tier walls

Plain kits (no set, keystone or exotic; Whole Hog Thermite's lanes and fuels) from threat 0, four seeds:

| Kit | Dies at |
|---|---|
| T1 Mutated | 12.5 |
| T2 Mutated | 14.3 |
| T3 Mutated | 16.1 |
| T3 Infested | 16.7 |
| T4 Mutated | 17.0 |
| T4 Infested | 17.6 |
| T4 Malevolent | 18.5 |
| T5 Infested | 19.5 |
| T5 Malevolent | 20.3 (18.4 to 21.5) |

Lines: T2 at threat 6, T3 at 12, T4 at 16, Infested from 21, T5 at 24. The first boss comes at 20. Every plain kit reaches the line for the tier after its own. None gets past the first boss: Infested and T5 need a set, a keystone or an exotic, as in v0.9.69.

### 8. Stack tick multipliers, and the Spreading audit

From the 72 finished flights:

- 18 builds deal over half their damage with stacks. A tick's multiplier is under x1.05 on 3 of them, x1.05 to x2 on 13, over x2 on 2. The 13 Flashpoint builds multiply a volley by x2.8 to x5.0.
- **Stack builds hold 36.0, the rest 37.1.** In v0.9.66 the gap was what prompted the idea of tick multipliers; with mutations on, it is one level.
- **Spreading** places over a tenth of the stacks on 7 builds (most: Meltdown Ion, 17%). In v0.9.66 no finished build got stacks from it. Gear places under 3% everywhere; a set over a tenth on two builds (Potluck Fryer 55%); a reaction on three (Bandolier Thermite 41%).

### 9. The crew's numbers

- Three cats; trips of 15 minutes, 1, 4 and 8 hours at 12 kills a minute, slower on long trips.
- A cat holds threat 4 + 2 a level of Crew Training: 24 at the top, where kits now hold 30 to 40.
- Traits: Brave +2 levels; Glutton +50% meat, -1 level; Scrounger +50% crates; Sprinter +50% kills on short trips; Nightcat +34% on long ones; Plated, Shielded, Wader +3 levels on one theme. A level of hold is worth an eighth more kills, so Brave is worth about +25% and is the weakest of the plain ones.
- Four of the twelve coats (set pieces, keystones, crates twice) and Scrounger are about parts and crates. The loot overhaul removes those.
- In the logs cats brought 25% of income and 45% of materials.

### 10. The twelve unused mechanics

All-rounder (a floor on a fuel's multipliers), Kill refill, Hit vent, Burning Man, Running hot, Leftovers, Cocktail, Molotov pools, Rack regen, One-fuel focus, Molotov Mix, Hit burst. Four were tried on Bandolier above; only Molotov Mix did anything.

## C. Found on the way

- **Feeding Frenzy** adds +0.2 on its three builds over six seeds (the same kit with a T5 lane nozzle in its place holds almost the same). Four seeds: 40.0 as it is; 40.0 with a streak that holds 6 seconds; 39.6 with one that never drains (stacks +250% all run); 39.8 without the keystone. More stack damage does not get these builds over their wall.
- **Reaction Chamber** (-0.1 on two builds, six seeds) is also near nothing. Double Distill is +0.9 on its one build. For scale: Gatling Drum +3.7, Flashpoint +2.9, Can Opener +2.5, Fever Grip +1.7.
- **The Jelly Sieve** (Napalm, filter): +16.4 levels on Hot Plate Napalm over six seeds, twice the next exotic (Bog Mitt +7.1). With even bosses that build holds 50.9 and the next 43.8.
- **The score** was fitted on two seeds. v0.9.87 fits it again on six.

## What is not known

- What any single item is worth once bosses are even: only the 36 finished kits were flown that way.
- Anything about how a hand plays these builds: the lab's pilot fires in short bursts, never overheats and never stops.
- Meat and income effects of any change, apart from the haul table.
- The lab's truck has no legacy bonuses and no feast.
