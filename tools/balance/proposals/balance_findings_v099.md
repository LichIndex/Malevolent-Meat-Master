# Balance findings before v0.9.9

What "similar performance" should mean, what the hold limit costs, and where things fall behind. Data comes from the Showroom lab (relab b097: 60 builds, base kits, every part T4 Malevolent, seeds 601 to 603) and a new hold test (k099). The round-two survey (Balance Intent) asks for the targets and approvals. Nothing here is built yet.

## Today's spread

- Overall average lab threat: **24.9**. Single builds run from 22.1 to 32.2. 17 builds sit under 23, and 4 sit over 28.5: Bandolier Lard 32.2, Cocktail Juggler 31.5, Moonshine Run Fryer 29.5 and Bandolier Juggler 28.6.

| Style | Average | Range |
|---|---|---|
| Juggler | 27.8 | 23.6 to 32.2 |
| Miser | 24.7 | 22.4 to 28.3 |
| Brawler | 24.6 | 22.8 to 26.8 |
| Lancer | 24.3 | 22.6 to 28.2 |
| Furnace | 23.1 | 22.1 to 24.0 |

## The hold limit, measured (k099)

The lab pilot gained a hold budget. A virtual heat bar fills in 15 s of fire from cold and empties at the build's own cooling rate. The pilot vents on whichever bar is higher, the real one or this one. It also reports its longest unbroken stretch of fire. The free runs match b097 to within 0.005.

- **The average goes from 24.90 to 24.77 (−0.13).**
- Only 7 builds held fire longer than 15 s: Foundry Hooch 96 s, Boiler Room Lard 64, Foundry Fryer 62, Glacier Rad 44, Boiler Room Fryer 29, Boiler Room Rad 17 and Glacier Thermite 15. All are slow-burning Furnace or Glacier builds near the bottom, and none loses more than about 0.4. Holding the trigger wasn't making them strong.
- The builds that lose the most fire about 80% of the time and make little heat: Bandolier Lard −2.0, Steeple Rad −1.3, Pit Boss Ring −1.1, Bandolier Juggler −1.0, Thrift Shop Hooch −0.8, Bandolier Ion −0.8 and Thrift Shop Napalm −0.7. Most of them are above the average.
- **The pilot underplays Bandolier Napalm.** Made to pause, it goes from 23.6 to 28.0 on all three seeds. Played freely, it runs its tanks dry (6% of the run) and swaps about 200 times. Its lab number reflects the pilot, not the build.
- This test models the 15 s target only. The 70% floor on heat cuts, the trims (shroud III, Frost Napalm, Pit Boss's 3-piece) and the Glacier rework come in with the build itself.

## Where things fall behind

**Keystones.** Builds with no keystone average 26.5 (19 builds, counting the 7 that lost Shoggoth Bladder with tank mods).

| Keystone | Builds | Average |
|---|---|---|
| Gatling Drum | 7 | 26.6 |
| Double Distill | 5 | 25.6 |
| Blood Line | 10 | 23.8 |
| Fever Grip | 7 | 23.2 |
| Flashpoint | 12 | 23.0 |

Afterburner and Backdraft Ring are in no Showroom build. The lockout takes away the costs of Afterburner (overheat damage ×2) and Fever Grip (overheat hits HP), and PRESSURE COOKER's point (3 s with no overheat damage).

**Behaviors** widen the gap. A build's best behavior gain correlates 0.72 with its lab number. By style, the best behavior adds: Juggler 1.80, Miser 1.36, Brawler 1.11, Lancer 0.90, Furnace 0.44 and Flashpoint 0.12. Nothing measurable for 10 of the 12 Flashpoint builds, since Spreading and Toxic do nothing there. Volatile adds at most 0.4 to any build, and about nothing to most. Spreading gives the top builds +3.6 to +3.9.

**Exotics** (from the p083 screen, which predates the current lab). Each build's best exotic was worth +1.56 on average. With only the kept ranks (shroud left out, since its rework is new), it's +0.98. The loss falls mostly on Juggler builds (2.47 → 0.97), so every style ends up between 0.9 and 1.1. Choosing the lane at craft time should lift these a little, since a forced lane often cost a build (chassis rank II averaged −1.0 on the Saddle lane).

**Fuels** (by signature fuel):

| Fuel | Average |
|---|---|
| Rad Syrup | 23.0 |
| Thermite | 24.2 |
| Fryer Oil | 24.7 |
| Hooch | 25.1 |
| Ion Gel | 25.2 |
| Lard | 25.8 |
| Napalm | 25.9 |

**Lanes** (in Showroom builds, so partly a reflection of the builds that wear them):
- Trailing: Fan nozzle 23.1, Accumulator pump 23.3, Smoulder igniter 23.3, Insulated shroud 23.4, Siphon pump 23.5, Spool line 23.5. The Saddle Tank is in one build.
- Leading: Gusher, Bloom, Carousel, Booster, Flash, Catalyst and Vent Cowl.

**Sets** (lowest first):

| Set | Average |
|---|---|
| Boiler Room | 22.9 |
| Foundry Rig | 22.9 |
| Hellmouth | 23.6 |
| Steeple Works | 23.7 |
| Deep Fryer | 24.1 |
| Glacier Works | 24.1 |
| Tesla Coilworks | 24.2 |
| Thrift Shop | 24.5 |
| Pit Boss | 24.8 |
| Grease Fire | 24.8 |
| Meltdown | 25.1 |
| Slow Cooker | 25.3 |
| Moonshine Run | 27.5 |
| Cocktail Hour | 27.9 |
| Bandolier | 28.2 |

**Affixes.** Nothing on the list serves heat (Furnace) or range and elites (Lancer).

## Proposed to close the gaps (in the round-two survey)

- **Targets:** overall about 25 (±0.5); every style within 0.75 of it; single builds between about 23 and 28.5. A build's exotic and its best behavior each add +0.5 to +2.0, in every style. Gaps close where they open (set, keystone, lane, fuel), not with global numbers. The pilot learns fuel discipline before the relab.
- **Keystones:**
  - A keystone build lands within 1 of the no-keystone average.
  - Flashpoint's burn lands at 1.3 times its total.
  - Fever Grip goes to +1% per 3% heat, and its cost becomes a lockout twice as long.
  - Blood Line costs 1 armor every 45 units, not 30.
  - Afterburner's cost becomes a lockout twice as long.
  - Backdraft Ring gets labbed into a Brawler build.
- **Behaviors:**
  - Spreading carries a fifth of the stacks, not a quarter.
  - Volatile is reworked: burning kills explode for 10% of the mutant's max health.
  - New behaviors: **Backfire** (a lockout blasts 3 stacks on everything within 200 px) and **Marked** (an elite you hit takes +25% from every stack for 5 s). **Overkill** (damage past a kill carries on) is an option.
- **Affixes:**
  - The merges become Recycling (fuel regen +10% to +25%) and Cooled (−4% to −10% heat and +4% to +10% cooling).
  - New affixes: **Searing** (+10% to +25% above 50% heat) and **Far-Reaching** (+10% to +25% beyond 300 px). Headhunting (vs elites and bosses) and Point-Blank (within 220 px) are options.
  - The ads' affixes get re-picked after v0.9.9.
- **Fuels and lanes:** Rad Syrup is tuned on its own numbers. A lane pass runs in the lab before any lane is tuned.
- **Open from round 1:**
  - Burn-off and Flashpoint don't change the 0.25 s tick, so they stay outside the tick rule.
  - Overheat damage goes away under the lockout.
  - The guide's claim that burn duration does nothing under Flashpoint is wrong in the code: the whole burn lands at once, so a longer burn lands more.

## Tools

- `tools/balance/hold_lab.py run|report` runs the hold test.
- The lab pilot has `hold_budget` and `hold_lock` knobs, and its runs now record `max_hold`.
