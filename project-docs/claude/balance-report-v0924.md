# Balance report — v0.9.24 (the parts), the lab retune

**Status: approved and shipped in v0.9.24.** §1–§9 are the report as it was put up for approval; §11 is what the approval led to and what shipped. Every recommendation was taken, with one change: the set mechanics were reworked now rather than in the fight build.

## 1. What was measured

The lab (`tools/balance/lab0924.py`, `relab0924.py`, `confirm0924.py`, `keytest0924.py`, lab branch `work/reworks-lab`) runs every Showroom ad as the game now assembles it: every part T4+ with the half-step "+", four or more set pieces on their own fixed lanes, lane parts elsewhere, the keystone, three Malevolent affixes at 90% rolls, from threat 20 at the ad's home map until the pig dies. Seeds 601–603 for the base; 601–602 for every ablation. "Worth" is the threat the build loses without that layer (its set, its keystone, its affixes), in threat levels. One level is roughly +15% enemy health.

## 2. The parts as shipped (p1: the v0.9.24 rules, old ad picks)

| | mean | sd | min | max |
|---|---:|---:|---:|---:|
| Lab threat, 40 ads | 23.09 | 1.33 | 20.91 | 26.62 |

Worth of each layer: **set 0.48**, **keystone 0.71**, **affixes 1.44** levels.

Two things were wrong. The affixes were worth little because the +200% potency cap (`CAP_POTENCY_PCT 2.0`) was binding on almost every build: with eight affixes rolling ×1.5 higher and set stats on top, the potency total sat on the cap, so the knobs for set worth (`SET_STAT_SCALE`) and keystone lines (`KEYSTONE_LINE_SCALE`) did nothing at all (p2: ±0.05). And the forty ads had been picked under the old itemization: twenty affixes that no longer exist mapped onto eight, lanes that no longer match the set pieces' fixed lanes.

## 3. Proposal A — potency cap 200% → 350% (p3)

With `CAP_POTENCY_PCT 3.5` and nothing else changed: mean 23.75, affixes worth **1.99**, set **0.64**, keystones **0.86**. A cap test afterwards (cap 10 on the re-picked ads) gained 0.07 — at 3.5 the cap no longer binds on any build; it is back to being the guard it was meant to be.

## 4. Re-picking the forty ads under A

Three rounds of local search (affixes, then keystone, then lanes), each keeping a change worth ≥0.3 levels on both seeds, lanes tried only in the slots a build fills with lane parts (a set piece's lane is fixed now):

- **Affixes: 33 ads changed.** The picks concentrate: potent 32, pressurized 31, recycling 19, sticky 16, cooled 9, catalytic 7, searing 5, bulging 1.
- **Keystones: 21 ads changed.** Flashpoint now on 27 of 40; Gatling Drum 6; Blood Line 2; Double Distill 2; Fever Grip 1; none 2. Afterburner and Backdraft Ring on none.
- **Lanes: 9 ads changed**, nearly all a shroud to Vent.

### Confirmation (c1, the re-picked ads under A)

| | mean | sd | min | max |
|---|---:|---:|---:|---:|
| Lab threat | **25.14** | 1.56 | 21.99 | 27.91 |

| layer | worth (levels) | sd | min | max |
|---|---:|---:|---:|---:|
| the set | 0.62 | 0.58 | −0.78 | 2.32 |
| the keystone | 1.50 | 0.83 | −0.25 | 3.83 |
| the affixes | 2.83 | 1.12 | 0.84 | 4.80 |
| the exotic upgrade (old picks) | −0.14 | 0.97 | −2.58 | 1.93 |
| the best behavior | 0.28 | 0.39 | −0.22 | 1.51 |

By style: Juggler 26.6, Miser 25.7, Lancer 24.8, Brawler 24.7, Furnace 24.0. By set: Bandolier 27.0, Moonshine Run 26.2, Slow Cooker 26.2, Meltdown 25.5, Glacier 25.2, Deep Fryer 24.8, Grease 24.5, Tesla 24.1, Boiler Room 24.0, Hellmouth 23.9.

The full table is in §9. Every ad gained from p1 to c1 except boiler_room_rad (−0.1); the biggest gains were the Juggler and Miser ads (+4 to +5 levels), the smallest the thermite ads (+0.4).

## 5. Proposal B — the keystones

The keystone tier is two deep. Flashpoint (1.52 on its 27 builds) and Gatling Drum (2.15 on 6) carry it; against a plain lane part in the same slot, the other five are worth about nothing (measured on every build whose style can wear them, under A):

| keystone | worth vs lane part | with mild numbers (k1) | with strong numbers (k2) |
|---|---:|---:|---:|
| Flashpoint @1.8 | +1.18 | @1.6: +1.30 (on its own 27 builds; was 1.52) | |
| Gatling Drum | +1.07 | | |
| Fever Grip | +0.21 | fever 1.0: +0.17 | fever 1.4: **+0.47** (own build +1.09 → ~1.7) |
| Blood Line | −0.09 | flow +30%, 1 HP/90 units: +0.08 | flow +50%, 1 HP/120: +0.14 |
| Afterburner | −0.24 | ×1.5 above 75% heat: −0.27 | ×1.8, lockout ×1.5: −0.27 |
| Double Distill | −0.36 | +160% potency, 1.25 fuel/unit: −0.16 | +200%, 1.0 fuel/unit: +0.22 |
| Backdraft Ring | −1.08 | 450 px, +15% heat: −0.78 | 520 px, no heat cost: −0.49 |

Numbers alone don't fix them; the mechanics are in the wrong place:

- **Double Distill** is a potency line, and potency is the stat every affix and set already feeds, so it competes with the same cap and the same diminishing returns. Proposed: make it a *multiplier* outside the stat — "stacks deal ×2.2 damage", like the Distiller lane's ×1.5 — keeping the 1.5 fuel per unit and +15% heat as the price.
- **Afterburner** only fires above 75% heat, where the bot (and a careful player) never sits. Proposed: flow scales with heat from 50% up (×1.0 at 50%, ×1.8 at 100%), so running hot is the play, and the lockout stays ×2.
- **Blood Line**'s value is "never empty", which Siphon pumps, Carousel chassis and big tanks already cover. Proposed: units fired on blood hit ×1.5 (the blood is the fuel), flow +30%, 1 armor/HP per 90 units. Let the Furnace that bleeds be the glass cannon.
- **Fever Grip**: k2's number (fever 1.4, i.e. +7% stack damage per 5% heat) is enough; take it.
- **Backdraft Ring** is a human keystone: no aiming is worth nothing to the lab bot and a great deal to a player on a phone. Proposed: keep it as it is, note it in the wiki as such, and judge it by feel, not the lab.
- **Flashpoint 1.8 → 1.6**: brings it from 1.52 to 1.30, still the best, less of a default.

Target: every keystone worth +1.0 to +1.5 levels on the builds made for it. The redesigns are lab-checked after approval and tuned to that band before anything ships.

## 6. Proposal C — the sets

A set is worth 0.62 levels on average, from −0.78 (bandolier_lard, whose set pieces cost it lanes) to +2.32 (bandolier_juggler). Scaling set *stat lines* does nothing (×1.5: +0.05; ×2.0: +0.11; ×2.0 with the cap at 10: +0.31), because set power is in the 3- and 4-piece mechanics (Battered, Grease Fire, Gatling's refill), not the lines. Proposed: accept ~0.6 for v0.9.24 and revisit the 4-piece mechanics set by set in v0.9.25 (the fight), where the mutators and waves they interact with are being rebuilt anyway.

## 7. Proposal D — the floor

The spread is 6 levels (21.99–27.91). The floor is thermite: hellmouth_thermite 22.0, deep_fryer_thermite 22.6, tesla_thermite 22.7, glacier_thermite 23.9; then the fryer ads (grease_fryer 22.5, tesla_fryer 23.1, boiler_room_fryer 23.9). Fryer is a cash fuel (fried cuts sell for more) and its lab number is the price of that; that's fine. Thermite (×0.7 vs flesh, ×2.0 vs armor, burn 0.8, heat 1.2) is an armor specialist that the mixed waves punish. Options: raise thermite's flesh multiplier 0.7 → 0.85 (a fuel-wide change, lab-checked); or re-fuel the two worst thermite ads; or accept the niche. Recommendation: the 0.85.

## 8. Proposal E — exotics and behaviors

The ads' exotic upgrades are the v0.9.9 picks and now lose 0.14 levels on average (−2.58 on grease_napalm: the exotic displaces a set piece). Proposed: an exotic round in the lab (every exotic of the build's two fuels, in its slot) and the behavior picks from the affix round (volatile, chill, toxic, marked, spread), both written into the ads with their measured gains. No decision beyond "do it".

## 9. The forty ads as they would ship (c1)

Columns: lab threat; what the set, keystone and affixes are worth; the best behavior and its gain.

| Ad | Style | Set | Keystone | Lab | Set | Keystone | Affixes | Behavior |
|---|---|---|---|---:|---:|---:|---:|---|
| bandolier_napalm | Juggler | bandolier | flashpoint | 27.9 | +0.1 | +1.8 | +4.5 | volatile +0.0 |
| slow_cooker_lard | Miser | slow_cooker | — | 27.2 | +1.7 | — | +4.8 | volatile +0.6 |
| frost_miser | Miser | glacier | flashpoint | 27.2 | +0.1 | +1.8 | +3.9 | volatile +0.0 |
| bandolier_ion | Juggler | bandolier | flashpoint | 27.0 | +0.3 | +2.8 | +4.8 | chill -0.2 |
| moonshine_juggler | Juggler | moonshine_run | flashpoint | 26.9 | +0.5 | +1.2 | +3.0 | chill -0.0 |
| slow_cooker_ion | Miser | slow_cooker | flashpoint | 26.8 | +0.7 | +1.8 | +4.0 | chill +0.0 |
| bandolier_lard | Juggler | bandolier | gatling_drum | 26.7 | -0.8 | +1.6 | +3.9 | volatile +1.0 |
| meltdown_napalm | Lancer | meltdown | gatling_drum | 26.7 | +0.7 | +2.8 | +3.4 | spread +0.6 |
| arc_lancer | Lancer | tesla | gatling_drum | 26.5 | +0.8 | +1.6 | +3.6 | chill +0.8 |
| bandolier_juggler | Juggler | bandolier | gatling_drum | 26.5 | +2.3 | +3.8 | +3.7 | volatile +0.4 |
| fry_cook | Brawler | deep_fryer | flashpoint | 26.4 | +0.1 | +1.4 | +4.0 | chill +0.0 |
| hellmouth_furnace | Furnace | hellmouth | flashpoint | 26.3 | +1.6 | +1.0 | +3.2 | marked +0.3 |
| meltdown_sniper | Lancer | meltdown | flashpoint | 26.1 | +0.2 | +2.0 | +4.5 | marked +0.5 |
| moonshine_run_napalm | Juggler | moonshine_run | flashpoint | 26.1 | +0.3 | +1.6 | +3.4 | toxic +0.0 |
| grease_bomber | Brawler | grease | flashpoint | 26.0 | +0.2 | +0.2 | +3.4 | chill -0.0 |
| meltdown_lard | Lancer | meltdown | gatling_drum | 25.9 | +1.0 | +2.6 | +2.4 | toxic +1.5 |
| moonshine_run_fryer | Juggler | moonshine_run | flashpoint | 25.8 | +0.8 | +0.4 | +2.9 | spread +0.0 |
| moonshine_run_lard | Juggler | moonshine_run | flashpoint | 25.8 | +0.7 | +2.2 | +3.3 | chill +0.0 |
| slow_cooker | Miser | slow_cooker | double_distill | 25.8 | +1.6 | +1.5 | +3.6 | volatile +0.3 |
| glacier_rad | Miser | glacier | flashpoint | 25.7 | -0.1 | +1.5 | +3.4 | volatile +0.0 |
| deep_fryer_rad | Brawler | deep_fryer | flashpoint | 25.3 | +0.0 | +1.4 | +3.2 | chill -0.0 |
| deep_fryer_lard | Brawler | deep_fryer | flashpoint | 25.1 | -0.1 | +1.1 | +3.0 | chill +0.0 |
| slow_cooker_fryer | Miser | slow_cooker | flashpoint | 24.8 | +1.1 | +1.3 | +3.2 | chill +0.0 |
| boiler_furnace | Furnace | boiler_room | flashpoint | 24.8 | +0.8 | +1.6 | +1.4 | marked -0.1 |
| grease_hooch | Brawler | grease | flashpoint | 24.8 | +0.8 | +0.9 | +2.4 | chill +0.0 |
| grease_napalm | Brawler | grease | blood_line | 24.6 | +0.6 | +0.3 | +3.5 | toxic +0.7 |
| hellmouth_napalm | Furnace | hellmouth | flashpoint | 24.5 | +1.0 | +3.1 | +1.2 | marked +0.1 |
| boiler_room_lard | Furnace | boiler_room | flashpoint | 24.2 | +1.3 | +1.6 | +2.2 | marked +0.4 |
| glacier_ion | Miser | glacier | double_distill | 24.1 | +0.6 | +0.7 | +2.1 | toxic +0.1 |
| tesla_rad | Lancer | tesla | flashpoint | 24.0 | +0.5 | +1.5 | +2.2 | toxic +0.3 |
| glacier_thermite | Miser | glacier | flashpoint | 23.9 | -0.1 | +0.8 | +1.7 | toxic +0.0 |
| boiler_room_fryer | Furnace | boiler_room | flashpoint | 23.9 | +1.2 | +1.5 | +1.9 | chill +0.0 |
| meltdown_ion | Lancer | meltdown | flashpoint | 23.3 | +0.3 | +2.1 | +2.2 | marked +0.2 |
| boiler_room_rad | Furnace | boiler_room | flashpoint | 23.2 | +0.8 | +1.4 | +1.4 | marked +0.1 |
| tesla_fryer | Lancer | tesla | flashpoint | 23.1 | +0.3 | +1.9 | +1.9 | toxic +0.4 |
| hellmouth_ion | Furnace | hellmouth | fever_grip | 22.9 | +0.8 | +0.9 | +1.2 | chill +1.1 |
| tesla_thermite | Lancer | tesla | gatling_drum | 22.7 | +0.4 | +0.5 | +1.1 | chill +0.8 |
| deep_fryer_thermite | Brawler | deep_fryer | blood_line | 22.6 | +0.3 | -0.2 | +1.2 | chill +0.8 |
| grease_fryer | Brawler | grease | flashpoint | 22.5 | +0.7 | +1.0 | +1.5 | chill +0.0 |
| hellmouth_thermite | Furnace | hellmouth | — | 22.0 | +0.6 | — | +0.8 | chill +0.4 |
## 10. What happens on approval

1. Apply the approved rules (`CAP_POTENCY_PCT`, `FLASHPOINT_MULT`, the keystone .tres changes, thermite) on the parts branch.
2. Lab: keystone redesigns tuned to +1.0–1.5; the exotic round; a final confirmation pass with the approved rules.
3. `make_ads0924.py` writes the forty ads with the final numbers; wiki and CONTENT_CATALOG regenerate; v0924 tests cover the new rules.
4. Full suite on a clean checkout, then v0.9.24 ships (main + versions/v0.9.24) with this report filed beside its README.


## 11. What shipped (the approved program, as the lab settled it)

**Decisions:** cap +350% (A); Flashpoint ×1.6 (B); the five keystones redesigned (C, all five); the 4-piece set mechanics reworked *now* (D: the one departure from the recommendation); thermite ×0.85 (E); exotics re-picked (F); all three re-pick rounds shipped (G).

### The keystones, as built

The approved designs were tried as written and then pushed where the lab asked:

| keystone | shipped | lab worth on its own ads (c2) |
|---|---|---:|
| Double Distill | ×2.0 on every stack (a multiplier, over every stat and cap), 1.25 fuel a unit, +15% heat. ×2.2 at 1.5 fuel was +0.6: fuel-starved; ×2.5 at 1.25 was +2.9: too much. | +1.62 (6 ads) |
| Flashpoint | ×1.6 | +1.14 (18 ads) |
| Gatling Drum | unchanged | +1.79 (10 ads) |
| Fever Grip | 1.4 (+7% a 5% heat) | +1.14 (2 ads) |
| Afterburner | runs hot: firing never leaves the gun under 50% heat, flow climbs from there to ×1.8 at 100%, hot units make half the heat, no slowdown; lockout ×2 stays | +1.15 (1 ad) |
| Blood Line | blood hits ×2, a point per 90 units, +40% flow. The lab bot never fired on blood at all before (it stops under 1 unit), so it now fires on blood while it has armor. | +0.24 (3 ads) |
| Backdraft Ring | unchanged, "the keystone for playing by thumb" | on no ad |

Across every build that can wear them (not just the ones that chose them), Afterburner and Blood Line still measure ≈0 and Backdraft −0.8: the lab's robot fires in short bursts (uptime 0.3–0.65, cooling under 10%), never gets hot and never bleeds, so heat and blood keystones cannot show it anything. The guide and the ads now say so; their value is a human's to judge.

### The sets, as built

Set stat scaling was confirmed dead (×2 with no cap: +0.3), so the 4-piece mechanics were raised in two lab passes: Grease Fire's kills explode for **6 stacks at 120 px** (2 at 60), Battered **+8% a stack to +300%** and +150% close (3%/120%/80%), Arc **chains to 6 at double** (3 at +20%), Critical Mass at **30 stacks** (80), Cold Start **+60% a second to +200%** with a **30% chill** (20%/100%/10%), Still Hot **every other unit** (every fourth), a Bandolier swap **+50%** (15%). Set worth went 0.62 → 0.70 → 0.80 with the picks as they were, and **1.12** once the keystones were re-picked: Flashpoint lands a stack's whole burn at once, so every mechanic that counts the stacks *on* a mutant (Battered, Critical Mass, Hellmouth's endless burn, the outside-the-cone lines) is dead under it, and the old picks had Flashpoint on 27 ads. That was the real reason sets were worth so little.

### The ads

Three more re-pick rounds under the new game (keystone ×2, lanes), then the exotic round (1,148 runs: the one exotic of each of a build's fuels in every slot but the keystone's), then the confirmation (c2, 560 runs).

| | mean | sd | min | max |
|---|---:|---:|---:|---:|
| Lab threat (c2) | **25.49** | 1.54 | 22.40 | 27.91→28.25 |

| layer | worth (levels) | p1 (before) |
|---|---:|---:|
| the set | **1.12** | 0.48 |
| the keystone | **1.31** | 0.71 |
| the affixes | **2.98** | 1.44 |
| the exotic | **0.91** (all 40 keep one) | −0.14 |
| the best behavior | 0.42 | — |

Keystones in use: Flashpoint 18, Gatling Drum 10, Double Distill 6, Blood Line 3, Fever Grip 2, Afterburner 1. By style: Juggler 26.8, Miser 26.6, Lancer 25.3, Brawler 24.8, Furnace 24.0. The floor moved from 21.99 to 22.40 (grease_fryer; hellmouth_thermite 22.86 with thermite at 0.85). The spread is still six levels; the Furnace and Brawler sets (Boiler Room 23.8, Hellmouth 24.2, Grease 24.6, Tesla 24.7) are where the next pass should look.

### The forty ads as shipped (c2)

| Ad | Style | Set | Keystone | Lab | Set | Keystone | Affixes | Exotic | Behavior |
|---|---|---|---|---:|---:|---:|---:|---|---|
| slow_cooker_lard | Miser | slow_cooker | double_distill | 28.2 | +1.8 | +0.8 | +5.0 | napalm_chassis_3 +1.0 | volatile +1.0 |
| bandolier_napalm | Juggler | bandolier | flashpoint | 27.8 | +0.0 | +0.6 | +4.3 | napalm_filter_2 +1.7 | volatile +0.0 |
| frost_miser | Miser | glacier | double_distill | 27.8 | +0.7 | +1.2 | +4.5 | lard_chassis_3 +1.2 | volatile +1.0 |
| bandolier_ion | Juggler | bandolier | flashpoint | 27.1 | +0.4 | +2.4 | +4.8 | ion_filter_2 +0.7 | chill +0.0 |
| slow_cooker | Miser | slow_cooker | double_distill | 27.0 | +1.7 | +2.7 | +3.9 | lard_chassis_3 +0.6 | volatile +1.5 |
| bandolier_lard | Juggler | bandolier | gatling_drum | 27.0 | -0.5 | +0.9 | +4.2 | napalm_igniter_3 +1.4 | volatile +0.7 |
| moonshine_juggler | Juggler | moonshine_run | flashpoint | 27.0 | +0.7 | +0.8 | +2.5 | lard_line_3 +0.1 | chill +0.0 |
| glacier_rad | Miser | glacier | double_distill | 27.0 | +2.7 | +1.9 | +5.0 | lard_chassis_3 +0.3 | volatile +0.4 |
| arc_lancer | Lancer | tesla | gatling_drum | 26.9 | +1.3 | +1.3 | +3.8 | lard_filter_2 +0.4 | chill +0.5 |
| slow_cooker_ion | Miser | slow_cooker | flashpoint | 26.8 | +0.9 | +1.7 | +4.1 | ion_filter_2 +0.2 | chill -0.1 |
| moonshine_run_fryer | Juggler | moonshine_run | afterburner | 26.8 | +4.0 | +1.1 | +4.5 | napalm_igniter_3 +0.8 | spread +0.7 |
| meltdown_napalm | Lancer | meltdown | gatling_drum | 26.7 | +0.7 | +2.1 | +3.3 | napalm_line_3 +0.8 | spread +0.6 |
| bandolier_juggler | Juggler | bandolier | gatling_drum | 26.6 | +2.4 | +3.7 | +3.7 | thermite_igniter_3 +0.7 | volatile +0.4 |
| glacier_ion | Miser | glacier | double_distill | 26.6 | +2.3 | +2.5 | +3.8 | lard_chassis_3 +0.2 | toxic -0.0 |
| meltdown_sniper | Lancer | meltdown | gatling_drum | 26.4 | +1.7 | +2.1 | +4.2 | ion_nozzle_3 +0.2 | marked +0.4 |
| fry_cook | Brawler | deep_fryer | blood_line | 26.4 | +2.5 | +0.2 | +3.5 | lard_igniter_3 +1.0 | chill +0.9 |
| moonshine_run_napalm | Juggler | moonshine_run | flashpoint | 26.2 | +0.7 | +1.2 | +3.0 | napalm_chassis_3 +0.8 | toxic +0.0 |
| hellmouth_furnace | Furnace | hellmouth | flashpoint | 26.2 | +1.8 | +0.8 | +3.0 | hooch_nozzle_3 +0.9 | marked +0.4 |
| grease_bomber | Brawler | grease | flashpoint | 25.9 | +0.3 | +0.1 | +3.4 | hooch_nozzle_3 +0.6 | chill +0.0 |
| meltdown_lard | Lancer | meltdown | gatling_drum | 25.9 | +1.1 | +2.4 | +2.4 | napalm_line_3 +1.9 | toxic +1.5 |
| moonshine_run_lard | Juggler | moonshine_run | flashpoint | 25.9 | +1.1 | +1.9 | +3.4 | thermite_chassis_3 +0.4 | chill +0.0 |
| grease_napalm | Brawler | grease | blood_line | 25.4 | +1.0 | +0.3 | +4.0 | napalm_nozzle_3 +1.8 | toxic +1.2 |
| deep_fryer_rad | Brawler | deep_fryer | flashpoint | 25.2 | +0.6 | +0.5 | +3.2 | lard_chassis_3 +1.0 | chill -0.0 |
| deep_fryer_lard | Brawler | deep_fryer | flashpoint | 25.0 | +0.3 | +0.7 | +3.2 | lard_chassis_3 +0.8 | chill +0.0 |
| glacier_thermite | Miser | glacier | double_distill | 24.9 | +0.8 | +0.8 | +2.3 | thermite_igniter_3 +0.3 | toxic +0.2 |
| grease_hooch | Brawler | grease | flashpoint | 24.7 | +1.1 | +0.7 | +2.4 | lard_nozzle_3 +0.1 | chill +0.0 |
| meltdown_ion | Lancer | meltdown | gatling_drum | 24.5 | +1.0 | +1.6 | +2.0 | ion_nozzle_3 +1.8 | marked +0.4 |
| slow_cooker_fryer | Miser | slow_cooker | flashpoint | 24.5 | +0.6 | +0.8 | +2.9 | lard_pump_2 +0.5 | chill +0.0 |
| tesla_fryer | Lancer | tesla | gatling_drum | 24.5 | +0.9 | +1.3 | +1.8 | lard_nozzle_3 +1.1 | toxic +0.6 |
| boiler_furnace | Furnace | boiler_room | flashpoint | 24.4 | +0.5 | +1.1 | +1.6 | hooch_nozzle_3 +1.5 | marked +0.3 |
| tesla_rad | Lancer | tesla | gatling_drum | 24.4 | +1.3 | +1.5 | +2.3 | ion_nozzle_3 +0.9 | toxic +0.2 |
| boiler_room_lard | Furnace | boiler_room | flashpoint | 24.1 | +1.3 | +1.4 | +2.0 | thermite_nozzle_3 +1.4 | marked +0.4 |
| hellmouth_napalm | Furnace | hellmouth | flashpoint | 24.1 | +1.0 | +2.7 | +1.2 | lard_nozzle_3 +1.5 | marked +0.4 |
| boiler_room_fryer | Furnace | boiler_room | flashpoint | 23.7 | +0.9 | +1.2 | +1.8 | lard_nozzle_3 +1.7 | chill +0.0 |
| deep_fryer_thermite | Brawler | deep_fryer | blood_line | 23.5 | +1.5 | +0.3 | +2.0 | thermite_igniter_3 +0.3 | chill +0.5 |
| hellmouth_ion | Furnace | hellmouth | fever_grip | 23.5 | +0.8 | +1.6 | +1.7 | ion_line_3 +1.2 | chill +0.9 |
| tesla_thermite | Lancer | tesla | gatling_drum | 23.1 | +0.7 | +0.7 | +1.4 | thermite_nozzle_3 +0.7 | chill +0.7 |
| boiler_room_rad | Furnace | boiler_room | flashpoint | 23.0 | +0.7 | +1.3 | +1.2 | ion_chassis_3 +1.0 | marked +0.1 |
| hellmouth_thermite | Furnace | hellmouth | fever_grip | 22.9 | +1.0 | +0.7 | +0.5 | thermite_line_3 +1.3 | chill +1.1 |
| grease_fryer | Brawler | grease | flashpoint | 22.4 | +0.6 | +0.9 | +1.4 | lard_nozzle_3 +1.5 | chill +0.0 |

### Left for later

- The spread (22.4–28.3) and the Furnace/Brawler floor.
- Afterburner, Blood Line and Backdraft Ring need a human's verdict, or a lab bot that runs hot and bleeds on purpose.
- Flashpoint still sits on 18 of 40; the set mechanics it switches off are now written on the ads, which is the honest half of a fix.
