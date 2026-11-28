## What's new in v0.9.98 (eight hours, and a build first)

The two calls left open by v0.9.97, as you made them.

### Time away is capped for the High-Five Machine

- **It works the first eight hours you are away, and no more.** The cats that come after wait in line for you.
  The line that greets you says how many it high-fived and what they paid, and that it stopped at eight hours
  when it did.
- The 39 hours of the logged session paid 32,870 high fives and ◆20.3 million. Capped, that is about a fifth.
- **Eight is my number, not yours**: you asked for a cap and did not name one. It is `Balance.AWAY_FIVE_HOURS`;
  say another and it is a one-line change.
- Not capped: the smoker, the stills and the crew, which you did not ask about.

### A truck's first run waits for a build

- The 8-Ball is on from the start of a New Truck and flew a run a minute in, before a build was chosen. With no
  run flown on a truck and no build of yours, its countdown now does not start, and the button reads **8-BALL
  WAITS FOR A BUILD (PRESS TO GO NOW)**.
- Choosing a build starts the countdown. Pressing the button sends the 8-Ball at once, build or not. After a
  truck's first run it never waits for this again.

### Tests

- `tests/v0998_test` (12 checks): four, eight and forty hours away (forty pay what eight do), the line that
  says so, the cats left in line, the machine while you play; the 8-Ball's countdown with no build, the
  button's words, a build chosen, a run flown. The suite's 135 tests pass.
- The deep unattended run passed: 25 runs, deepest threat 38, the slowest frame 779 ms, none of a second or
  more.

