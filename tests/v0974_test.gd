extends Node
## v0.9.74 (fixes from the v0.9.72 logs): an order for Malevolent parts is not farmed where they cannot drop; no
## "One exotic at a time" note about a kit nobody wore; one "Sauce ready" note for pots that finish together;
## the 8-Ball's log line carries the career's run number.
##   godot --headless --path . res://tests/v0974_test.tscn

const TEST_SAVE := "user://v0974_test_save.json"
var passed := 0
var failed := 0
var notes: Array = []


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	G.new_game()
	G.set_kit_hands("off")                        # (v0.9.81: with the hands on the kit an order's rolls are bought, not farmed; this is the farming)
	G.notify.connect(func(text, _c): notes.append(String(text)))

	# the sauces
	var rid: String = WorldDB.RECIPES.keys()[0]
	var nm := String(WorldDB.RECIPES[rid]["name"])
	G.pots = []
	for i in 5:
		G.pots.append({"recipe": rid, "taste": [1.0, 0.0, 1.0], "portions": 1, "value_mult": 1.0, "end": 10.0})
	notes.clear()
	var s0 := G.sauces.size()
	G._tick_systems(1.0, 100.0)
	check(G.sauces.size() == s0 + 5 and notes.filter(func(n): return n.begins_with("Sauce ready")) == ["Sauce ready: %s (5 pots)" % nm], "five pots that finish together are one note (%s)" % str(notes.filter(func(n): return n.begins_with("Sauce ready"))))
	G.pots = [{"recipe": rid, "taste": [1.0, 0.0, 1.0], "portions": 1, "value_mult": 1.0, "end": 10.0}]
	notes.clear()
	G._tick_systems(1.0, 120.0)
	check(notes.filter(func(n): return n.begins_with("Sauce ready")).is_empty() and G.sauces.size() == s0 + 6, "the same sauce again within a minute: made, not announced")
	G.pots = [{"recipe": rid, "taste": [1.0, 0.0, 1.0], "portions": 1, "value_mult": 1.0, "end": 10.0}]
	G._tick_systems(1.0, 100.0 + GameState.SAUCE_NOTE_EVERY + 1.0)
	check(notes.filter(func(n): return n.begins_with("Sauce ready")) == ["Sauce ready: %s (2 pots)" % nm], "a minute on, one note counts what was made meanwhile")

	# a kit priced on paper says nothing
	var a: Dictionary = G.make_item("exo_fryer_shroud_1", 4, [])
	var b: Dictionary = G.make_item("exo_lard_line_3", 4, [])
	G.stash.append(a)
	G.stash.append(b)
	G.equip(int(a["uid"]))
	notes.clear()
	G.exo_taken_off = []
	var eq := G.equipped.duplicate()
	eq["line"] = int(b["uid"])
	var before := G.equipped.duplicate()
	var pw := G._power_with(eq, G.tanks)
	check(pw > 0.0 and notes.filter(func(n): return n.begins_with("One exotic")).is_empty() and G.exo_taken_off.is_empty() and G.equipped == before and not G._on_paper,
		"pricing a kit with two exotics on it says nothing and changes nothing on the gun")
	G.plan_best_power()
	check(notes.filter(func(n): return n.begins_with("One exotic")).is_empty(), "nor does EQUIP BEST's plan")
	G.equip(int(b["uid"]))
	check(not G.is_equipped(int(a["uid"])) and G.is_equipped(int(b["uid"])), "putting a second exotic on for real still takes the first one off")

	# an order for Malevolent parts
	var id := G.new_custom_ad(String(BuildAds.all()[0]["id"]))
	check(is_zero_approx(G.order_drop_floor(G.custom_ad(id))), "an order that asks for no quality: its parts drop anywhere")
	G.set_custom_field(id, "qmin", 3)
	check(is_zero_approx(G.order_drop_floor(G.custom_ad(id))), "Mutated or better: anywhere")
	G.set_custom_field(id, "qmin", 4)
	# v0.9.84: a quality an order asks for is bought (rolls are bought for every build), so no run has to stay deep for it
	check(is_zero_approx(G.order_drop_floor(G.custom_ad(id))) and G.salvage_max_quality(21.0) < 4 and G.salvage_max_quality(21.5) == 4,
		"Malevolent: bought, not farmed, so the order asks for no depth (salvage is Malevolent only past threat %d)" % EndgameDB.INFESTED_FROM)
	# the truck is not called under it
	G.remote_truck = 12.0
	G._eb_run = true
	G._eb_deep = float(EndgameDB.INFESTED_FROM)       # (the rule itself, for a run that does have a depth to reach)
	check(is_equal_approx(G.run_truck_at("outskirts"), 25.0), "a run with a depth to reach does not start the truck at threat 12: at %d, four levels into it" % int(G.run_truck_at("outskirts")))
	G.remote_truck = 30.0
	check(is_equal_approx(G.run_truck_at("outskirts"), 30.0), "a later call stays as it is")
	G.remote_truck = 0.0
	check(is_zero_approx(G.run_truck_at("outskirts")), "and ONLY WHEN HURT stays so")
	G._eb_deep = 0.0
	G.remote_truck = 12.0
	check(is_equal_approx(G.run_truck_at("outskirts"), 12.0), "any other run: your setting")
	G._eb_run = false
	G.remote_truck = -1.0
	# runs that end under it pause the goal
	G.order_ad(id)
	G.set_eightball(true)
	var g := {}
	for x in G.goals():
		if G.goal_kind(x) == "gear" and String(x.get("ad", "")) == id:
			g = x
	check(not g.is_empty(), "(the order is a goal on the list)")
	for i in 2:
		G._eb_run = true
		G._run_goal = g
		G._run_leaf = g
		G._run_snap = G._goal_metric(g)
		G._goal_after_run({"extracted": true, "threat": 11, "dest": "outskirts", "time": 100.0})
	# v0.9.84: with its quality bought, a shallow run is not held against the order
	check(int(g.get("shallow", 0)) == 0 and not g.has("why_paused"), "runs for it that end at threat 11 are not counted against it any more (%s)" % String(g.get("why_paused", "")))
	g.erase("why_paused")
	g.erase("paused_until")
	G._eb_run = true
	G._run_goal = g
	G._run_leaf = g
	G._run_snap = G._goal_metric(g)
	G._goal_after_run({"extracted": true, "threat": 26, "dest": "outskirts", "time": 100.0})
	check(not g.has("why_paused") and int(g.get("shallow", 0)) == 0, "a run that went deep enough and found nothing is luck: no pause")

	var src: String = (load("res://scripts/autoload/game_state.gd") as GDScript).source_code
	check(src.contains("\"run %d at %s: %s%s%s\" % [int(stats.get(\"runs\", 0)) + 1, d,"), "the 8-Ball's log line carries the career's run number")

	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.74 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
