# Design decisions: archetype survey 1 (after v0.9.99)

Answers to "Play archetypes: the first survey" (26 of 26, 2026-11-27, database doc `survey/archetypes1`). Nothing in the game has changed. The sheet "Play archetypes: the rubric" (https://claude.ai/artifact/3V4acepEUurpACEitJJ2Yb) is now draft 2 and supersedes the list in `archetype-rubric-draft1-v0999.md`. Survey 2 is open: https://claude.ai/artifact/5z2H1PaxRbfjwDpDWQFk1i (database doc `survey/archetypes2`).

## Decided
| # | Question | Answer | As recommended |
|---|---|---|---|
| A1 | What makes an archetype | The one part of the damage sum it grows, and how you play to grow it. Note: each fuel should have an archetype based around its rules | Yes |
| A2 | Engines in a build | One engine, plus multipliers from other parts of the sum | Yes |
| A3 | Close and far | Close is its own archetype (the Brawler); far belongs to the Hunter | No |
| A4 | Loot and survival lines | Cut them | No |
| A5 | Plain stat lines | Only on affixes and still tuning | Yes |
| A6 | Weakness | Weak, not helpless: a few threat levels lower, never unable to finish | Yes |
| B1 | Stacker deep or wide | Both, as two archetypes: one deep, one wide | No |
| B2 | Reactor and Combo | Two | Yes |
| B3 | How fuels pair | Each of the 21 pairs gets its own named effect | No |
| B4 | A Charger's charge | Spent over seconds of fire | Yes |
| B5 | Spreader and Detonator | Two | Yes |
| C1–C7 | Furnace, Frenzy, Detonator, Flash, Slow Burn, Breaker, Hunter | Keep all seven | Yes |
| C8, C9 | Warden, Trapper | Each folds into the other: one archetype | C8 no, C9 yes |
| D1 | How many | 12 to 14 | Yes |
| D2 | Families | Use them: each archetype its own set, the family shares what keeps it running | Yes |
| D3 | Item kinds | Set: engine. Keystone: how you fire. Exotic: a fuel's payoff. Behaviors: small payoffs. Lanes, affixes, tuning: keep it running. Some sets are hybrids on purpose | No (hybrids) |
| D4 | Fuels | Each fuel leans to two or three archetypes | Yes |
| D5 | Caps | Keep them; only affixes and tuning add to a capped sum | Yes |
| D6 | Pilots | Every archetype gets a pilot that plays it as meant | Yes |

## Rules from the notes
- **The burn tick never speeds up.** Only the rate at which stacks are applied can (note on Frenzy).
- **Slow Burn goes with long range:** the further out fire is applied, the more it gives.
- **Each fuel gets an archetype built around its own rules.**

## The list after survey 1: fifteen, in eight families
| Family | Archetypes |
|---|---|
| Volume | Stacker (deep), Blanket (wide; working name, new) |
| Range | Hunter (owns far), Slow Burn |
| Burst | Flash, Charger |
| State | Furnace, Frenzy |
| Crowd | Spreader, Detonator |
| Two fuels | Reactor, Combo |
| Ground | Brawler (close; new), Warden (Warden and Trapper merged) |
| Target | Breaker |

One over the 12 to 14 picked. Loot (Whole Hog, Last Call) and survival (Oven Mitts) are no longer archetypes or lines; 10 set lines are cut and those three sets keep only their five-piece effects.

## Proposed in draft 2, not decided (survey 2 asks)
- **Fuels:** seven of the fifteen are a fuel's own archetype (Lard: Stacker; Napalm: Blanket; Thermite: Breaker; Ion Gel: Charger; Hooch: Flash; Rad Syrup: Slow Burn; Fryer Oil: Frenzy); the other eight work with any fuel. Every fuel gets one rule of its own (today only Rad Syrup has one).
- **Blanket:** paid for the number of mutants alight.
- **Brawler:** engine is how many mutants are close; it stays standing by staggering what is in its face.
- **Frenzy:** a streak raises flow, not stack damage.
- **Tick rule:** rules out only a faster tick; Flashpoint, Flashover and Burn-off stay.
- **Warden:** paid for every second a mutant has been held.
- **21 pairs:** one system where each pair's effect has a pop (the Reactor grows it) and a mark (the Combo grows it), replacing the seven single-fuel reactions; fixed order (one fuel primes, one finishes); any gun with both fuels gets them at base strength. The sheet's Fuel pairs tab sketches a name and a line for each, including the user's two: Breaching Charge (Thermite, then Hooch) and Ionized (Rad Syrup, then Ion Gel).
- **Sets:** loot riders on damage pieces go too; the three emptied sets keep their names and places and get new lines; eighteen sets (fifteen pure, three hybrids); a hybrid bridges two engines from different parts of the sum. First fit of today's sets is in the sheet's "Sets, first fit" tab.

## Files
`/home/claude/arche/data2.py`, `xlsx2.py`, `survey2/sections.py`.
