extends Node
## Unit & UI integration tests for v0.12.1 8-Ball Crew Cat Kit Farming & Improvement:
##   1. Showroom FOR: <Cat> ordering + Crew 1-click 8-Ball toggle (both Showroom ads & hand-assembled cat_kit_<cid>).
##   2. Auto-adaptation on manual slot/fuel tweaks without overwriting tweaks or polluting Showroom custom_ads.
##   3. Round-robin run rotation alongside MY BUILD + ▲/▼ spending priority + AUTO: 8-BALL / OWN BUILD cat routing.
##   4. Shared-stash vertical upgrade sharing vs. horizontal conflict auto-forking (lane, mutation, affix).
##   5. Anti-downgrade hands_dress_crew, MAX OUT BUILD yielding vs. STOP WHEN BUILT, save/load round-trip, and Hub UI.

const TEST_SAVE := "user://crew_eightball_farm_test_save.json"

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
	var G := GameState
	var keep_slot := Settings.save_slot
	G.autosave = false
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	get_tree().root.size = Vector2i(1280, 720)

	_test_showroom_and_crew_toggle()
	_test_manual_tweak_auto_adapts()
	_test_round_robin_priority_and_cat_routing()
	_test_shared_vertical_and_conflict_forking()
	_test_anti_downgrade_completion_and_save_load()
	await _test_hub_ui_controls()

	_cleanup_save_files()
	Settings.save_slot = keep_slot
	print("crew_eightball_farm_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup_save_files() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for suffix in ["", ".bak", ".tmp", ".career.jsonl"]:
		if FileAccess.file_exists(TEST_SAVE + suffix):
			DirAccess.remove_absolute(real + suffix)


func _hire_two_cats() -> Array:
	var G := GameState
	G.cash = 10_000_000
	var coats := WorldDB.CATS.keys()
	G.cat_queue = [String(coats[0]), String(coats[1 % coats.size()])]
	var c1 := G.hire_cat()
	var c2 := G.hire_cat()
	return [int(c1["id"]), int(c2["id"])]


func _grant_all_crafting_unlocks() -> void:
	var G := GameState
	G.cash = 50_000_000
	G.keep_cash = 0
	G.stats["best_threat"] = 40
	G.upgrades["workbench"] = WorldDB.UPGRADES["workbench"]["max"]
	G.upgrades["shed"] = WorldDB.UPGRADES["shed"]["max"]
	G.upgrades["anvil"] = WorldDB.UPGRADES["anvil"]["max"]
	G.mats = {"scrap": 150_000.0, "bits": 150_000.0, "chem": 150_000.0}
	for f in WorldDB.FACTION_ORDER:
		G.rep[f] = 50000.0
		G.favor[f] = 5000.0
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 40
	G.upgrades["engine"] = WorldDB.UPGRADES["engine"]["max"]
	for l in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(l):
			G.lane_blueprints.append(l)
	for fid in FuelDB.ORDER:
		if not G.still_blueprints.has(fid):
			G.still_blueprints.append(fid)
	G.expansions = 4
	for i in G.plots.size():
		G.plots[i]["open"] = true
	var fi := 0
	for fid in FuelDB.ORDER:
		if not G.fuel_built(fid) and fi < G.plots.size():
			if String(G.plots[fi]["fuel"]) == "":
				G.plots[fi]["fuel"] = fid
		if fi < G.plots.size() and String(G.plots[fi]["fuel"]) != "":
			G.plots[fi]["level"] = 10
			G.plots[fi]["tank_level"] = 10
		fi += 1
	for nid in RecipeDB.all_ids():
		G.named[nid] = 500
	for xmat in ExoticDB.MATERIALS:
		G.exo_mats[xmat] = 500


# ----------------------------------------------------------------------- 1. Showroom FOR: <Cat> & Crew 1-click toggle
func _test_showroom_and_crew_toggle() -> void:
	var G := GameState
	G.new_game()
	var ids := _hire_two_cats()
	var cid1: int = ids[0]
	var cid2: int = ids[1]

	var recips := G.order_recipients()
	check(recips.has(0) and recips.has(cid1) and recips.has(cid2), "order_recipients includes player (0) and all hired crew cats")

	# Player orders own build first
	check(G.order_ad("grease_hooch", 0), "Player orders grease_hooch as MY BUILD")
	check(String(G.my_build().get("id", "")) == "grease_hooch", "Player's MY BUILD is grease_hooch")

	# Order Showroom build for Cat 1
	check(G.order_ad("whole_hog_napalm", cid1), "Order whole_hog_napalm for Cat 1 succeeds")
	var co1 := G.crew_order_for(cid1)
	check(not co1.is_empty() and String(co1.get("ad", "")) == "whole_hog_napalm" and int(co1.get("for", 0)) == cid1,
		"Cat 1's Showroom order lives on main 8-Ball list with for == cid1")
	check(bool(co1.get("keep", false)), "Cat 1's build order defaults to MAX OUT BUILD (keep == true)")
	check(String(G.my_build().get("id", "")) == "grease_hooch", "Ordering for Cat 1 does not hijack Player's MY BUILD")

	# Hand-assembled kit on Cat 2 (including an eclectic single set piece + plain lane parts)
	var custom_before := G.custom_ads.size()
	var single_set := G.make_item(SetDB.SETS["whole_hog"]["pieces"][0], 2, [])
	single_set["tier"] = 2
	G.stash.append(single_set)
	G.crew_assign(cid2, int(single_set["uid"]))
	check(G.set_crew_eightball(cid2, true), "1-click 8-Ball toggle enables farming for Cat 2's hand-assembled kit")
	var co2 := G.crew_order_for(cid2)
	var expected_kid := G.cat_kit_ad_id(cid2)
	check(String(co2.get("ad", "")) == expected_kid, "Hand-assembled cat kit creates internal cat_kit_<cid> target")
	check(G.custom_ads.size() == custom_before, "Internal cat_kit_<cid> does not clutter Showroom custom_ads")
	var resolved := BuildAds.get_ad(expected_kid)
	check(not resolved.is_empty() and int(resolved.get("cat_kit", 0)) == cid2, "BuildAds.get_ad resolves cat_kit_<cid> cleanly")
	check(G.build_role(single_set, resolved) == "piece", "Single eclectic set piece on a hand-assembled cat kit is recognized as upgradeable piece")


# ----------------------------------------------------------------------- 2. Manual tweak auto-adaptation
func _test_manual_tweak_auto_adapts() -> void:
	var G := GameState
	G.new_game()
	_grant_all_crafting_unlocks()
	var ids := _hire_two_cats()
	var cid1: int = ids[0]

	G.crew_equip_ad(cid1, "whole_hog_napalm")
	G.set_crew_eightball(cid1, true)
	check(String(G.crew_order_for(cid1).get("ad", "")) == "whole_hog_napalm", "Cat 1 starts locked to Showroom ad whole_hog_napalm")

	# Manually equip a Lance nozzle on Cat 1 (whole_hog_napalm uses Fan nozzle)
	var lance_nozzle := G.craft_lane("lance", 1)
	G.crew_assign(cid1, int(lance_nozzle["uid"]))
	var co_after := G.crew_order_for(cid1)
	var kid := G.cat_kit_ad_id(cid1)
	check(String(co_after.get("ad", "")) == kid, "Manually swapping a slot detaches Cat 1 from Showroom ad to cat_kit_<cid>")
	var spec := BuildAds.get_ad(kid)
	check(String((spec.get("lanes", {}) as Dictionary).get("nozzle", "")) == "lance", "Adapted cat_kit_<cid> tracks the manually chosen Lance nozzle")

	# Running hands_dress_crew must NOT overwrite the manual Lance nozzle tweak!
	G.set_eightball(true)
	G.hands_dress_crew(cid1)
	var e1 := G.find_crew(cid1)
	var worn_noz := G.find_item(int(e1["equipped"].get("nozzle", 0)))
	check(G.item_lane(worn_noz) == "lance", "hands_dress_crew preserves manual Lance nozzle tweak instead of reverting to Fan")

	# Manually changing fuel also updates spec immediately
	G.crew_set_fuel(cid1, 0, "fuel_ion")
	var spec_fuel := BuildAds.get_ad(kid)
	check((spec_fuel.get("fuels", []) as Array).has("fuel_ion"), "Manually changing cat fuel updates cat_kit_<cid> fuels")

	# Explicitly picking a Showroom build again re-locks to that Showroom ad
	G.crew_equip_ad(cid1, "grease_hooch")
	check(String(G.crew_order_for(cid1).get("ad", "")) == "grease_hooch", "Selecting a Showroom build again re-locks Cat 1's active 8-Ball order")


# ----------------------------------------------------------------------- 3. Round-robin runs, ▲/▼ spending priority & cat routing
func _test_round_robin_priority_and_cat_routing() -> void:
	var G := GameState
	G.new_game()
	var ids := _hire_two_cats()
	var cid1: int = ids[0]

	# Unlock maps so both builds have distinct runnable destinations
	G.stats["best_threat"] = 30
	G.upgrades["engine"] = WorldDB.UPGRADES["engine"]["max"]
	for f in WorldDB.FACTION_ORDER:
		G.rep[f] = 50000.0
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 30

	G.order_ad("grease_hooch", 0)         # Player MY BUILD
	G.order_ad("whole_hog_napalm", cid1)  # Cat 1 build
	G.set_eightball(true)
	G.kit_hands = "swap"

	var p_order := G.wear_order()
	var c_order := G.crew_order_for(cid1)
	var p_plan := G.goal_plan(p_order)
	var c_plan := G.goal_plan(c_order)
	check(p_plan.has("dest") and c_plan.has("dest"), "Both Player MY BUILD and Cat 1 build are runnable simultaneously (cat is not wish-list-blocked)")

	G.eightball["rr"] = 0
	var turn0 := G.active_goal("eb")
	G.eightball["rr"] = 1
	var turn1 := G.active_goal("eb")
	check(not is_same(turn0, turn1), "8-Ball round-robin alternates turns between Player MY BUILD and Cat 1's build")

	# Cat destination routing: fixed benchmark map vs AUTO: 8-BALL / OWN BUILD
	G.crew_set_dest(cid1, "junk_bazaar")
	var e1 := G.find_crew(cid1)
	check(String(e1.get("dest_mode", "")) == "fixed" and G.crew_resolve_dest(e1) == "junk_bazaar",
		"Fixed destination mode keeps Cat 1 strictly on Junk Bazaar for build testing")
	G.crew_set_dest(cid1, "auto_eb")
	var expected_dest := String(G.goal_plan(c_order, 0, true).get("dest", ""))
	check(String(e1.get("dest_mode", "")) == "eb" and G.crew_resolve_dest(e1) == expected_dest and expected_dest != "",
		"AUTO: 8-BALL / OWN BUILD routes Cat 1's off-screen runs to its own build's needed destination")

	# ▲/▼ spending priority when Sprinkles are tight
	_grant_all_crafting_unlocks()
	G.eightball_armor()
	for sl in ItemDB.SLOTS:
		var l0 := String(ItemDB.lanes_for_slot(sl)[0])
		var cp := G.craft_lane(l0, 1)
		G.crew_assign(cid1, int(cp["uid"]))
	G.set_crew_eightball(cid1, true)
	c_order = G.crew_order_for(cid1)
	# Put Cat 1's order at index 0 above MY BUILD via move_goal_at
	var c_idx := G.goals().find(c_order)
	while c_idx > 0:
		G.move_goal_at(c_idx, -1, "eb")
		c_idx = G.goals().find(c_order)
	check(is_same(G.goals()[0], c_order), "Moved Cat 1's build order above MY BUILD with ▲")
	var c_part := G.find_item(int(G.find_crew(cid1)["equipped"]["line"]))
	var step_st := G.raise_step(c_part, {}, true)
	var step_cash := int(step_st.get("cost", {}).get("cash", 2000))
	G.keep_cash = 0
	G.cash = G.hands_floor() + maxi(500, step_cash)
	var cat_total_lvl_before := 0
	for sl in ItemDB.SLOTS:
		cat_total_lvl_before += G.part_level(G.find_item(int(G.find_crew(cid1)["equipped"][sl])))
	G._work_all_build_orders()
	var cat_total_lvl_after := 0
	for sl in ItemDB.SLOTS:
		cat_total_lvl_after += G.part_level(G.find_item(int(G.find_crew(cid1)["equipped"][sl])))
	check(cat_total_lvl_after > cat_total_lvl_before, "Top-listed Cat 1 build gets first spending priority when moved above MY BUILD")


# ----------------------------------------------------------------------- 4. Shared vertical upgrades vs. horizontal conflict auto-forking
func _test_shared_vertical_and_conflict_forking() -> void:
	var G := GameState
	G.new_game()
	_grant_all_crafting_unlocks()
	var ids := _hire_two_cats()
	var cid1: int = ids[0]

	# Build a shared Whole Hog nozzle on "fan" worn by BOTH Player and Cat 1
	var wh_noz_id := ""
	for piece in SetDB.SETS["whole_hog"]["pieces"]:
		if String(ItemDB.part_def(piece).get("slot", "")) == "nozzle":
			wh_noz_id = String(piece)
			break
	G.set_blueprints.append(wh_noz_id)
	var shared_noz := G.craft_set_piece(wh_noz_id)
	if G.item_lane(shared_noz) != "fan":
		G.reforge(int(shared_noz["uid"]), "fan")
	var shared_uid := int(shared_noz["uid"])
	G.equipped["nozzle"] = shared_uid
	G.order_ad("whole_hog_napalm", 0) # MY BUILD wants "fan" on nozzle
	G.set_wear("whole_hog_napalm")
	G.kit_hands = "swap"
	G.set_eightball(true)

	# 4a. Compatible sharing: Cat 1 orders whole_hog_fryer (also wants "fan" on nozzle!)
	G.crew_equip_ad(cid1, "whole_hog_fryer")
	G.order_ad("whole_hog_fryer", cid1)
	var noz_copies_before := G.stash.filter(func(it): return String(it.get("base", "")) == wh_noz_id).size()
	G.improve_cat_kit(cid1, BuildAds.get_ad("whole_hog_fryer"), 4)
	var noz_copies_same := G.stash.filter(func(it): return String(it.get("base", "")) == wh_noz_id).size()
	check(noz_copies_same == noz_copies_before, "Compatible shared set piece is NOT duplicated when both builds want Fan nozzle")
	check(G.part_level(G.find_item(shared_uid)) > 110, "Vertical upgrades on shared set piece apply in place for both Player and Cat 1")

	# 4b. Horizontal LANE conflict: Cat 1 switches to a Custom Whole Hog build wanting "lance" on nozzle!
	var cid_custom := G.new_custom_ad("whole_hog_fryer")
	G.set_custom_field(cid_custom, "lane:nozzle", "lance")
	G.order_ad(cid_custom, cid1)
	for pass_k in 4:
		G._work_all_build_orders()
	var player_noz := G.find_item(int(G.equipped["nozzle"]))
	var cat_noz := G.find_item(int(G.find_crew(cid1)["equipped"].get("nozzle", 0)))
	check(int(player_noz["uid"]) == shared_uid and G.item_lane(player_noz) == "fan",
		"Player's shared Whole Hog nozzle stays on Fan lane untouched during horizontal conflict")
	check(not cat_noz.is_empty() and int(cat_noz["uid"]) != shared_uid and G.item_lane(cat_noz) == "lance",
		"8-Ball auto-forks a separate Whole Hog nozzle copy on Lance lane and equips it on Cat 1")

	# 4c. Horizontal MUTATION conflict: Player has a behavior MY BUILD seeks; Cat 1 seeks a different behavior
	var beh_keys := ItemDB.BEHAVIORS.keys()
	var beh_p := String(beh_keys[0])
	var beh_c := String(beh_keys[1])
	var p_custom := G.new_custom_ad("whole_hog_napalm")
	G.set_custom_field(p_custom, "mut:0", beh_p)
	G.order_ad(p_custom, 0)
	G.set_wear(p_custom)
	for pass_p in 4:
		G.cash = 50_000_000
		G.mats = {"scrap": 150_000.0, "bits": 150_000.0, "chem": 150_000.0}
		G._work_all_build_orders()
	# Ensure all parts worn by Player are Q4 Malevolent carrying beh_p, and Cat 1 initially shares those exact uids
	for sl in ItemDB.SLOTS:
		var pit := G.find_item(int(G.equipped.get(sl, 0)))
		if not pit.is_empty():
			pit["quality"] = 4
			pit["behavior"] = beh_p
			G.find_crew(cid1)["equipped"][sl] = int(pit["uid"])
	var c_mut_ad := G.new_custom_ad("whole_hog_napalm")
	G.set_custom_field(c_mut_ad, "mut:0", beh_c)
	G.order_ad(c_mut_ad, cid1)
	for pass_n in 8:
		G.cash = 50_000_000
		G.mats = {"scrap": 150_000.0, "bits": 150_000.0, "chem": 150_000.0}
		G._work_all_build_orders()
	check(String(G.find_item(int(G.equipped["nozzle"])).get("behavior", "")) == beh_p,
		"Player's behavior on shared item is never overwritten by Cat 1's conflicting mutation order")
	var cat_has_beh_c := false
	for sl in ItemDB.SLOTS:
		var cit := G.find_item(int(G.find_crew(cid1)["equipped"].get(sl, 0)))
		if String(cit.get("behavior", "")) == beh_c:
			cat_has_beh_c = true
	check(cat_has_beh_c, "Cat 1 forks/receives its requested mutation on a separate copy without overwriting Player")


# ----------------------------------------------------------------------- 5. Anti-downgrade, completion targets & save/load
func _test_anti_downgrade_completion_and_save_load() -> void:
	var G := GameState
	G.new_game()
	_grant_all_crafting_unlocks()
	var ids := _hire_two_cats()
	var cid1: int = ids[0]
	var cid2: int = ids[1]

	# Anti-downgrade check: Cat 1 wears 3 maxed Whole Hog pieces + a maxed T5+ Malevolent +15 Distiller filter stand-in;
	# a raw T1 Scavenged 4th Whole Hog filter piece in stash would tank stack damage by >60%, so hands_dress_crew must refuse
	# to swap it in when cash == 0, and raise it to T5+ before swapping once affordable!
	var strong_standin := G.craft_lane("distiller", 1)
	while G.can_forge_up(strong_standin):
		G.forge_up(int(strong_standin["uid"]))
	G.forge_plus(int(strong_standin["uid"]))
	while int(strong_standin["quality"]) < 4:
		G.upgrade_quality(int(strong_standin["uid"]))
	while G.can_temper(strong_standin):
		G.cash = 500_000_000
		G.mats = {"scrap": 150_000.0, "bits": 150_000.0, "chem": 150_000.0}
		G.temper(int(strong_standin["uid"]))
	G.crew_assign(cid1, int(strong_standin["uid"]))
	var wh_filt_id := ""
	var other_wh := []
	for piece in SetDB.SETS["whole_hog"]["pieces"]:
		var pslot := String(ItemDB.part_def(piece).get("slot", ""))
		if pslot == "filter":
			wh_filt_id = String(piece)
		elif pslot != "shroud" and pslot != "chassis" and other_wh.size() < 3:
			other_wh.append(String(piece))
	G.set_blueprints.append(wh_filt_id)
	for pid in other_wh:
		G.set_blueprints.append(pid)
		var sp := G.craft_set_piece(String(pid))
		var want_sl := String(BuildAds.get_ad("whole_hog_napalm")["lanes"].get(G.item_slot(sp), ""))
		if want_sl != "" and G.item_lane(sp) != want_sl:
			G.reforge(int(sp["uid"]), want_sl)
		while G.can_forge_up(sp):
			G.forge_up(int(sp["uid"]))
		G.crew_assign(cid1, int(sp["uid"]))
	var weak_set_filt := G.craft_set_piece(wh_filt_id)
	if G.item_lane(weak_set_filt) != "distiller":
		G.reforge(int(weak_set_filt["uid"]), "distiller")
	weak_set_filt["tier"] = 1
	weak_set_filt["quality"] = 1
	weak_set_filt["affixes"] = []
	weak_set_filt.erase("plus")
	weak_set_filt.erase("temper")
	var anti_ad := G.new_custom_ad("whole_hog_napalm")
	G.set_custom_field(anti_ad, "set_n", 4)
	G.order_ad(anti_ad, cid1)
	G.cash = 0
	G.mats = {"scrap": 0.0, "bits": 0.0, "chem": 0.0}
	G.hands_dress_crew(cid1)
	check(int(G.find_crew(cid1)["equipped"].get("filter", 0)) == int(strong_standin["uid"]),
		"Anti-downgrade: hands_dress_crew refuses to replace T5+ Malevolent stand-in with unraised T1 Scavenged set piece")

	# Restore resources -> hands_dress_crew raises weak_set_filt to match and equips it!
	_grant_all_crafting_unlocks()
	G.cash = 500_000_000
	G.hands_dress_crew(cid1)
	check(int(G.find_crew(cid1)["equipped"].get("filter", 0)) == int(weak_set_filt["uid"]) and G.item_tier(weak_set_filt) >= 5,
		"Once affordable, hands_dress_crew raises the set piece to T5+ Malevolent and equips it onto Cat 1")
	G.order_ad("whole_hog_napalm", cid1)

	# STOP WHEN BUILT vs MAX OUT BUILD on Cat 2
	var ak := ItemDB.AFFIXES.keys()
	for sl in ItemDB.SLOTS:
		var lane_id := String(ItemDB.lanes_for_slot(sl)[0])
		var l_part := G.craft_lane(lane_id, 1)
		G.crew_assign(cid2, int(l_part["uid"]))
	G.set_crew_eightball(cid2, true)
	var co2 := G.crew_order_for(cid2)
	for sl in ItemDB.SLOTS:
		var uid := int(G.find_crew(cid2)["equipped"].get(sl, 0))
		var it := G.find_item(uid)
		if not it.is_empty():
			while G.can_forge_up(it):
				G.forge_up(uid)
			if G.can_forge_plus(it):
				G.forge_plus(uid)
			while int(it.get("quality", 1)) < 4:
				G.upgrade_quality(uid)
			it["affixes"] = [{"id": String(ak[0]), "value": 0.0}, {"id": String(ak[1]), "value": 0.0}, {"id": String(ak[2]), "value": 0.0}]
			for ai in 3:
				it["affixes"][ai]["value"] = G.affix_cap(it, ai)
			while G.can_temper(it):
				G.cash = 500_000_000
				G.mats = {"scrap": 150_000.0, "bits": 150_000.0, "chem": 150_000.0}
				if not G.temper(uid):
					break
	# Sync Cat 2's spec to its maxed worn kit
	G.find_crew(cid2)["kit_spec"] = G._build_cat_kit_spec(G.find_crew(cid2))
	check(G.cat_build_finished(cid2), "Cat 2's fully maxed kit reports cat_build_finished == true")
	var plan_maxed := G.goal_plan(co2)
	check(String(plan_maxed.get("blocked", "")).begins_with("finished:"),
		"MAX OUT BUILD cat order yields 8-Ball turns cleanly once 100% maxed")

	# Flip Cat 2 to STOP WHEN BUILT -> _check_orders completes and removes the order!
	G.set_order_keep(String(co2["ad"]), false, cid2)
	var matched := G._check_orders()
	check(not matched.is_empty() and G.crew_order_for(cid2).is_empty(),
		"STOP WHEN BUILT completes and removes the cat order once top-tier pieces & fuels are matched")

	# Save / Load round-trip for Cat 1's active order, dest_mode, and paused 8-Ball
	G.crew_set_dest(cid1, "auto_eb")
	G.set_eightball(true)
	G.crew_set_loop(cid1, true)
	G.crew_stop_run(cid1, false)
	G.find_crew(cid1)["loop"] = true
	G.slot_live = true
	G.autosave = true
	G.save_game()
	G.autosave = false

	check(G.load_game(), "Save with active cat kit order loads cleanly")
	check(not G.eightball_on(), "8-Ball remains OFF on save load")
	check(not bool(G.find_crew(cid1).get("loop", false)), "Cat loop remains OFF on save load")
	var loaded_co1 := G.crew_order_for(cid1)
	check(not loaded_co1.is_empty() and int(loaded_co1.get("for", 0)) == cid1 and String(loaded_co1.get("ad", "")) == "whole_hog_napalm",
		"Cat 1's active 8-Ball Showroom order and recipient `for` persist across save/load")
	check(String(G.find_crew(cid1).get("dest_mode", "")) == "eb", "Cat 1's AUTO: 8-BALL / OWN BUILD dest_mode persists across save/load")


# ----------------------------------------------------------------------- 6. Hub UI smoke check
func _test_hub_ui_controls() -> void:
	var G := GameState
	var hub: Control = (load("res://scenes/hub.tscn") as PackedScene).instantiate() as Control
	add_child(hub)
	await get_tree().process_frame

	var cid1 := int(G.crew[0]["id"])
	hub.call("show_tab", 8)
	await get_tree().process_frame
	var recip_ob: Node = (hub.get("showroom_tab") as Node).find_child("OrderRecipient", true, false)
	check(recip_ob is OptionButton and (recip_ob as OptionButton).item_count >= 2,
		"Showroom displays FOR: YOU / CREW CAT recipient selector")

	hub.call("crew_cat", cid1)
	await get_tree().process_frame
	var eb_toggle: Node = (hub.get("crew_tab") as Node).find_child("CatEightBallToggle", true, false)
	var dest_ob: Node = (hub.get("crew_tab") as Node).find_child("CatDest", true, false)
	check(eb_toggle is Button, "Crew > Cat Kit displays CatEightBallToggle button")
	check(dest_ob is OptionButton and (dest_ob as OptionButton).get_item_text(0).begins_with("AUTO: 8-BALL"),
		"Crew > Cat Kit destination dropdown offers AUTO: 8-BALL / OWN BUILD at index 0")

	hub.call("show_tab", 9)
	await get_tree().process_frame
	var goal_cat: Node = (hub.get("auto_tab") as Node).find_child("GoalCat", true, false)
	check(goal_cat is Button, "8-Ball tab goal card displays CAT jump button for cat kit orders")

	hub.queue_free()
	await get_tree().process_frame
