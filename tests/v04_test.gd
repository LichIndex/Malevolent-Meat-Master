extends Node
## v0.4 test: archetype lanes, keystones, the reroll ladder,
## re-forging, loadouts and build codes, Infested salvage, targeted loot, the
## weekly Gauntlet, save/load, then a sweep of short headless runs (one per
## lane, keystone, new fuel, new set, plus Infested and Gauntlet runs) so
## every new combat rule actually executes. Never touches the real save.
##   godot --headless --path . --fixed-fps 60 res://tests/v04_test.tscn [-- quick] [-- secs=40]

var fails := 0
var passes := 0
var G = null

# sim sweep
var jobs: Array = []
var job_i := -1
var job: Dictionary = {}
var run: RunController
var bot: LabBot
var secs := 40.0
var results: Array = []
var _wall := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
	else:
		fails += 1
	print(("PASS " if cond else "FAIL ") + msg)


func _ready() -> void:
	G = GameState
	G.save_path = "user://test_v04_save.json"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("secs="):
			secs = float(a.substr(5))
	G.new_game()
	G.rng.seed = 4242
	_content()
	_lanes()
	_keystones()
	_ladder()
	_reforge()
	_loadouts()
	_endgame()
	_save_roundtrip()
	if "quick" in OS.get_cmdline_user_args():
		_finish()
		return
	_make_jobs()
	RunController.sim = true
	_next_job()


# ======================================================================= helpers
func _fresh() -> void:
	G._reset_state()
	G.stash = []
	G.equipped = {}
	G.cash = 10000000
	G.mats = {"scrap": 100000.0, "bits": 100000.0, "chem": 100000.0}
	for fk in WorldDB.FACTIONS:               # (v0.9.26: favor is the set currency; Chemicals the behavior one)
		G.favor[fk] = 100000.0
	for slot in ItemDB.SLOTS:
		var it: Dictionary = G.make_item(ItemDB.lane_part(ItemDB.lanes_for_slot(slot)[0], 3), 2, [])
		G.stash.append(it)
		G.equipped[slot] = it["uid"]
	G._fix_tanks()


func _give(base: String, quality := 2, affixes := [], behavior := "") -> Dictionary:
	var it: Dictionary = G.make_item(base, quality, affixes, behavior)
	G.stash.append(it)
	return it


func _wear(base: String, quality := 2) -> Dictionary:
	var it := _give(base, quality)
	G.equip(it["uid"])
	return it


func _build_fuel(fid: String, plot := 1) -> void:
	var p: Dictionary = G.plots[plot]
	p["open"] = true
	p["fuel"] = fid
	p["level"] = 4
	if not G.still_blueprints.has(fid):
		G.still_blueprints.append(fid)


# ======================================================================= content
func _content() -> void:
	check(ItemDB.ARCHETYPES.size() == 21, "21 archetype lanes loaded (%d; v0.9.7 cut the tank mods' 3)" % ItemDB.ARCHETYPES.size())
	var missing := []
	for lane in ItemDB.ARCHETYPES:
		for t in range(1, 5):
			if not ItemDB.PARTS.has(ItemDB.lane_part(lane, t)):
				missing.append(ItemDB.lane_part(lane, t))
	check(missing.is_empty(), "every lane has T1-T4 parts %s" % str(missing))
	for slot in ItemDB.SLOTS:
		check(ItemDB.lanes_for_slot(slot).size() == 3, "%s has 3 lanes" % slot)
	check(ItemDB.KEYSTONES.size() == 7, "7 keystones (v0.9.7: the Shoggoth Bladder went with the tank mods)")
	for k in ItemDB.KEYSTONES:
		check(ItemDB.PARTS.has("key_" + k), "keystone part key_%s" % k)
	check(FuelDB.FUELS.has("fuel_rad") and FuelDB.FUELS.has("fuel_fryer") and FuelDB.FUELS.size() == 7, "7 fuels incl. Rad Syrup and Fryer Oil")
	check(FuelDB.ORDER.size() == 7 and FuelDB.ORDER[0] == "fuel_lard", "fuel order starts with lard")
	check(EndgameDB.MUTATORS.size() == 5, "5 mutators")
	check(SetDB.SETS.size() == 18, "18 sets (v0.9.39: eight outside the styles; 10 from v0.9.24)")
	var builds := {}
	for sid in SetDB.SETS:
		var b := String(SetDB.SETS[sid].get("build", ""))
		builds[b] = int(builds.get(b, 0)) + 1
	check(int(builds.get("", 0)) == 8, "v0.9.39: eight sets belong to no build")
	builds.erase("")
	check(builds.size() == 5 and builds.values().all(func(n): return n == 2), "2 sets per build (v0.9.24): %s" % str(builds))
	var manifest: Dictionary = load("res://data/art_manifest.gd").SPRITES
	for art in ["tank_rad", "tank_fryer", "still_rad", "still_fryer", "icon_mutagen"]:
		check(manifest.has(art) and ResourceLoader.exists(String(manifest[art]["path"])), "art %s exists" % art)
	# retired v0.3 parts become v0.4 parts, keeping quality and affixes
	var old := {"uid": 5, "base": "line_artery", "quality": 3, "affixes": [{"id": "sticky", "value": 0.2}], "behavior": ""}
	var it: Dictionary = G._sanitize_item(old)
	check(it["base"] == "line_gusher_t3" and int(it["quality"]) == 3 and it["affixes"].size() == 1, "retired line_artery -> line_gusher_t3 (%s)" % it.get("base", ""))
	var old2: Dictionary = G._sanitize_item({"uid": 6, "base": "tankmod_tanker", "quality": 1, "affixes": [], "behavior": ""})
	check(old2.is_empty() and G.retired_tank_mod_tier("tankmod_tanker") == 4, "v0.9.7: an old tank mod loads as nothing (it's scrapped as a T4)")
	check(G.make_item("chassis_twin", 1, [])["base"] == "chassis_carousel_t2", "make_item migrates old ids")


# ======================================================================= lanes
func _lanes() -> void:
	_fresh()
	var flows := {}
	var pots := {}
	for lane in ItemDB.lanes_for_slot("line"):
		_wear(ItemDB.lane_part(lane, 3))
		var lo: Dictionary = G.compute_loadout()
		flows[lane] = float(lo["flow"])
		pots[lane] = float(lo["tanks"][0]["dmg"])
	check(flows["gusher"] > flows["spool"] and flows["spool"] > flows["capillary"], "line: Gusher flow > Spool-Up > Capillary %s" % str(flows))
	check(pots["capillary"] > pots["gusher"], "line: Capillary hits harder than Gusher")
	_fresh()
	var noz := {}
	for lane in ItemDB.lanes_for_slot("nozzle"):
		_wear(ItemDB.lane_part(lane, 3))
		var lo: Dictionary = G.compute_loadout()
		noz[lane] = [float(lo["cone"]), float(lo["range"]), float(lo["near_pct"])]
	check(noz["lance"][1] > noz["fan"][1] and noz["fan"][0] > noz["lance"][0], "nozzle: Lance reaches farther, Fan is wider %s" % str(noz))
	check(noz["bloom"][0] > noz["fan"][0] and noz["bloom"][2] > 0.0, "nozzle: Bloom widest with a close-range bonus")
	_fresh()
	var mounts := {}
	for lane in ItemDB.lanes_for_slot("chassis"):
		_wear(ItemDB.lane_part(lane, 4))
		mounts[lane] = G.mount_count()
	check(mounts["rack"] > mounts["carousel"] and mounts["saddle"] == 1, "chassis: Rack +1 mount, Saddle 1 %s" % str(mounts))
	_fresh()
	var sh := {}
	for lane in ItemDB.lanes_for_slot("shroud"):
		_wear(ItemDB.lane_part(lane, 3))
		var lo: Dictionary = G.compute_loadout()
		sh[lane] = [float(lo["heat_cap"]), float(lo["cool"])]
	check(sh["heatsink"][1] > sh["insulated"][1] and sh["insulated"][0] > sh["heatsink"][0], "shroud: Heatsink cools faster, Insulated holds more %s" % str(sh))
	# the half-step scales benefits only (decision 3; v0.9.24: it was quality)
	var cap_arch: Dictionary = ItemDB.ARCHETYPES["capillary"]
	var lo_q := _give("line_capillary_t3", 1)
	var hi_q := _give("line_capillary_t3", 4)
	hi_q["plus"] = true
	var ok_scale := true
	for l in cap_arch["lines"]:
		var a: float = G.lane_amount(l, lo_q)
		var b: float = G.lane_amount(l, hi_q)
		if bool(l["benefit"]) and not (absf(b) > absf(a)):
			ok_scale = false
		if not bool(l["benefit"]) and not is_equal_approx(a, b):
			ok_scale = false
	check(ok_scale, "the half-step scales benefit lines, drawback lines stay fixed")
	var t1: float = G.item_primary(_give("line_gusher_t1", 1))
	var t4: float = G.item_primary(_give("line_gusher_t4", 1))
	check(t4 > t1 * 2.5, "T4 Gusher flow well above T1 (%.1f vs %.1f)" % [t4, t1])
	check(G.item_lane_lines(_give("pump_siphon_t2")).size() >= 3, "lane card lines for a lane part")
	check(G.item_primary_text(_give("nozzle_lance_t3", 2)).begins_with("Cone"), "primary text for a lane nozzle")


func _keystones() -> void:
	for k in ItemDB.KEYSTONES:
		_fresh()
		var it := _give("key_" + k, 3)
		G.equip(it["uid"])
		var lo: Dictionary = G.compute_loadout()
		var beh: Dictionary = lo["tanks"][0]["behaviors"]
		check(k == "reaction_chamber" or (not ItemDB.KEYSTONES[k]["mechanics"].is_empty() and beh.has(ItemDB.KEYSTONES[k]["mechanics"].keys()[0])), "keystone %s puts its rule on the gun (the Reaction Chamber's is a stat line)" % k)
		check(G.item_lane_lines(it)[0].contains("KEYSTONE"), "keystone %s card" % k)
	_fresh()
	_wear("key_feeding_frenzy", 2)
	check(float(G.compute_loadout()["behaviors"].get("streak_per", 0.0)) > 0.0, "v0.9.34: Feeding Frenzy (in Backdraft Ring's slot) puts a kill streak on the gun")
	check(G.keystone_chance(10) == 0.0 and G.keystone_chance(16) > 0.0 and G.keystone_chance(26) > G.keystone_chance(16), "keystone chance: none below 15, more when Infested")
	var kd: Dictionary = G.random_keystone(26)
	check(not kd.is_empty() and ItemDB.part_def(kd["base"]).has("keystone"), "random keystone rolls a keystone part")
	check(not G.can_reforge(kd, ItemDB.lanes_for_slot(G.item_slot(kd))[0]), "keystones can't be re-forged")


# ======================================================================= reroll ladder
func _ladder() -> void:
	_fresh()
	var it := _give("filter_distiller_t3", 4, [{"id": "sticky", "value": 0.1}, {"id": "hotter", "value": 0.1}, {"id": "kindling", "value": 0.1}])
	# use real affix ids for the part
	var ids := ItemDB.AFFIXES.keys()
	it["affixes"] = [{"id": ids[0], "value": float(ItemDB.AFFIXES[ids[0]]["min"])}, {"id": ids[1], "value": float(ItemDB.AFFIXES[ids[1]]["min"])}, {"id": ids[2], "value": float(ItemDB.AFFIXES[ids[2]]["min"])}]
	var c0: Dictionary = G.reroll_affix_cost(it, 0)
	check(c0.keys() == ["cash"], "first affix: Sprinkles only %s" % str(c0))
	check(G.reroll_affix(it["uid"], 0), "reroll affix 0")
	var c1: Dictionary = G.reroll_affix_cost(it, 1)
	check(c1.has("cash") and c1.size() == 2 and not c1.has("shards"), "second affix adds materials %s" % str(c1))
	check(G.reroll_affix(it["uid"], 1), "reroll affix 1")
	var c2: Dictionary = G.reroll_affix_cost(it, 2)
	check(c2.has("favor") and not c2.has("shards"), "third affix adds favor (v0.9.26; Shards before) %s" % str(c2))
	var again: Dictionary = G.reroll_affix_cost(it, 0)
	check(int(again["cash"]) == int(ceil(float(c0["cash"]) * 1.3)), "rerolling the same affix again costs 30%% more (%d -> %d)" % [c0["cash"], again["cash"]])
	for i in 8:
		G.reroll_affix(it["uid"], 0)
	check(int(G.reroll_affix_cost(it, 0)["cash"]) == int(c0["cash"]) * 2, "rising cost capped at 200%% of the first")
	check(G.affix_rung(it, 0) == 0 and G.affix_rung(it, 2) == 2, "rungs follow the order affixes were first touched")
	# optimize climbs to the top of the range and stops
	it["affixes"][2]["value"] = ItemDB.affix_worst(it["affixes"][2]["id"]) * float(ItemDB.QUALITIES[4]["power"])
	var n := 0
	var opt_ok := true
	while G.can_optimize(it, 2) and n < 20:
		if not G.optimize(it["uid"], 2):
			opt_ok = false
			break
		n += 1
	check(opt_ok and n > 0, "optimize steps succeed")
	check(not G.can_optimize(it, 2) and is_equal_approx(float(it["affixes"][2]["value"]), G.affix_cap(it, 2)) and n <= 11, "optimize reaches the top in ~10 steps (%d)" % n)
	# mutate
	var m0: float = G.mats["chem"]
	var plain := _give("pump_booster_t3", 2)
	check(G.can_mutate(plain), "a Tuned part can take a behavior (v0.9.24: any part can)")
	check(G.mutate(it["uid"]) and it["behavior"] != "" and float(G.mats["chem"]) < m0, "mutate rolls a behavior and spends Chemicals (v0.9.26)")
	check(int(G.mutate_cost(_give("pump_booster_t4", 4))["chem"]) >= 4 * Balance.MUTAGEN_CHEM and int(G.mutate_cost(_give("pump_booster_t1", 4))["chem"]) >= 1 * Balance.MUTAGEN_CHEM and int(G.mutate_cost(_give("pump_booster_t4", 4))["chem"]) > int(G.mutate_cost(_give("pump_booster_t1", 4))["chem"]), "the Chemicals cost climbs with the tier (%d at T1, %d at T4)" % [int(G.mutate_cost(_give("pump_booster_t1", 4))["chem"]), int(G.mutate_cost(_give("pump_booster_t4", 4))["chem"])])


func _reforge() -> void:
	_fresh()
	G.lane_blueprints = G._starter_lanes()
	var it := _give("nozzle_lance_t3", 3, [{"id": ItemDB.AFFIXES.keys()[0], "value": 0.1}], "")
	check(not G.can_reforge(it, "fan"), "re-forge needs the lane blueprint")
	G.lane_blueprints.append("fan")
	var mats_before: float = float(G.mats["bits"])
	check(G.reforge(it["uid"], "fan") and it["base"] == "nozzle_fan_t3" and int(it["quality"]) == 3 and it["affixes"].size() == 1, "re-forge Lance -> Fan keeps tier, quality, affixes")
	check(float(G.mats["bits"]) < mats_before, "re-forge costs materials")
	# scrapping teaches the lane (v0.9.7: the Library is gone)
	var aid: String = ItemDB.AFFIXES.keys()[1]
	var ad: Dictionary = ItemDB.AFFIXES[aid]
	var big := _give("nozzle_bloom_t2", 4, [{"id": aid, "value": ItemDB.affix_best(aid) * 1.6}])
	check(not G.lane_blueprints.has("bloom"), "bloom unknown before scrapping")
	var mg: float = G.mats["chem"]
	G.scrap(big["uid"])
	check(G.lane_blueprints.has("bloom"), "scrapping a Bloom part teaches the Bloom lane")
	check(float(G.mats["chem"]) >= mg + 5.0 * Balance.MUTAGEN_CHEM - 0.001 or float(G.mats["chem"]) >= float(G.mat_cap()), "scrapping a Malevolent part gives %d Chemicals (v0.9.26; 5 Mutagen before)" % (5 * Balance.MUTAGEN_CHEM))
	check(not ("library" in G) and not G.has_method("recalibrate"), "no Library, no recalibrating")
	check(G.craft_lane("bloom", 1).size() > 0, "craft a learned lane")
	check(G.craft_lane("vent", 1).is_empty(), "can't craft an unknown lane")


# ======================================================================= loadouts and codes
func _loadouts() -> void:
	_fresh()
	var spare := _give("igniter_flash_t3", 3)
	var i0: int = G.save_loadout("Lancer A", "thermite + ion")
	check(i0 == 0 and G.loadouts[0]["name"] == "Lancer A", "save a named loadout")
	var line_uid := int(G.equipped["line"])
	G.equip(spare["uid"])
	var i1: int = G.save_loadout("")
	check(G.loadouts[i1]["name"] == "Loadout 2", "unnamed loadouts get a number")
	check(G.in_loadout(spare["uid"]), "parts in a loadout are tracked")
	var other := _wear("line_capillary_t2", 2)
	check(G.scrap(line_uid) == 0 and not G.find_item(line_uid).is_empty(), "a part in a saved loadout can't be scrapped")
	var missing: Array = G.apply_loadout(0)
	check(missing.is_empty() and int(G.equipped["line"]) == line_uid, "apply loadout restores its parts")
	check(G.scrap(other["uid"]) > 0, "a part in no loadout can be scrapped")
	G.rename_loadout(1, "Furnace")
	check(G.loadouts[1]["name"] == "Furnace", "rename")
	var d: int = G.duplicate_loadout(0)
	check(G.loadouts.size() == 3 and d == 1 and String(G.loadouts[1]["name"]).ends_with("(copy)"), "duplicate goes right after")
	check(G.move_loadout(2, -1) == 1 and G.loadouts[1]["name"] == "Furnace", "move up")
	G.delete_loadout(2)
	check(G.loadouts.size() == 2, "delete")
	for k in 40:
		G.save_loadout("Bulk %d" % k)
	check(G.loadouts.size() == 42, "no cap on loadouts")
	check(G.loadout_tag(G.loadouts[0]) != "", "loadout tag: %s" % G.loadout_tag(G.loadouts[0]))
	# build codes
	var code: String = G.build_code(G.loadouts[0])
	check(code.begins_with("MMM4:") and not G.parse_code(code).is_empty(), "build code round trip")
	var rows: Array = G.wishlist(code)
	check(rows.size() == 7 and rows.all(func(r): return not r["have"].is_empty()), "wishlist finds every part we own")
	var j: int = G.import_code(code, "Imported")
	check(j >= 0 and G.loadouts[j]["parts"].size() == 7, "import a code as a loadout")
	check(G.wishlist("garbage").is_empty() and G.import_code("MMM4:xx") == -1, "bad codes are rejected")
	# a missing part shows up
	var lid := int(G.loadouts[0]["parts"]["igniter"])
	G.loadouts[0]["parts"]["igniter"] = 999999
	check(G.loadout_missing(0) == ["igniter"], "a scrapped part shows as missing")
	G.loadouts[0]["parts"]["igniter"] = lid


# ======================================================================= endgame
func _endgame() -> void:
	_fresh()
	check(G.salvage_tiers(26) == Vector2i(4, 4), "Infested salvage is T4 only")
	check(is_equal_approx(G.gear_taper(6.0), 1.0) and G.gear_taper(16.0) < 0.3 and G.gear_taper(28.0) < 0.1, "gear drops taper off from threat 6 (v0.6; x%.3f at 28)" % G.gear_taper(28.0))
	var tiers_ok := true
	for k in 30:
		var s: Dictionary = G.random_salvage(27.0)
		if G.item_tier(s) != 4 and G.item_tier(s) != 5:
			tiers_ok = false
	check(tiers_ok, "Infested drops are all T4 (v0.9.34: or T5, a tenth of them)")
	var dest := "outskirts"
	var feat: String = G.featured_slot(dest)
	var hits := 0
	for k in 600:
		if G.item_slot(G.random_salvage(10.0, 0.0, dest)) == feat:
			hits += 1
	check(hits > 600 * 0.25, "featured slot drops far more often (%d/600 %s)" % [hits, feat])
	var pick := "pump" if feat != "pump" else "line"
	var pfac := Market.faction_of_dest("junk_bazaar")
	G.favor[pfac] = 500.0
	check(G.pick_target("junk_bazaar", pick) and G.featured_slot("junk_bazaar") == pick and is_equal_approx(float(G.favor[pfac]), 500.0 - EndgameDB.TARGET_PICK_SHARDS), "paid targeted-loot pick (favor with the place's faction; v0.9.26)")
	# set pieces roll a lane and tier
	var sp: Dictionary = G.random_set_piece("rust_flats", 12.0)
	if not sp.is_empty():
		check(ItemDB.ARCHETYPES.has(G.item_lane(sp)) and G.item_tier(sp) >= 1, "set pieces have a lane of their slot (v0.9.24: fixed per piece) and roll a tier")
	# Gauntlet
	var g1: Dictionary = G.gauntlet_week()
	var g2: Dictionary = G.gauntlet_week()
	check(g1 == g2 and g1["mutators"].size() == 3, "this week's Gauntlet is fixed: %s" % str(g1))
	var uniq := {}
	for m in g1["mutators"]:
		uniq[m] = true
	check(uniq.size() == 3, "three different mutators")
	G.stats["best_threat"] = 10
	G.arm_gauntlet(true)
	check(not G.gauntlet_armed, "can't arm the Gauntlet below threat 20")
	G.stats["best_threat"] = 22
	G.arm_gauntlet(true)
	check(G.gauntlet_armed and G.destination == g1["dest"], "arming sets this week's destination")
	G.board = []
	G._submit_gauntlet({"threat": 31, "time": 900.0, "fuel_units": {"fuel_lard": 10, "fuel_ion": 50}})
	G._submit_gauntlet({"threat": 31, "time": 950.0, "fuel_units": {"fuel_lard": 90}})
	G._submit_gauntlet({"threat": 28, "time": 2000.0, "fuel_units": {"fuel_lard": 90}})
	var rows: Array = G.board_rows(G.week_index())
	check(rows.size() == 3 and float(rows[0]["time"]) == 950.0 and int(rows[2]["threat"]) == 28, "board: deepest threat first, ties by time")
	check(G.board_rows(G.week_index(), "fuel_ion").size() == 1, "per-fuel board")
	G.arm_gauntlet(false)


func _save_roundtrip() -> void:
	_fresh()
	G.lane_blueprints = ["gusher", "fan"]
	G.mats["chem"] = 170.0
	G.save_loadout("Keep me", "note")
	G.board = [{"week": 1, "threat": 30, "time": 1.0, "fuel": "fuel_lard", "code": "", "date": "x"}]
	G.target_pick = {"outskirts": {"slot": "pump", "day": G.day_index()}}
	G.save_game()
	G._reset_state()
	check(G.loadouts.is_empty(), "a reset clears loadouts")
	check(G.load_game(), "load the saved game")
	check(G.loadouts.size() == 1 and G.loadouts[0]["name"] == "Keep me", "loadouts survive save/load")
	check(is_equal_approx(float(G.mats["chem"]), 170.0) and G.mutagen == 0 and G.lane_blueprints.has("fan"), "Chemicals and blueprints survive save/load")
	check(G.board.size() == 1 and G.featured_slot("outskirts") == "pump", "board and target pick survive save/load")
	# a v0.3 save (version 2, retired part ids) imports into v0.4
	var f := FileAccess.open(G.save_path, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	d["version"] = 2
	for k in ["mutagen", "lane_blueprints", "library", "loadouts", "target_pick", "board"]:
		d.erase(k)
	d["stash"] = [{"uid": 1, "base": "line_artery", "quality": 3, "affixes": [], "behavior": ""},
		{"uid": 2, "base": "nozzle_shower", "quality": 2, "affixes": [], "behavior": ""},
		{"uid": 3, "base": "tankmod_barrel", "quality": 1, "affixes": [], "behavior": ""}]
	d["equipped"] = {"line": 1, "nozzle": 2}
	d["tanks"] = [{"fuel": "fuel_lard", "mod": 3}]
	d["next_uid"] = 4
	var path: String = G.v03_save_path()
	var made_dir := not DirAccess.dir_exists_absolute(path.get_base_dir())
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var had := FileAccess.file_exists(path)
	var backup := FileAccess.get_file_as_string(path) if had else ""
	if true:
		var w := FileAccess.open(path, FileAccess.WRITE)
		w.store_string(JSON.stringify(d))
		w.close()
		check(G.has_v03_save() and G.import_v03(), "import a v0.3 save")
		check(G.find_item(1)["base"] == "line_gusher_t3" and G.find_item(2)["base"] == "nozzle_bloom_t3" and int(G.find_item(1)["quality"]) == 3, "v0.3 parts became lane parts")
		check(G.lane_blueprints.has("bloom") and G.lane_blueprints.has("gusher"), "imported parts teach their lanes")
		check(G.find_item(3).is_empty() and not G.tanks[0].has("mod") and String(G.load_notes[0]).begins_with("Tank mods are gone: 1 scrapped"), "v0.9.7: its tank mod is scrapped, and you're told")
		if had:                                 # put the real v0.3 save back exactly as it was
			var r := FileAccess.open(path, FileAccess.WRITE)
			r.store_string(backup)
			r.close()
		else:
			DirAccess.remove_absolute(path)
			if made_dir:
				DirAccess.remove_absolute(path.get_base_dir())


# ======================================================================= sim sweep
func _base_job(id: String) -> Dictionary:
	return {"id": id, "parts": {}, "fuels": ["fuel_lard"], "start": 6.0, "sets": [], "keystone": ""}


func _make_jobs() -> void:
	for slot in ItemDB.SLOTS:
		for lane in ItemDB.lanes_for_slot(slot):
			var j := _base_job("lane_" + lane)
			j["parts"][slot] = ItemDB.lane_part(lane, 3)
			if slot == "chassis" and lane != "saddle":
				j["fuels"] = ["fuel_lard", "fuel_thermite"]
			jobs.append(j)
	for k in ItemDB.KEYSTONES:
		var j := _base_job("key_" + k)
		j["keystone"] = k
		j["fuels"] = ["fuel_lard", "fuel_thermite"]
		j["parts"]["chassis"] = "chassis_rack_t3"
		jobs.append(j)
	for fid in ["fuel_rad", "fuel_fryer"]:
		var j := _base_job(fid)
		j["fuels"] = [fid]
		jobs.append(j)
	for sid in ["deep_fryer", "grease", "meltdown", "tesla", "boiler_room", "glacier", "slow_cooker", "hellmouth", "bandolier", "moonshine_run"]:     # (v0.9.24: the ten sets)
		var j := _base_job("set_" + sid)
		j["sets"] = [sid]
		# v0.7.8: sets work on every fuel; run each on the fuel it used to be tied to
		var home := {"deep_fryer": "fuel_fryer", "meltdown": "fuel_rad", "boiler_room": "fuel_hooch", "moonshine_run": "fuel_hooch"}
		var sf := String(SetDB.SETS[sid].get("fuel", ""))
		j["fuels"] = [sf] if sf not in ["", "all"] else [String(home.get(sid, "fuel_lard"))]
		if sid in ["bandolier", "moonshine_run"]:
			j["fuels"].append("fuel_napalm" if not j["fuels"].has("fuel_napalm") else "fuel_ion")
		jobs.append(j)
	var inf := _base_job("infested_30")
	inf["start"] = 30.0
	jobs.append(inf)
	var gj := _base_job("gauntlet")
	gj["gauntlet"] = true
	jobs.append(gj)


func _setup_job(j: Dictionary) -> void:
	_fresh()
	G.armor_id = "armor_fridge"
	G.owned_armors = ItemDB.ARMORS.keys()
	for slot in ItemDB.SLOTS:
		var base := String(j["parts"].get(slot, ItemDB.lane_part(ItemDB.lanes_for_slot(slot)[0], 3)))
		_wear(base, 3)
	if j["keystone"] != "":
		var kit := _give("key_" + String(j["keystone"]), 3)
		G.equip(kit["uid"])
	for sid in j["sets"]:
		for pid in SetDB.SETS[sid]["pieces"]:
			var sp := _give(pid, 3)
			G._shape_set_piece(sp, 3)
			G.equip(sp["uid"])
	var plot := 1
	for fid in j["fuels"]:
		if fid != "fuel_lard":
			_build_fuel(fid, plot)
			plot += 1
	G.plots[0]["level"] = 6
	G._fix_tanks()
	for i in mini(j["fuels"].size(), G.tanks.size()):
		G.set_tank_fuel(i, j["fuels"][i])
	G.destination = "outskirts"
	G.stats["best_threat"] = 30
	G.gauntlet_armed = bool(j.get("gauntlet", false))
	G.smoker = []
	RunController.sim_start_threat = 0.0 if G.gauntlet_armed else float(j["start"])


func _next_job() -> void:
	job_i += 1
	if job_i >= jobs.size():
		RunController.sim_start_threat = 0.0
		_report_sweep()
		_finish()
		return
	job = jobs[job_i]
	_setup_job(job)
	RunController.sim_seed = 1000 + job_i
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	bot = LabBot.new(run, {})
	_wall = Time.get_ticks_msec()


func _process(delta: float) -> void:
	if run == null:
		return
	var t0: float = run.elapsed if job_i >= 0 else 0.0
	if not run._finished:
		bot.step(delta)
		var start := float(job["start"]) * Balance.THREAT_INTERVAL if not job.get("gauntlet", false) else EndgameDB.GAUNTLET_START_THREAT * Balance.THREAT_INTERVAL
		if run.elapsed - start >= secs and run.state <= RunController.State.EXTRACTING:
			_record("cap")
		return
	_record("dead" if run.state == RunController.State.DEAD else "extracted")


func _record(end: String) -> void:
	var s := bot.summary()
	var th: Flamethrower = run.player.thrower
	var row := {"id": job["id"], "end": end, "kills": run.kills, "threat": run.threat_level, "uptime": float(s["uptime"]),
		"units": th._units_total, "mutators": run.mutators.size(), "fried": run.fried.size(), "mutagen": run.mutagen,
		"tanks": run.lo["tanks"].size(), "wall": Time.get_ticks_msec() - _wall}
	results.append(row)
	print("SIM %-22s %-9s kills=%4d threat=%2d units=%5d uptime=%.2f tanks=%d muts=%d fried=%d wall=%.1fs" % [row["id"], end, row["kills"], row["threat"],
		row["units"], row["uptime"], row["tanks"], row["mutators"], row["fried"], row["wall"] / 1000.0])
	var old := run
	run = null
	if not old._finished:
		old.abandon()
	old.queue_free()
	G.in_run = false
	_next_job.call_deferred()


func _report_sweep() -> void:
	for r in results:
		var dead_early: bool = r["end"] == "dead" and not String(r["id"]).begins_with("infested") and r["id"] != "gauntlet" and r["id"] != "key_blood_line"
		check(int(r["units"]) > 0, "sim %s fired" % r["id"])
		check(int(r["kills"]) > 0 or String(r["id"]) in ["infested_30", "gauntlet"], "sim %s killed mutants (%d)" % [r["id"], r["kills"]])
		check(not dead_early, "sim %s survived %d s at threat 6 (%s)" % [r["id"], int(secs), r["end"]])
	for r in results:
		if r["id"] == "infested_30":
			check(int(r["mutators"]) == 30 - EndgameDB.INFESTED_FROM, "Infested at threat 30 runs %d mutators (one per level above %d)" % [30 - EndgameDB.INFESTED_FROM, EndgameDB.INFESTED_FROM])
		if r["id"] == "gauntlet":
			check(int(r["mutators"]) == 3, "Gauntlet runs 3 mutators")
		if r["id"] == "lane_rack":
			check(int(r["tanks"]) >= 2, "Rack lane mounts 2+ tanks in a run")
		if r["id"] == "fuel_fryer" or r["id"] == "set_deep_fryer":
			check(int(r["fried"]) > 0, "%s kills drop fried cuts" % r["id"])


func _finish() -> void:
	print("%d passed, %d failed" % [passes, fails])
	get_tree().quit(1 if fails > 0 else 0)
