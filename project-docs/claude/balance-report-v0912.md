# v0.9.12 balance and economy check: for approval

v0.9.10 put the economy defaults in without a balance pass, and v0.9.11 and v0.9.12 added the per-cat lists, the chef's parking and the five-minute contracts. This is the check that was pushed to after that cycle. Nothing here is changed in the game yet; the recommendations at the end need your approval.

**Measured on v0.9.12 (lab branch at cdefdef):**
- the Showroom hold lab: all 60 builds' base kits (every part T4 Malevolent) at their home map from threat 20, 3 seeds, against the v0.9.9 relab (f1);
- a grid of the enemy numbers: toughness ×1, ×1.5, ×2 by density ×0.5, ×1 by the old and new wave numbers, one seed, 60 builds a cell;
- four full-spend careers (Lard, Thermite, Ion, Napalm; 70 runs from a fresh save, seed 1) with the career bot extended to every sink to date (`spend=all`: the chef with contracts, parking and the surplus on, the Mystery Meat Farm, delivering contracts, tempering, a feast every run), against the v0.7.12 economy careers;
- the sink audit (`dev/sink_audit.tscn`) at today's prices.

## The short version

1. **Runs kill a ninth of the mutants they did.** The v0.9.10 enemy numbers (half density, double toughness, waves 100% → 35% carried at 0.85) cut kills a run from 973 to 111, and every drop in the game is per kill. Run loot fell by the same factor: scrap, bits and chemicals ×0.10 to ×0.13, meat ×0.17, salvage ×0.12, ingredients ×0.05, Mutagen ×0.05.
2. **The holds fell 2.4 levels and the builds stopped mattering.** The average hold is 22.5 (target 25 ± 0.5); the spread across builds fell from 1.60 to 0.62. No build is above 23.7. With ~50 mutants on screen at peak (was 139), the cone-and-burn flamethrower has nothing to spread onto, so sets, keystones and lanes all land within a level of each other. Gatling Drum (+0.6) is the only keystone with a visible effect.
3. **Income is a tenth of what it was.** Over the first 10 played hours a career earns ◆72K (v0.7.12: ◆705K). The late rate is ◆11K to ◆15K an hour (was ◆90K to ◆134K). Materials, shards and Mutagen earn at 9% to 21% of before; ingredients at 5%.
4. **The ×25 counter bought nothing.** The counter was never the limit once a chef is hired: the kitchen's pots are. At kitchen level 3 to 4 (2 to 3 pots) the chef sauces about 3,600 cuts an hour, the smoker keeps up and the counter sells everything the moment it's cooked (0 cuts on the counter at every mark). So the ×0.1 price cut meat income to a tenth with nothing to offset it.
5. **Progression stalls.** 70 runs reach best threat 15 to 18 (v0.7.12 careers: 25 by run 45). Every career holds under ◆3K at every point: it spends every Sprinkle as it comes, mostly on stills, and still can't climb.
6. **The sinks are now ◆14.2M** (tempering ◆5.9M, the second building band ◆5.2M, exotics ◆1.2M, the Smokehouse ◆1.0M, a perfected kit ◆0.47M, 15 contracts ◆0.49M). At today's income that's about 1,200 hours; at v0.7.12's late income, about 140.
7. **What piles now:** favor (×3 as intended, 13K in stock at 10 h with exotics its only sink), raw meat from the farm (the chef keeps up to 8 hours of saucing, ~17K cuts, losing 10% an hour) and, as before, shards and Mutagen. What's short: ingredients (the chef runs dry), Sprinkles, and every material.
8. **The chef's contracts are the biggest single sink** in the careers: ◆14K to ◆35K of ◆70K to ◆100K earned went on contracts, for 3 to 7 Flux and some reputation. With the five-minute refresh the only brake on it is cash.

## The hold lab

| Target (from the survey) | v0.9.9 | v0.9.12 | |
|---|---|---|---|
| Overall average about 25 (±0.5) | 24.89 | **22.52** | 2.5 under |
| Every style within 0.75 of the overall | Juggler +0.98 | all within 0.3 | met (everything is the same) |
| No build more than 2 under or 3.5 over | 7 just under | 0 outside | met (the band is 21.2 to 23.7) |
| A keystone build within 1 of the no-keystone average | Fever Grip −1.58 | all within 0.6 | met |
| Spread across builds (sd) | 1.60 | **0.62** | |
| Kills a run | 973 | **111** | |
| Peak mutants on screen | 139 | **48** | |

By style: Brawler 22.2, Miser 22.4, Furnace 22.5, Juggler 22.8, Lancer 22.8. By set: 22.1 (Pit Boss) to 22.9 (Moonshine Run). By fuel: 22.3 (Rad) to 22.8 (Napalm). The survey's targets were set for a game where a build is worth a few levels; here a build is worth half a level.

### The enemy grid (one seed, 60 builds a cell; hold and per-run loot)

| Toughness | Density | Waves | Hold | sd | Kills | Raw meat | Scrap | Bits | Chem | Peak on screen |
|---|---|---|---|---|---|---|---|---|---|---|
| ×2 | ×0.5 | new (100/35/0.85) | **22.95 (v0.9.12)** | 0.79 | 119 | 158 | 74 | 371 | 94 | 51 |
| ×1 | ×1 | old (80/60/0.30) | **25.05 (v0.9.9)** | 1.43 | 919 | 853 | 697 | 2670 | 845 | 133 |
| ×1 | ×0.5 | old | **25.22** | 1.49 | 502 | 464 | 403 | 1521 | 409 | 76 |
| ×1 | ×0.5 | new | 23.72 | 0.86 | 177 | 247 | 155 | 631 | 181 | 53 |
| ×1 | ×1 | new | 23.50 | 0.97 | 336 | 463 | 310 | 1092 | 357 | 78 |
| ×1.5 | ×0.5 | old | 24.34 | 1.15 | 390 | 347 | 268 | 1022 | 307 | 73 |
| ×1.5 | ×0.5 | new | 23.21 | 0.73 | 139 | 188 | 98 | 459 | 120 | 52 |
| ×1.5 | ×1 | old | 24.11 | 1.15 | 697 | 618 | 469 | 1773 | 576 | 121 |
| ×1.5 | ×1 | new | 22.90 | 0.91 | 260 | 350 | 199 | 768 | 246 | 77 |
| ×2 | ×0.5 | old | 23.79 | 1.02 | 321 | 275 | 198 | 772 | 235 | 72 |
| ×2 | ×1 | new | 22.51 | 0.84 | 209 | 276 | 144 | 587 | 177 | 79 |
| ×2 | ×1 | old | 23.61 | 1.10 | 589 | 509 | 363 | 1416 | 451 | 116 |

What it shows:
- **The wave numbers are the biggest lever.** Going from the old waves to the new ones costs 1.3 to 1.5 levels of hold at every toughness and density, and halves the kills. The old numbers (80% at threat 0, 60% from threat 12, carried at 0.30) were the ones the v0.9.9 pass tuned every build against.
- **Toughness ×2 costs another 1.3 to 1.5 levels.** The survey's hold target was set at ×1.
- **Density barely moves the hold** (±0.2) but halves the kills, and with them the loot. Half the mutants is a cheap change for the feel of a fight; it's an expensive one for the economy unless the drops follow.
- **Loot per kill is the same in every cell** (0.6 to 0.8 scrap a kill). The drops already count 1 / wave share ("fewer, tougher mutants drop more each") but not density or toughness, so halving the density halves the loot an hour.
- The only cells at the survey's hold target are the old waves at toughness ×1: with the full density (v0.9.9) or half of it (25.2, with 76 mutants on screen at peak instead of 133, 55% of the kills and loot).

## The economy

### Four full-spend careers, at 10 played hours (mean of 4), against v0.7.12

| Resource | Earned, v0.9.12 | Earned, v0.7.12 | Ratio | Spent, v0.9.12 | In stock, v0.9.12 |
|---|---|---|---|---|---|
| Sprinkles | ◆71,850 | ◆705,046 | 0.10 | ◆70,645 | ◆1,206 |
| Scrap | 9,595 | 73,340 | 0.13 | 9,372 | 222 |
| Mutant Bits | 9,501 | 106,631 | 0.09 | 8,840 | 661 |
| Chemicals | 6,016 | 46,273 | 0.13 | 5,701 | 315 |
| Shards | 1,131 | 5,830 | 0.19 | 120 | 1,011 |
| Mutagen | 163 | 788 | 0.21 | 8 | 155 |
| Favor | 16,416 | 5,237 | 3.13 | 3,240 | 13,176 |
| Exotic materials | 155 | 8,309 | 0.02 | 0 | 155 |
| Ingredients | 879 | 16,342 | 0.05 | 623 | 267 |
| Flux | 6.5 | – | | 0 | 6.5 |
| Cuts (the farm) | 41,450 | – | | 6,077 (Shoggoth, contracts, feasts) | 14,655 |

- Best threat at 10 h: **16.5** (v0.7.12: 24.0). 70 runs: 15, 17, 17, 18. Deaths: 15 to 21 of 70.
- Late income (the last 3 played hours): ◆11.3K to ◆14.9K an hour, all of it spent (v0.7.12: ◆89K to ◆134K, with ◆100K an hour piling once the Smokehouse was done).
- Where the Sprinkles went (Thermite): contracts ◆21K, still attachments ◆15K, crew hires ◆10K, set pieces ◆8K, still levels ◆7K, the chef's cut ◆5K, tank levels ◆5K. Where they came from: meat sales ◆88K, storage overflow ◆9K, cats ◆2K.
- The meat pipeline: raw 16K to 17K (the chef's keep), sauced 300 to 800, smoker 0 to 60, counter 0. The chef brewed 510 to 805 sauces (46 to 72 an hour, which is what 2 to 3 pots at a 2-minute brew can do) and sauced 30K to 48K cuts. Ingredients in stock ran between 14 and 390: the chef ran dry repeatedly.
- The farm grew 41K of the careers' cuts; runs brought about 10K. The Shoggoth took 0.8K to 12.8K of the surplus.
- The chef parked the truck 21 to 91 times in 10 hours (2 to 8 an hour).
- Contracts delivered: 3, 3, 4, 6. Flux earned: 3 to 7. Nothing was tempered (no Malevolent T4 part yet by threat 18).
- Sinks left at the end: ◆5.6M (the audit's ◆14.2M counts the band and tempering the careers never reached).

### The sink audit at v0.9.12 prices

| Stage | Sprinkles | Materials | Other |
|---|---|---|---|
| Every building to its first max, expansions, 7 stills maxed with tanks and attachments | ◆1,000K | 10K | |
| The second building band | ◆5,152K | 33K | 2,750 shards |
| One perfected kit (10 T4 Malevolent parts, every affix optimized, one mutation each) | ◆466K | 48.6K scrap, 40.7K chem, 37.4K bits | 28 Mutagen |
| The kit tempered to +10 | ◆5,864K | 23K | 1,540 shards, 385 Mutagen, 105 Flux |
| Every set blueprint | | | 3,150 shards |
| All 168 exotics (blueprint and one craft) | ◆1,176K | 20K + 168 of each exotic material | 17,640 favor, 1,960 shards |
| One contract from each faction, at threat 30 | ◆493K | 2,250 cuts | 1,330 ingredients |
| One of each feast | ◆33K | 320 cuts | 160 ingredients |
| Three cats | ◆10K | | |
| **Total** | **◆14.2M** | 84K scrap, 67K bits, 61K chem | 9.4K shards, 17.6K favor, 413 Mutagen, 105 Flux |

Tempering is 41% of every Sprinkle there is to spend, and it takes 105 Flux: 35 contracts' worth at threat 20.

## Why the careers earn a tenth

Three cuts stacked:
1. **Kills ÷9** (the enemy numbers): every drop is per kill, and the drops count the wave share but not the density or the toughness.
2. **Meat ×0.1** with nothing offsetting it: the counter wasn't the bottleneck.
3. **Crafting materials ×5**: with materials earning at a tenth, each craft costs 50 times as much play.

Favor ×3 landed as intended and is now the resource that piles.

## What I recommend (each needs a yes)

1. **Enemies: back to the old waves (80% / 60% / 0.30), toughness ×1, density ×0.5.** This is the one cell at the survey's hold target (25.2) that keeps half the mutants off the screen (76 at peak, was 133). Builds spread again (sd 1.49, the v0.9.9 picture). If you'd rather keep double toughness or the new waves, every build needs a re-tune, since the targets were set for a hold of 25 and a build worth a few levels; and with the new waves the ceiling is 23.7 whatever the toughness.
2. **Drops follow the density** (the rule the waves already use): each ordinary mutant's loot counts 1 / (wave share × density). Then half the mutants drop the same loot an hour as the full crowd. With 1, the careers' run loot returns to about v0.9.9's.
3. **Meat price back to ×1.0** (MEAT_VALUE_BASE 1.0; old saves' stock rescaled back), or **×0.5** if you want a slower economy than v0.7.12's. Keep the ×25 counter: it's harmless and it keeps the counter clear. With 1 and 2, late income comes back to roughly ◆100K an hour at ×1.0, which finishes the ◆14.2M of sinks in about 140 hours of play; at ×0.5, about 280.
4. **Crafting materials ×5: keep**, once 2 restores the material income. It's the sink that keeps scrap, bits and chemicals from piling (v0.7.12 spent 31% to 81% of them).
5. **The chef's raw keep: one hour of saucing, not eight.** It holds 17K cuts rotting at 10% an hour; the rest should go to the Shoggoth as it comes.
6. **The chef's contracts spend within a reserve** (say, never below 20% of your Sprinkles, like the 8-Ball's crafting reserve), so the five-minute refresh can't spend a third of all income on contracts unasked.
7. **Favor: leave it for now.** It piles, but a favor sink is a design question (the v0.7.12 report's cosmetics or trade-ins), not a number.

I'd ship 1 to 6 together as v0.9.13, then rerun the hold lab and the four careers to confirm, and bring the numbers back here.

## Files

- Lab: `tools/balance/chain912.sh` (the careers and the base lab), `chain912b.sh` (the enemy grid), `proposals/grid912_*.json`; `dev/progression_lab.gd` gained `spend=all`.
- Results: `results/l099_g1_runs.csv` (v0.9.12 base, 3 seeds), `results/l099_grid_*_runs.csv` (the grid), `results/econ912/` (the four careers' CSV and JSONL, `all.json` from `sims912.py`, the sink audit).

## Confirmation on v0.9.13 (shipped with 1 to 6)

**The hold lab** (60 builds, 3 seeds): overall **24.83** (v0.9.9: 24.89). Styles: Brawler 24.4, Furnace 24.5, Miser 24.5, Lancer 24.9, Juggler 25.9 (+1.02 over the mean, as in v0.9.9). Keystones, fuels and sets all within 0.2 of their v0.9.9 numbers; the spread across builds is back. Half the mutants are on screen (peak 76, was 133).

**Four careers (spend=all, 70 runs):** best threat 23, 25, 27, 28; 24.5 at 10 played hours (v0.7.12: 24.0; v0.9.12: 16.5). Progression is back to the v0.7.12 curve, a little quicker early (21.5 at 4 h against 20.2).

**Income overshot the estimate.** The report guessed about ◆100K an hour at ×1.0; the careers earn **◆300K to ◆400K an hour** late, ◆2.2M in the first 10 hours (v0.7.12: ◆705K). The ×25 counter now counts: with the chef saucing everything and the farm feeding it, the truck sells about 5,500 cuts an hour at ◆60 to ◆80 a cut (threat 25 meat, well-fitted sauce, the chef parked at the best price), where v0.7.12's counter sold a fraction of that. That's a 4× miss on my side; the number was never measured at ×1.0 with the ×25 counter.

**The chef's contracts are now the economy.** With the five-minute refresh across 15 factions, the chef delivered 74 to 122 contracts a career and spent **36% to 67% of all income** on their fees (◆1.5M to ◆3.1M; ◆20K to ◆26K a contract at threat 25). The 20% reserve brakes each payment, not the flow. The contracts paid 213 to 333 Flux (a full kit tempered to +10 needs 105) and the reputation behind **75K to 118K favor** in stock at the end (exotics, the only favor sink, took ◆0.6M and 2.5K favor on one career). Shards (1.7K to 2.6K) and Mutagen (1.1K to 2.0K) pile as before.

**The chef's hour of raw meat works:** the pile stays at about an hour's saucing (2.6K to 10K cuts with 7 pots) and the Shoggoth took the surplus (19K to 73K cuts a career).

### Open, for approval

A. **Meat price.** ×1.0 gives ◆300K to ◆400K an hour late (the ◆14.2M of sinks in about 40 hours of late play). ×0.3 would land near ◆100K an hour (v0.7.12's pace, about 140 hours). ×0.5 is in between.
B. **The chef's contracts.** Options: (a) leave it (a player can switch COOK AND DELIVER CONTRACTS off); (b) a cap of one delivery every N minutes across all factions (say 15: at most 4 an hour, about ◆100K an hour at threat 25); (c) the chef skips a faction's contract once that faction is at the top reputation level (the fee buys nothing you still need there); (d) a smaller fee (CONTRACT_CASH 200 → 50).
C. **Favor** needs a sink; it's the resource that piles most now (a design question: cosmetics, trade-ins, or favor pricing on something repeatable).

## Confirmation on v0.9.14 (meat ×0.3, the chef off top-level factions, favor re-rolls)

Four careers (spend=all, 70 runs; the hold lab is unchanged by these, h1 stands):

| At 10 played hours | v0.7.12 | v0.9.12 | v0.9.13 | **v0.9.14** |
|---|---|---|---|---|
| Best threat | 24.0 | 16.5 | 24.5 | **23.0** |
| Sprinkles earned | ◆705K | ◆72K | ◆2,193K | **◆676K** |
| Favor in stock | 3.6K | 13K | 49K | 41K |
| Flux earned | – | 6.5 | 153 | **12** |

- Late income ◆100K to ◆175K an hour: v0.7.12's pace, as intended. 70 runs reach 24, 24, 25, 28.
- Progression is a little slower than v0.9.13 (23.0 at 10 h against 24.5) and a little under v0.7.12; within the usual seed noise for one career each.
- **The chef's contracts fell to 2 to 10 a career (1% to 10% of income).** The top-level rule bites early: a career's main factions reach the top level within a few hours, and from then on nobody brews for their contracts. **Flux dried up with them** (4 to 18 a career; a kit tempered to +10 needs 105), so the ◆5.9M tempering sink is out of reach again. A possible refinement: the chef keeps working a top-level faction's contract while you're short of Flux for the next temper on the kit you wear.
- **Favor re-rolls were not exercised:** the career bot spends Sprinkles on refining and doesn't use favor, so favor still piles (82K to 109K at the end on three careers). Measuring the sink needs the bot to re-roll for favor (the worst worn affix by its power estimate); that's a lab change, not a game one.

## Confirmation on v0.9.15 (the chef's Flux rule; the career bot re-rolls for favor)

Four careers (spend=all; the bot now re-rolls its worst worn affix for favor, up to 6 a hub turn):

| At 12 played hours | v0.9.13 | v0.9.14 | **v0.9.15** |
|---|---|---|---|
| Best threat | 24.5 | 23.8 | **24.2** |
| Sprinkles earned | ◆2.75M | ◆833K | **◆934K** |
| Favor in stock | 58K | 47K | **14K** (46K spent on re-rolls) |
| Flux earned | 195 | 12 | **6** |

- **Favor re-rolls are a real sink.** Three careers spent 61K to 103K favor on 123 to 207 re-rolls each (the fourth, Lard on the Outskirts, earns little favor at all: its home turf has no faction). Favor in stock fell from 47K to 14K at 12 hours.
- **Flux is still dry (2 to 17 a career, 2 to 8 contracts).** The Flux rule fires (the kits reach +5 and want Flux) but the chef still can't pay: the career bot spends everything each hub turn, so a ◆20K fee never leaves 20% of nothing. A player who holds cash will see the rule work; the bot can't. Either way Flux hangs on one thread (contracts, the chef, your cash at the moment the chef looks), which is the audit's B11.
- Income and progression as v0.9.14 (◆100K to ◆140K an hour late; 24, 25, 25, 29 in 70 runs).
