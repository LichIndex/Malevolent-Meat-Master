# Godot build v0.9.84: the issues survey

Released 2026-11-22. Branch `work/fixes0984`, tag branch `versions/v0.9.84`. Everything chosen in the issues survey (`claude/design-decisions-v0984-issues-survey.md`, after `claude/audit-v0983-issues.md`), as one release tested together.

Two of the fixes are **stopgaps**: six parts a kill (A2) and one copy of each piece (D1). The next design work is materials-only drops with crafting, and nothing more is built on part drops or the loot filter until that is settled.

## The freeze (survey A1 to A3)

**Cause, from the v0.9.83 logs.**

- Past threat 21 (`EndgameDB.INFESTED_FROM`) every level adds a mutator; a deep start adds one for every level skipped. There are five kinds, so the same one lands many times.
- Elite Pack's `elite_mult 3.0` was multiplied in each time: 3, 9, 27, 81.
- A wave holds elites up to 40% (`ELITE_SHARE_MAX`); the rest becomes each elite's loot weight (`e.loot_mult`). One elite came to stand for thousands.
- Every dropped part made `GameState._order_keep()` stale, because its key held `next_uid`. With six builds and 1,000 parts that was 54 ms a part. One elite dropped 3,011 parts: a minute's stand-still.
- The run log read it as a short hitch, because the engine clamps a frame's delta at about 150 ms.

**Fixes.**

| Fix | Where | Numbers |
|---|---|---|
| Elite Pack adds: 3, 5, 7, 9 | `run.gd` `_add_mutator`: `_elite_mult += elite_mult - 1` | The other four mutators still multiply (A4 left blank) |
| Six parts a kill | `run.gd` `_drop_loot` | `Balance.KILL_PARTS_MAX 6` |
| The rest as scrap | `salvage_over` (sample parts, each with `stands`), `over_parts`; scrapped in `bank_run` by `_scrap_gains(it, src, times)` | `KILL_OVER_SAMPLES 8` |
| A frame's drop work | `_drop_queue`, `_drain_drops(budget)` from `_process`; `_flush_drops()` at `_finish` | `FRAME_DROP_WORK 6`, `FINISH_DROP_WORK 240` |
| Keep list once a run | `_order_keep()` key is `run|n|stash|orders` while `in_run`; `_keep_bulk_begin/_keep_add/_keep_bulk_end` while a haul is banked | `keep_builds` counts the rebuilds |
| Freezes by the wall clock | `run_log.gd` `frame_ms(delta, now_usec)`, `FREEZE_MS 1000` | FREEZE lines; count and seconds in the run's summary |

- The kill's own part drops at once. Its other five parts and eight samples wait in `_drop_queue` and are made six a frame. A lab run (`sim`) makes them at once.
- At the end of a run what still waits is made, up to 240; past that the parts left are counted onto the samples' `stands`, so none is lost.
- In bulk mode an equal-rank newcomer does not displace an older copy (a full rebuild breaks ties by the higher uid). One of the equal copies is kept either way.

**Measured** (headless, this machine): an elite standing for 2,500 with four builds and 300 parts: the kill 2.5 ms, its other parts and samples 2.8 ms over three frames.

## The hands before and after a run (found by the deep run)

With six builds and 1,000 parts the hands took about 1.5 s before every run (`eightball_start`) and 1.1 to 1.4 s after it (`bank_run`), each one frame. Profile of one plan (`_plan_for_ad`, about 73 ms):

| Part | Cost | Cause |
|---|---|---|
| `_ad_rank` | 43 ms | Every wearable part ranked twice a slot; `_musts_lacking` run twice inside each |
| `_wearable` | 16 ms | The stash walked 15 times a plan |
| `find_item` | 7 ms | 250 look-ups a plan, each a walk through the stash |
| `_power_with` | 8 ms | The kit's power worked out for a single top-ranked part |

And the plans were drawn two or three times over: `goals_tick`, then `list_plan`, then `eightball_reason()` for the run's log line; any `_commit` empties the memo between them.

**Changes** (`game_state.gd`):

- `find_item`: a uid-to-position index, checked against the stash on every look-up (a miss or a stale hit falls back to the walk).
- `_wearable`: cached per slot inside a memo scope (`_wearable_now` does the walk); a copy is handed out.
- `_ad_rank`: the MUSTs looked through once (part_meets' sum inline).
- `_plan_for_ad`: each part ranked once; only parts on the build's lane when there are any; power worked out only to split a tie. `_plan_set_swaps`: the best piece by one pass (it sorted them all).
- `plan_for_ad` memoized (key: ad, equipped, tanks, owner, stash size) and opens its own scope; `list_plan` and `bank_run` open one scope each; `eightball_start` holds one for the whole of the hands.
- The run's log line uses the plan in hand (`why_run`), not `eightball_reason()`.

**After:** one plan about 11 ms; `eightball_start` 115 to 140 ms (was 953 to 1,525); `bank_run` about 200 ms. The frame as a whole is 0.3 to 0.55 s with the run scene's start-up or the result screen in it.

**Not done:** the run scene's own start-up is about 250 ms headless (the backdrop's first load 87 ms, the fire 55 ms, `hud.setup` 90 ms). It was there before; not looked into.

## The deep unattended run (survey H4)

- `tools/release/deep_soak.sh [minutes=30 scale=8 start=35 stash=1000 builds=6 run=8]` runs `dev/deep_soak.tscn`. Exit 0 only on `SOAK OK` and no script error.
- The 8-Ball picks each run, its hands work between runs, the Shoggoth drives. Every run starts at `start` with a mutator for each level skipped. The pig cannot die; `Balance.TUNE_TOUGH = 0.00001`.
- It fails on any frame of a second or more by the wall clock, the hands before a run and the banking included. It names the slowest frame.
- With `tools/dev/prof_wrap.py <functions>` applied to `game_state.gd` (undo with `prof_unwrap.py`), it prints the costliest functions for every frame of 250 ms or more.

| Build | Run | Result |
|---|---|---|
| v0.9.83 (`b8c407b`) | 4 game minutes, 3 runs | **FAIL**: 7 frames of a second or more; 9.2 s banking 99 parts; 6.9 s in the field; hands 1.7 to 2.5 s |
| v0.9.84 | 30 game minutes, 16 runs, deepest threat 45 | **OK**: none; slowest 550 ms (a run coming home with 14 parts); 30 frames of 250 ms or more; 392 parts dropped, 300 over a kill's limit |

**What it does not measure:** drawing (headless: no fire cost), the fight, a real graphics chip, the player's machine.

## The 8-Ball and MY BUILD (survey B1 to B5)

- **B2, the swap rule.** `plan_my_swap(ad, may_raise)`: a piece below `part_level(cur)` goes on only if `match_plan(pick, level)` reaches and the hands can afford it; it returns `raise: [[uid, level]]`. `hands_dress` raises first (the piece is snapshotted for UNDO), then puts on.
- **B3, ask first.** `my_build_would_change(ad_id)`; the GoalWear button (`automation_tab.gd`) and the Showroom's MY BUILD button (`showroom_tab.gd`) arm on the first click and list the parts.
- **B1.** `wear_set`, `wear_none` in the 8-Ball's save (MY BUILD: NONE kept; only a save from before v0.9.81 is given a build). `hands_dress` and `improve_kit` return early while `in_run`. `raise_step` gives exotics the quality step. `my_build_status() -> {done, next, lacks, why}`. `eightball_craft_plan` step 1b re-forges only the best off-lane set piece a slot.
- **B4.** `_my_build_done_check()` tells MY BUILD IS FINISHED once (`done_told`); `goal_done` never drops MY BUILD while the hands are on.
- **B5.** No change: with no build marked, each build in turn.

## The 8-Ball's runs (survey C1 to C3)

- **C1, the feast.** `feast_held()`: skipped while the 8-Ball is on and `saving_for > 0`, or when its cost is over `last_run_earned` (saved; set from the run's `sold`).
- **C2, a place no build has flown.** `eb_new_place_start(dest)`: `EB_NEW_PLACE_UNDER 10` under `eb_elsewhere(lo, dest)`, used when it is above the dial-clamped start (a first visit: the dial's top is 0). `run_start_held` gives the reason. An instruction's own start stands.
- **C3, rolls.** `_wants_step` is never `farm: true`. `buy_for_build(ad)` buys what a build that is not MY BUILD asks of its own parts (`_build_step`), with CRAFT FOR THE ORDERS on, after `temper_for_order`.
- **C4.** The hurt call: no change.

## The stash (survey D1, H2)

- **D1.** `release_order_locks()` with SCRAP WHAT NO ORDER WANTS off: a freed part a build on the list still names is scrapped if `mass_scrap_ok`, not in a loadout, and the 8-Ball's loot filter says scrap. The UPGRADES filter keeps T5 parts and parts that beat what you wear, so those are let go and left.
- **H2.** `set_locked_many(uids, on)`; LOCK SHOWN (n) and UNLOCK SHOWN (m) in their own row under SCRAP SHOWN (`loadout_tab.gd`). A lock an order holds is skipped both ways.

## The fire (survey F3)

`FAR_LIGHT` 0.6 to 0.9. New `shaders/fire/fire_glow_smooth.gdshader` (a 5 x 5 blur of the light, `_glow2_vp`, `_glow_tex()`), for the grain. Judged on stills only.

## Small things (survey G1)

- Guide: mutators repeat past threat 21; Elite Pack adds. Elite Pack's own description.
- `debug_log.gd`, `career_log.gd`: Shards and Mutagen out of the money lines.
- `SAUCE_NOTE_EVERY` 60 to 900 s.
- `run_log.frame_ms` divides the engine's delta by `Engine.time_scale` (only the dev tools change it).

## Tests

- New: `tests/v0984_test` (134 checks). The suite: 123 ran, 0 bad lines.
- Changed for the new rules: `v0947_test` (the rolls step is not farmed), `v0974_test`, `v0975_test` (the run line's source), `v0981_test`, `v082_test`.
- The test runner counts a failing test by its "N failed" line; a FAIL line that does not start the line (v0947 prints two spaces first) is not shown by name.

## Not in this build

- **Not changed:** the other four mutators' stacking (A4), Sprinkles at depth (A5), the hurt call (C4).
- **Settled later, in the drops work:** materials at the cap (D2).
- **Reports owed:** the meat pile (D3); whether an order could have gone for reputation sooner (G2).
- **Not explained from the logs:** five v0.9.83 runs with ten seconds under 60 fps and no loot burst; run 196 starting at threat 0 at a place with best 40.

## Order of work from here

1. The two reports (D3, G2).
2. The score: lab flights of fully mutated kits, then "holds threat N".
3. The loot acquisition overhaul: a design brief on materials-only drops with crafting (what makes a map worth going to included), a detailed survey, then the build.
4. Balance: the ten items of G3.
5. The fire: radiance cascades (F8).
6. Later: the leaderboard endgame. Art stays parked.
