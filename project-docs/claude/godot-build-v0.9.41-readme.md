# Malevolent Meat Master v0.9.41 — build notes

Release: branch `versions/v0.9.41` (commit 3a02b13) in LichIndex/Malevolent-Meat-Master; the Windows release built by GitHub Actions. Tests: `tests/v0941_test.tscn`, 37 checks. About 140 checks of replaced features in older tests are marked RETIRED rather than deleted.

Known rough edges: exotic sizes are uneven (+0.3 to +9.6 threat, target 2.8; Hellmouth Fireball is the outlier); the 35/25/20/20 split was not re-measured on the new builds; keystones were not resized; custom orders still allow 4+2 sets; the eight styleless sets have no five-piece bonus; Storm Line and Half-Life measured negative on some builds (lab pilot suspected).

## What's new in v0.9.41 (the finished build and the 49 exotics)

A finished build is now **five pieces of one set, one keystone and one exotic**. Before, a full set was four pieces, an exotic had to push a set piece out, and the seventh slot held whatever was left. Everything below is sized to that. The lab work is in `EXOTICS_LAB.md` and `STRUCTURE_LAB.md`.

**The structure**

- **Every set has a five-piece bonus:** its T5 effect (Flare-up, Long Shot, Blowoff, Second Helping, Fresh Tank). It used to be a chance for every T5 piece worn. Now it needs five pieces, and each T5 piece among the five adds a fifth of it; five T5 pieces give what six gave. The 2, 3 and 4-piece bonuses are unchanged. The eight sets outside the styles had no T5 effect and have no five-piece bonus yet.
- **A build wears one exotic.** Putting a second one on sends the first back to the stash. A save that wore several keeps the igniter's (or the first found); the rest are in the stash, and the load says which.
- **An exotic is a T5 part** on the lane you choose (it was T4), and it **adds no flat damage** (every exotic used to add +100% to its fuel's stacks). It is its rule.
- **Affixes count for 86% of their roll.** The cards show the new figure. This is the lab's split of a build's power: set bonuses 35%, affixes 25%, keystone 20%, exotic 20% (measured before: 37 / 30 / 19 / 14).

**The 49 exotics, each with a rule of its own**

Before, 34 of the 49 shared their slot's effect word for word apart from the fuel's name. Now every one has its own rule, built on what its fuel is: Napalm spreads and sticks, Thermite works on armor, Ion Gel on shields, Hooch blasts, Rad Syrup builds up, Fryer Oil cooks, Lard greases. The numbers came out of about 4,000 lab runs.

**Rendered Lard**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Schmaltz Aorta | Rendering | Lard bites armor at x2 and shields at x1. A mutant that dies with Lard on it puts fuel back in the tank, more from a big one. |
| Nozzle | Schmaltz Throat | Slip | The touch of Lard takes a mutant's feet away: stunned 1.5 s, and again every 3 s. |
| Chassis | Schmaltz Altar | Greased Feed | Every 5 s the feed coughs grease over the cone: 4 Lard stacks and a 50% slow for 3 s. |
| Pump | Drippings Bellows | Gusher | Lard adds no heat, flows +100% and bites shields and armor at x1. |
| Igniter | Schmaltz Crown | Grease Bomb | A mutant that dies with Lard on it bursts: 3 Lard stacks plus 50% of the Lard it carried on everything around it, more and wider from a big mutant. |
| Filter | Drippings Sieve | Clarified | Lard bites shields at x2 and armor at x1. |
| Shroud | Tallow Mitt | Slick | Whatever the gun hits, with any fuel, is slowed 40% for a second. |

**Swamp Napalm**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Swamp-King Aorta | Never Dries | A new Napalm stack sets the burn of those already there back to full, and each one that lands makes Napalm hit that mutant 3% harder (up to +200%). |
| Nozzle | Swamp-King Throat | Contagion | Each second a burning mutant passes 4 Napalm stacks to every mutant touching it that carries fewer. |
| Chassis | Swamp-King Altar | Ferment | Napalm ferments in the tank into acid: it bites shields and armor at x1.3. |
| Pump | Jelly Bellows | Glob Launcher | Twice a second one glob lands everything the pump would have sprayed on a 150 px splat, at x3. |
| Igniter | Swamp-King Crown | Plague | A mutant that dies with Napalm on it passes 100% of its stacks, with the time each has left, to the nearest mutant. |
| Filter | Jelly Sieve | Seeps Through | Under a shield or armor, Napalm burns the health beneath at x1. |
| Shroud | Bog Mitt | Tar Pit | Napalm slows 4% a stack, up to 40%. A mutant at the cap is stuck: every other hit it throws at the pig does nothing. |

**Thermite Slurry**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Forge-Heart Aorta | Smelter | Thermite bites armor x2.5 as hard. |
| Nozzle | Forge-Heart Throat | Lance | A third of the cone and 40% more reach; armor in the line takes x3.5. |
| Chassis | Forge-Heart Altar | Heat Sink | Above half heat Thermite burns the gun's heat instead of fuel, and hits +50%. |
| Pump | Crucible Bellows | Forge Blast | The hotter the gun, the harder Thermite hits: up to +200% at full heat. It heats the gun 20% faster. |
| Igniter | Forge-Heart Crown | Spray | Armor Thermite breaks sprays 150% of its weight onto the armor of everything within 130 px. |
| Filter | Crucible Sieve | Cracked Open | Armor Thermite breaks stuns everything within 160 px for 2 s, and that mutant takes +100% from everything for 4 s. |
| Shroud | Slag Mitt | Tempered | Each armor Thermite breaks makes the next 160 units of any fuel hit +300%. |

**Ion Gel**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Storm Aorta | Storm Line | Every 4 s the line throws 20 Ion stacks and a 1 s stun on everything within 320 px of the muzzle. |
| Nozzle | Storm Throat | Chain Lightning | Ion Gel hits its cone as always, then arcs to 8 more mutants beyond it at x8, each arc 10% weaker. |
| Chassis | Storm Altar | Parallel Circuit | With Ion Gel in a tank, your other fuel bites shields at x3 or better. |
| Pump | Capacitor Bellows | Pulse | Ion Gel charges for 2 s and fires it all at once in a double cone at +80%, with a half-second stun. |
| Igniter | Storm Crown | EMP | A shield Ion Gel pops deals 20% of what it held to everything within 120 px, shields first. |
| Filter | Capacitor Sieve | Overload | A shield Ion Gel pops stuns everything within 110 px for 1 s, and that mutant takes +100% from everything for 4 s. |
| Shroud | Static Mitt | Static Field | Every 2.5 s, 25 Ion stacks and a 1.5 s stun on everything within 300 px of the pig. |

**Rocket Hooch**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Rocket Aorta | Rocket Line | Every 3 s a rocket lands 60 Hooch stacks and a 1 s stun on the thickest knot of mutants in range. |
| Nozzle | Rocket Throat | Fireball | A mutant that dies with Hooch on it goes up: x0.75 of what its Hooch had left lands on everything within 90 px. |
| Chassis | Rocket Altar | Kick | Every 50 units of Hooch the tank kicks: everything in the cone takes 36 extra stacks and a 0.4 s stun. |
| Pump | Moonshine Bellows | Redline | Past half heat Hooch hits harder the hotter the gun: +300% at full heat. It heats the gun 25% faster. |
| Igniter | Rocket Crown | Flashbang | A Hooch kill staggers everything within 80 px for 0.12 s and leaves 4 stacks on it. |
| Filter | Moonshine Sieve | Door-Kicker | A shield or armor Hooch breaks blows in: 50 stacks and a stagger on everything within 120 px. |
| Shroud | Mash Mitt | Rocket Vent | An overheat with Hooch loaded doesn't hurt: it is dumped forward as 80 stacks on everything in front, and heat drops to 30% (every 8 s). |

**Rad Syrup**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Half-Life Aorta | Half-Life | 75% of the Rad stacks that run out start their burn again, as old as they were. |
| Nozzle | Half-Life Throat | Dirty Bomb | A mutant that dies with Rad Syrup on it throws 34% of its stacks, at their age, onto each of 3 mutants nearby. |
| Chassis | Half-Life Altar | Radiation Sickness | From its first dose a mutant slows 12% every 2 s, down to half speed. |
| Pump | Isotope Bellows | Dose | Every Rad stack that has ever landed on a mutant raises Rad Syrup's damage on it by 10% (up to +400%). |
| Igniter | Half-Life Crown | Critical Mass | At 60 Rad stacks a mutant goes critical, once: 150% of what its Rad had left hits everything within 120 px, and each gets 20 stacks. |
| Filter | Isotope Sieve | Hard Glow | Under half health a mutant with Rad Syrup on it is stunned 2.5 s, once, and puts 40 stacks on everything within 120 px. |
| Shroud | Glowing Mitt | Glow | Each second a mutant with Rad Syrup on it passes 4 stacks to every mutant within 70 px that carries fewer. |

**Fryer Oil**

| Slot | Exotic | Rule | What it does |
|---|---|---|---|
| Line | Deep-Fry Aorta | Seasoned Oil | Every kill with Fryer Oil adds 3% Fryer damage this run (up to +200%). Fire the tank dry and it is fresh oil again. |
| Nozzle | Deep-Fry Throat | Fry Basket | The cone is 25% wider, and Fryer Oil bites shields and armor at x1.4. |
| Chassis | Deep-Fry Altar | Fry Station | +5% Fryer damage for each raw cut you are carrying (up to +150%). |
| Pump | Crackling Bellows | Crispy | 2 s in the oil and a mutant is crispy: +200% from everything, and it shatters under 25% health. |
| Igniter | Deep-Fry Crown | Battered | Each stack of another fuel on a mutant makes Fryer Oil hit it 12% harder (up to +200%). Fried cuts are worth +50%. |
| Filter | Crackling Sieve | Tenderise | A shield or armor with Fryer Oil on it takes +300% from your other fuel. Fryer Oil is +30% on bare health. |
| Shroud | Batter Mitt | Fried Stiff | A mutant Fryer Oil touched in the last 2.5 s is slowed 50%. |

What the lab learned doing it:

- **More damage on one mutant does little; reaching the pack does a lot.** A run ends when the pig is swamped, so spreading fire, hitting shells across a crowd and stopping mutants are what move threat.
- **Stuns are the strongest lever in the game.** A 0.8 s stun on each Hooch kill was worth 8 threat levels and one run never ended. Flashbang's is 0.12 s.
- **A fuel that can't bite shells is left in the tank at depth,** so four of Lard's exotics and one of Fryer Oil's let the fuel bite shields or armor.
- **Sizes are a first fit.** Wearing its exotic adds 2.3 threat to a Showroom build on average, from +0.2 to +9.6. The lab's pilot flies timing rules (Pulse, Redline, Rocket Vent) by simple rules of its own, and four runs a figure is about half a threat level of noise.

**The Showroom, rebuilt from scratch**

The forty old builds are gone. The lab picked 36 new ones: for every set it tried each fuel, then each keystone the set's style feeds, then that fuel's exotics, and kept the two best with different first fuels; then every fuel was given at least four builds. An old save's order for a build that is gone becomes an order for a new build of the same set.

| Build | Style | Set | Fuels | Keystone | Exotic | Lab T4 | Lab T5 | The exotic adds |
|---|---|---|---|---|---|---|---|---|
| Fry Station Fried Stiff | Brawler | Deep Fryer | Fryer Oil, Rendered Lard | Feeding Frenzy | Batter Mitt (Fried Stiff) | 27.5 | 31.2 | +5.1 |
| Fry Station Rendering | Brawler | Deep Fryer | Rendered Lard, Fryer Oil | Flashpoint | Schmaltz Aorta (Rendering) | 29.7 | 34.6 | +7.2 |
| Grease Monkey Ferment | Brawler | Grease Fire | Swamp Napalm, Rocket Hooch | Flashpoint | Swamp-King Altar (Ferment) | 27.1 | 31.2 | +4.3 |
| Grease Monkey Heat Sink | Brawler | Grease Fire | Thermite Slurry, Rocket Hooch | Flashpoint | Forge-Heart Altar (Heat Sink) | 26.1 | 28.8 | +1.8 |
| Oven Mitts Greased Feed | Brawler | Oven Mitts | Rendered Lard, Thermite Slurry | Feeding Frenzy | Schmaltz Altar (Greased Feed) | 27.7 | 27.8 | +0.3 |
| Oven Mitts Radiation Sickness | Brawler | Oven Mitts | Rad Syrup, Thermite Slurry | Feeding Frenzy | Half-Life Altar (Radiation Sickness) | 27.9 | 27.9 | +0.4 |
| Whole Hog Ferment | Brawler | Whole Hog | Swamp Napalm, Rendered Lard | Flashpoint | Swamp-King Altar (Ferment) | 27.7 | 30.6 | +3.6 |
| Whole Hog Cracked Open | Brawler | Whole Hog | Thermite Slurry, Rendered Lard | Flashpoint | Crucible Sieve (Cracked Open) | 27.5 | 27.6 | +0.9 |
| Meltdown Kick | Lancer | Meltdown | Rocket Hooch, Ion Gel | Flashpoint | Rocket Altar (Kick) | 25.1 | 27.2 | +1.1 |
| Meltdown Overload | Lancer | Meltdown | Ion Gel, Rocket Hooch | Can Opener | Capacitor Sieve (Overload) | 26.8 | 27.9 | +2.3 |
| Nutcracker Pulse | Lancer | Nutcracker | Ion Gel, Thermite Slurry | Can Opener | Capacitor Bellows (Pulse) | 25.1 | 25.9 | +1.3 |
| Nutcracker Lance | Lancer | Nutcracker | Thermite Slurry, Rocket Hooch | Flashpoint | Forge-Heart Throat (Lance) | 26.6 | 26.8 | +1.4 |
| Coilworks Fireball | Lancer | Tesla Coilworks | Rocket Hooch, Ion Gel | Flashpoint | Rocket Throat (Fireball) | 25.2 | 26.9 | +0.3 |
| Coilworks EMP | Lancer | Tesla Coilworks | Ion Gel, Rocket Hooch | Can Opener | Storm Crown (EMP) | 26.8 | 30.3 | +3.5 |
| Boiler Room Fireball | Furnace | Boiler Room | Rocket Hooch, Thermite Slurry | Fever Grip | Rocket Throat (Fireball) | 24.5 | 25.2 | +1.5 |
| Boiler Room Rendering | Furnace | Boiler Room | Rendered Lard, Thermite Slurry | Fever Grip | Schmaltz Aorta (Rendering) | 24.9 | 25.7 | +3.9 |
| Hellmouth Fireball | Furnace | Hellmouth | Rocket Hooch, Thermite Slurry | Fever Grip | Rocket Throat (Fireball) | 28.8 | 34.6 | +9.6 |
| Hellmouth Tar Pit | Furnace | Hellmouth | Swamp Napalm, Rocket Hooch | Double Distill | Bog Mitt (Tar Pit) | 25.2 | 25.4 | +2.4 |
| Hot Plate Seeps Through | Furnace | Hot Plate | Swamp Napalm, Thermite Slurry | Fever Grip | Jelly Sieve (Seeps Through) | 27.3 | 27.3 | +5.2 |
| Hot Plate Cracked Open | Furnace | Hot Plate | Thermite Slurry, Rocket Hooch | Fever Grip | Crucible Sieve (Cracked Open) | 25.5 | 25.2 | +0.8 |
| Walk-In Freezer Pulse | Miser | Walk-In Freezer | Ion Gel, Rocket Hooch | Can Opener | Capacitor Bellows (Pulse) | 29.0 | 29.2 | +3.6 |
| Walk-In Freezer Tar Pit | Miser | Walk-In Freezer | Swamp Napalm, Ion Gel | Can Opener | Bog Mitt (Tar Pit) | 27.3 | 28.5 | +3.7 |
| Glacier Works Ferment | Miser | Glacier Works | Swamp Napalm, Rendered Lard | Flashpoint | Swamp-King Altar (Ferment) | 26.7 | 27.9 | +1.8 |
| Glacier Works Cracked Open | Miser | Glacier Works | Thermite Slurry, Rendered Lard | Flashpoint | Crucible Sieve (Cracked Open) | 26.3 | 28.4 | +3.5 |
| Slow Cooker Slick | Miser | Slow Cooker | Rendered Lard, Fryer Oil | Flashpoint | Tallow Mitt (Slick) | 25.4 | 27.2 | +0.9 |
| Slow Cooker Heat Sink | Miser | Slow Cooker | Thermite Slurry, Rendered Lard | Flashpoint | Forge-Heart Altar (Heat Sink) | 27.0 | 27.2 | +1.6 |
| Bandolier Tar Pit | Juggler | Bandolier | Swamp Napalm, Thermite Slurry, Ion Gel | Gatling Drum | Bog Mitt (Tar Pit) | 22.6 | 24.0 | +1.7 |
| Bandolier Cracked Open | Juggler | Bandolier | Thermite Slurry, Rocket Hooch, Ion Gel | Gatling Drum | Crucible Sieve (Cracked Open) | 22.8 | 24.3 | +1.9 |
| Last Call Fried Stiff | Juggler | Last Call | Fryer Oil, Rocket Hooch, Thermite Slurry | Gatling Drum | Batter Mitt (Fried Stiff) | 24.3 | 25.5 | +1.3 |
| Last Call Critical Mass | Juggler | Last Call | Rad Syrup, Rocket Hooch, Thermite Slurry | Gatling Drum | Half-Life Crown (Critical Mass) | 24.1 | 24.6 | +0.6 |
| Moonshine Run Slick | Juggler | Moonshine Run | Rendered Lard, Rocket Hooch, Thermite Slurry | Reaction Chamber | Tallow Mitt (Slick) | 25.4 | 26.3 | +1.5 |
| Moonshine Run Radiation Sickness | Juggler | Moonshine Run | Rad Syrup, Rocket Hooch, Thermite Slurry | Reaction Chamber | Half-Life Altar (Radiation Sickness) | 24.5 | 25.1 | +0.9 |
| Potluck Fried Stiff | Juggler | Potluck | Fryer Oil, Rendered Lard, Thermite Slurry | Gatling Drum | Batter Mitt (Fried Stiff) | 28.1 | 28.1 | +1.8 |
| Potluck Redline | Juggler | Potluck | Rocket Hooch, Rendered Lard, Thermite Slurry | Gatling Drum | Moonshine Bellows (Redline) | 25.6 | 27.0 | +1.1 |
| Test Kitchen Fried Stiff | Juggler | Test Kitchen | Fryer Oil, Rocket Hooch, Thermite Slurry | Gatling Drum | Batter Mitt (Fried Stiff) | 27.6 | 27.6 | +0.8 |
| Test Kitchen Dirty Bomb | Juggler | Test Kitchen | Rad Syrup, Rocket Hooch, Thermite Slurry | Gatling Drum | Half-Life Throat (Dirty Bomb) | 25.4 | 26.9 | +0.7 |

Lab: a robot pig at the build's home map from threat 20, every part Malevolent with near-perfect rolls, two seeds. The 36 average 26.3 at T4 and 27.7 at T5.

**Known rough edges**

- The exotics' sizes vary more than they should (see above). Hellmouth Fireball's +9.6 is the outlier.
- Several exotics pull the same lever with different numbers (bite shells; stun on an event).
- Custom orders can still ask for two sets of four and two; the five-piece bonus needs five of one.
- About 140 checks in older tests looked at the old exotics, the per-piece T5 effect, the old Showroom builds or affixes at full roll. They are marked `retired(...)`: reported, not counted.
- Tests: `tests/v0941_test.tscn` (37 checks).

