# Malevolent Meat Master v0.9.63: the big rework

Build notes for the release (the README's section, as shipped). Brief: `claude/design-brief-v0963-big-rework.md`. Survey answers: `claude/design-decisions-v0963-survey1.md`.

One release for the whole brief (`docs/design-brief-v0963.md`; the survey's answers are in the project as `claude/design-decisions-v0963-survey1.md`).

### The fight is laid out for 1920 x 1080

- **The field is 1.5 times bigger on screen** (`Balance.FIELD`). Every distance in a fight (ranges, speeds, radii, lanes) is still measured in the same field units, and the whole field is drawn 1.5 px a unit on a 1920 x 1080 screen: a 451 range reaches 677 px, cone angles are the same, mutants cover 1.5 times the px a second. The numbers on parts and in the HUD read as before (they are field units, and all agree with each other). Sprites are not enlarged: the pig, truck, mutants and effects stay pixel for pixel.
- **The lanes are the bottom third of the screen**: 360 px at 1080 (`ARENA_TOP` 460, it was 400).
- **A smaller window shrinks the whole picture to fit; a bigger screen shows more field** (up to 2560 x 1440; a taller screen than that draws the field bigger instead of smaller and smaller).
- **Backdrops are sized for the 1080 screen** (`RunController.BG_FIT`): drawn at 0.9 of the painting's own size, so its painted ground is as tall as the lanes.
- **The view sits 30 field units left of the field's zero** (it was 140 px): the truck is drawn at the same size on a field 1.5 times bigger, so its roof tanks fit.
- **Fire and smoke fill the screen.** The fire sim covered a fixed 1280 x 720 px, which is why flames and smoke stopped short on a full-size screen. It now covers all of the field the screen shows (`FireSim.arena`, up to 2304 x 960 field units) and is rebuilt when the window changes size.

### The waves: a total rework

The old settings are gone (spawn interval start, decay and floor, pack chance, wave shares, the toughness exponent, the density knob). Five settings replace them, all on the BALANCE menu:

| Setting | Ships at |
|---|---|
| Waves a minute | 10 (one every 6 s, with a lull between) |
| Mutants in a wave at threat 0 | 1 (one more every 2 threat levels) |
| Most mutants in a wave | 4 |
| Toughness gained a threat level | +18% of a mutant's pools, for the first 12 levels (x3.16 from threat 12) |
| Seconds between bites | 1.5 |

- **Never more than 20 ordinary mutants alive.** A wave waits for room. The old game sent up to 3.6 a second and the test bot met 85 alive at once; now 40 a minute is the most, and the most it met was 21.
- **Mutants bite in turn.** A mutant that reaches the truck stands there (it can still be burnt) for half a second, then waits its turn. One bite takes one heart and no two hearts go inside 1.5 s, whoever is biting. Five mutants at the truck used to be five hearts in one instant; now it is five hearts over six seconds, and every one you burn down while it waits is a heart kept. An ordinary mutant is spent by its bite.
- **Bosses share the bite clock**: a heart a turn (it was 3 every 2.5 s). A boss carries half of the waves' new toughness.
- **A run gets harder because mutants get tougher, not because more come.**
- **Crowd multipliers stay inside the caps**: a mutator or the flood rule that would send more than 4 at once brings the next wave sooner instead. **The horn's wave is still the big one**: 8 at once.
- **At most 40% of a wave are elites.** Past that each elite carries the loot of the ones that could not come.

**Income is put back to what it was.** Each ordinary mutant's drops and reputation count for the old crowd it stands in for (`Balance.loot_weight`: the old crowd a second over today's), so a minute at a threat level pays what it did. Measured with the test bot, same kits and seeds, v0.9.62 against this build, on the Outskirts:

| Kit (start threat) | Threat reached, old / new | Raw cuts a minute, new / old | Most alive at once, old / new | Kills a minute, old / new |
|---|---|---|---|---|
| Starter kit (0) | 5.8 / 6.4 | 27 / 24 | 23 / 19 | 21 / 14 |
| Tier 1 (1) | 8.6 / 8.9 | 55 / 54 | 58 / 19 | 42 / 23 |
| Tier 2 (4) | 12.2 / 12.1 | 102 / 142 | 75 / 21 | 98 / 28 |
| Tier 3 (8) | 11.1 / 12.6 | 186 / 170 | 57 / 19 | 115 / 30 |
| Tier 3, better rolls (10) | 15.8 / 15.9 | 222 / 271 | 85 / 21 | 175 / 24 |
| Tier 4 (12) | 16.0 / 16.2 | 266 / 293 | 72 / 21 | 188 / 26 |
| Tier 4, better rolls (15) | 18.9 / 18.1 | 211 / 272 | 77 / 20 | 176 / 20 |
| Tier 4 Malevolent (18) | 19.4 / 20.1 | 139 / 150 | 71 / 19 | 99 / 12 |

The strongest kit for two minutes from each threat (what a minute pays when nearly everything dies):

| Threat | Raw cuts a minute, new / old | Crates a minute, new / old | Scrap a minute, new / old |
|---|---|---|---|
| 0 to 4 | 26 / 23 | 0.7 / 1.0 | 0 / 0 |
| 3 to 7 | 52 / 56 | 2.5 / 3.5 | 9 / 7 |
| 6 to 10 | 124 / 117 | 6.2 / 8.0 | 37 / 40 |
| 9 to 13 | 230 / 234 | 11.7 / 11.3 | 96 / 112 |
| 12 to 16 | 291 / 293 | 13.0 / 11.0 | 165 / 172 |

Loot is lumpier than it was (fewer kills, each worth more), and Chemicals came out lower for the lab's lard-and-thermite kits, which let more shielded mutants through than before. Crew trips are worked out, not fought, and keep the numbers they had.

### The Shoggoth's truck call

Four conditions, each switched on or off; any one that is on starts the truck (the threat setting is as it was):

- the pig is hurt at all (any HP or armor heart lost);
- a number of HP or fewer remain (- and + set it);
- a number of armor hearts or fewer remain (- and + set it);
- a boss it cannot stop in time (the early call from v0.9.43, now with its own switch).

They are on the 8-BALL tab (RUNS) and on a new **TRUCK CALL** button beside the Shoggoth's in a fight.

### EQUIP BEST picks what "best" means

A picker to the right of EQUIP BEST on the Loadout tab: the 8-Ball's order (else the most power, as before), the most power, the best for the place about to be fought (the most power and that place's fuels), a Showroom build, or a saved loadout. It is the one setting: the 8-BALL tab shows the same picker, a build picked here becomes the build the 8-Ball dresses you for, and marking WEAR there moves the picker.

### In the fight

- **No glow on elites and bosses, no shield bubble, no boss head piece.** The elite and boss marks overhead stay.
- **Drops are a three-line feed inside the RAW CUTS window** (newest at the bottom, gone after 5 s): every part and crate that drops, and the Shoggoth's cuts, which count up on one line. Materials and ingredients tick up in the window with no text.
- **A fuel reaction is one line above the lanes**, under the notices, with what it does in smaller text under it and a count when it goes off again (it was a word over every mutant).
- **The deck's rail leaves with the truck.**

### New parts art

Cut from the two sheets in `art_src/parts_v0963/` by `tools/art_v4/parts_v0963.py`, at the size they are drawn, and shown as drawn: steel and rust, no tier or set tint. `docs/parts_v0963_map.png` shows what became what.

- **On the gun:** the Bell, Fan and Shower nozzles (the horn, flat fan and shower head on the stepped barrel), the Pinhole (the stepped barrel alone), the Blower (the rusty barrel with a bigger horn), the Spark, Flare and Arc igniters (the three pilot lines with a tip), the body (the trigger grip), the Turbo pump, and the Cryo, Radiator and Tape shrouds (the lying canisters).
- **In the Loadout picture:** the rack frame for 1 to 4 tanks with the upright tanks standing in it. The roof tanks on the truck in a fight are as they were.
- **Not used yet:** the two plain lines, the ribbed gun canister and the second ribbed canister. The Hand and Bilge pumps and the part icons keep their old art.

### Also

- The fire sim no longer logs drawing errors when it is rebuilt (a quality step down, or now a window resize).
- `tests/v0963_test.gd`: 102 checks.

### How it was measured

`tools/balance/dens0963.py <tree> <tag>`: the ladder kits from `tools/balance/builds.py` on the Outskirts, seeds 701 and 702, each from its start threat until the pig dies; and the Tier 4 Malevolent kit for 120 s from threats 0, 3, 6, 9 and 12 (seeds 801, 802). v0.9.62 was checked out beside the build and run with the same jobs. Toughness a level (0.18) was picked so the kits reach the threat they did; `Balance.INCOME_FIT` (1.1) makes up for the mutants that are not killed.

### Open

- No second survey was sent: the first one's answers decided every number here except waves a minute (10), toughness a level (18%) and the elite share (40%), which were set from the lab. All five wave settings are on the BALANCE menu.
- Chemicals a minute are lower for the lab's lard-and-thermite kits. Worth a look with real kits.
- Parts drawn but not used: two plain lines, the ribbed gun canister, the second ribbed canister. The Hand and Bilge pumps and part icons keep their old art.
- The numbers shown for range and radii are field units (1.5 px each at 1080), unchanged.
