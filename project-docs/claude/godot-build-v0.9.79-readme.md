# Malevolent Meat Master v0.9.79: not busy

Released 2026-11-19. Source: the user's report (a tooltip makes the 8-Ball count the player as busy) and the v0.9.78 logs (mmm_2026-11-17_16-33-46, mmm_2026-11-17_17-16-19, career_2026-11-19_17-12-42).

Your find (a tooltip on screen makes the 8-Ball wait), and two things from the v0.9.78 logs.

- **A tooltip no longer holds the 8-Ball.** Its countdown waits while you type or have a drop-down list open. The engine shows a tooltip as a pop-up too, and any pop-up counted: with the pointer resting on anything that has a tooltip (most of the hub), FIGHT read "8-BALL WAITS: YOU'RE BUSY" for as long as it stayed there. Typing, an open list and any other pop-up still hold it. Checked against a real engine tooltip under a display, not only a stand-in.
- **Armor comes out of THE HANDS KEEP.** v0.9.77's armor first waited until you had the price over THE HANDS KEEP, and that is 5,000 on a new truck. In the logs the pig flew 64 runs and 4h25m bare after a new truck, with 694 Sprinkles on hand an hour in and 3,179 at four hours; the poncho (180) was bought once it had 5,180, and the vest (420) 33 runs after that. That rule was my mistake. Now the 8-Ball buys the next armor as soon as you have its price, whatever the hands keep and whatever a list step is saving for.
- **A pig that keeps dying at the same place gets more careful runs each time.** After a death the Shoggoth leaves 1.5 levels under where the pig died for 2 runs, then tries again. In the logs a bare pig at the Sewer Delta died at threat 10 to 11, flew two careful runs, and died again: 14 deaths in runs 50 to 94, eight of them exactly two runs after the last. Now it is 2 careful runs, then 4, 8 and 16 each time it dies there again with that build, until an ordinary run comes home from as deep as it died.

### The v0.9.78 logs (42 minutes and 18 runs; then a new truck, 11h26m and 157 runs)

- No script errors in either.
- First session: 18 runs, none died.
- After the new truck: 135 out, 20 died, 2 abandoned. 19 of the 20 deaths came in the first 97 runs, with no armor or only the poncho; 1 in the 60 runs after.
- Runs lasted a median 3m55s; 3 of 157 were under 90 seconds. The wait between runs was a median 16 s and never over 49 s, so the tooltip hold does not show in these logs (the log does not record it).
- Hitches: 12 in the first session's 18 runs (frames of 130 to 150 ms mid-run, with a 345-part stash), 9 in the second's 157. Not chased down yet.
- Not tested in the lab: the doubled careful runs (tests only).
- Tests: `tests/v0979_test` (16 checks; 18 under a display).

## Still open

- A bare pig called home at 5 HP still dies in the 30 s the truck takes; armor sooner and longer careful spells make it rarer, the call itself is unchanged.
- Mid-run hitches of 130 to 150 ms with a large stash.
- The lab has not flown fully mutated builds.
