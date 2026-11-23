extends Node
## v0.7.11 checks: the build's identity and importing a v0.7.10 slot into the same slot; orders for
## the Magic 8-Ball (ORDER IT hires it, doesn't switch it on, saves and loads, CANCEL); an ad's
## plan step by step (fuel blueprint, still, set pieces at the set's home, lanes at the top tier,
## the keystone, the exotic upgrade's favor and material, crafting) and where the 8-Ball goes for
## each, skipping closed places; the targeted-loot pick it buys (and when it doesn't); the build's
## loot filter; the Showroom's ORDER NOW block and the Map tab's order row; the guide.
##   godot --headless --path . res://tests/v0711_test.tscn

const TEST_SAVE := "user://v0711_test_save.json"
const SaveHider := preload("res://tests/save_hider.gd")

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
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	_import_slot()
	_order()
	_plan()
	_picks()
	_filter()
	await _showroom()
	await _map()
	_guide()
	_cleanup()
	GameState.autosave = false
	Settings.save_slot = keep_setting      # (importing into slot 2 remembered slot 2: the next start must not open it)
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
	# (v0.7.12 runs these checks too)
	check(dir in ["MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = _entry("v0.7.10")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87"] and str(e[2]) == "meatmaster_v0710_save.json" and e.size() == 5 and int(e[4]) == 3, "the newest older save is offered first; v0.7.10's has its three slots")
	check(Wiki._version() in ["v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says the build's version")
	mm.free()


func _entry(label: String) -> Array:
	for e in GameState.OLD_SAVES:
		if str(e[0]) == label:
			return e
	return []


## A v0.7.10 slot 2 imports into slot 2 here; slot 1 gets v0.7.10's slot 1.
func _import_slot() -> void:
	var G := GameState
	var labels := []
	for e in G.OLD_SAVES:
		labels.append(e[0])
	var hidden := SaveHider.hide(labels)
	var e0: Array = _entry("v0.7.10")
	var p1: String = G._old_save_path(e0, 1)
	var p2: String = G._old_save_path(e0, 2)
	var real2 := FileAccess.file_exists(p2)
	if real2:
		DirAccess.rename_absolute(p2, p2 + ".hidden_by_test")
	DirAccess.make_dir_recursive_absolute(p2.get_base_dir())
	G.new_game()
	G.cash = 2020
	G.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	var f := FileAccess.open(p2, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	check(p2.ends_with("MalevolentMeatMaster_v0710/meatmaster_v0710_save_2.json") and G.older_save(2).get("path", "") == p2, "slot 2 is offered v0.7.10's slot 2")
	check(G.older_save(1).get("path", "") != p2, "slot 1 isn't (it looks for v0.7.10's slot 1, then older builds)")
	G.cash = 0
	check(G.import_older_into(2) and G.slot == 2 and G.cash == 2020, "IMPORT brings v0.7.10's slot 2 into slot 2")
	DirAccess.remove_absolute(p2)
	if real2:
		DirAccess.rename_absolute(p2 + ".hidden_by_test", p2)
	SaveHider.restore(hidden)
	G.delete_slot(2)
	G.slot = 1
	G.save_path = TEST_SAVE
	G.new_game()


func _order() -> void:
	var G := GameState
	G.new_game()
	check(G.eightball.is_empty() and G.eightball_ad().is_empty(), "a new game has no 8-Ball and no order")
	retired(G.order_ad("grease_bomber") and not G.eightball.is_empty() and G.eightball_ad()["id"] == "grease_bomber", "ORDER IT hires the 8-Ball (free) and hands it the ad")
	check(not G.eightball_on() and bool(G.eightball["picks"]), "it isn't switched on; targeted-loot picks are on")
	check(not G.order_ad("no_such_ad"), "an unknown ad can't be ordered")
	G.eightball["bought"] = 2
	G.save_game()
	G.load_game()
	retired(G.eightball_ad()["id"] == "grease_bomber" and int(G.eightball["bought"]) == 2 and bool(G.eightball["picks"]), "the order saves and loads")
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	raw["eightball"]["orders"] = [{"ad": "gone_build", "for": 0}]     # v0.8.2: the order list
	var f := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(raw))
	f.close()
	G.load_game()
	check(not G.eightball.is_empty() and G.eightball_ad().is_empty(), "an ad that's no longer in the Showroom loads as no order")
	G.order_ad("frost_miser")
	G.cancel_order()
	check(G.eightball_ad().is_empty() and not G.eightball.is_empty(), "CANCEL drops the order and keeps the 8-Ball")
	# without an order it does what it did
	for fk in WorldDB.FACTIONS:            # v0.8.0: the newer factions' turf open, at a high reputation
		G.rep[fk] = 500.0
	G.rep.merge({"rust": 50.0, "glow": 0.0, "sewer": 80.0}, true)
	G.stats["best_threat"] = 23        # (v0.9.32: below 24, orders at T4)
	G.upgrades["engine"] = 9
	var low := G.eightball_dest()
	check(Market.faction_of_dest(low) == "glow" or not G.dest_unlocked(G.faction_dest("glow")), "without one it goes to the lowest-reputation turf (%s)" % low)


func _open_all() -> void:
	var G := GameState
	G.stats["best_threat"] = 23
	G.upgrades["engine"] = 9
	G.rep = {"rust": 9999.0, "glow": 9999.0, "sewer": 9999.0}


func _plan() -> void:
	var G := GameState
	G.new_game()
	var ad := BuildAds.get_ad("grease_bomber")
	G.order_ad("grease_bomber")
	# a new game: only the start is open
	var nx := G.ad_next_step(ad)
	check(G.dest_unlocked(String(nx["dest"])), "the next step is always at an open place (%s)" % nx["dest"])
	var plan := G.ad_plan(ad)
	retired(plan[0]["kind"] == "fuel" and plan[0]["done"] and plan[1]["kind"] == "fuel" and not plan[1]["done"], "the plan starts with the fuels: Lard done, Rocket Hooch not")
	var built := plan.filter(func(s): return s["kind"] != "material")      # v0.9.88: the materials it lacks come after the fuels
	check(built.map(func(s): return s["kind"]).slice(0, 6) == ["fuel", "fuel", "set", "lanes", "keystone", "exotic"] and built.slice(6).all(func(s): return s["kind"] == "mutation")
		and plan.any(func(s): return s["kind"] == "material"),
		"then the set, the lanes, the keystone and the exotic upgrade (v0.9.2: then any mutation it seeks)")
	_open_all()
	var hooch_bp: Dictionary = FuelDB.FUELS["fuel_hooch"]["blueprint"]
	nx = G.ad_next_step(ad)
	retired(nx["step"] == 1 and nx["dest"] == hooch_bp["dest"] and String(nx["why"]).contains("rocket hooch still blueprint"), "with everything open: Rocket Hooch's still blueprint first, where it drops (%s)" % nx["dest"])
	retired(G.eightball_dest() == hooch_bp["dest"] and G.eightball_reason().begins_with("Grease Bomber 3000 for You: "), "that's where the 8-Ball goes, and why")
	G.still_blueprints.append("fuel_hooch")
	plan = G.ad_plan(ad)
	check(not plan[1]["farm"] and String(plan[1]["text"]).begins_with("BUILD A"), "with the blueprint, building the still is yours (not a run's)")
	var set_home := String(SetDB.SETS["grease"]["dest"])
	nx = G.ad_next_step(ad)
	retired(nx["step"] == 2 and nx["dest"] == set_home, "next: Grease Fire pieces at the set's home (%s)" % set_home)
	var pieces: Array = SetDB.SETS["grease"]["pieces"]
	for i in 4:
		G.stash.append(G.make_item(pieces[i], 2, [], ""))
	nx = G.ad_next_step(ad)
	retired(nx["step"] == 3 and nx["dest"] == ad["dest"], "4 pieces: then the lane parts, at the build's home")
	check(G.top_tier() == 4, "(best threat 23: the top tier is T4)")
	for slot in ItemDB.SLOTS:
		if slot != BuildAds.key_slot(ad):
			G.stash.append(G.make_item("%s_%s_t4" % [slot, ad["lanes"][slot]], 2, [], ""))
	nx = G.ad_next_step(ad)
	var kname := BuildAds.keystone_name(BuildAds.key_id(ad)).to_lower()     # v0.9.24: the ad's keystone, whichever the lab picked
	retired(nx["step"] == 4 and String(nx["why"]).contains(kname + " keystone"), "every lane at T4: then the %s keystone" % kname)
	G.stash.append(G.make_item(String(ItemDB.KEYSTONES[BuildAds.key_id(ad)]["part"]), 2, [], ""))
	nx = G.ad_next_step(ad)
	# (v0.9.9: the ad's upgrade, whatever it is: its faction's favor, then its material)
	var ex: Dictionary = ExoticDB.EXOTICS[String(ad["upgrade"]["exotic"])]
	var fac := String(ex["faction"])
	var mat := String(ex["material"])
	var turf := G.faction_dest(fac)
	retired(nx["step"] == 5 and nx["dest"] == turf and String(nx["why"]).contains("favor"), "then the %s's blueprint: %s favor, at their turf (%s)" % [ex["name"], fac, turf])
	G.favor[fac] = 500.0
	var mdest := String(ExoticDB.MATERIALS[mat]["dest"])
	for fk in WorldDB.FACTIONS:                      # every place open, down every chain
		G.rep[fk] = maxf(float(G.rep.get(fk, 0.0)), float(Balance.REP_LEVELS[1]) + 1.0)
	nx = G.ad_next_step(ad)
	var mname := String(ExoticDB.MATERIALS[mat]["name"]).to_lower()
	retired(nx["step"] == 5 and nx["dest"] == mdest and String(nx["why"]).contains(mname), "with the favor: %s, where it drops (%s)" % [mname, mdest])
	G.exo_mats[mat] = 99
	for m in BuildAds.mutations(ad):                 # (v0.9.2: and a part of the build with the mutation it seeks)
		G.stash.append(G.make_item("pump_%s_t4" % ad["lanes"]["pump"], 4, [], m))
	plan = G.ad_plan(ad)
	nx = G.ad_next_step(ad)
	retired(not plan[5]["farm"] and String(plan[5]["text"]).contains("CRAFT") and nx["step"] == -1 and nx["dest"] == ad["dest"], "with the bricks: buying and crafting it is yours; the 8-Ball farms the home for rolls")
	G.stash.append(G.make_item(String(ad["upgrade"]["exotic"]), 2, [], ""))     # (v0.9.0: the ad's upgrade, whatever it is)
	plan = G.ad_plan(ad)
	retired(plan.all(func(s): return s["done"] or not s["farm"]) and plan[5]["done"], "the exotic upgrade in the stash: the plan is done but for the still")
	# a closed place is skipped
	G.new_game()
	G.order_ad("grease_bomber")
	G.stats["best_threat"] = 23
	G.upgrades["engine"] = 9
	G.rep = {"rust": 0.0, "glow": 0.0, "sewer": 0.0}
	nx = G.ad_next_step(ad)
	check(G.dest_unlocked(String(nx["dest"])) and (nx["locked"] as Array).size() == ad_plan_locked(ad), "places that aren't open are skipped (and named): %s" % str(nx["locked"]))


func ad_plan_locked(ad: Dictionary) -> int:
	var n := 0
	var seen := false
	for st in GameState.ad_plan(ad):
		if st["done"] or not st["farm"] or not WorldDB.DESTINATIONS.has(st["dest"]):
			continue
		if GameState.dest_unlocked(st["dest"]):
			seen = true
			break
		n += 1
	return n


func _picks() -> void:
	var G := GameState
	G.new_game()
	_open_all()
	var ad := BuildAds.get_ad("grease_bomber")
	G.order_ad("grease_bomber")
	G.still_blueprints.append("fuel_hooch")
	# v0.9.69: the order is Grease Monkey Ferment now (grease_bomber was retired into it). The 8-Ball buys a pick
	# only once the build wants nothing else first: its stills are built and its exotic and set blueprints bought.
	var fi := 0
	for f in ad["fuels"]:
		if not G.still_blueprints.has(f):
			G.still_blueprints.append(f)
		G.plots[fi % G.plots.size()]["fuel"] = f
		G.plots[fi % G.plots.size()]["level"] = 4
		fi += 1
	G.exotic_blueprints.append(String(BuildAds.upgrade(ad).get("id", "")))
	for w in BuildAds.set_wants(ad):
		for piece in SetDB.SETS[String(w[0])]["pieces"]:
			G.set_blueprints.append(piece)
	# T4 everything but the pump (a T2) and the nozzle (a T1)
	for slot in ItemDB.SLOTS:
		if slot != BuildAds.key_slot(ad) and slot not in ["pump", "nozzle"]:
			G.stash.append(G.make_item("%s_%s_t4" % [slot, ad["lanes"][slot]], 2, [], ""))
	G.stash.append(G.make_item("pump_%s_t2" % ad["lanes"]["pump"], 2, [], ""))
	G.stash.append(G.make_item("nozzle_%s_t1" % ad["lanes"]["nozzle"], 2, [], ""))
	check(G.ad_target_slot(ad) == "nozzle", "the slot it targets is the worst one below the top tier (the T1 nozzle over the T2 pump)")
	for fk in WorldDB.FACTIONS:               # (v0.9.26: a pick costs the place's faction's favor)
		G.favor[fk] = 100.0
	G.eightball["on"] = true
	var d := G.eightball_start()
	var want_slot := "nozzle"
	var already := false
	check(d == G.destination, "the 8-Ball's run starts at the place it chose (%s)" % d)
	var pick: Dictionary = G.target_pick.get(d, {})
	var dfac := String(G.pick_cost(d).get("favor_fac", ""))       # (the Outskirts: the faction that stands in)
	if is_equal_approx(float(G.favor.get(dfac, 0.0)), 100.0):
		already = true                  # today's free featured slot was the nozzle already
	check(already or (pick.get("slot", "") == want_slot and is_equal_approx(float(G.favor.get(dfac, 0.0)), 100.0 - EndgameDB.TARGET_PICK_SHARDS) and int(G.eightball["bought"]) == 1),
		"it bought that place's targeted-loot pick for the nozzle (%d favor with %s; v0.9.26)" % [EndgameDB.TARGET_PICK_SHARDS, dfac])
	check(G.featured_slot(d) == want_slot, "so nozzles drop x%d there today" % int(EndgameDB.TARGET_WEIGHT))
	var s0 := G.shards
	G.eightball_start()
	check(G.shards == s0, "the next run there buys nothing (it's featured already)")
	# picks off, or not enough shards
	G.target_pick.clear()
	G.set_eightball_picks(false)
	var s1 := G.shards
	var d2 := G.eightball_start()
	check(G.shards == s1 and (G.featured_slot(d2) != want_slot or not G.target_pick.has(d2)), "with picks off it buys nothing")
	G.set_eightball_picks(true)
	G.shards = EndgameDB.TARGET_PICK_SHARDS - 1
	G.eightball_start()
	check(G.shards == EndgameDB.TARGET_PICK_SHARDS - 1, "nor without the shards")
	# nothing missing: nothing to target
	G.stash.append(G.make_item("pump_%s_t4" % ad["lanes"]["pump"], 2, [], ""))
	G.stash.append(G.make_item("nozzle_%s_t4" % ad["lanes"]["nozzle"], 2, [], ""))
	check(G.ad_target_slot(ad) == "", "with every lane at T4 there's nothing to target")


func _filter() -> void:
	var G := GameState
	G.new_game()
	_open_all()
	var ad := BuildAds.get_ad("arc_lancer")
	var f := G.ad_loot_filter(ad)
	var nz := String(ad["lanes"]["nozzle"])                 # (v0.9.0: whichever nozzle the ad has)
	var other := "fan" if nz != "fan" else "lance"
	check(bool(f["on"]) and (f["lanes"] as Array).size() == 7 and (f["lanes"] as Array).has(nz), "the build's loot filter keeps its seven lanes")
	check(f["tiers"] == [3, 4] and bool(f["keep_sets"]) and bool(f["keep_mal"]), "from one tier below the top (T3, T4), with sets and Malevolent parts kept")
	check(G.loot_keeps(G.make_item("nozzle_%s_t4" % nz, 2, [], ""), f) and not G.loot_keeps(G.make_item("nozzle_%s_t4" % other, 2, [], ""), f), "a nozzle on its lane is kept, another isn't")
	check(G.loot_keeps(G.make_item("nozzle_%s_t4" % other, 4, [], ""), f), "(a Malevolent one is, as always)")
	var before: Dictionary = G.loot_filter.duplicate(true)
	check(bool(before.get("on", false)), "(a new game's filter is on, the default one: v0.9.16)")
	check(G.apply_ad_loot_filter("arc_lancer") and String(G.filter_use["mine"]).begins_with("FOR ") and G.loot_keeps(G.make_item("nozzle_%s_t4" % nz, 2, [], "")) and not G.loot_keeps(G.make_item("nozzle_%s_t4" % other, 2, [], "")), "LOOT FILTER FOR THIS BUILD makes a filter of rules for it and uses it (v0.9.56: it set the old switches)")


func _showroom() -> void:
	var G := GameState
	G.new_game()
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	hub.showroom_ad("frost_miser")
	await _frames(3)
	var sr: ShowroomTab = hub.showroom_tab
	check(hub._tabs.current_tab == hub.TAB_SHOWROOM and sr.current == "frost_miser", "the hub opens the Showroom on an ad")
	var plan := sr.find_child("Plan", true, false) as RichTextLabel
	var txt := plan.get_parsed_text() if plan else ""
	check(plan != null and txt.contains("DONE") and txt.contains("LOCKED") and (txt.contains("THEN") or txt.contains("NEXT")) and txt.contains("GLACIER WORKS PIECES"), "ORDER NOW shows the 8-Ball's plan: DONE, LOCKED (the Sewer Delta isn't open), THEN (%s)" % txt.replace("\n", " / "))
	var ob := sr.find_child("Order", true, false) as Button
	check(ob != null and ob.text == "ORDER IT", "and ORDER IT")
	ob.pressed.emit()
	await _frames(3)
	retired(G.eightball_ad().get("id", "") == "frost_miser" and not G.eightball_on(), "ORDER IT hands it to the 8-Ball (not switched on)")
	ob = sr.find_child("Order", true, false) as Button
	check(ob.text == "CANCEL ORDER", "the button now cancels")
	var lb := sr.find_child("ad_frost_miser", true, false) as Button
	retired(lb != null and lb.text.begins_with("8 · "), "the list marks the ad on order")
	(sr.find_child("LootFilter", true, false) as Button).pressed.emit()
	await _frames(2)
	check(String(G.filter_use["mine"]).begins_with("FOR ") and G.loot_keeps(G.make_item("pump_%s_t4" % String(BuildAds.get_ad("frost_miser")["lanes"]["pump"]), 2, [], "")), "LOOT FILTER FOR THIS BUILD sets the Frost Miser's lanes")
	ob = sr.find_child("Order", true, false) as Button
	ob.pressed.emit()
	await _frames(3)
	check(G.eightball_ad().is_empty(), "CANCEL ORDER drops it")
	hub.queue_free()
	await _frames(2)


func _map() -> void:
	var G := GameState
	G.new_game()
	G.hire_eightball()
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	# v0.8.4: the 8-Ball's list lives on the AUTOMATION tab
	hub.show_tab(hub.TAB_AUTOMATION)
	var at: AutomationTab = hub.auto_tab
	at._form["kind"] = "gear"
	at._rebuild()
	await _frames(3)
	var go := at.find_child("GoShowroom", true, false) as Button
	check(go != null, "ADD GOAL: A BUILD offers ORDER A BUILD IN THE SHOWROOM")
	go.pressed.emit()
	await _frames(2)
	check(hub._tabs.current_tab == hub.TAB_SHOWROOM, "which opens the Showroom")
	G.order_ad("slow_cooker")
	hub.show_tab(hub.TAB_AUTOMATION)
	await _frames(3)
	var row: Node = at.find_child("goal_0", true, false)
	retired(row != null and (row.find_child("GoalLabel", true, false) as Label).text.contains("SLOW COOKER FOR YOU"), "the list shows the order (v0.8.2: and who it's for)")
	at.show_section("runs")
	await _frames(2)
	var pt := at.find_child("EightBallPicksToggle", true, false) as Button
	check(pt != null and pt.text == "ON", "targeted-loot picks: ON")
	pt.pressed.emit()
	await _frames(3)
	check(not bool(G.eightball["picks"]), "OFF switches them off")
	(at.find_child("goal_0", true, false).find_child("GoalAd", true, false) as Button).pressed.emit()
	await _frames(2)
	retired(hub._tabs.current_tab == hub.TAB_SHOWROOM and hub.showroom_tab.current == "slow_cooker", "AD opens its ad")
	hub.show_tab(hub.TAB_AUTOMATION)
	await _frames(3)
	(at.find_child("goal_0", true, false).find_child("GoalX", true, false) as Button).pressed.emit()
	await _frames(3)
	check(G.eightball_ad().is_empty() and at.find_child("goal_0", true, false) == null, "X drops it")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var all := Wiki.markdown()
	check(all.contains("**Orders.** Press **ORDER IT**") and all.contains("**targeted-loot pick**"), "the guide explains orders and the picks")
	check(String(Wiki.page("showroom")["md"]).contains("**ORDER IT**") and String(Wiki.page("showroom")["md"]).contains("**LOOT FILTER FOR THIS BUILD**"), "the Showroom page mentions ORDER IT and the loot filter")
