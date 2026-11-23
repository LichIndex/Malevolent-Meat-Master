extends Node
## v0.6.4 checks (no display needed): the build's identity and the Rust Flats Molten lean.
##   godot --headless --path . res://tests/v064_test.tscn

const TEST_SAVE := "user://v064_test_save.json"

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
	var G := GameState
	G.save_path = TEST_SAVE
	G.new_game()
	_identity()
	_lean_data()
	_lean_rolls()
	_lean_keeps_the_dice()
	_lab_override()
	await _map_panel()
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _identity() -> void:
	# (later builds run these checks too: the build's own folder and file, the newest older save first)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check((dir.begins_with("MalevolentMeatMaster_v06") or dir.begins_with("MalevolentMeatMaster_v07") or dir.begins_with("MalevolentMeatMaster_v08") or dir.begins_with("MalevolentMeatMaster_v09")) and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.3", "v0.6.4", "v0.6.5", "v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


func _lean_data() -> void:
	var G := GameState
	# v0.9.24: Molten is gone (eight affixes), and with it the armor maps' lean; the lean itself stays a lab knob
	check(G.affix_lean("rust_flats").is_empty(), "Rust Flats salvage no longer leans (v0.9.24: Molten is retired)")
	var others := true
	for d in WorldDB.DEST_ORDER:
		if not G.affix_lean(d).is_empty():
			others = false
	check(others and G.affix_lean("nowhere").is_empty(), "no map leans (and an unknown map is no lean)")
	check(absf(G.growth("rust_flats", "health") - 1.12) < 1e-6 and absf(G.growth("rust_flats", "armor") - 1.29) < 1e-6
		and absf(G.growth("rust_flats", "shield") - 1.11) < 1e-6, "Rust Flats difficulty (health x1.12, armor x1.29, shields x1.11: v0.9.88 levelled the places)")
	check(not ItemDB.AFFIXES.has("molten") and ItemDB.AFFIXES.has("potent") and not ItemDB.AFFIXES["potent"].has("fuel"), "Molten is gone; Potent (where it went) works on every fuel")


func _molten_share(dest: String, set_pieces: bool) -> float:
	var G := GameState
	var parts := 0
	var hits := 0
	for i in 2500:
		var it: Dictionary = G.random_set_piece(dest, 20.0) if set_pieces else G.random_salvage(20.0, 0.0, dest)
		var affs: Array = it.get("affixes", [])
		if affs.is_empty():
			continue
		parts += 1
		for a in affs:
			if a["id"] == "potent":
				hits += 1
	return float(hits) / maxf(1.0, float(parts))


func _lean_rolls() -> void:
	var G := GameState
	G.new_game()
	G.upgrades["workbench"] = 6
	G.rng.seed = 6401
	var os := _molten_share("outskirts", false)
	var rf := _molten_share("rust_flats", false)
	check(os > 0.05 and os < 0.5, "Outskirts salvage carries Potent as often as any of the eight affixes (%.0f%% of parts)" % (100.0 * os))
	check(absf(rf - os) < 0.12, "and so does Rust Flats salvage, with no lean (%.0f%% of parts)" % (100.0 * rf))
	# elites drop salvage two levels up through the same call, with the map passed on (run.gd)
	var src := FileAccess.get_file_as_string("res://scripts/run/run.gd")
	check(src.contains("GameState.random_salvage(threat + 2.0, qb, dest_id)") and src.contains("GameState.random_salvage(threat, qb, dest_id)")
		and src.contains("GameState.random_set_piece(dest_id, threat, qb)"), "every drop in a run passes the map (so elite drops lean too)")
	# crafting doesn't care where you fight
	G.destination = "rust_flats"
	G.parked = "rust_flats"
	G.rng.seed = 6402
	var hits := 0
	var parts := 0
	for i in 2500:
		var it := G.roll_part("line_gusher_t3", 6.0)
		for a in it["affixes"]:
			if a["id"] == "potent":
				hits += 1
		parts += 1 if (it["affixes"] as Array).size() > 0 else 0
	check(float(hits) / parts < 0.2, "crafted parts don't lean, wherever the truck is (%.0f%%)" % (100.0 * hits / parts))


## A lean only changes which affix comes up, never how many rolls a drop takes, so the
## lab's paired hordes on other maps (and the rest of a Rust Flats run) stay in step.
func _lean_keeps_the_dice() -> void:
	var G := GameState
	var states := []
	for lean in [{}, {"potent": 3.0}, {"potent": 50.0}]:
		G.rng.seed = 777
		for i in 200:
			G.roll_part("nozzle_lance_t4", 8.0, 4, lean)
		states.append(G.rng.state)
	check(states[0] == states[1] and states[1] == states[2], "a lean doesn't change how many dice a drop rolls")
	G.rng.seed = 778
	var it := G.roll_part("nozzle_lance_t4", 30.0, 4, {"potent": 1000.0})
	var ids := []
	for a in it["affixes"]:
		ids.append(a["id"])
	check(ids.has("potent") and ids.count("potent") == 1, "a heavy lean still gives Molten once per part (%s)" % str(ids))


func _lab_override() -> void:
	var G := GameState
	Balance.DEST_AFFIX_LEAN = {"rust_flats": {}, "outskirts": {"greasy": 2.0}}
	check(G.affix_lean("rust_flats").is_empty() and G.affix_lean("outskirts") == {"greasy": 2.0}, "the lab can switch a lean off or try one elsewhere")
	Balance.apply_rules({"DEST_AFFIX_LEAN": {"rust_flats": {"potent": 5.0}}})
	check(G.affix_lean("rust_flats") == {"potent": 5.0}, "and through Balance.apply_rules (career rules files)")
	Balance.DEST_AFFIX_LEAN = {}


func _labels(n: Node, out: Array) -> void:
	if n is Label:
		out.append((n as Label).text.to_upper())
	elif n is Button:
		out.append((n as Button).text.to_upper())
	for c in n.get_children():
		_labels(c, out)


func _map_panel() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 5
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	for i in 3:
		await get_tree().process_frame
	hub.show_tab(hub.TAB_MAP)
	hub.map_tab._select("rust_flats")
	await get_tree().process_frame
	var t := []
	_labels(hub.map_tab, t)
	var joined := " | ".join(PackedStringArray(t))
	check(not joined.contains("SALVAGE LEANS"), "the Rust Flats panel no longer says its salvage leans")
	check(joined.contains("RUST BARONS TURF"), "and the map's blurb is there")
	hub.map_tab._select("outskirts")
	await get_tree().process_frame
	t = []
	_labels(hub.map_tab, t)
	check(not " | ".join(PackedStringArray(t)).contains("SALVAGE LEANS"), "the Outskirts panel has no lean line")
	hub.queue_free()
	await get_tree().process_frame
