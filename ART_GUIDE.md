# Art Swap Guide (v0.4)

The game now uses the **HD art pack** (the source art and manifest you uploaded), fitted to the game's sprite spec by `tools/art_pipeline/fit_art.py`. HD art is drawn at native resolution and shown 1:1 (`scale` 1.0). Swapping art never means touching gameplay code.

## How it works

Code never loads an image path directly. It asks the `Art` autoload for an **ID**, and every ID is defined in one file:

```
data/art_manifest.gd
```

Each entry says where the PNG is, its canvas size, how its frames are laid out, how big to draw it, and which pixel is its "anchor".

## Four ways to swap a sprite

| You want to… | Do this |
|---|---|
| Replace art with the **same frame layout** | Overwrite the PNG at the same path. Done. |
| Use a **different layout** (more frames, a new size) | Edit that entry's `size`, `hframes` / `vframes`, `origin`, `anims` frame lists and any `points`. |
| Fit a **new batch of generated or hand-drawn art** | Run the fitter (below). It scales, splits, anchors and palettes every sprite to the manifest for you. |
| Redraw a **mutant for one map theme** | Replace `enemies/<type>_<theme>.png` (theme is `armor`, `shield` or `health`; the Balanced maps use `enemies/<type>.png`). Same frame size and origin as the base sheet. Stats don't change. |

If a file is missing, the game draws a magenta checkerboard instead of crashing, so a half-finished art pass still runs.

## Fitting new art: `fit_art.py`

```
python3 tools/art_pipeline/fit_art.py <source_art_dir> [--only id,id] [--qa qa.png] [--inventory inventory.json]
```

It reads the manifest (through `manifest.py`), finds each sprite's source PNG (from `inventory.json` next to the source folder, which maps ID to file), and writes the fitted PNG to the manifest path. One line is printed per sprite; `--qa` writes a contact sheet at 3× with every origin (red) and point (cyan) marked. What it does:

- **Frames:** sheets are split at the emptiest column near each expected frame boundary, so touching frames still split cleanly. Every frame of a sheet is scaled by the **same** factor, so bodies don't change size between frames.
- **Anchoring:** characters stand on their `origin` (feet, found from the alpha centroid). Parts sit on their mount pixel; an anchor near an edge pins the art to that edge, so a nozzle's mount stays on its left edge.
- **Crisp pixels:** resizing happens in premultiplied alpha (no dark halos), alpha snaps to 0 or 255 except for soft effects, and colours are reduced to a small palette per group (icons 24 colours, characters 64).
- **Particles the game tints** (`fx_flame`, `fx_smoke`, `fx_glow`) are turned neutral grey, and flame and smoke become round stepped blobs so they never render as squares.
- **9-slice skins** are cropped to their art and stretched to the exact canvas, then their stretchy centre and edges are flattened (a per-row/column median), so panels and buttons stretch without blocky smears.
- **Special cases** live in the `OVERRIDES` table at the top of the script:
  - the flamethrower arm is fitted into a fixed box so the wand lines up with the part mount points;
  - its `fire` frames are frame 0 shifted back a few pixels (recoil) rather than separately drawn, so mounted parts never detach;
  - the hands layer is cut from the arm's fist, so the grip matches the wand exactly.

After fitting, open `dev/rig_preview.tscn` (F6) to check the assembled pig in six builds and aim angles. `-- out=/path.png` saves a screenshot.

## Manifest fields

| Field | Meaning |
|---|---|
| `path` | PNG sprite sheet. Frames sit in a grid, left to right then top to bottom. |
| `size` | Canvas size of the whole PNG, in pixels. The art tools check this. |
| `hframes`, `vframes` | Columns and rows in the sheet. |
| `scale` | On-screen scale. HD art uses `S` = 1.0; stills use 0.6667 so they fit their plots. |
| `origin` | The pixel **inside one frame** that sits on the node's position. That's the **feet** for characters, the **shoulder pivot** for the arm and the **centre** for effects. |
| `anims` | `name → {frames: [indices], fps, loop}`. Index = `row * hframes + col`. |
| `points` | Named pixels inside a frame, in source pixels. These are mount points for the modular rig: `shoulder`, `pack` and `hose_0..3` on the body; `gun`, `shroud` and `nozzle` on the arm; `front`, `pump`, `filter`, `gauge` and `hose_in` on the receiver; `bay_N` on chassis frames; `tip` on nozzles; `outlet` on tanks. |
| `margin` | 9-slice border, in texture pixels, for UI skins. |
| `hotspot` | The click point for the cursor. |

Characters face the right way automatically: the **player faces right**, and **enemies face left** (toward the player).

## Sprite list

Sizes are for **one frame**, in source pixels (= screen pixels at scale 1).

### Player and the modular flamethrower

The pig is assembled from layers at runtime by `scripts/run/gun_rig.gd`, which is used in runs, the Loadout preview, the Flamethrower Status sheet and the title screen.

**v0.8.5 layout** (Brian's layout sheet). The pack rides on the back: a frame with the tanks fixed in it, a band across each tank that has a tank mod, and the filter hanging under the frame. The fuel line runs from the filter's outlet, sags across the belly and rises into the pump. The gun has the pump on top of the grip at the back, the shroud's cover over the barrel, the nozzle's barrel forward to its mouth, and the igniter's pipe under the barrel up to a pilot below the mouth.

The **layout style** follows the tank count: **A Compact** (1 tank, rounded and short), **B Heavy** (2, broad and angular), **C Streamlined** (3 or 4 narrow tanks, a tapered handpiece). Draw order, back to front:

1. **Frame** `rig_chassis_A1`, `_B2`, `_C3`, `_C4`, picked by tank count; its `bay_0` lands on the body's `pack` point.
2. **Tanks** `rig_tank_<style>` at the frame's `bay_N` points (bottom-centre; tank 0 nearest the body), and **bands** `rig_mod_<style>` on tanks with a mod.
3. **Filter** `rig_filter_<kind>_<style>` at the frame's `filter` point; its `out` point is where the fuel line starts.
4. **Body.**
5. **Fuel line:** the ribbed hose drawn in code, from the filter's `out` to the pump's `hose_in` (the grip's without a pump). Its colour and width come from the line part (`hose`, `hose_w`).
6. **Arm**, rotated at the shoulder; the rig keeps each frame's first `cut` columns (up to the cuff).
7. **Gun,** moved by each frame's `recoil`:
   - `rig_igniter_<kind>_<style>` (its `pilot` point under the mouth);
   - `rig_nozzle_<kind>_<style>` (barrel and mouth: origin at the arm's `nozzle` point, `tip` = the muzzle);
   - `rig_body_<style>` (the grip; always there);
   - `rig_shroud_<kind>_<style>`;
   - `rig_pump_<kind>_<style>` (its `hose_in` the fuel port).
8. **Hands.**

Kinds come from the part's old `art` name:

| Part | Kinds |
|---|---|
| Nozzle | bell, fan, blower, pinhole, shower |
| Pump | hand, bilge, turbo |
| Shroud | tape, radiator, cryo |
| Igniter | spark, flare, arc |
| Filter | sock, charcoal, centrifuge |

**How the rig art is made.** `tools/art_v4/rig_parts.py` draws every rig part as SVG (1 unit = 1 pixel), renders it with `rsvg-convert`, cuts the alpha at 50%, snaps the greys to four levels and adds a 1 px outline. It writes:
- the PNGs to `assets/sprites/rig/`;
- their manifest entries to `data/rig_art.gd` (generated: Art looks there for `rig_` ids).

The parts are drawn in four greys (77 shadow, 128 base, 179 light, 230 highlight) and recoloured by `shaders/rig/rig_recolor.gdshader`:
- the greys map onto a ramp made from one colour (a part's tier colour, a set piece's set colour, pink for an exotic, a tank's fuel colour);
- any other colour (the outline, sight glass, pilot flames) is kept as drawn.

To restyle the rig, change the shapes or details in the script and run it, then `godot --import`. `--sheet out.png` and `--assembled dir` make the reference images for a style pass: **claude/flamethrower-art-prompts.md** in the project has the Midjourney prompts, one per fuel.

The v0.6.5 sprites below (`part_receiver`, `part_barrel`, the old `part_*` parts and `tank_*`) stay in the manifest. The rig no longer draws them.

| ID | File | Frame | Frames / anims | Anchor & points |
|---|---|---|---|---|
| `player_body` | `player/pigman_body.png` | 144×144 | 4: `idle` (0, blink 1), `hurt` (2), `dead` (3) | origin = feet (69,141). Points: `shoulder` (75,72), `pack` (21,101), `hose_0` (41,35), `hose_1` (48,55), `hose_2` (57,77), `hose_3` (87,84). **No tanks are drawn on the body.** |
| `player_arm` | `player/pigman_arm.png` | 144×72 | 3: `idle` (0), `fire` (1,2) | origin = shoulder pivot (21,33). Points: `gun` (78,34) where the receiver bolts on, `shroud` (125,34) the barrel jacket's centre, `nozzle` (140,33). `cut` (80, 76, 78) and `recoil` (0, -4, -2) per frame. Draw it pointing **straight right**. An arm drawn without the wand can drop `cut`. |
| `player_hands` | `player/pigman_hands.png` | 144×72 | 1 | Same origin as the arm. |
| `part_receiver` | `parts/gun_receiver.png` | 36×20 | 1 | **Placeholder.** origin = left end of the centre line (0,10). Points: `front` (35,10) where the barrel starts, `pump` (18,18), `filter` (24,2), `gauge` (7,2), `hose_in` (6,18) the fuel port. |
| `part_barrel` | `parts/gun_barrel.png` | 96×10 | 1 | **Placeholder** (the old wand's pipe). origin (0,5). The rig shows as much as reaches the nozzle. |
| `part_brace` | `parts/gun_brace.png` | 5×8 | 1 | **Placeholder.** origin = top centre (2,0). Two hold the pump, two the filter, one the igniter. |
| `part_gauge` | `parts/gun_gauge.png` | 11×11 | 1 | **Placeholder.** origin = bottom centre (5,10). |

**Final art for the gun body.** The four placeholders were drawn in code for v0.6.5. Prompts for the real ones (add your master style prompt in front, and keep the sizes and anchors above):

- *Receiver*, 36×20: "side view, facing right, of a rusty welded flamethrower receiver housing: a short riveted box, a steel band round its middle, a brass collar on the right end where the barrel screws in, a small brass fuel port underneath at the left end; flat back end on the left (it slides into the wearer's cuff)". Per-tier versions (T1 scrap tin can, T2 riveted steel, T3 brass-trimmed, T4 armoured) would make upgrades show.
- *Barrel*, 96×10: "a horizontal steel pipe, light top edge, dark bottom edge, a few rust specks, seamless left to right".
- *Brace*, 5×8: "a short vertical steel strut with a dark outline".
- *Gauge*, 11×11: "a round brass pressure gauge, cream face, red needle, on a short stem".

**Part sprites** (`parts/*.png`, IDs `part_<base>`). Each part's `origin` is the pixel that sits on its mount point. Nozzles also name a `tip` point, where the flame comes out (the muzzle = arm `nozzle` point + nozzle `tip`).

| Slot | IDs | Sizes (px) |
|---|---|---|
| Nozzle | `part_nozzle_pinhole`, `_bell`, `_fan`, `_blower`, `_shower` | 39×24, 30×36, 33×42, 42×54, 30×54; origin on the left edge |
| Shroud & Grip | `part_shroud_tape`, `_radiator`, `_cryo` | 36×24, 42×30, 42×30 |
| Pump | `part_pump_hand`, `_bilge`, `_turbo` | 24×24, 33×27, 36×33; hangs below the receiver on two braces (origin on the top edge) |
| Igniter | `part_igniter_spark`, `_flare`, `_arc` | 21×15, 24×15, 27×21; a pilot under the nozzle, its tip near the mouth (origin on the left edge) |
| Filter | `part_filter_sock`, `_charcoal`, `_centrifuge` | 21×21, 21×27, 30×30; sits on top of the receiver on two braces (origin near the bottom edge) |
| Chassis | `part_chassis_strap`, `_twin`, `_triple` | 42×78, 66×84, 90×90 (1 / 2 / 3 tank cradles, picked by tank count since v0.6.5); `bay_N` points = tank bottom-centres |

Fuel lines have no sprite; they are the code-drawn hose. **Set pieces** reuse their slot's part art, tinted with the set colour from the set's content file. Give a piece its own look by adding a manifest entry and pointing the piece's `art` field at it.

**Signature tanks** (`tanks/*.png`, 36×78, origin bottom-centre (18,75), with an `outlet` point for the hose): `tank_lard` (greasy oil can), `tank_napalm` (swamp bladder jug), `tank_thermite` (crucible canister), `tank_ion` (glowing battery cell), `tank_hooch` (finned moonshine jug), and v0.4's `tank_rad` (leaded syrup flask) and `tank_fryer` (fryer-oil drum). The two v0.4 tanks are **placeholders**: recoloured copies of the Ion and Lard tanks, waiting for real art at the same size.

**v0.4 archetype lanes and keystones reuse the part sprites above.** Each lane file (`content/archetypes/*.tres`) and keystone file names its sprite in **Art**: Lance uses the pinhole nozzle, Fan the fan nozzle, Bloom the shower rose, Rack the triple cradle, and so on; fuel-line lanes are drawn as hoses in the lane's **Hose Color**. To give a lane its own look, add a manifest entry `part_<slot>_<name>` with the same size and origin rules as the parts in its slot, then pick it in the lane's Art dropdown. A fourth tank sits one bay-spacing past the triple frame's last bay; a 4-bay frame (`part_chassis_quad` with `bay_0`..`bay_3`, added to `FRAME_ART` in `gun_rig.gd`) would seat it.

### Enemies (face left, 4-frame walk loop)

**v0.9.45: the cast is recast.** The ids and files below are as they were, but the frame sizes and origins in this table are the v0.9.40 ones and no longer hold. Every sheet is now its own size (one row of 8 walk frames, or 7), with its `scale`, `origin` (feet) and creature `name` in the generated block of `data/art_manifest.gd`; a slot's second look is `<id>_alt`, and a theme's second boss body `boss_<theme>_alt`. The types' display names are Drudge (`shambler`), Creeper (`skitter`), Leaker (`glowbag`), Platehide (`scrapper`) and Behemoth (`hulk`). To change the cast, edit `art_src/monsters_v0945/mapping.json` and run `tools/art_pipeline/monsters_v0945.py`.

| ID | File | Frame | Origin (feet) | Defense pools | Themed sheets (v0.9.40) |
|---|---|---|---|---|---|
| `enemy_shambler` | `enemies/shambler.png` | 96×96 | (48,93) | health | `shambler_armor`, `shambler_shield`, `shambler_health` |
| `enemy_skitter` | `enemies/skitter.png` | 90×60 | (45,57) | health (fast) | `skitter_armor`, `skitter_shield`, `skitter_health` |
| `enemy_glowbag` | `enemies/glowbag.png` | 102×108 | (51,105) | shield + health | `glowbag_armor`, `glowbag_shield`, `glowbag_health` |
| `enemy_scrapper` | `enemies/scrapper.png` | 126×126 | (60,120) | armor + health | `scrapper_armor`, `scrapper_shield`, `scrapper_health` |
| `enemy_hulk` | `enemies/hulk.png` | 174×174 | (84,171) | armor + lots of health | `hulk_armor`, `hulk_shield`, `hulk_health` |

**One sheet per map theme (v0.9.40).** Each mutant is a different creature on each theme: `enemies/<type>.png` on the Balanced maps and `enemies/<type>_<theme>.png` (IDs `enemy_<type>_<theme>`) on the Armor, Shield and Health maps, all with the base sheet's frame size and origin. `EnemyDB.art_for(type, theme)` picks the sheet; a missing one falls back to the base. The look: mutated flesh wearing junk grabbed from that kind of place, never robots.

**Bosses (v0.9.40).** `enemies/boss_<theme>.png` (IDs `boss_<theme>`): 1024×256, four 256×256 walk frames facing left, feet at (128,250), with a `head` point where the head piece sits. Each of the 16 destinations has a head piece, `enemies/boss_pieces/<destination>.png` (IDs `bosspiece_<destination>`, 64×64, origin at the bottom-centre of what is drawn). `BossDB.body_art()` and `BossDB.piece_art()` name them. A boss's hit radius still comes from its mutant type times `Balance.BOSS_SIZE`.

**Marks (v0.9.40).** `fx/elite_mark.png` (32×32, a radiation sign) floats over an elite and `fx/boss_mark.png` (48×48, a burning skull) over a boss; origin bottom-centre.

The game positions things from the sprite's height above the origin: health bars sit above it, flames and the hit-point sit on the body. Taller art therefore moves these automatically. Each enemy's hit radius and speed live in `scripts/data/enemy_db.gd`.

### Effects

Particles stay small (they are scaled by the particle systems), the rest is HD.

| ID | File | Frame | Notes |
|---|---|---|---|
| `fx_flame` | `fx/flame.png` | 10×10 | **Neutral grey** round blob. The flamethrower particles tint it (white → fuel colour → red) and draw it additively. |
| `fx_smoke` | `fx/smoke.png` | 10×10 | Neutral round puff, tinted grey. |
| `fx_ember` / `fx_ash` | `fx/ember.png` / `fx/ash.png` | 3×3 / 6×6 | Death bursts. |
| `fx_glow` | `fx/glow.png` | 64×64 | Neutral radial glow, drawn additively behind fire. |
| `fx_burn` | `fx/burn.png` | 42×54 ×4 | Flame licks on burning enemies; origin = bottom centre (21,51). Scales with stack count. |
| `fx_pilot` | `fx/pilot.png` | 18×24 ×3 | Pilot light at the muzzle. |
| `fx_shield` | `fx/shield.png` | 120×120 | Bubble drawn over enemies that still have shield; auto-scaled to the enemy. |
| `fx_scorch` | `fx/scorch.png` | 84×30 | Ground decal left where something burned. |
| `fx_splat` | `fx/splat.png` | 54×42 | When a mutant reaches the pig. |

### Pickups, props, backgrounds

| ID | File | Frame | Notes |
|---|---|---|---|
| `pickup_meat` | `pickups/meat.png` | 48×48 ×3 | One of 3 BBQ cuts is picked at random. |
| `pickup_crate` | `pickups/crate.png` | 48×48 | Salvage crate (a found part). |
| `food_truck` | `env/food_truck.png` | 300×150 ×2 | Drives in for extraction, sits in the garage spot and marks where it's parked on the map. Faces right; origin = bottom centre (150,147). |
| `bg_production` | `env/production.png` | 618×600 | Production screen. The yard is the left part (fence, dirt); the shack interior is to the right. Build spots are placed in code (`production_tab.gd`), so the art doesn't need to line up. |
| `bg_world_map` | `env/world_map.png` | 618×600 | Map tab. The destination pins come from `map_pos` in `world_db.gd`. |
| `bg_wasteland` | `env/wasteland.png` | 1281×720 | Battlefield. The pig's camp is on the left. |
| `bg_smokehouse` | `env/smokehouse.png` | 1281×720 | Hub background (mostly covered by panels). |

### Production yard and cat counter

| ID | File | Frame | Notes |
|---|---|---|---|
| `still_lard`, `still_napalm`, `still_thermite`, `still_ion`, `still_hooch`, `still_rad`, `still_fryer` | `stills/*.png` | 108×120, scale 0.6667 | One themed still per fuel (kettle, bog fermenter, crucible furnace, capacitor stack, copper still, glow vat, fry station), shown on yard plots. Origin = bottom centre (54,117). `still_rad` and `still_fryer` are v0.4 placeholders (recoloured Ion and Lard stills). |
| `cat_long`, `cat_short`, `cat_hairless`, `cat_mutant` | `cats/*.png` | 78×78 ×2 | Frame 0 = sitting, frame 1 = **paw up for the high five**. Origin = feet (39,75). |
| `cat_glow`, `cat_calico`, `cat_tuxedo`, `cat_radiant` (v0.6.10) | `cats/*.png` | 78×78 ×2 | **Placeholders**, recoloured from `cat_short` and `cat_mutant`; same frames and origin. One cat per resource: long-haired = Energy Sprinkles, short-haired = Scrap Metal, **glowing = Chemicals** (an acid-green cat that glows faintly, chemical-stained fur), mutant = Mutant Bits, hairless = ingredients, **calico = rare ingredients** (a classic ginger, cream and black calico), **tuxedo = Blueprint Shards** (black with a white chest and paws, a bit bookish), **radiant = Mutagen** (a mutant cat glowing violet, rarest). Prompt for the real ones: *pixel-art cat sitting upright facing the viewer, same style, size and pose as the existing cat sprites; second frame identical but raising one front paw for a high five; transparent background*.
| `ui_spot` | `ui/spot.png` | 36×36 | 9-slice (margin 9) dashed frame for every build spot. The game tints it on hover and selection. |

### UI

| ID | File | Notes |
|---|---|---|
| `icon_*` | `ui/icon_*.png` | 32×32 icons. line, tank, nozzle, fuel, armor, heart, temp, cash (unused since v0.3), skull, clock, meat, crate, still, bench, cleaver, flame, wagon, chassis, pump, igniter, filter, shroud, scrap, bits, chem, **sprinkles** (Energy Sprinkles, the money), **shards** (Blueprint Shards, a placeholder drawn for v0.3), **mutagen** (v0.4 Mutagen; a purple recolour of shards, placeholder), ingredient, kitchen, freezer, pantry, shed, catnip, smoker, counter, cat, rust, glow, sewer (faction badges), neutral, sauce, heat, expand, lock. |
| `ui_panel` | `ui/panel.png` | 9-slice, 54×54, margin 15. |
| `ui_button_*` | `ui/button_*.png` | normal / hover / pressed / disabled; 9-slice, 36×36, margin 9. |
| `ui_inset`, `ui_tooltip` | `ui/*.png` | 9-slice, 30×30, margin 6. |
| `ui_slot` | `ui/slot.png` | 9-slice, 42×42, margin 9. |
| `ui_cursor` | `ui/cursor.png` | 34×34 crosshair; hotspot in the centre. |

**Font:** `assets/fonts/gristle.ttf` is a generated 5×7 pixel font (capitals only). It is crisp at sizes that are multiples of 10. Point `FONTS.main` in the manifest at any TTF/OTF to replace it.

**The ◆ Energy Sprinkles mark:** amounts of money are written `◆1,250`. The ◆ (U+25C6) comes from `FONTS.fallback`, `assets/fonts/sprinkle_mark.ttf`, a one-glyph pixel font that matches gristle's size. If your replacement font has its own ◆, that one is used instead.

**Editor preview of the theme:** the menu scenes (`scenes/main_menu.tscn`, `scenes/ui/*.tscn`) point at `assets/ui/ui_theme.tres` so they look right in the 2D editor. The game always rebuilds the theme from the manifest at runtime, so swapped UI art shows up in game either way. To refresh the editor preview after swapping UI art, run `dev/build_ui_scenes.tscn` with `-- theme` (see the comment at the top of `dev/build_ui_scenes.gd`).

**Sounds:** the same manifest has a `SOUNDS` table, so you can drop in new WAV or OGG files the same way.

## The old placeholders

The original low-res placeholder generators are still in `tools/placeholder_art/` (`build_all.py`). They write 3×-scale art, so if you ever regenerate them, set `S` back to 3.0 in the manifest.

Godot ignores the `tools/` folder because it contains a `.gdignore` file.
