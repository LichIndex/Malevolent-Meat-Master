# Art decisions and PixelLab plan (v0.9.39, 12 Nov 2026)

Follows `maps-mutants-art-brief.md`. Records both surveys' answers, the later decisions made in chat, what PixelLab can and can't do, and the generated results. No art is in the game yet and no code has changed.

## Survey 1: Maps and Mutants (9 of 10 answered)

| # | Question | Answer |
|---|---|---|
| A1 | Smokehouse stand | Out of the battlefield image; its own sprite at the Outskirts |
| A2 | Horizon landmark per map | Later, once the four themes are in |
| A3 | Per-map tints | Keep, lighter, re-picked inside each theme |
| B1 | Mutants: sheets or tint | New sheets, plus a theme tint built now as a stopgap |
| B2 | Present variations | Superseded by survey 2, B3 |
| B3 | Glowbag sacs | Cyan on Shield maps, green elsewhere |
| B4 | Elites | A drawn mark, one small overlay sprite |
| C1 | Boss bodies | One body a theme, plus a piece a map (4 bodies, 16 pieces) |
| D1 | Which theme first | All at once |
| D2 | Who makes the images | PixelLab, run by Claude |

## Survey 2: PixelLab Art Survey (14 of 14 answered)

| # | Question | Answer | Recommended? |
|---|---|---|---|
| A1 | The battlefield | Throw out the present image; draw four new fields at 640 x 360, doubled. Parked after the size test failed | No |
| B1 | Test sprite's style | More grotesque and funnier: bigger heads, odder bodies | No |
| B2 | Which sheets | All 20: the Balanced skins are redrawn too | Yes |
| B3 | Present variations | Retire them when the new Balanced skins land | Yes |
| B4 | Sprite size | Same canvas and feet position as now | Yes |
| B5 | Walk frames | Four | Yes |
| B6 | Review | One finished type across all four themes, then the rest | Yes |
| C1 | Per-map boss piece | Whichever suits each boss's name; Claude picks | No |
| C2 | Elite mark | A mark floating above the head | Yes |
| D1 | Rig art starts from | Everything fresh now; joins re-fitted in the game | No |
| D2 | Tanks a fuel | Two or three a fuel, picked by rack slot | No |
| D3 | Tier on a tank | Pips only | Yes |
| D4 | Test fuel | Rad Syrup | Yes |
| E1 | The repo | Generate now; repo attached later and Claude commits then | Yes |
| E2 | Note | "Put the assets onto GitHub if you run into issues accessing the PC. I am at work." | |

## Decisions made in chat after the surveys

- **Mutants are a distinct creature in each theme, not one body recoloured.** This replaces the brief's rule that a type keeps one silhouette across themes. What a type keeps is its role: canvas, size class, speed and which defense it shows.
- **Mutants are mutated flesh. The human-derived ones grab whatever is around to use as armor.** So no robots and no clean manufactured armour: bare skin shows under the junk, and the junk comes from the theme's place (scrapyard, power station, swamp, roadside).
- Battlefields are parked.
- Rig: gun, hose, rack and the other parts keep the recolour shader (generated in colour, then split into a grey base plus a detail layer). Tanks get baked colour, two or three designs a fuel. Style comes from the Midjourney fuel guides in `rig-fuel-styles.md`.

## PixelLab: account and what was learned

Account: Tier 2 (Pixel Artisan), 5,000 generations a cycle, resets 12 Dec 2026. 167 spent, 4,833 left.

How a mutant sheet is made (2 to 5 generations):
1. One frame with `create_image_pixflux` at the type's canvas, from a text description plus a forced theme palette (`color_image`). Retry with a new seed or wording if it is wrong.
2. `animate_image`, 4 frames. It returns the input frame plus four; the sheet uses the input and the first three.
3. Fitted locally: alpha snapped, mirrored if it came out facing right, one shift per sheet so the feet sit on the anchor, laid out as one row.

Things to know:
- Wording that works: "mutated human", "has grabbed [place] junk for armor", "bare [arms/belly] show it is flesh under the junk", "strict side profile view facing left". Saying "knight", "guard in armour" or "golem" gets a robot or a suit of plate.
- PixelLab leans to one stock "fat brute" for anything described as a hulk or giant; a different posture or animal shape (knuckle-walking like a gorilla, slug) is what breaks it.
- Restyling one frame into another theme (start image at strength 80 plus a palette) keeps the body and changes the colours. At strength 220 almost nothing changes.
- About one sprite in six comes out facing right or front-on whatever the prompt says.
- `create_image_pro` at 640 x 360 (25 generations) returned the scene letterboxed: 446 x 251 inside a grey border, so doubled it is 892 x 502, short of 1281 x 720.
- At most 10 jobs run at once. Sizes above about 128 px must be divisible by 4. A walk for a 172 px frame costs 2 generations, smaller ones 1.
- The workspace can't download from PixelLab directly; images come back through the connector only.
- The private repo could not be attached to this chat, so nothing is committed.

## Results (12 Nov 2026)

Bundle: `mmm_pixellab_art_v3.zip` (20 mutant sheets and 24 tanks; delivered in chat, not in the repo). It supersedes v1 (one body recoloured a theme) and v2 (distinct designs, before eight were redone).

**Mutants: 20 sheets, fitted.**

| Type | File stem | Sheet | Frame | Feet anchor |
|---|---|---|---|---|
| Shambler | `enemy_shambler_<theme>.png` | 384 x 96 | 96 x 96 | (48,93) |
| Skitter | `enemy_skitter_<theme>.png` | 360 x 60 | 90 x 60 | (45,57) |
| Glowbag | `enemy_glowbag_<theme>.png` | 408 x 108 | 102 x 108 | (51,105) |
| Scrapper | `enemy_scrapper_<theme>.png` | 504 x 126 | 126 x 126 | (60,120) |
| Tumor Hulk | `enemy_tumor_hulk_<theme>.png` | 696 x 174 | 174 x 174 | (84,171) |

Nothing is clipped. Two sheets sit a few pixels off the anchor so the art fits the cell: Glowbag Health (3 px) and Scrapper Shield (2 px).

The designs:

| Type | Balanced: the roadside | Armor: the scrapyard | Shield: the glow | Health: the wet |
|---|---|---|---|---|
| Skitter | Hairless rat-dog | Hubcap crab on rebar legs | See-through newt with a glowing skeleton | Wide-mouthed mudskipper frog |
| Shambler | Diner cook in an apron and paper hat | Tall bucket-head dragging a chain | Gaunt blue mutant in a torn hazmat cape | Pot-bellied toad-man under a mushroom cap |
| Glowbag | Goggled carrier with green sacs in a trolley | Gas-masked hauler with a leaking drum | Hunchback in a hazmat jacket under a cluster of cyan sacs | Spiked toad with glowing pods |
| Scrapper | Brute with a stop-sign shield and tyre pauldron | Grey ogre in a pot helmet with a car door on its back | Blue mutant in a hard hat with a breaker box on its back and an arcing panel shield | Beaked swamp mutant with a manhole cover on its back |
| Tumor Hulk | Huge fat strongman | Grey giant with an oil drum on one shoulder and a hook hand | Knuckle-walking pale giant with a glowing shoulder | Pink slug-dinosaur with mushrooms on its back |

Still imperfect:
- Scrapper Armor and Scrapper Health carry their shield on the back, not in front, and the Armor one shows more bare chest than plate.
- Hulk Armor is close in build to the Balanced Hulk, and wears less junk than asked.
- No Hulk has tumours; PixelLab has not drawn them in any try.
- Skitter Armor (the hubcap crab) reads more machine than flesh.
- The Balanced row has not been revisited under the scavenged-armor rule.

**Tanks: 24 drawn**, three for each of the seven fuels and the neutral style: `tank_<fuel>_1..3.png`, fuel being `neutral`, `rad`, `fryer`, `hooch`, `ion`, `thermite`, `napalm`, `lard`. All on a 64 x 128 canvas; the game's tank canvas has not been checked, so sizes are provisional. `fryer_2`, `thermite_2` and `lard_2` have an open flame on top, and `napalm_2` shows fire inside though Swamp Napalm's guide has no glow. Tank widths vary a lot.

**Battlefield:** one scrapyard test, 892 x 502, style only; wrong size.

## Still to make

4 boss bodies and 16 boss pieces, the elite mark, the Smokehouse stand, the rig parts (gun, hose, rack and the rest, for the shader), and the battlefields when they are picked up again. Then the code side once the repo is reachable: manifest entries, theme creatures by map, retiring the old variations, the tint stopgap (now of doubtful use, since each theme has its own creatures).
