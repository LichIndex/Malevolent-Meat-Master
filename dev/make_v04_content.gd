extends Node
## One-off generator for the v0.4 content files (fuels, tier table, archetype
## lanes, keystones, mutators, the ten new sets). Run once:
##   godot --headless --path . res://dev/make_v04_content.tscn [-- force]
## Existing files are kept unless "force" is passed, so hand edits survive.

const FUELS := [
	["fuel_lard", 10, "Rendered Lard", 1.0, 1.0, 0.5, 0.5, 1.0, 0.6, "e8c070", "Rendering Kettle", "Greasy Oil Can", "still_lard", "tank_lard", "", 0, [0, 0, 0, 0], "Rendered from... best not to ask. Sticks to flesh, slides off metal.", {}],
	["fuel_napalm", 20, "Swamp Napalm", 1.0, 1.35, 0.4, 0.5, 1.6, 0.8, "9cbf4a", "Bog-Gas Fermenter", "Swamp Bladder Jug", "still_napalm", "tank_napalm", "sewer_delta", 4, [600, 0, 10, 15], "Gelled bog-gas. Burns forever, mostly on meat.", {}],
	["fuel_thermite", 30, "Thermite Slurry", 1.1, 0.7, 0.6, 2.0, 0.8, 1.2, "ff7a3a", "Crucible Furnace", "Crucible Canister", "still_thermite", "tank_thermite", "rust_flats", 4, [900, 25, 0, 20], "Eats through scrap plating like it owes money.", {}],
	["fuel_ion", 40, "Ion Gel", 1.0, 0.7, 2.2, 0.6, 0.9, 1.0, "4fe0ff", "Capacitor Stack", "Glowing Battery Cell", "still_ion", "tank_ion", "glow_crater", 4, [900, 0, 0, 35], "Crackling blue goop. Pops rad-shields like soap bubbles.", {}],
	["fuel_hooch", 50, "Rocket Hooch", 1.4, 1.1, 1.1, 1.1, 0.6, 1.5, "f6f0d0", "Copper Moonshine Still", "Finned Moonshine Jug", "still_hooch", "tank_hooch", "outskirts", 8, [3500, 40, 40, 60], "Triple-distilled. Do not drink. Okay, maybe a sip.", {}],
	["fuel_rad", 60, "Rad Syrup", 0.7, 1.0, 1.0, 0.8, 1.4, 0.7, "b6ff3a", "Glow Vat", "Leaded Syrup Flask", "still_rad", "tank_rad", "glow_crater", 12, [6000, 30, 30, 90], "Sweet, sticky and glowing. The longer it clings, the worse it gets.", {"age_bonus": 0.15, "age_cap": 1.5}],
	["fuel_fryer", 70, "Fryer Oil", 0.85, 1.2, 0.5, 0.6, 0.8, 1.3, "ffb347", "Deep-Fry Drum", "Fry-Oil Tin", "still_fryer", "tank_fryer", "sewer_delta", 12, [6000, 60, 40, 40], "Ten thousand batches deep. Whatever it kills comes out crispy.", {"fried": 0.25}],
]

# lane: [slot, id, name, feeds, plays_like, benefit, drawback, tier names, art, hose, primary_mult, mounts_set, lines [[stat, amount, step]x4], mechanics]
const LANES := [
	["line", "gusher", "Gusher", ["Juggler", "Brawler"], "Big bore, big bursts", "Flow x1.35", "+15% heat per unit, and the tank empties 35% sooner",
		["Fat Hose", "Storm Drain Line", "Burst Main", "Hydrant Trunk"], "", "b8352a", 1.35, 0, [[], [], ["heat_pct", 0.15, 0.0], []], {}],
	["line", "capillary", "Capillary", ["Miser", "Lancer"], "Fewer drops, each one meaner", "+35% stack damage, -20% heat", "Flow x0.7: fewer stacks on a crowd per second",
		["Drip Tube", "IV Line", "Capillary Coil", "Mutant Vein"], "", "c94a6a", 0.7, 0, [["potency_pct", 0.35, 0.0], ["heat_pct", -0.2, 0.0], [], []], {}],
	["line", "spool", "Spool-Up Coil", ["Furnace"], "Starts slow, ends hot", "Flow climbs from x0.6 to x1.6 over 3 s of held fire", "Drops back to x0.6 whenever you let go or swap",
		["Coiled Hose", "Spring Coil", "Turbine Coil", "Reactor Coil"], "", "9aa2ab", 1.0, 0, [[], [], [], []], {"spool_max": 1.6, "spool_min": 0.6, "spool_seconds": 3.0}],
	["nozzle", "lance", "Lance", ["Lancer"], "A needle at long range", "Range x1.15, +15% burn duration", "Cone x0.4",
		["Pin Jet", "Needle Jet", "Lance Tip", "Spire Lance"], "part_nozzle_pinhole", "", 1.15, 0, [["burn_pct", 0.15, 0.0], [], ["cone_pct", -0.6, 0.0], []], {}],
	["nozzle", "fan", "Fan", ["Juggler", "Miser"], "The steady all-rounder", "Cone x1.5, +35% stack damage", "No extra reach, and +10% heat",
		["Flat Spreader", "Fan Spreader", "Wide Fan", "Storm Fan"], "part_nozzle_fan", "", 1.0, 0, [["cone_pct", 0.5, 0.0], ["potency_pct", 0.35, 0.0], ["heat_pct", 0.1, 0.0], []], {}],
	["nozzle", "bloom", "Bloom", ["Brawler"], "Lets them come close", "Cone x2, +150% stack damage within 260 px, -20% heat", "No extra reach, and the bonus only lands on what is already close",
		["Horn Bloom", "Bucket Bloom", "Shower Bloom", "Floodlight Bloom"], "part_nozzle_shower", "", 1.0, 0, [["cone_pct", 1.0, 0.0], ["heat_pct", -0.2, 0.0], [], []], {"near_pct": 1.5, "near_range": 260.0}],
	["chassis", "rack", "Rack", ["Juggler"], "More tanks", "+1 tank mount", "-15% flow per extra tank, swaps take 0.6 s",
		["Pipe Rack", "Bed-Frame Rack", "Scaffold Rack", "Gantry Rack"], "part_chassis_triple", "", 1.0, 0, [["mounts_flat", 1.0, 0.0], [], ["swap_pct", 0.5, 0.0], []], {}],
	["chassis", "saddle", "Saddle Tank", ["Miser", "Lancer", "Furnace"], "One big tank", "One mount with +200% capacity and +200% regen", "One fuel only: nothing to rotate to when it's the wrong one",
		["Saddle Can", "Saddle Drum", "Saddle Keg", "Saddle Tanker"], "part_chassis_strap", "", 1.0, 1, [["capacity_pct", 2.0, 0.0], ["regen_pct", 2.0, 0.0], [], []], {}],
	["chassis", "carousel", "Carousel", ["Juggler"], "Fast hands", "Swaps take 0.1 s; +30% stack damage for 1 s after a swap", "-20% capacity on every tank",
		["Lazy Susan", "Spinner Frame", "Carousel Rig", "Revolver Rig"], "part_chassis_twin", "", 1.0, 0, [["swap_pct", -0.75, 0.0], [], ["capacity_pct", -0.2, 0.0], []], {"swap_bonus": 0.3, "swap_bonus_seconds": 1.0}],
	["pump", "booster", "Booster", ["Brawler", "Furnace"], "More pressure", "Pressure x1.5, +10% range", "+20% heat",
		["Bike Booster", "Car Booster", "Truck Booster", "Jet Booster"], "part_pump_turbo", "", 1.5, 0, [["range_pct", 0.1, 0.0], [], ["heat_pct", 0.2, 0.0], []], {}],
	["pump", "siphon", "Siphon", ["Miser"], "Refills while it fires", "The active tank regens while firing, at 40% of its idle rate", "No pressure: +0% flow",
		["Siphon Tube", "Siphon Bulb", "Siphon Loop", "Siphon Heart"], "part_pump_hand", "", 0.0, 0, [[], [], [], []], {"fire_regen": 0.4}],
	["pump", "accumulator", "Accumulator", ["Juggler", "Lancer"], "Saves it up", "Stores pressure while idle; the first 2 s of a burst fire up to +100% flow", "No pressure once the store is spent",
		["Squeeze Bottle", "Air Tank", "Accumulator", "Pressure Bomb"], "part_pump_bilge", "", 0.0, 0, [[], [], [], []], {"accum_bonus": 1.0, "accum_seconds": 2.0}],
	["igniter", "smoulder", "Smoulder", ["Miser", "Brawler"], "Long, low burns", "Burn duration x1.6", "-15% stack damage",
		["Ember Plug", "Smoulder Wick", "Coal Bed", "Peat Core"], "part_igniter_flare", "", 1.6, 0, [[], [], ["potency_pct", -0.15, 0.0], []], {}],
	["igniter", "flash", "Flash", ["Brawler", "Juggler"], "Hits now", "+50% stack damage", "-30% burn duration",
		["Flash Cap", "Flashbulb", "Magnesium Strip", "Flash Arc"], "part_igniter_arc", "", 0.0, 0, [["potency_pct", 0.5, 0.0], [], ["burn_pct", -0.3, 0.0], []], {}],
	["igniter", "stoker", "Stoker", ["Lancer"], "Builds on big targets", "Each stack on a mutant past its 10th adds +2% to all its stacks (up to +60%)", "-20% burn duration, and only x0.8 of the baseline burn",
		["Poker", "Stoker's Rod", "Bellows Spark", "Forge Stoker"], "part_igniter_spark", "", 0.8, 0, [[], [], ["burn_pct", -0.2, 0.0], []], {"stoker": 0.02, "stoker_cap": 0.6}],
	["filter", "distiller", "Distiller", ["Lancer", "Furnace", "Brawler"], "Pure and hungry", "Stack damage x1.5", "-15% tank capacity",
		["Coffee Filter", "Still Coil", "Distiller", "Reflux Column"], "part_filter_centrifuge", "", 1.5, 0, [[], [], ["capacity_pct", -0.15, 0.0], []], {}],
	["filter", "catalyst", "Catalyst", ["Juggler", "Lancer"], "Breaks shells", "+35% vs shields and armor", "Three-quarters of the baseline stack damage, and -15% vs health",
		["Rust Catalyst", "Acid Catalyst", "Etching Catalyst", "Shell Cracker"], "part_filter_charcoal", "", 0.75, 0, [["breaker_pct", 0.35, 0.0], [], ["mult_health_pct", -0.15, 0.0], []], {}],
	["filter", "mesh", "Coarse Mesh", ["Miser"], "Cheap fire", "20% of units cost no fuel", "No stack damage bonus",
		["Window Screen", "Chicken Wire", "Grate Mesh", "Sewer Grate"], "part_filter_sock", "", 0.0, 0, [[], [], [], []], {"free_unit": 0.2}],
	["shroud", "heatsink", "Heatsink", ["Juggler", "Miser", "Lancer"], "Sheds heat", "Cooling x1.6", "Heat cap x0.85",
		["Fin Wrap", "Heatsink Sleeve", "Radiator Stack", "Cooling Tower"], "part_shroud_radiator", "", 0.85, 0, [["cool_pct", 0.6, 0.0], [], [], []], {}],
	["shroud", "insulated", "Insulated", ["Furnace"], "Holds heat", "Heat cap x1.5", "Cooling x0.7, and it starts 1.5 s after you stop",
		["Oven Mitt Wrap", "Asbestos Sleeve", "Kiln Jacket", "Furnace Lining"], "part_shroud_cryo", "", 1.5, 0, [[], [], ["cool_pct", -0.3, 0.0], []], {"cool_delay": 1.5}],
	["shroud", "vent", "Vent Cowl", ["Brawler", "Furnace"], "Dumps it all at once", "Letting go above 50% heat vents it, burning everything within 120 px", "Heat cap x0.7",
		["Vent Collar", "Exhaust Cowl", "Blowoff Cowl", "Chimney Cowl"], "part_shroud_tape", "", 0.7, 0, [[], [], [], []], {"vent_radius": 120.0, "vent_threshold": 0.5}],
	["tankmod", "jerrycan", "Jerrycan", ["Miser", "Lancer"], "Just more", "Capacity x1.4", "Swapping onto this tank takes 50% longer",
		["Jerrycan Mod", "Twin Jerrycan Mod", "Drum Mod", "Tanker Belly Mod"], "", "", 1.4, 0, [[], [], ["swap_pct", 0.5, 0.0], []], {}],
	["tankmod", "drip", "Drip Bottle", ["Miser", "Juggler"], "Small but refills", "This tank regens +2 / +3 / +4 / +5 units/s", "Capacity x0.5",
		["Drip Bottle Mod", "IV Bag Mod", "Drip Keg Mod", "Rain Barrel Mod"], "", "", 0.5, 0, [["regen_flat", 2.0, 1.0], [], [], []], {}],
	["tankmod", "primer", "Primer Cell", ["Juggler", "Lancer"], "First shots hit hardest", "The first 25 units from a full tank deal +60% stack damage", "Capacity x0.7",
		["Primer Cell Mod", "Shot Glass Mod", "Primer Bank Mod", "Primer Reactor Mod"], "", "", 0.7, 0, [[], [], [], []], {"primer_units": 25, "primer_bonus": 0.6}],
]

# keystone: [slot, id, name, rule, cost, feeds, art, hose, lines [[stat, amount]x2], mechanics]
const KEYS := [
	["line", "blood_line", "Blood Line", "With the tank empty, keeps firing at full flow", "Every 15 units cost the pig 1 armor, then 1 HP; it will kill you", ["Furnace", "Brawler"], "", "7a0d12", [[], []], {"blood_line": 15}],
	["nozzle", "backdraft_ring", "Backdraft Ring", "A 360-degree ring of fire, 600 px out: no aiming, nothing slips past the sides", "+30% heat, and range bonuses from lanes and sets do nothing", ["Brawler"], "part_nozzle_shower", "", [["heat_pct", 0.3], []], {"ring_radius": 600.0}],
	["chassis", "gatling_drum", "Gatling Drum", "Each unit fires from every mounted tank at once, each applying its own fuel's stack, and every tank refills like an idle one", "Drains every tank together, and each unit makes double heat", ["Juggler"], "part_chassis_triple", "", [["heat_pct", 1.0], []], {"gatling": true}],
	["pump", "afterburner", "Afterburner", "Above 75% heat, flow x1.6 instead of the usual slowdown to x0.7", "Overheat damage x2", ["Furnace"], "part_pump_turbo", "", [[], []], {"afterburner": 1.6}],
	["igniter", "flashpoint", "Flashpoint", "A stack's whole burn damage lands the instant it is applied", "Nothing lingers: Spreading, Toxic, Hellmouth and burn duration do nothing", ["Lancer", "Brawler"], "part_igniter_arc", "", [[], []], {"flashpoint": true}],
	["filter", "double_distill", "Double Distill", "+130% stack damage", "Each unit costs 2 fuel and makes 30% more heat", ["Lancer", "Furnace"], "part_filter_centrifuge", "", [["potency_pct", 1.3], ["heat_pct", 0.3]], {"unit_cost": 2.0}],
	["shroud", "fever_grip", "Fever Grip", "+1% stack damage per 2% heat", "Overheating hits the pig's HP directly, skipping armor", ["Furnace"], "part_shroud_cryo", "", [[], []], {"fever": 0.5}],
	["tankmod", "shoggoth_bladder", "Shoggoth Bladder", "Refills 1 unit for every kill its fuel makes", "No passive regen at all", ["Brawler"], "", "", [["regen_pct", -1.0], []], {"kill_refill": 1.0}],
]

const MUTATORS := [
	["armored_season", "Armored Season", "Armor grows 6% faster per level.", {"armor_growth": 0.06}],
	["heat_wave", "Heat Wave", "The gun cools 30% slower.", {"cool_mult": 0.7}],
	["swarm", "Swarm", "Half again as many mutants, each with 30% less health.", {"count_mult": 1.5, "health_mult": 0.7}],
	["elite_pack", "Elite Pack", "Three times as many elites.", {"elite_mult": 3.0}],
	["static_front", "Static Front", "Shields refill after 3 s without damage.", {"shield_regen_delay": 3.0}],
]

# set: [id, name, build, fuel, drops_at, color, [[slot, piece name, desc]x4], [text, stats {}, mech {}, transform name] x3]
const SETS := [
	["deep_fryer", "Deep Fryer", "Brawler", "fuel_fryer", "sewer_delta", "ffb347",
		[["nozzle", "Fry Basket Spout", "Drips something golden."], ["filter", "Grease Strainer", "Never been emptied."], ["igniter", "Fryer Element", "Glows orange, smells of chips."], ["shroud", "Splatter Guard", "Pockmarked by a decade of spit."]],
		[["Fryer Oil kills drop +25% raw cuts", {}, {"kill_cuts": 0.25}, ""], ["+20% stack damage within 220 px", {}, {"near_pct": 0.2, "near_range": 220.0}, ""],
		 ["BATTERED: mutants within 220 px take +1% per stack on them (up to +40%), and fried cuts sell for +50%", {}, {"battered": 0.01, "battered_cap": 0.4, "battered_range": 220.0, "fried": 0.5}, "Batter"]]],
	["pit_boss", "Pit Boss", "Brawler", "all", "anywhere", "d0473c",
		[["chassis", "Pit Cage", "Welded from a dog run."], ["pump", "Pit Bellows", "Wheezes like the pig."], ["shroud", "Pit Apron", "Stained beyond saving."], ["line", "Pit Hose", "Short. Close enough."]],
		[["+15% stack damage within 220 px", {}, {"near_pct": 0.15, "near_range": 220.0}, ""], ["Each hit the pig takes vents 30 heat as a burst around him", {}, {"hit_vent": 30.0}, ""],
		 ["BURNING MAN: with 10+ mutants within 220 px, flow +30% and the pig takes 30% less damage", {}, {"burning_man": 10}, ""]]],
	["meltdown", "Meltdown", "Lancer", "fuel_rad", "glow_crater", "b6ff3a",
		[["nozzle", "Meltdown Spire", "Hums at a pitch only mutants hear."], ["igniter", "Meltdown Core", "Warm to the touch. Always."], ["filter", "Meltdown Rods", "Do not lick."], ["pump", "Coolant Pump", "Pumps the wrong way, on purpose."]],
		[["Rad stacks age 25% faster", {}, {"age_speed": 0.25}, ""], ["Elites take +25% from Rad Syrup", {}, {"elite_bonus": 0.25}, ""],
		 ["CRITICAL MASS: a mutant carrying 20+ Rad stacks takes +50% from every burn", {}, {"critical_mass": 20}, "Hot Syrup"]]],
	["steeple", "Steeple Works", "Lancer", "all", "anywhere", "8fa7c8",
		[["nozzle", "Steeple Barrel", "Cut from a church bell tower."], ["pump", "Steeple Bellows", "Organ bellows, mostly."], ["chassis", "Steeple Mount", "Steady as a tripod."], ["igniter", "Steeple Spark", "Rings when it fires."]],
		[["+15% range", {"range_pct": 0.15}, {}, ""], ["Mutants beyond 300 px take +20% stack damage", {}, {"far_bonus": 0.2}, ""],
		 ["DEADEYE: the first unit to hit an elite each second applies 5 stacks", {}, {"deadeye": 5}, ""]]],
	["boiler_room", "Boiler Room", "Furnace", "fuel_hooch", "outskirts", "c27c3a",
		[["shroud", "Boiler Jacket", "Asbestos, probably."], ["pump", "Boiler Feed", "Clanks every third stroke."], ["line", "Boiler Pipe", "Rated for twice the pressure. Once."], ["filter", "Scale Trap", "Full of boiler scale and regret."]],
		[["Heat cap +25%", {"heat_cap_pct": 0.25}, {}, ""], ["Above 50% heat, Hooch stacks +20% damage", {}, {"hot_bonus": 0.2}, ""],
		 ["PRESSURE COOKER: reaching 100% heat starts 3 s with no overheat damage and +50% flow, then heat drops to 0 (once per 45 s)", {}, {"pressure_cooker": true}, "Pressure Hooch"]]],
	["thrift_shop", "Thrift Shop", "Miser", "fuel_lard", "outskirts", "a59a74",
		[["filter", "Thrift Strainer", "Two for one. The other one broke."], ["line", "Thrift Hose", "Patched in seven places."], ["chassis", "Thrift Rack", "Missing a screw. Works anyway."], ["igniter", "Thrift Pilot", "Lit with a coupon."]],
		[["Lard tank regen +2 units/s", {"regen_flat": 2.0}, {}, ""], ["15% of Lard units cost no fuel", {}, {"free_unit": 0.15}, ""],
		 ["LEFTOVERS: an empty Lard tank refills 40% at once (once every 20 s)", {}, {"leftovers": 0.4}, "Leftover Lard"]]],
	["slow_cooker", "Slow Cooker", "Miser", "all", "anywhere", "8c5a3c",
		[["igniter", "Slow Cooker Element", "Set to low. Forever."], ["shroud", "Slow Cooker Lid", "Rattles when it's ready."], ["pump", "Slow Cooker Valve", "Lets the steam out, slowly."], ["line", "Slow Cooker Cord", "Frayed. Still plugged in."]],
		[["+25% burn duration", {"burn_pct": 0.25}, {}, ""], ["Stacks on mutants outside the cone deal +20% damage", {}, {"outside_bonus": 0.2}, ""],
		 ["SIMMER: every 5th unit is free and every 10th applies 2 stacks", {}, {"simmer": true}, ""]]],
	["cocktail_hour", "Cocktail Hour", "Juggler", "all", "anywhere", "e05a9b",
		[["chassis", "Cocktail Shaker", "Shaken, not stirred, not safe."], ["nozzle", "Cocktail Spout", "Pours a perfect measure of fire."], ["pump", "Cocktail Siphon", "A bendy straw, upgraded."], ["filter", "Cocktail Strainer", "Catches the olives."]],
		[["Swap time -50%", {"swap_pct": -0.5}, {}, ""], ["Swapping to a different fuel gives +10% stack damage for 4 s, once per distinct fuel (up to +30%)", {}, {"swap_mix": 0.1}, ""],
		 ["MOLOTOV MIX: each swap leaves a 120 px pool of the last fuel, burning 1 stack per tick for 2 s", {}, {"molotov": true}, ""]]],
	["bandolier", "Bandolier", "Juggler", "all", "anywhere", "7d8a3a",
		[["chassis", "Bandolier Harness", "Loops for everything."], ["shroud", "Bandolier Strap", "Worn smooth by shoulders."], ["line", "Bandolier Feed", "Feeds from whichever tank is closest."], ["igniter", "Bandolier Striker", "One strike per loop."]],
		[["+1 tank mount on any chassis (up to 4)", {"mounts_flat": 1.0}, {}, ""], ["Inactive tanks regen 50% faster", {}, {"inactive_regen": 0.5}, ""],
		 ["QUICK DRAW: a swap within 1 s of the last costs no swap time and refunds 10 units to the tank you left", {}, {"quick_draw": true}, ""]]],
	["moonshine_run", "Moonshine Run", "Juggler", "fuel_hooch", "outskirts", "e8e0b0",
		[["line", "Moonshine Coil", "Copper, sweating."], ["pump", "Moonshine Thumper", "Thumps like a heartbeat."], ["filter", "Moonshine Charcoal", "Smells of oak and sin."], ["nozzle", "Jug Spout", "XXX on the side."]],
		[["Hooch tanks +30% capacity", {"capacity_pct": 0.3}, {}, ""], ["Swapping to Hooch fires +40% flow for 2 s", {}, {"swap_flow": 0.4}, ""],
		 ["STILL HOT: Hooch units also apply a stack of the fuel fired before them", {}, {"still_hot": true}, "Smuggler's Hooch"]]],
]

const PIECE_ART := {"nozzle": "part_nozzle_fan", "chassis": "part_chassis_twin", "pump": "part_pump_bilge", "igniter": "part_igniter_flare",
	"filter": "part_filter_charcoal", "shroud": "part_shroud_radiator"}

var force := false
var wrote := 0
var kept := 0


func _ready() -> void:
	force = "force" in OS.get_cmdline_user_args()
	for f in FUELS:
		_fuel(f)
	_save(TierTable.new(), "res://content/tiers.tres")
	for l in LANES:
		_lane(l)
	for k in KEYS:
		_key(k)
	for m in MUTATORS:
		_mutator(m)
	for s in SETS:
		_make_set(s)
	print("make_v04_content: wrote %d files, kept %d existing" % [wrote, kept])
	get_tree().quit()


func _save(r: Resource, path: String) -> void:
	if FileAccess.file_exists(path) and not force:
		kept += 1
		return
	var err := ResourceSaver.save(r, path)
	if err != OK:
		push_error("could not save %s (%d)" % [path, err])
	else:
		wrote += 1


func _mech(r: EffectMechanics, m: Dictionary) -> void:
	for k in m:
		r.set(k, m[k])


func _fuel(f: Array) -> void:
	var r := FuelDef.new()
	r.id = f[0]; r.order = f[1]; r.display_name = f[2]; r.dmg = f[3]; r.mult_health = f[4]; r.mult_shield = f[5]; r.mult_armor = f[6]
	r.burn = f[7]; r.heat = f[8]; r.color = Color(f[9]); r.still_name = f[10]; r.tank_name = f[11]; r.art_still = f[12]; r.art_tank = f[13]
	r.blueprint_dest = f[14]; r.blueprint_threat = f[15]
	r.build_cash = f[16][0]; r.build_scrap = f[16][1]; r.build_bits = f[16][2]; r.build_chem = f[16][3]
	r.description = f[17]
	_mech(r, f[18])
	_save(r, "res://content/fuels/%s.tres" % f[0])


var _lane_rank := {}


func _lane(l: Array) -> void:
	var r := ArchetypeDef.new()
	r.slot = l[0]; r.id = l[1]; r.display_name = l[2]; r.feeds = PackedStringArray(l[3]); r.plays_like = l[4]
	r.order = 1 + _lane_rank.get(l[0], 0)        # file order within the slot; the first is the starter lane
	_lane_rank[l[0]] = r.order
	r.benefit = l[5]; r.drawback = l[6]; r.tier_names = PackedStringArray(l[7]); r.art = l[8]
	if l[9] != "":
		r.hose_color = Color(l[9])
	r.primary_mult = l[10]; r.mounts_set = l[11]
	for i in 4:
		var line: Array = l[12][i]
		if line.is_empty():
			continue
		r.set("stat_%d" % (i + 1), line[0]); r.set("amount_%d" % (i + 1), line[1]); r.set("step_%d" % (i + 1), line[2])
	_mech(r, l[13])
	_save(r, "res://content/archetypes/%s_%s.tres" % [l[0], l[1]])


func _key(k: Array) -> void:
	var r := KeystoneDef.new()
	r.slot = k[0]; r.id = k[1]; r.display_name = k[2]; r.rule = k[3]; r.cost_text = k[4]; r.feeds = PackedStringArray(k[5]); r.art = k[6]
	if k[7] != "":
		r.hose_color = Color(k[7])
	for i in 2:
		var line: Array = k[8][i]
		if line.is_empty():
			continue
		r.set("stat_%d" % (i + 1), line[0]); r.set("amount_%d" % (i + 1), line[1])
	_mech(r, k[9])
	_save(r, "res://content/keystones/%s.tres" % k[1])


func _mutator(m: Array) -> void:
	var r := MutatorDef.new()
	r.id = m[0]; r.display_name = m[1]; r.description = m[2]
	for key in m[3]:
		r.set(key, m[3][key])
	_save(r, "res://content/mutators/%s.tres" % m[0])


func _make_set(s: Array) -> void:
	var r := SetDef.new()
	r.id = s[0]; r.display_name = s[1]; r.build = s[2]; r.fuel = s[3]; r.drops_at = s[4]; r.color = Color(s[5])
	var pieces: Array[SetPieceDef] = []
	for p in s[6]:
		var pd := SetPieceDef.new()
		pd.slot = p[0]; pd.display_name = p[1]; pd.description = p[2]
		pd.id = "%s_%s" % [s[0], p[0]]
		pd.tier = 3; pd.cost = 1800; pd.scales_with_tier = true
		pd.art = PIECE_ART.get(p[0], "")
		if p[0] == "line":
			pd.hose_color = Color(s[5])
		pieces.append(pd)
	r.pieces = pieces
	for i in 3:
		var b: Array = s[7][i]
		var bd := SetBonusDef.new()
		bd.text = b[0]
		var st: Dictionary = b[1]
		var n := 1
		for key in st:
			bd.set("stat_%d" % n, key); bd.set("amount_%d" % n, st[key]); n += 1
		_mech(bd, b[2])
		if b[3] != "":
			bd.transform_name = b[3]
			bd.transform_color = Color(s[5])
		r.set("bonus_%d" % (i + 2), bd)
	_save(r, "res://content/sets/%s.tres" % s[0])
