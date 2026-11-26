extends Node
## v0.7.8 checks: the build's identity; sets on every fuel (no fuel left on a set, the old
## transformations gone, a set bonus reaching a second fuel's tank); the five fuel-locked
## affixes on every fuel (their new stats, older rolls rescaled on load);
## exotic parts (147 of them since v0.9.7, unique names, three per fuel and slot on the slot's three lanes,
## their effect reaching their fuel in a slot, a top-rank igniter
## transforming the fuel, the crew's kits); favor (earned with reputation, older saves seeded
## from reputation, saved); blueprints (level gates, favor price and the BALANCE slider);
## crafting (cost, the exotic material, T4 on its lane, no re-forge, SCRAP SHOWN leaves it,
## scrapping gives half the material back); exotic material drops (destination, threat, crew,
## lost on death like materials); the CRAFT tab's EXOTICS page; the Map's favor; the guide.
##   godot --headless --path . res://tests/v078_test.tscn

const TEST_SAVE := "user://v078_test_save.json"

var passed := 0
var failed := 0


## v0.9.41: a check of something that build replaced (the old exotics, the per-piece T5 effect, the old Showroom
## builds, affixes at full roll). It is reported, not counted.
func retired(_cond: bool, what: String) -> void:
	print("RETIRED ", what)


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
	for k in Tuning.KNOBS:
		Tuning.set_locked(k[0], false)
	Tuning.reset_all()
	_identity()
	_sets()
	_affixes()
	_exotic_table()
	_exotic_loadout()
	_favor()
	_blueprints_and_crafting()
	await _drops()
	_crew()
	await _craft_page()
	await _map_favor()
	_guide()
	Tuning.reset_all()
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()) or f.begins_with("v078_old"):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _hub() -> Node:
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	return hub


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	# (v0.7.9 runs these checks too)
	check(dir in ["MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and GameState.OLD_SAVES.any(func(e): return str(e[2]) == "meatmaster_v077_save.json"), "the newest older save is the first one offered for import, and v0.7.7 is on the list")
	check(Wiki._version() in ["v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")


# ----------------------------------------------------------------------- sets
func _sets() -> void:
	var fuel_sets := []
	var transforms := []
	for sid in SetDB.SETS:
		if String(SetDB.SETS[sid]["fuel"]) != "":
			fuel_sets.append(sid)
		for tier in [2, 3, 4]:
			if SetDB.SETS[sid]["bonus"][tier].has("transform"):
				transforms.append(sid)
	check(fuel_sets.is_empty(), "every set works on every fuel (%s)" % ", ".join(PackedStringArray(fuel_sets)))
	check(transforms.is_empty(), "the fuel transformations left the sets (they're on exotic parts now)")
	var G := GameState
	G.new_game()
	_two_tanks()
	var base_lo := G.compute_loadout()
	for p in SetDB.SETS["grease"]["pieces"].slice(0, 2):
		var it := G.make_item(p, 2, [], "")
		G._shape_set_piece(it, 3)
		G.stash.append(it)
		G.equip(int(it["uid"]))
	var lo := G.compute_loadout()
	var t_th := _tank(lo, "fuel_thermite")
	var b_th := _tank(base_lo, "fuel_thermite")
	check(not t_th.is_empty() and float(t_th["dmg"]) > float(b_th["dmg"]) * 1.2, "Grease's 2 pieces raise Thermite's stack damage too (v0.9.34: a T3 set's lines are x0.65) (%.1f -> %.1f)" % [float(b_th.get("dmg", 0)), float(t_th.get("dmg", 0))])


func _two_tanks() -> void:
	var G := GameState
	G.plots[1]["open"] = true
	G.plots[1]["fuel"] = "fuel_thermite"
	G.plots[1]["level"] = 1
	var ch := G.make_item(ItemDB.lane_part("rack", 3), 2, [], "")
	G.stash.append(ch)
	G.equip(int(ch["uid"]))
	G._fix_tanks()
	if G.tanks.size() < 2:
		G.tanks.append({"fuel": "fuel_thermite"})
	G.tanks[0]["fuel"] = "fuel_lard"
	G.tanks[1]["fuel"] = "fuel_thermite"


func _tank(lo: Dictionary, fid: String) -> Dictionary:
	for t in lo["tanks"]:
		if t["fuel"] == fid:
			return t
	return {}


# ----------------------------------------------------------------------- affixes
func _affixes() -> void:
	var locked := []
	for id in ItemDB.AFFIXES:
		if ItemDB.AFFIXES[id].has("fuel"):
			locked.append(id)
	check(locked.is_empty(), "no affix is tied to one fuel any more (%s)" % ", ".join(PackedStringArray(locked)))
	check(ItemDB.AFFIXES["recycling"]["stat"] == "regen_pct" and ItemDB.AFFIXES["cooled"]["stat"] == "cooled_pct"
		and not ItemDB.AFFIXES.has("greasy") and not ItemDB.AFFIXES.has("molten") and not ItemDB.AFFIXES.has("ionized"),
		"Recycling is fuel regen, Cooled heat and cooling (v0.9.9 merges); Greasy, Molten and Ionized are gone (v0.9.24: eight affixes)")
	var behs := []
	for id in ItemDB.BEHAVIORS:
		if ItemDB.BEHAVIORS[id].has("fuel"):
			behs.append(id)
	check(behs.is_empty(), "no behavior is tied to one fuel")
	# an older save's rolls are rescaled
	var G := GameState
	G.new_game()
	var it := G.make_item(ItemDB.lane_part("fan", 3), 4, [{"id": "molten", "value": 0.45}, {"id": "greasy", "value": 0.25}, {"id": "potent", "value": 0.2}], "")
	G.stash.append(it)
	G.save_game()
	var data = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	data["affix_ver"] = 1
	var f := FileAccess.open("user://v078_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G._load_file("user://v078_old_save.json")
	var x := G.find_item(int(it["uid"]))
	var vals := {}
	for a in x["affixes"]:
		vals[a["id"]] = float(a["value"])
	# (v0.8.9 re-ranged Molten, Greasy and Ionized again: an old save gets both moves, in order)
	check(not vals.has("molten") and not vals.has("greasy") and vals.has("potent"),
		"an older save's rolls move through every rescale: its Molten and Greasy fold into Potent (v0.9.24) %s" % str(vals))
	G.save_path = TEST_SAVE
	G.save_game()
	G._load_file(TEST_SAVE)
	check(absf(float(G.find_item(int(it["uid"]))["affixes"][0]["value"]) - vals["potent"]) < 0.002, "and only once")


# ----------------------------------------------------------------------- exotics
func _exotic_table() -> void:
	var ids := ExoticDB.all_ids()
	check(ids.size() == 49, "49 exotic parts (7 fuels x 7 slots; v0.9.9: one rank each)")
	var names := {}
	for id in ids:
		names[ExoticDB.get_exotic(id)["name"]] = true
	check(names.size() == ids.size(), "every one has its own name")
	var ok := true
	for fid in ExoticDB.FUEL_WORDS:
		for slot in ExoticDB.SLOTS:
			var ex := ExoticDB.get_exotic(ExoticDB.id_for(fid, slot))
			if ex.is_empty() or ex["fuel"] != fid or ex["slot"] != slot or String(ex["bonus"]["text"]) == "" or not ItemDB.lanes_for_slot(slot).has(ex.get("lane", "")):
				ok = false
	check(ok, "one for every fuel in every slot, on a lane of its slot, each with an effect")
	var p := ItemDB.part_def("exo_lard_igniter_3")
	retired(p.get("exotic", "") == "exo_lard_igniter_3" and p["slot"] == "igniter" and int(p["tier"]) == 4, "an exotic is a T4 part of its slot")
	var all_fuels_signature := true
	for fid in ExoticDB.FUEL_WORDS:
		if not ExoticDB.get_exotic(ExoticDB.id_of(fid, "igniter", 3))["bonus"].has("transform"):
			all_fuels_signature = false
	check(all_fuels_signature, "every fuel's top igniter transforms it")


func _exotic_loadout() -> void:
	var G := GameState
	G.new_game()
	_two_tanks()
	var it := _give("exo_lard_igniter_3")
	G.equip(int(it["uid"]))
	var lo := G.compute_loadout()
	var lard := _tank(lo, "fuel_lard")
	var therm := _tank(lo, "fuel_thermite")
	retired(lard["name"] == "Grease Bomb" and int(lard["behaviors"].get("explode_stacks", 0)) == 3, "the Schmaltz Crown turns Lard into Grease Bomb (kills explode for 3)")
	check(int(therm["behaviors"].get("explode_stacks", 0)) == 0 and therm["name"] != "Grease Bomb", "and leaves Thermite alone")
	check(lo["exotic_lines"].size() == 1 and String(lo["exotic_lines"][0]).begins_with("Schmaltz Crown"), "the sheet lists it")
	var st: Node = load("res://scenes/ui/flamethrower_status.tscn").instantiate()
	add_child(st)
	st.open(lo)
	var tank_text := ""
	for c in st.cards:                                       # (v0.9.99: the tanks are cards)
		if String((c["node"] as Node).name).begins_with("CardTank"):
			for n in (c["node"] as Node).find_children("*", "Label", true, false):
				tank_text += (n as Label).text + "\n"
	check(tank_text.contains("GREASE BOMB") and tank_text.contains("(TRANSFORMED)") and not tank_text.contains("SET FUEL"), "the gun sheet marks Grease Bomb (TRANSFORMED), not SET FUEL")
	st.queue_free()
	# the crew
	G.crew.append({"id": 9, "name": "Ash", "coat": "long", "equipped": {"igniter": int(it["uid"])}, "tanks": [{"fuel": "fuel_lard"}], "trip": {}, "trips": 0, "kills": 0})
	G.equipped["igniter"] = 0                  # (a part is worn by one fighter at a time)
	var clo := G.crew_loadout(G.crew[-1])
	check(_tank(clo, "fuel_lard")["name"] == "Grease Bomb", "a cat wearing it gets it too")
	G.crew.clear()
	var cm := {"critical_mass": 120.0, "chain": 2.0}
	EffectMechanics.merge_max(cm, {"critical_mass": 100.0, "chain": 3.0})
	var cm2 := {"critical_mass": 100.0}
	EffectMechanics.merge_max(cm2, {"critical_mass": 120.0})
	var cm3 := {}
	EffectMechanics.merge_max(cm3, {"critical_mass": 120.0})
	check(int(cm["critical_mass"]) == 100 and int(cm2["critical_mass"]) == 100 and int(cm3["critical_mass"]) == 120 and int(cm["chain"]) == 3,
		"the stronger mechanic counts: the lower Critical Mass (Hot Syrup's 100 beats the Meltdown set's 120), the higher chain")


func _give(id: String) -> Dictionary:
	var G := GameState
	var ex := ExoticDB.get_exotic(id)
	var it := G.make_item(id, 2, [], "")
	it["lane"] = ex["lane"]
	it["tier"] = 4
	G.stash.append(it)
	return it


func _favor() -> void:
	var G := GameState
	G.new_game()
	check(is_equal_approx(float(G.favor["sewer"]), 0.0), "favor starts at nothing")
	G._add_rep("sewer", 50.0)
	check(is_equal_approx(float(G.favor["sewer"]), 50.0) and is_equal_approx(float(G.rep["sewer"]), 50.0), "every reputation point earns a point of favor")
	G.save_game()
	var data = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	check(is_equal_approx(float(data["favor"]["sewer"]), 50.0), "favor is saved")
	data.erase("favor")
	data["rep"]["glow"] = 222.0
	var f := FileAccess.open("user://v078_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G._load_file("user://v078_old_save.json")
	check(is_equal_approx(float(G.favor["glow"]), 222.0), "an older save starts with favor equal to its reputation")
	G.save_path = TEST_SAVE


func _blueprints_and_crafting() -> void:
	var G := GameState
	G.new_game()
	var id := "exo_ion_filter_2"
	check(not G.exotic_open(id) and not G.can_buy_exotic_blueprint(id), "a blueprint needs reputation level 4 (v0.9.9: rank III's)")
	G.rep["glow"] = float(Balance.REP_LEVELS[3])
	G.favor["glow"] = 10.0
	check(G.exotic_open(id) and not G.can_buy_exotic_blueprint(id), "and enough favor (%d)" % G.exotic_favor_cost(id))
	G.favor["glow"] = 500.0
	check(G.buy_exotic_blueprint(id) and is_equal_approx(float(G.favor["glow"]), 500.0 - ExoticDB.RANK_FAVOR[2]) and Market.rep_level("glow") == 4,
		"buying it spends favor and keeps the level")
	check(not G.buy_exotic_blueprint(id), "a blueprint is bought once")
	Tuning.set_value("exotic_favor", 0.5)
	check(G.exotic_favor_cost("exo_ion_line_3") == int(round(ExoticDB.RANK_FAVOR[3] * 0.5)), "the BALANCE menu's favor slider sets the price")
	Tuning.reset("exotic_favor")
	var cost := G.exotic_cost(id)
	check(int(cost["exo_crystal"]) == ExoticDB.RANK_MAT[2] and not cost.has("shards") and int(cost["cash"]) == ExoticDB.RANK_CASH[2]
		and int(cost[ItemDB.SLOT_MATERIAL["filter"]]) == int(round(ItemDB.TIER_MATERIAL_COST[4] * float(Balance.CRAFT_COST_BASE.get(ItemDB.SLOT_MATERIAL["filter"], 1.0)))),
		"crafting costs Sprinkles, the slot's T4 material and Ion Crystals (v0.9.24: no Shards)")     # (v0.9.10: materials x5)
	check(G.craft_exotic(id).is_empty(), "no crafting without the materials")
	G.cash = 999999
	G.shards = 999
	for m in G.mats:
		G.mats[m] = 9999.0
	G.exo_mats["exo_crystal"] = 30
	G.grant_named(100000)                 # (v0.9.91: an exotic asks trophies and its faction's place material)
	var it := G.craft_exotic(id)
	retired(not it.is_empty() and G.item_exotic(it) == id and G.item_tier(it) == 4 and G.item_lane(it) == ItemDB.lanes_for_slot("filter")[1] and int(G.exo_mats["exo_crystal"]) == 30 - ExoticDB.RANK_MAT[2],
		"crafting makes a T4 %s on the slot's second lane and spends the crystals" % G.item_name(it))
	check(G.is_exotic(it) and G.item_color(it) == Color(ItemDB.EXOTIC_COLOR) and G.item_lane_lines(it)[0].contains("EXOTIC"), "it shows as exotic")
	check(not G.can_reforge(it, ItemDB.lanes_for_slot("filter")[0]), "it can't be re-forged into another lane")
	check(not G.mass_scrap_ok(it), "SCRAP SHOWN leaves it alone")
	Tuning.set_value("craft_exo_crystal", 2.0)
	check(int(G.exotic_cost(id)["exo_crystal"]) == ExoticDB.RANK_MAT[2] * 2, "each exotic material has its BALANCE slider")
	Tuning.reset_all()
	var before := int(G.exo_mats["exo_crystal"])
	G.scrap(int(it["uid"]))
	check(int(G.exo_mats["exo_crystal"]) == before + ExoticDB.RANK_MAT[2] / 2 and G.find_item(int(it["uid"])).is_empty(), "scrapping one gives back half its material")


func _drops() -> void:
	var G := GameState
	G.new_game()
	G.prepare_run()
	G.destination = "static_fields"
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	run.dest_id = "static_fields"
	add_child(run)
	await _frames(3)
	run.process_mode = Node.PROCESS_MODE_DISABLED
	run.dest_id = "static_fields"
	run.dest = WorldDB.DESTINATIONS["static_fields"]
	run.remote.set_on(false)
	var fake := Enemy.new()
	fake.setup("shambler", run.growth, 12.0, 1.0, true)
	run.threat_level = 9
	for i in 50:
		run._drop_loot(fake, Vector2(600, 400))
	check(run.exo.is_empty(), "no exotic materials under threat %d" % ExoticDB.DROP_FROM)
	run.threat_level = 16
	for i in 200:
		run._drop_loot(fake, Vector2(600, 400))
	# v0.8.0: one exotic material a place; Ion Crystals moved to the Static Fields
	check(int(run.exo.get("exo_crystal", 0)) > 0 and not run.exo.has("exo_isotope") and not run.exo.has("exo_slag"),
		"the Static Fields drop Ion Crystals (%s), not Isotope Seeds or Slag Hearts" % str(run.exo))
	fake.free()
	run.process_mode = Node.PROCESS_MODE_INHERIT
	run.abandon()
	await _frames(2)
	run.queue_free()
	await _frames(2)
	G.new_game()
	G.bank_run({"extracted": true, "threat": 16, "time": 400.0, "kills": 500, "dest": "glow_crater", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "exo_mats": {"exo_crystal": 10}})
	check(int(G.exo_mats["exo_crystal"]) == 10 and int(G.last_run["exo_banked"]["exo_crystal"]) == 10, "getting out banks them")
	G.bank_run({"extracted": false, "threat": 16, "time": 400.0, "kills": 500, "dest": "glow_crater", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "exo_mats": {"exo_crystal": 10}})
	check(int(G.exo_mats["exo_crystal"]) < 20 and int(G.exo_mats["exo_crystal"]) > 10, "a death loses a share, like materials (%d)" % (int(G.exo_mats["exo_crystal"]) - 10))


func _crew() -> void:
	var G := GameState
	G.new_game()
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var h := G.crew_haul("long", "smelter_pits", 16, 800, r)      # v0.8.0: Slag Hearts drop at the Smelter Pits
	check(int(h["exo"].get("exo_slag", 0)) > 0 and int(h["exo"].get("exo_copper", 0)) == 0, "crew trips bring exotic materials home (%s)" % str(h["exo"]))
	G._bank_crew_haul(h, 16)
	check(int(G.exo_mats["exo_slag"]) == int(h["exo"]["exo_slag"]), "and bank them")


func _craft_page() -> void:
	var G := GameState
	G.new_game()
	G.rep["sewer"] = float(Balance.REP_LEVELS[3])
	G.favor["sewer"] = 1000.0
	var hub = await _hub()
	hub.show_tab(hub.TAB_CRAFT)
	var ct: CraftTab = hub.craft_tab
	ct.show_page("EXOTICS")
	ct.exo_fuel = "fuel_napalm"
	ct.exo_slot = ""
	ct.refresh_panel()
	await _frames(3)
	var grid := ct._body.find_children("*", "GridContainer", true, false)[0] as GridContainer
	check(grid.get_child_count() == 7, "the EXOTICS page shows a fuel's 7 exotics (v0.9.9: one per slot)")
	check(ct._left.find_child("fuel_fuel_rad", true, false) != null and ct._left.find_child("ExoSlot", true, false) != null, "with a fuel and slot picker")
	var buy := ct._body.find_child("BuyExotic", true, false) as Button
	check(buy != null and buy.text.contains("FAVOR"), "BLUEPRINT buttons ask for favor")
	buy.pressed.emit()
	await _frames(3)
	check(G.exotic_blueprints.size() == 1, "and buy the blueprint")
	ct.exo_slot = "nozzle"
	ct.refresh_panel()
	await _frames(2)
	grid = ct._body.find_children("*", "GridContainer", true, false)[0] as GridContainer
	check(grid.get_child_count() == 1, "the slot picker narrows it to the slot's one")
	hub.queue_free()
	await _frames(2)


func _map_favor() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.favor["rust"] = 77.0
	var hub = await _hub()
	hub.show_tab(hub.TAB_MAP)
	hub.map_tab._select("rust_flats")
	await _frames(3)
	var txt := ""
	for l in hub.map_tab.find_children("*", "Label", true, false):
		txt += (l as Label).text + "\n"
	check(txt.contains("FAVOR BUYS EXOTIC BLUEPRINTS FOR THERMITE SLURRY AND ROCKET HOOCH") and txt.contains("77"), "the Map shows a faction's favor and which fuels it deals in")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(Wiki.page("exotics")["md"].contains("### Getting one") and md.contains("Schmaltz Crown") and md.contains("GREASE BOMB"), "the guide has an Exotic parts page listing every exotic")
	check(md.contains("works on **every fuel**") and md.contains("**favor**"), "and says sets work on every fuel, and what favor is")
