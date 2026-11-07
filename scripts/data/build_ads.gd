class_name BuildAds
extends RefCounted
## v0.7.9: the SHOWROOM. Advertisements for flamethrowers that are really the balance lab's fifteen
## endgame builds (tools/balance/builds.py BUILDS, one per set), each with a plain account of how
## it works and the parts that make it. The jokes are the ads'; the parts, the lab numbers and the
## upgrades are real.
##
## A build: an archetype, a set (4 pieces turn on all its bonuses; the lab wore it in every slot
## that isn't the keystone's), a lane for every slot, a keystone (slot, id) or none, a tank-mod
## lane, fuels (the first is the signature), three affixes on every part and a home map.
##
## lab: the threat a robot pig reached at the build's home map, starting at 20, wearing every part
## at T4 Malevolent with affixes at 90% of their range (mean of 3 seeds,
## tools/balance/results/builds_w078new.csv). upgrade: the fuel's rank III exotic igniter in place of
## the igniter piece, and what it added in the lab (results/var_w078exo*.csv, BALANCE_REPORT.md 0d).

const ARCH_ORDER := ["Brawler", "Lancer", "Furnace", "Miser", "Juggler"]
const ARCH_COLOR := {
	"Brawler": "ff6a2a", "Lancer": "4fe0ff", "Furnace": "ffc93a", "Miser": "8fe06a", "Juggler": "d08cff",
	"Custom": "ffb0d8",                  # v0.8.8: your own builds
}
const ARCH_BLURB := {
	"Brawler": "up close and in the crowd",
	"Lancer": "long reach, one target at a time",
	"Furnace": "runs hot and holds the trigger",
	"Miser": "cheap fuel, long burns, cool head",
	"Juggler": "many tanks, many swaps",
	"Custom": "built to your own spec",
}
const SET_NEEDS := 4                 # pieces that turn on all three bonuses
const LAB_START := 20                # the lab runs start at this threat
const FINE_PRINT := "*Lab results: a robot pig wearing every part at T4 Malevolent with near-perfect rolls, starting at threat %d at the build's home map. Your results may vary. Not a toy. Do not refuel near open flame. Do not taste the Lard. Mutants were harmed in the making of this advertisement."

const ADS := [
	{
		"id": "grease_bomber", "product": "Grease Bomber 3000", "arch": "Brawler",
		"tagline": "Lets them come close. Then lets them go everywhere.",
		"pitch": "Tired of mutants that die quietly? The Grease Bomber turns every kill into a party favor for everyone standing nearby. Neighbors hate it! (The neighbors are mutants.)",
		"how": [
			"Bloom nozzle: a cone twice as wide that hits hardest on what is already close. Walk into the crowd.",
			"Grease Fire set: +60% stack damage, burning kills splash a stack nearby, and with 4 pieces they explode for 2 stacks in a wide blast. One kill lights the next.",
			"Blood Line keystone: with the tank empty it keeps firing at full flow, so the chain doesn't stop to refuel.",
			"Gusher, Booster and Flash pour on flow, pressure and +50% stack damage. Vent Cowl dumps your heat as a burst when you let go above half.",
			"A Rack mounts a Rocket Hooch tank for the big ones.",
		],
		"set": "grease", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_hooch"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["line", "blood_line"], "mod": "jerrycan", "aff": ["greasy", "potent", "recycling"],
		"lab": 23.25, "upgrade": {"exotic": "exo_lard_igniter_3", "gain": 1.26, "quip": "Now with 50% more blast radius!"},
	},
	{
		"id": "fry_cook", "product": "Fry Cook Deluxe", "arch": "Brawler",
		"tagline": "Whatever it kills comes out crispy.",
		"pitch": "Ten thousand batches deep and still bubbling. Get up close, get them battered, and sell the leftovers by the crate. Ask about our family-size tank!",
		"how": [
			"Deep Fryer set: kills drop more raw meat, +40% stack damage within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take more (up to +60%).",
			"Fryer Oil kills drop fried cuts, which sell for more. Lard rides along on a Rack for when the oil runs out.",
			"Afterburner keystone: above 75% heat the flow goes up instead of down. Run hot and stay close.",
			"Bloom, Gusher, Booster, Flash and Distiller: everything for the close fight. Vent Cowl turns your heat into a burst when you let go.",
		],
		"set": "deep_fryer", "dest": "sewer_delta", "fuels": ["fuel_fryer", "fuel_lard"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["pump", "afterburner"], "mod": "jerrycan", "aff": ["potent", "sticky", "recycling"],
		"lab": 22.77, "upgrade": {"exotic": "exo_fryer_igniter_3", "gain": 0.21, "quip": "Batter makes it slightly better. Our lawyers made us say how slightly."},
	},
	{
		"id": "pit_boss_ring", "product": "Pit Boss Ring of Fire", "arch": "Brawler",
		"tagline": "No aiming. No escape. No refunds.",
		"pitch": "Why aim when you can surround? The Ring puts a wall of fire all the way around you, and the more of them crowd in, the meaner you get.",
		"how": [
			"Backdraft Ring keystone: a 360-degree ring of fire 390 px out. No aiming, and nothing slips past the sides.",
			"Pit Boss set: more stack damage close in, every hit you take vents heat as a burst around you, and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken.",
			"Three fuels on a Rack: Lard for flesh, Thermite for armor, Ion Gel for shields. Swap to whatever is in front of you.",
			"Gusher, Booster, Flash and Distiller for raw output; Vent Cowl for the heat.",
		],
		"set": "pit_boss", "dest": "outskirts", "fuels": ["fuel_lard", "fuel_thermite", "fuel_ion"],
		"lanes": {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "flash", "filter": "distiller", "shroud": "vent"},
		"key": ["nozzle", "backdraft_ring"], "mod": "jerrycan", "aff": ["potent", "sticky", "recycling"],
		"lab": 22.45, "upgrade": {},
	},
	{
		"id": "arc_lancer", "product": "Arc Lancer Pro", "arch": "Lancer",
		"tagline": "One needle. Three mutants. Zero shields.",
		"pitch": "Professional-grade lightning in a convenient gel. Point it at the shiny one and watch the sparks find its friends.",
		"how": [
			"Lance nozzle: long reach in a narrow cone. Pick a target.",
			"Tesla Coilworks set: longer burns, breaking a shield stuns for a second, and with 4 pieces every hit chains to 2 nearby mutants.",
			"Ion Gel pops shields (the Glow Crater is full of them), and Ionized affixes push it further.",
			"Capillary, Distiller and Stoker make every drop count, and big targets take more the longer you stay on them. Accumulator saves pressure for a strong first burst.",
			"Fever Grip keystone: the hotter the gun, the harder it hits. Keep it warm.",
		],
		"set": "tesla", "dest": "glow_crater", "fuels": ["fuel_ion", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "fever_grip"], "mod": "primer", "aff": ["ionized", "potent", "recycling"],
		"lab": 22.66, "upgrade": {"exotic": "exo_ion_igniter_3", "gain": -0.12, "quip": "Arc Gel chains to 3, but the set already chains. Engineers are 'looking into it'."},
	},
	{
		"id": "meltdown_sniper", "product": "Meltdown Sniper", "arch": "Lancer",
		"tagline": "Sweet, sticky, and worse by the second.",
		"pitch": "Rad Syrup barely tickles at first. Give it time. Give it a hundred and twenty stacks. Then wave goodbye from a safe distance.",
		"how": [
			"Rad Syrup hits softly but its stacks grow the longer they cling. Meltdown makes them age faster and burn longer.",
			"Meltdown set: elites take +10% from every fuel, and with 4 pieces CRITICAL MASS: a mutant carrying 120+ stacks of one fuel takes +50% from every burn.",
			"Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Ion Gel rides along.",
			"Lance, Capillary, Stoker and Distiller: long reach, meaner drops, more on big targets.",
			"It does run dry. Call it anticipation.",
		],
		"set": "meltdown", "dest": "glow_crater", "fuels": ["fuel_rad", "fuel_ion"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "mod": "primer", "aff": ["potent", "sticky", "recycling"],
		"lab": 21.96, "upgrade": {"exotic": "exo_rad_igniter_3", "gain": 0.02, "quip": "Hot Syrup goes critical sooner. Results were... measurable."},
	},
	{
		"id": "steeple_marksman", "product": "Steeple Marksman", "arch": "Lancer",
		"tagline": "Reach out and melt someone.",
		"pitch": "For the discerning pig who prefers to meet mutants at a respectful distance. Elites especially. Elites most of all.",
		"how": [
			"Steeple Works set: longer burns, more damage beyond 300 px, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks.",
			"Thermite Slurry eats armor, which the Rust Flats wear a lot of, and Molten affixes add more.",
			"Lance, Capillary, Distiller and Stoker for the long, precise shot; Accumulator for the opening burst.",
			"Fever Grip keystone: the hotter the gun, the harder it hits.",
		],
		"set": "steeple", "dest": "rust_flats", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "lance", "chassis": "rack", "pump": "accumulator", "igniter": "stoker", "filter": "distiller", "shroud": "heatsink"},
		"key": ["shroud", "fever_grip"], "mod": "primer", "aff": ["molten", "potent", "recycling"],
		"lab": 22.98, "upgrade": {"exotic": "exo_thermite_igniter_3", "gain": 0.86, "quip": "Molten Slag leaves a puddle behind every kill. Some assembly required."},
	},
	{
		"id": "foundry_furnace", "product": "Foundry Furnace", "arch": "Furnace",
		"tagline": "Starts slow. Ends molten.",
		"pitch": "Hold the trigger. Keep holding it. The Foundry rewards commitment with a stream so hot it leaves puddles.",
		"how": [
			"Spool-Up Coil: flow climbs from slow to very fast over 3 s of held fire, and drops back when you let go. So don't.",
			"Insulated shroud holds a lot of heat; Booster adds pressure; Smoulder makes burns last much longer.",
			"Double Distill keystone: +130% stack damage.",
			"Foundry Rig set: longer burns, more stack damage, and with 4 pieces SLAG POOLS: kills leave a brief burning pool.",
			"Thermite for the armored Rust Flats, with Lard as a spare.",
		],
		"set": "foundry", "dest": "rust_flats", "fuels": ["fuel_thermite", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["filter", "double_distill"], "mod": "jerrycan", "aff": ["molten", "potent", "recycling"],
		"lab": 22.79, "upgrade": {},
	},
	{
		"id": "hellmouth_furnace", "product": "Hellmouth Home Edition", "arch": "Furnace",
		"tagline": "If they stay in the fire, the fire stays in them.",
		"pitch": "The rare one, now available for the home! Hellmouth stacks don't burn out while the mutant stays in your cone, so give them a wide cone and a long afternoon.",
		"how": [
			"Hellmouth set (rare, drops anywhere): all fuels +90% stack damage, longer burns and less heat, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
			"Fan nozzle: a wide cone that keeps them in it. Spool-Up Coil and Smoulder reward a long, steady hold.",
			"Afterburner keystone: above 75% heat the flow goes up instead of down, and the Insulated shroud lets you sit there.",
			"Rocket Hooch hits hardest of any fuel but runs hot; Thermite comes along for armor.",
		],
		"set": "hellmouth", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_thermite"],
		"lanes": {"line": "spool", "nozzle": "fan", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["pump", "afterburner"], "mod": "jerrycan", "aff": ["potent", "sticky", "recycling"],
		"lab": 22.02, "upgrade": {"exotic": "exo_hooch_igniter_3", "gain": 1.54, "quip": "Smuggler's Hooch: now with a stack of whatever you fired last!"},
	},
	{
		"id": "boiler_furnace", "product": "Boiler Room Pressure Cooker", "arch": "Furnace",
		"tagline": "For the pig who likes it at exactly 100%.",
		"pitch": "Most flamethrowers fear overheating. The Boiler Room schedules it. Hit 100% heat and the next three seconds are free, faster and fine.",
		"how": [
			"Boiler Room set: a bigger heat cap, more damage above half heat, and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s with no overheat damage and +50% flow, then the heat drops to zero (once every 45 s).",
			"Flashpoint keystone: a stack's whole burn lands the instant it hits. No waiting for the sizzle.",
			"Spool-Up Coil, Booster and Insulated shroud get you to 100% on purpose; Lance and Distiller aim it.",
			"Rocket Hooch for the heat and the damage; Lard to cool off on.",
		],
		"set": "boiler_room", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard"],
		"lanes": {"line": "spool", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": "insulated"},
		"key": ["igniter", "flashpoint"], "mod": "jerrycan", "aff": ["potent", "pressurized", "recycling"],
		"lab": 23.46, "upgrade": {},
	},
	{
		"id": "frost_miser", "product": "Frost Miser", "arch": "Miser",
		"tagline": "Cool, calm and cheap.",
		"pitch": "Why pay for heat? The Frost Miser runs every fuel 40% cooler, slows whatever is burning, and makes one tank last all night.",
		"how": [
			"Glacier Works set: longer burns, burning mutants slow down, and with 4 pieces every fuel runs 40% cooler.",
			"Swamp Napalm burns longest of any fuel; Smoulder makes it longer still.",
			"Siphon refills the tank while you fire, Coarse Mesh makes one unit in five free, and Drip Bottles top the tanks up.",
			"Capillary and Fan: fewer, meaner drops over a wide cone. Heatsink sheds what heat is left.",
			"No keystone needed: the lab wore Glacier in all seven slots.",
		],
		"set": "glacier", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": [], "mod": "drip", "aff": ["boggy", "potent", "recycling"],
		"lab": 21.76, "upgrade": {"exotic": "exo_napalm_igniter_3", "gain": 1.69, "quip": "Frost Napalm runs with NO heat at all. Our best seller!"},
	},
	{
		"id": "thrift_miser", "product": "Thrift Shop Special", "arch": "Miser",
		"tagline": "One tank. One fuel. One very good deal.",
		"pitch": "Everything you need and nothing you don't: one enormous tank of Lard that mostly refills itself and quite often fires for free.",
		"how": [
			"Saddle Tank chassis: one mount with triple the capacity and triple the regen.",
			"Thrift Shop set: faster regen, one unit in five free, and with 4 pieces LEFTOVERS: an empty tank refills 40% at once (every 20 s), and +100% stack damage.",
			"Coarse Mesh makes another unit in five free; Siphon refills while you fire.",
			"Capillary, Smoulder and Fan: long, cheap burns over a wide cone. Fever Grip keystone: hotter hits harder.",
		],
		"set": "thrift_shop", "dest": "outskirts", "fuels": ["fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "saddle", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["shroud", "fever_grip"], "mod": "drip", "aff": ["greasy", "potent", "recycling"],
		"lab": 22.01, "upgrade": {},
	},
	{
		"id": "slow_cooker", "product": "Slow Cooker", "arch": "Miser",
		"tagline": "Set it and forget it. They won't.",
		"pitch": "Sweep the cone, walk away, let it simmer. The stacks keep cooking long after the nozzle has moved on.",
		"how": [
			"Slow Cooker set: +25% burn duration, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 5th unit is free, every 10th applies 2 stacks, and all fuels deal +57%.",
			"Swamp Napalm and Smoulder make the longest burns in the game. Coat them and move on.",
			"Double Distill keystone: +130% stack damage.",
			"Siphon, Coarse Mesh and Drip Bottles keep it cheap; Fan, Capillary and Heatsink keep it calm.",
		],
		"set": "slow_cooker", "dest": "sewer_delta", "fuels": ["fuel_napalm", "fuel_lard"],
		"lanes": {"line": "capillary", "nozzle": "fan", "chassis": "rack", "pump": "siphon", "igniter": "smoulder", "filter": "mesh", "shroud": "heatsink"},
		"key": ["filter", "double_distill"], "mod": "drip", "aff": ["potent", "sticky", "recycling"],
		"lab": 22.07, "upgrade": {},
	},
	{
		"id": "moonshine_juggler", "product": "Moonshine Run Express", "arch": "Juggler",
		"tagline": "Three fuels, one trigger, no designated driver.",
		"pitch": "Every pull of the trigger fires all three tanks at once, and every stack brings a friend from the fuel before it. Please drink responsibly.",
		"how": [
			"Gatling Drum keystone: each unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one.",
			"Moonshine Run set: tanks +50% capacity, swapping fires +60% flow for 2 s, and with 4 pieces STILL HOT: every unit also applies a stack of the fuel fired before it, and +60% stack damage.",
			"Rocket Hooch, Lard and Thermite: one for every kind of hide. Catalyst breaks shields and armor.",
			"Gusher, Accumulator, Flash and Fan for volume; Heatsink and Drip Bottles to keep up.",
		],
		"set": "moonshine_run", "dest": "outskirts", "fuels": ["fuel_hooch", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["chassis", "gatling_drum"], "mod": "drip", "aff": ["potent", "sticky", "recycling"],
		"lab": 21.94, "upgrade": {},
	},
	{
		"id": "bandolier_juggler", "product": "The Bandolier", "arch": "Juggler",
		"tagline": "Four fuels, because three felt like settling.",
		"pitch": "Lard for meat, Thermite for armor, Ion Gel for shields, Napalm for the long goodbye. Swap fast enough and the swaps pay for themselves.",
		"how": [
			"Bandolier set: an extra tank mount (up to 4), idle tanks refill much faster, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant and refunds 10 units.",
			"A Rack plus the set's extra mount carries all four fuels. Fire whichever one the mutant in front of you hates.",
			"Shoggoth Bladder keystone on the first tank: every kill its fuel makes refills a unit.",
			"Catalyst breaks shells; Gusher, Accumulator and Flash hit hard on each swap; Heatsink and Drip Bottles keep up.",
		],
		"set": "bandolier", "dest": "outskirts", "fuels": ["fuel_thermite", "fuel_lard", "fuel_ion", "fuel_napalm"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "rack", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["tankmod", "shoggoth_bladder"], "mod": "drip", "aff": ["potent", "sticky", "recycling"],
		"lab": 21.40, "upgrade": {},
	},
	{
		"id": "cocktail_juggler", "product": "Cocktail Hour", "arch": "Juggler",
		"tagline": "Mix three. Shake well. Serve on fire.",
		"pitch": "Never fire the same thing twice in a row. Every swap leaves a burning pool behind and stirs the damage up.",
		"how": [
			"Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +10% (up to +30%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and all fuels deal +120%.",
			"Carousel chassis: swaps take a tenth of a second, and hit harder for a second after.",
			"Blood Line keystone: an empty tank keeps firing at full flow, so you swap when you choose to.",
			"Ion Gel for the Glow Crater's shields, plus Lard and Thermite. Catalyst, Gusher, Accumulator, Flash and Fan round it out.",
		],
		"set": "cocktail_hour", "dest": "glow_crater", "fuels": ["fuel_ion", "fuel_lard", "fuel_thermite"],
		"lanes": {"line": "gusher", "nozzle": "fan", "chassis": "carousel", "pump": "accumulator", "igniter": "flash", "filter": "catalyst", "shroud": "heatsink"},
		"key": ["line", "blood_line"], "mod": "primer", "aff": ["potent", "sticky", "recycling"],
		"lab": 22.21, "upgrade": {},
	},
]


static func all() -> Array:
	return ADS


static func get_ad(id: String) -> Dictionary:
	if id.begins_with("custom_"):            # v0.8.8: a build you composed yourself
		return GameState.custom_ad(id)
	for a in ADS:
		if a["id"] == id:
			return a
	return {}


static func ids() -> Array:
	var out := []
	for a in ADS:
		out.append(a["id"])
	return out


## Ads of one archetype ("" = all), in catalogue order.
static func of_arch(arch: String) -> Array:
	if arch == "":
		return ADS
	return ADS.filter(func(a): return a["arch"] == arch)


static func arch_color(arch: String) -> Color:
	return Color(ARCH_COLOR.get(arch, "f1e6cc"))


static func key_slot(ad: Dictionary) -> String:
	return String(ad["key"][0]) if ad["key"].size() == 2 else ""


static func key_id(ad: Dictionary) -> String:
	return String(ad["key"][1]) if ad["key"].size() == 2 else ""


static func set_label(ad: Dictionary) -> String:
	if String(ad["set"]) == "":
		return "No set"                      # v0.8.8: a custom build may have none
	return String(SetDB.SETS.get(ad["set"], {}).get("name", ad["set"]))


## v0.8.8: whether the build wants a set (a custom build may not).
static func has_set(ad: Dictionary) -> bool:
	return String(ad.get("set", "")) != ""


static func lane_name(lane: String) -> String:
	return String(ItemDB.ARCHETYPES.get(lane, {}).get("name", lane))


static func keystone_name(kid: String) -> String:
	return String(ItemDB.KEYSTONES.get(kid, {}).get("name", kid))


static func fuel_name(fid: String) -> String:
	return String(FuelDB.FUELS.get(fid, {}).get("name", fid))


static func dest_name(d: String) -> String:
	return String(WorldDB.DESTINATIONS.get(d, {}).get("name", d))


static func affix_names(ad: Dictionary) -> Array:
	var out := []
	for a in ad["aff"]:
		out.append(String(ItemDB.AFFIXES.get(a, {}).get("label", a)))
	return out


## What one slot holds: {slot, kind ("lane" | "keystone"), id, name}. "tankmod" is the tank mods.
static func slot_part(ad: Dictionary, slot: String) -> Dictionary:
	if slot == key_slot(ad):
		return {"slot": slot, "kind": "keystone", "id": key_id(ad), "name": keystone_name(key_id(ad))}
	var lane: String = ad["mod"] if slot == "tankmod" else String(ad["lanes"].get(slot, ""))
	return {"slot": slot, "kind": "lane", "id": lane, "name": lane_name(lane)}


## The upgrade's exotic: {id, name, transform, text, gain, quip}, or {}.
static func upgrade(ad: Dictionary) -> Dictionary:
	var u: Dictionary = ad.get("upgrade", {})
	if u.is_empty():
		return {}
	var ex := ExoticDB.get_exotic(u["exotic"])
	if ex.is_empty():
		return {}
	var tf: Dictionary = ex["bonus"].get("transform", {})
	return {"id": u["exotic"], "name": ex["name"], "transform": String(tf.get("name", "")), "text": String(ex["bonus"]["text"]),
		"gain": float(u.get("gain", 0.0)), "quip": String(u.get("quip", "")), "fuel": ex["fuel"], "slot": ex["slot"]}


## What the stash holds, for check(): the best tier owned on each slot/lane, the keystones, and the
## slots each set has a piece in. Counts only what the current owner could wear (an order for a cat).
static func stash_summary() -> Dictionary:
	var best := {}                     # "slot/lane" -> best tier owned
	var keys := {}
	var sets := {}                     # set id -> {slot: true}
	for it in GameState.stash:
		if not GameState.available_to_owner(it):      # v0.8.2: an order for a cat counts what it could wear
			continue
		var p := ItemDB.part_def(String(it.get("base", "")))
		var slot := String(p.get("slot", ""))
		var kid := String(p.get("keystone", ""))
		if kid != "":
			keys[kid] = true
		var lane := GameState.item_lane(it)
		if lane != "":
			var k := slot + "/" + lane
			best[k] = maxi(int(best.get(k, 0)), GameState.item_tier(it))
		var sid := String(p.get("set", ""))
		if sid != "":
			if not sets.has(sid):
				sets[sid] = {}
			sets[sid][slot] = true
	return {"best": best, "keys": keys, "sets": sets}


## The parts list checked against what you own (the stash, worn parts included).
## Returns {"lines": [{slot, kind, id, name, have, tier}], "set": {have, need}, "fuels": [{id, name, have}],
##          "have": n, "total": m}. A lane counts when you own a part of that slot on that lane (any tier;
## "tier" is the best one); the set counts its pieces in different slots, up to SET_NEEDS.
## v0.8.6: pass `sum` (stash_summary()) when checking many ads against the same stash: the stash is
## read once instead of once an ad (the Showroom's list of 15 ads, ~20 ms at 500 parts, was).
static func check(ad: Dictionary, sum: Dictionary = {}) -> Dictionary:
	if sum.is_empty():
		sum = GameState.ad_summary()
	var best: Dictionary = sum["best"]
	var keys: Dictionary = sum["keys"]
	var set_slots: Dictionary = (sum["sets"] as Dictionary).get(String(ad["set"]), {})
	var lines := []
	var have := 0
	for slot in ItemDB.SLOTS + ["tankmod"]:
		var sp := slot_part(ad, slot)
		if sp["kind"] == "keystone":
			sp["have"] = keys.has(sp["id"])
			sp["tier"] = 0
		else:
			var t := int(best.get(slot + "/" + String(sp["id"]), 0))
			sp["have"] = t > 0
			sp["tier"] = t
		if sp["have"]:
			have += 1
		lines.append(sp)
	var sh := mini(set_slots.size(), SET_NEEDS) if has_set(ad) else 0
	if sh >= SET_NEEDS:
		have += 1
	var fuels := []
	for f in ad["fuels"]:
		var fh := GameState.fuel_built(f)
		fuels.append({"id": f, "name": fuel_name(f), "have": fh})
		if fh:
			have += 1
	return {"lines": lines, "set": {"have": sh, "need": SET_NEEDS if has_set(ad) else 0}, "fuels": fuels, "have": have,
		"total": lines.size() + (1 if has_set(ad) else 0) + fuels.size()}


## A one-line spec, for logs and the guide.
static func spec_text(ad: Dictionary) -> String:
	var bits := PackedStringArray()
	for slot in ItemDB.SLOTS + ["tankmod"]:
		var sp := slot_part(ad, slot)
		bits.append("%s %s%s" % [ItemDB.SLOT_NAMES.get(slot, "Tank mod"), sp["name"], " (keystone)" if sp["kind"] == "keystone" else ""])
	return ", ".join(bits)
