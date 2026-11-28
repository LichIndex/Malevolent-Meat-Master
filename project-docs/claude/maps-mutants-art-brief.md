# Maps and Mutants Art Brief (v0.9.39)

Living doc: https://claude.ai/artifact/PnDXncDm7xzsyLN3m7B8Z4

The instruction set for telling maps and mutants apart with art made by theme, not by map. It builds on the Master Art Style Prompt (see art-asset-manifest.md).

**Where the game stood:** one battlefield image tinted sixteen ways; five mutant types with five looks each, picked at random on every map; bosses are an ordinary mutant drawn at 1.9x with a glow.

**The plan:** type reads by silhouette, theme by colour and material, defense by what the mutant wears.
- Four battlefields, one a theme (Balanced: the roadside; Armor: the scrapyard; Shield: the glow; Health: the wet). The present image stays as the Balanced field. 3 new images.
- Theme skins for the five mutant types: 15 new sheets on the present canvases and anchors.
- One boss body a theme (The Regular, The Wreck, The Lantern, The Bloat) on a new 1320 x 330 sheet. 4 new images.

The doc holds the four theme style blocks, the battlefield layout zones and prompts, the fifteen skin descriptions with a prompt template, the boss prompts, the workflow (Armor first; `tools/art_pipeline/fit_art.py` to fit), the code changes that follow, and six open decisions.

Two reference images go with it: `background_layout_guide.png` (battlefield zones from the game's numbers) and `mutant_pose_guide.png` (each type's sheet with its feet anchor).

Status: drafted 12 Nov 2026; decisions open; no art generated and no code changed.
