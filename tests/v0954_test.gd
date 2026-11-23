extends Node
## v0.9.54 checks (behaviors on exotics): Refine > BEHAVIOR adds one to an exotic and changes it; a worn
## exotic's behavior counts; the Refine tab offers the button.
##   godot --headless --path . res://tests/v0954_test.tscn

var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	var G := GameState
	G.save_path = "user://v0954_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 954, "the build is v0.9.54 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.53"), "a v0.9.53 save is offered")
	G.new_game()
	G.cash = 100000000
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	G.stats["best_threat"] = 30
	var xid := String(ExoticDB.all_ids()[0])
	var ex: Dictionary = G.make_item(xid, 4, [], "")
	ex["tier"] = ExoticDB.EXO_TIER
	G.stash.append(ex)
	check(G.is_exotic(ex) and String(ex["behavior"]) == "", "an exotic with an empty behavior slot")
	check(G.can_mutate(ex) and not G.mutate_cost(ex).is_empty(), "BEHAVIOR can be rolled on it, at a cost (%s)" % str(G.mutate_cost(ex)))
	var chem: float = G.mats["chem"]
	for kind in RecipeDB.MUTANT_ORDER:              # v0.9.88: a mutation asks for its mutant material
		G.add_named(RecipeDB.mutant_id(kind), 100, "test")
	check(G.mutate(int(ex["uid"])) and ItemDB.BEHAVIORS.has(String(ex["behavior"])) and G.mats["chem"] < chem, "rolling one fills the slot and is paid for (%s)" % String(ex["behavior"]))
	var first := String(ex["behavior"])
	check(G.mutate(int(ex["uid"])) and String(ex["behavior"]) != first and String(ex["behavior"]) != "", "rolling again changes it (%s to %s)" % [first, String(ex["behavior"])])
	check(G.is_exotic(ex) and G.item_exotic(ex) == xid and int(ex["tier"]) == ExoticDB.EXO_TIER, "it is still the same exotic")
	# worn, its behavior counts
	var slot: String = G.item_slot(ex)
	G.equipped[slot] = int(ex["uid"])
	var lo: Dictionary = G.compute_loadout()
	check((lo.get("behavior_ids", []) as Array).has(String(ex["behavior"])) or str(lo).contains(String(ex["behavior"])), "worn, the kit has its behavior")
	# a starter part still has no slot
	var starter: Dictionary = G.find_item(int(G.equipped["line"])) if slot != "line" else G.find_item(int(G.equipped["pump"]))
	check(G.item_tier(starter) >= 1 or not G.can_mutate(starter), "a tier 0 starter part still takes none")
	# the Refine tab
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await get_tree().process_frame
	await get_tree().process_frame
	for t in G.TAB_ORDER:
		G.open_tab(String(t))
	hub.show_tab(hub.TAB_REFINE)
	var wb = hub.find_child("REFINE", true, false)
	var found := false
	if wb != null and "wb" in wb:
		wb.wb.refine_uid = int(ex["uid"])
		wb._refresh_details()
		for b in wb.find_children("*", "Button", true, false):
			if String((b as Button).name).begins_with("Mut_"):      # v0.9.88: the mutation picker (it was BEHAVIOR: ROLL ANOTHER)
				found = true
	check(found, "Refine offers the mutation picker on the exotic")
	print("v0.9.54 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
