# v0.9.9 balance report: for approval

v0.9.9 builds both surveys into the game: the hold limit, five new behaviors, the affix merges and four new affixes, 49 exotics with the lane chosen at crafting, and every set and keystone decision. The lab then tuned it toward the targets from the second survey. **Nothing ships until you approve this.**

All numbers come from the Showroom lab: the threat a robot pig holds with each of the 60 builds' base kits (every part T4 Malevolent, the build's home map from threat 20, 3 seeds). "Before" is v0.9.8 (relab b097). "After" is v0.9.9 as built (relab f1).

## The targets

| Target (from the survey) | Before | After | |
|---|---|---|---|
| Overall average about 25 (±0.5) | 24.90 | **24.89** | met |
| Every style within 0.75 of the overall | Juggler +2.94, Furnace −1.77 | Juggler **+0.98**, the rest within 0.45 | Juggler just over |
| No build more than 2 under or 3.5 over (about 22.9 to 28.4) | 20 outside, 22.1 to 32.2 | **7 outside**, 22.2 to 28.0 | 7 just under |
| A keystone build within 1 of the no-keystone average | 3 keystones 1.6 to 3.5 under | Fever Grip **−1.58**, the rest within 1 | Fever Grip over |
| An exotic and the best behavior each add +0.5 to +2.0, in every style | (see Upgrades) | (see Upgrades) | |
| No hold longer than about 15 s | 7 builds over 15 s, up to 96 s | **15 s**; 17.6 s with Pressure Cooker's window | met |

The spread across builds fell from 2.41 to 1.60 (standard deviation).

### By style

| Style | Before | After | Change |
|---|---|---|---|
| Brawler | 24.55 | 24.44 | −0.11 |
| Miser | 24.65 | 24.44 | −0.21 |
| Furnace | 23.13 | 24.53 | +1.40 |
| Lancer | 24.34 | 25.17 | +0.83 |
| Juggler | 27.84 | 25.87 | −1.97 |

### By set

| Set | Before | After | Change |
|---|---|---|---|
| Foundry Rig | 22.90 | 23.76 | +0.86 |
| Glacier Works | 24.08 | 24.01 | −0.07 |
| Thrift Shop | 24.52 | 24.06 | −0.46 |
| Steeple Works | 23.74 | 24.19 | +0.45 |
| Grease Fire | 24.81 | 24.27 | −0.54 |
| Pit Boss | 24.79 | 24.33 | −0.46 |
| Boiler Room | 22.87 | 24.47 | +1.60 |
| Deep Fryer | 24.05 | 24.71 | +0.66 |
| Tesla Coilworks | 24.16 | 25.00 | +0.84 |
| Slow Cooker | 25.34 | 25.24 | −0.10 |
| Hellmouth | 23.61 | 25.36 | +1.75 |
| Bandolier | 28.20 | 25.64 | −2.56 |
| Cocktail Hour | 27.85 | 25.88 | −1.97 |
| Moonshine Run | 27.48 | 26.09 | −1.39 |
| Meltdown | 25.11 | 26.33 | +1.22 |

### Keystones

| Keystone | Before | After | Same build without it | What it adds |
|---|---|---|---|---|
| None (19 builds) | 26.54 | 25.14 | | |
| Gatling Drum | 26.56 | 26.02 | 24.06 | +1.96 |
| Double Distill | 25.57 | 25.12 | 24.65 | +0.47 |
| Flashpoint | 23.01 | 25.07 | 23.34 | +1.73 |
| Blood Line | 23.77 | 24.21 | 24.35 | −0.14 |
| Fever Grip | 23.16 | 23.56 | 23.07 | +0.48 |

The "without it" column is new. It measures each keystone build again with the keystone swapped for the slot's own lane. Comparing against no-keystone builds mixes in their sets: the Fever Grip builds sit in the weakest sets (Foundry Rig, Glacier Works). In its own builds, Fever Grip adds +0.48. **Blood Line adds nothing (−0.14).** These builds rarely run dry, so firing on blood never comes up. +15% flow and a cheaper cost didn't change that.

### Fuels (by signature fuel)

| Fuel | Before | After |
|---|---|---|
| Thermite | 24.22 | 24.04 |
| Rad Syrup | 23.04 | 24.08 |
| Ion Gel | 25.16 | 24.69 |
| Fryer Oil | 24.72 | 24.70 |
| Lard | 25.84 | 24.94 |
| Hooch | 25.14 | 25.61 |
| Napalm | 25.93 | 26.03 |

## What the lab changed, past the survey answers (these need your approval)

The survey decisions alone left Juggler at 27.9 and Furnace at 23.4, with the overall 0.8 down at first. Set numbers alone barely moved a style: potency adds to a large sum, and about +25 to 30% damage buys one threat level. The lab reached for these:

- **Fuel reactions at 60% of their strength** (Balance.REACT_POWER; the BALANCE menu's reactions knob still scales on top). Juggling fuels was the biggest lead.
- **A third tank costs 30% flow** (was 15%; the second still costs 15%). A third tank was worth about +2.2 threat.
- **Carousel lane:** +20% stack damage after a swap (was +30%).
- **Juggler sets:**
  - Bandolier's 3-piece: +15% for 3 s (survey +25%).
  - Cocktail Hour: +5% per fuel swapped to (up to +15%), and MOLOTOV MIX +5% per fuel burning on the mutant (up to +20%; survey +30%, up to +120%).
  - Moonshine Run: +25% flow on a swap (survey +40%), and STILL HOT on every fourth unit (was every unit), +30%.
- **Furnace sets:**
  - Foundry Rig's FOCUS: +5% a second, up to +100% (survey +3%, up to +60%). ANVIL: +200% (survey +40%).
  - Boiler Room: 2-piece +35%; 3-piece heat is damage at +1.2% per 1% heat, up to +120% (survey +1% per 2%).
  - Hellmouth 2-piece: +220% (survey +150%).
- **Pit Boss 2-piece:** +70% within 260 px (survey +50%).
- **Keystones:**
  - Flashpoint: ×1.8 (survey ×1.3).
  - Fever Grip: +4% per 5% heat (survey +1% per 3%), plus a 40% bigger heat cap.
  - Blood Line: every 60 units (survey 45), plus +15% flow.
- **Rad Syrup:** damage +6% (0.18 → 0.19).
- **Pressure Cooker's window now ends in a lockout.** Its full vent became a lockout, so no hold runs past it. The longest hold is about 18 s, once every 45 s.

## The lab pilot (and the Shoggoth)

Survey item I6 asked to teach the pilot fuel discipline. Three habits were measured on the 12 builds the changes moved most (3 seeds):
- the old trickle: swap to any tank with fuel, and fire whenever there's a unit;
- wait for 10%;
- wait for 25%.

**The old trickle was best on average (27.4, against 26.1 and 24.6).** Bandolier Napalm was the exception: it plays 4.7 better when it waits. The pilot now fires each build with whichever of the two habits it plays best: 42 builds wait for 10%, 18 trickle. In the game, the Shoggoth keeps the trickle. The pilot also stays on one fuel when the build has Fixated, as a player would.

{UPGRADES}

## What's still off, with options

1. **Juggler +0.98** (target 0.75). Cocktail Juggler (Gatling Drum) is the top build at 27.85.
   - (a) Accept it.
   - (b) Reactions at 50% (another −0.3 or so to Juggler).
   - (c) Gatling Drum's units cost 1.5 fuel from each tank.
2. **Fever Grip −1.58 against no keystone** (target 1). It adds +0.48 in its own builds; its builds sit in the weak sets.
   - (a) Accept it: the gap is the sets'.
   - (b) Lift Foundry Rig and Glacier Works further.
   - (c) Fever Grip +1% per 1% heat.
3. **Blood Line adds nothing** in its builds.
   - (a) Accept it: the 10 builds that wear it still land at 24.2.
   - (b) Rework it to something those builds use: for example, "+25% flow; with the tank empty it keeps firing on blood".
4. **Seven builds just under the floor** (22.2 to 22.8). Thrift Miser 22.22, Slow Cooker Fryer 22.58, Glacier Ion 22.67, Glacier Rad 22.74, Pit Boss Fryer 22.75, Foundry Rad 22.79, Thrift Shop Rad 22.80.
   - (a) Accept them.
   - (b) Lift Thrift Shop and Glacier Works a step.

My recommendation: 1a, 2a, 3b, 4a. Then ship v0.9.9, and put the economy defaults in v0.9.10.

## Files

- Lab scripts in `tools/balance` (lab099.py, targets099.py, botall099.py, ads099.py).
- Lab results: l099_f1 (the build), l099_p1 to p6 (the tuning rounds), keyctl099.csv (keystones), and the Showroom screens (ex, mu, af, ad).
- The decisions: `claude/itemization-decisions-v099.md`.
