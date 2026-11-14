extends Node
## v0.9.58 checks: every fuel has its own icon, and the fight's HUD, the Loadout tab and the still
## panel show it.
##   godot --headless --path . res://tests/v0958_test.tscn

var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	var G := GameState
	G.save_path = "user://v0958_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 958, "the build is v0.9.58 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.57"), "a v0.9.57 save is offered")
	var seen := {}
	for f in FuelDB.FUELS:
		var id := FuelDB.icon_of(f)
		var tex := Art.frame_texture(id)
		check(id == "icon_" + f and tex != null and tex.get_width() == 96, "%s has its own icon (%s)" % [FuelDB.FUELS[f]["name"], id])
		seen[id] = true
	check(seen.size() == FuelDB.FUELS.size() and seen.size() == 7, "seven fuels, seven icons")
	check(FuelDB.icon_of("") == "icon_fuel" and FuelDB.icon_of("no_such") == "icon_fuel" and Art.frame_texture("icon_fuel") != null, "a tank with no fuel is the plain jerrycan")
	G.new_game()
	G.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await get_tree().process_frame
	await get_tree().process_frame
	var hud = run.get_node("HUD")
	var tanks: Array = run.lo["tanks"]
	check(hud._tank_rows.size() == tanks.size() and tanks.size() >= 1, "the HUD has a row a tank")
	for i in tanks.size():
		var ic: TextureRect = hud._tank_rows[i]["icon"]
		check(ic.texture == Art.frame_texture(FuelDB.icon_of(String(tanks[i]["fuel"]))) and ic.modulate == Color.WHITE, "tank %d shows %s's icon in its own colours" % [i + 1, tanks[i]["name"]])
	run.queue_free()
	await get_tree().process_frame
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await get_tree().process_frame
	await get_tree().process_frame
	var found := false
	for b in hub.find_children("*", "Button", true, false):
		if (b as Button).icon == Art.frame_texture(FuelDB.icon_of(String(G.tanks[0]["fuel"]))) and (b as Button).text.begins_with("TANK 1"):
			found = true
	check(found, "the Loadout tab's TANK 1 button wears its fuel's icon")
	hub.queue_free()
	await get_tree().process_frame
	print("v0.9.58 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
