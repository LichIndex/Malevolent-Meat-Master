extends Node
## v0.9.27 checks (the yard): the build's identity; eleven buildings (the Freezer folded into the Pantry,
## the three taste buildings and Flavor Overdrive into the Sauce Kitchen, the three vats into one Salvage
## Yard); the second band six levels long and without Shards; an old save's folded buildings refunded and
## its vats' level carried; the Overseer's groups; the production tab's spots; the guide.
##   godot --headless --path . res://tests/v0927_test.tscn

const TEST_SAVE := "user://v0927_test_save.json"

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
	GameState.slot_base = TEST_SAVE
	_identity()
	_buildings()
	_kitchen()
	_pantry()
	_yard()
	_band()
	_fold()
	_overseer()
	await _production()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.27 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func skip_time(sec: float) -> void:
	GameState.time_offset += sec
	GameState.advance_time()


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.26")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0926_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.26 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _buildings() -> void:
	var U := WorldDB.UPGRADES
	check(U.size() == 12, "twelve buildings (eleven, and v0.9.29's Crew Training) (%d)" % U.size())
	for id in ["freezer", "taste_spicy", "taste_sweet", "taste_savory", "cap_breaker", "vat_scrap", "vat_bits", "vat_chem"]:
		check(not U.has(id) and WorldDB.RETIRED_UPGRADES.has(id), "%s is retired" % id)
	check(U.has("yard") and String(U["yard"]["where"]) == "yard" and int(U["yard"]["max"]) == 10 and U["yard"]["band"] is Array and U["yard"]["band"].size() == 3, "the Salvage Yard is in the yard, 10 levels and a band of all three materials")
	var c: Dictionary = WorldDB.cost_at(U["yard"]["cost"], 0)
	check(int(c.get("scrap", 0)) > 0 and int(c.get("bits", 0)) > 0 and int(c.get("chem", 0)) > 0, "it costs all three materials (%s)" % str(c))
	var G := GameState
	G.new_game()
	check(G.upgrades.size() == 12 and G.upgrades.has("yard") and not G.upgrades.has("freezer"), "a new game has the twelve and nothing else")


func _kitchen() -> void:
	var G := GameState
	G.new_game()
	check(G.dial_range(0) == 0 and G.dial_range(1) == 0 and G.dial_range(2) == 0 and G.taste_cap() == Balance.TASTE_CAP, "a level-0 kitchen: the dials don't move, tastes cap at %d" % Balance.TASTE_CAP)
	G.upgrades["kitchen"] = 1
	check(G.dial_range(0) == 0, "level 1: still no reach")
	G.upgrades["kitchen"] = 2
	check(G.dial_range(0) == 1 and G.dial_range(2) == 1, "level 2: every dial reaches 1")
	G.upgrades["kitchen"] = 5
	check(G.dial_range(1) == 2, "level 5: 2")
	G.upgrades["kitchen"] = 8
	check(G.dial_range(0) == 3 and G.dial_range(1) == 3 and G.dial_range(2) == 3 and G.taste_cap() == Balance.TASTE_CAP, "level 8: 3, the most (the old Spice Rack, Sugar Press and Stock Pot maxed), the cap unchanged")
	G.upgrades["kitchen"] = 9
	check(G.taste_cap() == Balance.TASTE_CAP + 1 and G.dial_range(0) == 3, "level 9 (the second band) raises the taste ceiling to %d" % (Balance.TASTE_CAP + 1))
	G.upgrades["kitchen"] = 14
	check(G.taste_cap() == Balance.TASTE_CAP + Balance.KITCHEN_CAP_LEVELS and G.upgrade_max("kitchen") == 14, "level 10 and past: the ceiling is %d (the old Flavor Overdrive maxed); the kitchen tops at 14" % (Balance.TASTE_CAP + Balance.KITCHEN_CAP_LEVELS))
	G.ingredients = {"rad_pepper": 9, "bone_marrow": 9}
	G.upgrades["kitchen"] = 2
	var t := G.recipe_taste("basic_rub", ["rad_pepper", "bone_marrow"], [5, 0, 0])
	check(t[0] == 4.0, "a dial past its reach clamps (kitchen 2: +1 of +5 asked, %s)" % str(t))
	G.upgrades["kitchen"] = 10
	t = G.recipe_taste("basic_rub", ["rad_pepper", "bone_marrow"], [5, 0, 0])
	check(t[0] == 6.0, "kitchen 10: +3 reach, and the taste may pass 5 (%s)" % str(t))


func _pantry() -> void:
	var G := GameState
	G.new_game()
	check(is_equal_approx(G.spoil_mult(), 1.0), "a level-0 pantry: raw meat spoils at the full rate")
	G.upgrades["pantry"] = 1
	check(is_equal_approx(G.spoil_mult(), Balance.FREEZER_DECAY_MULT), "level 1 halves it")
	G.upgrades["pantry"] = Balance.PANTRY_CHILL_LEVELS
	var at_cap := G.spoil_mult()
	check(is_equal_approx(at_cap, pow(Balance.FREEZER_DECAY_MULT, Balance.PANTRY_CHILL_LEVELS)), "level %d: 1/%d (the old Freezer maxed)" % [Balance.PANTRY_CHILL_LEVELS, int(round(1.0 / at_cap))])
	G.upgrades["pantry"] = 14
	check(is_equal_approx(G.spoil_mult(), at_cap) and G.ing_cap() == Balance.ING_CAP_BASE + 8 * Balance.ING_CAP_PER_PANTRY + 6 * Balance.ING_CAP_PER_PANTRY_BAND, "levels past %d add storage, not chill" % Balance.PANTRY_CHILL_LEVELS)
	G.upgrades["pantry"] = 2
	G.raw_meat = [{"cut": "ribs", "qty": 5, "value": 7.0, "fresh": 1.0}]
	skip_time(3600.0 * 4.0)
	var want := 1.0 - Balance.RAW_DECAY_PER_HOUR * 0.25 * 4.0
	check(absf(float(G.raw_meat[0]["fresh"]) - want) < 0.001, "four hours at pantry 2 spoils a quarter of the raw rate (%.3f, %.3f wanted)" % [float(G.raw_meat[0]["fresh"]), want])


func _yard() -> void:
	var G := GameState
	G.new_game()
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 0.0
	G.upgrades["yard"] = 3
	skip_time(3600.0)
	var ok := true
	for m in WorldDB.MAT_ORDER:
		ok = ok and int(round(float(G.mats[m]))) == int(3 * Balance.VAT_PER_LEVEL_PER_HOUR)
	check(ok, "a level-3 yard makes %d of every material an hour (%s)" % [int(3 * Balance.VAT_PER_LEVEL_PER_HOUR), str(G.mats)])
	check(is_equal_approx(G.vat_rate(12), Balance.VAT_PER_LEVEL_PER_HOUR * 10 + Balance.VAT_PER_BAND_LEVEL * 2), "a yard level past 10 adds %d an hour" % int(Balance.VAT_PER_BAND_LEVEL))
	G.upgrades["yard"] = 10
	var c := G.upgrade_cost("yard")
	check(int(c.get("scrap", 0)) == WorldDB.BAND_MAT_PER_LEVEL and int(c.get("bits", 0)) == WorldDB.BAND_MAT_PER_LEVEL and int(c.get("chem", 0)) == WorldDB.BAND_MAT_PER_LEVEL and not c.has("shards"), "its band level asks %d of each material (%s)" % [WorldDB.BAND_MAT_PER_LEVEL, G.cost_text(c)])
	check(G.upgrade_max("yard") == 16, "it tops at 16")
	G.upgrades["yard"] = 16
	skip_time(3600.0 * 1000.0)
	check(int(G.mats["scrap"]) == G.mat_cap() and int(G.mats["chem"]) == G.mat_cap(), "and stops at the shed's cap")


func _band() -> void:
	var G := GameState
	G.new_game()
	check(WorldDB.BAND_LEVELS == 6, "the second band is six levels")
	check(G.upgrade_max("smoker") == 16 and G.upgrade_max("counter") == 16 and G.upgrade_max("catnip") == 16 and G.upgrade_max("kitchen") == 14 and G.upgrade_max("pantry") == 14 and G.upgrade_max("shed") == 14 and G.upgrade_max("cat_queue") == 12, "Smoker, Counter, Catnip and the Yard to 16; Kitchen, Pantry and Shed to 14; the Bigger Counter to 12")
	check(G.upgrade_max("workbench") == 14 and G.upgrade_max("engine") == 5 and G.upgrade_max("five_machine") == 3, "the Engine and High-Five Machine have no band (v0.9.70: the Workbench has one, to 14)")
	for id in WorldDB.UPGRADES:
		if WorldDB.UPGRADES[id].has("band"):
			G.upgrades[id] = int(WorldDB.UPGRADES[id]["max"])
			var c := G.upgrade_cost(id)
			check(not c.has("shards") and int(c.get("cash", 0)) > 0, "%s's band costs no Shards (%s)" % [id, G.cost_text(c)])
	G.upgrades["smoker"] = 15
	var last := WorldDB.cost_at(WorldDB.UPGRADES["smoker"]["cost"], 9)
	var c16 := G.upgrade_cost("smoker")
	check(int(c16["cash"]) == int(round(int(last["cash"]) * WorldDB.BAND_CASH_MULT * pow(WorldDB.BAND_CASH_STEP, 5) * Balance.UPGRADE_COST_MULT)) and int(c16.get("scrap", 0)) == WorldDB.BAND_MAT_PER_LEVEL * 6, "the last band level costs the old top's ◆ x%s x %s^5 and %d Scrap (%s)" % [str(WorldDB.BAND_CASH_MULT), str(WorldDB.BAND_CASH_STEP), WorldDB.BAND_MAT_PER_LEVEL * 6, G.cost_text(c16)])


func _fold() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000
	G.save_game()
	var path := G.save_path
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var up: Dictionary = d["upgrades"]
	up.erase("yard")
	up["freezer"] = 2
	up["taste_spicy"] = 3
	up["cap_breaker"] = 1
	up["vat_scrap"] = 4
	up["vat_bits"] = 7
	up["vat_chem"] = 12            # (a vat in its old second band)
	up["smoker"] = 20              # (the old band's top, past the new one)
	up["kitchen"] = 3
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	G.load_game()
	check(int(G.upgrades["yard"]) == 12 and int(G.upgrades["kitchen"]) == 3 and int(G.upgrades["pantry"]) == 0, "the Salvage Yard takes the highest vat's level (12); the Kitchen and Pantry keep their own")
	check(int(G.upgrades["smoker"]) == 16, "a Smoker at the old top (20) comes down to the new one (16)")
	check(not G.upgrades.has("freezer") and not G.upgrades.has("vat_chem"), "the retired keys are gone")
	var refund := 0
	for id in ["freezer", "taste_spicy", "cap_breaker", "vat_scrap", "vat_bits"]:
		var r: Dictionary = WorldDB.RETIRED_UPGRADES[id]
		for l in int(up[id]):
			refund += int(Balance.scale_cash(WorldDB.cost_at(r["cost"], l), Balance.UPGRADE_COST_MULT)["cash"])
	var rc: Dictionary = WorldDB.RETIRED_UPGRADES["vat_chem"]
	for l in 10:
		refund += int(Balance.scale_cash(WorldDB.cost_at(rc["cost"], l), Balance.UPGRADE_COST_MULT)["cash"])
	var last_c := WorldDB.cost_at(rc["cost"], 9)
	for k in [1, 2]:
		refund += int(Balance.scale_cash({"cash": int(round(float(last_c["cash"]) * WorldDB.BAND_CASH_MULT * pow(WorldDB.BAND_CASH_STEP, k - 1)))}, Balance.UPGRADE_COST_MULT)["cash"])
	for l in range(16, 20):
		refund += int(Balance.scale_cash(WorldDB.band_cost("smoker", l), Balance.UPGRADE_COST_MULT)["cash"])
	check(G.cash == 1000 + refund, "every Sprinkle spent on the retired buildings and the trimmed levels comes back (◆%d; have ◆%d)" % [refund, G.cash])
	check(G.load_notes.any(func(n): return String(n).begins_with("Buildings folded")) and G.load_notes.any(func(n): return String(n).begins_with("The second band")), "the load says so (%d notes)" % G.load_notes.size())
	check(int(G.ledger["cash"]["in"].get("buildings folded (v0.9.27)", 0)) == refund, "and the ledger books it")
	G.save_game()
	G.load_game()
	check(G.cash == 1000 + refund and int(G.upgrades["yard"]) == 12, "loading again folds nothing twice")


func _overseer() -> void:
	var G := GameState
	G.new_game()
	check(not G.OVERSEER_CATS.has("kitchen") and G.OVERSEER_CATS.size() == 5, "the Overseer has five groups, no kitchen-dials group")
	check(G.hire_overseer() and G.OVERSEER_CATS.all(func(c): return bool(G.overseer["cats"][c])), "every group on when it's hired")
	G.cash = 10000000
	var labels: Array = G.overseer_options().map(func(o): return String(o["label"]))
	check(labels.has("Salvage Yard level 1") and labels.has("Pantry level 1") and not labels.any(func(l): return String(l).begins_with("Freezer") or String(l).begins_with("Spice") or String(l).begins_with("Scrap Sifter")), "it offers the Salvage Yard and nothing retired")
	check(String(G.OVERSEER_CAT_NAMES["yard"]).contains("salvage yard") and not String(G.OVERSEER_CAT_NAMES["shack"]).contains("freezer"), "its group names say what's there")


func _production() -> void:
	var G := GameState
	G.new_game()
	G.upgrades["yard"] = 2
	G.upgrades["pantry"] = 1
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await get_tree().process_frame
	await get_tree().process_frame
	var pt: ProductionTab = hub.production_tab
	hub.show_tab(hub.TAB_PRODUCTION)
	var kinds := {}
	for sp in pt._spots:
		var sel: Dictionary = sp["sel"]
		kinds[String(sel["kind"]) + ("/" + String(sel["id"]) if sel.has("id") else "")] = true
	check(kinds.has("dev/yard") and kinds.has("dev/shed") and kinds.has("dev/catnip") and kinds.has("pantry"), "the map has the Salvage Yard, Shed, Catnip and Pantry spots")
	check(not kinds.has("freezer") and not kinds.has("dev/vat_scrap") and not kinds.has("dev/vat_bits") and not kinds.has("dev/vat_chem"), "and no Freezer or vat spots")
	pt.select({"kind": "dev", "id": "yard"})
	await get_tree().process_frame
	var txt := _all_text(pt)
	check(txt.contains("SALVAGE YARD") and txt.contains("SCRAP METAL / HOUR") and txt.contains("CHEMICALS / HOUR"), "the yard's panel lists every material's rate")
	pt.select({"kind": "pantry"})
	await get_tree().process_frame
	txt = _all_text(pt)
	check(txt.contains("RAW MEAT SPOILS") and txt.contains("HALVES IT"), "the pantry's panel has the Freezer's spoilage line")
	pt.select({"kind": "kitchen"})
	await get_tree().process_frame
	txt = _all_text(pt)
	check(not txt.contains("SPICE RACK") and not txt.contains("FLAVOR OVERDRIVE"), "the kitchen's panel has no retired building rows")
	hub.queue_free()
	await get_tree().process_frame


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
	check(md.contains("Salvage Yard") and md.contains("Folded buildings") and md.contains("six levels, was ten"), "the guide has the yard build")
	check(not md.contains("| Freezer |") and not md.contains("| Spice Rack |") and not md.contains("| Scrap Sifter |") and not md.contains("Shards."), "and no retired buildings or band Shards")
