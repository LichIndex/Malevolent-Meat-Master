# Godot build v0.9.40: new mutants, bosses and marks (12 Nov 2026)

Branch `versions/v0.9.40` in `LichIndex/Malevolent-Meat-Master`, commit `775fbdb`. The Windows release workflow ran and succeeded.

This build puts the PixelLab art into the game. It supersedes the lines in `art-pixellab-results-v0939.md` that say nothing is in the game yet and that the code side is still to do. That doc is still the reference for what each sprite looks like and its known flaws.

## What changed

- **Mutants by theme.** Each of the five mutants has its own sheet on each map theme (20 sheets). Balanced maps use `enemies/<type>.png`; Armor, Shield and Health maps use `enemies/<type>_<theme>.png` (ids `enemy_<type>_<theme>`). `EnemyDB.art_for(type, theme)` picks; a missing sheet falls back to the base one. Canvas sizes and feet anchors are unchanged.
- **Old variants retired.** The 20 cosmetic variants (hookjaw, potbelly, roadsign and so on) and their files are deleted, as survey answer B3 said.
- **Boss bodies.** `enemies/boss_<theme>.png`, 1024 x 256, four 256 x 256 frames, feet at (128,250), each with a `head` point. The Regular (Balanced), The Wreck (Armor), The Lantern (Shield), The Bloat (Health). A boss is drawn at its own size and no longer as a mutant scaled by 1.9.
- **Head pieces.** `enemies/boss_pieces/<destination>.png`, 64 x 64, one for each of the 16 maps, placed at the body's head point. `BossDB.body_art(dest)` and `BossDB.piece_art(dest)` name a boss's art.
- **Marks.** `fx/elite_mark.png` (radiation sign) over an elite and `fx/boss_mark.png` (burning skull) over a boss. They sit above the bars and the name, bob, and hide on death.
- `Art.has_sprite(id)` added.
- Version bump: project name, user folder `MalevolentMeatMaster_v0940`, save file, v0.9.39 added to the old saves offered for import, menu footer, README, ART_GUIDE, WIKI.md, the in-game guide (a "How they look" line under Map bosses).

## What did not change

- Balance. Pools, speeds and hit sizes are as in v0.9.39. A boss's hit radius is still its mutant type's radius times `Balance.BOSS_SIZE`, though the body drawn is now a fixed sprite about 225 px tall.
- Seeded hordes. `EnemyDB.pick_art()` still spends one random roll, so lab and seeded runs spawn the same mutants.

## Checks

- `tests/v0940_test.tscn`: 43 checks, all pass (files match the manifest, 20 distinct sheets, each map's mutants wear its theme, all 16 bosses wear the right body and piece, marks on elites and bosses only).
- Every other suite passes except two that also fail without this build's changes in the cloud workspace: `display_test` (needs a real display) and `v04_test` (does not finish).
- Looked at in-game screenshots of Outskirts and Rust Flats: sprites stand on the ground line, marks clear the bars and names.

## Not in this build

- Flamethrower parts and tanks. The rig is parked until its modular approach is decided; the 24 tank drawings are not wired.
- Battlefields and the Smokehouse stand (parked).
- Clean-ups from the results doc: shadow pixels under two Roadside sheets, four head pieces that include part of a face, subtle boss walks.
