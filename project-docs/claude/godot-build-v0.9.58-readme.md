# Malevolent Meat Master: v0.9.58 (fuel icons)

Released on GitHub with a Windows build (branch `versions/v0.9.58`).

## What changed

- **An icon for every fuel**, cut from the sheet at `art_src/fuels_v0958/sheet.png` with `tools/art_pipeline/fuels_v0958.py` (the v0.9.52 cutter):
  - Rendered Lard: the lard bucket
  - Fryer Oil: the amber jug
  - Swamp Napalm: the jar with the rag
  - Rocket Hooch: the XXX jug
  - Ion Gel: the glowing cell
  - Rad Syrup: the green flask
  - Thermite Slurry: the molten crucible
  - the plain red jerrycan: a tank with no fuel (`icon_fuel`)
- `FuelDB.icon_of(fuel_id)` gives a fuel's icon id (`"icon_" + id`); the seven are in `data/art_manifest.gd`.
- **Where they show:** the fight HUD's tank rows (own colours, 26 px; it was one icon tinted with the fuel's colour), the Loadout tab's TANK buttons, a tank's details and LOAD buttons, and a still's panel in Production.

## Fight backdrops: where things stand (for the next decision)

- The game has **one** fight backdrop, `assets/sprites/env/wasteland.png` (1281 x 720), tinted with each place's colour for all sixteen places.
- Since v0.9.56 a wider window repeats it mirrored to the right, and a taller window puts one flat colour above it.
- Open questions: one backdrop per place, per theme (four) or per faction; how tall and wide the art should be so big windows need no mirroring or flat sky; whether layers should scroll (parallax).
