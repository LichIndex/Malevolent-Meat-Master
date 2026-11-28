# Play archetypes: survey 12 decisions, and the State family sized (after v0.9.99)

Lab only. Nothing here is released, committed or pushed. All numbers are working numbers for review.

Score: the threat level a finished kit holds until the pig dies, from threat 20, at the balanced place (Junk Bazaar), the health place (Sewer Delta) and the armor place (Rust Flats). Four seeds unless it says two. A difference under one level means nothing.

## Survey 12: what was chosen

| Question | Choice |
| --- | --- |
| A1 The Furnace's rules | Take the five as sized: Hot Fuel, stacks harder the hotter the gun, Pressure Cooker, Blowoff, Fever Grip |
| A2 The Furnace's exotic | Fly Hooch's exotics on it and trim around the best fit |
| B1 The Frenzy's streak | It leaks: the streak follows the pace of the kills, sized to sit at its cap about half the time |
| B2 Fryer Oil's rule | The streak makes the gun pour faster, and the added flow takes no fuel |
| B3 Deep Fryer's five-piece | Feeding Time: at a streak of 20, a volley may land double and make no heat |
| B4 Feeding Frenzy | As today, less the bonus up close |
| C1 Slow Cooker's five-piece | Keep it as it is in the game: any tank level |
| D1 The next family | Crowd: the Spreader and the Detonator |

## The Furnace with an exotic

Hooch's exotics on the sized kit (two seeds; the kit with none holds 35.0 and 33.5 on four):

| Exotic | Balanced | Health |
| --- | --- | --- |
| Redline: past half heat Hooch hits harder the hotter the gun | 36.6 | 33.4 |
| Rocket Line | 35.9 | 32.8 |
| Fireball | 35.5 | 32.7 |
| Flashbang | 35.2 | 32.1 |
| Door-Kicker | 34.1 | 31.8 |
| Kick (flown earlier) | +0.2 | +0.0 |

With Redline, four seeds: 36.4 / 34.8 / 29.7. About a level over the target, and not yet trimmed: lowering the 3-piece's heat line to +3% or +2%, or Fever Grip to +15% or +10% per 5% heat, changes nothing (35.8 to 36.7, all within the noise). The two are one sum, and past about +700% at full heat more of it adds nothing. The trim has to come from somewhere else (Redline's own size, or Blowoff).

## The Frenzy, sized

Fryer Oil, Deep Fryer, Feeding Frenzy as today less its close bonus, Tenderise, today's pilot.

| Kit | Balanced | Health | Armor | At its cap |
| --- | --- | --- | --- | --- |
| With Tenderise, cap +175% | 35.5 | 35.3 | 28.3 | 53% of the time |
| With Tenderise, cap +200% | 35.9 | 36.0 | 28.3 | 45% |
| With Tenderise, cap +250% | 36.1 | 36.2 | 28.5 | 29% |
| No exotic, cap +250% | 33.7 | 35.5 | 26.9 | 19% |

Working numbers: Fryer Oil `frenzy` 0.03 (a point of streak is 3% flow, up to +100%), `frenzy_free` 1.0, `streak_leak` 0.07 (the streak loses 7% of itself a second); Deep Fryer 3 `streak_x` 1.0 (kills count double); 4 `frenzy_cap` 1.75; five Feeding Time (at a streak of 20: x2, no heat); Feeding Frenzy `streak_per` 0.1 up to +250%, with its wide cone and -20% heat; Tenderise as today.

Each piece against the kit without it (balanced, health; no exotic, cap +250%): Fryer Oil's rule 6.3, 8.6; kills count double 4.3, 5.8; the cap 3.8, 5.4; Feeding Time 5.7, 7.0; Feeding Frenzy 4.9, 7.1.

Open: Deep Fryer's 2-piece. Nothing flown does anything: a kill puts fuel back, a kill vents heat, the streak holds longer, a streak floor of 10, and a floor of 20 (-0.4, 0.1 here; it did help kits that were failing to take off).

Streak settings flown on the way (two seeds, no exotic, Feeding Time with its heat part): 4% a point leaking 10%: 32.5, 34.7, at its cap 20%. 3% leaking 10%: 30.0, 26.7. 3% leaking 10% with a floor of 20: 30.8, 33.0. 4% leaking 15%: 26.1, 25.5, and 31.5, 30.2 with the floor. 5% leaking 15%: 30.0, 27.1. 3% leaking 7%: 33.9, 35.2, at its cap 32%.

## Lab notes

- Flights: `tools/balance/arch_state.py`, stages sixth to eighth. No engine change since survey 11's round; the suite stands at 141 of 143 (`display` and `v04` are the old failures).
- The branch `lab/archetypes` is not committed and not pushed.

## Next

- Trim the Furnace with Redline to the target. Find Deep Fryer a 2-piece.
- The Crowd family (Spreader, Detonator), flown first. Not started.
