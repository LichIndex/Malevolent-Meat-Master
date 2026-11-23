extends Node
## v0.9.48 checks (the 8-Ball's instructions): FARM, a part hunt and a keystone as instructions; an
## instruction's own start, truck call, kit and loot filter; weights and TOP FIRST; "only when";
## the standing instruction; the new stops; the numbers that were fixed; programs; the preview.
##   godot --headless --path . res://tests/v0948_test.tscn

var passed := 0
var failed := 0
var G: Node


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	G = GameState
	G.save_path = "user://v0948_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 948, "the build is v0.9.48 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.47"), "a v0.9.47 save is offered")
	check(Wiki.markdown().contains("The 8-Ball's instructions"), "the guide has the instructions")
	_kinds()
	_settings()
	_order_of_work()
	_stops_and_numbers()
	_programs()
	_ui()
	print("v0.9.48 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _fresh() -> String:
	G.new_game()
	G.stats["best_threat"] = 23
	G.upgrades["engine"] = 9
	G.rep = {"rust": 9999.0, "glow": 9999.0, "sewer": 9999.0}
	G.hire_eightball()
	var open: Array = WorldDB.DEST_ORDER.filter(func(d): return G.dest_unlocked(d))
	return String(open[0])


func _kinds() -> void:
	var d := _fresh()
	check(G.add_goal({"kind": "farm", "dest": d}), "FARM goes on the list")
	var farm: Dictionary = G.goals()[0]
	var p: Dictionary = G.goal_plan(farm, 0, false)
	check(String(p.get("dest", "")) == d and not G.goal_done(farm), "it runs that map and is never done by itself")
	check(not G.add_goal({"kind": "farm", "dest": "nowhere"}), "not a map that doesn't exist")
	check(not G.crew_can("farm") and not G.crew_can("hunt") and not G.crew_can("key"), "the three new kinds are the 8-Ball's")
	var conds := [LootRules.cond("tier", [4, 5])]
	check(G.add_goal({"kind": "hunt", "conds": conds, "count": 2}), "a part hunt goes on the list")
	var hunt: Dictionary = G.goals()[1]
	# v0.9.88: no part drops, so a hunt has nothing to hunt and says so (under the old rule it has a place to go)
	check(G.goal_label(hunt).begins_with("hunt 2") and String(G.goal_plan(hunt, 0, false).get("blocked", "")).contains("no part drops"), "it has a name, and says there is nothing to hunt")
	Balance.PART_DROPS = 1
	G.memo_end()
	check(G._goal_plan(hunt, 0, false).has("dest"), "(with part drops switched back on it has a place to go)")
	Balance.PART_DROPS = 0
	G._eb_run = true
	G._run_goal = hunt
	var lane := String(ItemDB.ARCHETYPES.keys()[0])
	var t4: Dictionary = G.make_item(ItemDB.lane_part(lane, 4), 2, [], "")
	var t1: Dictionary = G.make_item(ItemDB.lane_part(lane, 1), 2, [], "")
	G._loot_came_home([t4, t1])
	check(int(hunt["got"]) == 1, "a kept part the rule matches counts, one it doesn't match does not ")
	hunt["got"] = 1
	check(is_equal_approx(G.goal_progress(hunt), 0.5) and not G.goal_done(hunt), "half way")
	hunt["got"] = 2
	check(G.goal_done(hunt), "done at the count")
	G._eb_run = false
	G._run_goal = {}
	check(not G.add_goal({"kind": "hunt", "conds": [], "count": 2}), "a hunt needs a rule")
	var kid := String(ItemDB.KEYSTONES.keys()[0])
	check(G.add_goal({"kind": "key", "key": kid}), "a named keystone goes on the list")
	var key: Dictionary = G.goals().back()
	check(not G.goal_done(key) and G.goal_plan(key, 0, false).has("dest"), "not owned: it goes looking")
	G.stash.append(G.make_item(String(ItemDB.KEYSTONES[kid]["part"]), 2, [], ""))
	check(G.goal_done(key), "owned: done")
	check(not G.add_goal({"kind": "key", "key": "nope"}), "not a keystone that doesn't exist")
	for k in ["mats", "favor", "exomat", "contract", "shards"]:
		check(k in G.GOAL_KINDS, "%s can be added" % k)


func _settings() -> void:
	var d := _fresh()
	G.add_goal({"kind": "farm", "dest": d, "set": {"start": "3", "truck": 0, "filter": "NOPE", "junk": 1}, "weight": 3, "when": [{"k": "cash", "op": ">", "v": 500}, {"k": "bogus"}]})
	var g: Dictionary = G.goals()[0]
	check(String(g["set"]["start"]) == "3" and int(g["set"]["truck"]) == 0 and not g["set"].has("junk"), "an instruction carries its own settings (unknown ones dropped)")
	check(int(g["weight"]) == 3 and (g["when"] as Array).size() == 1, "and a weight and a condition")
	check(G.goal_set_text(g).contains("start 3") and G.goal_set_text(g).contains("weight 3"), "said in words")
	G.cash = 0
	check(String(G.goal_plan(g, 0, false).get("blocked", "")).begins_with("only when"), "the condition is false: it waits")
	check(G.goal_when_blocked(g).contains("Sprinkles over"), "and says what for")
	G.cash = 1000
	check(G.goal_plan(g, 0, false).has("dest"), "true: it runs")
	G.set_goal_when(g, [])
	check(not g.has("when"), "the condition comes off")
	# its start and truck call on a run
	G.eightball["on"] = true
	var dest: String = G.eightball_start()
	check(dest == d, "the 8-Ball starts the farm")
	check(G.run_start_threat(d) == clampi(3, 0, G.start_dial_max(d)), "at the start it was told (capped by the dial)")
	check(is_equal_approx(G.run_truck_at(d), 0.0), "with its own truck call")
	G._goal_after_run({"dest": d, "extracted": true})
	check(G._eb_truck_set < -1.0, "the truck call is the global one again after the run")
	G.set_goal_setting(g, "start", "high")
	G.eightball["on"] = true
	G.eightball_start()
	check(G.run_start_threat(d) == G.start_dial_max(d), "HIGH is the top of the dial")
	G._goal_after_run({"dest": d, "extracted": true})
	G.set_goal_setting(g, "start", "")
	G.set_goal_setting(g, "truck", -2)
	check(not g.has("set") or not g["set"].has("start"), "settings come off")
	# its loot filter
	G.add_ready_filter("tier")
	var fname := String(G.all_filters().back()["name"])
	G.set_goal_setting(g, "filter", fname)
	G._eb_run = true
	G._run_goal = g
	check(String(G.filter_for("eb").get("name", "")) == fname, "its runs use its own loot filter")
	G._run_goal = {}
	check(String(G.filter_for("eb").get("name", "")) != fname or String(G.filter_use.get("eb", "")) == fname, "other runs use the 8-Ball's")
	G._eb_run = false
	# its kit
	var worn: Dictionary = G.equipped.duplicate()
	G.save_loadout("FARMKIT")
	var slot := String(G.equipped.keys()[0])
	var spare: Dictionary = G.make_item(String(G.find_item(int(G.equipped[slot]))["base"]), 3, [], "")
	G.stash.append(spare)
	G.equipped[slot] = int(spare["uid"])
	G.set_goal_setting(g, "loadout", "FARMKIT")
	G.eightball["on"] = true
	G.eightball_start()
	check(int(G.equipped[slot]) == int(worn[slot]), "its saved loadout goes on for the run")
	G._goal_after_run({"dest": d, "extracted": true})
	check(int(G.equipped[slot]) == int(spare["uid"]), "and what you wore goes back on after")


func _order_of_work() -> void:
	var d := _fresh()
	G.add_goal({"kind": "farm", "dest": d, "weight": 2})
	G.add_goal({"kind": "cash", "amount": 999999999})
	var a: Dictionary = G.goals()[0]
	var b: Dictionary = G.goals()[1]
	var seen := []
	for i in 6:
		G.eightball["rr"] = i
		seen.append(G.goal_kind(G.active_goal("eb")))
	check(seen == ["farm", "farm", "cash", "farm", "farm", "cash"], "IN TURN, a weight of 2 takes two turns (%s)" % str(seen))
	G.set_eightball_opt("mode", "top")
	seen = []
	for i in 3:
		G.eightball["rr"] = i
		seen.append(G.goal_kind(G.active_goal("eb")))
	check(seen == ["farm", "farm", "farm"], "TOP FIRST: always the highest that can move")
	G.set_goal_when(a, [{"k": "cash", "op": ">", "v": 1e12}])
	check(is_same(G.active_goal("eb"), b), "one that waits is passed over")
	check(G.eightball_preview(3).size() == 3 and String(G.eightball_preview(3)[0]["label"]) == G.goal_label(b), "the preview shows what comes next")
	# "after": waits for another instruction to leave the list
	G.set_goal_when(a, [{"k": "after", "v": G._goal_key(b)}])
	check(G.goal_when_blocked(a) != "", "AFTER another instruction: waits while it is on the list")
	G.goals().erase(b)
	check(G.goal_when_blocked(a) == "", "and runs once it is gone")
	# the standing instruction
	G.goals().clear()
	check(G.set_fallback({"kind": "farm", "dest": d}), "a standing instruction")
	G.eightball["on"] = true
	check(G.eightball_start() == d and G.goal_kind(G._run_goal) == "farm", "with an empty list the 8-Ball does it")
	G._goal_after_run({"dest": d, "extracted": true})
	check(G.eightball_preview(5).size() == 1, "and the preview says so")
	G.set_fallback({})
	check((G.eightball["fallback"] as Dictionary).is_empty(), "cleared")


func _stops_and_numbers() -> void:
	var d := _fresh()
	check(G.eb_num("fail_runs") == 2 and G.eb_num("fail_pause_min") == 20 and G.eb_num("death_runs") == 2 and G.eb_num("death_drop") == 1, "the numbers start where they were fixed")
	G.set_eightball_opt("fail_runs", 3)
	G.set_eightball_opt("fail_pause_min", 5)
	check(G.eb_num("fail_runs") == 3 and G.eb_num("fail_pause_min") == 5, "and can be set")
	G.eightball["fail_runs"] = 77
	check(G.eb_num("fail_runs") == 2, "a number off the list falls back")
	G.add_goal({"kind": "cash", "amount": 999999999})
	var g: Dictionary = G.goals()[0]
	G._pause_goal(g, "test")
	check(absf(float(g["paused_until"]) - G.now() - 300.0) < 2.0, "a pause lasts the minutes you set")
	# minutes
	G.set_eightball(true)
	G.set_eightball_opt("stop_mins", 15)
	G.eightball["on_since"] = G.now() - 16 * 60
	check(G._eb_stops(true) and not G.eightball_on(), "STOP AFTER 15 MINUTES stops it")
	G.set_eightball_opt("stop_mins", 0)
	# a notable drop
	G.set_eightball(true)
	G.set_eightball_opt("stop_drop", true)
	var kid := String(ItemDB.KEYSTONES.keys()[0])
	G._loot_came_home([G.make_item(String(ItemDB.KEYSTONES[kid]["part"]), 2, [], "")])
	check(G._eb_stops(true) and not G.eightball_on() and G.eb_notice.contains("came home"), "a keystone coming home stops it")
	G.set_eightball(true)
	check(not G._eb_stops(true) and G.eightball_on(), "nothing notable: it carries on")
	G.set_eightball_opt("stop_drop", false)
	# an instruction finishing
	G.goals().clear()
	G.add_goal({"kind": "cash", "amount": 100000})
	G.set_eightball_opt("stop_goal", true)
	G.set_eightball(true)
	G.cash = 200000
	G.bank_run({"dest": d, "extracted": true, "salvage": [], "raw": {}})
	check(not G.eightball_on() and G.goals().is_empty(), "STOP WHEN AN INSTRUCTION FINISHES stops it")


func _programs() -> void:
	var d := _fresh()
	G.add_goal({"kind": "farm", "dest": d, "set": {"start": "comfort"}, "weight": 2})
	G.add_goal({"kind": "cash", "amount": 5000000})
	G.set_eightball_opt("mode", "top")
	G.save_program("night shift")
	check((G.eightball["programs"] as Array).size() == 1 and String(G.eightball["programs"][0]["name"]) == "NIGHT SHIFT", "a program is saved under a name")
	var text: String = G.program_to_text()
	G.goals().clear()
	G.set_eightball_opt("mode", "turn")
	check(G.load_program("NIGHT SHIFT") and G.goals().size() == 2 and String(G.eightball["mode"]) == "top", "loading it puts the list and the order of work back")
	check(String(G.goals()[0]["set"]["start"]) == "comfort" and int(G.goals()[0]["weight"]) == 2, "with each instruction's settings")
	check(not G.load_program("NOPE"), "not one that isn't there")
	G.goals().clear()
	check(text.begins_with("MMM-PROGRAM:") and G.program_from_text(text) == 2 and G.goals().size() == 2, "a program copies and pastes as text")
	check(G.program_from_text("rubbish") == -1, "rubbish is refused")
	G.remove_program("NIGHT SHIFT")
	check((G.eightball["programs"] as Array).is_empty(), "removed")
	# it survives a save
	G.save_program("KEEP")
	G.set_fallback({"kind": "farm", "dest": d})
	G.save_game()
	var n: int = G.goals().size()
	G.load_game()
	check(G.goals().size() == n and (G.eightball.get("programs", []) as Array).size() == 1 and G.goal_kind(G.eightball.get("fallback", {})) == "farm", "the list, the programs and the standing instruction survive a save")
	check(String(G.goals()[0].get("set", {}).get("start", "")) == "comfort", "so do an instruction's settings")
	# the log is tagged
	G._eb_run = true
	G._run_goal = G.goals()[0]
	G._auto_log("EIGHTBALL", "went out")
	check(String(G.auto_log.back()["text"]).begins_with("[farm "), "the log says which instruction a run was for")
	G._eb_run = false
	G._run_goal = {}


func _ui() -> void:
	var d := _fresh()
	G.add_goal({"kind": "farm", "dest": d})
	var tab = load("res://scripts/ui/automation_tab.gd").new()
	add_child(tab)
	tab._rebuild()
	check(tab.find_child("SetStart", true, false) != null and tab.find_child("SetTruck", true, false) != null and tab.find_child("SetLoadout", true, false) != null
		and tab.find_child("SetFilter", true, false) != null and tab.find_child("SetWhen", true, false) != null and tab.find_child("SetWeight", true, false) != null, "an instruction's card has its settings")
	(tab.find_child("SetStart", true, false) as Button).pressed.emit()
	check(String(G.goals()[0].get("set", {}).get("start", "")) == "high", "pressing START goes to HIGH")
	check(tab.find_child("GoalFallback", true, false) != null, "the form can make a standing instruction")
	for k in ["farm", "hunt", "key", "mats", "contract"]:
		tab._form["kind"] = k
		tab._rebuild()
		check(tab.find_child("GoalKind", true, false) != null, "the form builds for %s" % k)
	tab.show_section("runs") if tab.has_method("show_section") else null
	tab._rebuild()
	check(tab.find_child("EbMode", true, false) != null and tab.find_child("EbStopGoal", true, false) != null and tab.find_child("Eb_fail_runs", true, false) != null
		and tab.find_child("ProgramSave", true, false) != null and tab.find_child("Preview_0", true, false) != null, "RUNS has the order of work, the stops, the numbers, programs and the preview")
	tab.queue_free()
