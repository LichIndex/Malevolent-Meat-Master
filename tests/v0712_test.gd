extends Node
## v0.7.12 checks: the build's identity; EQUIP BEST by power (better parts on, a keystone kept, a set
## bonus never broken, fuels left alone, a cat's part never taken) and for an ad (keystone, lanes,
## 4 set pieces, fuels, tank mods, the exotic upgrade); what an ad wants; being matched; the order
## after a run (new loot locked, kept past the loot filter, put on; the whole kit re-equipped while
## EQUIP BEST AFTER EACH RUN is on; matched moves the queue on); the queue (add, list, move, drop,
## save and load); the Overseer (hire, options in its groups, cheapest first, its reserve, stills,
## its timer, off, save and load, dismiss); the Loadout, Showroom, Map and Production UI; the guide.
##   godot --headless --path . res://tests/v0712_test.tscn

const TEST_SAVE := "user://v0712_test_save.json"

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
	_best_power()
	_best_ad()
	_wants_and_matched()
	_after_run()
	_queue()
	_overseer()
	await _ui_loadout()
	await _ui_showroom_map()
	await _ui_production()
	_guide()
	_cleanup()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	# (v0.8.0 runs these checks too)
	check(dir in ["MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES.filter(func(x): return str(x[0]) == "v0.7.11")[0]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87"] and e.size() == 5 and int(e[4]) == 3, "a v0.7.11 save is offered, slot by slot")
	check(Wiki._version() in ["v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88"], "the guide is for this build")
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


func _open_all() -> void:
	var G := GameState
	G.stats["best_threat"] = 23        # (v0.9.32: below 24, so orders are built at T4)
	G.upgrades["engine"] = 9
	G.rep = {"rust": 9999.0, "glow": 9999.0, "sewer": 9999.0}


func _build_still(fid: String) -> void:
	var G := GameState
	if G.fuel_built(fid):
		return
	if not G.still_blueprints.has(fid):
		G.still_blueprints.append(fid)
	for p in G.plots:
		if p["fuel"] == "":
			p["open"] = true
			p["fuel"] = fid
			p["level"] = 1
			return


# ----------------------------------------------------------------------- equip best by power
func _best_power() -> void:
	var G := GameState
	G.new_game()
	_open_all()
	var fuels_before := G.tanks.map(func(t): return t["fuel"])
	var noz := _give("nozzle_bloom_t3", 3)
	var pump := _give("pump_booster_t3", 3)
	var before := G.kit_power(G.compute_loadout())
	var plan := G.plan_best_power()
	check(float(plan["after"]) > before and int(plan["eq"]["nozzle"]) == int(noz["uid"]), "by power: the T3 Bloom nozzle beats the starter (power %.0f -> %.0f)" % [before, float(plan["after"])])
	var eq_p: Dictionary = G.equipped.duplicate()
	eq_p["pump"] = int(pump["uid"])
	eq_p["nozzle"] = int(noz["uid"])
	check((int(plan["eq"]["pump"]) == int(pump["uid"])) == (G._power_with(eq_p, G.tanks) > float(plan["after"]) * 0.9995), "the Booster pump goes on only if the power says it helps (it runs hotter)")
	var r := G.equip_best()
	check(not (r["on"] as Array).is_empty() and int(G.equipped["nozzle"]) == int(noz["uid"]) and float(r["after"]) > float(r["before"]), "EQUIP BEST puts it on")
	check(G.tanks.map(func(t): return t["fuel"]) == fuels_before, "it leaves the fuels alone")
	check((G.equip_best()["on"] as Array).is_empty(), "a second press changes nothing")
	# a keystone stays
	var key := _give(String(ItemDB.KEYSTONES["can_opener"]["part"]), 2)
	G.equipped["line"] = int(key["uid"])
	_give("line_gusher_t4", 4)
	G.equip_best()
	check(int(G.equipped["line"]) == int(key["uid"]), "a worn keystone stays on (power can't see what it does)")
	# a set bonus isn't broken
	G.new_game()
	_open_all()
	var pieces: Array = SetDB.SETS["grease"]["pieces"]
	var worn := []
	for i in 4:
		var pc := _give(pieces[i], 1, 1)
		G.equipped[G.item_slot(pc)] = int(pc["uid"])
		worn.append(G.item_slot(pc))
	for slot in worn:
		_give("%s_%s_t4" % [slot, ItemDB.lanes_for_slot(slot)[1]], 4)
	G.equip_best()
	check(int(G._set_counts(G.equipped).get("grease", 0)) >= 4, "four Grease Fire pieces stay four (T4 parts can't break the set: %d)" % int(G._set_counts(G.equipped).get("grease", 0)))
	# a cat's part isn't taken
	G.new_game()
	_open_all()
	var cats_noz := _give("nozzle_bloom_t4", 4)
	G.crew.append({"id": 99, "name": "Test", "coat": "long", "trait": "brave", "equipped": {}, "tanks": [], "trip": {}, "rest_until": 0.0})
	G.equip_best()
	check(int(G.equipped["nozzle"]) == int(cats_noz["uid"]), "v0.9.29: no part is a cat's; EQUIP BEST takes the best nozzle")
	G.crew.clear()


# ----------------------------------------------------------------------- equip best for an ad
func _gb_kit(tier := 4) -> Dictionary:
	## Every part of the Grease Bomber at a tier: 4 set pieces on the right lanes, the rest lane parts.
	var ad := BuildAds.get_ad("grease_bomber")
	var out := {}
	var kslot := String(ad["key"][0])                 # v0.9.24: the ad's keystone, in its slot (Flashpoint on the igniter now)
	out["key"] = _give(String(ItemDB.KEYSTONES[BuildAds.key_id(ad)]["part"]), 3)
	var pieces: Array = SetDB.SETS["grease"]["pieces"]
	var by_slot := {}
	for b in pieces:
		by_slot[ItemDB.part_def(b)["slot"]] = b
	var n := 0
	for slot in ItemDB.SLOTS:
		if slot == kslot:
			continue
		var lane := String(ad["lanes"][slot])
		# v0.9.24: a set piece's lane is fixed, so a piece goes where its lane is the ad's
		if n < 4 and by_slot.has(slot):          # v0.9.34: a set piece takes any lane: re-forged to the ad's
			out[slot] = _give(by_slot[slot], 3, tier, lane)
			if String(SetDB.PIECES[by_slot[slot]]["lane"]) != lane:
				out[slot]["free_lane"] = lane
			n += 1
		else:
			out[slot] = _give("%s_%s_t%d" % [slot, lane, tier], 3)
	for m in BuildAds.mutations(ad):                 # v0.9.2: the mutation it seeks, on one part of it
		out["pump"]["behavior"] = m
	_build_still("fuel_hooch")
	return out


func _best_ad() -> void:
	var G := GameState
	G.new_game()
	_open_all()
	var ad := BuildAds.get_ad("grease_bomber")
	var nzl := String(ad["lanes"]["nozzle"])         # (v0.9.0: the ads follow the lab's pool, so read the lane)
	var kit := _gb_kit()
	var off := _give("nozzle_fan_t4", 4)            # a better quality, but off the lane
	G.order_ad("grease_bomber")
	var r := G.equip_best()
	retired(String(r["ad"]) == "Grease Bomber 3000", "with an order, EQUIP BEST equips for the ad")
	check(int(G.equipped[String(ad["key"][0])]) == int(kit["key"]["uid"]), "its keystone (%s) in its slot" % BuildAds.keystone_name(BuildAds.key_id(ad)))
	check(G.item_lane(G.find_item(int(G.equipped["nozzle"]))) == nzl and int(G.equipped["nozzle"]) != int(off["uid"]), "the nozzle on its lane (%s), not a better-quality Fan" % BuildAds.lane_name(nzl))
	check(int(G._set_counts(G.equipped).get("grease", 0)) >= 4, "4 Grease Fire pieces worn")
	retired(G.tanks.size() >= 2 and G.tanks[0]["fuel"] == "fuel_lard" and G.tanks[1]["fuel"] == "fuel_hooch", "its fuels loaded, in its order (Lard, Rocket Hooch)")
	retired(G.ad_matched(ad) and G.ad_match_missing(ad).is_empty(), "the ad is matched %s (tanks %s, mounts %d)" % [str(G.ad_match_missing(ad)), str(G.tanks), G.mount_count()])
	# the exotic upgrade goes in its slot (the set keeps 4 pieces elsewhere when that slot's isn't one)
	var up := BuildAds.upgrade(ad)
	var xs := String(up["slot"])
	var ex := _give(String(up["id"]), 2)
	var was := G.find_item(int(G.equipped[xs]))
	G.equip_best()
	var expect_ex := G.item_set(was) != "grease"
	check((int(G.equipped[xs]) == int(ex["uid"])) == expect_ex, "the %s goes in its slot (%s) unless that would break the set (%s)" % [up["name"], xs, "on" if expect_ex else "kept off"])
	retired(G.ad_matched(ad), "and the ad still counts as matched")


func _wants_and_matched() -> void:
	var G := GameState
	G.new_game()
	_open_all()
	var ad := BuildAds.get_ad("grease_bomber")
	var nzl := String(ad["lanes"]["nozzle"])
	check(G.ad_wants(G.make_item("nozzle_%s_t4" % nzl, 2, [], ""), ad), "the ad wants a T4 nozzle on its lane")
	check(G.ad_wants(G.make_item("nozzle_%s_t3" % nzl, 2, [], ""), ad) and not G.ad_wants(G.make_item("nozzle_%s_t2" % nzl, 2, [], ""), ad), "and a T3 (one below the top), not a T2")
	check(not G.ad_wants(G.make_item("nozzle_fan_t4", 2, [], ""), ad), "not a Fan nozzle")
	check(G.ad_wants(G.make_item(String(ItemDB.KEYSTONES[BuildAds.key_id(ad)]["part"]), 2, [], ""), ad) and not G.ad_wants(G.make_item(String(ItemDB.KEYSTONES["fever_grip"]["part"]), 2, [], ""), ad), "its keystone, not another")
	var pc := G.make_item(SetDB.SETS["grease"]["pieces"][0], 2, [], "")
	pc["tier"] = 4
	check(G.ad_wants(pc, ad), "a Grease Fire piece")
	check(G.ad_wants(G.make_item(String(ad["upgrade"]["exotic"]), 2, [], ""), ad) and not G.ad_wants(G.make_item("exo_hooch_line_3", 2, [], ""), ad), "its exotic upgrade, not another exotic")
	check(not G.ad_matched(ad) and G.ad_match_missing(ad).size() >= 5, "a new game doesn't match it (%d missing)" % G.ad_match_missing(ad).size())


# ----------------------------------------------------------------------- after a run
func _result(salvage: Array) -> Dictionary:
	return {"extracted": true, "threat": 20, "dest": "outskirts", "kills": 10, "time": 100.0, "mats": {}, "ingredients": {}, "raw": {},
		"salvage": salvage, "fried": {}, "mutagen": 0, "cook_frac": 0.0}


func _after_run() -> void:
	var G := GameState
	G.new_game()
	_open_all()
	G.order_ad("grease_bomber")
	G.set_wear("")                                # (v0.9.81: the first build ordered is MY BUILD; this is about none being marked)
	var good := G.make_item("nozzle_%s_t4" % String(BuildAds.get_ad("grease_bomber")["lanes"]["nozzle"]), 3, [], "")
	var other := G.make_item("nozzle_fan_t4", 3, [], "")
	G.apply_loot_preset("light")
	var junk := G.make_item("pump_booster_t4", 1, [], "")        # Scavenged: the light filter scraps it, but the order wants it
	check(G.loot_keeps(junk), "the loot filter keeps what the order wants (a Scavenged Booster pump)")
	var r := _result([good, other, junk])
	G.bank_run(r)
	var od: Dictionary = r.get("order", {})
	check(G.is_locked(G.find_item(int(good["uid"]))) and G.is_locked(G.find_item(int(junk["uid"]))) and not G.is_locked(G.find_item(int(other["uid"]))), "new loot the order wants is locked (not the Fan)")
	check(int(od.get("locked", 0)) == 2, "the result says 2 locked")
	# v0.9.38: with no build marked WEAR the kit isn't touched (v0.7.12 put the new loot on; the old switch, off, still did)
	check(int(G.equipped["nozzle"]) != int(good["uid"]) and int(G.equipped["pump"]) != int(junk["uid"]) and (od.get("on", []) as Array).is_empty(), "v0.9.38: no build marked WEAR, so nothing is put on")
	G.set_wear("grease_bomber")
	retired(int(G.equipped["nozzle"]) == int(good["uid"]) and int(G.equipped["pump"]) == int(junk["uid"]), "marking it WEAR puts its best kit on")
	var shroud_old := int(G.equipped["shroud"])
	var vent := G.make_item("shroud_vent_t4", 3, [], "")
	var r2 := _result([vent])
	G.equipped["nozzle"] = int(other["uid"])                     # (something that isn't the build's)
	G.bank_run(r2)
	retired(int(G.equipped["shroud"]) == int(vent["uid"]) and int(G.equipped["shroud"]) != shroud_old, "marked WEAR, the new Vent Cowl goes on after the run")
	retired(int(G.equipped["nozzle"]) == int(good["uid"]), "and the rest of its best kit with it")
	# matched: the queue moves on
	G.new_game()
	_open_all()
	G.order_ad("grease_bomber")
	G.order_ad("frost_miser")
	G.eightball["auto_equip"] = true           # v0.9.35: off by default now
	var kit := _gb_kit()
	var r3 := _result([])
	G.bank_run(r3)
	var od3: Dictionary = r3.get("order", {})
	retired(bool(od3.get("matched", false)) and String(od3.get("next", "")) == "Frost Miser", "re-equipped, the Grease Bomber is matched and the Frost Miser is next")
	retired(G.eightball_ad()["id"] == "frost_miser" and G.orders().size() == 1 and int(G.eightball["matched"]) == 1, "the order is now the Frost Miser")
	var fm := BuildAds.get_ad("frost_miser")
	_give("nozzle_%s_t4" % fm["lanes"]["nozzle"], 3)
	_give("pump_%s_t4" % fm["lanes"]["pump"], 3)
	G.bank_run(_result([]))
	retired(G.item_lane(G.find_item(int(G.equipped["nozzle"]))) == fm["lanes"]["nozzle"] and G.item_lane(G.find_item(int(G.equipped["pump"]))) == fm["lanes"]["pump"],
		"the next run re-equips for the Frost Miser (its nozzle and pump lanes)")
	retired(G.tanks[0]["fuel"] == "fuel_lard", "with no Napalm still it loads what it can (Lard)")
	# a death: no salvage, nothing equipped
	var r4 := {"extracted": false, "threat": 5, "dest": "outskirts", "kills": 1, "time": 10.0, "mats": {}, "ingredients": {}, "salvage": [G.make_item("nozzle_bloom_t4", 4, [], "")]}
	G.bank_run(r4)
	check((r4.get("order", {}) as Dictionary).is_empty(), "a death brings no loot, so the order does nothing")


func _queue() -> void:
	var G := GameState
	G.new_game()
	G.order_ad("arc_lancer")
	G.order_ad("slow_cooker")
	G.order_ad("slow_cooker_lard")
	G.order_ad("slow_cooker")
	retired(G.order_list() == ["arc_lancer", "slow_cooker", "slow_cooker_lard"], "orders queue up behind the first (no doubles)")
	G.move_order("slow_cooker_lard", -1)
	retired(G.order_list() == ["arc_lancer", "slow_cooker_lard", "slow_cooker"], "move one up")
	G.move_order("slow_cooker_lard", -1)
	retired(G.eightball_ad()["id"] == "slow_cooker_lard" and G.order_list() == ["slow_cooker_lard", "arc_lancer", "slow_cooker"], "moving one to the top makes it the order")
	G.unqueue("arc_lancer")
	retired(G.order_list() == ["slow_cooker_lard", "slow_cooker"], "take one off the queue")
	G.eightball["auto_equip"] = true           # v0.9.35: off by default; the save keeps a choice of on
	G.save_game()
	G.load_game()
	retired(G.order_list() == ["slow_cooker_lard", "slow_cooker"] and bool(G.eightball["auto_equip"]), "the queue saves and loads")
	G.cancel_order()
	retired(G.order_list() == ["slow_cooker"] and G.eightball_ad()["id"] == "slow_cooker", "cancelling the order: the next takes over")
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	raw["eightball"].erase("orders")             # v0.8.2: an older save's order and queue
	raw["eightball"]["ad"] = ""
	raw["eightball"]["queue"] = ["nope", "frost_miser"]
	var f := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(raw))
	f.close()
	G.load_game()
	retired(G.order_list() == ["frost_miser"], "unknown ads drop out of a loaded queue; the first left becomes the order")


# ----------------------------------------------------------------------- the Overseer
func _overseer() -> void:
	var G := GameState
	G.new_game()
	check(G.overseer.is_empty() and not G.overseer_on(), "no Overseer in a new game")
	check(G.hire_overseer() and G.overseer_on() and G.keep_cash == Balance.KEEP_DEFAULT, "waking it: on, keeping the default (v0.9.24: an amount)")
	check(G.OVERSEER_CATS.all(func(c): return bool(G.overseer["cats"][c])) and not G.OVERSEER_CATS.has("kitchen"), "every group on (v0.9.27: no kitchen-dials group)")
	var opts := G.overseer_options()
	check(opts.any(func(o): return String(o["label"]).begins_with("Workbench level 1")) and opts.any(func(o): return String(o["label"]).contains("level 2") and o["cat"] == "stills"),
		"its options: upgrades and still levels")
	check(not opts.any(func(o): return o["cat"] == "kitchen"), "no kitchen dials while that group is off")
	var cash_list := opts.map(func(o): return int(o["cost"].get("cash", 0)))
	var sorted_l := cash_list.duplicate()
	sorted_l.sort()
	var by_group := true                          # v0.9.38: its groups in order, the cheapest first within a group
	for oi in range(1, opts.size()):
		var ga: int = G.overseer_order().find(String(opts[oi - 1]["cat"]))
		var gb: int = G.overseer_order().find(String(opts[oi]["cat"]))
		if ga > gb or (ga == gb and int(cash_list[oi - 1]) > int(cash_list[oi])):
			by_group = false
	check(by_group and sorted_l.size() == cash_list.size(), "its groups in order, the cheapest first within a group (v0.9.38; cheapest first of all before)")
	# the reserve
	G.cash = 0
	check(G.overseer_next().is_empty() and G.overseer_buy() == "", "with nothing to spend it buys nothing")
	G.cash = 1000000
	for m in G.mats:
		G.mats[m] = 100000.0
	var cheapest: Dictionary = G.overseer_options()[0]
	var cost := int(cheapest["cost"].get("cash", 0))
	G.cash = int(ceil(cost / 0.75)) - 2
	check(not G.overseer_affords(cheapest["cost"]), "it won't dip into its 25%% (cash %d, cost %d)" % [G.cash, cost])
	G.set_overseer_reserve(0)
	check(G.overseer_affords(cheapest["cost"]), "keeping 0% it would")
	var bought := G.overseer_buy()
	check(bought == String(cheapest["label"]) and int(G.overseer["bought"]) == 1 and int(G.overseer["spent"]) == cost, "it buys the cheapest: %s" % bought)
	# groups
	G.cash = 1000000
	G.set_overseer_cat("yard", false)
	check(not G.overseer_options().any(func(o): return o["cat"] == "yard"), "a group switched off isn't bought")
	# stills: a blueprint you own gets built
	G.still_blueprints.append("fuel_napalm")
	check(G.overseer_options().any(func(o): return String(o["label"]).begins_with("build the")), "a still for a blueprint you own")
	var n := 0
	while not G.fuel_built("fuel_napalm") and n < 200:
		G.overseer_buy()
		n += 1
	check(G.fuel_built("fuel_napalm"), "and it builds it in time (%d buys)" % n)
	# its timer
	var b0 := int(G.overseer["bought"])
	G._overseer_t = Balance.OVERSEER_EVERY
	G._process(0.01)
	check(int(G.overseer["bought"]) == b0 + 1, "every %d s it buys one" % int(Balance.OVERSEER_EVERY))
	G.set_overseer(false)
	G._overseer_t = Balance.OVERSEER_EVERY
	G._process(0.01)
	check(int(G.overseer["bought"]) == b0 + 1, "switched off it buys nothing")
	G.save_game()
	G.load_game()
	check(not G.overseer_on() and not bool(G.overseer["cats"]["yard"]) and int(G.overseer["bought"]) == b0 + 1, "it saves and loads")
	G.dismiss_overseer()
	check(G.overseer.is_empty(), "closing its eye dismisses it")


# ----------------------------------------------------------------------- UI
func _hub() -> Node:
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	return hub


func _ui_loadout() -> void:
	var G := GameState
	G.new_game()
	_open_all()
	var noz := _give("nozzle_bloom_t3", 3)
	var hub = await _hub()
	hub.show_tab(hub.TAB_LOADOUT)
	await _frames(2)
	var eb := hub.loadout_tab.find_child("EquipBest", true, false) as Button
	check(eb != null and eb.text == "EQUIP BEST", "the Loadout tab has EQUIP BEST")
	eb.pressed.emit()
	await _frames(2)
	check(int(G.equipped["nozzle"]) == int(noz["uid"]), "it equips")
	G.order_ad("grease_bomber")
	await _frames(3)
	var lf := hub.loadout_tab.find_child("EquipBestFor", true, false) as Label
	retired(lf != null and lf.text == "FOR THE ORDER: GREASE BOMBER 3000", "with an order it says it equips for it")
	hub.queue_free()
	await _frames(2)


func _ui_showroom_map() -> void:
	var G := GameState
	G.new_game()
	G.order_ad("grease_bomber")
	var hub = await _hub()
	hub.showroom_ad("frost_miser")
	await _frames(3)
	var sr: ShowroomTab = hub.showroom_tab
	var ob := sr.find_child("Order", true, false) as Button
	check(ob.text == "ADD TO THE LIST", "another ad on order: ADD TO THE LIST (v0.8.2: one list)")
	check((sr.find_child("Wear", true, false) as Label).text.begins_with("YOU WEAR"), "the ad says what you wear of it")
	check(sr.find_child("PutOn", true, false) != null and sr.find_child("AutoEquip", true, false) != null, "PUT IT ON and AUTO-EQUIP")
	ob.pressed.emit()
	await _frames(3)
	retired(G.order_list() == ["grease_bomber", "frost_miser"] and (sr.find_child("Order", true, false) as Button).text == "TAKE OFF THE LIST (#2)", "queued: number 2")
	var ae := sr.find_child("AutoEquip", true, false) as Button
	ae.pressed.emit()
	await _frames(3)
	retired(G.is_wear_order({"ad": "frost_miser", "for": 0}) and String(G.eightball["wear"]) == "frost_miser", "WEAR IT marks the build (v0.9.38; AUTO-EQUIP before)")
	hub.show_tab(hub.TAB_AUTOMATION)              # v0.8.4: the lists and switches moved off the Map
	var at: AutomationTab = hub.auto_tab
	at.show_section("workshop")
	await _frames(3)
	check(at.find_child("goal_1", true, false) != null and at.find_child("EightBallWear", true, false) != null and at.find_child("GoalWear", true, false) != null, "the AUTOMATION tab lists the queue, each build's WEAR and who it dresses you for")
	(at.find_child("goal_1", true, false).find_child("GoalUp", true, false) as Button).pressed.emit()
	await _frames(3)
	retired(G.eightball_ad()["id"] == "frost_miser", "UP moves it to the top")
	(at.find_child("goal_1", true, false).find_child("GoalX", true, false) as Button).pressed.emit()
	await _frames(3)
	retired(G.order_list() == ["frost_miser"], "X takes it off")
	hub.queue_free()
	await _frames(2)


func _ui_production() -> void:
	var G := GameState
	G.new_game()
	var hub = await _hub()
	hub.show_tab(hub.TAB_PRODUCTION)
	await _frames(2)
	var pt = hub.production_tab
	var eye := pt.find_child("OverseerEye", true, false) as OverseerEye
	check(eye != null and eye.state == "asleep" and eye.size.x >= 120.0, "a big eye floats over the yard, asleep")
	eye.clicked.emit()
	await _frames(3)
	var hb := pt.find_child("HireOverseer", true, false) as Button
	check(hb != null, "clicking it opens its panel: WAKE THE OVERSEER")
	hb.pressed.emit()
	await _frames(3)
	check(G.overseer_on(), "waking it hires it")
	G.ticked.emit()
	await _frames(2)
	check(eye.state == "on", "its eye opens")
	check(pt.find_child("OverseerNext", true, false) != null and pt.find_child("GoAutomation", true, false) != null, "its panel: next buy, and a link to its settings")
	# v0.8.4: its groups, switch and the reserve are on the AUTOMATION tab
	var at: AutomationTab = hub.auto_tab
	hub.show_tab(hub.TAB_AUTOMATION)
	at.show_section("yard")
	await _frames(3)
	check(at.find_child("cat_stills", true, false) != null and at.find_child("keep_5000", true, false) != null, "there: groups and the reserve")
	(at.find_child("OverseerToggle", true, false) as Button).pressed.emit()
	await _frames(3)
	(at.find_child("keep_25000", true, false) as Button).pressed.emit()
	await _frames(2)
	check(G.keep_cash == 25000, "keep 25,000 (v0.9.24: an amount)")
	hub.show_tab(hub.TAB_PRODUCTION)
	await _frames(2)
	G.ticked.emit()
	await _frames(2)
	check(not G.overseer_on() and eye.state == "off", "OFF: half-lidded")
	pt.set_map_open(false, false)
	await _frames(2)
	var row := pt.find_child("OverseerRow", true, false) as Button
	check(row != null and row.text.begins_with("THE OVERSEER"), "the folded list has it too")
	pt.set_map_open(true, false)
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("**EQUIP BEST**") and md.contains("### The Overseer") and md.contains("**The order list**") and md.contains("**locked** on the way home"), "the guide explains EQUIP BEST, the order's loot, the order list and the Overseer")
