# Damage audit: how each Showroom build scales (v0.9.65)

One lab, about 1,220 runs (`tools/balance/dmg0965.py`; every table is in `tools/balance/results/dmg0965_report.md`). The 36 Showroom builds the lab keeps (18 sets, two each), flown to the pig's death by the Shoggoth's pilot, two seeds:

- **five stages of gear**: T1 and T2 with no set or keystone, T3 and T4 with both, then the finished T5 build with its exotic;
- **the finished build with one thing taken away**: the exotic, the set, the keystone, the affixes, reactions, or all of them;
- **the finished build with +20% fuel damage**;
- each stage **with bosses** (as played) and **without** (so a run measures the build against the waves alone).

Lab runs now record what the mutants took, by how it landed (`Enemy.ledger`).

### What it found

1. **With bosses on, every finished build ends in the same place.** They hold 22.9 to 37.0 threat (mean 31, spread 3). Without bosses the same builds hold 26 to 57 (spread 6; Oven Mitts aside, see below). A run ends at the boss it cannot kill, so the bosses at 25, 30 and 35 decide where a finished build stops, more than its damage does.
2. **Damage is worth very little threat.** +20% fuel damage is +0.3 threat on average (inside the noise of two seeds). All of a build's pieces together (bare lanes to finished) are worth 13.5 threat levels and about 25 times the damage. Mutant pools grow geometrically with threat, so damage has to multiply to move a build at all.
3. **The set is the biggest piece, then the rest about equally.** Median threat lost without it: set 5.3, keystone 4.1, exotic 4.0, affixes 3.7, reactions 0. Each of the first four is also about a 60 to 70% cut in damage dealt.
4. **Reactions matter to ten builds.** 24 of the 36 mount one tank, and a reaction needs two fuels. On the ten three-tank builds (all Jugglers) reactions are worth 3.8 threat.
5. **Tier 3 to tier 4 is nearly flat.** T2 to T3 (the set and keystone arrive) is +7 threat; T3 to T4 is +1.8; T4 to finished is +11. A tier and a quality step by themselves buy little: the pieces do.
6. **Jugglers are late.** With set and keystone at T3 they hold 16.6 where the other styles hold 22 to 25, and 18.7 at T4 for 24 to 26. They catch up only as finished builds (33.6 for a field mean of 34.3).
7. **The sheet's DPS does not predict any of this.** It ranks finished builds from 1k to 36k; its correlation with threat held is 0.36. Damage actually dealt per second of fire is 8 to 2,200 times the sheet's figure, because the sheet does not count what sets, keystones, exotics and reactions add.
8. **How damage lands differs by build, not by style.** Eleven builds deal everything as burning stacks, twelve everything as Flashpoint, two (Freezer) partly as blasts, four partly as their exotic's own damage (Hellmouth Hooch 55%), and eight of the ten Jugglers about half as reactions (both Test Kitchen builds 91%).

### Outliers

- **Oven Mitts never dies to the waves.** Its bonus removes a mutant that reaches the truck with enough stacks on it. With waves of at most four, almost every mutant arrives burning, so about 98% of bites are cancelled and both builds ran to the lab's cap (threat 100) with bosses off. With bosses on they are the second and third weakest (25.0 and 24.8), because a boss is not cancelled. v0.9.63 made this worse by reading the rule at the bite, after the mutant's wait in the fire; this build reads it at arrival again (below), which does not change the result. The set needs a look.
- **Hot Plate Napalm** holds 57 without bosses and 33 with: its exotic alone is worth 29 threat against the waves.
- **Bandolier Napalm** holds 51 without bosses and 33.5 with. Its exotic cancels every other bite from a stuck mutant, which halves the hearts it loses.
- **Bandolier Thermite** is the weakest as played (22.9), and **Last Call Rad** the weakest against the waves (26.1).
- **Nutcracker Thermite** deals the most damage per second of fire (14M, the field's median is 0.8M) and holds an average 33.3: dealing more did not hold more. (I have not traced where that damage goes.)

### The builds (sorted by threat held with bosses)

Threat columns T1 to Finished are without bosses. The last five columns are the threat lost when that piece is taken off the finished build.

| Build | Style | Tanks | T1 | T3 | T4 | Finished | With bosses | Damage a second of fire | Lands as | Set | Exotic | Keystone | Affixes | Reactions |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| deep_fryer_lard | Brawler | lard | 13.3 | 24.3 | 25.6 | 38.3 | 37.0 | 1.9M | flashpoint 100% | -3.4 | -6.9 | -5.3 | -2.9 | +0.0 |
| freezer_napalm | Miser | napalm | 11.7 | 23.1 | 24.5 | 42.7 | 36.9 | 445k | stacks 63%, blasts 37% | -11.8 | -11.8 | -1.4 | -2.7 | +0.0 |
| deep_fryer_fryer | Brawler | fryer | 12.2 | 24.8 | 26.0 | 35.8 | 35.5 | 848k | stacks 100% | -9.8 | -5.5 | -2.7 | -3.5 | +0.0 |
| freezer_ion | Miser | ion | 11.0 | 24.4 | 24.7 | 36.5 | 35.4 | 646k | blasts 63%, stacks 37% | -10.1 | -4.1 | -3.8 | -0.9 | +0.0 |
| potluck_fryer | Juggler | fryer+lard+thermite | 12.0 | 17.1 | 19.1 | 37.2 | 35.4 | 768k | stacks 100% | -12.6 | -10.6 | -4.0 | -11.1 | -3.5 |
| hellmouth_hooch | Furnace | hooch | 13.1 | 27.1 | 28.0 | 34.6 | 35.0 | 1.8M | exotic 55%, stacks 45% | -5.8 | -1.8 | -5.5 | -0.5 | +0.0 |
| test_kitchen_fryer | Juggler | fryer+hooch+thermite | 12.5 | 17.6 | 20.5 | 36.8 | 34.1 | 2.1M | reactions 91%, stacks 9% | -11.2 | -5.6 | -10.8 | -10.2 | -8.4 |
| whole_hog_napalm | Brawler | napalm | 13.9 | 26.3 | 27.9 | 36.4 | 33.8 | 2.0M | flashpoint 100% | -3.7 | -4.7 | -11.3 | -5.9 | +0.0 |
| bandolier_napalm | Juggler | napalm+thermite+ion | 13.0 | 15.9 | 17.2 | 51.2 | 33.5 | 575k | stacks 100% | -23.9 | -23.1 | -15.1 | -11.0 | -6.2 |
| moonshine_run_lard | Juggler | lard+hooch+thermite | 13.2 | 17.8 | 20.3 | 34.6 | 33.4 | 522k | stacks 54%, reactions 46% | -8.0 | -4.5 | -0.3 | -5.1 | -3.1 |
| hot_plate_napalm | Furnace | napalm | 12.1 | 21.7 | 23.3 | 57.3 | 33.3 | 198k | stacks 100% | -12.2 | -29.5 | -7.3 | -5.3 | +0.0 |
| slow_cooker_lard | Miser | lard | 11.5 | 23.1 | 25.7 | 36.8 | 33.2 | 508k | flashpoint 100% | -4.1 | -5.2 | -5.4 | -3.2 | +0.0 |
| glacier_napalm | Miser | napalm | 11.8 | 23.5 | 25.7 | 35.3 | 32.7 | 943k | flashpoint 100% | -5.3 | -3.9 | -7.5 | -4.5 | +0.0 |
| nutcracker_thermite | Lancer | thermite | 12.4 | 22.4 | 24.5 | 33.3 | 32.7 | 14.1M | flashpoint 100% | -5.1 | -4.5 | -4.1 | -3.9 | +0.0 |
| slow_cooker_thermite | Miser | thermite | 10.3 | 21.0 | 23.4 | 36.0 | 32.6 | 604k | flashpoint 100% | -8.3 | -5.6 | -9.9 | -5.4 | +0.0 |
| grease_napalm | Brawler | napalm | 13.9 | 26.9 | 27.1 | 34.1 | 32.5 | 1.9M | flashpoint 100% | -3.1 | -4.1 | -7.2 | -3.3 | +0.0 |
| grease_thermite | Brawler | thermite | 13.4 | 24.1 | 26.1 | 32.6 | 32.2 | 916k | flashpoint 100% | -3.8 | -1.5 | -5.8 | -3.3 | +0.0 |
| whole_hog_thermite | Brawler | thermite | 12.9 | 23.2 | 25.1 | 32.8 | 31.9 | 1.1M | flashpoint 100% | -2.5 | -1.6 | -7.9 | -6.6 | +0.0 |
| moonshine_run_rad | Juggler | rad+hooch+thermite | 11.6 | 17.3 | 19.4 | 31.4 | 31.1 | 327k | reactions 52%, stacks 48% | -10.0 | -1.9 | +0.7 | -5.8 | -2.4 |
| boiler_room_lard | Furnace | lard | 12.1 | 21.3 | 22.1 | 31.0 | 31.1 | 2.9M | stacks 100% | -3.0 | -4.8 | -2.4 | -1.7 | +0.0 |
| hellmouth_napalm | Furnace | napalm | 12.9 | 22.2 | 25.0 | 37.3 | 30.9 | 333k | stacks 100% | -7.5 | -12.4 | -2.7 | -6.7 | +0.0 |
| test_kitchen_rad | Juggler | rad+hooch+thermite | 12.2 | 17.2 | 20.0 | 30.2 | 30.8 | 905k | reactions 91%, stacks 9% | -7.9 | -0.1 | -6.3 | -7.6 | -7.2 |
| last_call_fryer | Juggler | fryer+hooch+thermite | 13.0 | 15.1 | 17.3 | 31.6 | 30.7 | 471k | stacks 51%, reactions 49% | -5.4 | -5.4 | -5.0 | -6.5 | -2.7 |
| boiler_room_hooch | Furnace | hooch | 12.5 | 25.3 | 26.4 | 29.8 | 29.7 | 1.4M | stacks 76%, exotic 24% | -3.5 | -1.1 | -1.9 | -2.8 | +0.0 |
| nutcracker_ion | Lancer | ion | 12.1 | 21.9 | 22.3 | 30.2 | 29.6 | 1.3M | stacks 100% | -3.9 | -2.4 | -4.2 | -1.6 | +0.0 |
| meltdown_hooch | Lancer | hooch | 11.3 | 20.6 | 23.5 | 30.8 | 28.8 | 1.0M | flashpoint 96% | -3.6 | -1.7 | -2.4 | -3.3 | +0.0 |
| glacier_thermite | Miser | thermite | 10.4 | 19.6 | 22.4 | 31.2 | 28.7 | 457k | flashpoint 100% | -5.2 | -1.3 | -5.1 | -4.2 | +0.0 |
| tesla_hooch | Lancer | hooch | 11.4 | 20.8 | 23.7 | 29.5 | 28.7 | 969k | flashpoint 97% | -4.2 | +0.2 | -2.7 | -2.7 | +0.0 |
| hot_plate_thermite | Furnace | thermite | 12.1 | 24.5 | 26.3 | 28.5 | 28.5 | 878k | stacks 100% | -3.6 | +0.5 | -1.2 | -2.6 | +0.0 |
| tesla_ion | Lancer | ion | 11.5 | 22.8 | 24.2 | 30.1 | 28.3 | 985k | stacks 86%, exotic 14% | -6.4 | -1.0 | -4.1 | -3.5 | +0.0 |
| potluck_hooch | Juggler | hooch+lard+thermite | 12.1 | 17.6 | 18.5 | 28.7 | 28.1 | 525k | reactions 56%, stacks 44% | -5.6 | -2.0 | -3.2 | -6.0 | -1.6 |
| meltdown_ion | Lancer | ion | 11.4 | 21.7 | 23.7 | 28.7 | 27.5 | 633k | stacks 100% | -5.0 | -0.2 | -3.3 | -2.1 | +0.0 |
| last_call_rad | Juggler | rad+hooch+thermite | 11.6 | 14.8 | 17.2 | 26.1 | 26.0 | 163k | reactions 55%, stacks 36%, exotic 9% | -3.9 | +0.3 | -0.9 | -5.6 | -2.1 |
| oven_mitts_lard | Brawler | lard | 12.9 | 100.0 | 100.0 | 100.0 | 25.0 | 125k | stacks 100% | -76.1 | +0.0 | +0.0 | +0.0 | +0.0 |
| oven_mitts_rad | Brawler | rad | 11.7 | 100.0 | 100.0 | 100.0 | 24.8 | 205k | stacks 100% | -79.4 | +0.0 | +0.0 | +0.0 | +0.0 |
| bandolier_thermite | Juggler | thermite+hooch+ion | 12.8 | 15.7 | 18.0 | 28.3 | 22.9 | 331k | stacks 58%, reactions 42% | -5.2 | -0.1 | -0.5 | -2.8 | -0.8 |

### Caveats

- Two seeds a build (one for Potluck and Test Kitchen): a difference under about 1 threat between two builds is noise.
- "Damage a second of fire" is everything the mutants took divided by the seconds the gun fired, over a whole run. A build that lives longer meets tougher mutants and so deals more; it does not predict threat held (correlation -0.16). Read it for what a build's damage is made of, not for how strong the build is.
- Stages start at threat 0 (T1, T2), 4 (T3), 8 (T4) and 16 (finished), well under what each holds.
- The game's Showroom lists 60 builds; the lab's file holds these 36.

### Questions this raises

- Should bosses be the wall for every finished build, or should damage be able to carry a build past one?
- Oven Mitts against the new waves.
- Tier 4 by itself (+1.8 threat).
- Jugglers before they are finished.
- Whether the sheet's DPS should count more of what a build does.
