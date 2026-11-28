# PixelLab art results (v0.9.39, 12 Nov 2026)

What has been generated so far and what state it is in. This replaces the Results and Still to make sections of `art-decisions-pixellab-v0939.md`, which keeps the survey answers, the rules and the PixelLab notes. Nothing here is in the game or the repo yet.

Bundle: `mmm_pixellab_art_v7.zip` (delivered in chat): mutants, bosses, boss pieces, the two marks and tanks. 245 of 5,000 generations used.

## Decisions since the surveys

- Boss size is accepted as drawn: 256 x 256 frames, about one and a half times a Hulk.
- **Elite mark:** a radiation symbol floating above the head, the yellow warning-sign version dripping green slime (`elite_mark.png`, 32 x 32). This replaces the floating skull or crown first drawn.
- **Boss mark:** a glowing green skull wreathed in green flames, floating above the head (`boss_mark.png`, 48 x 48). New: bosses had no mark in the brief.
- **The rig is on the back burner.** How to draw it is undecided. The constraint that decides it: the gun's modularity is very important, so whatever approach is chosen has to keep parts swappable and lining up.

## Mutants: 20 sheets, fitted

| Type | File stem | Sheet | Frame | Feet anchor |
|---|---|---|---|---|
| Shambler | `enemy_shambler_<theme>.png` | 384 x 96 | 96 x 96 | (48,93) |
| Skitter | `enemy_skitter_<theme>.png` | 360 x 60 | 90 x 60 | (45,57) |
| Glowbag | `enemy_glowbag_<theme>.png` | 408 x 108 | 102 x 108 | (51,105) |
| Scrapper | `enemy_scrapper_<theme>.png` | 504 x 126 | 126 x 126 | (60,120) |
| Tumor Hulk | `enemy_tumor_hulk_<theme>.png` | 696 x 174 | 174 x 174 | (84,171) |

Themes are `balanced`, `armor`, `shield`, `health`. Four walk frames in one row, facing left. Nothing is clipped; two sheets sit 2 to 3 px off the anchor so the art fits the cell.

| Type | Balanced: the roadside | Armor: the scrapyard | Shield: the glow | Health: the wet |
|---|---|---|---|---|
| Skitter | Hairless rat-dog | Hubcap crab on rebar legs | See-through newt with a glowing skeleton | Wide-mouthed mudskipper frog |
| Shambler | Bug-eyed diner cook in an apron and paper hat | Tall bucket-head dragging a chain | Gaunt blue mutant in a torn hazmat cape | Pot-bellied toad-man under a mushroom cap |
| Glowbag | Cone-hatted mutant hauling a trolley of green sacs | Gas-masked hauler with a leaking drum | Hunchback in a hazmat jacket under cyan sacs | Spiked toad with glowing pods |
| Scrapper | Orange brute with a stop sign and a tyre on its back | Grey ogre in a pot helmet with a car door on its back | Blue mutant in a hard hat with a breaker box and an arcing panel shield | Beaked swamp mutant with a manhole cover on its back |
| Tumor Hulk | Tan giant leaning on a parking meter, tyre on its back | Grey giant with an oil drum on one shoulder and a hook hand | Knuckle-walking pale giant with a glowing shoulder | Pink slug-dinosaur with mushrooms on its back |

The Roadside Skitter is the earlier rat-dog; a redraw came out as a plain rat and was not used.

Imperfect:
- Roadside Scrapper's stop sign is small and it wears little junk; the Scrapyard and Wet Scrappers carry their shield on the back.
- Roadside Shambler and Glowbag have a few pixels of ground shadow under the feet that should be cleaned off.
- No Hulk has tumours.
- The hubcap-crab Skitter reads more machine than flesh.

## Bosses: 4 sheets

A boss frame is 256 x 256, not the 330 x 330 the brief proposed: PixelLab can't animate a frame larger than 256. Sheet 1024 x 256, four frames in a row, feet anchor (128,250), facing left. A boss stands about 225 to 238 px tall against the Hulk's 146 to 161.

| File | Boss | Look |
|---|---|---|
| `boss_balanced.png` | The Regular | Vast pale diner patron in a traffic-cone hat, green sacs on its back, a car-bonnet shield on one arm |
| `boss_armor.png` | The Wreck | Grey ogre banded in rusty scrap, bare belly showing |
| `boss_shield.png` | The Lantern | Skeletal cyan mutant with a collar of glowing orbs |
| `boss_health.png` | The Bloat | Pink mound with a gaping mouth and mushrooms across its back |

Imperfect: the walks are subtle (mostly arms and a little leg), so bosses may look like they slide. The Lantern came out muscular where the brief asks for gaunt.

## Boss pieces: 16, one a map

64 x 64 each, `bosspiece_<theme>_<name>.png`. Meant to sit on the boss's head; the head position for each boss frame still has to be set in the game.

| Theme | Pieces |
|---|---|
| Balanced | Old Gristle: bitten chef's toque. The Haggler King: junk crown. The Double Feature: popcorn-bucket hat and 3D glasses. The All-You-Can-Eat: stack of dirty plates |
| Armor | The Rust Colossus: crested helmet. The Scrapheap Titan: exhaust-pipe crown. The Iron Hog: pig-snout welding mask. The Slag Golem: cracked slag cap |
| Shield | The Glowing One: neon halo. The Choirmaster: horn headset. The Bouncer: sunglasses with a neon visor. The Storm Caller: colander with a lightning rod |
| Health | The Bloated Matriarch: mouldy bonnet. The Prize Steer: horns with a rosette. The Sporemother: mushroom crown. The Big Bloat: tiny party hat |

Imperfect: four pieces include part of a head or face that would cover the boss's own (Double Feature, Bouncer, Bloated Matriarch, Prize Steer). The Rust Colossus helmet is a clean bronze helmet, not a car grille.

To settle in the game: a boss now wears a head piece and has the skull mark floating above it, so the mark needs to sit clear of the tallest piece.

## Marks: 2, chosen

| File | For | Size | Look |
|---|---|---|---|
| `elite_mark.png` | Elites | 32 x 32 | Yellow radiation warning sign dripping green slime |
| `boss_mark.png` | Bosses | 48 x 48 | Dark skull wreathed in green flames |

Both float above the head. Known trade-offs of the picks: the yellow sign is small on screen and no longer matches the green elite glow; the flaming skull's face is dark, so from a distance it reads as a green flame.

## Tanks: 24

Three for each of the seven fuels and the neutral style, `tank_<fuel>_1..3.png`, on a 64 x 128 canvas (provisional; the game's tank canvas has not been checked). Three have an open flame on top (`fryer_2`, `thermite_2`, `lard_2`) and `napalm_2` shows fire inside.

## Rig parts: on the back burner

A first pass of 20 greyscale part sprites was made and is not usable as a set (it was in the v4 bundle under `rig_first_pass/` and is left out since).

What was learned, for when the rig is picked up again:
- Asked for one at a time, parts come back at different scales and angles (some side-on, some three-quarter), so they don't join.
- The "receiver" came back as a whole pistol; the retry was a bare cube. All three racks were drawn with tanks already in them. The fan nozzle looked like the bell nozzle.
- A whole Rad Syrup gun drawn in one image read well.
- Options to weigh against the modularity requirement: draw each fuel's gun whole and cut it into parts over a fixed layout; keep the present SVG-built parts as the shapes and use PixelLab only for surface detail on top of each one; or draw each part over a fixed layout guide so scale and joins are set before PixelLab touches it. The last two need the current part sprites and attachment points from the repo.

## Still to make

- The rig (parked, see above), then fuel detail layers for its parts.
- The Smokehouse stand and the battlefields (parked).
- Clean-ups listed above.
- The code side once the repo is reachable: manifest entries, theme creatures by map, the 256 px boss canvas and hit radius, boss head anchors, the elite and boss mark overlays, retiring the old variations.
