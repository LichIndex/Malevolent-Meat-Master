## What's new in v0.9.96 (the score, flown again)

The last thing owed from the surveys: the score ("holds threat N") fitted again under today's rules, and every
Showroom build's lab figures flown again. No rule changes; two tables of numbers do.

### The score's refit

- **2,874 lab flights** of finished Showroom builds on six seeds, as in v0.9.86 and v0.9.87: bare, with each
  mutation, with seven, without the set, the keystone or the exotic, at lower gear, and flown by the Shoggoth.
  The fit in the game was v0.9.87's, from before bosses were evened out, the places levelled, the recipes and
  Oven Mitts changed.
- **How well it tells a finished kit:** off by 2.2 threat levels (it was 2.8). A build the lab has not flown,
  told from the others: 3.65 (3.68). A line of the sheet alone, with no fit: 3.1.
- **Where the Shoggoth is forced home:** 5.6 levels under where the pig dies (it was 6.4). This is the number
  the score shows past threat 18.
- **What moved most** (the lab's own readings, in threat levels):

| | was | now |
|---|---|---|
| Feeding Frenzy keystone | +0.2 | +2.2 |
| Double Distill keystone | +0.9 | +2.5 |
| Gatling Drum keystone | +3.7 | +2.3 |
| Test Kitchen, five pieces | +9.8 | +5.9 |
| Grease Monkey, five pieces | +5.3 | +2.0 |
| Bandolier, five pieces | +4.7 | +6.9 |
| FIXATED on one part | +1.0 | +1.6 |
| DREGS, VOLATILE, OPPORTUNIST, PENT UP, OVERKILL | +0.1 to +0.3 | +0.5 to +0.9 |

- The guide's tables of what each set, keystone, exotic and mutation is worth are these readings, so they
  changed with it.

### What the refit does to a career

The 8-Ball reads the score to choose where a run starts and when a place is too deep. Four careers flown ten
hours each, this release against v0.9.95, same seeds:

| career | tier 4 | tier 5 | best threat at hour 10 | deaths |
|---|---|---|---|---|
| Oven Mitts Greased Feed | 8.0 → 8.3 h | 9.5 → 10.1 h | 32 → 31 | 0 → 0 |
| Glacier Works Ferment, seed 1 | 8.8 → 8.9 h | - | 27 → 24 | 3 → 5 |
| Glacier Works Ferment, seed 2 | 8.7 → 8.6 h | 9.8 → 9.9 h | 31 → 29 | 8 → 5 |
| Glacier Works Ferment, seed 3 | 8.1 → 8.1 h | 9.3 → 9.4 h | 34 → 31 | 8 → 7 |

- The kit's steps land at the same hours and deaths are level (19 → 17). **Best threat at hour ten is one to
  three levels lower in all four.** That is a real, small effect of the new numbers, on four flights; it is
  flagged here and not tuned away. If you would rather not have it, the old fit is one file
  (`scripts/data/score_fit.gd` at v0.9.95).

### The Showroom's lab figures

- Every ad's "held to threat N in the lab" at T4 and at T5 is flown again, bare, on six seeds (it was two).
  T4 averages 29.1 (was 29.5), T5 33.2 (was 33.9).
- **Oven Mitts' figures were the stale ones**, from before a boss carrying COOKED missed one bite in five and
  not three: Greased Feed reads 29.1 and 33.7 (it said 32.5 and 41.2), Radiation Sickness 30.4 and 36.9 (31.6 and 41.1).
- The other builds' T5 figures moved by under three levels. Boiler Room Redline's T4 reads 28.5 (it said
  33.0).
- Each ad's "the exotic is worth +N" is from the same flights: the fully mutated kit with its exotic and
  without, six seeds.

### Tests

- `v070`, `v0972` and `v0986` hold the new figures (the ladder kits' holds, the ads' range and mean, the eight
  kits the score is checked against). The suite's 133 tests pass.
- The deep unattended run passed: 26 runs, deepest threat 38, the slowest frame 681 ms, none of a second or
  more.

