# Balance report: T5 gear (v0.9.32 lab round)

**For approval.** Nothing here is built. The decisions are in the survey artifact (database doc `survey/t5_0932`); this is the report behind it.

## What was run

The forty Showroom builds (ads0924_state.json), each as the game assembles it, under the v0.9.24 rules and the v0.9.28 map rules, from threat 20, at 30 fps. Workbench 8, Malevolent parts with their three affix lines.

- **T3, T4, T5:** every build at each tier, seeds 601–603 (360 runs). Keystones and exotics stay T4 at every tier (there are no T3 or T5 ones).
- **At T5:** with its exotic upgrade, its best behavior, and without its set, keystone or affixes; seeds 601–602 (400 runs).
- **Two stronger T5s,** every build, seeds 601–603 (240 runs):
  - **T5+:** a stronger T5 column. Flow 60 (was 52), pump +55% (46), igniter +60% (49), filter +52% (42), shroud 260 heat (240) and 70 cooling (60), chassis ×2.4 tank capacity (2.1). Mounts stay 3.
  - **4th affix:** T5 as built, plus a fourth affix line on every part (the first of potent, pressurized, recycling, sticky, catalytic, cooled, bulging, searing that the build lacks).

Tool: `tools/balance/t5lab0932.py`; results in `tools/balance/results/t5lab0932_*` (lab branch work/reworks-lab).

## Findings

| | mean | sd | min | max |
|---|---|---|---|---|
| T3 | 24.34 | 1.26 | 21.41 | 27.56 |
| T4 | 25.15 | 1.39 | 21.90 | 28.90 |
| T5 as built | 25.63 | 1.39 | 23.00 | 29.03 |
| T5+ | 26.12 | 1.67 | 23.21 | 30.85 |
| T5 + 4th affix | 26.60 | 2.33 | 21.86 | 33.51 |

| Gain over T4 | mean | sd | min | max |
|---|---|---|---|---|
| T3 → T4 (reference) | +0.81 | 0.54 | −0.01 | +2.45 |
| T5 as built | +0.47 | 0.58 | −1.16 | +2.57 |
| T5+ | +0.97 | 0.86 | −0.44 | +3.07 |
| 4th affix | +1.45 | 1.47 | −3.34 | +6.00 |

1. **T5 as built is worth half a tier step.** The design said "the same ×1.3 step the tiers take", and every number in the column is ×1.3 of T4's. But the T4 chassis is the one that brings the third tank mount, and T5 brings none. Pump, igniter and filter are percentage bonuses, so ×1.3 of +35% is +11 points, a small real gain. And the keystone or exotic slot (one or two of seven) stays T4.
2. **T5+ is about one tier step** (+0.97, against T3 → T4's +0.81). The spread widens a little (sd 1.39 → 1.67).
3. **A fourth affix line is the strongest, and it breaks parity.** It gives +1.45 on average, but the sd nearly doubles and the range is −3.3 to +6.0. Affix-heavy Jugglers gain +3.0; Brawlers gain nothing.
4. **By style (gain over T4):**

   | style | as built | T5+ | 4th affix |
   |---|---|---|---|
   | Brawler | 0.23 | 0.32 | 0.00 |
   | Furnace | 0.61 | 0.87 | 1.02 |
   | Juggler | 0.38 | 1.46 | 2.96 |
   | Lancer | 0.58 | 1.35 | 1.76 |
   | Miser | 0.57 | 0.83 | 1.49 |

   Brawlers gain least under every option: their power is the Flashpoint igniter and close-range set lines, which a tier doesn't touch.
5. **The layers in a T5 kit (as built)** are worth about what they were at T4: affixes 3.06, keystone 1.62 (1.73 at T4), set 0.96, exotic upgrade 0.35 (0.50), behavior 0.39. So a T4 keystone or exotic still beats a T5 lane part in its slot on most builds. By keystone: Gatling Drum +2.54, Double Distill +1.46, Flashpoint +1.32, Blood Line +0.05.
6. **The hands stop at T4 today.** `top_tier()` is capped at the top drop tier (4). The 8-Ball crafts an order's parts at that tier and calls an order done at it, so it never makes T5. A Showroom ad prints its T4 number.

## Recommendations (the survey's)

- **A1:** T5+, the stronger column above.
- **A2:** accept the Brawler gap for now; real play may say more.
- **A3:** keystones and exotics stay T4.
- **B1:** an ad prints the number for your top craft tier: T4 until best threat 24, then T5, labelled.
- **B2:** from best threat 24 the 8-Ball crafts T5 for orders and counts an order done at T5; the TOP TIER budget includes it.
- **B3:** keep the price: ×3 a T4 in Sprinkles and 180 of the slot's material.

If approved, the build re-runs the forty builds at T5+ (seeds 601–603) for the ads' printed numbers.

## Per build (lab threat)

| build | style | keystone | T3 | T4 | T5 | T5+ | 4th affix |
|---|---|---|---|---|---|---|---|
| bandolier_juggler | Juggler | gatling_drum | 27.56 | 28.90 | 29.03 | 30.85 | 33.51 |
| bandolier_lard | Juggler | gatling_drum | 25.43 | 26.91 | 27.65 | 28.73 | 29.77 |
| meltdown_sniper | Lancer | gatling_drum | 24.46 | 26.91 | 25.75 | 26.79 | 28.50 |
| bandolier_napalm | Juggler | flashpoint | 26.88 | 26.87 | 26.87 | 26.87 | 32.87 |
| slow_cooker | Miser | double_distill | 26.46 | 26.75 | 26.85 | 27.12 | 28.00 |
| glacier_ion | Miser | double_distill | 24.95 | 26.52 | 26.91 | 27.21 | 27.51 |
| slow_cooker_lard | Miser | double_distill | 25.15 | 26.33 | 28.90 | 29.40 | 29.09 |
| moonshine_run_napalm | Juggler | flashpoint | 25.56 | 26.22 | 26.59 | 27.54 | 27.92 |
| glacier_rad | Miser | double_distill | 25.09 | 26.18 | 26.35 | 26.37 | 26.52 |
| moonshine_juggler | Juggler | flashpoint | 25.78 | 26.10 | 26.75 | 27.48 | 29.64 |
| moonshine_run_lard | Juggler | flashpoint | 25.17 | 25.78 | 26.20 | 27.33 | 27.66 |
| grease_bomber | Brawler | flashpoint | 24.35 | 25.78 | 25.80 | 25.80 | 26.05 |
| moonshine_run_fryer | Juggler | gatling_drum | 25.17 | 25.73 | 25.87 | 26.58 | 26.91 |
| meltdown_napalm | Lancer | gatling_drum | 24.97 | 25.71 | 26.23 | 27.09 | 28.09 |
| bandolier_ion | Juggler | flashpoint | 24.45 | 25.65 | 26.25 | 28.51 | 27.53 |
| hellmouth_furnace | Furnace | flashpoint | 24.40 | 25.61 | 26.03 | 26.07 | 26.07 |
| slow_cooker_ion | Miser | flashpoint | 24.82 | 25.58 | 26.13 | 26.23 | 27.14 |
| arc_lancer | Lancer | gatling_drum | 24.24 | 25.55 | 26.07 | 26.90 | 27.20 |
| deep_fryer_lard | Brawler | flashpoint | 24.53 | 25.50 | 26.45 | 26.44 | 26.50 |
| meltdown_lard | Lancer | gatling_drum | 24.15 | 25.41 | 25.87 | 26.95 | 27.29 |
| grease_hooch | Brawler | flashpoint | 24.45 | 25.40 | 25.34 | 25.46 | 25.40 |
| fry_cook | Brawler | flashpoint | 25.38 | 25.39 | 25.39 | 25.36 | 26.13 |
| grease_napalm | Brawler | blood_line | 24.89 | 25.20 | 25.45 | 25.46 | 21.86 |
| deep_fryer_rad | Brawler | flashpoint | 24.02 | 25.14 | 25.66 | 25.60 | 25.68 |
| frost_miser | Miser | double_distill | 23.93 | 25.10 | 26.06 | 27.23 | 27.69 |
| hellmouth_napalm | Furnace | flashpoint | 24.01 | 25.01 | 25.64 | 25.62 | 25.62 |
| slow_cooker_fryer | Miser | flashpoint | 24.28 | 24.45 | 24.26 | 24.01 | 24.84 |
| boiler_furnace | Furnace | flashpoint | 23.38 | 24.40 | 25.45 | 25.96 | 26.22 |
| boiler_room_lard | Furnace | flashpoint | 23.24 | 24.36 | 24.40 | 24.37 | 24.54 |
| boiler_room_fryer | Furnace | flashpoint | 23.19 | 24.34 | 24.48 | 24.35 | 24.27 |
| tesla_rad | Lancer | gatling_drum | 23.89 | 24.19 | 25.59 | 26.52 | 26.01 |
| meltdown_ion | Lancer | gatling_drum | 24.16 | 24.18 | 25.20 | 26.01 | 26.33 |
| tesla_fryer | Lancer | gatling_drum | 23.86 | 24.01 | 24.88 | 25.32 | 25.39 |
| boiler_room_rad | Furnace | flashpoint | 22.79 | 23.97 | 24.96 | 25.30 | 25.72 |
| deep_fryer_thermite | Brawler | blood_line | 23.18 | 23.42 | 23.45 | 24.11 | 24.71 |
| glacier_thermite | Miser | double_distill | 23.14 | 23.22 | 23.22 | 23.21 | 25.27 |
| grease_fryer | Brawler | flashpoint | 22.86 | 23.20 | 23.33 | 23.39 | 22.69 |
| hellmouth_thermite | Furnace | double_distill | 21.84 | 22.78 | 23.31 | 24.03 | 23.66 |
| tesla_thermite | Lancer | gatling_drum | 22.22 | 22.52 | 23.51 | 23.74 | 23.77 |
| hellmouth_ion | Furnace | flashpoint | 21.41 | 21.90 | 23.00 | 23.60 | 24.48 |
## What shipped (v0.9.32, 9 November 2026)

Every decision as recommended (A1 T5+, A2 accept the Brawler gap, A3 keystones and exotics stay T4, B1 an ad prints the number for your top craft tier, B2 the hands build orders at T5 from best threat 24, B3 the price stays). The ads' T4 numbers are this round's (they replace v0.9.24's) and their T5 numbers are the T5+ run's; the catalogue is re-sorted by them. One addition the hands needed: the 8-Ball also crafts a build's set pieces again at T5 when you own them only lower (T5 never drops, so nothing else would bring them).
