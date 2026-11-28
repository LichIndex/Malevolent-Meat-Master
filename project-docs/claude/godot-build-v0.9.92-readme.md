# Malevolent Meat Master v0.9.92: finished, counted

The release notes, from the repository's README. The New Truck careers' table is here too.

## What's new in v0.9.92 (finished, counted)

The last two items of the Career Progression Survey: the New Truck careers (E5) and the Showroom's count (E3).

### The Showroom counts what you have finished (E3)

- **FINISHED N OF 36** heads the Showroom's list.
- A build you have finished carries a **star** in the list and a **stamp** on its ad: FINISHED, the best threat
  and the run.
- The count is kept across a New Truck, with the journal. Finishing a build again on a later truck shows the
  card again and counts once.
- The Berries for a first finish are not in: that number comes to you first, with the careers below.

### The New Truck careers (E5)

Two builds, three trucks each, sold three ways, nobody at the controls. After a sale the test player takes the
8-Ball and the Rust Flats along, then buys the cheapest Emporium line it can. Hours of play on each truck.

| sold | build | truck 1 | truck 2 | truck 3 | Berries | Berries an hour |
|---|---|---|---|---|---|---|
| at the first offer | Oven Mitts | 2.1 h, 5 | 3.8 h, 15 | 3.3 h, 14 | 34 in 9.1 h | 3.7 |
| at the first offer | Coilworks | 2.6 h, 12 | 2.3 h, 11 | 2.8 h, 16 | 39 in 7.6 h | 5.1 |
| at hour 8 | Oven Mitts | 8.0 h, 25 | 8.0 h, 26 | 8.0 h, 26 | 77 in 24 h | 3.2 |
| at hour 8 | Coilworks | 8.0 h, 20 | 8.0 h, 22 | 8.0 h, 25 | 67 in 24 h | 2.8 |
| when finished | Oven Mitts | 12.6 h, 31 | 11.3 h, 33 | 12.3 h, 34 | 98 in 36.2 h | 2.7 |
| when finished | Coilworks | 11.1 h, 26 | 9.9 h, 26 | 10.6 h, 25 | 77 in 31.6 h | 2.4 |

- **Selling at the first offer pays the most Berries an hour**, about one and a half times to twice what
  finishing a build pays. A finished build pays nothing of its own.
- **A later truck is not much quicker.** The second and third finish in 9.9 to 12.3 hours against 11.1 and
  12.6 for the first, with 8 to 33 Emporium lines bought. The first boss still dies at 0.6 to 1.0 hours.
- **Every truck works**: the build is ordered again, its five pieces are on at 0.7 to 1.4 hours, the exotic is
  worn on every truck kept eight hours or more, and nothing stopped. The first truck offered at threat 15 pays 5 Berries; a strong build passes 20 in
  the same push and takes the full offer (12).
- The Emporium's lines cost 824 Berries in all: about 160 to 340 hours at these rates.

### Not done

- Berries for a first finish, until the number has a yes.
- The score's refit and the Showroom's lab figures (Oven Mitts' are stale).
- One seed, two builds. The test player's Emporium choices are the cheapest line first; a person would pick.

### Under the hood

- `GameState.build_finished_ever` and `builds_finished` read the `finished_<ad>` milestones, which cross a New
  Truck.
- `dev/career_lab.tscn` takes `sell=first|h8|finish` and `trucks=`; `tools/careers/trucks.py` draws a career
  truck by truck.

### Tests

- `tests/v0992_test` (11 checks): a build finished is counted once, kept in the save and across a New Truck;
  the Showroom's count, the star on a row and the stamp on an ad. The suite's 130 tests pass.
- The deep unattended run passed: 25 runs, deepest threat 38, the slowest frame 655 ms, none of a second or
  more.

