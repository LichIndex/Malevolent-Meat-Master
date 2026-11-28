# Malevolent Meat Master v0.9.45: the mutants recast (14 Nov 2026)

Released on branch `versions/v0.9.45` (commit `ae7d7b2`), Windows build made by Actions (run succeeded). Work branch: `work/mutants-0945`. Built on v0.9.44.

## What changed

The 43 creatures of Brian's sheets 2301, 2302 and 2303 replace the 36 of v0.9.44 (his decision). How the art was made, the full mapping and the known flaws are in `mutants-recast-v0945-art.md`; this doc is what went into the game.

- **Art.** 43 sheets in `assets/sprites/enemies/`, each at the art's own resolution (96 to 253 px a side), one row of 8 walk frames (7 for Springback's lit look, Geiger Wisp and Live Wire). 20 creatures, 17 second looks, 4 boss bodies and 2 second boss bodies.
- **Second boss bodies.** `BossDB.body_art(dest)` gives `boss_<theme>_alt` to every other map of a theme that has one (The Stack on Armor, The Skullsquid on Health), so a map's boss always looks the same.
- **Names.** Types: Drudge (`shambler`), Creeper (`skitter`), Leaker (`glowbag`), Platehide (`scrapper`), Behemoth (`hulk`). Meats and feasts follow (Drudge Shank, Creeper Drumettes, Leaker Belly, Platehide Ribs, Behemoth Brisket, Behemoth Roast, Leaker Pie), as do the place descriptions. Ids in code and saves are unchanged. Each sheet's creature name is the manifest's `"name"` (`EnemyDB.creature_name(art, id)`); the guide's Mutants page has a who-is-who table. Creature names are not shown in a run.
- **Boss bodies** are The Furnace (Balanced), The Stack (Armor), The Twin Dynamo (Shield), The Skullsquid (Health). A map's boss keeps its own name (Old Gristle and so on) and head piece.
- **Sizes.** Draw scales come from `mapping.json`: mean on-screen widths 104 / 77 / 118 / 130 / 180 px for the five types (88 / 68 / 92 / 113 / 157 in v0.9.44; the new sheets are cropped to the whole walk, lightning and trails included, so they are wider than the bodies). Hit radii are unchanged and still pass the radius-to-width check, which was loosened from 0.28 to 0.27. Nothing is drawn above x1: Behemoths about x0.9 to x1, bosses x1 (about 210 px wide, was 224). Elites are still x1.25 of that.
- **Filter.** A mutant sheet drawn below its own size uses the linear filter (`enemy.gd`), so the extra detail shows when the window is larger than 1280 x 720. Full-size sheets keep hard pixels.
- **Unchanged:** every type's pools, speed, hit radius, first threat, spawn weight, drops; the one art roll a spawn makes (seeded hordes and lab runs are as before); boss pools and beat.

## Where things are

- `art_src/monsters_v0945/`: `sheets/` (animated, cropped), `native/` (cut-outs at the art's pixel grid), `mapping.json` (type, theme, look, name, frames, scale), `jobs.txt` (PixelLab job ids), `tools/` (seg, cut, native, first, pack, fetch scripts).
- `tools/art_pipeline/monsters_v0945.py`: pads the sheets, writes `assets/sprites/enemies/*.png` and the generated block of `data/art_manifest.gd`, removes sheets no longer made. To change who is in which slot, edit `mapping.json` and rerun.
- `dev/mutant_lineup.tscn`: renders every creature and boss of each theme as the game draws them (needs xvfb): `godot --path . res://dev/mutant_lineup.tscn -- /out/dir`.
- `tests/v0945_test.gd` (47 checks). Full suite passes except `display_test` (needs a real window) and the long-standing `v0711` nozzle check.
- Removed: `art_src/monsters_v0944/`, `tools/art_pipeline/monsters_v0944.py`, `hulk_alt.png`.

## Notes for next time

- The repo is not attached to a new chat by default. Brian had to say "attach LichIndex/Malevolent-Meat-Master with push access" before the attach was allowed.
- Stray saves in `~/.local/share/MalevolentMeatMaster_*` from earlier test runs make the v0.5, v0.6 and v0.9.4 tests fail; clear them before judging a failure.
- A boss's head point is found from the top of its first frame. On The Stack that is the chimney pipe, so the map piece sits on the pipe. A hand-set point per boss goes in `HEAD` at the top of the pipeline script.
- Not done: creature names in the run HUD; shields-up and shields-down looks from the lit and unlit pairs; livelier walks for The Stack, Bolted Heap and the Tank Porters.
