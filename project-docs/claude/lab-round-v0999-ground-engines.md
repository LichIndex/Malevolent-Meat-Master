# Play archetypes: the Hunter's size and the Ground family sized (after survey 14, v0.9.99)

Lab only. Nothing here is released. All numbers are working numbers for review. Levels held at the balanced place (Junk Bazaar), the health place (Sewer Delta) and the armor place (Rust Flats). A difference under one level means nothing on four seeds, under a level and a half on two.

## The Hunter (four seeds)

Trophy at +1.25% a head, with Kick's stun resting 2 seconds: 35.1 / 34.6 / 28.4. On the target.

## The Brawler, sized

Oven Mitts on Lard (the longer the trigger is held, the less fuel a unit takes), Slip on the nozzle, the keystone on the igniter, today's pilot.

| Kit (four seeds) | Balanced | Health | Armor |
| --- | --- | --- | --- |
| Keystone +220%, Brawl +10% a second up to +150% | 35.2 | 32.8 | 33.0 |
| Keystone +100%, Brawl +20% a second up to +300% | 36.3 | 33.5 | 31.9 |
| Keystone +100%, Brawl +10% up to +150% | 33.4 | 32.5 | 31.8 |
| Keystone +220%, Brawl +20% up to +300% | 37.7 | 36.3 | 34.0 |
| Keystone +220%, Brawl +35% up to +450% | 38.0 | 37.6 | 33.6 |

Working numbers: Oven Mitts 2 Close Fuel `close_fuel` 0.5 (with a mutant within `brawl_r` 200 px of the muzzle, half of a volley's fuel comes back); 3 Brawl `brawl` 0.1 a second up to `brawl_cap` 1.5, lost twice as fast with none that close; 4 Cooked as today; five Hot Handle as today; keystone `near_pct` 2.2 within `near_range` 280 (the close bonus Feeding Frenzy gave up); Slip as today.

On the way (two seeds, no keystone, no exotic): Oven Mitts as today 27.0, 23.8. A fixed close bonus as the 2-piece: +150% 28.0, 25.4; +300% 28.5, 26.4; +600% 29.9, 27.5. With half the fuel back: the fixed +300% bonus 30.2, 30.3; Brawl +20% to +300% 31.6, 30.5; Brawl +50% to +600% 33.1 to 33.4, 32.3. With 80% of the fuel back the kit ran away: 45.2 to 45.4. On the Brawl +50% kit: the keystone 3.6, 2.9; a cap of +1,000% 1.5, 2.3; 60% of the fuel back 1.2, 1.6; Greased Feed 5.7, 5.9; Slip 3.4, 2.6; Clarified 2.7, 0.1; Gusher 2.5, -0.1; Rendering 10.8, 8.7 (a runaway on top of Close Fuel).

Rough worth of each piece on the Brawl +20% kit (two-seed rows against the four-seed kit): Close Fuel 6.2, 5.4; Brawl 5.7, 4.9; Hot Handle 5.8, 4.3; the keystone 4.5, 4.2; Slip 4.1, 4.0; Cooked 3.6, 2.6.

## The Warden, sized

Freezer on Lard, Rendering on the line, no keystone yet, today's pilot.

| Kit | Balanced | Health | Armor |
| --- | --- | --- | --- |
| Half-way lines, Rendering (four seeds) | 35.5 | 34.3 | 30.6 |
| Today's lines, Rendering (four seeds) | 31.5 | 28.6 | 28.3 |

Working numbers: Freezer 2 `fz_chill` 0.09 a second up to `fz_cap` 0.55; 3 `fz_freeze` 2.5 s every `fz_freeze_cd` 5 s; 4 Shatter `fz_shatter` 0.5 within `fz_radius` 150 px, `fz_kill` 0.2; five as today; Rendering as today.

On the way (two seeds): Freezer as today on Napalm 27.2, 27.5, its pieces the chill 3.5, 4.9; the freeze 1.2, 2.1; Shatter 0.2, 1.6; the five-piece 0.7, 2.1. Big lines (chill 12% to 70%, a 3 s freeze every 4 s, Shatter 100% within 200 px, breaks under 30%): on Napalm 33.5, 36.0; on Lard 33.4, 35.1. Bigger still on Napalm: 39.5, 51.0. Fuel on a kill (keystone) on the big Napalm kit: 5 units 33.0, 36.1; 15 units 33.3, 40.0. Exotics on the big Napalm kit: Tar Pit 33.7, 42.0; Never Dries 44.9, 38.2; Ferment 43.3, 43.7. Half-way lines on Napalm: none 28.9, 31.4; Tar Pit 29.6, 32.8; Never Dries 34.9, 37.4. On Lard: big lines with Greased Feed 34.1, 36.8, with Slick 33.9, 36.4; half-way lines with Greased Feed 29.8, 32.6, with Slick 28.8, 31.2.

What it shows: the Warden's lines work; it was short of fuel (the gun fired a fifth of the time, three fifths with Rendering); on Napalm it is uneven between places and on Lard it is even. Its fuel now rests on one exotic.

## Lab notes

- Engine, inert in shipped content: `brawl`, `brawl_cap`, `brawl_r`, `close_fuel` (`scripts/run/run.gd`).
- Tests: `tests/arch_state_test` 26 checks (Brawl and Close Fuel included). Full suite: 141 of 143 pass; `display` and `v04` are the old failures. Still no checks for the Spreader's sharing or Kick's two lab rules.
- Flights: `tools/balance/arch_crowd.py`, stages ground2 to ground6.
- The branch `lab/archetypes` was pushed at commit 21bf9b1 (no tag, no release); the work since is not committed.

## Asked in survey 15

- A1 to A3: the Brawler's five rules, Cooked, and its exotics on Lard.
- B1, B2: the Warden's four rules, and its fuel and keystone.
- C1: the next family (recommended: Target, the Breaker).
