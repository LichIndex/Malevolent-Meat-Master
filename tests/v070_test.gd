extends Node
## v0.7.0 checks (no display needed): the build's identity and the cat crew: hiring off the
## counter, one fighter per part, a cat's kit and how far it holds, expeditions (offline, failed,
## recalled), coat perks, the loot filter, saving, and the CREW tab.
##   godot --headless --path . res://tests/v070_test.tscn

const TEST_SAVE := "user://v070_test_save.json"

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
	GameState.save_path = TEST_SAVE
	GameState.new_game()
	_identity()
	_hiring()
	_exclusive()
	_kit()
	_model()
	_fill()
	_expeditions()
	_fail_and_recall()
	_perks()
	_filter()
	_saving()
	await _ui()
	GameState.time_offset = 0.0
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _fresh() -> void:
	var G := GameState
	G.time_offset = 0.0
	G.new_game()
	G.cash = 1000000
	G.stats["best_threat"] = 12
	G.cat_queue = ["tuxedo", "long", "short", "glow", "radiant"]


func _part(lane: String, tier: int, q := 2) -> Dictionary:
	var it := GameState.make_item(ItemDB.lane_part(lane, tier), q, [])
	GameState.stash.append(it)
	return it


func _identity() -> void:
	# (v0.7.1 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v070", "MalevolentMeatMaster_v071", "MalevolentMeatMaster_v072", "MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


# ----------------------------------------------------------------------- hiring
func _hiring() -> void:
	var G := GameState
	_fresh()
	check(G.crew.is_empty() and G.crew_hire_cost() == {"cash": 300}, "a new game has no crew; the first hire costs 300 Sprinkles")
	var cash0 := G.cash
	var e := G.hire_cat()
	check(not e.is_empty() and e["coat"] == "tuxedo" and G.cat_queue[0] == "long" and G.cash == cash0 - 300,
		"HIRE takes the cat at the front of the counter's line and pays for it")
	check(String(e["name"]) in WorldDB.CREW_NAMES and e["equipped"].is_empty() and e["tanks"].size() == 1 and e["tanks"][0]["fuel"] == "fuel_lard",
		"a new hire has a name, no parts (bare paws) and Lard in its one tank (%s)" % e["name"])
	check(G.crew_hire_cost() == {"cash": 2000}, "the second hire costs 2,000")
	var e2 := G.hire_cat()
	var e3 := G.hire_cat()
	check(G.crew.size() == 3 and G.crew_hire_cost().is_empty() and not G.can_hire() and G.hire_cat().is_empty(), "three cats is a full crew")
	check(e["name"] != e2["name"] and e2["name"] != e3["name"] and e["name"] != e3["name"] and int(e3["id"]) == 3, "every cat gets its own name and id")
	check(WorldDB.CREW_PERKS.size() == WorldDB.CATS.size() and WorldDB.CATS.keys().all(func(c): return WorldDB.CREW_PERKS.has(c)), "every coat has a knack")
	_fresh()
	G.cash = 100
	check(not G.can_hire() and G.hire_cat().is_empty() and G.cat_queue.size() == 5, "no hire without the Sprinkles")
	G.cash = 100000
	G.cat_queue = []
	check(not G.can_hire() and G.hire_cat().is_empty(), "nor without a cat on the counter")


# ----------------------------------------------------------------------- one fighter per part
func _exclusive() -> void:
	var G := GameState
	_fresh()
	var e := G.hire_cat()
	var e2 := G.hire_cat()
	var id := int(e["id"])
	var id2 := int(e2["id"])
	var lance := _part("lance", 3)
	var uid := int(lance["uid"])
	var my_nozzle := int(G.equipped["nozzle"])
	check(G.crew_assign(id, uid) and int(G.crew_of(uid)["id"]) == id and int(e["equipped"]["nozzle"]) == uid, "a free part goes on a cat")
	check(not G.can_scrap(lance) and not G.mass_scrap_ok(lance) and G.scrap(uid) == 0 and not G.find_item(uid).is_empty(), "a part a cat wears can't be scrapped")
	check(int(G.scrap_many([uid])["skipped"]) == 1 and not G.find_item(uid).is_empty(), "or mass-scrapped")
	check(not G.crew_free_parts("nozzle").any(func(x): return int(x["uid"]) == uid or int(x["uid"]) == my_nozzle), "nor is it free for anyone else (and neither is yours)")
	check(not G.crew_assign(id2, my_nozzle) and G.crew_of(my_nozzle).is_empty(), "a cat can't take a part you wear")
	check(G.crew_assign(id2, uid) and int(G.crew_of(uid)["id"]) == id2 and not e["equipped"].has("nozzle"), "a part on a cat at home moves to another cat at home")
	G.equip(uid)
	check(G.is_equipped(uid) and G.crew_of(uid).is_empty() and not e2["equipped"].has("nozzle"), "equipping it yourself takes it off a cat at home")
	G.equip(my_nozzle)
	check(G.crew_assign(id, uid), "(back on the first cat)")
	G.loadouts = []
	G.equip(uid)
	G.save_loadout("with the lance")
	G.equip(my_nozzle)
	G.crew_assign(id, uid)
	check(G.crew_send(id, "outskirts", 3, 15) and G.crew_away(e), "the cat heads out wearing it")
	G.equip(uid)
	check(not G.is_equipped(uid) and int(G.equipped["nozzle"]) == my_nozzle and G.part_out(uid), "a part out on an expedition can't be equipped")
	var missing := G.apply_loadout(0)
	check(missing.has("nozzle") and int(G.equipped["nozzle"]) == my_nozzle,
		"a saved loadout skips the parts that are out (%s)" % str(missing))
	check(not G.crew_assign(id2, uid) and int(G.crew_of(uid)["id"]) == id, "another cat can't take it either")
	var cash0 := G.cash
	var q0 := int(lance["quality"])
	check(not G.upgrade_quality(uid) and not G.reroll_affix(uid, 0) and int(lance["quality"]) == q0 and G.cash == cash0, "and it can't be refined while it's out")
	G.crew_unassign(id, "nozzle")
	G.crew_strip(id)
	check(int(e["equipped"].get("nozzle", 0)) == uid and not G.dismiss_crew(id), "the kit of a cat that's out is locked, and it can't be let go")
	G.crew_recall(id)
	check(not G.crew_away(e) and int(G.crew_of(uid)["id"]) == id, "back home it still wears them")
	G.crew_strip(id)
	check(e["equipped"].is_empty() and G.crew_of(uid).is_empty() and not G.find_item(uid).is_empty(), "TAKE ALL OFF puts them back in the stash, free")
	G.crew_assign(id2, uid)
	check(G.dismiss_crew(id2) and G.find_crew(id2).is_empty() and G.crew_of(uid).is_empty() and not G.find_item(uid).is_empty(), "a cat let go leaves its parts in the stash")


# ----------------------------------------------------------------------- a cat's kit
func _kit() -> void:
	var G := GameState
	_fresh()
	var e := G.hire_cat()
	var id := int(e["id"])
	var eq_ref := G.equipped
	var tk_ref := G.tanks
	var before := [G.equipped.duplicate(), G.tanks.duplicate(true), G.armor_id]
	var lo := G.crew_loadout(e)
	check(is_same(G.equipped, eq_ref) and is_same(G.tanks, tk_ref) and [G.equipped, G.tanks, G.armor_id] == before, "working out a cat's kit leaves yours alone")
	var starter := G.hold_for_power(G.kit_power(G.compute_loadout()), "outskirts")
	var bare := G.crew_hold(e, "outskirts")
	check(absf(bare - starter) < 0.5 and bare > 4.0, "a bare-pawed cat holds about what the starter kit does (%.1f vs %.1f)" % [bare, starter])
	var f0 := G.kit_factors(lo)
	G.crew_assign(id, int(_part("heatsink", 3)["uid"]))
	var f1 := G.kit_factors(G.crew_loadout(e))
	var h1 := G.crew_hold(e, "outskirts")
	check(float(f1["duty"]) > float(f0["duty"]) and h1 > bare, "a shroud lets it fire longer, and it holds more (%.0f%% -> %.0f%%)" % [float(f0["duty"]) * 100, float(f1["duty"]) * 100])
	G.crew_assign(id, int(_part("lance", 3)["uid"]))
	var f2 := G.kit_factors(G.crew_loadout(e))
	var h2 := G.crew_hold(e, "outskirts")
	check(float(f2["reach"]) > float(f1["reach"]) and h2 > h1, "a long nozzle adds reach (x%.2f -> x%.2f)" % [float(f1["reach"]), float(f2["reach"])])
	G.plots[1]["open"] = true
	G.plots[1]["fuel"] = "fuel_thermite"
	G.plots[1]["level"] = 1
	G.crew_assign(id, int(_part("rack", 3)["uid"]))
	check(e["tanks"].size() >= 2 and G.crew_mounts(e) == e["tanks"].size(), "a bigger chassis gives the cat more mounts (%d)" % e["tanks"].size())
	G.crew_set_fuel(id, 1, "fuel_thermite")
	var f3 := G.kit_factors(G.crew_loadout(e))
	var h3 := G.crew_hold(e, "outskirts")
	check(float(f3["mix"]) > float(f2["mix"]) + 0.2 and float(f3["fuel"]) >= float(f2["fuel"]) and h3 > h2, "a second fuel that melts armor raises the fuel mix (x%.2f -> x%.2f)" % [float(f2["mix"]), float(f3["mix"])])
	var h_before := h3
	for i in 2:                          # stills to match the gear (the crew shares your fuel)
		G.plots[i]["level"] = 6
		G.plots[i]["tank_level"] = 6
	for lane in ["gusher", "booster", "smoulder", "distiller"]:
		G.crew_assign(id, int(_part(lane, 3)["uid"]))
	var h4 := G.crew_hold(e, "outskirts")
	check(h4 > h_before + 2.0, "a full T3 kit holds a lot more than a bare one (%.1f -> %.1f)" % [bare, h4])
	check([G.equipped, G.tanks, G.armor_id] == before, "and none of it touched your own kit")


# ----------------------------------------------------------------------- the fitted model
func _model() -> void:
	var G := GameState
	_fresh()
	# kit powers and holds of the balance lab's ladder kits (see BALANCE_REPORT.md): the S0
	# starter held 5.3 in the lab, S1 12.0, S3 15.7, S5 23.3
	var want := {22.63: 5.8, 466.2: 11.9, 1729.6: 15.3, 31560.0: 22.8}
	var ok := true
	var got := []
	var keep := [Balance.TUNE_TOUGH, Balance.TUNE_DENSITY]
	Balance.TUNE_TOUGH = 1.0 / Balance.BASE_TOUGH         # (v0.9.10: the lab measured these at v0.9.9's toughness and density)
	Balance.TUNE_DENSITY = 1.0 / Balance.BASE_DENSITY
	for p in want:
		var h := G.hold_for_power(p, "outskirts")
		got.append(snappedf(h, 0.1))
		if absf(h - float(want[p])) > 0.15:
			ok = false
	Balance.TUNE_TOUGH = keep[0]
	Balance.TUNE_DENSITY = keep[1]
	check(ok, "the fitted model gives the lab's holds for the ladder kits %s" % str(got))
	check(G.hold_for_power(1000.0, "outskirts") < G.hold_for_power(2000.0, "outskirts") and G.hold_for_power(0.0, "outskirts") == 0.0, "more power holds more")
	G.set_dial("outskirts", 3)
	check(absf(G.hold_for_power(1000.0, "outskirts") - (func(): G.set_dial("outskirts", 0); return G.hold_for_power(1000.0, "outskirts")).call()) < 0.001,
		"the crew fights at the base rate (your heat dial doesn't count)")
	check(absf(G.crew_odds(10.0, 10.0) - 0.5) < 0.001 and G.crew_odds(10.0, 8.0) > 0.89 and G.crew_odds(10.0, 13.0) < 0.05,
		"odds: even at the threat it holds, about 90% two levels under")
	check(G.crew_odds(100.0, 0.0) == Balance.CREW_ODDS_MAX and G.crew_odds(0.0, 50.0) == Balance.CREW_ODDS_MIN, "never quite certain either way")
	check(G.crew_pace(10.0, 4.0) > G.crew_pace(10.0, 10.0) and G.crew_pace(10.0, 14.0) == Balance.CREW_PACE_MIN, "an easy fight goes faster, a hard one slower")
	var k := []
	for m in Balance.CREW_TRIP_MINUTES:
		k.append(G.crew_trip_kills(10.0, 8.0, m))
	check(k[0] < k[1] and k[1] < k[2] and k[2] < k[3] and float(k[3]) / k[0] < 32.0 * 0.6, "longer trips bring more, but less a minute %s" % str(k))
	check(G.crew_safe_threat(10.0) == 8 and G.crew_odds(10.0, 8) >= 0.85 and G.crew_odds(10.0, 9) < 0.85, "SAFE picks the highest threat with 85% odds or better")


# ----------------------------------------------------------------------- BEST FREE PARTS
func _fill() -> void:
	var G := GameState
	_fresh()
	var e := G.hire_cat()
	var e2 := G.hire_cat()
	var t2 := _part("lance", 2)
	var t3 := _part("lance", 3)
	var t1 := _part("lance", 1)
	var sh := _part("heatsink", 2)
	G.crew_assign(int(e2["id"]), int(t3["uid"]))
	var n := G.crew_fill(int(e["id"]))
	check(int(e["equipped"].get("nozzle", 0)) == int(t2["uid"]) and int(e["equipped"].get("shroud", 0)) == int(sh["uid"]),
		"BEST FREE PARTS takes the best free part for each slot (the T3 another cat wears isn't free)")
	var mine := []
	for s in G.equipped:
		mine.append(int(G.equipped[s]))
	check(not e["equipped"].values().any(func(u): return mine.has(int(u))) and int(G.crew_of(int(t3["uid"]))["id"]) == int(e2["id"]), "and never yours or another cat's")
	check(n >= 2, "(%d parts)" % n)
	check(G.crew_fill(int(e["id"])) == 0 and G.crew_free_parts("nozzle").has(t1), "a second press finds nothing better")


# ----------------------------------------------------------------------- expeditions
func _expeditions() -> void:
	var G := GameState
	_fresh()
	var e := G.hire_cat()
	var id := int(e["id"])
	check(not G.crew_send(id, "glow_crater", 3, 60), "only to destinations you've opened")
	check(not G.crew_send(id, "outskirts", 3, 30), "only for one of the set lengths")
	check(G.crew_send(id, "outskirts", 50, 60) and int(e["trip"]["threat"]) == 12, "no deeper than you've been yourself (threat 12)")
	G.crew_recall(id)
	G.time_offset += 3600.0
	G.advance_time()
	var hold := G.crew_hold(e, "outskirts")
	check(G.crew_send(id, "outskirts", 4, 60), "send it to the Outskirts at threat 4 for an hour")
	var tr: Dictionary = e["trip"]
	check(absf(float(tr["end"]) - float(tr["start"]) - 3600.0) < 0.01 and absf(float(tr["odds"]) - G.crew_odds(hold, 4)) < 0.001
		and int(tr["kills"]) == G.crew_trip_kills(hold, 4, 60), "the trip's end, odds and kills are set when it leaves")
	check(not G.crew_send(id, "outskirts", 4, 60), "a cat that's out can't be sent again")
	var kills0 := int(G.stats["kills"])
	var best0 := int(G.stats["best_threat"])
	var raw0 := G.raw_count()
	var smoker0 := G.smoker.duplicate(true)
	var runs0 := int(G.stats["runs"])
	G.last_tick = G.now()
	G.time_offset += 1800.0
	G.advance_time()
	check(G.crew_away(e) and absf(G.crew_trip_progress(e) - 0.5) < 0.01, "half way through it's still out")
	G.time_offset += 1900.0
	G.advance_time()
	var rep: Dictionary = e["report"]
	check(not G.crew_away(e) and not rep.is_empty() and int(e["trips"]) == 2, "it comes home on its own when the time's up (offline too)")
	check(int(rep["kills"]) > 0 and G.raw_count() == raw0 + int(rep["cuts"]) and int(rep["cuts"]) > 0, "the haul is banked: %s" % G.crew_report_text(rep))
	check(int(G.stats["kills"]) == kills0 and int(G.stats["best_threat"]) == best0 and int(G.stats["runs"]) == runs0 and G.smoker == smoker0,
		"a crew trip leaves your stats, best threat and the smoker alone")
	check(not bool(rep["seen"]) and G.crew_unseen() == 1, "its report is new")
	var news := G.crew_news()
	check(news.size() == 1 and G.crew_news().is_empty(), "the Smokehouse toasts it once")
	G.crew_mark_seen(id)
	check(G.crew_unseen() == 0, "and looking at it marks it read")
	# the outcome is settled when it leaves
	var a := {"coat": "long", "trip": {"dest": "outskirts", "threat": 6, "minutes": 60, "start": 0.0, "end": 3600.0, "hold": 8.0, "odds": 0.5, "kills": 300, "seed": 4242},
			  "trips": 0, "kills": 0, "report": {}, "rest_until": 0.0}
	var b := a.duplicate(true)
	G._resolve_trip(a, 3600.0)
	G._resolve_trip(b, 3600.0)
	check(a["report"]["ok"] == b["report"]["ok"] and int(a["report"]["kills"]) == int(b["report"]["kills"]) and int(a["report"]["cuts"]) == int(b["report"]["cuts"]),
		"the same trip always ends the same way (no reloading for a better roll)")


func _fail_and_recall() -> void:
	var G := GameState
	_fresh()
	var e := G.hire_cat()
	var id := int(e["id"])
	G.crew_send(id, "outskirts", 3, 240)
	e["trip"]["odds"] = 0.0
	var planned := int(e["trip"]["kills"])
	var end := float(e["trip"]["end"])
	G.time_offset += 4 * 3600.0 + 5.0
	G.advance_time()
	var rep: Dictionary = e["report"]
	check(not bool(rep["ok"]) and int(rep["kills"]) >= int(planned * Balance.CREW_FAIL_HAUL_MIN) - 1 and int(rep["kills"]) <= int(ceil(planned * Balance.CREW_FAIL_HAUL_MAX)) + 1,
		"a trip that goes wrong brings back 20-60%% of the haul (%d of %d)" % [int(rep["kills"]), planned])
	check(absf(float(e["rest_until"]) - (end + 0.25 * 240 * 60.0)) < 1.0 and G.crew_status(e) == "resting", "and the cat rests a quarter of the trip (an hour)")
	check(not G.crew_send(id, "outskirts", 3, 15), "a resting cat can't go out")
	G.time_offset += 3600.0
	check(G.crew_status(e) == "home" and G.crew_send(id, "outskirts", 3, 15), "rested, it can")
	G.crew_recall(id)
	_fresh()
	e = G.hire_cat()
	id = int(e["id"])
	G.crew_send(id, "outskirts", 2, 240)
	e["trip"]["odds"] = 1.0
	planned = int(e["trip"]["kills"])
	G.time_offset += 3600.0
	check(G.crew_recall(id) and not G.crew_away(e), "RECALL brings it home now")
	rep = e["report"]
	check(bool(rep["recalled"]) and bool(rep["ok"]) and absf(int(rep["kills"]) - planned * 0.25) <= 2.0, "with what it had so far (%d of %d after a quarter)" % [int(rep["kills"]), planned])
	G.crew_send(id, "outskirts", 2, 15)
	check(G.crew_rest_left(e) == 0.0 and G.crew_away(e), "a clean trip needs no rest")


# ----------------------------------------------------------------------- coat perks
func _perks() -> void:
	var G := GameState
	_fresh()
	var hauls := {}
	for coat in WorldDB.CATS:
		var r := RandomNumberGenerator.new()
		r.seed = 777
		hauls[coat] = G.crew_haul(coat, "outskirts", 12, 6000, r)
	var cuts := func(h): return h["raw"].values().reduce(func(a, b): return a + int(b), 0)
	var mat := func(h, m): return float(h["mats"].get(m, 0.0))
	var ings := func(h): return h["ingredients"].values().reduce(func(a, b): return a + int(b), 0)
	var rares := func(h):
		var n := 0
		for k in h["ingredients"]:
			if WorldDB.INGREDIENTS[k].get("rare", false):
				n += int(h["ingredients"][k])
		return n
	var sets := func(h): return h["salvage"].filter(func(it): return G.item_set(it) != "").size()
	var base: Dictionary = hauls["short"]
	check(float(cuts.call(hauls["long"])) > 1.15 * cuts.call(base), "long-haired: more meat (%d vs %d cuts)" % [cuts.call(hauls["long"]), cuts.call(base)])
	check(mat.call(hauls["short"], "scrap") > 1.3 * mat.call(hauls["long"], "scrap") and mat.call(hauls["glow"], "chem") > 1.3 * mat.call(hauls["long"], "chem")
		and mat.call(hauls["mutant"], "bits") > 1.3 * mat.call(hauls["long"], "bits"), "short-haired, glowing and mutant cats: +50% of their material")
	check(float(ings.call(hauls["hairless"])) > 1.6 * ings.call(hauls["long"]), "hairless: twice the ingredients (%d vs %d)" % [ings.call(hauls["hairless"]), ings.call(hauls["long"])])
	check(rares.call(hauls["calico"]) > 0 and rares.call(hauls["long"]) == 0, "calico: rare ingredients (%d)" % rares.call(hauls["calico"]))
	check(float(sets.call(hauls["tuxedo"])) > 1.4 * sets.call(hauls["long"]), "tuxedo: more set pieces (%d vs %d)" % [sets.call(hauls["tuxedo"]), sets.call(hauls["long"])])
	check(int(hauls["radiant"]["mutagen"]) > 0 and int(hauls["long"]["mutagen"]) == 0, "radiant: Mutagen from elites below threat 15 (%d)" % int(hauls["radiant"]["mutagen"]))
	var h: Dictionary = hauls["long"]
	check(int(h["elites"]) > 0 and h["salvage"].size() > 10 and h["mats"].size() == 3, "a haul has elites, salvage and every material (%d elites, %d crates)" % [int(h["elites"]), h["salvage"].size()])


# ----------------------------------------------------------------------- the loot filter
func _filter() -> void:
	var G := GameState
	_fresh()
	G.set_loot_filter("on", true)
	G.set_loot_filter("tiers", [4])
	G.set_loot_filter("keep_sets", false)
	var r := RandomNumberGenerator.new()
	r.seed = 99
	var haul := G.crew_haul("long", "outskirts", 12, 4000, r)
	var n: int = haul["salvage"].size()
	var stash0 := G.stash.size()
	var rep := G._bank_crew_haul(haul, 12)
	check(n > 0 and int(rep["filtered"]) + rep["kept"].size() == n and G.stash.size() == stash0 + rep["kept"].size() and int(rep["filtered"]) > 0,
		"crew salvage goes through your loot filter (%d kept, %d scrapped)" % [rep["kept"].size(), int(rep["filtered"])])
	G.reset_loot_filter()
	G.set_loot_filter("on", false)


# ----------------------------------------------------------------------- saving
func _saving() -> void:
	var G := GameState
	_fresh()
	var e := G.hire_cat()
	var e2 := G.hire_cat()
	var lance := _part("lance", 3)
	G.crew_assign(int(e["id"]), int(lance["uid"]))
	G.crew_send(int(e2["id"]), "outskirts", 3, 240)
	var end := float(e2["trip"]["end"])
	G.save_game()
	G._reset_state()
	check(G.crew.is_empty(), "(a fresh state in between)")
	check(G.load_game() and G.crew.size() == 2, "the crew is saved and loaded")
	var a := G.find_crew(int(e["id"]))
	var b := G.find_crew(int(e2["id"]))
	check(a["name"] == e["name"] and a["coat"] == e["coat"] and int(a["equipped"]["nozzle"]) == int(lance["uid"]),
		"with its kit")
	check(G.crew_away(b) and absf(float(b["trip"]["end"]) - end) < 0.01 and G.next_crew_id == 3, "and its trip")
	# a broken save: a part on you and a cat, one on two cats, one that's gone
	var mine := int(G.equipped["line"])
	var raw := [
		{"id": 7, "name": "A", "coat": "long", "equipped": {"line": mine, "nozzle": int(lance["uid"]), "pump": 99999}, "tanks": [{"fuel": "fuel_lard"}]},
		{"id": 7, "name": "B", "coat": "nonsense", "equipped": {"nozzle": int(lance["uid"])}, "tanks": "bad", "trip": {"dest": "nowhere"}},
		"junk", {"id": 9, "name": "C", "coat": "glow"}, {"id": 10, "name": "D", "coat": "glow"}]
	var out := G._sanitize_crew(raw)
	check(out.size() == 3 and not out[0]["equipped"].has("line") and not out[0]["equipped"].has("pump") and int(out[0]["equipped"]["nozzle"]) == int(lance["uid"])
		and out[1]["equipped"].is_empty() and out[1]["coat"] == "short" and out[1]["trip"].is_empty() and int(out[1]["id"]) != 7,
		"a broken save loads with every part on one fighter, at most three cats, unique ids")


# ----------------------------------------------------------------------- the CREW tab
func _ui() -> void:
	var G := GameState
	_fresh()
	G.save_path = TEST_SAVE
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_CREW)
	await _frames(2)
	var tab: CrewTab = hub.crew_tab
	check(tab._cards.get_child_count() == Balance.CREW_MAX and _text(tab._side).contains("THE CAT CREW"), "an empty crew: open spots and how hiring works")
	var hire: Button = hub.cat_panel._hire
	check(hire.text.contains("HIRE") and hire.text.contains(UITheme.money(300)) and not hire.disabled and hire.tooltip_text.contains(WorldDB.CREW_PERKS["tuxedo"]["text"]),
		"the cat counter's HIRE button shows the price and the cat's knack")
	hire.pressed.emit()
	await _frames(3)
	var e: Dictionary = G.crew[0]
	check(G.crew.size() == 1 and tab.sel_id == int(e["id"]), "HIRE adds the cat to the crew and the tab selects it")
	var rows := 0
	for c in tab._kit.get_children():
		if c is ItemRow:
			rows += 1
	check(rows == ItemDB.SLOTS.size() and (tab._kit.get_node("kit_nozzle") as ItemRow).name_label.text == "BARE PAWS", "the kit lists every slot (bare paws)")
	var lance := _part("lance", 3)
	G.changed.emit()
	await _frames(2)
	tab._pick({"slot": "nozzle"})
	await _frames(2)
	var row := tab._side.get_node_or_null("free_%d" % int(lance["uid"]))
	check(row != null and row.tooltip_text.contains("holds threat"), "the nozzle picker lists free nozzles, with what each does to the threat it holds")
	var eq_before: Dictionary = e["equipped"].duplicate()
	check(e["equipped"] == eq_before, "(trying them on in the tip changes nothing)")
	row.pressed.emit()
	await _frames(3)
	check(int(e["equipped"].get("nozzle", 0)) == int(lance["uid"]), "clicking one puts it on")
	tab._pick({})
	await _frames(2)
	var send: Button = tab._side.get_node_or_null("send")
	check(send != null and not send.disabled and _text(tab._side).contains("ODDS OF A CLEAN TRIP") and _text(tab._side).contains("HOLDS ABOUT THREAT"),
		"the planner shows the odds, the threat it holds and a SEND button")
	(tab._side.find_child("len_15", true, false) as Button).pressed.emit()
	await _frames(2)
	send = tab._side.get_node("send")
	check(send.text.contains("15M"), "the length chips set the trip (%s)" % send.text)
	send.pressed.emit()
	await _frames(3)
	check(G.crew_away(e) and tab._side.get_node_or_null("recall") != null and _text(tab._cards).contains("SMOKEHOUSE OUTSKIRTS · 1") and _text(tab._side).contains("BACK IN"),
		"SEND: the card counts down and RECALL appears")
	check((tab._kit.get_node("kit_nozzle") as ItemRow).disabled, "the kit is locked while it's out")
	# the loadout tab marks the part
	hub.show_tab(hub.TAB_LOADOUT)
	await _frames(2)
	var marked := false
	for c in hub.loadout_tab._stash.get_children():
		if c is ItemRow and (c as ItemRow).item_uid == int(lance["uid"]):
			marked = (c as ItemRow).marker_ids().has("crew") and (c as ItemRow).tooltip_text.contains("Out with")
	check(marked, "the stash marks a part that's out with a cat")
	G.time_offset += 16 * 60.0
	G.advance_time()
	await _frames(3)
	check(hub._tabs.get_tab_title(hub.TAB_CREW).begins_with("CREW (1)"), "a new report shows on the CREW tab's title (%s)" % hub._tabs.get_tab_title(hub.TAB_CREW))
	hub.show_tab(hub.TAB_CREW)
	await _frames(3)
	check(_text(tab._report).contains("LAST TRIP") and G.crew_unseen() == 0, "the tab shows the report and marks it read")
	await _frames(2)
	check(hub._tabs.get_tab_title(hub.TAB_CREW) == "CREW", "(the title goes back to CREW)")
	var dis: Button = tab._side.get_node("dismiss")
	dis.pressed.emit()
	await _frames(2)
	check(G.crew.size() == 1 and tab._side.get_node("dismiss").text.begins_with("CONFIRM"), "LET GO asks twice")
	(tab._side.get_node("dismiss") as Button).pressed.emit()
	await _frames(3)
	check(G.crew.is_empty() and not G.find_item(int(lance["uid"])).is_empty(), "and then the cat goes (its parts stay)")
	hub.queue_free()
	await _frames()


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
