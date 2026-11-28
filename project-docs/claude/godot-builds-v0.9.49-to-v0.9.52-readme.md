# Godot builds v0.9.49 to v0.9.52

Four builds made in one session, after v0.9.48. Each has a `versions/v0.9.NN` branch and a Windows release.

## v0.9.49: the cats, redrawn (art only)

- Ten coats cut from the user's cycle sheet (12 cats x 8 frames of 128 px): sit, high five, sit turned right, two steps right, sit turned left, two steps left. The counter cat uses all eight.
- Pipeline `tools/art_pipeline/cats_v0949.py`; sources in `art_src/cats_v0949` (the two large sit and high-five sheets are kept cut out at full size in `native/`, unused in game).

## v0.9.50: cat high fives, from scratch

Survey: artifact "Cat High Fives Survey", db doc `survey/cats0949`, 24 of 24 answered.

| Q | Answer | Built |
|---|---|---|
| A1 | A side income that keeps pace | yes |
| A2 | Scale with best threat | Sprinkles and materials scale with a moving average of what your runs bring, held at its highest (`haul_best`); the game has no model of income by threat. Other rewards scale with best threat. |
| A3 | A common cat is about 3% of a run | `Balance.CAT_SHARE` |
| A4 | By hand pays more | x1.5 (`CAT_HAND`) |
| B1 | Each coat has a small table | `WorldDB.CATS[coat]["pays"]` |
| B2 | Sprinkles, materials, ingredients, favor, exotic material, keystone, a part, Shards, run boosts | all nine |
| B3 | Cinder cat offers three; the Malevolent part is random | keystone / exotic pile / random Malevolent part |
| B4 | Parts go through a loot filter | source `cats` in `LOOT_SOURCES` |
| B5 | Boosts last one run, stack to a cap | cap 5; MEAT +20% raw meat value, SALVAGE +1 part |
| B6 | Over the cap pays Sprinkles | materials already sold on overflow; a boost over the cap pays Sprinkles |
| C1 | Add both spare cats | Crimson and Cyclops: twelve coats |
| C2 | Rename after the art | Persian, Tabby, Moss, Six-eyed, Sphynx, Siamese, Blue, Crimson, Veined, Cyclops, Spirit, Cinder (ids unchanged) |
| C3 | The match is fine | kept |
| C4 | Rare coats likelier with progress | x2 at best threat 30, x3 at 60 |
| C5 | Arrival as now | unchanged |
| C6 | One lure a coat, unlocked when met | `lure_<coat>`, `cats_met` |
| C7 | A golden visitor | 1 arrival in 40, 60 s, worth 10 high fives |
| D1 | Machine levels | 3 levels: 0.5, 0.75, 1.0 of the arrival rate |
| D2 | Sets rare coats aside | shelf of 3; stops only when full |
| D3 | Offline as now | unchanged (no golden cat while away) |
| D4 | Hire the front cat | unchanged; a shelved cat goes to the front |
| D5 | Knacks follow the coats | Crimson +50% crates; Cyclops +25% meat and crates |
| D6 | Reward pops up over the cat | yes |
| D7 | Keep saves | old lures map over; the ten old coats count as met |

Not built: boosts are shown at the counter and on the result screen, not on the map before a run.

## v0.9.51: the 8-BALL tab (the rest of the 8-Ball survey)

- The AUTOMATION tab is renamed 8-BALL and has three pages: INSTRUCTIONS, ORDERS, LOOT FILTERS. It replaces the tab rather than adding a ninth.
- The crew has one list (`cat_goals(0)`); a goal is any cat's or pinned to one (`g["pin"]`).
- KIT: AUTO on an instruction: strongest kit (`plan_best_power`) and the best fuels for the map's theme (`fuels_for`).
- FEAST and PICK on an instruction.
- ONLY WHEN is a list and includes materials under 25% or over 75% of the cap.

## v0.9.52: new icons and frames (art only)

- 58 icons at 96 px with mipmaps, the four button states, panel, slot, spot, inset, tooltip and cursor, from five sheets. Pipeline `tools/art_pipeline/icons_v0952.py`; sources in `art_src/icons_v0952`.
- Frames keep their old sizes; their stretched strips are flattened so the art does not streak.

## Tests

Each build has `tests/v09NN_test.gd`. Known: `v0711_test` fails on its long-standing nozzle check; `v070_test` has one check that fails now and then (a hired cat's random trait); `v066` and `v074` fail only when the suite runs in parallel; `v04_test` and `display_test` are not run.
