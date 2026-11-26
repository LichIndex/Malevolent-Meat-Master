extends Node
## v0.7.6 checks: the build's identity; VSync and the frame limit (defaults, saving and loading,
## bad values, the ceiling they make, what counts as slow for LIVE ULTRA's step-down, the FPS
## counter's colours, the debug log's settings line and the run summary); the Settings panel
## (the new switch and list, switches two to a row, everything fitting a 720-high screen with
## the debug-build note showing); and the guide. On a display (the suite runs it on Xvfb too)
## it also checks the window's VSync really changes and a 30 fps limit holds.
##   godot --headless --path . res://tests/v076_test.tscn

const TEST_SAVE := "user://v076_test_save.json"

var passed := 0
var failed := 0
var _keep := {}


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
	_keep = {"vsync": Settings.vsync, "max_fps": Settings.max_fps}
	_identity()
	_defaults()
	_config()
	_ceiling()
	_log_lines()
	await _fast_frames()
	await _panel()
	_guide()
	if DisplayServer.get_name() != "headless":
		await _display()
	Settings.set_value("vsync", _keep["vsync"])
	Settings.set_value("max_fps", _keep["max_fps"])
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	# (v0.7.7 runs these checks too: whichever build this is keeps its own folder and file)
	check(dir in ["MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))
	check(Wiki._version() == "v" + dir.trim_prefix("MalevolentMeatMaster_v").insert(1, ".").insert(3, "."), "the guide is for this build (%s)" % Wiki._version())
	var menu: Node = load("res://scenes/main_menu.tscn").instantiate()
	var footer := menu.find_child("Footer", true, false) as Label
	check(footer != null and footer.text.begins_with(Wiki._version()), "the main menu says the build's version")
	menu.free()


# ----------------------------------------------------------------------- the settings
func _defaults() -> void:
	var fresh = load("res://scripts/autoload/settings.gd").new()
	check(bool(fresh.vsync) and int(fresh.max_fps) == 0, "VSync on and no frame limit by default")
	check(fresh.FPS_LIMITS == [0, 30, 60, 120, 144, 165, 240], "the frame limits offered")
	fresh.free()


func _config() -> void:
	Settings.set_value("vsync", false)
	Settings.set_value("max_fps", 144)
	var cf := ConfigFile.new()
	check(cf.load(Settings.PATH) == OK and cf.get_value("video", "vsync", true) == false and int(cf.get_value("video", "max_fps", 0)) == 144,
		"VSync and the frame limit are saved with the settings")
	var fresh = load("res://scripts/autoload/settings.gd").new()
	fresh.read_config(cf)
	check(not bool(fresh.vsync) and int(fresh.max_fps) == 144, "and read back")
	cf.set_value("video", "max_fps", 75)
	fresh.read_config(cf)
	check(int(fresh.max_fps) == 0, "a frame limit that isn't offered reads as no limit")
	fresh.free()
	fresh = load("res://scripts/autoload/settings.gd").new()
	fresh.read_config(ConfigFile.new())
	check(bool(fresh.vsync) and int(fresh.max_fps) == 0 and int(fresh.fire_quality) == 3, "an older settings file without them keeps the defaults")
	fresh.free()
	Settings.set_value("vsync", true)
	Settings.set_value("max_fps", 0)


func _ceiling() -> void:
	var S := Settings
	S.vsync = true
	S.max_fps = 0
	check(is_equal_approx(S.fps_ceiling(60.0), 60.0) and is_equal_approx(S.slow_fps(60.0), 48.0), "VSync on a 60 Hz screen: ceiling 60, slow below 48 (as before)")
	check(is_equal_approx(S.fps_ceiling(144.0), 144.0) and is_equal_approx(S.slow_fps(144.0), 48.0), "a 144 Hz screen: ceiling 144, slow still below 48")
	check(is_equal_approx(S.fps_ceiling(0.0), 0.0), "an unknown refresh rate sets no ceiling")
	S.max_fps = 30
	check(is_equal_approx(S.fps_ceiling(60.0), 30.0) and is_equal_approx(S.slow_fps(60.0), 24.0), "a 30 fps limit: ceiling 30, slow only below 24 (so LIVE ULTRA doesn't step down for it)")
	S.max_fps = 240
	check(is_equal_approx(S.fps_ceiling(60.0), 60.0), "with VSync on the refresh rate caps a higher limit")
	S.vsync = false
	check(is_equal_approx(S.fps_ceiling(60.0), 240.0) and is_equal_approx(S.slow_fps(60.0), 48.0), "VSync off: the limit is the ceiling")
	S.max_fps = 0
	check(is_equal_approx(S.fps_ceiling(60.0), 0.0) and is_equal_approx(S.slow_fps(60.0), 48.0), "VSync off and no limit: no ceiling, slow below 48")
	check(S.fps_grade(400.0, 60.0) == 2 and S.fps_grade(40.0, 60.0) == 1 and S.fps_grade(20.0, 60.0) == 0, "uncapped, the FPS counter is green at 55+, yellow at 30+, red below")
	S.vsync = true
	check(S.fps_grade(59.0, 60.0) == 2 and S.fps_grade(45.0, 60.0) == 1, "at 60 Hz: 59 is green, 45 yellow")
	S.max_fps = 30
	check(S.fps_grade(29.0, 60.0) == 2 and S.fps_grade(20.0, 60.0) == 1 and S.fps_grade(10.0, 60.0) == 0, "with a 30 limit, 29 fps reads green")
	S.max_fps = 0
	var src := FileAccess.get_file_as_string("res://scripts/run/fire_sim.gd")
	check(src.contains("fps < Settings.slow_fps()") and not src.contains("fps < 48.0"), "LIVE ULTRA's step-down uses the slow mark from the settings")
	src = FileAccess.get_file_as_string("res://scripts/autoload/settings.gd")
	check(src.contains("[fps_grade(fps)]"), "the FPS counter's colour comes from fps_grade")


func _log_lines() -> void:
	Settings.vsync = true
	Settings.max_fps = 0
	var t := DebugLog._settings_text()
	# (where a driver won't change VSync, as on a test display, the line also says what the window has)
	var re := RegEx.create_from_string("vsync on( \\(window: \\w+\\))?, frame limit none$")
	check(re.search(t) != null, "the debug log's settings line has VSync and the limit (%s)" % t)
	check(Settings.pacing_text() == "vsync on, no frame limit", "the run summary's pacing note")
	Settings.vsync = false
	Settings.max_fps = 60
	t = DebugLog._settings_text()
	check(t.ends_with("vsync off, frame limit 60") and Settings.pacing_text() == "vsync off, frame limit 60", "and with VSync off and a limit")
	Settings.vsync = true
	Settings.max_fps = 0
	var src := FileAccess.get_file_as_string("res://scripts/run/run_log.gd")
	check(src.contains("Settings.pacing_text()"), "each run's frame summary says how frames were paced")


# ----------------------------------------------------------------------- past 240 fps
## VSync off can draw hundreds of frames a second: the fire must keep real time (it used to treat
## any frame as at least 1/240 s, so past 240 fps it would have run fast).
func _fast_frames() -> void:
	var G := GameState
	var before := Settings.fire_quality
	Settings.fire_quality = 3
	FireSim.auto_quality = false
	G.new_game()
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	var fs := run.fire_sim
	run.process_mode = Node.PROCESS_MODE_DISABLED       # step it by hand
	var t0: float = fs._t
	for i in 48:
		fs._process(1.0 / 480.0)
	check(absf(fs._t - t0 - 0.1) < 0.0005, "48 frames at 480 fps move the fire on 0.1 s (%.4f)" % (fs._t - t0))
	t0 = fs._t
	fs._process(0.5)
	check(absf(fs._t - t0 - 1.0 / 30.0) < 0.0001, "a long stall still counts as 1/30 s")
	run.process_mode = Node.PROCESS_MODE_INHERIT
	run.abandon()
	await _frames(2)
	run.queue_free()
	await _frames(2)
	Settings.set_value("fire_quality", before)
	FireSim.auto_quality = true


# ----------------------------------------------------------------------- the panel
func _panel() -> void:
	var p: SettingsPanel = load("res://scenes/ui/settings_panel.tscn").instantiate()
	add_child(p)
	await _frames(3)
	check(p.vsync_check != null and p.vsync_check.text == "VSYNC" and p.vsync_check.button_pressed == Settings.vsync, "a VSYNC switch, showing the setting")
	var names := []
	for i in p.limit_option.item_count:
		names.append(p.limit_option.get_item_text(i))
	check(names == ["NONE", "30 FPS", "60 FPS", "120 FPS", "144 FPS", "165 FPS", "240 FPS"], "a FRAME LIMIT list (%s)" % ", ".join(names))
	check(p.limit_option.selected == 0, "on NONE")
	p.vsync_check.button_pressed = false
	check(Settings.vsync == false, "switching VSYNC off sets it")
	p.limit_option.select(3)
	p.limit_option.item_selected.emit(3)
	check(Settings.max_fps == 120, "picking 120 FPS sets the limit")
	Settings.set_value("max_fps", 60)
	Settings.set_value("vsync", true)
	p._sync()
	check(p.limit_option.selected == 2 and p.vsync_check.button_pressed, "the panel follows the settings")
	var row_a := p.find_child("ShakeNumbersRow", true, false)
	var row_b := p.find_child("FpsVsyncRow", true, false)
	check(row_a != null and p.shake_check.get_parent() == row_a and p.numbers_check.get_parent() == row_a, "SCREEN SHAKE and DAMAGE NUMBERS share a row")
	check(row_b != null and p.fps_check.get_parent() == row_b and p.vsync_check.get_parent() == row_b, "SHOW FPS and VSYNC share a row")
	var box: VBoxContainer = p.get_node("Box")
	var row_c := p.find_child("LogStylesRow", true, false)        # v0.9.4: DEBUG LOG shares its row with FUEL STYLES
	var order := [p.get_node("Box/Title"), p.get_node("Box/VolumeRow"), p.fullscreen_check, p._size_row, row_a, p._fire_row, row_b, p._limit_row,
		row_c, p._log_row, p.log_warn, p.log_path, p.get_node("Box/Hint"), p.back_button]
	var idx := order.map(func(n): return n.get_index() if n.get_parent() == box else -1)
	var sorted := idx.duplicate()
	sorted.sort()
	check(not idx.has(-1) and idx == sorted, "the rows are in order, BACK last")
	p.log_warn.visible = true                  # the exported (debug) build shows its note
	p.log_path.text = "LOG: C:/Games/MMM/MalevolentMeatMaster_v0.7.6/logs/mmm_2026-11-06_16-21-04_v0.7.6.log"
	await _frames(2)
	var h := p.get_combined_minimum_size().y
	check(h <= 700.0, "the panel fits a 720-high screen with the debug-build note showing (%.0f px)" % h)
	check(p.fire_option.item_count == 4 and p.size_option != null and p.log_check != null, "the other settings are all still there")
	p.queue_free()
	await _frames(1)
	Settings.set_value("max_fps", 0)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("### Frame rate") and md.contains("**VSYNC**") and md.contains("**FRAME LIMIT**"), "the guide explains VSync and the frame limit")
	check(md.contains("(30, 60, 120, 144, 165, 240)"), "listing the limits from the settings")
	check(md.contains("under 80% of a lower frame limit"), "and when the fire steps down")
	var bb := Wiki.to_bbcode(Wiki.page("help")["md"])
	check(bb.contains("Frame rate"), "on the Saves, settings and logs page")


# ----------------------------------------------------------------------- on a display
func _display() -> void:
	if Engine.get_write_movie_path() != "":
		return
	Settings.set_value("vsync", true)
	await _frames(2)
	var driver_ok := DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_ENABLED
	if not driver_ok:
		# a driver that won't change VSync (Xvfb's software GL): the game must say so, not pretend
		check(Settings.vsync_actual() == "off" and DebugLog._settings_text().contains("vsync on (window: off)"),
			"where the driver can't switch VSync, the log says what the window really has")
	Settings.set_value("vsync", false)
	await _frames(2)
	check(DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED and Settings.vsync_actual() == "off", "VSync off reaches the window")
	Settings.set_value("max_fps", 30)
	check(Engine.max_fps == 30, "the frame limit reaches the engine")
	await _frames(10)
	var t0 := Time.get_ticks_usec()
	var f0 := Engine.get_process_frames()
	while Time.get_ticks_usec() - t0 < 1500000:
		await get_tree().process_frame
	var fps := float(Engine.get_process_frames() - f0) / (float(Time.get_ticks_usec() - t0) / 1000000.0)
	check(fps > 24.0 and fps < 33.0, "and holds the game to about 30 fps (%.1f)" % fps)
	Settings.set_value("max_fps", 0)
	check(Engine.max_fps == 0, "NONE lifts it")
	Settings.set_value("vsync", true)
	await _frames(2)
	if driver_ok:
		check(DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_ENABLED and Settings.vsync_actual() == "on", "VSync back on")
	else:
		print("(this display's driver can't switch VSync on; the round trip is checked where it can)")
