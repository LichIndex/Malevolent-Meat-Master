extends Node
## v0.9.36 checks: the build's identity; the tab row's end (the EMPORIUM has its own place right of the
## tabs, GUIDE and MENU move over once a truck is sold, the hint beside the tabs stops short of it).
## The layout audit (layout_test) looks for anything lying over what you click, on every screen.
##   godot --headless --path . res://tests/v0936_test.tscn

const TEST_SAVE := "user://v0936_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 4) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.autosave = false
	_identity()
	await _row(false, true)
	await _row(true, true)
	await _row(true, false)
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.36 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.35")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0935_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.35 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


## The Smokehouse's tab row, before or after a truck is sold, with every tab open or only the first two.
func _row(sold: bool, all_tabs: bool) -> void:
	var G := GameState
	G.new_game()
	if sold:
		G.stats["best_threat"] = 40
		G.new_truck()
		G.legacy["berries"] = 12345
	if all_tabs:
		for t in G.TAB_ORDER:
			G.open_tab(String(t))
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames()
	var what := "%s, %s" % ["a truck sold" if sold else "no truck sold", "every tab open" if all_tabs else "the first tabs"]
	var emp: Button = hub._emporium_btn
	var guide: Button = hub.guide_btn
	var menu: Button = hub.menu_btn
	var bar: TabBar = hub._tabs.get_tab_bar()
	var tabs_end := 0.0
	for i in bar.tab_count:
		if not bar.is_tab_hidden(i):
			tabs_end = maxf(tabs_end, bar.global_position.x + bar.get_tab_rect(i).end.x)
	check(emp.visible == sold, "%s: the EMPORIUM is %s the row" % [what, "on" if sold else "off"])
	var first: Button = emp if sold else guide
	check(first.get_global_rect().position.x >= tabs_end, "%s: the row's end starts right of the last tab (%d against %d)" % [what, int(first.get_global_rect().position.x), int(tabs_end)])
	if sold:
		check(emp.get_global_rect().end.x <= guide.get_global_rect().position.x, what + ": the EMPORIUM stops before GUIDE")
		check(emp.get_minimum_size().x <= emp.size.x, "%s: EMPORIUM 12345 fits its button (%d in %d)" % [what, int(emp.get_minimum_size().x), int(emp.size.x)])
	else:
		check(is_equal_approx(guide.position.x, hub.GUIDE_X) and is_equal_approx(menu.position.x, hub.MENU_X), what + ": GUIDE and MENU are where they were")
	check(guide.get_global_rect().end.x <= menu.get_global_rect().position.x and is_equal_approx(menu.get_global_rect().end.x, 1032.0), what + ": GUIDE, then MENU, to the row's end")
	check(guide.get_minimum_size().x <= guide.size.x, what + ": GUIDE [F1] fits its button")
	var hint := hub.find_child("FirstHour", false, false) as Label
	var hinting := GameState.next_tab_to_open() != ""     # (a second truck keeps the tabs it had open)
	check(hint != null and hint.visible == hinting and (hinting or all_tabs or sold), "%s: the hint beside the tabs is %s" % [what, "showing" if hinting else "hidden"])
	if hinting:
		check(hint.get_global_rect().position.x >= tabs_end and hint.get_global_rect().end.x <= first.get_global_rect().position.x, "%s: the hint sits between the tabs and the row's end (%d to %d)" % [what, int(hint.get_global_rect().position.x), int(hint.get_global_rect().end.x)])
	hub.queue_free()
	await _frames(2)
