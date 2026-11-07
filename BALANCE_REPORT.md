# Balance report, v0.6 to v0.7.0 (5 November 2026)

**The pass the brief asked for: a ~6 hour career to the top tier of gear, about 2 hours of 22+ farming to an optimized loadout, a similar climb on every map with the build made for it, and every distinct build's optimal loadout within 20% of every other.**

## Summary

| Target | Measured on the shipped numbers | Verdict |
|---|---|---|
| ~6 h average to the top tier of gear (full T4 kit, threat 22 open) | **6.0 h** mean, 5.6 h median (4.2–8.1 h) in the 6 of 8 careers that completed a T4 kit; the other two reached 22 at 4.9 h and 6.8 h and finished with all-Malevolent kits that kept one or two T3 set pieces (a bot limit, section 1) | on target |
| ~2 h of 22+ farming to a ~90%-of-ideal kit (every slot Malevolent) | **2.4 h** mean from first reaching threat 22 (1.9 h median, 1.0–4.3 h); 1.7 h mean after the T4 kit is complete | on target |
| ~8 h in all to that kit | 7.7 h mean, 8.3 h median (5.8–8.6 h) | on target |
| a similar climb on every map, with the build made for it | threat 22 in 3.9–7.5 h on every map; averages: Outskirts 4.4 h, Glow Crater 5.1 h, Sewer Delta 5.8 h, Rust Flats 6.6 h. **v0.6.4:** the Rust Flats lag was Foundry's missing Molten, not the map; with Rust Flats salvage leaning Molten, four of six Thermite careers reached threat 22 in 4.6–6.3 h (Lard: 5.0–5.5 h) | close (section 0b) |
| distinct optimal builds within 20% of each other | 15 builds, one per set; strongest ÷ weakest **×1.24** (was ×1.60 one round earlier and ×13.7 at the start); every build within ±15% of the median, 12 within ±10%. **v0.6.1: ×1.26**, all within ±16% (section 0) | just short of ×1.20; the 0.11-level difference is inside the measurement noise |
| no outlier that makes other builds pointless | the top three (Steeple Marksman ×1.15, Boiler Furnace ×1.14, Bandolier Juggler ×1.12) are 11–15% above the median, the bottom three 7% below | met |

**How it was tested.** About 2,000 lab runs (15 builds × 6–8 seeds over nine tuning rounds, damage calibrations, local searches over lanes, keystones, maps, sets and rules, the 90%-of-ideal check, and the stage ladder under eight candidate curves) and 55 long-play careers of 40–60 runs each (8–11 hours of play each) on eleven rule sets and five versions of the career bot. The method is in **BALANCE_LAB.md** (section 8 covers v0.6). Every number comes from `tools/balance/results/`. The v0.4 report is kept as **BALANCE_REPORT_v04.md**.

## 0d. v0.7.8: sets on every fuel, and exotic parts

v0.7.8 takes the fuel lock off the nine fuel sets and the five fuel affixes (README.md) and moves the old set transformations onto exotic parts. Endgame builds from threat 20, 3 seeds each (`results/builds_w077old.csv` against `builds_w078new.csv`; no exotics worn):

| Build | v0.7.7 | v0.7.8 | Change |
|---|---|---|---|
| Frost Miser | 23.09 | 21.76 | −1.33 (Frost Napalm is now an exotic) |
| Steeple Marksman | 23.52 | 22.98 | −0.54 |
| Arc Lancer | 22.37 | 22.66 | +0.29 |
| Fry Cook | 22.53 | 22.77 | +0.24 |
| Grease Bomber | 23.14 | 23.25 | +0.11 |
| the other ten | | | within ±0.15 |

Power spread (strongest ÷ weakest) ×1.57 → ×1.52.

**Exotics.** The same builds with their fuel's rank III igniter in place of the igniter set piece (the set keeps 5 pieces, so its bonuses stay on; `proposals_v078/exotic_variants*.json`, `results/var_w078exo*.csv`):

| Build + exotic | Without | With | Change |
|---|---|---|---|
| Frost Miser + Frost Napalm | 21.76 | 23.45 | +1.69 |
| Hellmouth Furnace + Smuggler's Hooch | 22.02 | 23.56 | +1.54 |
| Grease Bomber + Grease Bomb | 23.25 | 24.51 | +1.26 |
| Steeple Marksman + Molten Slag | 22.98 | 23.84 | +0.86 |
| Fry Cook + Batter | 22.77 | 22.98 | +0.21 |
| Arc Lancer + Arc Gel | 22.66 | 22.54 | −0.12 |
| Meltdown Sniper + Hot Syrup | 21.96 | 21.98 | +0.02 |
| Grease Bomber, six Lard rank III exotics (no set) | 23.25 | 25.00 | +1.75 |

- Arc Gel, Batter and Hot Syrup give their builds little, because each build's own set already has the same mechanic (Tesla chains, Deep Fryer's Battered, Meltdown's Critical Mass). Where a set and an exotic give the same mechanic, the stronger one counts. For Critical Mass that's the lower stack count, so Hot Syrup's 100 now beats the Meltdown set's 120.
- After the first run those three igniters got +30–40% stack damage. On these builds that's about +9% peak DPS, because their stack damage is already large and the bonus adds to it.
- The Meltdown Sniper is short of fuel (uptime 0.24), so more damage per unit barely moves it.

## 0c. v0.7.0: the cat crew

v0.7.0 adds hired cats that fight for you on timed expeditions (README.md). Nothing in your own runs changed; this section is how a cat's trip is rolled and where its numbers come from.

**How far a kit holds.** A trip isn't simulated: the cat's kit gets a power number and that gives the threat it holds at a destination, which sets the odds and the pace. Peak DPS alone was a poor fit: it says nothing about the shroud, the chassis or a second fuel, and it overrates the fuel line. So the lab played the ladder's stage kits again with one slot at a time put back to its starter part (S1, S3 and S4m, every slot but the filter; 84 runs, `tools/balance/crew_fit.py run`, `results/crew_fit.csv`) to see what each slot is worth in a real fight:

| Slot back to starter | S1 holds | S3 holds | S4m holds |
|---|---|---|---|
| (full kit) | 12.0 | 15.7 | 19.2 |
| chassis (one mount, so one fuel) | 9.8 | 10.8 | 13.7 |
| fuel line | 10.0 | 11.4 | 14.7 |
| nozzle (Lance to the bell) | 10.7 | 14.0 | 17.1 |
| shroud | 11.0 | 13.7 | 17.4 |
| pump | 11.1 | 14.4 | 18.4 |
| igniter | 11.7 | 14.7 | 19.4 |

Losing the second mount (and with it the second fuel) costs the most, 2–5 levels; peak DPS predicted almost nothing there. The kit's power is now **peak DPS × fire time^1.13 × fuel supply^1.87 × fuel mix^1.13 × reach^1.49** (`GameState.kit_factors`):

- **fire time:** seconds of solid fire to overheat against seconds of fire plus cooling back down (the shroud's heat cap and cooling, the fuel's heat);
- **fuel supply:** a minute of every tank's capacity plus its regen against the flow, at most 1 (stills, mounts, tank mods);
- **fuel mix:** the best tank against each of health, shields and armor, against the first tank's own damage (Lard alone ×0.67, Lard + Thermite ×1.03);
- **reach:** the range over 500 px.

It holds the threat where log(toughness) = 0.65 × log(power) − 0.12 (toughness: the destination's growth, without your heat dial, times the difficulty curve). Fitted by least squares on those 21 kits and the 8 ladder kits, it misses by **0.4 threat levels rms, 1.2 at worst** (the S1 kit without its chassis); peak DPS alone missed by 1.7 rms and 5.4 at worst. A bare-pawed cat holds 5.6 on the Outskirts (the starter kit 5.8). `python3 tools/balance/crew_fit.py fit` refits it and prints the shipped model against every kit.

**Odds and pace.** A trip's odds of going cleanly are 1 / (1 + e^(−1.1 × (held − chosen threat))), between 3% and 97%: 50% at the threat it holds, 85% about 1.6 levels under, 90% two under. A cat kills 12 mutants a minute on an even 15-minute trip; 0.75 + 0.125 per level of margin times that (0.5 to 1.5), and a longer trip keeps ×0.85 (1 h), ×0.65 (4 h) or ×0.5 (8 h) of the rate. A trip that goes wrong brings back 20–60% of its kills' loot and the cat rests a quarter of the trip (at least 10 minutes). The outcome and the kill count are rolled from the trip's own seed, so reloading doesn't change them.

**The haul** is rolled per kill like a run's drops (the destination's roster, elites, meat, materials, ingredients, salvage crates, set pieces, keystones and Mutagen past 15, the gear taper), without the heat dial or mutators, plus the coat's knack. Against your own runs: you kill about 60 a minute early and 150–200 later, so one cat on 1-hour trips brings about a sixth of your own pace early and a fifteenth late (at the lower threat it holds with spare parts), and three cats overnight on 8-hour trips about four runs' worth. Hire costs (300, 2,000, 8,000) put the first cat about 30 minutes into a career, the third about 2 hours in (careers_v062). Careers weren't rerun with a crew: the bots don't hire.

## 0b. v0.6.4: the Rust Flats climb

v0.6.4 changes one thing in the game: **parts salvaged on the Rust Flats roll the Molten affix three times as often** (12% of parts → about 30%; drops, elite drops and set pieces; crafting and upgrades don't lean). Map difficulty, every build number and the endgame are unchanged. The career bot also changed (BALANCE_LAB.md section 8), so the career numbers below can't be compared one to one with older careers.

**1. Rust Flats isn't harder for the same gear.** The same T4 kit at each quality, played to death from threat 14 (4 seeds, `results/var_rf_maps.csv`):

| T4 kit | Foundry Furnace, Rust Flats | Grease Bomber, Outskirts | Steeple Marksman, Rust Flats | Hellmouth Furnace, Outskirts |
|---|---|---|---|---|
| Tuned (1 affix) | 18.4 | 18.4 | | |
| Mutated (2 affixes) | 20.5 | 20.2 | 20.5 | 20.7 |
| Malevolent (3 affixes) | 23.0 | 23.1 | 23.5 | 23.1 |

They are level at every stage, and Foundry does better at home than on the Outskirts (Mutated: 20.5 against 18.7). But these are lab kits, and every affix slot carries the build's chosen affixes. For both Rust Flats builds, Molten comes first.

**2. The career bot wore the wrong parts.** Its power estimate can't see lanes or set bonuses, and it liked Fan nozzles and Vent shrouds. One Thermite career wore a T3 Fan nozzle and a T3 Vent shroud for hours over a T4 Malevolent Lance and a T4 Insulated Foundry piece it had grown, so its T4 kit never completed. On a Foundry kit a Fan nozzle costs 1.2 levels at Mutated and 1.0 at Malevolent; a Vent shroud costs nothing measurable (`results/var_rf_lanes.csv`). The bot now follows each strategy's endgame build (BALANCE_LAB.md section 8). With that fixed, Thermite careers still reached threat 22 about 2.6 h after Lard careers:

| Careers, fixed bot, no lean (`results/careers_v064_nolean.csv`) | threat 18 | threat 20 | threat 22 | T4 kit | best |
|---|---|---|---|---|---|
| Lard + Grease (Outskirts), 3 careers | 3.2 h | 4.0 h | **5.0, 5.1, 5.5 h** | 6.2 h | 24–26 |
| Thermite + Foundry (Rust Flats), 3 careers | 3.6 h | 4.7 h | **6.8, 7.9, 8.8 h** | 8.0 h | 22–23 |

**3. Why: Molten.** Molten gives Thermite +20–45% damage against armor (×1.6 at Malevolent), and the Rust Flats' armor grows ×1.28 a level, faster than anything else on any map. The lab's Foundry kit carries Molten on all nine parts. Here is what happens when each build's chosen affixes are swapped for generic ones (Potent, Sticky, Recycling; Malevolent, from threat 16; `results/var_rf_ablate.csv`):

| Build | its own affixes | generic affixes | change |
|---|---|---|---|
| Foundry Furnace (Molten) | 23.0 | 21.1 | **−1.9** |
| Arc Lancer (Ionized) | 23.0 | 23.4 | +0.4 |
| Frost Miser (Boggy) | 23.3 | 23.2 | 0 |
| Grease Bomber (Greasy) | 23.2 | 24.9 | +1.7 |

No other build depends on one affix like that. A climbing kit rolls its affixes at random, about one in ten of them Molten. The careers' own kits, written out and replayed in the lab (`results/kits_v064_replay.csv`, 4 seeds from threat 14), show the gap and what closes it:

| Career kit | Molten parts | Rust Flats | Outskirts |
|---|---|---|---|
| Thermite, when it first reached threat 20 | 2 of 9 | 20.2 | 20.9 |
| the same kit with Molten on every part | 9 of 9 | **21.5** | 20.5 |
| Thermite at the end (all Malevolent) | 4 of 9 | 22.6 | 22.8 |
| the same kit with Molten on every part | 9 of 9 | **23.6** | 22.3 |
| Lard, when it first reached threat 20 | | 17.8 | 20.9 |
| Lard at the end (all Malevolent) | | 20.1 | 23.4 |

So a Thermite kit without Molten does no better at home than on the Outskirts, while the Lard kit, whose generic affixes suit it, is ahead on its own map. With Molten everywhere the Thermite kit gains 1.0–1.3 levels on the Rust Flats and passes the Lard kit.

**4. The fix: Rust Flats salvage leans Molten.** It is a map change, as asked. Build numbers and the 22+ endgame don't change, and since the lab's ideal kits already have Molten everywhere, build parity doesn't move. Molten weighs ×3 in the affix roll for parts found there (drops, elite drops, set pieces); the map panel says "SALVAGE LEANS: MOLTEN x3". A lean changes which affix comes up, never how many dice a drop rolls, so lab runs stay paired. The Thermite careers' kits went from 2 of 9 Molten parts at threat 20 to 4–5 of 9 (`results/kits_v064/`). Here are six Thermite careers with the lean (`results/careers_v064_lean.csv`; a machine restart cut two of them at 39 runs):

| Thermite + Foundry careers | threat 22 | T4 kit | best |
|---|---|---|---|
| no lean (3) | 6.8, 7.9, 8.8 h | 7.4–8.9 h | 22–23 |
| Molten lean ×3 (6) | **4.6, 5.2, 5.8, 6.3 h**; two not yet at 7.1 h and 9.5 h | 5.4–8.4 h | 21–24 |
| Lard + Grease, for reference (3) | 5.0, 5.1, 5.5 h | 5.3–7.6 h | 24–26 |

Four of the six lean careers reached threat 22 sooner than any career without it, three of them within Lard's range. The two that didn't stalled at threat 21 with one or two slots still Tuned or Mutated, because before threat 22 the bot spends on the Smokehouse before raising part quality. That happens on every map; Lard's careers just had enough power without it. One career is good to about ±1.5 h, so read this as "most of the gap closed", not as a measured zero.

**Side findings, not acted on (build tuning is on hold):**
- **Grease Bomber's lab kit understates it.** Sticky beats its chosen Greasy by about 1.7 levels, so with its best affixes Grease sits well outside the parity band in section 2. Arc Lancer gains 0.4 the same way.
- **Behaviors aren't in the lab kits.** Five behaviors (two Spreading, Volatile, Chilling, Toxic) add about 2 levels to Foundry, Arc Lancer, Frost Miser and Steeple, and 1.0 to Grease (`results/var_rf_behaviors.csv`). Real Malevolent kits carry 4–7.
- **The clock moved with the bot.** With the build-following bot, Lard careers reached threat 22 at 5.0–5.5 h (v0.6.2's: 3.7 and 4.7 h). Only one Ion and one Napalm career ran (7.5 h and 4.0 h), so the ~6 h career target needs a full re-measure before anyone trusts it again.

**The v0.6.2 careers, checked.** v0.6.2's eight careers reached threat 22 later than v0.6's (mean 6.2 h against 5.5 h). The suspect was the quality-upgrade fix, because the bot upgrades a lot: an upgrade now rolls a proper affix at the new quality instead of a Malevolent-strength one. Eight careers with the old upgrade put back (`results/careers_v062_oldupg.csv`, v0.6.2's bot) reached threat 22 at a mean 5.5 h. But they reached threat 18 and 20 later than both v0.6 and v0.6.2 (threat 20: 4.8 h against 3.6 and 4.1). Single careers move by 2–3 hours from one version to the next (Napalm #2: 4.0, 6.5 and 7.1 h), so eight careers can't resolve a half-hour change. The fix stays.

## 0a. v0.6.2: bug fixes, balance unchanged

v0.6.2 changes no tuning number; it is a bug-fix build (README). Two fixes touch what the lab measures: mutant speed jitter now has its own seeded generator, and Burning Man rolls on the pig's own. Lab runs on a seed therefore meet a slightly different horde than in v0.6.1. Every build was rerun on 16 seeds (601–616, start threat 16), and so was v0.6.1 on the same seeds (`results/builds_v062.csv` and `builds_v062x.csv`; v0.6.1's code on the same seeds is `builds_v061.csv` and `builds_v061x.csv`; Fry Cook's extra seeds are `builds_fry61.csv` and `builds_fry62.csv`):

| | v0.6.1 (16 seeds) | v0.6.2 (16 seeds) |
|---|---|---|
| strongest ÷ weakest | ×1.28 (Steeple Marksman 1.18 / Slow Cooker 0.93) | ×1.39 (Steeple Marksman 1.21 / Fry Cook 0.87) |
| within ±10% of the median | 12 of 15 | 11 of 15 |
| within ±16% of the median | 14 of 15 | 14 of 15 |
| mean threat reached | 23.06 | 23.03 |

Per-build changes average −0.03 threat levels (sd 0.10). Fourteen builds moved less than 0.13 levels. Fry Cook moved −0.32 (2.3 standard errors), so it ran 16 more seeds (617–632) in both versions: 22.63 in v0.6.1 against 22.64 in v0.6.2, or −0.16 ± 0.11 over all 32. That is seed noise, not a change. The spread itself is noisy at the extremes: a single run moves by up to ±1.4 levels when only the horde's jitter changes, so ×1.28 against ×1.39 is the same balance measured twice.

**Malevolent drop gates, reviewed and kept.** Salvage turns Infested-grade past threat 21 (decimal), as the map says. Elites drop loot 2 levels up, so theirs turns Infested past threat 19. Farm runs in the v0.6 careers end around threat 22–23 (median 22.8), so most of their Malevolent drops come from the 20–22 stretch. A probe of expected Malevolent drops per kill along a run (workbench 4 and 8) showed what a strict "level 22" gate would do: a farm run ending at threat 23 would get about 40% of v0.6.1's Malevolent drops, and one ending at 25 about 70%. The 2-hour farm was tuned with the current gates, so they stay. Keystones, which ignored the cap, now stay at Mutated or below until level 22; they are about one an hour, so this doesn't move the farm.

## 0. v0.6.1: Rust Flats health ×1.12

v0.6.1 changes one number: Rust Flats health grows **×1.12 a level** (v0.6: ×1.13; armor stays ×1.28). Section 6 of the v0.6 report proposed it to lift Foundry Furnace, the weakest endgame build, and to speed up the Rust Flats climb. Everything below section 0 is the v0.6 report.

**Parity.** Only the two Rust Flats builds were rerun (8 seeds; every other build's runs are unchanged by the change, so they keep their exact v0.6 numbers; `results/builds_v061.csv`):

Calibration: 2.42 threat levels per doubling of damage at this depth (x1.2 damage = 0.64 levels).

| Build | Archetype | Set | Map | Fuels | Threat | vs median | Power | v0.6 | Cooling | Uptime |
|---|---|---|---|---|---|---|---|---|---|---|
| Steeple Marksman | Lancer | steeple | Rust Flats | thermite + lard | 23.6 | +0.51 ± 0.10 | x1.16 | 1.15 | 0.24 | 0.67 |
| Boiler Furnace | Furnace | boiler_room | Outskirts | hooch + lard | 23.5 | +0.41 ± 0.09 | x1.12 | 1.14 | 0.60 | 0.33 |
| Bandolier Juggler | Juggler | bandolier | Outskirts | thermite + lard + ion + napalm | 23.4 | +0.35 ± 0.07 | x1.10 | 1.12 | 0.28 | 0.35 |
| Meltdown Sniper | Lancer | meltdown | Glow Crater | rad + ion | 23.2 | +0.14 ± 0.06 | x1.04 | 1.05 | 0.52 | 0.34 |
| Pit Boss Ring | Brawler | pit_boss | Outskirts | lard + thermite + ion | 23.2 | +0.10 ± 0.07 | x1.03 | 1.04 | 0.09 | 0.70 |
| Frost Miser | Miser | glacier | Sewer Delta | napalm + lard | 23.1 | +0.06 ± 0.16 | x1.02 | 1.03 | 0.00 | 0.68 |
| Foundry Furnace | Furnace | foundry | Rust Flats | thermite + lard | 23.0 | -0.07 ± 0.14 | x0.98 | 0.93 | 0.52 | 0.36 |
| Grease Bomber | Brawler | grease | Outskirts | lard + hooch | 22.9 | -0.13 ± 0.15 | x0.96 | 0.98 | 0.01 | 0.54 |
| Moonshine Juggler | Juggler | moonshine_run | Outskirts | hooch + lard + thermite | 22.9 | -0.13 ± 0.21 | x0.96 | 0.97 | 0.85 | 0.11 |
| Hellmouth Furnace | Furnace | hellmouth | Outskirts | hooch + thermite | 22.9 | -0.17 ± 0.15 | x0.95 | 0.96 | 0.44 | 0.32 |
| Arc Lancer | Lancer | tesla | Glow Crater | ion + lard | 22.9 | -0.19 ± 0.07 | x0.95 | 0.96 | 0.19 | 0.71 |
| Cocktail Juggler | Juggler | cocktail_hour | Glow Crater | ion + lard + thermite | 22.9 | -0.20 ± 0.10 | x0.95 | 0.96 | 0.42 | 0.47 |
| Thrift Miser | Miser | thrift_shop | Outskirts | lard | 22.8 | -0.23 ± 0.08 | x0.94 | 0.95 | 0.12 | 0.84 |
| Fry Cook | Brawler | deep_fryer | Sewer Delta | fryer + lard | 22.8 | -0.28 ± 0.06 | x0.92 | 0.93 | 0.01 | 0.45 |
| Slow Cooker | Miser | slow_cooker | Sewer Delta | napalm + lard | 22.8 | -0.29 ± 0.09 | x0.92 | 0.93 | 0.05 | 0.58 |

Spread: strongest / weakest = **x1.26** (spec x1.20). Within +-10% of the median: 12 of 15.

- Foundry Furnace went from ×0.93 to **×0.98**, as predicted.
- Steeple Marksman edged up too (×1.15 → ×1.16), and the median moved with them. The spread is now **×1.26** (v0.6: ×1.24): Steeple Marksman is the single outlier above ×1.12, and Slow Cooker and Fry Cook (×0.92) are the weakest.

**The Rust Flats climb.** Six Thermite + Foundry careers on Rust Flats, three seeds at each setting, with the same bot (`results/careers_v061_thermite_rf.csv`, `careers_v061_thermite_ctl.csv`):

Health ×1.12 (v0.6.1):

| Career | t6 | t12 | t18 | t22 | T4 kit | top tier | 75% | optimized | farm | from 22 | best |
|---|---|---|---|---|---|---|---|---|---|---|---|
| thermite_foundry#1 | 0.7 | 2.0 | 2.5 | 5.6 | - | - | - | - | - | - | 23 |
| thermite_foundry#2 | 1.1 | 1.6 | 2.6 | 6.2 | - | - | - | - | - | - | 22 |
| thermite_foundry#3 | 1.1 | 1.4 | 3.0 | 5.3 | - | - | - | - | - | - | 23 |
| **median** | **1.1** | **1.6** | **2.6** | **5.6** | **-** | **-** | **-** | **-** | **-** | **-** | **23.0** |
| **mean** | **1.0** | **1.7** | **2.7** | **5.7** | **-** | **-** | **-** | **-** | **-** | **-** | **22.7** |

Health ×1.13 (v0.6 numbers):

| Career | t6 | t12 | t18 | t22 | T4 kit | top tier | 75% | optimized | farm | from 22 | best |
|---|---|---|---|---|---|---|---|---|---|---|---|
| thermite_foundry#1 | 0.7 | 1.3 | 2.3 | 4.4 | 9.2 | 9.2 | 9.2 | 9.4 | 0.3 | 5.1 | 24 |
| thermite_foundry#2 | 0.8 | 2.1 | 3.9 | 6.7 | 5.5 | 7.2 | - | - | - | - | 23 |
| thermite_foundry#3 | 1.1 | 1.4 | 2.5 | 5.7 | - | - | - | - | - | - | 23 |
| **median** | **0.8** | **1.4** | **2.5** | **5.7** | **7.3** | **8.2** | **9.2** | **9.4** | **0.3** | **5.1** | **23.0** |
| **mean** | **0.9** | **1.6** | **2.9** | **5.6** | **7.3** | **8.2** | **9.2** | **9.4** | **0.3** | **5.1** | **23.3** |

- **Threat 22 came at 5.7 h on average at ×1.12 and 5.6 h at ×1.13**: no measurable difference on three seeds (one career is good to about ±1.5 h). The change matters in the endgame, not on the climb.
- Both settings reached threat 22 about an hour sooner than v0.6's Thermite careers (6.6 h). That is the career bot, not the map: v0.6.1's bot re-forges a set piece into a lane it actually knows (a re-forge needs the lane's blueprint), where v0.6's waited for a Rack blueprint it never learned. Even so, four of these six careers ended with one to three T3 set pieces in an otherwise all-Malevolent kit, so their "top tier" column stays empty. Every one of the six assembled an all-Malevolent kit.
- Earlier v0.6.1 careers on the older bot (Thermite and Napalm, two seeds each; `results/career_trials_v06/v061_oldbot_thermite_napalm.csv`) show the same chaos: the Napalm careers matched v0.6, while both Thermite careers stalled at threat 19–21 behind stuck set pieces.

**What's left:** Steeple Marksman (×1.16) is now the one build above ×1.12. Its lead is the Lancer kit with Thermite on Rust Flats (on the Outskirts it sits at the median), so a fix that doesn't drag Foundry back down needs a Steeple-only lever, such as a smaller Lance bonus on Steeple pieces or a weaker Deadeye.

## How to read the numbers

- **Play hours** are hours at the controls: runs plus four minutes in the Smokehouse between them. The bots also take a 10-hour break every 15 runs (the counter keeps selling, cats queue up), but breaks don't count.
- **Top tier** = a full T4 kit (all seven gun slots and every mounted tank's mod) and threat 22 reached, which opens the Infested levels. **Optimized** = top tier and every slot Malevolent; section 5 shows that kit is 81–91% of an ideal one (every slot Malevolent with the best affix rolls), the "90% of ideal" loadout the brief asks for. **Farm** = optimized minus top tier; **from 22** = optimized minus the first threat-22 run, the farm phase as the brief puts it (a career that raises quality on the way up does part of the work before its T4 kit is complete).
- **A build's power** is read from the threat it reaches, played to death from threat 16 on its home map. Past threat 22 every level adds a mutator, so the endgame is steep: **2.42 levels per doubling of damage**, measured by giving one build ×0.83, ×1.2 and ×1.44 damage (`results/calib_final.csv`). A 20% power gap is 0.64 levels, ±10% about ±0.33.
- **Paired seeds.** Every build meets the same horde and the same mutators on a seed (v0.6 gives spawns and mutators their own generators), so gaps are measured seed by seed against that seed's median. Runs are deterministic: a build whose content didn't change keeps its exact numbers, so a tuning round only reruns the builds it touched.

## 1. The career clock

Eight careers on the shipped numbers, two seeds for each map's strategy (each fights at home with its map's fuel and set: Lard + Grease Fire on the Outskirts, Thermite + Foundry Rig on Rust Flats, Ion Gel + Tesla Coilworks on Glow Crater, Napalm + Glacier Works on Sewer Delta), from a fresh save (`results/careers_v06.csv`). The last row is two careers on v0.5's numbers, played by the bot as it was at the start of the pass:

| Career | t6 | t12 | t18 | t22 | T4 kit | top tier | 75% | optimized | farm | from 22 | best |
|---|---|---|---|---|---|---|---|---|---|---|---|
| ion_tesla#1 | 0.4 | 1.5 | 3.2 | 5.1 | 6.1 | 6.1 | 6.6 | 6.6 | 0.5 | 1.5 | 24 |
| ion_tesla#2 | 0.6 | 1.0 | 3.1 | 5.1 | 5.1 | 5.1 | 8.4 | 8.6 | 3.5 | 3.5 | 24 |
| lard_grease#1 | 0.4 | 1.2 | 2.8 | 4.9 | - | - | - | - | - | - | 25 |
| lard_grease#2 | 0.6 | 1.0 | 2.9 | 3.9 | 4.2 | 4.2 | 7.7 | 8.2 | 4.0 | 4.3 | 24 |
| napalm_glacier#1 | 0.7 | 1.5 | 2.5 | 7.5 | 3.8 | 7.5 | 8.3 | 8.5 | 1.0 | 1.0 | 24 |
| napalm_glacier#2 | 0.6 | 1.6 | 2.2 | 4.0 | 5.0 | 5.0 | 5.8 | 5.8 | 0.8 | 1.8 | 25 |
| thermite_foundry#1 | 0.7 | 1.3 | 1.7 | 6.8 | - | - | - | - | - | - | 23 |
| thermite_foundry#2 | 0.6 | 1.3 | 3.1 | 6.3 | 8.1 | 8.1 | 8.1 | 8.4 | 0.2 | 2.1 | 24 |
| **median** | **0.6** | **1.3** | **2.9** | **5.1** | **5.1** | **5.6** | **7.9** | **8.3** | **0.9** | **1.9** | **24.0** |
| **mean** | **0.5** | **1.3** | **2.7** | **5.4** | **5.4** | **6.0** | **7.5** | **7.7** | **1.7** | **2.4** | **24.1** |
| v0.5 numbers (median) | 0.1 | 0.6 | 1.0 | 1.2 | 1.8 | 1.8 | 2.8 | 3.3 | 1.4 | 2.1 | 26.0 |

- **The top tier came at 4.2–8.1 hours (mean 6.0 h)** in six careers. Two (Lard seed 1, Thermite seed 1) never had all nine slots at T4: each kept one or two T3 set pieces (a Grease Fire chassis and shroud; a Foundry nozzle and a T2 shroud) next to an otherwise all-Malevolent T4 kit, because the pieces they had rolled the wrong lane and the bot never learned the lane they had to be re-forged into. A player scraps one part of that lane and re-forges, so this is the bot's limit, not the game's. Those two reached threat 22 at 4.9 h and 6.8 h.
- **The farm.** Malevolent parts only drop in Infested runs, so it starts at threat 22. From there to an all-Malevolent T4 kit took 1.0–4.3 hours (mean 2.4 h, median 1.9 h). It runs mostly on quality upgrades (◆19,300 for the Mutated → Malevolent step on a T4 lane part): a run that reaches 22 brings home about 29 T4 parts, 11 of them Mutated or better and 1.2 Malevolent (1.8 from threat 24), and a drop only helps if it lands in a slot and lane the build wears.
- **The steps are even early and long at the end:** threat 6 at ~0.5 h, 12 at ~1.3 h, 18 at ~2.7 h, then 2.7 hours on average from 18 to 22, where T4 gear (open from 16) has to be crafted, raised and fitted to the set.
- **Seed noise is large.** The same strategy on two seeds reached threat 22 at 4.0 h and 7.5 h (Napalm). A single career is good to about ±1.5 h, so eight careers put the averages within about ±0.5 h.
- **Three more strategies on the same numbers** (`results/careers_v06_extra.csv`):

| Career | t6 | t12 | t18 | t22 | T4 kit | top tier | 75% | optimized | farm | from 22 | best |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hooch_hellmouth#1 | 0.4 | 1.4 | 2.7 | 6.6 | 5.9 | 6.6 | 7.1 | 7.6 | 1.0 | 1.0 | 23 |
| min_maxer#1 | 0.6 | 1.7 | 2.6 | 5.4 | 5.7 | 5.7 | - | - | - | - | 27 |
| three_tanks#1 | 1.0 | 2.4 | 4.1 | - | 8.3 | - | - | - | - | - | 20 |
| **median** | **0.6** | **1.7** | **2.7** | **6.0** | **5.9** | **6.1** | **7.1** | **7.6** | **1.0** | **1.0** | **23.0** |
| **mean** | **0.7** | **1.8** | **3.1** | **6.0** | **6.6** | **6.1** | **7.1** | **7.6** | **1.0** | **1.0** | **23.3** |

  Hooch + Hellmouth on the Outskirts reached the top tier at 6.6 h and an optimized kit at 7.6 h. The min-maxer (whatever its power estimate likes, three tanks allowed) reached the top tier at 5.7 h and went deepest (threat 27) without finishing an all-Malevolent kit. The five-fuel, three-tank juggler never reached 22 (best 20): each mounted tank past the first costs flow and heat, by design, and a plain three-tank kit has no set to make up for it (Bandolier is that set).

**What made the clock run 3–4 times slower than v0.5** (each step was measured with careers; trials in `results/career_trials_v06/`):

1. **A difficulty curve.** On v0.5 numbers the gear ladder was flat against the threat ladder: a T1 kit with two tanks and level-3 stills reached threat **22.6**, a T4 kit 30.5, an ideal kit 34.7 (the stage ladder, `results/ladder_r012.csv`). Careers were limited only by how fast the bot could push, two levels a run. Now every mutant pool toughens **×1.19 a level up to threat 11** and **×1.10 a level after**, on top of each map's growth, and spawns reach full speed by threat ~12 (`SPAWN_INTERVAL_DECAY` 0.90 → 0.83). The same T1 kit now holds threat ~12, T3 ~17, T4 ~21, an ideal T4 kit ~27 (`results/ladder_k123.csv`, curve K1).
2. **Tiers follow the curve:** T2 at best threat 6, T3 at 12, T4 at 16 (was 3, 6 and 9), for crafting and salvage alike.
3. **Infested from threat 22** (was 26), and **Malevolent salvage only there**. Before 22, salvage and set pieces top out at Mutated (`PRE_INFESTED_MAX_QUALITY`); the Workbench and quality upgrades can still make Malevolent, at a price.
4. **Drops thin out from threat 6** (×0.88 a level; v0.4 tapered from 18 at ×0.75). A mid-game run used to bring home 50–200 parts.
5. **The heat dial was the old wall.** The v0.5 career bot turned the destination heat dial up from best threat 12, so every career after ~4 hours fought pools growing ×1.29 a level instead of ×1.17. That made a wall at threat ~21 that no gear could move, and it is why v0.4's careers stalled at 25–27. The bot now leaves the dial at 0 while it climbs.
6. **The farm got its own price.** Two hours of farming needs the Mutated → Malevolent step to be affordable on 22+ income: it now costs ×0.4 (`MAL_UPGRADE_MULT`; ◆19,300 instead of ◆48,200 on a T4 lane part), and Infested salvage gains +2 quality levels per Infested level (`INFESTED_QUALITY_PER_LEVEL`), so more of it lands Malevolent. At the full price, the Lard career run before this change had 7 of 9 slots Malevolent 3.6 hours after reaching 22, with no full T4 kit (`results/career_trials_v06/prebotfix_careers.csv`).

The rest of the economy (meat prices, still and device costs) was left alone: once the curve gated progress it produced the right pace.

**The career bot changed the measurements more than any rule did** (BALANCE_LAB.md section 8 lists every fix). The last two fixes of the pass mattered most: the bot never re-forged a set piece that rolled the wrong lane and never raised a new T4 part's quality before wearing it, so every career kept one or two T2/T3 slots for hours and "T4 kit" measured the bot, not the game. Fixing that brought threat 22 one to three hours sooner in three careers out of four (`career_trials_v06/botfix1_careers.csv`, `growfix_partial.csv`).

## 2. The builds

Fifteen builds, one per set, cover all five archetypes, all seven fuels, all four maps and all eight keystones. Each is the build's optimal loadout as far as the local searches went (section 2.3): every part T4 Malevolent, three affixes at 90% of their range, the same stills (8/8, attachments level 3) and armor for all. They are distinct strategies, not one build in fifteen colours: close-range brawlers, long-range lancers, heat-riding furnaces, frugal single-fuel misers and tank-swapping jugglers.

### 2.1 The roster

| Build | Archetype | Map | Fuels | Set | Line / Nozzle / Chassis / Pump / Igniter / Filter / Shroud (* = set piece on that lane) | Tank mods | Keystone | Affixes on every part |
|---|---|---|---|---|---|---|---|---|
| Grease Bomber | Brawler | Outskirts | Rendered Lard + Rocket Hooch | Grease Fire | **Blood Line** / Bloom* / Rack* / Booster / Flash / Distiller* / Vent Cowl* | Jerrycan | Blood Line | Greasy, Potent, Recycling |
| Fry Cook | Brawler | Sewer Delta | Fryer Oil + Rendered Lard | Deep Fryer | Gusher / Bloom* / Rack / **Afterburner** / Flash* / Distiller* / Vent Cowl* | Jerrycan | Afterburner | Potent, Sticky, Recycling |
| Pit Boss Ring | Brawler | Outskirts | Rendered Lard + Thermite Slurry + Ion Gel | Pit Boss | Gusher* / **Backdraft Ring** / Rack* / Booster* / Flash / Distiller / Vent Cowl* | Jerrycan | Backdraft Ring | Potent, Sticky, Recycling |
| Arc Lancer | Lancer | Glow Crater | Ion Gel + Rendered Lard | Tesla Coilworks | Capillary* / Lance / Rack / Accumulator* / Stoker* / Distiller* / **Fever Grip** | Primer Cell | Fever Grip | Ionized, Potent, Recycling |
| Meltdown Sniper | Lancer | Glow Crater | Rad Syrup + Ion Gel | Meltdown | Capillary / Lance* / **Gatling Drum** / Accumulator* / Stoker* / Distiller* / Heatsink | Primer Cell | Gatling Drum | Potent, Sticky, Recycling |
| Steeple Marksman | Lancer | Rust Flats | Thermite Slurry + Rendered Lard | Steeple Works | Capillary / Lance* / Rack* / Accumulator* / Stoker* / Distiller / **Fever Grip** | Primer Cell | Fever Grip | Molten, Potent, Recycling |
| Foundry Furnace | Furnace | Rust Flats | Thermite Slurry + Rendered Lard | Foundry Rig | Spool-Up Coil / Lance* / Rack* / Booster* / Smoulder / **Double Distill** / Insulated* | Jerrycan | Double Distill | Molten, Potent, Recycling |
| Hellmouth Furnace | Furnace | Outskirts | Rocket Hooch + Thermite Slurry | Hellmouth | Spool-Up Coil* / Fan* / Rack / **Afterburner** / Smoulder* / Distiller / Insulated* | Jerrycan | Afterburner | Potent, Sticky, Recycling |
| Boiler Furnace | Furnace | Outskirts | Rocket Hooch + Rendered Lard | Boiler Room | Spool-Up Coil* / Lance / Rack / Booster* / **Flashpoint** / Distiller* / Insulated* | Jerrycan | Flashpoint | Potent, Pressurized, Recycling |
| Frost Miser | Miser | Sewer Delta | Swamp Napalm + Rendered Lard | Glacier Works | Capillary* / Fan* / Rack / Siphon / Smoulder* / Coarse Mesh* / Heatsink | Drip Bottle | none | Boggy, Potent, Recycling |
| Thrift Miser | Miser | Outskirts | Rendered Lard | Thrift Shop | Capillary* / Fan / Saddle Tank* / Siphon / Smoulder* / Coarse Mesh* / **Fever Grip** | Drip Bottle | Fever Grip | Greasy, Potent, Recycling |
| Slow Cooker | Miser | Sewer Delta | Swamp Napalm + Rendered Lard | Slow Cooker | Capillary* / Fan / Rack / Siphon* / Smoulder* / **Double Distill** / Heatsink* | Drip Bottle | Double Distill | Potent, Sticky, Recycling |
| Moonshine Juggler | Juggler | Outskirts | Rocket Hooch + Rendered Lard + Thermite Slurry | Moonshine Run | Gusher* / Fan* / **Gatling Drum** / Accumulator* / Flash / Catalyst* / Heatsink | Drip Bottle | Gatling Drum | Potent, Sticky, Recycling |
| Bandolier Juggler | Juggler | Rust Flats | Thermite Slurry + Rendered Lard + Ion Gel + Swamp Napalm | Bandolier | Gusher* / Fan / Rack* / Accumulator / Flash* / Catalyst / Heatsink* | Shoggoth Bladder + Drip Bottle | Shoggoth Bladder | Potent, Sticky, Recycling |
| Cocktail Juggler | Juggler | Glow Crater | Ion Gel + Rendered Lard + Thermite Slurry | Cocktail Hour | **Blood Line** / Fan* / Carousel* / Accumulator* / Flash / Catalyst* / Heatsink | Primer Cell | Blood Line | Potent, Sticky, Recycling |

Lanes on set pieces are the lane the build wants; set pieces roll a random lane when they drop, and **Re-forge** sets it.

### 2.2 Parity on the shipped numbers

Eight seeds per build (`results/builds_v06_final.csv`); "Round F" is each build's power one round earlier (`results/builds_shipped.csv`).

Calibration: 2.42 threat levels per doubling of damage at this depth (x1.2 damage = 0.64 levels).

| Build | Archetype | Set | Map | Fuels | Threat | vs median | Power | Round F | Cooling | Uptime |
|---|---|---|---|---|---|---|---|---|---|---|
| Steeple Marksman | Lancer | steeple | Rust Flats | thermite + lard | 23.5 | +0.49 ± 0.10 | x1.15 | 1.34 | 0.24 | 0.68 |
| Boiler Furnace | Furnace | boiler_room | Outskirts | hooch + lard | 23.5 | +0.44 ± 0.09 | x1.14 | 1.28 | 0.60 | 0.33 |
| Bandolier Juggler | Juggler | bandolier | Outskirts | thermite + lard + ion + napalm | 23.4 | +0.39 ± 0.08 | x1.12 | 1.11 | 0.28 | 0.35 |
| Meltdown Sniper | Lancer | meltdown | Glow Crater | rad + ion | 23.2 | +0.17 ± 0.06 | x1.05 | 1.14 | 0.52 | 0.34 |
| Pit Boss Ring | Brawler | pit_boss | Outskirts | lard + thermite + ion | 23.2 | +0.14 ± 0.07 | x1.04 | 1.06 | 0.09 | 0.70 |
| Frost Miser | Miser | glacier | Sewer Delta | napalm + lard | 23.1 | +0.10 ± 0.15 | x1.03 | 1.04 | 0.00 | 0.68 |
| Grease Bomber | Brawler | grease | Outskirts | lard + hooch | 22.9 | -0.09 ± 0.15 | x0.98 | 0.89 | 0.01 | 0.54 |
| Moonshine Juggler | Juggler | moonshine_run | Outskirts | hooch + lard + thermite | 22.9 | -0.09 ± 0.21 | x0.97 | 0.99 | 0.85 | 0.11 |
| Hellmouth Furnace | Furnace | hellmouth | Outskirts | hooch + thermite | 22.9 | -0.14 ± 0.16 | x0.96 | 0.95 | 0.44 | 0.32 |
| Arc Lancer | Lancer | tesla | Glow Crater | ion + lard | 22.9 | -0.15 ± 0.08 | x0.96 | 0.90 | 0.19 | 0.71 |
| Cocktail Juggler | Juggler | cocktail_hour | Glow Crater | ion + lard + thermite | 22.9 | -0.16 ± 0.10 | x0.96 | 0.88 | 0.42 | 0.47 |
| Thrift Miser | Miser | thrift_shop | Outskirts | lard | 22.8 | -0.20 ± 0.09 | x0.95 | 0.87 | 0.12 | 0.84 |
| Fry Cook | Brawler | deep_fryer | Sewer Delta | fryer + lard | 22.8 | -0.24 ± 0.06 | x0.93 | 0.84 | 0.01 | 0.45 |
| Slow Cooker | Miser | slow_cooker | Sewer Delta | napalm + lard | 22.8 | -0.25 ± 0.09 | x0.93 | 0.94 | 0.05 | 0.58 |
| Foundry Furnace | Furnace | foundry | Rust Flats | thermite + lard | 22.8 | -0.26 ± 0.08 | x0.93 | 1.04 | 0.53 | 0.36 |

Spread: strongest / weakest = **x1.24** (spec x1.20). Within +-10% of the median: 12 of 15.

- **Spread ×1.24** strongest to weakest (the brief asks ×1.20); every build is within ±15% of the median and 12 of 15 within ±10%. The paired standard errors are ±0.05–0.2 levels (±2–6%), so the true spread is about ×1.18–1.30.
- The three on top are there for different reasons, which is why no single number fixed them: Steeple Marksman for Rust Flats (on the Outskirts it sits at the median), Boiler Furnace for the Pressure Cooker, Bandolier Juggler for four fuels on the mixed Outskirts.
- The builds play differently, not just look different: brawlers fight inside 280 px (Bloom, the Backdraft Ring), lancers at 600+ px, furnaces ride 80–100% heat and spend 44–60% of the time cooling, misers fire 58–84% of the time on one or two fuels, jugglers swap tanks every few seconds.

### 2.3 How it got there

| Round | What changed | Gaps to the median (levels) | Within ±10% |
|---|---|---|---|
| v0.5 content, old curve (1 seed) | — | threats 28.2 to 43.2 | — |
| v0.5 content, new curve | the K1 curve, Infested from 22 | −6.2 to +6.6 (×13.7) | 2 of 15 |
| A | map growth (Glow Crater, Sewer Delta), Insulated, Bloom, Backdraft Ring, Rad Syrup, 10 sets | −2.1 to +5.2 | 4 of 15 |
| B | Lance ×1.10, more set changes (on an easier curve that was later dropped) | −2.6 to +5.6 | 0 of 15 |
| C | the final curve, Stoker, Tesla, Steeple, Glacier, Deep Fryer, Cocktail Hour | −1.6 to +2.6 | 1 of 15 |
| D | Lance ×1.04, Fever Grip, Stoker cap, Rad Syrup, Foundry, Boiler Room, weak sets up | −0.9 to +1.8 | 5 of 15 |
| E | Rust Flats growth, Backdraft Ring 390 px, Glacier, Boiler Room, Bandolier, Thrift Shop, Slow Cooker, Cocktail Hour, Hellmouth | −1.2 to +1.2 | 7 of 15 |
| F | Thermite Slurry ×1.0, Steeple 2-piece, Meltdown 4-piece, Rad Syrup, Bandolier, Cocktail Hour | −0.62 to +1.02 (×1.60) | 6 of 15 |
| **G (shipped)** | Rust Flats armor ×1.28, Pressure Cooker once per 45 s, Critical Mass at 120 stacks, Battered up to +60%, Leftovers +140%, Molotov Mix +120%, Grease Fire +85%, Arc Gel chains to 2 | **−0.26 to +0.49 (×1.24)** | **12 of 15** |

What the local searches found (`results/var_r1.csv`, `var_r2.csv`, `var_stk.csv`, `var_P1.csv` to `var_P5.csv`):

- **Insulated was a trap.** Hellmouth Furnace on a Heatsink instead went from threat 19.1 to 26.7; the bot spent half its time cooling. Insulated now gives heat cap ×1.6 with cooling ×0.9 and a 1 s delay (was ×1.5, ×0.7 and 1.5 s): +2.5 levels on Hellmouth, neutral on Foundry and Boiler Room.
- **Heat builds were never played as intended.** The lab bot stopped at 79% heat, so Afterburner (80%+), Fever Grip and the Pressure Cooker barely worked. With heat riding, Hellmouth gained 3 levels and Boiler Room 1.8.
- **Reach is still king**, and it showed as every Lance build sitting on top. Lance now gives range ×1.04 (was ×1.15) and Bloom +220% within 280 px (was +150% within 260).
- **Stoker** gave Meltdown 1.8 levels on its own; it now adds +0.8% per stack past 10, up to +20% (was +2%, up to +60%).
- **Steeple Marksman's lead was the map, not the set.** The same build on the Outskirts sat at the median (−0.02); every Steeple bonus together was worth about 0.2 levels. Rust Flats armor ×1.28 (was ×1.26) took 0.4 levels off it and 0.35 off Foundry Furnace, the other Rust Flats build. Going further (×1.30) would have sunk Foundry (−0.9).
- **Boiler Furnace's lead was the Pressure Cooker** (without it −1.4 levels), but not its flow, its length or its vent: the bot opens it whenever it is ready, so only the cooldown bites, and only past ~30 s. Once per 45 s took 0.3–0.4 levels off.
- **Some bonuses do nothing in some builds.** The strongest close-range bonus wins, so the Deep Fryer 3-piece (+40% within 220 px) adds nothing on a Bloom nozzle (+220% within 280 px); Fry Cook was lifted through its 4-piece instead. Thrift Miser barely responds to more damage (it is fuel-bound): +78% → +140% Lard damage bought only 0.25 levels.
- **Keystones are situational, by design.** Shoggoth Bladder cost Frost Miser 1.5 levels (so Frost Miser runs without a keystone), Gatling Drum gave Meltdown 2 levels, Double Distill helped Slow Cooker, Blood Line and Flashpoint were neutral.

## 3. Maps

Each map's own builds measured on the Outskirts instead (`results/var_r2.csv`, before the changes):

| Map | Its builds at home vs on the Outskirts | Change |
|---|---|---|
| Glow Crater | +1.8 to +4.2 levels (Ion Gel shrugs off the shields; health grew only ×1.12) | health ×1.12 → ×1.18 |
| Sewer Delta | −2.1 to −2.8 levels (meat-heavy mutants grew ×1.24) | health ×1.24 → ×1.20 |
| Rust Flats | +3.3 for Foundry, −1.5 to −1.9 for the others; later +1.0 for Steeple Marksman | armor ×1.24 → ×1.28, health ×1.12 → ×1.13 (v0.6.1: back to ×1.12), Thermite Slurry damage 1.10 → 1.0 |
| Outskirts | the reference | unchanged |

A build that doesn't suit a map still does worse there (Grease Bomber, a Lard build, reaches about 1.5–3 levels less on the other three maps), which is the point of the map choice.

**Careers by map** (section 1, each map's own strategy, two seeds each): threat 22 on average at **4.4 h** on the Outskirts, **5.1 h** at Glow Crater, **5.8 h** at Sewer Delta and **6.6 h** at Rust Flats; the top tier at 4.2, 5.6, 6.3 and 8.1 h (Outskirts and Rust Flats from one career each). Within a map the two seeds differ as much as the maps do (Sewer Delta: 4.0 and 7.5 h to threat 22), but Rust Flats is behind on both seeds: Foundry Furnace is the weakest endgame build (×0.93), and round G gave Rust Flats 2% more armor growth to bring Steeple Marksman down.

## 4. Everything that changed

| What | v0.5 | v0.6 |
|---|---|---|
| Difficulty curve (`CURVE`) | none | ×1.19 a level to threat 11, ×1.10 after |
| Spawn interval decay | 0.90 a level (full speed at ~19) | 0.83 (full speed at ~12) |
| Tier unlocks (`TIER_UNLOCK`) | T2 3, T3 6, T4 9 | T2 6, T3 12, T4 16 |
| Infested from (`INFESTED_FROM`) | past 25 | past 21 |
| Salvage quality per threat | 0.35 | 0.2 |
| Best quality before Infested | Malevolent | Mutated |
| Infested salvage quality (`INFESTED_QUALITY_PER_LEVEL`) | mutators only | +2 levels per Infested level |
| Mutated → Malevolent price (`MAL_UPGRADE_MULT`) | ×1 | ×0.4 |
| Gear drop taper | from 18, ×0.75 a level | from 6, ×0.88 a level |
| Glow Crater health / Sewer Delta health / Rust Flats armor, health | 1.12 / 1.24 / 1.24, 1.12 | 1.18 / 1.20 / 1.28, 1.13 |
| Thermite Slurry damage / Rad Syrup damage, aging | 1.10 / 0.70, +15%/s to +150% | 1.0 / 0.18, +12%/s to +80% |
| Lance | range ×1.15 | range ×1.04 |
| Bloom | +150% within 260 px | +220% within 280 px |
| Insulated | cap ×1.5, cooling ×0.7, 1.5 s delay | cap ×1.6, cooling ×0.9, 1 s delay |
| Stoker | +2% a stack, up to +60% | +0.8%, up to +20% |
| Fever Grip | +1% per 2% heat | +1% per 4% heat |
| Backdraft Ring | 600 px | 390 px |
| Pressure Cooker numbers | fixed in code | `COOKER_TIME` / `COOKER_FLOW` / `COOKER_CD` / `COOKER_VENT` in `balance.gd` (3 s, +50%, 45 s, full vent) |
| Bandolier 3-piece | Inactive tanks regen 50% faster | Inactive tanks regen 200% faster |
| Boiler Room 2-piece | Heat cap +25% | Heat cap +10% |
| Boiler Room 3-piece | Above 50% heat, Hooch stacks +20% damage | Above 50% heat, Hooch stacks +5% damage |
| Boiler Room 4-piece | PRESSURE COOKER: reaching 100% heat starts 3 s with no overheat damage and +50% flow, then heat drops to 0 (once per 10 s) | PRESSURE COOKER: reaching 100% heat starts 3 s with no overheat damage and +50% flow, then heat drops to 0 (once per 45 s) |
| Cocktail Hour 4-piece | MOLOTOV MIX: each swap leaves a 120 px pool of the last fuel, burning 1 stack per tick for 2 s | MOLOTOV MIX: each swap leaves a 120 px pool of the last fuel, burning 1 stack per tick for 2 s; all fuels +120% stack damage |
| Deep Fryer 3-piece | +20% stack damage within 220 px | +40% stack damage within 220 px |
| Deep Fryer 4-piece | BATTERED: mutants within 220 px take +1% per stack on them (up to +40%), and fried cuts sell for +50% | BATTERED: mutants within 220 px take +1% per stack on them (up to +60%), and fried cuts sell for +50% |
| Foundry Rig 2-piece | Thermite stacks +20% damage | Thermite burns 10% longer |
| Foundry Rig 3-piece | Thermite stacks +20% more damage | Thermite stacks +10% damage |
| Glacier Works 3-piece | Napalm-burning mutants slow 25% | Napalm-burning mutants slow 5% |
| Glacier Works 4-piece | FROST NAPALM: runs cold (no heat), slows 35%, shatters mutants under 15% health | FROST NAPALM: runs cold (no heat) and slows burning mutants 10% |
| Grease Fire 2-piece | Lard stacks +10% damage | Lard stacks +85% damage |
| Grease Fire 4-piece | GREASE BOMB: burning Lard kills explode for 1 stack in a wide blast | GREASE BOMB: burning Lard kills explode for 2 stacks in a wide blast |
| Hellmouth 2-piece | All fuels +10% stack damage | All fuels +90% stack damage |
| Hellmouth 3-piece | All fuels +20% burn duration | All fuels +20% burn duration and 30% less heat |
| Meltdown 3-piece | Elites take +25% from Rad Syrup | Elites take +10% from Rad Syrup |
| Meltdown 4-piece | CRITICAL MASS: a mutant carrying 20+ Rad stacks takes +50% from every burn | CRITICAL MASS: a mutant carrying 120+ Rad stacks takes +50% from every burn |
| Moonshine Run 2-piece | Hooch tanks +30% capacity | Hooch tanks +50% capacity |
| Moonshine Run 3-piece | Swapping to Hooch fires +40% flow for 2 s | Swapping to Hooch fires +60% flow for 2 s |
| Moonshine Run 4-piece | STILL HOT: Hooch units also apply a stack of the fuel fired before them | STILL HOT: Hooch units also apply a stack of the fuel fired before them; Hooch stacks +60% damage |
| Slow Cooker 3-piece | Stacks on mutants outside the cone deal +20% damage | Stacks on mutants outside the cone deal +45% damage |
| Slow Cooker 4-piece | SIMMER: every 5th unit is free and every 10th applies 2 stacks | SIMMER: every 5th unit is free and every 10th applies 2 stacks; all fuels +57% stack damage |
| Steeple Works 2-piece | +15% range | +10% burn duration |
| Steeple Works 3-piece | Mutants beyond 300 px take +20% stack damage | Mutants beyond 300 px take +5% stack damage |
| Steeple Works 4-piece | DEADEYE: the first unit to hit an elite each second applies 5 stacks | DEADEYE: the first unit to hit an elite each second applies 2 stacks |
| Tesla Coilworks 2-piece | Ion Gel +25% vs shields | Ion Gel burns 10% longer |
| Thrift Shop 2-piece | Lard tank regen +2 units/s | Lard tank regen +3.5 units/s |
| Thrift Shop 3-piece | 15% of Lard units cost no fuel | 20% of Lard units cost no fuel |
| Thrift Shop 4-piece | LEFTOVERS: an empty Lard tank refills 40% at once (once every 20 s) | LEFTOVERS: an empty Lard tank refills 40% at once (once every 20 s); Lard stacks +140% damage |

Every set bonus's text quotes its new numbers (checked by `tests/v06_test.tscn`), and none is left empty.

## 5. The farm and "90% of ideal"

How far a kit is from the ideal one (`results/var_opt90.csv`: Grease Bomber and Foundry Furnace, 6 seeds each, measured in round F; the ratios don't depend on the round):

| Kit | Grease Bomber | Foundry Furnace |
|---|---|---|
| Ideal: every slot Malevolent, affixes at 90% of their range | 100% | 100% |
| Every slot Malevolent, average affix rolls | **81%** (−0.75 levels) | **91%** (−0.33) |
| Six slots Malevolent, two Mutated | 70% (−1.23) | 79% (−0.82) |
| Every slot Mutated | 48% (−2.57) | 46% (−2.70) |

So **all Malevolent is the 90% loadout**, and the "optimized" milestone counts it. Refine (Optimize and Recalibrate) closes the last 10–20% through better affix rolls, which the bots don't chase.

**The farm in the careers** (section 1): 1.0–4.3 hours from threat 22 to an all-Malevolent T4 kit, 2.4 h on average. Three things set that pace:

- **Malevolent drops only in Infested runs**, and Infested salvage now rolls 2 quality levels higher per Infested level. Still, a run that reaches 22 brings home only 1–2 Malevolent parts among ~29 T4 ones, and a part has to land in the right slot and lane to be worn.
- **The Mutated → Malevolent step costs ×0.4** (`MAL_UPGRADE_MULT`). At full price (◆48,200 on a T4 lane part) nine slots cost about six hours of 22+ income.
- **The bot spends on gear first once Infested opens.** Before that fix it spent ~◆15,000 on gear in two hours of 22+ play and the rest on the Smokehouse; two career sets on that bot at ×0.4 and ×0.65 had 5–9 of 9 slots Malevolent after 1.2–2.6 hours of 22+ play (`results/career_trials_v06/price_m40_partial.csv`, `price_m65_partial.csv`). A player who keeps upgrading the Smokehouse in the endgame will farm slower.

## 6. Still open

- **Parity is ×1.24, not ×1.20.** Steeple Marksman (×1.15), Boiler Furnace (×1.14) and Bandolier Juggler (×1.12) lead; Foundry Furnace, Slow Cooker and Fry Cook trail (×0.93). The last nerfs tried (Steeple's 2- and 3-piece halved, the Pressure Cooker once per 60 s; `results/var_P6_not_shipped.csv`) only reached ×1.22, inside the noise, so they weren't shipped. Next knobs: Rust Flats health ×1.12 (lifts Foundry, but Steeple too), a Foundry Rig 2-piece buff, Bandolier's idle-tank regen (+200%).
- **Rust Flats is the slowest climb**, about 2 hours behind the Outskirts to threat 22 (section 3). **v0.6.4:** traced to Foundry Furnace leaning on Molten, which climbing kits rarely have; Rust Flats salvage now leans Molten ×3 (section 0b). A build-side fix (less dependence on one affix) waits until build tuning reopens.
- **The career bot is the weakest link in the clock.** Every bot fix this pass moved the milestones by hours, more than most rule changes (BALANCE_LAB.md section 8). It still never learns a lane just to re-forge a set piece (two careers kept T3 set pieces), never Refines affixes, and plays heat conservatively unless an effect rewards riding it. Real players will spread wider than the bots, in both directions.
- **Fixed on the way: Napalm's still blueprint.** Sewer Delta offered Fryer Oil's blueprint (threat 12) before Swamp Napalm's (threat 4), so a Napalm player got nothing from the map until they had extracted from threat 12 there. One career was stuck at threat 12 for four hours with Lard alone (`results/career_trials_v06/blueprint_bug_napalm_1.csv`). The easiest blueprint now comes first. The bug was in v0.4 and v0.5 too.
- **Some bonuses do nothing in some builds**: the strongest close-range bonus wins, so the Deep Fryer 3-piece adds nothing on a Bloom nozzle. Thrift Miser barely responds to more damage (it is fuel-bound).
- **The three-tank juggler without Bandolier** never reached threat 22 in its career. That is the design (extra tanks cost flow and heat), but it is the one strategy in the careers that doesn't reach the endgame.
- **v0.6.10 heat** (heat per unit x 2 x (30 / flow)^0.5, so kits overheat after about 5-8 s of solid fire at every tier): on the progression ladder (`builds.py ladder heat0610`, 4 seeds, `results/ladder_heat0610.csv`) the threat each stage kit holds moved by -0.4 at T1-T2 and +-0.2 from T3 up, and the starter not at all; the bot's time spent cooling rose from 14% to 23% of the run while its firing uptime stayed at 38% (fuel, not heat, still gates most bursts). Careers weren't rerun; set pieces in any slot (v0.6.10) make sets easier to complete, also not rerun.
- **v0.6.6 smokes between runs** (half speed, so a batch every 3:00 in the Smokehouse and while the game is closed). The careers above predate it and weren't rerun. It turns sauced meat into sales sooner without adding meat, and the counter still caps what sells; in the v0.6.4 careers the bot's smoker was rarely the bottleneck (45 sauced cuts waiting at the end of the average run, against a 245-cut smoker), so the career clock should move little. `{"SMOKER_IDLE_RATE": 0.0}` in a rules file is the old behaviour, to measure it.
- **Only bots have played it.** The careers assume a player who extracts sensibly, spends steadily and goes gear-first once Infested opens.

## 7. How to repeat

- **The builds:** `python3 tools/balance/builds.py builds <tag> 8 - all 16`, then `python3 tools/balance/report_v06.py builds results/builds_<tag>.csv results/calib_final.csv`. About 15 minutes on 2 cores.
- **A tuning round:** write the change as a variant set or proposal (`tools/balance/proposals_v06/var_P*.json`, `prop_*.json`) and run `builds.py variants <tag> <file> - 16 6`; nothing on disk changes. `bake_v06.py` writes a proposal into the game (`prop_G.json` is the last one).
- **Careers:** `python3 tools/balance/careers.py 50 2 <tag> [strategies] [rules.json]`, then `python3 tools/balance/timeline.py results/<tag>.csv`. About 15 minutes per career on one core.
- **A difficulty curve:** `python3 tools/balance/builds.py ladder <tag> rules.json v06` runs the stage kits under several rule sets at once.
