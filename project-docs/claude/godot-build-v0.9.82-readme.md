# Godot build v0.9.82: fire that rides the flow

Released 2026-11-21. Branch `work/fire0982`, tag branch `versions/v0.9.82`. Follows `claude/fire-rendering-research-v0981.md`: items 1 and 2 of that study, built together because both live in the render pass.

## What changed

Nothing about damage, range or the cone. The fire sim (flow, heat, fuel) is the same.

### 1. Detail that rides the flow

- Before: the flame's wisps and veins were noise scrolling in place at a fixed speed, whatever the fire under it did.
- Now: a new sim pass, `shaders/fire/fire_detail.gdshader`, carries two layers of offsets (RG and BA, in cells) on the sim's air. Each offset says how far back that cell's fire was when the layer began. The renderer looks its detail noise up at `cell + offset`, so the detail travels, stretches along the jet, curls with the billows and trails a swing.
- The two layers start over in turn, half a turn apart, every `FireSim.DETAIL_SECS` (1.1 s). The renderer blends them by a triangle weight, so a layer has no weight at the moment it starts over.
- At the nozzle, new fire has no history. There the offset builds up in place, as if the fire had come down a line behind the gun at the speed it leaves. Without this every flame traced back to the same spot and the detail went flat.
- Strength: `FireSim.RIDE` (1.0). The detail scales the heat by 0.46 to 1.54, fading in from 6 to 26 cells from the nozzle (the root stays whole).

### 2. The flame shaded as a body

- The heat is read as a height (`fire_render.gdshader`, the `relief` block). Its slope is taken from two pairs of samples 1.5 cells either side.
- The light comes from the gun, tilted a little to the sky. The side of a billow facing it burns up to 0.22 hotter (about a palette band); the far side, as much cooler.
- Strength: `FireSim.RELIEF` (1.0). LIVE HIGH takes half: at full strength its coarser cells showed heavy stripes.

### Where

LIVE ULTRA and LIVE HIGH. LIVE LOW and CLASSIC are untouched. `RIDE = 0` and `RELIEF = 0` give the v0.9.81 look exactly and build no extra pass.

## How it was judged

- Stills from `dev/fire_cone_probe` under xvfb with the OpenGL renderer, before and after: the T4 fan and the Bell on Lard, the fan on rad fuel, the Shower nozzle, and the fan on LIVE HIGH.
- A debug view of the carried noise alone showed streaks along the jet and curved fronts at the tip, so the field does follow the flow. The debug code is removed (the test checks).
- One trap found on the way: an early `return` inside a Godot canvas shader's `fragment()` leaves the output black, so the first two debug views were wrong. Debug output has to be written at the end of the function.

## Not measured

- **Frame cost on a real graphics chip.** The pictures came from a software renderer. The added work is one pass at the sim grid (one texture read a cell, against 18 passes on ULTRA and 25 on HIGH) and five more texture reads a pixel in the renderer.
- **How it looks in motion.** Only stills and pairs a tenth of a second apart were looked at. Whether it reads as busy, or crawls when the layers hand over, needs eyes on the game.

## Files

- New: `shaders/fire/fire_detail.gdshader`, `tests/v0982_test.gd` and `.tscn` (23 checks).
- Changed: `scripts/run/fire_sim.gd` (`_detail_vp`, `_detail`, `RIDE`, `DETAIL_SECS`, `RELIEF`, the layer clock in `_feed`), `shaders/fire/fire_render.gdshader` (`ride_tex`, `ride`, `ride_w`, `relief`), `dev/fire_cone_probe.gd` (`ride=`, `relief=`, `dsecs=`, `shot2=`), `scripts/data/wiki.gd` (one guide line).

## Still open from the fire study

Half-resolution flow, MacCormack advection, embers that ride the flow, radiance-cascades shadows, baked flipbooks.

## Still open from the One Build survey

Build two (the score, section C) and build three (drops, section E).
