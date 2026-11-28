# Malevolent Meat Master v0.9.74: fixes from the logs

Released 2026-11-16. Branch `work/fixes0974`, tag branch `versions/v0.9.74`. Full suite: 113 tests ran, 0 bad lines.

## The log scan (v0.9.72, 2026-11-16, 09:21 to 16:06)

- No script errors, no crashes; 136 finished runs, every one extracted, the pig never lost HP.
- About 144 fps; seven single-frame hitches of 126 to 147 ms; lowest 10 s average 88 fps, at threat 45.
- Run 500 (Scrap Mountain, from threat 0) reached threat 45.7 in 22m49s with one hit taken, and left on an armor call set at 9.
- 39 of the first 41 runs left on AUTO at threat 11 to 12 (the sheet said the kit holds 17.5; v0.9.73 changed AUTO).
- 83 runs ended on "armor down (9 left)": the armor call was set to 9.

## What v0.9.74 changes

From a scan of a seven-hour v0.9.72 session's logs (136 runs, no script errors, every run home).

- **An order for Malevolent parts is no longer farmed where they cannot drop.** Salvage tops out at Mutated until a run passes threat 21. The 8-Ball ran such an order 41 times from threat 8 to 11, and 88 times in all at "0 of 5", because an order's runs never pause for want of luck. Now:
  - a run for such an order does not start the truck by threat before 25 (four levels into where the parts drop); ONLY WHEN HURT and AUTO's "while it is winning" are left as they are;
  - two runs in a row that end at threat 21 or under pause the goal, and it says why. A run that went deep and found nothing is still luck, and still never pauses it.
- **No more "One exotic at a time: ... went back to the stash" about a kit nobody wore.** The planner prices kits on paper, some with two exotics on them, and the rule that takes the second one off spoke up each time: 137 times in that session, once a run. On paper it is silent now; putting a second exotic on for real still takes the first off and says so.
- **"Sauce ready" once for pots that finish together**, and for one recipe at most once a minute, with the count ("Sauce ready: Haggler's Hash Rub (8 pots)"). It was one note a pot: 2,082 in the session.
- **The 8-Ball's log line carries the career's run number**, the one the RUN lines use. It showed the 8-Ball's own count, two behind.
- Tests: `tests/v0974_test` (18 checks).

## Not changed

- **The Test Kitchen build that reached threat 45 untouched** is left alone, as asked. For the record: Test Kitchen, the Reaction Chamber keystone, the Jelly Sieve, three fuels and a mutation on every part killed 1.9 quadrillion hp a second on a sheet that says 6,260.
- **The lab tests one mutation at a time; the game is played with one on every part.** The lab's ceilings (38.2 for the best build) are for kits nobody will fly at the top. Flying fully mutated builds is the next lab job.
- **"Keep all keystones scrapped some" (a player's report): not reproduced.** In the run he sent, 24 parts were scrapped and none is a keystone (23 lane parts and a T0 Rusty Bell). Every ready-made filter and MY FILTER keeps every keystone at every quality in a test. The one thing in the game that scraps a keystone without being asked part by part is the Loadout tab's SCRAP SHOWN, which has taken keystones since v0.9.12 whatever the filter says. His session's log counts one error that is not in the part he sent.

## Files

- `scripts/autoload/game_state.gd`: `order_drop_floor`, `_eb_deep`, `ORDER_DEEP_STAY`, the shallow-run pause in `_goal_after_run`; `_on_paper` in `_power_with` and `_one_exotic`; `_sauce_notes`; the 8-Ball's run line.
- `tests/v0974_test.gd`.
