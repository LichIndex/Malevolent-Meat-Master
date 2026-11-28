"""The archetype rubric, draft 1: how damage scales, the candidate archetypes, and today's pieces tagged against them.
One source for the sheet (xlsx.py) and the survey (sections.py)."""
import json

C = json.load(open('/tmp/combo/content.json'))
K = json.load(open('/tmp/combo/combo.json'))

# ------------------------------------------------------------------ the sum
SUM = "Damage = fire leaving the gun  x  how hard a stack hits  x  how long it burns  x  mutants it reaches  x  what the mutant takes  x  the bite on its shield, armor or health  x  how long it stays in the fire.  Plus what two fuels do together, and damage sized by the mutant itself."

# id: (group, name, plain words, how the game adds it up today, limit, what makes it grow during a run, archetype that would own it)
LEVERS = {
 "flow":   ("1. Fire leaving the gun", "Flow", "Units a second. One unit puts one stack on every mutant in the cone.", "Line flow x (1 + flow bonuses) x pump pressure x the lane.", "Flow bonuses stop at +150%.", "Flat. Spool-Up grows with held fire.", "Stacker"),
 "extra":  ("1. Fire leaving the gun", "Extra stacks", "Stacks beyond one a unit: every 10th unit, a second fuel's stack, a timed drop.", "Each is its own event.", "None.", "Flat, or on a timer.", "Stacker"),
 "fuel_up": ("1. Fire leaving the gun", "Fuel to keep firing", "Tank size, regen, free units, fuel back on a kill.", "Capacity and regen are each one sum. Free units and refunds are their own.", "Capacity +300%, regen +300%.", "Flat.", "Keeps any engine running"),
 "heat_up": ("1. Fire leaving the gun", "Heat room to keep firing", "Cooling, heat cap, less heat a unit, volleys that make no heat.", "Cooling is one sum; so is heat cap. Heat cuts leave at least 30% of a fuel's heat.", "Cooling +150%, heat cap +100%.", "Flat.", "Keeps any engine running (a Furnace wants the opposite)"),
 "flat":   ("2. How hard a stack hits", "Stack damage", "The plain '+x% stack damage' on parts, stills, filters and set lines.", "One sum.", "Cut off at +350%.", "Flat.", "Nobody: it is filler for every build"),
 "plain":  ("2. How hard a stack hits", "Plain bonuses on every unit", "The Fan nozzle, the Flash igniter, a set's bonus for being worn.", "One sum, shared with the heat, waiting, fuel-holding and tank-level bonuses below. Everything in it thins everything else.", "No cap.", "Flat.", "Nobody"),
 "own":    ("2. How hard a stack hits", "A multiplier of its own", "Double Distill's x2, a five-piece effect's x2 on a roll, the flare-up.", "Each multiplies everything else.", "None.", "A roll a volley.", "Any build"),
 "heat":   ("2. How hard a stack hits", "Heat", "Damage for how hot the gun is.", "Fever Grip, Boiler Room 3 and Searing sit in the plain sum. Redline, Forge Blast and Heat Sink multiply. Blowoff needs half heat.", "A lockout at 100%.", "Grows with heat held.", "Furnace"),
 "wait":   ("2. How hard a stack hits", "Waiting", "Damage stored while you hold fire.", "Pent-Up and Primed sit in the plain sum. The Accumulator is flow. Steady Aim and Pulse are their own.", "Pent-Up's charge is spent over 30 units (90 with a boss): a quarter of a second on a finished gun.", "Grows with seconds not firing.", "Charger"),
 "kills":  ("2. How hard a stack hits", "Kills", "Damage for a kill streak, or for kills this run.", "Feeding Frenzy multiplies (up to +250%). Seasoned Oil and Fry Station multiply Fryer Oil.", "The streak drains after 6 s without a kill.", "Grows with kills.", "Frenzy"),
 "rhythm": ("2. How hard a stack hits", "Holding or changing fuel", "Fixated pays for staying on one fuel. Swap bonuses pay for changing. Mounts and swap time decide how fast you can.", "Fixated and swap bonuses sit in the plain sum.", "Fixated +160%.", "Grows with seconds on one fuel, or starts again on a swap.", "Stacker (hold); Reactor and Combo (change)"),
 "tank":   ("2. How hard a stack hits", "Tank level", "Dregs (the last quarter of a tank), Primed (the first units from a full one).", "Plain sum.", "None.", "By how full the tank is.", "Nobody"),
 "close":  ("2. How hard a stack hits", "Standing close", "More on the six nearest mutants, or within 220 to 280 px.", "The strongest close bonus wins. Flashpoint's, Battered and the five-piece effects multiply on top.", "None.", "Where you stand.", "The close stance"),
 "far":    ("2. How hard a stack hits", "Standing far", "More beyond 300 to 450 px, or at the far end of the flame.", "They add together, then multiply.", "Each far line +100%.", "Where you stand.", "Hunter"),
 "elite":  ("2. How hard a stack hits", "Elites and bosses", "More on the big ones.", "Meltdown and Prime Cut multiply. Deadeye adds stacks. Marked multiplies after everything.", "None.", "What you aim at.", "Hunter"),
 "instant": ("3. How long it burns", "All at once", "The whole burn lands the instant it is applied (Flashpoint), or what is left lands at once (Flashover, Fireball).", "Flashpoint: x1.4 of the burn's total, x2.8 more up close. It skips the per-mutant burn bonuses.", "Nothing lingers.", "Flat.", "Flash"),
 "burn":   ("3. How long it burns", "Burn duration", "How many seconds a stack lasts.", "One sum. Smoulder multiplies the igniter's own. Half-Life is x4 on top. Hellmouth 4: nothing expires in the cone.", "Cut off at +200%.", "Flat.", "Slow Burn; Stacker"),
 "age":    ("3. How long it burns", "Aging", "Rad Syrup's stacks hit harder the older they are.", "By each stack's age. Meltdown 2 and Half-Life speed it. Fallout lends it to another fuel.", "An age cap.", "Grows with time on the mutant.", "Slow Burn"),
 "reach":  ("4. Mutants it reaches", "Cone and reach", "The width and length of the flame.", "Cone and range are each one sum.", "Cone 150 degrees, range x2.", "Flat.", "Any build"),
 "travel": ("4. Mutants it reaches", "Fire that travels", "Stacks that pass between living mutants.", "Each rule on its own. Most pass only to mutants carrying fewer, so a second one has little left to do.", "None.", "Grows with how thick the crowd is.", "Spreader"),
 "death":  ("4. Mutants it reaches", "What a death sets off", "Splashes, blasts, clouds, burns that jump when a mutant dies.", "Each on its own.", "A blast's own kills don't blast.", "Grows with kills nearby.", "Detonator"),
 "ground": ("4. Mutants it reaches", "Fire on the ground", "Patches at the end of the flame, clouds, fields around the pig.", "Each on its own.", "None.", "Grows with time mutants stand in it.", "Trapper"),
 "perstack": ("5. What the mutant takes", "For the stacks on it", "More damage the more stacks a mutant carries.", "Stoker, Critical Mass, Dose and Never Dries share the per-mutant sum. Battered and Heaped Plate multiply.", "Each has its own cap.", "Grows with stack count.", "Stacker"),
 "mark":   ("5. What the mutant takes", "A state left on it", "Crispy, smelted, cracked open, sick, overloaded, slick, marked; a reaction's Breach, Hot oil, Fallout or Tar.", "Most share one per-mutant sum, so two of them thin each other. Marked and Cracked Open multiply after.", "Timers.", "Grows with time on target, or comes from an event.", "Combo"),
 "control_pay": ("5. What the mutant takes", "For being slowed, stunned or frozen", "Opportunist, Cold Snap, the Freezer's shatter.", "Opportunist sits in the per-mutant sum. Cold Snap multiplies. Shatter is its own.", "None.", "By how much of the field is held.", "Warden"),
 "outside": ("5. What the mutant takes", "Outside the cone", "More from stacks on mutants you are no longer aiming at.", "Per-mutant sum.", "None.", "Flat.", "Slow Burn"),
 "bite":   ("6. The bite on shield, armor, health", "The fuel's bite", "Each fuel has three multipliers. '+x% vs shields and armor' and bite floors raise them.", "The +x% lines add. Floors: the strongest wins. Can Opener: the best bite x1.3 on everything.", "None.", "Flat. It depends on the place.", "Breaker; the choice of fuel"),
 "shell":  ("6. The bite on shield, armor, health", "A shell breaking", "What happens the moment a shield or armor breaks.", "Each its own event.", "None.", "Grows with how many shelled mutants there are.", "Breaker"),
 "control": ("7. How long it stays in the fire", "Slow, stun, freeze", "Every second a mutant takes to reach the truck is another second of burn, and a bite that did not happen.", "Slows: the strongest wins, up to 80%. Stuns: the longest wins. A boss takes half.", "80% slow.", "Flat.", "Warden"),
 "react":  ("8. Two fuels", "Reactions", "A second fuel landing on a burning mutant sets off the first fuel's reaction. Seven reactions and four named pairs.", "Reaction power is one sum (Catalytic, Reaction Chamber). Each reaction waits 0.5 s on a mutant.", "The wait.", "Grows with how often the fuel on a mutant changes.", "Reactor"),
 "share":  ("9. Sized by the mutant", "A share of its health or shell", "Culling, Crispy and the Freezer kill under a threshold. Volatile, shatter, the Nutcracker burst and Thermal shock deal a share of the mutant.", "Not scaled by stack damage.", "Thresholds of 15 to 30%.", "Grows by itself as mutants get tougher.", "Detonator; Breaker"),
 "loot":   ("Not damage", "Loot", "More meat, materials, trophies.", "", "", "", "Not an engine"),
 "surv":   ("Not damage", "Survival", "Hearts, misses, a second life.", "", "", "", "Not an engine"),
}

# ------------------------------------------------------------------ the archetypes
# name: dict(by, family, line, engine, grows, runs, pays, play, good, bad, fuels, missing, near, old, rec)
ARCH = [
 dict(name="Stacker", by="You", family="Volume", line="Bury one mutant in stacks.",
      engine="The number of stacks on a mutant.", watch="The stack count on your target.",
      grows="Flow, extra stacks, burns long enough that stacks pile up instead of running out.",
      runs="Fuel and cooling to never let off the trigger.",
      pays="Bonuses for the stacks on it: Stoker, Battered, Critical Mass, Heaped Plate, Dose, Never Dries.",
      play="Hold the trigger on one target and stay on it.",
      good="Bosses, elites, anything slow and tough.", bad="Wide, fast crowds. It needs time on each mutant.",
      fuels="Rad Syrup, Napalm", missing="No keystone pays for stack count, and no set is a Stacker set: its four set lines sit in four different sets (Deep Fryer 4, Hellmouth 4, Meltdown 4, Potluck 5).",
      near="Slow Burn", old="Furnace, Lancer", rec="Keep"),
 dict(name="Slow Burn", by="Claude", family="Volume", line="Paint it and walk away.",
      engine="How long a stack lasts, and what it does after you stop aiming at it.", watch="How much of the field is lit.",
      grows="Burn duration, Rad Syrup's aging, burns that reset or extend.",
      runs="Very little: it fires in sweeps, so fuel and heat are easy.",
      pays="Bonuses outside the cone, aging, sickness that worsens with time.",
      play="Sweep the whole field, keep everything lit, never stay on one mutant.",
      good="Wide fields, long walks to the truck, low fuel.", bad="Fast rushers: it kills slowly. Burn duration is capped at +200% today and every finished kit already sits there.",
      fuels="Rad Syrup, Napalm", missing="Its engine is one capped sum. It needs payoffs that are not 'more duration'.",
      near="Stacker, Trapper", old="Miser", rec="Keep"),
 dict(name="Flash", by="Claude", family="Burst", line="Nothing lingers. All of it, now.",
      engine="The whole burn landing at once.", watch="Nothing: it is the twitch build.",
      grows="Stack damage and burn duration (a longer burn lands as a bigger hit).",
      runs="Fuel for short heavy bursts.",
      pays="Kills on the spot, and whatever a kill sets off.",
      play="Short bursts at whatever is closest.",
      good="Fast mutants and things about to bite.", bad="No fire left behind: nothing that needs burning mutants works (spreading, slows from burning, per-stack bonuses).",
      fuels="Hooch, Thermite", missing="Flashpoint alone builds it. No set, and one exotic (Glob Launcher) that leans its way.",
      near="Charger, Detonator", old="Brawler", rec="Keep"),
 dict(name="Charger", by="You", family="Burst", line="Wait, then let it all go.",
      engine="A charge that builds while you hold fire.", watch="The charge.",
      grows="Charge rate and cap (Pent-Up, Cold Start), stored pressure (Accumulator), a loaded first shot (Steady Aim, Pulse).",
      runs="Regen and cooling while idle, so the wait also refills the gun.",
      pays="One heavy burst; damage past a kill carried on.",
      play="Hold fire while they walk in. Release when the pack is in the cone.",
      good="Waves with gaps, a boss with an opening.", bad="Constant pressure with no pause. Today the charge is spent in 30 units, a quarter of a second, so the wait buys almost nothing.",
      fuels="Hooch, Ion Gel", missing="No set of its own (one line, in Glacier Works) and no keystone. The window needs to be seconds, not units. Primed measured +0.2 threat.",
      near="Flash", old="Miser", rec="Keep"),
 dict(name="Furnace", by="Claude", family="State", line="Ride the redline.",
      engine="The gun's heat.", watch="The heat gauge.",
      grows="Damage for heat (Fever Grip, Boiler Room, Redline, Forge Blast), a bigger heat cap.",
      runs="A way to shed heat without a lockout: Rocket Vent, Vent Cowl, Heat Sink, Backfire.",
      pays="Blowoff, Pressure Cooker, vents that burn what is near.",
      play="Hold the gun between 80% and full. Let go to vent, never lock out.",
      good="Long fights where the gun stays hot.", bad="A lockout. Anything that cools the gun or takes heat out of volleys works against it.",
      fuels="Hooch, Thermite, Fryer Oil", missing="Well supplied: 14 pieces, its own set and a keystone. But its damage lines share one sum (Fever Grip thins Boiler Room 3 to a quarter).",
      near="Stacker", old="Furnace", rec="Keep"),
 dict(name="Frenzy", by="Claude", family="State", line="Every kill makes the next one faster.",
      engine="A kill streak.", watch="The streak.",
      grows="Damage per kill (Feeding Frenzy, Seasoned Oil), fuel back on a kill.",
      runs="Enough small mutants to keep the streak alive.",
      pays="The streak itself; it feeds any kill effect.",
      play="Stay in the crowd and never stop killing. Pick the weakest first.",
      good="Swarms.", bad="A boss, a lull, a few tough elites: the streak drains.",
      fuels="Fryer Oil, Lard", missing="No set. One keystone and three exotics (two Fryer Oil, one Lard) carry it.",
      near="Detonator", old="Brawler", rec="Keep"),
 dict(name="Spreader", by="You", family="Crowd", line="Light one. The crowd does the rest.",
      engine="Fire moving from mutant to mutant while they live.", watch="How many are burning.",
      grows="How many stacks pass a second and how far (Potluck, Contagion, Glow), chains (Tesla 4, Chain Lightning).",
      runs="A crowd thick enough to pass it on.",
      pays="Everything burning at once; Heaped Plate on the ones carrying most.",
      play="Soak the thickest knot, then move to the next knot.",
      good="Dense crowds.", bad="A lone boss, elites far apart.",
      fuels="Napalm, Rad Syrup, Ion Gel", missing="No keystone. Most spread rules only pass to mutants carrying fewer, so two of them overlap.",
      near="Detonator", old="none", rec="Keep"),
 dict(name="Detonator", by="Claude", family="Crowd", line="Deaths set off deaths.",
      engine="What a kill does to the mutants around it.", watch="The chain.",
      grows="Blast size and reach (Grease Fire, Volatile, Fireball, Grease Bomb, Dirty Bomb), thresholds that kill early (Culling, Crispy).",
      runs="A first kill. Damage past a kill carried on (Overkill).",
      pays="Chains through a pack; blasts sized by the dead mutant's health, which grow with the threat.",
      play="Kill the weakest in a pack first and let the pack fall.",
      good="Packs of mixed sizes.", bad="A lone boss; the first kill of a tough pack.",
      fuels="Hooch, Lard, Rad Syrup", missing="No keystone. One set (Grease Fire); the rest are exotics and behaviors.",
      near="Spreader, Frenzy", old="Brawler", rec="Keep"),
 dict(name="Reactor", by="You", family="Two fuels", line="Two fuels, reactions without end.",
      engine="How often reactions go off, and how hard.", watch="The reactions.",
      grows="Reaction power (Catalytic, Reaction Chamber), shorter waits (Test Kitchen 3), fuel that changes more often (Gatling Drum, Still Hot, fast swaps).",
      runs="Two or three stills, mounts, fast swaps.",
      pays="The reactions themselves (Flashover, Burn-off, Thermal shock, Inferno); Test Kitchen's pop; Eureka.",
      play="Alternate fuels on a beat, or fire every tank at once.",
      good="Mixed places and crowds.", bad="Flow is split between tanks, so each fuel's stacks are thin. A Gatling Drum makes double heat.",
      fuels="Hooch, Napalm, Thermite with Ion Gel", missing="None of the 49 exotics and none of the 16 behaviors touch reactions.",
      near="Combo", old="Juggler", rec="Keep"),
 dict(name="Combo", by="You", family="Two fuels", line="One fuel opens them up. The other cashes in.",
      engine="A state one fuel leaves on a mutant that makes another fuel hit harder.", watch="The state on your target.",
      grows="How strong the state is, how long it lasts, how many fuels it helps.",
      runs="Two stills and a swap quick enough to land the second fuel while the state holds.",
      pays="The second fuel: Breach lets it at armor, Hot oil at health, Tenderise at any shell, Crispy and Smelter at everything.",
      play="Prime with one fuel, swap, finish with the other.",
      good="Bosses, armored and shielded places.", bad="Crowds that die or walk past before the second fuel lands.",
      fuels="Thermite then Hooch; Rad Syrup then Ion Gel; Fryer Oil then anything", missing="Only 4 of the 21 fuel pairs have a named pair. Your two examples half exist: Thermite's Breach only opens armor, and Rad Syrup's Fallout makes the next fuel's stacks grow with age rather than hit harder at once. No set or keystone is built on priming.",
      near="Reactor, Breaker", old="Juggler", rec="Keep"),
 dict(name="Breaker", by="Claude", family="Target", line="Crack the shell. The crack is the weapon.",
      engine="Shields and armor breaking.", watch="Shell bars.",
      grows="Bite on shells (Catalyst, Tesla 2, Nutcracker 2), what a break does (Nutcracker burst, EMP, Spray).",
      runs="Mutants with shells.",
      pays="A break stuns, wounds for good, or throws stacks: Cracked Open, Smelter, Overload, Door-Kicker, Tempered, Seam.",
      play="Aim at the shelled ones first.",
      good="Armor and shield places.", bad="Bare-health places: nothing to break, so the engine is off.",
      fuels="Thermite, Ion Gel", missing="It only works where there are shells. That is a real question for the survey.",
      near="Combo", old="Lancer", rec="Keep"),
 dict(name="Hunter", by="Claude", family="Target", line="One line of fire, one big target.",
      engine="Damage on elites and bosses, from range.", watch="The elite's bar.",
      grows="Elite and boss bonuses (Meltdown 2 and 3, Prime Cut, Deadeye, Marked), far bonuses, a long narrow flame.",
      runs="Distance, and something to keep the small ones off the truck.",
      pays="Marks, Long Shot, Sear.",
      play="Stand back with a narrow flame and track the biggest thing on the field.",
      good="Bosses and elite packs.", bad="Swarms: a narrow flame misses most of them.",
      fuels="Thermite, Ion Gel, Rad Syrup", missing="No keystone.",
      near="Stacker", old="Lancer", rec="Keep"),
 dict(name="Warden", by="Claude", family="Field", line="Nothing reaches the truck.",
      engine="Slow, stun and freeze: time in the fire.", watch="The front of the crowd.",
      grows="Stronger and wider slows, freezes, timed stuns.",
      runs="Fire on most of the field (slows come from burning).",
      pays="Opportunist, Cold Snap, the Freezer's shatter.",
      play="Keep the whole front slowed. Kill at leisure.",
      good="Fast mutants, long holds.", bad="Raw killing speed. A boss takes half. Slows don't add: the strongest wins, so a second slow is wasted.",
      fuels="Lard, Napalm, Ion Gel", missing="Control does not scale: one slow is as good as five. It needs payoffs that do.",
      near="Trapper", old="none", rec="Keep"),
 dict(name="Trapper", by="Claude", family="Field", line="Burn the ground they have to cross.",
      engine="Fire that stays where you put it.", watch="The path to the truck.",
      grows="Patch strength, size and life (Hot Plate), clouds (Toxic), fields around the pig (Static Field).",
      runs="Mutants that walk through it: they all come to the truck.",
      pays="Patches that join, slows on the patch, Sear at the far end.",
      play="Lay fire across the approach, then turn to what got through.",
      good="Crowds on a known path.", bad="Things already at the truck; a boss that walks through.",
      fuels="Napalm, Lard", missing="One set (Hot Plate) and a few loose pieces. No keystone.",
      near="Slow Burn, Warden", old="none", rec="Fold into Warden or Slow Burn, unless you like it"),
]
STANCE = [
 dict(name="Close stance (the old Brawler)", by="Claude", family="Where you stand", line="In their faces.",
      engine="Bonuses on what is close.", play="Stand in the crowd.",
      note="Close bonuses multiply with every engine above, so close reads as a choice any archetype can make, not an archetype. Survey A3 asks."),
 dict(name="Loot (Whole Hog, Last Call)", by="Today's sets", family="Not damage", line="Earn more from the run.",
      engine="None.", play="",
      note="Not a way to scale damage. Survey A4 asks where these lines should live."),
 dict(name="Survival (Oven Mitts)", by="Today's sets", family="Not damage", line="Take the hit.",
      engine="None.", play="",
      note="Not a way to scale damage. Survey A4 asks."),
]
ARCH_NAMES = [a["name"] for a in ARCH]

# ------------------------------------------------------------------ what a build is (draft rules)
RULES = [
 ("One engine", "A build names the one part of the damage sum it grows. That is its engine, and its archetype."),
 ("Every piece has a job", "Each piece does one of four things: it grows the engine, keeps the engine running, cashes the engine in, or multiplies from a different part of the sum."),
 ("No job done twice", "No two pieces land in the same sum, and no two where the game keeps only the stronger. The second one is wasted."),
 ("Nothing over a cap", "Stack damage (+350%), burn duration (+200%), regen (+300%) and capacity (+300%) are finished when they sit at the cap. A build takes no roll past it."),
 ("Nothing against the engine", "No piece cools a Furnace, shortens a Slow Burn, or ends the fire a Spreader needs."),
 ("One way to play", "Every piece asks the same thing of the trigger hand: hold, wait, swap, sweep, or stand close. A build can be said in one sentence."),
 ("A stated weakness", "Each archetype gives something up. A build that is good at everything is not an archetype."),
 ("The archetype comes first", "Items are written to fit an archetype. A piece that fits none is retooled or cut."),
]
ROLES = [
 ("Engine", "Makes the archetype's number bigger. Usually the set's main lines and the keystone."),
 ("Keeps it running", "Fuel, cooling, mounts, swap time, reach: whatever lets the engine stay on. Usually lanes, affixes and tuning."),
 ("Payoff", "Turns the engine's state into damage. Usually the five-piece effect, the exotic and behaviors."),
 ("Multiplier", "A bonus from another part of the sum that multiplies the engine without sharing its sum."),
 ("Filler", "Plain stack damage, burn, capacity, regen. Belongs on affixes and tuning only, and only up to the cap."),
]
TEST = [
 "Which archetype is it for? If the answer is 'any', it is filler.",
 "Which part of the damage sum does it move? One part.",
 "What is its job: engine, keeps it running, payoff, or multiplier?",
 "Does it share a sum, a cap or a 'strongest wins' with another piece of the same archetype? Then one of the two changes.",
 "Does it work against the archetype's engine? Then it belongs to another archetype.",
 "What does it ask the player to do? It should be what the rest of the archetype asks.",
 "Can you see it working on the screen?",
 "Verdict: fits, retool, move to another archetype, or cut.",
]

# ------------------------------------------------------------------ today's pieces
def T(levers, fit, also=(), role="Engine", note=""):
    return dict(levers=levers if isinstance(levers, list) else [levers], fit=fit, also=list(also), role=role, note=note)

ANY, NONE = "Any build", "No archetype"
SET_TAGS = {
 "bandolier": {2: T("rhythm", "Reactor", ["Combo"], "Keeps it running", "A third or fourth fuel"), 3: T("rhythm", "Combo", ["Reactor"], "Payoff"), 4: T("rhythm", "Reactor", ["Combo"], "Keeps it running"),
               5: T("own", ANY, [], "Multiplier", "No condition. Its no-heat perk works against a Furnace")},
 "boiler_room": {2: T(["heat_up", "flat"], "Furnace", [], "Keeps it running"), 3: T("heat", "Furnace", [], "Engine", "Shares a sum with Fever Grip"), 4: T("heat", "Furnace", [], "Payoff"), 5: T("heat", "Furnace", [], "Payoff")},
 "deep_fryer": {2: T(["loot", "flat"], "Loot", [], "Not damage", "A loot line and filler"), 3: T("close", "Close stance", [], "Multiplier", "Dead next to a Bloom nozzle or Feeding Frenzy"),
                4: T(["perstack", "close"], "Stacker", ["Close stance"], "Payoff"), 5: T("close", "Close stance", [], "Multiplier")},
 "freezer": {2: T("control", "Warden"), 3: T("control", "Warden"), 4: T(["share", "death"], "Warden", ["Detonator"], "Payoff"), 5: T("control_pay", "Warden", [], "Payoff")},
 "glacier": {2: T("heat_up", ANY, [], "Keeps it running", "Works against a Furnace"), 3: T("control", "Warden"), 4: T("wait", "Charger"), 5: T("own", ANY, [], "Multiplier", "No condition")},
 "grease": {2: T("flat", ANY, [], "Filler"), 3: T("death", "Detonator"), 4: T(["death", "flat"], "Detonator"), 5: T("close", "Close stance", [], "Multiplier")},
 "hellmouth": {2: T("flat", ANY, [], "Filler", "+220% of a +350% cap from one line"), 3: T(["burn", "flat"], "Slow Burn", ["Stacker"], "Filler"),
               4: T("burn", "Stacker", [], "Engine", "Stacks in the cone never run out: the count only climbs"), 5: T("heat", "Furnace", [], "Payoff")},
 "hot_plate": {2: T("ground", "Trapper"), 3: T(["ground", "control"], "Trapper", ["Warden"]), 4: T("ground", "Trapper"), 5: T("far", "Trapper", ["Hunter"], "Payoff")},
 "last_call": {2: T("loot", "Loot", [], "Not damage"), 3: T("heat_up", "Loot", [], "Not damage", "Only while the truck is starting"), 4: T("loot", "Loot", [], "Not damage"),
               5: T("own", ANY, [], "Multiplier", "Pays for 15 s after the threat rises")},
 "meltdown": {2: T(["age", "elite", "far"], "Hunter", ["Slow Burn"], "Filler", "Three small lines for three archetypes"), 3: T("elite", "Hunter"), 4: T("perstack", "Stacker", [], "Payoff"),
              5: T(["own", "reach"], ANY, ["Hunter"], "Multiplier", "No condition")},
 "moonshine_run": {2: T(["fuel_up", "rhythm"], "Reactor", ["Combo"], "Keeps it running"), 3: T(["rhythm", "flow"], "Reactor", ["Combo"], "Payoff"),
                   4: T(["react", "extra"], "Reactor", ["Combo"], "Engine", "Two fuels on every other unit: reactions without a swap"), 5: T("own", ANY, [], "Multiplier", "No condition")},
 "nutcracker": {2: T(["bite", "loot"], "Breaker", ["Loot"], "Keeps it running"), 3: T("shell", "Breaker"), 4: T("shell", "Breaker"), 5: T("shell", "Breaker", [], "Payoff")},
 "oven_mitts": {2: T("surv", "Survival", [], "Not damage"), 3: T("surv", "Survival", ["Stacker"], "Not damage", "Reads the stack count"), 4: T("surv", "Survival", [], "Not damage"), 5: T("close", "Close stance", [], "Multiplier")},
 "potluck": {2: T("travel", "Spreader"), 3: T("travel", "Spreader"), 4: T("travel", "Spreader"), 5: T("perstack", "Stacker", ["Spreader"], "Payoff")},
 "slow_cooker": {2: T(["burn", "fuel_up"], "Slow Burn", ["Charger"], "Keeps it running", "The idle regen is a Charger's line"), 3: T("outside", "Slow Burn", [], "Payoff"),
                 4: T(["extra", "outside", "flat"], "Slow Burn", ["Stacker"], "Payoff"), 5: T("own", ANY, [], "Multiplier", "No condition")},
 "tesla": {2: T("bite", "Breaker", [], "Keeps it running"), 3: T(["shell", "control"], "Breaker", ["Warden"], "Payoff", "Bug: it cuts longer stuns short"), 4: T("travel", "Spreader"),
           5: T(["own", "reach"], ANY, ["Hunter"], "Multiplier", "No condition")},
 "test_kitchen": {2: T("react", "Reactor", [], "Payoff"), 3: T("react", "Reactor"), 4: T("react", "Reactor"), 5: T("react", "Reactor", [], "Payoff")},
 "whole_hog": {2: T("loot", "Loot", [], "Not damage"), 3: T("loot", "Loot", [], "Not damage"), 4: T("loot", "Loot", [], "Not damage"), 5: T("elite", "Hunter", [], "Payoff")},
}
KEY_TAGS = {
 "can_opener": T("bite", ANY, ["Breaker"], "Multiplier", "Makes one fuel good against everything: it removes the choice of fuel rather than building an archetype"),
 "double_distill": T("own", ANY, [], "Multiplier", "x2 on everything, for fuel and heat"),
 "feeding_frenzy": T(["kills", "close"], "Frenzy", ["Close stance"]),
 "fever_grip": T("heat", "Furnace"),
 "flashpoint": T(["instant", "close"], "Flash", ["Close stance"]),
 "gatling_drum": T(["react", "extra"], "Reactor", ["Stacker"], "Engine", "Every tank at once: the fuel on a mutant changes every unit"),
 "reaction_chamber": T("react", "Reactor"),
}
EXO_TAGS = {
 "Fry Station": T("kills", "Frenzy", [], "Payoff", "Grows with raw cuts carried"), "Tenderise": T(["mark", "bite"], "Combo", ["Breaker"], "Engine", "Fryer Oil softens a shell for every fuel"),
 "Battered": T("mark", "Stacker", [], "Payoff", "Grows with seconds in the oil"), "Seasoned Oil": T("kills", "Frenzy"), "Fry Basket": T(["reach", "bite"], ANY, [], "Keeps it running"),
 "Crispy": T(["mark", "share", "fuel_up"], "Combo", ["Detonator"], "Engine", "A crispy mutant takes more from every fuel"), "Fried Stiff": T("control", "Warden"),
 "Kick": T(["extra", "control"], "Stacker", [], "Engine"), "Door-Kicker": T("shell", "Breaker", [], "Payoff"), "Flashbang": T(["death", "control"], "Detonator", ["Warden"], "Payoff"),
 "Rocket Line": T(["extra", "control"], "Stacker", ["Warden"], "Engine", "On a timer, whatever you do"), "Fireball": T(["death", "instant"], "Detonator"), "Redline": T("heat", "Furnace"),
 "Rocket Vent": T("heat", "Furnace", [], "Payoff", "Turns the overheat into a blast"),
 "Parallel Circuit": T("bite", "Combo", [], "Keeps it running", "Ion Gel lets the other fuel at shields"), "Overload": T(["shell", "mark", "control"], "Breaker", ["Combo"], "Payoff"),
 "EMP": T(["shell", "share"], "Breaker"), "Storm Line": T(["extra", "control"], "Warden", ["Stacker"], "Engine", "On a timer"), "Chain Lightning": T("travel", "Spreader"),
 "Pulse": T(["wait", "instant"], "Charger"), "Static Field": T(["ground", "control"], "Warden", ["Trapper"], "Engine", "On a timer"),
 "Greased Feed": T(["control", "extra"], "Warden", [], "Engine", "On a timer"), "Clarified": T("bite", ANY, [], "Keeps it running"), "Grease Bomb": T("death", "Detonator"),
 "Rendering": T(["bite", "fuel_up"], "Frenzy", [], "Keeps it running", "Fuel back on a kill"), "Slip": T("control", "Warden"),
 "Gusher": T(["flow", "heat_up", "bite"], "Stacker", [], "Engine", "No heat: it switches a Furnace off"), "Slick": T(["control", "mark"], "Warden", ["Combo"], "Engine"),
 "Ferment": T("bite", ANY, [], "Keeps it running"), "Seeps Through": T("bite", ANY, [], "Keeps it running"), "Plague": T("death", "Detonator", ["Spreader"]),
 "Never Dries": T(["burn", "perstack"], "Stacker"), "Contagion": T("travel", "Spreader"), "Glob Launcher": T(["instant", "ground"], "Flash", ["Trapper"], "Engine", "A lobbed splat twice a second"),
 "Tar Pit": T(["control", "perstack"], "Warden", ["Stacker"]),
 "Radiation Sickness": T(["mark", "control"], "Slow Burn", ["Warden"], "Payoff", "Worse the longer it lives"), "Hard Glow": T(["share", "control", "mark"], "Detonator", [], "Payoff", "Goes off at half health"),
 "Critical Mass": T(["perstack", "death"], "Stacker", [], "Payoff", "Goes off at 60 stacks"), "Half-Life": T(["burn", "age"], "Slow Burn"), "Dirty Bomb": T("death", "Detonator"),
 "Dose": T("perstack", "Stacker"), "Glow": T("travel", "Spreader"),
 "Heat Sink": T(["heat", "fuel_up"], "Furnace", [], "Keeps it running", "Holds the gun at half heat"), "Cracked Open": T(["shell", "mark", "control"], "Breaker", ["Combo"], "Payoff"),
 "Spray": T("shell", "Breaker"), "Smelter": T(["shell", "mark", "fuel_up"], "Breaker", ["Combo"], "Payoff"), "Lance": T(["far", "reach", "bite"], "Hunter"),
 "Forge Blast": T("heat", "Furnace"), "Tempered": T(["shell", "mark"], "Breaker", ["Combo"], "Payoff", "A break makes any fuel hit harder"),
}
BEH_TAGS = {
 "anvil": T("extra", "Stacker", [], "Payoff", "Dead without Fixated"), "backfire": T("heat", "Furnace", ["Charger"], "Payoff"), "chill": T("control", "Warden"),
 "cull": T("share", "Detonator", [], "Payoff"), "deadeye": T(["elite", "extra"], "Hunter", [], "Payoff"), "dregs": T("tank", NONE, [], "Multiplier", "A tank-level quirk no archetype asks for"),
 "fixated": T("rhythm", "Stacker", [], "Engine", "Pays for staying on one fuel"), "marked": T(["elite", "mark"], "Hunter", [], "Payoff"), "opportunist": T("control_pay", "Warden", [], "Payoff"),
 "overkill": T("death", "Detonator", ["Charger"], "Payoff"), "pent_up": T("wait", "Charger"), "primed": T(["wait", "tank"], "Charger", [], "Payoff", "Measured +0.2 threat"),
 "spread": T("death", "Spreader", ["Detonator"], "Engine", "Burns jump when the mutant dies"), "steady": T(["wait", "extra"], "Charger", [], "Payoff"),
 "toxic": T(["death", "ground"], "Detonator", ["Trapper"], "Payoff"), "volatile": T(["death", "share"], "Detonator"),
}
LANE_TAGS = {
 "Gusher": T("flow", "Stacker", [], "Keeps it running"), "Capillary": T(["flat", "heat_up"], ANY, [], "Filler", "Fewer, meaner stacks"), "Spool-Up Coil": T("flow", "Stacker", ["Furnace"], "Engine", "Pays for held fire; works against a Charger"),
 "Lance": T(["far", "burn", "reach"], "Hunter"), "Fan": T(["reach", "plain"], ANY, ["Spreader"], "Keeps it running"), "Bloom": T(["close", "reach"], "Close stance", [], "Multiplier"),
 "Rack": T("rhythm", "Reactor", ["Combo"], "Keeps it running"), "Saddle Tank": T("fuel_up", ANY, [], "Keeps it running", "One fuel only: it rules out Reactor and Combo"), "Carousel": T("rhythm", "Combo", ["Reactor"], "Keeps it running"),
 "Booster": T(["flow", "reach"], "Stacker", ["Furnace"], "Keeps it running"), "Siphon": T("fuel_up", ANY, [], "Keeps it running"), "Accumulator": T(["wait", "flow"], "Charger"),
 "Smoulder": T("burn", "Slow Burn", ["Stacker"]), "Flash": T("plain", ANY, ["Flash"], "Filler"), "Stoker": T("perstack", "Stacker", [], "Payoff"),
 "Distiller": T("flat", ANY, [], "Filler"), "Catalyst": T("bite", "Breaker", [], "Keeps it running"), "Coarse Mesh": T("fuel_up", ANY, [], "Keeps it running"),
 "Heatsink": T("heat_up", ANY, [], "Keeps it running", "Works against a Furnace"), "Insulated": T("heat_up", "Furnace", [], "Keeps it running"), "Vent Cowl": T(["heat", "ground"], "Furnace", ["Close stance"], "Payoff"),
}
AFF_TAGS = {
 "bulging": T("fuel_up", ANY, [], "Filler"), "catalytic": T("react", "Reactor", [], "Engine"), "cooled": T("heat_up", ANY, [], "Filler", "Works against a Furnace"), "potent": T("flat", ANY, [], "Filler"),
 "pressurized": T("flow", "Stacker", [], "Filler"), "recycling": T("fuel_up", ANY, [], "Filler"), "searing": T("heat", "Furnace", [], "Filler", "Lands at about a quarter of its number"), "sticky": T("burn", "Slow Burn", ["Stacker"], "Filler"),
}
ATT_TAGS = {
 "drip_feeder": T("fuel_up", ANY, [], "Filler"), "potency_mixer": T("flat", ANY, [], "Filler"), "thickener": T("burn", "Slow Burn", ["Stacker"], "Filler"), "breaker": T("bite", "Breaker", [], "Filler"), "cool_runner": T("heat_up", ANY, [], "Filler", "Works against a Furnace"),
}

def pieces():
    out = []
    for sid, sd in C["sets"].items():
        for n in (2, 3, 4):
            out.append(dict(kind="Set line", source=sd["name"], name="%s %d" % (sd["name"], n), text=sd["bonus"][str(n)]["text"], **SET_TAGS[sid][n]))
        five = K["sets"][sid]["five"].replace("Five pieces: ", "")
        out.append(dict(kind="Set line", source=sd["name"], name="%s 5" % sd["name"], text=five, **SET_TAGS[sid][5]))
    for kid, kd in C["keystones"].items():
        out.append(dict(kind="Keystone", source=kd["slot"], name=kd["name"], text=kd["rule"] + ". Cost: " + kd["cost_text"], **KEY_TAGS[kid]))
    for xid, x in K["exotics"].items():
        out.append(dict(kind="Exotic", source=K["fuels"][x["fuel"]], name=x["rule"], text=x["text"].split(": ", 1)[1] if ": " in x["text"] else x["text"], **EXO_TAGS[x["rule"]]))
    for bid, b in C["behaviors"].items():
        out.append(dict(kind="Behavior", source="", name=b["label"], text=b["desc"], **BEH_TAGS[bid]))
    for aid, a in C["archetypes"].items():
        out.append(dict(kind="Lane", source=a["slot"], name=a["name"] + (" (igniter)" if a["name"] == "Flash" else " (nozzle)" if a["name"] == "Lance" else " (line)" if a["name"] == "Gusher" else ""), text=a["benefit"] + ". Cost: " + a["drawback"], **LANE_TAGS[a["name"]]))
    for aid, a in C["affixes"].items():
        out.append(dict(kind="Affix", source="", name=a["label"], text=(a["fmt"].replace("%%", "%").replace("+%d", "+x").replace("-%d", "-x").replace("%+d", "+x")), **AFF_TAGS[aid]))
    for aid, a in C["attachments"].items():
        out.append(dict(kind="Still tuning", source="", name=a["name"], text=a["desc"], **ATT_TAGS[aid]))
    return out

if __name__ == "__main__":
    import collections
    P = pieces()
    print(len(P), collections.Counter(p["kind"] for p in P))
    print(collections.Counter(p["fit"] for p in P).most_common())
    for p in P:
        for l in p["levers"]:
            assert l in LEVERS, (p["name"], l)
        for a in [p["fit"]] + p["also"]:
            assert a in ARCH_NAMES + ["Close stance", "Loot", "Survival", ANY, NONE], (p["name"], a)
    used = collections.Counter(l for p in P for l in p["levers"])
    print([l for l in LEVERS if l not in used])
    for sid, sd in C["sets"].items():
        fits = [SET_TAGS[sid][n]["fit"] for n in (2, 3, 4, 5)]
        print("%-16s %s" % (sd["name"], fits))
