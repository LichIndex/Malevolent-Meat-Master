extends Node
## v0.9.20 checks (the first hour): the build's identity; the tabs open in order with what you've done
## (and stay open; a link opens one; a veteran save has them all); the hint line; the Map hires the 8-Ball;
## the guide.
##   godot --headless --path . res://tests/v0920_test.tscn

const TEST_SAVE := "user://v0920_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_unlocks()
	await _ui()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.20 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.19")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0919_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.19 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _unlocks() -> void:
	var G := GameState
	G.new_game()
	check(G.tab_open("loadout") and G.tab_open("map"), "a new game: LOADOUT and MAP")
	check(not G.tab_open("craft") and not G.tab_open("production") and not G.tab_open("refine") and not G.tab_open("crew") and not G.tab_open("showroom") and not G.tab_open("automation"), "the other six wait")
	check(G.next_tab_to_open() == "craft" and String(G.TAB_HINTS["craft"][0]).begins_with("NEXT: CRAFT"), "the next to open is CRAFT, with its hint")
	# raw meat opens PRODUCTION
	G.raw_meat = [{"cut": "ribs", "qty": 5, "value": 1.0, "fresh": 1.0}]
	check(G.tab_open("production"), "raw meat opens PRODUCTION")
	G.raw_meat = []
	check(G.tab_open("production"), "and it stays open with the meat gone")
	# a salvage after an extraction opens CRAFT
	G.stats["extractions"] = 1
	G.stash.append(G.make_item("nozzle_wide_t1", 1, [], ""))
	check(G.tab_open("craft"), "a part brought home opens CRAFT")
	# a Mutated part opens REFINE; a hire opens CREW; threat 6 the SHOWROOM; the 8-Ball AUTOMATION
	check(not G.tab_open("refine"), "REFINE waits for a Mutated part")
	G.stash.append(G.make_item("nozzle_wide_t1", 3, G.roll_affixes(3), ""))
	check(G.tab_open("refine"), "a Mutated part opens REFINE")
	G.cash = 10000
	G.cat_queue = ["long"]
	G.hire_cat()
	check(G.tab_open("crew"), "a hire opens CREW")
	check(not G.tab_open("showroom"), "the SHOWROOM waits for threat 6")
	G.stats["best_threat"] = 6
	check(G.tab_open("showroom"), "threat 6 opens it")
	check(not G.tab_open("automation"), "AUTOMATION waits for the 8-Ball")
	G.hire_eightball()
	check(G.tab_open("automation") and G.next_tab_to_open() == "", "the 8-Ball opens it; nothing left to open")
	# the latch survives a save
	G.save_game()
	G.stats["tabs_open"] = {}
	G.stash.clear()
	G.eightball = {}
	G.stats["best_threat"] = 0                 # (v0.9.89: REFINE also opens at the threat that opens tier 2)
	check(not G.tab_open("automation") and not G.tab_open("refine"), "(forgotten in memory)")
	G.load_game()
	check(G.tab_open("automation") and G.tab_open("refine"), "a save keeps what was open")
	# a link opens a tab for good; a veteran has them all
	G.new_game()
	G.open_tab("showroom")
	check(G.tab_open("showroom") and not G.tab_open("crew"), "a link into a tab opens that one")
	G.new_game()
	G.stats["runs"] = 12
	check(G.tab_open("automation") and G.tab_open("crew") and G.next_tab_to_open() == "", "12 runs: every tab (an older save loses nothing)")
	G.new_game()
	G.stats["best_threat"] = 8
	check(G.next_tab_to_open() == "", "so does best threat 8")


func _ui() -> void:
	var G := GameState
	G.new_game()
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	var hidden := []
	for i in hub._tabs.get_tab_count():
		if hub._tabs.is_tab_hidden(i):
			hidden.append(i)
	check(hidden == [hub.TAB_CRAFT, hub.TAB_REFINE, hub.TAB_PRODUCTION, hub.TAB_CREW, hub.TAB_SHOWROOM, hub.TAB_AUTOMATION], "a new game's hub hides six tabs")
	var fh = hub.find_child("FirstHour", true, false)
	check(fh != null and fh.visible and String(fh.text).begins_with("NEXT: CRAFT") and fh.position.x > 100.0 and fh.position.x < 300.0, "the hint line sits beside the tabs (%s)" % (str(fh.position) if fh else "none"))
	# the Map's line hires the 8-Ball and opens AUTOMATION
	hub.show_tab(hub.TAB_MAP)
	hub.map_tab._select(G.destination)
	await _frames(3)
	var hb = hub.map_tab.find_child("HireEightBallMap", true, false)
	check(hb != null, "with no 8-Ball the Map's line offers to hire it")
	if hb != null:
		(hb as Button).pressed.emit()
		await _frames(3)
	check(not G.eightball.is_empty() and hub._tabs.current_tab == hub.TAB_AUTOMATION and not hub._tabs.is_tab_hidden(hub.TAB_AUTOMATION), "hiring it opens AUTOMATION")
	# a link opens a hidden tab
	hub.show_tab(hub.TAB_CRAFT)
	await _frames(2)
	check(not hub._tabs.is_tab_hidden(hub.TAB_CRAFT) and hub._tabs.current_tab == hub.TAB_CRAFT, "a link into CRAFT opens it")
	# raw meat opens PRODUCTION on the next refresh
	G.raw_meat = [{"cut": "ribs", "qty": 5, "value": 1.0, "fresh": 1.0}]
	G.changed.emit()
	await _frames(2)
	check(not hub._tabs.is_tab_hidden(hub.TAB_PRODUCTION), "raw meat opens PRODUCTION on the hub")
	check(String(fh.text).begins_with("NEXT: REFINE"), "and the hint moves on (%s)" % fh.text)
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("The tabs open in order with what you've done") and md.contains("8-BALL** when you hire the Magic 8-Ball"), "the guide's first hour has the tab order")
