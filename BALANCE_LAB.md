# Balance Lab: the tuning method

The balance lab answers one question over and over: **is any effect, set or combination much stronger (or weaker) than the others?** It does it by letting bots play the real game code thousands of times, headless and with visuals off, and measuring how far each build gets.

Results of the latest pass are in **BALANCE_REPORT.md**.

## What it measures

**Threat reached.** A bot plays a run with no extraction until the pig dies. The metric is the threat level it survived to (seconds ÷ 30). Mutant health, armour and shields grow 10–24% per threat level, so threat is a log scale of power: each extra level means the build handles mutants about 20% tougher.

**Equivalent damage.** Calibration runs give the reference build a pure damage boost (×1.5, ×2, ×3, ×4.5). Those runs convert any threat gain into "this is worth ×N damage", which is easier to tune with than threat levels. In the current game, about **3 threat levels = ×2 damage**.

**Paired seeds.** Every test reuses its baseline's seeds, so both runs face the same spawns and the noise mostly cancels. Six seeds per test detect differences of about ×1.2 damage.

## The bot

`dev/lab_bot.gd` (LabBot) plays every build by the same rules, so differences come from the build and not the pilot:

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

- `python3 tools/balance/tune.py try proposal.json` re-runs every isolation test that uses those effects, with the change applied in memory, and prints before and after. Nothing on disk changes.
- `python3 tools/balance/tune.py sweep variants.json [fuel,fuel]` compares several candidate proposals at once on one or two fuels: `{"label": proposal, ...}`. This is the quickest way to find a value.

`tools/balance/proposals/` holds the sweeps and proposals from the first pass. `proposal_v2.json` is the recommended set.

### 4. Commit

`python3 tools/balance/tune.py apply proposal.json` writes affix roll ranges and behavior mechanics into `content/effects/*.tres`. It keeps a `.bak` of each file and updates the number in the effect's description when the description quotes it. When it can't, it prints the description so you can fix the wording.

Edit the rest by hand, then run `tests/content_test.tscn`:

- set bonuses: Inspector, `content/sets/*.tres`;
- part and set-piece stats: `item_db.gd` and the set files;
- fuels: `fuel_db.gd`;
- anything in `balance.gd`.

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

## Files

| File | What it does |
|---|---|
| `dev/balance_lab.tscn` / `.gd` | Headless batch runner. Reads a JSON job list, writes one CSV row per run, resumes if interrupted, applies `overrides`, and dumps the content tables for the Python side (`-- dump=`). |
| `dev/lab_bot.gd` | The bot. |
| `dev/progression_lab.tscn` / `.gd` | The long-play bot (strategies at the top of the file). |
| `scripts/run/run.gd` etc. | `RunController.sim` turns off particles, numbers, sounds, banners, decals and shake, and seeds the run. Combat rules are untouched. About 50–150× real time. |
| `tools/balance/labcore.py` | Content dump, build helpers and the parallel runner (one Godot process per CPU; `LAB_PROCS` to change). |
| `tools/balance/experiments.py` | Isolation, three-tank, random-sample and verify suites. |
| `tools/balance/careers.py` | Long-play careers. |
| `tools/balance/analyze.py` | Calibration, paired statistics, flags, regression. |
| `tools/balance/tune.py` | score / try / apply. |
| `tools/balance/report.py` | Rebuilds BALANCE_REPORT.md and its charts from the results. |
| `tools/balance/results/` | The CSVs from the last pass. |

Lab runs never touch your save: every process gets `-- save=user://lab_save_*.json`.

## Running it on your machine

You need Python 3 with numpy, pandas, scipy and matplotlib, plus the Godot 4.7.2 executable.

```
set GODOT=C:\path\to\Godot_v4.7.2-stable_win64_console.exe     (Windows; use the _console exe)
python tools/balance/experiments.py isolate
python tools/balance/tune.py score
```

The first pass took about 4 hours on 2 CPU cores: isolate 40 min, multi and parts 15 min, sweeps and tries 40 min, sample 200 and verify 70 min, careers 70 min. More cores scale it almost linearly.
