# Mutant recast from sheets 2301 to 2303: how the art was made (13 to 14 Nov 2026)

Brian supplied three more mutant sheets (43 creatures) and asked for the cast to be redone from them: keep every gameplay number, refit the art to the stat roles and map themes, keep as much quality as possible, and replace the old mutant names with names taken from the new creatures.

**State:** in the game as v0.9.45 (see `godot-build-v0.9.45-readme.md` for what went into the build). Sources are in the repo at `art_src/monsters_v0945/`.

**Decided by Brian:** the 43 new creatures replace the 36 of v0.9.44 entirely.

## What changed in the method

- PixelLab is reachable from the shell now (`api.pixellab.ai` is on the environment's allowlist). Upload with `get_upload_url` + curl, pass `upload:<id>` as `first_frame_url`, download frames from `https://api.pixellab.ai/mcp/images/<job>/download?index=N`. No more inline base64 or 96 px limit.
- The sheets are 2688 x 1792 with a true pixel pitch of 3.265 px (about 823 x 549 native). Each creature is grid-sampled at that pitch, so the sprite is the art's own resolution with no resampling blur: 96 to 253 px a side.
- Each walk is animated at that native size on a canvas rounded up to 8 px (max 256), 8 frames. Cost 2 to 7 generations each; 225 generations for the whole job including tests and redos (4,446 of 5,000 left).
- `last_frame_url` = the first frame makes a closed loop but a small motion. Used for most. Walkers that came out near-static (the three hazmat brutes, both Shellhounds) were redone without the pin and a "walk cycle in place" prompt; these move more and still loop acceptably.
- Sheets hold the generated frames only (1 to 8), cropped to the union of the frames, one row.

## Names

Type names (stats, pools, speeds, drops unchanged; internal ids unchanged):

| Old | New | Role |
|---|---|---|
| Shambler | Drudge | plain health, medium |
| Skitter | Creeper | small, fast |
| Glowbag | Leaker | shields |
| Scrapper | Platehide | armor |
| Tumor Hulk | Behemoth | huge, health and armor |

Meat names follow: Drudge Shank, Creeper Drumettes, Leaker Belly, Platehide Ribs, Behemoth Brisket.

## Mapping

Main look / second look. In brackets: source tag (`d_` = 2303, `e_` = 2302, `f_` = 2301, row-major), frame size, and the draw scale.

| Type | Balanced | Armor | Shield | Health |
|---|---|---|---|---|
| Drudge | Fallout Lug (e_02, 145x150, x0.66) / Jaundiced Lug (e_01, 156x151, x0.63) | Rubbleback (e_09, 141x140, x0.69) / (e_10) | Coil Ghoul (f_06, 147x136, x0.68) / (f_09) | Gulper (f_11, 133x93, x0.85) / Lasher (f_10, 184x105, x0.71) |
| Creeper | Sludge Wisp (f_00, 110x104, x0.69) / Geiger Wisp (f_01, 117x107, x0.67) | Shellhound (f_15, 183x135, x0.49) / (f_16) | Grub Hopper (d_02, 112x152, x0.58) / Barrelhead (d_03, 137x144, x0.53) | Brainling (f_12, 96x111, x0.74) |
| Leaker | Geiger Ghost (d_00, 244x134, x0.56) / Meltdown Porter (f_05, 101x102, x0.99) | Tank Porter (f_03, 111x103, x0.96) / (f_04) | Live Wire (f_07, 218x139, x0.71) / (f_08) | Melter (e_00, 148x160, x0.64) / Sump Porter (f_02, 112x109, x0.93) |
| Platehide | Hazmat Bruiser (e_03, 149x150, x0.83) / (e_04) | Pipe Hunch (e_11, 152x146, x0.84) / Porthole Hog (d_10, 185x175, x0.70) | Springback (e_05, 170x183, x0.71) / lit (e_06, 213x191) | Bolted Heap (e_12, 156x150, x0.80) / (e_13, 180x150, x0.75) |
| Behemoth | Slimeback (d_01, 253x141, x0.90) | Boiler Mule (d_08, 194x171, x0.96) / Maul-Tail (d_11, 200x182, x0.92) | Capacitor (d_06, 163x186, x1.0) | Big Maw (d_09, 170x187, x1.0) / Valve Tick (d_04, 149x185, x1.0) |
| Boss | The Furnace (d_07, 252x199) | The Stack (f_14, 176x239) / (f_13, 169x239) | The Twin Dynamo (d_05, 231x199) | The Skullsquid (e_07, 246x147) / (e_08, 190x137) |

Why: the rust-plated creatures go to Armor maps, the copper and tesla ones to Shield maps, the red flesh to Health maps, and the fallout and hazmat family to Balanced maps. Within a theme the smallest and leggiest creature is the Creeper, the glowing or leaking one is the Leaker, the plated one the Platehide, the largest the Behemoth.

Scales are capped at 1.0 so nothing is drawn above its native resolution. Empty second looks: Slimeback, Capacitor, Brainling, The Furnace, The Twin Dynamo.

## Known flaws

- Three sheets have 7 frames, a glitch frame having been dropped: Springback lit (e_06), Geiger Wisp (f_01), Live Wire (f_07).
- Boiler Mule's furnace porthole pulses from bright to dark over the loop.
- The Stack, Bolted Heap, the Tank Porters and Meltdown Porter move very little; unpinned retries of Bolted Heap and Tank Porter changed shape, so the quiet versions were kept.
- A few light specks of sheet background are left inside The Stack (f_13) near its base.
- Small creatures are drawn at about half their texture size (Shellhound x0.49), so some of their detail is not visible at the game's base window size.

## Ideas not built

- The lit and unlit pairs (Coil Ghoul / Live Wire, Springback) could show shields up and shields down on one mutant.
- Creature names in the run HUD.
