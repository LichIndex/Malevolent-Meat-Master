# The five damage channels: how each build applies its damage (v0.9.66)

The audit said damage lands down a few channels. This lab opens them up (`tools/balance/dmg0966.py`, about 330 runs; every table is in `tools/balance/results/dmg0966_report.md`). The 36 finished Showroom builds, with bosses (as played) and without, two seeds. Lab runs now record:

- **the channel** each point of damage landed down: burning stacks, Flashpoint, blasts, the exotic's own damage, reactions, and two that the first audit missed because they set a pool directly: a **set's own** damage and a **part's own** (executes, a share of a shell);
- for burning stacks, **who placed the stacks**: the gun, gear (vents, bursts, pools, chains), Spreading, the set, the exotic, or a reaction;
- **what the multipliers make** of a stack's tick or a Flashpoint volley;
- **which pool** it came off (shield, armor, health), **what bosses took**, and **what was wasted** past a mutant's death;
- **the dial**: each channel a build uses, doubled, and what that is worth in threat.

### What it found

1. **Threat held follows bosses killed, almost exactly** (correlation 0.85). The twelve builds that hold 33 or more kill 2.3 of the 3.3 bosses they meet. The eleven that hold under 29 kill 1.2 of 1.9. The three weakest (Bandolier Thermite and both Oven Mitts) kill none: they die to the first boss they meet. Bosses take only 7% of a build's damage, and decide the run.
2. **Doubling a channel is worth about one and a half threat levels**: Flashpoint +1.8, stacks +1.4, reactions +1.2, with a spread of 1 to 2 either way. It is worth far more to a build stuck under a boss: Bandolier Thermite's stacks doubled is +5.3 and Oven Mitts Rad's +9.7, because that is what gets them past it.
3. **Stacks are almost all the gun's.** Of the 24 builds that burn with stacks, 16 place over 95% of them with the gun. Sets place a real share only for Potluck (48 to 56%) and Hot Plate (7 to 14%); a reaction (Spatter) places 44% for Moonshine Run Lard; gear places 8% for Tesla Ion. **No finished build gets stacks from Spreading**, and gear's vents, bursts, pools and chains are nearly absent.
4. **Stacks and Flashpoint scale in opposite ways.** Every Flashpoint build has a x3.0 to x4.8 multiplier on each volley. Fourteen of the 24 stack builds have no multiplier on a tick to speak of (x1.00 to x1.04); nine have x1.09 to x2.4, and Oven Mitts Rad x4.15 (Rad Syrup's aging is x1.5 of that). A stack build's damage comes from how many stacks it places and what each is worth, set before it lands; a Flashpoint build's comes from multipliers at the moment it lands.
5. **The hidden channels are big where they exist.** Hot Plate Napalm deals 88% of its damage as its exotic's own (the first audit showed it as all stacks), and it is the one build that spends most of its damage on bosses: 55%. Nutcracker's set does 60% of Nutcracker Thermite's damage and 26% of Nutcracker Ion's. Thermal shock makes reactions 38% of Bandolier Napalm's damage and 50% of Bandolier Thermite's.
6. **Builds spend their damage on very different pools.** Eight builds put over 85% into armor (both Boiler Rooms, both Nutcrackers, both Bandoliers, Hot Plate Thermite, Oven Mitts Rad). The Teslas, Meltdowns and Freezers put about half into shields. Flashpoint builds put about half into health.
7. **How well a fuel suits what it hits varies more than ten times over.** For each point of raw damage, Tesla Ion takes 3.2 off pools and Oven Mitts Lard 0.28 (lard into armor). Yet this does not predict threat held (correlation -0.06): the Lancers have the best match (2.0 on average) and hold the least (29.3).
8. **Waste is a blast and Flashpoint thing.** Raw damage landing past a mutant's death: 23% for Freezer Ion, 24% for Hellmouth Hooch, about 10% for Flashpoint builds, 4% for stack builds.

### The weaker builds, as the channels show them

| Build | Threat | Bosses killed / met | What the channels say |
|---|---|---|---|
| Bandolier Thermite | 22.9 | 0 / 1 | Half stacks, half reactions, 88% into armor. Spends 21% of its damage on the one boss and loses. Stacks doubled: +5.3. |
| Oven Mitts Rad | 24.8 | 0 / 1 | All gun stacks with the biggest tick multiplier (x4.15); 91% into armor. Stacks doubled: +9.7. |
| Oven Mitts Lard | 25.0 | 0 / 1 | All gun stacks, no multiplier, 78% into armor at 0.28 a point: the worst fuel match there is. Stacks doubled: -0.2. |
| Last Call Rad | 26.0 | 1.5 / 2 | Reactions 54%, stacks 37%, exotic 9%. Each doubled is about +1.2. |
| Meltdown Ion, Tesla Ion | 27.5, 28.3 | 1.5 / 2 | Gun stacks into shields with a good fuel match (2.8, 3.2). Stacks doubled: +3.2 each, the most of any build not stuck at its first boss. |
| Potluck Hooch | 28.1 | 2 / 2 | Reactions 55%; half its stacks are the set's. |
| Hot Plate Thermite | 28.5 | 2 / 2 | All stacks, 94% into armor, a x1.04 tick. |
| Tesla Hooch, Meltdown Hooch, Glacier Thermite | 28.7 to 28.8 | 1.5 / 2.5 | Flashpoint. Doubled: +2.1, +3.1, +4.2. |

Four of these eleven are Lancers (of six Lancers in all).

### Every build (sorted by threat held with bosses)

"Off pools per raw" is damage taken off pools for each point of raw damage. "A channel doubled" is threat gained with bosses on.

| Build | Threat held | Bosses killed / met | Damage lands as | Stacks placed by | Multipliers | Shield / armor / health | Off pools per raw | A channel doubled |
|---|---|---|---|---|---|---|---|---|
| deep_fryer_lard | 37.0 | 3.0 / 4.0 | flashpoint 100% |  | volley x3.85 | 2 / 47 / 51 | 1.32 | flashpoint +1.9 |
| freezer_napalm | 36.9 | 2.5 / 3.5 | stacks 54%, blasts 44% | gun only | tick x1.00 | 48 / 22 / 30 | 1.52 | stacks +0.1, blasts -0.9 |
| deep_fryer_fryer | 35.5 | 2.5 / 3.5 | stacks 100% | gun only | tick x1.00 | 3 / 30 / 67 | 0.52 | stacks +0.7 |
| freezer_ion | 35.4 | 2.5 / 3.5 | blasts 59%, stacks 40% | exotic 6% | tick x1.00 | 56 / 17 / 27 | 2.15 | stacks +0.9, blasts +0.7 |
| potluck_fryer | 35.4 | 2.0 / 3.0 | stacks 100% | set 56%, reaction 11% | tick x1.00 | 2 / 37 / 60 | 1.12 | stacks -1.1 |
| hellmouth_hooch | 35.0 | 3.0 / 3.5 | exotic's own 55%, stacks 45% | gun only | tick x1.00 | 11 / 74 / 16 | 0.83 | stacks -0.5, exotic's own +0.2 |
| test_kitchen_fryer | 34.1 | 2.0 / 3.0 | reactions 91%, stacks 9% | gun only | tick x1.00 | 8 / 77 / 16 | 1.18 | stacks +0.1, reactions +0.2 |
| whole_hog_napalm | 33.8 | 2.5 / 3.0 | flashpoint 100% |  | volley x3.75 | 4 / 33 / 63 | 1.11 | flashpoint +2.6 |
| bandolier_napalm | 33.4 | 2.0 / 3.0 | stacks 62%, reactions 38% | gun only | tick x1.00 | 3 / 94 / 3 | 1.20 | stacks +0.2 |
| moonshine_run_lard | 33.4 | 2.0 / 3.0 | stacks 52%, reactions 48% | reaction 44% | tick x1.30 | 20 / 56 / 24 | 1.09 | stacks +0.1, reactions -0.0 |
| hot_plate_napalm | 33.3 | 2.0 / 3.0 | exotic's own 88%, stacks 12% | set 14% | tick x1.09 | 0 / 0 / 100 | 1.01 | stacks -0.1 |
| slow_cooker_lard | 33.2 | 2.0 / 3.0 | flashpoint 100% |  | volley x4.29 | 4 / 24 / 73 | 0.56 | flashpoint +2.3 |
| glacier_napalm | 32.7 | 2.5 / 3.0 | flashpoint 100% |  | volley x3.55 | 2 / 32 / 66 | 1.22 | flashpoint +1.3 |
| nutcracker_thermite | 32.7 | 2.0 / 3.0 | set's own 60%, flashpoint 40% |  | volley x3.04 | 0 / 99 / 1 | 1.52 | flashpoint +0.3 |
| slow_cooker_thermite | 32.6 | 2.0 / 3.0 | flashpoint 100% |  | volley x3.72 | 3 / 29 / 68 | 0.88 | flashpoint +2.1 |
| grease_napalm | 32.5 | 2.0 / 3.0 | flashpoint 100% |  | volley x3.77 | 15 / 68 / 17 | 1.12 | flashpoint +0.3 |
| grease_thermite | 32.2 | 2.0 / 3.0 | flashpoint 100% |  | volley x3.77 | 10 / 69 / 21 | 0.94 | flashpoint +0.4 |
| whole_hog_thermite | 31.9 | 2.0 / 3.0 | flashpoint 100% |  | volley x4.81 | 3 / 27 / 70 | 0.83 | flashpoint +1.6 |
| moonshine_run_rad | 31.1 | 2.0 / 3.0 | reactions 52%, stacks 48% | gun only | tick x2.42 | 15 / 57 / 28 | 1.27 | stacks +1.6, reactions +1.5 |
| boiler_room_lard | 31.1 | 2.0 / 3.0 | stacks 100% | gun only | tick x1.00 | 0 / 98 / 1 | 1.95 | stacks +1.1 |
| hellmouth_napalm | 30.9 | 1.5 / 2.5 | stacks 100% | gun only | tick x1.00 | 15 / 46 / 39 | 0.36 | stacks +2.5 |
| test_kitchen_rad | 30.8 | 2.0 / 3.0 | reactions 91%, stacks 9% | exotic 10% | tick x1.29 | 8 / 66 / 27 | 1.23 | stacks -1.1, reactions +2.0 |
| last_call_fryer | 30.7 | 2.0 / 3.0 | stacks 50%, reactions 50% | gun only | tick x1.00 | 13 / 55 / 31 | 1.23 | stacks +2.0, reactions +1.9 |
| boiler_room_hooch | 29.7 | 2.0 / 2.5 | stacks 75%, exotic's own 25% | gun only | tick x1.00 | 1 / 96 / 3 | 0.98 | stacks +0.8, exotic's own -0.5 |
| nutcracker_ion | 29.6 | 2.0 / 2.0 | stacks 74%, set's own 26% | gun only | tick x1.20 | 1 / 96 / 3 | 2.25 | stacks +2.1 |
| meltdown_hooch | 28.8 | 1.5 / 2.5 | flashpoint 96% |  | volley x3.37 | 49 / 15 / 37 | 0.99 | flashpoint +3.1 |
| glacier_thermite | 28.7 | 1.5 / 2.5 | flashpoint 100% |  | volley x4.79 | 2 / 22 / 76 | 0.85 | flashpoint +4.2 |
| tesla_hooch | 28.7 | 1.5 / 2.5 | flashpoint 97% |  | volley x3.50 | 57 / 9 / 34 | 1.09 | flashpoint +2.1 |
| hot_plate_thermite | 28.5 | 2.0 / 2.0 | stacks 100% | set 7% | tick x1.04 | 1 / 94 / 4 | 1.70 | stacks +0.9 |
| tesla_ion | 28.3 | 1.5 / 2.0 | stacks 83%, exotic's own 17% | gear 8% | tick x1.20 | 53 / 9 / 37 | 3.22 | stacks +3.2, exotic's own +1.0 |
| potluck_hooch | 28.1 | 2.0 / 2.0 | reactions 55%, stacks 45% | set 48%, reaction 11% | tick x1.00 | 2 / 26 / 71 | 0.98 | stacks +1.2, reactions +1.7 |
| meltdown_ion | 27.5 | 1.5 / 2.0 | stacks 100% | gun only | tick x1.72 | 45 / 12 / 43 | 2.77 | stacks +3.2 |
| last_call_rad | 26.0 | 1.5 / 2.0 | reactions 54%, stacks 37%, exotic's own 9% | gun only | tick x1.23 | 16 / 35 / 49 | 1.04 | stacks +1.1, exotic's own +0.0, reactions +1.3 |
| oven_mitts_lard | 25.0 | 0.0 / 1.0 | stacks 100% | gun only | tick x1.00 | 7 / 78 / 16 | 0.28 | stacks -0.2 |
| oven_mitts_rad | 24.8 | 0.0 / 1.0 | stacks 100% | gun only | tick x4.15 | 2 / 91 / 7 | 0.81 | stacks +9.7 |
| bandolier_thermite | 22.9 | 0.0 / 1.0 | stacks 50%, reactions 50% | gun only | tick x1.15 | 2 / 88 / 10 | 1.27 | stacks +5.3, reactions +1.0 |

### Caveats

- Two seeds a build: differences under about 1 threat are noise, and so is most of the dial for a single build (it ranges from -1.1 to +9.7). Read the dial across groups of builds.
- The dial does not reach damage that sets a pool directly (a set's own, a part's own, Thermal shock and some exotics' effects), so those channels were not doubled.
- "Left on a dead mutant" (stacks still burning when it dies) is recorded but not used above.
- Damage shares are over a whole run, so they lean toward the last minutes, when mutants are toughest.

### Next

No build was changed. With this in hand the alterations to weaker builds can be drawn up: which channel each should lean on, and whether it needs stacks placed, a multiplier, a better pool match, or a way through its first boss.
