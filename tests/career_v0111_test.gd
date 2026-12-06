extends Node
## v0.11.1 career-log regression suite:
##   1. older_save() skips empty unplayed 0-run saves so booting an intermediate build briefly
##      does not shadow a real played career (while preserving 0-run prestiged New Truck saves).
##   2. Removing the worn MY BUILD goal transfers MY BUILD to the next player gear build on the
##      8-Ball's list (and leaves wear_none false when none remain so the next build ordered becomes MY BUILD).
##   3. plan_my_swap() / match_plan() / hands_dress() raise and equip T4 Keystones (max level 450)
##      and T5 Exotics (max level 550) over T5 Prime +10 stand-ins (level 600), and _start_session()
##      dresses an imported save immediately so MY BUILD can finish.
##   4. Economy ledger books incoming and outgoing meat cuts cleanly without divide-by-zero percentages.

const TEST_SAVE := "user://career_v0111_test_save.json"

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
	G.autosave = false
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	_test_older_save_skips_empty()
	_test_remove_goal_transfers_my_build()
	_test_keystone_and_exotic_swap_over_prime_standins()
	_test_cuts_ledger_and_legacy_zero_earned()
	print("career_v0111_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _test_older_save_skips_empty() -> void:
	var G := GameState
	G.new_game()
	var dir := ProjectSettings.globalize_path("user://")
	var empty_p := dir.path_join("tmp_empty_old_save.json")
	var played_p := dir.path_join("tmp_played_old_save.json")
	var prestige_p := dir.path_join("tmp_prestige_old_save.json")
	var f1 := FileAccess.open(empty_p, FileAccess.WRITE)
	f1.store_string(JSON.stringify({"version": 3, "cash": 0, "stats": {"runs": 0, "best_threat": 0}, "stash": [1, 2, 3, 4, 5, 6, 7], "crew": []}))
	f1.close()
	var f2 := FileAccess.open(played_p, FileAccess.WRITE)
	f2.store_string(JSON.stringify({"version": 3, "cash": 4200, "stats": {"runs": 18, "best_threat": 12}, "stash": [1, 2, 3, 4, 5, 6, 7], "crew": []}))
	f2.close()
	var f3 := FileAccess.open(prestige_p, FileAccess.WRITE)
	f3.store_string(JSON.stringify({"version": 3, "cash": 0, "stats": {"runs": 0, "best_threat": 0}, "legacy": {"level": 1, "berries": 25}, "stash": [1, 2, 3, 4, 5, 6, 7], "crew": []}))
	f3.close()
	check(not G._old_save_has_progress(empty_p), "empty 0-run T0 save is recognized as having no progress")
	check(G._old_save_has_progress(played_p), "played save with runs/cash is recognized as having progress")
	check(G._old_save_has_progress(prestige_p), "0-run prestiged New Truck save with Spicy Level / Berries is preserved as having progress")
	DirAccess.remove_absolute(empty_p)
	DirAccess.remove_absolute(played_p)
	DirAccess.remove_absolute(prestige_p)


func _test_remove_goal_transfers_my_build() -> void:
	var G := GameState
	G.new_game()
	G.hire_eightball()
	var src_id := ""
	for ad in BuildAds.ADS:
		if String(ad.get("product", "")) == "Whole Hog Ferment":
			src_id = String(ad["id"])
			break
	if src_id == "":
		src_id = String(BuildAds.ADS[0]["id"])
	G.order_ad(src_id)
	check(String(G.wear_order().get("ad", "")) == src_id, "first ordered build becomes MY BUILD")
	var cid := G.new_custom_ad(src_id)
	G.order_ad(cid)
	check(G.goals().size() == 2 and String(G.wear_order().get("ad", "")) == src_id, "cloned custom build queues behind original MY BUILD")
	G.remove_goal_at(0, "eb")
	check(String(G.wear_order().get("ad", "")) == cid and G.equip_mode == "build:" + cid, "removing original MY BUILD transfers MY BUILD to remaining player build (%s)" % cid)
	G.remove_goal_at(0, "eb")
	check(G.wear_order().is_empty() and not bool(G.eightball.get("wear_none", false)), "removing last build clears wear without locking wear_none")
	G.order_ad(cid)
	check(String(G.wear_order().get("ad", "")) == cid, "ordering another build after clearing the list auto-marks MY BUILD again")


func _test_keystone_and_exotic_swap_over_prime_standins() -> void:
	var G := GameState
	G.new_game()
	G.hire_eightball()
	G.set_kit_hands("swap")
	G.stats["best_threat"] = 37
	G.upgrades["workbench"] = 14
	G.cash = 5_000_000
	G.mats = {"scrap": 4950.0, "bits": 4950.0, "chem": 4950.0}
	for k in RecipeDB.MUTANT:
		G.named["mut_" + String(k)] = 500
	for k in RecipeDB.PLACE:
		G.named["plc_" + String(k)] = 500
		G.named["tro_" + String(k)] = 500
	G.named["ichor"] = 500
	for s in ["fuel_lard", "fuel_napalm", "fuel_thermite"]:
		if not G.still_blueprints.has(s):
			G.still_blueprints.append(s)
	G.expand()
	G.build_still(1, "fuel_napalm")
	G.build_still(2, "fuel_thermite")

	var wh_id := ""
	for ad in BuildAds.ADS:
		if String(ad.get("product", "")) == "Whole Hog Ferment":
			wh_id = String(ad["id"])
			break
	var cid := G.new_custom_ad(wh_id)
	G.set_custom_field(cid, "lane:chassis", "carousel")
	G.order_ad(cid)
	G.set_wear(cid)
	var ad := G.my_build()

	# Equip T5 Malevolent +10 Whole Hog set pieces in the 5 non-special slots, and T5 Prime Malevolent +10 stand-ins (level 600) in chassis & shroud.
	G.stash.clear()
	var uid := 100
	var muts := {"line": "spread", "nozzle": "alchemist", "pump": "crowd_pleaser", "igniter": "outbreak", "filter": "volatile"}
	for slot in ["line", "nozzle", "pump", "igniter", "filter"]:
		uid += 1
		var pid: String = "whole_hog_" + String(slot)
		var it := {"uid": uid, "base": pid, "tier": 5, "plus": true, "quality": 4, "temper": 10, "lane": String(ad["lanes"][slot]), "affixes": [], "behavior": muts[slot], "locked": true}
		G.stash.append(it)
		G.equipped[slot] = uid
	# Stand-in chassis: T5 Prime q4 +10 carousel (part_level == 600)
	var ch_standin := {"uid": 201, "base": ItemDB.lane_part("carousel", 5), "plus": true, "quality": 4, "temper": 10, "lane": "carousel", "affixes": [], "locked": true}
	# Stand-in shroud: T5 Prime q4 +10 heatsink (part_level == 600)
	var sh_standin := {"uid": 202, "base": ItemDB.lane_part("heatsink", 5), "plus": true, "quality": 4, "temper": 10, "lane": "heatsink", "affixes": [], "locked": true}
	G.stash.append(ch_standin)
	G.stash.append(sh_standin)
	G.equipped["chassis"] = 201
	G.equipped["shroud"] = 202
	G._fix_tanks()
	G.tanks[0]["fuel"] = "fuel_napalm"
	if G.tanks.size() > 1:
		G.tanks[1]["fuel"] = "fuel_lard"
	check(G.part_level(ch_standin) == 600 and G.part_level(sh_standin) == 600, "worn stand-ins sit at part_level 600 (T5 Prime q4 +10)")

	# Unworn T4 q1 +10 Hanging Mist keystone (*cull, level 420) and T5 q2 +10 Swamp-King Altar exotic (level 530) in stash.
	var key_base := ""
	for p in ItemDB.PARTS:
		if String(ItemDB.PARTS[p].get("keystone", "")) == BuildAds.key_id(ad):
			key_base = p
			break
	var exo_base := String(BuildAds.upgrade(ad).get("id", ""))
	var key_it := {"uid": 301, "base": key_base, "quality": 1, "temper": 10, "affixes": [], "behavior": "cull", "locked": true}
	var exo_it := {"uid": 302, "base": exo_base, "quality": 2, "temper": 10, "lane": "carousel", "affixes": [], "locked": true}
	G.stash.append(key_it)
	G.stash.append(exo_it)

	var mp_key := G.match_plan(key_it, 600)
	var mp_exo := G.match_plan(exo_it, 600)
	check(bool(mp_key["reaches"]) and int(mp_key["top_level"]) == 600, "match_plan recognizes T5+ keystone ceiling (600) against level 600 stand-in")
	check(bool(mp_exo["reaches"]) and int(mp_exo["top_level"]) == 550, "match_plan recognizes T5 exotic ceiling (550) against level 600 stand-in")

	G._start_session()
	var worn_shroud := G.find_item(int(G.equipped["shroud"]))
	var worn_chassis := G.find_item(int(G.equipped["chassis"]))
	check(int(worn_shroud.get("uid", 0)) == 301 and int(worn_shroud.get("quality", 0)) == 4, "_start_session -> hands_dress raises Hanging Mist to Malevolent (q4) and equips it over Prime stand-in")
	check(int(worn_chassis.get("uid", 0)) == 302 and int(worn_chassis.get("quality", 0)) == 4, "_start_session -> hands_dress raises Swamp-King Altar to Malevolent (q4) and equips it over Prime stand-in")
	check(G.ad_match_missing(ad).is_empty(), "Whole Hog Ferment (MINE) now has zero missing pieces/mutations (%s)" % str(G.ad_match_missing(ad)))


func _test_cuts_ledger_and_legacy_zero_earned() -> void:
	var G := GameState
	G.new_game()
	G.prepare_run()
	G.bank_run({"extracted": true, "threat": 5.0, "time": 90.0, "kills": 20, "dest": "outskirts", "raw": {"rib@1.0": [25, 1.0]}, "mats": {}, "ingredients": {}, "cook_frac": 0.0})
	var tot := G.ledger_totals("cuts")
	check(int(tot["earned"]) == 25 and int(CareerLog.resource_now("cuts")) == 25, "bank_run books incoming raw cuts to the economy ledger and CareerLog.resource_now('cuts') reports held cuts")
	G.cooked_meat.append({"cut": "rib", "qty": 5, "value": 2.0, "taste": [0, 0, 0]})
	G.sell_all(G.now())
	tot = G.ledger_totals("cuts")
	check(int(tot["spent"]) == 5, "sell_all books outgoing sold cuts to the economy ledger")

	# Legacy pre-v0.11.1 ledger state with spent > 0 and earned == 0 must not print astronomically inflated percentages.
	G.ledger["cuts"] = {"in": {}, "out": {"the shoggoth hatch": 152437.0}, "capped": 0.0}
	var lines := PackedStringArray()
	CareerLog.economy(lines)
	var txt := "\n".join(lines)
	check(txt.contains("meat cuts") and not txt.contains("15243700%"), "CareerLog.economy formats legacy 0-earned cuts cleanly without 15243700%")
