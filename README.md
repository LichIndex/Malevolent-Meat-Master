# Malevolent Meat Master

A Godot 4 build of the *Flamethrower Extraction* design doc (v0.1). You play a mutant pig butcher with a flamethrower. He stands his ground on the left, coats an endless mutant horde in burning stacks, sells the BBQ off-screen and gambles the proceeds on surviving the extraction countdown.

Placeholder art: stylised post-apocalyptic pixel art. The art is built to be swapped later; see **ART_GUIDE.md**.

## Opening it

1. Install **Godot 4.4 or newer** (standard build, no .NET needed). Tested on 4.4.1 and 4.7.2.
2. In the Project Manager choose **Import**, then select `project.godot` in this folder.
3. The first open imports all the art, which takes a few seconds. If a newer Godot asks to upgrade the project, accept.
4. Press **F5** to play.

The renderer is *Compatibility* (OpenGL), so the game runs on almost any GPU and can export to the web.

## Controls

| Action | Input |
|---|---|
| Aim | Mouse (or **W/S**, **↑/↓**) |
| Burn (hold) | **Left mouse** or **Space** |
| Call the meat wagon (extract) | **E** |
| Pause / abandon run | **Esc** or **P** |

The input actions are registered in code (`scripts/autoload/controls.gd`). Define an action with the same name in *Project Settings → Input Map* and your binding wins.

## The loop

1. **Smokehouse (hub):** equip a fuel line, tank, nozzle, fuel and armour. Craft parts, buy fuels and armour, buy upgrades.
2. **Enter the wastes:** mutants walk in from the right. Aim the cone and hold fire. Each propellant unit puts **one burn stack on every enemy in the cone**. There is no direct damage.
3. Stacks tick every 0.25 s and expire on their own timers, with no cap. Dead mutants sometimes drop BBQ meat, which sells automatically into your **unsecured** total.
4. Press **E** whenever you like and survive the 30 s countdown. The meat wagon arrives and your proceeds and any salvage crates are **secured**.
5. Die first and the unsecured proceeds and salvage are lost. Core HP is always **10**.

## Project layout

```
project.godot
data/art_manifest.gd         <- every sprite, font and sound path (swap art here)
scripts/
  autoload/                  Art (art registry), Sfx, GameState (save + loadout math), Controls
  data/
    balance.gd               <- ALL tunable numbers (one place)
    item_db.gd               <- fuel lines, tanks, nozzles, fuels, armour, qualities, affixes, upgrades
    enemy_db.gd              <- mutant types, pools, speeds, spawn weights
  run/                       run.gd (controller), player, flamethrower, enemy, burn_stacks, hud, damage numbers
  ui/                        title, hub (Smokehouse), theme, pixel bar
scenes/                      title.tscn -> hub.tscn -> run.tscn
assets/                      sprites/, fonts/, audio/ (all generated placeholders)
tests/                       headless test scenes (see below)
tools/placeholder_art/       Python that generated the placeholder art, font and sounds (Godot ignores it)
```

The save lives at `user://meatmaster_save.json`. On Windows that is `%APPDATA%\Godot\app_userdata\Malevolent Meat Master\`. To wipe it, use the title screen's **Wipe save** button.

## Provisional design decisions

The design doc leaves several questions open (§15). To make the game playable, this build picks an answer for each one. Every number below lives in `scripts/data/balance.gd`, `item_db.gd` or `enemy_db.gd`, so each answer is a single edit.

| Open question | What this build does |
|---|---|
| **DoT timing** | One global tick every **0.25 s**. A new stack first ticks on the next global tick. Each stack lives **3.0 s** × the fuel's burn multiplier × (1 + Sticky affixes) and expires on its own. You can't change gear mid-run. |
| **Damage math** | Tick damage = the sum of all live stacks' damage. Stack damage = fuel base × (1 + Potent affixes). Pools drain **shield → armor → health**. Raw damage left over when a pool breaks is re-multiplied by the next pool's fuel modifier. The fuel modifier is the final multiplier, as in the doc. |
| **Fuel economy** | The tank starts each run full. In a run, fuel regenerates **only while you aren't firing** (after 0.75 s), at 5/s base, +1.5/s per *Backyard Still* level, plus Recycling affixes. Holding the trigger on an empty tank sputters. All fuels burn at the same rate. |
| **Where burn duration lives** | On fuels (a burn multiplier) and on the **Sticky** affix, which can roll on any crafted or found part. |
| **Nozzle range** | Every nozzle trades cone width against reach: a wide cone reaches less far. Nozzle quality improves range. |
| **Itemisation** | Parts are **crafted** at the Workbench: you pay the cost and roll a quality (Junk ×0.85 → Malevolent ×1.5 to the main stat, with 0–3 affixes). They are also **found** in salvage crates mid-run, which get better with threat. Scrap a part for 35 % of its cost. Fuels and armour are bought once and kept forever. |
| **Loot on death** | Salvage found during a run is lost on death, like proceeds (`FORFEIT_SALVAGE_ON_DEATH`). |
| **Enemy scaling** | Threat goes up by 1 every 30 s. Enemy pools grow ×1.17 per threat level (compounding) and speed +2 % per level (up to ×1.6). Spawns speed up and come in packs. New types phase in: Skitter at T1, Glowbag (shield) at T2, Scrapper (armor) at T3, Tumor Hulk at T6. |
| **Rewards** | 45 % meat drop chance. Value = $4 × the enemy's meat multiplier × (1 + 20 % per threat level) × the *Butcher's Contacts* bonus. There is one currency. |
| **Armour** | Pools and regen respect the doc caps (10 temp HP, 2/s), with bigger pools regenerating slower. Only a full temp-HP pip absorbs a hit. Regen pauses 2 s after a hit. |
| **Idle features** | None: no auto-fire and no offline earnings. |

There are three between-run upgrades: **Backyard Still** (fuel regen), **Workbench** (better craft odds) and **Butcher's Contacts** (meat price). None of them is a direct damage upgrade, following the doc's "progression comes from equipment" pillar.

## Tuning cheatsheet

* The run is too easy or too hard: change `DURABILITY_GROWTH`, `SPAWN_INTERVAL_*`, `THREAT_INTERVAL`.
* Income is too slow or too fast: change `MEAT_DROP_CHANCE`, `MEAT_BASE_VALUE`, `MEAT_VALUE_PER_THREAT`, and part `cost` values in `item_db.gd`.
* Fuel feels too tight: change `FUEL_REGEN_BASE` or `FUEL_REGEN_DELAY`, or tank `capacity`.
* Extraction tension: change `EXTRACTION_TIME`.

## Tests

The headless test scenes in `tests/` write to `user://test_save.json` and never touch your real save:

* `state_test.tscn`: crafting, equipping, scrapping, shops, upgrades, banking, save/load and stack expiry.
* `hub_test.tscn`: clicks through every Smokehouse panel and action.
* `smoke_test.tscn`: a bot plays a run, extracts and checks that the money was banked.

To run one, open it and press **F6**, or use the command line:

```
godot --headless --path . --fixed-fps 60 res://tests/smoke_test.tscn
```
