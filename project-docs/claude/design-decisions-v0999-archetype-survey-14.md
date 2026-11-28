# Play archetypes: survey 14 decisions, and Kick reined in (after v0.9.99)

Lab only. Nothing here is released, committed or pushed. All numbers are working numbers for review. Levels held at the balanced place (Junk Bazaar) and the health place (Sewer Delta), four seeds. A difference under one level means nothing.

## Survey 14: what was chosen

| Question | Choice |
| --- | --- |
| A1 The Detonator's rules | Take the four as sized: First Kill, the blast, its reach, Short Fuse |
| A2 Its five-piece and its exotic | Draft and fly candidates for both |
| B1 The Spreader's rules | Take the five as sized; Carrier is placed on a slot and the kit sized again |
| B2 The Spreader's exotics on Napalm | Plague and Never Dries as today; Contagion redrafted |
| C1 Kick | Give it a floor between kicks; the size is flown |
| D1 The next family | Ground: the Brawler and the Warden |

## Kick

As shipped: every 50 units of Hooch, everything in the cone takes 36 extra stacks and a 0.4 s stun. Two ways to rein it in were flown: a floor of seconds between kicks (`x_kick_floor`), and the stacks as today with a mutant a kick has stunned left alone for some seconds (`x_kick_rest`).

| Kick | Detonator | Flash | Hunter |
| --- | --- | --- | --- |
| As shipped | 40.3, 44.0 | 35.8, 34.0 | 35.5, 35.8 |
| Floor 1 s | 37.0, 37.3 | 33.7, 32.3 | 34.3, 33.2 |
| Floor 1.5 s | 36.3, 37.2 | 34.0, 31.7 | 34.0, 33.0 |
| Floor 2 s | 36.0, 36.5 | | |
| Floor 3 s | 35.7, 36.2 | 34.2, 32.2 | 34.1, 32.3 |
| Floor 5 s | 36.0, 36.1 | 34.5, 31.7 | 33.8, 32.9 |
| No stun again for 2 s | 36.4, 37.0 | 34.8, 32.4 | 34.4, 33.0 |
| No stun again for 3 s | 35.9, 36.7 | 34.2, 32.4 | 33.7, 32.4 |
| The kit with no exotic | 35.6, 35.8 | | |

What it shows:

- Every version ends the runaway on the Detonator: Kick is then worth about a level there.
- Every version also takes one to two levels off the Flash at the balanced place and one to three off the Hunter. Their guns fire in bursts, so they too were kicking more than once a second while firing, and part of their size was the stun.
- "No stun again for 2 s" costs the Flash and the Hunter least and keeps Kick's stacks as they are.

Whichever is taken, the Flash and the Hunter need sizing again (about a level each at the balanced place). Not done yet.

## Not done yet

- The Spreader's Carrier on a keystone slot, and the kit sized again.
- The Detonator's five-piece and exotic.
- Contagion's redraft.
- The Ground family (Brawler, Warden): not started.

## Lab notes

- Engine, inert in shipped content: `x_kick_floor`, `x_kick_rest` (`scripts/run/run_exotic_rules.gd`); both default to 0, which is Kick as shipped. No check of their own yet.
- Flights: `tools/balance/arch_crowd.py`, stages seventh and eighth.
- The branch `lab/archetypes` is not committed and not pushed.
