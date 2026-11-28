# Malevolent Meat Master: v0.9.61 and v0.9.62 (the new pig, truck, cat and roof tanks)

Both released on GitHub with Windows builds (`versions/v0.9.61`, `versions/v0.9.62`). v0.9.61's new art was blurred; v0.9.62 fixes that, so v0.9.62 is the one to play.

## The art and where it comes from

- Sources: `art_src/pig_v0961/` (pig holding pose, standing, dead; truck with a bare roof rack; the cat front and three-quarter; the transparent versions `*_clear.png`) and `art_src/tanks_v0962/` (seven four-tank assemblies, 560 x 209, mounted at (395, 226) of the truck picture).
- Pipelines: `tools/art_v4/pig_v0961.py` and `tools/art_v4/tanks_v0962.py`. No AI redraw: the backdrop is removed and each picture is scaled down once. A PixelLab conversion was tried first and rejected (it lost too much).
- **Rule learned in v0.9.62: sprites are cut at exactly their size on screen and drawn pixel for pixel**, like the gun and the mutants. v0.9.61 saved them at twice that size and let the game smooth them down, which blurred the pig. The cut now does a premultiplied Lanczos shrink, an unsharp mask, and hard edges (`SS = 1`, `shrink()`).

## The pig

- 133 px tall, as before. `player_body` frames: idle (the holding pose without the far arm), blink, hurt, dead, stand (spare).
- `player_forearm`: the far arm, turning about a shoulder hidden behind the apron so its hand stays on the barrel. Drawn behind the body (`GunRig.arm_back`).
- `player_hands`: the fist at his chest, drawn over the gun's grip. The gun turns about it.

## The truck and the cat

- `meat_truck` at 0.40 of the picture (559 x 311). Its origin is where the pig stands on the rear deck. Taller than the old truck: its tyres run off the bottom of the screen.
- `meat_truck_rail`: the deck's rail and banner, drawn again over the pig's feet.
- `truck_cat`: two frames (front, looking aside). He breathes, glances (more often toward the fight), pads along the counter, and ducks under it when the pig is hit (`run._truck_cat_idle`, `cat_duck`).

## The roof tanks

- One look a fuel: Fryer Oil = deep-fry drum, Swamp Napalm = bog-gas fermenter, Rendered Lard = tallow drum, Thermite Slurry = crucible furnace, Ion Gel = capacitor stack, Rocket Hooch = copper still, Rad Syrup = glow vat.
- The game racks one to four tanks, each with its own fuel, so an assembly is not used whole. From each, its first tank (a full-height slice) and its left end (pipes and gauge) are saved as `roof_tank_<fuel>` and `roof_cap_<fuel>`.
- `GunRig.build` lines the tanks up from beside the pig leftward (`ROOF_ROW_RIGHT`), each in its fuel's look, and ends the row with the last tank's fuel's left end. The loaded tank is lit, the rest dimmed; the fuel line leaves the loaded tank's top.
- The old rack, tank and filter sprites are still in the project but are not drawn in a fight.
- Previews (Loadout tab, FLAMETHROWER STATUS, main menu) set `GunRig.preview`: the row stands on the ground behind him, overlapped so four fit.

## The fight's view

- `RunController.VIEW_LEFT = 140`: the camera and backdrop sit 140 px left of the field's zero so a row of four tanks is on screen. The pig, lanes, spawn line and ranges did not move; 140 px less of the far right is seen.
- Backdrops are drawn with plain linear filtering (no mipmaps).

## Known limits

- Unused parts of the assemblies: the under-rack drum, the right-end exhaust on some, and the other three tanks of each (some are clipped at the picture's right edge).
- The gun, hose and filter parts are still the old art; next to the new pig they are a different style.
- In previews with three or four tanks the row is overlapped, not as it sits on the truck.
- The cat has no walk frames: he slides along the counter with a bob.
- The standing pose is in the sheet but unused.
