extends Node
## v0.7.3 checks: the build's identity; Shoggoth Remote Control: its settings (saved, older saves,
## the truck choices and AUTO), its fee (exactly one cut in five, only while it drives), a run it
## plays on its own (it burns mutants and calls the truck at the threat you set or when the pig
## is hurt), R and the HUD button handing the controls back and forth, the result line, the run
## log, the career journal and log, the Map tab toggle and truck setting, the FIGHT button; and
## the release workflow's file parses (a bad step name kept v0.7.2's download from building).
##   godot --headless --fixed-fps 60 --path . res://tests/v073_test.tscn

const TEST_SAVE := "user://v073_test_save.json"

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
	log_dir = ProjectSettings.globalize_path("user://v073_test_logs")
	_wipe(log_dir)
	_identity()
	_settings()
	_old_save()
	_fee()
	_controls()
	await _drive()
	_career()
	await _hand_back()
	await _hurt()
	await _map_tab()
	_workflow()
	_wipe(log_dir)
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	for sp in [TEST_SAVE, "user://v073_old_save.json"]:
		var real := ProjectSettings.globalize_path(sp)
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


func _fresh() -> void:
	var G := GameState
	G.time_offset = 0.0
	G.new_game()
	G.cash = 100000


func _strong_kit() -> void:
	var G := GameState
	for b in ["line_gusher_t2", "nozzle_fan_t1", "chassis_carousel_t2", "pump_booster_t3", "igniter_smoulder_t3", "filter_distiller_t3", "shroud_insulated_t3"]:
		var it := G.make_item(b, 4, [{"id": "sticky", "value": 0.3}], "spread")
		G.stash.append(it)
		G.equip(it["uid"])


func _start_run() -> RunController:
	GameState.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(2)
	return run


func _text_of(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""


func _identity() -> void:
	# (v0.7.4 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


# ----------------------------------------------------------------------- the settings
func _settings() -> void:
	var G := GameState
	_fresh()
	check(not G.remote_on and G.remote_truck == -1.0, "a new game: the remote is off, the truck on AUTO")
	check(is_equal_approx(Balance.REMOTE_TAX, 0.2), "the Shoggoth's fee is 20% of the cuts")
	G.set_remote(true)
	G.stats["best_threat"] = 12
	var ch := G.remote_truck_choices()
	check(ch[0] == -1.0 and ch[1] == 0.0 and ch[2] == 3.0 and ch[ch.size() - 1] == 17.0, "truck choices: AUTO, only when hurt, threat 3 up to 5 past your best (%s..%s)" % [ch[2], ch[ch.size() - 1]])
	G.cycle_remote_truck(1)
	var t1 := G.remote_truck
	G.cycle_remote_truck(1)
	var t2 := G.remote_truck
	G.cycle_remote_truck(-1)
	G.cycle_remote_truck(-1)
	G.cycle_remote_truck(-1)
	check(t1 == 0.0 and t2 == 3.0 and G.remote_truck == -1.0, "the stepper walks AUTO -> only when hurt -> threat 3 and stops at AUTO")
	G.remote_truck = 3.0
	check(G.remote_truck_text() == "AT THREAT 3", "the setting reads AT THREAT 3")
	G.remote_truck = 0.0
	check(G.remote_truck_text() == "ONLY WHEN HURT", "or ONLY WHEN HURT")
	G.remote_truck = -1.0
	var auto := G.remote_auto_threat("outskirts")
	check(G.remote_truck_text("outskirts") == "AUTO (about threat %d here, until this build beats a boss)" % int(auto), "or AUTO: v0.9.73, the threat it works out until the build beats a boss (%s)" % G.remote_truck_text("outskirts"))
	G.shog_learn(G.compute_loadout(), 100.0, true)
	check(G.remote_truck_text("outskirts") == "AUTO (while it is winning)", "then it stays while it is winning (%s)" % G.remote_truck_text("outskirts"))
	G.shog_mem = {}
	G.remote_call["crowd"] = false
	check(G.remote_truck_text("outskirts") == "AUTO (about threat %d here)" % int(auto), "with the crowd call off, AUTO is the threat it works out (%s)" % G.remote_truck_text("outskirts"))
	G.remote_call["crowd"] = true
	var power := G.kit_power(G.compute_loadout())
	check(auto >= 2.0 and is_equal_approx(auto, maxf(2.0, G.hold_for_power(power, "outskirts", true) - Balance.REMOTE_AUTO_MARGIN)),
		"AUTO calls it %d levels under what the kit holds there (never under 2)" % int(Balance.REMOTE_AUTO_MARGIN))
	_strong_kit()
	var a0 := G.remote_auto_threat("outskirts")
	check(a0 > auto, "a stronger kit goes deeper (%.1f -> %.1f)" % [auto, a0])      # (v0.9.11: the heat dial is gone)
	G.remote_truck = 7.0
	G.save_game()
	G.remote_on = false
	G.remote_truck = -1.0
	G._load_file(TEST_SAVE)
	check(G.remote_on and G.remote_truck == 7.0, "both are saved")


func _old_save() -> void:
	var G := GameState
	_fresh()
	G.save_game()
	var data = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	data.erase("remote_on")
	data.erase("remote_truck")
	var f := FileAccess.open("user://v073_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G.remote_on = true
	G.remote_truck = 5.0
	G._load_file("user://v073_old_save.json")
	check(not G.remote_on and G.remote_truck == -1.0, "an older save loads with the remote off and the truck on AUTO")
	data["remote_truck"] = -40
	f = FileAccess.open("user://v073_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G._load_file("user://v073_old_save.json")
	check(G.remote_truck == -1.0, "a broken truck setting falls back to AUTO")
	G.save_path = TEST_SAVE


# ----------------------------------------------------------------------- its fee
func _fee() -> void:
	var rc := ShoggothRemote.new()
	rc.on = true
	var kept := 0
	for i in 100:
		kept += rc.tax(1)
	check(kept == 80 and rc.eaten == 20, "it eats exactly one cut in five (100 cuts: kept %d, ate %d)" % [kept, rc.eaten])
	kept = 0
	for q in [2, 3, 1, 2, 2]:
		kept += rc.tax(q)
	check(kept == 8 and rc.eaten == 22, "counted across drops of 2 and 3 too (10 cuts: kept %d)" % kept)
	rc.on = false
	check(rc.tax(3) == 3 and rc.eaten == 22, "and nothing while you drive")
	rc.free()


func _controls() -> void:
	var evs := InputMap.action_get_events("remote") if InputMap.has_action("remote") else []
	check(evs.any(func(e): return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_R), "R is the remote's key")


# ----------------------------------------------------------------------- a run it plays
func _drive() -> void:
	var G := GameState
	_fresh()
	G.remote_on = true
	G.remote_truck = 1.0
	check(DebugLog.begin(log_dir), "(the debug log is on for this run)")
	var run := await _start_run()
	var rc: ShoggothRemote = run.remote
	check(rc != null and rc.on and rc.truck_at == 1.0, "a run starts with the Shoggoth driving when it's on")
	var btn := run.hud.find_child("RemoteButton", true, false) as Button
	check(btn != null and btn.visible and btn.text.contains("DRIVING") and btn.focus_mode == Control.FOCUS_NONE, "the HUD's button says so (and Space can't press it)")
	check(run.hud._hint_label.text.contains("[R] TAKE THE CONTROLS"), "so does the hint line")
	Input.action_release("fire")
	var called_at := -1.0
	var n := 0
	while not run._finished and n < 60 * 150:
		if called_at < 0.0 and run.state == RunController.State.EXTRACTING:
			called_at = run.threat
		await get_tree().process_frame
		n += 1
	check(run._finished and run.kills > 0, "with nobody at the controls it burns mutants (%d kills) and gets out" % run.kills)
	check(rc.called.begins_with("threat") and called_at >= 1.0 and called_at < 1.2, "it called the truck at the threat you set (at %.2f: %s)" % [called_at, rc.called])
	var r := G.last_run
	var fried := 0
	for c in r.get("fried", {}):
		fried += int(r["fried"][c][0])
	var kept := int(r.get("raw_count", 0)) + fried
	var eaten := int(r.get("remote_eaten", -1))
	check(bool(r["extracted"]) and eaten == rc.eaten and eaten > 0 and eaten == int(floor((eaten + kept) * 0.2 + 1e-6)),
		"it ate one cut in five of what dropped (%d of %d)" % [eaten, eaten + kept])
	check(float(r.get("remote_share", 0.0)) > 0.99 and String(r.get("remote_called", "")) == rc.called, "the result says it drove the whole run")
	var body := run.hud._result_body.get_parsed_text()
	check(body.contains("SHOGGOTH") and body.contains("drove 100%% of the run, ate %d cut" % eaten) and body.contains("it started the truck"), "and the result screen shows it")
	var t := _text_of(DebugLog.path)
	check(t.contains("Shoggoth remote ON (truck: AT THREAT 1)") and t.contains("REMOTE   00:00 Shoggoth Remote Control ON: it drives, and eats 1 cut in 5")
		and t.contains("the Shoggoth starts the truck: threat 1.0") and t.contains("Shoggoth remote: drove 100%") and t.contains("ate %d cuts, started the truck" % eaten),
		"the debug log has the hand-over, its truck call and what it drove and ate")
	check(t.contains("| SHOGGOTH driving, ate"), "and snapshots say it was driving")
	DebugLog.end()
	run.queue_free()
	await _frames(2)


func _career() -> void:
	var runs := CareerLog.read_journal(GameState.journal_path()).filter(func(e): return e["c"] == "RUN" and e.has("d"))
	var d: Dictionary = runs[runs.size() - 1]["d"] if not runs.is_empty() else {}
	check(float(d.get("rc", 0.0)) >= 0.99 and int(d.get("eaten", -1)) == int(GameState.last_run.get("remote_eaten", -2)), "the career journal keeps what it drove and ate")
	var text := CareerLog.build()
	check(text.contains("out S100") and text.contains("S80 = the Shoggoth drove 80% of it") and text.contains("Shoggoth Remote Control: drove in 1 runs"),
		"and the career log marks the runs it drove")


# ----------------------------------------------------------------------- handing the controls back
func _press_r() -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_R
	ev.pressed = true
	Input.parse_input_event(ev)
	await _frames(2)
	var up := InputEventKey.new()
	up.physical_keycode = KEY_R
	up.pressed = false
	Input.parse_input_event(up)
	await _frames(1)


func _hand_back() -> void:
	var G := GameState
	_fresh()
	G.remote_on = true
	G.remote_truck = 0.0
	var run := await _start_run()
	var rc: ShoggothRemote = run.remote
	await _frames(60)
	var p := run.player
	check(rc.on and not p._mouse_aim and p.thrower.bot_trigger >= 0, "(driving: the bot has the aim and the trigger)")
	await _press_r()
	check(not rc.on and p._mouse_aim and p.thrower.bot_trigger == -1, "R takes the controls back: your mouse aims and your button fires")
	check(run.hud._banner.text == "YOU HAVE THE CONTROLS", "with a banner")
	check((run.hud.find_child("RemoteButton", true, false) as Button).text.contains("OFF") and run.hud._hint_label.text.contains("[R] SHOGGOTH REMOTE"),
		"the button and hint line say you're driving")
	await _frames(60)
	(run.hud.find_child("RemoteButton", true, false) as Button).pressed.emit()
	await _frames(1)
	check(rc.on and run.hud._banner.text == "THE SHOGGOTH TAKES THE CONTROLS", "the HUD button hands them back to the Shoggoth")
	await _frames(60)
	var sh := rc.share()
	check(sh > 0.55 and sh < 0.8, "it counts only the time it drove (%d%%)" % int(sh * 100))
	run.get_tree().paused = true
	await _press_r()
	check(rc.on, "R does nothing while the game is paused")
	run.get_tree().paused = false
	run.abandon()
	await _frames(3)
	check(absf(float(G.last_run.get("remote_share", 0.0)) - sh) < 0.05, "a run you leave still records its share")
	run.queue_free()
	await _frames(2)


func _hurt() -> void:
	var G := GameState
	_fresh()
	G.remote_on = true
	G.remote_truck = 0.0
	var run := await _start_run()
	await _frames(120)
	check(run.state == RunController.State.RUNNING, "on ONLY WHEN HURT it keeps fighting while the pig is healthy")
	run.player.hp = Balance.REMOTE_HURT_HP
	await _frames(2)
	check(run.state == RunController.State.EXTRACTING and run.remote.called.begins_with("hurt"), "and calls the truck when the pig is down to %d HP (%s)" % [Balance.REMOTE_HURT_HP, run.remote.called])
	check(run.hud._banner.text == "THE SHOGGOTH STARTS THE TRUCK! QUIETLY." and run.extract_quiet, "with a banner of its own (v0.9.25: a hurt call is a quiet exit)")
	run.queue_free()
	await _frames(2)
	# off: it never calls it for you
	G.remote_on = false
	run = await _start_run()
	run.player.hp = 2
	await _frames(5)
	check(run.state == RunController.State.RUNNING and not run.remote.on, "with the remote off it never calls the truck for you")
	run.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- the Map tab and the FIGHT button
func _map_tab() -> void:
	var G := GameState
	_fresh()
	G.stats["best_threat"] = 6
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_AUTOMATION)              # v0.8.4: the Shoggoth's switch is on the AUTOMATION tab (RUNS)
	await _frames(2)
	var p: Node = hub.auto_tab
	var tg := p.find_child("RemoteToggle", true, false) as Button
	check(tg != null and tg.text == "OFF", "the AUTOMATION tab has the Shoggoth's switch (off)")
	check(hub._go.icon == Art.frame_texture("icon_flame"), "(the FIGHT button has its flame)")
	tg.pressed.emit()
	await _frames(3)
	tg = p.find_child("RemoteToggle", true, false) as Button
	var tl := p.find_child("RemoteTruck", true, false) as Label
	check(G.remote_on and tg.text == "ON" and tl != null and tl.text.begins_with("TRUCK: AUTO ("), "switching it on shows when it calls the truck (%s)" % (tl.text if tl else "?"))
	check(hub._go.icon == Art.frame_texture("icon_shoggoth") and hub._go.tooltip_text.contains("Shoggoth Remote Control is on"), "and the FIGHT button shows the Shoggoth")
	var plus: Button = null
	for b in p.find_child("RemoteTruckRow", true, false).get_children():
		if b is Button and (b as Button).text == "+":
			plus = b
	plus.pressed.emit()
	await _frames(3)
	tl = p.find_child("RemoteTruck", true, false) as Label
	check(G.remote_truck == 0.0 and tl.text == "TRUCK: ONLY WHEN HURT", "+ steps the truck setting")
	hub.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- the release workflow
func _workflow() -> void:
	# GitHub rejects the whole file when a plain value has ": " in it (v0.7.2's download didn't build)
	var bad := []
	for line in FileAccess.get_file_as_string("res://.github/workflows/windows-release.yml").split("\n"):
		var s := line.strip_edges()
		if s.begins_with("- "):
			s = s.substr(2)
		for key in ["name: ", "uses: ", "if: ", "id: "]:
			if s.begins_with(key):
				var v := s.substr(key.length())
				if not (v.begins_with("\"") or v.begins_with("'")) and v.contains(": "):
					bad.append(s)
	check(bad.is_empty(), "the release workflow's names and values parse as YAML %s" % str(bad))
