# The 49 reworked exotics in the lab (v0.9.40, in progress)

Status after four rounds (about 1,800 runs): **16 of the 49 rules are worth a keystone, 20 are about half-way, 13 are still weak.** Nothing here is in the game. The work is on the branch `work/exotics-lab-0940`.

## What was decided

From the survey:
- One exotic worn at a time, sized like a keystone: the build's second big choice.
- The flat damage lines go; an exotic is its rule. Drawbacks are fine where a rule needs one.
- An exotic works on its fuel in either tank, as now.
- Saves wearing several keep the igniter's (or the first found); the rest go to the stash.
- The one-exotic rule ships in the same build as the reworked effects.

After round 2:
- The exotic does **not** count as a piece of the build's set. A rule has to pay for the slot it takes.
- Inert rules get a second form.
- Rules that only protected the pig are replaced with offensive ones.

## How it was measured

- **Builds.** For each fuel, two Showroom builds that burn it (its first fuel where possible) whose keystone is not in the exotic's slot, at T5 Malevolent with near-perfect rolls. They average threat 27.4.
- **Runs.** Each starts at threat 20 on the build's home map and goes until the pig dies. Two seeds a build, each compared with the same build and seed.
- **Versions of a build.** As it is (base); with the exotic as it is today, flat bonus included (today); with the exotic and nothing on it (bare); with the exotic and its new rule (net). **A rule's worth is net minus bare.**
- **The yardstick.** Taking a build's keystone off costs 1.85 threat on average (0.0 to 4.5).
- **Precision.** Four runs a figure: about ±0.5 threat.
- **The exotic's part.** From round 2 the exotic is built on its lane's T5 part (T4 today). At T4 the bare exotic cost 0.9 threat on average; at T5 it costs 0.6, and 1 to 2 in the line and shroud slots, because it still takes a set piece's place.

## What the lab found

1. **Today's exotics are worth +0.3 on average**, with the hidden +100% stack damage every exotic gives its fuel (`Balance.EXO_BONUS`) included.
2. **A rule on a fuel only matters while that fuel is firing.** Lard, Fryer Oil and Napalm hurt health only. At threat 27 and up shields and armor are the long part of a mutant's life, and the lab's pilot stops firing a fuel that can't bite them. Greased feed landed 106,000 extra Lard stacks in a run for no gain.
3. **What works:** rules that spread fire through the pack (Plague, Contagion, Dirty bomb, Grease Bomb, Fireball), rules that hit or bypass shells (EMP, Seeps through, the shell floors), and rules that stop mutants (Tar pit, Pulse).
4. **Letting a health-only fuel bite shells is worth a keystone on its own.** Lard at x1.4 against shields and armor: +1.55. Gusher did nothing in three rounds; adding "bites shells at x1.0" to it: +1.57.
5. **Rules that protect the pig measured as nothing** and were replaced. Two of the replacements are still weak (Static bolt, Hot splash).
6. **Swamp Napalm is done.** All seven of its rules are worth 1.5 to 3.3. Every other fuel has two to four weak ones left.
7. Dirty bomb passing every stack to three mutants grew without end and hung the run; it now splits the stacks three ways.

## Where every exotic stands

"Today, net" is the exotic as it is in the game. Bare, worth and net are the reworked exotic at T5 with no flat bonus.

### Fryer Oil

| Exotic | Slot | Rule as it stands | Today, net | Bare | Rule's worth | Net |
|---|---|---|---|---|---|---|
| Deep-Fry Altar | chassis | Fry station | +1.71 | -0.38 | **+0.62** | +0.24 |
| Crackling Sieve | filter | Tenderise | +2.01 | -0.35 | **+0.83** | +0.48 |
| Deep-Fry Crown | igniter | Battered, then fried | +0.02 | -0.32 | **+1.19** | +0.87 |
| Deep-Fry Aorta | line | Seasoned oil | -1.84 | -0.98 | **+1.22** | +0.24 |
| Deep-Fry Throat | nozzle | Fry basket, second form: Fryer Oil bites shells at x1.0 | -0.28 | -0.55 | **+0.59** | +0.04 |
| Crackling Bellows | pump | Crispy | -0.19 | -1.69 | **+1.58** | -0.11 |
| Batter Mitt | shroud | Hot splash (was Splash guard): a Fryer kill spits oil on those around it | -0.31 | -1.73 | **-0.16** | -1.89 |

### Rocket Hooch

| Exotic | Slot | Rule as it stands | Today, net | Bare | Rule's worth | Net |
|---|---|---|---|---|---|---|
| Rocket Altar | chassis | Kick (was Blowback): every 50 units the cone takes extra stacks | +0.88 | -0.74 | **+0.95** | +0.21 |
| Moonshine Sieve | filter | Shell-cracker (was First through the door): Hooch hits a shell under half harder | +0.36 | -0.89 | **+0.07** | -0.82 |
| Rocket Crown | igniter | White lightning | +1.61 | +0.00 | **+0.62** | +0.62 |
| Rocket Aorta | line | Chaser | +0.32 | -1.33 | **+0.69** | -0.64 |
| Rocket Throat | nozzle | Fireball | +0.50 | -0.51 | **+1.64** | +1.13 |
| Moonshine Bellows | pump | Redline | -0.48 | -0.74 | **+1.16** | +0.42 |
| Mash Mitt | shroud | Rocket vent | +0.94 | -0.67 | **+1.02** | +0.35 |

### Ion Gel

| Exotic | Slot | Rule as it stands | Today, net | Bare | Rule's worth | Net |
|---|---|---|---|---|---|---|
| Storm Altar | chassis | Parallel circuit | +1.58 | +0.35 | **+0.92** | +1.27 |
| Capacitor Sieve | filter | Overload, second form: Ion Gel bites health and armor at x1.2 | +1.20 | -0.05 | **+0.02** | -0.03 |
| Storm Crown | igniter | EMP | +0.64 | -0.48 | **+2.43** | +1.95 |
| Storm Aorta | line | Capacitor, with a stun | -2.04 | -1.93 | **+0.43** | -1.50 |
| Storm Throat | nozzle | Chain lightning: the cone plus arcs beyond it | +0.17 | -0.82 | **+0.80** | -0.02 |
| Capacitor Bellows | pump | Pulse | +1.25 | -0.07 | **+2.00** | +1.93 |
| Static Mitt | shroud | Static bolt (was Faraday cage): every 4 s a bolt stuns the mutant nearest the pig | +0.57 | -0.90 | **+0.04** | -0.86 |

### Rendered Lard

| Exotic | Slot | Rule as it stands | Today, net | Bare | Rule's worth | Net |
|---|---|---|---|---|---|---|
| Schmaltz Altar | chassis | Greased feed, second form: the other tank's fuel splashes onto mutants beside the ones it hits | +0.51 | -0.11 | **+0.17** | +0.06 |
| Drippings Sieve | filter | Clarified, second form: Lard bites shields and armor at x1.4 | +2.32 | +0.07 | **+1.55** | +1.62 |
| Schmaltz Crown | igniter | Grease Bomb, by weight | +0.09 | -0.54 | **+1.84** | +1.30 |
| Schmaltz Aorta | line | Rendering: a Lard kill refills the tank and throws grease at the 3 nearest | -1.60 | -0.69 | **-0.03** | -0.72 |
| Schmaltz Throat | nozzle | Greased shell (was Slides off metal): Lard on a shelled mutant raises the shell damage other fuels do | -0.12 | -0.31 | **+0.36** | +0.05 |
| Drippings Bellows | pump | Gusher, second form: Lard adds no heat, +50% flow, and bites shells at x1.0 | -1.00 | -0.37 | **+1.57** | +1.20 |
| Tallow Mitt | shroud | Bowling (was Slip and slide): a shoved mutant stuns and greases those beside it | -0.60 | -1.24 | **+0.36** | -0.88 |

### Swamp Napalm

| Exotic | Slot | Rule as it stands | Today, net | Bare | Rule's worth | Net |
|---|---|---|---|---|---|---|
| Swamp-King Altar | chassis | Ferment, second form: Napalm bites shields and armor at x1.2 | +1.66 | +0.56 | **+2.80** | +3.36 |
| Jelly Sieve | filter | Seeps through | +3.79 | -0.38 | **+2.36** | +1.98 |
| Swamp-King Crown | igniter | Plague | +1.13 | -0.27 | **+2.35** | +2.08 |
| Swamp-King Aorta | line | Never dries, plus each landing makes the Napalm on it hit harder | -2.78 | -1.90 | **+2.88** | +0.98 |
| Swamp-King Throat | nozzle | Contagion | +1.64 | -0.15 | **+1.55** | +1.40 |
| Jelly Bellows | pump | Glob launcher (bigger splat, x2.5) | -0.42 | -0.84 | **+2.23** | +1.39 |
| Bog Mitt | shroud | Tar pit | -0.48 | -2.00 | **+3.33** | +1.33 |

### Rad Syrup

| Exotic | Slot | Rule as it stands | Today, net | Bare | Rule's worth | Net |
|---|---|---|---|---|---|---|
| Half-Life Altar | chassis | Heavy syrup (was Lead-lined): Rad Syrup hits +80% | +0.59 | +0.14 | **+0.65** | +0.79 |
| Isotope Sieve | filter | Hard radiation, second form: the aged part bites shells harder | +0.32 | -0.20 | **+0.42** | +0.22 |
| Half-Life Crown | igniter | Critical Mass | +0.49 | -0.48 | **+1.58** | +1.10 |
| Half-Life Aorta | line | Half-life | -1.60 | -0.18 | **+0.98** | +0.80 |
| Half-Life Throat | nozzle | Dirty bomb (stacks split three ways) | -0.93 | -1.43 | **+2.40** | +0.97 |
| Isotope Bellows | pump | Dose | +0.69 | -0.07 | **+0.79** | +0.72 |
| Glowing Mitt | shroud | Glow (was Afterglow): a glowing mutant passes Rad stacks to those beside it | +0.28 | -2.11 | **+1.40** | -0.71 |

### Thermite Slurry

| Exotic | Slot | Rule as it stands | Today, net | Bare | Rule's worth | Net |
|---|---|---|---|---|---|---|
| Forge-Heart Altar | chassis | Heat sink, plus +50% while it burns heat | +0.40 | -0.04 | **+1.06** | +1.02 |
| Crucible Sieve | filter | Held open (was Open wound): other fuels hit the armor of a mutant burning with Thermite harder | +0.68 | -0.00 | **+0.22** | +0.22 |
| Forge-Heart Crown | igniter | Spray (was Melt-through): broken armor hits the armor around it | +0.64 | +0.00 | **+1.06** | +1.06 |
| Forge-Heart Aorta | line | Smelter, plus a splash of Thermite on an armor break | +0.20 | -0.19 | **+0.20** | +0.01 |
| Forge-Heart Throat | nozzle | Lance | +0.04 | -0.07 | **+0.90** | +0.83 |
| Crucible Bellows | pump | Meltdown | +0.45 | -0.19 | **+0.37** | +0.18 |
| Slag Mitt | shroud | Tempered (was Slag plating): an armor break makes the next units of any fuel hit harder | +0.74 | -0.12 | **+0.57** | +0.45 |

## Still weak (rule worth under 0.5)

- **Rendered Lard:** Rendering, Greased shell, Greased feed, Bowling. Lard's rules need to make Lard worth firing at depth, as Clarified and Gusher now do.
- **Thermite Slurry:** Smelter, Meltdown, Held open. They go off on an armor break (about 80 times a run) or on an overheat (18 times), which is too rare to matter at these sizes.
- **Ion Gel:** Capacitor, Overload, Static bolt.
- **Rocket Hooch:** Shell-cracker.
- **Rad Syrup:** Hard radiation.
- **Fryer Oil:** Hot splash.

Also short of a keystone once the slot is paid for: most line and shroud exotics, whose bare cost is 1 to 2 threat.

## Limits of this lab

- The pilot picks the fuel with the better multipliers against what it is aiming at and can abandon a tank for a whole run. A player who swaps on purpose would get more from rules on the second fuel than the lab shows.
- Rules that need a player's timing (Pulse, Chaser, Redline) are flown by simple pilot rules.
- Two builds a fuel and two seeds: a rule that suits a third build better is not seen.
- Numbers for each round are in `tools/balance/results/exo0940_r*_numbers.json`.

## Files

- `scripts/run/run_exotic_rules.gd`: every rule, each a mechanic starting `x_` on its fuel's tank.
- `tools/balance/exo0940.py`: the lab (`run TAG [numbers.json] [only]`, `report TAG`).
- `tools/balance/results/exo0940_summary.csv`: the table above with each rule's numbers.
