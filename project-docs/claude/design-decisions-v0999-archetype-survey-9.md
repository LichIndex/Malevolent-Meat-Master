# Design decisions: archetype survey 9, and the Range family's second pass (after v0.9.99)

Recorded 2026-11-27. Survey 9: https://claude.ai/artifact/JdGMjxrqTjgZji446Ek78B . Sheet "Play archetypes: the rubric": https://claude.ai/artifact/3V4acepEUurpACEitJJ2Yb (tab "Range second pass"). Survey 10 (open): https://claude.ai/artifact/RYZyXv39jURYB6NYq6n3Lm .

Nothing here is released. The game is unchanged; the rules exist only on the local lab branch `lab/archetypes`, switched off unless the lab switches them on. Every number is a lab working number for review.

## What survey 9 decided

Every answer matched the recommendation.

1. The Flash was a level over the target: Flashpoint's bonus up close is trimmed from +180% to +80%. Flown: 35.8 at the balanced place and 34.0 at the health place with Kick.
2. The Flash's third exotic is Backdraft: a mutant under half its health takes Hooch twice as hard.
3. The Flash's own behavior stays open; candidates keep being flown.
4. The behavior the Charger lends is Head Start: the first second of a burst hits half again as hard.

## The Range family, second pass

Levels at the balanced place (Junk Bazaar), the health place (Sewer Delta) and the armor place (Rust Flats). A piece's worth is the kit's level less the level of the kit without it. Four seeds a cell unless a row says two; seeds differ by about three quarters of a level.

### The Hunter (Meltdown, flown on Hooch)

| What was flown | Balanced | Health | Armor | Worth, balanced | Worth, health | Note |
| --- | --- | --- | --- | --- | --- | --- |
| The kit with Kick | 34.1 | 33.3 | 28.8 | 1.4 | 2.9 | Close to the target. Worth is Kick's. |
| The kit, no exotic | 32.7 | 30.4 | 28.0 | | | The reference. |
| Hooch's rule: goes up | | | | 1.3 | 2.0 | |
| Meltdown 2: a volley that lands on an elite or a boss gives half its fuel back | | | | 1.1 | 1.1 | |
| Meltdown 3: every stack on an elite or a boss hits five times as hard | | | | 1.9 | 2.0 | Twice as hard, as it ships, was under the noise. |
| Meltdown 4: everything beyond 300 px takes four times the damage | | | | 1.9 | 3.5 | The Lance nozzle's far bonus, moved to the set, sized up from +110%. |
| Meltdown five: the far effect, as today | | | | 2.2 | 3.1 | |
| Keystone: Can Opener, as today | | | | 0.1 | 0.0 | Nothing. |
| Pilot: the biggest mutant first | 31.5 | 29.6 | | -1.2 | -0.8 | Worse than today's pilot. |
| The same kit on Rad Syrup, first sizes | 26.5 | 23.7 | | | | Two seeds. On Hooch at those sizes: 30.2 and 27.7. |
| Today's Meltdown builds (Hooch; Ion Gel) | 33.7; 34.3 | 31.8; 32.8 | 28.3; 28.3 | | | Two seeds. |

### The Slow Burn (Rad Syrup, Slow Cooker)

| What was flown | Balanced | Health | Armor | Worth, balanced | Worth, health | Note |
| --- | --- | --- | --- | --- | --- | --- |
| The kit: aging grown to +50% a second up to +600% | 27.3 | 24.3 | 25.6 | | | The reference. |
| ... with Radiation Sickness, as today | 31.5 | 27.8 | 28.5 | 4.2 | 3.5 | |
| ... with Dose, as today | 31.6 | 28.4 | | 4.3 | 4.1 | |
| ... with Hard Glow, as today | 29.2 | 26.0 | | 1.9 | 1.7 | |
| Rad Syrup's rule as today (+12% a second up to +80%) | | | | 0.0 | 0.0 | Nothing once the set grows the aging: the stronger of the two counts. |
| Slow Cooker 2: tanks refill while you are not firing | | | | 0.0 | 0.0 | Nothing: the five-piece makes fire free when the tank is low. |
| Slow Cooker 3: Rad stacks do not run out outside the flame; stacks outside it hit harder | | | | 0.1 | 0.0 | Nothing. |
| Slow Cooker 4: the aging itself | | | | 1.4 | 1.8 | |
| Slow Cooker five: the low-tank effect, as today | | | | 4.3 | 2.5 | |
| Pilot: aim for what is not yet alight | 27.3 | 24.3 | | 0.0 | 0.0 | The same as today's pilot. |
| Aging at +100% a second up to +1,200% | 28.6 | 25.9 | | 1.3 | 1.6 | Worth over the kit. |
| Aging at +200% a second up to +2,000% | 30.8 | 27.5 | | | | Two seeds. |
| ... with Radiation Sickness | 35.2 | 31.6 | | | | Two seeds. On the target. |
| ... with Half-Life | 29.9 | 27.4 | | | | Two seeds. It sits on the flow part. |
| Aging at +500% a second up to +5,000% | 34.5 | 29.7 | | | | Two seeds. |
| ... with Radiation Sickness | 37.8 | 33.1 | | | | Two seeds. |
| The kit from today's pieces only | 25.8 | 22.8 | | | | Two seeds. |
| Today's Slow Cooker builds (Lard; Thermite) | 31.8; 34.2 | 31.9; 31.8 | 28.6; 28.5 | | | Two seeds. |

### Reading

- The Hunter works on Hooch. Its keystone and its pilot do not yet.
- The Slow Burn reaches the target only with aging far past what Rad Syrup has today. A Rad stack hits a seventh as hard as a Hooch stack.
- Explained since the first pass: Slow Cooker's 2-piece is nothing because the five-piece makes fire free when the tank is low; its 3-piece's outside bonus was nothing because the 4-piece carried a stronger one and only the stronger counts.
- Not explained: a stand-in for "Rad Syrup burns four times as long" changed nothing.

## Lab notes

- Candidate rule added, inert in shipped content: outside_hold. Earlier this session: short_cost, low_hit, elite_fuel, kill_fuel, flash_x. Full suite with all of them in: 139 of 141, the two failures (`display`, `v04`) being old and unrelated.
- Flights: `tools/balance/arch_range.py` (third, fourth) and `tools/balance/arch_burst.py` (close).
- The Hunter is "any fuel" and is being sized on Hooch. It has not been checked on other fuels beyond Rad Syrup.
- The branch is not committed and not pushed.

## Open, asked in survey 10

- A1: the Hunter's four rules. A2: its keystone (recommended: redraft). A3: its pilot (recommended: today's, until one beats it).
- B1: where the Slow Burn's aging comes from (recommended: Slow Cooker's 4-piece; Rad Syrup's own rule stays as today). B2: its exotics as today (Radiation Sickness, Dose, Hard Glow). B3: keep the five-piece; redraft the 2-piece, the 3-piece and a keystone.
- Still open from earlier: Gusher (Stacker), the Flash's own behavior.
