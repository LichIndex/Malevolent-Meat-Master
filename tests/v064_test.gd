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
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.3", "v0.6.4", "v0.6.5", "v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


func _lean_data() -> void:
	var G := GameState
	check(G.affix_lean("rust_flats") == {"molten": 3.0}, "Rust Flats salvage leans Molten x3")
	var others := true
	for d in WorldDB.DEST_ORDER:
		# v0.8.0: the other armor places lean Molten like Rust Flats
		var armor := String(WorldDB.DESTINATIONS[d].get("theme", "")) == "armor"
		if d != "rust_flats" and (G.affix_lean(d).is_empty() == armor or (armor and G.affix_lean(d) != {"molten": 3.0})):
			others = false
	check(others and G.affix_lean("nowhere").is_empty(), "no other map leans (and an unknown map is no lean)")
	check(absf(G.growth("rust_flats", "health") - 1.12) < 1e-6 and absf(G.growth("rust_flats", "armor") - 1.28) < 1e-6
		and absf(G.growth("rust_flats", "shield") - 1.10) < 1e-6, "Rust Flats difficulty is unchanged (health x1.12, armor x1.28, shields x1.10)")
	check(ItemDB.AFFIXES.has("molten") and not ItemDB.AFFIXES["molten"].has("fuel"), "Molten, the affix the lean names, works on every fuel (v0.7.8)")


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
			if a["id"] == "molten":
				hits += 1
	return float(hits) / maxf(1.0, float(parts))


func _lean_rolls() -> void:
	var G := GameState
	G.new_game()
	G.upgrades["workbench"] = 6
	G.rng.seed = 6401
	var os := _molten_share("outskirts", false)
	var rf := _molten_share("rust_flats", false)
	check(os > 0.05 and os < 0.2, "Outskirts salvage carries Molten as often as any affix (%.0f%% of parts)" % (100.0 * os))
	check(rf > 2.0 * os and rf < 0.45, "Rust Flats salvage carries it about 2.5x as often (%.0f%% of parts)" % (100.0 * rf))
	var sos := _molten_share("outskirts", true)
	var srf := _molten_share("rust_flats", true)
	check(srf > 1.8 * sos, "and so do set pieces found there (%.0f%% vs %.0f%%)" % [100.0 * srf, 100.0 * sos])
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
			if a["id"] == "molten":
				hits += 1
		parts += 1 if (it["affixes"] as Array).size() > 0 else 0
	check(float(hits) / parts < 0.2, "crafted parts don't lean, wherever the truck is (%.0f%%)" % (100.0 * hits / parts))


## A lean only changes which affix comes up, never how many rolls a drop takes, so the
## lab's paired hordes on other maps (and the rest of a Rust Flats run) stay in step.
func _lean_keeps_the_dice() -> void:
	var G := GameState
	var states := []
	for lean in [{}, {"molten": 3.0}, {"molten": 50.0}]:
		G.rng.seed = 777
		for i in 200:
			G.roll_part("nozzle_lance_t4", 8.0, 4, lean)
		states.append(G.rng.state)
	check(states[0] == states[1] and states[1] == states[2], "a lean doesn't change how many dice a drop rolls")
	G.rng.seed = 778
	var it := G.roll_part("nozzle_lance_t4", 30.0, 4, {"molten": 1000.0})
	var ids := []
	for a in it["affixes"]:
		ids.append(a["id"])
	check(ids.has("molten") and ids.count("molten") == 1, "a heavy lean still gives Molten once per part (%s)" % str(ids))


func _lab_override() -> void:
	var G := GameState
	Balance.DEST_AFFIX_LEAN = {"rust_flats": {}, "outskirts": {"greasy": 2.0}}
	check(G.affix_lean("rust_flats").is_empty() and G.affix_lean("outskirts") == {"greasy": 2.0}, "the lab can switch a lean off or try one elsewhere")
	Balance.apply_rules({"DEST_AFFIX_LEAN": {"rust_flats": {"molten": 5.0}}})
	check(G.affix_lean("rust_flats") == {"molten": 5.0}, "and through Balance.apply_rules (career rules files)")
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
	check(joined.contains("SALVAGE LEANS") and joined.contains("MOLTEN X3"), "the Rust Flats panel says its salvage leans Molten x3")
	check(joined.contains("MOLTEN") and joined.contains("RUST BARONS TURF"), "and the map's blurb mentions it")
	hub.map_tab._select("outskirts")
	await get_tree().process_frame
	t = []
	_labels(hub.map_tab, t)
	check(not " | ".join(PackedStringArray(t)).contains("SALVAGE LEANS"), "the Outskirts panel has no lean line")
	hub.queue_free()
	await get_tree().process_frame
