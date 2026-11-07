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
	check(dir == "MalevolentMeatMaster_v096" and GameState.SAVE_PATH == "user://meatmaster_v096_save.json", "v0.9.6 keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[0]
	check(str(e[0]) == "v0.9.5" and str(e[2]) == "meatmaster_v095_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.5 save is offered first, slot by slot")
	check(Wiki._version() == "v0.9.6", "the guide is for v0.9.6")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with("v0.9.6"), "the main menu says v0.9.6")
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
	var xid := "exo_lard_nozzle_1"
	var ex := ExoticDB.get_exotic(xid)
	G.exotic_blueprints = [xid]
	G.exo_mats[String(ex["material"])] = 999
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	G.shards = 999
	G.cash = 0
	var p := G.goal_plan({"kind": "exo", "exo": xid, "count": 1})
	check(String(p.get("why", "")).contains("to craft") and String(p.get("why", "")).contains("Sprinkles"), "an exotic part short of Sprinkles farms them: %s" % str(p))
	G.cash = 10000000
	G.shards = 0
	p = G.goal_plan({"kind": "exo", "exo": xid, "count": 1})
	check(String(p.get("blocked", "")).contains("Blueprint Shards") and String(p.get("blocked", "")).contains("break down"), "short of shards, it says where they come from: %s" % str(p))
	G.shards = 999
	check(String(G.goal_plan({"kind": "exo", "exo": xid, "count": 1}).get("act", "")) == "exo_craft", "with everything, it crafts")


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
	check(names.has("EXOTIC MATERIALS"), "ADD A GOAL offers EXOTIC MATERIALS (%s)" % ", ".join(PackedStringArray(names)))
	tab.set("_form", (tab.get("_form") as Dictionary).merged({"kind": "exomat"}, true))
	tab.call("_rebuild")
	await _frames(3)
	var mats := tab.find_child("GoalExoMat", true, false) as OptionButton
	check(mats != null and mats.item_count == ExoticDB.MAT_ORDER.size() and mats.get_item_text(0).contains("(BLOAT MARSH)"), "with each material and its home map")
	var add := tab.find_child("GoalAdd", true, false) as Button
	if add:
		add.pressed.emit()
	await _frames(2)
	check(GameState.goals().any(func(x): return GameState.goal_kind(x) == "exomat"), "and ADD puts it on the list")
	tab.queue_free()
	await _frames(1)
