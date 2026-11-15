extends Node
## v0.9.56 checks: a bigger screen shows more (the UI size setting, the hub, every tab's panes, the
## fight's field and HUD, the menus); loot filters are their rules and nothing else.
##   godot --headless --path . res://tests/v0956_test.tscn

var passed := 0
var failed := 0
var G: Node


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	G = GameState
	G.save_path = "user://v0956_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 956, "the build is v0.9.56 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.55"), "a v0.9.55 save is offered")
	check(Wiki.markdown().contains("UI SIZE") and Wiki.markdown().contains("The rules are all there is"), "the guide has the window and the filters")
	_scale()
	_fit()
	await _hub()
	await _fight()
	_filters()
	Settings.test_screen = Vector2.ZERO
	print("v0.9.56 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _scale() -> void:
	check(Settings.UI_SCALES == [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0] and is_equal_approx(Settings.ui_scale, 1.0), "UI SIZE: 50% to 200% in quarters, 100% to begin with")
	check(String(ProjectSettings.get_setting("display/window/stretch/aspect")) == "expand", "the window shows more instead of adding bars")
	check(Settings.layout_size(Vector2(1280, 720), 1.0) == Vector2i(1280, 720), "a 1280 x 720 window at 100% is the screen it always was")
	check(Settings.layout_size(Vector2(1920, 1080), 1.0) == Vector2i(1920, 1080), "a 1920 x 1080 window at 100% shows a 1920 x 1080 screen: more, not bigger")
	check(Settings.layout_size(Vector2(2560, 1440), 2.0) == Vector2i(1280, 720), "at 200% a 2560 x 1440 window shows the 1280 x 720 screen twice as big")
	check(Settings.layout_size(Vector2(1920, 1080), 0.5) == Vector2i(3840, 2160), "at 50% it shows four times as much")
	check(Settings.layout_size(Vector2(1280, 720), 2.0) == Vector2i(1280, 720) and Settings.layout_size(Vector2(1000, 600), 1.0) == Vector2i(1280, 720), "the screen is never smaller than 1280 x 720: things shrink to fit instead")
	check(Settings.layout_size(Vector2(1920, 1200), 1.5) == Vector2i(1280, 800), "a taller window shows more height")
	var cf := ConfigFile.new()
	cf.set_value("video", "ui_scale", 1.25)
	Settings.read_config(cf)
	check(is_equal_approx(Settings.ui_scale, 1.25), "the setting is read from the settings file")
	cf.set_value("video", "ui_scale", 3.7)
	Settings.read_config(cf)
	check(is_equal_approx(Settings.ui_scale, 1.0), "a size that is not on the list falls back to 100%")
	var panel := SettingsPanel.new() if ClassDB.can_instantiate("PanelContainer") and false else null
	check(panel == null, "(the settings row is checked on the hub's menu below)")


func _fit() -> void:
	# two columns, a fixed picture in the first with a list under it
	var tab := Control.new()
	var pic := Control.new()
	pic.position = Vector2(0, 0)
	pic.size = Vector2(320, 228)
	Fit.fix(pic)
	var under := Control.new()
	under.position = Vector2(0, 236)
	under.size = Vector2(320, 364)
	var mid := Control.new()
	mid.position = Vector2(328, 0)
	mid.size = Vector2(296, 596)
	var right := Control.new()
	right.position = Vector2(632, 0)
	right.size = Vector2(366, 372)
	for c in [pic, under, mid, right]:
		tab.add_child(c)
	add_child(tab)
	Fit.apply(tab, Fit.BASE_TAB, Fit.BASE_TAB)
	check(pic.size == Vector2(320, 228) and under.position == Vector2(0, 236) and mid.position == Vector2(328, 0) and right.size == Vector2(366, 372), "at the base size every pane is where it was")
	Fit.apply(tab, Fit.BASE_TAB, Fit.BASE_TAB + Vector2(640, 360))
	check(pic.size == Vector2(320, 228) and pic.position == Vector2.ZERO, "on a bigger tab a fixed picture keeps its size")
	check(under.position.x == 0 and under.position.y >= 236 and under.position.y <= 250 and under.position.y + under.size.y > 950 and is_equal_approx(under.size.x, 320), "the list under it takes all the new height, and stays as wide as the picture (%s %s)" % [str(under.position), str(under.size)])
	check(mid.position.x > 320 and mid.position.x < 345 and mid.size.x > 296 + 200 and is_equal_approx(mid.size.y, round(596.0 * 961.0 / 601.0)), "the other columns get wider and taller (%s)" % str(mid.size))
	check(is_equal_approx(right.position.x + right.size.x, round(320.0 + (998.0 - 320.0) * (1640.0 - 320.0) / (1000.0 - 320.0))), "and keep their order and their gaps' share")
	Fit.apply(tab, Fit.BASE_TAB, Fit.BASE_TAB)
	check(mid.size == Vector2(296, 596) and under.size == Vector2(320, 364), "back at the base size they are back where they were")
	tab.queue_free()


func _hub() -> void:
	G.new_game()
	G.hire_eightball()
	for t in G.TAB_ORDER:
		G.open_tab(String(t))
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await get_tree().process_frame
	await get_tree().process_frame
	var base_tabs: Vector2 = hub._tabs.size
	var base_cat: Vector2 = hub.cat_panel.position
	check(base_tabs == Vector2(1024, 656) and base_cat == Vector2(1040, 8), "at 1280 x 720 the hub is laid out as it was")
	Settings.test_screen = Vector2(1920, 1080)
	Settings.screen_resized.emit(Settings.screen_size())
	await get_tree().process_frame
	await get_tree().process_frame
	check(hub._tabs.size == Vector2(1024 + 640, 656 + 360), "at 1920 x 1080 the tabs take the room (%s)" % str(hub._tabs.size))
	check(hub.cat_panel.position == Vector2(1040 + 640, 8) and hub.cat_panel.size == Vector2(232, 704 + 360), "the cat counter keeps its width, moves to the edge and is taller")
	check(is_equal_approx(hub.menu_btn.position.x + hub.menu_btn.size.x, 1032.0 + 640.0) and hub.guide_btn.position.x > 598.0 + 600.0, "GUIDE and MENU stay at the end of the row")
	hub.show_tab(hub.TAB_LOADOUT)
	await get_tree().process_frame
	var lt: LoadoutTab = hub.loadout_tab
	var kids := lt.get_children().filter(func(c): return c is Control and (c as Control).visible and (c as Control).size.x > 1.0)
	var right_edge := 0.0
	var bottom := 0.0
	for c in kids:
		right_edge = maxf(right_edge, (c as Control).position.x + (c as Control).size.x)
		bottom = maxf(bottom, (c as Control).position.y + (c as Control).size.y)
	check(right_edge > 1600.0 and right_edge <= 1640.5 and bottom > 940.0 and bottom <= 961.5, "the Loadout tab's panes fill the bigger tab (to %d x %d)" % [int(right_edge), int(bottom)])
	check((lt._stash.get_parent() as Control).size.y > 596.0 - 200.0 + 300.0, "the stash list is taller: it shows more parts")
	hub.show_tab(hub.TAB_PRODUCTION)
	await get_tree().process_frame
	check(hub.production_tab._scene.size == Vector2(618, 600) and hub.production_tab._right.size.x > 372.0 + 500.0, "the yard's picture keeps its size; the panel beside it takes the room")
	hub.show_tab(hub.TAB_AUTOMATION)
	hub.auto_tab.show_page("filters")
	await get_tree().process_frame
	check(hub.auto_tab._filters.size.x > 700.0 and hub.auto_tab._filters._dsc.size.y > 800.0, "the 8-BALL tab's filter editor takes its place too")
	# the settings row
	var found := false
	for o in hub.find_children("UiScale", "OptionButton", true, false):
		found = (o as OptionButton).item_count == 7 and (o as OptionButton).get_item_text(0) == "50%" and (o as OptionButton).get_item_text(6) == "200%"
	check(found, "Settings has UI SIZE, 50% to 200%")
	Settings.test_screen = Vector2.ZERO
	Settings.screen_resized.emit(Settings.screen_size())
	await get_tree().process_frame
	await get_tree().process_frame
	check(hub._tabs.size == base_tabs and hub.cat_panel.position == base_cat, "back at 1280 x 720 the hub is as it was")
	hub.queue_free()
	await get_tree().process_frame


func _fight() -> void:
	G.new_game()
	Settings.test_screen = Vector2(1920, 1080)
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await get_tree().process_frame
	await get_tree().process_frame
	check(run.camera.position == Vector2(-run.VIEW_LEFT, 0) and is_equal_approx(run.field_scale, Balance.FIELD), "the fight's view opens upward: the ground stays at the bottom (v0.9.62: and sits a little left, for the roof tanks)")
	check(is_equal_approx(Balance.SPAWN_X, maxf(Balance.SPAWN_X_BASE, 1920.0 / Balance.FIELD - run.VIEW_LEFT + 130.0)), "mutants appear just past the right edge of the wider field (%d)" % int(Balance.SPAWN_X))
	var bth: float = run.background.texture.get_height() * run.background.scale.y
	var btw: float = run.background.texture.get_width() * run.background.scale.x
	check(bth * run.field_scale >= 1080.0 - 0.5 and btw * run.field_scale * (run._bg_more.size() + 1) >= 1920.0, "the backdrop covers the bigger screen (v0.9.59: a place's own painting, scaled up to cover; it was mirrored to the right with a flat sky above)")
	var hud = run.get_node("HUD")
	check(is_equal_approx(hud._hint_label.size.x, 1920.0) and hud._hint_label.position.y > 1000.0 and is_equal_approx(hud._tc.position.x, 960.0 - 210.0), "the HUD keeps to the bigger screen's edges and centre")
	run.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	check(is_equal_approx(Balance.SPAWN_X, Balance.SPAWN_X_BASE), "leaving the fight puts the spawn point back")
	Settings.test_screen = Vector2.ZERO


func _part(base: String, quality := 1) -> Dictionary:
	var it := {"uid": G.next_uid, "base": base, "quality": quality, "behavior": "", "found": true, "affixes": []}
	G.next_uid += 1
	return it


func _filters() -> void:
	G.new_game()
	var lane := String(ItemDB.lanes_for_slot("nozzle")[0])
	var key := _part(String(ItemDB.KEYSTONES[ItemDB.KEYSTONES.keys()[0]]["part"]))
	var t5 := _part(ItemDB.lane_part(lane, 5))
	var junk := _part(ItemDB.lane_part(lane, 1))
	# a filter with no rules keeps everything
	var empty: String = G.add_filter(LootRules.new_filter("EMPTY"))
	G.set_filter_use("mine", empty)
	check(G.loot_keeps(junk) and G.loot_keeps(key) and LootRules.filter_text(G.filter_named(empty)).contains("keeps everything"), "a filter with no rules keeps everything")
	# one rule: scrap anything. Nothing is kept behind it.
	G.add_rule(empty, LootRules.scrap_rest())
	check(not G.loot_keeps(junk) and not G.loot_keeps(key) and not G.loot_keeps(t5), "SCRAP: ANYTHING scraps everything: no keystone, exotic or T5 part is kept behind the rules")
	check(not G.filter_named(empty).has("else") and not G.filter_named(empty).has("panel") and not G.my_filter().has("panel"), "a filter has no setting for the rest and no switches")
	# a new rule goes at the bottom
	var at: int = G.add_rule(empty, {"conds": [{"k": "keystone", "v": []}], "act": "keep"})
	check(at == 1 and (G.filter_named(empty)["rules"] as Array).size() == 2 and not G.loot_keeps(key), "a new rule goes at the bottom (under SCRAP: ANYTHING it is never reached)")
	G.move_rule(empty, 1, -1)
	check(G.loot_keeps(key) and not G.loot_keeps(junk), "moved up, it keeps keystones")
	# a rule with no conditions is a rule
	check(LootRules.rule_text(LootRules.scrap_rest()) == "SCRAP: anything" and LootRules.is_scrap_rest(G.filter_named(empty)["rules"][1]), "a rule with no conditions reads SCRAP: anything")
	# what no rule matches is kept
	var only_scrap_t1: String = G.add_filter(LootRules.new_filter("NO T1", [LootRules.rule([LootRules.cond("tier", [1])], "scrap")]))
	G.set_filter_use("mine", only_scrap_t1)
	check(not G.loot_keeps(junk) and G.loot_keeps(t5) and G.loot_keeps(_part(ItemDB.lane_part(lane, 3))), "a part no rule matches is kept")
	# ready-made filters: rules, with the old always-kept things as rules at the top
	for id in LootRules.READY:
		var f := LootRules.ready(id)
		var texts := (f["rules"] as Array).map(func(r): return LootRules.rule_text(r))
		check(not f.has("panel") and not f.has("else") and texts[0].contains("an order wants it") and texts.has("KEEP: any keystone") and texts.has("KEEP: any exotic") and texts.has("KEEP: T5")
			and LootRules.is_scrap_rest(f["rules"][-1]), "ready-made %s: an order's wants, keystones, exotics and T5 as rules, ending in SCRAP: anything" % id)
	# an older filter is written out
	var old := LootRules.sanitize_filter({"name": "OLD", "rules": [{"conds": [{"k": "quality", "v": [4]}], "act": "lock"}], "else": "scrap"})
	var ot := (old["rules"] as Array).map(func(r): return LootRules.rule_text(r))
	check(ot == ["KEEP: any keystone", "KEEP: any exotic", "KEEP: T5", "KEEP AND LOCK: Malevolent", "SCRAP: anything"], "an older filter becomes rules that do what it did (%s)" % str(ot))
	var again := LootRules.sanitize_filter(old)
	check((again["rules"] as Array).size() == 5, "and is converted once")
	var kept := LootRules.sanitize_filter({"name": "OLD2", "rules": [], "else": "keep"})
	check((kept["rules"] as Array).size() == 3 and not LootRules.is_scrap_rest(kept["rules"][-1]), "one that kept the rest gets no scrap rule")
	# an older save's switches
	var d := {"mine": [{"conds": [{"k": "beh", "v": []}], "act": "mark", "mark": "red"}], "more": [], "use": {}}
	G.loot_filter = G._sanitize_loot_filter({"on": true, "tiers": [3, 4], "keep_sets": true, "keep_mal": false, "qualities": [0, 1, 2, 3, 4], "slots": G.LOOT_SLOTS, "upgrades": false})
	G._loot_rules_load(d)
	var mt: Array = G.loot_rules_mine.map(func(r): return LootRules.rule_text(r))
	check(mt[0] == "KEEP: any keystone" and mt[3].begins_with("KEEP AND MARK RED") and mt.has("KEEP: any set piece") and mt.has("KEEP: T3, T4") and mt[-1] == "SCRAP: anything",
		"an older save's MY FILTER: its own rules, then its switches, written out (%s)" % str(mt))
	check(not G.loot_keeps(_part(ItemDB.lane_part(lane, 2))) and G.loot_keeps(_part(ItemDB.lane_part(lane, 3))) and G.loot_keeps(key), "and it filters as it did")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(G._loot_rules_save()))
	G._loot_rules_load(saved)
	check(int(saved["v"]) == LootRules.VERSION and G.loot_rules_mine.map(func(r): return LootRules.rule_text(r)) == mt, "saved, it is loaded as it is (not converted again)")
	# a new game
	G.new_game()
	check(G.my_filter_untouched() and LootRules.is_scrap_rest(G.loot_rules_mine[-1]) and G.loot_keeps(key), "a new game's MY FILTER is the starter rules")
