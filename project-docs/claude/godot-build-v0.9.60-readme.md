# Malevolent Meat Master: v0.9.60 (solid ground)

Released on GitHub with a Windows build (branch `versions/v0.9.60`). Follows `godot-build-v0.9.59-readme.md`.

## What changed

- **The sixteen fight backdrops are replaced with ground-adjusted ones.** Each painting (3584 x 1344) keeps its bottom third, 448 px, as flat ground; the scenery is in the upper two thirds. The art was reframed from the v0.9.59 paintings, not redrawn.
- **Scale:** 0.748 for fifteen of them (2680 x 1005 on a 720-high screen), 0.846 for the Neon Strip (its black bars are cut off, leaving 3584 x 1020 with about 396 px of ground). That makes the ground 335 px tall on screen: it starts at y 385, 15 px above the far lane. The field is y 400 to 700.
- **Mutants keep to the painted ground.** Each backdrop has a `"ground"` value in `data/art_manifest.gd` (px of flat ground along its bottom). The fight sets the far edge of its field no higher than where that ground starts plus 8 px (`run.set_ground`, `run.ground_top`, `run._field_top`); every wave and boss spawns inside it, and mutants walk straight from there to the pig.
- With these sixteen the lanes are exactly where they were (the ground covers the whole field), so fights play the same. A later backdrop with less ground would pull the far lane down onto it.

## Still true from v0.9.59

- Anchored at the screen's bottom-left; bigger windows see more; a window taller than the painting scales it up to cover.
- The Drive-In ("SNACK") and Neon Strip ("CASINO") keep their generated sign text.
- Rust Flats has dark scrap shapes painted into its ground; mutants walk over them.
- The original PNGs are not in the repo; `tools/art_pipeline/backdrops_v0959.py <folder>` refits them.

## Next: the pig man

A new pig man design (fat, huge head, spiked pauldron, torn apron) was run through PixelLab's image-to-pixel-art converter as a test at 160 x 160, two ways: faithful (keeps the painted look) and reinterpreted (cleaner, flatter pixel art). Not in the game. To go in he has to be cut into the game's rig: a body without the reaching arm (idle, blink, hurt, dead, stand frames at 256 x 144), the reaching forearm as its own piece, the fist at the chest, and the pivot points the gun mounts on.
