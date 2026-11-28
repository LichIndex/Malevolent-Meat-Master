# Play archetypes: Kick settled, two kits sized again, the Ground family's first pass (after survey 14, v0.9.99)

Lab only. Nothing here is released, committed or pushed. All numbers are working numbers for review. Levels held at the balanced place (Junk Bazaar), the health place (Sewer Delta) and the armor place (Rust Flats). A difference under one level means nothing on four seeds, under a level and a half on two.

## Kick (chosen in chat)

Kick keeps its 36 stacks every 50 units. A mutant a kick has stunned is not stunned by one again for 2 seconds (`x_kick_rest` 2.0). This replaces survey 14's C1 pick of a floor between kicks; both were flown (see the survey 14 doc).

## The Flash and the Hunter, sized again with that Kick (four seeds)

| Kit | Balanced | Health | Armor |
| --- | --- | --- | --- |
| Flash, Flashpoint's bonus up close +120% | 35.3 | 33.0 | 28.7 |
| Flash, +180% | 36.0 | 34.4 | 28.5 |
| Flash, +80% (the old size) | 34.8 | 32.4 | |
| Hunter, Trophy +1% a head | 34.8 | 34.3 | 28.4 |
| Hunter, Trophy +1.5% a head | 36.3 | 35.2 | 28.4 |
| Hunter, Trophy +0.5% a head (the old size) | 34.4 | 33.0 | |

Working numbers: the Flash's `flash_close` goes from 0.8 to 1.2 (35.3, on the target). The Hunter's Trophy goes from +0.5% to +1.25% a head; that size sits between the two flown and has not been flown itself.

## The Spreader's keystone slot (two seeds, Plague on the igniter, sharing 35%)

| Carrier on | Balanced | Health |
| --- | --- | --- |
| The chassis | 34.9 | 36.7 |
| The nozzle | 34.8 | 36.5 |
| The filter | 34.7 | 36.7 |
| The pump | 33.6 | 35.5 |
| The shroud | 33.6 | 35.7 |
| The line | 33.0 | 34.9 |
| As a set line, no keystone part | 34.9 | 36.9 |

Carrier goes on the chassis, where it costs this kit nothing. The Spreader's size stands.

## The Ground family: first pass from today's pieces (two seeds, no keystone, no exotic)

Brawler: Oven Mitts on Lard.

| Kit | Balanced | Health |
| --- | --- | --- |
| Oven Mitts as today | 27.0 | 23.8 |
| A close bonus as its 2-piece: +150% within 280 px | 28.0 | 25.4 |
| +300% | 28.5 | 26.4 |
| +600% | 29.9 | 27.5 |
| Today's Oven Mitts builds | 36.2 to 38.1 | 32.5 to 33.3 |

In the +300% kit: Cooked 0.9, 0.6; Second Wind 0.8, 0.8; Hot Handle 0.8, 2.3. The gun fires 22% of the time and is short of fuel. A bigger close bonus alone does not make a Brawler: it needs fuel and an engine that grows.

Warden: Freezer on Napalm.

| Kit | Balanced | Health |
| --- | --- | --- |
| Freezer as today | 27.2 | 27.5 |
| Every line bigger: chill 12% a second up to 70%, a 3 s freeze every 4 s, Shatter at 100% within 200 px, breaks under 30% health | 33.5 | 36.0 |
| Today's Freezer builds | 32.8 to 35.2 | 32.8 to 37.4 |

Freezer's pieces as today: the chill 3.5, 4.9; the freeze 1.2, 2.1; Shatter 0.2, 1.6; the five-piece 0.7, 2.1. All four work, so the Warden mostly needs size and fuel (the gun fires a fifth of the time).

## Not done yet

- The Hunter flown at Trophy +1.25%.
- The Detonator's five-piece and exotic; Contagion's redraft.
- The Brawler's engine and fuel line; the Warden sized.

## Lab notes

- Flights: `tools/balance/arch_crowd.py`, stages ninth and ground1. No engine change since the survey 14 round; the suite stands at 141 of 143 (`display` and `v04` are the old failures).
- The branch `lab/archetypes` is not committed and not pushed.
