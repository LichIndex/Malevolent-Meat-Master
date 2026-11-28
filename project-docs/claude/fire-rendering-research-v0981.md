# Fire rendering: other real-time methods, against what the game does (v0.9.81)

**Research only. Nothing here is built, prototyped or profiled.** Written 2026-11-21 from a read of `scripts/run/fire_sim.gd` and `shaders/fire/*`, and a web search of how real-time fire is done elsewhere.

## What the game does today

- A 2D grid fluid simulation in fragment shader passes, in the Compatibility renderer. The grid is 2 x 2 game pixels a cell (LIVE HIGH and ULTRA: 640 x 360 for a 1280 x 720 field) or 4 x 4 (LIVE LOW).
- **Flow:** the air carries itself (one bilinear look-up backwards along the flow), then is pushed: buoyancy, liquid weight, vorticity confinement, curl noise, drag, mutant bodies as obstacles, the nozzle and blasts.
- **Pressure:** Jacobi passes, 20 on LIVE HIGH and 12 otherwise, each its own pass.
- **Dye:** heat, smoke, airborne liquid and puddles, moved by one bilinear look-up. A tint field says which tank's fuel is where.
- **ULTRA:** fuel vapour that burns where it is hot (combustion), a light gathered from the heat at 1/8 resolution and blurred, heat haze, scorch kept frame to frame, embers.
- **Drawing:** per-fuel palettes, with flame "licks" drawn as noise laid out along rays from the nozzle and scrolled outward over time.
- The fire is visual only. Damage comes from the cone and the effects.

## How this compares

The closest published match is the solo-developed roguelite *Ignitement* (Unity blog, April 2026). It is the same family: a 2D fluid sim in fragment shader passes, chosen over compute shaders for filtering and old-hardware reach, with separate density, velocity, temperature and reaction textures, vorticity confinement and a pressure projection. So the approach is current. The differences are where the ideas are:

| | *Ignitement* | This game |
|---|---|---|
| Velocity grid | Half the resolution of the dye (512 against 1024) | The same grid as the dye |
| Flame drawing | The reaction texture read as a height map, with a parallax trick for depth | Palettes and noise licks |
| Embers | Particles that sample the sim's velocity | Not tied to the sim's flow |
| Light | Reaction texture downsampled and blurred, one look-up per object, offset along the surface normal | Heat gathered at 1/8 and blurred, added in bands |
| Gameplay | Reaction texture read back to the CPU each frame as the fire's hit area | Visual only |

## Candidate improvements, by expected gain for the work

**1. Detail that travels with the fire (advected texture coordinates).**
The licks are noise placed about the nozzle and scrolled; they do not follow the sim. The standard fix is to carry a pair of texture coordinates along the flow like any other dye and look the detail noise up through them, so the fine structure rolls and curls with the fire. Carried coordinates stretch over time, so two or three copies are reset on a timer and blended (Neyret, "Advected Textures", 2003; Perlin and Neyret, "Flow Noise").
- Cost: one more two-channel field and two noise look-ups in the render pass.
- Why first: it is the largest visible difference for the least risk, and it works at the current grid size.

**2. Run the flow at half resolution and the dye finer.**
*Ignitement* runs velocity at half the dye's resolution. The 20 Jacobi passes are the bulk of the pass count here and all run at full grid size. Halving the flow grid cuts those passes to a quarter of the pixels, which could pay for a 1-pixel dye grid on ULTRA or simply return frame time.
- Risk: obstacles and thin jets get coarser in the flow. Needs a side-by-side.

**3. Sharper advection (MacCormack or BFECC) for the dye.**
One bilinear look-up a frame blurs detail away; that is the known weakness of the basic method. MacCormack runs the step forward, back, and corrects with the error, with a clamp to stop overshoot. A student real-time fire project compares it used on density and reaction only against all fields; dye only is the cheap, safe version.
- Cost: the dye pass becomes three passes.
- Overlaps with 1: both add detail. Do 1 first and see what is still missing.

**4. Give the flame body some shape (height-map shading).**
Read the heat field as a height, take its slope as a normal, and use that for a rim, a hot core and a little parallax. This is how *Ignitement* gets a pseudo-3D look without volumes.
- Cost: a few look-ups in the render shader only. Cheap to try and cheap to drop.

**5. Embers that ride the flow.**
*Ignitement*'s embers sample the velocity texture, so they follow every swirl with no extra logic. Here that means a particle process shader that reads the flow texture, or a small read-back of the flow for the CPU embers.

**6. Light that casts shadows (radiance cascades).**
The game's fire light is a blur: mutants do not shadow it. Radiance cascades is a 2D global illumination method from Alexander Sannikov, used in *Path of Exile 2*; its cost does not depend on the number of light sources, which suits a screen full of fire. A 2025 follow-up (Holographic Radiance Cascades) addresses the ringing artifacts of the original.
- Cost: several passes per frame and a real implementation effort; ULTRA only. A cheaper middle step is soft shadows marched through a distance field of the mutants (a Godot 4 shader for this exists on godotshaders.com).
- This is the most ambitious item and the one most likely to change how a fight looks.

**7. Baked flipbooks with motion vectors, for LIVE LOW and for blasts.**
The film-style alternative: simulate offline (EmberGen and similar), store frames in a sheet, and blend between frames using stored motion vectors. One write-up cut an explosion from 121 frames to 32 this way at close to double the resolution per frame. It does not react to the fight, so it suits one-shot blasts and a low-end mode, not the jet.

**8. Fire as the hit area (design, not rendering).**
*Ignitement* reads the reaction texture back and uses a threshold as one dynamic collider. Here the cone decides damage and the fire only shows it. Noted because it is the other half of what that game does; it would be a balance rework, and is not a recommendation.

## Not worth pursuing here

- **Full 3D volumes** (ray-marched grids): a student 96-cubed sim reports about 30 ms a frame for sim plus volume rendering. The game is 2D and gains nothing from the third dimension.
- **Learned super-resolution** (tempoGAN and similar): research code, not a fit for the Compatibility renderer.

## Suggested order

1. Advected detail (1) and height-map shading (4) together: both live in the render pass, both are cheap, and they can be judged by eye in one sitting.
2. Half-resolution flow (2), measured: frame time and a side-by-side.
3. Then decide between sharper advection (3), flow-riding embers (5) and shadowed light (6) on what the first two leave wanting.

## What was not checked

- No prototype, no frame timings, no profile of the current sim. Every cost above is an estimate from the pass counts.
- Whether the Compatibility renderer's limits (no compute shaders) rule out any particular radiance cascades layout. The published ones seen here use compute; fragment-pass versions exist but were not reviewed.
- The Unity article gives no frame times; the author only says the cost is comparable to a few post-processing effects.

## Sources

- [Making fire feel alive: Real-time fluid simulation in Ignitement (Unity blog, April 2026)](https://unity.com/blog/real-time-fluid-simulation-fire-vfx-ignitement-breakdown)
- [Real-Time Physically-Based Fluid Simulation on the GPU (V. Hinov, dissertation, 2014)](https://www.slideshare.net/ValentinHinov/project-dissertation-42420005)
- [Advected Textures (F. Neyret, 2003)](https://diglib.eg.org/items/c4bf80cc-23f0-4107-958d-e03c0b9c8ac4/full)
- [Flow Noise (Perlin and Neyret)](https://history.siggraph.org/learning/flow-noise-by-perlin-and-neyret)
- [Holographic Radiance Cascades for 2D Global Illumination (Freeman, Sannikov, Margel, 2025)](https://arxiv.org/abs/2505.02041)
- [Radiance Cascades: New Approach to Calculating Global Illumination (80.lv)](https://80.lv/articles/radiance-cascades-new-approach-to-calculating-global-illumination)
- [Dynamic 2D Lights and Soft Shadows (godotshaders.com)](https://godotshaders.com/shader/dynamic-2d-lights-and-soft-shadows/)
- [Creating optimized, convincing explosions for Unreal Engine 5 (flipbooks and motion vectors)](https://loronsodev.github.io/posts/explosion-fx)
- [Ignis Divinus: real-time 3D fire simulation (CS 184 report, 2025)](https://yijun-xiang.github.io/ignis-divinus/final-full.html)
- [Real-Time Simulation and Rendering of 3D Fluids (GPU Gems 3, ch. 30)](https://developer.nvidia.com/gpugems/gpugems3/part-v-physics-simulation/chapter-30-real-time-simulation-and-rendering-3d-fluids)
