## What's new in v0.9.97 (hands first)

From the v0.9.96 playtest logs (`claude/log-scan-v0996` in the project): nine hours and 121 runs on a custom
build, with no script errors, and two real problems.

### The 8-Ball's hands spend before the Overseer

- **What the log showed.** Runs 47 to 97 sat at threat 20 to 23. Each run banked ◆50,000 to ◆80,000; the
  Overseer, buying every four seconds, spent it down to THE HANDS KEEP a second after banking; the hands, at
  work every five seconds, came after it and found nothing over the floor. The Overseer spent ◆1,438,611 in
  three and a half hours while a ◆3,200 tier step for MY BUILD waited two.
- **The fix.** When a run is banked the hands take their turn first, then the Overseer starts its four
  seconds; and whenever both are due in the same moment the hands go first.
- **What it does not do.** THE HANDS KEEP is still a floor both leave alone, not money set aside for the
  hands. A step dearer than one run brings over the floor (a ◆100,000 temper) still waits until the Overseer
  has nothing left it wants. Saving for such a step stays off, as chosen in the Pace Numbers survey.

### The Overseer and the stills

- **Only MY BUILD's fuels while it is not finished.** The Overseer raised every still and tank, and ◆146,000
  of that stretch went on three fuels the build never loaded. It now spends on the stills of the fuels MY
  BUILD burns (levels, tanks, attachments, and building one). The others wait; it goes back to all of them
  when the build is finished, and works all of them when no build is yours.
- **It fits the fuel regen slots.** A still has two fuel regen slots and two tuning slots, and the Overseer
  only raised what you had fitted. It now fits a Drip Feeder into an empty fuel regen slot itself and raises
  it. The tuning slots are yours to choose: it raises what you fitted there and never fits one.

### Loading after a long time away

- **What the log showed.** After 39 hours away the High-Five Machine caught up 32,870 high fives, each one
  written to the log and the journal and signalled to the panels: 2 minutes 18 seconds with the window
  standing still.
- **The fix.** While time away is caught up the high fives are counted, and one line says how many and what
  they paid. Six hours away catch up in well under a second in the test.
- **Not changed:** what they pay. Those 39 hours paid ◆20.3 million, 3.4 times what the nine-hour career
  after it earned. There is no cap on time away; whether there should be one is yours to say.

### The status sheet, for now

- On a maximized window a long value in CORE STATS (the Emporium's lines, on one line) made that column as
  wide as its text and left EFFECTS & SETS a strip a word wide. The three columns now share the width and a
  long value wraps. The sheet's rework is a survey: "The Flamethrower Status Sheet (before its rework)".

### Small things from the same logs

- The career log counted a run you walked out of as "died"; it says "left". Its "parts kept" and "salvaged
  by the loot filter" columns (gone since v0.9.86) are the named materials a run banked.
- "tempered Tuned Smoulder Wick +1 +1" reads "+1"; "improved in place: Mutated Reaction Chamber +4 to
  Mutated" names the part without its new quality; "sales +-4,514,720" has one sign; a cat with no trait has
  no empty place in its line.
- Not changed: the 8-Ball flying a run a minute after a New Truck, before a build is chosen. It is on from
  the start by design; say if it should wait for a build.

### Careers, this release against v0.9.96 (twelve hours, same seeds, first trucks)

| career | tier 4 | tier 5 | best threat at hour 12 | deaths | Smokehouse upgrades | stills built |
|---|---|---|---|---|---|---|
| Oven Mitts Greased Feed | 8.5 → 8.0 h | 9.7 → 9.4 h | 33 → 33 | 0 → 0 | 150 → 150 | 4 → 2 |
| Glacier Works Ferment | 8.5 → 7.7 h | 10.2 → 9.0 h | 34 → 28 | 8 → 11 | 150 → 150 | 5 → 2 |

- Tier 4 comes half an hour to most of an hour sooner and tier 5 up to an hour sooner; the Smokehouse is as far
  along at hour twelve. The first boss, the five pieces, the keystone and the exotic land where they did.
- Glacier Works reached threat 28 by hour twelve, not 34, with three more deaths. One seed: the same build on
  three seeds ranged from 24 to 34 at hour ten in v0.9.96's flights, so this may be the seed, and it is flagged, not explained.
- These are first trucks. Your logged career was at Spicy Level 7 and its stall was longer than anything they
  show, so they understate what the change does there.

### Tests

- `tests/v0997_test` (18 checks): the hands before the Overseer and the turn after banking; the Overseer's
  list with and without a build of yours, the Drip Feeder in the regen slots and no tuning fitted; six hours
  away with no signal for each high five; the career log's columns. The suite's 134 tests pass.
- The deep unattended run passed: 26 runs, deepest threat 38, the slowest frame 712 ms, none of a second or
  more.

