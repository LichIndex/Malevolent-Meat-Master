extends Node
## v0.6.10 checks (no display needed): the build's identity, Tab toggling the flamethrower
## sheet, heat you have to manage, a cat for every resource, and sets that roll in any slot.
##   godot --headless --path . res://tests/v0610_test.tscn

const TEST_SAVE := "user://v0610_test_save.json"
const GUN_SLOTS := ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.new_game()
	_identity()
	await _tab()
	_heat()
	_cats()
	_sets()
	_set_bonus_any_slot()
	_blueprint_migration()
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _identity() -> void:
	# (v0.7.0 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0610", "MalevolentMeatMaster_v070", "MalevolentMeatMaster_v071", "MalevolentMeatMaster_v072", "MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


# ----------------------------------------------------------------------- Tab
func _key(k: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = pressed
		Input.parse_input_event(e)
		await get_tree().process_frame
		await get_tree().process_frame


func _tab() -> void:
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	for i in 3:
		await get_tree().process_frame
	# a focused control used to swallow Tab (Godot's "next control" key)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	hub.add_child(b)
	var b2 := Button.new()
	b2.focus_mode = Control.FOCUS_ALL
	hub.add_child(b2)
	b.grab_focus()
	await _key(KEY_TAB)
	check(hub.game_menu.visible and hub.game_menu.status.visible, "Tab opens the flamethrower sheet even with a button focused")
	await _key(KEY_TAB)
	check(not hub.game_menu.visible and not hub.game_menu.status.visible, "and Tab closes it again")
	await _key(KEY_C)
	await _key(KEY_TAB)
	check(not hub.game_menu.visible, "C opens it, Tab closes it (they're the same key)")
	var le := LineEdit.new()
	hub.add_child(le)
	le.grab_focus()
	await _key(KEY_C)
	check(not hub.game_menu.visible, "typing a C in a name field doesn't open it")
	hub.queue_free()
	await get_tree().process_frame


# ----------------------------------------------------------------------- heat
func _kit(tier: int, shroud: String, fuels: Array) -> Dictionary:
	var G := GameState
	G.new_game()
	if tier > 0:
		var lanes := {"line": "gusher", "nozzle": "lance", "chassis": "rack", "pump": "booster", "igniter": "smoulder", "filter": "distiller", "shroud": shroud}
		for slot in lanes:
			var it := G.make_item(ItemDB.lane_part(lanes[slot], tier), 2, [])
			G.stash.append(it)
			G.equip(it["uid"])
	for i in fuels.size():
		G.plots[i] = {"open": true, "fuel": fuels[i], "level": 3, "tank_level": 1, "attach": [null, null, null, null]}
		G.set_tank_fuel(i, fuels[i])
	return G.compute_loadout()


## Seconds of solid fire from cold to overheated.
static func _to_overheat(lo: Dictionary) -> float:
	return float(lo["heat_cap"]) / (float(lo["flow"]) * float(lo["tanks"][0]["heat"]))


func _heat() -> void:
	var G := GameState
	check(is_equal_approx(G.heat_curve(Balance.HEAT_FLOW_REF), Balance.HEAT_GAIN) and G.heat_curve(8.0) > G.heat_curve(80.0), "heat per unit rises for slow guns and eases off for fast ones")
	var starter := _to_overheat(_kit(0, "", ["fuel_lard"]))
	var t1 := _to_overheat(_kit(1, "heatsink", ["fuel_lard", "fuel_napalm"]))
	var t2 := _to_overheat(_kit(2, "heatsink", ["fuel_lard", "fuel_napalm"]))
	var t4 := _to_overheat(_kit(4, "heatsink", ["fuel_lard", "fuel_napalm"]))
	check(starter < 20.0, "even the starter gun overheats in under 20 s of solid fire (%.1f s; v0.6.9: 52 s)" % starter)
	check(t1 > 4.0 and t1 < 9.0 and t2 > 4.0 and t2 < 9.0 and t4 > 4.0 and t4 < 9.0,
		"a two-tank Heatsink kit overheats after 4-9 s at every tier (T1 %.1f, T2 %.1f, T4 %.1f s)" % [t1, t2, t4])
	var ins := _to_overheat(_kit(2, "insulated", ["fuel_lard", "fuel_napalm"]))
	var hot := _to_overheat(_kit(2, "heatsink", ["fuel_hooch"]))
	check(ins > t2 * 1.5 and hot < t2, "Insulated still holds much longer (%.1f s) and hot fuels still run hotter (Hooch %.1f s)" % [ins, hot])
	var lo := _kit(2, "heatsink", ["fuel_lard", "fuel_napalm"])
	var cool_s: float = Balance.HEAT_COOL_DELAY + float(lo["heat_cap"]) / float(lo["cool"])
	check(cool_s < 5.0, "and cools from full in a few seconds (%.1f s)" % cool_s)
	Balance.apply_rules({"HEAT_GAIN": 1.0, "HEAT_FLOW_EXP": 0.0})
	check(is_equal_approx(G.heat_curve(8.0), 1.0) and is_equal_approx(G.heat_curve(140.0), 1.0), "the lab can switch back to v0.6.9's heat (HEAT_GAIN 1, HEAT_FLOW_EXP 0)")
	var old := _to_overheat(_kit(0, "", ["fuel_lard"]))
	check(old > 40.0, "(which overheated the starter in %.0f s)" % old)
	Balance.HEAT_GAIN = 2.0
	Balance.HEAT_FLOW_EXP = 0.5


# ----------------------------------------------------------------------- cats
func _cats() -> void:
	var G := GameState
	# v0.9.50: every coat pays from a small table (it was one resource a coat)
	var kinds := {}
	for c in WorldDB.CATS:
		for pay in WorldDB.CATS[c]["pays"]:
			kinds[String(pay[0]) + ("_" + String(pay[2]["mat"]) if (pay[2] as Dictionary).has("mat") else "")] = c
	var all_there := true
	for k in ["cash", "mat_scrap", "mat_chem", "mat_bits", "ingredient", "rare_ingredient", "favor", "exomat", "choice"]:
		if not kinds.has(k):
			all_there = false
	check(all_there and WorldDB.CATS.size() == 12, "a cat for every resource: %s" % str(kinds))
	var common := 1e9
	for c in ["long", "short", "glow", "mutant", "hairless"]:
		common = minf(common, float(WorldDB.CATS[c]["weight"]))
	var rare_ok: bool = float(WorldDB.CATS["calico"]["weight"]) < common and float(WorldDB.CATS["tuxedo"]["weight"]) < common and float(WorldDB.CATS["radiant"]["weight"]) < common \
		and float(WorldDB.CATS["radiant"]["weight"]) >= common / 5.0
	check(rare_ok, "the rarer resources' cats are a little less common (calico, tuxedo, radiant)")
	var art_ok := true
	for c in WorldDB.CATS:
		var tex := Art.texture(WorldDB.CATS[c]["art"])
		if tex == null or Art.frame_count(WorldDB.CATS[c]["art"]) < 2:
			art_ok = false
	check(art_ok, "every cat has a sitting and a high-five frame")
	G.new_game()
	G.rng.seed = 610
	var ok := true
	var said := []
	for c in ["long", "short", "glow", "mutant", "hairless", "calico", "tuxedo"]:
		var pay: Array = WorldDB.CATS[c]["pays"][0]
		var before := {"cash": G.cash, "favor": G._sum_values(G.favor), "mats": G.mats.duplicate(), "ings": G.ingredients.duplicate()}
		G.cat_queue = [c]
		var r := G.high_five(String((pay[2] as Dictionary).get("mat", pay[0])))
		match String(pay[0]):
			"cash":
				ok = ok and G.cash > float(before["cash"])
			"mat":
				ok = ok and float(G.mats[pay[2]["mat"]]) > float(before["mats"][pay[2]["mat"]])
			"ingredient", "rare_ingredient":
				var ing: String = r.get("id", "")
				ok = ok and int(G.ingredients.get(ing, 0)) > int(before["ings"].get(ing, 0)) and bool(WorldDB.INGREDIENTS[ing].get("rare", false)) == (String(pay[0]) == "rare_ingredient")
			"favor":                                     # v0.9.26: favor with the parked (or lowest-reputation) faction
				ok = ok and G._sum_values(G.favor) > float(before["favor"])
		said.append("%s: %s" % [c, G.cat_reward_name(c)])
	check(ok, "each cat brings the first thing on its table (%s)" % ", ".join(PackedStringArray(said)))
	for old in ["long", "short", "hairless", "mutant"]:
		if not WorldDB.CATS.has(old):
			ok = false
	check(ok, "an older save's cats are still valid")


# ----------------------------------------------------------------------- sets
func _sets() -> void:
	var every := true
	var ids_ok := true
	var bonus_ok := true
	var seen := {}
	for sid in SetDB.SETS:
		var slots := []
		for pid in SetDB.SETS[sid]["pieces"]:
			slots.append(String(SetDB.PIECES[pid]["slot"]))
			if seen.has(pid):
				ids_ok = false
			seen[pid] = true
		slots.sort()
		var want := GUN_SLOTS.duplicate()
		want.sort()
		if slots != want:
			every = false
		for n in [2, 3, 4]:
			if not SetDB.SETS[sid]["bonus"].has(n):
				bonus_ok = false
	check(every, "every set has a piece for each of the seven gun slots")
	check(ids_ok and SetDB.PIECES.size() == 126, "126 pieces with their own ids (v0.9.39: eighteen sets; 70 before)")
	check(bonus_ok, "and keeps its 2, 3 and 4-piece bonuses")
	var G := GameState
	G.new_game()
	G.rng.seed = 6100
	var slots_seen := {}
	for i in 600:
		var it := G.random_set_piece("outskirts", 14.0)
		slots_seen[G.item_slot(it)] = true
	check(slots_seen.size() == 7, "set pieces drop in every slot (%s)" % str(slots_seen.keys()))


## Grease Fire used to be nozzle/shroud/filter/chassis; now its line, pump and igniter count too.
func _set_bonus_any_slot() -> void:
	var G := GameState
	G.new_game()
	var worn := []
	for slot in ["line", "pump", "igniter"]:
		var it := G.make_item("grease_" + slot, 2, [])
		it["tier"] = 2
		it["lane"] = G.random_lane(slot)
		G.stash.append(it)
		G.equip(it["uid"])
		worn.append(slot)
	check(_count_set("grease") == 3, "three new-slot Grease Fire pieces (line, pump, igniter) count as three")
	var nz := G.make_item(_piece_for("grease", "nozzle"), 2, [])
	nz["tier"] = 2
	nz["lane"] = G.random_lane("nozzle")
	G.stash.append(nz)
	G.equip(nz["uid"])
	check(_count_set("grease") == 4, "and a fourth in any slot completes the set")
	var lo4 := G.compute_loadout()
	check((lo4["set_lines"] as Array).size() >= 3, "all three Grease Fire bonuses are on (%d lines)" % (lo4["set_lines"] as Array).size())


func _piece_for(sid: String, slot: String) -> String:
	for pid in SetDB.SETS[sid]["pieces"]:
		if SetDB.PIECES[pid]["slot"] == slot:
			return pid
	return ""


func _count_set(sid: String) -> int:
	var n := 0
	for slot in GameState.equipped:
		var it := GameState.find_item(int(GameState.equipped[slot]))
		if not it.is_empty() and GameState.item_set(it) == sid:
			n += 1
	return n


## A reputation reward that gave a set's blueprints before v0.6.10 gives its new pieces too.
func _blueprint_migration() -> void:
	var G := GameState
	G.new_game()
	var fac := ""
	var lvl := 0
	var sid := ""
	for f in WorldDB.FACTIONS:
		for l in WorldDB.FACTIONS[f]["rewards"]:
			if WorldDB.FACTIONS[f]["rewards"][l].has("set_blueprint"):
				fac = f
				lvl = int(l)
				sid = WorldDB.FACTIONS[f]["rewards"][l]["set_blueprint"]
	if sid == "":
		check(true, "(no reputation reward gives set blueprints)")
		return
	G.rep_rewards_claimed[fac] = lvl
	var old_four: Array = (SetDB.SETS[sid]["pieces"] as Array).slice(0, 4)
	G.set_blueprints = old_four.duplicate()
	G.save_game()
	G.load_game()
	var all_in := true
	for pid in SetDB.SETS[sid]["pieces"]:
		if not G.set_blueprints.has(pid):
			all_in = false
	check(all_in, "a claimed %s reward now gives all seven %s blueprints" % [fac, SetDB.SETS[sid]["name"]])
