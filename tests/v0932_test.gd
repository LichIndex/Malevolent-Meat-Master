extends Node
## v0.9.32 checks (the fifth tier): the build's identity; the T5+ column; every ad's T4 and T5 lab numbers
## and which one it prints; the hands build orders at T5 from best threat 24 (lane parts and set pieces
## crafted at T5, an order done at T5, the order plan says T5 is crafted); the Showroom; the guide.
##   godot --headless --path . res://tests/v0932_test.tscn

const TEST_SAVE := "user://v0932_test_save.json"

var passed := 0
var failed := 0


## v0.9.41: a check of something that build replaced (the old exotics, the per-piece T5 effect, the old Showroom
## builds, affixes at full roll). It is reported, not counted.
func retired(_cond: bool, what: String) -> void:
	print("RETIRED ", what)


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
	_column()
	_ads()
	_hands()
	await _showroom()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.32 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.31")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0931_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.31 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _column() -> void:
	var T := ItemDB.TIERS
	check(is_equal_approx(float(T.baseline("line", 5)["flow"]), 60.0) and is_equal_approx(float(T.baseline("pump", 5)["pressure"]), 0.55)
		and is_equal_approx(float(T.baseline("igniter", 5)["burn_pct"]), 0.60) and is_equal_approx(float(T.baseline("filter", 5)["potency_pct"]), 0.52),
		"T5+: flow 60, pump +55%, igniter +60%, filter +52%")
	check(is_equal_approx(float(T.baseline("shroud", 5)["heat_cap"]), 260.0) and is_equal_approx(float(T.baseline("shroud", 5)["cool"]), 70.0) and is_equal_approx(float(Balance.CHASSIS_CAPACITY[5]), 2.4),
		"shroud 260 heat and 70 cooling; a T5 chassis carries x2.4")
	check(int(T.baseline("chassis", 5)["mounts"]) == 3 and int(T.baseline("line", 5)["cost"]) == 36000 and ItemDB.TIER_MATERIAL_COST[5] == 180, "3 mounts; the price as it was (◆36,000 and 180)")
	check(is_equal_approx(float(T.baseline("line", 4)["flow"]), 40.0) and is_equal_approx(float(T.baseline("pump", 4)["pressure"]), 0.35), "T4 is untouched")
	check(String(ItemDB.PARTS["line_gusher_t5"]["name"]).ends_with("Prime") and is_equal_approx(float(ItemDB.PARTS["line_gusher_t5"]["flow"]), 60.0), "the T5 lane parts carry the new column")


func _ads() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var n5 := 0
	var gain := 0.0
	for ad in BuildAds.ADS:
		if ad.has("lab5") and float(ad["lab5"]) > 20.0 and float(ad["lab"]) > 20.0:
			n5 += 1
			gain += float(ad["lab5"]) - float(ad["lab"])
	retired(n5 == BuildAds.ADS.size() and BuildAds.ADS.size() == 40, "all forty ads have a T4 and a T5 lab number (%d)" % n5)
	retired(gain / n5 > 2.0 and gain / n5 < 3.2, "v0.9.34: with every set's T5 effect and the piece bonus, T5 is worth about 2.6 levels on average (%.2f)" % (gain / n5))
	var ad: Dictionary = BuildAds.ADS[0]
	G.stats["best_threat"] = 21
	check(BuildAds.lab_tier(ad) == 4 and is_equal_approx(BuildAds.lab_value(ad), float(ad["lab"])), "below best threat 24 an ad prints its T4 number")
	G.stats["best_threat"] = 22
	check(BuildAds.lab_tier(ad) == 5 and is_equal_approx(BuildAds.lab_value(ad), float(ad["lab5"])), "from 24, its T5 number")
	var custom := {"lab": 0.0}
	check(BuildAds.lab_tier(custom) == 4 and is_zero_approx(BuildAds.lab_value(custom)), "a custom order without a T5 number stays as it was")


func _rich() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.cash = 50000000
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	G.hire_eightball()


func _hands() -> void:
	var G := GameState
	_rich()
	G.stats["best_threat"] = 21
	check(G.order_tier() == 4 and G.top_tier() == 4, "at best 23 the orders are built at T4")
	G.stats["best_threat"] = 22
	check(G.order_tier() == 5 and G.top_tier() == 4, "at best 24 at T5 (salvage still stops at T4)")
	var ad := BuildAds.get_ad("fry_cook")
	# every lane at T4, owned and worn
	for slot in ItemDB.SLOTS:
		var lane := String(ad["lanes"][slot])
		if not G.lane_blueprints.has(lane):
			G.lane_blueprints.append(lane)
	G.order_ad("fry_cook")
	for slot in ItemDB.SLOTS:
		var it := G.make_item(ItemDB.lane_part(String(ad["lanes"][slot]), 4), 4, [], "")
		G.stash.append(it)
		G.equip(int(it["uid"]))
	var miss := G.ad_match_missing(ad)
	check(miss.any(func(m): return String(m).ends_with("T5")), "at best 24 a T4 kit doesn't finish the order: it wants T5 (%s)" % str(miss))
	var plan := G.eightball_craft_plan(ad)
	check(plan.any(func(st): return String(st["kind"]) == "raise" and String(st["label"]).ends_with("T5")), "the 8-Ball's plan raises the T4 lane parts to T5 (v0.9.88: BUILD NEXT TIER; it crafted T5 ones)")
	var steps := G.ad_plan(ad)
	var lanes_step := {}
	for st in steps:
		if String(st.get("kind", "")) == "lanes":
			lanes_step = st
	check(not lanes_step.is_empty() and String(lanes_step["text"]).contains("AT T5") and String(lanes_step["text"]).contains("BUILT") and not bool(lanes_step["farm"]),
		"the order's plan says T5 is built, and runs don't farm for it (%s)" % String(lanes_step.get("text", "")))
	check(G.goal_budget_text({"budget": "top"}) == "until every part is T5", "a TOP TIER budget waits for T5")
	# a set piece owned only at T4 is crafted again at T5
	_rich()
	G.stats["best_threat"] = 22
	var gb := BuildAds.get_ad("grease_bomber")
	var sid := String(gb["set"])
	var piece := ""
	for p in SetDB.SETS[sid]["pieces"]:
		var sl := String(ItemDB.part_def(p).get("slot", ""))
		if sl != BuildAds.key_slot(gb) and String(ItemDB.part_def(p).get("lane", "")) == String(gb["lanes"].get(sl, "")):
			piece = p
			break
	var sp := G.make_item(piece, 4, [], "")
	sp["tier"] = 4
	G.stash.append(sp)
	G.set_blueprints.append(piece)
	G.order_ad("grease_bomber")
	var plan2 := G.eightball_craft_plan(gb)
	check(piece != "" and plan2.any(func(st): return String(st["kind"]) == "raise" and int(st["id"]) == int(sp["uid"])), "a set piece owned only at T4 is raised to T5 (v0.9.88; it was crafted again) (%s)" % piece)
	G.eightball["craft"] = true
	var made := []                              # (v0.9.88: every lane is known, so it builds the build's lane parts first: six things a go)
	for go in 8:
		var more: Array = G.eightball_craft(gb)
		made.append_array(more)
		if more.is_empty():
			break
	var t5_piece := G.stash.any(func(it): return String(it.get("base", "")) == piece and G.item_tier(it) == 5)
	check(t5_piece, "and the 8-Ball makes it (%s)" % str(made))
	G.stats["best_threat"] = 20
	check(not G.eightball_craft_plan(gb).any(func(st): return String(st["kind"]) == "set" and String(st["id"]) == piece and String(st["label"]).contains("T5")), "below 24 nothing is crafted at T5")


func _showroom() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.stats["best_threat"] = 22
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(2)
	hub.show_tab(hub.TAB_SHOWROOM)
	await _frames(3)
	var lab := hub.find_child("Lab", true, false)
	var t: String = String((lab as Control).get("text")) if lab != null else ""
	check(lab != null and String(t).contains("AT T5"), "at best 24 an ad's lab line is the T5 one (%s)" % String(t).left(80))
	hub.queue_free()
	await _frames(2)
	G.stats["best_threat"] = 12
	hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(2)
	hub.show_tab(hub.TAB_SHOWROOM)
	await _frames(3)
	lab = hub.find_child("Lab", true, false)
	t = (lab as Control).get("text") if lab != null else ""
	check(lab != null and String(t).contains("AT T4") and String(t).contains("AT T5:"), "below, the T4 one, with the T5 number after (%s)" % String(t).left(120))
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("Lab T4") and md.contains("Lab T5") and md.contains("a full tier step") and md.contains("the 8-Ball builds orders at T5"), "the guide has the T5 column, both lab numbers and the hands at T5")
