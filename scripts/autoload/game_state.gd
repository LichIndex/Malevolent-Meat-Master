extends Node
## Persistent state for v0.3: currencies, stash and loadout, the production
## facility, the meat pipeline, factions, the food truck and the cat counter.
## Real-time systems (brewing, vats, spoilage, sales, cats) advance in
## advance_time(), which also catches up offline time on load.

signal changed                       # structural change: rebuild UI
signal ticked                        # idle tick: refresh numbers/timers
signal notify(text: String, color: Color)

const SAVE_PATH := "user://meatmaster_v03_save.json"
const SAVE_VERSION := 2

var save_path: String = SAVE_PATH
var time_offset := 0.0               # tests fast-forward time with this

# ---- currencies
var cash: int = 0                     # Energy Sprinkles, the money currency (named "cash" in code)
var mats := {"scrap": 0.0, "bits": 0.0, "chem": 0.0}
var shards: int = 0                   # Blueprint Shards, the set currency
var ingredients := {}                # id -> int

# ---- items + loadout
var stash: Array = []
var equipped := {}                   # slot -> uid
var tanks: Array = []                # mounts: [{"fuel": id, "mod": uid}]
var armor_id: String = ItemDB.STARTER_ARMOR
var owned_armors: Array = [ItemDB.STARTER_ARMOR]
var next_uid: int = 1

# ---- facility
var plots: Array = []                # [{"open", "fuel", "level", "tank_level", "attach": [4 x {id,lvl} | null]}]
var expansions: int = 0
var upgrades := {}                   # WorldDB.UPGRADES id -> level
var still_blueprints: Array = ["fuel_lard"]
var set_blueprints: Array = []       # set piece ids
var recipes: Array = []
var lures_owned: Array = []
var active_lure: String = ""

# ---- meat pipeline
var raw_meat: Array = []             # {cut, qty, value, fresh}
var sauced_meat: Array = []          # + taste, value_mult, recipe
var smoker: Array = []               # sauced lots loaded for the next run
var cooked_meat: Array = []          # + over (overcooked)
var sauces: Array = []               # ready batches {recipe, taste, portions, value_mult}
var pots: Array = []                 # brewing {recipe, taste, portions, value_mult, end}
var smoker_target: String = ""       # faction to load for ("" = where the truck is parked)

# ---- truck + world
var parked: String = "outskirts"
var destination: String = "outskirts"
var heat_dial := {}                  # dest -> level
var rep := {"rust": 0.0, "glow": 0.0, "sewer": 0.0}
var fatigue := {"rust": [0.0, 0.0, 0.0], "glow": [0.0, 0.0, 0.0], "sewer": [0.0, 0.0, 0.0]}
var rep_rewards_claimed := {"rust": 0, "glow": 0, "sewer": 0}
var sell_acc := 0.0
var sales_today := 0.0               # cash from truck sales since last hub visit (for the hub banner)

# ---- cats
var cat_queue: Array = []
var cat_acc := 0.0

# ---- progress
var stats := {}
var best_threat_at := {}
var last_tick: float = 0.0
var in_run := false
var last_run: Dictionary = {}

var rng := RandomNumberGenerator.new()
var _tick_timer := 0.0
var _save_timer := 0.0


func _ready() -> void:
	Content.ensure_loaded()            # effects and sets must exist before the save is read
	rng.randomize()
	for a in OS.get_cmdline_user_args():   # balance lab and test runs: "-- save=user://x.json" keeps the real save untouched
		if a.begins_with("save="):
			save_path = a.substr(5)
	if not load_game():
		new_game()
	advance_time()


func _process(delta: float) -> void:
	_tick_timer += delta
	if _tick_timer >= 1.0:
		_tick_timer = 0.0
		advance_time()
	_save_timer += delta
	if _save_timer >= 30.0:
		_save_timer = 0.0
		save_game()


func now() -> float:
	return Time.get_unix_time_from_system() + time_offset


# ======================================================================= new / save / load
func _default_stats() -> Dictionary:
	return {"runs": 0, "extractions": 0, "deaths": 0, "best_threat": 0, "best_time": 0.0,
			"kills": 0, "sales_cash": 0, "cuts_sold": 0, "cats": 0, "best_haul": 0,
			"cat_cash": 0, "shoggoth_cash": 0}


func new_game() -> void:
	_reset_state()
	save_game()
	changed.emit()


func _reset_state() -> void:
	cash = 0
	mats = {"scrap": 0.0, "bits": 0.0, "chem": 0.0}
	shards = 0
	ingredients = {}
	stash = []
	equipped = {}
	next_uid = 1
	for base in ItemDB.STARTER_PARTS:
		var it := make_item(base, 1, [])
		stash.append(it)
		equipped[ItemDB.part_def(base)["slot"]] = it["uid"]
	tanks = [{"fuel": "fuel_lard", "mod": 0}]
	armor_id = ItemDB.STARTER_ARMOR
	owned_armors = [ItemDB.STARTER_ARMOR]
	plots = []
	for i in WorldDB.PLOT_COUNT:
		plots.append({"open": i < WorldDB.OPEN_PLOTS_AT_START, "fuel": "", "level": 0, "tank_level": 0,
					  "attach": [null, null, null, null]})
	plots[0]["fuel"] = "fuel_lard"
	plots[0]["level"] = 1
	expansions = 0
	upgrades = {}
	for id in WorldDB.UPGRADES:
		upgrades[id] = 0
	still_blueprints = ["fuel_lard"]
	set_blueprints = []
	recipes = []
	for id in WorldDB.RECIPES:
		if WorldDB.RECIPES[id].get("starter", false):
			recipes.append(id)
	lures_owned = []
	active_lure = ""
	raw_meat = []
	sauced_meat = []
	smoker = []
	cooked_meat = []
	sauces = []
	pots = []
	smoker_target = ""
	parked = "outskirts"
	destination = "outskirts"
	heat_dial = {}
	rep = {"rust": 0.0, "glow": 0.0, "sewer": 0.0}
	fatigue = {"rust": [0.0, 0.0, 0.0], "glow": [0.0, 0.0, 0.0], "sewer": [0.0, 0.0, 0.0]}
	rep_rewards_claimed = {"rust": 0, "glow": 0, "sewer": 0}
	sell_acc = 0.0
	sales_today = 0.0
	cat_queue = []
	cat_acc = 0.0
	stats = _default_stats()
	best_threat_at = {}
	last_tick = now()
	in_run = false
	last_run = {}
	# a starter pinch of ingredients so the kitchen is usable on day one
	ingredients = {"rad_pepper": 3, "bone_marrow": 3, "glow_honey": 3, "rust_salt": 2}
	sauces = [{"recipe": "basic_rub", "taste": [2.0, 0.0, 2.0], "portions": Balance.BATCH_PORTIONS, "value_mult": 1.0}]


func save_game() -> void:
	var data := {
		"version": SAVE_VERSION, "cash": cash, "mats": mats, "shards": shards, "ingredients": ingredients,
		"stash": stash, "equipped": equipped, "tanks": tanks, "armor_id": armor_id, "owned_armors": owned_armors,
		"next_uid": next_uid, "plots": plots, "expansions": expansions, "upgrades": upgrades,
		"still_blueprints": still_blueprints, "set_blueprints": set_blueprints, "recipes": recipes,
		"lures_owned": lures_owned, "active_lure": active_lure,
		"raw_meat": raw_meat, "sauced_meat": sauced_meat, "smoker": smoker, "cooked_meat": cooked_meat,
		"sauces": sauces, "pots": pots, "smoker_target": smoker_target,
		"parked": parked, "destination": destination, "heat_dial": heat_dial, "rep": rep, "fatigue": fatigue,
		"rep_rewards_claimed": rep_rewards_claimed, "sell_acc": sell_acc, "sales_today": sales_today,
		"cat_queue": cat_queue, "cat_acc": cat_acc, "stats": stats, "best_threat_at": best_threat_at,
		"last_tick": last_tick, "in_run": in_run,
	}
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


func load_game() -> bool:
	if not FileAccess.file_exists(save_path):
		return false
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return false
	var d = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY or int(d.get("version", 0)) != SAVE_VERSION:
		return false
	_reset_state()                   # defaults first, then overlay what was saved
	cash = int(d.get("cash", 0))
	for m in mats:
		mats[m] = float(d.get("mats", {}).get(m, 0.0))
	shards = int(d.get("shards", 0))
	ingredients = _int_dict(d.get("ingredients", {}), WorldDB.INGREDIENTS)
	next_uid = int(d.get("next_uid", 1))
	stash = []
	for raw in d.get("stash", []):
		var it := _sanitize_item(raw)
		if not it.is_empty():
			stash.append(it)
	var eq: Dictionary = d.get("equipped", {})
	for slot in ItemDB.SLOTS:
		if eq.has(slot):
			equipped[slot] = int(eq[slot])
	tanks = []
	for t in d.get("tanks", []):
		tanks.append({"fuel": str(t.get("fuel", "")), "mod": int(t.get("mod", 0))})
	armor_id = str(d.get("armor_id", ItemDB.STARTER_ARMOR))
	owned_armors = _valid_list(d.get("owned_armors", []), ItemDB.ARMORS, [ItemDB.STARTER_ARMOR])
	if not owned_armors.has(armor_id):
		armor_id = ItemDB.STARTER_ARMOR
	var sp: Array = d.get("plots", [])
	for i in mini(sp.size(), plots.size()):
		var p: Dictionary = sp[i]
		var attach := [null, null, null, null]
		var sa: Array = p.get("attach", [])
		for j in mini(4, sa.size()):
			if sa[j] is Dictionary and FuelDB.ATTACHMENTS.has(sa[j].get("id", "")):
				attach[j] = {"id": sa[j]["id"], "lvl": int(sa[j].get("lvl", 1))}
		var fuel := str(p.get("fuel", ""))
		plots[i] = {"open": bool(p.get("open", false)), "fuel": fuel if FuelDB.FUELS.has(fuel) else "",
					"level": int(p.get("level", 0)), "tank_level": int(p.get("tank_level", 0)), "attach": attach}
	expansions = int(d.get("expansions", 0))
	var up: Dictionary = d.get("upgrades", {})
	for k in upgrades:
		upgrades[k] = int(up.get(k, 0))
	still_blueprints = _valid_list(d.get("still_blueprints", []), FuelDB.FUELS, ["fuel_lard"])
	set_blueprints = _valid_list(d.get("set_blueprints", []), SetDB.PIECES, [])
	recipes = _valid_list(d.get("recipes", []), WorldDB.RECIPES, recipes)
	lures_owned = _valid_list(d.get("lures_owned", []), WorldDB.LURES, [])
	active_lure = str(d.get("active_lure", ""))
	raw_meat = _lots(d.get("raw_meat", []))
	sauced_meat = _lots(d.get("sauced_meat", []))
	smoker = _lots(d.get("smoker", []))
	cooked_meat = _lots(d.get("cooked_meat", []))
	sauces = []
	for s in d.get("sauces", []):
		sauces.append({"recipe": str(s.get("recipe", "basic_rub")), "taste": _taste(s.get("taste", [0, 0, 0])),
					   "portions": int(s.get("portions", 0)), "value_mult": float(s.get("value_mult", 1.0))})
	pots = []
	for s in d.get("pots", []):
		pots.append({"recipe": str(s.get("recipe", "basic_rub")), "taste": _taste(s.get("taste", [0, 0, 0])),
					 "portions": int(s.get("portions", 0)), "value_mult": float(s.get("value_mult", 1.0)),
					 "end": float(s.get("end", 0.0))})
	smoker_target = str(d.get("smoker_target", ""))
	parked = str(d.get("parked", "outskirts"))
	destination = str(d.get("destination", "outskirts"))
	if not WorldDB.DESTINATIONS.has(parked):
		parked = "outskirts"
	if not WorldDB.DESTINATIONS.has(destination):
		destination = "outskirts"
	heat_dial = {}
	for k in d.get("heat_dial", {}):
		heat_dial[k] = int(d["heat_dial"][k])
	for fac in rep:
		rep[fac] = float(d.get("rep", {}).get(fac, 0.0))
		var fa: Array = d.get("fatigue", {}).get(fac, [0, 0, 0])
		fatigue[fac] = [float(fa[0]), float(fa[1]), float(fa[2])]
		rep_rewards_claimed[fac] = int(d.get("rep_rewards_claimed", {}).get(fac, 0))
	sell_acc = float(d.get("sell_acc", 0.0))
	sales_today = float(d.get("sales_today", 0.0))
	cat_queue = []
	for c in d.get("cat_queue", []):
		if WorldDB.CATS.has(c):
			cat_queue.append(c)
	cat_acc = float(d.get("cat_acc", 0.0))
	var st: Dictionary = d.get("stats", {})
	for k in stats:
		if st.has(k):
			stats[k] = st[k]
	best_threat_at = {}
	for k in d.get("best_threat_at", {}):
		best_threat_at[k] = int(d["best_threat_at"][k])
	last_tick = float(d.get("last_tick", now()))
	in_run = false                   # a run in progress when the game closed counts as abandoned
	_repair_loadout()
	return true


func _int_dict(src: Dictionary, table: Dictionary) -> Dictionary:
	var out := {}
	for k in src:
		if table.has(k):
			out[k] = int(src[k])
	return out


func _valid_list(src: Array, table: Dictionary, fallback: Array) -> Array:
	var out := fallback.duplicate()
	for id in src:
		if table.has(id) and not out.has(id):
			out.append(id)
	return out


func _taste(a) -> Array:
	if a is Array and a.size() >= 3:
		return [float(a[0]), float(a[1]), float(a[2])]
	return [0.0, 0.0, 0.0]


func _lots(src: Array) -> Array:
	var out := []
	for l in src:
		if not (l is Dictionary) or not WorldDB.CUTS.has(l.get("cut", "")):
			continue
		var lot := {"cut": l["cut"], "qty": int(l.get("qty", 0)), "value": float(l.get("value", 1.0)),
					"fresh": float(l.get("fresh", 1.0))}
		if l.has("taste"):
			lot["taste"] = _taste(l["taste"])
			lot["value_mult"] = float(l.get("value_mult", 1.0))
			lot["recipe"] = str(l.get("recipe", ""))
		if l.get("over", false):
			lot["over"] = true
		if lot["qty"] > 0:
			out.append(lot)
	return out


func _sanitize_item(raw) -> Dictionary:
	if not (raw is Dictionary):
		return {}
	var base := str(raw.get("base", ""))
	if ItemDB.part_def(base).is_empty():
		return {}
	var affixes := []
	for a in raw.get("affixes", []):
		if ItemDB.AFFIXES.has(a.get("id", "")):
			affixes.append({"id": a["id"], "value": float(a["value"])})
	var beh := str(raw.get("behavior", ""))
	return {"uid": int(raw["uid"]), "base": base, "quality": clampi(int(raw.get("quality", 1)), 0, 4),
			"affixes": affixes, "behavior": beh if ItemDB.BEHAVIORS.has(beh) else "",
			"found": bool(raw.get("found", false))}


func _repair_loadout() -> void:
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if it.is_empty() or ItemDB.part_def(it["base"])["slot"] != slot:
			var base := ""
			for b in ItemDB.STARTER_PARTS:
				if ItemDB.part_def(b)["slot"] == slot:
					base = b
			var fresh := make_item(base, 1, [])
			stash.append(fresh)
			equipped[slot] = fresh["uid"]
	_fix_tanks()


func _fix_tanks() -> void:
	var mounts := mount_count()
	var seen := []
	var fixed := []
	for t in tanks:
		if fixed.size() >= mounts:
			break
		var fuel: String = t.get("fuel", "")
		if fuel != "" and (not fuel_built(fuel) or seen.has(fuel)):
			fuel = ""
		var mod := int(t.get("mod", 0))
		var mi := find_item(mod)
		if mi.is_empty() or ItemDB.part_def(mi["base"]).get("slot", "") != "tankmod":
			mod = 0
		if fuel != "":
			seen.append(fuel)
		fixed.append({"fuel": fuel, "mod": mod})
	while fixed.size() < mounts:
		fixed.append({"fuel": "", "mod": 0})
	if fixed[0]["fuel"] == "":
		for fid in FuelDB.ORDER:
			if fuel_built(fid) and not seen.has(fid):
				fixed[0]["fuel"] = fid
				break
	# a tank mod can only sit on one mount
	var mods_seen := []
	for t in fixed:
		if t["mod"] != 0:
			if mods_seen.has(t["mod"]):
				t["mod"] = 0
			else:
				mods_seen.append(t["mod"])
	tanks = fixed


# ======================================================================= costs
func can_afford(cost: Dictionary) -> bool:
	for k in cost:
		if k == "cash":
			if cash < int(cost[k]):
				return false
		elif k == "shards":
			if shards < int(cost[k]):
				return false
		elif mats.has(k):
			if mats[k] < float(cost[k]) - 0.0001:
				return false
	return true


func pay(cost: Dictionary) -> bool:
	if not can_afford(cost):
		return false
	for k in cost:
		if k == "cash":
			cash -= int(cost[k])
		elif k == "shards":
			shards -= int(cost[k])
		elif mats.has(k):
			mats[k] = maxf(0.0, mats[k] - float(cost[k]))
	return true


func mat_cap() -> int:
	return Balance.MAT_CAP_BASE + Balance.MAT_CAP_PER_SHED * int(upgrades["shed"])


func ing_cap() -> int:
	return Balance.ING_CAP_BASE + Balance.ING_CAP_PER_PANTRY * int(upgrades["pantry"])


func add_mat(m: String, amount: float, respect_cap: bool) -> void:
	if respect_cap:
		if mats[m] < mat_cap():
			mats[m] = minf(float(mat_cap()), mats[m] + amount)
	else:
		mats[m] += amount


func add_ingredient(id: String, n: int, respect_cap: bool) -> void:
	var have: int = ingredients.get(id, 0)
	if respect_cap:
		ingredients[id] = mini(ing_cap(), have + n) if have < ing_cap() else have
	else:
		ingredients[id] = have + n


# ======================================================================= items
func make_item(base: String, quality: int, affixes: Array, behavior := "", found := false) -> Dictionary:
	var it := {"uid": next_uid, "base": base, "quality": quality, "affixes": affixes,
			   "behavior": behavior, "found": found}
	next_uid += 1
	return it


func find_item(uid: int) -> Dictionary:
	for it in stash:
		if it["uid"] == uid:
			return it
	return {}


func item_slot(it: Dictionary) -> String:
	return ItemDB.part_def(it.get("base", "")).get("slot", "")


func item_set(it: Dictionary) -> String:
	return ItemDB.part_def(it.get("base", "")).get("set", "")


func is_equipped(uid: int) -> bool:
	if equipped.values().has(uid):
		return true
	for t in tanks:
		if t["mod"] == uid:
			return true
	return false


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


func roll_affixes(quality: int) -> Array:
	var qd: Dictionary = ItemDB.QUALITIES[quality]
	var span: Array = qd["affixes"]
	var n := rng.randi_range(span[0], span[1])
	var pool := {}
	for id in ItemDB.AFFIXES:
		var ad: Dictionary = ItemDB.AFFIXES[id]
		if int(ad["min_quality"]) <= quality and float(ad["weight"]) > 0.0:
			pool[id] = float(ad["weight"])
	var out := []
	for i in n:
		var id := _weighted_pick(pool)
		if id == "":
			break
		pool.erase(id)                 # no duplicate affixes on one part
		var ad: Dictionary = ItemDB.AFFIXES[id]
		var v: float = lerpf(ad["min"], ad["max"], rng.randf()) * qd["power"]
		out.append({"id": id, "value": snappedf(v, 0.01)})
	return out


func roll_behavior(quality: int, bonus := 0.0) -> String:
	if rng.randf() >= Balance.BEHAVIOR_CHANCE + bonus:
		return ""
	var pool := {}
	for id in ItemDB.BEHAVIORS:
		var bd: Dictionary = ItemDB.BEHAVIORS[id]
		if int(bd["min_quality"]) <= quality and float(bd["weight"]) > 0.0:
			pool[id] = float(bd["weight"])
	return _weighted_pick(pool)


## Picks a key from {key: weight}; "" when empty.
func _weighted_pick(weights: Dictionary) -> String:
	var total := 0.0
	for k in weights:
		total += float(weights[k])
	if total <= 0.0:
		return ""
	var r := rng.randf() * total
	for k in weights:
		r -= float(weights[k])
		if r <= 0.0:
			return k
	return weights.keys()[-1]


func roll_part(base: String, bonus_level: float = 0.0) -> Dictionary:
	var q := roll_quality(float(upgrades["workbench"]) + bonus_level)
	return make_item(base, q, roll_affixes(q), roll_behavior(q))


func random_salvage(threat: float) -> Dictionary:
	var pool := []
	var max_tier := clampi(int(threat / 3.0) + 1, 1, 4)
	for id in ItemDB.PARTS:
		if int(ItemDB.PARTS[id]["tier"]) <= max_tier:
			pool.append(id)
	var base: String = pool[rng.randi_range(0, pool.size() - 1)]
	var it := roll_part(base, threat * Balance.SALVAGE_QUALITY_PER_THREAT)
	it["found"] = true
	return it


func random_set_piece(dest: String, threat: float) -> Dictionary:
	# 5% a rare set, 70% one of this destination's sets, otherwise any common set
	var r := rng.randf()
	var choices := []
	if r < Balance.RARE_SET_CHANCE:
		choices = SetDB.rare_sets()
	elif r < Balance.RARE_SET_CHANCE + Balance.HOME_SET_CHANCE:
		choices = SetDB.sets_at(dest)
	if choices.is_empty():
		choices = SetDB.common_sets()
	if choices.is_empty():
		choices = SetDB.SETS.keys()
	if choices.is_empty():
		return {}
	var set_id: String = choices[rng.randi_range(0, choices.size() - 1)]
	var pieces: Array = SetDB.SETS[set_id]["pieces"]
	var base: String = pieces[rng.randi_range(0, pieces.size() - 1)]
	var q := roll_quality(float(upgrades["workbench"]) + threat * Balance.SALVAGE_QUALITY_PER_THREAT + 2.0)
	var it := make_item(base, q, roll_affixes(q), roll_behavior(q, 0.1), true)
	return it


func craft_cost(base: String) -> Dictionary:
	var c := {"cash": int(ItemDB.part_def(base).get("cost", 0))}
	c.merge(ItemDB.material_cost(base))
	return c


func craft(base: String) -> Dictionary:
	if not pay(craft_cost(base)):
		return {}
	var it := roll_part(base)
	stash.append(it)
	_commit()
	return it


func craft_set_piece(piece: String) -> Dictionary:
	if not set_blueprints.has(piece) or not pay(craft_cost(piece)):
		return {}
	var q := roll_quality(float(upgrades["workbench"]) + 1.0)
	var it := make_item(piece, q, roll_affixes(q), roll_behavior(q))
	stash.append(it)
	_commit()
	return it


func buy_set_blueprint(piece: String) -> bool:
	if set_blueprints.has(piece) or not pay({"shards": Balance.SET_BLUEPRINT_COST}):
		return false
	set_blueprints.append(piece)
	_commit()
	return true


## What scrapping a part gives back: materials only, never Energy Sprinkles
## (salvage is a source of parts, the meat business is the source of money).
## Half the part's crafting materials (scaled by quality) plus some Scrap Metal.
func scrap_value(it: Dictionary) -> Dictionary:
	var out := {}
	var q := qmult(it)
	var mc := ItemDB.material_cost(it["base"])
	for m in mc:
		out[m] = int(out.get(m, 0)) + maxi(1, int(round(float(mc[m]) * Balance.SCRAP_MAT_REFUND * q)))
	var tier := int(ItemDB.part_def(it["base"]).get("tier", 0))
	out["scrap"] = int(out.get("scrap", 0)) + Balance.SCRAP_METAL_BASE + Balance.SCRAP_METAL_PER_TIER * tier
	return out


func scrap_text(it: Dictionary) -> String:
	var v := scrap_value(it)
	var parts := []
	for m in WorldDB.MAT_ORDER:
		if v.has(m):
			parts.append("%d %s" % [int(v[m]), String(WorldDB.MATERIALS[m]["name"]).to_upper()])
	return " + ".join(PackedStringArray(parts))


func shard_value(it: Dictionary) -> int:
	return Balance.SHARDS_PER_BREAKDOWN + 2 * int(it["quality"])


func scrap(uid: int) -> int:
	var it := find_item(uid)
	if it.is_empty() or is_equipped(uid):
		return 0
	stash.erase(it)
	if item_set(it) != "":
		var s := shard_value(it)
		shards += s
		_commit()
		return s
	var v := scrap_value(it)
	var total := 0
	for m in v:
		add_mat(m, float(v[m]), false)          # like run loot, scrapping can overfill storage
		total += int(v[m])
	_commit()
	return total


func reroll_cost(it: Dictionary) -> Dictionary:
	var c := {"cash": int(round(float(ItemDB.part_def(it["base"]).get("cost", 0)) * 0.5)) + 20}
	var mc := ItemDB.material_cost(it["base"])
	for k in mc:
		c[k] = int(mc[k])
	return c


func reroll(uid: int) -> bool:
	var it := find_item(uid)
	if it.is_empty() or not pay(reroll_cost(it)):
		return false
	it["affixes"] = roll_affixes(it["quality"])
	_commit()
	return true


func upgrade_quality_cost(it: Dictionary) -> Dictionary:
	var q := int(it["quality"]) + 1
	var c := {"cash": int(ItemDB.part_def(it["base"]).get("cost", 0)) * q + 50 * q}
	var mc := ItemDB.material_cost(it["base"])
	for k in mc:
		c[k] = int(mc[k]) * (q + 1) + 2 * q
	return c


func upgrade_quality(uid: int) -> bool:
	var it := find_item(uid)
	if it.is_empty() or int(it["quality"]) >= 4 or not pay(upgrade_quality_cost(it)):
		return false
	it["quality"] = int(it["quality"]) + 1
	var want: int = ItemDB.QUALITIES[it["quality"]]["affixes"][0]
	while it["affixes"].size() < want:
		var extra := roll_affixes(4)
		if extra.is_empty():
			break
		it["affixes"].append(extra[0])
	if it["behavior"] == "":
		it["behavior"] = roll_behavior(it["quality"])
	_commit()
	return true


func equip(uid: int) -> void:
	var it := find_item(uid)
	var slot := item_slot(it)
	if it.is_empty() or not ItemDB.SLOTS.has(slot):
		return
	equipped[slot] = uid
	_fix_tanks()
	_commit()


func mount_count() -> int:
	var ch := find_item(int(equipped.get("chassis", 0)))
	if ch.is_empty():
		return 1
	return int(ItemDB.part_def(ch["base"]).get("mounts", 1))


func set_tank_fuel(mount: int, fuel: String) -> void:
	if mount < 0 or mount >= tanks.size():
		return
	if fuel != "" and not fuel_built(fuel):
		return
	for i in tanks.size():
		if i != mount and tanks[i]["fuel"] == fuel and fuel != "":
			tanks[i]["fuel"] = tanks[mount]["fuel"]      # swap mounts
	tanks[mount]["fuel"] = fuel
	_fix_tanks()
	_commit()


func set_tank_mod(mount: int, uid: int) -> void:
	if mount < 0 or mount >= tanks.size():
		return
	for t in tanks:
		if t["mod"] == uid:
			t["mod"] = 0
	tanks[mount]["mod"] = uid
	_fix_tanks()
	_commit()


func buy_or_select_armor(id: String) -> bool:
	if not owned_armors.has(id):
		if not pay({"cash": int(ItemDB.ARMORS[id]["cost"])}):
			return false
		owned_armors.append(id)
	armor_id = id
	_commit()
	return true


# ======================================================================= text helpers
func item_name(it: Dictionary) -> String:
	if it.is_empty():
		return "(none)"
	return "%s %s" % [ItemDB.QUALITIES[it["quality"]]["name"], ItemDB.part_def(it["base"])["name"]]


func qmult(it: Dictionary) -> float:
	return float(ItemDB.QUALITIES[clampi(int(it.get("quality", 1)), 0, 4)]["mult"])


func item_primary(it: Dictionary) -> float:
	var p := ItemDB.part_def(it["base"])
	var slot: String = p["slot"]
	var stat: String = ItemDB.SLOT_STAT.get(slot, "")
	if stat == "mounts":
		return float(p["mounts"])
	return float(p.get(stat, 0.0)) * qmult(it)


func item_primary_text(it: Dictionary) -> String:
	var p := ItemDB.part_def(it["base"])
	match p["slot"]:
		"line": return "Flow %.1f units/s" % item_primary(it)
		"nozzle":
			var t := "Cone %d°  Range %d" % [int(p["cone"]), int(item_primary(it))]
			if float(p.get("near_pct", 0.0)) > 0.0:
				t += ", +%d%% stack damage within %d" % [int(round(float(p["near_pct"]) * 100)), int(p.get("near_range", 0.0))]
			if float(p.get("heat_pct", 0.0)) < 0.0:
				t += ", %d%% heat" % int(round(float(p["heat_pct"]) * 100))
			return t
		"chassis": return "%d tank mount%s, extra-tank penalty x%.2f" % [int(p["mounts"]), "" if int(p["mounts"]) == 1 else "s", 2.0 - qmult(it)]
		"pump": return "Pressure +%d%% flow" % int(round(item_primary(it) * 100))
		"igniter": return "+%d%% burn duration" % int(round(item_primary(it) * 100))
		"filter": return "+%d%% stack damage" % int(round(item_primary(it) * 100))
		"shroud": return "Heat capacity %d, cools %d/s" % [int(item_primary(it)), int(p["cool"])]
		"tankmod": return "+%d%% tank capacity" % int(round(item_primary(it) * 100))
	return ""


func affix_text(a: Dictionary) -> String:
	var ad: Dictionary = ItemDB.AFFIXES[a["id"]]
	if ad["pct"]:
		return ad["fmt"] % int(round(a["value"] * 100.0))
	return ad["fmt"] % a["value"]


func cost_text(cost: Dictionary) -> String:
	var parts := []
	if cost.has("cash"):
		parts.append(UITheme.money(cost["cash"]))
	if cost.has("shards"):
		parts.append("%d SHARDS" % int(cost["shards"]))
	for m in WorldDB.MAT_ORDER:
		if cost.has(m) and int(cost[m]) > 0:
			parts.append("%d %s" % [int(cost[m]), m.to_upper()])
	return " + ".join(PackedStringArray(parts))


# ======================================================================= fuels / stills / facility
func fuel_built(fuel: String) -> bool:
	for p in plots:
		if p["fuel"] == fuel:
			return true
	return false


func plot_of_fuel(fuel: String) -> Dictionary:
	for p in plots:
		if p["fuel"] == fuel:
			return p
	return {}


func built_fuels() -> Array:
	var out := []
	for fid in FuelDB.ORDER:
		if fuel_built(fid):
			out.append(fid)
	return out


func expansion_cost() -> Dictionary:
	if expansions >= WorldDB.EXPANSIONS.size():
		return {}
	return WorldDB.EXPANSIONS[expansions]["cost"]


func expand() -> bool:
	var c := expansion_cost()
	if c.is_empty() or not pay(c):
		return false
	for i in WorldDB.EXPANSIONS[expansions]["plots"]:
		plots[i]["open"] = true
	expansions += 1
	notify.emit("Yard expanded: 2 new still plots", UITheme.GOOD)
	_commit()
	return true


func build_still_cost(fuel: String) -> Dictionary:
	return WorldDB.cost_at(FuelDB.FUELS[fuel]["build_cost"], 0)


func build_still(plot_i: int, fuel: String) -> bool:
	var p: Dictionary = plots[plot_i]
	if not p["open"] or p["fuel"] != "" or fuel_built(fuel) or not still_blueprints.has(fuel):
		return false
	if not pay(build_still_cost(fuel)):
		return false
	p["fuel"] = fuel
	p["level"] = 1
	p["tank_level"] = 0
	p["attach"] = [null, null, null, null]
	notify.emit("%s built: %s unlocked" % [FuelDB.FUELS[fuel]["still"], FuelDB.FUELS[fuel]["name"]], UITheme.GOOD)
	_fix_tanks()
	_commit()
	return true


func still_upgrade_cost(plot_i: int) -> Dictionary:
	return WorldDB.cost_at(FuelDB.STILL_LEVEL_COST, int(plots[plot_i]["level"]) - 1)


func upgrade_still(plot_i: int) -> bool:
	var p: Dictionary = plots[plot_i]
	if p["fuel"] == "" or int(p["level"]) >= Balance.STILL_MAX_LEVEL or not pay(still_upgrade_cost(plot_i)):
		return false
	p["level"] = int(p["level"]) + 1
	_commit()
	return true


func tank_upgrade_cost(plot_i: int) -> Dictionary:
	return WorldDB.cost_at(FuelDB.TANK_LEVEL_COST, int(plots[plot_i]["tank_level"]))


func upgrade_tank(plot_i: int) -> bool:
	var p: Dictionary = plots[plot_i]
	if p["fuel"] == "" or int(p["tank_level"]) >= Balance.TANK_LEVEL_MAX or not pay(tank_upgrade_cost(plot_i)):
		return false
	p["tank_level"] = int(p["tank_level"]) + 1
	_commit()
	return true


func subslot_open(plot_i: int, sub: int) -> bool:
	return int(plots[plot_i]["level"]) >= sub + 1


func attachment_cost(att_id: String, level: int) -> Dictionary:
	return WorldDB.cost_at(FuelDB.ATTACHMENTS[att_id]["cost"], level)


func set_attachment(plot_i: int, sub: int, att_id: String) -> bool:
	var p: Dictionary = plots[plot_i]
	if p["fuel"] == "" or not subslot_open(plot_i, sub):
		return false
	var att: Dictionary = FuelDB.ATTACHMENTS[att_id]
	if att["kind"] != FuelDB.SUBSLOT_KINDS[sub]:
		return false
	if not pay(attachment_cost(att_id, 0)):
		return false
	p["attach"][sub] = {"id": att_id, "lvl": 1}
	_commit()
	return true


func upgrade_attachment(plot_i: int, sub: int) -> bool:
	var a = plots[plot_i]["attach"][sub]
	if a == null or int(a["lvl"]) >= Balance.ATTACHMENT_MAX_LEVEL:
		return false
	if not pay(attachment_cost(a["id"], int(a["lvl"]))):
		return false
	a["lvl"] = int(a["lvl"]) + 1
	_commit()
	return true


func upgrade_cost(id: String) -> Dictionary:
	return WorldDB.cost_at(WorldDB.UPGRADES[id]["cost"], int(upgrades[id]))


func upgrade_maxed(id: String) -> bool:
	return int(upgrades[id]) >= int(WorldDB.UPGRADES[id]["max"])


func buy_upgrade(id: String) -> bool:
	if upgrade_maxed(id) or not pay(upgrade_cost(id)):
		return false
	upgrades[id] = int(upgrades[id]) + 1
	_commit()
	return true


func buy_lure(id: String) -> bool:
	if lures_owned.has(id):
		active_lure = id if active_lure != id else ""
		_commit()
		return true
	if not pay(WorldDB.LURES[id]["cost"]):
		return false
	lures_owned.append(id)
	active_lure = id
	_commit()
	return true


# ======================================================================= loadout -> combat numbers
func _blank_mods() -> Dictionary:
	return {"flow_pct": 0.0, "potency_pct": 0.0, "burn_pct": 0.0, "capacity_pct": 0.0, "regen_flat": 0.0,
			"heat_pct": 0.0, "mult_armor_pct": 0.0, "mult_shield_pct": 0.0, "breaker_pct": 0.0}


func compute_loadout() -> Dictionary:
	var g := _blank_mods()
	var fm := {}
	var fbeh := {}
	for fid in FuelDB.FUELS:
		fm[fid] = _blank_mods()
		fbeh[fid] = {}
	var beh := {}                     # mechanics every fuel gets (part behaviors, all-fuel sets)
	var behavior_ids := []
	var set_counts := {}
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		parts[slot] = it
		if it.is_empty():
			continue
		for a in it.get("affixes", []):
			var ad: Dictionary = ItemDB.AFFIXES[a["id"]]
			var target: Dictionary = fm[ad["fuel"]] if ad.has("fuel") else g
			target[ad["stat"]] += float(a["value"])
		var bid: String = it.get("behavior", "")
		if bid != "" and ItemDB.BEHAVIORS.has(bid):
			EffectMechanics.merge_max(beh, ItemDB.BEHAVIORS[bid]["mechanics"])
			behavior_ids.append(bid)
		var sid := item_set(it)
		if sid != "":
			set_counts[sid] = int(set_counts.get(sid, 0)) + 1
	# set bonuses
	var set_lines := []
	var transforms := {}
	for sid in set_counts:
		if not SetDB.SETS.has(sid):
			continue
		var sd: Dictionary = SetDB.SETS[sid]
		var n: int = set_counts[sid]
		var fuel: String = sd["fuel"]
		for tier in [2, 3, 4]:
			if n < tier:
				continue
			var b: Dictionary = sd["bonus"][tier]
			set_lines.append("%s (%d): %s" % [sd["name"], tier, b["text"]])
			var stat_target: Dictionary = g if fuel == "" else fm[fuel]
			for k in b["stats"]:
				stat_target[k] += float(b["stats"][k])
			EffectMechanics.merge_max(beh if fuel == "" else fbeh[fuel], b["mechanics"])
			if b.has("transform"):
				transforms[fuel if fuel != "" else "all"] = b["transform"]
	# parts
	var line: Dictionary = parts["line"]
	var nozzle: Dictionary = parts["nozzle"]
	var chassis: Dictionary = parts["chassis"]
	var s := {}
	var line_flow := item_primary(line) if not line.is_empty() else 8.0
	var pressure := item_primary(parts["pump"]) if not parts["pump"].is_empty() else 0.0
	g["burn_pct"] += item_primary(parts["igniter"]) if not parts["igniter"].is_empty() else 0.0
	g["potency_pct"] += item_primary(parts["filter"]) if not parts["filter"].is_empty() else 0.0
	var shroud: Dictionary = parts["shroud"]
	s["heat_cap"] = item_primary(shroud) if not shroud.is_empty() else 100.0
	s["cool"] = float(ItemDB.part_def(shroud["base"]).get("cool", 25.0)) if not shroud.is_empty() else 25.0
	var nd: Dictionary = ItemDB.part_def(nozzle["base"]) if not nozzle.is_empty() else ItemDB.PARTS["nozzle_bell"]
	s["cone"] = float(nd["cone"])
	s["range"] = item_primary(nozzle) if not nozzle.is_empty() else 500.0
	# wide nozzles: extra stack damage on mutants close to the muzzle, less heat
	s["near_pct"] = float(nd.get("near_pct", 0.0))
	s["near_range"] = float(nd.get("near_range", 0.0))
	g["heat_pct"] += float(nd.get("heat_pct", 0.0))
	# tanks
	var mounted := []
	for t in tanks:
		if t["fuel"] != "" and fuel_built(t["fuel"]):
			mounted.append(t)
	if mounted.is_empty():
		mounted = [{"fuel": "fuel_lard", "mod": 0}]
	var extra := mounted.size() - 1
	var chassis_q := qmult(chassis) if not chassis.is_empty() else 1.0
	var malus := clampf(Balance.EXTRA_TANK_FLOW_MALUS * extra * (2.0 - chassis_q), 0.0, 0.9)
	s["tank_malus"] = malus
	s["flow"] = maxf(1.0, line_flow * (1.0 + g["flow_pct"]) * (1.0 + pressure) * (1.0 - malus))
	s["base_flow"] = line_flow
	s["pressure"] = pressure
	var profiles := []
	var endless := false
	for t in mounted:
		var fid: String = t["fuel"]
		var fd: Dictionary = FuelDB.FUELS[fid]
		var f: Dictionary = fm[fid].duplicate()
		var plot := plot_of_fuel(fid)
		for a in plot.get("attach", []):
			if a == null:
				continue
			var ad: Dictionary = FuelDB.ATTACHMENTS[a["id"]]
			f[ad["stat"]] += float(ad["per_level"]) * int(a["lvl"])
		var mod_cap := 0.0
		var mod_beh := {}
		var mi := find_item(int(t["mod"]))
		if not mi.is_empty():
			mod_cap = item_primary(mi)
			# a tank mod's rolls apply to the tank it is fitted to
			for a in mi.get("affixes", []):
				var mad: Dictionary = ItemDB.AFFIXES.get(a["id"], {})
				if mad.is_empty() or (mad.has("fuel") and mad["fuel"] != fid):
					continue
				f[mad["stat"]] += float(a["value"])
			var mbid: String = mi.get("behavior", "")
			if mbid != "" and ItemDB.BEHAVIORS.has(mbid):
				mod_beh = ItemDB.BEHAVIORS[mbid]["mechanics"]
				if not behavior_ids.has(mbid):
					behavior_ids.append(mbid)
		var trf: Dictionary = transforms.get(fid, {})
		var tr_all: Dictionary = transforms.get("all", {})
		var pb := beh.duplicate()
		EffectMechanics.merge_max(pb, fbeh[fid])
		EffectMechanics.merge_max(pb, mod_beh)
		if pb.has("endless_burn"):
			endless = true
		var heat_mult := float(trf.get("heat_mult", 1.0)) * float(tr_all.get("heat_mult", 1.0))
		var still_level := int(plot.get("level", 1))
		var prof := {
			"fuel": fid,
			"name": trf.get("name", fd["name"]) if trf.get("name", "") != "" else fd["name"],
			"color": Color(trf.get("color", fd["color"])) if trf.get("color", "") != "" else Color(fd["color"]),
			"capacity": Balance.STILL_TANK_BASE * (1.0 + Balance.STILL_TANK_PER_LEVEL * int(plot.get("tank_level", 0)))
						* (1.0 + g["capacity_pct"] + f["capacity_pct"] + mod_cap),
			"regen": Balance.STILL_REGEN_BASE + Balance.STILL_REGEN_PER_LEVEL * (still_level - 1) + g["regen_flat"] + f["regen_flat"],
			"dmg": float(fd["dmg"]) * (1.0 + g["potency_pct"] + f["potency_pct"]),
			"burn": Balance.BASE_BURN_DURATION * float(fd["burn"]) * (1.0 + g["burn_pct"] + f["burn_pct"]),
			"mult_health": float(fd["mult_health"]),
			"mult_shield": float(fd["mult_shield"]) * (1.0 + g["mult_shield_pct"] + f["mult_shield_pct"] + g["breaker_pct"] + f["breaker_pct"]),
			"mult_armor": float(fd["mult_armor"]) * (1.0 + g["mult_armor_pct"] + f["mult_armor_pct"] + g["breaker_pct"] + f["breaker_pct"]),
			"heat": float(fd["heat"]) * Balance.HEAT_PER_UNIT_SCALE * (1.0 + Balance.EXTRA_TANK_HEAT * extra)
					* maxf(0.0, 1.0 + g["heat_pct"] + f["heat_pct"]) * heat_mult,
			"behaviors": pb,
			"transformed": not trf.is_empty() and trf.get("name", "") != "",
		}
		profiles.append(prof)
	s["tanks"] = profiles
	var armor: Dictionary = ItemDB.ARMORS[armor_id]
	s["armor_pool"] = minf(float(armor["pool"]), Balance.ARMOR_POOL_CAP)
	s["armor_regen"] = minf(float(armor["regen"]), Balance.ARMOR_REGEN_CAP)
	s["set_counts"] = set_counts
	s["set_lines"] = set_lines
	s["behaviors"] = beh
	s["behavior_ids"] = behavior_ids
	s["hellmouth"] = endless
	var p0: Dictionary = profiles[0]
	s["peak_dps"] = s["flow"] * p0["burn"] * p0["dmg"] / Balance.TICK_INTERVAL
	return s


# ======================================================================= destinations
func dest_unlocked(id: String) -> bool:
	var u: Dictionary = WorldDB.DESTINATIONS[id]["unlock"]
	if u.has("threat") and int(stats["best_threat"]) < int(u["threat"]):
		return false
	if u.has("engine") and int(upgrades["engine"]) < int(u["engine"]):
		return false
	if u.has("rep"):
		var r: Array = u["rep"]
		if Market.rep_level(r[0]) < int(r[1]):
			return false
	return true


func unlock_text(id: String) -> String:
	var u: Dictionary = WorldDB.DESTINATIONS[id]["unlock"]
	if u.has("threat"):
		return "Reach threat %d anywhere" % int(u["threat"])
	if u.has("engine"):
		return "Truck engine level %d" % int(u["engine"])
	if u.has("rep"):
		return "%s reputation level %d" % [WorldDB.FACTIONS[u["rep"][0]]["name"], int(u["rep"][1])]
	return ""


func dial(dest: String) -> int:
	return int(heat_dial.get(dest, 0))


func set_dial(dest: String, v: int) -> void:
	heat_dial[dest] = clampi(v, 0, Balance.HEAT_DIAL_MAX)
	_commit()


func growth(dest: String, pool: String) -> float:
	return float(WorldDB.DESTINATIONS[dest]["growth"][pool]) + Balance.HEAT_DIAL_GROWTH * dial(dest)


func park(dest: String) -> void:
	if dest_unlocked(dest):
		parked = dest
		_commit()


func choose_destination(dest: String) -> void:
	if dest_unlocked(dest):
		destination = dest
		_commit()


# ======================================================================= meat + kitchen
func raw_count() -> int:
	return _count(raw_meat)


func sauced_count() -> int:
	return _count(sauced_meat)


func cooked_count() -> int:
	return _count(cooked_meat)


func smoker_count() -> int:
	return _count(smoker)


func _count(lots: Array) -> int:
	var n := 0
	for l in lots:
		n += int(l["qty"])
	return n


func taste_cap() -> int:
	return Balance.TASTE_CAP + int(upgrades["cap_breaker"])


func dial_range(taste_i: int) -> int:
	return int(upgrades["taste_" + Balance.TASTES[taste_i]])


func pot_count() -> int:
	return 1 + floori(int(upgrades["kitchen"]) / 2.0)


func brew_time() -> float:
	return Balance.BREW_TIME / (1.0 + 0.15 * int(upgrades["kitchen"]))


func recipe_taste(recipe: String, slot_ingredients: Array, dial_offsets: Array) -> Array:
	var base: Array = WorldDB.RECIPES[recipe]["base"]
	var t := [float(base[0]), float(base[1]), float(base[2])]
	for ing in slot_ingredients:
		if ing == "" or not WorldDB.INGREDIENTS.has(ing):
			continue
		var it: Array = WorldDB.INGREDIENTS[ing]["taste"]
		for i in 3:
			t[i] += float(it[i])
	var cap := float(taste_cap())
	for i in 3:
		var r := dial_range(i)
		var off := clampi(int(dial_offsets[i]) if i < dial_offsets.size() else 0, -r, r)
		t[i] = clampf(t[i] + off, 0.0, cap)
	return t


func can_brew(recipe: String, slot_ingredients: Array) -> bool:
	if pots.size() >= pot_count() or not recipes.has(recipe):
		return false
	var need := {}
	for ing in slot_ingredients:
		if ing != "":
			need[ing] = int(need.get(ing, 0)) + 1
	for ing in need:
		if int(ingredients.get(ing, 0)) < int(need[ing]):
			return false
	return true


func brew(recipe: String, slot_ingredients: Array, dial_offsets: Array) -> bool:
	if not can_brew(recipe, slot_ingredients):
		return false
	for ing in slot_ingredients:
		if ing != "":
			ingredients[ing] = int(ingredients[ing]) - 1
	pots.append({"recipe": recipe, "taste": recipe_taste(recipe, slot_ingredients, dial_offsets),
				 "portions": Balance.BATCH_PORTIONS, "value_mult": float(WorldDB.RECIPES[recipe].get("value", 1.0)),
				 "end": now() + brew_time()})
	_commit()
	return true


## Applies a ready sauce to raw meat, most valuable cuts first. Locks freshness.
func apply_sauce(sauce_i: int) -> int:
	if sauce_i < 0 or sauce_i >= sauces.size():
		return 0
	var sauce: Dictionary = sauces[sauce_i]
	raw_meat.sort_custom(func(a, b): return float(a["value"]) * float(a["fresh"]) > float(b["value"]) * float(b["fresh"]))
	var used := 0
	while sauce["portions"] > 0 and not raw_meat.is_empty():
		var lot: Dictionary = raw_meat[0]
		var n := mini(int(lot["qty"]), int(sauce["portions"]))
		sauced_meat.append({"cut": lot["cut"], "qty": n, "value": lot["value"], "fresh": lot["fresh"],
							"taste": sauce["taste"].duplicate(), "value_mult": sauce["value_mult"], "recipe": sauce["recipe"]})
		lot["qty"] = int(lot["qty"]) - n
		sauce["portions"] = int(sauce["portions"]) - n
		used += n
		if lot["qty"] <= 0:
			raw_meat.remove_at(0)
	if int(sauce["portions"]) <= 0:
		sauces.remove_at(sauce_i)
	_commit()
	return used


func shoggoth_value() -> int:
	var v := 0.0
	for l in raw_meat:
		v += float(l["value"]) * Balance.SHOGGOTH_MULT * int(l["qty"])
	return int(round(v))


func feed_shoggoth() -> int:
	var v := shoggoth_value()
	cash += v
	stats["shoggoth_cash"] = int(stats.get("shoggoth_cash", 0)) + v
	raw_meat.clear()
	_commit()
	return v


func smoker_capacity() -> int:
	return Balance.SMOKER_BASE + Balance.SMOKER_PER_LEVEL * int(upgrades["smoker"])


func target_faction() -> String:
	if smoker_target != "":
		return smoker_target
	return Market.faction_of_dest(parked)


## Moves sauced meat into the smoker, the cuts worth most to the target faction first.
func load_smoker() -> int:
	var fac := target_faction()
	var t := now()
	sauced_meat.sort_custom(func(a, b): return Market.unit_price(a, fac, t) > Market.unit_price(b, fac, t))
	var room := smoker_capacity() - smoker_count()
	var moved := 0
	while room > 0 and not sauced_meat.is_empty():
		var lot: Dictionary = sauced_meat[0]
		var n := mini(room, int(lot["qty"]))
		var part := lot.duplicate(true)
		part["qty"] = n
		smoker.append(part)
		lot["qty"] = int(lot["qty"]) - n
		if lot["qty"] <= 0:
			sauced_meat.remove_at(0)
		room -= n
		moved += n
	_commit()
	return moved


func set_smoker_target(fac: String) -> void:
	smoker_target = fac
	_commit()


func unload_smoker() -> void:
	for l in smoker:
		sauced_meat.append(l)
	smoker.clear()
	_commit()


# ======================================================================= runs
func prepare_run() -> void:
	if smoker.is_empty():
		load_smoker()
	in_run = true
	stats["runs"] = int(stats["runs"]) + 1
	save_game()


func current_dest_data() -> Dictionary:
	return WorldDB.DESTINATIONS[destination]


func blueprint_for_dest(dest: String) -> Dictionary:
	for fid in FuelDB.FUELS:
		var bp: Dictionary = FuelDB.FUELS[fid]["blueprint"]
		if bp.get("dest", "") == dest and not still_blueprints.has(fid):
			return {"fuel": fid, "threat": int(bp["threat"])}
	return {}


## result: extracted, threat, time, kills, dest, raw {cut: [qty, value]}, mats {}, ingredients {},
## salvage [items], blueprint (fuel id), cook_frac
func bank_run(result: Dictionary) -> void:
	in_run = false
	var extracted: bool = result.get("extracted", false)
	var threat := int(result.get("threat", 0))
	var dest: String = result.get("dest", destination)
	stats["kills"] = int(stats["kills"]) + int(result.get("kills", 0))
	stats["best_threat"] = maxi(int(stats["best_threat"]), threat)
	best_threat_at[dest] = maxi(int(best_threat_at.get(dest, 0)), threat)
	stats["best_time"] = maxf(float(stats["best_time"]), float(result.get("time", 0.0)))
	var mat_gain: Dictionary = result.get("mats", {})
	var ing_gain: Dictionary = result.get("ingredients", {})
	var lost_share := 0.0
	if extracted:
		stats["extractions"] = int(stats["extractions"]) + 1
		var raw: Dictionary = result.get("raw", {})
		for key in raw:
			var e: Array = raw[key]
			raw_meat.append({"cut": key.split("@")[0], "qty": int(e[0]), "value": float(e[1]), "fresh": 1.0})
		stash.append_array(result.get("salvage", []))
		var bp: String = result.get("blueprint", "")
		if bp != "" and not still_blueprints.has(bp):
			still_blueprints.append(bp)
		var frac := clampf(float(result.get("cook_frac", 0.0)), 0.0, 1.0)
		var leftover := []
		for l in smoker:
			var done := int(floor(int(l["qty"]) * frac + 0.0001))
			if done > 0:
				var c: Dictionary = l.duplicate(true)
				c["qty"] = done
				cooked_meat.append(c)
			if int(l["qty"]) - done > 0:
				var rest: Dictionary = l.duplicate(true)
				rest["qty"] = int(l["qty"]) - done
				leftover.append(rest)
		smoker.clear()
		sauced_meat.append_array(leftover)
	else:
		stats["deaths"] = int(stats["deaths"]) + 1
		lost_share = minf(Balance.MAT_DEATH_LOSS_MAX, Balance.MAT_DEATH_LOSS_BASE + Balance.MAT_DEATH_LOSS_PER_THREAT * threat)
		for l in smoker:
			var c: Dictionary = l.duplicate(true)
			c["over"] = true
			cooked_meat.append(c)
		smoker.clear()
	for m in mat_gain:
		add_mat(m, floor(float(mat_gain[m]) * (1.0 - lost_share)), false)
	for ing in ing_gain:
		var n := int(floor(int(ing_gain[ing]) * (1.0 - lost_share)))
		if n > 0:
			add_ingredient(ing, n, false)
	result["lost_share"] = lost_share
	last_run = result
	_commit()


# ======================================================================= sales + reputation
func sell_interval() -> float:
	return Balance.SELL_INTERVAL / (1.0 + Balance.COUNTER_SPEED_PER_LEVEL * int(upgrades["counter"]))


func _sell_one(t: float) -> float:
	if cooked_meat.is_empty():
		return 0.0
	var fac := Market.faction_of_dest(parked)
	var lot: Dictionary = cooked_meat[0]
	var price := Market.unit_price(lot, fac, t)
	cash += int(round(price))
	stats["sales_cash"] = int(stats["sales_cash"]) + int(round(price))
	stats["cuts_sold"] = int(stats["cuts_sold"]) + 1
	sales_today += price
	if fac != "":
		var taste: Array = lot.get("taste", [0, 0, 0])
		var dom := Market.dominant_taste(taste)
		fatigue[fac][dom] = minf(Balance.FATIGUE_MAX, float(fatigue[fac][dom]) + Balance.FATIGUE_PER_CUT)
		var fit := Market.fit(taste, fac, t)
		if fit > 1.0 and not lot.get("over", false):
			_add_rep(fac, (fit - 1.0) * Balance.REP_PER_GOOD_CUT)
	lot["qty"] = int(lot["qty"]) - 1
	if lot["qty"] <= 0:
		cooked_meat.remove_at(0)
	return price


func _add_rep(fac: String, pts: float) -> void:
	var before := Market.rep_level(fac)
	rep[fac] = float(rep[fac]) + pts
	var after := Market.rep_level(fac)
	for lvl in range(before + 1, after + 1):
		_grant_rep_reward(fac, lvl)


func _grant_rep_reward(fac: String, lvl: int) -> void:
	if int(rep_rewards_claimed[fac]) >= lvl:
		return
	rep_rewards_claimed[fac] = lvl
	var r: Dictionary = WorldDB.FACTIONS[fac]["rewards"].get(lvl, {})
	if r.has("recipe") and not recipes.has(r["recipe"]):
		recipes.append(r["recipe"])
	if r.has("set_blueprint") and SetDB.SETS.has(r["set_blueprint"]):
		for piece in SetDB.SETS[r["set_blueprint"]]["pieces"]:
			if not set_blueprints.has(piece):
				set_blueprints.append(piece)
	notify.emit("%s reputation %d: %s" % [WorldDB.FACTIONS[fac]["name"], lvl, r.get("text", "")], UITheme.ACCENT)


func rare_available(ing: String) -> String:
	for fac in WorldDB.FACTIONS:
		for lvl in WorldDB.FACTIONS[fac]["rewards"]:
			var r: Dictionary = WorldDB.FACTIONS[fac]["rewards"][lvl]
			if r.get("rare", "") == ing and Market.rep_level(fac) >= int(lvl):
				return fac
	return ""


func buy_rare(ing: String) -> bool:
	if rare_available(ing) == "" or not pay({"cash": int(WorldDB.INGREDIENTS[ing]["price"])}):
		return false
	add_ingredient(ing, 1, false)
	_commit()
	return true


# ======================================================================= cats
func cat_queue_cap() -> int:
	return Balance.CAT_QUEUE_BASE + Balance.CAT_QUEUE_PER_LEVEL * int(upgrades["cat_queue"])


func cat_interval() -> float:
	return Balance.CAT_INTERVAL / (1.0 + Balance.CATNIP_SPEED_PER_LEVEL * int(upgrades["catnip"]))


func random_coat() -> String:
	var lure_group := ""
	if active_lure != "" and WorldDB.LURES.has(active_lure):
		lure_group = WorldDB.LURES[active_lure]["coat"]
	var total := 0.0
	var w := {}
	for c in WorldDB.CATS:
		var cw: float = WorldDB.CATS[c]["weight"]
		if WorldDB.CATS[c]["group"] == lure_group:
			cw *= Balance.LURE_WEIGHT
		w[c] = cw
		total += cw
	var r := rng.randf() * total
	for c in w:
		r -= w[c]
		if r <= 0.0:
			return c
	return "short"


## Pops the front cat; returns {coat, kind, amount, id, text}.
func high_five() -> Dictionary:
	if cat_queue.is_empty():
		return {}
	var coat: String = cat_queue.pop_front()
	stats["cats"] = int(stats["cats"]) + 1
	var res := {"coat": coat}
	match WorldDB.CATS[coat]["reward"]:
		"cash":
			var amt := int(round((Balance.CAT_CASH_BASE + Balance.CAT_CASH_PER_BEST_THREAT * int(stats["best_threat"])) * rng.randf_range(0.8, 1.4)))
			cash += amt
			stats["cat_cash"] = int(stats.get("cat_cash", 0)) + amt
			res.merge({"kind": "cash", "amount": amt, "text": "+" + UITheme.money(amt)})
		"materials":
			var m: String = WorldDB.MAT_ORDER[rng.randi_range(0, 2)]
			var n := rng.randi_range(1, 2)
			add_mat(m, n, true)
			res.merge({"kind": "mat", "id": m, "amount": n, "text": "+%d %s" % [n, WorldDB.MATERIALS[m]["name"]]})
		_:
			var ing: String = WorldDB.COMMON_INGREDIENTS[rng.randi_range(0, WorldDB.COMMON_INGREDIENTS.size() - 1)]
			add_ingredient(ing, 1, true)
			res.merge({"kind": "ingredient", "id": ing, "amount": 1, "text": "+1 %s" % WorldDB.INGREDIENTS[ing]["name"]})
	changed.emit()
	return res


# ======================================================================= real time
func advance_time() -> void:
	var t := now()
	var dt := t - last_tick
	if dt <= 0.0:
		last_tick = t
		return
	var before := [cash, pots.size(), sauces.size(), cat_queue.size(), cooked_meat.size()]
	var remaining := dt
	var clock := last_tick
	while remaining > 0.0:
		var step := minf(remaining, 300.0)
		clock += step
		_tick_systems(step, clock)
		remaining -= step
	last_tick = t
	ticked.emit()
	var after := [cash, pots.size(), sauces.size(), cat_queue.size(), cooked_meat.size()]
	if before != after:
		changed.emit()


func _tick_systems(dt: float, t: float) -> void:
	var hours := dt / 3600.0
	# brewing
	var still_brewing := []
	for p in pots:
		if float(p["end"]) <= t:
			sauces.append({"recipe": p["recipe"], "taste": p["taste"], "portions": p["portions"], "value_mult": p["value_mult"]})
			notify.emit("Sauce ready: " + WorldDB.RECIPES[p["recipe"]]["name"], UITheme.GOOD)
		else:
			still_brewing.append(p)
	pots = still_brewing
	# material vats
	for m in WorldDB.MAT_ORDER:
		var lvl := int(upgrades["vat_" + m])
		if lvl > 0:
			add_mat(m, Balance.VAT_PER_LEVEL_PER_HOUR * lvl * hours, true)
	# raw meat spoils
	var rate := Balance.RAW_DECAY_PER_HOUR * pow(Balance.FREEZER_DECAY_MULT, int(upgrades["freezer"]))
	for l in raw_meat:
		l["fresh"] = maxf(Balance.RAW_FLOOR, float(l["fresh"]) - rate * hours)
	# fatigue recovers
	var keep := pow(1.0 - Balance.FATIGUE_RECOVERY_PER_HOUR, hours)
	for fac in fatigue:
		for i in 3:
			fatigue[fac][i] = float(fatigue[fac][i]) * keep
	# cats queue up
	if cat_queue.size() < cat_queue_cap():
		cat_acc += dt / cat_interval()
		while cat_acc >= 1.0 and cat_queue.size() < cat_queue_cap():
			cat_queue.append(random_coat())
			cat_acc -= 1.0
	else:
		cat_acc = 0.0
	# the truck's counter keeps selling (the crew minds it while you fight)
	if cooked_meat.is_empty():
		sell_acc = 0.0
	else:
		sell_acc += dt / sell_interval()
		while sell_acc >= 1.0 and not cooked_meat.is_empty():
			_sell_one(t)
			sell_acc -= 1.0


func _commit() -> void:
	save_game()
	changed.emit()
