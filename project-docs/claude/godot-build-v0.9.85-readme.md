# Godot build v0.9.85: the meat pile

Released 2026-11-22. Branch `work/meat0985`, tag branch `versions/v0.9.85`. A fix found while writing `claude/reports-v0984-meat-pile-and-reputation.md`. Nothing about what meat is worth, what is smoked first or what sells changes.

## The fault

- `_apply_sauce` appended a new lot to `sauced_meat` for every batch of sauce (60 cuts or fewer). Lots were never merged. A long career's pile of 265,000 cuts was 5,217 lots, of which 32 differed in anything but size and freshness.
- `_fill_smoker` sorted every lot with `Market.unit_price` worked out twice for each comparison. It runs at the start of every run (`prepare_run`), every three minutes between runs, and once for every load while catching up after time away.

| With 265,000 sauced cuts | Before | v0.9.85 |
|---|---|---|
| Lots in the pile | 5,217 | 32 |
| One load of the smoker | 616 ms | 0.2 ms |
| The meat's share of saving the game | 53 ms | 1.3 ms |
| Catching up after two hours away | 19.4 s | 0.6 s |

## The fix (`game_state.gd`)

- `_sauced_add(lot)`: sauced cuts go onto the lot of the same meat if there is one (`_sauced_same`: cut, value, recipe, sauce strength, taste). Freshness becomes the cuts' average weighted by number, which keeps what the lot sells for.
- Used by `_apply_sauce`, `_fill_smoker` (the cuts held for a contract), `unload_smoker`, and `bank_run` (what a short run left uncooked).
- `_sauced_merged(lots)`: on load, after the price rescale. And in `_fill_smoker` when the pile has more than 200 lots.
- `_fill_smoker` prices each lot once, then sorts.
- The same 84 runs through the same kitchen: 56,440 cuts sold and 1,162,980 down the hatch both ways; the pile worth 42,793,874 against 42,793,854.

## The deep unattended run

- `dev/deep_soak.gd` now gives its truck a long career's kitchen: Kitchen 14, Smoker 16, Counter 16, Pantry 14, the chef, and `meat=260000` sauced cuts in lots of 60 (4,334 lots).
- v0.9.84 with this kitchen: **FAIL**, four frames of over a second in six game minutes (1.1 to 1.2 s, each a run coming home).
- v0.9.85: **OK**, 30 game minutes, 16 runs, deepest threat 42, slowest frame 541 ms (the hands before a run), 30 frames of 250 ms or more.
- Lesson for the soak: its truck must carry everything a long save carries. Parts and builds were there; the kitchen was not. Still not there: cats on trips, contracts, a long journal.

## Other

- Guide: "What the smoker gets through" (one load a run however long, one every three minutes between runs).
- New dev tool: `dev/meat_pile_probe.tscn` (the report's numbers).
- Tests: `tests/v0985_test` (21 checks). The suite: 124 ran, 0 bad lines.

## Still open

- The pile itself: in play it cannot sell (see the report, section 1.6, for five options). For the next survey.
- Five v0.9.83 runs with ten slow seconds and no loot burst: to be measured when the lab flies fully mutated kits at depth.
