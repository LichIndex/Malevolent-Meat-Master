extends Node
## v0.9.15 checks: the build's identity; the chef works a top-level faction's contract while the kit
## you wear is short of Flux for its next temper; a panel's rebuild waits while a tooltip shows (the
## High-Five Machine used to take tooltips with it); custom orders have no HOME MAP pick (a build's
## home is its set's map, or where you fight); the guide.
##   godot --headless --path . res://tests/v0915_test.tscn

const TEST_SAVE := "user://v0915_test_save.json"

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
	_flux_rule()
	await _tooltips()
	await _custom_home()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.15 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.14")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0914_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.14 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _flux_rule() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	G.stats["best_threat"] = 20
	G.hire_chef()
	G.set_chef_contracts(true)
	G.rep["hagglers"] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1]) + 1.0
	check(G.chef_flux_want() == 0 and not G.chef_flux_short(), "with no part to temper, no Flux is wanted")
	check(not G._chef_offers().map(func(fo): return fo[0]).has("hagglers"), "so a top-level faction's contract is left to you")
	# v0.9.24: tempering takes no Flux any more, so the chef's Flux rule never fires
	var it := G.make_item(ItemDB.lane_part("gusher", 4), 4, [], "")
	G.stash.append(it)
	G.equip(int(it["uid"]))
	it["temper"] = 5
	G.flux = 0
	check(G.chef_flux_want() == 0 and not G.chef_flux_short(), "a worn part at +5 wants no Flux for its next temper (v0.9.24)")
	check(not G._chef_offers().map(func(fo): return fo[0]).has("hagglers"), "so the chef leaves the top-level faction's contract to you")
	it["temper"] = Balance.TEMPER_MAX
	check(G.chef_flux_want() == 0, "a fully tempered part wants nothing")


func _tooltips() -> void:
	var G := GameState
	G.new_game()
	var kit := PanelKit.new()
	add_child(kit)
	var built := [0]
	var cb := func(): built[0] += 1
	kit.request_rebuild(cb)
	await _frames(2)
	check(built[0] == 1, "a panel rebuilds when asked")
	# a tooltip is showing: the viewport's tooltip is a PopupPanel with the TooltipPanel variation
	var tip := PopupPanel.new()
	tip.theme_type_variation = "TooltipPanel"
	get_tree().root.add_child(tip)
	tip.popup(Rect2i(10, 10, 80, 30))
	await _frames(2)
	check(PanelKit.is_tooltip(tip) and PanelKit.popup_open(kit), "a tooltip counts as an open popup")
	kit.request_rebuild(cb)
	await _frames(3)
	check(built[0] == 1, "so a rebuild waits while it shows (the High-Five Machine's tick, the kitchen's numbers)")
	tip.hide()
	await get_tree().create_timer(0.5).timeout
	await _frames(2)
	check(built[0] == 2, "and lands once it's gone")
	tip.queue_free()
	kit.queue_free()
	await _frames(2)


func _custom_home() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000000
	G.destination = "rust_flats"
	var id := G.new_custom_ad()
	var ad := G.custom_ad(id)
	check(String(ad.get("set", "")) == "" and String(ad["dest"]) == "rust_flats", "a custom build with no set has its home where you fight (%s)" % ad["dest"])
	var sid := ""
	for s in SetDB.SETS:
		if String(SetDB.SETS[s].get("dest", "")) == "glow_crater":
			sid = s
			break
	check(G.set_custom_field(id, "set", sid) and String(G.custom_ad(id)["dest"]) == "glow_crater", "pick a set and its home is the set's map (%s: %s)" % [sid, G.custom_ad(id)["dest"]])
	check(G.set_custom_field(id, "set", "") and String(G.custom_ad(id)["dest"]) == "glow_crater", "take the set away and it keeps that home (no jumping maps)")
	var hub: Node = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_SHOWROOM)
	await _frames(2)
	hub.showroom_tab.show_ad(id)
	await _frames(3)
	var tab = hub.showroom_tab
	check(tab.find_child("CustomSet", true, false) != null and tab.find_child("CustomDest", true, false) == null, "the editor has no HOME MAP pick")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(not md.contains("needs more Flux for its next temper"), "the guide's chef Flux rule is gone (v0.9.24: tempering takes no Flux)")
	check(md.contains("its home map is its set's"), "and the custom build's home")
