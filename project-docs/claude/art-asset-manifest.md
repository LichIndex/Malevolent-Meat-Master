# Art Asset Manifest (v0.2) and Master Art Style Prompt

Asset manifest (living doc): https://claude.ai/artifact/XApiENw1LJrmJhyfuGQPuw
Master art style prompt (living doc): https://claude.ai/artifact/VLboJ3wS5vWSigrd2GxCge

The manifest is a replacement-ready list of every art resource in the v0.2 Godot build: 112 image files, 1 font and 15 sounds. Each entry gives the manifest ID, file path, canvas size, frame layout, anchor and attachment points, plus a subject prompt. It also covers the rules every sprite must follow (transparent PNG, 3x nearest-neighbour scale, the pig faces right and mutants face left, tinted particles drawn white) and the art the game currently fakes (set pieces, hose, shoggoth, tank mods, elites). Source of truth in the build: data/art_manifest.gd.

The master style prompt is one editable block that defines the whole look: world and tone, rendering, light, palette, shape language, characters, materials, environments, effects, UI, and what to avoid. It also has:
- a table of style dials with alternatives, flagging which ones also need manifest or code edits;
- a workflow: make a style reference sheet first, then build each asset's prompt as master prompt + manifest line + format line, with a filled example;
- the technical rules a restyle can't change, and the code files where colours are hard-coded (ui_theme, fuel_db, world_db, set_db, item_db, and several run scripts).
