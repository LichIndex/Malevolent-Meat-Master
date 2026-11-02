extends Node
## Persistent between-run state: secured funds, stash, loadout, upgrades.
## Also turns the equipped loadout into the final combat numbers for a run.

signal changed

const SAVE_PATH := "user://meatmaster_save.json"
const SAVE_VERSION := 1

var funds: int = 0
var stash: Array = []                                   # crafted / found parts
var equipped := {"line": 0, "tank": 0, "nozzle": 0}     # slot -> item uid
var fuel_id: String = ItemDB.STARTER_FUEL
var armor_id: String = ItemDB.STARTER_ARMOR
var owned_fuels: Array = [ItemDB.STARTER_FUEL]
var owned_armors: Array = [ItemDB.STARTER_ARMOR]
var upgrades := {"still": 0, "bench": 0, "butcher": 0}
var stats := {"runs": 0, "extractions": 0, "deaths": 0, "best_threat": 0,
			  "best_time": 0.0, "lifetime_earned": 0, "best_haul": 0, "kills": 0}
var next_uid: int = 1
var last_run: Dictionary = {}                           # summary shown in the hub
var save_path: String = SAVE_PATH                       # tests point this elsewhere

var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	if not load_game():
		new_game()


# ======================================================================= save
func new_game() -> void:
	funds = 0
	stash.clear()
	next_uid = 1
	upgrades = {"still": 0, "bench": 0, "butcher": 0}
	stats = {"runs": 0, "extractions": 0, "deaths": 0, "best_threat": 0,
			 "best_time": 0.0, "lifetime_earned": 0, "best_haul": 0, "kills": 0}
	owned_fuels = [ItemDB.STARTER_FUEL]
	owned_armors = [ItemDB.STARTER_ARMOR]
	fuel_id = ItemDB.STARTER_FUEL
	armor_id = ItemDB.STARTER_ARMOR
	last_run = {}
	for base in ItemDB.STARTER_PARTS:
		var it := make_item(base, 1, [])
		stash.append(it)
		equipped[ItemDB.PARTS[base]["slot"]] = it["uid"]
	save_game()
	changed.emit()


func save_game() -> void:
	var data := {
		"version": SAVE_VERSION, "funds": funds, "stash": stash, "equipped": equipped,
		"fuel_id": fuel_id, "armor_id": armor_id, "owned_fuels": owned_fuels,
		"owned_armors": owned_armors, "upgrades": upgrades, "stats": stats, "next_uid": next_uid,
	}
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))


func load_game() -> bool:
	if not FileAccess.file_exists(save_path):
		return false
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return false
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return false
	funds = int(data.get("funds", 0))
	next_uid = int(data.get("next_uid", 1))
	stash.clear()
	for raw in data.get("stash", []):
		if not ItemDB.PARTS.has(raw.get("base", "")):
			continue
		var affixes := []
		for a in raw.get("affixes", []):
			if ItemDB.AFFIXES.has(a.get("id", "")):
				affixes.append({"id": a["id"], "value": float(a["value"])})
		stash.append({"uid": int(raw["uid"]), "base": raw["base"], "quality": int(raw.get("quality", 1)),
					  "affixes": affixes, "found": bool(raw.get("found", false))})
	var eq: Dictionary = data.get("equipped", {})
	for slot in ItemDB.SLOTS:
		equipped[slot] = int(eq.get(slot, 0))
	owned_fuels = _valid_ids(data.get("owned_fuels", []), ItemDB.FUELS, ItemDB.STARTER_FUEL)
	owned_armors = _valid_ids(data.get("owned_armors", []), ItemDB.ARMORS, ItemDB.STARTER_ARMOR)
	fuel_id = data.get("fuel_id", ItemDB.STARTER_FUEL)
	if not owned_fuels.has(fuel_id):
		fuel_id = ItemDB.STARTER_FUEL
	armor_id = data.get("armor_id", ItemDB.STARTER_ARMOR)
	if not owned_armors.has(armor_id):
		armor_id = ItemDB.STARTER_ARMOR
	var up: Dictionary = data.get("upgrades", {})
	for k in upgrades:
		upgrades[k] = int(up.get(k, 0))
	var st: Dictionary = data.get("stats", {})
	for k in stats:
		if st.has(k):
			stats[k] = st[k]
	_repair_loadout()
	return true


func _valid_ids(list: Array, table: Dictionary, starter: String) -> Array:
	var out := [starter]
	for id in list:
		if table.has(id) and not out.has(id):
			out.append(id)
	return out


func _repair_loadout() -> void:
	# make sure every slot holds a real item (falls back to a fresh starter part)
	for slot in ItemDB.SLOTS:
		var it := find_item(equipped[slot])
		if it.is_empty() or ItemDB.PARTS[it["base"]]["slot"] != slot:
			var base: String = ""
			for b in ItemDB.STARTER_PARTS:
				if ItemDB.PARTS[b]["slot"] == slot:
					base = b
			var fresh := make_item(base, 1, [])
			stash.append(fresh)
			equipped[slot] = fresh["uid"]


# ======================================================================= items
func make_item(base: String, quality: int, affixes: Array, found := false) -> Dictionary:
	var it := {"uid": next_uid, "base": base, "quality": quality, "affixes": affixes, "found": found}
	next_uid += 1
	return it


func find_item(uid: int) -> Dictionary:
	for it in stash:
		if it["uid"] == uid:
			return it
	return {}


func is_equipped(uid: int) -> bool:
	return equipped.values().has(uid)


func roll_quality(level: float) -> int:
	var weights := []
	var total := 0.0
	for q in ItemDB.QUALITIES:
		var w := maxf(0.0, q["weight"] + q["shift"] * level)
		weights.append(w)
		total += w
	var r := rng.randf() * total
	for i in weights.size():
		r -= weights[i]
		if r <= 0.0:
			return i
	return weights.size() - 1


func roll_part(base: String, bonus_level: float = 0.0) -> Dictionary:
	var q := roll_quality(float(upgrades["bench"]) + bonus_level)
	var qd: Dictionary = ItemDB.QUALITIES[q]
	var span: Array = qd["affixes"]
	var n := rng.randi_range(span[0], span[1])
	var ids: Array = ItemDB.AFFIXES.keys()
	ids.shuffle()
	var affixes := []
	for i in mini(n, ids.size()):
		var ad: Dictionary = ItemDB.AFFIXES[ids[i]]
		var v: float = lerpf(ad["min"], ad["max"], rng.randf()) * qd["power"]
		affixes.append({"id": ids[i], "value": snappedf(v, 0.01)})
	return make_item(base, q, affixes)


func random_salvage(threat: float) -> Dictionary:
	# deeper threat -> pricier parts and better quality
	var pool := []
	var max_tier := clampi(int(threat / 3.0) + 1, 1, 4)
	for id in ItemDB.PARTS:
		if ItemDB.PARTS[id]["tier"] <= max_tier:
			pool.append(id)
	var base: String = pool[rng.randi_range(0, pool.size() - 1)]
	var it := roll_part(base, threat * Balance.SALVAGE_QUALITY_PER_THREAT)
	it["found"] = true
	return it


func craft(base: String) -> Dictionary:
	var cost: int = ItemDB.PARTS[base]["cost"]
	if funds < cost:
		return {}
	funds -= cost
	var it := roll_part(base)
	stash.append(it)
	save_game()
	changed.emit()
	return it


func scrap_value(it: Dictionary) -> int:
	var q: Dictionary = ItemDB.QUALITIES[it["quality"]]
	return int(round(ItemDB.PARTS[it["base"]]["cost"] * Balance.SCRAP_REFUND * q["mult"]))


func scrap(uid: int) -> int:
	if is_equipped(uid):
		return 0
	var it := find_item(uid)
	if it.is_empty():
		return 0
	var v := scrap_value(it)
	stash.erase(it)
	funds += v
	save_game()
	changed.emit()
	return v


func equip(uid: int) -> void:
	var it := find_item(uid)
	if it.is_empty():
		return
	equipped[ItemDB.PARTS[it["base"]]["slot"]] = uid
	save_game()
	changed.emit()


func buy_or_select_fuel(id: String) -> bool:
	if not owned_fuels.has(id):
		var cost: int = ItemDB.FUELS[id]["cost"]
		if funds < cost:
			return false
		funds -= cost
		owned_fuels.append(id)
	fuel_id = id
	save_game()
	changed.emit()
	return true


func buy_or_select_armor(id: String) -> bool:
	if not owned_armors.has(id):
		var cost: int = ItemDB.ARMORS[id]["cost"]
		if funds < cost:
			return false
		funds -= cost
		owned_armors.append(id)
	armor_id = id
	save_game()
	changed.emit()
	return true


func upgrade_cost(id: String) -> int:
	var u: Dictionary = ItemDB.UPGRADES[id]
	return int(round(u["base_cost"] * pow(u["growth"], upgrades[id])))


func upgrade_maxed(id: String) -> bool:
	return upgrades[id] >= int(ItemDB.UPGRADES[id]["max"])


func buy_upgrade(id: String) -> bool:
	if upgrade_maxed(id):
		return false
	var cost := upgrade_cost(id)
	if funds < cost:
		return false
	funds -= cost
	upgrades[id] += 1
	save_game()
	changed.emit()
	return true


# ======================================================================= text helpers
func item_name(it: Dictionary) -> String:
	return "%s %s" % [ItemDB.QUALITIES[it["quality"]]["name"], ItemDB.PARTS[it["base"]]["name"]]


func item_primary(it: Dictionary) -> float:
	var p: Dictionary = ItemDB.PARTS[it["base"]]
	var m: float = ItemDB.QUALITIES[it["quality"]]["mult"]
	match p["slot"]:
		"line": return p["flow"] * m
		"tank": return p["capacity"] * m
		"nozzle": return p["range"] * m
	return 0.0


func item_primary_text(it: Dictionary) -> String:
	var p: Dictionary = ItemDB.PARTS[it["base"]]
	match p["slot"]:
		"line": return "Flow %.1f units/s" % item_primary(it)
		"tank": return "Capacity %d units" % int(item_primary(it))
		"nozzle": return "Cone %d°  Range %d" % [int(p["cone"]), int(item_primary(it))]
	return ""


func affix_text(a: Dictionary) -> String:
	var ad: Dictionary = ItemDB.AFFIXES[a["id"]]
	if ad["pct"]:
		return ad["fmt"] % int(round(a["value"] * 100.0))
	return ad["fmt"] % a["value"]


# ======================================================================= loadout -> combat numbers
func compute_stats() -> Dictionary:
	var mods := {"burn_pct": 0.0, "potency_pct": 0.0, "regen_flat": 0.0, "capacity_pct": 0.0, "flow_pct": 0.0}
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := find_item(equipped[slot])
		parts[slot] = it
		for a in it.get("affixes", []):
			mods[ItemDB.AFFIXES[a["id"]]["stat"]] += a["value"]
	var fuel: Dictionary = ItemDB.FUELS[fuel_id]
	var armor: Dictionary = ItemDB.ARMORS[armor_id]
	var nozzle_def: Dictionary = ItemDB.PARTS[parts["nozzle"]["base"]]
	var s := {}
	s["flow"] = item_primary(parts["line"]) * (1.0 + mods["flow_pct"])
	s["capacity"] = item_primary(parts["tank"]) * (1.0 + mods["capacity_pct"])
	s["cone"] = float(nozzle_def["cone"])
	s["range"] = item_primary(parts["nozzle"])
	s["stack_damage"] = float(fuel["dmg"]) * (1.0 + mods["potency_pct"])
	s["burn_duration"] = Balance.BASE_BURN_DURATION * float(fuel["burn"]) * (1.0 + mods["burn_pct"])
	s["mult_health"] = float(fuel["mult_health"])
	s["mult_shield"] = float(fuel["mult_shield"])
	s["mult_armor"] = float(fuel["mult_armor"])
	s["regen"] = Balance.FUEL_REGEN_BASE + upgrades["still"] * Balance.STILL_REGEN_PER_LEVEL + mods["regen_flat"]
	s["armor_pool"] = minf(float(armor["pool"]), Balance.ARMOR_POOL_CAP)
	s["armor_regen"] = minf(float(armor["regen"]), Balance.ARMOR_REGEN_CAP)
	s["meat_mult"] = 1.0 + upgrades["butcher"] * Balance.BUTCHER_BONUS_PER_LEVEL
	s["fuel_color"] = Color(fuel["color"])
	s["peak_stacks"] = s["flow"] * s["burn_duration"]
	s["peak_dps"] = s["peak_stacks"] * s["stack_damage"] / Balance.TICK_INTERVAL
	s["mods"] = mods
	return s


# ======================================================================= run results
func bank_run(result: Dictionary) -> void:
	stats["runs"] += 1
	stats["kills"] += int(result.get("kills", 0))
	stats["best_threat"] = maxi(int(stats["best_threat"]), int(result.get("threat", 0)))
	stats["best_time"] = maxf(float(stats["best_time"]), float(result.get("time", 0.0)))
	var salvage: Array = result.get("salvage", [])
	if result.get("extracted", false):
		var p := int(result.get("proceeds", 0))
		funds += p
		stats["extractions"] += 1
		stats["lifetime_earned"] += p
		stats["best_haul"] = maxi(int(stats["best_haul"]), p)
		stash.append_array(salvage)
	else:
		stats["deaths"] += 1
		if not Balance.FORFEIT_SALVAGE_ON_DEATH:
			stash.append_array(salvage)
	last_run = result
	save_game()
	changed.emit()
