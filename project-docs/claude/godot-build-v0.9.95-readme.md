## What's new in v0.9.95 (lighter panels)

The GUI work proposed after v0.9.94's measurements, as far as it could be done without rewriting the panels.
Nothing about play changes.

### What the measurements said, looked at again

- **A node costs its entry into the scene, not its making.** Making a button takes 0.01 ms; putting it on
  screen takes 0.12 to 0.2 ms (the theme, the text's shaping, the layout above it). Building a panel aside and
  attaching it in one go costs the same: every node still enters. So the only cheap redraw is one that puts
  nothing new on screen.
- **The 1,000-part stash of the measurement is a stress case.** Since v0.9.86 nothing drops a part, and a
  stash holds what you built: tens of parts. At 40 parts the 8-BALL tab's redraw was 85 to 110 ms, not 345,
  and half of that was nodes entering. Old saves do carry big stashes, so both are handled.

### A panel that shows the same thing stays

- **The 8-BALL tab and the Showroom are built off screen** and compared with what is on screen: every node's
  words, tooltip, colour, picture, whether it is disabled or pressed, each bar's length. If nothing differs and
  nothing has been committed in the game since, the new panel is thrown away and the one on screen stays, with
  the very same buttons: hover, tooltips, focus, a click in progress, a half-typed name, all untouched.
- That is what the hands' redraws mostly are: the counter sells, a cat is high-fived, the wallet moves, and the
  tab shows the same thing. Those now cost the working-out only and put nothing on screen.
- After any committed change the new panel always goes in, even if it reads the same (its buttons hold the new
  state). Each side is weighed by itself: a change to an order leaves the hands' column alone, and picking
  another ad leaves the list alone.
- This is not the full "update in place" of the proposal. A click that changes something still makes its panel
  again. True in-place updating means writing each panel twice (once to build, once to update), and is still
  a rework to talk through.

### Plans are kept between panels

- What a panel works out (each build's plan, its bill, what it lacks) was thrown away when the panel finished,
  and worked out again by the next one. It is now kept for up to four seconds, as long as nothing was committed
  and the wallet and the lists read the same. The 8-BALL tab, the Showroom and the Map share it.
- The hands' own planning never reads what a panel kept, so nothing the 8-Ball decides can come from it.
- The 8-BALL tab and the Map asked afresh where the 8-Ball goes next on every redraw (15 ms at 40 parts, 75 at
  1,000). They read the answer the FIGHT button already keeps.

### A long stash list holds only the rows in view

- From 150 parts, the Loadout's and Refine's lists hold a row for each part in view and a few each side, and
  an empty space as tall as the rest. Scrolling fills the window. Shorter lists are as they were.
- With 1,000 parts the Smokehouse held 37,686 nodes. It holds 2,227.

### Measured (`dev/ui_prof.tscn`; six builds on the list; one redraw, ms)

| Tab | 40 parts, after a change | 40 parts, nothing changed | 1,000 parts, after a change | 1,000 parts, nothing changed |
|---|---|---|---|---|
| 8-BALL | 84 (was about 100) | 16 | 354 (was 345) | 17 (was 345) |
| SHOWROOM | 41 (was 47) | 8 | 121 (was 110) | 15 (was 110) |
| MAP | 14 | 10 | 34 (was 73) | 10 (was 73) |
| LOADOUT | 13 | 14 | 40 (was 58) | 46 |
| REFINE | 2 | 2 | 46 (was 42) | 33 |

- **Not fixed: the 8-BALL tab after a change with a very large stash (354 ms).** That time is the planning
  itself, six builds each read against 1,000 parts, and the hands pay the same before a run. It is game logic,
  not GUI; speeding it up means indexing the stash for the planner, which touches what the 8-Ball decides and
  wants its own careful pass.

### Also

- `dev/balance_lab` had been broken since parts stopped dropping (it still counted a run's salvage). Fixed; the
  score's refit is flying on it and comes as the next release.

### Tests

- `tests/v0995_test` (35 checks): what makes two panels read alike or not; the old panel stays or the new one
  goes in; the 8-BALL tab and the Showroom keep their sides and their scroll through a redraw with nothing new;
  kept plans, and the hands' scope not seeing them; 400 parts in the Loadout and Refine lists, scrolled, clicked;
  sixty parts as before. The suite's 133 tests pass.
- The deep unattended run passed: 25 runs, deepest threat 38, the slowest frame 721 ms, none of a second or
  more; frames of 250 ms or more fell from 46 to 37.

