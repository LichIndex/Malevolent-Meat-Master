# Godot build v0.9.69: the open items

Balance and art are parked. This release works through everything else that was open, as answered in a survey (`survey/open0969`; the brief is `claude/design-brief-v0969-open-items.md` in the project). The measurements are in `tools/balance/open0969.py` (about 620 runs) and written up in `claude/reports-v0969-open-items.md`.

### The result screen

- **DAMAGE** now splits burning stacks by who placed them: gun stacks, set stacks, exotic stacks, reaction stacks, gear stacks, spread stacks. At most five channels are named; the rest is OTHER.
- **ON BOSSES**, a second line: what the bosses took, by the same channels.
- A channel and its number no longer part at the end of a line. I looked at the screen with a short, a long and the longest possible line (`dev/result_shot.tscn`); all fit.

### Crafting

**The Workbench crafts nothing above Mutated until your best threat is past 21**, the same line salvage has always had. Crafting had no line at all, so a high Workbench rolled Malevolent parts long before one could drop. It covers parts, set pieces and exotics, and the bench's odds page shows it. Refine's quality-up to Malevolent is **not** gated; that is a question for you.

### Three rules

- **Backfire** goes off when you let go of the trigger at 70% heat or hotter (once every 3 s), not on a lockout, and blasts 12 stacks (was 3). In the lab it is worth 0 to +3 where it cost 3.3.
- **Spreading**: with a boss on the field one of its two jumps always lands on the boss, however far away. On five finished builds it went from -0.1 to +1.5 on average (Hellmouth Napalm +6.2, Freezer Napalm +3.4, the other three -0.3 to -0.9; two seeds).
- **Cracked Open** is the chain reaction the survey chose: a break jumps to the weakest armor in reach and breaks it the same way, up to 4 in a row; a boss's armor loses 15% and stops it. The 30% crack of v0.9.68 is gone. **It still does not reach the other Thermite exotics**: 2, 4 and 8 links all landed within 0.4 of no chain at all on three kits (four seeds). Breaking armor in the crowd does not decide a run. One build wears it, Whole Hog Thermite (I said none did; that was wrong).

The other six mutations are unchanged. The survey asked for a boss clause on each; I stopped at the two the survey spelled out, because each of the rest is a design choice. Proposals are in the reports doc.

### The Showroom

- **New copy**: every set's pitch rewritten against the set as it is now (Meltdown's and Last Call's described rules they no longer have), and new taglines for the 20 exotics the ads use.
- Each ad says **how its damage lands in the lab** ("gun stacks 62%, reactions 38%") and **how to fire it**.
- Growing the pool to about 60 needs the build search, so it waits for balance.

### Cleanup

- **The test that always failed** (v0711) was wrong, not the game: it ordered a build that was retired into another, whose stills and blueprints the 8-Ball rightly goes for before it buys a pick.
- **`tools/run_tests.sh`** runs the suite four at a time with each test in its own user folder. That covers the tests that failed only side by side; one of them also timed real seconds and is now tolerant of a loaded machine. The whole suite passes: 108 ran, none failed.
- 239 lab result files from before v0.9.60 moved to `tools/balance/results/archive/`.
- This README keeps the last ten releases; the rest is in `HISTORY.md`.
- The lab's ledger and channel dial stay in the game's scripts, marked, with a test that they do nothing in a real fight.
- A stale comment said tempering was T4 only (it is T4 and T5).

### What the measurements said (nothing was changed for these)

- **The Saddle Tank** is on 26 of the 36 builds and is level for 19 of them (within 1.5 of a Rack). It costs a lot on five: both Oven Mitts builds (+14), Hellmouth Napalm (+5 on a Rack, +14 on a Carousel), Nutcracker Ion (+4), Deep Fryer Fryer (+4). The cause is one thing: **one mount means no fuel reactions at all**, and those five carry a second fuel that reacts well with the first. It is better than a Rack on two (Freezer Napalm, Hellmouth Hooch).
- **The Carousel at about 70** was that test's own boss rule (a cooked boss missing two bites in three). With the set as shipped it is 44. No bug.
- **The game before T5**, a plain kit with no set, keystone or exotic: the starter gun holds 6.4 and never kills the first boss (it comes at threat 5). T1 holds 9.7, T2 12.0, T3 12.3 to 13.2, T4 14.6 to 17.2, a perfect T4 17.5. The unlock lines are T2 at 6, T3 at 12, T4 at 16, T5 at 24. A plain T2 kit only just reaches T3's line, a plain T3 kit does not reach T4's from a cold start (it does from its usual head start), and nothing plain reaches 24: T5 needs a real build.
- **Three ways of firing** (as now, trigger down whenever heat allows, saving fuel and heat for bosses) held 32.1, 32.1 and 32.1 across all 36 builds; a hotter trigger held 31.8. The time spent firing barely moved (38 to 40%), so the knobs I had did not really change how much it fires: heat, fuel and targets decide that. The Shoggoth learns nothing new from this.
- **Automation** is one tab now (8-BALL: instructions, orders, loot filters, runs, the crew, workshop, kitchen, the Overseer, log). The truck call conditions show in two places (that tab and the fight's TRUCK CALL button) and are the same setting. I found nothing still split, reading the code; I have not played it.

## Where things are

- Survey: `survey/open0969`. Brief with statuses: `claude/design-brief-v0969-open-items.md`. Reports: `claude/reports-v0969-open-items.md`.
- Lab: `tools/balance/open0969.py` (saddle, ladder, pilots, design, report NAME).
- Result screen: `Enemy.tally`, `Enemy.tally_boss`, `BurnStacks.mixed`, `RunHUD.channel_text`; screenshots with `dev/result_shot.tscn`.
- Crafting: `GameState.craft_max_quality()`.
- Backfire: `Flamethrower._try_backfire` (BACKFIRE_HEAT 0.7, BACKFIRE_CD 3.0). Spreading: `RunEffects.spread`. Cracked Open: `RunExoticRules.shell_broke`, `_crack_open` (`x_crackstun_links` 4, `x_crackstun_boss` 0.15).
- Showroom: `tools/showroom/builds0969.json`; `make_ads.py` holds the pitches (BRAND), taglines (TAG) and how-to-fire lines (FIRE). Note: it rewrites `build_ads.gd` from `const ADS` down to `static func all()`, so helpers must sit after `all()`.
- Tests: `tools/run_tests.sh` (108 ran, 0 bad). New: `tests/v0969_test.gd` (19 checks).

## Waiting on you

1. Boss clauses for the other six mutations (proposals in the reports doc).
2. What happens to each of the 25 orphan mechanics.
3. Whether Refine's step up to Malevolent gets the same line as crafting.
4. A new direction for Cracked Open.
