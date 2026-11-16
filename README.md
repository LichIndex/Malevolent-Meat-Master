# Malevolent Meat Master: v0.9.72 (five pieces; v0.9.71 the damage meter; v0.9.70 four decisions; v0.9.69 the open items; v0.9.68 the mutation audit; v0.9.67 the under performers; v0.9.66 the five channels; v0.9.65 the damage audit; v0.9.64 the Shoggoth plays reactions; v0.9.63 the big rework: a 1080 field, waves in five settings, bites in turn; fuel icons, the clear-out, show more, a stash you can search, behaviors on exotics, scrap steel and copper, new icons and frames, the 8-BALL tab, cat high fives from scratch, the cats redrawn, the 8-Ball's instructions, orders that ask for rolls, the loot filter as rules, the mutants recast, new mutants, everything on screen, bug fixes, any screen size, a quicker Rust Flats, a rebuilt flamethrower, a smoker that keeps going, locks and a loot filter, clearer part lists, fire that fills the cone, sets in any slot, heat to manage, the cat crew, a debug log, career logs, Shoggoth Remote Control, the guide, LIVE ULTRA fire, a chef cat, VSync and a frame limit, Craft and Refine tabs, the Magic 8-Ball, a BALANCE menu, exotic parts, the Showroom, save slots, orders for the 8-Ball, equip best, order queues, the Overseer, sixteen places and twelve new factions, an economy ledger, crew orders and crafting for the order, contracts, tempering and feasts, a smoother Smokehouse, one AUTOMATION tab with goal lists, a flamethrower rebuilt to the layout sheet, a performance pass, the MEAT truck, custom orders, the balance pass, sixty Showroom ads, layout fixes, mutations, mixed sets and LOCK ALL, map bosses, fuel reactions, dropdowns that stay open, new automation goals, fewer moving parts, everything on screen, itemization, the economy defaults, a list for every cat, contracts every five minutes, the balance check, favor re-rolls, the bug sweep, the audit's housekeeping, one button a job, the hands, tidied, the flame, the first hour, a new truck, the small hud, the bug hunt, the parts, the fight, the meat, the yard, the climb, the cats, the sweep, the second sweep, the fifth tier, the flare-up, the itemization build, the hands, punched up, and eight sets outside the styles)

The sixth build of the pig-with-a-flamethrower extraction game. It is v0.5 (live fire) with a full balance pass and an FPS counter. v0.6.1 is v0.6 with one map change, v0.6.2 is v0.6.1 after a bug pass, v0.6.3 is v0.6.2 with screen-size options, v0.6.4 is v0.6.3 with a quicker Rust Flats climb, v0.6.5 is v0.6.4 with the flamethrower's look rebuilt, v0.6.6 is v0.6.5 with a smoker that also smokes between runs, v0.6.7 is v0.6.6 with part locks, stash filters, mass scrapping and a loot filter, v0.6.8 is v0.6.7 with part lists that show whole names and colour parts by tier, v0.6.9 is v0.6.8 with live fire that fills wide cones, v0.6.10 is v0.6.9 with sets that roll in any slot, heat you have to manage, a cat for every resource and a Tab fix, v0.7.0 is v0.6.10 with the cat crew, v0.7.1 is v0.7.0 with a debug log, v0.7.2 is v0.7.1 with career logs and a stronger loot filter, v0.7.3 is v0.7.2 with Shoggoth Remote Control (the pig can play itself), v0.7.4 is v0.7.3 with the guide (the wiki, in the game and on the download page), v0.7.5 is v0.7.4 with LIVE ULTRA fire, a chef cat and a shorter result screen, v0.7.6 is v0.7.5 with VSync and a frame limit in Settings, v0.7.7 is v0.7.6 with Craft and Refine tabs, the Magic 8-Ball, reputation from fighting, a market glut, fewer but tougher mutants, a START THREAT dial and a BALANCE menu, v0.7.8 is v0.7.7 with sets, affixes and mutations on every fuel and 168 exotic parts, v0.7.9 is v0.7.8 with the SHOWROOM, a tab of tongue-in-cheek flamethrower ads that are really the lab's tested builds, v0.7.10 is v0.7.9 with three save slots, v0.7.11 is v0.7.10 with orders: a Showroom ad handed to the Magic 8-Ball, which then farms for that build, v0.7.12 is v0.7.11 with EQUIP BEST, orders that lock and put on their loot, a queue of orders, and the Overseer, v0.8.0 is v0.7.12 with sixteen places in four themes, twelve new factions and an economy ledger in the career log, v0.8.1 is v0.8.0 with orders for the cat crew and an 8-Ball that crafts what its order lacks, v0.8.2 is v0.8.1 with faction contracts, tempering, feasts, a second band of building levels and one order list for you and the crew, v0.8.3 is v0.8.2 with a smoother Smokehouse and an 8-Ball that lets go of obsolete parts, v0.8.4 is v0.8.3 with one AUTOMATION tab and goal lists for the 8-Ball and the crew, v0.8.5 is v0.8.4 with the flamethrower rebuilt to the layout sheet, v0.8.6 is v0.8.5 with a smoother Smokehouse at hundreds of parts and a smarter 8-Ball, v0.8.7 is v0.8.6 with the MEAT truck: the pig fights from its roof, and the pig, his arms, the tanks and the gun have a new look, v0.8.8 is v0.8.7 with custom orders and order loadouts, and v0.8.9 is v0.8.8 with the balance pass's adopted changes. **BALANCE_REPORT.md** has every number behind it; **BALANCE_LAB.md** the method.

## What's new in v0.9.72 (five pieces)

**Orders count a set's fifth piece**
- A custom order's **SET PIECES** list stopped at 4. An ad asks for five pieces (the five-piece bonus), so a custom order made from an ad showed no count at all, and picking one could only take it down to 4. The list is now 2, 3, 4 and 5, the 5 says what the five-piece bonus does, and a second set's list goes as far (the two together still never ask for more pieces than the keystone leaves slots).
- **EQUIP BEST** with no order would not drop a set below the bonus it had reached, but it counted bonuses only up to four, so it could trade a fifth piece away for a little power. It now holds five.
- The words that said "up to 4" (the 8-Ball's CRAFT FOR THE ORDERS line, the guide, a tooltip) say what the game does: up to the count the order asks for, 5 for an ad.

**The Showroom, flown again**
- All 36 builds were flown again on the game as it stands: T5 and T4, and at T5 without the exotic, without the keystone, without the set and without the affixes. Three seeds each (601 to 603; it was two), 648 runs, none stuck (`tools/balance/ads0972.py`, `tools/showroom/builds0972.json`, `tools/balance/results/ads0972_fly_runs.csv`).
- Every ad's T4 and T5 lab figure, its exotic's gain and its channels are from these runs.
- T5: mean 32.1, from 26.2 to 36.7 (it was 32.0, 25.0 to 37.0). T4: mean 27.4, from 21.8 to 33.3.
- Nothing in the balance changed since v0.9.70, so most figures moved by 0.3 or less; the third seed is what moved the rest. The builds that moved half a level or more:

| build | was | now | change |
|---|---|---|---|
| oven_mitts_lard | 30.7 | 32.6 | +1.9 |
| potluck_hooch | 28.4 | 29.7 | +1.3 |
| bandolier_thermite | 25.0 | 26.2 | +1.2 |
| slow_cooker_lard | 33.2 | 34.0 | +0.8 |
| freezer_ion | 35.9 | 36.5 | +0.6 |
| nutcracker_ion | 29.4 | 30.0 | +0.6 |
| oven_mitts_rad | 28.8 | 29.3 | +0.5 |
| potluck_fryer | 30.8 | 30.3 | -0.5 |
| deep_fryer_fryer | 34.9 | 34.2 | -0.7 |

- What a part of a finished build is worth, on average, in threat levels held (it was last measured in v0.9.42): the set 6.1, the keystone 4.1, the affixes 4.0, the exotic 3.6.
- Bandolier Thermite is still the weakest ad (26.2). On Oven Mitts Rad the keystone costs the build 2.6 levels: it holds more with a plain part in that slot.
- Tests: `tests/v0972_test` (13 checks).

## What's new in v0.9.71 (the damage meter)

The damage readout is a meter now, the kind a raid has, not a line of text (survey dps0971).

**In the fight**
- A meter sits under the loot readout for the whole fight. One bar for each damage channel, the biggest on top: the top five, and the rest as OTHER. Each channel keeps one colour everywhere.
- A bar's length is that channel's share of the whole fight. The number beside it, and the big figure at the top, are damage a second over the last 5 s.
- The thin white line in each bar is that channel's share of what bosses took, so one look says whether the build that clears the field is also the one hurting the boss.
- **N** flips between all damage and what bosses took. **V** flips between channels and fuels (which tank's fuel did the damage). **M** hides the meter and shows it, and the game remembers. The wave line moves down to sit under the meter.
- The meter is the same when the Shoggoth flies.

**At the end**
- The result screen shows two meters side by side: the whole run, with total damage and the run's average damage a second, and what bosses took. The DAMAGE and ON BOSSES text lines are gone.
- The career log keeps each run's meter: a "damage by run" block under the runs table.

**Under it**
- Damage is now tallied by fuel as well as by channel (`Enemy.tally_fuel`, `Enemy.tally_fuel_boss`). Damage no fuel dealt counts as OTHER.
- `DpsMeter` (`scripts/ui/dps_meter.gd`) only draws; the numbers are the tally the result screen already used.
- Tests: `tests/v0971_test` (25 checks).

## What's new in v0.9.70 (four decisions)

The four things v0.9.69 left waiting, as answered in a survey (`survey/four0970`; brief `claude/design-brief-v0970-four-decisions.md`), and a long night in the lab: about 5,200 runs in `tools/balance/night0970.py`, six seeds for what shipped. The lab also found a way two Showroom builds could bring the game to a crawl, which is fixed.

### A fight that crawled (found, fixed)

**Bandolier Thermite and Potluck Hooch could slow a fight to a crawl** past threat 26, in half the seeds I flew: fights the lab finishes in five seconds ran for over two minutes and had to be cut off. Both have carried Napalm with a second fuel since v0.9.67, and the reactions that copy stacks (Inferno, Spatter) copied a share of a mutant's Napalm onto its neighbours, copies included. Copies of copies grew without end: one mutant carried 273,000 stacks.

- **A stack a reaction or a set has copied is not copied again** (Spatter, Inferno, the Isotope arc; Potluck already worked this way).
- **Stacks that land close together are kept as one lot** (same placer, within 0.1 s), so a long fight no longer tracks tens of thousands of them.
- The slowest of 1,768 fights now takes 21.5 ms of machine time for a second of fight (no drawing); before, 295, and 18 fights were cut off. The ten test builds average 5.2 (5.4 in v0.9.69).

It moves two ads: Freezer Napalm reads 34.8 (was 36.9), and Bandolier Thermite reads 25.0 on the Showroom's two seeds (was 29.4) and 28.2 on four others. Its v0.9.67 fix had leaned on the runaway. **It is the weakest ad again.**

### Mutations: a boss clause each, and seven new ones

| Mutation | New | Threat gained, six seeds, ten builds |
|---|---|---|
| Chilling | a chilled elite or boss bites 20% slower (after a bite that lands) | +0.9 |
| Spreading | (v0.9.69) one jump always lands on the boss | +0.5 on all 36 builds; five gain 1 or more, none loses 1 |
| Toxic | a second cloud forms on the boss; clouds burn 4 stacks (was 2) | +0.4 |
| Marked | a true multiplier, x1.4 (was +25% added to the pile) | +0.4 |
| Overkill | carries, doubled, to the toughest burning mutant within 300 px | +0.35 |
| Volatile | an elite or boss in the blast also loses 0.5% of its own health | +0.2 |
| Pent-Up | with a boss on the field the charge lasts 90 units (was 30) | 0.0 |
| Backfire | (v0.9.69) | +0.05 |
| Fixated | untouched, for scale | +1.1 |
| **Dregs** (new) | the last quarter of a tank hits +80% | +0.6 |
| **Opportunist** (new) | stacks hit +30% on slowed mutants | +0.15 |
| **Anvil** (new) | at full Fixated focus every 10th unit lands 4 stacks | +0.5 on top of Fixated |
| **Primed** (new) | the first 25 units from a full tank hit +60% | 0.0 |
| **Steady Aim** (new) | after 2 s without firing the next unit lands 12 stacks | 0.0 |
| **Culling** (new) | a burning mutant under 10% health dies at once | -0.1 |
| **Deadeye** (new) | the first unit to hit an elite or boss each second lands 4 more stacks | -0.2 |

**The target was about +1, what Fixated is worth. Only Chilling comes close.** The clauses turned five mutations from nothing or a loss into a small gain, and none of them costs a build a point. A second round with every number turned up (four seeds) moved almost none of them, so I shipped the versions that helped a little (Toxic, Marked, Overkill, Dregs, Culling) and left the rest. With bosses off the same mutations are worth more (Fixated +3.8, Deadeye, Dregs and Chilling +1.4), and on T3 and T4 kits less (Chilling +0.8, nothing else over +0.4). The best build with any one mutation holds 38.2, inside the 40 you allowed.

Chilling's first version made Oven Mitts Lard hold 55: slowing every one of a boss's turns stacked with that set's misses. It now slows only after a bite that lands.

### The mechanics nothing gave

- **Seven found a home** as the mutations above (Shatter is Culling, Primer is Primed, Steady aim, Slowed bonus is Opportunist, Deadeye, Anvil, Dregs).
- **Four are deleted**, code and all: Blood Line, the Backdraft Ring, Afterburner, Blood burns hotter.
- **Thirteen are kept and listed as unused** (`EffectMechanics.UNUSED`), with a test that they still work and that nothing gives them.
- None went onto an exotic besides Cracked Open's own change; that part of the answer is not done.

### Cracked Open

A mutant whose armor Thermite breaks is **cracked open for good: it takes 200% more from everything, as a true multiplier**. A boss is cracked open as soon as Thermite has its armor under half. The chain stays (4 links), and each link now shows a spark and the word CRACKED.

On the three kits (six seeds) it holds **30.1 against 28.0 with no exotic**. Forge Blast holds 30.3, Lance 31.0, Tempered 31.6. So it is a real exotic now, level with one of the others and 1 to 1.5 short of the best two. That is not the "level with the others" you asked for; four versions were flown (a boss opened by a jump, at half armor, from the first touch; every mutant at half armor) and none did better without becoming a plain damage bonus.

### Crafting and Refine

- **The Workbench has six more levels, 9 to 14.** Malevolent chance when crafting: 8.5% at level 8 as before, then 14, 22, 32, 44, 58 and **75% at level 14**. The rest shifts from Tuned to Mutated on the way. They cost what second-band levels cost elsewhere (Sprinkles and Scrap, steeply).
- **Refine's step up to Malevolent has the same line as crafting**: your best threat must be past 21, and the panel says so. Parts that are already Malevolent stay so.

### Checks run

- Six seeds for everything that shipped; the whole suite (109 tests) passes.
- Saves made by v0.9.67, v0.9.68 and v0.9.69 load and play a fight; their Malevolent parts and mutations are intact.
- Two unattended careers of 300 runs with the 8-Ball choosing every run and every hand working: no errors.
- Screenshots of the Workbench's bench page and Refine looked at. The "not yet" note on Refine is covered by a test, not seen on a screen.
- All 36 ads flown again; the Showroom's figures are from this build.

## What's new in v0.9.69 (the open items)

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

## What's new in v0.9.68 (the mutation audit)

Two fixes left over from v0.9.67, then the audit of Spreading and the stacks gear places (`tools/balance/mut0968.py`, 280 runs; the tables are in `tools/balance/results/mut0968_report.md`).

### Last Call Rad

It was the lowest of the 36 finished builds. It now wears the **Flashpoint** keystone (was the Gatling Drum) and the **Half-Life Altar** exotic (was Critical Mass, which added nothing). Four seeds: 26.5 to **29.3**. On the Showroom's two seeds it holds 29.7, so no finished build is under 28.5 any more. Its haul bonus is untouched.

### Cracked Open: changed, not fixed

Armor Thermite breaks now also **cracks 30% of the armor off everything within 160 px** (half that on a boss). In the lab that is worth +0.2 to +0.9 threat on the three kits that wore it, which is inside the spread between seeds. Nothing else moved it either: a longer or stronger +200%, the bonus kept on bosses for good, more bite on armor under half, a wider or longer stun (about 200 runs, `fix0967.py` round5 and round6; only the last round's table was kept). Two things the lab did show:

- **Its +200% is added to the build's other bonuses, not multiplied.** A finished build already carries a large pile of bonuses there, so the exotic's is a small slice of it.
- **It pays after the armor is gone**, and on Hot Plate's and Bandolier's home maps armor is about nine tenths of the damage dealt.

It needs a new rule, not new numbers. That is a design choice for a survey.

### The mutation audit

Ten finished builds, each flown with one mutation on one part, against the same build without it (two seeds, bosses on):

| Mutation | Threat gained (mean of ten) | Builds moved a point or more | Share of the build's damage it becomes |
|---|---|---|---|
| Fixated | **+1.1** | 3 (Hellmouth Napalm +3.2, Grease Napalm +3.5) | (a multiplier) |
| Chilling | +0.3 | 2 | (a slow) |
| Spreading | -0.1 | 2 | 7.8% |
| Toxic | -0.1 | 0 | 0.8% |
| Volatile | -0.1 | 1 | 5.8% |
| Pent-Up | -0.2 | 1 | (a multiplier) |
| Marked | -0.2 | 2 | (a multiplier) |
| Overkill | -0.4 | 2 | 2.7% |
| Backfire, as the pilot played it | **-3.3** | 4 (Freezer Napalm -15.9) | none |
| Backfire, pilot cooling as usual | 0.0 | 0 | none |

1. **Eight of the nine mutations are worth nothing on a finished build.** Only Fixated pays, and mostly on builds that hold one fuel on the trigger.
2. **Spreading, Volatile and Overkill do move damage** (8%, 6% and 3% of everything dealt) **and it buys no threat.** They land on the crowd, and the crowd is not what ends a run: the boss is. This is the same finding as the channel lab from the other side.
3. **Turning them up does not help.** Toxic and Volatile at five times their strength: -0.2 and +0.2. Spreading at five times copies a dead mutant's whole burn onto two more; the stacks multiply and 12 of 20 runs ground to a halt, so that one is not a number, it is a warning.
4. **Backfire was costing 3.3 threat levels because of how it was flown.** The pilot (the Shoggoth's too) rode the heat into the lockout to set the blast off, and the lockout is worth far more than three stacks. **Fixed: it now cools as usual with Backfire worn**, which makes Backfire worth exactly nothing instead of a loss.
5. **Gear stacks: one build of ten has any.** Tesla Ion's ARC places 44% of its damage as chained stacks. Freezer Napalm deals 44% as blasts. The other eight have no gear stacks at all.

### What is open

- Cracked Open needs a redesign.
- The mutations need a decision: make them matter against bosses, make them matter earlier (they may be worth more on unfinished builds; the audit only flew finished ones), or leave them as flavour.
- Still open from before: multipliers for stack ticks, the Saddle Tank holding single-tank builds back, about 25 orphan mechanics, unused parts drawings, part icons.

## What's new in v0.9.67 (the under performers)

The channel lab named eleven finished builds that fall behind. A survey picked which to fix and how (`survey/fixes0967`: the three stuck at the first boss, the four Lancers, the three others under 29; land them in the middle, aim at bosses, leave the top alone, one release). Every change was sized in the lab first (`tools/balance/fix0967.py`, about 560 runs; tables in `tools/balance/results/fix0967_*_runs.csv`).

### Before and after

Finished (T5) builds, bosses on, flown to the pig's death from threat 16, four seeds:

| Build | Before | After | What changed |
|---|---|---|---|
| Bandolier Thermite | 23.9 | 29.6 | carries Napalm and Hooch (was Hooch and Ion); exotic Spray (was Cracked Open) |
| Oven Mitts Lard | 25.9 | 31.4 | the set (below) |
| Oven Mitts Rad | 27.1 | 29.0 | the set (below) |
| Potluck Hooch | 27.4 | 31.3 | carries Napalm and Thermite (was Lard and Thermite); exotic Rocket Vent (was Redline) |
| Meltdown Ion | 27.9 | 31.7 | the set; exotic Pulse |
| Hot Plate Thermite | 28.4 | 31.2 | exotic Lance (was Cracked Open) |
| Tesla Hooch | 28.6 | 31.9 | the set; exotic Kick |
| Meltdown Hooch | 29.2 | 30.8 | the set |
| Tesla Ion | 29.3 | 31.8 | the set |
| Glacier Thermite | 29.7 | 31.6 | exotic Tempered (was Cracked Open) |

The ten averaged 27.7 and now average 31.0. Across all 36 builds (two seeds) the lowest but one is 28.5, the mean 32.0 and the top still 37.0; no build above the middle was touched.

### The three sets

- **Oven Mitts, COOKED.** It cancelled about 98% of bites, which made the build immortal with bosses off and useless against a boss. Now it cancels **at most one mutant every 3 s**, and **a boss carrying 30 stacks misses three bites in five**. With bosses off the builds now die at threat 32 to 40 (they reached the lab's cap of 100).
- **Meltdown, three pieces.** Besides +25% from every fuel, **every stack the gun lands on an elite or a boss hits twice as hard**. Raising the +25% did nothing in the lab (it is pooled with the build's other conditional bonuses and capped), so the bonus went on the gun's own stacks.
- **Tesla, ARC.** **A link with no mutant to jump to arcs back onto the mutant that was hit, at half strength.** A boss alone at the truck used to waste all six links. On a Flashpoint gun the arc back lands at once, like its volleys.

### The result screen

A **DAMAGE** line says how the run's damage landed: `STACKS 62%   FLASHPOINT 21%   BLASTS 9% ...`, largest first (stacks, Flashpoint, blasts, reactions, exotic, set, gear, overkill).

### The Showroom

Its lab figures were from before the v0.9.63 waves. All 36 builds were flown again at T4 and T5 and without their exotic (start at threat 16, was 20), so the threat held and the exotic's worth on every ad are current.

### What the lab said no to, and what is left

- **A second tank for Oven Mitts Lard** (the survey's pick) was not added: with it the build holds 40 to 50, and 67 on a Carousel. The Saddle Tank is what holds both Oven Mitts builds back; the set change alone lands Lard at 31.4.
- **The arc back does nothing for Tesla Hooch** by itself (28.6 either way); its gain is the Kick exotic.
- **Cracked Open** (Thermite, filter) was the exotic of three of the ten and was the weakest Thermite exotic, or tied for it, in each. The builds moved off it; the exotic itself is unchanged and still weak.
- **Last Call Rad** was measured, not fixed. Flown by the Shoggoth to an extraction at threat 22 it brings home 16 to 19% more meat value than the other two Rad builds (17,500 against 14,600 and 15,100), and it holds 26.0, the lowest of the 36. Last Call Fryer brings home 5% more than Potluck Fryer and 27% less than Deep Fryer Fryer.
- **Not done:** the audit of Spreading and gear stacks, and multipliers for stack ticks (the survey said later).

## What's new in v0.9.66 (the five channels)

The audit said damage lands down a few channels. This lab opens them up (`tools/balance/dmg0966.py`, about 330 runs; every table is in `tools/balance/results/dmg0966_report.md`). The 36 finished Showroom builds, with bosses (as played) and without, two seeds. Lab runs now record:

- **the channel** each point of damage landed down: burning stacks, Flashpoint, blasts, the exotic's own damage, reactions, and two that the first audit missed because they set a pool directly: a **set's own** damage and a **part's own** (executes, a share of a shell);
- for burning stacks, **who placed the stacks**: the gun, gear (vents, bursts, pools, chains), Spreading, the set, the exotic, or a reaction;
- **what the multipliers make** of a stack's tick or a Flashpoint volley;
- **which pool** it came off (shield, armor, health), **what bosses took**, and **what was wasted** past a mutant's death;
- **the dial**: each channel a build uses, doubled, and what that is worth in threat.

### What the channel lab found

1. **Threat held follows bosses killed, almost exactly** (correlation 0.85). The twelve builds that hold 33 or more kill 2.3 of the 3.3 bosses they meet. The eleven that hold under 29 kill 1.2 of 1.9. The three weakest (Bandolier Thermite and both Oven Mitts) kill none: they die to the first boss they meet. Bosses take only 7% of a build's damage, and decide the run.
2. **Doubling a channel is worth about one and a half threat levels**: Flashpoint +1.8, stacks +1.4, reactions +1.2, with a spread of 1 to 2 either way. It is worth far more to a build stuck under a boss: Bandolier Thermite's stacks doubled is +5.3 and Oven Mitts Rad's +9.7, because that is what gets them past it.
3. **Stacks are almost all the gun's.** Of the 24 builds that burn with stacks, 16 place over 95% of them with the gun. Sets place a real share only for Potluck (48 to 56%) and Hot Plate (7 to 14%); a reaction (Spatter) places 44% for Moonshine Run Lard; gear places 8% for Tesla Ion. **No finished build gets stacks from Spreading**, and gear's vents, bursts, pools and chains are nearly absent.
4. **Stacks and Flashpoint scale in opposite ways.** Every Flashpoint build has a x3.0 to x4.8 multiplier on each volley. Fourteen of the 24 stack builds have no multiplier on a tick to speak of (x1.00 to x1.04); nine have x1.09 to x2.4, and Oven Mitts Rad x4.15 (Rad Syrup's aging is x1.5 of that). A stack build's damage comes from how many stacks it places and what each is worth, set before it lands; a Flashpoint build's comes from multipliers at the moment it lands.
5. **The hidden channels are big where they exist.** Hot Plate Napalm deals 88% of its damage as its exotic's own (the first audit showed it as all stacks), and it is the one build that spends most of its damage on bosses: 55%. Nutcracker's set does 60% of Nutcracker Thermite's damage and 26% of Nutcracker Ion's. Thermal shock makes reactions 38% of Bandolier Napalm's damage and 50% of Bandolier Thermite's.
6. **Builds spend their damage on very different pools.** Eight builds put over 85% into armor (both Boiler Rooms, both Nutcrackers, both Bandoliers, Hot Plate Thermite, Oven Mitts Rad). The Teslas, Meltdowns and Freezers put about half into shields. Flashpoint builds put about half into health.
7. **How well a fuel suits what it hits varies more than ten times over.** For each point of raw damage, Tesla Ion takes 3.2 off pools and Oven Mitts Lard 0.28 (lard into armor). Yet this does not predict threat held (correlation -0.06): the Lancers have the best match (2.0 on average) and hold the least (29.3).
8. **Waste is a blast and Flashpoint thing.** Raw damage landing past a mutant's death: 23% for Freezer Ion, 24% for Hellmouth Hooch, about 10% for Flashpoint builds, 4% for stack builds.

### The weaker builds, as the channels show them

| Build | Threat | Bosses killed / met | What the channels say |
|---|---|---|---|
| Bandolier Thermite | 22.9 | 0 / 1 | Half stacks, half reactions, 88% into armor. Spends 21% of its damage on the one boss and loses. Stacks doubled: +5.3. |
| Oven Mitts Rad | 24.8 | 0 / 1 | All gun stacks with the biggest tick multiplier (x4.15); 91% into armor. Stacks doubled: +9.7. |
| Oven Mitts Lard | 25.0 | 0 / 1 | All gun stacks, no multiplier, 78% into armor at 0.28 a point: the worst fuel match there is. Stacks doubled: -0.2. |
| Last Call Rad | 26.0 | 1.5 / 2 | Reactions 54%, stacks 37%, exotic 9%. Each doubled is about +1.2. |
| Meltdown Ion, Tesla Ion | 27.5, 28.3 | 1.5 / 2 | Gun stacks into shields with a good fuel match (2.8, 3.2). Stacks doubled: +3.2 each, the most of any build not stuck at its first boss. |
| Potluck Hooch | 28.1 | 2 / 2 | Reactions 55%; half its stacks are the set's. |
| Hot Plate Thermite | 28.5 | 2 / 2 | All stacks, 94% into armor, a x1.04 tick. |
| Tesla Hooch, Meltdown Hooch, Glacier Thermite | 28.7 to 28.8 | 1.5 / 2.5 | Flashpoint. Doubled: +2.1, +3.1, +4.2. |

Four of these eleven are Lancers (of six Lancers in all).

### The channel lab: every build (sorted by threat held with bosses)

"Off pools per raw" is damage taken off pools for each point of raw damage. "A channel doubled" is threat gained with bosses on.

| Build | Threat held | Bosses killed / met | Damage lands as | Stacks placed by | Multipliers | Shield / armor / health | Off pools per raw | A channel doubled |
|---|---|---|---|---|---|---|---|---|
| deep_fryer_lard | 37.0 | 3.0 / 4.0 | flashpoint 100% |  | volley x3.85 | 2 / 47 / 51 | 1.32 | flashpoint +1.9 |
| freezer_napalm | 36.9 | 2.5 / 3.5 | stacks 54%, blasts 44% | gun only | tick x1.00 | 48 / 22 / 30 | 1.52 | stacks +0.1, blasts -0.9 |
| deep_fryer_fryer | 35.5 | 2.5 / 3.5 | stacks 100% | gun only | tick x1.00 | 3 / 30 / 67 | 0.52 | stacks +0.7 |
| freezer_ion | 35.4 | 2.5 / 3.5 | blasts 59%, stacks 40% | exotic 6% | tick x1.00 | 56 / 17 / 27 | 2.15 | stacks +0.9, blasts +0.7 |
| potluck_fryer | 35.4 | 2.0 / 3.0 | stacks 100% | set 56%, reaction 11% | tick x1.00 | 2 / 37 / 60 | 1.12 | stacks -1.1 |
| hellmouth_hooch | 35.0 | 3.0 / 3.5 | exotic's own 55%, stacks 45% | gun only | tick x1.00 | 11 / 74 / 16 | 0.83 | stacks -0.5, exotic's own +0.2 |
| test_kitchen_fryer | 34.1 | 2.0 / 3.0 | reactions 91%, stacks 9% | gun only | tick x1.00 | 8 / 77 / 16 | 1.18 | stacks +0.1, reactions +0.2 |
| whole_hog_napalm | 33.8 | 2.5 / 3.0 | flashpoint 100% |  | volley x3.75 | 4 / 33 / 63 | 1.11 | flashpoint +2.6 |
| bandolier_napalm | 33.4 | 2.0 / 3.0 | stacks 62%, reactions 38% | gun only | tick x1.00 | 3 / 94 / 3 | 1.20 | stacks +0.2 |
| moonshine_run_lard | 33.4 | 2.0 / 3.0 | stacks 52%, reactions 48% | reaction 44% | tick x1.30 | 20 / 56 / 24 | 1.09 | stacks +0.1, reactions -0.0 |
| hot_plate_napalm | 33.3 | 2.0 / 3.0 | exotic's own 88%, stacks 12% | set 14% | tick x1.09 | 0 / 0 / 100 | 1.01 | stacks -0.1 |
| slow_cooker_lard | 33.2 | 2.0 / 3.0 | flashpoint 100% |  | volley x4.29 | 4 / 24 / 73 | 0.56 | flashpoint +2.3 |
| glacier_napalm | 32.7 | 2.5 / 3.0 | flashpoint 100% |  | volley x3.55 | 2 / 32 / 66 | 1.22 | flashpoint +1.3 |
| nutcracker_thermite | 32.7 | 2.0 / 3.0 | set's own 60%, flashpoint 40% |  | volley x3.04 | 0 / 99 / 1 | 1.52 | flashpoint +0.3 |
| slow_cooker_thermite | 32.6 | 2.0 / 3.0 | flashpoint 100% |  | volley x3.72 | 3 / 29 / 68 | 0.88 | flashpoint +2.1 |
| grease_napalm | 32.5 | 2.0 / 3.0 | flashpoint 100% |  | volley x3.77 | 15 / 68 / 17 | 1.12 | flashpoint +0.3 |
| grease_thermite | 32.2 | 2.0 / 3.0 | flashpoint 100% |  | volley x3.77 | 10 / 69 / 21 | 0.94 | flashpoint +0.4 |
| whole_hog_thermite | 31.9 | 2.0 / 3.0 | flashpoint 100% |  | volley x4.81 | 3 / 27 / 70 | 0.83 | flashpoint +1.6 |
| moonshine_run_rad | 31.1 | 2.0 / 3.0 | reactions 52%, stacks 48% | gun only | tick x2.42 | 15 / 57 / 28 | 1.27 | stacks +1.6, reactions +1.5 |
| boiler_room_lard | 31.1 | 2.0 / 3.0 | stacks 100% | gun only | tick x1.00 | 0 / 98 / 1 | 1.95 | stacks +1.1 |
| hellmouth_napalm | 30.9 | 1.5 / 2.5 | stacks 100% | gun only | tick x1.00 | 15 / 46 / 39 | 0.36 | stacks +2.5 |
| test_kitchen_rad | 30.8 | 2.0 / 3.0 | reactions 91%, stacks 9% | exotic 10% | tick x1.29 | 8 / 66 / 27 | 1.23 | stacks -1.1, reactions +2.0 |
| last_call_fryer | 30.7 | 2.0 / 3.0 | stacks 50%, reactions 50% | gun only | tick x1.00 | 13 / 55 / 31 | 1.23 | stacks +2.0, reactions +1.9 |
| boiler_room_hooch | 29.7 | 2.0 / 2.5 | stacks 75%, exotic's own 25% | gun only | tick x1.00 | 1 / 96 / 3 | 0.98 | stacks +0.8, exotic's own -0.5 |
| nutcracker_ion | 29.6 | 2.0 / 2.0 | stacks 74%, set's own 26% | gun only | tick x1.20 | 1 / 96 / 3 | 2.25 | stacks +2.1 |
| meltdown_hooch | 28.8 | 1.5 / 2.5 | flashpoint 96% |  | volley x3.37 | 49 / 15 / 37 | 0.99 | flashpoint +3.1 |
| glacier_thermite | 28.7 | 1.5 / 2.5 | flashpoint 100% |  | volley x4.79 | 2 / 22 / 76 | 0.85 | flashpoint +4.2 |
| tesla_hooch | 28.7 | 1.5 / 2.5 | flashpoint 97% |  | volley x3.50 | 57 / 9 / 34 | 1.09 | flashpoint +2.1 |
| hot_plate_thermite | 28.5 | 2.0 / 2.0 | stacks 100% | set 7% | tick x1.04 | 1 / 94 / 4 | 1.70 | stacks +0.9 |
| tesla_ion | 28.3 | 1.5 / 2.0 | stacks 83%, exotic's own 17% | gear 8% | tick x1.20 | 53 / 9 / 37 | 3.22 | stacks +3.2, exotic's own +1.0 |
| potluck_hooch | 28.1 | 2.0 / 2.0 | reactions 55%, stacks 45% | set 48%, reaction 11% | tick x1.00 | 2 / 26 / 71 | 0.98 | stacks +1.2, reactions +1.7 |
| meltdown_ion | 27.5 | 1.5 / 2.0 | stacks 100% | gun only | tick x1.72 | 45 / 12 / 43 | 2.77 | stacks +3.2 |
| last_call_rad | 26.0 | 1.5 / 2.0 | reactions 54%, stacks 37%, exotic's own 9% | gun only | tick x1.23 | 16 / 35 / 49 | 1.04 | stacks +1.1, exotic's own +0.0, reactions +1.3 |
| oven_mitts_lard | 25.0 | 0.0 / 1.0 | stacks 100% | gun only | tick x1.00 | 7 / 78 / 16 | 0.28 | stacks -0.2 |
| oven_mitts_rad | 24.8 | 0.0 / 1.0 | stacks 100% | gun only | tick x4.15 | 2 / 91 / 7 | 0.81 | stacks +9.7 |
| bandolier_thermite | 22.9 | 0.0 / 1.0 | stacks 50%, reactions 50% | gun only | tick x1.15 | 2 / 88 / 10 | 1.27 | stacks +5.3, reactions +1.0 |

### Caveats of the channel lab

- Two seeds a build: differences under about 1 threat are noise, and so is most of the dial for a single build (it ranges from -1.1 to +9.7). Read the dial across groups of builds.
- The dial does not reach damage that sets a pool directly (a set's own, a part's own, Thermal shock and some exotics' effects), so those channels were not doubled.
- "Left on a dead mutant" (stacks still burning when it dies) is recorded but not used above.
- Damage shares are over a whole run, so they lean toward the last minutes, when mutants are toughest.

### Changed in the game

Nothing in play. Every stack entry carries a byte saying who placed it, and effects that set a pool directly go through `Enemy.lab_cut`, which in a real fight only sets the pool. `tests/v0966_test.gd`: 12 checks.

## What's new in v0.9.65 (the damage audit)

One lab, about 1,220 runs (`tools/balance/dmg0965.py`; every table is in `tools/balance/results/dmg0965_report.md`). The 36 Showroom builds the lab keeps (18 sets, two each), flown to the pig's death by the Shoggoth's pilot, two seeds:

- **five stages of gear**: T1 and T2 with no set or keystone, T3 and T4 with both, then the finished T5 build with its exotic;
- **the finished build with one thing taken away**: the exotic, the set, the keystone, the affixes, reactions, or all of them;
- **the finished build with +20% fuel damage**;
- each stage **with bosses** (as played) and **without** (so a run measures the build against the waves alone).

Lab runs now record what the mutants took, by how it landed (`Enemy.ledger`).

### What the audit found

1. **With bosses on, every finished build ends in the same place.** They hold 22.9 to 37.0 threat (mean 31, spread 3). Without bosses the same builds hold 26 to 57 (spread 6; Oven Mitts aside, see below). A run ends at the boss it cannot kill, so the bosses at 25, 30 and 35 decide where a finished build stops, more than its damage does.
2. **Damage is worth very little threat.** +20% fuel damage is +0.3 threat on average (inside the noise of two seeds). All of a build's pieces together (bare lanes to finished) are worth 13.5 threat levels and about 25 times the damage. Mutant pools grow geometrically with threat, so damage has to multiply to move a build at all.
3. **The set is the biggest piece, then the rest about equally.** Median threat lost without it: set 5.3, keystone 4.1, exotic 4.0, affixes 3.7, reactions 0. Each of the first four is also about a 60 to 70% cut in damage dealt.
4. **Reactions matter to ten builds.** 24 of the 36 mount one tank, and a reaction needs two fuels. On the ten three-tank builds (all Jugglers) reactions are worth 3.8 threat.
5. **Tier 3 to tier 4 is nearly flat.** T2 to T3 (the set and keystone arrive) is +7 threat; T3 to T4 is +1.8; T4 to finished is +11. A tier and a quality step by themselves buy little: the pieces do.
6. **Jugglers are late.** With set and keystone at T3 they hold 16.6 where the other styles hold 22 to 25, and 18.7 at T4 for 24 to 26. They catch up only as finished builds (33.6 for a field mean of 34.3).
7. **The sheet's DPS does not predict any of this.** It ranks finished builds from 1k to 36k; its correlation with threat held is 0.36. Damage actually dealt per second of fire is 8 to 2,200 times the sheet's figure, because the sheet does not count what sets, keystones, exotics and reactions add.
8. **How damage lands differs by build, not by style.** Eleven builds deal everything as burning stacks, twelve everything as Flashpoint, two (Freezer) partly as blasts, four partly as their exotic's own damage (Hellmouth Hooch 55%), and eight of the ten Jugglers about half as reactions (both Test Kitchen builds 91%).

### Outliers in the audit

- **Oven Mitts never dies to the waves.** Its bonus removes a mutant that reaches the truck with enough stacks on it. With waves of at most four, almost every mutant arrives burning, so about 98% of bites are cancelled and both builds ran to the lab's cap (threat 100) with bosses off. With bosses on they are the second and third weakest (25.0 and 24.8), because a boss is not cancelled. v0.9.63 made this worse by reading the rule at the bite, after the mutant's wait in the fire; this build reads it at arrival again (below), which does not change the result. The set needs a look.
- **Hot Plate Napalm** holds 57 without bosses and 33 with: its exotic alone is worth 29 threat against the waves.
- **Bandolier Napalm** holds 51 without bosses and 33.5 with. Its exotic cancels every other bite from a stuck mutant, which halves the hearts it loses.
- **Bandolier Thermite** is the weakest as played (22.9), and **Last Call Rad** the weakest against the waves (26.1).
- **Nutcracker Thermite** deals the most damage per second of fire (14M, the field's median is 0.8M) and holds an average 33.3: dealing more did not hold more. (I have not traced where that damage goes.)

### The audit's builds (sorted by threat held with bosses)

Threat columns T1 to Finished are without bosses. The last five columns are the threat lost when that piece is taken off the finished build.

| Build | Style | Tanks | T1 | T3 | T4 | Finished | With bosses | Damage a second of fire | Lands as | Set | Exotic | Keystone | Affixes | Reactions |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| deep_fryer_lard | Brawler | lard | 13.3 | 24.3 | 25.6 | 38.3 | 37.0 | 1.9M | flashpoint 100% | -3.4 | -6.9 | -5.3 | -2.9 | +0.0 |
| freezer_napalm | Miser | napalm | 11.7 | 23.1 | 24.5 | 42.7 | 36.9 | 445k | stacks 63%, blasts 37% | -11.8 | -11.8 | -1.4 | -2.7 | +0.0 |
| deep_fryer_fryer | Brawler | fryer | 12.2 | 24.8 | 26.0 | 35.8 | 35.5 | 848k | stacks 100% | -9.8 | -5.5 | -2.7 | -3.5 | +0.0 |
| freezer_ion | Miser | ion | 11.0 | 24.4 | 24.7 | 36.5 | 35.4 | 646k | blasts 63%, stacks 37% | -10.1 | -4.1 | -3.8 | -0.9 | +0.0 |
| potluck_fryer | Juggler | fryer+lard+thermite | 12.0 | 17.1 | 19.1 | 37.2 | 35.4 | 768k | stacks 100% | -12.6 | -10.6 | -4.0 | -11.1 | -3.5 |
| hellmouth_hooch | Furnace | hooch | 13.1 | 27.1 | 28.0 | 34.6 | 35.0 | 1.8M | exotic 55%, stacks 45% | -5.8 | -1.8 | -5.5 | -0.5 | +0.0 |
| test_kitchen_fryer | Juggler | fryer+hooch+thermite | 12.5 | 17.6 | 20.5 | 36.8 | 34.1 | 2.1M | reactions 91%, stacks 9% | -11.2 | -5.6 | -10.8 | -10.2 | -8.4 |
| whole_hog_napalm | Brawler | napalm | 13.9 | 26.3 | 27.9 | 36.4 | 33.8 | 2.0M | flashpoint 100% | -3.7 | -4.7 | -11.3 | -5.9 | +0.0 |
| bandolier_napalm | Juggler | napalm+thermite+ion | 13.0 | 15.9 | 17.2 | 51.2 | 33.5 | 575k | stacks 100% | -23.9 | -23.1 | -15.1 | -11.0 | -6.2 |
| moonshine_run_lard | Juggler | lard+hooch+thermite | 13.2 | 17.8 | 20.3 | 34.6 | 33.4 | 522k | stacks 54%, reactions 46% | -8.0 | -4.5 | -0.3 | -5.1 | -3.1 |
| hot_plate_napalm | Furnace | napalm | 12.1 | 21.7 | 23.3 | 57.3 | 33.3 | 198k | stacks 100% | -12.2 | -29.5 | -7.3 | -5.3 | +0.0 |
| slow_cooker_lard | Miser | lard | 11.5 | 23.1 | 25.7 | 36.8 | 33.2 | 508k | flashpoint 100% | -4.1 | -5.2 | -5.4 | -3.2 | +0.0 |
| glacier_napalm | Miser | napalm | 11.8 | 23.5 | 25.7 | 35.3 | 32.7 | 943k | flashpoint 100% | -5.3 | -3.9 | -7.5 | -4.5 | +0.0 |
| nutcracker_thermite | Lancer | thermite | 12.4 | 22.4 | 24.5 | 33.3 | 32.7 | 14.1M | flashpoint 100% | -5.1 | -4.5 | -4.1 | -3.9 | +0.0 |
| slow_cooker_thermite | Miser | thermite | 10.3 | 21.0 | 23.4 | 36.0 | 32.6 | 604k | flashpoint 100% | -8.3 | -5.6 | -9.9 | -5.4 | +0.0 |
| grease_napalm | Brawler | napalm | 13.9 | 26.9 | 27.1 | 34.1 | 32.5 | 1.9M | flashpoint 100% | -3.1 | -4.1 | -7.2 | -3.3 | +0.0 |
| grease_thermite | Brawler | thermite | 13.4 | 24.1 | 26.1 | 32.6 | 32.2 | 916k | flashpoint 100% | -3.8 | -1.5 | -5.8 | -3.3 | +0.0 |
| whole_hog_thermite | Brawler | thermite | 12.9 | 23.2 | 25.1 | 32.8 | 31.9 | 1.1M | flashpoint 100% | -2.5 | -1.6 | -7.9 | -6.6 | +0.0 |
| moonshine_run_rad | Juggler | rad+hooch+thermite | 11.6 | 17.3 | 19.4 | 31.4 | 31.1 | 327k | reactions 52%, stacks 48% | -10.0 | -1.9 | +0.7 | -5.8 | -2.4 |
| boiler_room_lard | Furnace | lard | 12.1 | 21.3 | 22.1 | 31.0 | 31.1 | 2.9M | stacks 100% | -3.0 | -4.8 | -2.4 | -1.7 | +0.0 |
| hellmouth_napalm | Furnace | napalm | 12.9 | 22.2 | 25.0 | 37.3 | 30.9 | 333k | stacks 100% | -7.5 | -12.4 | -2.7 | -6.7 | +0.0 |
| test_kitchen_rad | Juggler | rad+hooch+thermite | 12.2 | 17.2 | 20.0 | 30.2 | 30.8 | 905k | reactions 91%, stacks 9% | -7.9 | -0.1 | -6.3 | -7.6 | -7.2 |
| last_call_fryer | Juggler | fryer+hooch+thermite | 13.0 | 15.1 | 17.3 | 31.6 | 30.7 | 471k | stacks 51%, reactions 49% | -5.4 | -5.4 | -5.0 | -6.5 | -2.7 |
| boiler_room_hooch | Furnace | hooch | 12.5 | 25.3 | 26.4 | 29.8 | 29.7 | 1.4M | stacks 76%, exotic 24% | -3.5 | -1.1 | -1.9 | -2.8 | +0.0 |
| nutcracker_ion | Lancer | ion | 12.1 | 21.9 | 22.3 | 30.2 | 29.6 | 1.3M | stacks 100% | -3.9 | -2.4 | -4.2 | -1.6 | +0.0 |
| meltdown_hooch | Lancer | hooch | 11.3 | 20.6 | 23.5 | 30.8 | 28.8 | 1.0M | flashpoint 96% | -3.6 | -1.7 | -2.4 | -3.3 | +0.0 |
| glacier_thermite | Miser | thermite | 10.4 | 19.6 | 22.4 | 31.2 | 28.7 | 457k | flashpoint 100% | -5.2 | -1.3 | -5.1 | -4.2 | +0.0 |
| tesla_hooch | Lancer | hooch | 11.4 | 20.8 | 23.7 | 29.5 | 28.7 | 969k | flashpoint 97% | -4.2 | +0.2 | -2.7 | -2.7 | +0.0 |
| hot_plate_thermite | Furnace | thermite | 12.1 | 24.5 | 26.3 | 28.5 | 28.5 | 878k | stacks 100% | -3.6 | +0.5 | -1.2 | -2.6 | +0.0 |
| tesla_ion | Lancer | ion | 11.5 | 22.8 | 24.2 | 30.1 | 28.3 | 985k | stacks 86%, exotic 14% | -6.4 | -1.0 | -4.1 | -3.5 | +0.0 |
| potluck_hooch | Juggler | hooch+lard+thermite | 12.1 | 17.6 | 18.5 | 28.7 | 28.1 | 525k | reactions 56%, stacks 44% | -5.6 | -2.0 | -3.2 | -6.0 | -1.6 |
| meltdown_ion | Lancer | ion | 11.4 | 21.7 | 23.7 | 28.7 | 27.5 | 633k | stacks 100% | -5.0 | -0.2 | -3.3 | -2.1 | +0.0 |
| last_call_rad | Juggler | rad+hooch+thermite | 11.6 | 14.8 | 17.2 | 26.1 | 26.0 | 163k | reactions 55%, stacks 36%, exotic 9% | -3.9 | +0.3 | -0.9 | -5.6 | -2.1 |
| oven_mitts_lard | Brawler | lard | 12.9 | 100.0 | 100.0 | 100.0 | 25.0 | 125k | stacks 100% | -76.1 | +0.0 | +0.0 | +0.0 | +0.0 |
| oven_mitts_rad | Brawler | rad | 11.7 | 100.0 | 100.0 | 100.0 | 24.8 | 205k | stacks 100% | -79.4 | +0.0 | +0.0 | +0.0 | +0.0 |
| bandolier_thermite | Juggler | thermite+hooch+ion | 12.8 | 15.7 | 18.0 | 28.3 | 22.9 | 331k | stacks 58%, reactions 42% | -5.2 | -0.1 | -0.5 | -2.8 | -0.8 |

### Changed in the game

- **Oven Mitts reads a mutant when it reaches the truck**, as it did before v0.9.63's bite clock. v0.9.63 read it at the bite, after the mutant had stood in the fire waiting its turn.
- Nothing else in play changed. Lab runs count damage by source; a real fight counts nothing.
- `tests/v0965_test.gd`: 4 checks.

## What's new in v0.9.64 (the cone's outline; the Shoggoth after the rework)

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

## What's new in v0.9.63 (the big rework)

One release for the whole brief (`docs/design-brief-v0963.md`; the survey's answers are in the project as `claude/design-decisions-v0963-survey1.md`).

### The fight is laid out for 1920 x 1080

- **The field is 1.5 times bigger on screen** (`Balance.FIELD`). Every distance in a fight (ranges, speeds, radii, lanes) is still measured in the same field units, and the whole field is drawn 1.5 px a unit on a 1920 x 1080 screen: a 451 range reaches 677 px, cone angles are the same, mutants cover 1.5 times the px a second. The numbers on parts and in the HUD read as before (they are field units, and all agree with each other). Sprites are not enlarged: the pig, truck, mutants and effects stay pixel for pixel.
- **The lanes are the bottom third of the screen**: 360 px at 1080 (`ARENA_TOP` 460, it was 400).
- **A smaller window shrinks the whole picture to fit; a bigger screen shows more field** (up to 2560 x 1440; a taller screen than that draws the field bigger instead of smaller and smaller).
- **Backdrops are sized for the 1080 screen** (`RunController.BG_FIT`): drawn at 0.9 of the painting's own size, so its painted ground is as tall as the lanes.
- **The view sits 30 field units left of the field's zero** (it was 140 px): the truck is drawn at the same size on a field 1.5 times bigger, so its roof tanks fit.
- **Fire and smoke fill the screen.** The fire sim covered a fixed 1280 x 720 px, which is why flames and smoke stopped short on a full-size screen. It now covers all of the field the screen shows (`FireSim.arena`, up to 2304 x 960 field units) and is rebuilt when the window changes size.

### The waves: a total rework

The old settings are gone (spawn interval start, decay and floor, pack chance, wave shares, the toughness exponent, the density knob). Five settings replace them, all on the BALANCE menu:

| Setting | Ships at |
|---|---|
| Waves a minute | 10 (one every 6 s, with a lull between) |
| Mutants in a wave at threat 0 | 1 (one more every 2 threat levels) |
| Most mutants in a wave | 4 |
| Toughness gained a threat level | +18% of a mutant's pools, for the first 12 levels (x3.16 from threat 12) |
| Seconds between bites | 1.5 |

- **Never more than 20 ordinary mutants alive.** A wave waits for room. The old game sent up to 3.6 a second and the test bot met 85 alive at once; now 40 a minute is the most, and the most it met was 21.
- **Mutants bite in turn.** A mutant that reaches the truck stands there (it can still be burnt) for half a second, then waits its turn. One bite takes one heart and no two hearts go inside 1.5 s, whoever is biting. Five mutants at the truck used to be five hearts in one instant; now it is five hearts over six seconds, and every one you burn down while it waits is a heart kept. An ordinary mutant is spent by its bite.
- **Bosses share the bite clock**: a heart a turn (it was 3 every 2.5 s). A boss carries half of the waves' new toughness.
- **A run gets harder because mutants get tougher, not because more come.**
- **Crowd multipliers stay inside the caps**: a mutator or the flood rule that would send more than 4 at once brings the next wave sooner instead. **The horn's wave is still the big one**: 8 at once.
- **At most 40% of a wave are elites.** Past that each elite carries the loot of the ones that could not come.

**Income is put back to what it was.** Each ordinary mutant's drops and reputation count for the old crowd it stands in for (`Balance.loot_weight`: the old crowd a second over today's), so a minute at a threat level pays what it did. Measured with the test bot, same kits and seeds, v0.9.62 against this build, on the Outskirts:

| Kit (start threat) | Threat reached, old / new | Raw cuts a minute, new / old | Most alive at once, old / new | Kills a minute, old / new |
|---|---|---|---|---|
| Starter kit (0) | 5.8 / 6.4 | 27 / 24 | 23 / 19 | 21 / 14 |
| Tier 1 (1) | 8.6 / 8.9 | 55 / 54 | 58 / 19 | 42 / 23 |
| Tier 2 (4) | 12.2 / 12.1 | 102 / 142 | 75 / 21 | 98 / 28 |
| Tier 3 (8) | 11.1 / 12.6 | 186 / 170 | 57 / 19 | 115 / 30 |
| Tier 3, better rolls (10) | 15.8 / 15.9 | 222 / 271 | 85 / 21 | 175 / 24 |
| Tier 4 (12) | 16.0 / 16.2 | 266 / 293 | 72 / 21 | 188 / 26 |
| Tier 4, better rolls (15) | 18.9 / 18.1 | 211 / 272 | 77 / 20 | 176 / 20 |
| Tier 4 Malevolent (18) | 19.4 / 20.1 | 139 / 150 | 71 / 19 | 99 / 12 |

The strongest kit for two minutes from each threat (what a minute pays when nearly everything dies):

| Threat | Raw cuts a minute, new / old | Crates a minute, new / old | Scrap a minute, new / old |
|---|---|---|---|
| 0 to 4 | 26 / 23 | 0.7 / 1.0 | 0 / 0 |
| 3 to 7 | 52 / 56 | 2.5 / 3.5 | 9 / 7 |
| 6 to 10 | 124 / 117 | 6.2 / 8.0 | 37 / 40 |
| 9 to 13 | 230 / 234 | 11.7 / 11.3 | 96 / 112 |
| 12 to 16 | 291 / 293 | 13.0 / 11.0 | 165 / 172 |

Loot is lumpier than it was (fewer kills, each worth more), and Chemicals came out lower for the lab's lard-and-thermite kits, which let more shielded mutants through than before. Crew trips are worked out, not fought, and keep the numbers they had.

### The Shoggoth's truck call

Four conditions, each switched on or off; any one that is on starts the truck (the threat setting is as it was):

- the pig is hurt at all (any HP or armor heart lost);
- a number of HP or fewer remain (- and + set it);
- a number of armor hearts or fewer remain (- and + set it);
- a boss it cannot stop in time (the early call from v0.9.43, now with its own switch).

They are on the 8-BALL tab (RUNS) and on a new **TRUCK CALL** button beside the Shoggoth's in a fight.

### EQUIP BEST picks what "best" means

A picker to the right of EQUIP BEST on the Loadout tab: the 8-Ball's order (else the most power, as before), the most power, the best for the place about to be fought (the most power and that place's fuels), a Showroom build, or a saved loadout. It is the one setting: the 8-BALL tab shows the same picker, a build picked here becomes the build the 8-Ball dresses you for, and marking WEAR there moves the picker.

### In the fight

- **No glow on elites and bosses, no shield bubble, no boss head piece.** The elite and boss marks overhead stay.
- **Drops are a three-line feed inside the RAW CUTS window** (newest at the bottom, gone after 5 s): every part and crate that drops, and the Shoggoth's cuts, which count up on one line. Materials and ingredients tick up in the window with no text.
- **A fuel reaction is one line above the lanes**, under the notices, with what it does in smaller text under it and a count when it goes off again (it was a word over every mutant).
- **The deck's rail leaves with the truck.**

### New parts art

Cut from the two sheets in `art_src/parts_v0963/` by `tools/art_v4/parts_v0963.py`, at the size they are drawn, and shown as drawn: steel and rust, no tier or set tint. `docs/parts_v0963_map.png` shows what became what.

- **On the gun:** the Bell, Fan and Shower nozzles (the horn, flat fan and shower head on the stepped barrel), the Pinhole (the stepped barrel alone), the Blower (the rusty barrel with a bigger horn), the Spark, Flare and Arc igniters (the three pilot lines with a tip), the body (the trigger grip), the Turbo pump, and the Cryo, Radiator and Tape shrouds (the lying canisters).
- **In the Loadout picture:** the rack frame for 1 to 4 tanks with the upright tanks standing in it. The roof tanks on the truck in a fight are as they were.
- **Not used yet:** the two plain lines, the ribbed gun canister and the second ribbed canister. The Hand and Bilge pumps and the part icons keep their old art.

### Also

- The fire sim no longer logs drawing errors when it is rebuilt (a quality step down, or now a window resize).
- `tests/v0963_test.gd`: 102 checks.

## Older releases

Everything before v0.9.61 is in [HISTORY.md](HISTORY.md).

## Opening it

**No Godot? Play the Windows build.** Every version from v0.6.9 has a release with `MalevolentMeatMaster_vX_windows.zip`, on this repository's **Releases** page and, for testers without access to it, on the public [MMM-Malevolent-Meat-Master](https://github.com/LichIndex/MMM-Malevolent-Meat-Master) page (downloads only, no code): unzip it and run the .exe (one file, the game is packed inside). It isn't code-signed, so Windows SmartScreen may say *Windows protected your PC*: *More info* > *Run anyway*. `README_FIRST.txt` in the zip has the controls and where saves go. Saves work exactly as below (`%APPDATA%\MalevolentMeatMaster_v0610\` and so on).

To open the project in Godot instead:

1. Install **Godot 4.7.2**, the current stable release (standard build). The project is saved in Godot 4.7 format and is tested on 4.7.2. Older 4.x editors will warn that it was made with a newer version.
2. In the Project Manager choose **Import** and select `project.godot` **in this folder** (your copy of the repository; the `versions/v0.6.10` branch keeps this build as it shipped).
3. The first open imports the art. Press **F5** to play. To keep your progress, press **IMPORT v0.6.9 SAVE** on the main menu before starting (with no v0.6.9 save it offers v0.6.8, then v0.6.7, v0.6.6, v0.6.5, v0.6.4, v0.6.3, v0.6.2, v0.6.1, v0.6, v0.5, v0.4 and v0.3).
4. Press **F11** for fullscreen, or pick a **WINDOW SIZE** in Settings.

**It is completely separate from v0.1 to v0.6.9.** This build has its own project name (*Malevolent Meat Master v0.6.10*), its own save folder (`MalevolentMeatMaster_v0610`) and its own save file (`meatmaster_v0610_save.json`, with `.bak` the save before it). Your older games and saves are never touched (importing only reads them). Godot also skips any sub-folder that holds its own `project.godot`, so keeping this folder inside the v0.1 folder doesn't affect v0.1.

On Windows the save is in `%APPDATA%\MalevolentMeatMaster_v0610\` (settings, including the window size, in `settings.cfg` next to it). **NEW GAME** on the main menu clears it (after asking).

## Controls

| Action | Input |
|---|---|
| Aim | Mouse (or **W/S**, **↑/↓**) |
| Burn (hold) | **Left mouse** or **Space** |
| Next tank | **Q** or **mouse wheel down** (wheel up = previous) |
| Pick tank 1 / 2 / 3 / 4 | **1 / 2 / 3 / 4** |
| Start the truck (extract) | **E** |
| Leave the result screen | **Enter**, **Space** or **E** |
| Shoggoth Remote Control: let it drive / take the controls back | **R** (or the SHOGGOTH button, bottom left) |
| The Magic 8-Ball on / off (once hired) | **B** |
| The guide (how everything works) | **F1** (or GUIDE in the Smokehouse, the Esc menu, the main menu) |
| Menu / pause (abandon a run from here) | **Esc** or **P** |
| The damage meter: hide or show / all or bosses / channels or fuels | **M** / **N** / **V** (in a run) |
| Flamethrower status sheet | **Tab** or **C** (Smokehouse and runs) |
| Fullscreen on / off | **F11** or **Alt+Enter** (anywhere) |

## The loop

1. **Fight.** Pick a destination on the **Map** tab, then press **FIGHT** at the top. Mutants drop **raw meat cuts**, **materials** (Scrap from armor, Chemicals from shields, Mutant Bits from big health pools) and **sauce ingredients**. Sometimes they drop salvage crates, set pieces or a still blueprint.
2. **Extract or die.** If you extract, everything comes home. If you die, the run's raw meat and salvage are lost, and you lose 10% + 5% per threat level (up to 75%) of the run's materials and ingredients.
3. **Sauce.** In **Production → Kitchen**, brew a sauce from a recipe plus ingredients. Each brew makes 60 portions. Put the sauce on raw meat. Raw meat spoils over real time; sauced meat doesn't.
4. **Smoke.** Sauced meat goes into the **smoker** (on the food truck). In a run, surviving 90 s cooks the whole load and a shorter run cooks part of it; die and the load comes out overcooked (×0.6 value). Between runs (v0.6.6), and with the game closed, it smokes at half speed: a batch every 3:00, loading itself from the sauced meat.
5. **Sell.** The truck sells cooked meat **in real time, including while the game is closed and while you're fighting**, to whichever faction's turf it's parked on. A sauce close to that faction's taste pays up to 1.5×; a bad one pays 0.6×. **This is where Energy Sprinkles come from.** Meat is worth +45% of its base per threat level, so pushing deeper pays.
6. **Build.** Spend Energy Sprinkles and materials on stills, attachments, parts, sets and devices, then push to tougher destinations. Scrap spare parts for materials.

## The Smokehouse screens

**Loadout.** This shows the assembled pig. The preview rebuilds as you swap parts.
- **Seven part slots:** Fuel Line (flow), Nozzle (cone and range), Tank Chassis (tank mounts), Pump (pressure), Igniter (burn duration), Filter (stack damage), Shroud & Grip (heat capacity and cooling). Each part card shows its lane and tier, the lane's benefit (▲) and drawback (▼), and this part's actual numbers.
- **Tank mounts:** load one fuel per mount, and fit a tank mod to each.
- **Armor.**
- **Loadouts:** save the gun as a named loadout, put one back on, edit, reorder, clone, delete, copy or import build codes.
- **Stash,** with filters (show all, unequipped (worn by nobody), equipped, locked, what fails the loot filter or what's on the crew; slot; tier; lane), scrap (for materials, Mutagen, lane blueprints and Library entries) or break-down (for Blueprint Shards) actions, **SCRAP SHOWN** for everything the filters show (keystones too, not exotics), and **SCRAP JUNK**. **[SAVED]** marks parts in a saved loadout and **[LOCK]** parts you locked; neither can be scrapped.
- **Loot filter:** the tiers and lanes of salvage to keep; the rest is scrapped on the way home (v0.6.7).
- **Stat panel,** including active set bonuses and behaviors. The full **Flamethrower status sheet** is one click away (FLAMETHROWER button or Tab).

**Production.** This is the yard and the shack, with a detail panel for whatever you click.
- **8 still plots:** 2 open at the start. The other 6 open in pairs through three yard expansions.
- **Yard devices:** Storage Shed, Scrap Sifter, Rendering Vat, Sludge Drip (idle material production), Catnip Plant, and the Food Truck garage (smoker, engine, serving counter).
- **Workbench:**
  - CRAFT: pick a slot and a tier, then craft any lane you know (or a T0 starter).
  - SETS: blueprints for Blueprint Shards, grouped by build; crafted pieces roll a random lane at your best tier.
  - REFINE: raise quality; reroll, optimize or recalibrate one affix at a time; mutate the behavior; re-forge into another lane.
  - BENCH: upgrades, quality odds, the lane blueprints you know, and the Library.
- **Sauce Kitchen:** BREW (recipe, ingredient slots, taste dials, live price preview per faction); SAUCES (apply to raw meat); MEAT (raw, sauced, smoker, cooked stock, smoker target, shoggoth); UPGRADES.
- **Freezer:** slows spoilage.
- **Pantry:** ingredient storage.
- **Shoggoth Hatch:** takes raw meat at 0.05× (a dump for leftovers, not a business; the chef feeds it the surplus the pots can't reach, and since v0.9.18 the Mystery Meat Farm never grows more than the pots can sauce).

**Map.** Four destinations. For each one you can see:
- its health, armor and shield growth per threat level;
- the common mutants there, its material bias, its signature set and any still blueprint;
- your best threat there;
- its **START THREAT** dial (up to your best there minus 7).

Each destination also shows its **featured slot** for today (pick another for 60 Shards), the Infested rule once you're past threat 15, and a picker to put a saved loadout on. The **WEEKLY GAUNTLET** button (top-left of the map) shows this week's Gauntlet, arms it for your next run, and holds the board.

**FIGHT HERE** sets where you fight. **PARK THE TRUCK HERE** sets where you sell. The faction section shows:
- today's tastes, including any active fad;
- fatigue;
- reputation and its rewards;
- rare-ingredient purchases.

**Crew** (v0.7.0). Up to three hired cats: their cards (home, out with a countdown, or resting), the selected cat's last trip report, its kit (seven slots and its tanks, BEST FREE PARTS, TAKE ALL OFF), and on the right the part picker for the slot you clicked or the expedition planner (destination, threat, length, the threat the kit holds, the odds, the expected haul, SEND; RECALL while it's out; what the kit is worth: damage, fire time, fuel supply, fuel mix, reach; LET GO).

**Cat counter** (always on the right). Stray cats line up over time and you high-five the one on the counter for what it brings (a cat for each resource: Energy Sprinkles, each material, ingredients, rare ingredients, Blueprint Shards, Mutagen; the rarer ones less often), or **HIRE** it for the crew.

Upgrades: a bigger line (queue size), the catnip plant (faster arrivals) and lures (one active at a time triples one coat group).

## Content in this build

| | |
|---|---|
| Fuels / stills | Rendered Lard (Rendering Kettle, starting still), Swamp Napalm (Bog-Gas Fermenter: Sewer Delta, threat 4), Thermite Slurry (Crucible Furnace: Rust Flats, threat 4), Ion Gel (Capacitor Stack: Glow Crater, threat 4), Rocket Hooch (Copper Moonshine Still: Outskirts, threat 8), Rad Syrup (Glow Vat: Glow Crater, threat 12), Fryer Oil (Fry Station: Sewer Delta, threat 12) |
| Archetype lanes (T1–T4 each) | Line: Gusher, Capillary, Spool-Up · Nozzle: Lance, Fan, Bloom · Chassis: Rack, Saddle Tank, Carousel · Pump: Booster, Siphon, Accumulator · Igniter: Smoulder, Flash, Stoker · Filter: Distiller, Catalyst, Coarse Mesh · Shroud: Heatsink, Insulated, Vent Cowl · Tank mod: Jerrycan, Drip Bottle, Primer Cell |
| Keystones | Blood Line, Backdraft Ring, Gatling Drum, Afterburner, Flashpoint, Double Distill, Fever Grip, Shoggoth Bladder |
| Mutators | Armored Season, Heat Wave, Swarm, Elite Pack, Static Front |
| Destinations | Smokehouse Outskirts (neutral, balanced growth), Rust Flats (armor grows fast; unlocks at best threat 3), Glow Crater (shields; needs truck engine 1), Sewer Delta (health; needs Rust Barons reputation 1) |
| Factions (ideal spicy / sweet / savory) | Rust Barons 4/1/3 (love ribs), Glow Cult 1/4/2 (love belly), Sewer Kings 2/1/5 (love brisket) |
| Sets (by build) | Brawler: Grease Fire, Deep Fryer, Pit Boss · Lancer: Tesla Coilworks, Meltdown, Steeple Works · Furnace: Foundry Rig, Hellmouth (rare), Boiler Room · Miser: Glacier Works, Thrift Shop, Slow Cooker · Juggler: Cocktail Hour, Bandolier, Moonshine Run |
| Affixes (numeric part effects) | Sticky, Potent, Recycling, Bulging, Pressurized, Cooled, plus fuel-only Greasy (Lard), Boggy (Napalm), Molten (Thermite), Ionized (Ion Gel), Smooth (Hooch) |
| Behaviors (rare part effects) | Spreading, Chilling, Toxic, Volatile |
| Recipes | Basic Rub, Backyard Glaze (starter); Baron's Brimstone Rub, Halo Honey Glaze, Royal Marrow Gravy (faction reputation) |

## Choices this build made

The spec marks some numbers as *proposed*, and a few details only came up while building. This build settles them as follows; each answer is one edit in `scripts/data/`.

| Topic | What this build does |
|---|---|
| **Sales during runs** | The truck keeps selling while you fight (the crew minds the counter). Sales made while you were away show as a banner when you return to the Smokehouse. |
| **Partial cooking** | In a run the smoker cooks `survival time / 90 s` of its load (`COOK_TIME`); the uncooked rest goes back to sauced stock if you extract. Between runs (v0.6.6) it smokes at half that speed (`SMOKER_IDLE_RATE`), a batch at a time, loading itself from the sauced stock. |
| **Multiple tanks** | One tank per built still, with up to 4 mounts (chassis T1 1, T2–T3 2, T4 3; the Rack lane and the Bandolier set add one). Each extra tank costs **−15% flow** (scaled by chassis quality) and **+15% heat per unit**. Swapping takes 0.4 s. |
| **Fuel regen** | The tank in use regenerates only after you stop firing (0.75 s delay); tanks not in use always regenerate. |
| **Heat** | At 80% the gun hisses and flow drops 30%. At 100% you lose 1 temporary HP per second while firing, and once your armor is gone, 1 core HP every 1.5 s. Heat cools after you stop firing. |
| **Still attachments** | Each still has 4 sub-slots (2 regen, 2 tuning) that open at still levels 1–4. Swapping an attachment resets that slot to level 1. Attachments only affect that still's fuel. |
| **Still blueprints** | Reach the listed threat at the listed destination, then extract to keep the blueprint. |
| **Fads** | Every 4 real hours a new 12-hour fad shifts one faction's taste by ±2. Fads depend only on the clock, so offline catch-up and every screen agree. |
| **Fatigue** | Each cut sold adds 1% fatigue to its dominant taste for that faction (max 30%). Fatigue recovers 20% per hour. Selling the same taste all day costs at most 30%, so rotating sauces pays but volume still wins. |
| **Reputation** | Earned only by selling a sauce that fits better than 1.0×. It never raises prices directly. It unlocks Sewer Delta, recipes, rare ingredients and set blueprints. |
| **Neutral market** | The Outskirts pays a flat 0.9× and gives no reputation. |
| **Spoilage** | Raw meat loses 10% of its value per hour, down to a 20% floor. Each freezer level halves the rate. |
| **Storage caps** | Each material caps at 150 (+150 per shed level). Each ingredient caps at 20 (+20 per pantry level). Run loot can overfill the caps; vats and cats stop at them. |
| **Set pity** | A set blueprint costs 30 Blueprint Shards. Breaking down a set piece gives 10 + 2 × quality shards. Hellmouth blueprints need one found Hellmouth piece first, or Glow Cult reputation 4. |
| **Heat (v0.6.10)** | Heat per fuel unit is the fuel's heat x 0.4 x (extra tanks +15% each) x `HEAT_GAIN` (2) x (30 / flow)^0.5, so heat per second grows with the square root of flow: a typical kit overheats after 5–8 s of solid fire at any tier. |
| **Elites** | 1% chance, +0.2% per threat level and +1% per heat-dial level. Elites have triple pools, always drop meat, and have a 40% chance to drop a set piece. |
| **Smoker and counter** | The smoker holds 40 cuts, +40 per level (one batch per run, or one per 3:00 between runs). The counter sells one cut every 0.4 s (since v0.9.10); each level adds +5% to every cut's price (v0.9.16). |
| **Scrapping** | Salvage gives parts, not money: scrapping a part returns half its crafting materials (times quality) plus 1 + 2 per tier Scrap Metal, and can overfill storage like run loot. It also teaches the part's lane, records its affixes in the Library, and gives Mutagen for Mutated (1) and Malevolent (5) parts. |
| **Difficulty curve (v0.6)** | On top of each map's growth, every mutant pool toughens ×1.19 a level up to threat 11 and ×1.10 a level after it (`CURVE`). Spawns reach full speed around threat 12. |
| **Tiers** | Crafting follows your best threat and salvage the run's threat: T2 from threat 6, T3 from 12, T4 from 16 (v0.6; was 3 / 6 / 9). Once T3 is open, salvage only drops the top two tiers; Infested runs drop T4 only. |
| **Malevolent drops (v0.6)** | Salvage and set pieces top out at Mutated until the run passes threat 21 (elite drops, which roll 2 levels up, past 19), and roll 2 quality levels higher per level past 21 (`INFESTED_QUALITY_PER_LEVEL`). Mutators start at level 22. Keystones stay at Mutated or below until level 22 (v0.6.2). Crafting and quality upgrades can still make Malevolent parts; the last step, Mutated → Malevolent, costs ×0.4 (`MAL_UPGRADE_MULT`), so the endgame farm takes about two hours. |
| **Gear drops** | Kills per minute explode as threat rises, so gear drops (salvage crates, set pieces, keystones, elite Mutagen) thin out from threat 6: ×0.88 per level (v0.6; v0.4 tapered from 18 at ×0.75). Materials, meat and ingredients don't taper. |
| **Keystones** | About 0.15% of salvage crates from threat 15 and 0.4% in Infested runs (three times that from elites), on top of the gear taper. |
| **Rerolls** | One affix at a time. Prices: Sprinkles at half the part's cost; the second affix you touch adds 10× its tier's material, the third adds 3× in Shards. +30% per try on the same affix, capped at 2×. Optimize: 5× tier material for +10% of the range. Recalibrate: 2× the reroll price. Mutate: Mutagen 1 (T1–T2), 2 (T3), 4 (T4). |
| **Offline time** | Brewing, vats, spoilage, fatigue recovery, cats, the smoker (v0.6.6) and sales all run on real time and catch up in 5-minute steps when you return. |
| **Cat income** | The spec's guardrail is about 5–10% of run income per hour. At the defaults, about 3 cats a minute and roughly ◆5 per long-haired cat around threat 5, cats stay a small side income. The relevant numbers are `CAT_*` in `balance.gd`. |

**Retired from v0.1:** the Butcher's Contacts upgrade (sauces replace it), buying fuels with money (stills replace it), the meat wagon (the food truck replaces it) and instant meat sales.

## Tuning cheatsheet

All numbers live in `scripts/data/balance.gd` unless noted.

* **The career clock (v0.6):** `CURVE` is the difficulty curve (`[[up to threat, factor per level], ...]` on every mutant pool), `TIER_UNLOCK` the threats that open T2/T3/T4, `EndgameDB.INFESTED_FROM` where Infested starts, `PRE_INFESTED_MAX_QUALITY` the best salvage before it, `GEAR_TAPER_*` how drops thin out, `INFESTED_QUALITY_PER_LEVEL` how much better Infested salvage is, and `GEAR_COST_MULT` / `STILL_COST_MULT` / `UPGRADE_COST_MULT` / `QUALITY_UPGRADE_MULT` / `MAL_UPGRADE_MULT` (the Malevolent step alone, the farm's price) scale prices. The Pressure Cooker's window is `COOKER_TIME` / `COOKER_FLOW` / `COOKER_CD` / `COOKER_VENT`. They are static vars, so the lab can try new values without editing files (`Balance.apply_rules`, see BALANCE_LAB.md section 8); check a change with `tools/balance/careers.py` and `timeline.py`.
* **Runs too easy or too hard:** `MUTANT_POOL_MULT` scales every mutant; destination `growth` in `world_db.gd`, `THREAT_INTERVAL` and the spawn settings shape the curve.
* **Income (all of it is meat):** `MEAT_VALUE_PER_THREAT`, the cut `base` values in `world_db.gd`, `SMOKER_BASE`/`SMOKER_PER_LEVEL`, `BATCH_PORTIONS`, `SELL_INTERVAL`/`COUNTER_SPEED_PER_LEVEL`, the `FIT_BEST`/`FIT_WORST` taste-fit range, `FATIGUE_*` and `SHOGGOTH_MULT`. Check a change with `tools/balance/careers.py` and `economy.py` (BALANCE_LAB.md).
* **Live fire vs the cone (v0.6.9):** `FireSim.TONGUE_FROM` (the narrowest cone that fires tongues), `TONGUE_DEG` (degrees of cone per tongue), `TONGUE_FILL` (how fat each tongue is), `FEED_FRAC` and `STEER_FRAC`/`STEER_MIX` (how far each tongue is fed and steered), `REACH_CUT`/`REACH_COOL` (the cut-off past the range), in `scripts/run/fire_sim.gd`. Check a change with `dev/fire_cone_probe.tscn`. Each fuel's own look is its Fire look fields (CONTENT_GUIDE.md).
* **Fuel or heat too tight:** change the `STILL_REGEN_*` and `STILL_TANK_*` values, `HEAT_PER_UNIT_SCALE`, the shroud `heat_cap`/`cool` values in `item_db.gd`, and `EXTRA_TANK_*`.
* **Loot rates:** change `MAT_DROP_CHANCE`, `INGREDIENT_DROP_CHANCE`, `SALVAGE_*`, `SCRAP_MAT_REFUND`/`SCRAP_METAL_*`, `SET_CRATE_CHANCE` and `ELITE_*`.
* **Kitchen pace:** change `BREW_TIME`, `BATCH_PORTIONS`, `COOK_TIME`, `SMOKER_IDLE_RATE` (the smoker's speed between runs, as a share of the in-run speed; 0 turns it off) and `SMOKER_BASE`.
* **Career journal (v0.7.2):** `GameState.JOURNAL_ECON_EVERY` (seconds of play between economy lines); the milestones are in `GameState._check_milestones`.
* **The cat crew (v0.7.0):** `CREW_MAX`, `CREW_HIRE_COSTS`, `CREW_TRIP_MINUTES` with `CREW_TRIP_PACE` (how much of the kill rate a longer trip keeps), `CREW_KILLS_PER_MIN`, `CREW_PACE_*` (faster when it's easy), `CREW_ODDS_*`, `CREW_FAIL_HAUL_*` and `CREW_REST_*`. The hold model is `CREW_HOLD_SLOPE`/`CREW_HOLD_ICPT` and the `CREW_EXP_*` exponents; refit them with `tools/balance/crew_fit.py` after a balance change. The coats' knacks are `WorldDB.CREW_PERKS`, the names `WorldDB.CREW_NAMES`.
* **Costs:** device costs are in `WorldDB.UPGRADES` (`"cash"` is Energy Sprinkles as `[base, growth per level]`; materials are per level), still costs are in `fuel_db.gd`, and part costs are in `item_db.gd`.

## Project layout

```
project.godot                  name "Malevolent Meat Master v0.5", own user dir
data/art_manifest.gd           every sprite / font / sound path and anchor point (swap art here)
content/effects/               one .tres per part effect (affix or behavior)   <- add effects here
content/sets/                  one .tres per set, with its pieces and bonuses  <- add sets here
content/archetypes/            one .tres per archetype lane (3 per slot)        <- add lanes here
content/keystones/             one .tres per keystone                           <- add keystones here
content/fuels/                 one .tres per fuel and its still                 <- add fuels here
content/mutators/              one .tres per endgame mutator                    <- add mutators here
content/tiers.tres             every slot's T1-T4 baseline numbers and part costs
scripts/
  autoload/                    Art, Sfx, Settings (settings.cfg), Content (loads + checks content/),
                               GameState (save, economy, idle time), Controls
  content/                     EffectDef, SetDef, SetPieceDef, SetBonusDef, ArchetypeDef, KeystoneDef, FuelDef,
                               MutatorDef, TierTable, EffectMechanics (the resource types)
  data/
    balance.gd                 all tunable numbers
    item_db.gd                 T0 starter parts, retired v0.3 ids, armor, qualities, the stat table
                               (lanes, keystones and effects load from content/)
    endgame_db.gd              Infested runs, targeted loot, keystone and Mutagen rates, the Gauntlet
    set_db.gd                  set lookups (sets load from content/)
    fuel_db.gd                 fuel lookups (fuels load from content/fuels/), still attachments
    world_db.gd                materials, destinations, factions, cuts, ingredients, recipes,
                               yard expansions, devices (upgrades), lures, cats
    enemy_db.gd                mutant types and spawn weights
  systems/market.gd            taste fit, fads, fatigue, prices, reputation levels
  run/                         run controller, player, gun_rig (modular sprite layers),
                               flamethrower (tanks + heat), enemy, burn_stacks, run_effects, hud,
                               fire_sim (v0.5 live fire: feeds the sim and draws it; v0.7.5 LIVE ULTRA layers),
                               fire_embers (v0.7.5 embers and sparks)
shaders/fire/                  the live fire passes: flow (advect, divergence, pressure, gradient),
                               dye, tint, mask and render, plus the shared include; v0.7.5 LIVE ULTRA:
                               fuel (vapour), light + glow, light_dim/light_add, haze, scorch + scorch_view
  ui/                          main_menu, game_menu, flamethrower_status, settings_panel, hub,
                               loadout_tab, production_tab (+ workbench_panel, kitchen_panel),
                               map_tab, crew_tab (v0.7.0), cat_panel, item_row, panel_kit, theme,
                               guide_panel (v0.7.4: the GUIDE; its text is data/wiki.gd)
scenes/                        main_menu.tscn -> hub.tscn -> run.tscn
scenes/ui/                     game_menu.tscn, flamethrower_status.tscn, settings_panel.tscn
                               (editable in the 2D editor; the scripts only fill them in)
assets/                        HD sprites (fitted from the art pack), fonts and sounds
assets/ui/ui_theme.tres        editor preview of the UI theme (the game rebuilds it from the manifest)
tests/                         headless test scenes (below)
dev/content_catalog.tscn       press F6 to regenerate CONTENT_CATALOG.md (the developer catalog; the player guide is below)
WIKI.md                        v0.7.4: the in-game guide as Markdown (scripts/data/wiki.gd writes both;
                               regenerate: godot --headless --path . -- --write-wiki=$PWD/WIKI.md)
dev/rig_preview.tscn           press F6 to check the assembled pig in six builds (1 to 4 tanks) and aim angles
dev/fire_cone_probe.tscn       how well the live fire fills a nozzle's cone (needs a display; -- check fails a bad fit)
dev/balance_lab.tscn           headless batch runner: seeded, visuals-off runs played by LabBot (scripts/run/lab_bot.gd,
                               which also drives Shoggoth Remote Control: scripts/run/shoggoth_remote.gd)
dev/progression_lab.tscn       long-play bot: plays a whole career from a fresh save
dev/crew_metrics.tscn          a kit's crew power and the threat it holds, for tools/balance/crew_fit.py
logs/                          v0.7.1: debug logs when run from the project folder (git-ignored, not exported)
dev/build_ui_scenes.tscn       `-- theme` refreshes assets/ui/ui_theme.tres after UI art swaps
tools/art_pipeline/            fit_art.py fits new art to the manifest (Godot ignores tools/)
tools/balance/                 the balance lab's Python side: experiments, careers, economy, analysis, tune.py
tools/placeholder_art/         the old placeholder art generators
```

## Windows releases

`python3 tools/release/windows_release.py` exports the **Windows Desktop** preset (`export_presets.cfg`: one .exe with the game packed in, x86_64, tests/dev/tools left out), boots the packed game headless to prove nothing is missing, and zips it with a `README_FIRST.txt` into `build/` (ignored by git). **The GitHub release is made by GitHub Actions** (`.github/workflows/windows-release.yml`): whenever a `versions/vX.Y.Z` branch is pushed (every shipped version gets one), or by hand from the repository's *Actions* tab, it fetches Godot 4.7.2 and just the Windows template (`tools/release/fetch_from_zip.py` pulls it out of the 1.3 GB template archive), runs the script above and publishes the release `vX.Y.Z` with this README's *What's new* section as its notes; running it again for the same version replaces the zip. It also publishes the same release to the public repo `LichIndex/MMM-Malevolent-Meat-Master` and rewrites its README as a landing page (download link, running it, how to play, from `tools/release/public_readme.md`). That needs the repository secret `RELEASES_TOKEN`: a fine-grained personal access token with *Contents: read and write* on that one repo; without it the public step is skipped with a warning. `--publish` does the same from a machine whose `gh` may create releases. It needs Godot 4.7.2's Windows export template in `~/.local/share/godot/export_templates/4.7.2.stable/` (in the editor: *Editor > Manage Export Templates*). To export by hand: *Project > Export > Windows Desktop*.

## Tests

The test scenes write to their own save files and never touch your real save.

* `v081_test.tscn` (62 checks) covers v0.8.1: its own save folder; the crew's orders (order, queue, no doubles, move, drop, cancel, save and load, an unknown ad dropped, an older 8-Ball loading with the new switches off); what the cats farm for and where; CREW FARMS TOO (off sends nobody, on sends every idle cat with free parts to the order's place at a safe threat for the trip length picked, never a cat that's out); a crew order done and its queue moving on; crew loot an order wants (locked, kept past the loot filter, the 8-Ball's put on); CRAFT FOR THE ORDER (its plan, the keystone's slot left out, a piece you have counting, off crafts nothing, its reserve, set blueprints bought with shards, re-forging set pieces into the build's lanes, the cap a go, its count, after a run and before one, the kit wearing it); the Showroom's ORDER FOR THE CREW and the Map tab's switches, reserve, trip lengths and crew orders; the guide.
* `v080_test.tscn` (65 checks) covers v0.8.0: its own save folder; sixteen places in four themes of four (shared growth and materials, a mix of mutants each, a faction each but the Outskirts, short labels); fifteen factions whose rewards point at real recipes, rares, sets and places, and a recipe for each new one; one home for each set, still blueprint and exotic material, and something to farm at every new place; reputation, fatigue and rewards for every faction, also from an older save; unlocks and rewards along the chains, every place reachable; the kitchen's lists of open turf; a run and a crew trip at Bloat Marsh; the map's sixteen pins (on the map, apart, short names) and a place's theme, exotic and set lines; the ledger (pay, income, storage caps, a high five, save and load, the career log's ECONOMY section, the ECON lines); the guide.
* `v0712_test.tscn` (85 checks) covers v0.7.12: its own save folder; EQUIP BEST by power (a better nozzle on, the Booster only if power says so, a worn keystone kept, a set bonus never broken, fuels left alone, a cat's part left on the cat) and for an ad (keystone, lanes not a better-quality off-lane part, 4 set pieces, fuels in order, tank mods, the exotic upgrade unless it would break the set, matched); what an ad wants (lane parts from one tier below the top, its keystone, set pieces, its exotic, tank mods); the order after a run (new loot locked and kept past the loot filter, put on; with auto-equip off only new loot goes on; matched moves the queue on and the next run re-equips for the next ad; a death does nothing); the queue (add, no doubles, move, top becomes the order, drop, cancel, save and load, unknown ads dropped); the Overseer (hire, groups, cheapest first, its reserve, building a still, its timer, off, save and load, dismiss); the Loadout tab's EQUIP BEST and its order line, the Showroom's queue button, PUT IT ON and AUTO-EQUIP, the Map tab's queue and switch, the Production eye, its panel and the folded list; the guide.
* `v0711_test.tscn` (61 checks) covers v0.7.11: its own save folder; a v0.7.10 slot importing into the same slot; ORDER IT (hires the 8-Ball, doesn't switch it on, saves and loads, an unknown ad loads as no order, CANCEL), and the 8-Ball without an order as before; an ad's plan step by step (still blueprint, still, set pieces at the set's home, lanes at T4, the keystone, the exotic's favor at the faction's turf and its material, crafting) with where the 8-Ball goes for each and closed places skipped; the targeted-loot pick it buys (the worst slot, once, not with picks off or without shards, nothing when every lane is in); the build's loot filter; the Showroom's ORDER NOW block, ORDER IT / CANCEL ORDER, the list's mark and LOOT FILTER FOR THIS BUILD; the Map tab's order row, picks switch, SEE THE AD and CANCEL ORDER; the guide.
* `v0710_test.tscn` (60 checks) covers v0.7.10: its own save folder (importing a v0.7.9 save first); the slot files (slot 1 is the base file, _2 and _3, each with its own journal); new games, switching (the slot in use saved first, the next one's time away counted and a session line in its journal), PLAY on the slot in use changing nothing; slot_info reading another slot without loading it; a cut-off slot file kept aside; deleting the slot in use (nothing written until a new game) or another one (save, backup and journal); importing an older save into a slot, a failed import leaving the slot as it was, older builds with slots; Settings remembering the slot; SAVE SLOTS on the main menu (three rows, PLAYING, DELETE and NEW GAME asking first, Esc, PLAY) and the layout around it; the guide and BALANCE covering the main menu; the slot in the Smokehouse's menu; the guide's save section.
* `v079_test.tscn` (53 checks) covers v0.7.9: its own save folder (importing a v0.7.8 save first); the Showroom's fifteen ads (one per set, three per style, every set, lane, keystone, tank mod, fuel, affix and home real, and every build the same as the lab's in tools/balance/builds.py, part for part); seven exotic upgrades (the signature fuel's rank III igniter); the parts check (a lane at your best tier, keystones, set pieces once per slot up to 4, stills); the SHOWROOM tab (seventh, the tab row still fitting with CREW (3), the ad's product, starburst, how it works, box, upgrade, lab line and fine print, HAVE marks updating, the list's counts, the style filter); its links to Craft > Set Blueprints, Craft > Exotics on the signature fuel and the guide; the guide's Showroom page.
* `v078_test.tscn` (55 checks) covers v0.7.8: its own save folder (importing a v0.7.7 save first); sets on every fuel (no set fuel, no transformations, a bonus reaching a second fuel's tank); every affix and behavior on every fuel, the five affixes' new stats, an older save's rolls and Library rescaled once; 168 exotics (unique names, three per fuel and slot on the slot's lanes, T4, every top igniter transforming its fuel); an exotic reshaping only its fuel worn, as another tank's mod, and on a cat; the gun sheet's (TRANSFORMED) mark; the stronger of a set's and an exotic's mechanic counting (the lower Critical Mass); favor (earned with reputation, saved, seeded from reputation on older saves); blueprints (level gates, favor price and its slider, bought once); crafting (cost, refusal without materials, T4 on its lane, colour and line, no re-forge, SCRAP SHOWN protection, material sliders, half back on scrapping); drops (only at their destination, from threat 10, banked, partly lost on death, crew trips); the EXOTICS page; the Map's favor; the guide.
* `v077_test.tscn` (127 checks) covers v0.7.7: its own save folder (importing a v0.7.6 save first); the six tabs, the buttons after them clear of CREW (3), the crew's count on the right tab; the CRAFT tab (cards two to a row, slot and tier pickers, crafting from a card, sets by build, bench and library); the REFINE tab (every filter, CLEAR, REFINE THIS PART from the Loadout tab, the two columns and their buttons working); HIDE MAP (folded, wider panel, every building in the list, remembered, SHOW MAP) and the workbench's links; the wave share and toughness, about a third fewer waves to threat 16, a threat-14 mutant's pools and loot weight, meat per kill matching, the turf's reputation per kill, crew trips; reputation from runs (not on death, not on neutral ground), the late-game pace, crew trips, the rate slider; the glut (its factor and price, a minute's sales, offline clearing, no glut on a short stock, the truck's text); START THREAT (the cap, a run starting there with a cold smoker and a late truck, the result line and time, the Map's dial and FIGHT's label); the Magic 8-Ball (free hire, lowest-reputation pick, saved, the hub countdown that waits for menus, B, a Shoggoth-driven run, the result screen leaving by itself, a death stopping it, the Map's switch and putting it away); the BALANCE menu (every knob, reaching the game, text, the hold model, locks, RESET and RESET ALL, saving and reading back, crafting costs per currency and set blueprints, the debug log header, change lines and journal, the panel's sliders, LOCK and RESET, Esc, the main menu); and the guide.
* `v076_test.tscn` (43 checks headless, 48 on a display) covers v0.7.6: its own save folder (importing a v0.7.5 save first); VSync on and no frame limit by default; both saved, read back, a limit that isn't offered and an older settings file; the ceiling they make (refresh rate, limit, VSync off), what counts as slow for the fire's step-down (48, or 80% of a lower limit), the FPS counter's colours; the debug log's settings line and the run summary's pacing note; the fire keeping real time at 480 fps; the Settings panel (the VSYNC switch, the FRAME LIMIT list, switches two to a row, the rows in order, fitting a 720-high screen with the debug-build note); and the guide. On a display it checks VSync reaches the window (or that the log says so when the driver can't switch it) and that a 30 fps limit holds.
* `v075_test.tscn` (56 checks) covers v0.7.5: its own save folder (importing a v0.7.4 save first); LIVE ULTRA as the default and a choice in Settings; a real run on LIVE ULTRA building every layer (fuel vapour, light, glow, scorch on the ground under the mutants, embers over the flame, the haze last), throwing embers and burning fuel, and stepping down to LIVE HIGH (layers gone, the setting remembered); embers rising, burning out and capped; the result screen's salvage count (no part names), its capped height, the leave button's key, Enter/Space/E (not straight away); the chef cat (free to hire, a pot at once, one at a time, letting it go; its brew the best a brute-force search finds, never more of an ingredient than you have, empty slots, the neutral market, no brewing without raw meat, the best-fitting sauce first, no brewing while sauce covers the meat; an hour offline; exactly 6% of sales; saved, older and broken saves; the CHEF tab, HIRE, LET THE CHEF GO twice); and the guide's new lines. `fire_demo.tscn -- check quality=3` checks the ULTRA layers on a display (fuel vapour along the jet, light, embers, the scorch's place, layers showing).
* `v074_test.tscn` (59 checks) covers v0.7.4's guide: its own save folder (importing a v0.7.3 save first); thirteen pages; that it names every lane (with how it plays, benefit and drawback), keystone, affix, behavior, quality, build, set (and its 4-piece bonus), fuel, still, attachment, mutant, destination, faction, recipe, ingredient, cut, upgrade, cat, lure, crew knack and mutator in the game; that its numbers follow the data (change the Shoggoth's fee or the tier gates and the pages change); every character in the game font; the BBCode (headings, bullets, steps, escaped brackets, tables) and the Markdown (contents links, blank lines before tables); `--write-wiki` from the command line writing nothing else; the repo's `WIKI.md` matching the game; the GUIDE button clear of the tabs and LOOT, the tab's page, page buttons, Page Down, Esc and F1, the Esc menu's GUIDE, F1 pausing a run, the main menu's GUIDE; the release publishing it and the download page linking it.
* `v073_test.tscn` (49 checks; run it with `--fixed-fps 60`) covers v0.7.3's Shoggoth Remote Control: its own save folder (importing a v0.7.2 save first); the settings (off and AUTO in a new game, the truck choices and stepper, the words for each, AUTO two levels under what the kit holds, saved and loaded, an older or broken save); the fee (exactly one cut in five, across drops of 2 and 3, nothing while you drive); R; a run it plays alone (kills, the truck at the threat set, one cut in five eaten, the result and its screen, the debug log's lines); the career journal and log; R and the HUD button handing the controls back and forth (your mouse and trigger back, banners, the share it drove, nothing while paused, a run you leave); the truck when hurt and never with it off; the Map tab's switch and truck setting and the FIGHT button's icon; and that the release workflow parses.
* `v072_test.tscn` (60 checks) covers v0.7.2: its own save folder (importing a v0.7.1 save first); crew parts marked with their own cat (two coats, two pictures) and never scrapped (one at a time, mass, the filter's SALVAGE NOW, SCRAP SHOWN, SCRAP JUNK, the details); the loot filter's defaults and older filters, qualities, slots, only upgrades (and a better quality at the same tier), behaviors, sets, the three quick picks, the filter in words, SALVAGE NOW (not locked parts or what you wear), the crew's salvage, the LOOT button and the panel's controls; the career journal (a new one with a new game, beside the save, play time, hub actions, a run in numbers, milestones, a crew trip, the economy line, nothing with saving off), the career log's sections and numbers, DUMP CAREER's file, an import bringing its journal, an older save's log, `--dump-career` from the command line leaving the save untouched, the Settings button, the debug-build warning, and the debug export.
* `v071_test.tscn` (46 checks) covers v0.7.1's debug log: its own save folder (importing a v0.7.0 save first); no log in headless runs unless asked; a session file named for the date, time and version with its header; lines on disk at once, time-stamped to the millisecond; the game folder from Godot; how a part is written; crafting, equipping, scrapping, locks, refining, the map, high fives, hiring, sending and the return of a cat, toasts and the economy line; push_error and push_warning, and a script error with its backtrace; a real run's start (the whole kit), snapshots and end, COPY RUN LOG with just that run; hits, elite kills, empty tanks, overheats and what killed you; the Settings switch, OPEN LOG FOLDER and COPY LAST RUN LOG, the result screen's buttons; the closing line, nothing after it, keeping the newest 30 files, the size cap, turning it off and on, and an unwritable folder.
* `v070_test.tscn` (101 checks) covers v0.7.0's cat crew:
  - its own save folder (importing a v0.6.10 save first); hiring the front cat for 300, 2,000 and 8,000, names and ids, a full crew of three, no hire without the Sprinkles or a cat; every coat has a knack;
  - one fighter per part: a cat's parts can't be scrapped or mass-scrapped and aren't free for anyone else, a cat can't take yours, a part moves between cats at home, equipping one takes it off a cat at home; once the cat is out its parts and tank mod can't be equipped, refined, moved or stripped, a saved loadout skips them, it can't be let go; TAKE ALL OFF and LET GO leave the parts in the stash;
  - a cat's kit: working it out leaves yours alone, bare paws hold about what the starter does, a shroud, a long nozzle, a bigger chassis and a second fuel each raise the factor they should and the threat held, and a full T3 kit holds far more;
  - the fitted model gives the lab's holds, more power holds more, the heat dial doesn't count, the odds and pace curves, longer trips bringing more but less a minute, SAFE; BEST FREE PARTS (never yours or another cat's, tank mods too);
  - expeditions: open destinations, set lengths, no deeper than your best; end, odds and kills set on leaving; a trip finishing offline banks its haul without touching your stats or smoker, toasts once and is read once; the same trip always ends the same way; a trip gone wrong (20–60%, an hour's rest for a 4-hour trip), resting, RECALL with a quarter of the haul;
  - the knacks over 6,000 kills each (meat, each material, ingredients, rare ingredients, set pieces, Mutagen below 15); the loot filter on crew salvage; the crew saved and loaded with kits and trips, and a broken save cleaned up;
  - the CREW tab: open spots, the counter's HIRE button with price and knack, the kit list, the picker's free parts and their tooltips, putting a part on, the planner, the length chips, SEND, the countdown and RECALL, the stash's cat marker, the tab title counting new reports, LET GO twice.
* `hub_test.tscn` now also tours the CREW tab (two cats hired, every slot picker), monkey-clicks it, and fails if any part ends up worn by two fighters.
* `v0610_test.tscn` (26 checks) covers v0.6.10: its own save folder (importing a v0.6.9 save first); Tab opening and closing the flamethrower sheet even with a button focused (and C not opening it while typing a name); heat (the curve, every tier's two-tank Heatsink kit overheating in 4–9 s, the starter in under 20 s, Insulated longer and hot fuels faster, cooling in a few seconds, and the lab's switch back to the old heat); a cat for each of the eight resources, the rare ones less common, each bringing its own resource, with art, and older saves' cats still valid; every set having a piece for all seven slots (105 in all) with its 2/3/4 bonuses, set pieces dropping in every slot, a set completed in its new slots, and claimed reputation rewards giving the new blueprints.
* `v069_test.tscn` (15 checks) covers v0.6.9's tongue fan without a display: its own save folder (importing a v0.6.8 save first), how many tongues each cone fires (none under 30°, 2 to 5 above), that they sit evenly inside the cone with gaps, that a fuel's spread changes their width not their number, and that the sim and shaders are wired up (Backdraft Ring keeps its ring).
* `dev/fire_cone_probe.tscn` measures how well the live fire fills a cone (it needs a display and `--fixed-fps 60`): `-- nozzle=nozzle_fan_t4 fuel=fuel_lard [q=1] [shot=/abs/f.png] [tongues=0]` prints how much of the cone the solid and faint flame cover, how much spills out, how far it reaches and its width along the range. With `check` it fails unless a wide cone's solid flame covers a third of it or more, spills under 15% and reaches 85–115% of the range.
* `v068_test.tscn` (26 checks) covers v0.6.8's part rows:
  - its own save folder, importing a v0.6.7 save first; the tier colours (and that they really are white, green, purple and gold), teal set pieces, green pips, and no part list colouring by quality any more;
  - a row's name without the quality word in its tier colour, the quality and lane on the second line, the font sizes, pips for T0 to T4, the four markers and the tooltip, the slot list without the equipped dot, empty slots, set pieces and keystones, and that a row is one clickable button;
  - every part in the game (186) fits its row in the real stash and slot list with markers showing; the stash, slot list and Workbench Refine list are built from the rows.
* `v067_test.tscn` (55 checks) covers v0.6.7:
  - its own save folder, importing a v0.6.6 save first;
  - locks: a locked part (or set piece) can't be scrapped, broken down or mass-scrapped but can be worn; locks save and load, and an old stray `locked` value isn't read as one;
  - mass scrap never takes worn, locked or loadout parts or keystones, its totals match what was added, it teaches lanes and breaks set pieces down for shards;
  - the loot filter by tier, by lane, both (a slot with no lane picked keeps all), the keep-set-pieces and keep-Malevolent toggles, keystones always kept, the toggles and RESET, extraction scrapping what fails (lanes and Library still learned), a death, the filter off, and save/load with bad values dropped;
  - the stash's show, tier, slot and lane filters, the two-press SCRAP SHOWN (and a filter change disarming it), the lock button, the LOOT FILTER panel and FAILS LOOT FILTER.
* `v066_test.tscn` (47 checks) covers v0.6.6's smoker:
  - its own save folder, importing a v0.6.5 save first; half speed between runs (180 s a batch, a run still 90 s);
  - between runs it loads itself, is half done at 90 s and puts the whole batch on the counter at 180 s (with a toast); batch after batch, a short last batch, a bigger smoker's bigger batch;
  - settling rounds over the whole batch; the hub doesn't top up mid-batch, and loading on top settles the smoked share first;
  - UNLOAD settles and pauses it until LOAD; a run settles the hub's share, tops up, smokes nothing in the hub meanwhile, and banks as before; a short run's rest goes back in to smoke; a run loads a paused smoker;
  - a death overcooks only the run's batch; an hour offline smokes 200 cuts in 5 batches, and 400 s leaves the third batch 22% done;
  - the part-smoked batch and the pause save and load, an older save loads with the smoker on, a cut-off run still overcooks; rate 0 is the old behaviour and rules files can set it;
  - the MEAT and Food Truck panels show the live bar, the half-speed note, the truck label's percentage and the paused state.
* `v065_test.tscn` (51 checks) covers v0.6.5's rig:
  - a build's own save folder, with the newest older save first; the new gun pieces are in the manifest at their sizes;
  - 1 to 4 tanks get the strap, twin or triple frame and sit in its bays (none outside a 1-3 bay frame);
  - the muzzle is exactly where v0.6.4 had it for every nozzle, and it doesn't recoil;
  - every part is bolted to the gun in the right order (the shroud under the receiver, the pump below it, the filter on top, the igniter under the nozzle, the hands last), and a starter kit leaves empty slots off;
  - the hose runs from the loaded tank to the gun's port, is drawn over the body and under the arm, follows a tank swap, the aim and the body's bob, stays clear of the face at every normal aim, and hides when the pig dies;
  - the gun follows the arm's recoil frames, the old wand is cut off every arm frame, and a rebuild leaves no stray nodes.
* `v064_test.tscn` (18 checks) covers v0.6.4:
  - a build's own save folder, with the newest older save offered first;
  - Rust Flats salvage and set pieces lean Molten (about 2.5x as often as on the Outskirts), no other map leans, crafted parts never do, and Rust Flats difficulty is unchanged;
  - a lean never changes how many dice a drop rolls, and gives Molten at most once per part;
  - the lab can switch a lean off or try one elsewhere (`Balance.DEST_AFFIX_LEAN`, rules files);
  - the map panel shows the lean on the Rust Flats and nowhere else.
* `v063_test.tscn` (20 checks) covers v0.6.3's screen options without a display:
  - the 1280 x 720 layout scales to any window and keeps 16:9;
  - the window sizes on offer, a size that doesn't fit falls back to the biggest that does, and the choice is saved;
  - F11 and Alt+Enter switch fullscreen (Enter alone doesn't);
  - the Settings panel row follows fullscreen;
  - a build's own save folder, with the newest older save offered first.
* `display_test.tscn` checks the real window (it needs a display):
  - the first window is the biggest that fits, and a chosen size applies;
  - the game is scaled to fill the window (x1.25, x1.5, x2), and mouse clicks land on the right button at every scale;
  - fullscreen and F11 work, the live fire lines up with the gun, and it saves screenshots.

  Run it as `godot --path . res://tests/display_test.tscn -- /abs/shot/dir`. Its fullscreen check needs a desktop with a window manager.
* `v062_test.tscn` (54 checks) has at least one check for each v0.6.2 fix. It covers:
  - reroll rungs across saves, the crash-safe save with its `.bak`, and unreadable or newer saves;
  - importing a v0.6.1 save, the drop gates and the keystone cap;
  - seeded jitter and the chain grid against a full scan;
  - the map curve text, the fight button fit and the shortened amounts;
  - upgrade affixes, the Loadout tab's lost mount, and Gauntlet arm and disarm;
  - the banked counts and a run cut off mid-fight;
  - the FPS readout under the status sheet;
  - real Gauntlet and abandon-after-extract runs.
* `state_test.tscn` (79 checks) covers:
  - stills, tanks and mounts, attachments and expansions;
  - crafting and scrapping (materials, never Energy Sprinkles), sets and Blueprint Shards, the Frost Napalm transform;
  - market fit, fads and cut preferences;
  - brewing, spoilage and the freezer;
  - the smoker, partial cooking, and death penalties;
  - truck sales and reputation unlocks;
  - cats and lures, idle vats and storage caps;
  - save/load and corrupt-save handling (v0.6.2: falls back to the `.bak`).
* `content_test.tscn` (41 checks) covers:
  - every content file loads cleanly and matches the original tables;
  - the loader rejects broken files with a clear message;
  - the Inspector shows the right fields for each kind and slot;
  - a brand-new effect and set written to disk roll, equip, transform, drop at their home, and vanish cleanly from saves when deleted.
* `v04_test.tscn` (about 270 checks) covers v0.4:
  - lanes, tiers and quality scaling (benefits only), keystones, retired-id migration and the v0.3 save import;
  - the reroll ladder, Optimize, Recalibrate and the Library, Mutate, Re-forge and lane blueprints;
  - loadouts (no cap, scrap locks, missing parts) and build codes;
  - Infested salvage, targeted loot, the Gauntlet board, and save/load of everything new;
  - then a sweep of short headless runs, one per lane, keystone, new fuel and new set, plus an Infested and a Gauntlet run, so every new combat rule runs. `-- quick` skips the sweep.
* `v06_test.tscn` (61 checks) covers v0.6 and v0.6.1 (Rust Flats growth, its own save folder, importing a v0.6 save): the FPS counter setting; the difficulty curve, tier unlocks, Infested from 22, no Malevolent salvage before it and better salvage with every Infested level, the still blueprint order, the gear taper and the new map growth; the retuned lanes, keystones and sets (and that every bonus text, the Pressure Cooker tooltip included, quotes its numbers and no bonus is empty); the lab's rules hook; and importing a v0.5 save.
* `v05_test.tscn` (44 checks) covers v0.5: every fuel's fire recipe (and that the fuels really differ), the colour-only fallback for new fuels, the FIRE EFFECTS setting, and importing a v0.4 save.
* `fire_demo.tscn` plays a real run with a scripted pig (can't die, never runs dry, sweeps its aim, swaps tanks) and, with `-- check`, checks the live fire: the nozzle is hot, the flame reaches its range, values stay finite, mutants are in the mask, old burn sprites are hidden, the fuel mix adds up. Options: `fuels=fuel_lard,fuel_napalm`, `key=key_gatling_drum`, `nozzle=nozzle_fan_t4` (v0.6.9), `quality=0|1|2`, `threat=10`, `swap=2.5`, `aim=sweep|still|up`, `caption=TEXT`, `shot=<png> at=<seconds>`. It needs a display and `--fixed-fps 60`. It also made the demo video.
* `hub_test.tscn` tours every tab, spot and sub-tab, then clicks random enabled buttons, including the game menu, status sheet and settings (default 600; add `-- clicks=1500` for more) to catch UI errors.
* `smoke_test.tscn` runs a bot through a real run, swapping tanks and managing heat, then extracts. Options: `-- strong`, `-- noextract`, `-- dest=rust_flats`, `-- beh=toxic` (the behavior on every strong part), `-- set=grease` (wear a full set).
* `shots.tscn` builds a mid-game save and screenshots every screen, including the menus, the status sheet and a run in progress. It needs a display.
* `dev/balance_lab.tscn` and `dev/progression_lab.tscn` are the balance lab (see **BALANCE_LAB.md**). They take `-- save=user://x.json` so they never touch your save.

All scripts load and run cleanly under Godot 4.7.2. The `.uid` files next to each script are part of the project (Godot 4.4+ convention); keep them alongside the scripts.

```
godot --headless --path . res://tests/state_test.tscn
godot --headless --path . res://tests/hub_test.tscn
godot --headless --path . --fixed-fps 60 res://tests/v04_test.tscn
godot --headless --path . --fixed-fps 60 res://tests/smoke_test.tscn -- strong dest=rust_flats
godot --headless --path . res://tests/v05_test.tscn
godot --headless --path . res://tests/v06_test.tscn
godot --headless --path . res://tests/v062_test.tscn
godot --headless --path . res://tests/v063_test.tscn
godot --headless --path . res://tests/v064_test.tscn
godot --headless --path . res://tests/v065_test.tscn
godot --headless --path . res://tests/v066_test.tscn
godot --headless --path . res://tests/v067_test.tscn
godot --headless --path . res://tests/v068_test.tscn
godot --headless --path . res://tests/v069_test.tscn
godot --headless --path . res://tests/v0610_test.tscn
godot --path . --fixed-fps 60 res://dev/fire_cone_probe.tscn -- nozzle=nozzle_bloom_t4 fuel=fuel_napalm check
godot --path . res://tests/display_test.tscn -- /abs/shot/dir
godot --path . --fixed-fps 60 res://tests/fire_demo.tscn -- check key=key_backdraft_ring fuels=fuel_rad
```

## Known limits

* **Live fire speed has only been measured in a software renderer**, which says nothing about real graphics chips. It should be light for any dedicated graphics card; on a weak laptop chip use LIVE HIGH or LIVE LOW (the game steps down by itself, a step at a time, if it can't keep 48 fps). CLASSIC brings back the old flame. To see what each setting costs on your machine, turn **VSYNC** off and watch the FPS counter.
* The live fire is visual only. Damage still uses the cone, so with a big horde the fire can look stopped by the front row while the cone still burns the mutants behind it.
* The main menu's pig still uses the old particle flame.

* All content is placeholder: the art, the sounds, and the numbers marked *proposed* in the spec.
* The 24 lanes and 8 keystones reuse the v0.3 part sprites, and Rad Syrup, Fryer Oil and Mutagen have recoloured placeholder sprites (ART_GUIDE.md lists them).
* The Gauntlet board is local to this computer. Every week's seed, destination and mutators are the same for everyone, so scores and build codes can be compared by hand, but there's no online leaderboard yet.
* Still attachments keep their v0.3 linear upgrades; archetype lanes cover gun parts and tank mods only (decision 1).
* There is no tutorial. Toasts and panel notes do the explaining.
* There is no music yet; the volume slider covers the sound effects.
* Balance and the economy have been checked by bots (thousands of lab runs and long-play careers), not yet by human long play. The career clock assumes a player who extracts sensibly and spends steadily; a careful player will be slower, a daring one faster. See **BALANCE_REPORT.md** for what is still outside the targets.
