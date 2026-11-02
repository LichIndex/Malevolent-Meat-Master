# Malevolent Meat Master: v0.2 (lateral progression)

The second build of the pig-with-a-flamethrower extraction game. v0.1's core fight is unchanged: coat the horde in burn stacks, then survive the extraction countdown. Around it, v0.2 adds the lateral progression systems from the *Lateral Progression Spec*: a buildable Smokehouse yard with fuel stills, a seven-part modular flamethrower with multiple tanks and heat, sauces and three factions with their own tastes, a food truck you drive and park, part effects and sets, and the cat high-five counter.

Art: the HD post-apocalyptic art pack, fitted to the game by `tools/art_pipeline/fit_art.py`, with four cosmetic variants per mutant. Every sprite is swappable; see **ART_GUIDE.md**.

**Balance:** a headless balance lab plays thousands of seeded runs with bots and long careers with long-play bots. **BALANCE_REPORT.md** has the latest results, **BALANCE_LAB.md** the tuning method and how to run it.

**Adding part effects and sets:** they're resource files you edit in the Inspector, with no code needed. See **CONTENT_GUIDE.md**. **CONTENT_CATALOG.md** lists every part, effect and set currently in the game.

## Opening it

1. Install **Godot 4.7.2**, the current stable release (standard build). The project is saved in Godot 4.7 format and is tested on 4.7.2. Older 4.x editors will warn that it was made with a newer version.
2. In the Project Manager choose **Import** and select `project.godot` **in this folder** (`v0.2_lateral_progression`).
3. The first open imports the art. Press **F5** to play.

**It is completely separate from v0.1.** This build has its own project name (*Malevolent Meat Master v0.2*), its own save folder (`MalevolentMeatMaster_v02`) and its own save file (`meatmaster_v02_save.json`). Your v0.1 game and save are never touched. Godot also skips any sub-folder that holds its own `project.godot`, so keeping this folder inside the v0.1 folder doesn't affect v0.1. That was tested.

On Windows the save is in `%APPDATA%\MalevolentMeatMaster_v02\`. The title screen's **Wipe save** button clears it.

## Controls

| Action | Input |
|---|---|
| Aim | Mouse (or **W/S**, **↑/↓**) |
| Burn (hold) | **Left mouse** or **Space** |
| Next tank | **Q** or **mouse wheel down** (wheel up = previous) |
| Pick tank 1 / 2 / 3 | **1 / 2 / 3** |
| Call the food truck (extract) | **E** |
| Pause / abandon run | **Esc** or **P** |

## The loop

1. **Fight.** Pick a destination on the **Map** tab, then press **FIGHT** at the top. Mutants drop **raw meat cuts**, **materials** (Scrap from armor, Chemicals from shields, Mutant Bits from big health pools) and **sauce ingredients**. Sometimes they drop salvage crates, set pieces or a still blueprint.
2. **Extract or die.** If you extract, everything comes home. If you die, the run's raw meat and salvage are lost, and you lose 10% + 5% per threat level (up to 75%) of the run's materials and ingredients.
3. **Sauce.** In **Production → Kitchen**, brew a sauce from a recipe plus ingredients. Each brew makes 20 portions. Put the sauce on raw meat. Raw meat spoils over real time; sauced meat doesn't.
4. **Smoke.** Sauced meat goes into the **smoker** (on the food truck). It cooks *during your next run*: surviving 90 s cooks the whole load, and a shorter run cooks part of it. Die and the load comes out overcooked (×0.6 value).
5. **Sell.** The truck sells cooked meat **in real time, including while the game is closed and while you're fighting**, to whichever faction's turf it's parked on. A sauce close to that faction's taste pays up to 1.5×; a bad one pays 0.6×.
6. **Build.** Spend cash and materials on stills, attachments, parts, sets and devices, then push to tougher destinations.

## The Smokehouse screens

**Loadout.** This shows the assembled pig. The preview rebuilds as you swap parts.
- **Seven part slots:** Fuel Line (flow), Nozzle (cone and range), Tank Chassis (tank mounts), Pump (pressure), Igniter (burn duration), Filter (stack damage), Shroud & Grip (heat capacity and cooling).
- **Tank mounts:** load one fuel per mount, and fit a tank mod to each.
- **Armor.**
- **Stash,** with a filter, and scrap or break-down actions.
- **Full stat panel,** including active set bonuses and behaviors.

**Production.** This is the yard and the shack, with a detail panel for whatever you click.
- **8 still plots:** 2 open at the start. The other 6 open in pairs through three yard expansions.
- **Yard devices:** Storage Shed, Scrap Sifter, Rendering Vat, Sludge Drip (idle material production), Catnip Plant, and the Food Truck garage (smoker, engine, serving counter).
- **Workbench:** CRAFT parts; SETS (buy blueprints with Energy Sprinkles, craft set pieces); REFINE (reroll affixes, raise quality); BENCH (upgrade, quality odds).
- **Sauce Kitchen:** BREW (recipe, ingredient slots, taste dials, live price preview per faction); SAUCES (apply to raw meat); MEAT (raw, sauced, smoker, cooked stock, smoker target, shoggoth); UPGRADES.
- **Freezer:** slows spoilage.
- **Pantry:** ingredient storage.
- **Shoggoth Hatch:** sells raw meat at 0.2×.

**Map.** Four destinations. For each one you can see:
- its health, armor and shield growth per threat level;
- the common mutants there, its material bias, its signature set and any still blueprint;
- your best threat there;
- a **heat dial** (0–5) for tougher mutants and better loot.

**FIGHT HERE** sets where you fight. **PARK THE TRUCK HERE** sets where you sell. The faction section shows:
- today's tastes, including any active fad;
- fatigue;
- reputation and its rewards;
- rare-ingredient purchases.

**Cat counter** (always on the right). Stray cats line up over time and you high-five the one on the counter:
- long-haired cats give cash;
- short-haired cats give materials;
- hairless and mutant cats give ingredients.

Upgrades: a bigger line (queue size), the catnip plant (faster arrivals) and lures (one active at a time triples one coat group).

## Content in this build

| | |
|---|---|
| Fuels / stills | Rendered Lard (Rendering Kettle, starting still), Swamp Napalm (Bog-Gas Fermenter: Sewer Delta, threat 4), Thermite Slurry (Crucible Furnace: Rust Flats, threat 4), Ion Gel (Capacitor Stack: Glow Crater, threat 4), Rocket Hooch (Copper Moonshine Still: Outskirts, threat 8) |
| Destinations | Smokehouse Outskirts (neutral, balanced growth), Rust Flats (armor grows fast; unlocks at best threat 3), Glow Crater (shields; needs truck engine 1), Sewer Delta (health; needs Rust Barons reputation 1) |
| Factions (ideal spicy / sweet / savory) | Rust Barons 4/1/3 (love ribs), Glow Cult 1/4/2 (love belly), Sewer Kings 2/1/5 (love brisket) |
| Sets | Glacier Works → Frost Napalm, Foundry Rig → Molten Slag, Tesla Coilworks → Arc Gel, Grease Fire → Grease Bomb, Hellmouth (rare: stacks stop expiring in the cone) |
| Affixes (numeric part effects) | Sticky, Potent, Recycling, Bulging, Pressurized, Cooled, plus fuel-only Greasy (Lard), Boggy (Napalm), Molten (Thermite), Ionized (Ion Gel), Smooth (Hooch) |
| Behaviors (rare part effects) | Spreading, Chilling, Toxic, Volatile |
| Recipes | Basic Rub, Backyard Glaze (starter); Baron's Brimstone Rub, Halo Honey Glaze, Royal Marrow Gravy (faction reputation) |

## Choices this build made

The spec marks some numbers as *proposed*, and a few details only came up while building. This build settles them as follows; each answer is one edit in `scripts/data/`.

| Topic | What this build does |
|---|---|
| **Sales during runs** | The truck keeps selling while you fight (the crew minds the counter). Sales made while you were away show as a banner when you return to the Smokehouse. |
| **Partial cooking** | The smoker cooks `survival time / 90 s` of its load (`COOK_TIME`). The uncooked rest goes back to sauced stock if you extract. |
| **Multiple tanks** | One tank per built still, with up to 3 mounts (Strap Frame 1, Twin Rack 2, Triple Cradle 3). Each extra tank costs **−15% flow** (scaled by chassis quality) and **+15% heat per unit**. Swapping takes 0.4 s. |
| **Fuel regen** | The tank in use regenerates only after you stop firing (0.75 s delay); tanks not in use always regenerate. |
| **Heat** | At 80% the gun hisses and flow drops 30%. At 100% you lose 1 temporary HP per second while firing, and once your armor is gone, 1 core HP every 1.5 s. Heat cools after you stop firing. |
| **Still attachments** | Each still has 4 sub-slots (2 regen, 2 tuning) that open at still levels 1–4. Swapping an attachment resets that slot to level 1. Attachments only affect that still's fuel. |
| **Still blueprints** | Reach the listed threat at the listed destination, then extract to keep the blueprint. |
| **Fads** | Every 4 real hours a new 12-hour fad shifts one faction's taste by ±2. Fads depend only on the clock, so offline catch-up and every screen agree. |
| **Fatigue** | Each cut sold adds 2% fatigue to its dominant taste for that faction (max 60%). Fatigue recovers 10% per hour. |
| **Reputation** | Earned only by selling a sauce that fits better than 1.0×. It never raises prices directly. It unlocks Sewer Delta, recipes, rare ingredients and set blueprints. |
| **Neutral market** | The Outskirts pays a flat 0.9× and gives no reputation. |
| **Spoilage** | Raw meat loses 10% of its value per hour, down to a 20% floor. Each freezer level halves the rate. |
| **Storage caps** | Each material caps at 150 (+150 per shed level). Each ingredient caps at 20 (+20 per pantry level). Run loot can overfill the caps; vats and cats stop at them. |
| **Set pity** | A set blueprint costs 30 Energy Sprinkles. Breaking down a set piece gives 10 + 2 × quality. Hellmouth blueprints need one found Hellmouth piece first, or Glow Cult reputation 4. |
| **Elites** | 1% chance, +0.2% per threat level and +1% per heat-dial level. Elites have triple pools, always drop meat, and have a 40% chance to drop a set piece. |
| **Offline time** | Brewing, vats, spoilage, fatigue recovery, cats and sales all run on real time and catch up in 5-minute steps when you return. |
| **Cat income** | The spec's guardrail is about 5–10% of run income per hour. At the defaults, about 3 cats a minute and roughly $5 per long-haired cat around threat 5, cats stay a small side income. The relevant numbers are `CAT_*` in `balance.gd`. |

**Retired from v0.1:** the Butcher's Contacts upgrade (sauces replace it), buying fuels with cash (stills replace it), the meat wagon (the food truck replaces it) and instant meat sales.

## Tuning cheatsheet

All numbers live in `scripts/data/balance.gd` unless noted.

* **Runs too easy or too hard:** change destination `growth` in `world_db.gd`, plus `THREAT_INTERVAL` and the spawn settings.
* **Income:** change `MEAT_DROP_CHANCE` and `MEAT_VALUE_PER_THREAT`, the cut `base` values in `world_db.gd`, the `FIT_BEST`/`FIT_WORST` taste-fit range, and `SELL_INTERVAL`.
* **Fuel or heat too tight:** change the `STILL_REGEN_*` and `STILL_TANK_*` values, `HEAT_PER_UNIT_SCALE`, the shroud `heat_cap`/`cool` values in `item_db.gd`, and `EXTRA_TANK_*`.
* **Loot rates:** change `MAT_DROP_CHANCE`, `INGREDIENT_DROP_CHANCE`, `SALVAGE_*`, `SET_CRATE_CHANCE`, `ELITE_*` and `HEAT_DIAL_*`.
* **Kitchen pace:** change `BREW_TIME`, `BATCH_PORTIONS`, `COOK_TIME` and `SMOKER_BASE`.
* **Costs:** device costs are in `WorldDB.UPGRADES` (cash is `[base, growth per level]`; materials are per level), still costs are in `fuel_db.gd`, and part costs are in `item_db.gd`.

## Project layout

```
project.godot                  name "Malevolent Meat Master v0.2", own user dir
data/art_manifest.gd           every sprite / font / sound path and anchor point (swap art here)
content/effects/               one .tres per part effect (affix or behavior)   <- add effects here
content/sets/                  one .tres per set, with its pieces and bonuses  <- add sets here
scripts/
  autoload/                    Art, Sfx, Content (loads + checks content/), GameState (save, economy, idle time), Controls
  content/                     EffectDef, SetDef, SetPieceDef, SetBonusDef, EffectMechanics (the resource types)
  data/
    balance.gd                 all tunable numbers
    item_db.gd                 parts, tank mods, armor, qualities, the stat table (effects load from content/)
    set_db.gd                  set lookups (sets load from content/)
    fuel_db.gd                 fuels, stills, attachments
    world_db.gd                materials, destinations, factions, cuts, ingredients, recipes,
                               yard expansions, devices (upgrades), lures, cats
    enemy_db.gd                mutant types and spawn weights
  systems/market.gd            taste fit, fads, fatigue, prices, reputation levels
  run/                         run controller, player, gun_rig (modular sprite layers),
                               flamethrower (tanks + heat), enemy, burn_stacks, run_effects, hud
  ui/                          title, hub, loadout_tab, production_tab (+ workbench_panel,
                               kitchen_panel), map_tab, cat_panel, panel_kit, theme
scenes/                        title.tscn -> hub.tscn -> run.tscn
assets/                        HD sprites (fitted from the art pack), font and sounds
tests/                         headless test scenes (below)
dev/content_catalog.tscn       press F6 to regenerate CONTENT_CATALOG.md
dev/rig_preview.tscn           press F6 to check the assembled pig in six builds and aim angles
dev/balance_lab.tscn           headless batch runner: seeded, visuals-off runs played by LabBot (dev/lab_bot.gd)
dev/progression_lab.tscn       long-play bot: plays a whole career from a fresh save
tools/art_pipeline/            fit_art.py fits new art to the manifest (Godot ignores tools/)
tools/balance/                 the balance lab's Python side: experiments, careers, analysis, tune.py
tools/placeholder_art/         the old placeholder art generators
```

## Tests

The test scenes write to their own save files and never touch your real save.

* `state_test.tscn` (78 checks) covers:
  - stills, tanks and mounts, attachments and expansions;
  - crafting and scrapping, sets and sprinkles, the Frost Napalm transform;
  - market fit, fads and cut preferences;
  - brewing, spoilage and the freezer;
  - the smoker, partial cooking, and death penalties;
  - truck sales and reputation unlocks;
  - cats and lures, idle vats and storage caps;
  - save/load and corrupt-save handling.
* `content_test.tscn` (41 checks) covers:
  - every content file loads cleanly and matches the original tables;
  - the loader rejects broken files with a clear message;
  - the Inspector shows the right fields for each kind and slot;
  - a brand-new effect and set written to disk roll, equip, transform, drop at their home, and vanish cleanly from saves when deleted.
* `hub_test.tscn` tours every tab, spot and sub-tab, then clicks random enabled buttons (default 600; add `-- clicks=1500` for more) to catch UI errors.
* `smoke_test.tscn` runs a bot through a real run, swapping tanks and managing heat, then extracts. Options: `-- strong`, `-- noextract`, `-- dest=rust_flats`, `-- beh=toxic` (the behavior on every strong part), `-- set=grease` (wear a full set).
* `shots.tscn` builds a mid-game save and screenshots every screen. It needs a display.
* `dev/balance_lab.tscn` and `dev/progression_lab.tscn` are the balance lab (see **BALANCE_LAB.md**). They take `-- save=user://x.json` so they never touch your save.

All scripts load and run cleanly under Godot 4.7.2 (the 45 game scripts were checked with zero warnings at the default settings; the balance lab scripts were added after that check). The `.uid` files next to each script are part of the project (Godot 4.4+ convention); keep them alongside the scripts.

```
godot --headless --path . res://tests/state_test.tscn
godot --headless --path . res://tests/hub_test.tscn
godot --headless --path . --fixed-fps 60 res://tests/smoke_test.tscn -- strong dest=rust_flats
```

## Known limits

* All content is placeholder: the art, the sounds, and the numbers marked *proposed* in the spec.
* There is no tutorial. Toasts and panel notes do the explaining.
* Balance has been checked by bots (about 2,400 lab runs and 14 long-play careers), not yet by human long play. The report's recommended changes are not applied. See **BALANCE_REPORT.md**.
