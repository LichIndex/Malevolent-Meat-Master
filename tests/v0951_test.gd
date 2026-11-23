extends Node
## v0.9.51 checks (the rest of the 8-Ball survey): the 8-BALL tab's three pages; the crew's one list
## with pins; AUTO kit and fuels for the map; a feast and a targeted pick on an instruction; materials
## in ONLY WHEN.
##   godot --headless --path . res://tests/v0951_test.tscn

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
	G.save_path = "user://v0951_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 951, "the build is v0.9.51 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.50"), "a v0.9.50 save is offered")
	check(Wiki.markdown().contains("The 8-BALL tab") and Wiki.markdown().contains("ANY CAT WORKS IT"), "the guide has the tab and the crew's one list")
	_auto()
	_feast_and_pick()
	_when_mats()
	_crew()
	await _tab()
	print("v0.9.51 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _fresh() -> String:
	G.new_game()
	G.stats["best_threat"] = 23
	G.upgrades["engine"] = 9
	G.rep = {"rust": 9999.0, "glow": 9999.0, "sewer": 9999.0}
	G.hire_eightball()
	return String(WorldDB.DEST_ORDER.filter(func(d): return G.dest_unlocked(d))[0])


func _auto() -> void:
	_fresh()
	var armor: String = WorldDB.DEST_ORDER.filter(func(d): return String(WorldDB.DESTINATIONS[d]["theme"]) == "armor" and G.dest_unlocked(d))[0]
	var shield: String = WorldDB.DEST_ORDER.filter(func(d): return String(WorldDB.DESTINATIONS[d]["theme"]) == "shield" and G.dest_unlocked(d))[0]
	var fuels: Array = FuelDB.FUELS.keys()
	var built: Array = fuels.filter(func(f): return G.fuel_built(f))
	check(built.size() >= 1, "a still or more is built (%d)" % built.size())
	var by_armor: Array = G.fuels_for(armor)
	check(by_armor.size() == built.size(), "every fuel you have a still for is ranked")
	for i in range(1, by_armor.size()):
		check(G.fuel_fit(by_armor[i - 1], armor) >= G.fuel_fit(by_armor[i], armor), "best for the map first")
	var best_a := fuels.duplicate()
	best_a.sort_custom(func(a, b): return G.fuel_fit(a, armor) > G.fuel_fit(b, armor))
	var best_s := fuels.duplicate()
	best_s.sort_custom(func(a, b): return G.fuel_fit(a, shield) > G.fuel_fit(b, shield))
	check(is_equal_approx(G.fuel_fit(best_a[0], armor), float(FuelDB.FUELS[best_a[0]]["dmg"]) * float(FuelDB.FUELS[best_a[0]]["mult_armor"])), "on an Armor map a fuel is judged by what it does to armor")
	check(best_a[0] != best_s[0] or fuels.size() < 3, "an Armor map and a Shield map want different fuels (%s, %s)" % [best_a[0], best_s[0]])
	# an instruction with KIT: AUTO
	G.add_goal({"kind": "farm", "dest": armor, "set": {"loadout": G.AUTO_KIT}})
	var g: Dictionary = G.goals()[0]
	check(String(g["set"]["loadout"]) == "AUTO" and G.goal_set_text(g).contains("loadout AUTO"), "KIT: AUTO is kept on the instruction")
	var lane := String(ItemDB.ARCHETYPES.keys()[0])
	var slot := String(ItemDB.ARCHETYPES[lane]["slot"])
	var strong: Dictionary = G.make_item(ItemDB.lane_part(lane, 4), 4, [], "")
	G.stash.append(strong)
	var worn := int(G.equipped[slot])
	var tanks_before: Array = G.tanks.duplicate(true)
	for sl in ItemDB.SLOTS:                      # a stronger part for every slot
		for ln in ItemDB.ARCHETYPES:
			if String(ItemDB.ARCHETYPES[ln]["slot"]) == sl:
				G.stash.append(G.make_item(ItemDB.lane_part(ln, 4), 4, [], ""))
				break
	var plan: Dictionary = G.plan_best_power()
	var eq_before: Dictionary = G.equipped.duplicate()
	G.eightball["on"] = true
	G.eightball_start()
	check(float(plan["after"]) > float(plan["before"]) and G.equipped != eq_before and absf(G.kit_power(G.compute_loadout()) - float(plan["after"])) < 0.01 * float(plan["after"]),
		"AUTO puts on the strongest kit you own (power %.1f to %.1f)" % [float(plan["before"]), G.kit_power(G.compute_loadout())])
	worn = int(eq_before[slot])
	check(String(G.tanks[0]["fuel"]) == String(by_armor[0]), "and loads the best fuel for the map (%s)" % String(G.tanks[0]["fuel"]))
	G._goal_after_run({"dest": armor, "extracted": true})
	check(G.equipped == eq_before and G.tanks == tanks_before, "what you wore and the fuels you had go back after the run")


func _feast_and_pick() -> void:
	var d := _fresh()
	G.add_goal({"kind": "farm", "dest": d, "set": {"feast": "firebelly_chili", "pick": "nozzle", "junk": 1}})
	var g: Dictionary = G.goals()[0]
	check(String(g["set"]["feast"]) == "firebelly_chili" and not (g["set"] as Dictionary).has("pick"), "an instruction keeps a feast of its own (v0.9.89: the targeted pick went)")
	check(not G._sanitize_goal_set({"feast": "nope", "pick": "nope"}).has("feast"), "not one that doesn't exist")
	check(G.goal_set_text(g).contains("feast Firebelly Chili"), "said in words (%s)" % G.goal_set_text(g))
	# with nothing to cook it or pay for it, nothing happens
	G.favor = {}
	G.eightball["on"] = true
	G.eightball_start()
	check(G.feast == "", "without the cut and the ingredients it cooks nothing")
	G._goal_after_run({"dest": d, "extracted": true})
	# with them, both
	var f: Dictionary = WorldDB.FEASTS["firebelly_chili"]
	for i in 40:
		G.raw_meat.append({"cut": String(f["cut"]), "qty": 50, "value": 1.0, "fresh": 1.0})
	for ing in f["ings"]:
		G.ingredients[ing] = 99
	G.cash = 10000000
	for fk in WorldDB.FACTIONS:
		G.favor[fk] = 1000.0
	var can: bool = G.feast_missing("firebelly_chili").is_empty()
	G.eightball["on"] = true
	G.eightball_start()
	check(not can or G.feast == "firebelly_chili" or G.run_feast == "firebelly_chili", "its feast is cooked before the run (%s)" % str(G.feast_missing("firebelly_chili")))


func _when_mats() -> void:
	var d := _fresh()
	G.add_goal({"kind": "farm", "dest": d, "when": [{"k": "mat:scrap", "op": "<", "v": 100}]})
	var g: Dictionary = G.goals()[0]
	G.mats["scrap"] = 500.0
	check(G.goal_when_blocked(g).contains("under 100"), "ONLY WHEN a material is under an amount: waits while it is not (%s)" % G.goal_when_blocked(g))
	G.mats["scrap"] = 50.0
	check(G.goal_when_blocked(g) == "" and G.goal_plan(g, 0, false).has("dest"), "and runs when it is")
	G.set_goal_when(g, [{"k": "mat:chem", "op": ">", "v": 1000}])
	G.mats["chem"] = 10.0
	check(G.goal_when_blocked(g) != "", "over an amount, the same")


func _crew() -> void:
	_fresh()
	G.cash = 10000000
	G.cat_queue.assign(["long", "short"])
	var a := int(G.hire_cat()["id"])
	var b := int(G.hire_cat()["id"])
	check(G.goal_lists() == ["eb", "cat:0"], "two lists: the 8-Ball's and the crew's")
	G.add_goal({"kind": "mats", "mat": "chem", "amount": 999999}, "crew")
	G.add_goal({"kind": "mats", "mat": "bits", "amount": 999999}, "crew")
	var list: Array = G.goal_list("cat:0")
	check(list.size() == 2 and G.cat_goals(a).size() == 2 and G.cat_goals(b).size() == 2, "every cat works the one list")
	G.set_goal_pin(list[0], a)
	check(G.cat_goals(a).size() == 2 and G.cat_goals(b).size() == 1 and G.goal_kind(G.cat_goals(b)[0]) == "mats" and String(G.cat_goals(b)[0]["mat"]) == "bits", "a goal pinned to one cat is not the other's")
	G.set_goal_pin(list[0], 999)
	check(not list[0].has("pin"), "a pin to a cat that is not on the crew is no pin")
	G.set_goal_pin(list[0], a)
	G.save_game()
	G.load_game()
	check(int(G.goal_list("cat:0")[0].get("pin", 0)) == a, "pins are saved")


func _tab() -> void:
	_fresh()
	G.cash = 10000000
	G.cat_queue.assign(["long"])
	G.hire_cat()
	G.add_goal({"kind": "mats", "mat": "chem", "amount": 999999}, "crew")
	G.order_ad(String(BuildAds.ids()[0]))
	G.add_goal({"kind": "farm", "dest": String(WorldDB.DEST_ORDER[0])})
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await get_tree().process_frame
	await get_tree().process_frame
	var tabs: TabContainer = hub._tabs
	check(tabs.get_tab_title(hub.TAB_AUTOMATION) == "8-BALL", "the tab is the 8-BALL tab")
	hub.show_tab(hub.TAB_AUTOMATION)
	var tab: AutomationTab = hub.auto_tab
	for pg in ["instructions", "orders"]:
		check(tab.find_child("Page_" + pg, true, false) != null, "it has a page for %s" % pg)
	check(tab.find_child("Page_filters", true, false) == null, "and none for loot filters (v0.9.89)")
	tab.show_page("instructions")
	check(tab.find_child("SetFeast", true, false) != null and tab.find_child("SetPick", true, false) == null and tab.find_child("SetWhen", true, false) is OptionButton, "an instruction's card has FEAST and a list for ONLY WHEN (v0.9.89: no PICK)")
	var when := tab.find_child("SetWhen", true, false) as OptionButton
	var has_mat := false
	for i in when.item_count:
		if when.get_item_text(i).contains("SCRAP METAL UNDER"):
			has_mat = true
	check(has_mat, "the list offers materials")
	tab.show_list("crew")
	check(tab.find_child("GoalPin", true, false) != null, "a crew goal has its pin")
	(tab.find_child("GoalPin", true, false) as Button).pressed.emit()
	check(int(G.goal_list("cat:0")[0].get("pin", 0)) == int(G.crew[0]["id"]), "pressing it pins the goal to the first cat")
	tab.show_page("orders")
	check(tab.find_child("GoalKeep", true, false) != null and tab.find_child("OrderLacks_0", true, false) != null or tab.find_child("OrderLacks_1", true, false) != null, "ORDERS shows the build on order and what it lacks")
	check(tab.find_child("SetStart", true, false) != null and tab.find_child("GoShowroomOrders", true, false) != null and tab.find_child("CraftKinds", true, false) != null, "with its settings, the way to the Showroom and the crafting switches")
	var farm_shown := false
	for l in tab._left.find_children("GoalLabel", "Label", true, false):
		if (l as Label).text.contains("FARM"):
			farm_shown = true
	check(not farm_shown, "and nothing that is not an order")
	tab.show_page("filters")                # (v0.9.89: an old link to the filters page lands on ORDERS)
	check(tab.page == "orders" and tab.find_child("FilterEditor", true, false) == null, "the LOOT FILTERS page and its editor are gone: a link to it opens ORDERS")
	tab.show_page("instructions")
	check(tab._left_sc.visible, "back on INSTRUCTIONS")
	hub.queue_free()
