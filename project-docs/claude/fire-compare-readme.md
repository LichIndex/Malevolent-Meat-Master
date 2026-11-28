# MMM Fire Compare

The same fight drawn two ways, side by side, for all seven fuels:

- **Left, options 3 + 4: baked flipbook + light.** A fluid simulation is run offline
  (`tools/bake_flames.py`) and saved as a looping 40-frame sprite sheet per fuel (the jet,
  plus a burning-body loop for mutants). In the game it plays like any sprite animation,
  turned with the nozzle. On top: the arena is dimmed and the flame throws a flickering
  coloured light on the ground, the pig and the mutants, plus a soft glow and heat haze.
- **Right, option 5: live simulation.** The same kind of fluid simulation runs every frame
  on the GPU at 320 x 180 (one cell = 2 x 2 game pixels). Mutants are solid, so the jet
  splashes and wraps around them; when you sweep, the stream bends like a hose; burning
  mutants feed flames back in; fat, gel, molten metal and oil rain out and keep burning
  where they land. It runs in the game's Compatibility renderer: 24 full-screen passes a
  frame in half-float render targets.

Both sides use the same per-fuel recipe (`data/fuels.json`) and the same colouring shader
(`fx/fire_look.gdshaderinc`). The only difference is where the heat, smoke and liquid
come from: a pre-made loop, or a simulation that reacts to the scene.

## Running it

Open this folder in Godot 4.7 and press Play (or run `compare.tscn`).

| Key | Does |
|---|---|
| 1-7 | Fuel: Hooch, Lard, Napalm, Thermite, Ion, Rad, Fryer |
| D | Toggle the scripted demo aim / aim with the mouse |
| L | Add the baked side's light to the live side (option 5 + 3) |
| S | Pixel-crisp / soft look |
| R | Restart the fight |
| F1 | Hide the help line |

Judge the live side's cost on your own machine: the recordings were made in a
software renderer, so their speed says nothing about your GPU.

## Files

- `data/fuels.json`: one fire recipe per fuel (palette, light, smoke, liquid, speed,
  cone, buoyancy, cooling, swirl, drips, pops, crackle). Shared by both sides.
- `tools/bake_flames.py`: the offline baker (Python, numpy, scipy). Writes
  `baked/<fuel>_jet.png` and `baked/<fuel>_burn.png`. Channels: R heat, G smoke,
  B liquid. Colour is applied at runtime, so palettes change without re-baking.
  `python3 tools/bake_flames.py --fuel fuel_lard --preview` rebakes one fuel.
- `fx/fire_look.gdshaderinc`: heat/smoke/liquid to colour, shared by both sides.
- `fx/baked_sheet.gdshader`, `scripts/baked_fire.gd`: the left side.
- `fx/sim_*.gdshader`, `fx/live_render.gdshader`, `scripts/live_fire.gd`: the right side.
- `scripts/timeline.gd`: the scripted fight (aim, mutants walking in and burning).
