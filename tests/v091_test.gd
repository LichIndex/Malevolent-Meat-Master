extends Node
## v0.9.1 checks: the build's identity; the layout fixes: in the Smokehouse the FPS counter sits
## clear of the tabs and the buttons beside them (it was on the tabs); the guide fits the screen with
## any number of pages (its page list scrolls, so an article's end isn't below the screen); in a run
## the Shoggoth button sits under the top-left panel, clear of the MEAT truck, the pig and the top
## panels, with 1 tank or 4.
##   godot --headless --path . res://tests/v091_test.tscn

const TEST_SAVE := "user://v091_test_save.json"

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
	var keep_fps := Settings.show_fps
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	await _hub_fps()
	await _guide()
	await _run(1)
	await _run(4)
	GameState.autosave = false
	Settings.show_fps = keep_fps
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.1 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.0")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v090_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.0 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


## The text's own rect: right-aligned, so from the label's right edge back by the text's width.
func _fps_rect() -> Rect2:
	var l: Label = Settings._fps_label
	var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
	var x := l.position.x + l.size.x - w if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT else l.position.x
	return Rect2(x, l.position.y, w, l.size.y)


func _hub_fps() -> void:
	Settings.show_fps = true
	await _frames(1)                     # (the root is busy while the test's _ready runs)
	var hub = load("res://scenes/hub.tscn").instantiate()
	get_tree().root.add_child(hub)
	var was = get_tree().current_scene
	get_tree().current_scene = hub
	await _frames(4)
	Settings._update_fps()
	var fr := _fps_rect()
	var tb: TabBar = hub._tabs.get_tab_bar()
	var bar := Rect2(hub._tabs.position + tb.position, tb.size)
	check(not fr.intersects(bar), "the FPS counter is off the tabs (%s vs %s)" % [str(fr), str(bar)])
	var clear := true
	for nm in ["GuideButton", "LootFilterButton", "StatusButton", "MenuButton"]:
		var b := hub.find_child(nm, false, false) as Control
		if b and fr.intersects(b.get_global_rect()):
			clear = false
	check(clear and not fr.intersects(hub.cat_panel.get_global_rect()), "and off the buttons beside them and the cat counter")
	check(fr.position.y >= 690.0 and fr.end.y <= 724.0 and fr.end.x <= 1032.0, "along the bottom edge, under the middle panel (%s)" % str(fr))
	get_tree().current_scene = was
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	hub.open_guide()
	var g: GuidePanel = hub.game_menu.guide
	for p in Wiki.pages():
		g.show_page(String(p["id"]))
	await _frames(4)
	var panel := g.get_child(1) as Control
	check(Wiki.pages().size() * 44 > 600, "(more pages than fit in a column: %d)" % Wiki.pages().size())
	check(panel.get_global_rect().end.y <= 720.0, "the guide fits the screen (its bottom at %.0f)" % panel.get_global_rect().end.y)
	var page := g.find_child("Page", true, false) as Control
	check(page.get_global_rect().end.y <= 712.0 and page.size.y > 400.0, "and so does the article, all of it on screen to scroll through (%.0f-%.0f)" % [page.get_global_rect().position.y, page.get_global_rect().end.y])
	var sc := g.find_child("PageScroll", true, false) as ScrollContainer
	check(sc != null and sc.get_global_rect().end.y <= 712.0, "the page list scrolls")
	var last := String(Wiki.pages()[-1]["id"])
	g.show_page(last)
	await _frames(4)
	var lb := g.find_child("page_" + last, true, false) as Control
	check(lb != null and lb.get_global_rect().end.y <= sc.get_global_rect().end.y + 1.0 and lb.get_global_rect().position.y >= sc.get_global_rect().position.y - 1.0,
		"and scrolls to the page you open, even the last")
	hub.queue_free()
	await _frames(2)


func _run(tanks: int) -> void:
	var G := GameState
	G.new_game()
	G.remote_on = true
	if tanks > 1:
		var bp: Dictionary = SetDB.SETS["bandolier"]
		for i in 4:
			var it := G.make_item(bp["pieces"][i], 4, [])
			G.stash.append(it)
			G.equip(it["uid"])
		var rk := G.make_item("chassis_rack_t4", 4, [])
		G.stash.append(rk)
		G.equip(rk["uid"])
		var fuels := ["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm"]
		for i in G.tanks.size():
			var fid: String = fuels[i % 4]
			if not G.fuel_built(fid):
				if not G.still_blueprints.has(fid):
					G.still_blueprints.append(fid)
				for p in G.plots:
					if p["fuel"] == "":
						p["open"] = true
						p["fuel"] = fid
						p["level"] = 1
						break
			G.set_tank_fuel(i, fid)
	G.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(20)
	var row := run.hud.find_child("RemoteRow", true, false) as Control
	var btn := run.hud.find_child("RemoteButton", true, false) as Control
	var tl: Control = run.hud._tl
	check(btn != null and btn.visible and (run.lo["tanks"].size() == 1) == (tanks == 1), "a run with %d tank(s) shows the Shoggoth button" % run.lo["tanks"].size())
	var br := btn.get_global_rect()
	check(br.position.y >= tl.get_global_rect().end.y and br.position.y - tl.get_global_rect().end.y < 16.0 and absf(br.position.x - tl.get_global_rect().position.x) < 1.0,
		"it sits just under the top-left panel (%s under %s)" % [str(br), str(tl.get_global_rect())])
	var d := Art.def("meat_truck")
	var truck := Rect2(Balance.PLAYER_POS - Vector2(d["origin"]), Vector2(d["size"]))
	var pig := Rect2(Balance.PLAYER_POS - Vector2(60, 150), Vector2(160, 150))
	check(not br.intersects(truck) and not br.intersects(pig), "clear of the MEAT truck and the pig")
	var lab := run.hud.find_child("RemoteLabel", true, false) as Control
	var ok := true
	for c in run.hud._root.get_children():
		if c is PanelContainer and c != tl and c.visible and (br.intersects(c.get_global_rect()) or lab.get_global_rect().intersects(c.get_global_rect())):
			ok = false
	check(ok, "and of the other panels")
	run.queue_free()
	await _frames(3)
