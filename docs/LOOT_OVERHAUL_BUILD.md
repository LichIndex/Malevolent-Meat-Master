# The loot overhaul: build plan and progress

Parts are built, materials are hunted. One release with the v0.9.88 balance work (Follow-up Survey E2).
Decisions: `claude/design-decisions-v0987-balance-and-loot-surveys`, `claude/design-decisions-v0988-follow-up-survey`,
the recipe table `claude/recipe-table-v0988-loot-overhaul` and its survey (`survey/recipes0988`).
The numbers and names live in `scripts/data/recipe_db.gd` (RecipeDB); `tools/loot/recipes.py` draws the page.

**Nothing in the recipe survey changes the structure below, only RecipeDB's tables.**

## What was decided (short)

- No part drops, from anything (A1). One switch: it all changes in one release (A3).
- 48 materials: 3 commons (as now), 5 mutant, 16 place (elites), 16 trophies (bosses), Black Ichor, 7 exotic (as now).
- 1 : 3 : 9 in drops and in recipes. Depth gives more of a drop, never a better one.
- Lane parts: T1, T2 commons; T3 to T5 also the slot's mutant material.
- Set pieces: the home's material; T3 and T4 3 : 9; T5 all three. Favor still buys the blueprint.
- Keystones are built: theme trophies, theme place materials, mutant, Black Ichor. Exotics as now.
- A built part rolls as now; Refine fixes it but cannot raise a tier. Building the next tier uses up the
  old part; quality, affixes, mutation, temper and mark carry over.
- Boss marks: one a part (lane parts and set pieces), by the boss's theme (+10% against that pool; Balanced +4% all).
- Each mutation asks for a mutant material. Black Ichor sets a greater roll into one affix.
- The Map marks what MY BUILD needs, with a list. The 8-Ball flies where the scarcest missing material drops
  and builds a piece the moment its materials are in, for every build. The FIGHT button names place, material,
  count and piece.
- Goes: the loot filter and its rules, ONLY UPGRADES, six parts a kill, the one-copy rule, stash-full scrapping,
  the drop queue, the stash cap. SCRAP SHOWN, LOCK SHOWN, UNLOCK SHOWN stay. Scrapping returns half.
- The feed shows only Black Ichor and trophies, with a sound. The run summary lists materials and how far each
  brings MY BUILD.
- No cap on named materials. Cats bring named materials at a lower rate. No trading.
- Old saves: every part stays; spares scrap into the new materials.
- With it: places levelled (Balance Survey A3), the crew's numbers (B11).

## Compartments

Each is built with its own test file and the full suite kept green (old tests for removed features go with them).

1. **Materials and drops.** RecipeDB. `GameState.named` (id -> count, saved). A run wins `named` (kills by
   kind, elites on a credit of 0.6 a level, a boss's trophy, Black Ichor), banks it like exotic materials
   (death loss, the drops multiplier). Part drops off everywhere: run crates, boss hoards, crew trips, strays,
   the Cinder cat's offer.
2. **Recipes and the Workbench.** Costs name materials (`can_afford` / `pay` know them). Build a lane part or
   a set piece at its lowest tier; BUILD NEXT TIER (Workbench) replaces FORGE UP (Refine). Keystones built.
   Mutation asks its material. Greater roll from Black Ichor. Boss marks (item field `mark`, the kit's pool
   multipliers). Scrap returns half of what went in.
3. **The bill of materials.** For a build (a Showroom ad or MY BUILD): what is missing, where each thing drops.
   The Map's marks and list. The 8-Ball's choice of place and its auto-build. The FIGHT button's line.
   The run summary's "how far".
4. **What goes.** The loot filter (state, rules, UI), ONLY UPGRADES, six parts a kill, one copy, stash-full
   scrapping, the drop queue, the stash cap, salvage tables, orders as keep lists.
5. **The crew.** Named materials on trips; coats, traits and strays rewritten; cats hold deeper.
6. **Places levelled.** WorldDB growth; flown; the Health places' builds looked at.
7. **Old saves.** Load: filter rules and keep lists dropped; a scrap of an old part pays in new materials.
8. **The guide, the Showroom's text, the tests, careers.** Unattended careers before and after; one number
   scales every amount until a finished build takes what it takes today. Reported before release.

## Where things are in the code

- Drops in a run: `scripts/run/run.gd` `_drop_loot` (meat, commons `mats`, `ings`, `exo`, boss hoard, salvage
  crates into `salvage`); the result dict near the end of run.gd (`"exo_mats": exo.duplicate()`).
- Banking: `game_state.gd` around `var exo_gain: Dictionary = result.get("exo_mats", {})` (death loss
  `lost_share`, `econ_mult("drops")`); `add_exo_mat`; `can_afford` / `pay` take cost dicts keyed by material.
- Building: `craft_cost`, `craft_lane`, `craft_set_piece`, `craft_exotic`, `forge_up*`, `mutate*`, `temper*`,
  `scrap_value` / `_scrap_gains`; UI `scripts/ui/workbench_panel.gd`, `craft_tab.gd`, `refine_tab.gd`.
- Loot filter: `loot_*`, `*_filter*`, `salvage_by_filter`, `trim_stash`, `_loot_rules_save/load`; data
  `scripts/data/loot_rules.gd`; UI in `loadout_tab.gd` and `automation_tab.gd`.
- Orders and the 8-Ball: `orders()`, `order_*`, `_order_after_run`, `craft_for_ad`, `eightball*`, goals.
- Crew: `_crew_drop`, WorldDB.CATS / CREW_PERKS / CREW_TRAITS.
- Map: `scripts/ui/map_tab.gd`. Run summary: `scripts/run/hud.gd` (the result screen).

## Progress (23 November, released as v0.9.88)

- [x] 1 materials and drops: RecipeDB, `GameState.named`, a run's drops (`_drop_named`), banking, the result
  screen's MATERIALS line. `Balance.PART_DROPS = 0` gates crates, the boss's keystone and a cat's salvage
  (1 = the old rules, for the tests of what is still to be taken out).
- [x] 2 recipes: `step_cost`, `build_cost`, `craft_cost`, `set_piece_cost`, keystones built, BUILD NEXT TIER,
  chosen mutations, boss marks (`bmark`), greater rolls from Black Ichor, scrap returns half. Every lane known
  from the start (`_starter_lanes`, Recipe Survey D5).
  Still to do: a Workbench list to build keystones by hand; the set piece card's text.
- [~] 3 the bill of materials: `ad_bill`, `ad_needs`, `cost_needs`, `need_dest`, `needs_by_place`; a build's plan
  lists the materials it lacks; the 8-Ball flies for the first; its craft plan builds, builds the keystone,
  raises a tier at a time, names its mutations. The Map's place panel (`_materials_here`). The 8-Ball's
  A KEYSTONE instruction farms and builds (`key_craft`); A PART HUNT is blocked with a reason.
  Still to do: marks on the Map's pins; the FIGHT button's line; the run summary's "how far"; BRING TO TOP
  with materials short.
- [ ] 4 what goes: the loot filter (state, rules, UI), ONLY UPGRADES, six parts a kill, one copy, stash-full
  scrapping, the drop queue, the stash cap, salvage tables, targeted-loot picks (the Map hides them already).
- [x] 5 the crew: trips bring named materials by the hour (`crew_named_rates`, `crew_haul(..., hours)`), coats and
  the Scrounger rewritten, cats hold 34 at the top, strays' gifts (`WorldDB.CATS`: mutant, place, trophy), the
  Cinder cat's offers, the MATERIAL boost.
- [x] 6 places levelled (WorldDB growth; flown: `bal0988.py level`, `lab_lev`).
- [~] 7 old saves: every lane known, CRAFT FOR THE ORDERS on once, a note. Still to do: filter rules and keep
  lists dropped on load (with compartment 4).
- [~] 8 the guide (Starting out > Materials and recipes, and the stale lines of ten sections), the Showroom's ads
  regenerated (`make_ads.py`, `builds0988.json`: Bandolier Thermite's kit, the lab figures flown again), tests.
  Still to do: unattended careers and `RecipeDB.SCALE`; the rest of the guide's old pages; the score's refit.
