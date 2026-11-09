extends Node
## v0.9.29 checks (the cats and the reset): the build's identity; the counter shows the next three coats
## coming and they arrive in that order, a lure re-rolls them (F2); the High-Five Machine has no off
## switch, its stops are its setting (F2); the first New Truck is offered from best threat 15 with a
## smaller purse, full pay from 20, later trucks from 20 (F3); the guide.
##   godot --headless --path . res://tests/v0929_test.tscn

const TEST_SAVE := "user://v0929_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_coming()
	_machine()
	_first_truck()
	await _counter_ui()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.29 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir == "MalevolentMeatMaster_v0929" and GameState.SAVE_PATH == "user://meatmaster_v0929_save.json", "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.28")]
	check(str(GameState.OLD_SAVES[0][0]) == "v0.9.28" and str(e[2]) == "meatmaster_v0928_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.28 save is offered, slot by slot")
	check(Wiki._version() == "v0.9.29", "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with("v0.9.29"), "the main menu says this build")
	mm.free()


func _coming() -> void:
	var G := GameState
	G.new_game()
	check(G.cat_coming.size() == Balance.CAT_COMING and G.cat_coming.all(func(c): return WorldDB.CATS.has(c)), "a new game has %d coats coming" % Balance.CAT_COMING)
	var coming: Array = G.cat_coming.duplicate()
	G.cat_queue = []
	G.cat_acc = 0.0
	G._tick_systems(G.cat_interval() * 3.0 + 0.01, G.now())
	check(G.cat_queue.size() == 3 and G.cat_queue == coming, "three cats arrive in the order they were coming (%s)" % str(G.cat_queue))
	check(G.cat_coming.size() == Balance.CAT_COMING, "and three more are coming")
	check(G.next_coat() == String(G.cat_coming[0]), "next_coat is the first of them")
	# a lure re-rolls them
	G.cash = 100000
	G.rng.seed = 7
	var before: Array = G.cat_coming.duplicate()
	var changed := false
	for i in 6:
		G.buy_lure("lure_long")
		if G.cat_coming != before:
			changed = true
			break
	check(changed and G.cat_coming.size() == Balance.CAT_COMING, "switching a lure re-rolls who's coming")
	G.active_lure = "lure_long"
	var long := 0
	G.rng.seed = 11
	for i in 60:
		G._reroll_coming()
		for c in G.cat_coming:
			if String(WorldDB.CATS[c]["group"]) == "long":
				long += 1
	check(long > 60 * Balance.CAT_COMING * 0.3, "under a lure the coming coats lean its way (%d of %d long-haired)" % [long, 60 * Balance.CAT_COMING])
	G.save_game()
	var keep: Array = G.cat_coming.duplicate()
	G._reset_state()
	G.load_game()
	check(G.cat_coming == keep, "who's coming is saved")
	var path := G.save_path
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	d.erase("cat_coming")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(G.cat_coming.size() == Balance.CAT_COMING, "an older save without it gets three rolled")


func _machine() -> void:
	var G := GameState
	G.new_game()
	G.upgrades["five_machine"] = 1
	check(G.five_machine_running() and G.five_on, "the machine runs once built")
	G.set_five_machine(false)
	check(G.five_machine_running() and G.five_on, "and has no off switch")
	G.save_game()
	var path := G.save_path
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	d["five_on"] = false
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(G.five_on and G.five_machine_running(), "an old save that had it switched off loads it on")
	G.set_five_keep("tuxedo", true)
	G.cat_queue = ["tuxedo", "long"]
	G.five_acc = 0.0
	G._tick_systems(G.cat_interval() * 4.0, G.now())
	check(G.cat_queue.size() >= 1 and String(G.cat_queue[0]) == "tuxedo", "its stops still hold it (the Tuxedo waits at the front)")


func _first_truck() -> void:
	var G := GameState
	G.new_game()
	check(G.first_truck() and G.new_truck_threat() == PrestigeDB.FIRST_UNLOCK_THREAT and PrestigeDB.FIRST_UNLOCK_THREAT == 15, "a first truck is offered from 15")
	G.stats["best_threat"] = 14
	G.best_threat_at["outskirts"] = 14
	check(not G.can_new_truck() and not bool(G.berries_now()["unlocked"]), "not at 14")
	G.stats["best_threat"] = 15
	G.best_threat_at["outskirts"] = 15
	G.best_threat_at["rust_flats"] = 14
	var pay := G.berries_now()
	check(G.can_new_truck() and bool(pay["unlocked"]) and bool(pay["early"]) and int(pay["best"]) == 5 and int(pay["others"]) == 0 and int(pay["total"]) == 5, "at 15: offered, the early purse pays 5 (1 per 2 levels past 5; the other maps nothing)")
	G.stats["best_threat"] = 19
	G.best_threat_at["outskirts"] = 19
	G.best_threat_at["rust_flats"] = 16
	pay = G.berries_now()
	check(bool(pay["early"]) and int(pay["total"]) == 7, "at 19: 7")
	G.stats["best_threat"] = 20
	G.best_threat_at["outskirts"] = 20
	pay = G.berries_now()
	check(not bool(pay["early"]) and int(pay["best"]) == 10 and int(pay["others"]) == 3 and int(pay["total"]) == 13, "at 20 the first truck pays the full price (10 + 3)")
	# the banked run announces the offer once, when 15 is crossed
	G.new_game()
	G.stats["best_threat"] = 14
	var notes := []
	var cb := func(t, _c): notes.append(String(t))
	G.notify.connect(cb)
	G.bank_run({"extracted": true, "kills": 1, "rep_weight": 1.0, "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "threat": 15, "dest": "outskirts"})
	check(notes.any(func(n): return String(n).begins_with("A NEW TRUCK is offered")), "crossing 15 announces the offer")
	notes.clear()
	G.bank_run({"extracted": true, "kills": 1, "rep_weight": 1.0, "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "threat": 16, "dest": "outskirts"})
	check(not notes.any(func(n): return String(n).begins_with("A NEW TRUCK is offered")), "once")
	G.notify.disconnect(cb)
	# sell it early; the second truck needs 20
	G.stats["best_threat"] = 16
	G.best_threat_at["outskirts"] = 16
	var expect := int(G.berries_now()["total"])
	check(G.new_truck() and G.berries() == expect and G.spicy_level() == 1 and G.legacy["trucks"].size() == 1, "the first truck sells at 16 for %d Berries" % expect)
	check(not G.first_truck() and G.new_truck_threat() == PrestigeDB.UNLOCK_THREAT and not G.can_new_truck(), "the next truck is offered from 20")
	G.stats["best_threat"] = 20
	G.best_threat_at["outskirts"] = 20
	check(G.can_new_truck() and not bool(G.berries_now()["early"]) and int(G.berries_now()["total"]) == 10, "at 20: offered, the full price")


func _counter_ui() -> void:
	var G := GameState
	G.new_game()
	G.cat_coming = ["long", "tuxedo", "short"]
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(2)
	var cp: Node = hub.find_child("Coming", true, false)
	check(cp != null and cp.get_child_count() >= 1 + 3, "the counter has a COMING row with three coats")
	var txt := _all_text(hub.cat_panel if "cat_panel" in hub else hub)
	check(txt.contains("WORTH THE WAIT"), "a rare coat coming says WORTH THE WAIT")
	check(not txt.contains("MACHINE: ON") and not txt.contains("SWITCH OFF"), "no machine switch")
	hub.queue_free()
	await _frames(1)


func _all_text(n: Node) -> String:
	var out := ""
	if n is Label:
		out += (n as Label).text.to_upper() + "\n"
	elif n is RichTextLabel:
		out += (n as RichTextLabel).text.to_upper() + "\n"
	elif n is Button:
		out += (n as Button).text.to_upper() + "\n"
	for c in n.get_children():
		out += _all_text(c)
	return out


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("Coming next") and md.contains("WORTH THE WAIT"), "the guide has the coming coats")
	check(md.contains("The first truck comes early") and md.contains("no off switch"), "and the early truck and the machine")
