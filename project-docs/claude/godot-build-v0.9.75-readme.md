# Malevolent Meat Master v0.9.75: more fixes from the logs

Released 2026-11-17. Branch `work/fixes0974`, tag branch `versions/v0.9.75`. Full suite: 114 tests ran, 0 bad lines.

From a 7h44m v0.9.74 session's logs (296 runs).

- **v0.9.74 broke the 8-Ball's log line, and this fixes it.** A comment added in the middle of that line hid two of its five arguments, so every 8-Ball run logged "String formatting error" (296 in the session) and the line itself came out as "run %d at %s: %s%s%s". Nothing else was affected: the runs went ahead. The comment is on its own line now.
- **The test runner counts engine errors.** The tests printed that error and passed. `tools/run_tests.sh` now treats a script error or a string formatting error printed during a test as a failure (checked against v0.9.74's file: it fails), and `tests/v0975_test` reads every script for a comment that starts inside a format line's arguments.
- **A dropped frame a minute, gone.** Once a minute the chef cat works out where to park the truck by pricing the pantry at every open place, lot by lot. With 87,000 sauced cuts in the pantry (a few thousand lots, going by the lab's timing) that took about 125 ms: 406 hitches in the session, about one a minute. Lots of one cut, taste and doneness now price together: the same answer, 14 ms for 3,000 lots where it took 170.
- Tests: `tests/v0975_test` (8 checks).

## Found in the same logs, not changed (they need a decision)

- **The 8-Ball starts runs too deep to survive.** It starts three levels under the best ever reached at a place (threat 32 to 62 for most of them). From a cold start there, the first mutant bites at 10 s, the Shoggoth calls the truck at about 21 s, and the run is over in a minute: 274 of the 296 runs lasted under 90 s, with a median of 16 kills and 2 parts of salvage. 53 runs (18%) died before the truck came, each losing 75% of its materials. The one run that started at threat 0 lasted 18m41s, killed 853 and brought 1,178 parts home.
- **The crowd call cannot save a pig that is bitten from the first seconds.** A full pig is 20 hearts, which is 30 s under steady biting, and the truck takes 30 s. Three hearts down is already too late there.
- No keystone was scrapped in this session: every keystone that dropped was kept.

## The session in numbers (v0.9.74, 2026-11-16 17:33 to 2026-11-17 01:17)

- 296 runs: 243 extracted, 53 died. Truck setting ONLY WHEN HURT; calls: the crowd 275, HP 11, a boss 10.
- 274 runs under 90 s; median run 51 s, 16 kills, 2 parts of salvage; 59 runs brought no salvage.
- Starts by threat: 32 to 34 (96 runs), 37 to 48 (89), 52 to 62 (96), lower (15).
- One error message, 296 times (the 8-Ball's log line). 406 hitches of 123 to 150 ms.
- "One exotic at a time" notes: 0 (137 in the v0.9.72 session). "Sauce ready" notes: 241 (2,082).

## Files

- `scripts/autoload/game_state.gd`: the 8-Ball's run line; `chef_park_pick` prices by kind.
- `tools/run_tests.sh`: engine errors are bad lines.
- `tests/v0975_test.gd`.
