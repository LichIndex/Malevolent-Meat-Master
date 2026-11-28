# Fuel reactions: the design as agreed (2026-11-07)

Answers from the question battery. Lab-first: build it, tune it in the lab, and show a report of the numbers for approval before it ships.

## When a reaction happens
- **Trigger:** a stack of fuel B lands on a mutant already burning with fuel A (A is not B). That sets off **A's reaction**.
- **Limit:** only on a fuel change. The arriving fuel must differ from the last fuel that landed on that mutant. This rewards swapping.
- **What counts as landing:** gun hits, plus gear effects: set, keystone and exotic effects such as Still Hot, Molotov pools and Gatling Drum. Part mutations (Spreading, Volatile, Toxic, Chilling) don't count.

## The seven reactions (one per fuel: what happens to a mutant burning with it)
| Fuel | Reaction | What it does |
|---|---|---|
| Rendered Lard | Spatter | A Lard stack jumps to a nearby mutant. |
| Thermite Slurry | Breach | The plating is cut open: the arriving fuel ignores its usual weakness to armor. |
| Ion Gel | Static jolt | A brief stun, at most once every few seconds per mutant. |
| Swamp Napalm | Burn-off | The Napalm burns hotter by more than it shortens: more total damage, sooner. |
| Rocket Hooch | Flashover | The Hooch stacks left deal their damage at once, then are gone. |
| Rad Syrup | Fallout | The arriving fuel's stacks catch the glow and grow with age, like Rad Syrup's. |
| Fryer Oil | Hot oil | The arriving fuel hits harder against health while the oil burns. |

## Special combos (on top of the seven)
- **Thermite + Ion, Thermal shock:** on a mutant with both, armor and shields break together in one burst.
- **Napalm + Hooch, Inferno:** a Hooch flashover on a Napalm-burning mutant splashes Napalm onto mutants nearby.
- **Lard + Napalm, Tar:** a mutant with both is slowed hard and can't shake its burns.
- **Ion + Rad, Isotope arc:** the Ion jolt carries aged Rad stacks to the next mutant.

## Strength, visibility, gear
- **Strength:** the lab decides. Claude proposes a target and tunes to it; the user approves the report.
- **Visibility:** a short word pops on the mutant (BREACH!, FLASHOVER!) with a flash in the fuel's colour.
- **Gear:** yes, now. A reaction stat on some exotics, or a new affix, so builds can lean into reactions.

## Tuning philosophy (user, 2026-11-07)
Fuel swapping is expected to become a huge mechanic. If reactions turn out to be huge damage sources, don't nerf them into the dirt. Instead, workshop how to bring other builds in line with fuel-swapping builds: give single-fuel and other styles their own answers, gear, or sets. The report should show where swap builds land, and propose ways to lift the rest.

## Order of work
v0.9.1 layout fixes, then v0.9.2: mutations in orders, a second set, and the BALANCE menu. Then map bosses, then fuel reactions (lab report first).
