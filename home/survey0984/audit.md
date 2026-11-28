# Audit after v0.9.83: issues, discrepancies and open items

Written 2026-11-22. Nothing here is built. The questions it raises are in the survey artifact "Issues Survey" (database doc `survey/issues0984`); the answers get their own doc when they are in.

## What was looked at

- Logs: the three v0.9.81 sessions (20 to 22 Nov; 189 runs) and the v0.9.83 session (22 Nov 03:36 to 06:56; runs 196 to 217).
- Code: the drop path, the mutators, the hands (`plan_my_swap`, `raise_step`, `improve_kit`, `_my_build_from_save`), feasts, the start dial, the hitch logger.
- Two timing tests run in the engine, headless.
- The build notes and design briefs back to v0.9.67 for anything promised, parked or half-done.

## A. Freezes and loot bursts (v0.9.83 session)

| Finding | Evidence |
|---|---|
| Five elite kills dropped 2,500 to 3,000 parts each | Log seconds 05:41:27 (2,531), 05:43:12 (2,629), 05:57:14 (2,757), 06:12:53 (3,011), 06:17:32 (2,821) |
| Each sat behind a freeze of 34 to 61 seconds | Gap in the log before each: 57, 61, 61, 38, 34 s, with the run clock advancing about a second |
| Twelve moments made 16,491 of 28,137 dropped parts | Seconds with 150 or more LOOT lines |
| Run 204: 5,210 parts from 149 kills | Run summary |

**Cause 1: mutators stack by multiplying, without limit.** Past threat 21 (`EndgameDB.INFESTED_FROM`) a run adds one mutator per threat level (`run.gd` `_add_mutator`), picked from five, and a run that starts deep adds one for every level skipped. Elite Pack is `elite_mult = 3.0`, applied as `_elite_mult *= 3`. Elites are held to 40% of a wave (`ELITE_SHARE_MAX`); the rest becomes each elite's loot weight (`_elite_weight`), and `_drop_loot` drops `loot_mult - 1` extra parts. The 8-Ball now starts runs at threat 30 to 39 and reaches 38 to 47, so there are 9 to 26 mutators in play. This is older than the fire work; deeper runs since the v0.9.76 hold marks exposed it.

**Cause 2: the keep-or-scrap check is slow with orders and a full stash together.** Test: one elite with a loot weight of 500, timed in `_drop_loot`.

| Builds on the 8-Ball's list | Parts in the stash | Time a part |
|---|---|---|
| 0 | 7 | 0.33 ms |
| 0 | 1,000 | 0.30 ms |
| 6 | 7 | 0.73 ms |
| 6 | 1,000 | 54 ms (500 parts: 27 s) |

The log's own figure is about 23 ms a part (2,531 parts in 58 s).

**The hitch logger cannot see a long frame.** It reads the frame's `delta`, which the engine clamps: a 900 ms stall read as 149 ms in a test. Every "125 to 150 ms hitch" in every log so far was at least that long. The v0.9.81 9-hour session logged 523.

**The other mutators stack the same way.** Heat Wave `cool_mult = 0.7` (five: cooling at 17%). Swarm `count_mult = 1.5`, `health_mult = 0.7`. Armored Season `armor_growth = 0.06`. One elite had 5,461,695,164 hit points and another 958,520,990 while most in the run had 0.5 to 17 million.

**Economy.** Sprinkles went from 3,076,059 (03:59) to 22,603,860 (06:23).

## B. The hands and MY BUILD (v0.9.81)

Worked: the Can Opener Jelly Sieve build went from mixed T3 and T4 to all Malevolent T5 +10 between runs 117 and 180 (about 4.5 hours), on the same parts.

| Fault | Evidence | Where |
|---|---|---|
| MY BUILD: NONE is lost on restart | Set at 03:27:54; new session 03:36; "my build (ORDER: New Kitchen)" at 03:38:09 | `_my_build_from_save` runs on every load and takes a build from the list when none is marked |
| The kit changes during a run | 03:38:09, about 87 s into run 196, seven parts put on | `hands_dress()` is called when a cat is sent out (crew auto-send) |
| A weaker part is swapped in | 00:03:55 (21 Nov): T4 Mutated Hydrant Trunk to T1 Scavenged Pipette Line; peak DPS 1,613 to 450; unchanged for the last 40 runs of that session | `plan_my_swap`: a worn part that is not the build's is replaced by the build's piece whatever its level |
| Exotics are never raised in quality | Jelly Sieve Scavenged for 9 hours; raised by hand to Malevolent +10 in 7 s at 03:18 | `raise_step`: `and not is_exotic(it)` on the quality step |
| Nothing left to raise, and it keeps farming | Runs 180 to 194: "every piece is in: Sprinkles and materials to raise it" with 2 to 3.7 million Sprinkles | The order is not matched (the exotic's quality), and no step exists |
| Spare copies of finished pieces are re-forged | 02:19 Tuned Meltdown Housing; 02:28 Hazmat and Coolant Pump | CRAFT FOR THE ORDERS |

The player set MY BUILD: NONE twice, abandoned run 197 after 21 s and re-applied a saved loadout.

## C. The 8-Ball and its runs

- **Feast against saving.** `feast_cost`: 50 x (best threat, 1 to 30)^1.5 Sprinkles. At best threat 19 the bank fell about 3,900 between banking and the next run while a run brought about 3,700. The goal line read "Energy Sprinkles 6,896 of 7,000 ... the hands spend nothing meanwhile" and then 6,628, 5,910, 5,455, 5,027.
- **The start dial.** `run_start_threat` clamps to `start_dial_max(dest)`. At places with best threat 0, 0 and 7 the runs started at 0 and took 23m15s, 21m14s and 18m44s.
- **The sheet's estimate** ("holds about threat 21.6") sets a new kit's first start at a known place; the kit reaches 45.
- **"Better rolls" runs** still happen with no build marked. New Kitchen read "0 of 5" on five visits to the Food Court.
- **The hurt call** (open since v0.9.77): 3 deaths in 211 runs across these four sessions.

## D. Loot, the stash and materials

- v0.9.81 9-hour session: 9,493 drops; the loot filter scrapped 4,533; the stash-full rule scrapped 5,382 (123 times). v0.9.83 session: the stash-full rule scrapped 10,924.
- The game's note: "Past 500 the Smokehouse gets slower". The 8-Ball's limit was 1,000.
- Materials cap 4,950 (`mat_cap`, the Storage Shed at its top). Median haul a run in the v0.9.81 session: 2,800 Scrap, 9,268 Bits, 2,344 Chemicals.
- Smoker 680 cuts a load. Median raw cuts a run: 1,660 (v0.9.81 session), 18,010 (v0.9.83 session). Sauced meat: 149,547 (20 Nov 21:13) to 249,275 (22 Nov 06:23).

## E. Numbers that do not match the fight

- Sheet: peak DPS 12,693. Run 194's summary: killed 1,758,826 hp/s.
- Sheet: holds about threat 21.6 to 24.9. Runs ended at 38 to 47.
- The survey's score ("holds threat N", fitted to lab runs) is not built. The lab has not flown kits with a mutation on every slot, and nothing since v0.9.76 has been flown in the lab.

## F. The fire (v0.9.82, v0.9.83)

- Per-run average frame rate: median 143 (v0.9.81 session, 110 runs), 131.5 (v0.9.83 session, 22 runs). The later runs are deeper.
- Runs with a ten-second stretch under 60 fps: 0 of 110, then 5 of 22 (lowest 35). Four of the five had no loot burst.
- Not judged in motion. Frame cost on a real graphics card not measured. HALF AIR GRID narrows a wide flame (solid cover 35% to 25%).

## G. Left undone by earlier builds

- From the One Build survey: the score (section C) and drops (section E).
- v0.9.70: Bandolier Thermite weakest (25.0); Pent-Up, Backfire, Primed, Steady Aim, Culling and Deadeye worth nothing on finished builds; Cracked Open 1 to 1.5 short; the seven homed mechanics went to mutations only.
- Parked balance: the kit re-search, the pool of 60 (36 now), the Saddle Tank ads (five), the tier walls, stack tick multipliers, the audit of Spreading and gear stacks, Last Call Rad. Twelve mechanics kept and marked unused. Crew traits and Crew Training numbers are first guesses (v0.9.29).
- Open reports: the keystone-scrap report (not reproduced); whether an order could have gone for reputation sooner (v0.9.77 log); the nature of death (gameplay audit B5).
- Parked art: the rig, glows and the shield effect, per-boss icons, part icons, unused part drawings, a horizon landmark per map. In a bigger window the yard and map do not show more, and the sky above the backdrop is one flat colour.
- Guide: Elite Pack reads "three times as many elites"; it does not say mutators repeat.
- Log lines still print Shards and Mutagen (gone since v0.9.26).
- "Sauce ready" notes: 118 in the v0.9.83 session.
- The leaderboard endgame: nothing built toward it.

## Requested by the user for the next build

LOCK / UNLOCK ALL SHOWN on the Loadout tab.

## Not checked

- Why five runs dipped under 60 fps without a loot burst.
- Whether the meat pile can ever sell, and what it is worth.
- What makes the keep-or-scrap check slow line by line (only that it needs both orders and a full stash).
- Run 196 started at threat 0 at the Sewer Delta, where the truck's best is 40; not looked into.
