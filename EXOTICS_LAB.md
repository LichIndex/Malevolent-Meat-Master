# The 49 reworked exotics in the lab (v0.9.40)

Status after ten rounds (about 2,700 runs): **all 49 exotics have a rule of their own; 24 are worth a keystone, 24 are worth 0.8 to 1.5 threat, and one (Forge-Heart Aorta) is at 0.7.** None is inert. Nothing here is in the game yet: the work is on the branch `work/exotics-lab-0940`. The build structure that goes with it is in `STRUCTURE_LAB.md`.

## What was decided

- One exotic worn at a time, sized like a keystone.
- The flat damage lines go; an exotic is its rule. Drawbacks are fine where a rule needs one.
- An exotic works on its fuel in either tank.
- Saves wearing several keep the igniter's (or the first found); the rest go to the stash.
- The exotic does not count as a set piece.
- Inert and defensive rules were to be reworked, with free permission to scrap any and rebuild it from scratch. 31 of the 49 no longer match the survey pick; the tables give what each does now.

## How it was measured

- **Builds.** For each fuel, two Showroom builds that burn it whose keystone is not in the exotic's slot, at T5 Malevolent with near-perfect rolls (mean threat 27.4).
- **Runs.** From threat 20 on the build's home map until the pig dies; two seeds a build, each compared with the same build and seed.
- **Worth** is the build with the exotic and its rule minus the build with the same exotic and no rule (bare). **Net** is against the build with no exotic, six set pieces and its keystone.
- **The yardstick.** Taking a build's keystone off costs 1.85 threat on average.
- **Precision.** Four runs a figure: about ±0.5 threat. Worth and net are from each exotic's latest round.
- The exotic is built on its lane's T5 part (T4 today) and carries no flat bonus (today every exotic adds +100% to its fuel's stacks).

## What the lab found

1. **Today's exotics are worth +0.3 on average**, flat bonus included.
2. **More damage on one mutant does little; reaching the pack does a lot.** A run ends when the pig is swamped. Doubling a fuel's damage often moved nothing, while spreading fire (Plague, Contagion, Dirty bomb, Grease Bomb), hitting shells across a crowd (EMP, Spray) and stopping mutants (Tar pit, Pulse, Overload) each moved 1.5 to 3.5 threat.
3. **Stuns are the strongest lever in the game.** A 0.8 s stun on each Hooch kill was worth +8.2 threat and one run never ended; at 0.1 s it is worth +1.6. Stun lengths here are small on purpose.
4. **A fuel that can't bite shells is left in the tank at depth.** Letting Lard or Fryer Oil bite shields and armor is worth a keystone by itself (Clarified, Rendering, Gusher, Fry basket).
5. **Rules that only protected the pig measured as nothing** and were replaced with offensive ones.
6. **Rules tied to burning stacks did nothing on builds whose fire lands all at once** (Flashpoint, the Flash igniter). The rules now read a flashed volley as they read a burn.
7. **Dirty bomb as surveyed grew without end and hung the run**; it splits its stacks three ways.

## Where every exotic stands

### Fryer Oil

| Exotic | Slot | What it does now | Worth | Bare | Net |
|---|---|---|---|---|---|
| Deep-Fry Altar | chassis | Fry station: +4% Fryer damage for each raw cut you carry (to +150%) | **+1.52** | -0.38 | +1.14 |
| Crackling Sieve | filter | Tenderise: a shell with Fryer Oil on it takes x3.5 from the other fuel; Fryer Oil is +30% on bare health | **+1.74** | -0.35 | +1.39 |
| Deep-Fry Crown | igniter | Battered, then fried: each stack of another fuel on a mutant makes Fryer Oil hit it 8% harder (to +200%); fried cuts +50% | **+1.19** | -0.32 | +0.87 |
| Deep-Fry Aorta | line | Seasoned oil: every Fryer kill adds 2% Fryer damage this run (to +200%); firing the tank dry resets it | **+1.35** | -0.98 | +0.37 |
| Deep-Fry Throat | nozzle | Fry basket: 25% more cone, 12% more reach, and Fryer Oil bites shields and armor at x1.4 | **+2.48** | -0.55 | +1.93 |
| Crackling Bellows | pump | Crispy: 2 s in the oil and a mutant is crispy: +150% from everything, and it shatters under 25% health | **+2.43** | -1.69 | +0.74 |
| Batter Mitt | shroud | Fried stiff: a mutant Fryer Oil touched in the last 2.5 s is slowed 50% | **+0.94** | -1.73 | -0.79 |

### Rocket Hooch

| Exotic | Slot | What it does now | Worth | Bare | Net |
|---|---|---|---|---|---|
| Rocket Altar | chassis | Kick: every 50 units of Hooch, everything in the cone takes 24 extra stacks and a 0.4 s stun | **+1.81** | -0.74 | +1.07 |
| Moonshine Sieve | filter | Door-kicker: a shell Hooch breaks blows in: 30 stacks and a stagger on everything within 120 px | **+0.97** | -0.89 | +0.08 |
| Rocket Crown | igniter | Flashbang: a Hooch kill staggers everything within 80 px (0.1 s) and leaves 4 stacks on it | **+1.58** | +0.00 | +1.58 |
| Rocket Aorta | line | Rocket line: every 3 s a rocket lands 40 Hooch stacks and a 1 s stun on the thickest knot in range | **+1.93** | -1.33 | +0.60 |
| Rocket Throat | nozzle | Fireball: a mutant that dies with Hooch on it lands twice what its Hooch had left on everything within 90 px | **+1.64** | -0.51 | +1.13 |
| Moonshine Bellows | pump | Redline: past half heat Hooch hits up to +300%, and heats the gun 25% faster | **+1.19** | -0.74 | +0.45 |
| Mash Mitt | shroud | Rocket vent: an overheat with Hooch loaded is dumped forward as 60 stacks; heat drops to 30% (every 8 s) | **+0.93** | -0.67 | +0.26 |

### Ion Gel

| Exotic | Slot | What it does now | Worth | Bare | Net |
|---|---|---|---|---|---|
| Storm Altar | chassis | Parallel circuit: with Ion Gel in a tank, the other fuel bites shields at x3.0 or better | **+1.26** | +0.35 | +1.61 |
| Capacitor Sieve | filter | Overload: a shield Ion Gel pops stuns everything within 110 px for 1 s, and that mutant takes +100% for 4 s | **+3.50** | -0.05 | +3.45 |
| Storm Crown | igniter | EMP: a shield Ion Gel pops deals 20% of what it held to everything within 120 px | **+2.43** | -0.48 | +1.95 |
| Storm Aorta | line | Storm line: every 4 s, 20 Ion stacks and a 1 s stun on everything within 320 px of the muzzle | **+1.11** | -1.93 | -0.82 |
| Storm Throat | nozzle | Chain lightning: the cone as always, plus 8 arcs beyond it at x6 | **+0.93** | -0.82 | +0.11 |
| Capacitor Bellows | pump | Pulse: Ion Gel charges for 2 s and fires it all at once in a double cone at +80%, with a half-second stun | **+2.00** | -0.07 | +1.93 |
| Static Mitt | shroud | Static field: every 2.5 s, 15 Ion stacks and a 1.5 s stun on everything within 300 px of the pig | **+1.49** | -0.90 | +0.59 |

### Rendered Lard

| Exotic | Slot | What it does now | Worth | Bare | Net |
|---|---|---|---|---|---|
| Schmaltz Altar | chassis | Greased feed: every 5 s the feed coughs grease over the cone: 4 Lard stacks and a 50% slow for 2 s | **+0.90** | -0.11 | +0.79 |
| Drippings Sieve | filter | Clarified: Lard bites shields at x2.0 and armor at x1.0 | **+1.33** | +0.07 | +1.40 |
| Schmaltz Crown | igniter | Grease Bomb, by weight: a mutant that dies with Lard on it bursts; the blast grows with its size and its Lard | **+1.84** | -0.54 | +1.30 |
| Schmaltz Aorta | line | Rendering: Lard bites armor at x2.0 and shields at x1.0; a Lard kill refills the tank | **+3.38** | -0.69 | +2.69 |
| Schmaltz Throat | nozzle | Slip: Lard takes a mutant's feet away (stunned 1.5 s, again every 3 s) | **+0.96** | -0.31 | +0.65 |
| Drippings Bellows | pump | Gusher: Lard adds no heat, flows +50% and bites shields and armor at x1.0 | **+1.57** | -0.37 | +1.20 |
| Tallow Mitt | shroud | Slick: whatever the gun hits, with any fuel, is slowed 30% for a second | **+1.00** | -1.24 | -0.24 |

### Swamp Napalm

| Exotic | Slot | What it does now | Worth | Bare | Net |
|---|---|---|---|---|---|
| Swamp-King Altar | chassis | Ferment: Napalm bites shields and armor at x1.2 | **+2.80** | +0.56 | +3.36 |
| Jelly Sieve | filter | Seeps through: under a shell, Napalm burns the health beneath at x1.5 | **+2.36** | -0.38 | +1.98 |
| Swamp-King Crown | igniter | Plague: a mutant that dies with Napalm passes every stack to the nearest mutant | **+2.35** | -0.27 | +2.08 |
| Swamp-King Aorta | line | Never dries: a new Napalm stack resets the burn of those already there, and each landing makes them hit 2% harder (to +200%) | **+2.88** | -1.90 | +0.98 |
| Swamp-King Throat | nozzle | Contagion: each second a burning mutant passes 3 Napalm stacks to each mutant touching it that has fewer | **+1.55** | -0.15 | +1.40 |
| Jelly Bellows | pump | Glob launcher: twice a second one glob lands everything on a 150 px splat at x2.5 | **+2.23** | -0.84 | +1.39 |
| Bog Mitt | shroud | Tar pit: Napalm slows 5% a stack to 50%; a mutant at the cap can't hit the pig | **+3.33** | -2.00 | +1.33 |

### Rad Syrup

| Exotic | Slot | What it does now | Worth | Bare | Net |
|---|---|---|---|---|---|
| Half-Life Altar | chassis | Radiation sickness: from its first dose a mutant slows 10% every 2 s, to half speed | **+1.01** | +0.14 | +1.15 |
| Isotope Sieve | filter | Hard glow: under half health a mutant with Rad Syrup is stunned 2.5 s once and puts 25 stacks on everything within 120 px | **+0.86** | -0.20 | +0.66 |
| Half-Life Crown | igniter | Critical Mass: at 60 Rad stacks a mutant goes critical once: what its Rad had left hits everything within 120 px, and each gets 20 stacks | **+1.58** | -0.48 | +1.10 |
| Half-Life Aorta | line | Half-life: nine in ten Rad stacks that run out start their burn again, as old as they were | **+0.98** | -0.18 | +0.80 |
| Half-Life Throat | nozzle | Dirty bomb: a mutant that dies with Rad Syrup throws its stacks, at their age, onto 3 mutants (split three ways) | **+2.40** | -1.43 | +0.97 |
| Isotope Bellows | pump | Dose: every Rad stack that ever landed on a mutant raises Rad Syrup's damage on it 8% (to +400%) | **+0.90** | -0.07 | +0.83 |
| Glowing Mitt | shroud | Glow: each second a mutant with Rad Syrup passes 2 stacks to each mutant within 70 px that has fewer | **+1.40** | -2.11 | -0.71 |

### Thermite Slurry

| Exotic | Slot | What it does now | Worth | Bare | Net |
|---|---|---|---|---|---|
| Forge-Heart Altar | chassis | Heat sink: above half heat Thermite burns heat instead of fuel and hits +100% | **+1.16** | -0.04 | +1.12 |
| Crucible Sieve | filter | Cracked open: armor Thermite breaks stuns everything within 160 px for 2 s, and that mutant takes +100% for 4 s | **+1.36** | -0.00 | +1.36 |
| Forge-Heart Crown | igniter | Spray: armor Thermite breaks sprays its own weight onto the armor of everything within 130 px | **+1.55** | +0.00 | +1.55 |
| Forge-Heart Aorta | line | Smelter: Thermite bites armor twice as hard | **+0.70** | -0.19 | +0.51 |
| Forge-Heart Throat | nozzle | Lance: a third of the cone, 40% more reach, and armor in the line takes x3.5 | **+1.19** | -0.07 | +1.12 |
| Crucible Bellows | pump | Forge blast: Thermite hits up to +300% as the gun heats, and heats it 20% faster | **+0.83** | -0.19 | +0.64 |
| Slag Mitt | shroud | Tempered: each armor break makes the next 160 units of any fuel hit x4 | **+1.24** | -0.12 | +1.12 |

## What is not settled

- **Sizes are first-fit, not final.** Tar pit, Overload and Rendering measure above 3; Forge-Heart Aorta, Crucible Bellows and Isotope Sieve under 0.9. A sizing pass on more builds and seeds should pull them toward 1.8.
- **Some rules suit some builds badly.** Tar pit cost threat on two Napalm builds in the structure lab (-0.7 and -1.8) though it was worth +3.3 on the two it was sized on.
- **Themes overlap.** Four Lard exotics and one Fryer Oil exotic work by letting the fuel bite shells; several others are a stun on an event. They are different numbers and triggers but the same lever.
- **The lab's pilot** flies timing rules (Pulse, Redline, Rocket vent) by simple rules of its own.
- Not built yet: the one-exotic rule in the game, the save conversion, tooltips, the guide and tests.

## Files

- `scripts/run/run_exotic_rules.gd`: every rule, each a mechanic starting `x_` on its fuel's tank.
- `tools/balance/exo0940.py`: the lab (`run TAG [numbers.json] [only]`, `report TAG`); `exo_summary.py` gathers the latest figure for each exotic.
- `tools/balance/results/exo0940_summary.csv`: the table above with each rule's numbers; `exo0940_r*_numbers.json` are each round's.

## As shipped in v0.9.41

- The numbers in the game are `tools/balance/results/exosize_final_numbers.json`, written into `scripts/data/exotic_table.gd` by `tools/exotics/make_table.py`. The table above is the exploration's last figure for each rule, in the old structure; several rules' numbers moved after it.
- **Sizing in the new structure** (`tools/balance/exo_size.py`, five set pieces, a keystone and the exotic on the build's own lane): two passes scaled each rule toward 2.8 threat. Doubling numbers that the lab did not answer to produced absurd values (Thermite +1,200% when hot, 240-stack vents), so every number was capped at a sane value by hand and four that measured far too strong on real builds were cut (Tar Pit, Fireball, Heat Sink, Seeps Through).
- **What the exotics are worth now:** on the 36 Showroom builds, wearing the build's exotic adds 2.3 threat on average (median 1.7; from +0.3 to +9.6). The target was 2.8.
- Rules that pile up stacks can stall a run: Dirty Bomb's share is capped at a third each to three mutants for that reason.
- Two rules (Storm Line, Half-Life) measured negative on some builds though they only add fire; the cause was not found (the pilot's fire discipline is suspected). They ship at the numbers that measured positive in the exploration rounds.
