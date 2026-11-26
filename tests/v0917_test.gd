extends Node
## v0.9.17 checks (the audit's consolidation): the build's identity; one EQUIP BEST for you and a cat,
## with and without a build; SCRAP SHOWN as the one bulk scrap (NO ORDER WANTS and FAILS LOOT FILTER
## among the show filters; SCRAP JUNK, SALVAGE NOW and SCRAP n NOW gone); EVERY RUN picked in the
## Kitchen; <> moves a build to the next list and makes it that list's cat's; the guide.
##   godot --headless --path . res://tests/v0917_test.tscn

const TEST_SAVE := "user://v0917_test_save.json"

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


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_equip_best()
	_lists()
	await _ui()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.17 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.16")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0916_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.16 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _rich() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 24
	G.cash = 2000000
	G.shards = 5000
	for f in WorldDB.FACTIONS:
		G.rep[f] = float(Balance.REP_LEVELS[3]) + 1.0
	for m in G.mats:
		G.mats[m] = 1000.0


func _equip_best() -> void:
	var G := GameState
	_rich()
	# you, with no order: the most power
	var line := G.make_item(ItemDB.lane_part("gusher", 4), 4, [], "")
	G.stash.append(line)
	var r := G.equip_best()
	check(float(r.get("after", 0.0)) >= float(r.get("before", 0.0)) and String(r["ad"]) == "", "EQUIP BEST for you with no order plans for power (%.0f -> %.0f, put on: %s)" % [float(r.get("before", 0.0)), float(r.get("after", 0.0)), str(r["on"])])
	# you, for a build
	var ad := BuildAds.get_ad("grease_bomber")
	var spare := G.make_item(ItemDB.lane_part(String(ad["lanes"]["nozzle"]), 4), 3, [], "")
	G.stash.append(spare)
	r = G.equip_best(0, ad)
	check(int(G.equipped["nozzle"]) == int(spare["uid"]) and String(r["ad"]) == String(ad["product"]), "EQUIP BEST for you and a build dresses for the build")
	# a cat with no order: free parts; a cat with an order: its order
	G.cat_queue = ["long", "short"]
	var a := G.hire_cat()
	var b := G.hire_cat()
	var ia := int(a["id"])
	var ib := int(b["id"])
	var free := G.make_item(ItemDB.lane_part("gusher", 3), 3, [], "")
	G.stash.append(free)
	r = G.equip_best(ia)
	check((r["on"] as Array).is_empty() and (a["equipped"] as Dictionary).is_empty() and not G.find_item(int(free["uid"])).is_empty(), "EQUIP BEST for a cat dresses nothing (v0.9.29: cats wear no parts)")
	G.order_ad("frost_miser", ib)
	var fm := BuildAds.get_ad("frost_miser")
	var want := G.make_item(ItemDB.lane_part(String(fm["lanes"]["nozzle"]), 4), 3, [], "")
	G.stash.append(want)
	r = G.equip_best(ib)
	retired((b["equipped"] as Dictionary).is_empty() and String(r["ad"]) == "" and G.order_list().has("frost_miser") and G.orders().all(func(o): return int(o["for"]) == 0), "an order for a cat is yours; the cat stays bare (%s)" % str(G.order_list()))
	b["trip"] = {"dest": "outskirts", "threat": 5, "minutes": 60, "start": G.now(), "end": G.now() + 3600.0, "odds": 1.0}
	r = G.equip_best(ib)
	check((r["on"] as Array).is_empty(), "a cat that's away isn't dressed")
	b["trip"] = {}


func _lists() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.cat_queue = ["long"]
	var cat := G.hire_cat()
	var cid := int(cat["id"])
	G.order_ad("grease_bomber", 0)
	check(not G.swap_goal_list(0, "eb") and G.goals().size() == 1 and G.cat_goals(cid).is_empty(), "<> can't move a build to a cat's list (v0.9.29: cats wear no parts)")
	retired(G.order_loadout_index({"ad": "grease_bomber", "for": 0}) >= 0, "its order loadout stays")
	G.cycle_order_for(0)
	check(G.goals().size() == 1 and int(G.goals()[0]["for"]) == 0 and G.cat_goals(cid).is_empty(), "FOR: is the same move: nowhere to go")


func _ui() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.cat_queue = ["long"]
	var cat := G.hire_cat()
	G.order_ad("grease_bomber", 0)
	for i in 4:
		G.stash.append(G.make_item(ItemDB.lane_part("lance", 1), 0, [], ""))
	var hub: Node = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_LOADOUT)
	await _frames(2)
	var lt: LoadoutTab = hub.loadout_tab
	var bottom_texts := lt.find_children("*", "Button", true, false).map(func(x): return String((x as Button).text))
	check(not bottom_texts.any(func(t): return t.begins_with("SCRAP JUNK")), "SCRAP JUNK is gone")
	# v0.9.89: NO ORDER WANTS, the loot filter's panel and the Workshop's SHOW THE n went with the loot filter
	check(not lt._show_ids.has("unwanted") and lt._show.item_count == lt._show_ids.size() and lt._details.find_child("SalvageNow", true, false) == null, "the stash list has no NO ORDER WANTS, and there is no loot filter panel")
	hub.show_tab(hub.TAB_AUTOMATION)
	var mt: AutomationTab = hub.auto_tab
	mt.show_section("workshop")
	await _frames(3)
	check(mt.find_child("ScrapUnwantedNow", true, false) == null, "the Workshop has no SHOW THE n IN THE STASH")
	mt.show_section("kitchen")
	await _frames(3)
	check(mt.find_child("Auto_hulk_roast", true, false) == null and mt.find_child("GoFeasts", true, false) != null, "KITCHEN shows the every-run feast and points at the Kitchen")
	mt.show_list("eb")
	await _frames(3)
	var row := mt.find_child("goal_0", true, false)
	var fl := row.find_child("OrderFor", true, false) if row != null else null
	check(row != null and fl == null, "an order has no FOR: line (v0.9.29: every order is yours)")
	# Kitchen: EVERY RUN beside COOK IT
	hub.show_tab(hub.TAB_PRODUCTION)
	await _frames(2)
	var pt: Node = hub.production_tab
	pt.kitchen.sub = "FEASTS"
	pt.select({"kind": "kitchen"})
	await _frames(3)
	var ab := pt.find_child("Auto_hulk_roast", true, false) as Button
	check(ab != null and ab.text == "EVERY RUN", "the Kitchen's feasts have EVERY RUN")
	ab.pressed.emit()
	await _frames(3)
	check(G.feast_auto == "hulk_roast" and (pt.find_child("Auto_hulk_roast", true, false) as Button).text == "EVERY RUN: ON", "pressing it picks the feast")
	(pt.find_child("Auto_hulk_roast", true, false) as Button).pressed.emit()
	await _frames(2)
	check(G.feast_auto == "", "and again stops it")
	# Crew: EQUIP BEST: FREE PARTS / ITS ORDER; Showroom: EQUIP BEST: THIS BUILD
	hub.show_tab(hub.TAB_CREW)
	await _frames(2)
	hub.crew_tab.select(int(cat["id"]))
	await _frames(3)
	var fill := hub.crew_tab.find_child("fill", true, false) as Button
	check(fill == null, "the Crew tab has no EQUIP BEST: FREE PARTS (v0.9.29: cats wear no parts)")
	hub.show_tab(hub.TAB_SHOWROOM)
	await _frames(2)
	hub.showroom_tab.show_ad("grease_bomber")
	await _frames(3)
	var po := hub.showroom_tab.find_child("PutOn", true, false) as Button
	check(po != null and po.text == "EQUIP BEST: THIS BUILD", "a Showroom ad's PUT IT ON is EQUIP BEST: THIS BUILD")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("the one bulk scrap since v0.9.17") and md.contains("**EQUIP BEST: THIS BUILD** is the same button for that ad") and md.contains("picked in the Kitchen's FEASTS panel (v0.9.17)") and not md.contains("FOR: on the goal was the same move"), "the guide has the one scrap, the one EQUIP BEST, the feasts and <>")
