# Play archetypes: survey 10 decisions, and the Range family sized (after v0.9.99)

Lab only. Nothing here is released, committed or pushed. All numbers are working numbers for review.

Score: the threat level a finished kit holds until the pig dies, from threat 20. Three places: balanced (Junk Bazaar), health (Sewer Delta), armor (Rust Flats). Four seeds a cell. Seeds differ by about three quarters of a level, so a difference under one level means nothing.

## Survey 10: what was chosen

| Question | Choice |
| --- | --- |
| A1 The Hunter's rules | Take the four: Meltdown 2 fuel back on an elite, 3 stacks on elites hit harder, 4 everything far off takes more, five the far effect as today |
| A2 The Hunter's keystone | Redraft it and fly the candidates |
| A3 The Hunter's pilot | Today's pilot, until a Hunter's pilot beats it |
| B1 Where the aging comes from | Slow Cooker's 4-piece grows it. Rad Syrup's own rule stays as today |
| B2 The Slow Burn's exotics | Radiation Sickness, Dose and Hard Glow, as today |
| B3 Slow Cooker's other lines | Keep the five-piece. Redraft the 2-piece, the 3-piece and a keystone, and fly them |

## The Hunter, sized

Meltdown, flown on Hooch (goes up at half the burn), Kick, today's pilot, keystone on the igniter.

| Kit | Balanced | Health | Armor |
| --- | --- | --- | --- |
| With Trophy at +0.5% a head, up to +300% | 35.5 | 35.8 | 28.8 |
| With Trophy at +1% a head, up to +300% | 36.4 | 36.4 | 29.5 |
| The same, far bonus trimmed from +300% to +200% | 35.9 | 36.6 | 29.1 |
| The same, elite bonus trimmed from +400% to +300% | 36.8 | 36.5 | 29.0 |
| No keystone | 35.2 | 33.9 | |

Working numbers: Meltdown 2 `elite_fuel` 0.5; 3 `elite_bonus` 4.0; 4 `far_bonus` 3.0; five the far effect as today; Trophy `trophy` 0.005, `trophy_cap` 3.0. A run kills 150 to 240 elites and bosses, so +0.5% a head ends near +100%.

Keystone candidates, each against the kit without it (balanced, health):

| Candidate | Rule | Worth |
| --- | --- | --- |
| Trophy, +1% a head | The gun hits harder for every elite or boss killed this run, up to +300% | 1.2, 2.5 |
| Trophy, +0.5% a head | The same at half size | 0.3, 1.9 |
| Trophy, +5% a head up to +200% | Capped after 40 kills: a flat x3 for most of the run | 2.1, 3.8 |
| Long Barrel | The flame reaches 40% further and is 40% narrower | 0.3, 1.6 |
| Standoff | +100% with nothing within 250 px of the muzzle (the same at 400 px) | 0.5, 0.9 |
| Furthest | The furthest mutant in the flame takes three times as much | 0.3, 0.9 |
| Painted | Elites and bosses count as far off at any range | 0.2, 0.0 |
| Can Opener's rule, on the igniter | As today | -0.4, 0.4 |

Pilots: far mutants first (x3), elites and bosses first (x3), and both together flew within 0.4 of today's pilot. Today's pilot stays.

Correction: far off starts at 450 px (`Balance.FAR_FROM`). Survey 10 said 300, which is what Meltdown's text says and what the rule was before.

## The Slow Burn, reshaped and sized

Rad Syrup, Slow Cooker, Radiation Sickness, today's pilot, keystone on the igniter.

| Kit | Balanced | Health | Armor |
| --- | --- | --- | --- |
| Aging +20% a second up to +200% | 35.4 | 30.8 | 29.2 |
| Aging +25% a second up to +250% | 35.7 | 31.0 | 29.4 |
| Survey 10's kit: aging +200% up to +2,000%, nothing in 2 and 3, no keystone | 35.5 | 30.6 | |

Working numbers: Slow Cooker 2 `chill` 0.25 (a mutant alight with Rad Syrup walks 25% slower); 3 Ripe `ripe` 1.0 from `ripe_s` 4 (once the oldest Rad stack on a mutant is 4 seconds old, Rad Syrup hits it twice as hard); 4 the aging `age_bonus` 0.2, `age_cap` 2.0; five the low-tank effect as today; keystone Marinade `age_oldest` (everything on a mutant burns as old as its oldest stack); Radiation Sickness, Dose and Hard Glow as today. Rad Syrup's own rule stays +12% a second up to +80%.

Each piece against the kit without it (aging at +25%):

| Piece | Worth (balanced, health) |
| --- | --- |
| 2-piece, 25% slower | 2.3, 2.9 |
| 3-piece, Ripe | 2.4, 1.7 |
| 4-piece, the aging over Rad Syrup's own rule | 1.6, 1.8 |
| Radiation Sickness | 4.7, 3.6 |

Keystones on top of the 2-piece and 3-piece (aging at +50%):

| Keystone | Rule | Worth |
| --- | --- | --- |
| Marinade | Everything on a mutant burns as old as its oldest stack | 1.2, 1.5 |
| Leftovers | A mutant that dies passes the age of its fire to the nearest mutant within 250 px | 0.6, 2.7 |
| Thick Syrup | 8% slower for every second alight, up to 60% | 0.8, 1.3 |

Flown alone, on the kit with the aging at +200% and a keystone part on the shroud (so a lower base): 40% slower 3.6, 3.6; Marinade 3.1, 2.2; Ripe 2.5, 1.6; head start of 2 seconds 2.3, 1.4; aging twice as fast 2.2, 1.4; 25% slower 2.0, 2.1; Leftovers 1.9, 2.8; Thick Syrup 1.6, 1.8. A pilot that stops firing on a mutant its aging will finish: 0.4, 1.1.

Explained: the earlier pieces that did nothing. A Rad stack burns 4.2 to 12.6 seconds, longer than most mutants last, so a longer burn or stacks that never run out add nothing. This is also why "Rad Syrup burns four times as long" changed nothing in the earlier round.

Open: the Slow Burn holds 30.8 at the health place; the other kits hold 33 to 36 there.

## What a keystone's part costs

A keystone's part has no lane (its card says so). The set piece it replaces has one, and lanes still carry flow, cooling and reach. An empty keystone on each slot, at the balanced place:

| Slot | Hunter | Slow Burn |
| --- | --- | --- |
| No keystone | 35.1 | 35.5 |
| Igniter | 35.2 | 35.5 |
| Nozzle | 34.8 | 35.2 |
| Filter | 34.6 | 32.9 |
| Pump | 33.8 | 32.6 |
| Line | 32.9 | 31.9 |
| Shroud | 32.9 | 31.0 |

Making the keystone's part a T5 part with its half step changed nothing (Slow Burn on the shroud 31.6 against 31.0): the cost is the lane, not the tier. The agreed kits are sized with their keystones where they sit, so their numbers stand; the Capacitor and Mist were flown on the shroud and what that costs them was not flown.

## Lab notes

- Engine support added, inert in shipped content: `scripts/run/burn_stacks.gd` (`oldest_age`, a head start in `aged_damage`), `scripts/run/run.gd` (`age_start`, `age_pass`, `age_oldest`, `ripe`, `age_slow`, `standoff`, `trophy`, `furthest`, `elite_far`, `long_barrel`), `scripts/run/lab_bot.gd` (`far_w`, `age_aware`), `scripts/data/balance.gd` and `scripts/autoload/game_state.gd` (`KEY_SCALES`, off), `dev/balance_lab.gd` (a keystone's mechanics can be replaced outright).
- Test: `tests/arch_range_test` (21 checks). Full suite: 140 of 142 pass; `display` and `v04` are the old failures.
- Flights: `tools/balance/arch_range.py`, stages fifth to tenth (results in `tools/balance/results/arch_range_*_runs.csv`).
- The branch `lab/archetypes` is not committed and not pushed.

## Asked in survey 11

- A1: the Hunter's keystone (recommended: Trophy).
- B1 to B4: Slow Cooker's 2-piece (25% slower), 3-piece (Ripe), the keystone (Marinade), and the health place.
- C1: the keystone's cost (recommended: keep it, each keystone sits where it was flown).
- D1, D2: the next family (recommended: State) and the open pieces (Gusher, the Flash's behavior and pilot).
