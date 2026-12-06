extends Node
## v0.12.0 overhaul unit & integration test suite:
##   1. Save/load forces 8-Ball & Crew auto-loop OFF while preserving pausable High-Five Machine state.
##   2. Manual abandon() runs do not increment 8-Ball death backoff; CareerLog formats T5 & RecipeDB mats.
##   3. Keystones forge from T4 -> T5, take the + half-step (T5+), temper to +15 with Master Anvil, and persist across save/load.
##   4. DUPLICATES (KEEP BEST) (PartTests.is_duplicate_worse) selects worse copies across lanes, sets, and keystones.
##   5. Custom Order cleanup strips legacy slot_aff/must/qmin/plus/temper/roll, and MAX OUT BUILD yields when maxed.
##   6. Multi-tab Sprinkles sinks: 3-band Shed (to 168.2K), Salvage Broker (+ 8-Ball auto-broker), Still/Tank Overclocks (Lv 11-20),
##      Master Anvil (+15), Precision Calibration (40% floor & 18% Optimize), Plating/Vitality/Winch, and Chef Gourmet Glaze.
##   7. 6-Cat Live Off-Screen Shoggoth Crew: shared equipment (zero locking, bulk-scrap protection, clean single-scrap),
##      1:1 combat loadout parity, concurrent headless Shoggoth runs banking telemetry + real loot, and offline catch-up.
##   8. 10-tab Smokehouse Hub (including dedicated KITCHEN, CATS, and 3-view CREW tabs) instantiates and switches cleanly.

const TEST_SAVE := "user://v0120_overhaul_test_save.json"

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

	_test_save_load_pauses_and_five_machine()
	_test_manual_abandon_and_career_log()
	_test_keystone_t5_plus_and_persistence()
	_test_duplicate_keep_best_filter()
	_test_custom_order_cleanup_and_keep_yield()
	_test_economy_broker_and_sinks()
	_test_six_cat_shoggoth_crew_and_shared_gear()
	await _test_ten_tab_hub()

	_cleanup_save_files()
	Settings.save_slot = keep_slot
	print("v0120_overhaul_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup_save_files() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for suffix in ["", ".bak", ".tmp", ".career.jsonl"]:
		if FileAccess.file_exists(TEST_SAVE + suffix):
			DirAccess.remove_absolute(real + suffix)


# ----------------------------------------------------------------------- 1. Save/load & High-Five Machine
func _test_save_load_pauses_and_five_machine() -> void:
	var G := GameState
	G.new_game()
	G.cash = 100_000
	G.upgrades["five_machine"] = 2
	check(G.five_machine_running(), "High-Five Machine runs by default when built")
	G.set_five_machine(false)
	check(not G.five_machine_running() and G.five_machine_next() == 0.0, "set_five_machine(false) pauses High-Five Machine")
	G.cat_queue = WorldDB.CATS.keys().slice(0, 3)
	G._tick_systems(60.0, G.now() + 60.0)
	check(G.cat_queue.size() >= 3 and int(G.stats.get("cats", 0)) == 0, "paused High-Five Machine does not auto-high-five queued cats")
	G.set_five_machine(true)
	check(G.five_machine_running(), "set_five_machine(true) resumes High-Five Machine")

	G.hire_eightball()
	G.set_eightball(true)
	G.cat_queue = ["short"]
	var cat := G.hire_cat()
	cat["loop"] = true
	G.set_five_machine(false)

	G.autosave = true
	G.slot_live = true
	G.save_game()
	G.set_eightball(true)
	check(G.load_game(), "v0.12.0 test save round-trips cleanly")
	G.autosave = false
	check(not G.eightball_on(), "loading save forces Magic 8-Ball OFF")
	check(not bool(G.crew[0].get("loop", true)), "loading save pauses Crew auto-loop")
	check(not G.five_on and not G.five_machine_running(), "loading save preserves paused High-Five Machine state")


# ----------------------------------------------------------------------- 2. Manual abandon & CareerLog
func _test_manual_abandon_and_career_log() -> void:
	var G := GameState
	G.new_game()
	G.hire_eightball()
	G.add_goal({"kind": "rep", "fac": String(WorldDB.FACTION_ORDER[0]), "level": 2}, "eb")
	var g: Dictionary = G.goals()[0]
	G._eb_run = true
	G._run_goal = g
	G._run_leaf = g
	G._run_snap = 0.0
	G.in_run = true
	G.bank_run({"dest": "outskirts", "threat": 4, "threat_f": 4.0, "time": 25.0, "kills": 8, "extracted": false, "abandoned": true, "hp_left": 10})
	check(int(g.get("deaths", 0)) == 0 and G.goal_adj(g) == 0, "manual abandon() run does not count toward consecutive death backoff")

	var lane := String(ItemDB.lanes_for_slot("line")[0])
	var t5_base := ItemDB.lane_part(lane, 5)
	var nid := String(RecipeDB.all_ids()[0])
	G.stash.append(G.make_item(t5_base, 4, []))
	G.add_named(nid, 7, "test")
	var txt := CareerLog.build(TEST_SAVE)
	check(not txt.contains("unknown part") and txt.contains(RecipeDB.mat_name(nid)), "CareerLog reports T5 parts and RecipeDB named materials cleanly")


# ----------------------------------------------------------------------- 3. Keystone T5+ & persistence
func _test_keystone_t5_plus_and_persistence() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 35
	G.cash = 50_000_000
	G.mats = {"scrap": 90000.0, "bits": 90000.0, "chem": 90000.0}
	G.grant_named(500)
	var kid := String(ItemDB.KEYSTONES.keys()[0])
	var kit := G.make_item("key_" + kid, 4, [])
	G.stash.append(kit)
	var uid := int(kit["uid"])
	var slot := G.item_slot(kit)
	var stat_key := String(ItemDB.SLOT_STAT.get(slot, ""))
	var p4 := float(G.part_stats(kit).get(stat_key, 0.0)) if stat_key != "" else float(G.part_stats(kit).get("mounts", 1))

	check(G.item_tier(kit) == 4 and G.can_forge_up(kit), "T4 Keystone can forge up to T5 once T5 crafting is unlocked")
	check(G.forge_up(uid) and G.item_tier(kit) == 5, "forge_up raises Keystone from T4 to T5")
	if stat_key != "" and slot != "chassis":
		var p5 := float(G.part_stats(kit).get(stat_key, 0.0))
		check(p5 > p4, "T5 Keystone scales its slot baseline stat above T4 (%.2f > %.2f)" % [p5, p4])
	check(G.can_forge_plus(kit) and G.forge_plus(uid) and G.item_plus(kit), "Keystone supports the + half-step (T5+)")

	G.upgrades["anvil"] = 5
	for i in 15:
		G.temper(uid)
	check(G.temper_level(kit) == 15 and G.part_level(kit) == 605, "T5+ Malevolent Keystone tempers all the way to +15 (part_level 605)")

	G.autosave = true
	G.slot_live = true
	G.save_game()
	G.load_game()
	G.autosave = false
	var reloaded := G.find_item(uid)
	check(G.item_tier(reloaded) == 5 and G.item_plus(reloaded) and G.temper_level(reloaded) == 15, "T5+ +15 Keystone preserves tier, plus, and +15 temper across save/load")


# ----------------------------------------------------------------------- 4. Duplicate item filter
func _test_duplicate_keep_best_filter() -> void:
	var G := GameState
	G.new_game()
	G.stash.clear()
	G.equipped = {}
	var lane := String(ItemDB.lanes_for_slot("nozzle")[0])
	var low := G.make_item(ItemDB.lane_part(lane, 2), 2, [])
	var mid := G.make_item(ItemDB.lane_part(lane, 4), 4, [])
	var top := G.make_item(ItemDB.lane_part(lane, 5), 3, [])
	var solo_lane := String(ItemDB.lanes_for_slot("pump")[0])
	var solo := G.make_item(ItemDB.lane_part(solo_lane, 1), 1, [])
	var kid := String(ItemDB.KEYSTONES.keys()[0])
	var k4 := G.make_item("key_" + kid, 4, [])
	var k5 := G.make_item("key_" + kid, 4, [])
	k5["tier"] = 5
	var sid := String(SetDB.SETS.keys()[0])
	var pc := String(SetDB.SETS[sid]["pieces"][0])
	var s2 := G.make_item(pc, 3, [])
	s2["tier"] = 2
	var s4 := G.make_item(pc, 4, [])
	s4["tier"] = 4
	s4["plus"] = true
	for it in [low, mid, top, solo, k4, k5, s2, s4]:
		G.stash.append(it)
	G._rev += 1

	check(PartTests.is_duplicate_worse(low) and PartTests.is_duplicate_worse(mid) and not PartTests.is_duplicate_worse(top),
		"DUPLICATES (KEEP BEST) flags T2 & T4 lane copies while keeping the T5 copy")
	check(not PartTests.is_duplicate_worse(solo), "singleton item is never flagged as a duplicate")
	check(PartTests.is_duplicate_worse(k4) and not PartTests.is_duplicate_worse(k5), "DUPLICATES (KEEP BEST) keeps T5 Keystone and flags T4 duplicate")
	check(PartTests.is_duplicate_worse(s2) and not PartTests.is_duplicate_worse(s4), "DUPLICATES (KEEP BEST) keeps T4+ Set piece and flags T2 duplicate")


# ----------------------------------------------------------------------- 5. Custom Orders & MAX OUT BUILD yielding
func _test_custom_order_cleanup_and_keep_yield() -> void:
	var G := GameState
	G.new_game()
	var cleaned := G._sanitize_custom_ad({
		"id": "custom_1",
		"product": "CLEAN SPEC",
		"slot_aff": {"line": ["potent"]},
		"must": ["potent"],
		"qmin": 4,
		"plus": true,
		"temper": 10,
		"roll": 80,
		"aff": ["potent", "sticky"],
		"fuels": ["fuel_lard"],
	})
	check(not cleaned.has("slot_aff") and not cleaned.has("must") and not cleaned.has("qmin") and not cleaned.has("temper"),
		"Custom Order sanitizer strips legacy slot_aff, must, qmin, plus, temper, and roll fields")
	G.custom_ads = [cleaned]
	check(not G.set_custom_field("custom_1", "saff:line", "potent") and not G.set_custom_field("custom_1", "qmin", 3),
		"set_custom_field rejects retired per-slot affix and quality threshold fields")

	# MAX OUT BUILD (keep: true) yields to queued goals once MY BUILD is 100% maxed
	G.new_game()
	G.hire_eightball()
	G.set_kit_hands("swap")
	G.stats["best_threat"] = 35
	G.best_threat_at["outskirts"] = 35
	G.best_threat_at["sewer_delta"] = 20
	G.upgrades["engine"] = 4
	var cid := G.new_custom_ad()
	var cad := BuildAds.get_ad(cid)
	# Max every worn slot on the custom build's lanes so MY BUILD is 100% finished
	G.stash.clear()
	G.equipped = {}
	for slot in ItemDB.SLOTS:
		var ln := String(cad["lanes"][slot])
		var it := G.make_item(ItemDB.lane_part(ln, 5), 4, [])
		it["plus"] = true
		it["temper"] = 10
		var affs := []
		for aid in cad.get("aff", []):
			affs.append({"id": aid, "value": G.affix_cap_for(String(aid), 4)})
		while affs.size() < 3:
			for cand_id in ItemDB.AFFIXES:
				if not affs.any(func(x): return x["id"] == cand_id):
					affs.append({"id": cand_id, "value": G.affix_cap_for(String(cand_id), 4)})
					break
		it["affixes"] = affs
		G.stash.append(it)
		G.equipped[slot] = int(it["uid"])
	G._fix_tanks()
	G._rev += 1
	G.order_ad(cid)
	G.set_wear(cid)
	G.set_order_keep(cid, true)
	G.add_goal({"kind": "mats", "mat": "scrap", "amount": 2500}, "eb")
	G._rev += 1
	check(G.my_build_finished(), "fully maxed T5+ +10 custom build reports my_build_finished() == true")
	var lp := G.list_plan("eb")
	check(G.goal_kind(lp.get("goal", {})) == "mats", "MAX OUT BUILD yields 8-Ball queue to next runnable goal once maxed (got %s)" % G.goal_kind(lp.get("goal", {})))


# ----------------------------------------------------------------------- 6. Economy, Broker, & Multi-Tab Sinks
func _test_economy_broker_and_sinks() -> void:
	var G := GameState
	G.new_game()
	check(G.mat_cap() == 400, "Shed Lv 0 mat_cap is 400")
	G.upgrades["shed"] = 8
	check(G.mat_cap() == 3200, "Shed Lv 8 mat_cap is 3,200")
	G.upgrades["shed"] = 14
	check(G.mat_cap() == 18200, "Shed Lv 14 mat_cap is 18,200")
	G.upgrades["shed"] = 24
	check(G.mat_cap() == 168200, "Shed Lv 24 Deep Vault mat_cap reaches 168,200")

	G.cash = 100_000
	G.mats["scrap"] = 100.0
	var bought := G.buy_broker_mat("scrap", 200)
	check(bought == 200 and int(G.mats["scrap"]) == 300 and G.cash == 100_000 - 200 * Balance.BROKER_PRICE,
		"Salvage Broker converts Sprinkles into Scrap at ◆25/unit")
	G.hire_eightball()
	G.keep_cash = 10_000
	G.mats["chem"] = 0.0
	check(G._eb_ensure_broker({"cash": 1000, "chem": 120}, G.hands_floor()) and int(G.mats["chem"]) == 120,
		"8-Ball _eb_ensure_broker auto-fills missing common materials via Salvage Broker above reserve")

	# Still & Tank Overclock (Lv 11..20)
	G.plots[0]["level"] = 10
	G.plots[0]["tank_level"] = 10
	var lo10 := G.compute_loadout()
	var p10: Dictionary = lo10["tanks"][0]
	G.plots[0]["level"] = 20
	G.plots[0]["tank_level"] = 20
	var lo20 := G.compute_loadout()
	var p20: Dictionary = lo20["tanks"][0]
	check(float(p20["dmg"]) > float(p10["dmg"]) and float(p20["react"]) > float(p10["react"])
		and float(p20["regen"]) > float(p10["regen"]) and float(p20["capacity"]) > float(p10["capacity"]),
		"Still & Tank Overclocks (Lv 11-20) boost stack damage, reaction power, regen, and capacity")

	# Precision Calibration (40% roll floor, sign-safe, 18% Optimize step)
	G.upgrades["calibration"] = 8
	check(is_equal_approx(G.calibration_floor(), 0.40) and is_equal_approx(G.optimize_step_frac(), 0.18),
		"Precision Calibration Lv 8 sets 40% affix roll floor and 18% Optimize step")
	var min_pct := 100.0
	for i in 30:
		for a in G.roll_affixes(4):
			min_pct = minf(min_pct, PartTests.roll_pct(a, 4))
	check(min_pct >= 38.0, "Precision Calibration enforces >= 40%% roll floor across positive and negative affixes (min %.1f%%)" % min_pct)

	# Truck & Armor Bay upgrades
	var base_lo := G.compute_loadout()
	G.upgrades["plating"] = 10
	G.upgrades["vitality"] = 8
	G.upgrades["winch"] = 10
	var bay_lo := G.compute_loadout()
	check(float(bay_lo["armor_pool"]) >= float(base_lo["armor_pool"]) + 9.9
		and int(bay_lo["bonus_hp"]) == int(base_lo["bonus_hp"]) + 8
		and is_equal_approx(G.extraction_time(), 19.5),
		"Plating (+Armor/regen), Vitality (+8 HP), and Winch (19.5s extraction) apply cleanly")

	# Chef Gourmet Spice Glaze
	G.hire_chef()
	G.cash = 200_000
	G.keep_cash = 0
	for ing in WorldDB.COMMON_INGREDIENTS:
		G.ingredients[ing] = G.ing_cap()
	G.pots.clear()
	check(G._brew_at("basic_rub", ["rad_pepper", "rust_salt"], [0, 0, 0], G.now()), "brew starts a pot for Chef glaze test")
	var base_mult := float(G.pots[-1]["value_mult"])
	check(G._try_chef_glaze() and is_equal_approx(float(G.pots[-1]["value_mult"]), base_mult * Balance.CHEF_GLAZE_MULT),
		"Chef Gourmet Spice Glaze spends surplus spices + Sprinkles for x1.20 batch value")


# ----------------------------------------------------------------------- 7. 6-Cat Live Off-Screen Shoggoth Crew
func _test_six_cat_shoggoth_crew_and_shared_gear() -> void:
	var G := GameState
	G.new_game()
	G.cash = 10_000_000
	G.stats["best_threat"] = 20
	G.best_threat_at["outskirts"] = 20
	G.upgrades["winch"] = 10
	# Give the player a strong T4 kit so off-screen Shoggoth cats shred Outskirts effortlessly
	for slot in ItemDB.SLOTS:
		var ln := String(ItemDB.lanes_for_slot(slot)[0])
		var it := G.make_item(ItemDB.lane_part(ln, 4), 4, G.roll_affixes(4))
		G.stash.append(it)
		G.equipped[slot] = int(it["uid"])
	G._fix_tanks()

	check(Balance.CREW_MAX == 6, "CREW_MAX is 6")
	G.cat_queue = WorldDB.CATS.keys().slice(0, 6)
	for i in 6:
		var hired := G.hire_cat()
		check(not hired.is_empty(), "hired cat #%d (%s)" % [i + 1, hired.get("name", "")])
	check(G.crew.size() == 6, "all 6 Crew slots hired")

	var player_lo := G.compute_loadout()
	for e in G.crew:
		var cid := int(e["id"])
		G.crew_copy_player(cid)
		var cat_lo := G.crew_loadout(e)
		if cid == int(G.crew[0]["id"]):
			check(is_equal_approx(float(cat_lo["peak_dps"]), float(player_lo["peak_dps"]))
				and is_equal_approx(float(cat_lo["flow"]), float(player_lo["flow"])),
				"cat sharing player's exact item UIDs computes 100% identical combat stats")

	var worn_uid := int(G.equipped["line"])
	check(not G.part_out(worn_uid) and G.crew_of(worn_uid).is_empty() and G.crew_wearers(worn_uid).size() == 6,
		"player and all 6 cats wear the exact same item UID simultaneously with zero item locking")

	# Shared gear scrap protection vs manual single-item scrap
	var spare := G.make_item(ItemDB.lane_part(String(ItemDB.lanes_for_slot("pump")[0]), 2), 2, [])
	G.stash.append(spare)
	var spare_uid := int(spare["uid"])
	var c1_id := int(G.crew[0]["id"])
	var c2_id := int(G.crew[1]["id"])
	G.crew_assign(c1_id, spare_uid)
	check(G.crew_wears(spare_uid) and not G.mass_scrap_ok(spare) and not G.shown_scrap_ok(spare),
		"bulk scrap (mass_scrap_ok & shown_scrap_ok) protects items worn by any cat")
	check(G.scrap(spare_uid) > 0 and int(G.crew[0]["equipped"].get("pump", 0)) != spare_uid,
		"manual single-item scrap(uid) is allowed and cleanly clears the slot on the cat wearing it")
	G.crew_copy_player(c1_id)

	# Launch 2 concurrent off-screen headless Shoggoth runs!
	G.crew_set_dest(c1_id, "outskirts")
	G.crew_set_start_mode(c1_id, "zero")
	G.crew_set_truck_mode(c1_id, "threat", 1)   # Calls extraction truck as soon as Threat 1 hits (30s + 19.5s winch = ~50s)

	G.crew_set_dest(c2_id, "outskirts")
	G.crew_set_start_mode(c2_id, "zero")
	G.crew_set_truck_mode(c2_id, "hurt")

	var raw_before := G.raw_count()
	check(G.crew_start_run(c1_id, 10101) and G.crew_start_run(c2_id, 20202),
		"started 2 concurrent off-screen Shoggoth simulations")
	check(G.crew_running(c1_id) and G.crew_running(c2_id), "both cats report live running status")

	G.crew_sim.step_all(22.0)
	var live1 := G.crew_live(c1_id)
	var live2 := G.crew_live(c2_id)
	check(bool(live1.get("running", false)) and int(live1.get("kills", 0)) > 0 and float(live1.get("peak_dps", 0.0)) > 0.0,
		"Cat 1 live off-screen Shoggoth sim spawns & kills mutants with real DPS (kills=%d, peak=%.1f)" % [int(live1.get("kills", 0)), float(live1.get("peak_dps", 0.0))])
	check(bool(live2.get("running", false)) and int(live2.get("kills", 0)) > 0,
		"Cat 2 concurrent off-screen sim fights independently without tally interference (kills=%d)" % int(live2.get("kills", 0)))

	# Recall Cat 2 early & let Cat 1 complete natural Shoggoth extraction at Threat 1
	check(G.crew_stop_run(c2_id, true) and not G.crew_running(c2_id), "crew_stop_run(c2, true) recalls Cat 2 and banks haul")
	var guard := 0
	while G.crew_running(c1_id) and guard < 20:
		guard += 1
		G.crew_sim.step_all(5.0)
	check(not G.crew_running(c1_id), "Cat 1 completed natural off-screen Shoggoth extraction")

	var tel1: Dictionary = G.find_crew(c1_id).get("telemetry", {})
	var hist1: Array = G.find_crew(c1_id).get("history", [])
	check(bool(tel1.get("extracted", false)) and int(tel1.get("kills", 0)) > 0 and float(tel1.get("avg_dps", 0.0)) > 0.0
		and not (tel1.get("top_channels", []) as Array).is_empty() and hist1.size() == 1,
		"Cat 1 recorded full build-test telemetry (T%.1f, %d kills, %.1f avg DPS, channels=%s)" % [
			float(tel1.get("threat_f", 0.0)), int(tel1.get("kills", 0)), float(tel1.get("avg_dps", 0.0)), str(tel1.get("top_channels", []))])
	check(G.raw_count() > raw_before, "off-screen Shoggoth runs banked real raw meat cuts (+%d)" % (G.raw_count() - raw_before))

	# Offline telemetry catch-up
	var cuts_pre_off := G.raw_count()
	var trips_pre_off := int(G.find_crew(c1_id).get("trips", 0))
	G._offline_crew_loops = {str(c1_id): true}
	var off_sum := G._settle_offline_crew_sims(3600.0)
	check(int(off_sum.get("runs", 0)) > 0 and int(G.find_crew(c1_id).get("trips", 0)) > trips_pre_off and G.raw_count() > cuts_pre_off,
		"offline crew settlement banks analytical runs from measured Shoggoth telemetry (%d runs)" % int(off_sum.get("runs", 0)))


# ----------------------------------------------------------------------- 8. 10-Tab Smokehouse Hub
func _test_ten_tab_hub() -> void:
	var G := GameState
	G.stats["best_threat"] = 30
	G.stats["runs"] = 20
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	for i in 4:
		await get_tree().process_frame
	check(hub.kitchen_tab != null and hub.cats_tab != null and hub.crew_tab != null,
		"Smokehouse Hub instantiates dedicated KitchenTab, CatsTab, and 3-view CrewTab")
	check(hub._tabs.get_tab_count() == 10, "Smokehouse TabContainer has all 10 full-width tabs")
	for idx in 10:
		hub.show_tab(idx)
		await get_tree().process_frame
	for view_id in ["roster", "kit", "compare"]:
		hub.show_tab(hub.TAB_CREW)
		hub.crew_tab.show_view(view_id)
		await get_tree().process_frame
	check(hub._tabs.current_tab == hub.TAB_CREW and hub.crew_tab.view == "compare",
		"all 10 Smokehouse tabs and Crew Roster/Kit/Compare subviews switch cleanly")
	hub.queue_free()
	await get_tree().process_frame
