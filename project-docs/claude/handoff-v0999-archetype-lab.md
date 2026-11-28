# Malevolent Meat Master: technical handoff (v0.9.99 shipped, archetype lab in progress)

Written 2026-11-28. Facts were checked against the repo unless marked "not verified".

## 1. Project overview and stack

- **Engine:** Godot 4.7.2 stable, GL Compatibility renderer. **Language:** GDScript only.
- **Game:** a sprite-based incremental game. A pig stands by a truck with a flamethrower and roasts mutants that walk in. Fire is burn stacks that tick; the gun has fuel tanks, heat and flow. Between runs the player builds a gun from seven parts (nozzle, igniter, filter, pump, line, shroud, chassis), sets, keystones, exotics and fuels.
- **Repos:** private source `LichIndex/malevolent-meat-master`; public releases `LichIndex/MMM-Malevolent-Meat-Master`.
- **Release pipeline:** `.github/workflows/windows-release.yml` builds a Windows release on a push to any `versions/v*` branch. Other branches and tags do not trigger it.
- **Shipped:** v0.9.99 (commit `98efc56`). **In progress:** branch `lab/archetypes`, pushed at `c05abbe`, working tree clean.
- **Archive branches:** `archive/workspace-2026-11-28` (loose workspace files, the owner's uploads, this doc) and `archive/wip-0986-lab` (an old lab scratch worktree).

## 2. Architecture

**Folders**

| Path | Holds |
| --- | --- |
| `scenes/` | `main_menu.tscn` (main scene), `hub.tscn` (between runs), `run.tscn` (a run), `ui/` |
| `scripts/autoload/` | The singletons below |
| `scripts/run/` | The run: `run.gd` (2,631 lines: volleys, burn tick, kills, set and lab rules), `flamethrower.gd` (fuel, heat, flow, trigger), `enemy.gd`, `burn_stacks.gd`, `player.gd`, `run_effects.gd`, `run_set_rules.gd`, `run_exotic_rules.gd`, `run_reactions.gd`, `hud.gd`, `lab_bot.gd` (the lab's pilot), fire visuals |
| `scripts/data/` | Static tables: `balance.gd` (static vars and rules), `item_db.gd`, `set_db.gd`, `fuel_db.gd`, `exotic_db.gd` and `exotic_table.gd`, `enemy_db.gd`, `boss_db.gd`, `world_db.gd`, `build_ads.gd`, `recipe_db.gd` |
| `scripts/content/` | Custom Resource classes: `set_def`, `set_piece_def`, `set_bonus_def`, `keystone_def`, `fuel_def`, `archetype_def`, `effect_def`, `effect_mechanics`, `mutator_def`, `tier_table` |
| `content/` | The `.tres` data those classes load: `sets/`, `keystones/`, `fuels/`, `archetypes/`, `effects/`, `mutators/`, `tiers.tres` |
| `dev/` | Headless tools: `balance_lab` (the lab runner), `compile_all`, career and screenshot tools |
| `tests/` | 143 test scenes, one `<name>_test.tscn` plus `.gd` each |
| `tools/balance/` | Python lab drivers (`labcore.py`, `score0986.py`, `builds.py`, `arch_*.py`) and `results/*.csv` |
| `tools/archetypes/` | The rubric data, workbook builders and survey builders (surveys 1 to 15); see its README |
| `tools/shell/` | Compile and test helper scripts (two hard-coded paths to change; see the README above) |

**Autoloads** (project.godot): `Art`, `Sfx`, `Settings`, `Tuning`, `DebugLog`, `Content`, `GameState`, `Controls`, `Music`. `GameState` (15,832 lines) owns the save, the economy and `compute_loadout()`, which turns the worn parts into the run's loadout dictionary. `Content` loads the `.tres` files into the `*DB` tables.

**How systems talk**

- **Data flow:** `.tres` Resources → `Content` → `ItemDB` / `SetDB` / `FuelDB` / `ExoticDB` dictionaries → `GameState.compute_loadout()` → `run.lo` (per-tank profile with a merged `behaviors` dictionary of mechanics).
- **Mechanics are dictionary keys.** A rule is live when a tank's `behaviors` has its key. Sets, keystones, fuels, behaviors and exotics all merge into it (highest value wins). `Flamethrower.mech(key)` reads it from the gun's side.
- **Signals:** `Flamethrower` emits `units_fired(units, tank)`, `ran_dry`, `swapped`, `overheating`, `vented`, `locked`, `burst`; `run.gd` handles `units_fired` in `_on_units_fired` (the volley). `Player` emits `died`, `damaged`. `GameState` emits `changed` (rebuild UI), `ticked`, `kitchen_changed`.
- **Groups** are barely used (one call site). Direct references (`run.player.thrower`, `run.enemies`) are the norm inside a run.
- **Balance rules** are `static var`s on `Balance`, so the lab can override them per job.

**The balance lab**

- `dev/balance_lab.gd` runs headless runs flown by `lab_bot.gd` and writes one result row a run. A job carries `overrides` for fuels, sets, keystones, lanes, behaviors, exotics and `Balance` rules.
- `tools/balance/labcore.py`: `L.job(...)`, `L.run_jobs(jobs, name)`. Results are cached by stage name: rename a stage to refly it after a code change.
- Score: the threat level a finished kit holds until the pig dies, from threat 20, at three places (`junk_bazaar` balanced, `sewer_delta` health, `rust_flats` armor). Seeds differ by about 0.75 level. Target for every kit: 35 at the balanced place.

**Commands**

- Set `GODOT=$HOME/godot/Godot_v4.7.2-stable_linux.x86_64` before any lab script.
- One test: `godot --headless --path . res://tests/<name>_test.tscn` (use a throwaway `XDG_DATA_HOME`).
- Compile check: `godot --headless --path . res://dev/compile_all.tscn`.
- A lab stage: `python3 tools/balance/arch_crowd.py ground6`. About 2.5 s a run.

## 3. Current state

**Working**

- v0.9.99 is released and playable. The lab branch changes no shipped content: every new rule is inert unless content carries its mechanic, and tests assert that none does.
- Full suite: 141 of 143 pass.
- The archetype project: scrap prior builds, define fifteen play archetypes, give each a kit (fuel rule, set lines 2/3/4, five-piece, keystone, exotics, pilot), size each to hold threat 35. Twelve kits are on the target in the lab:

| Archetype | Set, fuel flown | Holds (balanced / health / armor) |
| --- | --- | --- |
| Stacker | Hellmouth, Lard | 34.9 / 33.9 / 28.7 |
| Blanket | Whole Hog, Napalm | 35.8 / 35.0 / 28.2 |
| Flash | Last Call, Hooch | 35.3 / 33.0 / 28.7 |
| Charger | Glacier Works, Ion Gel | 35.2 / 33.0 / 28.4 |
| Hunter | Meltdown, Hooch | 35.1 / 34.6 / 28.4 |
| Slow Burn | Slow Cooker, Rad Syrup | 35.4 / 30.8 / 29.2 |
| Furnace | Boiler Room, Hooch | 35.4 / 35.2 / 29.0 |
| Frenzy | Deep Fryer, Fryer Oil | 35.5 / 35.3 / 28.1 |
| Spreader | Potluck, Napalm | 35.1 / 36.3 / 27.8 |
| Detonator | Grease, Hooch | 35.6 / 35.8 / 27.8 |
| Brawler | Oven Mitts, Lard | 35.2 / 32.8 / 33.0 |
| Warden | Freezer, Lard | 35.5 / 34.3 / 30.6 |

**Unfinished**

- **Nothing from the lab is in the game.** The kits exist only as lab overrides in `tools/balance/arch_*.py`. Moving them into `content/*.tres`, card text, the wiki and the build ads has not started. All numbers are "working numbers for review"; the owner has not signed off the final sizes.
- Three archetypes have no kit: Breaker (Target), Reactor and Combo (Two fuels, with a 42-cell fuel pair effects grid).
- Open pieces: the Stacker's Gusher, the Flash's own behavior and pilot, the Detonator's five-piece and exotic, the Spreader's Contagion, the Warden's keystone (its fuel rests on the exotic Rendering), Gatling Drum's home, the hybrid sets.
- Survey 15 (Ground family) is published and unanswered.

**Where the decisions are**

- claude.ai Project docs: `claude/design-decisions-v0999-archetype-survey-1.md` to `-14.md`, and three `claude/lab-round-v0999-*.md` docs. Each holds the choices made and the lab numbers behind them.
- Rubric sheet "Play archetypes: the rubric" (a claude.ai artifact): one tab a family, plus every survey answer.
- Process agreed with the owner: each change is flown in the lab first, then offered in a survey with what it measured. No release until every kit is done, then one release with all of them. Balance numbers are not applied until the owner has reviewed them.

## 4. Active bugs and blockers

- **`tests/display_test`** fails headless (needs a window). Old, expected.
- **`tests/v04_test`** times out (rc 124, 101 checks pass before it). Stale since before this work; cause not investigated.
- **Kick stun-lock (in shipped v0.9.99).** `exo_hooch_chassis_3` kicks every 50 units with a 0.4 s stun and no limit (`run_exotic_rules.gd`, `x_kick`). A gun pouring about 40 units a second stuns nearly every second: the Detonator kit held 40.3 with it against 35.6 without. Lab fix exists (`x_kick_rest` 2.0: no stun again on the same mutant for 2 s) but is not in content.
- **Second Helping has no tank condition.** `Balance.T5FX_DEF["low"]` is `{"mult": 2.0, "free": 1.0}` with no `"when"`, so the five-piece of Slow Cooker and Glacier Works fires at any tank level. A comment in `balance.gd` says "the tank under half". Card and code agree; only the comment is stale. The owner chose to keep the behavior.
- **Meltdown's text says "beyond 300 px"** but `Balance.FAR_FROM` is 450. Not verified beyond the set's `.tres` text.
- **No blocker stops work.** There are no open script errors: `compile_all` reports 270 scripts, 0 failed.
- Lab-only gaps: no checks yet for the Spreader's sharing (`pk_share`) or Kick's two lab rules.

## 5. What we already tried (do not repeat without changes)

**Method findings**

- A finished one-tank gun is short of fuel (regen about 40 units a second against flow of 130 to 440). A "keeps it running" piece must feed fuel or it does nothing. Extra flow that costs fuel is worth nothing (the Frenzy: 0.8 levels).
- Measure a piece against the kit without it, not on top of a kit already near its ceiling.
- An exotic part is weaker than the T5 set piece it replaces (sheet damage x0.83 on the filter, x0.90 on the pump, x0.53 on the line).
- A keystone part has no lane and costs its slot's lane: nothing on the igniter, up to 4.5 levels on the shroud. Making it a T5 part changes nothing (`Balance.KEY_SCALES`, lab only).
- Fuel feedback is a cliff. The Brawler at half its fuel back is on the target; at 80% it holds 45. The Frenzy either takes off to its streak cap or never does.
- The shipped kill streak never drains in a finished run (it averages about 1,000 points), so any streak cap is a flat bonus. The lab streak leaks 7% of itself a second.

**Pieces flown and found dead or broken**

- Stacker: Lard's pour as flow, Gusher (flow on hold, heat relief, carry on a kill, splash), Banked Fire, x2 at 1,000 stacks (duplicates Well Done).
- Blanket: Clings as "last stack stays", Catching, Seeps Through as seeping, Glob Launcher without its x3, Sprinkler (cost a level), fuel trickle per mutant alight.
- Burst: the Flash's fresh-target line and execute (an execute dealing 1e12 damage was carried by Overkill to everything nearby), Charger overfill, faster fill, today's Cold Start.
- Range: Can Opener's rule, Standoff, Furthest, Painted, three Hunter pilots, any longer Rad burn (a Rad stack already outlasts most mutants), stacks that do not expire outside the flame.
- State: a floor under the heat on top of Hot Fuel, trimming the Furnace by its heat line or Fever Grip (one sum, saturated past about +700%), a kill giving fuel or venting heat on the Frenzy, a longer streak hold, a streak floor.
- Crowd: Grease's blasts of stacks at any size (x40 adds one level), Potluck's passing of a few stacks, Patient Zero and Heaped Plate once every mutant shares, blast execute thresholds, growing chains, Fireball, Flashbang, Door-Kicker.
- Ground: a fixed close bonus alone (+600% holds 29.9), fuel on a kill for the Warden (nothing at the balanced place, overshoot at the health place), the Warden on Napalm (uneven across places), Rendering on the Brawler (runaway), Greased Feed, Slick and Tar Pit as the Warden's lift.
- Kick: a time floor between kicks (works, but costs the Flash and Hunter more than the per-mutant rest).

**Process mistakes made once**

- Reflying a stage under the same name reused cached results.
- A detached background wrapper killed the test suite: run it in the foreground (about 9.5 minutes).
- A lab five-piece table that omitted Last Call's shipped effect led to a wrong claim that it had none.

## 6. Immediate next steps

1. **Finish the kits.** Read survey 15's answers, then fly the Breaker, then the Reactor and Combo with the pair effects grid; close the open pieces listed in section 3.
2. **Get the sizes signed off.** Every lab number is a working number until the owner has reviewed it.
3. **Move the kits into the game.** Write the agreed rules into `content/*.tres` and the `*DB` tables, update card text, wiki and build ads, add the Kick fix and the missing checks, run a deep unattended soak, then release everything together on a `versions/v*` branch.
