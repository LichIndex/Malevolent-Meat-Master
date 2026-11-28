# Design decisions: archetype survey 4, and the Stacker in the lab (after v0.9.99)

Recorded 2026-11-27. Survey 4: https://claude.ai/artifact/47ueUXPbYjjAzMfpgiHGyQ . Sheet "Play archetypes: the rubric" (draft 5): https://claude.ai/artifact/3V4acepEUurpACEitJJ2Yb . Survey 5 (open): https://claude.ai/artifact/WKSGXESvJy4v6VZ6McPrk8 .

Nothing here is released. The game is unchanged; the Stacker's rules exist only on a local lab branch, switched off unless the lab switches them on.

## What survey 4 decided

1. The Stacker's kit is agreed. Hellmouth: 2 Banked Fire, 3 Dig In, 4 as today, five Well Done. Keystone: Dead Man's Grip. Exotics: Gusher, Clarified, Drip Tray, Dose. Behaviors: Anvil (its own), Fixated (lent). Pilot: stay on the mutant carrying the most stacks.
2. A five-piece effect is always on with five pieces, and stronger with each T5 piece among them. This holds for every set.
3. Each kit is built in the lab as it is agreed. Nothing is released until all of them are, together.
4. The Blanket is written next.
5. Seven hybrid sets in two waves: Tesla Coilworks, Hot Plate and Moonshine Run first; four new sets last. Twenty-two sets in the end.

### Every answer

| # | Question | Answer | Matched the recommendation |
| --- | --- | --- | --- |
| A1 | Hellmouth 2: what keeps a Stacker running | Banked Fire: less heat while you hold on a mutant carrying your stacks | Yes |
| A2 | Hellmouth 3: the engine | Dig In: the longer you stay on one mutant, the more stacks each unit lands on it | Yes |
| A3 | Hellmouth five: the payoff | Well Done: at every so many stacks, all your stacks on it hit harder; each step multiplies the last | Yes |
| A4 | How a five-piece effect works | Always on with five pieces; each T5 piece among them makes it stronger | Yes |
| B1 | The Stacker's keystone | Dead Man's Grip (shroud): the trigger locks until the tank is dry or the gun locks out; more stacks a unit the longer the burst runs | No |
| B2 | The four exotics | As drafted: Gusher, Clarified, Drip Tray, Dose | Yes |
| B3 | The behavior it lends | Fixated, as its own multiplier | Yes |
| B4 | Its own behavior | Anvil, as drafted | Yes |
| C1 | What the Stacker's pilot aims at | The mutant already carrying the most of your stacks; if none, the toughest in reach | Yes |
| C2 | Once a kit is agreed | Build each kit in the lab as it is agreed, and release them all together at the end | No |
| C3 | The kit after this one | The Blanket | Yes |
| D1 | How many hybrid sets | Seven, in two waves: twenty-two sets in the end | Yes |

## The Stacker's kit, as agreed

- Fuel rule: Lard pours (flow climbs while the trigger is held).
- Hellmouth 2 Banked Fire: less heat while holding on a mutant carrying your stacks.
- Hellmouth 3 Dig In: more stacks a unit the longer you stay on one mutant; moving off starts it again.
- Hellmouth 4, as today: stacks do not expire in the cone.
- Hellmouth five Well Done: at every so many stacks all your stacks on the mutant hit harder; each step multiplies the last. A five-piece effect is always on with five pieces and stronger with each T5 piece.
- Keystone Dead Man's Grip (shroud): the trigger locks until the tank is dry or the gun locks out; more stacks a unit the longer the burst.
- Exotics: Gusher (the pour climbs twice as high), Clarified (enough Lard on a mutant: Lard bites its shell as it bites health), Drip Tray (today's Rendering renamed: stacks landed on one mutant put fuel back), Dose (Rad Syrup, as today).
- Behaviors: Anvil (its own: every tenth unit lands a dozen stacks on the most-stacked mutant), Fixated (lent, as its own multiplier).
- Pilot: aim at the mutant carrying the most of your stacks, else the toughest in reach; hold; change target only on a kill.

## The lab build

- Branch `lab/archetypes` in the working copy, from v0.9.99. Not committed and not pushed when this was written.
- Engine support, inert in shipped content: `scripts/data/balance.gd` (WELL_DONE_STEP, WELL_DONE_MULT, WELL_DONE_STEPS), `scripts/run/flamethrower.gd` (heat_relief, the grip, the pour, focus_mult, held_seconds), `scripts/run/run.gd` (_stacker_volley, Well Done in the tick, Clarified's bite, dig_keep), `scripts/run/lab_bot.gd` (the Stacker pilot), `dev/balance_lab.gd` (columns stk_extra, stk_peak, locks, units).
- Test: `tests/arch_stacker_test` (21 checks: no shipped piece carries a lab rule, the shipped gun is unchanged, and each rule does what it says). Full suite: 137 of 139, the two failures (`display`, `v04`) being old and unrelated.
- Flights: `tools/balance/arch_stacker.py`, stages first, second, sweep, worth, limit, fuel, affixes, fed, fed2, today. Results in `tools/balance/results/arch_stacker_*_runs.csv`.
- A finished kit in the lab: five T5 Hellmouth pieces, the keystone, one exotic, three affixes a part, temper 10, stills 10/10, Lard only. Levels are the threat level held before the pig dies. Seeds differ by about half a level.

## What the lab found

1. As agreed, with first-guess numbers, the Stacker held 27 where today's two Hellmouth builds hold 32 and 35.
2. The reason is fuel. Its gun can spray about 440 units a second, and one tank gives back 40 (its refill is at the cap). A held trigger on one fuel empties the tank in seconds and then sputters.
3. So flow and heat were never its limit. Lard's pour, Gusher, Banked Fire, Dig In and the keystone each measured under one level. Drip Tray, the one piece that gives fuel back, tripled the fire (40 units a second to 129).
4. With fuel back for stacks as part of the kit, every piece counts. Taking out the fuel line costs 5 to 7 levels; Dig In, the keystone, the behaviors or Well Done 3 to 6 each; Banked Fire 0 to 3; the pour 1 to 2.
5. Fed, and with doubled numbers, the kit holds 37 at the balanced place and 38 at the health place, and kills the T25 boss in 20 s. Today's better Hellmouth build holds 35 and 34 and takes 32 s. Those numbers are too big: sizing brings them down.
6. Fuel back grows with the stacks landed, so with Dig In and the keystone at full it nearly pays for itself. Sizing puts a ceiling on it.
7. Well Done is sized at a step that needs a mutant that lives (300 stacks). At 100 it was on for everything in the flame within seconds, which made it a plain multiplier.
8. The agreed pilot and today's pilot fly it equally well: the difference is inside the noise (about half a level between seeds).
9. Today's 36 finished builds, flown on the same code, each at its own place: 30 at the bottom, 33 in the middle, 35 at the upper quarter, 39 at the top.
10. Affixes: no mix of three changed the fire. Refill is at its cap from the tank's lane and the still alone, and flow affixes do nothing for a gun the tank cannot feed. Stack damage is worth about one level.
11. Tried and worth nothing: a kill keeping Dig In's time, a Fan nozzle in place of the Lance, a boss-first pilot.

### The flights

| Stage | What was flown | Balanced (Junk Bazaar) | Health (Sewer Delta) | Armor (Rust Flats) | T25 boss, s | Units a second | Note |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Today | Hellmouth, the Hooch build | 34.7 | 34.0 | 28.8 | 31.9 |  | One fuel, fired in bursts: its trigger is down a third of the time, where the Stacker's is down 87%. |
| Today | Hellmouth, the Napalm build | 31.9 | 29.8 | 28.7 | 109.1 |  | It loses a third of its T25 boss fights. |
| 1. The kit as agreed, first numbers | Gusher worn | 27.3 | 26.0 | 26.3 |  |  | Dig In x2 over 6 s; keystone up to x2 over 10 s; Well Done x1.4 a step, step 300. |
| 1. The kit as agreed, first numbers | Clarified worn | 29.1 | 26.7 | 27.9 |  |  | Lard bites shells at a quarter without it. |
| 1. The kit as agreed, first numbers | Drip Tray worn | 28.9 | 27.9 | 27.5 |  |  |  |
| 2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100) | The whole kit, Clarified worn | 33.9 | 30.7 | 28.5 | 21.3 | 39.6 | Today's band, but see what carries it. |
| 2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100) | ... without Well Done | 27.7 | 24.9 |  | 26.6 |  |  |
| 2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100) | ... without Anvil and Fixated | 30.9 | 28.2 |  | 27.9 |  |  |
| 2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100) | ... without Clarified | 31.2 | 30.9 |  | 23.5 |  |  |
| 2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100) | ... without Dead Man's Grip | 33.2 | 30.5 |  | 24.0 |  |  |
| 2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100) | ... without Banked Fire and Dig In | 34.0 | 31.0 |  | 23.1 |  |  |
| 2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100) | ... without Lard's pour | 34.3 | 30.7 |  | 21.3 |  |  |
| 2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100) | ... flown by today's pilot | 34.9 | 31.3 |  | 21.3 |  |  |
| 3. What limits it | Well Done's step at 300 (it needs a mutant that lives) | 31.5 | 27.1 |  | 23.4 |  | At 100 it was a plain multiplier on everything in the flame. |
| 3. What limits it | A kill keeps Dig In's time | 34.3 | 30.8 |  | 20.6 |  | No gain. |
| 3. What limits it | A Fan nozzle (handling only) in place of the Lance | 34.4 | 30.1 |  | 27.1 |  | No gain: a wider flame is not what it lacks. |
| 3. What limits it | Lard's pour at four times the size | 34.4 |  |  |  | 41.0 | The units fired do not change: the tank is empty. |
| 3. What limits it | Drip Tray worn in place of Clarified | 34.5 |  |  |  | 129.2 | Three times the fire. |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | Fuel back and Banked Fire both in the kit | 36.9 | 37.8 |  | 19.9 | 191 | Above today's band: the numbers come down. |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | Fuel back in the kit, no Banked Fire | 36.8 | 35.0 |  | 19.9 | 159 |  |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | ... without the fuel line | 31.4 | 27.6 |  | 25.7 | 32 |  |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | ... without Dig In | 33.7 | 29.5 |  | 24.0 | 56 |  |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | ... without Dead Man's Grip | 33.8 | 28.8 |  | 24.8 | 51 |  |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | ... without Well Done | 32.6 | 31.3 |  | 25.6 | 186 |  |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | ... without Anvil and Fixated | 33.6 | 32.3 |  | 22.5 | 111 |  |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | ... both in the kit, without Lard's pour | 36.2 | 36.0 |  | 19.9 | 134 | Once the tank is fed the pour counts. |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | ... both in the kit, twice the fuel back | 37.2 | 37.6 |  | 18.4 | 296 | No more level: the gun cannot spray faster. |
| 4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn) | The tank simply refills three times as fast while firing | 35.9 | 34.0 |  | 20.1 | 116 | The same result by a plain route. |
| 5. Fed, with the first numbers | Fuel back in the kit, first numbers | 31.4 | 28.8 |  | 30.4 | 49 | Too small: the fuel never builds. The right numbers lie between these and the second ones. |

### The numbers tried (none applied; for review)

| Piece | First numbers | Second numbers | What it is worth |
| --- | --- | --- | --- |
| Lard's pour | Flow up to +50% after 4 s of holding | Flow up to +100% after 2 s | Worth nothing until the tank is fed; 1 to 2 levels after. |
| Gusher | The pour climbs twice as high | The same | Nothing unfed. Not flown fed. |
| Banked Fire | 5% less heat per 100 stacks on the mutant, up to 50% | The same | 0 to 3 levels, fed. |
| Dig In | Up to x2 stacks a unit after 6 s on one mutant | Up to x3 after 2 s | 3 to 5.5 levels, fed. |
| Well Done | x1.4 at every 300 stacks, four steps (x3.8 at 1,200) | x1.8 a step, four steps (x10.5); step 100, then 300 | About 4 levels at a step of 300. |
| Dead Man's Grip | +10% stacks a unit for each second of the burst, up to x2 | +50% a second, up to x3 | 3 to 6 levels, fed. |
| Anvil | Every tenth unit lands 12 stacks on the most-stacked mutant | The same | About 3 levels with Fixated. |
| Clarified | From 100 Lard stacks on a mutant, Lard bites its shell as it bites health | The same | Up to 3 levels where there are shells. |
| Drip Tray (fuel back) | 20 fuel for every 200 stacks landed on one mutant | The same | 5 to 7 levels as part of the kit. It needs a ceiling. |

The right numbers lie between the first and second sets, and are sized once survey 5 settles where the fuel line lives. Fuel back needs a ceiling: it grows with the stacks landed, and Dig In and the keystone multiply those.

### Today's 36 finished builds on the same code

Each at its own place, two seeds: lowest 29.7, lower quarter 32.0, middle 33.1, upper quarter 34.6, highest 38.8.

| Build | Place | Level |
| --- | --- | --- |
| whole hog thermite | flesh farms | 29.7 |
| nutcracker ion | tank graveyard | 30.3 |
| boiler room lard | smelter pits | 30.6 |
| hot plate thermite | smelter pits | 30.8 |
| glacier thermite | sewer delta | 31.2 |
| potluck fryer | bloat marsh | 31.3 |
| slow cooker thermite | fungal bog | 31.8 |
| potluck hooch | bloat marsh | 31.9 |
| bandolier thermite | scrap mountain | 31.9 |
| last call rad | drive in | 32.0 |
| hellmouth napalm | junk bazaar | 32.0 |
| slow cooker lard | fungal bog | 32.0 |
| boiler room hooch | smelter pits | 32.1 |
| glacier napalm | sewer delta | 32.1 |
| freezer napalm | static fields | 32.6 |
| grease thermite | outskirts | 32.6 |
| last call fryer | drive in | 33.0 |
| nutcracker thermite | tank graveyard | 33.1 |
| meltdown hooch | reactor row | 33.1 |
| tesla ion | glow crater | 33.5 |
| oven mitts lard | rust flats | 33.5 |
| tesla hooch | glow crater | 33.6 |
| whole hog napalm | flesh farms | 33.6 |
| moonshine run rad | drive in | 34.1 |
| meltdown ion | reactor row | 34.2 |
| deep fryer lard | flesh farms | 34.5 |
| test kitchen rad | food court | 34.6 |
| hellmouth hooch | junk bazaar | 34.8 |
| deep fryer fryer | flesh farms | 35.5 |
| grease napalm | outskirts | 35.8 |
| hot plate napalm | smelter pits | 36.1 |
| freezer ion | static fields | 36.6 |
| moonshine run lard | drive in | 37.2 |
| test kitchen fryer | food court | 38.2 |
| bandolier napalm | scrap mountain | 38.6 |
| oven mitts rad | rust flats | 38.8 |

## Open, asked in survey 5

- D1: where the fuel line lives. Recommended: swap Drip Tray into Hellmouth's 2-piece and Banked Fire into the exotic's place.
- D2: the level a finished kit is sized to. Recommended: 35, today's upper quarter.
- D3: whether the Stacker is sized while the Blanket is built.
- A to C: the Blanket's kit (Whole Hog's four lines, a keystone, three exotics, two behaviors, the pilot).

## The Blanket's kit, as drafted for survey 5

| Slot | Piece | Draft | Status |
| --- | --- | --- | --- |
| Fuel rule | Napalm: Clings | Clings: a mutant lit with Napalm stays alight; its last Napalm stack does not run out. | Decided (survey 3) |
| Set, 2 pieces | Whole Hog 2: Fresh Ground | A volley that lights a mutant that was not alight costs no fuel. | Survey 5, A1 |
| Set, 3 pieces | Whole Hog 3: Catching | Each volley also lights the nearest mutants just outside the flame that are not alight yet. | Survey 5, A2 |
| Set, 4 pieces | Whole Hog 4: The Dead Count | A mutant that dies alight goes on counting for a while. Killing no longer thins the count. | Survey 5, A3 |
| Set, five pieces | Whole Hog five: Whole Hog | Every mutant alight makes all your fire hit harder, in a straight line up to a cap. | Survey 5, A4 |
| Keystone | Sprinkler (nozzle) | The flame sweeps by itself. While the trigger is held it swings back and forth across a wide arc around where you aim. Cost: the nozzle's slot, and it is on any one mutant only part of the time. | Survey 5, B1 |
| Exotic | Glob Launcher (Napalm, pump (Jelly Bellows)) | As today without the x3: a splat lights everything it lands on, at any range. (The x3 was a plain bonus; the stick is the Warden's.) | Survey 5, B2 |
| Exotic | Ferment (Napalm, chassis (Swamp-King Altar)) | While enough mutants are alight, Napalm bites shields and armor as well as it bites health. (A bite fix the engine has to earn, as Clarified is for the Stacker.) | Survey 5, B2 |
| Exotic | Seeps Through (Napalm, filter (Jelly Sieve)) | Napalm that lands on a mutant already alight seeps on to the nearest one that is not. | Survey 5, B2 |
| Behavior, its own | Kindling | A mutant that catches for the first time takes a handful of extra stacks. | Survey 5, B3 |
| Behavior, to lend | Crowd-Pleaser | A volley that touches five or more mutants hits harder. Any build with a wide flame can borrow it. | Survey 5, B4 |
| Lanes that suit it | Fan nozzle, Gusher line, Saddle Tank, Siphon, Heatsink | Handling only: the widest flame, flow, one big tank, fast cooling. It shares all but the nozzle with the Stacker. | Decided (survey 3) |
| Affixes to top up | Pressurized, Sticky, Recycling, Bulging, Cooled | Only as far as each cap. Burn matters here with any fuel but Napalm: it is what keeps a mutant alight between sweeps. | Decided (survey 1) |
| Pilot | How the Shoggoth flies it | Aim where the most mutants not yet alight are. It moves on as soon as everything in the flame is alight, and comes back for those about to go out. It never dwells on one mutant. | Survey 5, C1 |
| Weakness | One big target | Few stacks land on any one mutant, and a lone boss is a count of one. At boss fights it holds a few threat levels lower. | Decided (survey 1) |
