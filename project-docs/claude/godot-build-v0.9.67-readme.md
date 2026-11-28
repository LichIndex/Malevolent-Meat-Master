# Godot build v0.9.67: the under performers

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

## Survey answers (survey/fixes0967)

A1 first-boss three, the four Lancers, the others under 29. A2 land in the middle (31 to 32). A3 change set and kit. B1 aim at bosses. B2 keep the boss wall. C1 Cooked on a clock. C2 Cooked partly works on a boss. C3 second Thermite tank for Oven Mitts Lard (not done: overshoots, see above). D1 change Bandolier Thermite's kit. E1 raise Meltdown's elite and boss bonus. E2 ARC strikes the same mutant again. E3 measure Last Call Rad's haul first. F1 stack multipliers later. F2 audit Spreading and gear stacks (not done yet). F3 channels on the run summary. G1 lab fit, four seeds, before and after. G2 leave the top builds. G3 one release.

## Where things are

- Lab: `tools/balance/fix0967.py` (explore, round2, round3, confirm, om2, om3, om4, refresh, fill, haul, report NAME).
- Showroom builds: `tools/showroom/builds0967.json`, written into `scripts/data/build_ads.gd` by `python3 tools/showroom/make_ads.py builds0967.json`.
- New mechanics: `om_cooked_cd`, `om_boss` (run_set_rules.gd `contact`, `boss_misses`), `chain_self` (run_effects.gd `chain`), `Enemy.tally` and `RunHUD.channel_text`.
- Tests: `tests/v0967_test.gd` (17 checks). Suite passes except the long-known `v0711` nozzle check.

## Open

- Last Call Rad (26.0) and its exotic (worth nothing with bosses).
- Cracked Open, the Thermite filter exotic: weak everywhere it was used.
- The Saddle Tank holds single-tank builds back by a lot (Oven Mitts on a Rack or Carousel: 40 to 70).
- F2 audit; stack tick multipliers; and from before: about 25 orphan mechanics, unused parts drawings, part icons.
