extends Node
## v0.9.8 checks (everything on screen): the build's identity; the Smokehouse's tab row without the
## LOOT and GUN [TAB] buttons (the loot filter on the Loadout tab, Tab still opening the flamethrower
## sheet); the High-Five Machine stopping at the cats you keep (once, with a message; saved; the
## counter's toggles and timer); the cat counter on the screen with long lines; messages that wrap;
## the tab pages' room. (The layout audit of every screen is tests/layout_test.tscn.)
##   godot --headless --path . res://tests/v098_test.tscn

const TEST_SAVE := "user://v098_test_save.json"

var passed := 0
var failed := 0
var _toasts: Array = []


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
	GameState.autosave = true
	GameState.notify.connect(func(t, _c): _toasts.append(String(t)))
	await _frames(1)
	_identity()
	_machine_keeps()
	await _hub()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.8 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.7")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v097_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.7 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _machine_keeps() -> void:
	var G := GameState
	G.new_game()
	G.upgrades["five_machine"] = 1
	var fived := []
	var cb := func(r): fived.append(r)
	G.cat_fived.connect(cb)
	check(G.five_keep.is_empty(), "the machine keeps no cats to begin with")
	G.set_five_keep("eldritch", true)
	G.set_five_keep("nonsense", true)
	check(G.five_keep == ["eldritch"], "you choose the coats it stops at")
	G.cat_queue = ["eldritch", "long", "long"]
	G.cat_shelf.assign(["long", "long", "long"])      # (v0.9.50: it stops only with its shelf full)
	G.five_acc = 0.0
	G.cat_acc = 0.0
	_toasts.clear()
	var step := G.cat_interval() / Balance.FIVE_MACHINE_RATE + 0.01
	G._tick_systems(step, G.now())
	check(fived.is_empty() and G.cat_queue[0] == "eldritch" and G.five_kept() == "eldritch", "with a kept cat at the front, it stops")
	check(_toasts.size() == 1 and String(_toasts[0]).begins_with("The High-Five Machine stopped") and String(_toasts[0]).contains("a Cinder cat"), "and says so (%s)" % str(_toasts))
	G._tick_systems(step * 3.0, G.now())
	check(fived.is_empty() and _toasts.size() == 1 and G.five_acc <= 1.0, "once, and it banks no high fives while it waits")
	G.save_game()
	G._reset_state()
	G.load_game()
	check(G.five_keep == ["eldritch"], "what it keeps is saved")
	G.cash = 100000
	var e := G.hire_cat()
	check(not e.is_empty() and String(e["coat"]) == "eldritch", "you hire the kept cat")
	G._tick_systems(0.01, G.now())
	check(fived.size() == 1 and String(fived[0]["coat"]) == "long", "then the machine starts again at once (it was ready)")
	G.cat_queue.push_front("eldritch")
	G._tick_systems(step, G.now())
	check(fived.size() == 1 and _toasts.filter(func(t): return String(t).begins_with("The High-Five Machine stopped")).size() == 2, "the next kept cat stops it again, with a new message (%s)" % str(_toasts))
	G.set_five_keep("eldritch", false)
	G._tick_systems(0.01, G.now())
	check(fived.size() == 2 and String(fived[1]["coat"]) == "eldritch", "let go, it high-fives that coat too")
	G.cat_fived.disconnect(cb)
	G.crew.clear()


func _hub() -> void:
	var G := GameState
	G.new_game()
	G.cash = 100000
	G.upgrades["five_machine"] = 1
	G.cat_queue = ["eldritch", "long", "short", "hoarder"]
	G.five_keep = ["eldritch"]
	G.cat_shelf.assign(["long", "long", "long"])
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	# the tab row
	check(hub.find_child("LootFilterButton", false, false) == null and hub.find_child("StatusButton", false, false) == null, "no LOOT or GUN [TAB] button in the Smokehouse")
	var guide := hub.find_child("GuideButton", false, false) as Button
	var menu := hub.find_child("MenuButton", false, false) as Button
	check(guide != null and menu != null and guide.get_rect().end.x < menu.position.x and menu.get_rect().end.x <= 1032.0, "GUIDE and MENU share the end of the tab row")
	check(InputMap.has_action("status") and hub.has_method("open_status"), "Tab (or C) still opens the flamethrower sheet")
	hub.show_tab(0)
	check(not hub.loadout_tab.has_method("show_loot_filter"), "(v0.9.89: the loot filter is gone from the Loadout tab)")
	# the tab pages' room
	var page: Control = hub._tabs.get_current_tab_control()
	check(page.size.x >= 1000.0 and page.size.y >= 600.0, "a tab page has its 1000 x 600 (%s)" % str(page.size))
	# the cat counter: its toggles, its timer, on the screen
	var cp: CatPanel = hub.cat_panel
	var grid := cp.find_child("MachineKeeps", true, false) as GridContainer
	check(grid != null and grid.get_child_count() == WorldDB.CATS.size(), "the counter has a toggle for every coat")
	var kb := grid.get_node("Keep_eldritch") as Button
	var kl := grid.get_node("Keep_long") as Button
	check(kb.button_pressed and not kl.button_pressed, "pressed for the coats it keeps")
	kl.toggled.emit(true)
	check(G.five_keep.has("long"), "pressing one keeps that coat")
	G.five_keep.erase("long")
	G._tick_systems(1.0, G.now())
	cp._refresh()
	check(cp._timer.text.contains("MACHINE: STOPPED AT THE CINDER CAT"), "the counter says the machine stopped, and at what")
	var r := cp.get_global_rect()
	var v: Control = cp.get_child(1)
	check(r.end.x <= 1280.0 and v.get_global_rect().end.x <= r.end.x + 1.0, "the cat counter stays on the screen with its longest lines (%s)" % str(v.get_global_rect()))
	# messages wrap
	for i in 3:
		hub.toast("Kept off: the Steeple Rope (Flicker wears it), the Spire Lance (out with Biscuit), the Forge Stoker (Clawdia wears it). A part is worn by one fighter at a time.", UITheme.BAD)
	await _frames(2)
	var tb: Control = hub._toasts
	var last := tb.get_child(tb.get_child_count() - 1) as Label
	check(last.autowrap_mode != TextServer.AUTOWRAP_OFF and tb.get_global_rect().end.x <= 1032.0 and tb.get_global_rect().end.y <= 720.0 and last.get_line_count() >= 2,
		"long messages wrap and stay on the screen (%s)" % str(tb.get_global_rect()))
	hub.queue_free()
	await _frames(2)
