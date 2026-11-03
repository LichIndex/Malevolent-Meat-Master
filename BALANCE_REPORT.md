# Balance report, v0.4 (2 November 2026)

**The archetype lanes are a real choice, and the endgame farm takes about two hours.**

- **Every lane is within ±1.7 threat levels of the reference** on an all-T4 endgame kit, and every keystone within −0.9 to +2.2. That's ×0.67–×1.5 damage either way. The proposal's first numbers spread from −11.6 to +1.9.
- **Reach is the strongest stat in this game, and a second tank is the strongest choice.** Those two findings drove most of the tuning (section 2).
- **Drawbacks bite where they should.** Insulated and Gatling Drum spend about half their time cooling; Capillary, Spool-Up and Siphon fire longer at lower flow (section 3).
- **The farm:** an optimal build (every slot in its lane, all Malevolent) takes a median of **22 Infested runs, about 1.8 hours** (80th percentile 2.4 h). A playable endgame build takes about 0.6 h. This needed a new rule, the **gear taper**: without it, one Infested run brought home ~390 T4 parts (section 4).
- **The pace:** careers reach threat 20 in 1.6 hours (v0.3: 1.8), and 6 of 7 reach threat 25 (v0.3: 2 of 14). The late-game ceiling from v0.3 is gone.
- **Perfecting is the sink.** Copying three Library affixes onto one T4 part costs about ◆36,000, 8,000 materials and 480 Shards. Rerolling blind costs ~◆96,000 per affix. Materials pile up at ~6,000 a run; Sprinkles are the brake.

**How it was tested.** About 230 lab runs for the lanes, keystones and five tuning rounds, 18 farm runs, the v0.4 test's 46-run sweep, and 7 long-play careers of 20 runs each (section 5). The method is in **BALANCE_LAB.md** (section 7 covers v0.4), and every number comes from `tools/balance/results/`. The v0.3 report is kept as **BALANCE_REPORT_v03.md**.

## How to read the numbers

- **The reference** is an all-T4 Tuned kit with no affixes, on the first lane of each slot (Gusher, Lance, Rack, Booster, Smoulder, Distiller, Heatsink, Jerrycan). It has two tanks (Rendered Lard + Thermite Slurry) and the Fridge-Door Cuirass, and fights at the Outskirts. Runs start at threat 12 and play until the pig dies. Three paired seeds per variant.
- **A variant swaps one slot** to another lane or a keystone. The table shows the threat it reached minus the reference's.
- **2.95 threat levels ≈ ×2 damage** (v0.3's calibration), so ±1.5 levels is about ×1.4 either way: the budget for a lane. Keystones may sit up to about +2 above, since they're rare and come with a hard cost.
- **Cooling share** is the share of the run the bot spent waiting for heat to drop; **uptime** the share it spent firing.

## 1. Lanes and keystones

Threat reached against the reference. "Before" is the proposal's numbers with the reference on its proposal values (threat 27.2); "after" is the tuned build (reference threat 25.7, since Lance itself was trimmed).

| Slot | Lane / keystone | Before | After | Cooling share | Uptime |
|---|---|---|---|---|---|
|  | Reference | 27.2 | 25.7 | 0.05 | 0.20 |
| line | Capillary | +0.3 | +1.4 | 0.03 | 0.35 |
| line | Spool-Up Coil | −0.3 | +0.1 | 0.04 | 0.37 |
| line | Blood Line (keystone) | −0.6 | +0.0 | 0.04 | 0.27 |
| nozzle | Bloom | −5.8 | −0.8 | 0.04 | 0.20 |
| nozzle | Fan | −4.8 | −1.5 | 0.06 | 0.20 |
| nozzle | Backdraft Ring (keystone) | −11.4 | −0.9 | 0.07 | 0.20 |
| chassis | Carousel | +1.3 | +1.3 | 0.18 | 0.21 |
| chassis | Saddle Tank | −11.6 | −1.7 | 0.02 | 0.26 |
| chassis | Gatling Drum (keystone) | −11.3 | +2.2 | 0.48 | 0.18 |
| pump | Accumulator | −1.4 | −0.7 | 0.04 | 0.16 |
| pump | Siphon | +0.5 | +0.8 | 0.05 | 0.38 |
| pump | Afterburner (keystone) | −1.0 | −0.7 | 0.04 | 0.23 |
| igniter | Flash | −1.9 | −1.1 | 0.05 | 0.20 |
| igniter | Stoker | +1.0 | +1.2 | 0.04 | 0.20 |
| igniter | Flashpoint (keystone) | +0.3 | +0.6 | 0.04 | 0.20 |
| filter | Catalyst | −2.4 | −1.5 | 0.05 | 0.20 |
| filter | Coarse Mesh | −1.8 | −1.6 | 0.08 | 0.26 |
| filter | Double Distill (keystone) | −2.0 | −0.9 | 0.02 | 0.10 |
| shroud | Insulated | −1.6 | −1.1 | 0.53 | 0.25 |
| shroud | Vent Cowl | −0.2 | +0.3 | 0.00 | 0.20 |
| shroud | Fever Grip (keystone) | −0.2 | +0.2 | 0.08 | 0.20 |
| tankmod | Drip Bottle | +0.8 | +1.6 | 0.05 | 0.24 |
| tankmod | Primer Cell | −0.6 | +0.1 | 0.03 | 0.18 |
| tankmod | Shoggoth Bladder (keystone) | +1.9 | +2.1 | 0.09 | 0.26 |

Outskirts mutants carry all three pools, so lanes built for one pool show their average here. Catalyst (shields and armor) should do better at Rust Flats and Glow Crater, and Coarse Mesh (fuel economy) on long fights. The table is in `results/lanes_v04.csv` (before: `lanes_v04_before.csv`).

## 2. What the tuning changed

Five rounds of overrides (`results/tune_v04a.csv` to `tune_v04e.csv`), then the winners went into the content files and the whole suite ran again.

| Lane / keystone | Proposal | Tuned |
|---|---|---|
| Lance | range ×1.3, +25% burn \| cone ×0.4 | range ×1.15, +15% burn \| cone ×0.4 |
| Fan | cone ×1.25 \| range ×0.9 | cone ×1.5, +35% stack damage \| no extra reach, +10% heat |
| Bloom | cone ×2, +80% within 220 px, −20% heat \| range ×0.8 | cone ×2, +150% within 260 px, −20% heat \| no extra reach |
| Saddle Tank | +60% capacity, +30% regen \| one fuel | +200% capacity, +200% regen \| one fuel |
| Stoker | full baseline burn \| −20% burn | ×0.8 baseline burn \| −20% burn |
| Flash | +35% stack damage \| −30% burn | +50% \| −30% burn |
| Catalyst | +30% vs shields and armor \| half baseline potency, −15% vs health | +35% \| three-quarters baseline potency, −15% vs health |
| Insulated | heat cap ×1.5 \| cooling ×0.6, 1.5 s delay | heat cap ×1.5 \| cooling ×0.7, 1.5 s delay |
| Backdraft Ring | 360° ring, 170 px \| +50% heat | 360° ring, 600 px \| +30% heat, lane and set range bonuses don't apply |
| Gatling Drum | all tanks fire together \| +60% heat, no regen while firing | all tanks fire together and refill like idle tanks \| double heat |
| Double Distill | +100% stack damage \| 2 fuel per unit, +30% heat | +130% \| same cost |
| Shoggoth Bladder | 2 units per kill \| no regen | 1 unit per kill \| no regen |

**What drove it:**

- **Reach is king.** Mutants walk in along one band, so a mutant's time in the flame grows with range, and burn stacks build the whole time. Damage grows roughly with the square of range, and cone width buys little against a single file. At range ×1.3, Lance was worth about ×3 the Fan. The fix was a smaller reach bonus for Lance and real damage for the wide nozzles. Human players may value wide cones more than the bot does (aiming is easier), so Fan and Bloom were left slightly below Lance.
- **A second tank is worth more than anything else at the top end.** One tank of anything tops out at threat 14–16 against 25–27 for two. That holds even for all-round Rocket Hooch: the pig runs dry right when the horde arrives. So Saddle Tank's one big tank needs roughly triple capacity and regen to compete, and Gatling Drum's tanks have to keep refilling.
- **A 170 px ring can't keep up**, for the same reason as the wide nozzles: everything arrives from one side, so a ring is only as good as its radius.

## 3. The bite test

Decision 11 kept heat as it is and asked for a check that drawbacks actually bite:

- **Heat drawbacks bite hard when the shroud can't shed heat.** Insulated (slow cooling, 1.5 s delay) spends 53% of the run cooling against the reference's 5%; Gatling Drum (double heat) 48%; Carousel (more swapping, more firing) 18%.
- **Small heat drawbacks are hidden by a Heatsink.** The reference wears one, so Gusher's +15%, Booster's +20% and Fan's +10% heat don't show here. On an Insulated or Vent Cowl build they will.
- **Flow drawbacks show as uptime.** Capillary, Spool-Up and Siphon fire 35–38% of the time against the reference's 20%: less flow per second, the same fuel, so longer bursts. Double Distill fires only 10% of the time, because it burns fuel twice as fast.
- **One-fuel drawbacks show as depth**, not as a stat (section 2).

## 4. The endgame farm

**The setup.** A farming build: T4 Mutated parts with two good affixes each, three tanks (Lard, Thermite, Ion), Workbench maxed. Runs start at threat 24 at the Outskirts, so they turn Infested at 26. Each run calls the truck at threat 29 or 32, or plays to death. This build dies at threat 29–31, about three minutes after the start.

**The problem it found.** Past threat 20 a growing share of mutants are elites (1% + 0.2% per level, ×3 under Elite Pack), and every elite dropped gear. One Infested run brought home **~390 T4 parts and 50 Mutagen**, and the model put an optimal build at **one run**.

**The fix: a gear taper.** From threat 18, salvage crates, set pieces, keystones and elite Mutagen roll at ×0.75 per level (×0.42 at threat 21, ×0.10 at 26, ×0.06 at 28). Materials, meat and ingredients don't taper: they feed the reroll ladder and the kitchen. The knobs are `GEAR_TAPER_FROM` and `GEAR_TAPER_PER_LEVEL` in `balance.gd`.

| Per Infested run | Without the taper | With it |
|---|---|---|
| T4 parts brought home | 315 | 17 |
| Quality mix (Tuned / Mutated / Malevolent) | 57 / 31 / 12% | 55 / 35 / 10% |
| Keystones (9 runs) | 40 | 0 (about one every 14 runs) |
| Mutagen from elites | 53 | 1 |
| Materials (loot) | ~7,500 | ~6,400 |

**Runs until the build is done** (`farm_model()`, 4,000 Monte Carlo farms on the measured drops; the player picks the featured slot every day, and a part only counts in its target lane at T4):

| Target | Median | 80th percentile |
|---|---|---|
| Playable: every slot Mutated or better, three Malevolent | 7 runs, 0.6 h | 9 runs, 0.8 h |
| Optimal: every slot Malevolent | **22 runs, 1.8 h** | 29 runs, 2.4 h |

Runs are counted at five minutes each (three of fighting, two at the Smokehouse). A stronger build survives longer and brings home more per run, but takes longer per run, so the per-minute rate (about six T4 parts a minute of Infested play) is what sets the time.

**Perfecting, the sink.** On a T4 part (◆12,000 to craft):

| Step | Price |
|---|---|
| Reroll the first affix you touch | ◆6,000 |
| ... the second | ◆6,000 + 800 of the slot's material |
| ... the third | ◆6,000 + 800 material + 240 Shards |
| Each further try on the same affix | +30%, capped at ×2 |
| Optimize (+10% of the range) | 400 material, +30% per step |
| Recalibrate from the Library | ×2 the reroll price |
| Mutate the behavior | the reroll price + 4 Mutagen |

- **Copying three Library affixes onto one part**, with three Optimize steps each, costs about **◆36,000 + 8,000 materials + 480 Shards**.
- **Rerolling one affix blind** until the wanted one comes up (about 9 tries among 11 affixes) costs about **◆96,000**. The Library is the intended route: scrap what you farm, then copy the best rolls.
- **Materials pile up** (about 6,400 a run, plus 1,000 from scrapping the run's T4 drops), so the material rungs are cheap at the top end. **Sprinkles are the brake.** Late-game meat income in the v0.3 careers ran ◆40,000–65,000 an hour, so perfecting all eight parts is several hours of play beyond the two-hour farm. That's the leaderboard chase.
- **Mutagen:** about 16 a run, mostly from scrapping Mutated (1) and Malevolent (5) parts. That's four Mutates of a T4 part per run.

## 5. Careers

Seven long-play careers on the final numbers, one per strategy, 20 runs each (`results/careers.csv`). The bots now craft along lanes they know and learn new ones from salvage. The v0.3 careers are kept as `results/careers_v03.csv`.

| | v0.3 (14 careers) | v0.4 (7 careers) |
|---|---|---|
| Threat 10 / 15 / 20 (median hours) | 0.60 / 1.19 / 1.76 | 0.45 / 0.81 / 1.58 |
| Threat 25 | 2 of 14 (median 8.2 h, after the offline break) | **6 of 7, median 2.55 h** |
| Best threat (median) | 23 | 26 |
| Meat share of income | 88% | 87% |
| Late-game truck sales (runs 10–15) | ◆40,000–65,000 an hour | median ◆63,000 an hour (◆26,000–113,000) |

- **The early game is about 25% faster to threat 15**, mostly because every slot now has T2–T4 parts in salvage from threat 3, 6 and 9. By threat 20 the gap is 10%.
- **The late-game ceiling is gone.** In v0.3 careers stalled at 21–25; now they reach Infested depths (25+) around 2.5 hours in. Then the two-hour farm of section 4 starts.
- **Slowest:** min_maxer reached threat 20 only after its offline break (12.6 h), and three_tanks topped out at 23. Both spread their gear over more fuels than the others. The early-game lever, if the old pace is wanted back, is the tier thresholds (`max_craft_tier()` and `salvage_tiers()`, now a tier every 3 threat levels).

## 6. Still open

- **Infested runs are short for bot builds.** The farming build dies three to four levels into Infested. A Malevolent build with perfected affixes and a set should go deeper; the Gauntlet board will show by how much.
- **Catalyst and Coarse Mesh** sit at −1.5 on the mixed-pool Outskirts. Worth a check at Rust Flats, Glow Crater and Sewer Delta, where their niche is.
- **Rerolling blind is very expensive** next to Recalibrate. If players feel stuck before their Library fills, lower `REROLL_COST_CAP` or the rung-0 price.
- **Mutagen may be too easy** at ~16 a run. The lever is `MUTAGEN_SCRAP` in `endgame_db.gd`.
- **The v0.3 items still open:** dead stats on one-tank guns (Cooled, Smooth), Foundry Rig 2pc/3pc, cat income.

## 7. How to repeat

- **Lanes and keystones:** `python3 tools/balance/archetypes.py lanes` (about 10 minutes on 2 cores), then `archetypes.py report`.
- **A tuning round:** add a table to `archetypes.py` (the `TUNE*` tables are this pass's rounds) and run `archetypes.py tune <tag>`. Nothing in the game files changes.
- **After editing a lane file:** `archetypes.py recheck lane_fan,key_gatling_drum` re-runs just those and folds them into `lanes_v04.csv`.
- **The farm:** `archetypes.py farm`.
- **Careers and the economy:** `python3 tools/balance/careers.py 20 2`, then `python3 tools/balance/economy.py tools/balance/results/careers.csv tools/balance/results/careers_v03.csv`.
