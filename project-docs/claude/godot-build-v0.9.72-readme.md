# Malevolent Meat Master v0.9.72: five pieces

Released 2026-11-16. Branch `work/five0972`, tag branch `versions/v0.9.72`.

## What was asked

"We need to update the order system as it only counts up to 4 pieces of a set. And we need just rerun all the ads under the new balance, then build and release it."

## Orders and the fifth piece

An ad has asked for five pieces of its set since v0.9.41 (`BuildAds.SET_NEEDS` is 5). Three places still stopped at four:

- **The custom order's SET PIECES list** offered 2, 3 and 4. A custom order made from an ad wants 5, so the list showed nothing selected, and any pick took the order down to 4 or less. The list is now 2 to 5 (`range(2, BuildAds.SET_NEEDS + 1)`), for the second set too. The 5 shows the set's five-piece text (`SetDB.flare_text`).
- **EQUIP BEST with no order** (`plan_best_power`) keeps a set at the bonus step it has reached. `_set_step` counted steps only to 4, so a fifth piece could be traded away. It now counts to 5.
- **Words**: the CRAFT FOR THE ORDERS line, the guide and a tooltip said "up to 4". They now say up to the count the order asks for, 5 for an ad.

The order's own count, plan, crafting and PUT IT ON already used `BuildAds.set_need`, which was right.

## The Showroom, flown again

All 36 builds, on the game as it stands (no balance change in this release or in v0.9.71). Six kits a build: T5, T4, and T5 without its exotic, its keystone, its set, its affixes. Three seeds (601, 602, 603; two before). 648 runs, every one ended in a death, none stuck.

- T5: mean 32.1, 26.2 to 36.7 (was 32.0, 25.0 to 37.0).
- T4: mean 27.4, 21.8 to 33.3.
- What a part is worth on average, in threat levels held: set 6.1, keystone 4.1, affixes 4.0, exotic 3.6. These were last measured in v0.9.42.
- The ads now carry these runs' T4 and T5 figures, exotic gain and channels. Channels under 5% are left off an ad, and an ad shows four at most.

| build | T4 | T5 | T5 change | exotic | keystone | set | affixes | channels |
|---|---|---|---|---|---|---|---|---|
| bandolier_thermite | 21.8 | 26.2 | +1.2 | 1.7 | 1.0 | 3.1 | 2.6 | burn:gun 41%, reaction 25%, burn:reaction 20%, exotic 14% |
| oven_mitts_rad | 24.9 | 29.3 | +0.5 | 4.5 | -2.6 | 9.1 | 1.5 | burn:gun 100% |
| last_call_rad | 23.0 | 29.5 | -0.2 | 0.5 | 4.4 | 3.3 | 2.8 | flash 100% |
| boiler_room_hooch | 24.2 | 29.6 | +0.0 | 1.1 | 3.5 | 6.1 | 3.6 | burn:gun 74%, exotic 26% |
| potluck_hooch | 23.4 | 29.7 | +1.3 | 2.7 | 2.6 | 6.6 | 6.7 | burn:reaction 40%, burn:set 27%, reaction 16%, burn:gun 16% |
| nutcracker_ion | 24.1 | 30.0 | +0.6 | 1.4 | 5.5 | 5.8 | 4.9 | burn:gun 65%, set 33% |
| potluck_fryer | 25.6 | 30.3 | -0.5 | 5.3 | 3.0 | 6.8 | 5.2 | burn:set 59%, burn:gun 37% |
| moonshine_run_rad | 22.6 | 30.8 | -0.1 | 2.1 | -0.7 | 9.2 | 5.0 | reaction 58%, burn:gun 42% |
| test_kitchen_rad | 24.0 | 31.0 | -0.4 | 0.8 | 8.5 | 9.3 | 8.7 | reaction 91%, burn:gun 8% |
| hellmouth_napalm | 28.3 | 31.1 | +0.2 | 8.0 | 1.7 | 6.4 | 4.2 | burn:gun 100% |
| boiler_room_lard | 28.1 | 31.3 | +0.2 | 9.3 | 2.0 | 3.4 | 1.6 | burn:gun 100% |
| last_call_fryer | 23.2 | 31.3 | +0.0 | 5.1 | 5.1 | 6.5 | 7.7 | reaction 50%, burn:gun 50% |
| meltdown_hooch | 26.4 | 31.5 | +0.0 | 3.0 | 3.1 | 5.3 | 4.0 | flash 97% |
| hot_plate_thermite | 28.3 | 31.7 | +0.2 | 2.5 | 1.7 | 3.5 | 2.7 | burn:gun 94%, burn:set 6% |
| meltdown_ion | 29.9 | 31.8 | +0.0 | 2.5 | 2.4 | 4.8 | 2.8 | burn:gun 100% |
| tesla_ion | 29.5 | 32.1 | +0.1 | 0.6 | 3.7 | 8.2 | 3.4 | burn:gear 43%, burn:gun 41%, exotic 16% |
| tesla_hooch | 27.2 | 32.1 | -0.1 | 2.5 | 2.4 | 6.1 | 4.2 | flash 97% |
| whole_hog_thermite | 28.8 | 32.1 | -0.3 | 1.6 | 8.0 | 3.9 | 5.5 | flash 87%, exotic 13% |
| grease_thermite | 27.6 | 32.2 | +0.0 | 2.9 | 6.0 | 4.8 | 3.9 | flash 100% |
| glacier_thermite | 26.7 | 32.4 | +0.0 | 6.1 | 5.8 | 5.8 | 5.4 | flash 100% |
| grease_napalm | 31.3 | 32.5 | +0.0 | 2.8 | 5.8 | 1.3 | 1.9 | flash 100% |
| slow_cooker_thermite | 26.8 | 32.5 | -0.1 | 4.0 | 6.3 | 5.7 | 3.9 | flash 100% |
| glacier_napalm | 26.7 | 32.6 | -0.1 | 1.2 | 6.4 | 5.4 | 3.6 | flash 100% |
| nutcracker_thermite | 24.2 | 32.6 | -0.1 | 3.9 | 7.5 | 6.9 | 7.8 | set 57%, flash 43% |
| oven_mitts_lard | 29.4 | 32.6 | +1.9 | 4.5 | -0.3 | 10.6 | 2.1 | burn:gun 97% |
| moonshine_run_lard | 24.8 | 32.7 | +0.0 | 3.5 | -0.1 | 8.3 | 4.7 | reaction 53%, burn:gun 36%, burn:reaction 11% |
| hot_plate_napalm | 32.7 | 33.1 | -0.2 | 8.9 | 0.1 | 0.6 | 0.1 | exotic 87%, burn:gun 11% |
| bandolier_napalm | 24.2 | 33.3 | +0.0 | 9.5 | 6.7 | 8.5 | 6.3 | burn:gun 63%, reaction 37% |
| whole_hog_napalm | 32.3 | 33.4 | -0.4 | 1.5 | 8.0 | 1.1 | 3.1 | flash 100% |
| test_kitchen_fryer | 26.6 | 33.6 | -0.1 | 3.3 | 9.7 | 9.3 | 8.6 | reaction 91%, burn:gun 9% |
| slow_cooker_lard | 29.5 | 34.0 | +0.8 | 2.6 | 6.0 | 4.4 | 1.6 | flash 100% |
| deep_fryer_fryer | 32.5 | 34.2 | -0.7 | 3.7 | 2.2 | 10.7 | 2.9 | burn:gun 100% |
| freezer_napalm | 32.7 | 34.6 | -0.2 | 3.3 | 6.3 | 7.1 | 1.9 | burn:gun 52%, blast 46% |
| hellmouth_hooch | 29.0 | 35.0 | +0.0 | 2.5 | 5.8 | 7.0 | 2.3 | exotic 56%, burn:gun 44% |
| freezer_ion | 33.2 | 36.5 | +0.6 | 4.7 | 3.7 | 11.5 | 2.9 | blast 65%, burn:gun 31% |
| deep_fryer_lard | 33.3 | 36.7 | -0.3 | 6.0 | 5.0 | 5.0 | 4.6 | flash 100% |

The exotic, keystone, set and affixes columns are the T5 figure less the figure with that part taken out.

## What stands out

- Bandolier Thermite is still the weakest ad.
- The keystone costs Oven Mitts Rad 2.6 levels: the build holds more with a plain part in that slot. On both Moonshine Run builds, Oven Mitts Lard and Hot Plate Napalm it is worth about nothing (-0.7 to +0.1).
- Hot Plate Napalm is its exotic: set, keystone and affixes together are worth under one level.
- The T4 to T5 step runs from 0.4 (Hot Plate Napalm) to 9.1 (Bandolier Napalm).
- With three seeds a figure still moves: the nine builds that moved half a level or more did so with no balance change. Read differences under one level as noise.

## Files

- `tools/balance/ads0972.py` (`fly`, `fill`), `tools/balance/results/ads0972_fly_runs.csv`, `tools/showroom/builds0972.json`.
- `scripts/data/build_ads.gd` rewritten by `make_ads.py builds0972.json`.
- `scripts/ui/showroom_tab.gd` (`_bonus_desc`, the lists), `scripts/autoload/game_state.gd` (`_set_step`).
- `tests/v0972_test` (13 checks). Full suite: 111 tests ran, 0 bad lines.

## Open items carried over

Bandolier Thermite, the keystones that cost their builds, weak mutations, Cracked Open short of par, orphan mechanics not placed on exotics, the Showroom pool of 60 and the kit re-search (parked with balance), art (parked).
