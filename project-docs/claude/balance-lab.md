# Balance Lab: the tuning method

The balance lab answers one question over and over: **is any effect, set or combination much stronger (or weaker) than the others?** It does it by letting bots play the real game code thousands of times, headless and with visuals off, and measuring how far each build gets.

Results of the latest pass are in **BALANCE_REPORT.md**.

## What it measures

**Threat reached.** A bot plays a run with no extraction until the pig dies. The metric is the threat level it survived to (seconds ÷ 30). Mutant health, armour and shields grow 10–24% per threat level, so threat is a log scale of power: each extra level means the build handles mutants about 20% tougher.

**Equivalent damage.** Calibration runs give the reference build a pure damage boost (×1.5, ×2, ×3, ×4.5). Those runs convert any threat gain into "this is worth ×N damage", which is easier to tune with than threat levels. In the current game, about **3 threat levels = ×2 damage**.

**Paired seeds.** Every test reuses its baseline's seeds, so both runs face the same spawns and the noise mostly cancels. Six seeds per test detect differences of about ×1.2 damage.

## The bot

`scripts/run/lab_bot.gd` (LabBot; v0.7.3 moved it into the game, where it also drives Shoggoth Remote Control) plays every build by the same rules, so differences come from the build and not the pilot:

- **Aim:** it aims where the cone covers the most urgent mutants. The closest to the pig matter most.
- **Fire:** it ignores mutants already burning to death and only fires when the cone holds one that isn't. Its pending-damage check covers every stack until the mutant would reach the pig. The effect is tapping instead of wasting fuel.
- **Tanks:** it picks the tank that hurts what's coming most (shield, armour or meat) and swaps when another tank is 50% better or the active one runs dry.
- **Heat:** it vents before the 80% warning (which costs 30% flow) and resumes at 45%. It pushes to 97% only when a mutant is about to reach the pig, and it never overheats.
- **Fuel:** with one tank it refills to 40% before firing again. If a mutant is close, it fires once the tank holds 15%, so it doesn't waste the regen delay on 5-unit trickles.

These rules were picked by testing variants on six different builds (see the report). Every knob can be overridden per job with `"bot": {...}` if you want to see how a build does under a different playstyle.

## The loop

```
          measure                 score                    try                    commit
experiments.py isolate  ->  tune.py score  ->  tune.py try proposals.json  ->  tune.py apply proposals.json
     (~25 min)              flags + guesses       re-tests only those          edits content/effects/*.tres
                                                  effects, no file edits
                                    ^                                               |
                                    +----- experiments.py sample + careers.py <-----+
                                           (combos and long play, after each round)
```

### 1. Measure: isolation

`python3 tools/balance/experiments.py isolate` puts one change at a time on a fixed **reference build**: Tuned Firehose / Fan Spreader / Strap Frame / Bilge / Road Flare / Charcoal / Radiator, one tank, still 5 / tank 4, Tire-Rubber Plate.

- **Fuels:** every fuel at every destination.
- **Affixes:** three Malevolent average rolls stacked on three parts, tested with every fuel the affix applies to, at that fuel's home destination.
- **Behaviors:** one part each, on every fuel, plus pairs and all four together.
- **Sets:** 2, 3 and 4 pieces, on their own fuel at home. Hellmouth is tested on every fuel.
- **Nozzles and still attachments.**

`python3 tools/balance/experiments.py multi` repeats the affixes and behaviors on a **three-tank** version, because heat and tank capacity only matter when the pig rotates tanks. It also stretches the calibration to ×8 and ×16. `experiments.py parts` measures every part upgrade per slot.

### 2. Score: flags and first guesses

`python3 tools/balance/tune.py score` turns every test into a paired gain over its baseline. It converts that gain into equivalent damage, and for affixes divides it **per roll**. Then it checks each effect two ways.

**1. Against a budget:** what one effect of that rarity should be worth on the reference build. These are design targets; edit `BUDGET` in `analyze.py` when the intent changes.

| Category | Budget (equivalent damage) |
|---|---|
| Affix, per Malevolent average roll | ×1.05 – ×1.20 |
| Behavior (rare roll) | ×1.25 – ×2.0 |
| Two or more behaviors | ×1.5 – ×3.0 |
| Set 2pc / 3pc / 4pc (whole package) | ×1.1–1.4 / ×1.25–1.8 / ×1.6–3.0 |
| Nozzle vs the Fan Spreader | ×0.85 – ×1.25 (sidegrades) |
| Still attachment, two sub-slots at level 3 | ×1.05 – ×1.4 |

**2. Against its peers:** more than 1.25× above or 0.8× below its category's median. When a whole category is off budget, the budget's middle is used instead.

| Flag | Rule |
|---|---|
| **STRONG** | above budget, or ≥ 1.25× its peers, with p < 0.05 |
| **WEAK** | below budget, or ≤ 0.8× its peers with p < 0.05 |
| **NO EFFECT** | exactly the baseline's result on every seed: the stat never matters for that build |

For each flagged effect it writes a first guess to `results/suggestions.json`:

- **Affixes:** the roll range is scaled so the per-roll gain lands on the median. Gains are roughly linear in log-damage for small changes.
- **Behaviors and sets:** it gives the power multiplier to aim for. Pick the knob yourself (stacks, share, radius, chance).

### 3. Try: re-test with overrides

Write the change as a proposal, in the lab's override format. It can touch behaviors, affixes, set bonuses, any part or set piece's numbers, and fuels:

```json
{"behaviors": {"spread": {"spread_share": 0.15}},
 "affixes":   {"greasy": {"min": 0.10, "max": 0.25}},
 "sets":      {"grease": {"4": {"mechanics": {"explode_stacks": 2}}}},
 "parts":     {"nozzle_blower": {"range": 420}, "grease_gun": {"range": 400}},
 "fuels":     {"fuel_hooch": {"dmg": 1.4}}}
```

- `python3 tools/balance/tune.py try proposal.json` re-runs every isolation test that uses those effects, with the change applied in memory, and prints before and after. Nothing on disk changes. When the proposal also changes a fuel, that fuel's baselines are re-run too, and its effect tests are paired against the new baseline, so a fuel nerf doesn't make every effect on that fuel look weaker.
- `python3 tools/balance/tune.py sweep variants.json [fuel,fuel]` compares several candidate proposals at once on one or two fuels: `{"label": proposal, ...}`. This is the quickest way to find a value.

`tools/balance/proposals/` holds the sweeps and proposals. `proposal_v3.json` is what v0.3 ships with (v2 plus the second round: Spreading keeps remaining burn time, Foundry 4pc, nozzle ranges and the wide-nozzle bonus). `sweep_v3_*.json` are the sweeps that picked those numbers. `proposal_v4.json` is the third round, applied on top of v3 (death-triggered effects at the new toughness; picked by `sweep_v4.json` and `sweep_v4_grease3.json`, see the report's section 4).

### 4. Commit

`python3 tools/balance/tune.py apply proposal.json` writes the whole proposal into the game files and keeps a `.bak` next to each file it touches:

- affix roll ranges and behavior mechanics → `content/effects/*.tres`. It updates the number in the effect's description when the description quotes it; when it can't, it prints the description so you can fix the wording.
- set bonuses (stats, mechanics, and the bonus `text` if the proposal gives one) → `content/sets/*.tres`;
- plain parts → `scripts/data/item_db.gd`; set pieces (`range` becomes the piece's `reach`) → their set file;
- fuels → `scripts/data/fuel_db.gd`.

Anything in `balance.gd` is still a hand edit. Then run `tests/content_test.tscn`; it pins a few headline numbers (Volatile's stacks, Grease Bomb), so update those checks when you change them on purpose.

### 5. Check combinations and long play

After each round:

- `python3 tools/balance/experiments.py sample [N] [proposal.json]` plays N random late-game builds: real affix and behavior rolls, set pieces, 1–3 tanks and a random destination. A proposal plays them under that change, which is how you hunt for the *next* outlier after fixing the worst one. Then it re-tests the top 20 and bottom 5 with four fresh seeds.
  - `analyze.regress()` fits threat to firepower, destination, fuels and every effect.
  - The coefficients show what each effect is worth inside full builds.
  - A build that beats its prediction by **more than 3 threat levels (about ×2 damage) after re-testing** is a synergy outlier, and you go and find out why.
- `python3 tools/balance/careers.py [runs] [seeds]` plays whole careers from a fresh save with seven strategies. The career bot calls the truck at a push target per destination: +2 threat after a run where the pig took no hits, +1 after one where it did, and 2 below the death threat after a death, capped at threat 30 (`PUSH_CAP`).
  - The strategies are: lard/grease, thermite/foundry, ion/tesla, napalm/glacier, hooch/hellmouth, three tanks, and a min-maxer.
  - Each career plays runs, makes hub decisions and lets hub time pass.
  - **Target:** no strategy should reach a threat milestone more than 1.5× faster than the median strategy.

### 6. Economy

The careers also log where every Energy Sprinkle came from (truck sales, the shoggoth, cats) and how the meat pipeline keeps up (raw cuts per run, smoker size, counter level, cooked stock). `economy.py` turns that into a table:

```
python3 tools/balance/careers.py 20 2
python3 tools/balance/economy.py tools/balance/results/careers.csv tools/balance/results/careers_v02.csv
```

It prints, per career, the income shares and the hours to threat 10/15/20/25, then the same milestones for the reference file (the v0.2 careers), then the pipeline run by run. The v0.3 targets:

- cooked meat is at least 70% of all income, the shoggoth at most 20%, cats about 5%;
- careers reach threat 10, 15 and 20 at roughly the v0.2 pace;
- no strategy is more than 1.5× slower to threat 20 than the median.

The knobs are in the README's tuning cheatsheet (Income). `SMOKER_*`, `BATCH_PORTIONS` and the counter speed decide how much of the raw meat becomes money (v0.6.6: `SMOKER_IDLE_RATE` is the smoker's speed between runs as a share of the in-run speed, 0.5; the career bot's 4-minute hub turns and 10-hour breaks now smoke too, and a rules file with `{"SMOKER_IDLE_RATE": 0.0}` gives the old behaviour for a comparison); `MEAT_VALUE_PER_THREAT` decides how fast income grows as you push deeper.

### 7. v0.4: lanes, keystones and the endgame farm

`tools/balance/archetypes.py` measures the archetype system against an endgame reference:

```
python3 tools/balance/archetypes.py lanes          # every lane and keystone swapped into the reference, run to death
python3 tools/balance/archetypes.py tune tune_v04c  # a tuning round (variants with overrides, no files changed)
python3 tools/balance/archetypes.py farm           # Infested runs with a farming build
python3 tools/balance/archetypes.py report         # tables from the saved CSVs, plus the farm model
```

- **The reference** is an all-T4 Tuned kit with no affixes, on the first lane of every slot (Gusher, Lance, Rack, Booster, Smoulder, Distiller, Heatsink, Jerrycan), two tanks (Rendered Lard + Thermite Slurry), Fridge-Door Cuirass, at the Outskirts. Runs start at threat 12 (`start_threat`) and play until the pig dies.
- **Each variant swaps one slot** to another lane or a keystone, so its depth compares straight against the reference.
- **Target:** every lane within ±1.5 threat levels of the reference (about ×1.4 damage either way). Keystones may sit up to +2 above, since they're rare, but never far below.
- **The bite test** reads the same rows: a drawback should show in `uptime`, `cooling` or `dry` (for example Insulated's slow cooling shows as time spent cooling).
- **Tuning rounds** use overrides. `"archetypes"` and `"keystones"` overrides replace a lane's `primary_mult`, `lines` or `mechanics` for that job only. The `TUNE*` tables at the top of the script are the rounds this pass ran.
- **The farm** starts a Mutated T4 build at threat 24 and plays into Infested levels. It records salvage per run, the quality mix (`sal_q`), T4 drops, keystones and Mutagen. `farm_model()` turns that into a Monte Carlo of "Infested runs until every slot has its lane at Mutated or better, three of them Malevolent", with the player picking the featured slot each day.

Job keys added for v0.4: `start_threat`, `gauntlet`, `upgrades` (e.g. `{"workbench": 5}`), and a 5th item-spec entry `{"lane": "fan", "tier": 4}` for set pieces. New result columns: `mutagen`, `mutators`, `sal_q`, `sal_t4`, `sal_keys`, `sal_sets`, `fried`, `lanes`.

### 8. v0.6: whole builds, the difficulty curve and the career clock

v0.6 tuned the game against two specs: **a ~6 hour career to the top tier of gear plus ~2 hours of 22+ farming to a 90%-of-ideal loadout**, and **every distinct build's optimal loadout within 20% power of the others**. That needed three new tools, a way to try any balance number without editing files, and fixes to both bots.

**Rules overrides.** The numbers the pass tuned are `static var`s in `scripts/data/balance.gd` (plus `EndgameDB.INFESTED_FROM`), so `Balance.apply_rules({...})` changes them in memory. A key that isn't a static var there (a typo, or a `const`) is skipped with a warning (v0.6.2; it used to be ignored silently). Lab jobs take them as `"overrides": {"rules": {...}}`; the career bot takes `rules=/abs/rules.json`; `careers.py runs seeds tag strategies rules.json` passes it on. `tools/balance/proposals_v06/` holds every rules file and proposal this pass ran (`rules_v1a` ... `rules_v7`, `rules_farm_k2`, `prop_A` ... `prop_F`, and the `var_*` local searches).

| Rule | What it does |
|---|---|
| `CURVE` | the difficulty curve: `[[up to threat, factor per level], ...]` on every mutant pool, on top of the map's growth |
| `TIER_UNLOCK` | best threat (crafting) and run threat (salvage) that open T2, T3 and T4 |
| `DEST_GROWTH` | per-map growth overrides (the shipped values are baked into `world_db.gd`) |
| `DEST_AFFIX_LEAN` | v0.6.4: per-map salvage affix leans, `{"rust_flats": {"molten": 5.0}}` (`{}` for a map = no lean; shipped values in `world_db.gd`) |
| `GROWTH_BONUS` | added to every map's growth |
| `SPAWN_INTERVAL_*`, `PACK_CHANCE_*`, `ELITE_*` | the waves |
| `GEAR_TAPER_*`, `SALVAGE_*`, `PRE_INFESTED_MAX_QUALITY`, `INFESTED_QUALITY_PER_LEVEL` | drops (the last: extra salvage quality per Infested level) |
| `COOKER_TIME`, `COOKER_FLOW`, `COOKER_CD` | the Boiler Room 4-piece's Pressure Cooker window |
| `GEAR_COST_MULT`, `STILL_COST_MULT`, `UPGRADE_COST_MULT`, `QUALITY_UPGRADE_MULT` | Energy Sprinkle prices |

`python3 tools/balance/bake_v06.py proposal.json` writes a proposal (rules, sets, lanes, keystones, fuels, and the player-facing `texts`) into the game files and keeps `.bak` copies.

**`builds.py`: whole builds.** A *build* is a complete endgame loadout around one set: four set pieces on the lanes the build wants, lane parts in the other three slots, one keystone, tank mods, fuels and a home map. Every part is T4 Malevolent with three chosen affixes at 90% of their range, and every build gets the same infrastructure (stills 8/8, attachments at level 3, Fridge-Door Cuirass), so builds differ only in what they are. The 15 builds (one per set) cover all five archetypes, all seven fuels, all four maps and all eight keystones; they are the `BUILDS` table.

```
python3 tools/balance/builds.py builds final 6 - all 16          # 15 builds x 6 seeds, from threat 16 to death
python3 tools/balance/builds.py calib final - 16 grease_bomber    # damage x0.83 / x1.2 / x1.44 on one build
python3 tools/balance/builds.py variants r1 proposals_v06/var_r1.json - 16 6   # local search (overrides file or -)
python3 tools/balance/builds.py ladder k123 proposals_v06/ladder_k123.json v06            # stage kits
python3 tools/balance/report_v06.py builds results/builds_final.csv results/calib_final.csv
python3 tools/balance/builds.py kits replay "tools/balance/work/careers_x_*_end.json" outskirts,rust_flats 14 4   # v0.6.4: careers' own kits
```

- **Power.** Threat reached is a log scale of power. `calib` measures how many levels x1.2 damage buys at the depth the builds die at; the report turns each build's paired gap to the per-seed median into a power ratio. Past threat 22 every level adds a mutator, so the endgame is steep: on the shipped curve **2.42 levels per doubling of damage** (`results/calib_final.csv`), so x1.2 power is 0.64 levels and +-10% about +-0.33. The runs are deterministic for a given seed and content, so a build whose content didn't change keeps its numbers, and a tuning round only reruns the builds it touched.
- **Common random numbers.** Spawns and Infested mutators now draw from their own seeded generators (`spawn_rng`, `mut_rng` in `run.gd`), so every build meets the same horde and the same mutators on a seed. Gameplay is unchanged; paired gaps got about twice as precise. v0.6.2 moves the last horde randomness onto the seed too: mutant speed jitter draws from its own `jitter_rng` (seeded like the global generator it used), and Burning Man's rolls from the pig's own seeded generator. Before, Pit Boss builds (Burning Man) put the global generator out of step, so their mutants' speeds differed from other builds' on the same seed. v0.6.2's numbers on a seed therefore differ a little from v0.6.1's.
- **Career kits (v0.6.4).** Every career writes its worn kit, in the lab's job format, when it first reaches threat 20 and when it ends (`tools/balance/work/<tag>_<strategy>_<seed>_t20.json` and `_end.json`; `progression_lab.gd` takes `kits=/abs/prefix`). `builds.py kits` replays them on any maps from any start threat, so a career's real kit (random affixes, behaviors, its own stills and upgrades) can be compared with the lab's ideal kits, or edited (for example Molten put on every part) and replayed. `results/kits_v064/` keeps the kits behind BALANCE_REPORT section 0b.
- **Careers aren't replayable.** Two careers on the same seed and the same code part ways after a few runs (something outside the seeded generators feeds the hub turn; not tracked down), so a career is one sample, not a paired comparison. Compare arms of several careers each, and expect one career to be good to about ±1.5 h at threat 22.
- **Variants** swap a slot's lane (`"swap": {"nozzle": "lance"}`), drop or change the keystone (`"key": null`), change fuels, map (`"dest"`), roll (`"roll": 0.5`), quality (`"quality": 3`, `"slot_quality": {...}`), affixes (`"aff": [...]`), part behaviors (`"behaviors": {"nozzle": "spread"}`, v0.6.4) or add overrides. That is how the local searches (is this build's keystone helping? is Insulated a trap?) and the 90%-of-ideal check were run.
- **The ladder** runs fixed stage kits (starter, T1 Tuned, T2, T3, T3 Mutated, T4, T4 Mutated, ideal) to death under candidate rules: the fastest way to see what a difficulty curve does to each stage of a career.

**`timeline.py`: the career clock.** Milestones in **play hours** (runs plus hub time, without the 10-hour offline breaks between sessions): best threat 6 / 12 / 18 / 22, **T4 kit** (every gun slot and every mounted tank's mod T4), **top tier** (T4 kit and threat 22), **optimized** (top tier, every slot Mutated or better and all but two Malevolent; the lab measured that kit at about 90% of the ideal's power) and **farm** (optimized minus top tier). The career CSV gained `play_h`, `t4_slots`, `kit_slots`, `tier_mean`, `q_mean`, `mal_slots`, `mut_slots`, `low_slots` (the slots still below T4), and what each run found (`sal_n`, `sal_t4`, `sal_t4mut`, `sal_mal`).

**Bot fixes (they changed the measurements).**

- **Heat dial.** The career bot turned the destination heat dial up from best threat 12 (+0.03 growth per notch). At dial 4 every pool grew x1.29 a level instead of x1.17, which put a wall at about threat 21 in every career, in v0.4/v0.5 too. A player climbing for depth leaves the dial at 0, so now does the bot (`DIAL_FROM`).
- **Crafting loop.** It crafted T4 parts that its power estimate then rated below the T3 Malevolent part already worn, scrapped them and crafted them again: up to ◆475,000 per career. It now only crafts a part that would be put on (at the Workbench's most likely quality), and never re-crafts a base at the same Workbench level.
- **Tier nudge.** Each tier counts 6% on top of the power estimate, so the bot moves to T4 when it is close, as a player chasing the endgame does.
- **Pushing.** After a death it farms two extractions at the safer target before pushing again (a death loses the run's salvage and meat).
- **One-fuel chassis** are never put on by multi-tank strategies (the power estimate liked Saddle Tank; the lab says two tanks win), and the bot never trades its second tank mount for a set piece (a one-mount set chassis cost one career ~2 hours).
- **Set pieces keep the tier they were made at**, so the bot now re-crafts each piece of its target set once a new tier opens (it used to wear a T2 Grease Gun at threat 21).
- **Growing new parts (the last fix of the pass).** A new T4 part arrives at the Workbench's quality, below the Mutated or Malevolent T3 part it should replace, and a re-crafted set piece rolls a random lane, so every career kept one or two T2/T3 slots for hours (one wore a T1 set chassis at hour 6 because its T4 copy rolled a one-tank lane). The bot now crafts the highest open tier first, judges a new part at the quality it will be raised to, re-forges set pieces into the lane it likes (a two-tank lane for chassis), raises the new part's quality until it wins the slot, and never scraps it meanwhile (`_grow_parts`). With this, threat 22 came 1–3 hours sooner in three of four careers and the "T4 kit" milestone started to mean what it says.
- **Re-forging into known lanes (v0.6.1).** A re-forge needs the target lane's blueprint, so a T4 set chassis that rolled Saddle Tank waited forever for a Rack blueprint the bot never learned; one Thermite career kept a T2 chassis for five hours. The bot now re-forges into the best lane it actually knows (liked lanes, then the worn part's, then any; never a one-tank chassis for a two-tank strategy), `_reforge_lane`.
- **Following the build (v0.6.4).** The power estimate can't see lane mechanics or set bonuses, and it liked Fan nozzles, Vent shrouds and Carousel chassis. A Thermite career wore a T3 Fan nozzle and a T3 Vent shroud for hours over the T4 Malevolent Lance and Insulated Foundry pieces it had grown, so its T4 kit never completed. Two changes. Each of the four career strategies now names every lane of its endgame build (Grease Bomber, Foundry Furnace, Arc Lancer, Frost Miser in `builds.py`) before its older tastes; before, Thermite named three slots and Lard three others. And after the estimate has picked, `_wear_build` puts on a stash part that is a sure step up for a player following the build: at least the worn part's tier and quality, and either a higher tier in the same lane or a lane the strategy likes better. Target-set pieces stay target-set pieces. The career logs print a `WEAR_BUILD` line each time it overrules the estimate.
- **A game bug the careers found.** One Napalm career sat at threat 12 for four hours on Lard alone: Sewer Delta offered Fryer Oil's still blueprint (threat 12) before Swamp Napalm's (threat 4) because fuels load in file order. `GameState.blueprint_for_dest` now offers the easiest one first.
- **Gear first in the farm phase.** Once Infested is open (best threat 22), quality upgrades on the kit (and on parts being grown) outrank facilities and stills (`_farming`). Before this the bot spent ~◆15,000 on gear in two hours of 22+ play and the rest on the Smokehouse, which is not how anyone farms an endgame loadout.
- **lard_grease** now runs Lard + Rocket Hooch: with one tank it stalls well short of the endgame.
- **Heat riding (LabBot).** Afterburner and Fever Grip keep the gun in the 80-95% band, a ready Pressure Cooker may hit 100%, Running Hot stays above 50%. Before, the bot stopped at 79% and these effects never fired.
- **Speed.** The career bot no longer writes the save file on every purchase (`GameState.autosave = false`): careers run about 10x faster. Chain and spread now find neighbours with a set instead of array scans (Tesla 4-piece runs went from 140 s to normal).

## Files

| File | What it does |
|---|---|
| `dev/balance_lab.tscn` / `.gd` | Headless batch runner. Reads a JSON job list, writes one CSV row per run, resumes if interrupted, applies `overrides`, and dumps the content tables for the Python side (`-- dump=`). |
| `scripts/run/lab_bot.gd` | The bot (also the Shoggoth Remote Control pilot since v0.7.3). |
| `dev/progression_lab.tscn` / `.gd` | The long-play bot (strategies at the top of the file). |
| `scripts/run/run.gd` etc. | `RunController.sim` turns off particles, numbers, sounds, banners, decals and shake, and seeds the run. Combat rules are untouched. About 50–150× real time. |
| `tools/balance/labcore.py` | Content dump, build helpers and the parallel runner (one Godot process per CPU; `LAB_PROCS` to change). |
| `tools/balance/experiments.py` | Isolation, three-tank, random-sample and verify suites. |
| `tools/balance/careers.py` | Long-play careers. |
| `tools/balance/archetypes.py` | v0.4: the lane and keystone suite, tuning rounds, and the endgame farm with its runs-to-optimal model. |
| `tools/balance/builds.py` | v0.6: the 15-build roster, damage calibration, variants (local search), the stage ladder. |
| `tools/balance/timeline.py` | v0.6: career milestones in play hours. |
| `tools/balance/report_v06.py` | v0.6: the report's markdown tables from the CSVs. |
| `tools/balance/bake_v06.py` | v0.6: writes a proposal into the game files. |
| `tools/balance/crew_fit.py` | v0.7.0: the stage kits with one slot back to starter (`run`), and the fit of the cat crew's hold model on them (`fit`, via `dev/crew_metrics.tscn`). |
| `tools/balance/proposals_v06/` | v0.6: every rules file, proposal and variant set this pass ran. |
| `tools/balance/analyze.py` | Calibration, paired statistics, flags, regression. |
| `tools/balance/tune.py` | score / try / sweep / apply. |
| `tools/balance/economy.py` | Income sources, milestones and the meat pipeline for career runs. |
| `tools/balance/report.py` | The v0.2 report's charts and numbers (`results/v02/`). |
| `tools/balance/charts_v03.py` | The v0.3 report's charts: every effect in v0.2 against v0.3, and the careers side by side. |
| `tools/balance/results/` | The CSVs from the last pass. `careers_v02.csv` is kept as the economy reference, the `*_v03_pre_v4.csv` files are the pass before the third round, and `v02/` holds the whole v0.2 pass. |

Lab runs never touch your save: every process gets `-- save=user://lab_save_*.json`.

## Running it on your machine

You need Python 3 with numpy, pandas, scipy and matplotlib, plus the Godot 4.7.2 executable.

```
set GODOT=C:\path\to\Godot_v4.7.2-stable_win64_console.exe     (Windows; use the _console exe)
python tools/balance/experiments.py isolate
python tools/balance/tune.py score
```

On 2 CPU cores, the first pass (v0.2) took about 4 hours: isolate 40 min, multi and parts 15 min, sweeps and tries 40 min, sample 200 and verify 70 min, careers 70 min.

The v0.3 round took about 6.5 hours: four passes of careers (about 50–70 min each), two isolate runs (about 30 min each), and about 950 sweep and try runs (80 min). More cores scale it almost linearly.
