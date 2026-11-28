# Godot build v0.9.70: four decisions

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

## Where things are

- Survey `survey/four0970`; brief `claude/design-brief-v0970-four-decisions.md`.
- Lab: `tools/balance/night0970.py` (explore, retry, final, report NAME); results `tools/balance/results/night0970_*`. `final1` is the final phase before the crawl fix (it holds the 18 cut-off runs).
- The crawl fix: `BurnStacks.MERGE_DT` and the merge in `BurnStacks.add`; `FLAG_PASSED` in `run_reactions.gd` (`_spatter`, `_inferno`, `_arc`). The lab's `debug2` job key prints lot counts while a run flies.
- Mutations: `content/effects/*.tres` (16). Clauses: `cloud_boss`, `explode_big`, `chill_bite`, `pent_boss`; `RunEffects.boss_area`, `blast(..., big)`; Chilling in `run.gd` `_bites`; Marked and Overkill in `run.gd`.
- Cracked Open: `Enemy.cracked` (applied in `apply_burn`), `x_crackstun` 2.0, `x_crackstun_at` 0.5, `x_crackstun_links` 4, `x_crackstun_boss` 0.15. Lab-only knobs: `x_crackstun_bossopen`, `x_crackstun_all`.
- Workbench: `Balance.BENCH_BAND`, `GameState.craft_weights`, `roll_craft_quality`. Refine: `GameState.quality_up_block`.
- Unused mechanics: `EffectMechanics.UNUSED`.
- Checks: `dev/save_check.tscn` (old saves), `dev/auto_career.tscn` (unattended career), `tools/run_tests.sh`. New test `tests/v0970_test.gd` (17 checks).
- Showroom: `tools/showroom/builds0970.json`.

## Open after this release

1. Bandolier Thermite is the weakest ad again (25.0 on the Showroom's seeds).
2. Most mutation clauses land well under the +1 target; Pent-Up, Backfire, Primed, Steady Aim, Culling and Deadeye are worth nothing on finished builds.
3. Cracked Open is 1 to 1.5 short of Lance and Tempered.
4. The seven orphan mechanics went to mutations only; none onto a weak exotic.
5. Still parked: balance (kit re-search, the pool of 60, the Saddle Tank ads, the tier walls) and art.
