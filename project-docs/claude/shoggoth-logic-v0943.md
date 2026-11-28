# The Shoggoth's logic (v0.9.43) — build notes and lab

Release: branch `versions/v0.9.43` (commit 34489b8) in LichIndex/Malevolent-Meat-Master. Tests: `tests/v0943_test.tscn`, 15 checks; the full suite passes except one check in `v0711_test` that fails on earlier builds too.


Asked for: a full bug fix and optimization of the Shoggoth, because it plays oddly. The Shoggoth and the balance lab's pilot are the same code (`scripts/run/lab_bot.gd`; `scripts/run/shoggoth_remote.gd` adds the truck and the fee).

## How it was measured

- `tools/balance/pilot0943.py`: the same builds and seeds, flown with one habit of the pilot changed at a time (every habit is a knob on `LabBot`).
- Three benches: 6 starter kits (T1, one fuel, no set) from threat 0; 12 T3 kits with plain rolls from threat 8; 32 Showroom builds at T5 from threat 20 (Potluck and Test Kitchen left out: their runs take a minute each). Two seeds.
- Beside threat held, the lab now records how often the pilot changes its aim, how often it works the trigger, the time it fires at nothing, and bosses met and killed.
- A second-by-second trace (`"trace": true`) of single runs found the two things the averages hid.
- About 2,900 runs.

## What was wrong

| What | How it showed | Fix |
|---|---|---|
| It twitched between knots of mutants that scored alike | 7.3 aim changes a second (of 10 decisions) | keep the angle unless another scores 15% better: 1.9 a second |
| In a panic it choked its own gun | a starter kit with a boss at the truck sat at 100% heat for 7 s at half flow, losing its armor to the redline | it measures the gun's heating and venting and pushes past the warning only when the calm cycle would get less fuel out |
| A hurt setting at or above full health | "10 HP" on a 10 HP pig started the truck in the first second | the pig has to have lost something |
| The lab's aim snapped; the Shoggoth's turned | two pilots, in effect | both turn at 720 degrees a second; it holds fire while the flame is empty |
| A hurt call with a boss at the truck is too late | the truck takes 30 s; a boss hits for 3 every 2.5 s | the boss watch: it starts the truck for a boss that will outlast the pig, while the truck can still make it |

## What it's worth (new pilot against old)

| Bench | Threat held | Bosses killed a run |
|---|---|---|
| Starter kits from threat 0 | 9.7 to 10.7 (+1.0, se 0.5) | 0.58 to 0.92 |
| T3 kits from threat 8 | 18.7 to 19.1 (+0.5, se 0.3) | 1.50 to 1.55 |
| Showroom builds at T5 | 29.8 to 30.1 (+0.3, se 0.15) | 0.73 to 0.83 |

## One change at a time (against the pilot as the game flew it)

| Change | Endgame | Mid-game | Kept |
|---|---|---|---|
| Turn at 720 degrees a second (the lab's pilot snapped) | +0.2 | +0.2 | yes |
| Hold fire while turning with nothing in the flame | 0.0 | 0.0 | yes (it costs nothing) |
| Keep the angle unless another is 15% better | +0.1 | +0.15 | yes |
| ...40% better | +0.2 | -0.1 | no |
| Heat pushed only when the kit gains by it | 0.0 | +0.05 (starter kits +1.0) | yes |
| Never push the heat | -0.3 | -0.2 | no |
| Elites x2, bosses x6 when choosing the aim | 0.0 | 0.0 | no |
| Elites x3, bosses x20 | 0.0 | -0.1 | no |
| Resume firing at 65% heat (not 45%) | -0.15 | -0.15 | no |
| A boss in reach counts as a panic | -0.2 | -0.4 | no |
| Fire on dying mutants with fuel and heat to spare | +0.1 | -0.2 | no |
| Count a mutant as dying sooner | 0.0 | +0.1 | no |
| Swap tanks for a 15% gain (not 50%) | 0.0 | 0.0 | no |
| Judge tanks by every mutant, not the first 30 | 0.0 | -0.05 | no |
| Reload to 20% (not 40%) | 0.0 | 0.0 | no |
| Swap on dry only to a tank a quarter full | 0.0 | 0.0 | no |
| Panic bursts at 30% of a tank (not 15%) | -0.4 | -0.1 | no |
| Hold fuel for a boss on its way | +0.3 (se 0.2) | 0.0 (starter -0.6) | no |

Most of the pilot's habits were already at a flat spot: the gains were in the twitch and the heat.

## Left as it is

- A Flashpoint build loses its progress on a boss whose shield refills between bursts (the Static Front mutator); the pilot doesn't plan its bursts around that.
- Fuel-starved endgame builds spend the tank on the crowd before the boss is in reach. Holding fuel for the boss measured as noise.
- The Showroom's figures are from v0.9.42's pilot (about 0.3 lower than the new one holds).
- The boss call can't be measured in the lab, which never leaves; `tests/v0943_test.gd` covers its rule.
