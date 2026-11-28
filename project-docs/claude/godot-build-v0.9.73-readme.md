# Malevolent Meat Master v0.9.73: the Shoggoth remembers

Released 2026-11-16. Branch `work/shog0973`, tag branch `versions/v0.9.73`.

## What was asked

"We need to retune the Shoggoth's behavior as we have made a lot of changes. Go through extensive testing and push a release to make sure the Shoggoth's AI fits the current balance."

## The short of it

- The Shoggoth's **firing habits** (aim, heat, tanks, reloads) were already right for the game as it stands. 17 were measured again; none changed. This is the third study to find them flat (v0.9.43, v0.9.64).
- Its **truck calls** were badly out of step. On a finished build AUTO went home about ten levels early with about a tenth of the meat the run could have earned. They are rewritten around a memory of how fast each build burns a boss.
- About 4,400 lab runs: `tools/balance/pilot0973.py`, `tools/balance/replay0973.py`.

## What was wrong with the truck calls

| Call | Problem |
|---|---|
| AUTO (two levels under what the sheet says the kit holds) | The sheet (`kit_power`, `hold_for_power`) counts fuel, heat and the gun's damage, and nothing for sets, keystones, exotics or mutations. For plain kits it is right. For the 36 Showroom builds at T5 it says 14 to 22; they hold 29 to 36. |
| A boss it cannot stop | It judged by how fast the boss was going down. The choice has to be made before the boss reaches the truck, when most bosses are barely dented. Boss pools differ two hundredfold from one boss to the next. |
| 5 HP left | On the one bite clock 5 HP is 7.5 s and the truck takes 30. 5 of 26 such calls got home. |
| (nothing) | A quarter of deaths (58 of 240) have no boss on the field: the crowd wears the pig down over about 70 s. |

## How it was studied

1. **Truth runs**: every kit with no truck (36 builds at T4 and T5 from threat 16; eight plain kits from threat 0; three seeds), recording the run twice a second: hearts, the pile at the truck, the boss's pools.
2. **Replay**: a rule for starting the truck is replayed over those runs. "Go" at second t gets home if the pig was alive 30 s later. Hundreds of rules cost seconds each. The replay of the shipped rules without AUTO's threat gave 83% home; the lab flying the same gave 85%.
3. **Flown for real** on seeds the rules were not tuned on.

A score for a rule: threat levels gained to the power 1.3 (about how the haul grows), a death counting a quarter, over the same for leaving just before the kit dies.

| Rule (replay, 240 runs) | Home | Score |
|---|---|---|
| Never leave | 0% | 25% |
| v0.9.72 as shipped | 100% | 22% |
| v0.9.72 without AUTO's threat | 83% | 67% |
| Old boss call + 3 hearts down | 95% | 73% |
| A boss call that knows how each fight ends + 3 hearts down | 96% | 84% |
| v0.9.73 with no memory | 95% | 75% |
| v0.9.73 remembering the build | 97% | 83% |

What sorts lost boss fights from won ones at the moment of choice (423 fights): the early burn rate, 62 in 100; the boss's size in the kit's own terms over the sheet's damage, 82 (85 to 100 within one kind of kit); the rate from the fight before in the same run, 86 (177 fights).

## What shipped

- **Memory** (`GameState.shog_mem`, saved): for each build (fuels, sets and piece counts, keystones, mutations, exotics; `kit_signature`), the boss it burns a second in the kit's own terms (`LabBot.boss_eff`: each pool over the best fuel mounted for it), as a multiple of the sheet's peak damage. A fight won moves it half way; a fight lost or left can only raise it. 24 builds.
- **Boss call** (`ShoggothRemote.boss_lost`): when the pig has the truck's 30 s plus 14 s left (`REMOTE_BOSS_MARGIN`), leave if what is left of the boss over the known rate is more than 60% of the pig's time (`REMOTE_BOSS_SAFETY`). The known rate is the last boss beaten this run, else the memory, else the old rule.
- **Crowd call** (new condition `crowd`, on, `crowd_at` 3, yours to set 1 to 20): no boss on the field and the pig 3 hearts down from full.
- **AUTO** (`remote_auto_trigger`): no threat of its own once the build has beaten a boss. A build it knows nothing of keeps the sheet's estimate until it beats a boss; a run that starts deep stays 4 levels past its first boss. With the boss or crowd call off, the sheet's estimate as before.
- **After a death**: it leaves 1.5 levels under it, there, with that build, for two runs.
- **Threat goals** run to their target (they stopped at the sheet's estimate).
- The TRUCK line says which state AUTO is in.

## Flown for real

| | Home | Leaves at | Meat value kept a run | Of what the run could earn |
|---|---|---|---|---|
| v0.9.72 (seeds 911 to 913, 168 runs) | 100% | 16.5 | 4,800 | 8% |
| v0.9.73 cold (seeds 921 to 923, 168 runs) | 99% | 24.4 | 29,500 | 60% |
| v0.9.73 warm (seeds 921 to 923, 168 runs) | 97% | 24.9 | 31,300 | 63% |

The kits die at 27.2 on average with no truck. "Kept" counts a death as a quarter. By bench, v0.9.73 cold / warm: T4 builds 99% / 97% home, 26,300 / 26,400 kept; T5 builds 99% / 96%, 41,500 / 45,400; plain kits 100% / 100%, 3,300 / 3,400 (v0.9.72: 4,500, 6,100 and 2,000).

Why it left (warm, 168 runs): a boss 105 (3 died), the crowd 58 (2 died), HP 2, threat 3.

**A career in small** (six builds, five runs in a row, memory kept): first runs left at 21 to 32. Deep Fryer Lard (holds about 36): 21.3, 31.8, 35.4, 31.9, 35.5. Freezer Ion (about 36): 21.3, 23.3, 33.8, 24.4, 32.0. Two of 30 runs died.

## The firing habits (threat held against the pilot as it is)

| Habit | 36 builds at T5 | Plain kits |
|---|---|---|
| Panic bursts at 30% / 60% of a tank | +0.1 / -0.2 | 0.0 / 0.0 |
| Reload to 20% / 70% | +0.1 / 0.0 | 0.0 / 0.0 |
| Hold fuel for a boss on its way (60% / full) | +0.1 / +0.05 | 0.0 / 0.0 |
| A boss in reach counts as a panic | +0.2 | -0.2 |
| Elites x2, bosses x6 in the aim | +0.15 | 0.0 |
| A shorter panic distance | +0.1 | -0.1 |
| Resume firing at 60% heat | 0.0 | -0.2 |
| Always push the heat in a panic | -0.2 | -0.15 |
| Never redline | -0.2 | -0.2 |
| Keep the angle unless another is 30% better | -0.1 | -0.05 |
| Ignore fuel reactions when picking a tank | +0.15 | -0.35 |
| Swap tanks for a 20% gain | +0.2 | 0.0 |
| In a long panic, back to the calm heat cycle (3 s / 8 s) | 0.0 / 0.0 | 0.0 / 0.0 |

Standard error about 0.1 each. Nothing clears it on both benches.

Seen in traces and left: with a boss at the truck and no armor to burn, a hot build hovers at 87 to 97% heat, where the gun flows at 70%. The fix (last row) measured as nothing.

## What the lab learned about the fight itself

- On the one bite clock anything at the truck costs a heart every 1.5 s, boss or not. A boss matters because it cannot be cleared: it anchors the pile.
- Most of a boss kill happens at the truck, after the stacks have built; the walk-in barely dents it.
- Which mutant is the boss decides the fight more than the threat does: on one map, pools of 282,000 and 4,800,000 at threat 20 (two seeds), and 57,000,000 at threat 25.

## Not done

- The sheet's estimate is still about ten levels low for a finished build, and other things read it: where a "comfort" run starts, what the 8-Ball thinks a kit holds when it plans, the career log's "holds". Only the Shoggoth's truck stopped trusting it.
- The first run with a new build is still cautious (it often leaves at its first boss).
- About 1 run in 100 is lost to a crowd that turns too fast, and up to 2 in 100 to a boss it misjudged.
- Old open items: Bandolier Thermite, the keystones that cost their builds, weak mutations, Cracked Open short of par, orphan mechanics, the Showroom pool of 60 (parked), art (parked).

## Files

- `scripts/run/lab_bot.gd` (boss_fights, boss_eff, the run series), `scripts/run/shoggoth_remote.gd` (boss_lost, known_rate, the crowd call, _learn, _close, set_truck), `scripts/autoload/game_state.gd` (shog_mem and its functions, remote_auto_trigger, remote_auto_cold), `scripts/data/balance.gd` (REMOTE_*), `scripts/ui/remote_call_rows.gd` (the crowd row), `dev/balance_lab.gd` (new columns; shog_c, shog_died, shog_keep).
- `tools/balance/pilot0973.py` (sweep, truth, valid, chain, tables), `tools/balance/replay0973.py`, `tools/balance/results/pilot0973_*`.
- `tests/v0973_test` (45 checks); `v073`, `v086`, `v0963`, `v0964` updated; a flaky check in `v070` fixed (a cat's trait). Full suite: 112 tests ran, 0 bad lines.
