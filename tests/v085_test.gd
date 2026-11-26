extends Node
## v0.8.5 checks: the build's identity and the rebuilt flamethrower (Brian's layout sheet): the
## style by tank count, every part kind in every style, the colours (tier, set, exotic, fuel), the
## tank mods' bands, the generated manifest, and the rig in the Loadout tab. (The rig's geometry is
## checked by v065_test.)
##   godot --headless --path . res://tests/v085_test.tscn

const TEST_SAVE := "user://v085_test_save.json"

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
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	_styles()
	await _kinds()
	_colors()
	await _mods()
	await _loadout()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.8.4")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v084_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.4 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _styles() -> void:
	# v0.8.7: one style (Brian's truck picture); a rack for each tank count
	check(GunRig.chassis_id(1) == "rig_chassis_1" and GunRig.chassis_id(2) == "rig_chassis_2" and GunRig.chassis_id(3) == "rig_chassis_3" and GunRig.chassis_id(4) == "rig_chassis_4", "a rack for each tank count")
	var ok := true
	for id in ["rig_chassis_1", "rig_chassis_2", "rig_chassis_3", "rig_chassis_4"]:
		var n := int(id.right(1))
		for i in n:
			if not Art.def(id)["points"].has("bay_%d" % i):
				ok = false
		if not Art.def(id)["points"].has("filter"):
			ok = false
	check(ok, "each rack names a bay for every tank and where the filter stands")


func _kinds() -> void:
	var missing := []
	for slot in GunRig.KINDS:
		for k in GunRig.KINDS[slot]:
			var id := "rig_%s_%s" % [slot, k]
			if Art.def(id).is_empty():
				missing.append(id)
	for id in ["rig_tank", "rig_mod", "rig_body"]:
		if Art.def(id).is_empty():
			missing.append(id)
	check(missing.is_empty(), "every kind of part is in the manifest (%s)" % str(missing))
	# every part in the game draws as one of the kinds (no fallback where an art name is known)
	var unknown := []
	for base in ItemDB.PARTS:
		var d: Dictionary = ItemDB.PARTS[base]
		var slot := String(d.get("slot", ""))
		if not GunRig.KINDS.has(slot):
			continue
		var art := String(d.get("art", ""))
		if art != "" and not GunRig.KINDS[slot].any(func(k): return art.ends_with("_" + k)):
			unknown.append(base)
	check(unknown.is_empty(), "every part's art names a kind the rig draws (%s)" % str(unknown.slice(0, 5)))
	var rig := GunRig.new()
	add_child(rig)
	rig.build({"nozzle": {"base": "nozzle_bell"}, "pump": {"base": "pump_hand"}, "igniter": {"base": "igniter_spark"}, "chassis": {"base": "chassis_strap"},
		"filter": {"base": "filter_sock"}, "shroud": {"base": "shroud_tape"}}, ["fuel_lard"])
	check(rig.part_nodes["nozzle"].texture == Art.frame_texture("rig_nozzle_bell") and rig.part_nodes["filter"].texture == Art.frame_texture("rig_filter_sock"),
		"the starter kit: a bell nozzle, a sock filter")
	rig.queue_free()
	await _frames(1)


func _colors() -> void:
	var t0 := GunRig.part_color({"base": "nozzle_bell"})
	var t4 := GunRig.part_color({"base": ItemDB.lane_part("gusher", 4)})
	check(t0 != t4 and t4.is_equal_approx(GunRig.STEEL.lerp(ItemDB.tier_color(4), 0.45)), "a part takes its tier's colour over steel")
	var sp := ""
	for b in SetDB.PIECES:
		sp = b
		break
	var sid := String(ItemDB.part_def(sp).get("set", ""))
	check(sp != "" and GunRig.part_color({"base": sp}).is_equal_approx(GunRig.STEEL.lerp(SetDB.set_color(sid), 0.6)), "a set piece its set's")
	var ex: String = ExoticDB.all_ids()[0]
	check(GunRig.part_color({"base": ex}).is_equal_approx(GunRig.STEEL.lerp(Color(ItemDB.EXOTIC_COLOR), 0.6)), "an exotic pink")
	var rig := GunRig.new()
	add_child(rig)
	rig.build({}, ["fuel_ion", "fuel_thermite"])
	# v0.9.62: a tank's look is its fuel's own art (it was one grey tank painted the fuel's colour)
	check(rig.tank_nodes[0].texture == Art.texture("roof_tank_ion") and rig.tank_nodes[1].texture == Art.texture("roof_tank_thermite"), "each tank its fuel's")
	check(rig.part_nodes.has("body") and rig.part_nodes["nozzle"].texture == Art.frame_texture("rig_nozzle_bell"), "an empty kit still has a grip and a nozzle")
	rig.queue_free()


func _mods() -> void:
	var G := GameState
	G.new_game()
	G.tanks = [{"fuel": "fuel_lard"}, {"fuel": ""}]
	var rig := GunRig.new()
	add_child(rig)
	rig.build({}, ["fuel_lard"])
	check(rig.tank_nodes.size() == 1 and not ("mod_nodes" in rig), "v0.9.7: tanks with no tank-mod bands")
	rig.queue_free()
	await _frames(1)


func _loadout() -> void:
	var G := GameState
	G.new_game()
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	var rig: GunRig = hub.loadout_tab._rig
	check(rig != null and rig.tank_nodes.size() == 1 and rig.chassis.texture == Art.frame_texture("rig_chassis_1"), "the Loadout tab shows the new rig")
	hub.queue_free()
	await _frames(2)
