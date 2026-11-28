## What's new in v0.9.94 (hands off my hands)

A bug pass on one thing: what you are doing in the Smokehouse is not interrupted by what the hands are doing
(a cat high-fived, the counter selling, the Overseer buying, the 8-Ball's hands at work).

### Why it happened

Every panel is drawn again from the game's state when the state changes: its buttons and fields are thrown
away and made anew. A busy Smokehouse changes every few seconds. v0.8.3 to v0.9.15 taught the panels to wait
while a drop-down list or a tooltip is open, and to redraw at most every few seconds for the hands' work. Three
holes were left.

### What is fixed

- **A click between press and release.** A panel drawn again while the mouse button was down freed the button
  under the pointer, and the release landed on a new one: the click was lost. The hands' redraws now wait while
  a mouse button is down. That covers a slider or a scroll bar being dragged too.
- **A field you are typing in.** A redraw emptied it and took the cursor: a loadout's name, a custom build's
  name, a program's name, a build code being pasted. The hands' redraws wait 2.5 s after your last key in one of
  the panel's fields, and when one lands the field comes back with its text and the cursor where it was.
- **SELL, half typed.** The New Truck sheet and the Emporium were drawn again at once on any change, with no
  wait at all. They follow the same rules now.
- **The 8-Ball's countdown** waited while you typed or had a list open. It waits while a mouse button is down
  as well, so a run does not start mid-click or mid-drag.
- A redraw your own click asks for still lands at once.

### The cat counter

The counter's buttons move and change by themselves, which is the same fault from the other side: the click
lands, on something you did not aim at.

- **The Cinder cat's three offers** take HIGH FIVE!'s place. Clicking HIGH FIVE! quickly through the line, the
  click after a Cinder cat reached the counter took whichever offer was under the pointer. An offer is not taken
  in the 0.45 s after the offers appear.
- **HIRE under a moving button.** When the offers go, or the golden visitor's button comes or goes, HIRE moves
  to where another button was. A click on HIRE in the 0.45 s after the buttons moved hires no one and says so.
- **The machine takes the cat you were about to hire.** HIRE hires the cat on the counter; if the High-Five
  Machine took it in that moment, HIRE would have hired the next one, another coat with another knack. The same
  0.45 s applies.
- HIGH FIVE! and the golden visitor's button always count.
- **The line's icons** were made again every tick, so a tooltip over a waiting cat vanished each second. They
  are made again only when the line changes.

### One more of the kind

- **DELETE, SURE?** on a saved loadout remembered a place in the list. The hands save and drop loadouts (an
  order's, a finished build's); if another loadout stood in that place at the second press, that one would have
  been deleted. SURE? now holds for the loadout it was pressed on.

### How the GUI is built, measured

`dev/ui_cost.tscn` (new) measures what drawing each tab again costs on a long career's state (1,000 parts in
the stash, six builds on the list). The Smokehouse holds 37,686 nodes.

| Tab | Nodes | One redraw | Made again |
|---|---|---|---|
| LOADOUT | 18,340 | 58 ms | 1% |
| REFINE | 18,163 | 42 ms | 0% |
| 8-BALL | 324 | 345 ms | 98% |
| SHOWROOM | 153 | 110 ms | 96% |
| MAP | 104 | 73 ms | 61% |
| CRAFT | 74 | 17 ms | 92% |
| PRODUCTION | 106 | 8 ms | 26% |
| CREW | 24 | 4 ms | 58% |

Nothing is changed by this release on that count; the numbers are for the question of whether to rebuild the
GUI another way.

### Tests

- `tests/v0994_test` (33 checks), with real mouse and key events: a held button survives the hands' redraw and
  the click counts; a redraw a click asked for does not wait; a typed field is kept through a redraw; a cat
  high-fived by the machine while a counter button is held; the offers and HIRE in the moment the buttons move;
  the 8-Ball's countdown under a held button; SELL half typed while the hands change something. The suite's 132
  tests pass.
- The deep unattended run passed: 26 runs, deepest threat 38, the slowest frame 731 ms, none of a second or
  more.

