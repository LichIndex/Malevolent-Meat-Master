# Design decisions: archetype survey 2 (after v0.9.99)

Answers to "Play archetypes: the second survey" (25 of 25, 2026-11-27, database doc `survey/archetypes2`). Every answer matched the recommendation except C2. Nothing in the game has changed. With this the archetype list is settled. The sheet "Play archetypes: the rubric" (https://claude.ai/artifact/3V4acepEUurpACEitJJ2Yb) is draft 3. Survey 3 is open: https://claude.ai/artifact/HoBMVtMLx2vRGXC3TH8BrJ (database doc `survey/archetypes3`).

## Decided
| # | Question | Answer |
|---|---|---|
| A1 | An archetype for each fuel | Seven of the fifteen are a fuel's own; the other eight work with any fuel |
| A2 | Fuel rules | Every fuel gets one rule of its own, and its archetype is built on it |
| A3–A9 | Whose archetype | Lard: Stacker. Napalm: Blanket. Thermite: Breaker. Ion Gel: Charger. Hooch: Flash. Rad Syrup: Slow Burn. Fryer Oil: Frenzy |
| B1 | Blanket | Paid for the number of mutants alight |
| B2 | Slow Burn and Hunter | One family sharing reach; the Hunter keeps the far bonuses, Slow Burn needs none |
| B3 | Brawler's engine | How many mutants are close |
| B4 | Brawler's survival | It staggers what is in its face |
| B5 | Frenzy | The streak raises flow |
| B6 | Tick rule | Only a faster tick is ruled out |
| B7 | Warden (merged with Trapper) | Paid for every second a mutant has been held |
| B8, B9 | Families, count | As drawn; fifteen |
| C1 | Two-fuel system | One system: each pair's effect has a pop (Reactor) and a mark (Combo). The seven single-fuel reactions go |
| C2 | Order | **42: each order of each pair is its own effect** (recommended was 21 with a fixed order) |
| C3 | Who gets pairs | Any gun with the two fuels, at a base strength |
| D1 | Loot riders on damage pieces | They go too |
| D2 | Whole Hog, Last Call, Oven Mitts | Keep names and places; new lines |
| D3 | Sets | Eighteen: fifteen pure, three hybrids |
| D4 | Hybrids | Bridge two engines from different parts of the sum |

## The settled list
| Family | Archetype | Engine | Fuel |
|---|---|---|---|
| Volume | Stacker | Stacks on one mutant | Lard |
| Volume | Blanket | The number of mutants alight | Napalm |
| Range | Hunter | Damage on elites and bosses from range | any |
| Range | Slow Burn | How long a stack has been burning | Rad Syrup |
| Burst | Flash | The whole burn landing at once | Hooch |
| Burst | Charger | A charge built by holding fire, spent over seconds | Ion Gel |
| State | Furnace | The gun's heat | any |
| State | Frenzy | A kill streak that raises flow | Fryer Oil |
| Crowd | Spreader | Fire moving between living mutants | any |
| Crowd | Detonator | What a kill does to those around it | any |
| Two fuels | Reactor | How often a pair's effect goes off and how big its pop is | any two |
| Two fuels | Combo | The mark a pair's effect leaves | any two |
| Ground | Brawler | How many mutants are close | any |
| Ground | Warden | Every second a mutant has been held | any |
| Target | Breaker | Shields and armor breaking | Thermite |

## First pass of the rubric over today's 178 pieces (draft 3; proposals, not decisions)
It rests on set homes, fuel leans and a kit shape that survey 3 asks about.
- **Verdicts:** 114 stay (86 as they are, 8 trimmed of a plain stat or loot rider, 20 retooled); 8 set lines move to another archetype's set; 15 exotics sit on a fuel that does not lean their way; 10 lines are rewritten and 6 plain-stat lines go to affixes; 10 are cut; 12 are open (nine lanes and two affixes carrying a damage line, Gatling Drum); 3 fit no archetype (Can Opener, Double Distill, Dregs).
- **Set homes (proposed):** Stacker Hellmouth; Blanket Whole Hog; Hunter Meltdown; Slow Burn Slow Cooker; Flash Last Call; Charger Glacier Works; Furnace Boiler Room; Frenzy Deep Fryer; Spreader Potluck; Detonator Grease Fire; Reactor Test Kitchen; Combo Bandolier; Brawler Oven Mitts; Warden Walk-In Freezer; Breaker Nutcracker. Hybrids as they already stand: Tesla Coilworks (Breaker and Spreader), Hot Plate (Warden and Slow Burn), Moonshine Run (Reactor and Stacker). 42 of 72 set lines stay; the fifteen pure sets need 25 new lines.
- **Fuel leans (proposed):** Lard: Warden, Brawler. Napalm: Spreader, Warden. Thermite: Furnace, Hunter. Ion Gel: Breaker, Spreader. Hooch: Detonator, Furnace. Rad Syrup: Hunter, Stacker. Fryer Oil: Brawler, Detonator. Exotic split per fuel: three own, two and one for the leans, one for the pairs.
- **Gaps:** 11 archetypes have no keystone; 8 have no behavior (Blanket, Slow Burn, Flash, Frenzy, Reactor, Combo, Brawler, Breaker).
- **Fuel rules (recommended options):** Lard pours (flow climbs while held); Napalm clings (a lit mutant stays alight); Thermite eats plate (burned armor stays soft); Ion Gel holds a charge; Hooch goes up (half of each stack lands at once); Rad Syrup ages (as today); Fryer Oil seasons (a kill makes it pour faster).

## Survey 3 asks
Each fuel's rule; a set's ladder (2 keeps it running, 3 engine, 4 the engine's big rule, five the payoff); one keystone per archetype; the exotic split and leans; two behaviors per archetype (one that needs the engine, one any build can borrow); lanes as handling only; the set homes and hybrids; pieces with no archetype; how and when the 42 pair effects get written; and the order of work (recommended: one archetype end to end first, the Stacker).

## Files
`/home/claude/arche/data3.py`, `xlsx3.py`, `survey3/sections.py`.
