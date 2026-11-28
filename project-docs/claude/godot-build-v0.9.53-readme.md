# Godot build v0.9.53: scrap steel and copper

Branch `versions/v0.9.53` (from `work/gui-0953`), Windows release built.

## The frames

The four button states, panel, slot, spot, inset and tooltip are recut from the user's second frame sheet, kept whole at `art_src/gui_v0953/frames_and_palette.png`. Its top (the nine frames) replaces `art_src/icons_v0952/sheets/frames.png`, and `tools/art_pipeline/icons_v0952.py` builds them at the sizes the theme stretches (36, 54, 42, 36, 30, 30), with the stretched strips evened.

## The palette

Read from the sheet's SCRAP STEEL & COPPER strip and applied in `scripts/ui` and `scripts/run/hud.gd`:

| Role | Colour | Where |
|---|---|---|
| Background | `141b20` | bar wells, fields, scroll tracks, dark overlays |
| Panel fill | `263139` | unselected tabs |
| Button / panel surface | `39464f` | tab edges, hovered tabs |
| Rust | `c4773c` | grabbers, slider fill, selection |
| Brass | `e4a65f` | `UITheme.ACCENT`, highlights |
| Primary text | `f2e7d1` | `UITheme.TEXT` |
| Secondary text | `aab7be` | `UITheme.TEXT_DIM` |
| Positive | `79c8a5` | `UITheme.GOOD` |
| Negative | `e97d6d` | `UITheme.BAD` (sampled from the swatch; the printed code is not legible) |
| Disabled | `9b7ac8` | disabled button text |

Unchanged on purpose: colours that mean a thing in the game (Sprinkles, each material, health, armor, shields, heat, fuels, rarity) and the painted backgrounds.

## The counter cat

`scripts/ui/cat_panel.gd`: the cat paces across the counter and turns at the edges, sits now and then (facing the player or turned to a side), and holds the high-five frame for 0.7 s standing still (`FIVE_HOLD`). In a two-minute test it walked 69 s and sat 51 s, with 19 turns. The reward text rises above the cat, clear of the paw.

## Tests

`tests/v0953_test.gd`: 20 pass. Suite: `v0711_test` fails on its long-standing nozzle check; `v066` and `v074` fail only in the parallel run; `v04_test` and `display_test` not run.
