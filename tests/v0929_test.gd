extends Node
## v0.9.29 checks (the cats and the reset): the build's identity; the counter shows the next three coats
## coming and they arrive in that order, a lure re-rolls them (F2); the High-Five Machine has no off
## switch, its stops are its setting (F2); the first New Truck is offered from best threat 15 with a
## smaller purse, full pay from 20, later trucks from 20 (F3); cats wear no parts: Crew Training, coats and
## traits make a cat, orders are yours, an old save's cat kits go back to the stash (F1); the guide.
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
	_bare_cats()
	_cat_save()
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
	check(dir in ["MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.28")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0928_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.28 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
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
	G.cats_met["long"] = 1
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
	G.cat_shelf.assign(["long", "long", "long"])      # (v0.9.50: it stops only with its shelf full)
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


func _bare_cats() -> void:
	var G := GameState
	G.new_game()
	check(WorldDB.UPGRADES.has("crew") and String(WorldDB.UPGRADES["crew"]["where"]) == "cats" and int(WorldDB.UPGRADES["crew"]["max"]) == 10 and WorldDB.UPGRADES.size() == 12, "Crew Training at the cat counter, 10 levels; twelve buildings")
	check(WorldDB.CREW_TRAITS.size() == 8 and WorldDB.TRAIT_ORDER.size() == 8 and WorldDB.TRAIT_ORDER.all(func(t): return WorldDB.CREW_TRAITS.has(t)), "eight traits")
	G.cash = 100000
	G.cat_queue = ["short", "long", "tuxedo"]
	var e := G.hire_cat()
	check(not e.is_empty() and WorldDB.CREW_TRAITS.has(String(e.get("trait", ""))) and (e["equipped"] as Dictionary).is_empty() and (e["tanks"] as Array).is_empty(), "a hired cat rolls a trait and wears nothing (%s)" % String(e.get("trait", "")))
	e["trait"] = "brave"
	var brave := float(WorldDB.CREW_TRAITS["brave"]["hold"])          # (v0.9.88: 3, it was 2)
	check(is_equal_approx(G.crew_hold(e, "outskirts"), Balance.CREW_HOLD_BASE + brave), "a Brave cat with no training holds %d + %d" % [int(Balance.CREW_HOLD_BASE), int(brave)])
	G.upgrades["crew"] = 10
	check(is_equal_approx(G.crew_hold(e, "outskirts"), Balance.CREW_HOLD_BASE + 10.0 * Balance.CREW_HOLD_PER_LEVEL + brave), "training 10: +%d" % int(10.0 * Balance.CREW_HOLD_PER_LEVEL))
	e["trait"] = "plated"
	check(is_equal_approx(G.crew_hold(e, "rust_flats") - G.crew_hold(e, "outskirts"), 3.0), "a Plated cat holds 3 more on the Armor maps")
	e["trait"] = "glutton"
	check(is_equal_approx(G.crew_hold(e, "outskirts"), Balance.CREW_HOLD_BASE + 10.0 * Balance.CREW_HOLD_PER_LEVEL - 1.0), "a Glutton holds 1 less")
	var k_plain := G.crew_trip_kills(20.0, 18.0, 15)
	check(G.crew_trip_kills(20.0, 18.0, 15, "sprinter") == int(round(k_plain * 1.5)) and G.crew_trip_kills(20.0, 18.0, 480, "sprinter") == G.crew_trip_kills(20.0, 18.0, 480), "a Sprinter gets half again the kills on a 15-minute trip, none extra on an 8-hour one")
	check(G.crew_trip_kills(20.0, 18.0, 480, "nightcat") > G.crew_trip_kills(20.0, 18.0, 480) and G.crew_trip_kills(20.0, 18.0, 15, "nightcat") == k_plain, "a Nightcat the long trips")
	var ex0 := G.crew_expect("short", "outskirts", 18, 500)
	var exg := G.crew_expect("short", "outskirts", 18, 500, "glutton")
	var exs := G.crew_expect("short", "outskirts", 18, 500, "scrounger")
	# v0.9.88: a Scrounger brings more named materials (it was salvage crates; no part drops now)
	var nr0: Dictionary = G.crew_named_rates("short", 18, 4.0)
	var nrs: Dictionary = G.crew_named_rates("short", 18, 4.0, "scrounger")
	check(int(exg["cuts"]) > int(ex0["cuts"]) and int(exs["cuts"]) == int(ex0["cuts"]) and float(nrs["place"]) > float(nr0["place"]) and float(nrs["mutant"]) > float(nr0["mutant"]), "a Glutton expects more meat, a Scrounger more materials")
	var rr := RandomNumberGenerator.new()
	rr.seed = 5
	var h0 := G.crew_haul("short", "outskirts", 18, 2000, rr, "", 8.0)
	rr.seed = 5
	var hs := G.crew_haul("short", "outskirts", 18, 2000, rr, "scrounger", 8.0)
	var n0h := 0
	var nsh := 0
	for k in h0["named"]:
		n0h += int(h0["named"][k])
	for k in hs["named"]:
		nsh += int(hs["named"][k])
	check(nsh > n0h and not hs.has("salvage"), "and a Scrounger's haul has more materials (%d to %d), and no parts" % [nsh, n0h])
	# no kits
	var it := G.make_item("line_gusher_t3", 2, [])
	G.stash.append(it)
	check(not G.crew_assign(int(e["id"]), int(it["uid"])) and G.crew_of(int(it["uid"])).is_empty() and (e["equipped"] as Dictionary).is_empty(), "a part can't be put on a cat")
	check(G.order_recipients() == [0] and not G.crew_can("gear"), "orders are yours alone; a cat's list takes no builds")
	var ad_id := String(BuildAds.ids()[0])
	check(G.order_ad(ad_id, int(e["id"])) and G.orders().any(func(o): return String(o["ad"]) == ad_id and int(o["for"]) == 0), "an order placed for a cat is yours")
	# the planner's numbers
	G.cash = 100000
	check(G.buy_upgrade("crew") == false and int(G.upgrades["crew"]) == 10, "training tops at 10")
	G.upgrades["crew"] = 0
	G.mats["bits"] = 500.0
	G.mats["scrap"] = 500.0
	check(G.buy_upgrade("crew") and int(G.upgrades["crew"]) == 1, "and is bought like any building")
	var labels: Array = []
	G.hire_overseer()
	for o in G.overseer_options():
		labels.append(String(o["label"]))
	check(labels.any(func(l): return String(l).begins_with("Crew Training level")), "the Overseer buys it (the cat counter group)")
	G.crew.clear()
	check(not G.overseer_options().map(func(o): return String(o["label"])).any(func(l): return String(l).begins_with("Crew Training level")), "but not before there's a cat to train (v0.9.31)")


func _cat_save() -> void:
	var G := GameState
	G.new_game()
	G.cash = 100000
	G.cat_queue = ["short"]
	var e := G.hire_cat()
	var it := G.make_item("line_gusher_t3", 2, [])
	G.stash.append(it)
	var n := G.stash.size()
	G.save_game()
	var path := G.save_path
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	d["crew"][0]["equipped"] = {"line": it["uid"]}
	d["crew"][0]["tanks"] = [{"fuel": "fuel_lard"}]
	d["crew"][0].erase("trait")
	d["eightball"] = {"on": true, "since": 0.0, "runs": 0, "orders": [], "cat_goals": {str(int(e["id"])): [{"ad": String(BuildAds.ids()[0]), "for": int(e["id"])}]}}
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	var c: Dictionary = G.crew[0]
	check((c["equipped"] as Dictionary).is_empty() and (c["tanks"] as Array).is_empty() and WorldDB.CREW_TRAITS.has(String(c.get("trait", ""))), "an old save's cat loads bare, with a trait")
	check(G.stash.size() == n and G.find_item(int(it["uid"])).size() > 0 and G.crew_of(int(it["uid"])).is_empty(), "its part is in the stash, nobody's")
	check(G.load_notes.any(func(x): return String(x).begins_with("Cats wear no parts now")), "the load says so")
	var gear := G.orders().filter(func(o): return G.goal_kind(o) == "gear")
	check(gear.size() == 1 and int(gear[0]["for"]) == 0 and G.cat_goals(int(e["id"])).is_empty(), "its build order became yours (%d orders)" % gear.size())
	check(G.load_notes.any(func(x): return String(x).contains("build order")), "and the load says that too")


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
	check(txt.contains("RARE!"), "a rare coat coming says RARE!")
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
	check(md.contains("Coming next") and md.contains("RARE!"), "the guide has the coming coats")
	check(md.contains("The first truck comes early") and md.contains("no off switch"), "and the early truck and the machine")
	check(md.contains("Cats wear no parts") and md.contains("**Nightcat**") and md.contains("Crew Training"), "and bare cats with traits")
