extends Node
## v0.8.7 checks: the build's identity; the MEAT truck from Brian's sheet (all of its side on screen
## under the pig, the engine's smoke on screen too); the new pig (his Holding Pose, Dead and
## Standing frames); his arms (the gun turns about the fist at his chest, the reaching arm keeps its
## fist on the barrel at every aim, both hide when he dies); the tanks from the sheet; the hose from
## the loaded tank's valve, never under the roof.
##   godot --headless --path . res://tests/v087_test.tscn

const TEST_SAVE := "user://v087_test_save.json"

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
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	GameState.autosave = false
	_identity()
	_truck()
	_pig()
	await _arms()
	await _hose()
	print("v0.8.7 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.8.6")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v086_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.6 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _truck() -> void:
	var d := Art.def("meat_truck")
	var tex := Art.texture("meat_truck")
	check(tex != null and Vector2(tex.get_size()) == d["size"], "the truck is in the manifest at its stated size")
	var ts: float = Art.scale_of("meat_truck")                # (v0.9.61: its art is twice its size on screen)
	var top_left := Balance.PLAYER_POS - Vector2(d["origin"]) * ts
	var bottom := top_left.y + float(d["size"].y) * ts
	check(bottom >= 712.0 and bottom <= 790.0 and top_left.y + Art.point("meat_truck", "sill").y - top_left.y + Balance.PLAYER_POS.y - top_left.y > 0.0 and Balance.PLAYER_POS.y + Art.point("meat_truck", "sill").y < 700.0,
		"parked under the pig: the serving counter is on screen (v0.9.61: the taller truck's tyres run off the bottom; it ends at y %.0f)" % bottom)
	var ex := Balance.PLAYER_POS + Art.point("meat_truck", "exhaust")
	check(Rect2(0, 0, 1280, 720).has_point(ex), "its exhaust is on screen, so the engine's smoke is seen (%s)" % str(ex))
	var roof := Art.point("meat_truck", "roof")
	check(roof.y <= 0.0 and roof.y > -10.0, "the roof behind him is level with the deck he stands on, or a few px above")
	var img := tex.get_image()
	var o: Vector2 = d["origin"]
	check(img.get_pixel(int(o.x), int(o.y) + 3).a > 0.5, "he stands on the deck (v0.9.61: inside its rail)")


func _pig() -> void:
	check(Art.frame_count("player_body") == 5 and Art.frame_size("player_body") * Art.scale_of("player_body") == Vector2(256, 144), "the pig's sheet: idle, blink, hurt, dead, stand")
	var anims: Dictionary = Art.def("player_body")["anims"]
	check(anims.has("stand") and anims["dead"]["frames"] == [3], "a Standing frame for later and the Dead render for dying")
	for id in ["player_hands", "player_forearm"]:
		var t := Art.texture(id)
		check(t != null and Vector2(t.get_size()) == Art.def(id)["size"], "%s is in the manifest at its stated size" % id)
	var tk := Art.texture("rig_tank")
	check(tk != null and Vector2(tk.get_size()) == Art.def("rig_tank")["size"] and Art.def("rig_tank")["points"].has("valve"), "the sheet's tank, with a valve for the hose")


func _rig(n: int) -> GunRig:
	var rig := GunRig.new()
	add_child(rig)
	var fuels := ["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm"].slice(0, n)
	rig.build({"nozzle": {"base": "nozzle_bell"}, "pump": {"base": "pump_hand"}, "igniter": {"base": "igniter_spark"},
		"filter": {"base": "filter_sock"}, "shroud": {"base": "shroud_tape"}, "chassis": {"base": "chassis_strap"}}, fuels)
	return rig


func _arms() -> void:
	var rig := _rig(2)
	var sh := Art.point("player_body", "arm_shoulder")
	var fist_y := Art.point("player_arm", "fist_line").y
	var on_barrel := true
	var shoulder_fixed := true
	var upright := true
	var ahead := true
	var worst := 0.0
	for deg in range(-70, 61, 10):
		rig.set_aim(deg_to_rad(float(deg)))
		var fist := rig.to_local(rig.forearm.to_global(Art.point("player_forearm", "fist") / Art.scale_of("player_forearm")))
		# the barrel's line in rig space: the pivot, turned with the gun, fist_y under its centre
		var local := (fist - rig.arm_pivot.position).rotated(-rig.arm_pivot.rotation)
		worst = maxf(worst, absf(local.y - fist_y))
		if absf(local.y - fist_y) > 0.6:
			on_barrel = false
		if local.x < 20.0 or local.x > 60.0:
			ahead = false
		if rig.to_local(rig.forearm.to_global(Vector2.ZERO)).distance_to(sh) > 0.01:
			shoulder_fixed = false
		if absf(rig.hands.global_rotation) > 0.001:
			upright = false
	check(on_barrel and ahead, "from -70 to +60 degrees his reaching fist stays on the barrel, ahead of the grip (worst %.2f px)" % worst)
	check(shoulder_fixed, "and its shoulder stays on his body")
	check(upright and rig.hands.position == Vector2.ZERO, "the fist at his chest stays upright on the grip (the pivot)")
	rig.arm_pivot.visible = false
	check(not rig.forearm.is_visible_in_tree() and not rig.hands.is_visible_in_tree(), "his arms go with the gun when he dies")
	rig.queue_free()
	await get_tree().process_frame


func _hose() -> void:
	var rig := _rig(4)
	var from_valve := true
	var above_roof := true
	for i in 4:
		rig.set_active_tank(i)
		for deg in [-70, -30, 0, 30, 60]:
			rig.set_aim(deg_to_rad(float(deg)))
			var t: Node2D = rig.tank_nodes.filter(func(x): return int(x.get_meta("index")) == i)[0]
			if rig.hose.points[0].distance_to(t.position + Art.point(String(t.get_meta("art", "rig_tank")), "valve")) > 0.01:
				from_valve = false
			for p in rig.hose.points:
				if p.y > 0.5:
					above_roof = false
	check(from_valve, "the hose runs from the loaded tank's valve, whichever tank is loaded")
	check(above_roof, "and never dips under the roof")
	rig.queue_free()
	await get_tree().process_frame
