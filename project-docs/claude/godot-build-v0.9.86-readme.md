# Godot build v0.9.86: the score

Released 22 November 2026. Section C of the One Build survey, built on lab flights of finished, fully mutated kits (E2 of the Issues Survey). Nothing was rebalanced: the lab tables below are the input to the balance work that follows.

## What shipped

- **A kit holds threat N.** The Loadout tab shows it for the place picked on the Map, with where the Shoggoth was last forced home with that build there.
- **A part shows +0.4 or -1.2**: what wearing it in place of the part in its slot does to that number. It was a share of the sheet's power.
- **Used by:** the list's rows; EQUIP BEST with no build marked; the loot filter's MY KIT IS STRONGER WITH IT and BEATS WHAT I WEAR; the stash trim; the truck's AUTO call; where the 8-Ball starts a build the Shoggoth has not flown; IMPROVE AND SWAP in two places (copies at the same level; a build's piece behind in level goes on as it is only when the kit holds more with it).
- **A build with no mark starts three minutes of threat (6 levels) under the number**, COMFORT too. It started at the sheet's own figure before.
- **Your truck moves it** (`score_cal`): each time the Shoggoth is forced home, the place's number moves a third of the way to what the mark says (all the way the first time, 15 levels at most); a place with no mark takes the others' middle. Saved.
- ONLY WHEN KIT POWER still reads the sheet's power. MOST POWER and BEST FOR THE PLACE: their code is gone.

## How the number is made

- `power = sheet power x exp(ScoreFit.fx)`; `fx` sums fitted weights for the set's count, the keystone, the exotic and each different mutation.
- The line from power to toughness is the game's own since v0.7.0 (0.65, -0.12), so a plain kit reads as before up to threat 18.
- Deep, the number is where the Shoggoth is forced home: `ScoreFit.UNDER` (6.42 levels, median of 36 builds) under where the pig dies, opening from threat 18 to 28.
- **The fit** (`tools/balance/score0986.py fit`), two passes. Mutations, keystones and exotics are read inside a build (every build its own column): the same kit with and without. Sets are pooled over builds on what is left of the line, so a set's weight carries its builds' strength.
- Weights under nothing are set to nothing; a set never loses worth with another piece.
- **Off by 2.4 threat levels on the Showroom's finished builds, 3.4 on a build left out** (root mean square; a line of the sheet alone: 3.8). The game's own number for eight exported kits: off by 1.4 on average, 3.0 at worst.

## The lab flights (2,052)

All 36 Showroom builds finished: five set pieces, keystone, exotic, T5, Malevolent, half-step, temper +10, top rolls; from threat 20 to the pig's death, bosses on, two seeds.

| Stage | Flights |
|---|---|
| Finished, no mutations | 72 |
| One mutation, each of 16 on every build | 1,152 |
| Each build's best seven mutations | 72 |
| Layers: no set, three pieces, four, no keystone, no exotic | 360 |
| Ladder: T5 plain, T4 Infested, T3 Mutated | 216 |
| The Shoggoth, three runs in a row | 108 |
| Started ten under its death | 72 |

- **Finished kits die at 33.4 with no mutations, 36.6 with seven.** Best: Walk-In Freezer Tar Pit 41.5. Weakest: Bandolier Thermite 28.0, Nutcracker Thermite 28.1, Boiler Room Hooch 28.6, Bandolier Napalm 29.9, Last Call Rad 32.3.
- **A late start gains 0.6.** Mutators land as if the levels had been climbed, so where a run starts hardly matters.

### Mutations, one worn alone (threat levels; each good to about 0.2 either way)

Fixated +1.0, Spreading +0.7, Chilling +0.6, Marked +0.6, Dregs +0.3, Overkill +0.3, Deadeye +0.2, Culling +0.2, Toxic +0.2, Opportunist +0.1, Backfire +0.1, Primed +0.1, Pent-Up +0.1, Volatile +0.1, Anvil 0.0 (flown without the Fixated it needs), Steady Aim -0.1.

By style, the Juggler builds gain from nearly every mutation (Spreading +1.3, Overkill +1.0, Culling +0.9, Deadeye +0.9, Toxic +0.7, Opportunist +0.7) and the Misers from few (Backfire +0.8, Marked +0.8, Fixated +0.7).

### Keystones (the same kit with and without; builds in brackets)

Gatling Drum +4.0 (7), Fever Grip +2.5 (5), Flashpoint +2.4 (13), Can Opener +1.7 (5), Reaction Chamber +0.3 (2), Double Distill +0.1 (1), **Feeding Frenzy 0.0 (3)**.

### Sets: three pieces / four / five, over none

Oven Mitts 6.2 / 10.1 / 10.9; Moonshine Run 0.4 / 1.2 / 10.4; Test Kitchen 2.2 / 6.3 / 10.2; Potluck 1.7 / 3.5 / 9.0; Grease Fire 2.1 / 2.1 / 7.1; Last Call 0.4 / 0.3 / 6.1; Walk-In Freezer 1.8 / 5.0 / 5.7; Hellmouth 2.3 / 2.6 / 4.5; Tesla 1.0 / 3.3 / 4.4; Hot Plate 0.1 / 0.0 / 3.9; Glacier 1.8 / 2.1 / 3.7; Deep Fryer 1.1 / 3.5 / 3.4; Boiler Room 0.1 / 0.1 / 3.0; Nutcracker 0.1 / 0.1 / 2.8; Meltdown 0.8 / 1.5 / 2.4; Bandolier 0.2 / 0.4 / 1.5; Slow Cooker 0.8 / 1.0 / 1.2; Whole Hog 0.8 / 0.3 / 1.1.

### Exotics (the same kit with and without; builds in brackets)

Jelly Sieve +12.6 (1), Batter Mitt +6.3 (4), Bog Mitt +5.8 (3), Schmaltz Aorta +4.9 (2), Swamp-King Altar +3.7 (3), Static Mitt +3.2 (2), Rocket Altar +3.2 (2), Forge-Heart Throat +2.5 (2), Mash Mitt +2.1 (1), Tallow Mitt +1.9 (2), Capacitor Bellows +1.8 (1), Half-Life Altar +1.7 (3), Slag Mitt +1.3 (1), Storm Crown +0.9 (1), Forge-Heart Altar +0.7 (2), Rocket Throat +0.6 (2), Crucible Sieve (Cracked Open) +0.3 (1), Schmaltz Altar +0.3 (1), Forge-Heart Crown 0.0 (1), Half-Life Throat (Dirty Bomb) -0.5 (1).

One build's figure moves in steps (bosses every five levels); figures over several builds are steadier.

## What is not known

- **Against a real save.** The lab's truck has no legacy bonuses and no feast. The number starts from the lab's and moves with the Shoggoth's marks; it has not been seen against the user's save.
- **How you play.** The lab's pilot fires in short bursts and never overheats.
- **A set's weight** tells a Showroom build's level, and one more piece's worth only roughly (Oven Mitts' five count 12.3 where the lab measured 10.9 inside the build; Nutcracker's 1.5 against 2.8).
- **Between threat 18 and 28** the gap between death and the Shoggoth's mark is a straight ramp, not measured: only finished kits were flown by the Shoggoth.
- **It must be fitted again after any balance change** (about an hour and a half of flying, then `fit`).

## Checks

- `tests/v0986_test` (42 checks); the suite's 125 tests pass. Six older tests were updated for the new start rule, scale and wording (v070, v071, v0924, v0976, v0977, v0984).
- Deep unattended run: 30 game minutes, 19 runs, deepest threat 43, no frame of a second or more (slowest 0.48 s).
- Not seen on a screen: the Loadout tab's new line and the list's numbers are covered by tests only.

## Where things are

- `scripts/data/score_fit.gd` (written by the tool: W_ weights, LAB_ measured tables, SLOPE, ICPT, UNDER, SPREAD).
- `GameState`: `kit_factors`, `hold_for_power`, `_threat_at`, `kit_holds`, `holds_for`, `kit_holds_text`, `part_score`, `score_cal`, `score_offset`, `_score_learn` (from `shog_held`), `eb_hold_start`.
- `Balance`: `SWAP_SCORE_SLACK`, `SCORE_CAL_STEP`, `SCORE_CAL_MAX`, `SCORE_UNDER_FROM`, `SCORE_UNDER_FULL`.
- Lab: `tools/balance/score0986.py` (base, muts, full, layers, ladder, remote, deepstart, fit, try, export); results `tools/balance/results/score0986_*`; `tests/data/v0986_kits.json`.
- Guide: "The score" under Loadout, with the measured tables.

## Next

Balance (the ten items of G3) from these tables; then the fire (radiance cascades); the loot overhaul's survey is out (`survey/loot0986`, brief `claude/design-brief-v0986-loot-overhaul.md`).
