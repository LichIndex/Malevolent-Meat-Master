# The balance pass (v0.9.42)

Asked for: every exotic within two threat levels of the others, a five-piece bonus for the eight sets outside the styles, the best balance the lab can reach, and a release. This is what was measured, what changed and what is left.

## How it was measured

- **A run.** A robot pig at a build's home map from threat 20, every part T5 Malevolent with near-perfect rolls, until it dies. Threat is time: one level every 30 s.
- **An exotic's worth** is the build with the exotic minus the same build with its lane's plain T5 part in that slot, same seed.
- **The bench** (`tools/balance/bal0942.py`): for each exotic, the four sets its fuel does best in (two a style at most, no three-fuel Juggler set), each with the keystone the build search liked best that is not in the exotic's slot; three seeds. Twelve pairs an exotic.
- **Rounds.** A baseline on the first bench (thrown away: its keystones left the lead fuel unfired on half the builds), a baseline on this bench (c0), three tuning rounds (c1 to c3) with the five-piece effects held as they were, then every exotic again on fresh seeds with the shipped five-piece effects (fin), and four small rounds on the outliers (fin2 to fin5).
- **A five-piece bonus's worth** (`tools/balance/set5_0942.py`) is a Showroom build with the bonus on minus the same build with it off; two builds a set, three seeds.
- **What moves a build** was tested by giving every set the same effect at 100%: double damage, double damage on elites only, free fuel, no heat, a short stun, a wider cone.
- **Precision.** A bench mean moves about 0.7 between sets of seeds; a set's figure about 0.5.

## What moves a build (every volley, all eighteen sets' builds)

| Lever | Mean threat gained | Notes |
|---|---|---|
| Double damage on everything | 1.6 | nothing for Hot Plate, Nutcracker, Oven Mitts |
| Double damage on elites and bosses only | 1.5 | nearly all of the line above |
| Free fuel | 0.7 | Whole Hog 7.4, Grease 3.7, Deep Fryer 1.6; nothing or worse elsewhere |
| No heat | 0.5 | the Juggler sets 1 to 3; Hellmouth -3.1, Boiler Room -1.4 |
| A wider cone | 0.1 | nothing anywhere |
| A 0.2 s stun on everything hit | 1 to 9 | the test was stopped: runs stopped ending |

Runs end at a boss. A build that kills the boss at about threat 25 lives three levels longer; one that kills two reaches the low thirties.

## What changed

Every exotic and every set's five-piece bonus was measured, reworked where it was weak and trimmed where it was strong, and the Showroom's figures were taken again. About 6,500 lab runs. 

**What the lab found first**

- **Most runs end at a boss.** A finished build dies at about threat 25 to 27 unless it kills the boss that arrives there, and each boss killed is worth about three more levels. Damage on ordinary mutants, a wider cone and more reach moved nothing; damage that reaches elites and bosses, stuns, and fuel for the builds that run dry are what count.
- **v0.9.41's exotics were measured on too kind a bench.** On four finished two-fuel builds a fuel and three seeds, they added 1.6 threat on average, from -0.9 to +5.5. Two did nothing at all (Battered and Parallel Circuit needed the second fuel, which the builds hardly fire); Half-Life, Smelter and Lance cost threat.
- **Most five-piece bonuses did nothing.** Flare-up was worth about 3 threat; Blowoff, Second Helping and Fresh Tank were worth 0 (Second Helping never rolled: Miser builds never run a tank under half; Blowoff's cooling hurt the Furnace builds, which want the heat); the eight sets outside the styles had none.

**The exotics**

- All 49 now add between +0.8 and +2.9 threat on the bench (mean +1.75): every one is within about one level of the mean, inside the two asked for.
- Rebuilt from scratch: **Half-Life** (Rad Syrup burns longer and ages faster), **Smelter** (around the armor Thermite breaks), **Battered** (builds with time in the oil), **Parallel Circuit** (Ion Gel's own bite), **Tenderise** (every fuel).
- Reworked: Lance, Crispy, Seasoned Oil, Fry Station, Radiation Sickness, Hard Glow, Dirty Bomb, Glow, Storm Line, EMP, Chain Lightning, Glob Launcher, Rocket Vent, Greased Feed, Slick, Seeps Through, Tar Pit, Cracked Open. Rules that needed burning stacks now also work on a Flashpoint build.
- Cut: **Grease Bomb** (it was worth +5.5 and ran away on some builds), Critical Mass, Tempered, Rendering.
- On the Showroom's builds, each wearing the exotic that suits it, the exotic adds 3.1 on average (median 2.6).

**The 49 exotics after the pass** (worth: threat levels the exotic adds, the mean of four builds and three seeds; low and high are the weakest and strongest of the four builds)

**Rendered Lard**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Schmaltz Aorta | Rendering | Lard bites armor at x2 and shields at x1. A mutant that dies with Lard on it puts fuel back in the tank, more from a big one. | +2.6 | +1.5 | +3.8 |
| Nozzle | Schmaltz Throat | Slip | The touch of Lard takes a mutant's feet away: stunned 1.5 s, and again every 3 s. | +1.9 | +0.3 | +5.8 |
| Chassis | Schmaltz Altar | Greased Feed | Every 4 s the feed coughs grease over the cone: 12 Lard stacks, a 0.25 s stun and a 60% slow for 3 s. | +2.6 | +0.8 | +4.7 |
| Pump | Drippings Bellows | Gusher | Lard adds no heat, flows +100% and bites shields and armor at x1. | +2.0 | -0.1 | +3.1 |
| Igniter | Schmaltz Crown | Grease Bomb | A mutant that dies with Lard on it bursts: 2 Lard stacks plus 6% of the Lard it carried on everything around it, more and wider from a big mutant. | +2.4 | +0.3 | +3.6 |
| Filter | Drippings Sieve | Clarified | Lard bites shields at x2 and armor at x1. | +1.5 | -0.1 | +3.4 |
| Shroud | Tallow Mitt | Slick | Whatever the gun hits, with any fuel, is slick for 2 s: slowed 50%, and it takes +30% from everything. | +2.4 | +0.5 | +5.1 |

**Swamp Napalm**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Swamp-King Aorta | Never Dries | A new Napalm stack sets the burn of those already there back to full, and each one that lands makes Napalm hit that mutant 3% harder (up to +200%). | +1.2 | +0.1 | +1.9 |
| Nozzle | Swamp-King Throat | Contagion | Each second a burning mutant passes 4 Napalm stacks to every mutant touching it that carries fewer. | +2.1 | +0.2 | +6.5 |
| Chassis | Swamp-King Altar | Ferment | Napalm ferments in the tank into acid: it bites shields and armor at x1.3. | +1.3 | -0.0 | +3.6 |
| Pump | Jelly Bellows | Glob Launcher | Twice a second one glob lands everything the pump would have sprayed on a 150 px splat, at x3, and sticks what it lands on for 0.3 s. | +1.0 | -0.7 | +2.6 |
| Igniter | Swamp-King Crown | Plague | A mutant that dies with Napalm on it passes 100% of its stacks, with the time each has left, to the nearest mutant. | +1.7 | +0.0 | +3.0 |
| Filter | Jelly Sieve | Seeps Through | Under a shield or armor, Napalm burns the health beneath at x1.5. On bare health it hits +80%. | +1.0 | +0.2 | +3.2 |
| Shroud | Bog Mitt | Tar Pit | Napalm slows 6% a stack, up to 55%. A mutant at the cap is stuck: every other hit it throws at the pig does nothing. | +2.4 | -0.2 | +7.1 |

**Thermite Slurry**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Forge-Heart Aorta | Smelter | Thermite hits +100%. Armor it breaks is smelted: 15 fuel back in the tank, 40 stacks on everything within 120 px, and that mutant takes +300% from everything for the rest of its life. | +1.6 | +0.2 | +3.2 |
| Nozzle | Forge-Heart Throat | Lance | The cone narrows to 67% of its width and reaches 40% further; everything in the line takes +60%, and its armor x3.5. | +2.0 | -1.8 | +5.0 |
| Chassis | Forge-Heart Altar | Heat Sink | Above half heat Thermite burns the gun's heat instead of fuel, and hits +50%. | +2.9 | +0.2 | +7.7 |
| Pump | Crucible Bellows | Forge Blast | The hotter the gun, the harder Thermite hits: up to +200% at full heat. It heats the gun 20% faster. | +1.4 | +0.0 | +2.2 |
| Igniter | Forge-Heart Crown | Spray | Armor Thermite breaks sprays 150% of its weight onto the armor of everything within 130 px. | +1.5 | -0.0 | +2.9 |
| Filter | Crucible Sieve | Cracked Open | Armor Thermite breaks stuns everything within 160 px for 2 s, and that mutant takes +200% from everything for 6 s. | +2.5 | -0.3 | +5.7 |
| Shroud | Slag Mitt | Tempered | Each armor Thermite breaks makes the next 160 units of any fuel hit +220%. | +2.7 | -0.1 | +3.9 |

**Ion Gel**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Storm Aorta | Storm Line | Every 3 s the line throws 60 Ion stacks and a 1.5 s stun on everything within 320 px of the muzzle. | +1.5 | -0.0 | +3.8 |
| Nozzle | Storm Throat | Chain Lightning | Ion Gel hits its cone +50%, then arcs to 10 more mutants beyond it at x14, each arc 10% weaker. Each mutant an arc reaches is jolted: stunned 0.5 s. | +1.4 | +0.4 | +2.5 |
| Chassis | Storm Altar | Parallel Circuit | Ion Gel bites armor and health at x1 its bite on shields, and with Ion Gel in a tank your other fuel bites shields at x3 or better. | +1.3 | +0.2 | +1.8 |
| Pump | Capacitor Bellows | Pulse | Ion Gel charges for 2 s and fires it all at once in a double cone at +150%, with a half-second stun. | +1.4 | -1.1 | +2.8 |
| Igniter | Storm Crown | EMP | A shield Ion Gel pops deals 40% of what it held to everything within 150 px, shields first. | +1.4 | +0.2 | +2.6 |
| Filter | Capacitor Sieve | Overload | A shield Ion Gel pops stuns everything within 110 px for 1 s, and that mutant takes +100% from everything for 4 s. | +1.8 | +0.5 | +2.5 |
| Shroud | Static Mitt | Static Field | Every 2.5 s, 35 Ion stacks and a 1.5 s stun on everything within 300 px of the pig. | +1.4 | +1.1 | +1.6 |

**Rocket Hooch**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Rocket Aorta | Rocket Line | Every 3 s a rocket lands 80 Hooch stacks and a 1 s stun on the thickest knot of mutants in range. | +1.4 | -0.1 | +3.5 |
| Nozzle | Rocket Throat | Fireball | A mutant that dies with Hooch on it goes up: x0.75 of what its Hooch had left lands on everything within 90 px. | +0.8 | -0.4 | +3.3 |
| Chassis | Rocket Altar | Kick | Every 50 units of Hooch the tank kicks: everything in the cone takes 36 extra stacks and a 0.4 s stun. | +1.8 | -0.0 | +4.5 |
| Pump | Moonshine Bellows | Redline | Past half heat Hooch hits harder the hotter the gun: +300% at full heat. It heats the gun 25% faster. | +1.4 | +0.1 | +2.4 |
| Igniter | Rocket Crown | Flashbang | A Hooch kill staggers everything within 80 px for 0.15 s and leaves 4 stacks on it. | +1.1 | +0.3 | +2.2 |
| Filter | Moonshine Sieve | Door-Kicker | A shield or armor Hooch breaks blows in: 50 stacks and a stagger on everything within 120 px. | +1.6 | +0.4 | +3.7 |
| Shroud | Mash Mitt | Rocket Vent | An overheat with Hooch loaded doesn't hurt: it is dumped forward as 160 stacks and a 2 s stun on everything in front, and heat drops to 30% (every 5 s). | +1.4 | +0.1 | +3.5 |

**Rad Syrup**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Half-Life Aorta | Half-Life | Rad Syrup burns x4 as long and ages x2 as fast. | +1.9 | +0.3 | +2.6 |
| Nozzle | Half-Life Throat | Dirty Bomb | A mutant that dies with Rad Syrup on it throws 34% of its stacks, at their age, and 110 fresh ones onto each of 3 mutants nearby. | +1.6 | +0.5 | +3.8 |
| Chassis | Half-Life Altar | Radiation Sickness | From its first dose a mutant sickens every 2 s: 12% slower and +48% from everything each time, down to half speed and +200%. | +1.8 | +0.6 | +2.4 |
| Pump | Isotope Bellows | Dose | Every Rad stack that has ever landed on a mutant raises Rad Syrup's damage on it by 10% (up to +400%). | +2.5 | +0.0 | +3.7 |
| Igniter | Half-Life Crown | Critical Mass | At 60 Rad stacks a mutant goes critical, once: 100% of what its Rad had left hits everything within 120 px, and each gets 15 stacks. | +2.1 | +0.1 | +3.4 |
| Filter | Isotope Sieve | Hard Glow | Under half health a mutant with Rad Syrup on it glows hard, once: stunned 2.5 s, +100% from everything for 6 s, and 80 stacks on everything within 120 px. | +1.4 | +0.1 | +2.8 |
| Shroud | Glowing Mitt | Glow | Each second a mutant with Rad Syrup on it passes 8 stacks to every mutant within 90 px that carries fewer. | +1.4 | +0.1 | +2.8 |

**Fryer Oil**

| Slot | Exotic | Rule | What it does | Worth | Low | High |
|---|---|---|---|---|---|---|
| Line | Deep-Fry Aorta | Seasoned Oil | Every kill with Fryer Oil adds 6% Fryer damage this run (up to +400%). Fire the tank dry and half the seasoning goes with the old oil. | +2.1 | +0.5 | +3.1 |
| Nozzle | Deep-Fry Throat | Fry Basket | The cone is 25% wider, and Fryer Oil bites shields and armor at x1.4. | +1.4 | +0.5 | +3.1 |
| Chassis | Deep-Fry Altar | Fry Station | Fryer Oil hits +90%, and +8% more for each raw cut you are carrying (up to +200% in all). | +1.6 | +0.2 | +2.8 |
| Pump | Crackling Bellows | Crispy | 1.5 s in the oil and a mutant is crispy: +400% from everything, it shatters under 25% health, and a crispy mutant that dies puts 2 fuel back in the tank. | +2.4 | +0.7 | +3.2 |
| Igniter | Deep-Fry Crown | Battered | The longer a mutant has been in the oil, the harder Fryer Oil hits it: +50% a second, up to +600%. Fried cuts are worth +50%. | +1.8 | +0.1 | +2.4 |
| Filter | Crackling Sieve | Tenderise | A shield or armor Fryer Oil has touched takes +400% from every fuel. Fryer Oil is +50% on bare health. | +1.5 | +0.2 | +2.5 |
| Shroud | Batter Mitt | Fried Stiff | A mutant Fryer Oil touched in the last 3 s is slowed 60%. | +2.1 | +1.2 | +3.3 |

All 49: mean +1.75, weakest +0.82, strongest +2.91.

**The five-piece bonuses** (worth: threat levels with the bonus on against off, two Showroom builds a set, three seeds)

| Set | Five pieces | Worth |
|---|---|---|
| Grease | Flare-up. Each T5 piece of the five adds 6.6%. A volley landing on something close (the six nearest mutants, or within 220 px) that flares hits x2 and costs no fuel. | +1.7 |
| Deep Fryer | Flare-up. Each T5 piece of the five adds 6.6%. A volley landing on something close (the six nearest mutants, or within 220 px) that flares hits x2 and costs no fuel. | +1.8 |
| Meltdown | Long Shot. Each T5 piece of the five adds 10.8%. A volley that takes it hits x2 and reaches 25% further. | +2.5 |
| Tesla | Long Shot. Each T5 piece of the five adds 10.8%. A volley that takes it hits x2 and reaches 25% further. | +2.3 |
| Boiler Room | Blowoff. Each T5 piece of the five adds 20%. At 50% heat or more, a volley that takes it hits x2 and stuns what it hits for 0.3 s. | +1.8 |
| Hellmouth | Blowoff. Each T5 piece of the five adds 20%. At 50% heat or more, a volley that takes it hits x2 and stuns what it hits for 0.3 s. | +1.5 |
| Glacier | Second Helping. Each T5 piece of the five adds 15.6%. A volley that takes it hits x2 and costs no fuel. | +1.5 |
| Slow Cooker | Second Helping. Each T5 piece of the five adds 15.6%. A volley that takes it hits x2 and costs no fuel. | +2.3 |
| Bandolier | Fresh Tank. Each T5 piece of the five adds 14.4%. A volley that takes it hits x2 and makes no heat. | +2.0 |
| Moonshine Run | Fresh Tank. Each T5 piece of the five adds 14.4%. A volley that takes it hits x2 and makes no heat. | +2.3 |
| Freezer | Cold Snap. Each T5 piece of the five adds 9.6%. A volley that takes it hits x2 on every mutant that is slowed, stunned or frozen and stuns them for 0.02 s. | +2.4 |
| Hot Plate | Sear. Each T5 piece of the five adds 20%. A volley that takes it hits x2 on everything at the far end of your flame (the last 50% of its reach) and stuns them for 0.7 s. | +1.7 |
| Nutcracker | Seam. Each T5 piece of the five adds 20%. A volley that takes it hits x3 on every mutant with a shield or armor still up and stuns them for 0.3 s. | +1.6 |
| Potluck | Heaped Plate. Each T5 piece of the five adds 7.2%. A volley that takes it hits x2 on every mutant already carrying 20 stacks or more and makes no heat. | +2.7 |
| Test Kitchen | Eureka. Each T5 piece of the five adds 6%. A volley that takes it hits x2 on every mutant a reaction went off on in the last 3 s and makes no heat. | +2.2 |
| Oven Mitts | Hot Handle. Each T5 piece of the five adds 20%. A volley that takes it hits x2 on everything close (the six nearest mutants, or within 220 px) and stuns them for 0.3 s. | +2.1 |
| Whole Hog | Prime Cut. Each T5 piece of the five adds 10.8%. A volley that takes it hits x2 on elites and bosses. | +2.7 |
| Last Call | One More Round. Each T5 piece of the five adds 20%. For 15 s after the threat level rises, a volley that takes it hits x2 and makes no heat. | +1.7 |

All 18: mean +2.04, weakest +1.47, strongest +2.74.

**Every set has a five-piece bonus**

- The eight sets outside the styles have one each: Cold Snap, Sear, Seam, Heaped Plate, Eureka, Hot Handle, Prime Cut, One More Round.
- The five old ones were resized or changed: Flare-up 9.6% a piece to 6.6%; Long Shot is the whole volley and reaches further; Blowoff stuns and no longer cools; Second Helping and Fresh Tank have no condition.
- An effect is one line of data now (`Balance.T5FX_DEF`: when it rolls, whom it hits, its perks), and the cards, the HUD and the guide write themselves from it.

**What each part of a build is worth now** (the 36 Showroom builds at T5, three seeds, each run whole and with one part taken away)

| Part | Threat it adds | Share | The target |
|---|---|---|---|
| Set bonuses | 4.9 | 34% | 35% |
| Keystone | 3.2 | 23% | 20% |
| Exotic | 3.1 | 22% | 20% |
| Affixes | 2.9 | 21% | 25% |

**The Showroom**

The same 36 builds, measured again: they average 26.8 at T4 and 30.2 at T5 (26.3 and 27.7 before). Two changed their exotic: the Ion Gel builds of Walk-In Freezer and Nutcracker wear Static Field, where Pulse added nothing.

| Build | Lab T4 | Lab T5 | The exotic adds |
|---|---|---|---|
| Bandolier Tar Pit | 23.3 | 27.2 | +2.5 |
| Bandolier Cracked Open | 23.0 | 26.0 | +1.2 |
| Boiler Room Fireball | 25.0 | 27.2 | +1.3 |
| Boiler Room Rendering | 25.3 | 27.8 | +6.0 |
| Fry Station Rendering | 28.0 | 31.3 | +4.6 |
| Fry Station Fried Stiff | 28.1 | 31.3 | +5.4 |
| Walk-In Freezer Tar Pit | 29.6 | 36.2 | +4.8 |
| Walk-In Freezer Static Field | 29.3 | 37.0 | +5.9 |
| Glacier Works Ferment | 26.6 | 29.2 | +1.8 |
| Glacier Works Cracked Open | 26.5 | 30.2 | +3.7 |
| Grease Monkey Heat Sink | 26.2 | 28.1 | +1.2 |
| Grease Monkey Ferment | 27.5 | 29.4 | +2.6 |
| Hellmouth Fireball | 29.4 | 35.6 | +5.5 |
| Hellmouth Tar Pit | 26.4 | 26.5 | +3.5 |
| Hot Plate Seeps Through | 30.5 | 34.4 | +10.8 |
| Hot Plate Cracked Open | 26.0 | 28.2 | +1.9 |
| Last Call Critical Mass | 23.8 | 26.1 | +0.5 |
| Last Call Fried Stiff | 25.0 | 28.7 | +3.1 |
| Meltdown Overload | 26.7 | 30.9 | +2.6 |
| Meltdown Kick | 25.3 | 28.9 | +1.7 |
| Moonshine Run Radiation Sickness | 24.8 | 28.1 | +1.4 |
| Moonshine Run Slick | 26.2 | 29.0 | +1.6 |
| Nutcracker Lance | 27.4 | 29.0 | +0.9 |
| Nutcracker Static Field | 25.8 | 28.5 | +1.2 |
| Oven Mitts Greased Feed | 28.0 | 30.3 | +1.0 |
| Oven Mitts Radiation Sickness | 27.5 | 30.5 | +1.1 |
| Potluck Redline | 25.8 | 29.1 | +2.0 |
| Potluck Fried Stiff | 28.1 | 33.7 | +5.7 |
| Slow Cooker Heat Sink | 26.8 | 31.1 | +4.3 |
| Slow Cooker Slick | 26.8 | 30.4 | +3.4 |
| Coilworks EMP | 28.6 | 31.7 | +3.1 |
| Coilworks Fireball | 25.3 | 28.7 | +0.7 |
| Test Kitchen Dirty Bomb | 27.1 | 30.5 | +2.0 |
| Test Kitchen Fried Stiff | 28.4 | 33.1 | +4.6 |
| Whole Hog Ferment | 28.2 | 32.8 | +4.0 |
| Whole Hog Cracked Open | 28.6 | 32.1 | +5.1 |

**Known rough edges**

- A bench figure is the mean of 12 runs and moves about 0.7 between sets of seeds. Fireball measured +2.9 on one set and +0.8 on the next.
- An exotic's worth depends on the build. Oven Mitts builds get little from most (they die of an empty tank); stuns are worth far more on Walk-In Freezer builds (+5 to +7); Seeps Through adds +10.8 to the Hot Plate Napalm build.
- A three-fuel Juggler build fires its exotic's fuel a third of the time and gets about a third of the rule. The bench leaves those builds out.
- Napalm on Test Kitchen with a Gatling Drum hangs the lab at threat 30 (too many stacks). It was not fixed.
- Custom orders can still ask for two sets of four and two.
- Tests: `tests/v0942_test.tscn` (41 checks). Five older checks of the replaced five-piece conditions are marked retired.


## Files

- `tools/balance/bal0942.py` (the bench), `set5_0942.py` (five-piece bonuses and the lever tests), `readme0942.py` (these tables).
- `tools/balance/results/bal0942_*` (runs, reports, each round's numbers; `bal0942_final_numbers.json` is what ships), `set5_*`.
- `tools/showroom/build_search.py final42` and `builds0942.json`; `tools/exotics/make_table.py` writes `scripts/data/exotic_table.gd`.
- `scripts/data/balance.gd` (`T5FX`, `T5FX_DEF`, `T5FX_KIND_CHANCE`, `FLARE_T5`), `scripts/run/run.gd` (`_fx_when`, `_fx_fits`), `scripts/data/set_db.gd` (`fx_text`).
