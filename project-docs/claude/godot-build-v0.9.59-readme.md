# Malevolent Meat Master: v0.9.59 (sixteen places)

Released on GitHub with a Windows build (branch `versions/v0.9.59`).

## What changed

- **Every place has its own fight backdrop**, made in Midjourney from the prompts in `map-backdrop-prompts-v0958.md` and fitted with `tools/art_pipeline/backdrops_v0959.py`. Files: `assets/sprites/env/bg_<place id>.webp` (3584 x 1344; the Neon Strip is 3584 x 988 after its black bars were cut).
- All sixteen used to share `wasteland.png`, tinted with the place's colour. The tint is no longer applied in fights. The old wasteland stays as the fallback and behind the main menu.

## How a backdrop sits

- Anchored at the screen's bottom-left corner (`run._fit_view`).
- Drawn at its own scale, set in `data/art_manifest.gd` ("scale", 0.72 to 0.837), chosen so the painting's ground is about 250 px tall on a 720-high screen.
- A 1280 x 720 window sees the lower-left part; a bigger window sees more to the right and upward.
- A window taller than the painting scales it up to cover, so there is no flat sky band. The mirrored repeat only starts past the painting's width (about 2580 to 3000 px at 100% UI size on a 1080-high screen, 3840 at 1440 high).

## Scales and ground

| Place | Scale | Size on a 720 screen | Ground |
|---|---|---|---|
| Outskirts | 0.720 | 2580 x 967 | 401 |
| Junk Bazaar | 0.720 | 2580 x 967 | 251 |
| Drive-In | 0.720 | 2580 x 967 | 329 |
| Food Court | 0.837 | 2999 x 1124 | 224 |
| Rust Flats | 0.720 | 2580 x 967 | 270 |
| Scrap Mountain | 0.775 | 2777 x 1041 | 249 |
| Tank Graveyard | 0.837 | 2999 x 1124 | 224 |
| Smelter Pits | 0.837 | 2999 x 1124 | 213 |
| Glow Crater | 0.837 | 2999 x 1124 | 202 |
| Reactor Row | 0.792 | 2838 x 1064 | 250 |
| Neon Strip | 0.837 | 2999 x 826 | 215 |
| Static Fields | 0.837 | 2999 x 1124 | 224 |
| Sewer Delta | 0.837 | 2999 x 1124 | 157 |
| Flesh Farms | 0.720 | 2580 x 967 | 261 |
| Fungal Bog | 0.837 | 2999 x 1124 | 191 |
| Bloat Marsh | 0.837 | 2999 x 1124 | 191 |

## Known limits

- The field is 300 px tall and most paintings' ground is thinner, so mutants on the far lane walk in front of the foot of the scenery (most on the Sewer Delta, Fungal Bog and Bloat Marsh).
- On a 1280 x 720 window the tops of tall landmarks (the Outskirts billboard, Scrap Mountain's peak, the Neon Strip's dice) are above the screen; they show from about 1600 x 900 up.
- The fight HUD covers the top-left of the scenery.
- The original 6 MB PNGs are not in the repo; the game's copies are WebP (about 9 MB for all sixteen).
- The Neon Strip and the Drive-In have readable sign text ("CASINO", "SNACK") from the generator.
- Not done: the Smokehouse stand as its own sprite at the Outskirts; any per-place change to the map tab or the menu.
