# Mechanics deep dive (v0.9.23)

The deep dive on the game's mechanics as they stand, in the survey form (the artifact holds the live answers; this is its text). Each item: what happens today, where it rubs, the options with the recommendation marked **(rec)**. Nothing here is built; the answers decide the next builds.

## Part A. How this was done, and what it found

The ask: a deep dive on the mechanics of the game as they stand (v0.9.23), looking for improvement and streamlining. This is the survey of what that found. Every item names what the mechanic does today (numbers from the code and the guide), where it rubs (from the labs, the 1,100-run bug hunt, the click sweep and the shape of the last twenty builds), the options, and a recommendation. Nothing here is built.

Where the v0.9.15 audit was about the second game of hands (switches, lists, tabs), this one is about the first game: the fight, the parts, the meat, the climb, the cats and the reset. A few hands items that the bug hunt surfaced are in Part G.

The one finding that colours everything: the hold lab (v0.9.12 onwards) puts every one of the sixty Showroom builds within 0.3 of the same threat (22.5, spread 0.62), and measures 2.4 threat levels per doubling of damage. A build, today, is worth about half a level. The game carries 21 lanes, 15 sets, 7 keystones, 14 affixes, 9 behaviors, 49 exotics, 5 qualities, 5 tiers, tempers and mutations to decide half a level, and the climb is decided by tier (T2 at threat 6, T3 at 12, T4 at 16) and by time. Parts B and C ask what to do about that: make the choices matter more, or carry fewer of them.

### A1. Which way should the itemization go?
- **What happens:** This decides how B and C are read. (a) keeps every system and widens the gaps between choices so a build is worth 2 to 3 levels (the lab's original target was a few levels per build). (b) keeps the gaps where they are and removes the layers that don't earn their screen. (c) does both: fewer layers, each worth more.
- **Options:** (a) Fewer layers, each worth more: fold what Part C marks as thin, then retune what stays so a build is worth 2 to 3 levels (the lab can hold that target the way it held 25) **(rec)** — The lab already has the tooling (holds, ladders, careers); the itemization decisions of v0.9.9 trimmed the exotics the same way.; (b) Keep every layer; retune so builds differ by 2 to 3 levels; (c) Keep the balance flat; remove the thin layers only; (d) Leave the itemization as it is; take only the Part G fixes

### A2. What does 'streamlining' mean here, for you?
- **What happens:** Fewer systems, fewer screens, fewer decisions an hour, a shorter path to the endgame, less to read, or something else. One line steers the recommendations below.
- Free text.

## Part B. The fight

A run: the threat climbs a level every 30 s; waves come faster (×0.83 a level), in packs, and each pool toughens ×1.19 a level to threat 11 and ×1.1 after; meat is worth +45% a level. You hold the trigger, swap tanks as the wave changes, manage heat (80% hiss, 100% lockout for 2 s; a hold from cold reaches 100% in 5 to 8 s), press E and survive 30 s for the truck. Bosses on a beat every 5 levels (v0.9.18), elites from threat 2, Infested mutators past 21, the Gauntlet at 20.

What the labs say: every pool's growth is the same function of threat at every destination except for the destination's own rates, so a run at threat 14 feels like threat 14 everywhere; the start dial (your best minus 7) means most runs are pushes through familiar waves; and death costs the run's meat and parts plus 10% + 5% a level of materials, which, with the farm and the counter running, is mostly time.

### B1. Heat is the only thing to manage, and it's on a timer
- **What happens:** Every build overheats in 5 to 8 s of solid fire (the 1/15-of-cap floor guarantees it), cools from 0.5 s after release, locks out at 100%. The shroud, Cooled, Insulated sets, cold fuels and the Emporium all buy seconds on that timer, inside a 70% floor. It's a rhythm (fire, let go, fire) rather than a decision, and the lab showed heat cuts near the floor don't change the threat reached.
- **Options:** (a) Make heat a choice: let the trigger be held past 100% at a cost (flow ×0.5 and a stack of self-heat damage per second), so a player can push through a boss window; lockout only on release above 100% **(rec)** — Turns the timer into a decision about when to burn it; the keystones Afterburner and Fever Grip get a real identity.; (b) A manual VENT key (Q): dumps heat to 0 in 1 s, during which the gun is down; the automatic lockout goes. Same rhythm, player-timed; (c) Leave heat as it is (a timer that parts shorten)

### B2. Swapping tanks is the second thing, and it's free
- **What happens:** Fuels differ by their health / shield / armor multipliers (Lard ×1/×0.5/×0.5, Ion ×0.7/×2.2/×0.6, Thermite ×0.7/×0.6/×2). A swap takes 0.4 s (0.25 floor), the Bandolier and Carousel make it faster still, and each extra tank costs 15% flow and heat. In practice the two-tank kit with one health fuel and one armor/shield fuel wins everywhere (the lab's 'two tanks win'), and the swap is a reflex, not a read of the wave.
- **Options:** (a) Make the wave readable and the swap matter: a wave announces its make-up 3 s ahead (shielded / armored / flesh icons on the HUD's edge), and a stack of the wrong fuel on a shielded or armored mutant is ×0.25 instead of ×0.5 to ×0.6, so swapping to the right fuel is the skill **(rec)** — The fuel table already has the identities; this makes them visible and the swap decision legible.; (b) An AUTO SWAP option (the gun picks the fuel for the mutant under the cone), so swapping is strategy (which fuels to carry) not reflex; (c) Leave it

### B3. The start dial skips the game's first seven levels every run
- **What happens:** START THREAT reaches your best at that map minus 7; the 8-Ball always starts at the top of the dial. A level is 30 s, so a push run is 3.5 minutes of waves you've beaten plus the new ones. The farm and the counter make the skipped meat cheap. The dial exists because the early waves were dead time.
- **Options:** (a) Narrow the gap to your best minus 3 and make the skipped levels count: starting higher costs nothing, but the run's first 30 s at the start threat is a 'warm-up wave' worth double meat, so the push run opens with a payoff instead of a slog **(rec)**; (b) Start anywhere up to your best (no gap); the smoker's 90 s still has to be survived; (c) Leave the gap at 7

### B4. Extraction is a 30-second survival timer with one decision (when)
- **What happens:** E starts the truck; 30 s later it drives you home with everything. The decision is when: each level is +45% meat value, each level is a bigger risk. There's no second decision (where to stand, what to bring) and no way to shorten or lengthen the 30 s.
- **Options:** (a) Hot extraction: the truck comes in 30 s, but the 10 s before it arrives are an 'all in' window where kills pay triple meat and the truck's horn calls a last dense wave; or press E twice to cancel the horn and extract quietly (plain meat, plain wave) **(rec)** — One decision becomes two (when, and loud or quiet), and the last 10 s of every run has a shape.; (b) The Engine building's levels shorten the timer (30 s at level 0 to 15 s at 5), so the Garage's Engine means something in a run too; (c) Leave extraction as it is

### B5. Death costs time, not much else
- **What happens:** A death loses the run's meat, parts and blueprint, 10% + 5% a level of its materials (75% cap), and the smoker's load comes out at ×0.6. With the farm (100 cuts every 5 min), the counter and the hands running, the lab bot died 10 to 25 times in 300 runs and barely noticed. The v0.9.15 audit (B13) left this alone pending the farm change; the farm now follows the pots.
- **Options:** (a) A death breaks a streak: each extraction in a row adds +5% to the run's meat and drops (to +50% at 10); a death resets it. Nothing is taken, something is lost **(rec)** — Rewards the careful player every run; the reckless one pays in what they didn't earn.; (b) A death costs a repair: the truck is out for a real-time minute per threat level the run reached (the hands keep working), unless you pay the Shoggoth's fee to tow it; (c) Leave death as it is

### B6. Elites, bosses, Infested and the Gauntlet
- **What happens:** Elites (×3 pools) from threat 2 drop keystones; bosses every 5 levels drop exotic material and Flux; Infested runs past 21 add a mutator a level (5 mutators); the Gauntlet is a weekly scored run from 20 with mutators. Four ladders, each with its own drop rule, and the Infested mutators are the one lever that makes two threat-25 runs differ.
- **Options:** (a) Bring the mutators forward as a choice: from threat 10 the Map offers one optional mutator a run (Armored Season, Swarm, Heat Wave…) for +25% drops and meat; the Infested rule past 21 stays as the forced version **(rec)** — The game's only run-to-run variety becomes something the player picks, early, with a reason.; (b) Merge the ladders: elites drop everything in proportion (keystones, material, Flux), bosses are a bigger elite, Infested stays; (c) Leave them

### B7. Anything about the fight itself?
- **What happens:** Aiming, the cone, range, mutant types (five, each a cut), the truck roof, the pig's armor and HP, the run's length.
- Free text.

## Part C. The parts

A part is a slot (7) × a lane (3 a slot, 21) × a tier (T0 to T4) × a quality (Junk to Malevolent, main stat ×0.85 to ×1.5, 0 to 3 affixes from 14, strength ×0.6 to ×1.6) × a 30% behavior (9) × maybe a set (15 sets, 105 pieces, 2/3/4-piece bonuses, a random lane each) or a keystone (7) or an exotic (49, three ranks folded to one in v0.9.9) × a temper (+1 to +10, ×1.155 at +10) × a mutation (Refine, Mutagen). Sixty Showroom ads name a tested build each. The stash passes 500 parts in a career; the bug hunt's reached 2,044 with the filter off.

The lab's verdict is above: a build is worth half a level. What decides the climb is tier (threat-gated) and time. Each item below is one layer; the recommendation says whether it earns its place, and what it would take to.

### C1. Tier and quality are two ladders that say the same thing
- **What happens:** Tier (T0 to T4) is gated by best threat and sets the main stat's baseline; quality (×0.85 to ×1.5) is a roll on top with its own names, colours and affix counts. A T3 Malevolent beats a T4 Scavenged, so every tier opening starts a hunt for quality again (the lab's 'growing new parts' finding: careers kept T2/T3 slots for hours). Two ladders, one axis.
- **Options:** (a) Fold quality into tier: a part's tier is its power (T1 to T4 with half-steps, 'T3+'), its affix count is rolled separately (0 to 3) and names the rarity (Scavenged / Tuned / Mutated / Malevolent); a Malevolent T3 never beats a plain T4 on main stat, it beats it on affixes **(rec)** — One ladder for power, one for affixes; the colour and the name keep meaning.; (b) Drop tier: parts have a quality and a threat they dropped at; main stat scales with that threat (continuous), affixes with quality; (c) Leave both ladders

### C2. Fourteen affixes, four that matter
- **What happens:** Affix lines are +5% to +45% (Tuned), ×1.6 at Malevolent, three a part, 21 on a kit. The lab's power estimate ranks Potent, Pressurized, Sticky and Recycling far ahead; the conditional ones (Point-Blank, Far-Reaching, Searing, Headhunting) each sit under a +100% cap and rarely bind; Ionized / Molten / Greasy are the fuel table again. Re-rolls cost favor (500 a T4 affix).
- **Options:** (a) Cut to eight: Potent, Pressurized, Sticky, Recycling, Cooled, Bulging, Catalytic (reactions) and one conditional (Searing); each roll ×1.5 what it is now so three affixes are a visible third of a part's worth **(rec)** — Fewer, bigger lines read on the sheet and move the hold lab.; (b) Keep fourteen; add affix tiers (I to III) rolled by quality so a Malevolent part's lines are visibly bigger, not 1.6× the same text; (c) Leave the affixes

### C3. Behaviors and mutations are the same layer twice
- **What happens:** A behavior is a 30% roll of one of nine rare mechanics (Toxic, Volatile, Spreading…); a mutation (Refine > MUTATE, Mutagen) is the same nine, applied by hand. Orders ask for 'a part of the build with Volatile'. Both exist so a build can have a mechanic the lanes don't give.
- **Options:** (a) One layer: a part has one behavior slot, empty on drop (Mutated and Malevolent parts roll one 30% as now), and MUTATE fills or changes it; the word 'mutation' goes and the Refine page says BEHAVIOR **(rec)** — Same content, one name, one place.; (b) Leave both

### C4. Sets roll a random lane, so a build's set and lanes fight
- **What happens:** Every ad wants 4 set pieces and 7 lanes; set pieces roll a random lane of their slot (decision 8, v0.7), so a Bandolier chassis arrives as a Rack when the ad wants a Carousel, and a set piece keeps the tier it dropped at. The order plan counts both as done while the worn kit matches neither; the fix is a re-forge (Refine) or the 8-Ball's CRAFT switch, which is off by default. The bug hunt saw one order wait 300 runs on this.
- **Options:** (a) A set piece's lane is fixed per piece (the lab designed each ad around one), and set pieces are crafted at your top tier like lane parts; re-forging stays for lane parts **(rec)** — Removes the one roll that makes an order unmatchable by luck; the ads then describe a build you can actually assemble.; (b) Keep the roll; CRAFT FOR THE ORDERS on by default and the order's plan shows the re-forge as a step; (c) Leave it

### C5. Fifteen sets, five styles
- **What happens:** The 15 sets map onto 5 styles (Brawler, Miser, Furnace, Juggler, Lancer) three each; the hold lab has them within 0.8 of each other (22.1 to 22.9). Each set is 7 pieces at 4 tiers (105 pieces, 420 items). A player meets a set through an ad, not by choosing.
- **Options:** (a) Ten sets (two a style): retire the five the lab ranks lowest, merge their bonuses' best lines into the survivors, and make a 4-piece bonus worth a full level in the hold lab **(rec)**; (b) Five sets, one a style, each the best of its three; bigger bonuses; (c) Leave fifteen

### C6. Exotics: 49 parts, one path each
- **What happens:** An exotic needs the faction at level 4, 360 favor for its blueprint, ◆24,000, 40 Blueprint Shards and 24 of a material that drops from threat 10 at one map (more from bosses). The 'one of every exotic' goal exists (v0.9.18). The bug hunt's careers reached 9 to 12 of 49 in 300 to 400 runs; the Shards were the bottleneck until the hunt scrapped set pieces.
- **Options:** (a) Drop the Shard cost from exotics (Shards stay for set blueprints and targeted picks) and halve the material to 12, so an exotic is favor + cash + a trip; keep 49 **(rec)** — Shards are a scrap-economy currency; an exotic is a faction's gift. Tying them made both stall.; (b) Cut to 21 (one a lane) and make each a build-defining piece worth a level; (c) Leave them

### C7. Tempering is a ◆5.9M sink on one thread
- **What happens:** +1 to +10 on a Malevolent T4 part (×1.155 at +10), costing Sprinkles, materials, Shards, Mutagen and from +6 Flux. Flux comes from contracts and (v0.9.18) bosses. The careers earned 2 to 17 Flux; a +10 kit needs 105. The 8-Ball's TEMPER WORN PARTS switch spends into it.
- **Options:** (a) Flux out of tempering (Flux stays for the Gauntlet's board and a future sink); tempering to +10 costs Sprinkles and Mutagen that climb ×1.5 a level, so the late game's money has a place to go without a second currency **(rec)**; (b) Temper caps at +5 (no Flux); the ×1.155 gain moves to +5; (c) Leave it

### C8. Keystones: seven rule-breakers, three builds
- **What happens:** Seven T4 parts that break a rule (Blood Line keeps firing on empty; Backdraft a 360° ring; Flashpoint lands a burn at once; Gatling fires every tank). They drop from elites at a minimum threat; the Eldritch cat brings unowned ones. The hold lab has keystone builds within 0.6 of the rest. They are the game's most interesting parts and the lab says they're worth nothing.
- **Options:** (a) Make each keystone worth a level and a half in the hold lab (the lab can tune each one's numbers to that) and cost something to wear (Blood Line's HP, Afterburner's lockout already do); keep seven **(rec)**; (b) Add seven more (one a slot a second time) at the same strength; (c) Leave them

### C9. What a part is worth should be one number
- **What happens:** The sheet shows power, DPS, hold time, range and a line per stat; the Loadout tab's EQUIP BEST and the 8-Ball use kit_power, an estimate the lab calibrated to about 90% of the ideal. A player comparing two parts reads two columns of lines.
- **Options:** (a) Every part row shows its contribution to kit power as one signed number ('+6.2' / '−1.8' against the worn part), the lines in the tooltip **(rec)** — The number the hands already use, shown to the player.; (b) Leave the lines

### C10. Anything about parts?
- **What happens:** Lanes, the loot filter, locks, the stash, scrapping, crafting at the Workbench, the Showroom's sixty ads.
- Free text.

## Part D. The meat

Raw meat (5 cuts, ◆0.6 to ◆5.4 base, +45% a threat level) comes from runs, the farm (100 cuts every 5 minutes, threat-0 value, capped by the pots) and the crew. It spoils 10% an hour (the Freezer halves that). A sauce (a recipe + 2 to 3 ingredients + three taste dials to 5; 60 portions in 3 minutes a pot) stops the clock and sets a taste; the smoker cooks it (90 s a load in a run, half speed between); the counter sells a cut every 0.4 s to the parked faction at value × sauce × fit (×0.6 to ×1.5) × favourite (×1.25) × (1 − fatigue, to 30%); fads every 4 hours; a glut discount when more waits than 10 minutes sells. Energy Sprinkles buy buildings (18, levels to 10, two bands), stills (7, levels, attachments), parts, blueprints, exotics, tempers, contracts, the Shoggoth's fee.

The careers: ◆100K to ◆140K an hour late, ◆14.2M of sinks, the chef brewing and parking, the Overseer buying. The player's own decisions in this economy, once the chef is hired, are which faction to sell to and what to let the Overseer buy.

### D1. Taste is three dials, a fit curve, fatigue and fads; the chef does all of it
- **What happens:** The Market's fit (straight-line distance across three tastes, ×1.5 at 0 to ×0.6 at 6), fatigue (1% a cut, 30% cap, 20% an hour off), fads (±2 for 12 hours) and favourite cuts (×1.25) are the sauce game. Once the chef is hired (free to hire; he takes a cut of meat sales) he reads all of it and the player never touches a dial again. Before him the Kitchen is the game's densest screen.
- **Options:** (a) Simplify the market to what a player can read: fit becomes three bands (RIGHT ×1.4 / NEAR ×1.0 / WRONG ×0.7) shown on the Map as a faction's wanted taste; fatigue and fads go; favourite cuts stay. The chef still brews, but the player can beat him by hand **(rec)** — A market a player can play by hand; the chef remains a convenience, not a requirement.; (b) Keep the market; the chef is hired from the first minute (a starting cat), the Kitchen's dials become his settings; (c) Leave the market as it is

### D2. Two currencies for buildings, and eighteen buildings
- **What happens:** Buildings cost Sprinkles plus a material (the vats make materials, the Shed caps them); 18 buildings with up to 10 levels in two bands, plus 7 stills with levels, tank levels and 4 attachment kinds. The Overseer buys cheapest-first within the reserve; the careers show it buying the counter's dead levels (fixed) and still levels the player wouldn't. The audit's B5/B6 trimmed two; the structure stands.
- **Options:** (a) Twelve buildings: fold the three taste buildings and Flavor Overdrive into the Sauce Kitchen's levels, the three vats into one Salvage Yard (yields all three materials, the Shed its cap), the Freezer into the Pantry; cut the second band's top to level 6 and reprice. Stills keep their levels; attachments go to two kinds (regen, tuning) **(rec)** — Fewer rows for the Overseer to walk and the player to read; the same Sprinkles go to what's left.; (b) Keep eighteen; remove the second band (levels past 5 at ×3 cost) and let the Emporium be the late sink; (c) Leave the buildings

### D3. The counter sells in real time; the player waits
- **What happens:** A cut every 0.4 s (9,000 an hour) is above what the pots sauce (1,700 an hour a pot), so meat never waits long, and the glut rule has nothing to do. Yet the player's cash arrives over the minutes after a run, not at the run's end, and the bug hunt's economy stalled because 4 hub-minutes sold a third of a run's haul.
- **Options:** (a) Sauced-and-smoked meat sells the moment it's smoked (the counter's speed goes; price, fit and the parked faction stay); raw meat still waits for sauce. Between-runs income becomes a number on the result screen, not a drip **(rec)** — The drip was a pacing device from before the chef and the smoker-between-runs; it now hides the run's payoff.; (b) Keep the drip at ×4 (a cut every 0.1 s); (c) Leave the counter

### D4. Five currencies and three materials
- **What happens:** Energy Sprinkles, Blueprint Shards, Mutagen, Flux, favor (per faction), Harry Berries; Scrap, Bits, Chemicals; plus exotic materials (one a fuel). Each has a source, a sink and a cap, and three (Shards, Mutagen, Flux) exist to gate one system each (blueprints and picks; mutations; tempers).
- **Options:** (a) Three currencies: Sprinkles, favor and Berries. Shards fold into favor (set blueprints cost favor, picks cost favor), Mutagen into materials (MUTATE costs Chemicals), Flux into the Gauntlet board only (C7). Exotic materials stay (they're the trip) **(rec)** — Every remaining number is something the player earns on purpose.; (b) Keep Shards (the scrap economy's reward); fold Mutagen and Flux; (c) Leave them

### D5. Anything about the economy?
- **What happens:** Prices, the reserve, the Overseer's choices, feasts, contracts, the farm, the Shoggoth's fee, what you'd spend late money on.
- Free text.

## Part E. The climb

Threat opens tiers (6 / 12 / 16), maps (reputation levels at 20 / 60 / 150 / 400 points, threat, the Engine), the Showroom (6), the 8-Ball (hire any time), exotics (level 4), the Gauntlet (20), a New Truck (20). Sixteen maps in four themes with 15 factions; a faction's turf earns its reputation and favor with every kill. The careers reach 15 in 1 to 3 hours, 20 in 3 to 5, 24 in 4 to 9; the full Emporium is ~15% faster.

### E1. Sixteen maps that play the same
- **What happens:** Each destination has its own growth rates for health, armor and shields, a faction, a cut mix, a fuel blueprint and a set that drops most there; the fight is the same waves on a different backdrop. The reasons to go somewhere are reputation, a blueprint, a set and a material: errands, which the 8-Ball runs.
- **Options:** (a) Give each theme one rule of its own in the run: the Rust maps' mutants carry armor plates that fall off (a target), the Glow maps' pools leave radiation that heats the gun, the Sewer maps flood lanes that funnel waves, the Outskirts' waves come from two sides; four rules, sixteen maps **(rec)** — A map becomes a place to fight differently, not only a place to fetch from.; (b) Eight maps (two a theme), the errands redistributed; (c) Leave the maps

### E2. Reputation is a bar that fills by killing on a turf
- **What happens:** Every kill on a faction's turf earns it 0.03 reputation (and favor); levels at 20 / 60 / 150 / 400 give recipes, set blueprints, maps and exotics. There is nothing to lose and nothing to choose; 'every open faction to level 3' is a goal the 8-Ball grinds. Favor is the same number spent.
- **Options:** (a) Factions in pairs that rival: killing on one turf costs the rival a little (0.01), so a career leans into a side of each theme; a faction at level 4 offers its rival's exotics at double favor **(rec)** — A choice in the climb where there was a grind.; (b) Leave reputation as it is

### E3. The climb's shape: four tier gates and then the Emporium
- **What happens:** T2 at 6, T3 at 12, T4 at 16; past 16 the only ladders are quality, temper, exotics and the New Truck's Berries. Every career's power curve bends at 16 and flattens; the careers' last 8 levels take as long as the first 16.
- **Options:** (a) A T5 at threat 24 (the same ×1.3 step the tiers take, gold-red), crafted only (never dropped), each T5 part a set piece or a lane part at the Workbench's top; the first new rung since v0.5 **(rec)** — Extends the ladder the game is built on instead of adding a new one.; (b) Leave the tiers; the Emporium is the late game

### E4. Anything about the climb?
- **What happens:** Map unlocks, the Engine, the Gauntlet, what a session should end with.
- Free text.

## Part F. The cats and the reset

Cats come from the counter (a queue, a High-Five Machine) in 10 coats, each a resource (Shards, Mutagen, a keystone, material); the crew (up to three) goes on trips of 15 minutes to 8 hours with its own kit and a list of goals; the Catnip Plant brings cats to the counter faster; a cat wears parts and a tank. The New Truck (threat 20) pays Berries for the Emporium's 20 lines and 6 one-offs.

### F1. A cat is a second kit to dress
- **What happens:** Each crew cat wears 7 parts and a tank, can take an order, has a list, a safe threat per map and a trip length. The Crew tab is a second Loadout tab; EQUIP BEST and BEST FREE PARTS exist for it. The careers show the crew hauling 10 to 20% of materials and reputation.
- **Options:** (a) Cats don't wear parts: a cat's trip strength is its coat and a CREW level bought at the counter (a fixed 'cat power' per level, tuned to today's average kit), its trips bring what they bring, and its list stays; the Crew tab becomes the list and the trips. Parts a cat wears today go back to the stash **(rec)** — Removes the second Loadout tab and the order-for-a-cat machinery; what the crew does in the careers barely depends on its kit.; (b) Cats wear a single CREW KIT you set once (7 parts, shared), not one each; (c) Leave the crew's kits

### F2. The High Five is a slot machine with ten coats
- **What happens:** A cat in the queue pays one of: Shards, Mutagen, a rare ingredient, a keystone (Eldritch), exotic material, cash, a hire. The Machine (a building) pulls it for you and stops at coats you name. It's the game's only random reward moment outside drops.
- **Options:** (a) Keep it; add a visible queue of the next three coats (so a Tuxedo coming up is something to wait for) and let the Machine's coat picks be the only setting **(rec)**; (b) Fold the coats into three (resource, part, cat) and drop the Machine; (c) Leave it

### F3. The New Truck pays once, late
- **What happens:** Berries: 1 a level past 10 at your best map, 1 per 2 levels elsewhere, the Gauntlet's levels past 20; a 26 / 18 / 14 career pays 22; the whole Emporium is 824 (about twenty careers at 40). A first New Truck is 3 to 5 hours in; the lab's full shop is ~15% faster to 20.
- **Options:** (a) Offer the first New Truck at threat 15 with a smaller purse (levels past 5), so the first reset is a 1.5 to 3 hour decision and the shop's first lines are tried sooner; keep 20 for full pay **(rec)** — Incrementals' first reset lands in the first session or the player never sees the loop.; (b) Leave it at 20

### F4. Anything about the cats or the reset?
- Free text.

## Part G. The hands, after the hunt

Three things the bug hunt found and v0.9.23 fixed (orders work their still and exotic as goals, saving holds still, an exotic short of Shards farms them), and four it found and left for this survey.

### G1. A gear goal pauses after two part-less runs
- **What happens:** Two extracted runs that don't bring a wanted part pause the order 4, 8 then 16 minutes; a T4 lane part at a given slot drops rarely, so the hunt's orders cycled paused / resumed forty times. The rule exists so a stuck goal yields to the next.
- **Options:** (a) Orders don't pause on part luck: with two or more goals the 8-Ball rotates every run (round-robin) and the pause rule applies only to non-gear goals (reputation, favor, materials); with one goal it just keeps farming **(rec)**; (b) Keep the pause; the 8-Ball's PICKS (targeted loot) count as progress for the slot they're for, so a run with a pick never counts as 'didn't move it'; (c) Leave the pause rule

### G2. Three switches a new player never finds
- **What happens:** CRAFT FOR THE ORDERS (off), SCRAP WHAT NO ORDER WANTS (off), the loot filter's default (keeps upgrades, sets, Malevolent, keystones, exotics since v0.9.16). With the first two off the hunt's orders never finished and the stash reached 2,044; on, they finished and the stash held at 60.
- **Options:** (a) CRAFT and SCRAP WHAT NO ORDER WANTS on by default when the 8-Ball is hired (within the reserve, as now); the AUTOMATION tab's first line says what's on **(rec)**; (b) Off by default; the first order placed asks once (a toast with two buttons); (c) Leave them off

### G3. THE HANDS KEEP is a share of a moving number
- **What happens:** A reserve of 25% of today's cash: it rises as you earn and falls as the hands spend, so every hand's budget is a fraction of a fraction. v0.9.23's saving targets work around it. A fixed floor is what players set in every other incremental.
- **Options:** (a) THE HANDS KEEP becomes a Sprinkle amount (◆1K, 5K, 25K, 100K, 500K; default ◆5K), the hands spend down to it **(rec)**; (b) Leave it as a share

### G4. Fourteen goal kinds
- **What happens:** gear, reputation, favor, open a map, a still, materials, exotic materials, Shards, an exotic, one of every exotic, a blueprint, contracts, a best threat, Sprinkles. Most are reached as steps of another (an order plans its still, exotic, reputation, favor and materials itself since v0.9.23).
- **Options:** (a) Six you can add: an order, a reputation level, a map, a best threat, one of every exotic, Sprinkles; the rest stay as steps the planner takes (the list shows them under the goal they serve) **(rec)**; (b) Leave fourteen

### G5. Anything about the hands?
- Free text.

## Part H. Order of work

If most of this is a yes, it's four or five builds, each with its lab check. The itemization build is the big one and should go first, because the fight and economy changes are tuned against the kit.

### H1. Order
- **Options:** (a) v0.9.24 the parts (C, with the hold lab retuned to 2 to 3 levels a build); v0.9.25 the fight (B); v0.9.26 the meat and the currencies (D); v0.9.27 the climb, the cats and the reset (E, F); the hands' items (G) spread across them **(rec)**; (b) The fight first (B), then the parts, then the rest; (c) G first (small, safe), then the rest in the recommended order; (d) Pick the three items that matter most to you and do only those

### H2. Anything else?
- **What happens:** What you'd cut outright, what must never change, what you wish the game did that isn't here.
- Free text.

## Answer sheet

A1 __
B1 __ B2 __ B3 __ B4 __ B5 __ B6 __
C1 __ C2 __ C3 __ C4 __ C5 __ C6 __ C7 __ C8 __ C9 __
D1 __ D2 __ D3 __ D4 __
E1 __ E2 __ E3 __
F1 __ F2 __ F3 __
G1 __ G2 __ G3 __ G4 __
H1 __

*Answers: in the survey artifact (database doc survey/mechanics1); to be appended here once given.*

## Answers (8 November 2026)

Every item took the recommendation except B5. A1 both (fewer layers, each worth more). A2 (what streamlining means): similar systems grouped together (menus for anything automated belong together); blocks of useless items made impactful; actions that facilitate actions, so there are always choices about how to progress next; mechanics understandable, convoluted interactions resolved. B1 heat as a choice; B2 readable waves and swaps that matter; B3 the start gap to 3 with a warm-up wave; B4 hot extraction; **B5 leave death as it is** (note: extraction is a key feature and keeping only what you extract stays; open to changing its nature or making death more likely; ideas welcome); B6 mutators as a choice from threat 10. C1 fold quality into tier; C2 eight affixes; C3 one behavior layer; C4 set lanes fixed per piece; C5 ten sets; C6 exotics without Shards, half the material; C7 Flux out of tempering; C8 keystones worth a level and a half; C9 a part score. D1 the simple market; D2 twelve buildings; D3 meat banks when smoked; D4 three currencies. E1 a rule per theme; E2 rival factions; E3 a T5 at threat 24. F1 cats bare (note: cats should have perks that differentiate them, some build-craft of their own); F2 keep the High Five with a visible queue; F3 the first New Truck at 15. G1 orders rotate instead of pausing; G2 CRAFT and SCRAP on by default; G3 THE HANDS KEEP as an amount; G4 six goal kinds. H1 parts first (v0.9.24), the fight (v0.9.25), the meat and currencies (v0.9.26), the climb, cats and reset (v0.9.27), G spread across. H2 (the goal): a fun chase to decide on interesting builds that play mechanically differently from each other but can all perform in the hardest content; meaningful but limited control over progression to reach a desired build, then, once bored with it, the ability to farm a different build and climb to the top with that one.

## What shipped (9 November 2026)

Every item above that took a recommendation is in a build; the READMEs (`claude/godot-build-v0.9.2N-readme.md`) have the details and the tests.

- **v0.9.24 (the parts):** C1 tier with a half-step, C2 eight affixes, C3 one behavior layer, C4 set lanes fixed per piece, C5 ten sets, C6 exotics without Shards, C7 Flux out of tempering, C8 keystones retuned, C9 a part score; G1–G4 (orders rotate, CRAFT and SCRAP on from the hire, THE HANDS KEEP an amount, six goal kinds). The lab held the builds at 25.3 ± 1.3.
- **v0.9.25 (the fight):** B1 heat as a choice (the redline), B2 readable waves and the wrong fuel at ×0.25, B3 the start gap to 3 with a warm-up wave, B4 hot extraction (the horn, or a quiet exit), B6 a mutator offered from threat 10. B5 left as it was, with four death ideas in the README for later.
- **v0.9.26 (the meat):** D1 three fit bands and no fatigue or fads, D3 meat banks when smoked, D4 three currencies (Shards, Mutagen and Flux folded into favor and Chemicals).
- **v0.9.27 (the yard):** D2 eleven buildings (the Freezer into the Pantry, the taste buildings and Flavor Overdrive into the Kitchen, the three vats into one Salvage Yard), the second band six levels and without Shards (which v0.9.26 had left unbuyable).
- **v0.9.28 (the climb):** E1 a rule a theme (Plates, Radiation, Flood, Two fronts; the lab has them moving a hold by under half a level), E2 rival factions in pairs, E3 a crafted-only T5 at threat 24.
- **v0.9.29 (the cats and the reset):** F1 cats without kits: a Crew Training building, the coat's knack and a hire-time trait (eight) make a cat; orders are yours alone. F2 the counter shows the next three coats; the High-Five Machine's stops are its one setting. F3 the first New Truck from best threat 15 with a smaller purse, full pay from 20.

Open: B5's nature of death (the ideas are in the v0.9.25 README); the Showroom's ads still describe T4 builds (a T5 ad set would need its own lab round); the crew traits and Crew Training numbers are first guesses (hold 4 + 2 a level) and haven't had a lab of their own.
