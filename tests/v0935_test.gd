extends Node
## v0.9.35 checks: the build's identity; auto-equip on orders is off by default (a save that had it on keeps
## it); a save carries the volumes, and an imported save brings them (its own, or its build's settings file).
##   godot --headless --path . res://tests/v0935_test.tscn

const TEST_SAVE := "user://v0935_test_save.json"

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
	var vol0 := Settings.volume
	var mus0 := Settings.music
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_auto_equip()
	_volumes()
	Settings.volume = vol0
	Settings.music = mus0
	Settings.apply()
	Settings.save()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")) or f.begins_with("v0935_old"):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://v0935_old/settings.cfg"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://v0935_old/save.json"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://v0935_old"))
	print("v0.9.35 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.34")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0934_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.34 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _auto_equip() -> void:
	var G := GameState
	G.new_game()
	G.order_ad("grease_bomber")
	check(not bool(G.eightball.get("auto_equip", false)), "a new game's first order starts with auto-equip off")
	G.new_game()
	G.cash = 50000000
	check(G.hire_eightball() and G.eightball.has("auto_equip") and not bool(G.eightball["auto_equip"]), "hiring the 8-Ball leaves it off")
	G.set_eightball_auto_equip(true)
	G.save_game()
	G.load_game()
	check(not bool(G.eightball.get("auto_equip", false)), "v0.9.81: a save that had it on loads with it off (EQUIP BEST AFTER EACH RUN is gone; its first build is MY BUILD)")
	G.set_eightball_auto_equip(false)
	G.save_game()
	G.load_game()
	check(G.eightball.has("auto_equip") and not bool(G.eightball["auto_equip"]), "and off stays off")


func _volumes() -> void:
	var G := GameState
	G.new_game()
	Settings.volume = 0.35
	Settings.music = 0.1
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	check(d.has("audio") and is_equal_approx(float(d["audio"]["volume"]), 0.35) and is_equal_approx(float(d["audio"]["music"]), 0.1), "a save carries the master and music volumes")
	# importing a save brings its volumes
	Settings.volume = 0.8
	Settings.music = 0.7
	check(G._import_from(TEST_SAVE, GameState.SAVE_VERSION) and is_equal_approx(Settings.volume, 0.35) and is_equal_approx(Settings.music, 0.1), "an imported save sets them (35%% and 10%%)")
	var cf := ConfigFile.new()
	check(cf.load(Settings.PATH) == OK and is_equal_approx(float(cf.get_value("audio", "volume", -1.0)), 0.35), "and they are written to this build's settings")
	# an older build's save has none: its settings file beside it is read
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://v0935_old"))
	d.erase("audio")
	var f := FileAccess.open("user://v0935_old/save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var old := ConfigFile.new()
	old.set_value("audio", "volume", 0.55)
	old.set_value("audio", "music", 0.0)
	old.save("user://v0935_old/settings.cfg")
	Settings.volume = 0.8
	Settings.music = 0.7
	check(G._import_from(ProjectSettings.globalize_path("user://v0935_old/save.json"), GameState.SAVE_VERSION) and is_equal_approx(Settings.volume, 0.55) and is_zero_approx(Settings.music),
		"a save from before v0.9.35 brings the volumes from its build's settings file (55%, music off)")
	# with neither, nothing changes
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://v0935_old/settings.cfg"))
	Settings.volume = 0.8
	check(G._import_from(ProjectSettings.globalize_path("user://v0935_old/save.json"), GameState.SAVE_VERSION) and is_equal_approx(Settings.volume, 0.8), "with neither, the volumes are left alone")
	# loading your own save in this build doesn't touch them
	Settings.volume = 0.6
	G.load_game()
	check(is_equal_approx(Settings.volume, 0.6), "loading a save of this build leaves the settings as you set them")
