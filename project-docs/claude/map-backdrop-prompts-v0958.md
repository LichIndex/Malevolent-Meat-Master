# Map backdrop prompts (after v0.9.58)

Decision (14 Nov 2026): **one fight backdrop per place**, fitting that place's faction and theme. This replaces the earlier plan of four backdrops by theme (maps-mutants-art-brief.md) and the single tinted `wasteland.png`.

## Size and layout

- Make each at **8:3**, as large as the tool gives; it is fitted to **3840 x 1440** in the game. The game shows the bottom-left of it: a 1280 x 720 window sees the bottom-left third, bigger windows see more to the right and upward.
- **Bottom fifth: flat, empty ground** running the full width (mutants walk here). No tall objects, no pits, no strong pattern.
- **Next quarter up: the place itself** (buildings, wrecks, landmarks), spread along the whole width with the most recognisable landmark in the **left third**.
- **Top half: sky only** (clouds, smoke, glow). It is seen only in tall windows.
- No characters, no creatures, no text that must be read, no UI, no frame.
- Keep the far left ground clear: the pig and his rig stand there.

## Shared block (paste before each place line)

> Wide side-view game background, 16-bit pixel art, post-apocalyptic dark comedy, chunky readable shapes, dark outlines, limited palette, soft atmospheric depth with two or three parallax-like distance layers, low horizon. The bottom fifth is flat empty walkable ground across the whole width. Landmarks sit in a band just above the ground, spread along the full width, the largest in the left third. The top half is open sky. No characters, no creatures, no text, no UI, no border. --ar 8:3

## The sixteen places

| Place | Faction (who) | Theme | Place line |
|---|---|---|---|
| Smokehouse Outskirts | none (home turf) | Balanced: the roadside | A cracked desert highway shoulder at dusk, leaning telephone poles, a faded billboard, a dead gas station and scrub in the distance, warm orange sky, dusty tan ground. |
| The Junk Bazaar | Bazaar Hagglers (swap-meet traders) | Balanced | A wasteland swap meet: rows of stalls under patched tarps and strings of bulbs, piled crates, hanging pots and hubcaps, bunting, a painted van; sandy trodden ground, hazy yellow afternoon sky. |
| Dead Drive-In | Reel Cult (film-loop preachers) | Balanced | An abandoned drive-in cinema at night: a huge cracked screen glowing pale with a flickering projector beam, rows of rusted cars and speaker posts, a snack hut with a dead neon sign; cracked asphalt ground, deep purple sky. |
| The Food Court | Mallrat Gangs (escalator raiders) | Balanced | The gutted atrium of a dead shopping mall open to the sky: broken escalators, dead fast-food counters with smashed signs, toppled plastic tables, graffiti, a dry fountain; dirty tiled floor, pink dusk through the collapsed roof. |
| Rust Flats | Rust Barons (scrap warlords) | Armor: the scrapyard | A flat rust-red plain of sheet metal and wrecked car bodies, a warlord's fort of welded plates with spiked banners, chimneys with glowing furnace mouths; packed red-brown dirt, hot orange haze. |
| Scrap Mountain | Tin Monks (junk-welding hermits) | Armor | A mountain of crushed cars rising in the left third, tiny welded hermit shrines and prayer flags of tin on its slopes, welding sparks, cranes with magnets; oily grey gravel ground, pale overcast sky. |
| Tank Graveyard | The Ironsides (tread-riding road warriors) | Armor | Rows of rusted battle tanks to the horizon, turrets askew, tread tracks, a camp of tarps and war banners among them, barbed wire; churned grey-brown mud ground, cold steel-blue sky. |
| Smelter Pits | Slag Brothers (furnace-stoking cultists) | Armor | Open furnaces and slag pits glowing orange, crucibles on chains, soot-black chimneys, rivers of molten metal behind low walls, cult icons hammered from iron; black cinder ground, red smoke-filled sky. |
| Glow Crater | Glow Cult (radioactive zealots) | Shield: the glow | The rim of a vast crater glowing green, crooked shrines of barrels with radiation trefoils, glowing crystals, robed-figure statues, green mist; pale ashen ground, dark sky with a green aurora. |
| Reactor Row | Reactor Choir (hymn-singing technicians) | Shield | A row of huge cooling towers venting teal-lit steam, pipes like organ pipes, control sheds with stained-glass windows, warning lights; smooth concrete ground, teal night sky. |
| The Neon Strip | Neon Saints (casino ghouls) | Shield | A ruined casino boulevard still lit: towering neon signs in pink and cyan (shapes only: dice, cards, a saint's halo), dead palm trees, a toppled slot machine pile; wet reflective asphalt ground, black sky with a magenta glow. |
| Static Fields | Storm Callers (lightning-rod nomads) | Shield | An open plain of tall lightning rods and wire antennas to the horizon, nomad tents with copper coils, forks of lightning striking the rods; scorched blue-grey earth, heavy storm clouds lit violet-blue. |
| Sewer Delta | Sewer Kings (underground mutant royalty) | Health: the wet | Giant concrete outfall pipes pouring into a sluggish delta, a throne-like pile of junk in one pipe mouth, crowns and banners of rags, dripping moss, reeds; damp silt ground, murky blue-violet dusk. |
| The Flesh Farms | Meat Ranchers (mutant cattle barons) | Health | A mutant cattle ranch: broken pens and bent steel fences, a sagging red barn, a windmill, feed troughs, hanging hooks, huge skulls on posts; trampled reddish mud ground, salmon-pink sky. |
| Fungal Bog | Spore Mothers (mushroom matriarchs) | Health | A bog of giant mushrooms and shelf fungi, drifting spores, mushroom-cap huts with round doors, hanging root curtains, pale glowing puffballs; soft dark mud ground, yellow-green misty sky. |
| Bloat Marsh | Gluttons' Court (swollen swamp nobles) | Health | A swamp of rendered fat: greasy yellow pools behind the ground strip, a sunken banquet hall with tilted columns and a long rotten feast table, chandeliers in dead trees, fat candles; slick olive-brown ground, sickly yellow-green sky. |

## What happens when the art arrives

- Each is fitted to 3840 x 1440 and wired to its place; the per-place tint goes (the art carries the colour).
- The mirrored repeat and the flat sky band from v0.9.56 are no longer needed for windows up to 3840 x 1440.
- The Smokehouse stand at the Outskirts is its own sprite, not part of the backdrop (art survey 1, A1).
- File names to use: `bg_<place id>.png` (outskirts, rust_flats, glow_crater, sewer_delta, junk_bazaar, drive_in, food_court, scrap_mountain, tank_graveyard, smelter_pits, reactor_row, neon_strip, static_fields, flesh_farms, fungal_bog, bloat_marsh). Any order; they can go in one at a time.
