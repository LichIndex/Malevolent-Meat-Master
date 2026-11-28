# Play archetypes: survey 11 decisions, and the State family's first pass (after v0.9.99)

Lab only. Nothing here is released, committed or pushed. All numbers are working numbers for review.

Score: the threat level a finished kit holds until the pig dies, from threat 20. Balanced place (Junk Bazaar), health place (Sewer Delta), armor place (Rust Flats). Seeds differ by about three quarters of a level, so a difference under one level means nothing.

## Survey 11: what was chosen

| Question | Choice |
| --- | --- |
| A1 The Hunter's keystone | Trophy: the gun hits harder for every elite or boss killed this run, sized with the kit |
| B1 Slow Cooker's 2-piece | A mutant alight with Rad Syrup walks 25% slower |
| B2 Slow Cooker's 3-piece | Ripe: from 4 seconds old, Rad Syrup hits the mutant twice as hard |
| B3 The Slow Burn's keystone | Marinade: everything on a mutant burns as old as its oldest stack |
| B4 The health place | Leave it: every kit is sized at the balanced place |
| C1 The keystone's cost | Keep it: a keystone costs its slot's lane, and each sits where it was flown |
| D1 The next family | State: the Furnace and the Frenzy |
| D2 The open pieces | Park Gusher, the Flash's behavior and the Flash's pilot until every family has a kit |

The Range family is settled: Hunter 35.5 / 35.8 / 28.8 (on Hooch, Kick, Trophy at +0.5% a head on the igniter), Slow Burn 35.4 / 30.8 / 29.2 (aging +20% a second up to +200%, Radiation Sickness, Marinade on the igniter).

## The Furnace: first pass, on the target

Boiler Room on Hooch (goes up at half the burn), Fever Grip as today, today's pilot, no exotic. Four seeds.

| Kit | Balanced | Health | Armor |
| --- | --- | --- | --- |
| Sized: stacks +5% for every 1% of heat | 35.0 | 33.5 | 28.9 |
| The same at +8% | 35.3 | 34.0 | 29.0 |
| From today's pieces alone (two seeds) | 31.7 | 26.0 | |

Working numbers: Boiler Room 2 Hot Fuel `hot_fuel` 0.6 (the hotter the gun, the less fuel a unit takes: 60% less at full heat); 3 `heat_damage` 5.0 (today 1.2); 4 Pressure Cooker as today; five Blowoff as today; Fever Grip as today (`fever` 5.0, heat cap +40%, a lockout lasts twice as long).

Each piece against the kit without it (balanced, health): Hot Fuel 2.1, 4.7; the 3-piece 1.6, 1.9; Pressure Cooker 1.8, 2.3; Blowoff 3.9, 4.4; Fever Grip 1.7, 6.8.

Why today's pieces fell short: the gun fired 28% of the time and sat at 52% heat, short of fuel. With Hot Fuel it sits at 74% heat and spends 44% of the run cooling: short of cooling, as a Furnace should be.

Also flown (two seeds): a floor under the heat as the 2-piece, the gun does not cool under half with mutants about (`hot_floor` 0.5): 1.1, 5.1, and nothing on top of Hot Fuel. Hot Fuel at 90%: the same as 60%. On Thermite the first kit held 25.5 and 22.9 (33.5 and 28.8 with Forge Blast). On Lard a near-final kit held 30.5 and 30.9. Kick on the Hooch kit: 0.2, 0.0.

Today's Boiler Room builds on the same code: Hooch 37.7 / 37.0 / 32.3, Lard 37.9 / 36.2 / 30.9. Today's Deep Fryer builds: Fryer Oil 35.1 / 35.1 / 30.0, Lard 37.0 / 33.8 / 28.5.

## The Frenzy: first pass, not sized

Fryer Oil, Deep Fryer, Feeding Frenzy as today less its close bonus, today's pilot, no exotic. Two seeds unless it says four.

Fryer Oil's rule: each point of kill streak makes the gun pour faster (`frenzy` a point, up to `frenzy_cap`; Deep Fryer 4 lifts the cap from +100% to +250%). If the added flow takes fuel it is worth nothing (0.8, 0.2). With the added flow free (`frenzy_free` 1.0) it is most of the kit.

| Streak | A point of streak | At its cap | Average streak | Balanced | Health |
| --- | --- | --- | --- | --- | --- |
| As today: holds 6 s after a kill, then drains | 2% flow | 91% of the time | 1,022 | 33.8 | 36.0 |
| Leaks 5% of itself a second (four seeds) | 5% | 92% | 97 | 34.1 | 35.6 |
| Leaks 10% | 4% | 11% | 42 | 29.8 | 31.3 |
| Leaks 10% | 3% | 0% | 31 | 28.3 | 26.8 |
| Leaks 10% | 2% | 0% | 33 | 28.0 | 27.8 |
| Leaks 15% | 4% | 0% | 20 | 27.6 | 25.8 |
| Leaks 20% | 5% | 0% | 13 | 26.3 | 24.5 |

The rows are not all the same kit. The first two flew with Feeding Time's heat part, and a kill putting fuel back (or a streak floor of 10) as the 2-piece. The rows that leak 10% or more flew with the double-only Feeding Time and a kill venting heat as the 2-piece. At 2% a point the heat part made no difference (28.5, 27.1 with it). The middle row has not been flown with the heat part.

The kit feeds itself: more flow, more kills, more streak. It either takes off to its cap or never does, and the edge is sharp.

Pieces:

| Piece | In the kit pinned at its cap | In the middle kit (leaks 10%, 4% a point) |
| --- | --- | --- |
| Fryer Oil's rule | 6.7, 8.7 | |
| Deep Fryer 3, kills count double | nothing | 3.8, 6.4 |
| Deep Fryer 4, the cap at +250% | 4.2, 5.6 | 0.7, 3.4 |
| Five, Feeding Time: at a streak of 20 a volley may land double and make no heat | 5.6, 6.7 | |
| Feeding Time, double only (in the 2% kit) | | 1.1, 1.9 |
| Feeding Frenzy as today, less its close bonus | 3.3, 4.2 | |
| A kill puts 5 fuel back | nothing | |
| A kill vents 2% of the heat cap | | 0.7, 0.2 |
| The streak holds 12 s | nothing | |
| The streak never reads under 10 | nothing | |

With exotics on the first kit (two seeds): Tenderise 37.0, 36.9; Battered 36.5, 37.3; Seasoned Oil 36.4, 36.5; Crispy 36.1, 37.0; Fry Station 36.0, 37.1.

## Two corrections

- Second Helping (the five-piece of Slow Cooker and Glacier Works) has no tank condition in v0.9.99: a volley may be free and land double at any tank level. Surveys 8 to 10 called it the low-tank effect. A comment in `balance.gd` says "the tank under half", but its entry in `T5FX_DEF` has no condition and its card states none. The kits flown with it are sized with it as it is.
- Last Call has a five-piece effect in the game, One More Round (for 15 s after the threat level rises a volley may land double and make no heat). Survey 8 said it had none: the lab's five-piece table had left it out. The Last Call five-piece chosen in survey 8 replaces it.

## Lab notes

- Engine support added, inert in shipped content: `scripts/run/flamethrower.gd` (`frenzy`, `frenzy_cap`, `frenzy_free`, `hot_fuel`, `hot_floor`), `scripts/run/run.gd` (`streak_leak`, `streak_floor`, `streak_x`, `kill_vent`, the five-piece condition "streak", streak and heat readouts for the lab), `scripts/data/balance.gd` (the five-piece kinds "frenzy" and "frenzy2", `T5FX_STREAK` 20), `dev/balance_lab.gd` (columns streak_avg, streak_full, heat_avg, heat_fire).
- Tests: `tests/arch_state_test` (18 checks), `tests/arch_range_test` (21). Full suite: 141 of 143 pass; `display` and `v04` are the old failures.
- Flights: `tools/balance/arch_state.py`, stages first to fifth.
- The branch `lab/archetypes` is not committed and not pushed.

## Asked in survey 12

- A1, A2: the Furnace's five rules, and its exotic (recommended: fly Hooch's exotics and trim around the best fit).
- B1 to B4: the Frenzy's streak (recommended: it leaks, sized to sit at its cap about half the time), Fryer Oil's rule (the added flow is free), the five-piece (Feeding Time with its heat part), Feeding Frenzy (as today, less the close bonus).
- C1: Slow Cooker's five-piece (recommended: keep it as it is in the game).
- D1: the next family (recommended: Crowd).
