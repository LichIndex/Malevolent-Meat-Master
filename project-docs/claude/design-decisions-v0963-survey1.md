# v0.9.63 rework: survey 1 answers (15 Nov 2026)

Companion to `design-brief-v0963-big-rework.md`. Survey artifact: "The Big Rework Survey" (db path `survey/rework0963`). 31 of 31 answered. Every pick was the recommended one except where noted.

## A. 1920 x 1080 as the native size

| # | Question | Answer |
|---|---|---|
| A1 | How the fight fills 1920 x 1080 | **Rebuild the field for 1920 x 1080.** Every distance re-laid; sprites stay pixel for pixel |
| A2 | Range and cone | **Range x1.5, cone angles unchanged** (451 becomes 677); every px-counting nozzle, cap and effect scales with it |
| A3 | Mutant speed | **x1.5**, so arrival times are what they were |
| A4 | Lane band | **The bottom third: 360 px** (matches the painted ground) |
| A5 | Smaller window | **Shrink the whole picture to fit** (the full field always shows) |
| A6 | Bigger screen | **Show more, as now** |
| A7 | HUD and Smokehouse UI | **Leave at 100%** (UI SIZE is the player's) |

## B. Wave density

| # | Question | Answer |
|---|---|---|
| B1 | The rule that gives time to react | **Mutants at the truck bite in turn**: they stay at the truck, one bite lands at a time, the pile is visible and burnable |
| B2 | Least time between hearts lost | **1.5 s** (a total lapse from 10 hearts takes 15 s) |
| B3 | How a wave arrives | **Clear waves with a lull** |
| B4 | How difficulty climbs | **Mostly tougher mutants**; the crowd levels off early |
| B5 | Most mutants alive at once | **About 20** |
| B6 | Most arriving together | **4** |
| B7 | Crowd multipliers (Flood, Two Fronts, horn, Infested, mutators) | **Keep them, held inside the caps; the horn wave stays big** |
| B8 | The new settings | **Five numbers**: waves a minute, mutants a wave (start and cap), toughness gained a threat level, seconds between bites |
| B9 | Bosses | **Share the one bite clock** |
| B10 | Putting income back | **Income a minute at each threat level** matches the old game (meat, drops, reputation), measured with the test bot on the same kits |
| B11 | Order | **Screen size first, then tune density on it** |

## C. The Shoggoth's truck call

- C1: "shield" = **the pig's armor hearts**.
- C2: **any one** condition that is on starts the truck.
- C3: the boss-fight early call stays, **as a fourth on/off**.
- C4: settings live **on the Shoggoth's panel in the fight and on the 8-BALL tab** (not per instruction).

## D. EQUIP BEST

- D1: the selector offers **most power, the 8-Ball's current order, a Showroom build I pick, best for the place I am about to fight, and a saved loadout** (all five; "saved loadout" was not a recommendation).
- D2: **one setting, shown in both places**; the 8-Ball's EQUIP BEST AFTER EACH RUN uses it too.

## E. The fight's text

- E1: feed: newest at the bottom, a line **fades after about 5 s**.
- E2: the feed holds **parts and crates dropped, and the Shoggoth's -1s**. (Not materials, ingredients or hearts.)
- E3: reaction line: **one at a time, newest replaces, with a count** if it repeats.
- E4: "the shield effect" = **the bubble around shielded mutants, on all of them**.

## F. The new parts sheets

- F1: **roof tanks stay as they are on the truck**; the new frames and upright tanks are for the Loadout tab's pictures and icons.
- F2 (typed): the four canisters lying down **"are the shrouds"** (barrel shrouds).
- F3: **show the new parts as drawn** (steel and rust), no lane tint.
- F4: **Claude matches drawings to parts and shows a picture.**

## G

- G1 (typed): the cut-off fire sentence: **"You read that right"** (fire and smoke stop at the old 1280 x 720 edge on a bigger screen).

## What this changes in work already done

- Item 3's feed was built carrying materials, ingredients and Chemicals too. E2 says only parts, crates and the Shoggoth's -1s: materials and ingredients must come out of the feed (they are counted in the window's own rows).

## Plan

1. Field: 1920 x 1080 base layout; lanes 360 px; pig, truck, spawn line, ranges and speeds x1.5; fire sim sized to the field; smaller windows shrink to fit.
2. Density: bite-in-turn (1.5 s, shared with bosses), waves with lulls, cap 20 alive and 4 a pack, five settings; then measure old against new with the test bot.
3. Survey 2: the measured tables (hold level, hearts lost, income a minute) before income is re-fitted.
4. Income re-fit, small items (truck call, EQUIP BEST selector, parts art), full test, one release.
