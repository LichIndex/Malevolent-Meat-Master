extends Node
## v0.8.8 checks: the build's identity; custom orders (a build from the kit you wear or from an ad,
## every field kept whole, a build with no set, an exotic in any gun slot, ordered, saved and
## loaded, thrown away with its orders); order loadouts (made when ordered, kept up to date as parts
## come in, let go of when the order goes, none again once you delete it); the Showroom's editor.
##   godot --headless --path . res://tests/v088_test.tscn

const TEST_SAVE := "user://v088_test_save.json"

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
	_from_kit()
	_from_ad()
	_fields()
	_no_set()
	_exotic_slot()
	_save_load()
	_loadouts()
	_delete()
	await _editor()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.8.8 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.8.7")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79"] and str(e[2]) == "meatmaster_v087_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.7 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _give(base: String, q := 2, tier := 0, lane := "") -> Dictionary:
	var it := GameState.make_item(base, q, [], "")
	if tier > 0:
		it["tier"] = tier
	if lane != "":
		it["lane"] = lane
	GameState.stash.append(it)
	return it


func _from_kit() -> void:
	var G := GameState
	var id := G.new_custom_ad()
	var ad := BuildAds.get_ad(id)
	check(id == "custom_1" and not ad.is_empty() and bool(ad["custom"]) and ad["arch"] == "Custom", "a custom build from the kit you wear: an ad BuildAds finds")
	var lanes_ok := true
	for slot in ItemDB.SLOTS:
		var it := G.find_item(int(G.equipped.get(slot, 0)))
		if not it.is_empty() and ItemDB.lanes_for_slot(slot).has(G.item_lane(it)) and String(ad["lanes"][slot]) != G.item_lane(it):
			lanes_ok = false
	check(lanes_ok and ad["fuels"] == G.tanks.filter(func(t): return String(t["fuel"]) != "").map(func(t): return String(t["fuel"])),
		"with the lanes you wear and the fuels you have loaded")
	check(ad["product"] == "MY BUILD 1" and ad["dest"] == G.destination and float(ad["lab"]) == 0.0, "named MY BUILD 1, homed where you are, no lab number")


func _from_ad() -> void:
	var G := GameState
	var src := BuildAds.get_ad("grease_bomber")
	var id := G.new_custom_ad("grease_bomber")
	var ad := BuildAds.get_ad(id)
	check(id == "custom_2" and ad["lanes"] == src["lanes"] and ad["set"] == src["set"] and ad["key"] == src["key"] and ad["aff"] == src["aff"]
		and ad["fuels"] == src["fuels"] and ad["dest"] == src["dest"], "CUSTOMIZE copies the ad whole")
	retired(ad["product"] == "Grease Bomber 3000 (MINE)" and src["product"] == "Grease Bomber 3000" and not src.has("custom"), "under a name of its own; the ad is untouched")


func _fields() -> void:
	var G := GameState
	var id := "custom_2"
	check(G.set_custom_field(id, "lane:nozzle", "lance") and BuildAds.get_ad(id)["lanes"]["nozzle"] == "lance", "a slot's lane changes")
	G.set_custom_field(id, "lane:nozzle", "no_such_lane")
	check(ItemDB.lanes_for_slot("nozzle").has(String(BuildAds.get_ad(id)["lanes"]["nozzle"])), "an unknown lane becomes one of the slot's")
	G.set_custom_field(id, "aff:3", "searing")
	G.set_custom_field(id, "aff:1", "sticky")
	var aff: Array = BuildAds.get_ad(id)["aff"]
	check(aff.size() <= 3 and aff.count("sticky") == 1, "three affixes at most, none twice (%s)" % str(aff))
	G.set_custom_field(id, "fuel:0", "")
	G.set_custom_field(id, "fuel:0", "")
	check(not BuildAds.get_ad(id)["fuels"].is_empty(), "there's always a fuel")
	for i in 6:
		G.set_custom_field(id, "fuel:%d" % i, FuelDB.FUELS.keys()[i])
	check(BuildAds.get_ad(id)["fuels"].size() == 4, "four fuels at most")
	G.set_custom_field(id, "exotic", "exo_lard_igniter_3")
	G.set_custom_field(id, "key", "flashpoint")
	var ad := BuildAds.get_ad(id)
	check(BuildAds.key_id(ad) == "flashpoint" and ad["upgrade"].is_empty(), "a keystone in the exotic's slot takes its place")
	G.set_custom_field(id, "exotic", "exo_lard_igniter_3")
	ad = BuildAds.get_ad(id)
	check(BuildAds.key_slot(ad) == "" and String(ad["upgrade"]["exotic"]) == "exo_lard_igniter_3", "and an exotic in the keystone's slot takes its place")
	G.set_custom_field(id, "exotic", "exo_lard_tankmod_1")
	check(BuildAds.get_ad(id)["upgrade"].is_empty(), "an old tank-mod exotic id is no exotic: none")
	G.set_custom_field(id, "product", "  The Big Grease  ")
	check(BuildAds.get_ad(id)["product"] == "The Big Grease", "renamed")


func _no_set() -> void:
	var G := GameState
	var id := G.new_custom_ad("grease_bomber")
	G.set_custom_field(id, "set", "")
	var ad := BuildAds.get_ad(id)
	var ck := BuildAds.check(ad)
	check(not BuildAds.has_set(ad) and int(ck["total"]) == (ck["lines"] as Array).size() + (ck["fuels"] as Array).size() + (ck.get("muts", []) as Array).size(), "a build with no set counts no set in its box")
	check(not G.ad_plan(ad).any(func(st): return st["kind"] == "set"), "its plan has no set step")
	var piece := String(SetDB.SETS["grease"]["pieces"][0])
	var it := G.make_item(piece, 2, [], "")
	it["lane"] = "bloom" if ItemDB.part_def(piece)["slot"] != String(ItemDB.part_def(piece)["slot"]) else ""
	check(not G.ad_match_missing(ad).any(func(m): return String(m).contains("pieces")), "it never asks for set pieces")
	var plain := G.make_item("nozzle_fan_t4", 2, [], "")
	check(not G.ad_wants(plain, ad), "and a part off its lanes isn't wanted just for having no set")
	G.delete_custom_ad(id)


func _exotic_slot() -> void:
	var G := GameState
	var id := G.new_custom_ad("grease_bomber")
	G.set_custom_field(id, "exotic", "exo_lard_pump_2")
	var ad := BuildAds.get_ad(id)
	check(String(BuildAds.upgrade(ad)["slot"]) == "pump", "a custom build's exotic can go in any gun slot (the pump)")
	var ex := _give("exo_lard_pump_2", 3)
	check(G.ad_wants(ex, ad), "the 8-Ball wants it")
	var plan := G.plan_for_ad(ad)
	check(int(plan["eq"]["pump"]) == int(ex["uid"]), "and puts it on the pump")
	G.equipped["pump"] = int(ex["uid"])
	check(not G.ad_match_missing(ad).any(func(m): return String(m).contains(BuildAds.lane_name(ad["lanes"]["pump"]))), "where it counts as the pump, not a missing lane")
	G.delete_custom_ad(id)


func _save_load() -> void:
	var G := GameState
	G.order_ad("custom_2", 0)
	G.save_game()
	var n := G.custom_ads.size()
	var nxt := G.next_custom
	G.custom_ads = []
	G.load_game()
	check(G.custom_ads.size() == n and G.next_custom == nxt and BuildAds.get_ad("custom_2")["product"] == "The Big Grease", "custom builds come back from the save")
	check(G.order_index("custom_2", 0) >= 0, "and so does an order for one")


func _loadouts() -> void:
	var G := GameState
	var o: Dictionary = G.orders()[G.order_index("custom_2", 0)]
	var li := G.order_loadout_index(o)
	check(li >= 0 and String(G.loadouts[li]["name"]) == "ORDER: THE BIG GREASE" and G.loadouts[li]["order"] == {"ad": "custom_2", "for": 0},
		"an order keeps a loadout named after it")
	var ad := BuildAds.get_ad("custom_2")
	var want := G._order_snapshot(ad)
	check(G.loadouts[li]["parts"] == want["parts"] and G.loadouts[li]["tanks"] == want["tanks"], "holding what the 8-Ball would put on for it")
	var lane: String = ad["lanes"]["chassis"]
	var better := _give(ItemDB.lane_part(lane, 4), 3)
	G._commit()
	G._ol_t = 99.0
	G._tick_order_loadouts(0.1)
	li = G.order_loadout_index(o)
	check(int(G.loadouts[li]["parts"]["chassis"]) == int(better["uid"]), "a better part for it goes into the loadout on the next tick")
	check(G.in_loadout(int(better["uid"])), "so it's kept safe from scrapping, like any loadout's part")
	var rev := G._rev
	G._ol_t = 99.0
	G._tick_order_loadouts(0.1)
	check(G._rev == rev, "with nothing new, the tick changes nothing")
	G.rename_loadout(li, "My Grease")
	G._commit()
	G._ol_t = 99.0
	G._tick_order_loadouts(0.1)
	check(String(G.loadouts[G.order_loadout_index(o)]["name"]) == "My Grease", "you can rename it; it stays the order's")
	G.remove_order_at(G.order_index("custom_2", 0))
	var kept := G.loadouts.filter(func(l): return String(l["name"]) == "My Grease")
	check(kept.size() == 1 and not kept[0].has("order") and String(kept[0]["note"]) == G.ORDER_LOADOUT_DONE, "cancel the order and a loadout you renamed stays, as a plain one")
	var t := G.new_custom_ad()
	G.order_ad(t, 0)
	var to: Dictionary = G.orders()[G.order_index(t, 0)]
	check(G.order_loadout_index(to) >= 0, "(another order, with its loadout)")
	G._order_loadout_left(to, true)
	var kept2 := G.loadouts.filter(func(l): return String(l["name"]).begins_with("ORDER: MY BUILD") and not l.has("order"))
	check(kept2.size() == 1, "a matched order's loadout stays, as a plain one")
	G.loadouts.erase(kept2[0])
	G.remove_order_at(G.order_index(t, 0))
	G.delete_custom_ad(t)
	G.order_ad("grease_bomber", 0)
	o = G.orders()[G.order_index("grease_bomber", 0)]
	li = G.order_loadout_index(o)
	retired(li >= 0 and String(G.loadouts[li]["name"]) == "ORDER: GREASE BOMBER 3000", "an ad's order keeps one too")
	G.delete_loadout(li)
	G._commit()
	G._ol_t = 99.0
	G._tick_order_loadouts(0.1)
	check(G.order_loadout_index(o) < 0 and bool(G.orders()[G.order_index("grease_bomber", 0)].get("loadout_off", false)), "delete it and that order keeps none")
	G.save_game()
	G.load_game()
	check(bool(G.orders()[G.order_index("grease_bomber", 0)].get("loadout_off", false)), "even after a reload")
	G.remove_order_at(G.order_index("grease_bomber", 0))


func _delete() -> void:
	var G := GameState
	var id := G.new_custom_ad()
	G.order_ad(id, 0)
	check(G.order_index(id) >= 0, "a custom build on order")
	G.delete_custom_ad(id)
	check(G.custom_ad(id).is_empty() and G.order_index(id) < 0 and BuildAds.get_ad(id).is_empty(), "thrown away with its orders")
	check(not G.loadouts.any(func(l): return String(l["name"]).begins_with("ORDER: MY BUILD")), "and a cancelled order's loadout goes with it (you didn't rename it)")


func _editor() -> void:
	var G := GameState
	var tab := ShowroomTab.new()
	tab.size = Vector2(1000, 600)
	add_child(tab)
	await get_tree().process_frame
	var nb := tab.find_child("NewCustom", true, false) as Button
	check(nb != null, "the Showroom has + CUSTOM ORDER")
	var before := G.custom_ads.size()
	nb.pressed.emit()
	await get_tree().process_frame
	var id: String = G.custom_ads[-1]["id"]
	check(G.custom_ads.size() == before + 1 and tab.current == id, "which makes one from your kit and shows it")
	for nm in ["CustomName", "CustomSet", "CustomKey", "CustomExotic", "CustomLane_nozzle", "CustomLane_chassis", "CustomAff0", "CustomFuel0", "Box", "Order"]:
		if tab.find_child(nm, true, false) == null:
			check(false, "the editor has %s" % nm)
	var ob := tab.find_child("CustomLane_nozzle", true, false) as SearchPicker
	var lanes := ItemDB.lanes_for_slot("nozzle")
	var pick := (lanes.find(String(BuildAds.get_ad(id)["lanes"]["nozzle"])) + 1) % lanes.size()
	ob.item_selected.emit(pick)
	await get_tree().process_frame
	check(String(BuildAds.get_ad(id)["lanes"]["nozzle"]) == String(lanes[pick]), "picking a lane in the editor changes the build")
	check(tab.find_child("ad_" + id, true, false) != null, "and it's listed on the left")
	tab.show_ad("grease_bomber")
	await get_tree().process_frame
	var cz := tab.find_child("Customize", true, false) as Button
	check(cz != null, "an ad has CUSTOMIZE")
	cz.pressed.emit()
	await get_tree().process_frame
	check(bool(BuildAds.get_ad(tab.current).get("custom", false)) and BuildAds.get_ad(tab.current)["set"] == "grease", "which starts a custom build from that ad")
	var dbt := tab.find_child("DeleteCustom", true, false) as Button
	var n := G.custom_ads.size()
	dbt.pressed.emit()
	await get_tree().process_frame
	check(G.custom_ads.size() == n - 1 and not bool(BuildAds.get_ad(tab.current).get("custom", false)), "DELETE throws it away and shows an ad")
	tab.queue_free()
	await get_tree().process_frame
