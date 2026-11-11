class_name ItemDB
extends RefCounted
## Flamethrower parts, armour, qualities, affixes and behaviours.
## Set pieces live in set_db.gd but behave like parts (see part_def()).

const SLOTS := ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
const SLOT_NAMES := {
	"line": "Fuel Line", "nozzle": "Nozzle", "chassis": "Tank Chassis", "pump": "Pump",
	"igniter": "Igniter", "filter": "Filter", "shroud": "Shroud & Grip",
	"armor": "Armor", "tank": "Tank",
}
const SLOT_ICONS := {
	"line": "icon_line", "nozzle": "icon_nozzle", "chassis": "icon_chassis", "pump": "icon_pump",
	"igniter": "icon_igniter", "filter": "icon_filter", "shroud": "icon_shroud",
	"armor": "icon_armor", "tank": "icon_fuel",
}
const SLOT_STAT := {
	"line": "flow", "nozzle": "range", "chassis": "mounts", "pump": "pressure", "igniter": "burn_pct",
	"filter": "potency_pct", "shroud": "heat_cap",
}
## Which material a slot's crafting leans on.
const SLOT_MATERIAL := {
	"line": "bits", "nozzle": "bits", "chassis": "scrap", "pump": "scrap", "igniter": "chem",
	"filter": "chem", "shroud": "scrap",
}
const TIER_MATERIAL_COST := [1, 6, 15, 35, 80, 180]     # v0.9.28: T5

## cost = cash; tier sets the material cost and salvage depth.
## (A static var rather than a const so the balance lab can try new numbers in memory.)
static var PARTS: Dictionary = {
	# T0 starters. Every other part is built at load time from an archetype lane
	# (res://content/archetypes/) and the tier table (res://content/tiers.tres):
	# id "<slot>_<lane>_t<tier>", e.g. line_gusher_t3. Keystones are "key_<id>".
	"line_hose":      {"slot": "line", "name": "Garden Hose", "flow": 8.0, "cost": 60, "tier": 0, "hose": "5f8a3a", "hose_w": 3.0, "desc": "Green, cracked, smells like the old world."},
	"nozzle_bell":    {"slot": "nozzle", "name": "Rusty Bell", "cone": 24.0, "range": 360.0, "cost": 40, "tier": 0, "art": "part_nozzle_bell", "desc": "A trumpet bell, mostly."},
	"chassis_strap":  {"slot": "chassis", "name": "Strap Frame", "mounts": 1, "cost": 50, "tier": 0, "art": "part_chassis_strap", "desc": "Belts and hope. One tank."},
	"pump_hand":      {"slot": "pump", "name": "Hand Pump", "pressure": 0.0, "cost": 40, "tier": 0, "art": "part_pump_hand", "desc": "You squeeze, it squirts."},
	"igniter_spark":  {"slot": "igniter", "name": "Spark Plug", "burn_pct": 0.05, "cost": 40, "tier": 0, "art": "part_igniter_spark", "desc": "Click. Click. Whoomph."},
	"filter_sock":    {"slot": "filter", "name": "Sock Filter", "potency_pct": 0.03, "cost": 40, "tier": 0, "art": "part_filter_sock", "desc": "It was a sock. It is still a sock."},
	"shroud_tape":    {"slot": "shroud", "name": "Duct-Tape Grip", "heat_cap": 100.0, "cool": 25.0, "cost": 40, "tier": 0, "art": "part_shroud_tape", "desc": "Insulation, technically."},
}
const STARTER_IDS := ["line_hose", "nozzle_bell", "chassis_strap", "pump_hand", "igniter_spark", "filter_sock", "shroud_tape"]

## Archetype lanes and keystones, filled by the Content autoload:
##   ARCHETYPES[lane id] = {slot, name, feeds, plays_like, benefit, drawback, tier_names, art, primary_mult,
##                          mounts_set, lines: [{stat, amount, step, benefit}], mechanics}
##   KEYSTONES[id] = {slot, name, rule, cost_text, lines, mechanics, min_threat, weight, part}
static var ARCHETYPES: Dictionary = {}
static var KEYSTONES: Dictionary = {}
## The tier table (res://content/tiers.tres): every slot's baseline numbers at T1-T4.
static var TIERS: TierTable = null

## v0.3 part ids and the v0.4 part each one becomes when an old save loads (decision 10).
const RETIRED := {
	# v0.9.34: three keystones replaced, slot for slot
	"key_afterburner": "key_reaction_chamber", "key_blood_line": "key_can_opener", "key_backdraft_ring": "key_feeding_frenzy",
	"line_braided": "line_gusher_t1", "line_firehose": "line_gusher_t2", "line_artery": "line_gusher_t3", "line_sewer": "line_gusher_t4",
	"nozzle_pinhole": "nozzle_lance_t1", "nozzle_fan": "nozzle_fan_t1", "nozzle_blower": "nozzle_bloom_t2", "nozzle_shower": "nozzle_bloom_t3",
	"chassis_twin": "chassis_carousel_t2", "chassis_triple": "chassis_rack_t3",
	"pump_bilge": "pump_booster_t1", "pump_turbo": "pump_booster_t3",
	"igniter_flare": "igniter_smoulder_t1", "igniter_arc": "igniter_smoulder_t3",
	"filter_charcoal": "filter_distiller_t1", "filter_centrifuge": "filter_distiller_t3",
	"shroud_radiator": "shroud_heatsink_t1", "shroud_cryo": "shroud_insulated_t3",
}

const ARMORS := {
	"armor_none":   {"name": "Bare Bristles", "pool": 0.0, "regen": 0.0, "cost": 0, "desc": "Just a pig and his apron."},
	"armor_poncho": {"name": "Bottlecap Poncho", "pool": 2.0, "regen": 2.0, "cost": 180, "desc": "Jingles. Recovers fast."},
	"armor_hubcap": {"name": "Hubcap Vest", "pool": 4.0, "regen": 1.0, "cost": 420, "desc": "Four hubcaps and a prayer."},
	"armor_tire":   {"name": "Tire-Rubber Plate", "pool": 7.0, "regen": 0.45, "cost": 950, "desc": "Thick, slow to patch."},
	"armor_fridge": {"name": "Fridge-Door Cuirass", "pool": 10.0, "regen": 0.2, "cost": 2200, "desc": "The maximum. Takes forever to re-seat."},
}

## v0.9.24 (the parts): a part's power is its tier (T1 to T4, with a half-step "+"); its rarity is how
## many affixes it rolled (Scavenged 0, Tuned 1, Mutated 2, Malevolent 3) and how strong they roll.
## Junk is retired (index 0 stays so old saves' numbers still index; it never rolls and loads as
## Scavenged). mult is 1 everywhere: a Malevolent T3 never beats a plain T4 on main stat.
const QUALITIES := [
	{"name": "Junk",       "mult": 1.00, "affixes": [0, 0], "power": 0.8,  "color": "8d8577", "weight": 0.0,  "shift": 0.0},
	{"name": "Scavenged",  "mult": 1.00, "affixes": [0, 0], "power": 0.8,  "color": "d8cfb8", "weight": 75.0, "shift": -9.0},
	{"name": "Tuned",      "mult": 1.00, "affixes": [1, 1], "power": 1.0,  "color": "6fd06a", "weight": 20.0, "shift": 5.0},
	{"name": "Mutated",    "mult": 1.00, "affixes": [2, 2], "power": 1.25, "color": "c070ff", "weight": 4.5,  "shift": 3.0},
	{"name": "Malevolent", "mult": 1.00, "affixes": [3, 3], "power": 1.6,  "color": "ff5a2a", "weight": 0.5,  "shift": 1.0},
]
## The half-step: a "+" part's main stat and lane benefits sit halfway to the next tier's baseline
## (T4 uses the T3 to T4 step), at most this much over its tier's; see half_step().
const PLUS_MULT := 1.25
## A tier's "+" parts drop from this many levels past the tier's unlock, every one of them three
## levels later; crafting rolls it by the Workbench's level (see GameState._roll_plus).
const PLUS_FROM := 3

## Stats that affixes and set bonuses can raise. fmt = automatic text
## (%d gets the value as a whole percent for pct stats). per_fuel = false
## means the stat only works when it applies to every fuel.
const STATS := {
	"flow_pct":        {"label": "Flow", "fmt": "+%d%% flow", "pct": true, "per_fuel": false, "desc": "More fuel units per second (more stacks, more heat)."},
	"potency_pct":     {"label": "Stack damage", "fmt": "+%d%% stack damage", "pct": true, "per_fuel": true, "desc": "Each burn stack hits harder."},
	"burn_pct":        {"label": "Burn duration", "fmt": "+%d%% burn duration", "pct": true, "per_fuel": true, "desc": "Stacks last longer before expiring."},
	"capacity_pct":    {"label": "Tank capacity", "fmt": "+%d%% tank capacity", "pct": true, "per_fuel": true, "desc": "Bigger tank."},
	"regen_flat":      {"label": "Fuel regen", "fmt": "+%.1f fuel regen/s", "pct": false, "per_fuel": true, "desc": "Fuel units refilled per second."},
	"heat_pct":        {"label": "Heat", "fmt": "%+d%% heat", "pct": true, "per_fuel": true, "desc": "Heat per unit fired. Negative = cooler."},
	"mult_armor_pct":  {"label": "Vs armor", "fmt": "+%d%% vs armor", "pct": true, "per_fuel": true, "desc": "Damage multiplier against armor."},
	"mult_shield_pct": {"label": "Vs shields", "fmt": "+%d%% vs shields", "pct": true, "per_fuel": true, "desc": "Damage multiplier against shields."},
	"breaker_pct":     {"label": "Vs shields + armor", "fmt": "+%d%% vs shields and armor", "pct": true, "per_fuel": true, "desc": "Damage multiplier against both shields and armor."},
	# v0.4: lane stats
	"mult_health_pct": {"label": "Vs health", "fmt": "%+d%% vs health", "pct": true, "per_fuel": true, "desc": "Damage multiplier against health."},
	"cone_pct":        {"label": "Cone", "fmt": "%+d%% cone width", "pct": true, "per_fuel": false, "desc": "Wider (or narrower) flame cone."},
	"range_pct":       {"label": "Range", "fmt": "%+d%% range", "pct": true, "per_fuel": false, "desc": "Longer (or shorter) flame reach."},
	"heat_cap_pct":    {"label": "Heat cap", "fmt": "%+d%% heat cap", "pct": true, "per_fuel": false, "desc": "How much heat the gun holds before it overheats."},
	"cool_pct":        {"label": "Cooling", "fmt": "%+d%% cooling", "pct": true, "per_fuel": false, "desc": "Heat shed per second."},
	"regen_pct":       {"label": "Fuel regen", "fmt": "%+d%% fuel regen", "pct": true, "per_fuel": true, "desc": "Multiplies the tank's refill rate."},
	"swap_pct":        {"label": "Swap time", "fmt": "%+d%% swap time", "pct": true, "per_fuel": false, "desc": "Time to swap tanks. Negative = faster."},
	"mounts_flat":     {"label": "Tank mounts", "fmt": "+%d tank mount", "pct": false, "per_fuel": false, "desc": "Extra tank mounts on any chassis (up to 4)."},
	# v0.9.4: fuel reactions
	"react_pct":       {"label": "Reaction power", "fmt": "+%d%% reaction power", "pct": true, "per_fuel": true, "desc": "Fuel reactions are stronger: the reaction a burning fuel sets off when another fuel lands, and the combos."},
	# v0.9.9: conditional stack damage (affixes and sets), and the merged heat affix
	"hot_pct":         {"label": "Damage when hot", "fmt": "+%d%% stack damage above 50%% heat", "pct": true, "per_fuel": true, "desc": "Extra stack damage while the gun is above 50% heat."},
	"far_pct":         {"label": "Long-range damage", "fmt": "+%d%% stack damage beyond 300 px", "pct": true, "per_fuel": true, "desc": "Extra stack damage on mutants beyond 300 px."},
	"elite_pct":       {"label": "Vs elites", "fmt": "+%d%% vs elites and bosses", "pct": true, "per_fuel": true, "desc": "Extra stack damage on elites and bosses."},
	"close_pct":       {"label": "Close-range damage", "fmt": "+%d%% stack damage within 220 px", "pct": true, "per_fuel": true, "desc": "Extra stack damage on mutants within 220 px of the muzzle."},
	"cooled_pct":      {"label": "Cooler", "fmt": "-%d%% heat and +%d%% cooling", "pct": true, "per_fuel": false, "desc": "Less heat per unit, and more heat shed per second (the same share of each)."},
}

## Part effects are content files in res://content/effects/ (see
## CONTENT_GUIDE.md). The Content autoload loads them into these tables at
## startup, in the shapes the rest of the game reads:
##   AFFIXES[id]   = {label, stat, min, max, fmt, pct, fuel?, weight, min_quality}
##   BEHAVIORS[id] = {label, desc, mechanics: {key: value}, weight, min_quality}
static var AFFIXES: Dictionary = {}
static var BEHAVIORS: Dictionary = {}

const STARTER_PARTS := ["line_hose", "nozzle_bell", "chassis_strap", "pump_hand", "igniter_spark", "filter_sock", "shroud_tape"]
const STARTER_ARMOR := "armor_none"


## Part or set-piece definition by base id.
static func part_def(base: String) -> Dictionary:
	if PARTS.has(base):
		return PARTS[base]
	if SetDB.PIECES.has(base):
		return SetDB.PIECES[base]
	if base.begins_with("exo_"):                 # v0.7.8: exotic parts
		return ExoticDB.part(base)
	if RETIRED.has(base) and PARTS.has(RETIRED[base]):
		return PARTS[RETIRED[base]]
	return {}


## Lane ids for a slot, in file order.
## The half-step's multiplier for a slot at a tier: 1 + half the step to the next tier's main stat
## (a chassis: its tank capacity), capped at PLUS_MULT. A plain next tier always beats it.
static func half_step(slot: String, tier: int) -> float:
	var t := clampi(tier, 1, 3)                     # (T4 takes the T3 to T4 step)
	if tier >= 5:
		t = 4                                       # v0.9.28: T5 takes the T4 to T5 step
	var ratio := 1.0
	if slot == "chassis":
		ratio = float(Balance.CHASSIS_CAPACITY[t + 1]) / maxf(0.01, float(Balance.CHASSIS_CAPACITY[t]))     # (the bonus the half-step multiplies)
	elif TIERS != null and SLOT_STAT.has(slot):
		var stat := String(SLOT_STAT[slot])
		var a := float(TIERS.baseline(slot, t).get(stat, 0.0))
		var b := float(TIERS.baseline(slot, t + 1).get(stat, 0.0))
		if a > 0.0 and b > a:
			ratio = b / a
	return minf(PLUS_MULT, 1.0 + (ratio - 1.0) * 0.5)


static func lanes_for_slot(slot: String) -> Array:
	var out := []
	for id in ARCHETYPES:
		if ARCHETYPES[id]["slot"] == slot:
			out.append(id)
	return out


## The part id of a lane at a tier (1-5).
static func lane_part(lane: String, tier: int) -> String:
	if not ARCHETYPES.has(lane):
		return ""
	return "%s_%s_t%d" % [ARCHETYPES[lane]["slot"], lane, clampi(tier, 1, TierTable.TOP)]


static func parts_for_slot(slot: String) -> Array:
	var out := []
	for id in PARTS:
		if PARTS[id]["slot"] == slot and not PARTS[id].has("keystone"):
			out.append(id)
	out.sort_custom(func(a, b): return int(PARTS[a]["tier"]) < int(PARTS[b]["tier"]) if int(PARTS[a]["tier"]) != int(PARTS[b]["tier"]) else String(PARTS[a].get("lane", "")) < String(PARTS[b].get("lane", "")))
	return out


## The strong end of an affix's roll range: max for "+x%" affixes, min for
## "-x% heat" style ones whose min is the bigger reduction.
## An affix's text for a value (v0.9.9: a format with two %d, like Cooled's, gets the value twice).
static func affix_fmt(ad: Dictionary, value: float) -> String:
	var f: String = ad.get("fmt", "%s")
	if bool(ad.get("pct", false)):
		var v := int(round(value * 100.0))
		return f % [absi(v), absi(v)] if f.count("%d") == 2 else f % v
	return f % value


static func affix_best(id: String) -> float:
	var ad: Dictionary = AFFIXES.get(id, {})
	if ad.is_empty():
		return 0.0
	return float(ad["min"]) if absf(float(ad["min"])) > absf(float(ad["max"])) else float(ad["max"])


static func affix_worst(id: String) -> float:
	var ad: Dictionary = AFFIXES.get(id, {})
	if ad.is_empty():
		return 0.0
	return float(ad["max"]) if absf(float(ad["min"])) > absf(float(ad["max"])) else float(ad["min"])


static func quality_color(q: int) -> Color:
	return Color(QUALITIES[clampi(q, 0, QUALITIES.size() - 1)]["color"])


## v0.6.8: a part's name is coloured by its tier (T0 starter grey, T1 white, T2 green,
## T3 purple, T4 gold); set pieces are teal whatever their tier. Quality keeps its own
## colours for the quality word.
const TIER_COLORS := ["a8a090", "f4f1e8", "6fe06a", "c58cff", "ffc93a", "ff7a3a"]     # v0.9.28: T5 gold-red
const SET_PIECE_COLOR := "3fd6b4"
const EXOTIC_COLOR := "ff6ad5"              # v0.7.8: exotic parts
const PIP_ON := "7be05a"                 # tier pips: filled
const PIP_OFF := "3b3631"                # tier pips: empty


static func tier_color(tier: int) -> Color:
	return Color(TIER_COLORS[clampi(tier, 0, TIER_COLORS.size() - 1)])


static func material_cost(base: String) -> Dictionary:
	var p := part_def(base)
	var slot: String = p.get("slot", "line")
	var amount: int = TIER_MATERIAL_COST[clampi(int(p.get("tier", 0)), 0, TIER_MATERIAL_COST.size() - 1)]
	return {SLOT_MATERIAL.get(slot, "scrap"): amount}
