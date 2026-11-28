# Design brief: the big rework after v0.9.62 (one release)

Received 15 Nov 2026, 03:46 PT. **Everything here goes into a single tested release** (working number v0.9.63). This doc is the reference so no instruction is lost. Status at the bottom is updated as work proceeds.

## The instructions, verbatim

> We have some bugs and changes to wrangle. All of this is to be tested and put into a single release. If this instruction set is too big for conversational memory you can write it into a design doc to reference. We cannot lose any of these instructions due to memory compression.
>
> Upgraded parts graphics are included
>
> remove the shield effect and the glows for elites and bosses. and the icons for specific bosses. leave the elite and boss overhead icons. We can fix the graphics later.
>
> move the floating text of items dropped, shoggoth -1's, to the top right and make them a three line feed inside the raw cuts counter window in the top right.
>
> Make the text for a reaction a single text float above the lane the enemies spawn down. just below the place that notifications about dropped equipment and boss arrivals. And in smaller text say what the effect does under it.
>
> change the shoggoth truck call conditions to be configurable more fine grain. It should have the configurable options Call when hurt at all, call after x HP remains and then give a number which can be incremented with plus or minus buttons, and call after x shield remains with the same incrementable button. And each of those should be toggleable off and on.
>
> Equip best in the loadout screen should have and option to it's right to select what best it is equipping. and changing it there should override the selection made elsewhere.
>
> the part of the truck which the pig stands on does not leave with the truck
>
> And we need to treat 1920x1080 as the native resolution when figuring out the size of the gameplay area. Cone width and range are currently tuned towards a 1280x720 size and that is not the size we are ever actually playing in. We need to retroactively inspect and update any design choices which were made due to the 1280x720 resolution and change them to reflect this.
>
> Additionally, We need to thoroughly investigate the density of the waves from top to bottom entirely scrapping the prior balance configuration settings, they're way too obtuse. there are times when there are so many enemies in a wave failing for even a moment causes the x number ticks of damage to kill the player happen in a few instants. We need time to react. there cannot be a huge number of enemies hitting the player in a matter of a few seconds. It removes agency and makes it impossible to tell when you need to extract. adjust the economy after the wave density balance is resolved so that the overall income dials back to what it was before the density was changed. I do not care about any prior setting for density and what meat values there were. THIS IS A TOTAL REWORK FOCUSED ON CORRECTING THE DENSITY
>
> We also need the fire simulation to adjust to fit the size of the fight area on screen when the screen is full sized on. the smoke just ends when the screen .
>
> Extensive survey generation include surveys based on the results of initial surveys are encouraged and acceptable. Huge reworks require conversation.

(The last sentence of the fire item was cut off in the message: "the smoke just ends when the screen .")

## Attached art

Two sheets on white, 1254 x 1254 each, saved in the repo as `art_src/parts_v0963/sheet_gun.png` and `sheet_rack.png`:

1. **Gun parts**: three nozzles (flared bell, flat fan, perforated ball), two barrels, six thin igniter / pilot lines (one with a spark, one with a flame, one with an arc), a trigger grip assembly, a ribbed canister (filter or pump), a turbo pump.
2. **Rack and tanks**: four frames for 1, 2, 3 and 4 bays; three upright tanks (gauge, slotted, wrapped); four horizontal canisters (glowing cell, two finned coolers, a patched one).

## The work items

| # | Item | Kind | Needs a decision? |
|---|---|---|---|
| 1 | New parts graphics into the rig | art | Mapping of each drawing to a part; how they sit with the per-fuel roof tanks from v0.9.62 |
| 2 | Remove the shield effect and the elite / boss glows and the per-boss icons (pieces). Keep the elite and boss overhead icons | cut | no |
| 3 | Drop text and Shoggoth "-1"s become a three-line feed inside the RAW CUTS window (top right) | HUD | no |
| 4 | A reaction's name as one float above the lane the mutants come down, just below the drop / boss notices, with what it does in smaller text under it | HUD | no |
| 5 | Shoggoth truck call: three conditions, each with its own on/off: hurt at all; HP at or below X (plus / minus); shield at or below X (plus / minus) | automation | small |
| 6 | EQUIP BEST gets a selector to its right for what "best" means; changing it there overrides the choice made elsewhere | UI | small |
| 7 | Bug: the deck the pig stands on (the rail overlay) does not leave with the truck | bug | no |
| 8 | 1920 x 1080 is the native size of the gameplay area. Re-tune cone width, range and every other choice made for 1280 x 720 | huge | yes |
| 9 | Wave density: scrap the old settings, rebuild so a lapse does not kill in an instant; then put income back where it was | huge | yes |
| 10 | Fire and smoke fit the fight area at full screen (smoke stops at the old screen edge) | bug | no |

## Rules for this job

- One release, fully tested.
- Surveys are the way to settle the big questions; follow-up surveys are fine.
- Do not lose instructions: this doc is the source of truth.

## Status

- 15 Nov: brief saved. Investigation of items 8 and 9 and a survey come first; items 2 to 7 and 10 need no decisions and can be built meanwhile.
