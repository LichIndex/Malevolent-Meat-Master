# Balance report, v0.3 (2 November 2026)

**The v0.2 recommendations and two follow-up rounds are in, and the money now comes from the kitchen.**

- **The outliers are inside budget.** Spreading, Toxic and Volatile went from ×8–15 each to ×1.6–1.8, against a budget of ×1.25–2.0. Behavior pairs went from ×10–130 to ×1.6–2.7, and all four behaviors on one gun from ×430 to ×5. The Grease Fire and Foundry Rig 4-piece bonuses went from ×18 and ×31 to ×2.2 and ×2.9.
- **The nozzles are a real choice now.** All four sit at ×0.8–1.1 of the Fan Spreader, down from a spread of ×0.3–2.6. The two wide nozzles hit hard up close and run cooler.
- **Cooked meat earns 88% of all Energy Sprinkles** (median of 14 careers), up from about 5%. Scrapping a part gives materials only.
- **The pace held up to threat 20.** The median career got there in 1.76 hours (v0.2: 1.59), and 13 of 14 did within 15 runs (v0.2: 10). No career stalled early.
- **The late game levels off.** Careers top out at threat 21–25 (median 23), and only 2 of 14 reached threat 25 (v0.2: 8, carried by the broken effects). This is the main thing left; section 5 has the levers.

**How it was tested.** About 2,400 lab runs, two passes of 14 long-play careers (490 runs) and three rounds of economy careers. The method is in **BALANCE_LAB.md**, and all numbers come from `tools/balance/results/`. The v0.2 report is kept as **BALANCE_REPORT_v02.md**, with its results in `results/v02/`.

The same report, with interactive charts, is a shareable doc: https://claude.ai/artifact/U3WcyWQDnWcaVv4Af8fpoK

## How to read the numbers

- **Threat reached:** a bot plays the run with no extraction until the pig dies. Six paired seeds per test.
- **×N damage:** threat converted to an equivalent damage multiplier. On v0.3, **2.95 threat levels ≈ ×2 damage**, about the same as v0.2's 2.9.
- **The reference build** is the same as in v0.2. On Rendered Lard at the Outskirts it now reaches **threat 13.8** (v0.2: 9.9), because mutants are softer (section 1).
- **Budget:** what one roll or bonus should be worth. ×1.25–2.0 for a behavior, ×1.6–3.0 for a 4-piece set, ×0.85–1.25 for a nozzle against the Fan Spreader.

## 1. What changed

| Change | v0.2 | v0.3 |
|---|---|---|
| Spreading | 50% of stacks, each with a fresh full duration | 30% of stacks, **keeping their remaining time** |
| Toxic | 3 s cloud, radius 70 | 0.25 s, radius 35 |
| Volatile | 8 stacks, radius 80 | 1 stack, radius 60 |
| Grease Fire 3pc / 4pc | splash 4 stacks / bomb 12 (r 110) | splash 1 (r 30) / bomb 1 (r 60) |
| Foundry Rig 2pc, 3pc | +25% vs armour, each | +20% Thermite stack damage, each |
| Foundry Rig 4pc | slag 2 stacks a tick, 3 s, r 60 | 1 stack, 0.25 s, r 40 |
| Greasy | +15–35% Lard damage | +10–25% |
| Nozzle ranges | Pinhole 640, Bell 500, Blower 280, Shower 210 | 390, 360, 420, 410 |
| Wide nozzles (new) | none | Blower +80% damage within 220 and −20% heat; Shower +100% within 240 and −30% heat |
| Set nozzles | Grease Gun 430, Foundry Spout 580, Glacier Bell 470, Hellmouth Maw 450 | 400, 400, 420, 420 |
| Fuel damage | Rocket Hooch 1.7, Swamp Napalm 0.85 | 1.4, 1.0 |
| Mutant toughness (`MUTANT_POOL_MULT`, new) | ×1.0 | **×0.4** on every health, shield and armour pool |
| Tank-mod rolls | ignored (bug) | apply to the tank the mod sits on |

The changes went in over three rounds: the v0.2 proposal, a second round for the nozzles, Spreading and Foundry Rig, and a third for the death-triggered effects (section 4).

The toughness change was not in the v0.2 proposal. With every nerf applied, the starter rig died at threat 4 instead of v0.2's 6.6, and the first runs were a wall. At ×0.4 the starter reaches threat 6.6, the same as v0.2.

## 2. Effects, v0.2 against v0.3

![Every effect alone on the reference build, v0.2 and v0.3](tools/balance/results/charts/effects_v02_v03.png)

| Effect | v0.2 (median, range over fuels) | v0.3 | Budget |
|---|---|---|---|
| Spreading | ×14.5 (8.7–19.7) | ×1.58 (1.34–2.32) | ×1.25–2.0 |
| Toxic | ×9.8 (3.6–11.5) | ×1.76 (1.62–2.19) | ×1.25–2.0 |
| Volatile | ×7.95 (3.5–10.1) | ×1.79 (1.70–2.63) | ×1.25–2.0 |
| Chilling | ×1.30 | ×1.29 | ×1.25–2.0 |
| Two behaviors | ×9.8–130 | ×1.6–2.7 | ×1.5–3.0 |
| All four behaviors | ×432 | ×5.2 | |
| Foundry Rig 4pc | ×31 | ×2.92 | ×1.6–3.0 |
| Grease Fire 4pc / 3pc | ×18.4 / ×5.1 | ×2.16 / ×1.69 | ×1.6–3.0 / ×1.25–1.8 |
| Glacier Works 2 / 3 / 4pc | ×1.83 / 2.40 / 3.04 | ×1.40 / 1.91 / 2.50 | |
| Tesla Coilworks 2 / 3 / 4pc | ×1.13 / 1.26 / 1.68 | ×1.46 / 1.60 / 2.48 | |
| Hellmouth 4pc | ×2.65 | ×1.74 | |
| Foundry Rig 2 / 3pc | ×0.90 / 1.12 | ×0.92 / 1.11 | |
| Pinhole Jet / Rusty Bell | ×2.59 / 2.07 | ×0.87 / 1.09 | ×0.85–1.25 |
| Leaf Blower Horn / Shower Rose | ×0.36 / 0.31 | ×0.77 / 0.83 | ×0.85–1.25 |
| Greasy (per roll) | ×1.35 | ×1.10 | ×1.05–1.2 |

**What is left over.** Three fuel pairings sit above the band: Volatile and Toxic on Ion Gel (×2.6 and ×2.2) and Spreading on Swamp Napalm (×2.3). On every other fuel all three are inside it. Foundry Rig 4pc is at the top of its band (×2.9).

## 3. The meat economy

**Cooked meat now earns 88% of all Energy Sprinkles (median of 14 careers), up from about 5% in v0.2.** Scrapping parts gives materials only, and the kitchen, smoker and counter were scaled up so the meat business can carry progression.

### Where the money comes from

| Source | v0.2 | v0.3 (median, range over 14 careers) |
|---|---|---|
| Truck sales of cooked meat | about 5% | **88%** (79–96%) |
| Scrapped salvage | about 95% | 0% (scrapping gives materials) |
| Shoggoth (raw meat) | not tracked | 11% (2–20%) |
| Long-haired cats | not tracked | about 1% |

v0.2's share is truck sales divided by everything a career earned (spent plus still in the bank); the gap was almost all scrapped salvage.

### Pace

![Every career's best threat over game hours, v0.2 and v0.3](tools/balance/results/charts/careers_v02_v03.png)

| Milestone (best threat) | v0.2: median hours, careers that got there | v0.3 |
|---|---|---|
| 10 | 0.62 h, 11 of 14 | 0.60 h, 14 of 14 |
| 15 | 1.24 h, 11 of 14 | 1.19 h, 14 of 14 |
| 20 | 1.59 h, 10 of 14 | 1.76 h, 13 of 14 |
| 25 | 2.04 h, 8 of 14 | 2 of 14 |

Hours are game time including 4 minutes in the Smokehouse between runs. Seed-1 careers played 20 runs, so they include one 10-hour break after run 15. Seed-2 careers played 15 runs.

- **Strategy spread at threat 20:** 1.37 h (Napalm/Glacier) to 2.28 h (the min-maxer), against a median of 1.70 h. That is at most 1.34× the median; the target is 1.5×.
- **No early stalls:**
  - v0.2: three seed-2 careers spent 15 runs stuck at threat 6 after the same unlucky opening.
  - v0.3: every career passed threat 15, and 13 of 14 passed 20. The one that didn't (Napalm/Glacier, seed 2) reached 17.
- **The late game levels off.** Within 15 runs, careers top out at threat 21–25 (median 23); v0.2's reached 27–32 on broken effects. Only 2 of 14 reached threat 25. The careers that played 20 runs gained one or two levels after the 10-hour break, not more. Section 5 has the lever.

### The pipeline, by how deep the run went

| Threat reached | Raw cuts per run | Smoker size | Meat sales per run | Shoggoth per run | Counter level |
|---|---|---|---|---|---|
| 4–8 | 72 | 40 | ◆316 | ◆0 | 0 |
| 9–13 | 222 | 80 | ◆1,314 | ◆0 | 1 |
| 14–18 | 673 | 120 | ◆4,204 | ◆322 | 3 |
| 19–23 | 1,812 | 260 | ◆11,923 | ◆1,580 | 6 |
| 24–30 | 2,284 | 280 | ◆25,237 | ◆4,328 | 6 |

Medians over the 245 career runs. Raw meat is plentiful; the smoker (cuts cooked per run) and the counter (cuts sold per minute) are what you upgrade to turn more of it into money. Meat value grows +45% of base per threat level, so deeper runs pay far more per cut.

### What changed

| Knob (`balance.gd` / `world_db.gd`) | v0.2 | v0.3 |
|---|---|---|
| Scrapping a part | ◆ 35% of its cost | half its materials × quality, plus 1 + 2/tier Scrap Metal |
| `MEAT_VALUE_PER_THREAT` | +20% per level | +45% per level |
| `SMOKER_BASE` / `SMOKER_PER_LEVEL` | 20 / +10 | 40 / +40 |
| `BATCH_PORTIONS` (sauce per brew) | 20 | 60 |
| `SELL_INTERVAL` (counter level 0) | 30 s per cut | 10 s per cut |
| `FATIGUE_PER_CUT` / `_MAX` / recovery per hour | 2% / 60% / 10% | 1% / 30% / 20% |
| `SHOGGOTH_MULT` | 0.2× | 0.05× |
| Device upgrade cost growth | mostly ×1.7–2.5 per level (◆724k to max all) | mostly ×1.5–2.2 per level (◆293k) |
| `MUTANT_POOL_MULT` (new) | 1.0 | 0.4 |

Three rounds were played to get here (`tools/balance/proposals/` has no economy files; the values live in the scripts):

1. Salvage-only plus bigger kitchen numbers: starter runs died at threat 4. The nozzle and behavior nerfs had cut the starting rig's power, so `MUTANT_POOL_MULT` went in. At 0.4 the starter reaches threat 6.6, the same as v0.2's 6.6.
2. A faster counter fixed the early cash drought.
3. A bigger smoker and sauce batches, with a cheaper shoggoth, lifted meat from 55–75% to 87% of income.

## 4. The third round: death-triggered effects at the new toughness

With mutants at ×0.4 toughness, the second round's numbers left the three behaviors at ×2.1–3.0. Softer mutants die faster, so each kill-triggered splash or cloud finishes more neighbours and the chain runs further. (At the old toughness the same numbers measured ×1.65–2.17, `results/try_v3.csv`.)

A third round was swept at the new toughness (`proposals/sweep_v4.json` and `sweep_v4_grease3.json`) and applied as `proposals/proposal_v4.json`. "Before" and "after" are both full isolation runs, median over fuels:

| Change | Round 2 → round 3 | Before | After |
|---|---|---|---|
| Spreading | 50% of stacks → 30% | ×2.10 | ×1.58 |
| Toxic | 0.5 s cloud, r 40 → 0.25 s, r 35 | ×2.38 | ×1.76 |
| Volatile | 2 stacks → 1, r 60 | ×3.00 | ×1.79 |
| Behavior pairs | (follows from the three above) | ×2.6–5.0 | ×1.6–2.7 |
| All four behaviors | | ×10 | ×5.2 |
| Grease Fire 3pc | splash r 60 → r 30 | ×2.16 | ×1.69 |
| Grease Fire 4pc | bomb 2 stacks, r 70 → 1 stack, r 60 | ×3.79 | ×2.16 |

**What it did to the pace.** All 14 careers were played again on the new numbers (`results/careers.csv`; the round-2 careers are kept as `results/careers_v03_pre_v4.csv`):

| | Round 2 | Round 3 (final) |
|---|---|---|
| Threat 10 / 15 / 20 (median hours) | 0.67 / 1.22 / 1.70 | 0.60 / 1.19 / 1.76 |
| Careers that reached threat 20 | 12 of 14 | 13 of 14 |
| Careers that reached threat 25 | 9 of 14 | 2 of 14 |
| Best threat within 15 runs (median) | 24 | 23 |
| Meat share of income | 87% | 88% |

Up to threat 20 nothing moved beyond the noise, so the toughness stays at ×0.4. The top end lost one to two threat levels, about what the behaviors lost: roughly ×1.5 damage, which is worth 1.7 threat levels.

The player-facing texts were updated with it (Toxic: "a quarter second"; Volatile and the Grease Bomb: 1 stack), along with `tests/content_test.gd`. The effect summaries in tooltips and in CONTENT_CATALOG.md now print "1 stack" and "0.25 s" correctly.

## 5. Still open

- **The late-game ceiling.** Mutant pools grow ×1.10–1.24 per threat level, compounding, and past about threat 22 the bots' gear stops keeping up. The effects are no longer the lever. Two that would be:
  - slow pool growth above threat 20 (for example, half the per-level growth past 20);
  - make high-tier and high-quality parts drop more often at high threat.
- **Three fuel spikes** (section 2): Volatile and Toxic on Ion Gel, Spreading on Swamp Napalm.
- **Dead stats.** Cooled and Smooth still do nothing on a one-tank gun (×1.00), and Pressurized, Bulging and Boggy are worth ×0.93–1.03 a roll. The v0.2 options still apply: make heat and flow matter with one tank, let fuel-line tiers add regen, or retarget the fuel-specific affixes at their fuel's weak layer.
- **Foundry Rig 2pc and 3pc are weak** (×0.92 and ×1.11). The +20% stack damage does not show on the reference build. Try +35%, or move the 4pc's power down into them.
- **Long-haired cats earn about 1% of income.** At the moment they are flavour. If they should matter, their payout per cat is the lever.
- **Same mechanics never stack.** Behaviors and set bonuses still merge by taking the maximum of each mechanic. The new Flamethrower sheet now says so ("strongest counts").

## 6. How to repeat

- **Effects:** `python3 tools/balance/experiments.py isolate`, then `python3 tools/balance/tune.py score` (about 40 minutes on 2 cores).
- **A proposal:** `python3 tools/balance/tune.py try <proposal.json>` measures it in memory. `tune.py apply <proposal.json>` writes it into the game files and keeps `.bak` copies.
- **Careers and the economy:** `python3 tools/balance/careers.py 20 2`, then `python3 tools/balance/economy.py tools/balance/results/careers.csv tools/balance/results/careers_v02.csv` for income shares, milestones and the pipeline (about 70 minutes).
- **Charts:** `python3 tools/balance/charts_v03.py`.
