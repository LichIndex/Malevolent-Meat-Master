extends Node
## v0.7.1 checks: the build's identity and the debug log: a session file (header, flushed
## lines, rotation, size cap, an unwritable folder), the hub actions and toasts GameState writes
## to it, engine and script errors with their backtraces, a real run's section (start, kit,
## snapshots, end, haul) and COPY RUN LOG, the Settings switch and the buttons.
##   godot --headless --path . res://tests/v071_test.tscn

const TEST_SAVE := "user://v071_test_save.json"

var passed := 0
var failed := 0
var log_dir := ""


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
	log_dir = ProjectSettings.globalize_path("user://v071_test_logs")
	_wipe(log_dir)
	_identity()
	_session()
	_hooks()
	await _errors()
	await _run()
	await _ui()
	_rotation_and_cap()
	_switch()
	DebugLog.end()
	_wipe(log_dir)
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _wipe(d: String) -> void:
	if not DirAccess.dir_exists_absolute(d):
		return
	for f in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d.path_join(f))
	DirAccess.remove_absolute(d)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _text() -> String:
	return FileAccess.get_file_as_string(DebugLog.path)


func _identity() -> void:
	# (v0.7.2 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v071", "MalevolentMeatMaster_v072", "MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


# ----------------------------------------------------------------------- the session file
func _session() -> void:
	check(not DebugLog.enabled and DebugLog.path == "", "headless runs (tests, the balance lab) write no log unless asked")
	check(DebugLog.begin(log_dir) and DebugLog.enabled and DebugLog.path.begins_with(log_dir) and FileAccess.file_exists(DebugLog.path),
		"begin() starts a session file (%s)" % DebugLog.path.get_file())
	var name := DebugLog.path.get_file()
	check(name.begins_with("mmm_") and name.ends_with("_%s.log" % DebugLog._version()) and name.contains(Time.get_date_string_from_system()), "named for the date, time and version")
	var t := _text()
	check(t.begins_with("=== Malevolent Meat Master %s · debug log" % DebugLog._version()) and t.contains("SESSION  start") and t.contains("build: %s, Godot 4.7" % DebugLog._version())
		and t.contains("system: ") and t.contains("settings: volume") and t.contains("save: "), "the header: version, build, system, settings, save folder")
	DebugLog.event("TEST", "hello")
	DebugLog.detail("an indented detail")
	t = _text()
	check(t.contains("] TEST     hello") and t.contains("\n               an indented detail"), "event and detail lines are on disk at once (flushed, no close needed)")
	var line: String = Array(t.split("\n")).filter(func(x): return x.contains("TEST     hello"))[0]
	check(RegEx.create_from_string("^\\[\\d\\d:\\d\\d:\\d\\d\\.\\d\\d\\d\\] ").search(line) != null, "each line starts with the time to the millisecond (%s)" % line.left(16))
	check(FileAccess.file_exists(log_dir.path_join(".gdignore")) == false, "(a .gdignore only goes in a logs folder inside the project)")
	check(DebugLog._game_dir() == ProjectSettings.globalize_path("res://").path_join("logs"), "run from Godot, the game folder is the project folder (an export uses the .exe's folder)")
	var it := GameState.make_item(ItemDB.lane_part("lance", 3), 3, [])
	it["affixes"] = [{"id": "sticky", "value": 0.3}]
	it["behavior"] = "toxic"
	var s := DebugLog.item(it)
	check(s.contains(GameState.item_name(it)) and s.contains("T3") and s.contains("q3") and s.contains("lance") and s.contains("[") and s.contains("*toxic") and s.contains("#%d" % int(it["uid"])),
		"a part in the log: name, tier, quality, lane, affixes, behavior, id (%s)" % s)
	check(DebugLog.dur(59) == "59s" and DebugLog.dur(125) == "2m05s" and DebugLog.dur(3 * 3600 + 120) == "3h02m", "durations")


# ----------------------------------------------------------------------- what the game writes
func _hooks() -> void:
	var G := GameState
	G.cash = 1000000
	G.mats = {"scrap": 5000.0, "bits": 5000.0, "chem": 5000.0}
	G.shards = 1000
	G.mutagen = 100
	G.stats["best_threat"] = 10
	var made := G.craft(ItemDB.lane_part("fan", 1))
	G.equip(int(made["uid"]))
	var junk := G.make_item(ItemDB.lane_part("lance", 1), 1, [])
	G.stash.append(junk)
	G.scrap(int(junk["uid"]))
	G.set_locked(int(made["uid"]), true)
	G.stats["best_threat"] = 30               # (v0.9.70: the step up to Malevolent needs a best threat past the Infested line)
	G.upgrade_quality(int(made["uid"]))
	G.park("outskirts")                        # (v0.9.11: the heat dial is gone; parking the truck logs a map line)
	G.cat_queue = ["calico", "long"]
	G.high_five()
	var e := G.hire_cat()
	G.crew_send(int(e["id"]), "outskirts", 2, 15)
	G.notify.emit("A toast for the log", UITheme.GOOD)
	G.time_offset += 16 * 60.0
	G.advance_time()
	var t := _text()
	check(t.contains("CRAFT    ") and t.contains(G.item_name(made)), "crafting is logged")
	check(t.contains("EQUIP    nozzle: "), "equipping")
	check(t.contains("SCRAP    ") and t.contains("#%d ->" % int(junk["uid"])), "scrapping, with what it gave")
	check(t.contains("LOCK     locked") and t.contains("REFINE   quality up"), "locks and refining")
	check(t.contains("MAP      truck parked: outskirts"), "the map")
	check(t.contains("CAT      high five calico"), "high fives")
	check(t.contains("CREW     hired %s (long" % e["name"]) and t.contains("CREW     %s sent: outskirts T2 for 15m; holds" % e["name"]) and t.contains("(long, "),
		"hiring and sending a cat, with its coat and trait (v0.9.30: no kit)")
	check(t.contains("CREW     %s back from outskirts T2 (15m)" % e["name"]) and t.contains("planned kills"), "and the cat coming home, with the haul")
	check(t.contains("NOTE     A toast for the log"), "every toast is in the log too")
	G.time_offset = 0.0
	DebugLog.econ()
	check(_text().contains("ECON     Sprinkles ") and _text().contains("crew [%s " % e["name"]), "the economy line (money, meat, materials, crew)")


# ----------------------------------------------------------------------- engine and script errors
func _errors() -> void:
	var e0 := DebugLog.errors
	var w0 := DebugLog.warnings
	push_error("v071 test error")
	push_warning("v071 test warning")
	await _frames(1)
	var t := _text()
	check(t.contains("ERROR    v071 test error") and DebugLog.errors == e0 + 1, "push_error() lands in the log as ERROR")
	check(t.contains("WARNING  v071 test warning") and DebugLog.warnings == w0 + 1, "push_warning() as WARNING")
	# what Godot hands the logger for a script error (a real one is checked by hand: the suite
	# counts SCRIPT ERROR lines as failures), with this very call stack as its backtrace
	_go()
	t = _text()
	var lines := Array(t.split("\n"))
	var at := -1
	for i in lines.size():
		if String(lines[i]).contains("SCRIPT   ") and String(lines[i]).contains("explode"):
			at = i
	check(at >= 0, "a script error lands as SCRIPT with its message (%s)" % (String(lines[at]).strip_edges().left(120) if at >= 0 else "none"))
	check(at >= 0 and at + 1 < lines.size() and String(lines[at + 1]).contains("at res://tests/v071_test.gd:") and String(lines[at + 1]).contains("_go()"),
		"with its backtrace (%s)" % (String(lines[at + 1]).strip_edges() if at >= 0 and at + 1 < lines.size() else ""))
	check(ProjectSettings.get_setting("debug/settings/gdscript/always_track_call_stacks") == true, "exported builds keep script backtraces too")


func _go() -> void:
	DebugLog._catcher._log_error("_go", "res://tests/v071_test.gd", 1, "", "Attempt to call function 'explode' in base 'null instance' on a null instance.",
		false, Logger.ERROR_TYPE_SCRIPT, Engine.capture_script_backtraces())


# ----------------------------------------------------------------------- a real run
func _run() -> void:
	var G := GameState
	G.new_game()
	RunLog.SNAPSHOT_EVERY = 0.5
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(2)
	check(run.run_log != null and DebugLog.run_log == run.run_log, "a run gets a RunLog while the log is on")
	var p := run.player
	var th := p.thrower
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 2500:
		th.bot_trigger = 1
		await get_tree().process_frame
	th.bot_trigger = 0
	run.abandon()
	await _frames(3)
	var t := _text()
	check(t.contains("RUN      ===== run 1 START: Smokehouse Outskirts (outskirts)"), "the run's start line")
	check(t.contains("kit: peak DPS") and t.contains("the score: fire time") and t.contains("line:    ") and t.contains("shroud:  ") and t.contains("tank 1:  Rendered Lard"),
		"the whole kit: numbers, every slot, every tank")
	check(t.contains("SNAP     00:0") and t.contains("| firing ") and t.contains("hp/s | fps "), "snapshots every few seconds")
	check(t.contains("===== run 1 END: ABANDONED") and t.contains("gun: firing ") and t.contains("hits taken ") and t.contains("kills by type: ") and t.contains("haul: ")
		and t.contains("after banking: "), "and the end: how it went, the gun, hits, kills, the haul")
	var rt := DebugLog.run_text()
	check(rt.begins_with("Malevolent Meat Master %s debug log (" % DebugLog._version()) and rt.contains("run 1 START") and rt.contains("run 1 END") and not rt.contains("SESSION  start")
		and not rt.contains("CRAFT"), "COPY RUN LOG copies just that run (%d lines)" % rt.split("\n").size())
	check(DebugLog.run_log == null, "(the RunLog lets go when the run is over)")
	run.queue_free()
	await _frames(2)
	# hits, death and the reason, from the RunLog's own handlers
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(2)
	var rl: RunLog = run.run_log
	var e := Enemy.new()
	e.setup("scrapper", run.growth, 3.0, 1.0, true, EnemyDB.pick_art("scrapper", run.spawn_rng), run.jitter_rng)
	rl.contact(e, 5, 2.0)
	rl.kill(e)
	run.player.thrower.ran_dry.emit()
	run.player.thrower.overheating.emit(0.1)
	run.player.died.emit()
	e.free()
	t = _text()
	check(t.contains("HIT      ") and t.contains("scrapper (elite) reached you: hp 5 ->"), "a hit says who reached you and what it cost")
	check(t.contains("ELITE    ") and t.contains("FUEL     ") and t.contains("OVERHEATED") and t.contains("DEATH    ") and t.contains("by scrapper (elite)"),
		"elite kills, empty tanks, overheats and what killed you")
	run.abandon()
	await _frames(2)
	run.queue_free()
	await _frames(2)
	RunLog.SNAPSHOT_EVERY = 10.0


# ----------------------------------------------------------------------- buttons
func _ui() -> void:
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	add_child(menu)
	await _frames(3)
	var sp: SettingsPanel = menu.settings
	sp.open()
	await _frames(2)
	check(sp.log_check != null and sp.log_check.text == "DEBUG LOG" and sp.find_child("OpenLogs", true, false) != null and sp.find_child("CopyRunLog", true, false) != null,
		"Settings has the DEBUG LOG switch, OPEN LOG FOLDER and COPY LAST RUN LOG")
	check(sp.log_path.text.contains(DebugLog.path.get_file()) and not sp.log_copy.disabled, "and shows where today's log is")
	menu.queue_free()
	await _frames(2)
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(2)
	run.abandon()
	await _frames(2)
	var row: Control = run.hud._log_copy.get_parent()
	check(row.visible and run.hud._log_copy.text == "COPY RUN LOG", "the result screen has COPY RUN LOG and OPEN LOG FOLDER")
	run.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- housekeeping
func _rotation_and_cap() -> void:
	var keep := DebugLog.path
	DebugLog.end()
	check(not DebugLog.enabled and _text_of(keep).contains("SESSION  end (log turned off)"), "end() writes a closing line")
	DebugLog.event("TEST", "after the end")
	check(not _text_of(keep).contains("after the end"), "and nothing is written after it")
	for i in 40:
		var f := FileAccess.open(log_dir.path_join("mmm_2000-01-01_00-00-%02d_v0.0.log" % i), FileAccess.WRITE)
		f.store_line("old")
		f.close()
	DebugLog.begin(log_dir)
	var n := DirAccess.get_files_at(log_dir).size()
	check(n == DebugLog.KEEP and FileAccess.file_exists(DebugLog.path) and FileAccess.file_exists(keep), "only the newest %d session files are kept (%d)" % [DebugLog.KEEP, n])
	var cap := DebugLog.max_bytes
	DebugLog.max_bytes = 4000
	for i in 200:
		DebugLog.event("SPAM", "x".repeat(40))
	var t := _text()
	check(t.contains("stopped writing") and t.length() < 7000, "a runaway session stops writing at its size cap")
	DebugLog.max_bytes = cap
	DebugLog.end()
	DebugLog.begin(log_dir)


func _text_of(p: String) -> String:
	return FileAccess.get_file_as_string(p)


func _switch() -> void:
	var was := Settings.debug_log
	Settings.debug_log = false
	DebugLog._on_settings()
	check(not DebugLog.enabled, "turning DEBUG LOG off in Settings closes the log")
	Settings.debug_log = true
	DebugLog._on_settings()
	check(DebugLog.enabled and DebugLog.path != "", "and turning it on starts a new file")
	DebugLog.end()
	Settings.debug_log = was
	check(DebugLog._open_in("/proc/no_such_place/logs") == false, "a folder that can't be written is refused (the game then falls back to the save folder)")
