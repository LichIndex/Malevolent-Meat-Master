# Play archetypes: the State trims and the Crowd family's engines (after survey 12, v0.9.99)

Lab only. Nothing here is released, committed or pushed. All numbers are working numbers for review. Levels held at the balanced place (Junk Bazaar), the health place (Sewer Delta) and the armor place (Rust Flats). A difference under one level means nothing on four seeds, under a level and a half on two.

## The Furnace with Redline, trimmed (four seeds)

| Blowoff's chance a T5 piece | Balanced | Health | Armor |
| --- | --- | --- | --- |
| 16.67%, as today | 36.4 | 34.8 | 29.7 |
| 10% | 36.2 | 35.4 | 29.8 |
| 6% | 35.4 | 35.2 | 29.0 |

At 6% a piece the kit is on the target. Blowoff's chance was the lever that worked; the heat line and Fever Grip were not.

## The Frenzy: the heat part moves to the 2-piece (chosen in chat)

Deep Fryer 2: at a kill streak of 20 the gun makes no heat (`streak_cool` 20). Five, Feeding Time: at that streak a volley may land double. With Tenderise and the cap at +175% (four seeds): 35.5 / 35.3 / 28.1. The 2-piece is worth 1.8 and 2.1, the five-piece 1.7 and 4.1. This replaces survey 12's B3 pick (the heat part on the five-piece), which held the same level with no working 2-piece.

## The Crowd family (two seeds, no keystone, no exotic)

From today's pieces both kits held 25 to 27: Spreader on Napalm 26.7 and 24.8, on Lard 24.6 and 23.0; Detonator on Hooch 27.3 and 24.9, on Fryer Oil 25.7 and 23.5. Today's Potluck builds hold 33.3 and about 32; today's Grease builds 34.5 to 35.4 and 31 to 32. Potluck's passing five times the size: 27.7 and 28.3. Grease's blasts 40 times the size: 28.4 and 25.1.

### Detonator: a death blasts a share of the dead mutant's full health

`boom_hp` (share of its shields, armor and health at full), `boom_r` (px). What the blast kills blasts too, a tick later. `boom_fuel` 3: a kill puts 3 fuel back.

| Blast | Reach | Balanced | Health |
| --- | --- | --- | --- |
| 10% | 100 px | 27.5 | 25.2 |
| 25% | 100 px | 28.2 | 25.2 |
| 50% | 100 px | 29.0 | 25.5 |
| 25% | 200 px | 29.2 | 26.0 |
| 100%, fuel back | 200 px | 33.5 | 28.1 |
| 200%, fuel back | 100 px | 33.2 | 26.5 |
| 200%, fuel back | 200 px | 35.6 | 28.2 |
| 400%, fuel back | 200 px | 36.1 | 28.5 |
| 200%, an elite's blast a fifth the size | 200 px | 34.0 | 27.4 |

Fuel back on the 25% blast: 0.3 and 0.4. On Fryer Oil the 25% kit held 27.1 and 25.4. Weak at the health place throughout.

### Spreader: every burning mutant shares its stacks

`pk_share` (the part of its unshared stacks a burning mutant gives each second), to the `pk_share_n` nearest within `pk_share_r` px; a shared stack is not shared again. `pk_fuel`: fuel back for every stack that moves.

| Sharing | Fuel back a stack moved | Balanced | Health |
| --- | --- | --- | --- |
| 10%, 4 nearest within 100 px | none | 26.9 | 25.1 |
| 25% | none | 27.2 | 26.6 |
| 50% | none | 27.4 | 27.5 |
| 25% | 0.05 | 29.4 | 31.5 |
| 25% | 0.2 | 29.9 | 31.3 |
| 50% | 0.2 | 30.7 | 34.1 |
| 50%, 8 nearest within 150 px | 0.2 | 32.4 | 34.9 |
| 100%, 8 nearest within 150 px | 0.2 | 34.2 | 35.8 |

Without fuel the gun fires a fifth of the time; with it, three quarters. In the 50% kit Patient Zero is worth 0.5 and 0.8 and Heaped Plate 0.4 and 1.2. On Lard the 25% kit with fuel held 26.8 and 28.5.

## Lab notes

- Engine, inert in shipped content: `streak_cool` (`scripts/run/flamethrower.gd`), `boom_hp`, `boom_r`, `boom_elite`, `boom_fuel` (`scripts/run/run.gd`), `pk_share`, `pk_share_r`, `pk_share_n`, `pk_fuel` (`scripts/run/run_set_rules.gd`).
- Tests: `tests/arch_state_test` 21 checks (the blast included; the sharing has no check yet), `arch_range_test` 21, `arch_burst_test` 17, all pass. The full suite was last run before these changes (141 of 143, the two old failures).
- Flights: `tools/balance/arch_state.py` (ninth), `tools/balance/arch_crowd.py` (first to third).
- The branch `lab/archetypes` is not committed and not pushed.

## Asked in survey 13

- A1, A2: the Detonator's engine (the health blast) and its weakness at the health place.
- B1 to B3: the Spreader's engine (sharing), Potluck's 2-piece (moved stacks put fuel back), and a redraft of Patient Zero and Heaped Plate.
