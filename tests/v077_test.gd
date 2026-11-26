extends Node
## v0.7.7 checks: the build's identity; the CRAFT and REFINE tabs (the refine filters, REFINE THIS
## PART); the Production map folding away; fewer, tougher mutants (the wave share, pools, drops
## counting for the ones that don't come, the crew's trips); reputation from fighting and the
## crew; the market glut (faster, cheaper, offline too); the START THREAT dial; the Magic 8-Ball;
## the BALANCE menu (knobs, locks, saving, the logs, crafting costs, the panel); and the guide.
##   godot --headless --path . res://tests/v077_test.tscn

const TEST_SAVE := "user://v077_test_save.json"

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
	GameState.save_path = TEST_SAVE
	GameState.new_game()
	GameState.grant_named(100000)      # v0.9.88: recipes ask for named materials
	_tuning_defaults()
	_identity()
	await _tabs()
	await _craft_tab()
	await _refine_tab()
	await _production_map()
	_waves()
	await _wave_run()
	_crew_waves()
	_reputation()
	_glut()
	await _start_dial()
	await _eightball()
	await _balance()
	await _balance_ui()
	_guide()
	Tuning.reset_all()
	for k in Tuning.KNOBS:
		Tuning.set_locked(k[0], false)
	Tuning.reset_all()
	Settings.set_value("production_map", true)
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


func _key(k: Key, pressed := true) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _press(k: Key) -> void:
	_key(k, true)
	await _frames(2)
	_key(k, false)
	await _frames(1)


func _tuning_defaults() -> void:
	for k in Tuning.KNOBS:
		Tuning.set_locked(k[0], false)
	Tuning.reset_all()
	check(Tuning.all_default() and Tuning.text() == "as shipped", "the BALANCE menu starts as shipped")


func _hub() -> Node:
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	return hub


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	# (v0.7.8 runs these checks too)
	check(dir in ["MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import")
	check(Wiki._version() == "v" + dir.trim_prefix("MalevolentMeatMaster_v").insert(1, ".").insert(3, "."), "the guide is for this build")


# ----------------------------------------------------------------------- tabs
func _tabs() -> void:
	var hub = await _hub()
	var titles := []
	for i in hub._tabs.get_tab_count():
		titles.append(hub._tabs.get_tab_title(i))
	check(titles.slice(0, 6) == ["LOADOUT", "CRAFT", "REFINE", "PRODUCTION", "MAP", "CREW"], "six tabs (v0.7.9 adds SHOWROOM after them): %s" % ", ".join(PackedStringArray(titles)))
	check(hub._tabs.get_tab_control(hub.TAB_CRAFT) == hub.craft_tab and hub._tabs.get_tab_control(hub.TAB_REFINE) == hub.refine_tab
		and hub._tabs.get_tab_control(hub.TAB_PRODUCTION) == hub.production_tab and hub._tabs.get_tab_control(hub.TAB_CREW) == hub.crew_tab, "the tab constants point at their tabs")
	hub._tabs.set_tab_title(hub.TAB_CREW, "CREW (3)")
	await _frames(2)
	var tb: TabBar = hub._tabs.get_tab_bar()
	var end: float = tb.get_tab_rect(tb.tab_count - 1).end.x + hub._tabs.position.x     # (the last tab, SHOWROOM since v0.7.9)
	var guide := hub.find_child("GuideButton", false, false) as Button
	var menu := hub.find_child("MenuButton", false, false) as Button
	check(guide != null and guide.position.x > end, "GUIDE sits clear of the tabs, even with CREW (3) (%d > %d)" % [int(guide.position.x), int(end)])
	check(guide.get_rect().end.x <= menu.position.x and menu.get_rect().end.x <= 1034.0,
		"GUIDE and MENU don't overlap (v0.9.8: no LOOT or GUN buttons)")
	GameState.crew_news()
	hub._refresh()
	check(hub._tabs.get_tab_title(hub.TAB_PRODUCTION) == "PRODUCTION", "the crew's (n) goes on the CREW tab, not Production")
	hub.show_tab(hub.TAB_CRAFT)
	check(hub.guide_page() == "smokehouse", "F1 on the CRAFT tab opens the Smokehouse page (where crafting is)")
	hub.queue_free()
	await _frames(2)


func _craft_tab() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.cash = 999999
	for m in G.mats:
		G.mats[m] = 9999.0
	G.lane_blueprints = ItemDB.ARCHETYPES.keys()
	G.stats["best_threat"] = 20
	var hub = await _hub()
	hub.show_tab(hub.TAB_CRAFT)
	var ct: CraftTab = hub.craft_tab
	ct.show_page("PARTS")
	ct.wb.craft_slot = "nozzle"
	ct.refresh_panel()
	await _frames(3)
	var grid := ct._body.get_child(1) as GridContainer
	var n_cards := grid.get_child_count() if grid else 0
	check(grid != null and grid.columns == 2 and n_cards == ItemDB.lanes_for_slot("nozzle").size() + ct.wb.starters_for("nozzle").size(),
		"PARTS lays the slot's lanes and starter out as cards, two to a row (%d)" % n_cards)
	check(ct._left.find_child("slot_line", true, false) != null and ct._left.find_child("tier_4", true, false) != null, "the slot and tier pickers are on the left")
	var before := G.stash.size()
	var craft_b: Button = null
	for b in grid.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with("CRAFT T4"):
			craft_b = b
			break
	check(craft_b != null, "each lane card has its CRAFT button")
	if craft_b:
		craft_b.pressed.emit()
		await _frames(2)
	check(G.stash.size() == before + 1, "which crafts the part")
	ct.show_page("SETS")
	await _frames(2)
	check(ct._body.find_children("*", "GridContainer", true, false).size() >= 2, "SET BLUEPRINTS shows the sets as cards, by build")
	ct.show_page("BENCH")
	await _frames(2)
	check(ct._body.get_child(0) is GridContainer and (ct._body.get_child(0) as GridContainer).get_child_count() == 2, "BENCH: upgrades and odds beside the blueprints")
	hub.queue_free()
	await _frames(2)


func _refine_tab() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.cash = 999999
	var a := G.make_item(ItemDB.lane_part("lance", 3), 3, [{"id": "sticky", "value": 0.2}], "spread")
	var b := G.make_item(ItemDB.lane_part("fan", 2), 1, [], "")
	var c := G.make_item(ItemDB.lane_part("gusher", 4), 4, [{"id": "potent", "value": 0.2}, {"id": "sticky", "value": 0.1}], "")
	G.stash.append_array([a, b, c])
	var hub = await _hub()
	hub.show_tab(hub.TAB_REFINE)
	var rt: RefineTab = hub.refine_tab
	rt.clear_filters()
	await _frames(2)
	check(rt.shown.size() == G.stash.size() and rt._count.text == "%d OF %d PARTS" % [G.stash.size(), G.stash.size()], "with no filters it lists every part")
	rt.slot_i = RefineTab.SLOT_IDS.find("nozzle")
	rt.refresh_panel()
	await _frames(2)
	check(rt.shown.has(int(a["uid"])) and rt.shown.has(int(b["uid"])) and not rt.shown.has(int(c["uid"])), "the slot filter")
	rt.tier_i = RefineTab.TIER_NAMES.find("T3")
	rt.refresh_panel()
	await _frames(2)
	check(rt.shown == [int(a["uid"])], "the tier filter")
	rt.clear_filters()
	rt.quality_i = 4 + 1
	rt.refresh_panel()
	await _frames(2)
	check(rt.shown == [int(c["uid"])], "the quality filter")
	rt.clear_filters()
	rt.affix_f = "sticky"
	rt.refresh_panel()
	await _frames(2)
	check(rt.shown.size() == 2 and rt.shown.has(int(a["uid"])) and rt.shown.has(int(c["uid"])), "the affix filter (parts carrying Sticky)")
	rt.affix_f = "-"
	rt.refresh_panel()
	await _frames(2)
	check(rt.shown.has(int(b["uid"])) and not rt.shown.has(int(a["uid"])), "NO AFFIXES")
	rt.clear_filters()
	rt.show_i = RefineTab.SHOW_IDS.find("behavior")
	rt.refresh_panel()
	await _frames(2)
	check(rt.shown == [int(a["uid"])], "HAS A BEHAVIOR")
	rt.show_i = RefineTab.SHOW_IDS.find("upgradable")
	rt.refresh_panel()
	await _frames(2)
	check(not rt.shown.has(int(c["uid"])) and rt.shown.has(int(b["uid"])), "CAN UPGRADE leaves Malevolent parts out")
	rt.show_i = RefineTab.SHOW_IDS.find("equipped")
	rt.refresh_panel()
	await _frames(2)
	check(rt.shown.size() == G.equipped.size() - G.equipped.values().count(0), "EQUIPPED")
	# picking, and REFINE THIS PART from the Loadout tab
	GameState.stats["best_threat"] = 30       # (v0.9.70: the step up to Malevolent needs a best threat past the Infested line)
	hub.show_tab(hub.TAB_LOADOUT)
	hub.loadout_tab._select({"kind": "item", "uid": a["uid"]})
	await _frames(2)
	var rb := hub.loadout_tab.find_child("RefineThis", true, false) as Button
	check(rb != null, "the Loadout tab's part has REFINE THIS PART")
	rb.pressed.emit()
	await _frames(3)
	check(hub._tabs.current_tab == hub.TAB_REFINE and rt.wb.refine_uid == int(a["uid"]) and rt.shown.has(int(a["uid"])), "which opens the REFINE tab on it (clearing filters that hid it)")
	var rerolls := 0
	for x in rt._affixes.find_children("*", "Button", true, false):
		if (x as Button).text.begins_with("REROLL") and not (x as Button).text.begins_with("REROLL FOR"):      # (v0.9.14: REROLL FOR <FACTION> FAVOR sits beside it)
			rerolls += 1
	check(rerolls == 1 and rt._part.find_children("*", "Button", true, false).any(func(x): return (x as Button).text.begins_with("UPGRADE TO")),
		"the part's column has its quality upgrade, the affix column its REROLL")
	var cash := G.cash
	for x in rt._affixes.find_children("*", "Button", true, false):
		if (x as Button).text.begins_with("REROLL"):
			(x as Button).pressed.emit()
	await _frames(2)
	check(G.cash < cash, "and they work")
	# the LOCK button, and Space, lock and unlock the part being refined
	var rl := rt._part.find_child("LockButton", true, false) as Button
	check(rl != null and rl.text == "LOCK  [SPACE]", "the Refine tab has LOCK [SPACE]")
	rl.pressed.emit()
	await _frames(3)
	rl = rt._part.find_child("LockButton", true, false) as Button
	check(G.is_locked(G.find_item(int(a["uid"]))) and rl != null and rl.text == "UNLOCK  [SPACE]", "which locks the part (and turns to UNLOCK)")
	rl.pressed.emit()
	await _frames(3)
	check(not G.is_locked(G.find_item(int(a["uid"]))), "and unlocks it")
	await _press(KEY_SPACE)
	check(G.is_locked(G.find_item(int(a["uid"]))), "Space locks the part being refined")
	await _press(KEY_SPACE)
	check(not G.is_locked(G.find_item(int(a["uid"]))), "and unlocks it")
	hub.show_tab(hub.TAB_LOADOUT)
	hub.loadout_tab._select({"kind": "item", "uid": a["uid"]})
	await _frames(2)
	var lb := hub.loadout_tab.find_child("LockButton", true, false) as Button
	check(lb != null and lb.text.ends_with("[SPACE]"), "the Loadout's LOCK names its key")
	await _press(KEY_SPACE)
	check(G.is_locked(G.find_item(int(a["uid"]))), "and Space locks the selected part there too")
	await _press(KEY_SPACE)
	hub.queue_free()
	await _frames(2)


func _production_map() -> void:
	Settings.set_value("production_map", true)
	var hub = await _hub()
	hub.show_tab(hub.TAB_PRODUCTION)
	var pt: ProductionTab = hub.production_tab
	check(pt.map_open and pt._scene.visible and not pt._strip_scroll.visible, "the yard picture shows by default")
	var hide := pt.find_child("HideMap", true, false) as Button
	hide.pressed.emit()
	await _frames(2)
	check(not pt.map_open and not pt._scene.visible and pt._strip_scroll.visible and Settings.production_map == false, "HIDE MAP folds it (and Settings remembers)")
	check(pt._right.size.x > ProductionTab.PANEL_W + 150.0, "the panel widens (%d px)" % int(pt._right.size.x))
	var rows := pt._strip.get_child_count() - 1
	if pt._strip.find_child("OverseerRow", false, false) != null:
		rows -= 1                      # v0.7.12: THE OVERSEER sits under SHOW MAP
	check(rows == pt._spots.size(), "the list has every building (%d)" % rows)
	var truck: Button = null
	for s in pt._spots:
		if s["sel"]["kind"] == "garage":
			truck = s["row"]
	truck.pressed.emit()
	await _frames(2)
	check(pt._sel["kind"] == "garage" and truck.text.begins_with("FOOD TRUCK") and truck.button_pressed, "a list entry selects its building")
	hub.queue_free()
	await _frames(2)
	hub = await _hub()
	check(not hub.production_tab.map_open, "it stays folded next time")
	hub.production_tab.select({"kind": "workbench"})
	await _frames(2)
	var gc := hub.production_tab.find_child("GoCraft", true, false) as Button
	var gr := hub.production_tab.find_child("GoRefine", true, false) as Button
	check(gc != null and gr != null, "the workbench points to the CRAFT and REFINE tabs")
	gr.pressed.emit()
	await _frames(1)
	check(hub._tabs.current_tab == hub.TAB_REFINE, "and its buttons go there")
	(hub.production_tab.find_child("ShowMap", true, false) as Button).pressed.emit()
	await _frames(1)
	check(hub.production_tab.map_open and Settings.production_map, "SHOW MAP brings it back")
	hub.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- waves
func _waves() -> void:
	# v0.9.63: the wave shares are gone (see the five settings in Balance and tests/v0963_test.gd)
	check(Balance.wave_size(0.0) == Balance.WAVE_START and Balance.wave_size(30.0) == Balance.WAVE_CAP and Balance.wave_size(30.0) > Balance.wave_size(0.0),
		"waves grow from %d mutant to %d" % [Balance.WAVE_START, Balance.WAVE_CAP])
	check(is_equal_approx(Balance.wave_tough(12.0), 1.0 + Balance.TOUGH_PER_THREAT * 12.0) and Balance.wave_tough(12.0) > Balance.wave_tough(0.0) and Balance.wave_tough(0.0) >= 1.0,
		"each mutant is tougher for the ones that don't come (x%.2f deep in)" % Balance.wave_tough(12.0))
	check(Balance.wave_rate(16.0) < Balance.legacy_rate(16.0) * Balance.crew_share(16.0), "fewer mutants over a run than the old crowds (%.2f a second for %.2f)" % [Balance.wave_rate(16.0), Balance.legacy_rate(16.0) * Balance.crew_share(16.0)])


func _wave_run() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	run.process_mode = Node.PROCESS_MODE_DISABLED
	run.threat = 14.0
	run.threat_level = 14
	for e in run.enemies.duplicate():
		run.enemies.erase(e)
		e.queue_free()
	var got := 0
	var tries := 0
	while got < 1 and tries < 40:
		run._spawn_wave()
		tries += 1
		got = run.enemies.filter(func(x): return not x.elite).size()
	var e: Enemy = run.enemies.filter(func(x): return not x.elite)[0]
	var ref := Enemy.new()
	ref.setup(e.type_id, run.growth, 14.0, 1.0, false)
	check(is_equal_approx(e.max_pools["health"], ref.max_pools["health"] * Balance.wave_tough(14.0) * Balance.toughness()), "a mutant at threat 14 carries x%.2f its pools" % Balance.wave_tough(14.0))
	check(e.loot_mult >= Balance.loot_weight(14.0) - 0.001 and e.loot_mult > 1.0, "and drops for %.2f of the old mutants (v0.9.63: the old crowd a second over today's)" % e.loot_mult)
	ref.free()
	# its drops count for the ones it stands in for
	run.remote.set_on(false)
	var fake := Enemy.new()
	fake.setup("shambler", run.growth, 14.0, 1.0, false)
	var counts := []
	for lm in [1.0, 1.0 / 0.6]:
		fake.loot_mult = lm
		run.raw = {}
		for i in 1500:
			run._drop_loot(fake, Vector2(600, 400))
		var n := 0
		for k in run.raw:
			n += int(run.raw[k][0])
		counts.append(n)
	fake.free()
	var ratio := float(counts[1]) / maxf(1.0, float(counts[0]))
	check(ratio > 1.45 and ratio < 1.9, "meat per kill rises to match (x%.2f)" % ratio)
	# rep weight per kill
	run.rep_weight = 0.0
	run.kills = 0
	var ord := Enemy.new()
	ord.setup("shambler", run.growth, 14.0, 1.0, false)
	ord.loot_mult = 1.5
	run.enemies.append(ord)
	run.world.add_child(ord)
	run._kill(ord)
	check(is_equal_approx(run.rep_weight, 1.5), "a kill counts its loot weight toward the turf's reputation")
	run.process_mode = Node.PROCESS_MODE_INHERIT
	run.abandon()
	await _frames(2)
	run.queue_free()
	await _frames(2)


func _crew_waves() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var k_old := Balance.CREW_KILLS_PER_MIN * 60.0 * G.crew_pace(12.0, 12.0)
	var k := G.crew_trip_kills(12.0, 12.0, 60)
	check(absf(float(k) - k_old * Balance.CREW_TRIP_PACE[Balance.CREW_TRIP_MINUTES.find(60)] * Balance.crew_share(12.0)) < 2.0, "a crew trip meets the same fewer mutants (%d kills)" % k)
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var h := G.crew_haul("long", "rust_flats", 12, 600, r)
	var cuts := 0
	for c in h["raw"]:
		cuts += int(h["raw"][c])
	check(float(h["rep_weight"]) > 600.0 * 1.4 and cuts > 600 * Balance.MEAT_DROP_CHANCE * 1.35, "and each drops for the ones that don't come (%d cuts from 600)" % cuts)


# ----------------------------------------------------------------------- reputation
func _reputation() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.bank_run({"extracted": true, "threat": 12, "time": 360.0, "kills": 900, "rep_weight": 1500.0, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": []})
	check(is_equal_approx(float(G.rep["rust"]), 1500.0 * Balance.REP_PER_KILL) and is_equal_approx(float(G.last_run.get("rep_gain", 0.0)), 45.0), "getting out of the Rust Flats earns the Rust Barons %s a kill (+45)" % str(Balance.REP_PER_KILL))
	check(Market.rep_level("rust") == 1, "which opens level 1 (the Sewer Delta road)")
	G.bank_run({"extracted": false, "threat": 12, "time": 360.0, "kills": 900, "rep_weight": 1500.0, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": []})
	check(is_equal_approx(float(G.rep["rust"]), 45.0), "dying earns none")
	G.bank_run({"extracted": true, "threat": 12, "time": 360.0, "kills": 900, "rep_weight": 1500.0, "dest": "outskirts", "raw": {}, "mats": {}, "ingredients": {}, "salvage": []})
	check(is_equal_approx(float(G.rep["rust"]) + float(G.rep["glow"]) + float(G.rep["sewer"]), 45.0), "neutral ground earns none")
	# a late-game run (threat 16, ~2,800 old kills' worth): about 84; the three factions maxed in ~15 runs
	var per_run := 2800.0 * Balance.REP_PER_KILL
	var runs_to_max := ceilf(3.0 * float(Balance.REP_LEVELS[-1]) / per_run)
	check(runs_to_max <= 20.0, "a late run earns about %d, so ~%d of them (8 min each) max all three factions in well under 4 hours" % [int(per_run), int(runs_to_max)])
	# the crew
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var e := {"id": 1, "name": "Ash", "coat": "long", "equipped": {}, "tanks": [], "trip": {"dest": "glow_crater", "threat": 10, "minutes": 60, "kills": 400,
		"odds": 1.0, "seed": 5, "start": G.now() - 3600.0, "end": G.now()}, "trips": 0, "kills": 0}
	G.crew.append(e)
	G._resolve_trip(e, G.now())
	check(float(G.rep["glow"]) > 400.0 * Balance.REP_PER_KILL * Balance.CREW_REP_SHARE, "a crew trip earns half as much at its turf (%.1f)" % float(G.rep["glow"]))
	# the BALANCE menu's rate
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	Tuning.set_value("rep", 2.0)
	G._add_rep("sewer", 10.0)
	check(is_equal_approx(float(G.rep["sewer"]), 20.0), "the reputation rate scales every gain")
	Tuning.reset("rep")


# ----------------------------------------------------------------------- the glut (gone in v0.9.26)
func _glut() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.upgrades["counter"] = 10
	G.parked = "outskirts"
	var lot := {"cut": "ribs", "qty": 4500, "value": 10.0, "fresh": 1.0, "taste": [4.0, 1.0, 3.0], "value_mult": 1.0, "recipe": "basic_rub"}
	G.cooked_meat = [lot.duplicate(true)]
	check(is_equal_approx(G.glut_factor(), 1.0) and is_equal_approx(G.glut_price(2.0), pow(0.5, Balance.GLUT_PRICE_EXP)), "v0.9.26: no glut, whatever waits (the price formula is still there for the record)")
	var cash := G.cash
	G._sell_for(1.0, G.now())
	check(G.cooked_count() == 0 and absf(float(G.cash - cash) - 4500.0 * Market.unit_price(lot, "", G.now())) <= 10.0, "everything smoked sells at once at the full price (+%d)" % (G.cash - cash))
	check(G.market_text().contains("MOMENT"), "the truck says so")
	G.cooked_meat = []


# ----------------------------------------------------------------------- start threat
func _start_dial() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.best_threat_at["rust_flats"] = 20
	G.stats["best_threat"] = 20
	check(G.start_dial_max("rust_flats") == 20 - int(Balance.START_THREAT_GAP) and G.start_dial_max("outskirts") == 0, "START THREAT reaches your best there minus %d (%d at a best of 20; v0.9.25: the gap was 7)" % [int(Balance.START_THREAT_GAP), 20 - int(Balance.START_THREAT_GAP)])
	G.set_start_dial("rust_flats", 30)
	check(G.start_threat("rust_flats") == 20 - int(Balance.START_THREAT_GAP), "and no higher")
	G.set_start_dial("rust_flats", 10)
	G.choose_destination("rust_flats")
	G.remote_on = true
	G.remote_truck = 3.0
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	check(run.start_threat == 10 and run.threat_level == 10 and run.threat >= 10.0, "a run there starts at threat 10")
	check(run.cook_frac() < 0.1, "with the smoker starting from cold (it counts survival from the start)")
	check(run.remote.truck_at >= 12.0, "the Shoggoth's truck setting never calls it the moment the run starts")
	var left := [0]
	RunController.leave_hook = func(): left[0] += 1
	run._finish(true)
	await _frames(3)
	check(int(G.last_run.get("start_threat", 0)) == 10 and run.hud._result_body.get_parsed_text().contains("STARTED AT"), "the result says where it started")
	check(float(G.last_run["time"]) < 60.0, "and counts the time you were there, not the levels skipped")
	RunController.leave_hook = Callable()
	G.remote_on = false
	G.remote_truck = -1.0
	G.set_start_dial("rust_flats", 0)
	run.queue_free()
	await _frames(2)
	var hub = await _hub()
	hub.show_tab(hub.TAB_MAP)
	hub.map_tab._select("rust_flats")
	await _frames(2)
	var plus := hub.map_tab.find_child("StartPlus", true, false) as Button
	check(plus != null and not plus.disabled, "the Map has the START THREAT dial")
	plus.pressed.emit()
	await _frames(2)
	check(G.start_threat("rust_flats") == 1 and hub._go.text.ends_with("@1"), "+ turns it up, and FIGHT shows it (%s)" % hub._go.text)
	G.set_start_dial("rust_flats", 0)
	hub.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- the 8-Ball
func _eightball() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.stats["best_threat"] = 12
	G.upgrades["engine"] = 1
	G.rep["rust"] = 300.0
	G.rep["glow"] = 50.0
	G.rep["sewer"] = 400.0                 # (Rust Barons level 1 opens the Sewer Delta)
	for f in WorldDB.FACTIONS:             # v0.8.0: the twelve newer factions' turf is open too, at a high reputation
		if not ["rust", "glow", "sewer"].has(f):
			G.rep[f] = 500.0
	check(G.eightball.is_empty() and not G.eightball_on(), "no 8-Ball to begin with")
	check(G.hire_eightball() and not G.eightball_on(), "hiring it is free (it starts switched off)")
	check(G.eightball_dest() == "glow_crater", "it picks the turf of the faction with the lowest reputation (the Glow Cult)")
	G.rep["glow"] = 900.0
	check(G.eightball_dest() == "rust_flats", "and follows the reputation")
	G.set_eightball(true)
	G.stats["runs"] = maxi(1, int(G.stats.get("runs", 0)))      # (v0.9.98: a truck's first run waits for a build)
	G.save_game()
	G.eightball = {}
	G._load_file(TEST_SAVE)
	check(G.eightball_on(), "it's saved switched on")
	var d := G.eightball_start()
	check(d == "rust_flats" and G.destination == "rust_flats" and int(G.eightball["runs"]) == 1, "starting a run moves the fight there")
	# the hub counts down
	var hub = await _hub()
	hub._eb_t = 5.5
	hub._refresh()
	check(hub._go.text.begins_with("8-BALL: RUST FLATS IN"), "FIGHT shows its countdown (%s)" % hub._go.text)
	hub.open_menu()
	var t0: float = hub._eb_t
	await _frames(5)
	check(is_equal_approx(hub._eb_t, t0), "it waits while a menu is open")
	hub.game_menu.close()
	await _press(KEY_B)
	check(not G.eightball_on(), "B switches it off")
	await _press(KEY_B)
	check(G.eightball_on(), "and on")
	hub.queue_free()
	await _frames(2)
	# a run: the Shoggoth drives, the result screen leaves by itself
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	check(run.remote.on, "an 8-Ball run has the Shoggoth driving")
	var left := [0]
	RunController.leave_hook = func(): left[0] += 1
	run._finish(true)
	await _frames(2)
	run.hud._result_t = Balance.EIGHTBALL_RESULT_WAIT - 0.2
	await _frames(2)
	check(run.hud._back.text.contains("8-BALL"), "the result screen counts down")
	await get_tree().create_timer(0.4).timeout
	check(left[0] == 1, "and goes back by itself")
	RunController.leave_hook = Callable()
	run.queue_free()
	await _frames(2)
	G.remote_truck = 3.0          # v0.8.4: deaths in a row lower its threat; at the lowest they switch it off
	for i in 40 * Balance.GOAL_DEATHS:           # (v0.9.11: it starts as high as it may, so it lowers further first)
		if not G.eightball_on():
			break
		G.eightball_start()
		G.bank_run({"extracted": false, "threat": 9, "time": 200.0, "kills": 100, "dest": "rust_flats", "raw": {}, "mats": {}, "ingredients": {}, "salvage": []})
	G.remote_truck = -1.0
	check(not G.eightball_on() and bool(G.last_run.get("eightball_stopped", false)), "deaths in a row switch it off")
	# its panel (v0.8.4: the AUTOMATION tab)
	hub = await _hub()
	hub.show_tab(hub.TAB_AUTOMATION)
	await _frames(2)
	var tg := hub.auto_tab.find_child("EightBallToggle", true, false) as Button
	check(tg != null and not tg.button_pressed, "the AUTOMATION tab has its ON/OFF")
	tg.pressed.emit()
	await _frames(2)
	check(G.eightball_on(), "which switches it")
	(hub.auto_tab.find_child("PutEightBallAway", true, false) as Button).pressed.emit()
	await _frames(2)
	check(not G.eightball.is_empty() and (hub.auto_tab.find_child("PutEightBallAway", true, false) as Button).text.begins_with("CONFIRM"), "v0.9.38: PUT THE 8-BALL AWAY asks first")
	(hub.auto_tab.find_child("PutEightBallAway", true, false) as Button).pressed.emit()
	await _frames(2)
	check(G.eightball.is_empty() and hub.auto_tab.find_child("HireEightBall", true, false) != null, "PUT THE 8-BALL AWAY, and it can be hired again")
	hub.queue_free()
	await _frames(2)


# ----------------------------------------------------------------------- BALANCE
func _balance() -> void:
	var G := GameState
	check(Tuning.KNOBS.size() >= 18, "the BALANCE menu has %d numbers" % Tuning.KNOBS.size())
	var ids := Tuning.KNOBS.map(func(k): return k[0])
	for want in ["tough", "speed", "elites", "waves_min", "wave_start", "wave_cap", "tough_level", "bite_every", "start_gap", "rep", "price",
			"craft_cash", "craft_scrap", "craft_bits", "craft_chem", "craft_shards"]:
		if not ids.has(want):
			check(false, "a knob for " + want)
	check(true, "with enemy density, toughness and speed, elites, the waves, start threat, reputation, the counter, meat price, the glut and a crafting cost for each currency")
	Tuning.set_value("waves_min", 12.0)
	Tuning.set_value("tough", 2.0)
	Tuning.set_value("wave_cap", 5.0)
	Tuning.set_value("start_gap", 5.0)
	check(is_equal_approx(Balance.WAVES_PER_MIN, 12.0) and is_equal_approx(Balance.TUNE_TOUGH, 2.0) and Balance.WAVE_CAP == 5 and Balance.START_THREAT_GAP == 5,
		"its numbers reach the game")
	check(Tuning.text().contains("waves a minute 12") and Tuning.text().contains("enemy toughness x2.00"), "and read back as text (%s)" % Tuning.text())
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var p := G.kit_power(G.compute_loadout())
	Tuning.set_value("tough", 1.0)
	var h1 := G.hold_for_power(p, "rust_flats")
	Tuning.set_value("tough", 2.0)
	var h2 := G.hold_for_power(p, "rust_flats")
	check(h2 < h1 - 1.0, "tougher mutants lower what the crew planner and the Shoggoth think a kit holds (%.1f -> %.1f)" % [h1, h2])
	# locks
	Tuning.set_locked("tough", true)
	check(not Tuning.set_value("tough", 3.0) and is_equal_approx(Tuning.value("tough"), 2.0), "a locked number can't be changed")
	Tuning.reset("tough")
	check(is_equal_approx(Tuning.value("tough"), 2.0), "or reset")
	Tuning.reset_all()
	check(is_equal_approx(Tuning.value("tough"), 2.0) and is_equal_approx(Tuning.value("waves_min"), 10.0), "RESET ALL skips it")
	# saved
	var cf := ConfigFile.new()
	check(cf.load(Tuning.PATH) == OK and is_equal_approx(float(cf.get_value("balance", "tough", 1.0)), 2.0) and bool(cf.get_value("locked", "tough", false)), "numbers and locks are saved")
	var fresh = load("res://scripts/autoload/tuning.gd").new()
	fresh.values = {}
	for k in Tuning.KNOBS:
		fresh.values[k[0]] = float(k[7])
	fresh.read_config(cf)
	check(is_equal_approx(float(fresh.values["tough"]), 2.0) and fresh.locked.has("tough"), "and read back")
	cf.set_value("balance", "tough", 99.0)
	fresh.read_config(cf)
	check(is_equal_approx(float(fresh.values["tough"]), 4.0), "out-of-range numbers are pulled back in")
	fresh.free()
	Tuning.set_locked("tough", false)
	Tuning.reset_all()
	# crafting costs
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var base := ItemDB.lane_part("lance", 2)
	var c0 := G.craft_cost(base)
	Tuning.set_value("craft_cash", 2.0)
	Tuning.set_value("craft_bits", 0.0)
	var c1 := G.craft_cost(base)
	check(int(c1["cash"]) == int(c0["cash"]) * 2, "the Sprinkles slider doubles a part's price")
	var mat_keys := c0.keys().filter(func(k): return k != "cash")
	check(mat_keys.all(func(k): return (k != "bits") or int(c1[k]) == 0), "each material has its own slider")
	Tuning.set_value("craft_shards", 0.5)
	check(int(G.set_blueprint_cost("grease_gun")["favor"]) == int(round(Balance.SET_BLUEPRINT_COST * 0.5)), "the set-blueprint slider halves their favor price (v0.9.26; Shards before)")
	Tuning.reset_all()
	# logs
	DebugLog.begin()
	var logtext := FileAccess.get_file_as_string(DebugLog.path)
	check(logtext.contains("balance: as shipped"), "the debug log's session header has the balance")
	Tuning.set_value("price", 1.5)
	Tuning._log_now()
	logtext = FileAccess.get_file_as_string(DebugLog.path)
	check(logtext.contains("BALANCE  meat price x1.50"), "and every change")
	var jl := FileAccess.get_file_as_string(G.journal_path())
	check(jl.contains("BALANCE") and jl.contains("meat price x1.50"), "the career journal too")
	Tuning.reset_all()
	var src := FileAccess.get_file_as_string("res://scripts/run/run_log.gd")
	check(src.contains("\"balance: \" + Tuning.text()"), "and each run's start")


func _balance_ui() -> void:
	var hub = await _hub()
	hub.open_menu()
	await _frames(2)
	var gm: GameMenu = hub.game_menu
	var bb := gm.find_child("BalanceButton", true, false) as Button
	check(bb != null and bb.get_index() == gm.settings_button.get_index() + 1, "the Esc menu has BALANCE under Settings")
	bb.pressed.emit()
	await _frames(2)
	var bp: BalancePanel = gm.balance
	check(bp.visible and bp._rows.size() == Tuning.KNOBS.size(), "with a row for every number")
	var row: Dictionary = bp._rows["speed"]
	(row["slider"] as HSlider).value = 1.4
	await _frames(1)
	check(is_equal_approx(Balance.TUNE_SPEED, 1.4) and (row["value"] as Label).text == "x1.40", "the enemy speed slider sets it")
	(row["lock"] as Button).button_pressed = true
	await _frames(1)
	check(Tuning.is_locked("speed") and not (row["slider"] as HSlider).editable and (row["lock"] as Button).text == "LOCKED" and (row["reset"] as Button).disabled,
		"LOCK freezes the slider and its reset")
	(row["slider"] as HSlider).value = 0.7
	check(is_equal_approx(Balance.TUNE_SPEED, 1.4), "a locked slider changes nothing")
	(row["lock"] as Button).button_pressed = false
	await _frames(1)
	(row["reset"] as Button).pressed.emit()
	await _frames(1)
	check(is_equal_approx(Balance.TUNE_SPEED, 1.0) and is_equal_approx((row["slider"] as HSlider).value, 1.0), "RESET puts it back")
	await _press(KEY_SPACE)
	check(Tuning.is_locked("speed"), "Space locks the number last touched (or the one under the mouse)")
	await _press(KEY_SPACE)
	check(not Tuning.is_locked("speed"), "and unlocks it")
	await _press(KEY_ESCAPE)
	check(not bp.visible and gm.menu_panel.visible, "Esc goes back to the menu")
	hub.queue_free()
	await _frames(2)
	var mm = load("res://scenes/main_menu.tscn").instantiate()
	add_child(mm)
	await _frames(3)
	check(mm.find_child("BalanceButton", true, false) != null and mm.balance is BalancePanel, "the main menu has BALANCE too")
	mm.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("### The Magic 8-Ball") and md.contains("### Start threat") and md.contains("### The BALANCE menu"), "the guide covers the 8-Ball, START THREAT and the BALANCE menu")
	check(md.contains("**Fighting on their turf:**") and not md.contains("**Glut:**") and md.contains("**Fewer, tougher mutants.**"), "reputation from fighting, no glut (v0.9.26), and fewer, tougher mutants")
	check(md.contains("**REFINE tab:**") and md.contains("**Craft**, **Refine**"), "and the new tabs")
	check(Wiki.page("smokehouse")["md"].contains("HIDE MAP"), "and HIDE MAP")
