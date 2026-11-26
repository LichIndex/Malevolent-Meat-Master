extends Node
## v0.9.37 checks (the new flames): the build's identity; the setting (NEW FLAMES by default, OLD FLAMES,
## LIVE LOW keeps the old ones) and its place in the settings file and panel; every fuel reaction has a
## shape, larger and longer than the old burst, up to eight at once. (How it looks: tests/fire_demo.)
##   godot --headless --path . res://tests/v0937_test.tscn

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
	_identity()
	_setting()
	await _panel()
	_reactions()
	print("v0.9.37 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.36")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0936_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.36 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _setting() -> void:
	var style0 := Settings.flame_style
	var q0 := Settings.fire_quality
	var fresh: Node = (load("res://scripts/autoload/settings.gd") as GDScript).new()
	check(int(fresh.flame_style) == 1, "a fresh install starts on the new flames")
	fresh.free()
	Settings.flame_style = 1
	Settings.fire_quality = 3
	Settings.apply()
	check(FireSim.STYLE == 7 and FireSim.BRAID == 2 and FireSim.FLOW_LOOK > 0.0, "NEW FLAMES on LIVE ULTRA: licks and gouts, woven by the renderer, shaped by flow")
	Settings.fire_quality = 2
	Settings.apply()
	check(FireSim.STYLE == 7, "and on LIVE HIGH")
	Settings.fire_quality = 1
	Settings.apply()
	check(FireSim.STYLE == 0, "LIVE LOW keeps the old flames")
	Settings.fire_quality = 3
	Settings.flame_style = 0
	Settings.apply()
	check(FireSim.STYLE == 0, "OLD FLAMES: the fire as it was")
	Settings.save()
	var cf := ConfigFile.new()
	cf.load(Settings.PATH)
	check(int(cf.get_value("video", "flame_style", -1)) == 0, "the choice is kept in the settings file")
	Settings.flame_style = style0
	Settings.fire_quality = q0
	Settings.apply()
	Settings.save()


func _panel() -> void:
	var style0 := Settings.flame_style
	var panel: SettingsPanel = load("res://scenes/ui/settings_panel.tscn").instantiate()
	add_child(panel)
	await get_tree().process_frame
	var opt := panel.find_child("FlameStyle", true, false) as OptionButton
	check(opt != null and opt.item_count == 2 and opt.get_item_text(0) == "NEW FLAMES" and opt.get_item_text(1) == "OLD FLAMES", "Settings offers NEW FLAMES and OLD FLAMES beside FIRE EFFECTS")
	if opt:
		check(opt.get_parent() == panel.fire_option.get_parent() and opt.tooltip_text.contains("before v0.9.37"), "on the FIRE EFFECTS row, with what each is")
		opt.item_selected.emit(1)
		check(Settings.flame_style == 0, "picking OLD FLAMES sets it")
		opt.item_selected.emit(0)
		check(Settings.flame_style == 1, "and NEW FLAMES sets it back")
	panel.queue_free()
	Settings.set_value("flame_style", style0)


func _reactions() -> void:
	var missing := []
	for id in RunReactions.NAMES:
		if not FireSim.REACT_KIND.has(id):
			missing.append(id)
	check(missing.is_empty(), "every reaction has a shape in the fire %s" % str(missing))
	var kinds := {}
	for id in FireSim.REACT_KIND:
		kinds[int(FireSim.REACT_KIND[id])] = true
	check(kinds.size() >= 10, "ten different shapes among the eleven (%d; Isotope arc borrows the jolt's bolt)" % kinds.size())
	check(FireSim.RX_SIZE >= 2.0 and FireSim.RX_LIFE >= 1.2 and FireSim.RX_MAX == 8, "larger (x%.1f the old burst), longer (%.1f s) and up to eight at once" % [FireSim.RX_SIZE, FireSim.RX_LIFE])
	var sh := FileAccess.get_file_as_string("res://shaders/fire/fire_render.gdshader")
	check(sh.contains("uniform vec4 rx[8]") and sh.contains("vec4 react_shape("), "the renderer draws them")
