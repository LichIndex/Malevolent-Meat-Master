# Design decisions: archetype survey 7, and the Burst family flown first (after v0.9.99)

Recorded 2026-11-27. Survey 7: https://claude.ai/artifact/X8JHtbXToUDVn1a6EpbwXk . Sheet "Play archetypes: the rubric" (draft 8): https://claude.ai/artifact/3V4acepEUurpACEitJJ2Yb . Survey 8 (open): https://claude.ai/artifact/VnVfRyj7VJ2r7fFZ7oqeze .

Nothing here is released. The game is unchanged; the rules exist only on the local lab branch `lab/archetypes`, switched off unless the lab switches them on. Every number is a lab working number for review.

## What survey 7 decided

1. Napalm's rule, Clings, reads: a mutant already alight takes two stacks from every unit.
2. Glob Launcher stays as it is today, with its x3.
3. Seeps Through becomes the fire feeding itself: with eight alight, every mutant alight takes Napalm stacks each second with no fuel spent.
4. Gusher is left open until other kits show what else earns a place.
5. Banked Fire goes. The Stacker has no exotic on the line.

Every answer matched the recommendation.

## What the lab found

1. Survey 7's picks are in and both Volume kits are trimmed to the target. Stacker with Clarified: 34.9 at the balanced place, 33.9 at the health place, 28.7 at the armor place. Blanket with Ferment: 35.8, 35.0, 28.2.
2. The Flash and the Charger were flown before anything was asked: a first kit for each from pieces that exist, then every piece measured against the kit without it, with an alternative flown for each slot that came up weak.
3. The Flash as first flown holds 34.6, 32.2, 28.2 with no exotic and 35.9, 34.8, 29.0 with Kick. Today's two Last Call builds hold 32.7 and 31.6 at the balanced place.
4. What carries the Flash: the Flashpoint keystone (4 to 5 levels), the last quarter of the tank hitting three times as hard (4), Hooch going up (1.5 to 2).
5. Three of the Flash's first set lines were weak, and a flown alternative works for each: 200 free units after a pause (1 to 2), the first second of a burst twice as hard (1 to 2.5), and what lands at once landing twice over (1.5 to 3). The execute was worth nothing at 15% or 30%.
6. The Charger as first flown holds 31.8, 29.9, 27.7 with no exotic and 35.2, 33.6, 28.5 with Pulse. Today's two Glacier Works builds hold 34.6 and 33.6.
7. What carries the Charger: the charge itself (5 levels), charged Ion Gel biting every pool as it bites shields (4.5), the Capacitor keystone (1 to 3). All three of its exotics work as they are today: Pulse, Chain Lightning, Parallel Circuit (2 to 3.5 each).
8. The Charger's set lines are small at the balanced place and one to two levels at the health place: the tank refilling twice as fast while fire is held, a kill giving charge back, the charge lasting twice as long. Today's Cold Start is worth nothing: its charge is gone in 30 units.
9. Behaviors: most of today's do nothing in either kit. Overkill and Volatile show for the Flash, Pent-Up, Cull and Marked for the Charger, each about one level at the health place and under the noise at the balanced place. Primed does nothing in either.
10. All four kits hold about 28 at the armor place, as today's builds do. None of these four fuels bites armor.
11. A fault of mine, caught: the Flash's execute first dealt endless damage, which the Overkill behavior carried on to everything nearby, and the first table showed 43. Every Flash number here is from after the fix.

Four seeds a cell unless a row says two. Seeds differ by about three quarters of a level, so a difference under one level means nothing. A piece's worth is the kit's level less the level of the kit without it; an alternative's worth is against the kit without that slot's piece. Columns: balanced place (Junk Bazaar), health place (Sewer Delta), armor place (Rust Flats).

## The Volume family after survey 7, trimmed

| Kit | Worn | Balanced | Health | Armor | Note |
| --- | --- | --- | --- | --- | --- |
| Stacker | Clarified worn | 34.9 | 33.9 | 28.7 | Well Done trimmed from x1.7 to x1.5 a step. |
| Stacker | No exotic | 33.0 | 32.8 | 28.0 | Gusher is open; Banked Fire is gone. |
| Blanket | Ferment worn | 35.8 | 35.0 | 28.2 | Whole Hog trimmed from +30% to +20% a mutant alight. Halving it again changes nothing at the balanced place. |
| Blanket | Glob Launcher worn | 32.2 | 33.9 | 27.5 |  |
| Blanket | Seeps Through worn | 32.4 | 34.7 | 27.4 | At 160 stacks a second. |
| Blanket | No exotic | 31.7 | 32.8 | 27.1 |  |

Working numbers: Stacker as in the survey 5 and 6 records, with Well Done at x1.5 a step. Blanket as in those records, with Whole Hog at +20% a mutant alight up to +400%, Clings landing one more stack a unit on a mutant already alight, Glob Launcher as today, and Seeps Through at 160 stacks a second from eight alight.

## The Flash (Hooch, Last Call, Flashpoint)

| Slot | What was flown | Balanced | Health | Armor | Worth, balanced | Worth, health | Worth, armor | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| The kit | The kit as first flown, no exotic | 34.6 | 32.2 | 28.2 |  |  |  | Four seeds. |
| The kit | With Kick worn | 35.9 | 34.8 | 29.0 | 1.3 | 2.6 | 0.8 |  |
| Hooch's rule | Goes up: half of every stack's burn lands at once as well | 34.6 | 32.2 | 28.2 | 1.9 | 1.3 | 0.3 | Works. |
| Keystone | Flashpoint, as today: the whole burn lands at once, harder up close | 34.6 | 32.2 | 28.2 | 4.2 | 5.1 | 1.7 | Works. |
| Last Call 2 | The first 60 units after a pause take no fuel | 34.6 | 32.2 | 28.2 | 0.8 | 0.4 | -0.1 | Under the noise at this size. |
| Last Call 2 | The same, 200 units | 34.6 | 33.7 |  | 1.1 | 2.2 |  | Works. Two seeds. |
| Last Call 3 | A mutant the flame has not touched for a second takes the volley twice as hard | 34.6 | 32.2 | 28.2 | 0.0 | -0.5 | -0.1 | Nothing. |
| Last Call 3 | The first second of a burst hits twice as hard | 35.8 | 35.1 | 28.5 | 1.2 | 2.4 | 0.2 | Works. |
| Last Call 4 | A volley that leaves a mutant (not an elite) under 15% of its health kills it | 34.6 | 32.2 | 28.2 | 0.3 | 0.1 | -0.1 | Nothing. |
| Last Call 4 | The same at 30% | 34.9 | 31.5 |  | 0.8 | -0.4 |  | Nothing. Two seeds. |
| Last Call 4 | What lands at once lands twice over | 35.7 | 35.2 |  | 1.6 | 3.3 |  | Works. Two seeds. |
| Last Call five | The last quarter of the tank hits three times as hard | 34.6 | 32.2 | 28.2 | 4.0 | 3.9 | 0.9 | Works. |
| Last Call five | For a second after a kill, volleys hit twice as hard | 31.4 | 30.3 | 28.1 | 0.8 | 2.0 | 0.8 | Works, less. |
| Exotic | Kick, as today (chassis) | 35.9 | 34.8 | 29.0 | 1.3 | 2.6 | 0.8 | Works. |
| Exotic | Rocket Line, as today (line) | 35.3 | 33.3 | 28.5 | 0.7 | 1.1 | 0.3 | About a level, after giving up the flow part. |
| Exotic | Redline, as today (pump) | 35.1 | 32.4 | 28.3 | 0.5 | 0.2 | 0.1 | Under the noise. It is a heat piece. |
| Exotic | Door-Kicker, as today (filter) | 34.0 | 32.3 | 28.4 | -0.6 | 0.1 | 0.2 | Nothing. |
| Exotic | Fireball, as today (nozzle) | 34.1 | 32.4 | 28.3 | -0.5 | 0.2 | 0.1 | Nothing. |
| Behavior, worn alone | Overkill, as today | 34.3 | 33.2 |  | 0.4 | 1.6 |  | Shows at the health place. Two seeds. |
| Behavior, worn alone | Volatile, as today | 34.3 | 33.2 |  | 0.4 | 1.6 |  | The same. Two seeds. |
| Behavior, worn alone | Marked, as today | 34.1 | 32.4 |  | 0.2 | 0.8 |  | Under the noise. Two seeds. |
| Behavior, worn alone | Primed, as today | 33.9 | 31.6 |  | 0.0 | 0.0 |  | Nothing. Two seeds. |
| Behavior, worn alone | Cull, as today | 33.9 | 31.6 |  | 0.0 | 0.0 |  | Nothing. Two seeds. |
| Behavior, worn alone | Spread, as today | 33.9 | 31.6 |  | 0.0 | 0.0 |  | Nothing. Two seeds. |
| Pilot | Today's pilot | 34.3 | 32.2 | 28.2 | -0.3 | 0.0 | 0.0 | The Flash was flown by today's pilot, which already fires in bursts. |

## The Charger (Ion Gel, Glacier Works, the Capacitor)

| Slot | What was flown | Balanced | Health | Armor | Worth, balanced | Worth, health | Worth, armor | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| The kit | The kit as first flown, no exotic | 31.8 | 29.9 | 27.7 |  |  |  | Four seeds. |
| The kit | With Pulse worn | 35.2 | 33.6 | 28.5 | 3.4 | 3.7 | 0.8 |  |
| Ion Gel's rule | Holds a charge: held fire fills it in 4 s; a full charge hits five times as hard and is spent over 3 s of fire | 30.5 | 27.1 | 26.7 | 5.5 | 5.1 | 2.2 | Works. Measured without the keystone. |
| Keystone | Capacitor: the gun fires only from a full charge, fires it out, and the charge hits twice as hard | 31.8 | 29.9 | 27.7 | 1.3 | 2.8 | 1.0 | Works. |
| Glacier Works 2 | The tank refills twice as fast while fire is held | 31.8 | 29.9 | 27.7 | 0.6 | 2.2 | 0.4 | Works at the health place. |
| Glacier Works 2 | Held fire on a full tank overfills it by as much again | 31.0 | 27.6 | 27.3 | -0.2 | -0.1 | 0.0 | Nothing. |
| Glacier Works 3 | A kill gives a tenth of a charge back | 31.8 | 29.9 | 27.7 | 0.5 | 1.3 | -0.1 | Shows at the health place. |
| Glacier Works 3 | A kill gives three tenths of a charge back | 32.9 | 30.2 |  | 1.7 | 1.5 |  | Works. Two seeds. |
| Glacier Works 3 | The charge fills twice as fast | 31.7 | 29.1 | 27.5 | 0.4 | 0.5 | -0.3 | Under the noise. |
| Glacier Works 4 | The charge lasts twice as long | 31.8 | 29.9 | 27.7 | 0.9 | 1.6 | 0.2 | Works at the health place. |
| Glacier Works 4 | Cold Start, as today: Pent-Up without the behavior | 30.9 | 28.4 | 27.5 | 0.0 | 0.1 | 0.0 | Nothing: its charge is gone in 30 units. |
| Glacier Works five | While the gun holds any charge, Ion Gel bites every pool as it bites shields | 31.8 | 29.9 | 27.7 | 4.4 | 4.4 | 3.1 | Works everywhere. |
| Exotic | Pulse, as today (pump) | 35.2 | 33.6 | 28.5 | 3.4 | 3.7 | 0.8 | Works. |
| Exotic | Chain Lightning, as today (nozzle) | 34.7 | 31.7 | 28.2 | 2.9 | 1.8 | 0.5 | Works. |
| Exotic | Parallel Circuit, as today (chassis) | 34.3 | 32.0 | 28.2 | 2.5 | 2.1 | 0.5 | Works. |
| Behavior, worn alone | Pent-Up, as today | 31.8 | 30.1 |  | 0.7 | 1.5 |  | Shows at the health place. Two seeds. |
| Behavior, worn alone | Cull, as today | 31.5 | 30.5 |  | 0.4 | 1.9 |  | Shows at the health place. Two seeds. |
| Behavior, worn alone | Marked, as today | 31.3 | 30.0 |  | 0.2 | 1.4 |  | Shows at the health place. Two seeds. |
| Behavior, worn alone | Overkill, as today | 31.3 | 29.4 |  | 0.2 | 0.8 |  | Under the noise. Two seeds. |
| Behavior, worn alone | Primed, as today | 31.1 | 28.6 |  | 0.0 | 0.0 |  | Nothing. Two seeds. |
| Behavior, worn alone | Opportunist, as today | 31.1 | 28.6 |  | 0.0 | 0.0 |  | Nothing: it needs slows. Two seeds. |
| Pilot | Today's pilot | 31.9 | 29.9 | 27.7 | 0.1 | 0.0 | 0.0 | The same: with the Capacitor the gun holds its own fire. Without it the Charger's pilot and today's also fly it the same. |

## Today's builds of these two sets, on the same code

| Build | Balanced | Health | Armor |
| --- | --- | --- | --- |
| Last Call, the Fryer Oil build | 32.7 | 29.0 | 27.5 |
| Last Call, the Rad Syrup build | 31.6 | 28.4 | 27.6 |
| Glacier Works, the Napalm build | 34.6 | 32.1 | 28.3 |
| Glacier Works, the Thermite build | 33.6 | 31.2 | 28.2 |

## First numbers flown

- Flash: Hooch goes up at half the burn; the opener 60 units (and 200) after a pause of 1 s; the first second of a burst x2; what lands at once x2; the last quarter of the tank x3; Encore +100% for 1 s after a kill; the execute at 15% and 30% of health, elites excepted. Flashpoint, the exotics and the behaviors as they ship. Affixes: Potent, Sticky, Recycling.
- Charger: a full charge hits x5 (x9 with the Capacitor), fills in 4 s of held fire with mutants about, lasts 3 s of fire (6 s with Glacier Works 4); the tank refills twice as fast while fire is held; a kill gives 10% (and 30%) of a charge back. Exotics and behaviors as they ship. Affixes: Potent, Recycling, Bulging.
- Lanes are handling only: Bloom's close bonus and the Stoker's line are switched off in the lab kits.
- Last Call has no five-piece entry in the game's tables, so in the lab its payoff rides on the 4-piece.
- The Capacitor was flown on the shroud (in Fever Grip's place).

## Lab notes

- Engine support added, inert in shipped content: `scripts/run/flamethrower.gd` (charge, burst_mult, the Capacitor's gate, the opener, overfill, idle refill), `scripts/run/run.gd` (go_up, fresh_hit, exec, encore, flash_x, chg_bite, chg_kill), `scripts/run/lab_bot.gd` (the Charger's pilot). Test: `tests/arch_burst_test` (17 checks). Full suite: 139 of 141, the two failures (`display`, `v04`) being old and unrelated.
- Flights: `tools/balance/arch_burst.py` (flash2, flash3, charger2, charger3, round2), `arch_stacker.py` (trim), `arch_blanket.py` (trim).
- Caught and fixed: the execute dealt 1e12 damage, which the Overkill behavior carried on to everything nearby (the first Flash table read 43 at the balanced place). It now deals exactly what the mutant has left. The stage flash1 is not used.
- Not looked into: Primed, Cull and Spread fly exactly as no behavior in both kits; they may not apply on the line part, where the lab put them.
- The branch is not committed and not pushed.

## Open, asked in survey 8

- A1: the Flash's five rules. A2: Last Call's five-piece (Last Call or Encore). A3: its exotics (Kick and Rocket Line; a third to redraft). A4: its behaviors (Overkill lent; its own to redraft).
- B1: the Charger's six rules. B2: its exotics as today. B3: its behaviors (Pent-Up its own; the lent one to redraft).
- C1: the next family (recommended: Range, the Hunter and the Slow Burn).
- Both Burst kits are sized to the target once the choices are in.

