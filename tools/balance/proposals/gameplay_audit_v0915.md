# Gameplay loop audit (v0.9.15)

An audit of the whole loop as it stands, in the form of the balance-intent survey: numbered items, each with what happens, why it rubs, the evidence, the options and a recommendation ("rec"). Answer by number (a letter, or your own words); anything not answered I leave as it is. Nothing here is built.

**Sources.** The guide (WIKI.md) and README as of v0.9.15; the code; the v0.9.12 to v0.9.14 lab careers (`spend=all`: a bot that uses every system, 70 runs a career); `dev/auto_career` (200 runs with every hand working); the sink audit; and the shape of the last six builds' change requests, which are themselves a map of where the friction is (the heat dial, the shared crew list, cats' order loadouts, the home map pick, tooltips).

**Standing assumption.** The game's spine is sound: fight → get out → sauce → smoke → sell → build → push deeper. Nothing below touches the spine. What has grown around it, since v0.7, is a second game of hands (the 8-Ball, the crew, the chef, the Overseer, the High-Five Machine, the farm) that was added one build at a time, each with its own switches, lists, reserves and tabs. Most of the friction is in that second game.

---

## Part A. The loop, as a player meets it

A player's hour divides into three kinds of time, and each has grown its own set of knobs:

| Time | What you do | Where its settings live |
|---|---|---|
| In a run (2 to 12 min) | Aim, burn, swap tanks, start the truck | Map (START THREAT, the Shoggoth's truck setting, FIGHT HERE), Loadout, the flamethrower sheet |
| Between runs (30 s to 4 min) | Sauce, scrap, craft, refine, buy, high-five, hire, send cats | Loadout, Craft, Refine, Production (Kitchen, Yard, Garage, Cats), Crew, Showroom, Map |
| Away (minutes to hours) | Nothing; the hands work | AUTOMATION (8-Ball, crew, kitchen, yard, workshop, log), Kitchen > CHEF, the Overseer's eye, the cat counter's machine |

Count of switches a full automation setup touches today: the 8-Ball on/off, its idle mode (4), the crew's idle mode (4), CREW FARMS TOO and its trip length, CRAFT FOR THE ORDERS, TEMPER WORN PARTS, SCRAP WHAT NO ORDER WANTS, EQUIP BEST AFTER EACH RUN, PICKS, THE WEEKLY GAUNTLET, THE HANDS KEEP, EVERY RUN (feast), the Overseer on/off and its six groups, the chef's four switches (CONTRACTS, PARKS, OVERFLOW; the hire), the High-Five Machine on/off and the coats it stops at, the Shoggoth's truck setting per destination, the smoker target, the parked faction, the loot filter (tiers, lanes, qualities, slots, upgrades-only, behaviors, sets, Malevolent, keystones) and each goal's budget. That's about 45 decisions, on 6 tabs, before a goal is written.

---

## Part B. Friction between systems

### B1. Three places decide which faction you sell to
- **What happens:** the truck's parked turf (Map > PARK THE TRUCK HERE), the **smoker target** (Kitchen > MEAT) and the chef's **PARKS THE TRUCK** all steer the same thing: whose tastes the sauce and the sales serve. The chef brews "for the faction your smoker target names (or where the truck is parked)", then parks the truck somewhere else by price, and the smoker loads "the cuts worth most to the faction you sell to first".
- **Why it rubs:** a player sets the smoker target, the chef moves the truck, and the sauce on the counter no longer fits the turf it's sold on. The lab chef parked 20 to 90 times in 10 hours.
- **Options:** (a) one **sell-to** setting: the parked turf, which the smoker target and the chef both read; the Kitchen's MEAT panel shows it instead of its own picker (rec); (b) keep three, but the Kitchen shows a warning when they disagree; (c) leave it.

### B2. Contracts are fed by three hands with no owner
- **What happens:** a contract needs a cut with a taste, an ingredient and a fee. The **chef** brews and delivers (COOK AND DELIVER CONTRACTS), the **8-Ball** has a "contracts" goal (it farms the faction's turf for the cut), the **crew** can farm the same under HELP THE 8-BALL, and **you** deliver from Kitchen > DEALS. None of them is told to bring the cut: in the 200-run bug hunt the 8-Ball's "every faction's contracts (keep going)" goal sat 100 runs on "78 more Shambler Shank for Bazaar Hagglers", because the runs went where reputation was lowest and nobody fought Shamblers.
- **Why it rubs:** a goal that cannot move looks like a bug; the five-minute refresh then means an offer is always waiting, so the goal never ends.
- **Options:** (a) the contracts goal plans the cut: it fights where that cut's mutant is common (the Mutants table knows), and the chef takes it from there (rec); (b) drop the 8-Ball's contracts goal and leave contracts to the chef and you; (c) leave it.

### B3. A goal that can never finish waits for ever
- **What happens:** "20,000 Mutant Bits" with a 3,150 Shed sat 200 runs on "waiting: the Shed is full". The guide says "past the biggest Shed, a full Shed is as done as it gets", but a Shed with levels left says *waiting* and never buys one (the Overseer may, if it's on and allowed the yard).
- **Options:** (a) a goal past the Shed's cap buys the Shed level itself, within the reserve, like the still goal buys plots (rec); (b) the goal clamps to the cap when it's added and says so; (c) leave it.

### B4. Two kinds of "what the hands keep"
- **What happens:** THE HANDS KEEP (one reserve, v0.8.4) covers the 8-Ball and the Overseer, but the chef's contracts got their own 20% in v0.9.13 (a constant, not the setting).
- **Options:** (a) the chef reads THE HANDS KEEP (rec); (b) leave it.

### B5. The counter no longer limits anything, but it's still sold
- **What happens:** since v0.9.10 the counter sells a cut every 0.4 s at level 0 (9,000 an hour); the pipeline's limit is the pots (about 3,600 cuts an hour at kitchen 4). The **Serving Counter** building still has 10 + 10 levels (the band's ten cost ◆687K, the second-dearest building) and the lab bot bought them (◆260K to ◆715K a career) for nothing.
- **Why it rubs:** a sink that buys nothing is a trap, and the Overseer walks into it.
- **Options:** (a) the counter's levels become **price**: +5% a cut a level (what a better counter would plausibly do), and the speed stays fixed (rec); (b) fold the counter into the Smoker (one Garage building: capacity and speed); (c) cut the counter's levels to 3 and their price with them.

### B6. The farm and the pots
- **What happens:** the farm grows 1,200 cuts an hour from minute one; the kitchen sauces 1,700 an hour a pot. Until kitchen 2 the farm alone outruns the pots, raw meat piles (17K in the v0.9.12 careers), and the chef feeds the surplus to the Shoggoth at ×0.05. The farm's cuts are threat-0 value (◆0.6 to ◆5.4 base × 0.3), so the pile is cheap, but the Kitchen screen is a wall of raw lots.
- **Options:** (a) the farm's output follows the pots: at most what the kitchen can sauce in its interval (rec); (b) leave the number and let the Shoggoth eat it; (c) the farm grows sauced-ready "farm stock" that skips the pots (changes what the farm is).

### B7. The chef's two faces
- **What happens:** the chef brews what pays most (market) **and** what contracts need, and the two compete for pots and ingredients. Ingredient care, the reserve, the overflow and the parking each have a switch. The Kitchen's CHEF panel has become the game's longest.
- **Options:** (a) two modes on one switch: **MARKET** (brew for the turf, park by price) and **CONTRACTS FIRST** (contracts, then the market), with ingredient care and the overflow always on and the parking a third switch (rec); (b) leave the switches as they are.

### B8. Where a run starts is set in four places
- **What happens:** the Map's START THREAT dial (yours), the 8-Ball's start (now always the dial's top), the Shoggoth's truck setting (AUTO, ONLY WHEN HURT, AT THREAT n) per destination, and a best-threat goal's target.
- **Options:** (a) the Map keeps START THREAT and the truck setting; the goal's target is shown there too when a goal is pushing, as a marker on the dial (rec, mostly a display change); (b) leave it.

### B9. Two idle behaviours, four modes each
- **What happens:** with an empty list the 8-Ball picks from REPUTATION, BLUEPRINTS, HELP THE CREW, STOP; the crew from HELP THE 8-BALL, REPUTATION, BLUEPRINTS, STAY HOME. The lab careers never had an empty list; the auto career had goals pile up instead.
- **Options:** (a) one idle mode for both, HELP EACH OTHER being the default, with STOP/STAY HOME the only other choice; reputation and blueprints become ordinary goals you add (rec); (b) leave it.

### B10. Favor has one sink and a half
- **What happens:** exotic blueprints (360) and, since v0.9.14, re-rolls (500 a T4 affix). The lab careers held 80K to 110K favor at 15 hours without the re-rolls; a player who rerolls a lot will burn it. Reputation keeps earning favor at the top level for ever.
- **Measured (v0.9.15 careers, the bot re-rolling):** three careers spent 61K to 103K favor on re-rolls and ended with 14K in stock instead of 47K. The sink works for a player who re-rolls; one who doesn't still piles it.
- **Options:** (a) leave it at the re-rolls (rec); (b) a favor sink in the market: favor buys a fad (the faction's taste shifts to what you sell for an hour); (c) favor pays a contract's fee.

### B11. Flux comes only from contracts
- **What happens:** tempering past +5 needs Flux, Flux comes only from contracts, and contracts hinge on the chef, the five-minute refresh and your cash at the moment the chef looks. v0.9.14's top-level rule dried it up; v0.9.15's Flux rule patches it, but the careers still earned 2 to 17 Flux (the bot never holds a fee's worth of cash). It's a single thread.
- **Options:** (a) map bosses drop Flux too (1 + threat/10, like a contract), so a fighter who never deals can still temper (rec); (b) leave it on contracts alone.

### B12. Elites, bosses and Infested are three ladders in one
- **What happens:** elites (×3 pools) from the start, bosses from v0.9.3 (14× an elite), mutators past threat 21 (Infested), the Gauntlet at 20. Each has its own drop rules (keystones from elites, exotic materials from bosses, Malevolent from Infested). A new player meets elites at threat 2 and a boss "now and then" with no telling when.
- **Options:** (a) bosses announce themselves: a boss comes at a fixed beat (every 5th threat level a run reaches, say) with a warning line 10 s before, so a run has a rhythm (rec); (b) leave it random.

### B13. Death's cost and the farm
- **What happens:** "Die and the run's meat and parts are lost, with part of its materials." With the farm making meat for free and the counter selling everything, the run's meat matters less than it did; a death costs mostly time. Meanwhile the START THREAT dial starts runs 7 under your best, so early waves are skipped and most runs are pushes.
- **Options:** (a) leave it: the farm is a floor, not the ceiling; (b) a death also loses the farm's next harvest; (c) raise the farm's value with threat (a harvest's cuts are worth the Outskirts at your best threat's share).

### B14. The stash past 500 parts
- **What happens:** the guide warns at 500; the auto career reached 1,529 in 200 runs with SCRAP WHAT NO ORDER WANTS off. Scrapping lives in four places (B-C2 below).
- **Options:** (a) the loot filter's default keeps **upgrades, sets, Malevolent, keystones and exotics** only, from the first run, instead of everything (rec); (b) leave it.

### B15. The first hour
- **What happens:** "A first hour" in the guide is six bullets; the game shows seven tabs and the cat counter at once. The heat text there is stale ("the gun burns you": it locks out since v0.9.9).
- **Options:** (a) the tabs unlock in order with what you've done: Loadout and Map first, Craft at the first salvage, Production at the first raw meat, Refine at the first Mutated part, Crew at the first hire, Showroom at threat 6, AUTOMATION at the 8-Ball; the guide's first-hour bullets become the hub's notes until each tab is open (rec); (b) a one-screen "what next" note on the Map; (c) leave it.

---

## Part C. The same function in several places (consolidate)

Each row is one job that several buttons do. "Keep" is the recommendation for which one stays and where the others point.

| | Job | Today | Keep (rec) |
|---|---|---|---|
| C1 | **Put the best parts on** | EQUIP BEST (Loadout), PUT IT ON (Showroom ad), WEAR ITS ORDER (Crew), EQUIP BEST AFTER EACH RUN (Automation), BEST FREE PARTS (Crew) | One **EQUIP BEST** that takes a target (you or a cat) and a build (the order, or power); the Showroom's PUT IT ON and the Crew's WEAR ITS ORDER call it. BEST FREE PARTS stays as the cat's EQUIP BEST with no order. The after-each-run switch stays. |
| C2 | **Scrap in bulk** | SCRAP SHOWN (Loadout), SCRAP JUNK (Loadout), SALVAGE NOW (loot filter), SCRAP n NOW (Automation, what no order wants) | **SCRAP SHOWN** with the stash filter as the only bulk scrap, plus a filter preset FAILS LOOT FILTER (exists) and a new preset **NO ORDER WANTS**; SCRAP JUNK and SCRAP n NOW go. |
| C3 | **Craft what a build lacks** | CRAFT WHAT I CAN (Showroom ad and Automation order card), CRAFT FOR THE ORDERS (Automation, before and after runs), the 8-Ball's own crafting in `eightball_craft` | One function with two triggers: the button (spends freely) and the switch (within the reserve). It exists in code as `eightball_craft` with a reserve argument; the two buttons should both be it. |
| C4 | **Hire a hand** | 8-Ball (AUTOMATION or Map line), chef (Kitchen > CHEF), Overseer (click the eye), crew (the counter), High-Five Machine (the counter) | A **HANDS** row at the top of AUTOMATION with every hire and its on/off switch; the eye, the chef tab and the counter keep working as shortcuts. |
| C5 | **Where the truck sells** | PARK THE TRUCK HERE (Map), smoker target (Kitchen), the chef's parking | B1: one sell-to. |
| C6 | **Reserves** | THE HANDS KEEP, the chef's 20% | B4: one. |
| C7 | **Deliver a contract** | DEALS (Kitchen), the chef, the 8-Ball's contract goal | The chef is the deliverer; DEALS stays for a hand delivery; the goal plans the cut (B2). |
| C8 | **Feasts** | FEASTS (Kitchen: cook one now), EVERY RUN (Automation > Kitchen) | Both on the Kitchen's FEASTS panel (cook now, and the every-run pick); AUTOMATION shows the pick read-only. |
| C9 | **Lists and queues** | the 8-Ball's goal list, each cat's list, the order queue (gear goals inside those lists, with FOR: and <>), the Showroom's order list, order loadouts | Lists stay; the Showroom's order list becomes a view of the same goals (it is, in code); the **FOR:** cycle on an order and **<>** on a goal are the same move, keep **<>** only. |
| C10 | **Threat targets** | START THREAT dial, truck setting, goal target, crew safe threat | B8. |
| C11 | **Idle modes** | 8-Ball idle (4), crew idle (4) | B9. |
| C12 | **Picking a destination** | FIGHT HERE (Map), the 8-Ball's pick, a cat's expedition pick, the chef's parking, an order's home | Fine as is: each is a different actor. The Map should show the 8-Ball's next pick and each cat's next trip on the destination (the Automation tab does; the Map doesn't). |

---

## Part D. Stale or incoherent after later builds

| | Where | Says | Should say |
|---|---|---|---|
| D1 | Guide, A first hour | "Let it hit 100% and the gun burns you." | The gun locks out for 2 s at 100% (v0.9.9). |
| D2 | Guide, One reserve | "0%%, 10%%, 25%%" (the `%%` escapes print as is; the line isn't %-formatted) | 0%, 10%, 25% |
| D3 | Guide, Selling | the market glut after GLUT_MINUTES of selling waiting on the counter | Moot since the ×25 counter: nothing waits. Either cut the glut or keep it for the 0.1× counter knob. |
| D4 | Guide, Stills; the Showroom ads | "a START THREAT dial" where the heat dial used to be mentioned | Fine; check each ad's HOW IT WORKS for "heat dial" (the catalog regenerates, the ad copy is fixed text). |
| D5 | README, current description | still lists "Shoggoth Hatch: takes raw meat at 0.05×" under the yard and the Serving Counter's job as speed | After B5 and B6. |
| D6 | The Kitchen's CHEF panel | five notes, each a paragraph | After B7. |

I'll fix D1 and D2 in the next build whatever else is decided (they're bugs).

---

## Part E. The fire (LIVE ULTRA), beyond the v0.9.15 look pass

The v0.9.15 pass tuned what the shader had: a torch root, a tonal curve, lit smoke and the ground light. What it can't fix by tuning:

- **E1. The jet has two shapes, not one.** A thin fed line for the first ~80 px, then a billow. The sim feeds each tongue to FEED_FRAC (20%) of the range and the combustion takes over past it. **Proposal:** a drawn **flame core** layer between the sim and the embers: a procedural torch shape (a tapered cone of 3 to 4 palette bands with animated licks) along the aim for the first 25 to 35% of the range, blended into the sim's heat so the handoff is invisible. It's what every pixel-art flamethrower does, and the sim then does what it's good at (the billow, the lingering, the pools).
- **E2. One tone inside the body.** The sim's heat is near-uniform through the flame's middle. **Proposal:** a second dye channel for **soot** (fresh vapour burns bright; older heat carries soot and reads darker-orange), so the body has structure that moves with the flow. Cheap in the dye pass; it's one more field.
- **E3. The smoke is a wash.** It's a dithered brown alpha. **Proposal:** smoke drawn as **puffs** (a few pixel-art sprites spawned from the sim's smoke field where it's dense, rising and fading) over a thinner wash; the sprites give it edges and read as pixel art.
- **E4. Light on the pig and the truck.** The ground light exists; the pig, the truck and the nearest mutants get no rim. **Proposal:** a thin **rim light** on sprites within ~150 px of hot cells, from the glow texture (a shader on the sprites' material, additive, masked by the sprite's alpha edge).
- **E5. Impact.** Fire landing on a mutant does little visibly beyond the burn stacks. **Proposal:** a short **splash** (sparks + a 2-frame flash) where the cone first touches a mutant, and a brighter burn glow on mutants with 20+ stacks.

**Recommendation:** E1 first (it is the biggest visible gap and the one the user named), E5 second (the feel of hitting), then E3; E2 and E4 after. Each is a build with before/after frames from the fire demo (`xvfb-run` works here, at 6 FPS software GL, enough for stills).

---

## Part F. Order of work (if everything is a yes)

1. **Housekeeping build (v0.9.16):** D1, D2, B4 (one reserve), B3 (goals buy the Shed), B5a (counter → price), B14 (loot filter default).
2. **Consolidation build (v0.9.17):** C1, C2, C3, C8, C9 (buttons that call one function; nothing changes in the rules).
3. **Automation build (v0.9.18):** B1/C5 (one sell-to), B7 (the chef's two modes), B9/C11 (one idle), C4 (a HANDS row), B2 (the contract goal plans the cut), B12 (bosses on a beat), B11 (Flux from bosses).
4. **Fire build (v0.9.19):** E1, E5.
5. **First-hour build (v0.9.20):** B15 (tabs unlock in order).

Each build gets the usual: tests, the suite, the careers where the economy moves, and the readme in the project.

---

## Answer sheet

B1 __ B2 __ B3 __ B4 __ B5 __ B6 __ B7 __ B8 __ B9 __ B10 __ B11 __ B12 __ B13 __ B14 __ B15 __
C1 __ C2 __ C3 __ C4 __ C5 __ C6 __ C7 __ C8 __ C9 __ C10 __ C11 __ C12 __
E1 __ E2 __ E3 __ E4 __ E5 __
Order of work (F): __

## Answers (8 November 2026)

Every item took the recommendation: A1 all; B1 one sell-to; B2 the contracts goal plans the cut; B3 goals buy the Shed; B4 one reserve; B5 counter levels become price (+5% a cut a level; answered in chat); B6 the farm follows the pots; B7 the chef's two modes; B8 the goal's target on the dial; B9 one idle mode; B10 favor left at the re-rolls; B11 Flux from bosses; B12 bosses on a beat; B13 death's cost left; B14 the loot filter's default; B15 tabs unlock in order; C1 to C8 all consolidated; D1 heat text and the `%%` fixed; E1 to E5 all, in the order E1, E5, E3, then E2 and E4; F1 the five builds in the proposed order.

The survey method (an artifact page with selectable options, the recommendation marked, notes per item, answers saved to the page's database) is the standing way to confirm the details of a change.
