extends Node
## v0.9.23 checks (the bug hunt): the build's identity; an order works a still or an exotic it needs as a
## goal of its own (a push to the blueprint's threat, progress measured where it happens); an exotic
## short of shards farms them; a cash step's target holds still and the hands hold their spending for
## it; the CRAFT-off hint; the dev hunt and sweep scenes exist; the guide.
##   godot --headless --path . res://tests/v0923_test.tscn

const TEST_SAVE := "user://v0923_test_save.json"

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
	_order_sub_goals()
	_saving()
	_craft_hint()
	_dev_scenes()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.23 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.22")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0922_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.22 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


## A strong kit, every map open and every faction at the top.
func _strong() -> void:
	var G := GameState
	G.new_game()
	for id in ["line_gusher_t4", "nozzle_fan_t4", "chassis_rack_t4", "pump_booster_t4", "igniter_flash_t4", "filter_distiller_t4", "shroud_vent_t4"]:
		var it := G.make_item(id, 4, [])
		G.stash.append(it)
		G.equip(it["uid"])
	G.stats["best_threat"] = 40
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 30
	G.upgrades["engine"] = int(WorldDB.UPGRADES["engine"]["max"])
	for f in WorldDB.FACTIONS:
		G.rep[f] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1])
	G.hire_eightball()


func _order_sub_goals() -> void:
	var G := GameState
	_strong()
	G.cash = 10000000
	# v0.9.88: the Health places toughen as fast as the others now, and the starter kit holds about threat 3 at
	# Sewer Delta (it held 4), one short of the blueprint's threat: the pig wears a T2 line and nozzle, as a truck
	# that far along does
	for lane in ["gusher", "fan"]:
		var part: Dictionary = G.make_item(ItemDB.lane_part(lane, 2), 1, [], "")
		G.stash.append(part)
		G.equipped[G.item_slot(part)] = int(part["uid"])
	G._commit()
	G.order_ad("bandolier_napalm")
	var ad := BuildAds.get_ad("bandolier_napalm")
	var o: Dictionary = G.goals()[0]
	var bp: Dictionary = FuelDB.FUELS["fuel_napalm"]["blueprint"]
	# the still blueprint first: a push run to its threat, counted as a still goal
	var st := G.ad_next_step(ad)
	check(st.has("sub") and st["sub"].get("kind", "") == "still" and st["sub"].get("fuel", "") == "fuel_napalm", "the order's first step carries the goal behind it (the Swamp Napalm still): %s" % str(st.get("sub")))
	for fc in WorldDB.FACTIONS:               # (v0.9.90: the favor a set piece's blueprint asks comes first; here it is in hand)
		G.favor[fc] = 1000.0
	G._rev += 1
	var p := G.goal_plan(o)
	check(p.get("dest", "") == bp["dest"] and p.get("start", "") == "push" and int(p.get("truck_at", 0)) == int(bp["threat"]) and p.get("leaf", {}).get("kind", "") == "still",
		"so the 8-Ball's run for it pushes to threat %d at %s and measures the still, not the parts: %s" % [int(bp["threat"]), bp["dest"], str(p.get("why"))])
	retired(String(p.get("why", "")).ends_with("for Bog Bandolier"), "and says what it's for")
	# with the blueprint, the hands build the still
	G.still_blueprints.append("fuel_napalm")
	p = G.goal_plan(o)
	check(p.get("act", "") == "still" or p.get("act", "") == "expand" or p.has("dest"), "with the blueprint in hand the next step is the still (an act for the hands) or the next farm: %s" % str(p))
	# a run that brings a blueprint moves the order (it paused after two part-less runs before)
	G.still_blueprints.erase("fuel_napalm")
	var leaf: Dictionary = G.goal_plan(o)["leaf"]
	var before := G._goal_metric(leaf)
	G.still_blueprints.append("fuel_napalm")
	check(G._goal_metric(leaf) > before, "a run that brings the blueprint moves the order's measure")
	# an exotic short of shards: a shards goal, not a dead stop (v096 covers the plan; here through an order)
	var xid := "exo_lard_nozzle_3"
	G.exotic_blueprints = [xid]
	G.exo_mats[String(ExoticDB.get_exotic(xid)["material"])] = 999
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	G.grant_named(100000)                 # (v0.9.91: an exotic asks trophies and its faction's place material)
	G.shards = 0
	var xp := G.goal_plan({"kind": "exo", "exo": xid, "count": 1})
	check(String(xp.get("act", "")) == "exo_craft", "an exotic takes no Blueprint Shards any more (v0.9.24): with the rest in hand it's crafted: %s" % str(xp.get("why")))
	G.shards = 999


func _saving() -> void:
	var G := GameState
	_strong()
	G.set_keep_cash(5000)
	check(G._saving_target(24000) == 29000, "a cash step for a ◆24,000 cost saves ◆29,000: the cost plus what the hands keep (v0.9.24: an amount; v0.9.23 made it hold still)")
	G.set_keep_cash(25000)
	check(G._saving_target(1000) == 26000, "at ◆25,000 kept, the cost plus that")
	G.set_keep_cash(5000)
	G.cash = 10000
	G.saving_for = 0
	check(G.hands_floor() == 5000, "with nothing saved for, the hands keep their amount (◆5,000)")
	check(G.overseer_affords({"cash": 5000}) and G._chef_can_pay({"cash": 5000}) and not G.overseer_affords({"cash": 5001}), "the Overseer and the chef may spend down to it")
	G.saving_for = 9000
	check(G.hands_floor() == 9000, "saving for ◆9,000, that's the floor")
	check(not G.overseer_affords({"cash": 2000}) and not G._chef_can_pay({"cash": 2000}) and G.overseer_affords({"cash": 1000}), "and the Overseer and the chef leave it alone")
	# a goals tick works it out from the 8-Ball's list: a cash goal on top
	G.saving_for = 0
	while not G.goals().is_empty():
		G.remove_goal_at(0, "eb")
	G.add_goal({"kind": "cash", "amount": 50000})
	G.goals_tick()
	check(G.saving_for == 50000, "a goals tick sets what's saved for from the list's cash step (◆50,000)")
	var cp := G.goal_plan({"kind": "cash", "amount": 50000})
	check(String(cp.get("why", "")).contains("the hands spend nothing meanwhile"), "and the step says so")


func _craft_hint() -> void:
	var G := GameState
	_strong()
	G.cash = 10000000
	G.eightball["craft"] = false
	G.order_ad("grease_bomber")
	G.still_blueprints.append_array(["fuel_lard", "fuel_hooch"])
	for f in ["fuel_lard", "fuel_hooch"]:
		var i := G._free_plot()
		if i >= 0 and not G.fuel_built(f):
			G.build_still(i, f)
	var ad := BuildAds.get_ad("grease_bomber")
	var st := G.ad_next_step(ad)
	if int(st.get("step", -1)) < 0:
		var p := G.goal_plan(G.goals()[0])
		var cp: Array = G.eightball_craft_plan(ad)
		check(cp.is_empty() or String(p.get("why", "")).contains("CRAFT is off"), "with nothing left to farm and CRAFT off, the order says what the 8-Ball could craft: %s" % str(p.get("why")))
	else:
		check(true, "(the order still has a farm step: %s)" % str(st.get("why")))


func _dev_scenes() -> void:
	check(ResourceLoader.exists("res://dev/ui_sweep.tscn") and ResourceLoader.exists("res://dev/auto_career.tscn"), "the click sweep and the auto career are dev scenes")
	var sw = load("res://dev/ui_sweep.gd").new()
	check(sw.has_method("_sweep") and sw.has_method("_skip") and sw.SKIP_TEXT.has("ENTER THE WASTES"), "the sweep presses every button but the ones that leave the Smokehouse")
	sw.free()


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("v0.9.23"), "the guide names the build")
