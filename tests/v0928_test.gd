extends Node
## v0.9.28 checks (the climb): the build's identity; one rule a theme in the run (Plates, Radiation,
## Flood, Two fronts; E1); rival factions (kills cost the rival a share of the reputation, never a level;
## a faction at level 4 sells its rival's exotic blueprints at double favor; E2); the Map tab's lines;
## a fifth tier at best threat 24, crafted only (E3); the guide.
##   godot --headless --path . res://tests/v0928_test.tscn

const TEST_SAVE := "user://v0928_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	_identity()
	_rules_table()
	await _plates()
	await _radiation()
	await _flood()
	await _two_fronts()
	_rivals()
	_rival_exotics()
	_tier_five()
	await _map()
	_guide()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.28 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.27")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87"] and str(e[2]) == "meatmaster_v0927_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.27 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _rules_table() -> void:
	var rules := {}
	for th in WorldDB.THEME_ORDER:
		var t: Dictionary = WorldDB.THEMES[th]
		check(t.has("rule") and t.has("rule_name") and t.has("rule_desc") and String(t["rule"]) != "", "the %s theme has a rule (%s)" % [th, t.get("rule_name", "")])
		rules[String(t.get("rule", ""))] = true
	check(rules.size() == 4, "four rules, one each")
	check(WorldDB.rule_of("rust_flats") == "plates" and WorldDB.rule_of("glow_crater") == "radiation" and WorldDB.rule_of("sewer_delta") == "flood" and WorldDB.rule_of("outskirts") == "two_fronts" and WorldDB.rule_of("food_court") == "two_fronts", "every place takes its theme's rule")


var _run: RunController = null


func _start_run(dest: String, seed_v: int) -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.stats["best_threat"] = 12
	G.destination = dest
	RunController.sim = true
	RunController.sim_seed = seed_v
	RunController.sim_start_threat = 6.0
	_run = load("res://scenes/run.tscn").instantiate()
	add_child(_run)
	await _frames(1)


func _end_run() -> void:
	var old := _run
	_run = null
	old.queue_free()
	await _frames(2)
	GameState.in_run = false
	RunController.sim = false
	RunController.sim_seed = 0
	RunController.sim_start_threat = 0.0


func _spawn_pack(n: int) -> Array:
	_run.next_wave = []
	for i in n:
		_run.next_wave.append({"type": "shambler", "elite": false})
	var before := _run.enemies.size()
	_run._spawn_wave()
	return _run.enemies.slice(before)


func _plates() -> void:
	await _start_run("rust_flats", 928)
	check(_run.rule == "plates", "Rust Flats runs under Plates")
	_run.next_wave = [{"type": "scrapper", "elite": false}, {"type": "shambler", "elite": false}]
	var before := _run.enemies.size()
	_run._spawn_wave()
	var es: Array = _run.enemies.slice(before)
	var sc: Enemy = es[0]
	var sh: Enemy = es[1]
	var plain := Enemy.new()
	plain.setup("scrapper", _run.growth, _run.threat, 1.0, false, "", _run.jitter_rng)
	check(sc.plate and not sh.plate, "an armored mutant wears a plate; a fleshy one doesn't")
	check(is_equal_approx(sc.max_pools["armor"], plain.max_pools["armor"] * Balance.wave_tough(_run.threat) * Balance.toughness() * Balance.RULE_PLATE_ARMOR) and is_equal_approx(sc.pools["armor"], sc.max_pools["armor"]),
		"the plate is x%s armor (%.0f)" % [str(Balance.RULE_PLATE_ARMOR), sc.max_pools["armor"]])
	plain.free()
	var scrap0 := float(_run.mats["scrap"])
	sc.apply_burn(sc.pools["armor"] * 0.5, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	_run._rule_events(sc)
	check(not sc.plate_off and sc.stun <= 0.0 and _run.plates_broken == 0, "half the armor gone: the plate holds")
	sc.apply_burn(sc.pools["armor"] + 1.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	check(sc.plate_off and sc.plate_event, "armor to zero: the plate comes off")
	_run._rule_events(sc)
	check(not sc.plate_event and is_equal_approx(sc.stun, Balance.RULE_PLATE_STUN) and _run.plates_broken == 1, "the run sees it once: stunned %s s" % str(Balance.RULE_PLATE_STUN))
	check(is_equal_approx(float(_run.mats["scrap"]) - scrap0, Balance.RULE_PLATE_SCRAP * sc.loot_mult), "and %s Scrap Metal (x its loot share) drops" % str(Balance.RULE_PLATE_SCRAP))
	sc.apply_burn(5.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	_run._rule_events(sc)
	check(_run.plates_broken == 1, "a plate comes off once")
	await _end_run()
	await _start_run("outskirts", 929)
	var es2 := _spawn_pack(1)
	_run.next_wave = [{"type": "scrapper", "elite": false}]
	_run._spawn_wave()
	var sc2: Enemy = _run.enemies[_run.enemies.size() - 1]
	check(not sc2.plate, "no plates off the Armor maps")
	await _end_run()


func _radiation() -> void:
	await _start_run("glow_crater", 930)
	check(_run.rule == "radiation", "Glow Crater runs under Radiation")
	_run.next_wave = [{"type": "glowbag", "elite": false}]
	_run._spawn_wave()
	var g: Enemy = _run.enemies[_run.enemies.size() - 1]
	var th := _run.player.thrower
	th.heat = 0.0
	g.apply_burn(g.pools["shield"] * 0.5, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	_run._rule_events(g)
	check(is_zero_approx(th.heat) and _run.rad_jolts == 0, "a shield half down leaks nothing")
	g.apply_burn(g.pools["shield"] + 1.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	check(g.shield_event, "the shield pops")
	_run._rule_events(g)
	check(is_equal_approx(th.heat, th.heat_cap * Balance.RULE_RAD_HEAT) and _run.rad_jolts == 1 and not g.shield_event, "and the gun takes %d%% of its heat cap" % int(Balance.RULE_RAD_HEAT * 100.0))
	th.heat = th.heat_cap * 0.97
	g.pools["shield"] = 10.0
	g.apply_burn(20.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	_run._rule_events(g)
	check(is_equal_approx(th.heat, th.heat_cap), "a jolt never passes the cap")
	await _end_run()
	await _start_run("rust_flats", 931)
	_run.next_wave = [{"type": "glowbag", "elite": false}]
	_run._spawn_wave()
	var g2: Enemy = _run.enemies[_run.enemies.size() - 1]
	_run.player.thrower.heat = 0.0
	g2.apply_burn(g2.pools["shield"] + 1.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	_run._rule_events(g2)
	check(is_zero_approx(_run.player.thrower.heat) and _run.rad_jolts == 0, "no radiation off the Shield maps")
	await _end_run()


func _flood() -> void:
	await _start_run("sewer_delta", 932)
	check(_run.rule == "flood", "Sewer Delta runs under Flood")
	var tight := true
	var lanes := {}
	for w in 8:
		var es := _spawn_pack(4)
		var ys := []
		for e in es:
			ys.append(float(e.position.y))
		ys.sort()
		tight = tight and (ys[-1] - ys[0]) <= 2.0 * Balance.RULE_FLOOD_SPREAD + 0.01
		lanes[int(round((ys[0] + ys[-1]) * 0.5 / 10.0))] = true
		for e in es:
			e.dead = true
		_run.enemies.clear()
	check(tight, "a flooded wave's mutants are within %d px of each other" % int(2.0 * Balance.RULE_FLOOD_SPREAD))
	check(lanes.size() >= 2, "and the lane changes from wave to wave (%d lanes in 8 waves)" % lanes.size())
	# packs run one bigger: plan many waves at a threat where packs are certain
	_run.threat = 30.0
	_run.threat_level = 30
	var min_pack := 99
	var max_pack := 0
	for i in 40:
		var plan := _run._plan_wave()
		if plan.size() >= 2:
			min_pack = mini(min_pack, plan.size())
			max_pack = maxi(max_pack, plan.size())
	# v0.9.63: a full wave cannot grow past WAVE_CAP: the extra mutant brings the next wave sooner instead
	check(min_pack == Balance.WAVE_CAP and max_pack == Balance.WAVE_CAP and is_equal_approx(_run._wave_owed, float(Balance.WAVE_CAP + Balance.RULE_FLOOD_EXTRA) / Balance.WAVE_CAP), "a flooded full wave stays at the cap and the next comes sooner (x%.2f)" % _run._wave_owed)
	_run.threat = 2.0
	_run.threat_level = 2
	check(_run._plan_wave().size() == Balance.wave_size(2.0) + Balance.RULE_FLOOD_EXTRA, "a flooded small wave is %d bigger" % Balance.RULE_FLOOD_EXTRA)
	await _end_run()


func _two_fronts() -> void:
	await _start_run("outskirts", 933)
	check(_run.rule == "two_fronts", "the Outskirts run under Two fronts")
	var es := _spawn_pack(4)
	var high := 0
	var low := 0
	for e in es:
		if float(e.position.y) < Balance.ARENA_TOP + Balance.RULE_FRONT_INSET + 13.0:
			high += 1
		elif float(e.position.y) > Balance.ARENA_BOTTOM - Balance.RULE_FRONT_INSET - 13.0:
			low += 1
	check(high == 2 and low == 2, "a pack of four comes two high, two low (%d / %d)" % [high, low])
	var a: Enemy = _spawn_pack(1)[0]
	var b: Enemy = _spawn_pack(1)[0]
	var a_high := float(a.position.y) < (Balance.ARENA_TOP + Balance.ARENA_BOTTOM) * 0.5
	var b_high := float(b.position.y) < (Balance.ARENA_TOP + Balance.ARENA_BOTTOM) * 0.5
	check(a_high != b_high, "lone mutants take the edges in turn")
	await _end_run()
	await _start_run("rust_flats", 934)
	var spread_seen := false
	for i in 6:
		for e in _spawn_pack(3):
			var y := float(e.position.y)
			if y > Balance.ARENA_TOP + Balance.RULE_FRONT_INSET + 13.0 and y < Balance.ARENA_BOTTOM - Balance.RULE_FRONT_INSET - 13.0:
				spread_seen = true
	check(spread_seen, "elsewhere waves spread across the field")
	await _end_run()


func _rivals() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	check(WorldDB.rival_of("rust") == "ironsides" and WorldDB.rival_of("ironsides") == "rust" and WorldDB.rival_of("reels") == "" and WorldDB.rival_of("") == "", "rivals come in pairs; the Reel Cult has none")
	for f in WorldDB.RIVALS:
		var r := String(WorldDB.RIVALS[f])
		check(String(WorldDB.RIVALS.get(r, "")) == f and f != r, "%s and %s rival each other both ways" % [f, r])
	var seen := {}
	for f in WorldDB.RIVALS:
		seen[f] = true
	check(seen.size() == 14 and not seen.has("reels"), "fourteen factions in seven pairs")
	# a kill on Rust Flats costs the Ironsides a share
	G.rep["rust"] = 0.0
	G.rep["ironsides"] = 50.0
	var lost := G._rival_loss("rust", 3.0)
	check(is_equal_approx(lost, 3.0 * Balance.RIVAL_REP_SHARE * Balance.TUNE_REP * G.econ_mult("rep")) and is_equal_approx(float(G.rep["ironsides"]), 50.0 - lost), "reputation earned on a turf costs the rival %d%% of it (%.2f)" % [int(round(Balance.RIVAL_REP_SHARE * 100.0)), lost])
	G.rep["ironsides"] = 21.0
	var lost2 := G._rival_loss("rust", 30.0)
	check(is_equal_approx(float(G.rep["ironsides"]), float(Balance.REP_LEVELS[0])) and is_equal_approx(lost2, 1.0) and Market.rep_level("ironsides") == 1, "never below the rival's current level (%d stays level 1)" % int(Balance.REP_LEVELS[0]))
	G.rep["ironsides"] = 0.0
	check(is_zero_approx(G._rival_loss("rust", 10.0)) and is_zero_approx(float(G.rep["ironsides"])), "nothing to lose at zero")
	check(is_zero_approx(G._rival_loss("reels", 10.0)), "a faction without a rival costs no one")
	var fv := float(G.favor.get("ironsides", 0.0))
	G.rep["ironsides"] = 100.0
	G._rival_loss("rust", 10.0)
	check(is_equal_approx(float(G.favor.get("ironsides", 0.0)), fv), "favor is untouched")
	# through a banked run
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.rep["rust"] = 0.0
	G.rep["ironsides"] = 100.0
	G.favor["ironsides"] = 100.0
	G.destination = "rust_flats"
	G.stats["best_threat"] = 10
	var res := {"extracted": true, "kills": 50, "rep_weight": 50.0, "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "threat": 8, "dest": "rust_flats"}
	G.bank_run(res)
	var gain := float(res.get("rep_gain", 0.0))
	check(gain > 0.0 and String(res.get("rival_fac", "")) == "ironsides" and is_equal_approx(float(res.get("rival_loss", 0.0)), gain * Balance.RIVAL_REP_SHARE) and is_equal_approx(float(G.rep["ironsides"]), 100.0 - gain * Balance.RIVAL_REP_SHARE),
		"a banked run on Rust Flats: +%.2f Rust Barons, -%.2f Ironsides" % [gain, float(res.get("rival_loss", 0.0))])


func _rival_exotics() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	var xid := ""
	for id in ExoticDB.all_ids():
		if String(ExoticDB.get_exotic(id)["faction"]) == "rust":
			xid = id
			break
	check(xid != "", "the Rust Barons have an exotic (%s)" % xid)
	var base := int(round(float(ExoticDB.RANK_FAVOR[int(ExoticDB.get_exotic(xid)["rank"])]) * Balance.EXOTIC_FAVOR_TUNE))
	G.rep["rust"] = 0.0
	G.rep["ironsides"] = 0.0
	check(G.exotic_seller(xid) == "" and not G.exotic_open(xid), "nobody sells it at level 0")
	G.rep["ironsides"] = float(Balance.REP_LEVELS[2]) + 1.0
	check(G.exotic_seller(xid) == "", "the rival at level 3 doesn't either")
	G.rep["ironsides"] = float(Balance.REP_LEVELS[3]) + 1.0
	check(G.exotic_seller(xid) == "ironsides" and G.exotic_open(xid) and G.exotic_favor_cost(xid) == int(round(base * Balance.RIVAL_EXOTIC_MULT)), "the Ironsides at level 4 sell it, at x%d favor (%d)" % [int(Balance.RIVAL_EXOTIC_MULT), G.exotic_favor_cost(xid)])
	G.favor["ironsides"] = float(base) + 1.0
	G.favor["rust"] = 100000.0
	check(not G.can_buy_exotic_blueprint(xid), "with less than that in Ironsides favor it can't be bought (Rust favor doesn't count)")
	G.favor["ironsides"] = float(base) * Balance.RIVAL_EXOTIC_MULT + 5.0
	check(G.buy_exotic_blueprint(xid) and G.exotic_blueprints.has(xid) and is_equal_approx(float(G.favor["ironsides"]), 5.0) and is_equal_approx(float(G.favor["rust"]), 100000.0), "bought from the rival: its favor pays")
	G.exotic_blueprints.erase(xid)
	G.rep["rust"] = float(Balance.REP_LEVELS[3]) + 1.0
	check(G.exotic_seller(xid) == "rust" and G.exotic_favor_cost(xid) == base, "with the Rust Barons at level 4 themselves, their own price")


func _tier_five() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	check(TierTable.TOP == 5 and Balance.TIER_UNLOCK.size() == 6 and int(Balance.TIER_UNLOCK[5]) == 24, "T5 opens at best threat 24")
	var b4 := ItemDB.TIERS.baseline("line", 4)
	var b5 := ItemDB.TIERS.baseline("line", 5)
	check(int(b5["tier"]) == 5 and is_equal_approx(float(b5["flow"]), 60.0) and float(b5["flow"]) / float(b4["flow"]) >= 1.29 and int(b5["cost"]) == 36000, "a T5 line flows 60 (v0.9.32: T5+, x1.5 a T4's 40) and costs ◆36,000")
	check(is_equal_approx(float(ItemDB.TIERS.baseline("shroud", 5)["heat_cap"]), 260.0) and int(ItemDB.TIERS.baseline("chassis", 5)["mounts"]) == 3 and is_equal_approx(float(ItemDB.TIERS.baseline("pump", 5)["pressure"]), 0.55), "the other slots step up too (shroud 260, pump 0.55, chassis 3 mounts)")
	var short := TierTable.new()
	short.line_flow = PackedFloat32Array([12, 18, 27, 40])
	short.cost = PackedInt32Array([450, 1200, 3200, 12000])
	check(is_equal_approx(float(short.baseline("line", 5)["flow"]), 52.0) and int(short.baseline("line", 5)["cost"]) == 36000, "a tier table short of T5 derives it (x1.3; the cost x3)")
	check(ItemDB.PARTS.has("line_gusher_t5") and int(ItemDB.PARTS["line_gusher_t5"]["tier"]) == 5 and ItemDB.lane_part("gusher", 5) == "line_gusher_t5", "every lane has a T5 part")
	var n4 := String(ItemDB.PARTS["chassis_carousel_t4"]["name"])
	check(String(ItemDB.PARTS["chassis_carousel_t5"]["name"]) == n4 + " Prime", "a T5 lane part wears the T4 name, Prime (%s)" % String(ItemDB.PARTS["chassis_carousel_t5"]["name"]))
	check(ItemDB.tier_color(5) != ItemDB.tier_color(4) and ItemDB.TIER_COLORS.size() == 6 and ItemDB.TIER_MATERIAL_COST[5] == 180, "its own colour and material cost (180)")
	# gating: crafted only
	G.stats["best_threat"] = 23
	check(G.max_craft_tier() == 4 and G.top_tier() == 4, "at best 23: T4 to craft and to find")
	G.stats["best_threat"] = 24
	check(G.max_craft_tier() == 5 and G.top_tier() == 4, "at best 24: T5 to craft, still T4 to find")
	check(G.salvage_tiers(24.0) == Vector2i(4, 4) and G.salvage_tiers(40.0) == Vector2i(4, 4), "salvage never rolls T5")
	var ok := true
	for i in 200:
		var it := G.random_salvage(30.0, 0.0, "rust_flats")
		if not it.is_empty() and G.item_tier(it) > 5:
			ok = false
	check(ok, "200 salvage rolls at threat 30: none past T5 (v0.9.34: a tenth of them are T5)")
	G.lane_blueprints = ["gusher"]
	G.cash = 10000000
	G.mats["bits"] = 10000.0
	G.mats["scrap"] = 10000.0
	var c := G._tier_cost("line_gusher_t5")          # v0.9.88: the T5 step's Sprinkles and commons (craft_cost is every step now)
	var c4 := G._tier_cost("line_gusher_t4")
	var mat := String(ItemDB.SLOT_MATERIAL["line"])
	check(int(c["cash"]) == 3 * int(c4["cash"]) and int(c.get(mat, 0)) == int(Balance.tune_craft_cost({mat: 180})[mat]), "a T5 lane part's own step costs three times a T4's Sprinkles and 180 of its material, tuned (%s)" % G.cost_text(c))
	check(G.can_craft_lane("gusher", 5), "and can be crafted at best 24")
	var it := G.craft_lane("gusher", 5)
	check(not it.is_empty() and G.item_tier(it) == 5 and G.item_primary(it) >= 60.0 * 0.99, "crafted: a T5 Gusher (flow %.1f)" % G.item_primary(it))
	G.stats["best_threat"] = 23
	check(not G.can_craft_lane("gusher", 5), "not below 24")
	# set pieces take the top craft tier
	G.stats["best_threat"] = 24
	G.set_blueprints = ["boiler_room_line"]
	var sp := G.craft_set_piece("boiler_room_line", 5)
	check(not sp.is_empty() and G.item_tier(sp) == 5 and G.item_tier(G.craft_set_piece("boiler_room_line")) == 1, "a set piece can be built straight to T5 at best 24 (v0.9.88: for every step; built plain it is T1)")
	check(G.item_tier({"base": "key_backdraft_ring"}) == 4, "keystones stay T4")
	# a crafted T5 is never loot, so the loot filter and SCRAP WHAT NO ORDER WANTS leave it alone
	G.loot_filter = G.default_loot_filter()
	G.loot_filter["on"] = true
	G.loot_filter["tiers"] = [4]
	G.loot_filter["keep_mal"] = false
	G._switches_to_my_filter()                  # (v0.9.56: the switches are written out as MY FILTER's rules, T5 kept by a rule)
	var t5 := G.make_item("line_gusher_t5", 1, [], "")
	var t3 := G.make_item("line_gusher_t3", 1, [], "")
	check(G.loot_keeps(t5) and not G.loot_keeps(t3), "the loot filter keeps a T5 part whatever its tiers say")
	G.hire_eightball()
	G.set_scrap_unwanted(true)
	check(G.loot_keeps(t5), "and so does NO ORDER WANTS (v0.9.46: a filter with its own rules, so the T3 is its to judge)")
	G.set_scrap_unwanted(false)
	G.reset_loot_filter()


func _map() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.stats["best_threat"] = 12
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(2)
	hub.show_tab(hub.TAB_MAP)
	var mt: MapTab = hub.map_tab
	mt._select("rust_flats")
	await _frames(1)
	var txt := _all_text(mt)
	check(txt.contains("MAP RULE") and txt.contains("PLATES") and txt.contains("RIVAL") and txt.contains("IRONSIDES"), "the Map tab names Rust Flats' rule and rival")
	mt._select("outskirts")
	await _frames(1)
	txt = _all_text(mt)
	check(txt.contains("TWO FRONTS") and not txt.contains("RIVAL"), "the Outskirts: Two fronts, no rival")
	hub.queue_free()
	await _frames(1)


func _all_text(n: Node) -> String:
	var out := ""
	if n is Label:
		out += (n as Label).text.to_upper() + "\n"
	elif n is RichTextLabel:
		out += (n as RichTextLabel).text.to_upper() + "\n"
	elif n is Button:
		out += (n as Button).text.to_upper() + "\n"
	for c in n.get_children():
		out += _all_text(c)
	return out


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("Map rules") and md.contains("Plates:") and md.contains("Two fronts") and md.contains("Radiation") and md.contains("Flood"), "the guide has the map rules")
	check(md.contains("Rival factions") and md.contains("Ironsides"), "and the rivals")
