# Itemization audit against Diablo IV's six lessons (v0.9.33)

**For discussion. Nothing here is built or proposed for a build yet.** Companion to `itemization-notes-diablo4`.

## How it was checked

- The game's code and guide as of v0.9.33.
- The forty Showroom builds as the lab assembles them (their lanes, sets, keystones and affixes are the lab's re-picks from v0.9.24 on).
- The T5 round's ablations (balance-report-v0932): each build at T5 without its set, its keystone, its affixes; with its exotic.
- A new round, `tools/balance/audit0933.py`, 440 runs at T5 under v0.9.33's rules: affix rolls at the bottom, middle and top of the range; every part tempered +10; and counters for how often each damage condition holds.

All lab numbers are the lab's robot playing: short bursts, never bleeding, from a truck that doesn't move. It undersells anything a hand does better (Backdraft Ring, Afterburner, Blood Line).

One correction to the notes: the game has **one** conditional affix, not four. v0.9.24 folded the others into Potent and Searing. The close, far and elite conditions still exist as stats on lanes, sets and exotics.

## Summary

| # | Lesson | Verdict | The number behind it |
|---|---|---|---|
| 1 | A multiplier everyone reaches becomes a tax | **Partly a problem** | 4 of 7 keystones are on any tested build; Booster pump on 34 of 40; Potent on 32 of 40 |
| 2 | Sets shouldn't fight other parts for a slot | **Solved differently, at a cost** | A set piece is a lane part, so no slot is lost; but the builds sit on their set's lane in 5.4 of 6 slots |
| 3 | The top needs a reason to care about a drop | **A clear gap** | Nothing a run drops at threat 24+ beats a craft; a middling affix roll is 0.26 threat below a perfect one and Optimize closes it |
| 4 | A finished kit needs a long tail | **Have it, flat** | Temper +10 on all seven parts: +0.69 threat (median +0.36) for about ◆9.5 million |
| 5 | Conditions should be readable | **Affixes fine; range conditions are not** | "Within 220 px" holds for 15% of landed fuel (Brawlers: 17%); "beyond 300 px" for 80% |
| 6 | Signature items stay fixed and few | **Fixed, yes. Few and felt, no** | 7 keystones worth 0.06 to 2.54; 49 exotics worth +0.35 on average |

## 1. A multiplier everyone can reach becomes a tax

**What Diablo IV learned.** Crit and Vulnerable multiplied each other, so every build stacked both. They made gear bonuses additive.

**What this game does.** Damage is three separate axes (flow × burn duration × stack damage). Almost every stack-damage source adds into one sum with a +350% cap; the four conditions are capped too. The multipliers outside the sum are few and named: Flashpoint ×1.6, Double Distill ×2, Blood Line ×2 on blood, the flare-up ×2. That structure is sound, and it is what D4 moved to.

**Where the tax shows anyway** (what the forty builds actually wear):

- **Keystones.** Flashpoint 20, Gatling Drum 11, Double Distill 7, Blood Line 2. Afterburner, Fever Grip and Backdraft Ring: 0. All eight Lancers wear Gatling Drum, the Juggler keystone; Flashpoint is on four of the five styles. Worth at T5: Gatling +2.54, Double Distill +1.46, Flashpoint +1.32, Blood Line +0.06.
- **Lanes** (of 21). Booster pump 34 of 40. Vent Cowl 27. Fan nozzle, Saddle Tank and Accumulator: 0. Heatsink, Flash and Coarse Mesh: 3 each.
- **Affixes** (of 8). Potent 32, Recycling 24, Pressurized 23, Sticky 22, Catalytic 13, Searing 3, Cooled 3, Bulging 0. Three triples cover 23 of the 40 builds.
- **Affixes are the biggest layer and the least distinctive.** Stripping them costs a T5 build 3.06 threat; the keystone 1.62; the set 0.96. The layer that says the least about a build is worth three times the layer that names it.

**Options.**
- Lab the three unused keystones and three unused lanes with a pilot that plays them properly, before deciding they are weak. Some of this is the robot.
- Treat Booster as the Flashpoint of pumps: find out why (pressure is flow, and flow is everything) and narrow it.
- Give styles a keystone of their own. Lancers on the Juggler keystone means the Lancer one doesn't exist.

## 2. Sets shouldn't fight other parts for a slot

**What Diablo IV learned.** Sets competed with unique items for gear slots; they moved sets onto a talisman.

**What this game does.** Since v0.9.24 a set piece *is* a lane part with a fixed lane, at its own tier, with affixes. It doesn't displace a lane part. The only slot conflict is the keystone's one slot, and every set has seven pieces to work around it. So the D4 problem as stated doesn't exist here.

**What it costs instead: lane choice.**
- A full bonus needs 4 pieces, so with a keystone two slots are free in principle. In practice the forty builds sit on their set's lane in 4 to 6 of their six non-keystone slots: **all six on 21 builds, five on 13, four on 6**. Partly by construction (the ads were re-laned to their pieces in v0.9.24), so the lab round under Options is what would say how much of this is a real preference.
- A set's lanes are not its style's lanes. Counting each set's seven pieces against the guide's own lane table: Deep Fryer 6 of 7, Moonshine Run 5, six sets 4, and **Glacier Works and Slow Cooker 1 of 7** (the Miser sets sit on Bloom, Booster, Rack and Vent, not on Fan, Siphon, Saddle Tank or Heatsink). 37 of 70 overall.
- So a set is two decisions welded together: its bonuses and its seven lanes. A player who wants Slow Cooker's bonuses gets at least four of its lanes with them, and they aren't a Miser's.

**Set worth at T5** (threat lost without it): Glacier 1.58, Hellmouth 1.38, Slow Cooker 1.12, Bandolier 1.09, Tesla 1.04, Meltdown 1.00, Moonshine Run 0.89, Boiler Room 0.73, Deep Fryer 0.49, Grease Fire 0.29 (the last two before the flare-up, which adds about 0.6). Six builds get less than 0.3 from their set.

**Options.**
- Decouple: a set piece takes whatever lane you forge it to (the bonus counts the piece, the lane is yours). This is D4's talisman idea at no UI cost. It would also revive the dead lanes, or prove them dead.
- Or keep the weld and make it honest: re-lane each set's pieces to its style, and re-run.

## 3. The top of the game needs a reason to care about a drop

**What Diablo IV learned.** When finished kits were identical, loot stopped mattering. Greater Affixes (a rare better-than-max roll, drop only) and later Sanctification (one irreversible gamble per item) fixed it.

**What this game does at best threat 24 and up.**
- Salvage stops at T4. T5 is crafted only. So every part a run drops is a tier below what the Workbench makes.
- Quality, affixes, behavior, lane and the half-step can all be bought on a crafted part: upgrade, reroll, **Optimize** (+10% of the range a step, to the top), mutate, re-forge.
- The only drop-only items are the seven keystones. A boss drops one half the time and the Eldritch cat brings the ones you lack, so they are soon all owned.

**Measured.** Every affix at the bottom of its range: −0.99 threat against the lab's standard. At the middle: −0.26. At the top: +0.02. A dropped part with average rolls is a quarter of a level from perfect, and Optimize closes that for materials.

**So:** past the first T5 kit a run pays Sprinkles, materials, Chemicals and exotic material. No drop can be exciting, because nothing that drops can be better than what you make. This is the clearest gap of the six, and it is the one D4's recent seasons are praised for fixing.

**Options, cheapest first.**
- **A drop-only roll.** Infested salvage can roll one affix above the craftable range (D4's Greater Affix: visible, rare, ×1.5). It needs T5 to drop at all, or the roll to survive a re-forge to T5.
- **A drop-only layer.** Something only a kill gives a part: a second behavior, a boss's mark. Bosses come every five threat levels and drop exotic material and, half the time, a keystone; nothing only they carry.
- **One gamble a part.** A single irreversible roll on a finished part with real upside and a small downside.

## 4. A finished kit needs a long tail

**What Diablo IV learned.** Masterworking gives a done build a long, visible upgrade track with a capstone moment.

**What this game has.** Temper: +1 to +10 on a Malevolent part of T4 or higher, each level lifting the main stat, the lane's benefit lines and the affix rolls (×1.16 at +10). A kit's seventy levels cost about ◆9.5 million, 23,000 materials and Chemicals. (The button's text still says "T4 parts"; it works on T5.) Beyond it, the New Truck and the Emporium's 824 Berries.

**Measured.** All seven parts at +10: **+0.69 threat on average, median +0.36**, from +0.04 to +4.63. Jugglers and Lancers gain about +1.0; Brawlers +0.32; a quarter of builds under +0.15.

**So:** the tail exists. It is flat (seventy identical clicks, no choice, no moment), and for half the builds it buys a third of a level. That is a weak return for the largest sink in the game.

**Options.**
- Put a choice at the end: at +10 a part takes one capstone you pick or roll (D4's capstone). It is also a natural home for a drop-only ingredient from point 3.
- Find out why Temper is worth 0.04 to some builds and 4.6 to one (not investigated).

## 5. Conditions should be readable

**What Diablo IV learned.** Conditional affixes made parts impossible to compare; most were removed.

**What this game does.** One conditional affix, Searing (damage above 50% heat), on 3 of 40 builds. The affix list is clean. The conditions live on lanes, sets and exotics instead: within 220 px, within 280 px (Bloom), beyond 300 px, on elites, when hot.

**Measured: the share of landed fuel that meets each condition** (T5, all forty builds):

| Condition | All builds | Range by run | Brawlers |
|---|---|---|---|
| Beyond 300 px | 80% | 67% to 96% | 78% |
| On an elite or boss | 57% | 20% to 82% | 55% |
| Gun above 50% heat (share of fuel fired) | 41% | 2% to 82% | 35% |
| Within 280 px (Bloom's +220%) | 25% | 7% to 38% | 28% |
| Within 220 px | 15% | 2% to 26% | 17% |

- **"Long range" is nearly always true and "close range" nearly never.** The pig stands on the truck; a mutant is close only if it survived the walk in. A close-range bonus pays when something has got through, so it likely pays a strong build less than a weak one (not measured).
- **The Brawler's identity is a condition that holds a sixth of the time.** Bloom's headline line applies to 28% of a Brawler's fuel. This is likely the root of the Brawler gap the flare-up patched.
- **"When hot" swings from 2% to 82%** by build. Searing is either most of an affix or none of one, and the part can't tell you which.

**Options.**
- Show the truth: the run summary (or the status sheet) prints the share of your fuel that met each condition last run. Cheap, and it makes every conditional line readable.
- Rethink "close" for a pig that doesn't move: count the mutants nearest the truck, or the front of the pack, not a distance most of them never reach.
- Leave far-range bonuses alone or rename them: at 80% they are plain damage.

## 6. Signature items stay fixed and few

**What Diablo IV learned.** Putting random rolls on top-tier items dissolved their identity; builds converged on the same few.

**What this game does.** Keystones and exotics have fixed effects. They roll rarity and affixes like any part, and those can be optimized, so there is no copy-farming. No change wanted there.

**Where it falls short of "signature".**
- **Seven keystones, four in use**, worth from 0.06 to 2.54 (point 1).
- **Forty-nine exotics, worth +0.35 on average** as a build's upgrade (−1.17 to +1.55; 15 of 40 builds gain more than half a level). That is a lot of named, bespoke items for a third of a level. D4's signature items define the build; these mostly garnish it.

**Options.**
- Fewer, louder exotics: fold seven a fuel into two or three that change how the fuel plays.
- Or accept exotics as the side-grade layer and say so in the Showroom.

## What I'd do first

1. **Point 3, drops at the top.** It is the gap D4's recent seasons closed, it's what you've enjoyed there, and nothing in the game answers it today. Design first, then a lab round on what a drop-only roll can be worth without breaking parity.
2. **Point 5, close range.** One counter on the run summary, then a redesign of what "close" means from a truck roof. It likely explains the Brawler gap better than gear does.
3. **Point 2, decoupling set pieces from lanes.** One lab round (the forty builds free to re-pick lanes with their set bonuses kept) says how much is on the table and which lanes are really dead.
4. Points 1, 4 and 6 follow from those: the unused keystones need a better pilot before a verdict, and Temper's capstone is where a drop-only ingredient would land.

## Data

- `tools/balance/results/audit0933_runs.csv`, `audit0933_summary.csv` (lab branch work/reworks-lab).
- `tools/balance/results/t5lab0932_a_runs.csv` (the ablations).
