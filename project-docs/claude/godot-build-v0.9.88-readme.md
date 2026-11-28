# Godot build v0.9.88: parts are built, materials are hunted

Released 23 November 2026. One release holds the loot overhaul as far as it is built and the balance work
from the Balance, Follow-up and Recipe surveys (Follow-up Survey E2). **Balance changed a great deal.**

Decisions behind it: `design-decisions-v0987-balance-and-loot-surveys`, `design-decisions-v0988-follow-up-survey`,
`design-decisions-v0988-recipe-survey`, the page `recipe-table-v0988-loot-overhaul`.

## The loot overhaul: what is in

- **No part drops**, from anything. Meat, commons, ingredients and exotic materials drop as before.
- **38 named materials** (`scripts/data/recipe_db.gd`):
  - 5 mutant materials, each kind of mutant its own: 1 kill in 20, 20, 15, 15 and 5.
  - 16 place materials: that place's elites, 0.6 a threat level, carried by the next elite killed.
  - 16 trophies: that place's boss, every time. Bosses come every 5 levels from threat 5.
  - Black Ichor: any boss, 1 in 4; 1 in 2 from threat 30; always from 40.
  - From threat 30 every one drops in twos, from 40 in threes. Banked like exotic materials. No cap.
- **Recipes:**
  - Lane part: built at T1, raised a tier at a time (BUILD T3 FROM THIS PART, in Refine). Steps to T3, T4, T5
    ask 3, 6, 9 of the slot's mutant material on top of the old cost.
  - Set piece: the same, from its set's home. T1 1 place material; T2 2; T3 3 and 9 mutant; T4 6 and 18;
    T5 3 trophies, 9 and 27.
  - Keystone: built. 5 trophies and 15 place materials of its theme, 45 mutant, 1 Black Ichor.
  - Mutation: chosen from a list; 9 of its mutant material.
  - Boss's mark: 1 trophy, 3 place, 9 mutant. +10% for the kit against that theme's pool (+4% all three, Balanced).
  - Greater roll: 1 Black Ichor, into one affix.
  - Scrap gives back half of the named materials. Every lane can be built from the first day.
- **A build's bill of materials.** Its plan lists what it lacks, scarcest first; the 8-Ball flies where the
  first drops, builds at T1, builds the keystone, raises a tier at a time, names its mutations.
- **The 8-Ball's A KEYSTONE instruction** flies for what that keystone's recipe lacks and builds it.
  A PART HUNT has nothing to hunt and says so.
- **The Map's place panel:** what the elites and the boss drop, what you hold, what your builds need there.
- **The cats bring materials** (trips, hired coats, strays, the Cinder cat's offers, the MATERIAL boost):
  the table is in `design-decisions-v0988-recipe-survey`. Cats hold 34 at the top of Crew Training.
- **Old saves:** parts stay; every lane known; CRAFT FOR THE ORDERS comes on once; a note says what changed.
- **The guide:** a new section, Starting out > Materials and recipes, drawn from the game's tables.

## The loot overhaul: what is not built

- The loot filter, ONLY UPGRADES, the drop queue, the stash cap and the featured slot's pick are still in the
  menus and the code, with nothing left to do.
- The FIGHT button does not name the material it flies for. The run summary does not say how far a run's
  materials bring MY BUILD. The Map's pins carry no marks.
- No list at the Workbench to build a keystone by hand.
- **The amounts are a first setting.** No unattended career has been flown with them. How long a finished
  build takes is not measured. `RecipeDB.SCALE` moves every amount.
- Many older pages of the guide still describe salvage and the loot filter. The new section says it
  overrules them.

## Balance: what changed and what it measured

The 36 Showroom builds as finished kits, six seeds each, from threat 20.

| Change | Measured |
|---|---|
| Bosses sized from the middle of the place's mutants; a mutator three times at most | One build over six seeds spans 3.4 levels (5.5) |
| Ten weak mutations raised (Opportunist +90%, Overkill x6, Deadeye 20, Pent-Up +100% to +300%, Volatile 30% and 3%, Steady Aim 36, Primed +180%, Culling 30%, Toxic 7, Anvil 12) | Each about +0.3 |
| Backfire lands 5 seconds of the gun's flow; a landed stack as strong as a fired one | +0.3 |
| A Flashpoint kill sets off Toxic, Volatile, Overkill | +0.4 to +0.7 on Flashpoint builds |
| Grease Fire's splash on a flash kill | No gain, no loss |
| Feeding Frenzy: Bloom's lines, streak held 6 s | +2.9 over the plain Bloom nozzle (it was -1.0) |
| The Jelly Sieve at 15% and +40% | Its build 51.8 to 42.9 |
| Bandolier Thermite's new kit (Lance, Flashpoint, Rad and Lard, Bloom and Siphon) | 29.5 to 34.4 |
| Places levelled | Health builds -1.5, Armor -0.4 |

- **The 36 now:** mean about 37.3, from 29.9 (Boiler Room Hooch) to 48.1 (Oven Mitts Rad). By theme: Armor
  37.7, Shield 37.7, Balanced 37.2, Health 36.8.
- **Oven Mitts Rad and Lard are ten levels over the middle** (48.1 and 46.6). Nothing was done about it.
- **Levelling bites harder on unfinished kits:** bare T5 kits at Health places hold 3.4 levels less on
  average (two seeds). A starter kit holds about threat 3 at Sewer Delta, one short of the Swamp Napalm
  still blueprint.
- **The Showroom's lab figures are flown again** (every build bare at T4 and T5, two seeds): T4 29.3 on
  average (27.4), T5 33.7 (32.1).
- The chef waits for the smoker.

## What I had wrong

- The first boss comes at threat 5, not 20 (the lab's flights start at 20).
- Flashpoint's text did name two mutations that do nothing with it.
- **The v0.9.87 balance report mislabelled the Last Call exotics.** Last Call Rad wears Radiation Sickness
  (+2.0). Last Call Fryer wears Fried Stiff (+6.8). Dirty Bomb is on Test Kitchen Rad only (+0.1).
- I predicted six levels lost to levelling for a finished Health kit. Flown: 1.5.

## Checks

- 128 tests pass. New: `v0988_loot_test` (117 checks), `v0988_test` (19).
- One timing check in `v0984_test` (the hands before a run, under 600 ms) read 1,100 ms with four tests
  running at once and 250 to 430 ms alone. It now takes the best of three starts.
- Deep soak, 30 game minutes: 25 runs from threat 35, 1,000 parts, six builds. Deepest threat 38. No part
  dropped. The slowest frame 715 ms (the hands before a run). None of a second or more.

## Not done

- **The score ("holds threat N") is not fitted again.** It is v0.9.87's fit, from before every change here.
- No unattended career with the new recipes.
- Frame cost on a real graphics chip is still not measured.

## For the next builds

- `docs/LOOT_OVERHAUL_BUILD.md` in the repo has the plan and what is left, by compartment.
- Lab stages: `tools/balance/bal0988.py` (final6, grease, level, sieve2, bt_ad, lab_all, lab_lev).
- The Showroom's ads: `tools/showroom/make_ads.py` from `builds0988.json`.
- `Balance.PART_DROPS = 1` switches the old part drops back on, for the tests of what is still to be removed.
