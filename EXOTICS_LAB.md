# The 49 reworked exotics in the lab (v0.9.40, in progress)

Status after two rounds: **7 of the 49 rules are worth a keystone, 14 are about half-way, 28 do little or nothing.** Nothing here is in the game. The work is on the branch `work/exotics-lab-0940`.

## What was decided (the survey)

- One exotic worn at a time, sized like a keystone: the build's second big choice.
- The flat damage lines go; an exotic is its rule. Drawbacks are fine where a rule needs one.
- An exotic works on its fuel in either tank, as now.
- Saves wearing several keep the igniter's (or the first found); the rest go to the stash.
- The one-exotic rule ships in the same build as the reworked effects.
- All 49 picks were the recommended option. The rules are listed in the tables below.

## How it was measured

- **Builds.** For each fuel, two Showroom builds that burn it (its first fuel where possible) whose keystone is not in the exotic's slot, at T5 Malevolent with near-perfect rolls. My baseline for them averages threat 27.4.
- **Runs.** Each starts at threat 20 on the build's home map and goes until the pig dies. Two seeds a build, each compared with the same build and seed. About 1,350 runs over two rounds.
- **Four versions of a build.** As it is (base); with the exotic as it is today, flat bonus included (old); with the exotic and nothing on it (bare); with the exotic and its new rule (new). **A rule's worth is new minus bare.**
- **The yardstick.** Taking a build's keystone off costs 1.85 threat on average (0.0 to 4.5). That is the size to aim for.
- **Precision.** Four runs a figure: about ±0.5 threat. Differences smaller than that mean nothing.

## What the lab found

1. **Today's exotics are worth +0.3 on average**, and that is with the hidden +100% stack damage every exotic gives its fuel (`Balance.EXO_BONUS`). 8 of 49 reach +1.5.
2. **Wearing an exotic costs something before its rule does anything.** It takes a slot that held a set piece. At T4 (as now) the bare exotic costs 0.9 on average and up to 2.8 in the line slot. Round 2 built the exotic on its lane's T5 part instead: the cost fell to 0.6 on average, but the shroud and line slots still cost 1 to 2.
3. **Rules that only add health damage do nothing at this depth.** Greased feed landed 106,000 extra Lard stacks in a run for no gain; Clarified and Slides off metal the same. At threat 27 and up the shields and armor are the long part of a mutant's life, so more fire on bare meat changes nothing. The rules that work spread fire through the pack, hit shells, or stop mutants.
4. **Rules that protect the pig measure as nothing** (Faraday cage, Slip and slide, Splash guard, Slag plating). The runs end when a wave swamps the pig, and blocking 8 hits in a run does not move that. They need a different measure (hits taken on a run with a fixed length), not bigger numbers.
5. **Rules that raise flow do nothing on a gun that is limited by heat** (Gusher: the runs came out identical to the bare exotic's).
6. Several rules as surveyed lost to the plain cone and were changed for round 2: Chain lightning (now the cone plus arcs beyond it), Glob launcher (bigger splat, +50%), Slides off metal and Clarified (the stacks land where they hit as well). Dirty bomb passing every stack to three mutants grew without end and hung the run; it now splits the stacks three ways.

## Results

Worth is the rule's own (new minus bare). Net is the build with the exotic and its rule against the build without an exotic (round 2: T5 exotic, no flat bonus).

### Rendered Lard

| Exotic | Slot | Rule | Worth, round 1 | Worth, round 2 | Bare exotic | Net on the build | Went off (one run) |
|---|---|---|---|---|---|---|---|
| Schmaltz Aorta | line | Rendering | +0.02 | **+0.32** | -0.69 | -0.37 | render:644 |
| Schmaltz Throat | nozzle | Slides off metal | -2.67 | **+0.13** | -0.31 | -0.18 | slide:138889 |
| Schmaltz Altar | chassis | Greased feed | +0.23 | **-0.04** | -0.11 | -0.15 | grease:106311 |
| Drippings Bellows | pump | Gusher | +0.00 | **+0.00** | -0.37 | -0.37 |  |
| Schmaltz Crown | igniter | Grease Bomb, by weight | +1.77 | **+1.84** | -0.54 | +1.30 | bomb:1586 |
| Drippings Sieve | filter | Clarified | -1.48 | **+0.05** | +0.07 | +0.12 | clar:108191 |
| Tallow Mitt | shroud | Slip and slide | -0.05 | **+0.00** | -1.24 | -1.24 | slip:588, slip_soft:2 |

### Swamp Napalm

| Exotic | Slot | Rule | Worth, round 1 | Worth, round 2 | Bare exotic | Net on the build | Went off (one run) |
|---|---|---|---|---|---|---|---|
| Swamp-King Aorta | line | Never dries | +0.45 | **+0.65** | -1.90 | -1.25 |  |
| Swamp-King Throat | nozzle | Contagion | +0.33 | **+1.55** | -0.15 | +1.40 | contagion:491112 |
| Swamp-King Altar | chassis | Ferment | -0.08 | **+0.05** | +0.56 | +0.61 |  |
| Jelly Bellows | pump | Glob launcher | -2.78 | **+0.35** | -0.84 | -0.49 | glob:204 |
| Swamp-King Crown | igniter | Plague | +1.83 | **+2.35** | -0.27 | +2.08 | plague:1960958 |
| Jelly Sieve | filter | Seeps through | +0.11 | **+0.50** | -0.38 | +0.12 |  |
| Bog Mitt | shroud | Tar pit | +3.17 | **+3.33** | -2.00 | +1.33 | stuck:269 |

### Thermite Slurry

| Exotic | Slot | Rule | Worth, round 1 | Worth, round 2 | Bare exotic | Net on the build | Went off (one run) |
|---|---|---|---|---|---|---|---|
| Forge-Heart Aorta | line | Smelter | +0.10 | **+0.19** | -0.19 | -0.00 | smelt:77 |
| Forge-Heart Throat | nozzle | Lance | +0.43 | **+0.58** | -0.07 | +0.51 |  |
| Forge-Heart Altar | chassis | Heat sink | +0.92 | **+0.91** | -0.04 | +0.87 |  |
| Crucible Bellows | pump | Meltdown | +0.07 | **+0.32** | -0.19 | +0.13 | melt:14 |
| Forge-Heart Crown | igniter | Melt-through | +0.01 | **-0.13** | +0.00 | -0.13 | meltthru:84 |
| Crucible Sieve | filter | Open wound | +0.08 | **+0.01** | -0.00 | +0.01 | wound:90 |
| Slag Mitt | shroud | Slag plating | +0.16 | **+0.23** | -0.12 | +0.11 | plate:69, plate_used:8 |

### Ion Gel

| Exotic | Slot | Rule | Worth, round 1 | Worth, round 2 | Bare exotic | Net on the build | Went off (one run) |
|---|---|---|---|---|---|---|---|
| Storm Aorta | line | Capacitor | +0.14 | **-0.09** | -1.93 | -2.02 | cap:359 |
| Storm Throat | nozzle | Chain lightning | -2.39 | **+0.03** | -0.82 | -0.79 | arc:19623 |
| Storm Altar | chassis | Parallel circuit | +0.18 | **+0.37** | +0.35 | +0.72 |  |
| Capacitor Bellows | pump | Pulse | +0.56 | **+1.03** | -0.07 | +0.96 | pulse:187 |
| Storm Crown | igniter | EMP | +3.00 | **+2.43** | -0.48 | +1.95 | emp:359 |
| Capacitor Sieve | filter | Overload, grounded | +0.00 | **+0.01** | -0.05 | -0.04 | ground:302 |
| Static Mitt | shroud | Faraday cage | +0.16 | **+0.00** | -0.90 | -0.90 |  |

### Rocket Hooch

| Exotic | Slot | Rule | Worth, round 1 | Worth, round 2 | Bare exotic | Net on the build | Went off (one run) |
|---|---|---|---|---|---|---|---|
| Rocket Aorta | line | Chaser | -0.48 | **+0.69** | -1.33 | -0.64 | chaser:62 |
| Rocket Throat | nozzle | Fireball | +0.44 | **+1.64** | -0.51 | +1.13 | fireball:1407 |
| Rocket Altar | chassis | Blowback | +0.00 | **+0.00** | -0.74 | -0.74 | blow:1 |
| Moonshine Bellows | pump | Redline | +1.26 | **+0.34** | -0.74 | -0.40 |  |
| Rocket Crown | igniter | White lightning | +0.66 | **+0.62** | +0.00 | +0.62 |  |
| Moonshine Sieve | filter | First through the door | +0.36 | **+0.12** | -0.89 | -0.77 |  |
| Mash Mitt | shroud | Rocket vent | +0.02 | **+0.54** | -0.67 | -0.13 | rvent:13 |

### Rad Syrup

| Exotic | Slot | Rule | Worth, round 1 | Worth, round 2 | Bare exotic | Net on the build | Went off (one run) |
|---|---|---|---|---|---|---|---|
| Half-Life Aorta | line | Half-life | +0.42 | **+0.85** | -0.18 | +0.67 | half:912 |
| Half-Life Throat | nozzle | Dirty bomb | +2.44 | **+2.40** | -1.43 | +0.97 | dirty:810 |
| Half-Life Altar | chassis | Lead-lined | +0.29 | **-0.02** | +0.14 | +0.12 |  |
| Isotope Bellows | pump | Dose | +0.40 | **+0.48** | -0.07 | +0.41 |  |
| Half-Life Crown | igniter | Critical Mass, for real | +1.24 | **+1.33** | -0.48 | +0.85 | crit:331 |
| Isotope Sieve | filter | Hard radiation | -0.05 | **+0.18** | -0.20 | -0.02 |  |
| Glowing Mitt | shroud | Afterglow | +0.06 | **+0.01** | -2.11 | -2.10 |  |

### Fryer Oil

| Exotic | Slot | Rule | Worth, round 1 | Worth, round 2 | Bare exotic | Net on the build | Went off (one run) |
|---|---|---|---|---|---|---|---|
| Deep-Fry Aorta | line | Seasoned oil | +0.28 | **+0.68** | -0.98 | -0.30 | season_reset:16 |
| Deep-Fry Throat | nozzle | Fry basket | -0.29 | **+0.00** | -0.55 | -0.55 |  |
| Deep-Fry Altar | chassis | Fry station | +0.38 | **+0.62** | -0.38 | +0.24 |  |
| Crackling Bellows | pump | Crispy | +0.37 | **+1.13** | -1.69 | -0.56 | crisp:799, crisp_kill:299 |
| Deep-Fry Crown | igniter | Battered, then fried | +0.75 | **+0.61** | -0.32 | +0.29 |  |
| Crackling Sieve | filter | Tenderise | +1.12 | **+0.21** | -0.35 | -0.14 |  |
| Batter Mitt | shroud | Splash guard | +0.01 | **+0.05** | -1.73 | -1.68 | guard:26 |

## Where each rule stands

- **Worth a keystone (rule 1.5 or more):** Tar pit, EMP, Dirty bomb, Plague, Grease Bomb by weight, Fireball, Contagion.
- **Half-way (0.5 to 1.5):** Critical Mass, Crispy, Pulse, Heat sink, Half-life, Chaser, Seasoned oil, Never dries, White lightning, Fry station, Battered then fried, Lance, Rocket vent.
- **Little or nothing:** the other 28, for the reasons in findings 3 to 5 or because the first numbers were small (most of Thermite's: its rules go off on an armor break, about 80 times a run).

## Open questions

1. **The slot cost.** Should the one exotic count as a piece of the build's set, so wearing it doesn't break the set? That would take the bare cost to about zero and let a rule be judged on its own.
2. **Defensive rules.** Measure them by hits stopped, and accept that they add no threat?
3. **Inert rules.** The health-only ones need a second form that reaches shells or the pack (as Test Kitchen and Hot Plate did in the sets lab).

## Files

- `scripts/run/run_exotic_rules.gd`: all 49 rules, each a mechanic starting `x_` on its fuel's tank.
- `tools/balance/exo0940.py`: the lab (`run TAG [numbers.json]`, `report TAG`); results in `tools/balance/results/exo0940_*`.
