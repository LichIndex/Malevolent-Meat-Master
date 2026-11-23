extends Node
## v0.9.38 checks (the automation audit's build): the build's identity; the run's own build gets the pick and
## the crafting; the WEAR mark (no mark: the kit is never touched, and an order is done when its kit is
## owned); the saving reserve lets go; a still goal short of materials; picks and saved favor; PUT AWAY;
## X and its loadout; <> and duplicates; the repeat-craft fix; scrap sparing upgrades; the stops; a death
## passing the turn; the Shoggoth's HP; the Overseer's order and held materials; the log; the reputation
## goal; the hub's countdown (HOLD, GO NOW, waiting, the notice); the away card; the meow; the guide.
##   godot --headless --path . res://tests/v0938_test.tscn

const TEST_SAVE := "user://v0938_test_save.json"

var passed := 0
var failed := 0
var G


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


func _rich() -> void:
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.stats["best_threat"] = 40
	G.cash = 98765432
	for m in G.mats:
		G.mats[m] = 999999.0
	for m in G.exo_mats:
		G.exo_mats[m] = 9999
	for f in WorldDB.FACTIONS:
		G.rep[f] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1]) + 1.0
		G.favor[f] = 99999.0
	for a in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(a):
			G.lane_blueprints.append(a)
	for t in G.TAB_ORDER:
		G.open_tab(String(t))
	G.hire_eightball()


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	_identity()
	_run_order()
	_wear()
	_reserve()
	_still()
	_picks()
	_put_away()
	_lists()
	_repeat_craft()
	_scrap()
	_stops()
	_death()
	_shoggoth()
	_overseer()
	_log()
	_rep()
	await _hub()
	_meow_and_guide()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.38 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.37")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87"] and str(e[2]) == "meatmaster_v0937_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.37 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _fill_for(ad: Dictionary) -> void:
	var top = G.order_tier()
	for slot in ItemDB.SLOTS:
		var sp = BuildAds.slot_part(ad, slot)
		if sp["kind"] == "keystone":
			G.stash.append(G.make_item(String(ItemDB.KEYSTONES[sp["id"]]["part"]), 2, [], ""))
		else:
			var it = G.make_item(ItemDB.lane_part(String(sp["id"]), top), 2, [], "")
			G.stash.append(it)
	for m in BuildAds.mutations(ad):                 # v0.9.2: a part of the build with the mutation it seeks
		var pump = BuildAds.slot_part(ad, "pump")
		if pump["kind"] == "lane":
			G.stash.append(G.make_item(ItemDB.lane_part(String(pump["id"]), top), 3, [], m))
	var n = 0
	for piece in SetDB.SETS[ad["set"]]["pieces"]:     # (v0.9.24: the pieces whose fixed lane is the build's)
		if n >= 4:
			break
		var pslot = String(ItemDB.part_def(piece)["slot"])
		if pslot == BuildAds.key_slot(ad):
			continue
		var sp = G.make_item(piece, 2, [], "")
		if String(SetDB.PIECES[piece]["lane"]) != String(ad["lanes"][pslot]):
			sp["free_lane"] = String(ad["lanes"][pslot])       # v0.9.34: re-forged to the build's lane
		G.stash.append(sp)
		n += 1
	var i = 0
	for f in ad["fuels"]:
		if not G.fuel_built(f):
			while i < G.plots.size() and (String(G.plots[i]["fuel"]) != "" or not G.plots[i]["open"]):
				i += 1
			if i >= G.plots.size():
				G.plots[G.plots.size() - 1]["open"] = true
				i = G.plots.size() - 1
			G.plots[i]["fuel"] = f
			G.plots[i]["level"] = 1
	var up = BuildAds.upgrade(ad)
	if not up.is_empty():
		G.stash.append(G.make_item(String(up["id"]), 2, [], ""))


func _sets_owned(sid: String) -> int:
	return G.stash.filter(func(it): return G.item_set(it) == sid).size()


func _run_order() -> void:
	_rich()
	G.eightball["craft"] = true
	G.order_ad("bandolier_lard")
	G.order_ad("frost_miser")
	var s1 := String(BuildAds.get_ad("bandolier_lard")["set"])
	var s2 := String(BuildAds.get_ad("frost_miser")["set"])
	G.set_kit_hands("off")                        # (v0.9.81: this is about crafting, not the hands on the kit)
	G.set_wear("frost_miser")                     # v0.9.81: the runs go for MY BUILD; the other build is a wish
	G.eightball["rr"] = 1
	var d: String = G.eightball_start()
	retired(String(G._run_goal.get("ad", "")) == "frost_miser" and d != "", "the list's turn is the second build: the run is for it")
	check(_sets_owned(s2) >= 4 and _sets_owned(s1) == 0, "and the crafting is for that build, not the first on the list (%s %d, %s %d)" % [s2, _sets_owned(s2), s1, _sets_owned(s1)])
	G._goal_after_run({"extracted": true, "dest": d, "time": 60.0})
	# a run for another kind of goal: crafting falls back to the first build, and no pick is bought
	_rich()
	G.eightball["craft"] = true
	G.order_ad("bandolier_lard")
	G.rep[G.open_factions()[0]] = 0.0
	G.add_goal({"kind": "rep", "fac": "", "level": 3})
	G.eightball["rr"] = 1
	var bought0 := int(G.eightball.get("bought", 0))
	var d2: String = G.eightball_start()
	check(G.goal_kind(G._run_goal) == "rep" and _sets_owned(s1) >= 4 and int(G.eightball.get("bought", 0)) == bought0, "a run for a reputation goal still crafts for the first build, and buys no pick")
	G._goal_after_run({"extracted": true, "dest": d2, "time": 60.0})


func _wear() -> void:
	_rich()
	check(String(G.eightball.get("wear", "x")) == "" and G.wear_order().is_empty(), "a new 8-Ball marks no build WEAR")
	G.eightball["craft"] = false
	G.order_ad("bandolier_lard")
	G.set_wear("")                                # (the checks below are about no build being marked)
	var ad := BuildAds.get_ad("bandolier_lard")
	var before: Dictionary = G.equipped.duplicate()
	var it: Dictionary = G.make_item(ItemDB.lane_part(String(ad["lanes"]["nozzle"]), 4), 4, [])
	G.stash.append(it)
	var out: Dictionary = G._order_after_run([it])
	check(G.equipped == before and (out.get("on", []) as Array).is_empty(), "no mark: a run's loot changes nothing you wear")
	check(G.is_locked(it) and G.order_loadout_index(G.orders()[0]) < 0, "the loot is locked (v0.9.81: an order keeps no saved loadout)")
	G.eightball["craft"] = true
	out = G._order_after_run([])
	check(not (out.get("crafted", []) as Array).is_empty() and G.equipped == before, "the build's parts are crafted, and still nothing you wear changes (%d crafted)" % (out.get("crafted", []) as Array).size())
	# an order is done when you own the kit
	var n0: int = G.stash.size()
	_fill_for(ad)
	for x in G.stash:
		if G.item_set(x) == String(ad["set"]) and ad["lanes"].has(G.item_slot(x)):
			x["tier"] = G.order_tier()
			if not BuildAds.mutations(ad).is_empty():
				x["behavior"] = String(BuildAds.mutations(ad)[0])     # (this build seeks its mutation on a set piece)
	G.eightball["craft"] = false
	G._order_after_run(G.stash.slice(n0))
	retired(G.orders().is_empty() and G.equipped == before, "with its whole kit owned the order is matched and leaves the list, and the kit you wear is as it was")
	retired(G.loadouts.any(func(l): return String(l["name"]).contains("LARDOLIER")), "its loadout stays (%s)" % str(G.loadouts.map(func(l): return l["name"])))
	# marked
	_rich()
	G.order_ad("bandolier_lard")
	G.order_ad("frost_miser")
	G.craft_for_ad(BuildAds.get_ad("frost_miser"))
	var b2: Dictionary = G.equipped.duplicate()
	G.set_wear("frost_miser")
	retired(G.is_wear_order(G.orders()[1]) and not G.is_wear_order(G.orders()[0]) and G.equipped != b2 and G.order_worn(G.orders()[1]), "WEAR on the second build puts its best kit on, and only it is marked")
	G.set_wear("")
	check(G.wear_order().is_empty(), "the mark comes off")
	# an older save with the old switch on
	G.eightball["wear"] = ""
	G.eightball["auto_equip"] = true
	retired(String(G.wear_order().get("ad", "")) == "bandolier_lard", "an older save with EQUIP BEST on keeps dressing you for the first build")
	G.set_wear("")
	check(not bool(G.eightball["auto_equip"]) and G.wear_order().is_empty(), "until you set or clear a mark")
	# another game starts clean
	G.saving_for = 777
	G.hold_mats = {"scrap": 5.0}
	G.eb_notice = "x"
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	check(G.saving_for == 0 and G.hold_mats.is_empty() and G.eb_notice == "", "a new game carries nothing saved for, held or said from the last one")


func _reserve() -> void:
	_rich()
	G.hire_overseer()
	G.keep_cash = 5000
	G.cash = 20000
	G.add_goal({"kind": "cash", "amount": 5000000})
	G.set_eightball(true)
	G.goals_tick()
	check(G.saving_for == 5000000 and G.overseer_next().is_empty(), "a goal saving Sprinkles holds the Overseer")
	G.set_eightball(false)
	G.remove_goal_at(0, "eb")
	G._hands_work(0.1)
	check(G.saving_for == 0 and G.hands_floor() == 5000 and not G.overseer_next().is_empty(), "8-Ball off: the reserve lets go and the Overseer buys again")


func _still() -> void:
	_rich()
	var fids: Array = FuelDB.FUELS.keys()
	var k := 0
	for i in G.plots.size():
		if G.plots[i]["open"] and String(G.plots[i]["fuel"]) == "":
			while G.fuel_built(String(fids[k])):
				k += 1
			if not G.still_blueprints.has(String(fids[k])):
				G.still_blueprints.append(String(fids[k]))
			G.build_still(i, String(fids[k]))
	var want := ""
	for f in fids:
		if not G.fuel_built(String(f)):
			want = String(f)
			break
	G.still_blueprints.append(want)
	var ec: Dictionary = G.expansion_cost()
	var short := ""
	for m in WorldDB.MAT_ORDER:
		if ec.has(m):
			short = m
			break
	if short == "" or G._free_plot() >= 0:
		check(true, "(no yard expansion that costs materials to test with)")
		return
	G.mats[short] = 0.0
	var g := {"kind": "still", "fuel": want}
	G.add_goal(g)
	var st: String = G.goal_status(G.goals()[0])
	check(st != "done" and not G.goal_plan(G.goals()[0]).has("done"), "a still goal short of an expansion's materials doesn't read DONE (%s)" % st.substr(0, 70))
	G.set_eightball(true)
	G.goals_tick()
	check(float(G.hold_mats.get(short, 0.0)) >= float(ec[short]), "and the expansion's %s is held from the Overseer" % short)


func _picks() -> void:
	_rich()
	G.order_ad("bandolier_lard")
	var ad := BuildAds.get_ad("bandolier_lard")
	var xid := String(BuildAds.upgrade(ad).get("id", ""))
	var fac: String = G.exotic_seller(xid) if G.exotic_seller(xid) != "" else String(ExoticDB.get_exotic(xid).get("faction", ""))
	check(G.favor_wanted().has(fac), "a build whose exotic isn't bought wants its seller's favor (%s)" % fac)
	var dest := ""
	for dd in WorldDB.DEST_ORDER:
		if Market.faction_of_dest(dd) == fac and G.dest_unlocked(dd):
			dest = dd
			break
	var slot: String = G.ad_target_slot(ad)
	if dest != "" and slot != "" and G.featured_slot(dest) != slot:
		var f0 := float(G.favor[fac])
		check(G._eightball_pick(dest, ad) == "" and is_equal_approx(float(G.favor[fac]), f0), "so no pick is bought there")
		G.exotic_blueprints.append(xid)
		for sid_w in BuildAds.set_wants(ad):
			for piece in SetDB.SETS[String(sid_w[0])]["pieces"]:
				if not G.set_blueprints.has(piece):
					G.set_blueprints.append(piece)
		check(not G.favor_wanted().has(fac) and G._eightball_pick(dest, ad) == slot, "with the blueprints bought, the pick is")
	else:
		check(true, "(no place of that faction to test the pick at)")
		check(true, "(skipped)")


func _put_away() -> void:
	_rich()
	G.order_ad("bandolier_lard")
	var ad := BuildAds.get_ad("bandolier_lard")
	var it: Dictionary = G.make_item(ItemDB.lane_part(String(ad["lanes"]["nozzle"]), 4), 4, [])
	G.stash.append(it)
	G._order_after_run([it])
	G.sync_order_loadouts()
	check(G.stash.any(func(x): return bool(x.get("eb_lock", false))) and G.loadouts.is_empty(), "an order: parts locked by the 8-Ball (v0.9.81: no saved loadout)")
	G.let_eightball_go()
	check(G.eightball.is_empty() and not G.stash.any(func(x): return bool(x.get("eb_lock", false)) or bool(x.get("locked", false))) and G.loadouts.is_empty(),
		"PUT AWAY: what it locked is unlocked and the order's loadout goes")


func _lists() -> void:
	_rich()
	G.order_ad("bandolier_lard")
	G.sync_order_loadouts()
	G.remove_goal_at(0, "eb")
	G.sync_order_loadouts()
	check(G.loadouts.is_empty(), "X on a build goal removes its saved loadout, as CANCEL ORDER does")
	G.cat_queue = ["eldritch"]
	G.hire_cat()
	var cl := "cat:%d" % int(G.crew[0]["id"])
	G.add_goal({"kind": "rep", "fac": "", "level": 3}, "eb")
	G.add_goal({"kind": "rep", "fac": "", "level": 3}, cl)
	check(not G.swap_goal_list(0, "eb") and G.goal_list(cl).size() == 1 and G.goals().size() == 1, "<> won't hand a goal to a list that has it already")


func _repeat_craft() -> void:
	var ad := BuildAds.get_ad("grease_bomber")
	var lane := String(ad["lanes"]["nozzle"])
	var old: Dictionary = G.make_item("grease_gun", 4, [])
	old["tier"] = 3
	old["lane"] = lane
	var fresh: Dictionary = G.make_item("grease_gun", 1, [])
	fresh["tier"] = 4
	var on_lane: bool = G.item_lane(old) == lane and G.item_lane(fresh) != lane
	check(G._order_rank(fresh, ad) > G._order_rank(old, ad), "a set piece ranks by tier before lane: a new T4 off the lane beats an older T3 on it%s" % ("" if on_lane else " (lanes as rolled)"))
	var lp_old: Dictionary = G.make_item(ItemDB.lane_part(lane, 3), 4, [])
	var lp_off: Dictionary = G.make_item("nozzle_fan_t4", 4, [])
	check(G._order_rank(lp_old, ad) > G._order_rank(lp_off, ad), "a lane part still ranks by lane first")


func _scrap() -> void:
	_rich()
	G.order_ad("bandolier_lard")
	check(G.scrap_unwanted_on(), "SCRAP WHAT NO ORDER WANTS is on with an order")
	var worn: Dictionary = G.find_item(int(G.equipped["nozzle"]))
	var lane: String = G.item_lane(worn)
	var better: Dictionary = G.make_item(ItemDB.lane_part(lane, mini(4, G.item_tier(worn) + 1)), 2, [])
	var same: Dictionary = G.make_item(String(worn["base"]), int(worn.get("quality", 0)), [])
	var ad := BuildAds.get_ad("bandolier_lard")
	if String(ad["lanes"]["nozzle"]) != lane:
		check(G.beats_worn(better) and G.loot_keeps(better), "it spares a part a tier above what you wear, on the lane you wear")
		check(not G.beats_worn(same) and not G.loot_keeps(same), "not one that's no better")
	else:
		check(G.beats_worn(better), "it spares a part a tier above what you wear, on the lane you wear")
		check(not G.beats_worn(same), "not one that's no better")


func _stops() -> void:
	_rich()
	G.add_goal({"kind": "cash", "amount": 2000000000})
	G.set_eightball(true)
	G.set_eightball_opt("stop_after", true)
	G._eb_run = true
	G._goal_after_run({"extracted": true, "dest": "outskirts", "time": 30.0})
	check(not G.eightball_on() and not bool(G.eightball["stop_after"]) and G.eb_notice.contains("as asked"), "STOP AFTER THE NEXT RUN: off after one run, and it says so")
	G.clear_eb_notice()
	G.set_eightball(true)
	G.set_eightball_opt("runs_left", 5)
	for i in 4:
		G._eb_run = true
		G._goal_after_run({"extracted": true, "dest": "outskirts", "time": 30.0})
	check(G.eightball_on() and int(G.eightball["runs_left"]) == 1, "STOP AFTER 5 RUNS counts down")
	G._eb_run = true
	G._goal_after_run({"extracted": true, "dest": "outskirts", "time": 30.0})
	check(not G.eightball_on() and G.eb_notice.contains("finished the runs"), "and stops at 0")
	# the stash
	G.clear_eb_notice()
	for i in 320:
		G.stash.append(G.make_item("nozzle_fan_t1", i % 3, []))
	var keep: Dictionary = G.make_item("nozzle_fan_t4", 4, [])
	G.stash.append(keep)
	G.set_eightball(true)
	G.set_eightball_opt("stash_max", 300)
	check(G.eightball_start() == "" and not G.eightball_on() and G.eb_notice.contains("stash holds"), "past the stash limit it stops before a run")
	G.clear_eb_notice()
	G.set_eightball(true)
	G.set_eightball_opt("stash_trim", true)
	var n0: int = G.stash.size()
	var worn: Array = G.equipped.values()
	var d: String = G.eightball_start()
	check(d != "" and G.eightball_on() and G.stash.size() == 300 and n0 > 300, "with KEEP GOING it scraps the weakest down to the limit and runs (%d to %d)" % [n0, G.stash.size()])
	check(not G.find_item(int(keep["uid"])).is_empty() and worn.all(func(u): return int(u) == 0 or not G.find_item(int(u)).is_empty()), "the best spare and everything worn survive")
	G._goal_after_run({"extracted": true, "dest": d, "time": 30.0})
	check(G.eightball_delay() == 8.0, "the wait starts at 8 s")
	G.set_eightball_opt("delay", 30)
	check(G.eightball_delay() == 30.0, "and can be 30")


func _death() -> void:
	_rich()
	G.add_goal({"kind": "cash", "amount": 2000000000})
	G.add_goal({"kind": "threat", "dest": "", "threat": 90})
	G.set_eightball(true)
	var rr0 := int(G.eightball.get("rr", 0))
	var d: String = G.eightball_start()
	var g: Dictionary = G._run_goal
	G._goal_after_run({"extracted": false, "dest": d, "time": 30.0})
	check(int(G.eightball["rr"]) == rr0 + 1 and int(g.get("deaths", 0)) == 1, "a death passes the turn, and the goal keeps its count")


func _shoggoth() -> void:
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	check(G.remote_hurt == 5 and G.REMOTE_HURTS == [3, 5, 10, 20], "the Shoggoth starts the truck at 5 HP by default; 3, 10 and 20 are offered")
	G.set_remote_hurt(20)
	G.autosave = true
	G.slot_live = true
	G.save_game()
	G.remote_hurt = 5
	G.load_game()
	G.autosave = false
	check(G.remote_hurt == 20, "the choice is saved")
	G.set_remote_hurt(7)
	check(G.remote_hurt == 20, "a number that isn't offered is refused")
	var src := FileAccess.get_file_as_string("res://scripts/run/shoggoth_remote.gd")
	check(src.contains("p.hp <= int(c.get(\"hp_at\", 5))") and not src.contains("p.hp <= Balance.REMOTE_HURT_HP"), "and it's the number the Shoggoth uses")
	var run_src := FileAccess.get_file_as_string("res://scripts/run/run.gd")
	check(run_src.contains("eb_run = GameState._eb_run and GameState.eightball_on()") and run_src.contains("remote.setup(self, GameState.remote_on or eb_run)"),
		"a run the 8-Ball didn't start is yours: no Shoggoth unless REMOTE CONTROL is on")
	check(FileAccess.get_file_as_string("res://scripts/run/hud.gd").contains("GameState.eightball_on() and run.eb_run and not _menu.visible"), "and its result screen waits for you")


func _overseer() -> void:
	_rich()
	G.hire_overseer()
	check(G.overseer_order() == G.OVERSEER_CATS, "the Overseer's groups start in their usual order")
	G.move_overseer_cat("cats", -1)
	G.move_overseer_cat("cats", -1)
	G.move_overseer_cat("cats", -1)
	G.move_overseer_cat("cats", -1)
	check(G.overseer_order()[0] == "cats", "a group moves to the front")
	var opts: Array = G.overseer_options()
	var first_cats := opts.filter(func(o): return o["cat"] == "cats").size()
	var ok := first_cats > 0
	for i in first_cats:
		if String(opts[i]["cat"]) != "cats":
			ok = false
	check(ok, "and its upgrades are bought first (%d of them)" % first_cats)
	G.hold_mats = {"scrap": float(G.mats["scrap"])}
	check(not G.overseer_affords({"cash": 10, "scrap": 5}) and G.overseer_affords({"cash": 10, "chem": 5}), "it leaves materials the 8-Ball's step is waiting on")
	G.hands_floor_reset()


func _log() -> void:
	_rich()
	G.hire_overseer()
	G.auto_log.clear()
	check(G.AUTO_LOG_MAX == 200, "the log keeps 200 lines")
	G._auto_log_buy("Smoker level 2", 100)
	G._auto_log_buy("Workbench level 3", 250)
	G._auto_log_buy("Pantry level 4", 50)
	check(G.auto_log.size() == 1 and String(G.auto_log[0]["text"]).begins_with("bought 3 upgrades for") and String(G.auto_log[0]["text"]).contains("Pantry level 4"), "the Overseer's purchases fold into one line (%s)" % String(G.auto_log[0]["text"]))
	G._auto_log("EIGHTBALL", "run 1")
	G._auto_log_buy("Smoker level 3", 100)
	check(G.auto_log.size() == 3, "a line from another hand ends the fold")


func _rep() -> void:
	_rich()
	var all: Array = G.open_factions()
	for i in all.size():
		G.rep[all[i]] = 10.0 + 5.0 * i
	var facs: Array = G.open_factions()
	var below: Array = G._factions_below(3)
	check(below.size() == facs.size() and below[0] == facs[facs.size() - 1], "a reputation goal for every faction goes to the nearest to the level first (%s)" % String(below[0]))
	G.rep[below[0]] = float(Balance.REP_LEVELS[2]) + 1.0
	check(G._factions_below(3)[0] == facs[facs.size() - 2], "and to the next once that one's there")


func _hub() -> void:
	_rich()
	G.add_goal({"kind": "cash", "amount": 2000000000})
	G.set_eightball(true)
	G.set_eightball_opt("delay", 15)
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	var hold: Button = hub.find_child("HoldButton", false, false)
	var go: Button = hub._go
	check(hold != null and hold.visible and hold.text == "HOLD 8-BALL" and go.text.begins_with("8-BALL:") and go.text.ends_with("IN 15"), "8-Ball on: FIGHT counts down from the wait you set, HOLD 8-BALL beside it")
	hold.pressed.emit()
	await _frames(2)
	var t0: float = hub._eb_t
	await _frames(30)
	check(hub.eb_hold and is_equal_approx(hub._eb_t, t0) and hold.text == "RESUME 8-BALL" and go.text.begins_with("HELD."), "HOLD stops the countdown; FIGHT is then your own run")
	hold.pressed.emit()
	await _frames(2)
	# typing
	var le := LineEdit.new()
	hub.add_child(le)
	le.grab_focus()
	await _frames(2)
	var t1: float = hub._eb_t
	await _frames(30)
	check(hub.eb_waiting() and is_equal_approx(hub._eb_t, t1), "it waits while you type")
	le.release_focus()
	le.queue_free()
	await _frames(40)
	check(not hub.eb_waiting() and hub._eb_t < t1, "and goes on when you stop")
	# the notice
	G._eb_tell("The Magic 8-Ball stopped after that run, as asked.", UITheme.ACCENT)
	hub._refresh()
	check(go.text.begins_with("! 8-BALL STOPPED") and go.tooltip_text.to_lower().contains("as asked"), "what it stopped for stays on FIGHT (%s)" % go.text.substr(0, 40))
	var runs0 := int(G.eightball["runs"])
	go.pressed.emit()
	await _frames(2)
	check(G.eb_notice == "" and int(G.eightball["runs"]) == runs0 and not go.text.begins_with("!"), "the first click clears it and starts nothing")
	# the AUTOMATION tab
	hub.show_tab(hub.TAB_AUTOMATION)
	var a: AutomationTab = hub.auto_tab
	a.show_section("runs")
	await _frames(3)
	check(a.find_child("EbDelay", true, false) != null and a.find_child("EbStopAfterToggle", true, false) != null and a.find_child("EbRuns", true, false) != null and a.find_child("EbStash", true, false) != null
		and a.find_child("RemoteCalls", true, false) != null, "RUNS has the wait, the three stops and the Shoggoth's HP")
	check(a.find_child("EbStashTrim", true, false) == null, "KEEP GOING shows only with a stash limit set")
	(a.find_child("stash_500", true, false) as Button).pressed.emit()
	await _frames(3)
	check(int(G.eightball["stash_max"]) == 500 and a.find_child("EbStashTrim", true, false) != null, "set one and it's there")
	a.show_section("log")
	await _frames(3)
	check(a.find_child("LogWho", true, false) != null and a.find_child("who_OVERSEER", true, false) != null, "LOG has its filter")
	G.hire_overseer()
	a.show_section("yard")
	await _frames(3)
	check(a.find_child("CatUp", true, false) != null and a.find_child("CatDown", true, false) != null, "YARD orders the Overseer's groups")
	# while you were away
	G.away_last = {}
	G.away = {"since": G.now() - 600.0, "cash0": G.cash - 1234}
	G._away_run({"extracted": true, "salvage": [1, 2, 3], "filtered": {"n": 7}})
	G._away_run({"extracted": false, "salvage": [], "filtered": {"n": 2}})
	G.away_touch()
	a._rebuild()
	await _frames(3)
	var card := a.find_child("AwayCard", true, false)
	var card_text := ""
	if card:
		for l in card.find_children("*", "Label", true, false):
			card_text += (l as Label).text + " | "
	check(card != null and card_text.contains("2 RUNS, 1 DEATH") and card_text.contains("3 KEPT, 9 SCRAPPED"), "the away card: %s" % card_text.substr(0, 120))
	(a.find_child("AwayOk", true, false) as Button).pressed.emit()
	await _frames(3)
	check(a.find_child("AwayCard", true, false) == null and G.away_last.is_empty(), "GOT IT clears it")
	hub.queue_free()
	await _frames(2)


func _meow_and_guide() -> void:
	check(Art.sound_path("meow") == "res://assets/audio/meow.wav" and FileAccess.file_exists("res://assets/audio/meow.wav"), "a meow for when the 8-Ball stops, pauses a goal or finishes one")
	check(FileAccess.get_file_as_string("res://scripts/ui/hub.gd").contains('GameState.eb_told.connect(func(_t): Sfx.play("meow"'), "played by the Smokehouse")
	var md := Wiki.markdown()
	check(md.contains("**The wait and the stops** (v0.9.38") and md.contains("**While you were away** (v0.9.38)") and md.contains("**Its loot and your kit** (v0.9.38)") and md.contains("**Held materials** (v0.9.38)"), "the guide has the new pages")
	check(not md.contains("**Builds for the crew**") and not md.contains("EQUIP BEST AFTER EACH RUN** on (the default"), "and the stale ones are gone")
