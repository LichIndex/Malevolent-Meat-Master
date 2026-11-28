# Flamethrower art: Midjourney prompts, one style per fuel

**What this is for.** The v0.8.5 flamethrower is built from base shapes: SVGs, pixelated in greys and recoloured in the game. Midjourney sets the *look* for each fuel. Its outputs come back here, and the palette, materials, outlines, wear and rivets get folded into the SVG sources and the recolour ramps. Midjourney is the style target, not the final sprites: the attachment points stay fixed so parts keep lining up.

**Layout and style are separate.**
- The **layout** follows the tank count: **A Compact** (1 tank), **B Heavy** (2), **C Streamlined** (3 or 4).
- The **style** (materials, colour, decoration) follows the **fuel**: seven styles.

## The reference images
| File | What it is | Use it as |
|---|---|---|
| `flamethrower_A_compact.png`, `flamethrower_B_heavy.png`, `flamethrower_C_streamlined.png` | Each layout: the pack, filter, fuel line and gun, apart, side view, greyscale | **Image prompt** (keeps the shapes and where things go) |
| `flamethrower_parts_sheet.png` | Every module and its variants (nozzles, pumps, filters...) | **Image prompt** for the parts-sheet prompt |
| `game_style_reference.png` | The pig in the game, with the new rig | **Style reference** (keeps the game's pixel-art look) |

**On the website**, drag the layout image into the image-prompt slot and the game screenshot into the style-reference slot, then paste a prompt.
**On Discord**, put the layout image's URL first in the prompt, and add `--sref <screenshot URL>` at the end.
Useful dials:
- `--iw` (image weight): higher keeps the shapes. Try 1.5 to 2.
- `--sw` (style weight): higher pulls harder toward the game's look. Try 200 to 400.
- On V7, `--oref <layout URL> --ow 150` (Omni Reference) is another way to hold the shape.

Every prompt ends with `--ar 2:1 --style raw --no person, character, text, watermark`. If your model version rejects `--style raw`, drop it.

## 0. The house style (run first, no fuel)
Use this to settle the shared look before the fuels: outline weight, shading and how much grime.
```
side view facing right, modular backpack flamethrower as a 2D game asset: an upright tank frame with fuel tanks fixed inside and a strap across each tank, a filter canister hanging under the frame, a ribbed fuel hose sagging to the gun, a pistol grip with a pump block on top, a cover plate running over the barrel, a long barrel ending in a flared nozzle, a thin pilot-light pipe under the barrel with a small flame at the tip, HD pixel art, 16-bit beat-em-up sprite style, chunky dark outlines, hand-shaded metal with three tones and a highlight, gritty post-apocalyptic butcher-punk, scuffed and dented, isolated on a flat light grey background --ar 2:1 --style raw --no person, character, text, watermark
```

## 1. Rendered Lard (pale tallow yellow, Rendering Kettle)
```
side view facing right, modular backpack flamethrower as a 2D game asset, rendering-kettle style: cast iron and greasy brass, pale yellow tallow smeared over the tanks and dripping from the seams, wax-sealed caps, butcher's twine lashings, meat hooks hanging off the frame, kitchen grime, warm pale yellow and dark iron palette, an upright tank frame with fuel tanks fixed inside, a filter canister under the frame, a ribbed fuel hose, a pistol grip with a pump on top, a cover over the barrel, a flared nozzle, a pilot-light pipe under the barrel, HD pixel art, 16-bit sprite style, chunky dark outlines, gritty post-apocalyptic, flat light grey background --ar 2:1 --style raw --no person, character, text, watermark
```

## 2. Swamp Napalm (bog green, Bog-Gas Fermenter)
```
side view facing right, modular backpack flamethrower as a 2D game asset, bog-gas fermenter style: swamp-rotted riveted steel, moss and algae in the joints, rope lashings, dried marsh mud, murky green gel bubbling behind glass sight windows, corroded green-bronze fittings, sickly bog green and mud brown palette, an upright tank frame with fuel tanks fixed inside, a filter canister under the frame, a ribbed fuel hose, a pistol grip with a pump on top, a cover over the barrel, a flared nozzle, a pilot-light pipe under the barrel, HD pixel art, 16-bit sprite style, chunky dark outlines, gritty post-apocalyptic, flat light grey background --ar 2:1 --style raw --no person, character, text, watermark
```

## 3. Thermite Slurry (molten orange, Crucible Furnace)
```
side view facing right, modular backpack flamethrower as a 2D game asset, crucible-furnace style: scorched heat-blued iron, glowing orange seams and cooling vents, heavy foundry rivets, cracked ceramic heat shields, slag drips, a few sparks, molten orange and charcoal black palette, an upright tank frame with fuel tanks fixed inside, a filter canister under the frame, a ribbed fuel hose, a pistol grip with a pump on top, a cover over the barrel, a flared nozzle, a pilot-light pipe under the barrel, HD pixel art, 16-bit sprite style, chunky dark outlines, gritty post-apocalyptic, flat light grey background --ar 2:1 --style raw --no person, character, text, watermark
```

## 4. Ion Gel (electric cyan, Capacitor Stack)
```
side view facing right, modular backpack flamethrower as a 2D game asset, capacitor-stack style: white ceramic insulators, wound copper coils, taped cable bundles, crackling electric blue glow through the tank windows, scavenged electronics and circuit boards, warning decals, electric cyan and gunmetal palette, an upright tank frame with fuel tanks fixed inside, a filter canister under the frame, a ribbed fuel hose, a pistol grip with a pump on top, a cover over the barrel, a flared nozzle, a pilot-light pipe under the barrel with an electric arc, HD pixel art, 16-bit sprite style, chunky dark outlines, gritty post-apocalyptic, flat light grey background --ar 2:1 --style raw --no person, character, text, watermark
```

## 5. Rocket Hooch (moonshine cream, Copper Moonshine Still)
```
side view facing right, modular backpack flamethrower as a 2D game asset, copper moonshine-still style: hammered copper and brass, coiled copper tubing, mason-jar sight glasses of clear liquor, wooden barrel staves held by iron hoops, corks and twisted wire, a hand-painted XXX on a tank, copper, cream and dark wood palette, an upright tank frame with fuel tanks fixed inside, a filter canister under the frame, a ribbed fuel hose, a pistol grip with a pump on top, a cover over the barrel, a flared nozzle, a pilot-light pipe under the barrel, HD pixel art, 16-bit sprite style, chunky dark outlines, gritty post-apocalyptic, flat light grey background --ar 2:1 --style raw --no person, character, text, watermark
```

## 6. Rad Syrup (acid green glow, Glow Vat)
```
side view facing right, modular backpack flamethrower as a 2D game asset, glow-vat style: lead-lined drums, yellow and black hazard stripes, radioactive acid-green syrup glowing through round windows, sticky glowing drips, geiger dials and rubber gaskets, acid green, hazard yellow and lead grey palette, an upright tank frame with fuel tanks fixed inside, a filter canister under the frame, a ribbed fuel hose, a pistol grip with a pump on top, a cover over the barrel, a flared nozzle, a pilot-light pipe under the barrel, HD pixel art, 16-bit sprite style, chunky dark outlines, gritty post-apocalyptic, flat light grey background --ar 2:1 --style raw --no person, character, text, watermark
```

## 7. Fryer Oil (golden fry, Deep-Fry Drum)
```
side view facing right, modular backpack flamethrower as a 2D game asset, deep-fry drum style: grease-stained stainless steel and chrome, fry-basket wire mesh, diner kitchen fittings and knobs, golden bubbling oil behind the sight glass, crispy batter crumbs stuck in the seams, golden orange and greasy chrome palette, an upright tank frame with fuel tanks fixed inside, a filter canister under the frame, a ribbed fuel hose, a pistol grip with a pump on top, a cover over the barrel, a flared nozzle, a pilot-light pipe under the barrel, HD pixel art, 16-bit sprite style, chunky dark outlines, gritty post-apocalyptic, flat light grey background --ar 2:1 --style raw --no person, character, text, watermark
```

## The parts sheet (any fuel)
Once a fuel's look is settled, this asks for its parts one by one. Use `flamethrower_parts_sheet.png` as the image prompt, and that fuel's best result as the style reference. Swap the style words in the brackets.
```
2D game sprite sheet of separate flamethrower parts laid out in rows on a flat light grey background, side view facing right: backpack tank frames, upright fuel tanks, tank straps, filter canisters, pistol grips, pump blocks, barrel cover plates, nozzles (flared bell, flat fan, wide blower, narrow pinhole, shower head), pilot-light pipes, [FUEL STYLE WORDS FROM ABOVE], HD pixel art, 16-bit sprite style, chunky dark outlines, each part apart with space around it --ar 3:2 --style raw --no person, character, text, watermark
```

## What to bring back
- For each fuel, the one or two results you like best (whole images are fine).
- A note on anything to keep or avoid (say, "the copper coils, not the jars").

From those I'll take for each fuel:
- its colour ramp (shadow, base, light, highlight);
- its accent colours (glass, glow);
- its surface details (rivets, wraps, fins, drips, hazard stripes).

These go into the SVG sources as a per-fuel detail layer, and the recolour shader gets the ramp.
