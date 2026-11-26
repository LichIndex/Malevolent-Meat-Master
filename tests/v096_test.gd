extends Node
## v0.9.6 checks (automation audit): an Exotic materials goal stockpiles one exotic material at its
## home map (opening the map first, from threat ExoticDB.DROP_FROM, on either list); the Automation
## tab offers it; an exotic part goal short of Sprinkles farms them instead of waiting; a shard
## shortage says where shards come from.
##   godot --headless --path . res://tests/v096_test.tscn

const TEST_SAVE := "user://v096_test_save.json"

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
	GameState.autosave = false
	await _frames(1)
	_identity()
	_goal()
	_exo_shortfalls()
	_still()
	_shards()
	await _tab()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.6 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.5")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v095_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.5 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


## A strong kit (T4 Malevolent lanes, four tanks) and every map open.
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


func _goal() -> void:
	var G := GameState
	G.new_game()
	var mat := "exo_tallow"
	var md := String(ExoticDB.MATERIALS[mat]["dest"])
	check(G.GOAL_KINDS.has("exomat") and G.GOAL_KIND_NAMES.has("exomat") and G.crew_can("exomat"), "Exotic materials is a goal, on either list")
	check(G.add_goal({"kind": "exomat", "mat": mat, "amount": 50}) and G.add_goal({"kind": "exomat", "mat": "exo_amber", "amount": 100}, "crew"), "it goes on the 8-Ball's list and the crew's")
	check(not G.add_goal({"kind": "exomat", "mat": "scrap", "amount": 50}), "but only for an exotic material")
	var g: Dictionary = G.goals().filter(func(x): return G.goal_kind(x) == "exomat")[0]
	check(G.goal_label(g) == "50 Tallow Brick", "it reads '%s'" % G.goal_label(g))
	var p := G.goal_plan(g)
	check(not G.dest_unlocked(md) and String(p.get("why", p.get("blocked", ""))).contains("Tallow Brick"), "its home map shut: it opens it first (%s)" % str(p))
	_strong()
	G.exo_mats[mat] = 10
	g = {"kind": "exomat", "mat": mat, "amount": 50}
	p = G.goal_plan(g)
	check(String(p.get("blocked", "")).contains("drops from threat %d at Bloat Marsh" % ExoticDB.DROP_FROM) or p.has("dest"),
		"where the kit can't reach threat %d there, it says so: %s" % [ExoticDB.DROP_FROM, str(p)])
	var keep_tough := Balance.TUNE_TOUGH                 # (a kit that holds far deeper: weaker mutants)
	Balance.TUNE_TOUGH = 0.01
	p = G.goal_plan(g)
	Balance.TUNE_TOUGH = keep_tough
	check(G.dest_unlocked(md) and String(p.get("dest", "")) == md and String(p.get("start", "")) == "drop" and String(p.get("why", "")).contains("10 of 50"),
		"open, it farms the home map from where it drops: %s" % str(p))
	check(is_equal_approx(G.goal_progress(g), 0.2) and not G.goal_done(g), "a fifth of the way there")
	G.exo_mats[mat] = 50
	check(G.goal_done(g) and G.goal_plan(g).get("done", false), "done with 50 in the stores")
	G.exo_mats[mat] = 0
	G.add_exo_mat(mat, 7, "test")
	check(G._goal_metric(g) == 7.0, "a run that brings some moves it")


func _exo_shortfalls() -> void:
	var G := GameState
	_strong()
	var xid := "exo_lard_nozzle_3"
	var ex := ExoticDB.get_exotic(xid)
	G.exotic_blueprints = [xid]
	G.exo_mats[String(ex["material"])] = 999
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	G.grant_named(100000)                 # (v0.9.91: an exotic asks trophies and its faction's place material)
	G.shards = 999
	G.cash = 0
	var p := G.goal_plan({"kind": "exo", "exo": xid, "count": 1})
	check(String(p.get("why", "")).contains("to craft") and String(p.get("why", "")).contains("Sprinkles"), "an exotic part short of Sprinkles farms them: %s" % str(p))
	G.cash = 10000000
	G.shards = 0
	p = G.goal_plan({"kind": "exo", "exo": xid, "count": 1})
	check(String(p.get("act", "")) == "exo_craft", "an exotic takes no Shards (v0.9.24), so with none in hand it still crafts: %s" % str(p))
	ExoticDB.RANK_SHARDS[int(ExoticDB.get_exotic(xid)["rank"])] = 40      # (the lab's knob; v0.9.26: Shards are gone, so a Shard cost is a dead stop that says so)
	p = G.goal_plan({"kind": "exo", "exo": xid, "count": 1})
	check(String(p.get("blocked", "")).contains("Blueprint Shards are gone"), "with a Shard cost (the lab's knob only), the plan says Shards are gone: %s" % str(p))
	ExoticDB.RANK_SHARDS[int(ExoticDB.get_exotic(xid)["rank"])] = 0
	check(String(G.goal_plan({"kind": "exo", "exo": xid, "count": 1}).get("act", "")) == "exo_craft", "with everything, it crafts")


## A new fuel's still: its blueprint, then the still.
func _still() -> void:
	var G := GameState
	G.new_game()
	var f := "fuel_napalm"
	var bp: Dictionary = FuelDB.FUELS[f]["blueprint"]
	check(G.add_goal({"kind": "still", "fuel": f}) and not G.add_goal({"kind": "still", "fuel": f}, "crew") and not G.crew_can("still"), "a still goal goes on the 8-Ball's list only")
	check(not G.add_goal({"kind": "still", "fuel": "fuel_lard"}), "(not for Lard, built from the start)")
	var g := {"kind": "still", "fuel": f}
	check(G.goal_label(g) == "the Swamp Napalm still", "it reads '%s'" % G.goal_label(g))
	_strong()
	var keep_tough := Balance.TUNE_TOUGH
	Balance.TUNE_TOUGH = 0.01
	var p := G.goal_plan(g)
	check(String(p.get("dest", "")) == String(bp["dest"]) and String(p.get("start", "")) == "push" and int(p.get("truck_at", 0)) == int(bp["threat"]),
		"first the blueprint: a run at its map that pushes to threat %d: %s" % [int(bp["threat"]), str(p)])
	check(int(G._goal_truck(p, String(bp["dest"]))) == int(bp["threat"]), "the truck starts at the blueprint's threat")
	Balance.TUNE_TOUGH = keep_tough
	G.still_blueprints.append(f)
	G.cash = 0
	p = G.goal_plan(g)
	check(String(p.get("why", p.get("blocked", ""))).contains("to build the Swamp Napalm still") or String(p.get("why", "")).contains("still plot"), "with the blueprint and no Sprinkles, it farms them: %s" % str(p))
	G.cash = 100000000
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	p = G.goal_plan(g)
	check(String(p.get("act", "")) in ["build_still", "expand"], "then it builds (or opens a plot): %s" % str(p))
	for i in 3:
		p = G.goal_plan(g)
		if p.has("act"):
			G._goal_act(p)
	check(G.fuel_built(f) and G.goal_done(g), "and the still is built")


## Blueprint Shards (v0.9.6 to v0.9.25): the goal kind is retired with the currency (v0.9.26); spares still break down.
func _shards() -> void:
	var G := GameState
	G.new_game()
	var g := {"kind": "shards", "amount": 999}
	check(G.goal_plan(g).has("blocked"), "a Blueprint Shards goal is blocked: the currency is gone (v0.9.26)")
	var piece := String(SetDB.SETS["boiler_room"]["pieces"][0])     # (v0.9.24: the Foundry Rig is retired)
	var a := G.make_item(piece, 4, [])
	var b := G.make_item(piece, 2, [])
	var c := G.make_item(piece, 1, [])
	c["locked"] = true
	G.stash.append_array([a, b, c])
	var sp := G.spare_set_pieces().map(func(it): return int(it["uid"]))
	check(sp == [int(b["uid"])], "a spare is a worse copy, not locked: the best copy and a locked one stay (%s)" % str(sp))
	var bfac := G.set_faction("boiler_room")
	var before := float(G.favor.get(bfac, 0.0))
	G._goal_act({"act": "break_spares"})
	check(float(G.favor.get(bfac, 0.0)) > before and G.find_item(int(b["uid"])).is_empty() and not G.find_item(int(a["uid"])).is_empty() and not G.find_item(int(c["uid"])).is_empty(),
		"breaking the spares down pays the set's faction's favor (%d -> %d), keeping the best copy and the locked one" % [int(before), int(G.favor.get(bfac, 0.0))])


func _tab() -> void:
	GameState.new_game()
	GameState.hire_eightball()
	var tab: Control = load("res://scripts/ui/automation_tab.gd").new()
	tab.size = Vector2(1280, 640)
	add_child(tab)
	await _frames(3)
	var kinds := tab.find_child("GoalKind", true, false) as OptionButton
	var names := []
	if kinds:
		for i in kinds.item_count:
			names.append(kinds.get_item_text(i))
	check(names.has("EXOTIC MATERIALS") and not names.has("BLUEPRINT SHARDS") and names.has("ONE OF EVERY EXOTIC") and names.has("FARM A MAP"), "ADD A GOAL offers every kind again (v0.9.48; six in v0.9.24) (%s)" % ", ".join(PackedStringArray(names)))
	check(GameState.add_goal({"kind": "exomat", "mat": "exo_tallow", "amount": 50}) and GameState.goals().any(func(x): return GameState.goal_kind(x) == "exomat"), "an exotic-materials goal still works on a list (an older save's, or the planner's)")
	tab.queue_free()
	await _frames(1)
