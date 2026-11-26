extends Node
## v0.6.3 checks (no display needed): the window size setting, its save, the
## fullscreen hotkey, the scaling project settings and the Settings panel row.
## tests/display_test.tscn checks the real window (needs a display).
##   godot --headless --path . res://tests/v063_test.tscn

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
	var had := FileAccess.file_exists(Settings.PATH)
	var backup := FileAccess.get_file_as_string(Settings.PATH) if had else ""
	var was_full: bool = Settings.fullscreen
	var was := Vector2i(Settings.window_w, Settings.window_h)
	_project()
	_sizes()
	_hotkey()
	_panel()
	Settings.fullscreen = was_full
	Settings.window_w = was.x
	Settings.window_h = was.y
	if had:
		var f := FileAccess.open(Settings.PATH, FileAccess.WRITE)
		f.store_string(backup)
		f.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.PATH))
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _project() -> void:
	# (v0.6.4 runs these checks too: the build's own folder and file, the newest older save first)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check((dir.begins_with("MalevolentMeatMaster_v06") or dir.begins_with("MalevolentMeatMaster_v07") or dir.begins_with("MalevolentMeatMaster_v08") or dir.begins_with("MalevolentMeatMaster_v09")) and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.2", "v0.6.3", "v0.6.4", "v0.6.5", "v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))
	check(int(ProjectSettings.get_setting("display/window/size/viewport_width")) == 1280
		and int(ProjectSettings.get_setting("display/window/size/viewport_height")) == 720, "the game is still laid out at 1280 x 720")
	check(String(ProjectSettings.get_setting("display/window/stretch/mode")) == "canvas_items"
		and String(ProjectSettings.get_setting("display/window/stretch/aspect")) == "expand", "v0.9.56: a bigger window shows more (it scaled to fill any window, keeping 16:9)")
	check(Settings.screen_size() == Vector2(1280, 720), "a 1280 x 720 window still sees a 1280 x 720 screen")


func _sizes() -> void:
	var S := Settings
	var all: Array = S.SIZES
	check(all[0] == S.BASE and all.has(S.BASE * 2) and all.has(S.BASE * 3), "sizes offered include 1280 x 720, 2x (2560 x 1440) and 3x")
	for s in all:
		if absf(float(s.x) / s.y - 16.0 / 9.0) > 0.001:
			check(false, "every size is 16:9 (%s)" % str(s))
	var fits: Array = S.window_sizes()
	check(fits.size() >= 1 and fits[0] == S.BASE, "1280 x 720 is always offered (here: %s)" % str(fits))
	S.set_window_size(Vector2i(1920, 1080))
	check(S.window_w == 1920 and S.window_h == 1080, "the chosen size is kept")
	var cf := ConfigFile.new()
	check(cf.load(S.PATH) == OK and int(cf.get_value("video", "window_w", 0)) == 1920 and int(cf.get_value("video", "window_h", 0)) == 1080,
		"and saved in settings.cfg")
	check(S.window_size() == (Vector2i(1920, 1080) if fits.has(Vector2i(1920, 1080)) else fits[-1]),
		"a size that doesn't fit this screen falls back to the biggest that does (%s)" % str(S.window_size()))
	S.set_window_size(Vector2i.ZERO)
	check(S.window_size() == fits[-1], "no choice yet = the biggest size that fits")


func _hotkey() -> void:
	var before: bool = Settings.fullscreen
	for combo in [[KEY_F11, false], [KEY_ENTER, true]]:
		var k := InputEventKey.new()
		k.keycode = combo[0]
		k.alt_pressed = combo[1]
		k.pressed = true
		Settings._input(k)
		check(Settings.fullscreen != before, "%s switches fullscreen" % ("Alt+Enter" if combo[1] else "F11"))
		Settings._input(k)
		check(Settings.fullscreen == before, "and back")
	var plain := InputEventKey.new()
	plain.keycode = KEY_ENTER
	plain.pressed = true
	Settings._input(plain)
	check(Settings.fullscreen == before, "Enter alone doesn't")


func _panel() -> void:
	var panel: SettingsPanel = load("res://scenes/ui/settings_panel.tscn").instantiate()
	add_child(panel)
	panel.open()
	check(panel.size_option != null and panel.size_option.item_count == Settings.window_sizes().size(), "the Settings panel lists the window sizes that fit")
	check(panel.size_option.get_item_text(0).begins_with("1280 x 720"), "starting with 1280 x 720")
	Settings.set_value("fullscreen", true)
	check(panel.size_option.disabled and panel.fullscreen_check.button_pressed, "fullscreen greys out the size (and the panel follows F11)")
	Settings.set_value("fullscreen", false)
	check(not panel.size_option.disabled and not panel.fullscreen_check.button_pressed, "windowed turns it back on")
	panel.free()
