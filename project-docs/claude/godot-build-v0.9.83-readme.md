# Godot build v0.9.83: light, shadow and embers

Released 2026-11-21. Branch `work/fire0983`, tag branch `versions/v0.9.83`. The next four candidates from `claude/fire-rendering-research-v0981.md`, after v0.9.82 built the first two. In that doc's numbering these are items 2, 3, 5 and 6 (half-resolution flow, sharper advection, flow-riding embers, shadowed light).

Nothing about damage, range or the cone changes.

## What shipped

| Piece | Where | Default | Switch |
|---|---|---|---|
| Fire light that reaches further and is blocked by mutants | LIVE ULTRA | on | `FireSim.SHADOW`, `FAR_LIGHT`, `FAR_PX` |
| Embers ride the fire's air | LIVE ULTRA | on | `FireSim.EMBER_RIDE`, `EMBER_EVERY` |
| Sharper carry for the heat (MacCormack) | LIVE HIGH, ULTRA | on, at 0.7 | `FireSim.SHARP` |
| Air on a half-size grid | LIVE HIGH, ULTRA | **off** | Setting FULL / HALF AIR GRID (`Settings.fire_flow`, `FireSim.FLOW_HALF`) |

With a switch at 0 (9 for `FLOW_HALF`) nothing extra is built and the look is v0.9.82's.

## 1. Shadowed light

- Before: `fire_glow` blurred the heat (at 1/8 resolution, 160 x 90) over about 40 game pixels. Nothing blocked it.
- Now: a new small viewport (`_occ_vp`, twice the light's resolution) holds each living mutant's body as a white ellipse. `fire_glow` cuts each blur tap by what lies between, then gathers a far light along 12 rays of 12 steps out to 240 game pixels, each ray cut by the mutants it crosses. The far light adds to colour only; the alpha (the heat haze's mask) is still the blur's.
- **Not radiance cascades.** At 14,400 light pixels, marching rays outright is about 550 texture reads a pixel, which is affordable. Cascades are for full resolution and were not built.
- Findings on the way:
  - With the blur alone, shadows could not be seen: 40 pixels is too short. The far light is what makes a shadow visible.
  - Footprints at the feet were tried first and cast almost nothing. Whole-body shapes are used.
  - A mutant inside the flame casts no shadow: the fire is on every side of it. Shadows show at the fire's edge and tip. This is what a large area light does.
  - The far light changes the scene: the ground round a blaze is lit in a wide pool. `FAR_LIGHT` is 0.6; 1.0 and 1.5 were tried and were too bright.
  - Each light pixel turns its rays by a fixed random angle, which shows as a fine grain at the pool's edge.

## 2. Embers ride the air

- The embers are plain arrays on the CPU (`fire_embers.gd`), so they cannot sample a texture. Moving them to the graphics chip was set aside: as far as I know `GPUParticles2D.emit_particle` is not supported in the Compatibility renderer (from memory of the Godot docs; not checked for 4.7).
- So the air is drawn into an 80 x 45 8-bit picture (`fire_flow_small.gdshader`, top speed 1000 cells a second) and read back one frame in three (`FireSim._read_air`). An ember in air moving faster than 20 px/s is pulled to the air's speed at 5 per second. Sparks are untouched.
- Checked: the air read back ahead of the nozzle points along the jet at about 950 to 1000 px/s, and is near zero above it.
- **Risk:** a read-back waits on the graphics chip. It reads the picture drawn the frame before, which should be finished, but this was not measured on real hardware.

## 3. Sharper carry

- `fire_dye_hat.gdshader` keeps the heat carried one step. The dye pass carries that back, takes half the difference from where it started, adds `SHARP` of it, and clamps to the four cells the first look-up read.
- Result in stills: finer, crisper ridges in the flame. At 1.0 the ribs across the flow looked heavy with v0.9.82's relief shading, so it ships at 0.7.
- The cone fit did not move: solid cover 35% on and off (T4 fan, Lard).

## 4. Half air grid

- The flow viewport runs at half the grid; positions and speeds stay in dye cells. The flow shaders take `fs` (dye cells per flow cell) for their neighbour look-ups, divergence, pressure solve and gradient. Everything that reads the flow now samples it smoothly by UV.
- Measured on a software renderer (wall time a frame, T4 fan):

| | Full | Half |
|---|---|---|
| LIVE HIGH | 213 ms | 138 ms |
| LIVE ULTRA | 216 to 240 ms | 168 to 178 ms |
| Solid cover of the cone | 35% | 25% |
| Half-width at 25/50/75/100% of range | 28, 20, 17, 15 | 24, 18, 14, 11 |

- First attempt covered 19%. Keeping the swirl push per flow cell and asking all four dye cells about the nozzle got it to 25%. A stronger swirl push (1.8 and 3.0) made no difference. The game's own probe check asks for 33%, so half fails it.
- Decision: a setting, off by default. The cause of the narrower fan is not found; the likely one is that the fan of directions at the nozzle is averaged over fewer cells.

## Cost of the three that are on

LIVE ULTRA: 260 ms a frame against 232 for the v0.9.82 look, on a software renderer (about 12%). **Not measured on a real graphics chip.** Run-to-run noise in these timings was about 10%.

## Not judged

Anything in motion. All tuning was on stills.

## Files

- New: `shaders/fire/fire_dye_hat.gdshader`, `fire_occ.gdshader`, `fire_flow_small.gdshader`; `tests/v0983_test` (51 checks).
- Changed: `scripts/run/fire_sim.gd`, `scripts/run/fire_embers.gd`, `shaders/fire/fire_glow.gdshader`, `fire_dye.gdshader`, `fire_flow_advect/div/jacobi/grad.gdshader`, `fire_tint/fuel/detail.gdshader`, `fire_common.gdshaderinc`, `scripts/autoload/settings.gd`, `scripts/ui/settings_panel.gd`, `scripts/data/wiki.gd`, `dev/fire_cone_probe.gd` (frame time, air read-out, `mobs=`, `mobx=`, `moby=`, `glow=`, `half=`, `hvort=`, `sharp=`, `shadow=`, `far=`, `eride=`).

## Still open from the fire study

Radiance cascades proper (full-resolution light), baked flipbooks (item 7), fire as the hit area (item 8, a design question). Finding why the half grid narrows the fan.

## Still open from the One Build survey

Build two (the score, section C) and build three (drops, section E).
