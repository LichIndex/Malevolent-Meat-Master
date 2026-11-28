# Malevolent Meat Master v0.9.44: new mutants

Released on branch `versions/v0.9.44` (commit `631e29a`), Windows build made by Actions. Work branch: `work/monsters-0944`.

## What changed

Every mutant and boss is new art: the 36 creatures of Brian's three hand-drawn sheets, cut out, animated by PixelLab (`animate_image`, 96 px frames, 8-frame walk, 2 generations each) and fitted to the game.

- **20 creatures**: each of the five types (Shambler, Skitter, Glowbag, Scrapper, Tumor Hulk) is a different creature on each kind of map (Balanced, Armor, Shield, Health).
- **4 bosses**: one body a theme; a boss still wears its map's head piece (the "head" point is found from the sheet).
- **12 second looks**: the spare creatures. A slot that has one wears it on two spawns in five (`EnemyDB.pick_art`, `ALT_ROLL`), using the roll a spawn already made, so seeded hordes and lab runs are unchanged.
- **Sizes**: a sheet is cropped to its creature; a type's on-screen size is the manifest `scale` (Shambler 1, Skitter 0.75, Glowbag 1, Scrapper 1.25, Hulk 1.75, boss 2.5). Mean on-screen widths 88 / 68 / 92 / 113 / 157 / 224 px, within a few px of the old art, so hit radii, health, speed and balance were left alone.
- Walks are 8 frames at twice the old frame rate.

## Mapping (source tag -> slot)

Tags: `a_` and `b_` are the two 12-mutant sheets (row-major), `c_` the first 13-mutant sheet.

| Type | Balanced | Armor | Shield | Health |
|---|---|---|---|---|
| Shambler | a_02 (alt c_01) | a_11 (alt c_05) | b_04 (alt c_06) | a_04 (alt b_05) |
| Skitter | a_03 (alt a_01) | b_08 | b_03 | a_09 |
| Glowbag | a_00 (alt c_00) | a_08 | b_02 (alt c_08) | b_10 |
| Scrapper | b_01 (alt b_00) | a_10 (alt b_11) | a_05 (alt b_07) | b_09 |
| Tumor Hulk | c_02 (alt c_03) | c_12 (alt c_11) | a_06 | c_10 |
| Boss | c_04 | c_09 | c_07 | a_07 |

Approved by Brian by tap survey (mapping as drawn; spares as random second looks; art plus size retune).

## Where things are

- `art_src/monsters_v0944/`: full-size cut-outs, 96 px first frames, `walk/*_walk.png` (8 x 96 px sheets), `jobs.txt` (PixelLab job ids), `mapping.json`, previews. `art_src/.gdignore` keeps it out of the build.
- `tools/art_pipeline/monsters_v0944.py`: builds `assets/sprites/enemies/*.png` and writes the generated block of `data/art_manifest.gd` (between the `>>> mutants` / `<<< mutants` markers). The mapping, scales and frame rates are at its top.
- `scripts/data/enemy_db.gd`: `pick_art` (second look), `looks_of`.
- `tests/v0944_test.gd` (25 checks). Full suite passes except the long-standing `v0711` nozzle check.

## Notes for next time

- PixelLab frames can only be fetched through `get_image(job_id, index=N)` (the shell cannot reach api.pixellab.ai); calls in one block run in order, so files can be matched to frames by timestamp.
- First frames must be small palette PNGs (about 4 KB base64) to send inline.
- Creatures drift if the prompt asks for glows or smoke; prompts that say "keeps the same shape and colour in every frame" loop better. Redone once: a_01, a_06, b_00, b_02, b_10.
- The slug (b_02) lost its glass dome in the cut-out; its loop uses generated frames 3 to 8.
- Pixel density is mixed (Skitter 0.75x, boss 2.5x of the same 96 px art). Larger sources for hulks and bosses would need 128 px or bigger animation frames.
- Not done: a lab re-run (stats and rolls are unchanged, so none was needed); per-map boss bodies.
