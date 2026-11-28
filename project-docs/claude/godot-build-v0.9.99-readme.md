## What's new in v0.9.99 (a rail and cards)

The Flamethrower Status sheet, rebuilt from your answers to "The Flamethrower Status Sheet (before its
rework)" (every recommendation taken). Nothing about play changes.

### The layout (A1: a rail and cards)

- **The kit stays on the left**: the rig, the headline numbers and the seven parts.
- **Everything else is a card**, and the cards fill the rest of the window in as many columns as fit: two at
  1280 wide, three at 1920, four at 2560. A bigger window shows more columns, not bigger text. A small one
  scrolls the cards.
- A card for each thing an effect comes from (B3): the set with its ladder, the exotic, the keystone, the
  lanes, the behaviors, the affix totals; then FLOW & HEAT, one card a tank, the Emporium's lines and the
  armor.
- Looked at on real pictures at 1280, 1920 and 2560 wide (`dev/status_shot.tscn` makes them), not only by the
  layout test.

### What is in it

- **Five headline numbers (A2)**: PEAK DPS, HOLDS THREAT (the score, at the place you are set to go: it was
  nowhere on the sheet), RANGE, seconds TO THE HISS and seconds A TANK lasts.
- **An affix a line, with a bar for its roll (B2)**: green from 75%, which is what a build asks for. Hover
  says the number.
- **The Emporium's lines on their own card, a line each (B4).**
- **The same sheet in a run (B5)**, from the pause menu.

### One answer I could not build: ordinary case (B1)

- You chose names and numbers in capitals and sentences in ordinary case. **The game's font has no small
  letters**: it draws "kills explode" as KILLS EXPLODE at any size. The sheet's sentences are written in
  ordinary case in the code now, with a capital and a full stop, and still show as capitals.
- What does make them easier to read is in: each sentence sits under its name at the note size, in its own
  card, a column wide and no wider.
- Real ordinary case needs a second font for sentences (here, the guide and every tooltip would want it too).
  That is a look decision for you; say so and I will bring three candidates on the sheet's own text.

### Tests

- `tests/v0999_test` (23 checks): the columns at each width, the five numbers and the score among them, the
  parts with a bar an affix, every card by name and in a column, the Emporium's lines, opened twice, opened
  from a run's loadout. The layout audit passes at every size it checks. The suite's 136 tests pass.
- The deep unattended run passed: 25 runs, deepest threat 38, the slowest frame 784 ms, none of a second or
  more.

