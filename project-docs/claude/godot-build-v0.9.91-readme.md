# Malevolent Meat Master v0.9.91: the pace

The release notes, from the repository's README.

## What's new in v0.9.91 (the pace)

The second of the two releases the Career Progression Survey asked for. Its numbers were flown in test careers
first and brought back in a second survey, The Pace Numbers; this is what was chosen there. The flights are in
`claude/pace-flights-v0991`.

### The end: tempering is spread over the tiers

Seven parts to +10 cost ◆9,519,727, and all of it came after tier 5: five to eight hours of every career.

- **A tier holds so many levels.** Tier 2 holds +4, tier 3 +6, tier 4 +8, tier 5 +10. A keystone goes by the
  top tier you can build; an exotic is tier 5. Any quality can be tempered (it was Malevolent tier 4 and 5 only).
- **A level's Sprinkles are its own:** +1 to +4 are ◆300, 400, 600 and 800; +5 and +6 are ◆2,000 and 3,000;
  +7 and +8 are ◆8,000 and 12,000; +9 and +10 are ◆100,000 and 160,000. That is ◆287,100 a part and ◆2,009,700
  a build. It was ◆12,000 × 1.5 a level: ◆1,359,961 a part. The materials and Chemicals are as they were.
- **The hands temper along the road:** a part is tempered before its next tier step when the temper costs
  less Sprinkles, and before its rolls are worked. Left in the old order, the first temper still came at hour 8.5.
- **Finished is at the top tier.** A kit with nothing left to raise at tier 4 before tier 5 opens is waiting,
  and its line says so: TIER 5 OPENS AT THREAT 22 (BEST 18).

### Tiers 4 and 5 ask real amounts

- **Tier 5 opens at threat 22** (it was 24). The weaker builds sat under 24 for hours.
- **A set piece's step to tier 4** asks 1 trophy and 9 of its home's material (it asked none and 6). **To
  tier 5:** 5 trophies and 18 (it asked 3 and 9). The mutant materials are as they were.
- **An exotic** asks 5 trophies and 20 of the material of its faction's turf, beside its Sprinkles and its
  fuel's material. They are on MY BUILD's bill, so the 8-Ball flies for them.
- Flown: between hour 2 and hour 16 a career flew 7 to 33 of about 195 runs for a named material. It flew 4
  to 14.

### Favor buys materials

- **A faction sells its place's material for 200 favor and its boss's trophy for 1,000**, on the Map's place
  panel. The trophy is sold once you have beaten that boss.
- **The hands buy what MY BUILD's bill is short of** before a run, and keep the favor its blueprints still ask.
- It is a small help: 6 to 23 materials a career in the flights. A short bill is at the set's home and the
  favor is where the career farms.

### The first hour

- **The Showroom opens after 5 runs** (or at threat 6, as before). It was 12 runs with every other tab: 25
  minutes in which no build could be ordered.
- **A tier 1 part is ◆270** (it was ◆450).
- **A plain mutant drops Bits, Scrap or Chemicals at even odds.** A mutant drops by its pools: armor drops
  Scrap, a shield drops Chemicals, and one with neither dropped Bits every time. Under threat 5 almost nothing
  is armored or shielded. Flown, Oven Mitts' first two hours brought 4,749 Scrap, 3,670 Bits and 2,516
  Chemicals; they brought 1,664, 7,139 and 641.
- The first boss was meant to die at half an hour. No number does that: these two put it at 0.7 to 1.1 hours
  in the three builds flown (0.9 to 1.3 in v0.9.90). It dies about when the build's five pieces are on, and
  the pieces wait on runs.

### The Shed

A tier 4 step asks 400 of a common and a tier 5 step 900; the Shed holds 150 a level. A career that reached
tier 5 early waited two hours on a Shed that held 600. When a step of MY BUILD asks more than the Shed holds,
the hands build the Shed up before a run, and the Overseer leaves its Sprinkles.

### Flown and not taken

**MY BUILD's next step is not kept back from the Overseer.** That was the stronger answer to the first
survey's B1, and v0.9.90's flights made the case for it: a tier step waits hours after its tier opens. Flown
three ways, it put tiers on two to four hours sooner and finished the build one to two and a half hours later,
because the Smokehouse pays for the end. Kept back whatever it cost, it bought four Smokehouse upgrades in
seven hours. The cheap tempers fill the middle's gaps instead: the longest stretch with no step on the kit
was 1.3 and 1.5 hours. The switch is in the code, off (`Balance.SAVE_NEXT_STEP`).

### The release, flown

Four of the eight builds, 18 hours each on this build, nobody at the controls. Hours of play, v0.9.90 → v0.9.91.

| build | first boss | five pieces | tier 3 | tier 4 | tier 5 | finished |
|---|---|---|---|---|---|---|
| Oven Mitts Greased Feed | 1.0 → 0.8 | 1.0 → 0.7 | 7.3 → 6.1 | 9.6 → 8.0 | 11.3 → 9.6 | 18.1 → 13.1 |
| Boiler Room Redline | 0.9 → 0.8 | 1.3 → 1.1 | 6.6 → 4.5 | 8.1 → 8.5 | 9.3 → 9.7 | 15.6 → 12.4 |
| Coilworks EMP | 1.3 → 1.0 | 1.6 → 1.2 | 5.6 → 3.5 | 7.6 → 7.2 | 8.9 → 8.5 | 14.3 → 11.0 |
| Last Call Radiation Sickness | 1.3 → 1.1 | 1.6 → 1.5 | 9.9 → 9.4 | 12.5 → 13.2 | 14.1 → 14.9 | 21.1 → not by 18 |

- Three of the four finish between hour 11.0 and 13.1; the target was about twelve. Last Call had tier 5 on at
  hour 14.9 and every part at +10 at hour 18, with rolls left to work.
- **Worse:** Last Call's tier 4 and tier 5 are 0.7 and 0.8 hours later, and Boiler Room's 0.4. The tempers a
  part takes before a tier step are paid for there.
- The longest stretch with no step on the kit before the finish: 1.2 hours (Oven Mitts), 1.3 (Coilworks), 2.6
  (Boiler Room, hour 1.1 to 3.7) and 2.5 (Last Call, hour 1.5 to 4.0). The target was an hour. The long ones are
  early: the five pieces are on, and the keystone and tier 2 wait on runs and Sprinkles.
- The hands bought 12 to 27 materials with favor.

### Not done

- The New Truck careers (E5) and the Showroom's FINISHED count (E3). They are next.
- The amounts half as much again, the cheaper favor prices and the cheaper last tempers were not flown on
  their own, and were not chosen.
- One seed a build in every flight here.

### Under the hood

- `Balance.TEMPER_TIER_CAP` and `TEMPER_CASH_TABLE`; `GameState.temper_cap`; the order is in `raise_step`.
- `RecipeDB.SET_STEP` is a variable now and `RecipeDB.EXOTIC` is new; `exotic_cost` and `_ad_bill` carry the
  exotic's amounts.
- `GameState.favor_named_price`, `favor_named_block`, `buy_named`, `favor_kept`, `eightball_favor_buy`.
- `EnemyDB.drop_of` rolls a plain mutant's drop on its own stream (`run.gd`'s `plain_rng`), so a fight's rolls
  are the ones they were.
- `GameState.next_step_cash` and `eightball_shed`; `Balance.SHOWROOM_RUNS`, `TIER1_CASH_MULT`, `PLAIN_DROP`,
  `EXOTIC_AFTER_TIER` (0: off).
- `dev/career_lab.tscn` takes `tune=` (numbers to try) and writes the kit's level, its tempers and what favor
  bought.

### Tests

- `tests/v0991_test` (47 checks): the Showroom after 5 runs and tier 1 at ◆270, what a plain mutant drops,
  tempering's caps, costs and order, what tiers 4 and 5 and the exotic ask, favor buying materials and the
  hands' use of it, the Shed, no saving past the first tier, and the line when the next tier is not open.
- Fourteen older tests follow the new numbers: tier 5 at 22 (`v0712`, `v0928`, `v0932`), tempering (`v082`,
  `v0924`, `v0981`), the amounts (`v0988_loot`), an exotic's trophies (`v078`, `v084`, `v096`, `v099`, `v0923`),
  tier 1's price (`state`) and the finished line (`v0984`). The suite's 129 tests pass.
- The deep unattended run passed: 23 runs, deepest threat 38, the slowest frame 692 ms, none of a second or
  more.

