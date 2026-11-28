# Design decisions: archetype survey 3, and the Stacker's kit draft (after v0.9.99)

Answers to "Play archetypes: the third survey" (20 of 20, 2026-11-27, database doc `survey/archetypes3`). Nothing in the game has changed. The sheet "Play archetypes: the rubric" (https://claude.ai/artifact/3V4acepEUurpACEitJJ2Yb) is draft 4, with a "Stacker kit" tab. Survey 4 is open: https://claude.ai/artifact/47ueUXPbYjjAzMfpgiHGyQ (database doc `survey/archetypes4`).

## Decided
| # | Question | Answer | As recommended |
|---|---|---|---|
| A1 | Lard's rule | Pours: the longer the trigger is held on Lard, the faster it flows; it falls back when you let go | Yes |
| A2 | Napalm's rule | Clings: a mutant lit with Napalm stays alight; its last Napalm stack does not run out | Yes |
| A3 | Thermite's rule | Eats plate: armor it has burned stays soft; every fuel bites it better for the rest of that mutant's life | Yes |
| A4 | Ion Gel's rule | Holds a charge: an idle tank charges, and the charge goes out as extra hit over the next seconds of fire | Yes |
| A5 | Hooch's rule | Goes up: half of every stack lands at once; the rest burns as usual | Yes |
| A6 | Rad Syrup's rule | Ages, as today | Yes |
| A7 | Fryer Oil's rule | **Renders: what Fryer Oil kills puts fuel back in the tank** (recommended was Seasons) | No |
| B1 | A set's lines | A ladder: 2 keeps it running, 3 is the engine, 4 is the engine's big rule, five is the payoff | Yes |
| B2 | Keystones | One for each archetype: fifteen (eleven to write) | Yes |
| B3 | A fuel's seven exotics | Three for its own archetype, two and one for its two leans, one for the pairs | Yes |
| B4 | Fuel leans | Lard: Warden, Brawler. Napalm: Spreader, Warden. Thermite: Furnace, Hunter. Ion Gel: Breaker, Spreader. Hooch: Detonator, Furnace. Rad Syrup: Hunter, Stacker. Fryer Oil: Brawler, Detonator | Yes |
| B5 | Behaviors | Two for each archetype (thirty): one that needs its engine, one any build can borrow | Yes |
| B6 | Lanes | Handling only; the nine lane bonuses move into sets, keystones or behaviors | Yes |
| C1 | Set homes | Stacker Hellmouth; Blanket Whole Hog; Hunter Meltdown; Slow Burn Slow Cooker; Flash Last Call; Charger Glacier Works; Furnace Boiler Room; Frenzy Deep Fryer; Spreader Potluck; Detonator Grease Fire; Reactor Test Kitchen; Combo Bandolier; Brawler Oven Mitts; Warden Walk-In Freezer; Breaker Nutcracker | Yes |
| C2 | Hybrids | **All seven bridges picked** (three were asked for): Breaker and Spreader, Warden and Slow Burn, Reactor and Stacker, Stacker and Furnace, Brawler and Flash, Frenzy and Detonator, Hunter and Combo. Conflicts with eighteen sets; survey 4 asks | Open |
| C3 | Pieces that fit no archetype | Rewrite each for an archetype, keeping the name where it fits | Yes |
| D1 | The 42 pair effects | Written on a grid: the fuel burning decides the mark, the fuel landing decides the pop | Yes |
| D2 | When | After the first kits | Yes |
| D3 | Order of work | One archetype end to end first, then a family at a time | Yes |
| D4 | First archetype | Stacker | Yes |

## Ledger after survey 3 (178 pieces)
123 stay (86 as they are, 17 trimmed, 20 retooled); 15 are rewritten for an archetype; 15 exotics are out of place on their fuel; 10 cut; 8 set lines move; 6 plain-stat lines go to affixes; 1 open (Gatling Drum, a second Reactor keystone now that each archetype has one).

## The Stacker's kit, draft (words only; survey 4 asks about each choice)
Engine: the number of stacks on one mutant. Play: hold the trigger on one target and stay on it. Fuel: Lard. Set: Hellmouth.

| Slot | Draft (recommended option) |
|---|---|
| Fuel rule | Lard pours (decided) |
| Hellmouth 2 (keeps it running) | Banked Fire: holding the trigger on a mutant that carries your stacks makes less heat, less still the more it carries |
| Hellmouth 3 (engine) | Dig In: the longer you stay on one mutant, the more stacks each unit lands on it, up to double; moving off starts again |
| Hellmouth 4 (the big rule) | As today: stacks stop expiring while the mutant stays in the cone |
| Hellmouth five (payoff) | Well Done: stacks come in steps; at every so many, all your stacks on it hit harder, each step multiplying the last |
| Keystone | Pinhole (nozzle): one stream; each unit lands several stacks on the one mutant you aim at and nothing on the rest |
| Exotics (one worn) | Gusher: Lard's pour climbs twice as high. Clarified: on a mutant carrying enough Lard, Lard bites shield and armor as well as health. Drip Tray (today's Rendering, renamed because Fryer Oil's rule is Renders): every so many Lard stacks on one mutant put fuel back. Dose (Rad Syrup): as today |
| Behavior, its own | Anvil: every tenth unit lands a dozen stacks on the mutant carrying the most of yours; no longer needs Fixated |
| Behavior, to lend | Fixated, made its own multiplier |
| Lanes that suit | Gusher line, Booster pump, Saddle Tank, Siphon, Heatsink (handling only) |
| Affixes | Pressurized, Recycling, Bulging, Cooled, Sticky, each only to its cap |
| Pilot | Aim at the mutant already carrying the most of your stacks, else the toughest in reach; hold until it dies or the gun is about to lock out; change target only on a kill |
| Weakness | Wide, fast crowds |

Other options offered: 2-piece Steady Hand (less fuel) or a little of each; 3-piece Top Up or Funnel; five-piece Basted (straight line) or Rupture (burst at a count); keystone Double Distill rewritten (two stacks a unit) or Dead Man's Grip (the trigger locks); lend behavior Stoked (the Stoker lane's line); pilot aims at the toughest or the nearest.

Known issue to size in the lab: Lard's pour, Dig In and the keystone all multiply stacks landed and multiply one another.

## Survey 4 also asks
- How a five-piece effect works for every set (recommended: always on with five pieces, stronger with each T5 piece).
- What happens once the kit is agreed (recommended: build the Stacker in the lab only and fly it before the other kits are written; numbers reviewed before anything ships).
- The kit after this one (recommended: the Blanket).
- The hybrids (recommended: seven in two waves, twenty-two sets in the end; or three with the other bridges served by lend behaviors).

## Files
`/home/claude/arche/data4.py`, `xlsx4.py`, `survey4/sections.py`.
