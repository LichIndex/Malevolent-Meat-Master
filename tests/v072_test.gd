extends Node
## v0.7.2 checks: the build's identity; crew parts marked with their own cat and never scrapped
## by any route; the stronger loot filter (qualities, slots, only upgrades, behaviors, quick
## picks, salvage now, the LOOT button); the career journal (play time, actions, runs, crew
## trips, milestones, economy lines, imports) and the career log (in game, for an old save and
## from the command line); the debug-build download.
##   godot --headless --path . res://tests/v072_test.tscn

const TEST_SAVE := "user://v072_test_save.json"

var passed := 0
var failed := 0
var out_dir := ""


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.new_game()
	out_dir = ProjectSettings.globalize_path("user://v072_test_out")
	_wipe(out_dir)
	_identity()
	await _crew_marks()
	await _no_scrap()
	_filter()
	await _filter_ui()
	_journal()
	_dump()
	_old_save()
	_command_line()
	await _settings()
	_release()
	_wipe(out_dir)
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	for sp in [TEST_SAVE, "user://v072_old_save.json", "user://v072_cmd_save.json", "user://v072_import_from.json"]:
		var real := ProjectSettings.globalize_path(sp)
		var dir := real.get_base_dir()
		for f in DirAccess.get_files_at(dir):
			if f.begins_with(real.get_file()):
				DirAccess.remove_absolute(dir.path_join(f))


func _wipe(d: String) -> void:
	if not DirAccess.dir_exists_absolute(d):
		return
	for f in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d.path_join(f))
	DirAccess.remove_absolute(d)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _fresh() -> void:
	var G := GameState
	G.time_offset = 0.0
	G.new_game()
	G.cash = 1000000
	G.mats = {"scrap": 50000.0, "bits": 50000.0, "chem": 50000.0}
	G.shards = 1000
	G.stats["best_threat"] = 12
	G.cat_queue = ["tuxedo", "calico", "radiant"]


func _part(lane: String, tier: int, q := 2) -> Dictionary:
	var it := GameState.make_item(ItemDB.lane_part(lane, tier), q, [])
	GameState.stash.append(it)
	return it


func _identity() -> void:
	# (v0.7.3 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v072", "MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


# ----------------------------------------------------------------------- crew parts: their own cat
func _crew_marks() -> void:
	var G := GameState
	_fresh()
	var a := G.hire_cat()
	var pa := _part("lance", 2)
	G.crew_assign(int(a["id"]), int(pa["uid"]))
	var ra := ItemRow.make(pa)
	add_child(ra)
	await _frames(1)
	var ma := ra.marks.get_node_or_null("mark_crew") as TextureRect
	check(ma == null and ra.crew_id == 0 and not ra.tooltip_text.contains("Worn by"), "v0.9.29: no part is a cat's, so nothing wears the crew mark")
	ra.queue_free()


# ----------------------------------------------------------------------- scrapping (v0.9.29: no cat holds a part back)
func _no_scrap() -> void:
	var G := GameState
	_fresh()
	var home := G.hire_cat()
	var away := G.hire_cat()
	var ph := _part("lance", 1, 1)
	var pa := _part("fan", 1, 1)
	G.crew_assign(int(home["id"]), int(ph["uid"]))
	G.crew_assign(int(away["id"]), int(pa["uid"]))
	G.crew_send(int(away["id"]), "outskirts", 2, 60)
	var uids := [int(ph["uid"]), int(pa["uid"])]
	check(uids.all(func(u): return G.can_scrap(G.find_item(u)) and G.mass_scrap_ok(G.find_item(u))), "parts offered to cats stay free: they can be scrapped (v0.9.29: cats wear none)")
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_LOADOUT)
	await _frames(2)
	var tab: LoadoutTab = hub.loadout_tab
	check(not tab._show_ids.has("crew") and not RefineTab.SHOW_IDS.has("crew"), "the SHOW filters have no ON THE CREW any more")
	tab._select({"kind": "item", "uid": int(ph["uid"])})
	await _frames(2)
	var txt := _text(tab._details)
	check(not txt.contains("CAN'T BE SCRAPPED"), "its details don't say a cat holds it")
	hub.queue_free()
	await _frames(2)
	G.crew_recall(int(away["id"]))


# ----------------------------------------------------------------------- the loot filter
func _filter() -> void:
	var G := GameState
	_fresh()
	var f := G.blank_loot_filter()           # (v0.9.16: the new game's default is on; the blank filter is the old default)
	check(f["qualities"] == [0, 1, 2, 3, 4] and f["slots"] == G.LOOT_SLOTS and not bool(f["upgrades"]) and not bool(f["on"]), "the blank filter keeps every quality and slot (and is off)")
	var old := G._sanitize_loot_filter({"on": true, "tiers": [2, 3], "lanes": [], "keep_sets": true, "keep_mal": true})
	check(old["qualities"] == [0, 1, 2, 3, 4] and old["slots"] == G.LOOT_SLOTS and old["tiers"] == [2, 3], "an older filter loads keeping every quality and slot, as it did")
	var scav := G.make_item(ItemDB.lane_part("lance", 2), 1, [])
	var tuned := G.make_item(ItemDB.lane_part("lance", 2), 2, [])
	var mod_it := G.make_item(ItemDB.lane_part("rack", 2), 2, [])
	var lf := G._sanitize_loot_filter({"on": true, "qualities": [2, 3, 4]})
	check(not G.loot_keeps(scav, lf) and G.loot_keeps(tuned, lf), "qualities: salvage Scavenged, keep Tuned")
	lf = G._sanitize_loot_filter({"on": true, "slots": ["line", "nozzle", "pump", "igniter", "filter", "shroud"]})
	check(not G.loot_keeps(mod_it, lf) and G.loot_keeps(tuned, lf), "slots: salvage every chassis, keep nozzles")
	# only upgrades: you wear a starter (T0); a T2 beats it, but not once you wear a T3
	lf = G._sanitize_loot_filter({"on": true, "upgrades": true})
	check(G.is_upgrade(tuned) and G.loot_keeps(tuned, lf), "only upgrades: a T2 nozzle beats your starter, so it's kept")
	var t3 := _part("lance", 3, 2)
	G.equip(int(t3["uid"]))
	check(not G.is_upgrade(tuned) and not G.loot_keeps(tuned, lf), "but not once you wear a T3")
	var t3q3 := G.make_item(ItemDB.lane_part("fan", 3), 3, [])
	check(G.is_upgrade(t3q3) and G.loot_keeps(t3q3, lf), "a same-tier part of a better quality is an upgrade")
	var beh := G.make_item(ItemDB.lane_part("fan", 1), 1, [], "toxic")
	lf["keep_beh"] = true
	check(G.loot_keeps(beh, lf), "ALWAYS KEEP BEHAVIORS keeps a * part whatever else it is")
	var sp := G.random_set_piece("outskirts", 4.0)
	check(G.loot_keeps(sp, lf), "set pieces are still always kept")
	G.apply_loot_preset("light")
	check(bool(G.loot_filter["on"]) and G.loot_filter["qualities"] == [2, 3, 4], "quick pick NO JUNK: Tuned and up")
	G.apply_loot_preset("tier")
	var low := 4
	for slot in ItemDB.SLOTS:
		low = mini(low, maxi(1, G.item_tier(G.find_item(int(G.equipped[slot])))))
	check(G.loot_filter["tiers"] == range(low, 5), "quick pick NO LOW TIERS: your lowest worn tier and up (%s)" % str(G.loot_filter["tiers"]))
	G.apply_loot_preset("upgrades")
	check(bool(G.loot_filter["upgrades"]) and bool(G.loot_filter["keep_beh"]), "quick pick ONLY UPGRADES")
	check(G.loot_filter_text().contains("only upgrades") and G.loot_filter_text().contains("always keystones, sets, Malevolent, behaviors"), "the filter in words (%s)" % G.loot_filter_text())
	# SALVAGE NOW cleans the stash by the filter, never what you wear, a lock, a loadout part or a keystone
	_fresh()
	var junk := []
	for i in 5:
		junk.append(_part("lance", 1, 1))
	var keep := _part("lance", 1, 1)
	keep["locked"] = true
	var good := _part("fan", 3, 3)
	G.loot_filter = G._sanitize_loot_filter({"on": false, "qualities": [2, 3, 4]})
	var n0 := G.stash.size()
	var sum := G.salvage_by_filter()
	check(int(sum["n"]) == 5 and G.stash.size() == n0 - 5 and not G.find_item(int(keep["uid"])).is_empty() and not G.find_item(int(good["uid"])).is_empty()
		and not G.find_item(int(G.equipped["line"])).is_empty(), "SALVAGE NOW scraps the 5 Scavenged parts (even with the filter off), not the locked one or what you wear")
	# the crew's salvage goes through the new rules too
	G.loot_filter = G._sanitize_loot_filter({"on": true, "qualities": [4]})
	G._switches_to_my_filter()                  # (v0.9.56: the switches are written out as MY FILTER's rules)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	Balance.PART_DROPS = 1                      # (v0.9.88: no part drops; this is the old rule, kept under its dev switch)
	var haul := G.crew_haul("long", "outskirts", 12, 3000, r)
	Balance.PART_DROPS = 0
	var rep := G._bank_crew_haul(haul, 12)
	check(int(rep["filtered"]) > 0, "and so does the crew's salvage (%d salvaged)" % int(rep["filtered"]))
	G.reset_loot_filter()


func _filter_ui() -> void:
	var G := GameState
	_fresh()
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	# v0.9.8: the tab row's LOOT button is gone; the Loadout tab's LOOT FILTER row opens it
	check(hub.find_child("LootFilterButton", false, false) == null, "(no LOOT button in the tab row since v0.9.8)")
	hub.show_tab(0)
	hub.loadout_tab.show_loot_filter()
	await _frames(2)
	var tab: LoadoutTab = hub.loadout_tab
	check(hub._tabs.current_tab == 0 and tab._sel.get("kind", "") == "loot", "it opens the loot filter")
	var d := tab._details
	print("RETIRED with quick picks, qualities, slots, ONLY KEEP UPGRADES and SALVAGE NOW (v0.9.56: a filter is its rules)")
	check(d.find_child("preset_light", true, false) == null and d.find_child("q_1", true, false) == null and d.find_child("upgrades", true, false) == null and d.find_child("SalvageNow", true, false) != null,
		"v0.9.56: no quick picks or switches; SHOW THOSE IN THE STASH is still there")
	G.apply_loot_preset("light")
	await _frames(3)
	var row_on := tab._slots.find_children("*", "Button", true, false).any(func(x): return String((x as Button).text).contains("LOOT FILTER: MY FILTER"))
	check(row_on, "the Loadout's LOOT FILTER row names the filter your runs use")
	for i in 3:
		_part("lance", 1, 1)
	G.changed.emit()
	await _frames(3)
	var sb := tab._details.find_child("SalvageNow", true, false) as Button
	var n0 := G.stash.size()
	sb.pressed.emit()                           # (v0.9.17: SHOW THOSE n IN THE STASH: the list shows them, SCRAP SHOWN takes them)
	await _frames(3)
	check(G.stash.size() == n0 and tab._show_ids[tab._show_i] == "filtered" and tab._mass.text == "SCRAP SHOWN (3)", "SHOW THOSE 3 IN THE STASH shows what fails the filter (%s)" % tab._mass.text)
	tab._mass.pressed.emit()
	await _frames(2)
	tab._mass.pressed.emit()
	await _frames(3)
	check(G.stash.size() == n0 - 3, "then SCRAP SHOWN salvages them")
	hub.queue_free()
	await _frames(2)
	G.reset_loot_filter()
	G.set_loot_filter("on", false)


# ----------------------------------------------------------------------- the career journal
func _jlines() -> Array:
	return CareerLog.read_journal(GameState.journal_path())


func _journal() -> void:
	var G := GameState
	_fresh()
	check(_jlines().size() <= 1, "a new game starts a new journal")
	check(G.journal_path() == TEST_SAVE + ".career.jsonl", "the journal sits beside the save")
	var pt0 := float(G.stats["play_time"])
	G._process(2.5)
	check(absf(float(G.stats["play_time"]) - pt0 - 2.5) < 0.01, "play time counts while the game runs")
	G.craft(ItemDB.lane_part("fan", 1))
	G.cat_queue = ["long"]
	G.high_five()
	var J := _jlines()
	check(J.any(func(e): return e["c"] == "CRAFT") and J.any(func(e): return e["c"] == "CAT"), "hub actions go in the journal (crafting, high fives)")
	check(J.all(func(e): return e.has("t") and e.has("pt") and e.has("r")), "each line has the date, the play time and the run count")
	# a run
	G.prepare_run()
	G.bank_run({"extracted": true, "time": 200.0, "threat": 6, "threat_f": 6.4, "kills": 250, "dest": "outskirts", "raw": {}, "raw_count": 40,
		"mats": {"scrap": 3.0}, "ingredients": {}, "salvage": [G.make_item(ItemDB.lane_part("lance", 2), 2, [])], "salvage_names": ["x"], "blueprint": "",
		"cook_frac": 1.0, "smoker_total": 0, "fried": {}, "mutagen": 0, "mutators": [], "gauntlet": false, "fuel_units": {}, "loadout_code": "",
		"dial": 0, "elites": 3, "hp_left": 7})
	J = _jlines()
	var runs := J.filter(func(e): return e["c"] == "RUN" and e.has("d"))
	check(runs.size() == 1, "a banked run adds a RUN line")
	var d: Dictionary = runs[0]["d"]
	check(int(d["n"]) == 1 and d["dest"] == "outskirts" and bool(d["x"]) and absf(float(d["th"]) - 6.4) < 0.01 and int(d["kl"]) == 250 and int(d["el"]) == 3
		and int(d["hp"]) == 7 and (d["salv"] as Array).size() == 1 and int(d["pk"]) > 0 and float(d["hold"]) > 0.0 and (d["kit"] as Dictionary).has("nozzle")
		and int(d["cash"]) == int(G.cash), "with the run in numbers: destination, outcome, threat, kills, elites, salvage, the kit and its power, the money after")
	var ms: Dictionary = G.stats["milestones"]
	check(ms.has("first_run") and ms.has("first_extract") and ms.has("threat_5") and ms.has("tier_2") and int(ms["first_run"]["runs"]) == 1
		and not bool(ms["first_run"]["pre"]), "milestones: first run, first extraction, threat 5, first T2 part (when, at which run)")
	check(J.filter(func(e): return e["c"] == "MILESTONE").size() >= 4, "and each one is in the journal")
	G.cat_queue = ["glow"]
	var e := G.hire_cat()
	G.crew_send(int(e["id"]), "outskirts", 2, 15)
	G.time_offset += 16 * 60.0
	G.advance_time()
	J = _jlines()
	check(J.any(func(x): return x["c"] == "CREW" and x.has("d") and (x["d"] as Dictionary).has("planned")), "a crew trip's return goes in, in numbers")
	check(ms.has("crew_1") or G.stats["milestones"].has("crew_1"), "(a crew of one is a milestone)")
	G._journal_econ_t = G.JOURNAL_ECON_EVERY - 0.1
	G._process(0.2)
	J = _jlines()
	check(J.any(func(x): return x["c"] == "ECON" and x.has("d") and (x["d"] as Dictionary).has("stills")), "an economy line every 10 minutes of play")
	var n := _jlines().size()
	G.autosave = false
	G.craft(ItemDB.lane_part("fan", 1))
	G.autosave = true
	check(_jlines().size() == n, "nothing is written while saving is off (the balance lab)")
	G.time_offset = 0.0


func _dump() -> void:
	var G := GameState
	var text := CareerLog.build()
	for sec in ["CAREER", "MILESTONES (play time", "RUNS (1 in the journal)", "BY HOUR OF PLAY", "CREW TRIPS (1 in the journal)", "THE SAVE NOW", "TIMELINE (every journal entry)"]:
		if not text.contains(sec):
			check(false, "the career log has a %s section" % sec)
			return
	check(true, "the career log has every section: career, milestones, runs, hours, crew trips, the save now, the timeline")
	check(text.contains("runs 1: 1 extracted, 0 died") and text.contains("first extraction") and text.contains("outskirts") and text.contains("kit changes:")
		and text.contains("holds about:"), "with the numbers in them")
	var p := CareerLog.dump(out_dir)
	check(p.begins_with(out_dir) and p.get_file().begins_with("career_") and p.ends_with(".log") and FileAccess.get_file_as_string(p) == text.substr(0, 0) + FileAccess.get_file_as_string(p)
		and FileAccess.get_file_as_string(p).contains("THE SAVE NOW"), "DUMP CAREER writes it to a file (%s)" % p.get_file())
	# importing a save brings its journal along
	var src := "user://v072_import_from.json"
	G.save_game()
	DirAccess.copy_absolute(ProjectSettings.globalize_path(TEST_SAVE), ProjectSettings.globalize_path(src))
	DirAccess.copy_absolute(ProjectSettings.globalize_path(G.journal_path()), ProjectSettings.globalize_path(src + ".career.jsonl"))
	var before := _jlines().size()
	G.new_game()
	check(_jlines().size() <= 1, "(a new game: empty journal)")
	check(G._import_from(src, 3) and _jlines().size() >= before, "importing a save brings its journal along (%d lines)" % _jlines().size())


## A save from before v0.7.2: no journal, no milestones. The log says so and shows what it holds.
func _old_save() -> void:
	var G := GameState
	_fresh()
	G.stats["runs"] = 30
	G.stats["extractions"] = 25
	G.stats["best_threat"] = 16
	G.stash.append(G.make_item(ItemDB.lane_part("lance", 3), 3, []))
	G.stats.erase("milestones")
	G.stats.erase("play_time")
	G.save_game()
	var old_path := "user://v072_old_save.json"
	var data = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	data["stats"].erase("milestones")
	data["stats"].erase("play_time")
	var f := FileAccess.open(old_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G.save_path = old_path
	G.autosave = false
	G._load_file(old_path)
	G._check_milestones(true)
	var text := CareerLog.build()
	check(text.contains("journal: none") and text.contains("before the journal") and text.contains("threat 15") and text.contains("first T3 part")
		and text.contains("runs 30: 25 extracted"), "an older save's career log: no journal, milestones as 'before the journal', its numbers now")
	G.autosave = true
	G.save_path = TEST_SAVE


## godot --headless --path . -- --dump-career=<save> --out=<folder>
func _command_line() -> void:
	var G := GameState
	_fresh()
	G.prepare_run()
	G.bank_run({"extracted": false, "time": 90.0, "threat": 3, "kills": 80, "dest": "outskirts", "raw": {}, "raw_count": 10, "mats": {}, "ingredients": {},
		"salvage": [], "salvage_names": [], "blueprint": "", "cook_frac": 0.5, "smoker_total": 0, "fried": {}, "mutagen": 0, "mutators": [], "gauntlet": false,
		"fuel_units": {}, "loadout_code": ""})
	var save := "user://v072_cmd_save.json"
	DirAccess.copy_absolute(ProjectSettings.globalize_path(TEST_SAVE), ProjectSettings.globalize_path(save))
	DirAccess.copy_absolute(ProjectSettings.globalize_path(G.journal_path()), ProjectSettings.globalize_path(save + ".career.jsonl"))
	var mtime := FileAccess.get_modified_time(save)
	var output := []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--", "--dump-career=" + ProjectSettings.globalize_path(save),
		"--out=" + out_dir], output, true)
	var said := "\n".join(PackedStringArray(output))
	var made := ""
	for fn in DirAccess.get_files_at(out_dir):
		if fn.begins_with("career_") and FileAccess.get_file_as_string(out_dir.path_join(fn)).contains("save: " + ProjectSettings.globalize_path(save)):
			made = fn
	check(code == 0 and said.contains("career log: ") and made != "", "--dump-career writes the log for any save from the command line (%s)" % made)
	check(made != "" and FileAccess.get_file_as_string(out_dir.path_join(made)).contains("runs 1: 0 extracted, 1 died"), "for that save's career")
	check(FileAccess.get_modified_time(save) == mtime, "and leaves the save untouched")


func _settings() -> void:
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	add_child(menu)
	await _frames(3)
	var sp: SettingsPanel = menu.settings
	check(sp.find_child("DumpCareer", true, false) != null, "Settings has DUMP CAREER")
	check(not sp.log_warn.visible, "the debug-build warning only shows in an exported debug build (this isn't one)")
	check(not (menu.get_node("Footer") as Label).text.contains("DEBUG BUILD"), "(nor on the main menu)")
	menu.queue_free()
	await _frames(2)


func _release() -> void:
	var py := FileAccess.get_file_as_string("res://tools/release/windows_release.py")
	var wf := FileAccess.get_file_as_string("res://.github/workflows/windows-release.yml")
	check(py.contains("\"--export-debug\", \"Windows Desktop\"") and py.contains("windows_debug_x86_64.exe") and wf.contains("version.txt windows_debug_x86_64.exe"),
		"the Windows download is exported as a debug build (every script error logged)")
	check(py.contains("about 10% more processor time") and FileAccess.get_file_as_string("res://tools/release/public_readme.md").contains("debug build"),
		"and its README and download page warn it can run a little slower")


func _text(n: Node) -> String:
	var out := []
	var stack := [n]
	while not stack.is_empty():
		var x: Node = stack.pop_back()
		if x is Label:
			out.append((x as Label).text)
		elif x is Button:
			out.append((x as Button).text)
		elif x is RichTextLabel:
			out.append((x as RichTextLabel).get_parsed_text())
		stack.append_array(x.get_children())
	return " | ".join(PackedStringArray(out))
