# Play archetypes: the rubric, draft 1 (after v0.9.99)

A change of method, asked for on 2026-11-27: archetypes of play come first, and items and builds are made to fit them. All earlier builds and ads are set aside. Nothing in the game has changed. No builds are made until the archetypes are settled by surveys.

- Sheet: "Play archetypes: the rubric" (https://claude.ai/artifact/3V4acepEUurpACEitJJ2Yb). Tabs: Start here, How damage scales, Archetypes, Coverage, Sets today, Pieces today.
- Survey 1: "Play archetypes: the first survey" (https://claude.ai/artifact/CssWetvGz3o91knGoj3KJn), 27 questions, answers in its database at `survey/archetypes1`.
- Source: `/home/claude/arche/data.py` (levers, archetypes, tags), `xlsx.py`, `survey/sections.py`.

## The damage sum
Damage = fire leaving the gun x how hard a stack hits x how long it burns x mutants it reaches x what the mutant takes x the bite on its shield, armor or health x how long it stays in the fire. Plus what two fuels do together, and damage sized by the mutant itself.

A build is a tool for making one part of that sum very large. That part is its engine, and the engine is its archetype. The sheet lists 31 ways to scale damage, with how the code combines each (one capped sum, a shared sum, its own multiplier, strongest wins, an event).

## What a build is (draft rules)
1. One engine.
2. Every piece has a job: engine, keeps it running, payoff, or a multiplier from another part of the sum.
3. No job done twice (no shared sum, no strongest-wins pair).
4. Nothing over a cap (stack damage +350%, burn +200%, regen +300%, capacity +300%).
5. Nothing against the engine.
6. One way to play.
7. A stated weakness.
8. The archetype comes first; a piece that fits none is retooled or cut.

## The 14 candidates (seven families of two)
| Family | Archetype | By | Engine | How you play | Weak to | Pieces today |
|---|---|---|---|---|---|---|
| Volume | Stacker | user | Stacks on one mutant | Hold on one target | Wide fast crowds | 18 |
| Volume | Slow Burn | Claude | Burn length, what fire does after you look away | Sweep, keep the field lit | Rushers | 9 |
| Burst | Flash | Claude | The whole burn at once | Short bursts up close | Leaves no fire | 2 |
| Burst | Charger | user | A charge built by holding fire | Wait, release | Constant pressure | 6 |
| State | Furnace | Claude | Gun heat | Ride near full, vent | Lockout, cooling | 14 |
| State | Frenzy | Claude | Kill streak | Stay in the crowd | Bosses, lulls | 4 |
| Crowd | Spreader | user | Fire moving between living mutants | Soak a knot, move on | Lone boss | 8 |
| Crowd | Detonator | Claude | What a death sets off | Kill the weakest first | Lone boss | 12 |
| Two fuels | Reactor | user | Reactions: how often, how hard | Alternate, or every tank at once | Thin stacks, heat | 13 |
| Two fuels | Combo | user | A state one fuel leaves for another | Prime, swap, finish | Crowds that die first | 5 |
| Target | Breaker | Claude | Shields and armor breaking | Shelled ones first | Bare-health places | 15 |
| Target | Hunter | Claude | Elites and bosses from range | Narrow flame, track the big one | Swarms | 7 |
| Field | Warden | Claude | Slow, stun, freeze | Hold the whole front | Raw kill speed | 14 |
| Field | Trapper | Claude | Fire on the ground | Burn the approach | What is already at the truck | 4 |

Not archetypes in the draft: standing close (a stance any archetype can take; the old Brawler), loot (Whole Hog, Last Call), survival (Oven Mitts). The survey asks about each.

## What tagging today's 178 pieces showed
- 5 of the 18 sets have all four lines for one archetype (Boiler Room, Walk-In Freezer, Hot Plate, Nutcracker, Test Kitchen). The other 13 mix two or three.
- 31 pieces fit any build (plain stats and five-piece effects with no condition).
- Keystones exist for Frenzy, Furnace, Flash and Reactor (two); the other ten archetypes have none.
- No exotic and no behavior touches reactions.
- Charger: Pent-Up's charge is spent in 30 units, about a quarter of a second at a finished gun's median 118 units a second.
- Combo: each fuel has a reaction any second fuel sets off, and 4 of 21 fuel pairs have a named effect (Thermite + Ion, Napalm + Hooch, Lard + Napalm, Ion + Rad).

## Survey 1 asks
- A: what defines an archetype; engines per build; close and far; loot and survival lines; plain stat lines; how weak a weakness may be.
- B: the user's five (Stacker deep or wide; Reactor vs Combo; how fuels pair; what a charge is spent on; Spreader vs Detonator).
- C: keep, fold or cut each of the nine added.
- D: how many archetypes; families; what each item kind is for; fuels; caps; who flies it; anything missed.

Earlier work this replaces as a starting point: the combinations sheet (tested and untested builds, synergy verdicts, the two overlap sweeps). Its findings on caps and shared sums feed the rules above.
