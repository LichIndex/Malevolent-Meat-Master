extends Node
## v0.8.0 checks: the build's identity; sixteen places in four themes of four (a theme's places
## share their growth and material bias, each has its own mutant mix and, but for the Outskirts,
## its own faction); fifteen factions with rewards that point at real things and unlock chains
## that reach every place; one home for every set, still blueprint and exotic material, and
## something to farm at every new place; reputation, fatigue and rewards for every faction (also
## for a save from before); the kitchen's faction lists only show open turf; a run and a crew trip
## at a new place; the map's sixteen pins (inside the map, apart) and its theme and exotic rows;
## the economy ledger (pay, income, caps, save and load, the career log's ECONOMY section); the guide.
##   godot --headless --path . res://tests/v080_test.tscn

const TEST_SAVE := "user://v080_test_save.json"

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
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	_places()
	_factions()
	_homes()
	_faction_state()
	_unlocks_and_rewards()
	_kitchen_lists()
	await _run_and_crew()
	await _map_ui()
	_ledger()
	_guide()
	_cleanup()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	# (v0.8.1 runs these checks too)
	check(dir in ["MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES.filter(func(x): return str(x[0]) == "v0.7.12")[0]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0712_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.7.12 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _places() -> void:
	var D := WorldDB.DESTINATIONS
	check(D.size() == 16 and WorldDB.DEST_ORDER.size() == 16, "sixteen places")
	var all_listed := true
	for d in D:
		all_listed = all_listed and WorldDB.DEST_ORDER.has(d)
	check(all_listed, "every place is on the map order")
	var by_theme := {}
	for d in WorldDB.DEST_ORDER:
		var th := String(D[d].get("theme", ""))
		by_theme[th] = by_theme.get(th, []) + [d]
	check(by_theme.keys().size() == 4 and WorldDB.THEME_ORDER.size() == 4, "four themes")
	var four_each := true
	var same_growth := true
	var same_mats := true
	var own_mix := true
	for th in WorldDB.THEME_ORDER:
		var ds: Array = by_theme.get(th, [])
		four_each = four_each and ds.size() == 4
		var g0: Dictionary = D[ds[0]]["growth"]
		var m0: Dictionary = D[ds[0]]["mats"]
		var mixes := []
		for d in ds:
			same_growth = same_growth and D[d]["growth"] == g0
			same_mats = same_mats and D[d]["mats"] == m0
			var mix := JSON.stringify(D[d]["roster"])
			own_mix = own_mix and not mixes.has(mix)
			mixes.append(mix)
	check(four_each, "four places in every theme")
	check(same_growth, "a theme's places grow their mutants alike (the same difficulty)")
	check(same_mats, "and share the theme's material bias")
	check(own_mix, "each place in a theme has its own mutant mix")
	check(by_theme["balanced"].has("outskirts") and by_theme["armor"].has("rust_flats") and by_theme["shield"].has("glow_crater") and by_theme["health"].has("sewer_delta"), "today's four places anchor the four themes")
	var g: Dictionary = D["rust_flats"]["growth"]
	check(float(g["armor"]) > float(g["health"]) and float(g["armor"]) > float(g["shield"]), "armor places grow armor fastest")
	g = D["glow_crater"]["growth"]
	check(float(g["shield"]) > float(g["health"]) and float(g["shield"]) > float(g["armor"]), "shield places grow shields fastest")
	g = D["sewer_delta"]["growth"]
	check(float(g["health"]) > float(g["armor"]) and float(g["health"]) > float(g["shield"]), "health places grow health fastest")
	var fac_seen := {}
	var own_fac := true
	for d in WorldDB.DEST_ORDER:
		var f := String(D[d]["faction"])
		if d == "outskirts":
			own_fac = own_fac and f == ""
			continue
		own_fac = own_fac and f != "" and WorldDB.FACTIONS.has(f) and not fac_seen.has(f)
		fac_seen[f] = true
	check(own_fac, "every place but the Outskirts is the turf of its own faction")
	var shorts := true
	for d in D:
		shorts = shorts and String(D[d].get("short", "")) != "" and String(D[d].get("short", "")).length() <= 15
	check(shorts, "every place has a short map label")


func _factions() -> void:
	var F := WorldDB.FACTIONS
	check(F.size() == 15 and WorldDB.FACTION_ORDER.size() == 15, "fifteen factions (three old, twelve new)")
	var ok := true
	var bad := []
	for f in F:
		var fd: Dictionary = F[f]
		if not (fd.has("name") and fd.has("who") and (fd["ideal"] as Array).size() == 3 and WorldDB.CUTS.has(fd["cut"])):
			bad.append(f)
		for lvl in [1, 2, 3, 4]:
			var r: Dictionary = fd["rewards"].get(lvl, {})
			if r.is_empty() or String(r.get("text", "")) == "":
				bad.append("%s %d" % [f, lvl])
			if r.has("recipe") and not WorldDB.RECIPES.has(r["recipe"]):
				bad.append("%s recipe %s" % [f, r["recipe"]])
			if r.has("rare") and not (WorldDB.INGREDIENTS.has(r["rare"]) and bool(WorldDB.INGREDIENTS[r["rare"]].get("rare", false))):
				bad.append("%s rare %s" % [f, r["rare"]])
			if r.has("set_blueprint") and not SetDB.SETS.has(r["set_blueprint"]):
				bad.append("%s set %s" % [f, r["set_blueprint"]])
			if r.has("unlock_dest"):
				var u: Dictionary = WorldDB.DESTINATIONS.get(r["unlock_dest"], {}).get("unlock", {})
				if not (u.has("rep") and String(u["rep"][0]) == f):
					bad.append("%s unlock %s" % [f, r["unlock_dest"]])
		if not Art.has_method("def") or (Art.def("icon_" + f) as Dictionary).is_empty():
			bad.append("icon " + f)
	ok = bad.is_empty()
	check(ok, "every faction has a taste, a cut, an icon and four rewards that point at real things %s" % str(bad))
	var recipe_of := {}
	for f in F:
		for lvl in F[f]["rewards"]:
			var rid := String(F[f]["rewards"][lvl].get("recipe", ""))
			if rid != "":
				recipe_of[f] = rid
	var new_recipes := 0
	for f in ["hagglers", "reels", "mallrats", "tinkers", "ironsides", "slaggers", "choir", "neon", "storm", "ranchers", "spores", "gluttons"]:
		new_recipes += 1 if recipe_of.has(f) and not ["brimstone_rub", "halo_glaze", "royal_gravy"].has(recipe_of[f]) else 0
	check(new_recipes == 12, "each new faction teaches its own recipe")


func _homes() -> void:
	var D := WorldDB.DESTINATIONS
	var homes := {}
	var one_each := true
	for sid in SetDB.SETS:
		var s: Dictionary = SetDB.SETS[sid]
		if bool(s["rare"]):
			continue
		var d := String(s["dest"])
		if String(s.get("build", "")) == "":               # v0.9.39: a set outside the styles shares a map with the set that lives there
			one_each = one_each and D.has(d)
			if not homes.has(d):
				homes[d] = sid
			continue
		one_each = one_each and D.has(d) and (not homes.has(d) or String(SetDB.SETS[homes[d]].get("build", "")) == "")
		homes[d] = sid
	for d2 in SetDB.SECOND_HOMES:                      # v0.9.24: the retired sets' homes, now their survivors' second homes
		homes[d2] = SetDB.SECOND_HOMES[d2]
	check(one_each, "every set of a style has a home of its own (one a place; v0.9.39: the sets outside the styles share)")
	var fuels_ok := true
	var bp_at := {}
	for fid in FuelDB.ORDER:
		var bp: Dictionary = FuelDB.FUELS[fid].get("blueprint", {})
		if bp.is_empty():
			continue
		fuels_ok = fuels_ok and D.has(String(bp["dest"]))
		bp_at[String(bp["dest"])] = fid
	check(fuels_ok, "every still blueprint drops at a real place")
	check(String(FuelDB.FUELS["fuel_hooch"]["blueprint"]["dest"]) == "junk_bazaar" and String(FuelDB.FUELS["fuel_rad"]["blueprint"]["dest"]) == "reactor_row" and String(FuelDB.FUELS["fuel_fryer"]["blueprint"]["dest"]) == "flesh_farms", "the later still blueprints moved to new places")
	var mat_at := {}
	var mats_ok := true
	for xm in ExoticDB.MAT_ORDER:
		var d := String(ExoticDB.MATERIALS[xm]["dest"])
		mats_ok = mats_ok and D.has(d) and not mat_at.has(d)
		mat_at[d] = xm
	check(mats_ok, "every exotic material drops at one place, a place of its own")
	var something := true
	var empty := []
	for d in WorldDB.DEST_ORDER:
		if not (homes.has(d) or bp_at.has(d) or mat_at.has(d)):
			something = false
			empty.append(d)
	check(something, "every place has a set, a still blueprint or an exotic material to farm %s" % str(empty))
	check(SetDB.sets_at("junk_bazaar") == ["slow_cooker"] and SetDB.sets_at("outskirts") == ["grease"] and SetDB.sets_at("tank_graveyard") == ["nutcracker", "grease"], "sets_at follows the homes (v0.9.24: a retired set's home is its survivor's second home)")
	check(GameState.blueprint_for_dest("reactor_row").get("fuel", "") == "fuel_rad", "the map's blueprint lookup follows them too")
	check(ExoticDB.materials_at("bloat_marsh") == ["exo_tallow"], "Tallow Brick drops at Bloat Marsh")


func _faction_state() -> void:
	var G := GameState
	G.new_game()
	var all := true
	for f in WorldDB.FACTIONS:
		all = all and G.rep.has(f) and G.fatigue.has(f) and (G.fatigue[f] as Array).size() == 3 and G.rep_rewards_claimed.has(f) and G.favor.has(f)
	check(all and G.rep.size() == 15, "reputation, fatigue, rewards and favor for every faction")
	# a save from before v0.8.0 knows three factions
	G.rep["rust"] = 70.0
	G.save_game()
	var f := FileAccess.open(TEST_SAVE, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	d["rep"] = {"rust": 70.0, "glow": 5.0, "sewer": 0.0}
	d["fatigue"] = {"rust": [1, 0, 0], "glow": [0, 0, 0], "sewer": [0, 0, 0]}
	d["rep_rewards_claimed"] = {"rust": 2, "glow": 0, "sewer": 0}
	d.erase("ledger")
	var w := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	w.store_string(JSON.stringify(d))
	w.close()
	check(G._load_file(TEST_SAVE), "an older save loads")
	check(is_equal_approx(float(G.rep["rust"]), 70.0) and G.rep.size() == 15 and is_equal_approx(float(G.rep["hagglers"]), 0.0) and int(G.rep_rewards_claimed["rust"]) == 2, "its three factions keep their reputation; the twelve new ones start at 0")
	check(G.ledger.is_empty(), "and its ledger starts empty")


func _unlocks_and_rewards() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 30
	G.upgrades["engine"] = 5
	check(G.dest_unlocked("junk_bazaar") and not G.dest_unlocked("drive_in"), "the Junk Bazaar opens with threat 6; the Drive-In waits for the Hagglers")
	check(G.unlock_text("drive_in").to_lower().contains("bazaar hagglers"), "and says so")
	G._add_rep("hagglers", float(Balance.REP_LEVELS[0]) + 1.0)
	check(G.dest_unlocked("drive_in"), "Bazaar Hagglers reputation 1 opens the Dead Drive-In")
	G._add_rep("hagglers", float(Balance.REP_LEVELS[1]))
	check(G.recipes.has("haggle_hash"), "reputation 2 teaches their recipe")
	G._add_rep("hagglers", float(Balance.REP_LEVELS[3]))
	var pieces: Array = SetDB.SETS["slow_cooker"]["pieces"]
	check(pieces.all(func(p): return G.set_blueprints.has(p)), "reputation 4 gives the Slow Cooker blueprints (v0.9.24: the Thrift Shop's survivor)")
	check(G.rare_available("marrow_butter") != "", "and reputation 3 sells Marrow Butter")
	# every place can be reached: open them one by one with the reputation they ask for
	G.new_game()
	G.stats["best_threat"] = 30
	G.upgrades["engine"] = 5
	for i in 20:
		for d in WorldDB.DEST_ORDER:
			if G.dest_unlocked(d):
				var fac := String(WorldDB.DESTINATIONS[d]["faction"])
				if fac != "" and Market.rep_level(fac) < 2:
					G._add_rep(fac, float(Balance.REP_LEVELS[1]) + 1.0)
	var open := WorldDB.DEST_ORDER.filter(func(d): return G.dest_unlocked(d))
	check(open.size() == 16, "every place can be reached by earning reputation along the chains (%d open)" % open.size())


func _kitchen_lists() -> void:
	var G := GameState
	G.new_game()
	check(G.open_factions().is_empty(), "a new game sells to no faction yet (the Outskirts are neutral)")
	G.stats["best_threat"] = 7
	check(G.open_factions() == ["hagglers", "rust"], "threat 7 opens the Hagglers' and the Rust Barons' turf")
	var kit := PanelKit.new()
	add_child(kit)
	KitchenPanel.faction_fit_lines(kit, [2.0, 2.0, 2.0])
	var text := ""
	for c in kit.find_children("*", "Label", true, false):
		text += (c as Label).text + "|"
	check(text.to_upper().contains("BAZAAR HAGGLERS") and text.to_upper().contains("RUST BARONS") and not text.to_upper().contains("GLUTTONS"), "the sauce fit list shows open turf only")
	kit.queue_free()


func _run_and_crew() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 30
	G.upgrades["engine"] = 5
	for f in ["sewer", "ranchers", "spores"]:
		G._add_rep(f, float(Balance.REP_LEVELS[0]) + 1.0)
	check(G.dest_unlocked("bloat_marsh"), "Bloat Marsh opens down the health chain")
	var w := EnemyDB.weights_at(12.0, WorldDB.DESTINATIONS["bloat_marsh"]["roster"])
	var w0 := EnemyDB.weights_at(12.0, {})
	check(float(w["hulk"]) / float(w["shambler"]) > float(w0["hulk"]) / float(w0["shambler"]) * 1.8, "its mix leans on Behemoths")
	G.choose_destination("bloat_marsh")
	G.prepare_run()
	RunController.sim = true
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(20)
	check(run.dest_id == "bloat_marsh" and run.state == RunController.State.RUNNING, "a run starts at Bloat Marsh")
	run.queue_free()
	RunController.sim = false
	await _frames(2)
	G.choose_destination("outskirts")
	# a crew trip there
	G.cat_queue = ["long"]
	G.cash = 100000
	G.hire_cat()
	var e: Dictionary = G.crew[0]
	var sent := G.crew_send(int(e["id"]), "bloat_marsh", 3, 15)
	check(sent, "a cat can be sent to a new place")
	G.time_offset += 16 * 60.0
	G.advance_time()
	check(int(G.crew[0].get("trips", 0)) == 1 and float(G.rep.get("gluttons", 0.0)) > 0.0, "it comes home and earns the Gluttons' Court reputation")


func _map_ui() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 14
	var hub: Node = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_MAP)
	await _frames(2)
	var mt: MapTab = hub.map_tab
	check(mt._pins.size() == 16, "the map has sixteen pins")
	var inside := true
	var apart := true
	var rects := []
	for d in mt._pins:
		var b: Button = mt._pins[d]
		var r := Rect2(b.position, b.size)
		inside = inside and r.position.x >= 0 and r.position.y >= 0 and r.end.x <= MapTab.SCENE_SIZE.x and r.end.y <= MapTab.SCENE_SIZE.y
		for o in rects:
			if r.grow(-1).intersects(o):
				apart = false
		rects.append(r)
	check(inside, "every pin is on the map")
	check(apart, "no two pins overlap")
	check((mt._pins["junk_bazaar"] as Button).text == "JUNK BAZAAR" and (mt._pins["junk_bazaar"] as Button).tooltip_text == "The Junk Bazaar", "pins carry the short name, the tooltip the full one")
	mt._select("smelter_pits")
	await _frames(2)
	var text := ""
	for c in mt._panel.find_children("*", "Label", true, false):
		text += (c as Label).text + "|"
	check(text.contains("THEME") and text.contains("ARMOR") and text.contains("EXOTIC MATERIAL") and text.contains("SLAG HEART") and text.contains("BOILER ROOM"), "a place's panel shows its theme, its exotic material and its set")
	hub.queue_free()
	await _frames(2)


func _ledger() -> void:
	var G := GameState
	G.new_game()
	G.cash = 1000
	G.mats["scrap"] = 100.0
	G.ledger = {}
	check(G.pay({"cash": 300, "scrap": 40}, "crafting"), "pay works")
	var t := G.ledger_totals("cash")
	check(is_equal_approx(float(t["spent"]), 300.0) and is_equal_approx(float(t["out"].get("crafting", 0.0)), 300.0), "the ledger books what was paid, under its sink")
	check(is_equal_approx(float(G.ledger_totals("scrap")["out"].get("crafting", 0.0)), 40.0), "materials too")
	G.mats["chem"] = float(G.mat_cap()) - 1.0
	G.add_mat("chem", 5.0, true, "cats")
	var c := G.ledger_totals("chem")
	check(is_equal_approx(float(c["in"].get("cats", 0.0)), 1.0) and is_equal_approx(float(c["capped"]), 4.0), "income books what came in, and what storage turned away")
	G.add_mat("bits", 3000.0, false, "runs")
	check(is_equal_approx(float(G.ledger_totals("bits")["in"].get("runs", 0.0)), 3000.0), "run loot books past the cap")
	G.cat_queue = ["long"]
	G.high_five("cash")           # (v0.9.50: a Persian pays Sprinkles or a boost; ask for the Sprinkles)
	check(float(G.ledger_totals("cash")["in"].get("cats", 0.0)) > 0.0, "a high five books its Sprinkles")
	G.save_game()
	var keep := G.ledger.duplicate(true)
	G.ledger = {}
	G._load_file(TEST_SAVE)
	check(JSON.stringify(G.ledger) == JSON.stringify(keep), "the ledger is saved and loaded")
	var L := PackedStringArray()
	CareerLog.economy(L)
	var txt := "\n".join(L)
	check(txt.contains("ECONOMY") and txt.contains("Sprinkles") and txt.contains("crafting") and txt.contains("cats"), "the career log has an ECONOMY section")
	var ed := G.econ_data()
	check(ed.has("exo") and ed.has("favor") and ed.has("ing"), "the journal's ECON lines carry exotic materials, favor and ingredients")


func _guide() -> void:
	var md := Wiki.markdown()
	var all := true
	for d in WorldDB.DEST_ORDER:
		all = all and md.contains("#### " + String(WorldDB.DESTINATIONS[d]["name"]))
	check(all, "the guide has a section for every place")
	check(md.contains("Sixteen places in four themes") and md.contains("**Theme:** Armor") and md.contains("**Exotic material:** Tallow Brick"), "it explains the themes and where things drop")
	check(md.contains("Gluttony Glaze") and md.contains("Bazaar Hagglers"), "the new recipes and factions are in it")
	check(md.contains("Bazaar Hagglers (reputation 3), "), "a rare ingredient's sellers are listed apart")
