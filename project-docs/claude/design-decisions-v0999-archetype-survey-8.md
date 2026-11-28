# Design decisions: archetype survey 8, the Burst family sized, the Range family begun (after v0.9.99)

Recorded 2026-11-27. Survey 8: https://claude.ai/artifact/VnVfRyj7VJ2r7fFZ7oqeze . Sheet "Play archetypes: the rubric": https://claude.ai/artifact/3V4acepEUurpACEitJJ2Yb (tab "Burst sized, Range begun"). Survey 9 (open): https://claude.ai/artifact/JdGMjxrqTjgZji446Ek78B .

Nothing here is released. The game is unchanged; the rules exist only on the local lab branch `lab/archetypes`, switched off unless the lab switches them on. Every number is a lab working number for review.

## What survey 8 decided

Every answer matched the recommendation.

1. The Flash's rules: Hooch goes up (half of every stack's burn lands at once as well); the Flashpoint keystone as today; Last Call 2: the first units after a pause take no fuel; Last Call 3: the first second of a burst hits harder; Last Call 4: what lands at once lands again.
2. Last Call's five-piece is Last Call: the last quarter of the tank hits harder.
3. The Flash's exotics: Kick and Rocket Line as today; a third is redrafted and flown.
4. The Flash lends Overkill as today; its own behavior is redrafted and flown.
5. The Charger's rules: Ion Gel holds a charge; the Capacitor keystone (the gun fires only from a full charge, fires it out, and the charge hits harder); Glacier Works 2: the tank refills faster while fire is held; 3: a kill gives charge back; 4: the charge lasts twice as long; five: charged, Ion Gel bites every pool as it bites shields.
6. The Charger's exotics: Pulse, Chain Lightning and Parallel Circuit, as they are today.
7. Pent-Up is the Charger's own behavior, as today; the one it lends is redrafted and flown.
8. The next family is Range: the Hunter and the Slow Burn.

## The Burst family, sized

Levels at the balanced place (Junk Bazaar), the health place (Sewer Delta) and the armor place (Rust Flats). Four seeds a cell; seeds differ by about three quarters of a level.

| Kit | Worn | Balanced | Health | Armor | Note |
| --- | --- | --- | --- | --- | --- |
| Charger | Pulse | 35.2 | 33.0 | 28.4 | On the target. |
| Charger | No exotic | 32.4 | 29.9 | 27.6 | |
| Flash | Kick | 36.2 | 35.1 | 29.3 | A level over. |
| Flash | No exotic | 34.8 | 33.6 | 28.3 | |
| Flash, Flashpoint's close bonus at +120% | Kick | 36.3 | 35.5 | 29.1 | No change. |
| Flash, Flashpoint's close bonus at +80% | Kick | 35.8 | 34.0 | 29.1 | Asked in survey 9, A1. |
| Flash, Flashpoint's close bonus at +80% | No exotic | 33.2 | 31.9 | 28.0 | |

Working numbers. Charger: a full charge hits x5 (x9 with the Capacitor), fills in 4 s of held fire, lasts 3 s of fire (6 s with Glacier Works 4); the tank refills twice as fast while fire is held; a kill gives 30% of a charge back. Flash: Hooch goes up at half the burn; 200 free units after a pause of 1 s; the first second of a burst +30%; what lands at once +30%; the last quarter of the tank x2; Flashpoint as shipped (+180% up close).

## The redrafts flown (worth against the kit without the piece; balanced and health places)

| For | Candidate | Worth | Verdict |
| --- | --- | --- | --- |
| The Flash's third exotic | A mutant under half its health takes Hooch twice as hard | 0.4, 1.5 | Shows at the health place. Recommended as "Backdraft". |
| The Flash's third exotic | Rocket Vent, as today | 0.3, 0.9 | Under the noise. |
| The Flash's third exotic | The first second of a burst takes half the fuel | -0.2, 0.7 | Nothing. |
| The Flash's own behavior | A kill puts 20 fuel back | 0.5, 0.3 | Under the noise. |
| The Flash's own behavior | A mutant under half health takes it half again as hard | -0.3, 0.2 | Nothing. |
| The behavior the Charger lends | The first second of a burst hits half again as hard | 0.6, 1.7 | Shows at the health place. Recommended as "Head Start". |
| The behavior the Charger lends | A mutant under half health takes it half again as hard | 0.1, 0.6 | Under the noise. |

## The Range family, first pass (two seeds; not ready for choices)

| What was flown | Balanced | Health | Note |
| --- | --- | --- | --- |
| Today's Meltdown builds (Hooch; Ion Gel) | 33.7; 34.3 | 31.8; 32.8 | |
| Today's Slow Cooker builds (Lard; Thermite) | 31.8; 34.2 | 31.9; 31.8 | |
| Hunter on Rad Syrup, from today's pieces | 26.5 | 23.7 | Meltdown with elite fuel back, stacks on elites x2, the far bonus (+110%), the far five-piece, Can Opener. Each piece under two levels. |
| ... with Dose | 30.2 | 27.3 | Worth 3.7 and 3.6. |
| ... with Radiation Sickness | 30.0 | 28.0 | Worth 3.5 and 4.3. |
| ... elite and far lines sized up (x5 on elites, +300% far) | 28.3 | 25.4 | |
| Hunter on Hooch, same pieces | 30.2 | 27.7 | Four levels more than on Rad Syrup. |
| ... elite and far lines sized up | 32.5 | 30.1 | |
| ... with Kick, first sizes | 32.9 | 31.4 | |
| Slow Burn on Rad Syrup, from today's pieces | 25.8 | 22.8 | Slow Cooker with idle refill, the outside-the-cone bonus, Simmer, the low five-piece. The 2-piece and 3-piece flew exactly as nothing; not looked into. |
| ... with Radiation Sickness | 30.2 | 26.2 | Worth 4.4 and 3.4. |
| ... with Dose | 30.0 | 26.2 | Worth 4.2 and 3.4. |
| ... with Half-Life | 24.7 | 22.0 | Costs a level: it sits on the line, the flow part. |
| ... aging at +50% a second up to +600% | 27.6 | 24.8 | Shipped aging is +12% a second up to +80%. |
| ... aging at +100% a second up to +1,200% | 29.5 | 26.2 | |
| ... aging at +50% a second, with Radiation Sickness | 32.7 | 28.1 | |

Reading: Rad Syrup is the reason both sit nine levels under. A Rad stack hits a seventh as hard as a Hooch stack and its aging adds at most 80%. Both kits need engine pieces with real leverage; a second pass comes before any choices are asked. A lab stand-in for "Rad Syrup burns four times as long" changed nothing and may not have taken effect.

## Lab notes

- Candidate rules added to the lab engine, inert in shipped content: short_cost, low_hit, elite_fuel, kill_fuel, flash_x. Tests `arch_burst_test` (17), `arch_stacker_test` (25) and `arch_blanket_test` (29) pass. The full suite was last run before these five went in (139 of 141, the two old failures `display` and `v04`).
- Flights: `tools/balance/arch_burst.py` (size, redraft, close) and `tools/balance/arch_range.py` (hunter1, slow1, second).
- The Flash has no pilot of its own yet: it is flown by today's pilot, which fires in bursts.
- The branch is not committed and not pushed.

## Open, asked in survey 9

- A1: the Flash a level over (recommended: trim Flashpoint's close bonus to +80%). A2: its third exotic (recommended: Backdraft). A3: its own behavior (recommended: leave open). A4: the behavior the Charger lends (recommended: Head Start).
- The Range family's second pass, then its choices.
