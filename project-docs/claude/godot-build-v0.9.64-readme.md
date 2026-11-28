# Malevolent Meat Master v0.9.64: the cone's outline, and the Shoggoth after the rework

Build notes (the README's section, as shipped). Lab: `tools/balance/pilot0964.py` (`main`: Showroom builds; `plain`: two-tank kits; `remote`: the Shoggoth as the game flies it), about 2,600 runs. Results in `tools/balance/results/pilot0964_*.csv` and `pilot_*_runs.csv`.

- **The cone's outline reaches where the cone does.** The dashed outline is drawn on the pig, and since v0.9.63 the pig is drawn at two thirds of the field's scale (to stay pixel for pixel), so the outline stopped at two thirds of the real range. It is drawn 1.5 times bigger now (`Flamethrower.FX`). The same fix for the plain particle flame and its glow (FIRE off). The live fire was already right.
- **The Shoggoth plays fuel reactions.** It used to swap tanks only when one ran dry or another was half again better, so reactions happened by accident. Now a tank counts for more by the share of the mutants in reach it would set a reaction off on, and it may swap for that every 2 s (`LabBot.react_bonus` 3, `react_cd` 2). Measured (`tools/balance/pilot0964.py`):

| Kits | Reactions a minute, before / after | Threat held |
|---|---|---|
| Plain two-tank kits, 7 fuel pairs, T3 and T4 | 15 / 43 | +0.28 (se 0.10) |
| The six Showroom builds with three tanks, T5 | 392 / 421 | +0.33 (se 0.11) |

  Swapping every second or every half second set off more reactions (up to 79 a minute) but held no more threat: a swap is 0.4 s of no fire. A blind rotation every second did no better either. So reactions as they are tuned are worth about a third of a threat level to the Shoggoth, and it now takes that.
- **The Shoggoth leaves a lost boss fight sooner** (`REMOTE_BOSS_MARGIN` 16 s, it was 4). Flown as the game flies it (AUTO truck, the shipped call conditions, the eight ladder kits from threat 0, six seeds): 35 of 48 runs ended on the boss call, and with 4 s of slack 9 of the 48 died, because mutants at the truck bite on the same clock before the boss gets there. With 16 s all 48 got home, at 10.1 threat for 10.9, bringing 30% more meat value a minute.

| Boss call slack | Runs home | Threat reached | Meat value home a minute |
|---|---|---|---|
| 4 s (v0.9.63) | 39 of 48 | 10.9 | 470 |
| 8 s | 44 of 48 | 10.5 | 547 |
| 12 s | 46 of 48 | 10.2 | 588 |
| 16 s (now) | 48 of 48 | 10.1 | 611 |
| boss call off | 24 of 48 | 11.9 | 332 |

- **Measured and left alone** (each within noise of no gain, 96 runs each): judging a mutant by its turn on the bite clock rather than its walk; weighting the next mutant to bite; firing on dying mutants with fuel to spare; a shorter panic distance; counting only live mutants as a panic; banking fuel for a boss; treating a boss in reach as a panic. The HP call at 3, 5 or 7 made no difference (the boss call decides most runs). AUTO's 2-level margin stays.
- The lab can fly the real Shoggoth now (`"remote": true` on a job: truck calls, AUTO threat, the call conditions) and records why it called.
- `tests/v0964_test.gd`: 14 checks.

### Notes

- Reactions are worth about a third of a threat level to the pilot whichever way it swaps. If they should matter more under the Shoggoth, that is a tuning question for the reactions (`Balance.REACT_POWER` 0.6), not for the pilot.
- The best ladder kit (Tier 4 Malevolent) got home least often from threat 0 with the old boss slack (1 of 6); all 6 with the new.
- The lab's pilot is the Shoggoth's, so future lab runs fly with reaction swaps too.
