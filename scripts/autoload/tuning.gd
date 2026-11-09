extends Node
## v0.7.7: the in-game BALANCE menu's numbers (the Tuning autoload). Each knob sets one of
## Balance's static vars; 1.0 (or the shipped value) is the game as designed. They are saved
## in user://balance.cfg, apart from the save and the settings, so each build keeps its own;
## a locked knob can't be changed (or reset) until it's unlocked. Every change is written to
## the debug log ("BALANCE"), the career journal and each run's start line, so a play
## session's numbers can be read back.

signal changed

const PATH := "user://balance.cfg"
const LOG_DELAY := 1.5               # a slider drag logs once, when it stops

## id, label, group, Balance var (craft costs: "CRAFT_COST_TUNE:<currency>"), min, max, step,
## shipped value, format ("x" multiplier, "pct" share, "min" minutes, "lv" levels, "n" a count), tooltip.
const KNOBS := [
	["density", "Enemy density", "ENEMIES", "TUNE_DENSITY", 0.25, 2.0, 0.05, 1.0, "x", "How many mutants spawn, times this (on top of the wave sizes below)."],
	["tough", "Enemy toughness", "ENEMIES", "TUNE_TOUGH", 0.25, 4.0, 0.05, 1.0, "x", "Every mutant's health, armor and shields."],
	["speed", "Enemy speed", "ENEMIES", "TUNE_SPEED", 0.5, 2.0, 0.05, 1.0, "x", "How fast mutants walk."],
	["elites", "Elite chance", "ENEMIES", "TUNE_ELITES", 0.0, 4.0, 0.1, 1.0, "x", "How often a mutant spawns as an elite."],
	["bosses", "Boss beat (0 = no bosses)", "ENEMIES", "TUNE_BOSSES", 0.0, 4.0, 0.1, 1.0, "x", "How often a map boss comes: x1 = every 5 threat levels a run reaches, x2 = every 2 or 3 (v0.9.18). 0 turns bosses off."],
	["boss_tough", "Boss toughness", "ENEMIES", "TUNE_BOSS_TOUGH", 0.25, 4.0, 0.05, 1.0, "x", "A map boss's health, armor and shields."],
	["reactions", "Fuel reactions (0 = off)", "ENEMIES", "TUNE_REACTIONS", 0.0, 3.0, 0.05, 1.0, "x", "How strong every fuel reaction is (v0.9.4): a different fuel landing on a burning mutant sets off the burning fuel's reaction. 0 turns them off."],
	# v0.9.2: reworded (the numbers are the same): a wave's size as a share of a full crowd, and how
	# much of the missing mutants' health the ones that do come carry
	["wave_start", "Wave size at threat 0 (% of a full crowd)", "WAVES", "WAVE_SHARE_START", 0.3, 1.0, 0.05, 0.8, "pct",
		"How many mutants a wave sends at threat 0, as a share of a full crowd (100% = everyone). It slides to the next number by threat 12. Fewer mutants come tougher: see the third number."],
	["wave_end", "Wave size from threat 12 on (% of a full crowd)", "WAVES", "WAVE_SHARE_END", 0.3, 1.0, 0.05, 0.6, "pct",
		"How many mutants a wave sends from threat 12 up, as a share of a full crowd (100% = everyone)."],
	["wave_exp", "Fewer mutants, tougher mutants (how much)", "WAVES", "WAVE_TOUGH_EXP", 0.0, 1.5, 0.05, 0.3, "x1",
		"When a wave is smaller than a full crowd, how much tougher each mutant in it is, on a scale where 0 = not at all and 1.00 = all the missing mutants' health and armor shared out among the ones that came. 0.30 kept every kit at the same depth in the lab (v0.7.7); v0.9.10 tried 0.85 and v0.9.13 went back."],
	["start_gap", "START THREAT dial: how far below your best", "WAVES", "START_THREAT_GAP", 0.0, 15.0, 1.0, 3.0, "lv",
		"How many threat levels below your best at a destination its START THREAT dial lets a run begin (v0.9.25: 3, with a warm-up wave worth double meat for the first level; 7 before)."],
	["rep", "Reputation rate", "MARKET", "TUNE_REP", 0.25, 5.0, 0.05, 1.0, "x", "Every reputation gain: fights, crew trips and sales."],
	["sell", "Counter speed", "MARKET", "TUNE_SELL", 0.25, 5.0, 0.05, 1.0, "x", "How fast the truck's counter sells."],
	["price", "Meat price", "MARKET", "TUNE_PRICE", 0.25, 3.0, 0.05, 1.0, "x", "What every cut sells for."],
	["glut", "Glut after (minutes of selling)", "MARKET", "GLUT_MINUTES", 1.0, 60.0, 1.0, 10.0, "min", "Past this much selling waiting on the counter, it sells faster at a discount."],
	# v0.9.12: faction contracts
	["contract_minutes", "Faction contracts: minutes to the next", "MARKET", "CONTRACT_MINUTES", 1.0, 240.0, 1.0, 5.0, "min", "How long after you deliver a faction's contract its next one comes."],
	# v0.9.10: the Mystery Meat Farm
	["farm_cuts", "Mystery Meat Farm: cuts a harvest", "MEAT FARM", "MEAT_FARM_CUTS", 0.0, 1000.0, 10.0, 100.0, "n", "How many raw (unsauced) cuts the Mystery Meat Farm grows each harvest. 0 stops it."],
	["farm_minutes", "Mystery Meat Farm: minutes a harvest", "MEAT FARM", "MEAT_FARM_MINUTES", 1.0, 60.0, 1.0, 5.0, "min", "How long the Mystery Meat Farm takes to grow a harvest."],
	["craft_cash", "Crafting cost: Energy Sprinkles", "CRAFTING", "CRAFT_COST_TUNE:cash", 0.0, 4.0, 0.05, 1.0, "x", "Crafting parts and set pieces, and buying blueprints."],
	["craft_scrap", "Crafting cost: Scrap Metal", "CRAFTING", "CRAFT_COST_TUNE:scrap", 0.0, 4.0, 0.05, 1.0, "x", ""],
	["craft_bits", "Crafting cost: Mutant Bits", "CRAFTING", "CRAFT_COST_TUNE:bits", 0.0, 4.0, 0.05, 1.0, "x", ""],
	["craft_chem", "Crafting cost: Chemicals", "CRAFTING", "CRAFT_COST_TUNE:chem", 0.0, 4.0, 0.05, 1.0, "x", ""],
	["craft_shards", "Crafting cost: Blueprint Shards", "CRAFTING", "CRAFT_COST_TUNE:shards", 0.0, 4.0, 0.05, 1.0, "x", "Includes set blueprints."],
	["craft_mutagen", "Crafting cost: Mutagen", "CRAFTING", "CRAFT_COST_TUNE:mutagen", 0.0, 4.0, 0.05, 1.0, "x", ""],
	# v0.7.8: exotic parts
	["exotic_favor", "Exotic blueprints: favor price", "EXOTICS", "EXOTIC_FAVOR_TUNE", 0.0, 4.0, 0.05, 1.0, "x", "What an exotic blueprint costs in faction favor."],
	["craft_exo_tallow", "Crafting cost: Tallow Brick", "EXOTICS", "CRAFT_COST_TUNE:exo_tallow", 0.0, 4.0, 0.05, 1.0, "x", "Rendered Lard's exotic material (the Outskirts)."],
	["craft_exo_amber", "Crafting cost: Napalm Amber", "EXOTICS", "CRAFT_COST_TUNE:exo_amber", 0.0, 4.0, 0.05, 1.0, "x", "Swamp Napalm's exotic material (the Sewer Delta)."],
	["craft_exo_slag", "Crafting cost: Slag Heart", "EXOTICS", "CRAFT_COST_TUNE:exo_slag", 0.0, 4.0, 0.05, 1.0, "x", "Thermite Slurry's exotic material (the Rust Flats)."],
	["craft_exo_crystal", "Crafting cost: Ion Crystal", "EXOTICS", "CRAFT_COST_TUNE:exo_crystal", 0.0, 4.0, 0.05, 1.0, "x", "Ion Gel's exotic material (the Glow Crater)."],
	["craft_exo_copper", "Crafting cost: Still Copper", "EXOTICS", "CRAFT_COST_TUNE:exo_copper", 0.0, 4.0, 0.05, 1.0, "x", "Rocket Hooch's exotic material (the Rust Flats)."],
	["craft_exo_isotope", "Crafting cost: Isotope Seed", "EXOTICS", "CRAFT_COST_TUNE:exo_isotope", 0.0, 4.0, 0.05, 1.0, "x", "Rad Syrup's exotic material (the Glow Crater)."],
	["craft_exo_crackling", "Crafting cost: Crackling", "EXOTICS", "CRAFT_COST_TUNE:exo_crackling", 0.0, 4.0, 0.05, 1.0, "x", "Fryer Oil's exotic material (the Sewer Delta)."],
]

var values := {}                     # id -> value
var locked := {}                     # id -> true
var _log_timer: Timer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for k in KNOBS:
		values[k[0]] = float(k[7])
	_log_timer = Timer.new()
	_log_timer.one_shot = true
	_log_timer.timeout.connect(_log_now)
	add_child(_log_timer)
	var cf := ConfigFile.new()
	if cf.load(PATH) == OK:
		read_config(cf)
	apply()


func knob(id: String) -> Array:
	for k in KNOBS:
		if k[0] == id:
			return k
	return []


func read_config(cf: ConfigFile) -> void:
	for k in KNOBS:
		values[k[0]] = clampf(float(cf.get_value("balance", k[0], k[7])), float(k[4]), float(k[5]))
		if bool(cf.get_value("locked", k[0], false)):
			locked[k[0]] = true
		else:
			locked.erase(k[0])


func save() -> void:
	var cf := ConfigFile.new()
	for k in KNOBS:
		cf.set_value("balance", k[0], values[k[0]])
		if locked.has(k[0]):
			cf.set_value("locked", k[0], true)
	cf.save(PATH)


## Writes every knob into Balance's static vars.
func apply() -> void:
	var bal: GDScript = load("res://scripts/data/balance.gd")
	var craft := {}
	for k in KNOBS:
		var v := float(values[k[0]])
		var target: String = k[3]
		if target.begins_with("CRAFT_COST_TUNE:"):
			craft[target.get_slice(":", 1)] = v
		elif bal.get(target) is int:
			bal.set(target, int(round(v)))
		else:
			bal.set(target, v)
	Balance.CRAFT_COST_TUNE = craft


func value(id: String) -> float:
	return float(values.get(id, 1.0))


func is_locked(id: String) -> bool:
	return locked.has(id)


## False when the knob is locked (nothing changes).
func set_value(id: String, v: float) -> bool:
	var k := knob(id)
	if k.is_empty() or is_locked(id):
		return false
	v = clampf(snappedf(v, float(k[6])), float(k[4]), float(k[5]))
	if is_equal_approx(v, float(values[id])):
		return true
	values[id] = v
	apply()
	save()
	_log_timer.start(LOG_DELAY)
	changed.emit()
	return true


func set_locked(id: String, on: bool) -> void:
	if knob(id).is_empty():
		return
	if on:
		locked[id] = true
	else:
		locked.erase(id)
	save()
	DebugLog.event("BALANCE", "%s %s" % ["locked" if on else "unlocked", String(knob(id)[1]).to_lower()])
	changed.emit()


## v0.9.2: lock or unlock every knob at once (LOCK ALL / UNLOCK ALL).
func set_all_locked(on: bool) -> void:
	for k in KNOBS:
		if on:
			locked[k[0]] = true
		else:
			locked.erase(k[0])
	save()
	DebugLog.event("BALANCE", "%s every number" % ("locked" if on else "unlocked"))
	changed.emit()


func all_locked() -> bool:
	for k in KNOBS:
		if not locked.has(k[0]):
			return false
	return true


func reset(id: String) -> void:
	var k := knob(id)
	if not k.is_empty():
		set_value(id, float(k[7]))


## Every unlocked knob back to the shipped value.
func reset_all() -> void:
	for k in KNOBS:
		if not is_locked(k[0]):
			values[k[0]] = float(k[7])
	apply()
	save()
	_log_timer.start(0.05)
	changed.emit()


func is_default(id: String) -> bool:
	var k := knob(id)
	return k.is_empty() or is_equal_approx(float(values[id]), float(k[7]))


func all_default() -> bool:
	for k in KNOBS:
		if not is_default(k[0]):
			return false
	return true


static func fmt(k: Array, v: float) -> String:
	match String(k[8]):
		"pct":
			return "%d%%" % int(round(v * 100.0))
		"min":
			return "%d MIN" % int(round(v))
		"lv", "n":
			return "%d" % int(round(v))
		"x1":
			return "%.2f" % v
	return "x%.2f" % v


## "as shipped", or every changed knob: "enemy density x0.80, meat price x1.20 (locked)".
func text() -> String:
	if all_default():
		return "as shipped"
	var out := PackedStringArray()
	for k in KNOBS:
		if not is_default(k[0]):
			out.append("%s %s%s" % [String(k[1]).to_lower(), fmt(k, value(k[0])), " (locked)" if is_locked(k[0]) else ""])
	return ", ".join(out)


func _log_now() -> void:
	DebugLog.event("BALANCE", text())
	if GameState.has_method("journal"):
		GameState.journal("BALANCE", text())
