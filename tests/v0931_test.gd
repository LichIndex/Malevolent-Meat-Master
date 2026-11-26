extends Node
## v0.9.31 checks (the second sweep): the build's identity; a save with every old fold at once loads clean
## and its notes read right; the Overseer waits for a cat before buying Crew Training.
##   godot --headless --path . res://tests/v0931_test.tscn

const TEST_SAVE := "user://v0931_test_save.json"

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


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_everything_old()
	_overseer()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.31 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.30")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0930_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.30 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _everything_old() -> void:
	var G := GameState
	G.new_game()
	G.cash = 5000
	G.cat_queue = ["long", "short"]
	var e := G.hire_cat()
	var it := G.make_item("line_gusher_t3", 2, [{"id": "sticky", "value": 0.2}])
	G.stash.append(it)
	G.hire_eightball()
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(G.save_path))
	d["shards"] = 77
	d["mutagen"] = 3
	d["flux"] = 2
	d["five_on"] = false
	d.erase("cat_coming")
	var up: Dictionary = d["upgrades"]
	up.erase("yard")
	up.erase("crew")
	up["freezer"] = 3
	up["taste_sweet"] = 2
	up["cap_breaker"] = 1
	up["vat_scrap"] = 11
	up["vat_bits"] = 2
	up["smoker"] = 19
	d["crew"][0]["equipped"] = {"line": it["uid"]}
	d["crew"][0]["tanks"] = [{"fuel": "fuel_lard"}]
	d["crew"][0].erase("trait")
	d["eightball"]["orders"] = [{"ad": "grease_bomber", "for": 0}, {"ad": "frost_miser", "for": int(e["id"])}]
	d["eightball"]["cat_goals"] = {str(int(e["id"])): [{"ad": "fry_cook", "for": int(e["id"])}, {"kind": "mats", "mat": "scrap", "amount": 100}]}
	d["eightball"]["crew_farm"] = true
	d["loot_filter"] = {"on": true, "tiers": [2, 3], "lanes": [], "keep_sets": true, "keep_mal": true}
	d["stash"].append({"uid": 99991, "base": "foundry_cradle", "quality": 3, "affixes": [{"id": "molten", "value": 0.3}], "tier": 3})
	d["stash"].append({"uid": 99992, "base": "nozzle_lance_t4", "quality": 4, "affixes": [{"id": "ionized", "value": 0.3}, {"id": "potent", "value": 0.2}], "behavior": "toxic"})
	d["equipped"]["nozzle"] = 99992
	var f := FileAccess.open(G.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	check(G.load_game(), "a save that crossed every fold at once loads")
	var notes := "\n".join(PackedStringArray(G.load_notes))
	check(notes.contains("Cats wear no parts now") and notes.contains("build order") and notes.contains("Buildings folded") and notes.contains("second band") and notes.contains("Three currencies now"), "and says what moved (%d notes)" % G.load_notes.size())
	check(not notes.contains("◆◆"), "the Sprinkles sign once (v0.9.31)")
	check(int(G.upgrades["yard"]) == 11 and int(G.upgrades["smoker"]) == 16 and int(G.upgrades.get("crew", 0)) == 0 and G.cash > 5000, "the yard takes the sifter's level, the smoker comes down, the Sprinkles come back")
	retired(G.order_list() == ["grease_bomber", "frost_miser", "fry_cook"] and G.cat_goals(int(e["id"])).size() == 1 and WorldDB.CREW_TRAITS.has(String(G.crew[0].get("trait", ""))) and (G.crew[0]["equipped"] as Dictionary).is_empty(), "orders yours, the cat bare with a trait, its materials goal kept")
	check(G.shards == 0 and G.mutagen == 0 and G.flux == 0 and is_equal_approx(float(G.mats["chem"]), 30.0), "the old currencies folded")
	check(G.find_item(99991).get("base", "") == "boiler_room_chassis" and G.find_item(99992).get("base", "") == "nozzle_lance_t4" and G.cat_coming.size() == Balance.CAT_COMING and G.five_on, "a retired set piece is its survivor's, the retired affixes are gone quietly, the coming cats and the machine are set")
	G.save_game()
	G.load_game()
	check(G.load_notes.is_empty(), "a second load folds nothing twice")


func _overseer() -> void:
	var G := GameState
	G.new_game()
	G.cash = 10000000
	G.mats["bits"] = 9999.0
	G.mats["scrap"] = 9999.0
	G.hire_overseer()
	var labels: Array = G.overseer_options().map(func(o): return String(o["label"]))
	check(not labels.any(func(l): return String(l).begins_with("Crew Training")), "with no cats the Overseer doesn't offer Crew Training")
	G.cat_queue = ["long"]
	G.hire_cat()
	labels = G.overseer_options().map(func(o): return String(o["label"]))
	check(labels.any(func(l): return String(l).begins_with("Crew Training level 1")), "with a cat it does")
