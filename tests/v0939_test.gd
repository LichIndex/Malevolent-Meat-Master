extends Node
## v0.9.39 checks (eight sets outside the styles): the build's identity; the sets' content (pieces, homes,
## lines, numbers); a kit that wears them carries their rules; each rule in a run: Hot Plate's patches, Oven
## Mitts' heal, Cooked and Second Wind, Nutcracker's drop and burst, the Freezer's chill, freeze and shatter,
## Potluck's pass and Patient Zero, Test Kitchen's payout and waits, Whole Hog's haul, Last Call's horn; a kit
## without them plays as before; custom builds and the guide.
##   godot --headless --path . res://tests/v0939_test.tscn

const TEST_SAVE := "user://v0939_test_save.json"
const NEW := ["hot_plate", "nutcracker", "freezer", "potluck", "test_kitchen", "oven_mitts", "whole_hog", "last_call"]

var passed := 0
var failed := 0
var _run: RunController = null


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


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.autosave = false
	_identity()
	_content()
	_kit()
	await _hot_plate()
	await _oven_mitts()
	await _nutcracker()
	await _freezer()
	await _potluck()
	await _test_kitchen()
	await _whole_hog()
	await _last_call()
	await _plain()
	_builds_and_guide()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.39 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.38")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0938_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.38 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _mech(sid: String, n: int) -> Dictionary:
	return SetDB.SETS[sid]["bonus"][n].get("mechanics", {})


func _content() -> void:
	check(SetDB.SETS.size() == 18 and NEW.all(func(s): return SetDB.SETS.has(s)), "eighteen sets: the ten of the styles and eight outside them")
	var ok := true
	var homes := {}
	for sid in NEW:
		var sd: Dictionary = SetDB.SETS[sid]
		var slots := {}
		for p in sd["pieces"]:
			slots[String(SetDB.PIECES[p]["slot"])] = true
		if String(sd.get("build", "")) != "" or bool(sd["rare"]) or slots.size() != 7 or (sd["pieces"] as Array).size() != 7:
			ok = false
			print("  bad set ", sid)
		for n in [2, 3, 4]:
			if String(sd["bonus"][n]["text"]) == "" or (sd["bonus"][n].get("mechanics", {}) as Dictionary).is_empty():
				ok = false
				print("  empty line ", sid, n)
		homes[sid] = String(sd["dest"])
		if Balance.FLARE_SETS.has(sid) or not Balance.SET_BONUS_MULT.has(sid):      # (v0.9.42: each has a five-piece effect of its own now)
			ok = false
	check(ok, "each belongs to no style, isn't rare, has a piece for every slot, three lines with a rule each")
	check(homes == {"hot_plate": "smelter_pits", "nutcracker": "tank_graveyard", "freezer": "static_fields", "potluck": "bloat_marsh", "test_kitchen": "food_court",
		"oven_mitts": "rust_flats", "whole_hog": "flesh_farms", "last_call": "drive_in"}, "each has its home map")
	check(SetDB.sets_at("tank_graveyard").has("nutcracker") and SetDB.sets_at("tank_graveyard").has("grease") and SetDB.sets_at("static_fields") == ["freezer"],
		"a home is shared with the set that lived there")
	# the numbers the lab landed on
	check(_mech("hot_plate", 2) == {"hp_patch": 8.0, "hp_radius": 80.0, "hp_seconds": 4.0} and _mech("hot_plate", 3) == {"hp_patch": 16.0, "hp_slow": 0.3} and _mech("hot_plate", 4) == {"hp_patch": 24.0, "hp_join": 1.0},
		"Hot Plate: 32, 64 and 96 stacks a second on an 80 px patch, a 30% slow from 3, Firebreak at 4")
	check(_mech("nutcracker", 2) == {"nc_drop": 1.0} and is_equal_approx(float(SetDB.SETS["nutcracker"]["bonus"][2]["stats"].get("breaker_pct", 0.0)), 0.4)
		and _mech("nutcracker", 3) == {"nc_burst": 0.6, "nc_radius": 120.0} and _mech("nutcracker", 4) == {"nc_burst": 1.2, "nc_chain": 1.0}, "Nutcracker: materials and +40% vs shells, a 60% burst, 120% that chains")
	check(_mech("freezer", 2) == {"fz_chill": 0.06, "fz_cap": 0.4} and _mech("freezer", 3) == {"fz_freeze": 2.0, "fz_freeze_cd": 6.0} and _mech("freezer", 4) == {"fz_shatter": 0.25, "fz_radius": 100.0, "fz_kill": 0.15},
		"Walk-In Freezer: 6% a second to 40%, a 2 s freeze every 6 s, Shatter at 25% (trimmed from 30%)")
	check(_mech("potluck", 2) == {"pk_pass": 5.0, "pk_touch": 10.0} and _mech("potluck", 3) == {"pk_pass": 10.0, "pk_touch": 40.0} and _mech("potluck", 4) == {"pk_zero": 0.5, "pk_zero_reach": 150.0},
		"Potluck: 5 stacks a second by touch, 10 within 40 px, Patient Zero shares half within 150 px")
	check(_mech("test_kitchen", 2) == {"tk_pop": 0.05} and _mech("test_kitchen", 3) == {"tk_pop": 0.14, "tk_pair": 1.0, "tk_cd": 0.5} and _mech("test_kitchen", 4) == {"tk_pop": 0.23, "tk_chain": 2.0, "tk_chain_reach": 150.0},
		"Test Kitchen: a reaction pays 5%, 14% and 23%; waits halved and per pair from 3; a chain of 2 at 4")
	check(_mech("oven_mitts", 2) == {"om_heal": 1.0} and _mech("oven_mitts", 3) == {"om_cooked": 30.0, "om_cooked_cd": 3.0, "om_boss": 0.2} and _mech("oven_mitts", 4) == {"om_wind": 3.0}, "Oven Mitts: 1 HP a threat level, Cooked at 30 stacks, Second Wind at 3 HP")
	check(_mech("whole_hog", 2) == {"wh_mats": 1.0} and _mech("whole_hog", 3) == {"wh_hoard": 1.0} and _mech("whole_hog", 4) == {"wh_tail": 1.0}, "Whole Hog: every kill's materials, a second hoard, a crate a boss")
	check(_mech("last_call", 2) == {"lc_meat": 4.0, "lc_window": 15.0} and _mech("last_call", 3) == {"lc_noheat": 1.0} and _mech("last_call", 4) == {"lc_encore": 1.0}, "Last Call: a 15 s window at x4, no heat while the truck starts, Encore")
	var mult: Dictionary = Balance.SET_BONUS_MULT
	check(is_equal_approx(float(mult["hot_plate"]), 1.0) and is_equal_approx(float(mult["nutcracker"]), 0.5) and is_equal_approx(float(mult["whole_hog"]), 1.0) and is_equal_approx(float(mult["last_call"]), 1.0)
		and ["freezer", "potluck", "test_kitchen", "oven_mitts"].all(func(s): return is_zero_approx(float(mult[s]))), "the plain per-piece bonus: Hot Plate, Whole Hog and Last Call at half Tesla's, Nutcracker a quarter, the rest none")
	check(SetDB.piece_text("whole_hog") != "" and SetDB.piece_text("freezer") == "", "and the sets that have one say so")
	var all_keys := true
	for sid in NEW:
		for n in [2, 3, 4]:
			for k in _mech(sid, n):
				if not EffectMechanics.MECHANICS.has(k):
					all_keys = false
	check(all_keys, "every rule is in the content table the catalog reads")


## A rich pig wearing `n` pieces of a set at T5 on top of its starter kit.
func _wear(sid: String, n: int) -> Dictionary:
	var G := GameState
	G.new_game()
	var worn := 0
	for p in SetDB.SETS[sid]["pieces"]:
		if worn >= n:
			break
		var it: Dictionary = G.make_item(String(p), 2, [])
		it["tier"] = 5
		G.stash.append(it)
		G.equipped[String(SetDB.PIECES[p]["slot"])] = int(it["uid"])
		worn += 1
	return G.compute_loadout()


func _kit() -> void:
	var lo2 := _wear("hot_plate", 2)
	var lo4 := _wear("hot_plate", 4)
	check(is_equal_approx(float(lo2["behaviors"].get("hp_patch", 0.0)), 8.0) and not lo2["behaviors"].has("hp_join") and int((lo2["set_counts"] as Dictionary).get("hot_plate", 0)) == 2, "two pieces of Hot Plate: the two-piece rule and no more")
	check(is_equal_approx(float(lo4["behaviors"].get("hp_patch", 0.0)), 24.0) and lo4["behaviors"].has("hp_join") and lo4["behaviors"].has("hp_slow"), "four: every line, the strongest number of each")
	var plain: Dictionary = _wear("freezer", 0)
	var nut := _wear("nutcracker", 2)
	check(float(nut["tanks"][0]["mult_shield"]) > float(plain["tanks"][0]["mult_shield"]) and nut["behaviors"].has("nc_drop"), "Nutcracker's two pieces raise the fuel against shields")
	check(is_equal_approx(float(lo4["behaviors"].get("set_bonus", 0.0)), 4.0 * 0.14 * 1.0) and is_equal_approx(float(_wear("nutcracker", 4)["behaviors"].get("set_bonus", 0.0)), 4.0 * 0.14 * 0.5)
		and not _wear("freezer", 4)["behaviors"].has("set_bonus"), "four T5 pieces of Hot Plate add 56% to every stack, Nutcracker's 28%, the Freezer's nothing")
	var none := true
	for k in plain["behaviors"]:
		if String(k).length() > 3 and String(k)[2] == "_" and RunSetRules.PREFIXES.has(String(k).substr(0, 2)):
			none = false
	check(none, "a kit with none of them carries none of their rules")


func _start_run(rules: Dictionary, threat := 6.0) -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.destination = "outskirts"
	RunController.sim = true
	RunController.sim_seed = 939
	RunController.sim_start_threat = threat
	_run = load("res://scenes/run.tscn").instantiate()
	add_child(_run)
	await _frames(1)
	_run.set_process(false)                  # the test drives it by hand
	for k in rules:
		_run.set_rules.m[k] = float(rules[k])
	_run.set_rules.any = not rules.is_empty()
	for e in _run.enemies:
		e.dead = true


func _end_run() -> void:
	var old := _run
	_run = null
	old.queue_free()
	await _frames(2)
	GameState.in_run = false
	RunController.sim = false
	RunController.sim_seed = 0
	RunController.sim_start_threat = 0.0


func _mutant(at: Vector2, kind := "shambler") -> Enemy:
	_run.next_wave = [{"type": kind, "elite": false}]
	var before := _run.enemies.size()
	_run._spawn_wave()
	var e: Enemy = _run.enemies[before]
	e.position = at - e.hit_offset
	return e


func _stacks(e: Enemy, n: int, burn := 30.0) -> void:
	var lc: float = e.local_clock(_run.clock)
	e.add_stacks(0, float(_run.lo["tanks"][0]["dmg"]), n, lc + burn, lc)


func _hot_plate() -> void:
	await _start_run({"hp_patch": 8, "hp_radius": 80, "hp_seconds": 4})
	var sr: RunSetRules = _run.set_rules
	var origin: Vector2 = _run.player.muzzle_position()
	var aim: float = _run.player.aim_radians()
	var reach := float(_run.lo["range"])
	var foot := origin + Vector2.from_angle(aim) * reach * 0.85
	sr.after_volley(0, origin, aim, reach)
	check(sr.patches.size() == 1 and (sr.patches[0]["pos"] as Vector2).distance_to(foot) < 1.0, "Hot Plate: a volley leaves a patch at the far end of the flame")
	sr.after_volley(0, origin, aim + 0.02, reach)
	check(sr.patches.size() == 1, "a volley beside it feeds the same patch")
	var on_it := _mutant(foot)
	var off_it := _mutant(foot + Vector2(0, 400))
	sr.tick(_run.clock)
	check(on_it.stack_count() == 8 and off_it.stack_count() == 0, "a mutant on the patch takes 8 stacks a burn tick (32 a second); one off it none")
	check(is_zero_approx(sr.slow_of(on_it, _run.clock)), "two pieces don't slow it")
	sr.m["hp_slow"] = 0.3
	check(is_equal_approx(sr.slow_of(on_it, _run.clock), 0.3) and is_zero_approx(sr.slow_of(off_it, _run.clock)), "three slow what stands on it 30%")
	# it burns out, unless fed
	_run.clock += 4.1
	sr.tick(_run.clock)
	check(sr.patches.is_empty(), "unfed, a patch is gone after 4 s")
	# Firebreak
	sr.m["hp_join"] = 1.0
	sr.after_volley(0, origin, aim, reach)
	sr.after_volley(0, origin, aim + 0.35, reach)
	var two := sr.patches.size() == 2 and (sr.patches[0]["pos"] as Vector2).distance_to(sr.patches[1]["pos"]) <= 160.0
	_run.clock += 3.0
	sr.after_volley(0, origin, aim + 0.35, reach)          # only the second is fed
	check(two and is_equal_approx(float(sr.patches[0]["until"]), float(sr.patches[1]["until"])), "Firebreak: feeding one of two touching patches keeps both")
	await _end_run()


func _oven_mitts() -> void:
	await _start_run({"om_heal": 1, "om_cooked": 30, "om_wind": 3})
	var sr: RunSetRules = _run.set_rules
	var p = _run.player
	p.temp_hp = 0.0
	var hp0: int = p.hp
	var raw := _mutant(p.position + Vector2(200, 0))
	_stacks(raw, 29)
	_run._on_contact(raw)
	check(p.hp == hp0 - 1 and sr.negated == 0, "Oven Mitts: a mutant carrying 29 stacks still hurts")
	var cooked := _mutant(p.position + Vector2(200, 0))
	_stacks(cooked, 30)
	if _run.set_rules.contact(cooked):          # (v0.9.65: Oven Mitts is read when the mutant arrives; the fight does this in its arrival loop)
		_run.contacts += 1
		_run.enemies.erase(cooked)
		cooked.vanish()
	else:
		_run._on_contact(cooked)
	check(p.hp == hp0 - 1 and sr.negated == 1 and _run.contacts == 2, "one carrying 30 arrives cooked: no damage")
	sr.level_up()
	check(p.hp == hp0, "a threat level heals 1 HP")
	sr.level_up()
	check(p.hp == hp0, "never past full")
	# Second Wind
	p.temp_hp = 0.0
	p.hp = 1
	var near := _mutant(p.position + Vector2(120, -40))
	p.take_hit(1)
	await _frames(2)
	check(p.alive and p.hp == 3 and is_equal_approx(p.temp_hp, p.temp_max) and near.stack_count() > 0, "Second Wind: a killing hit leaves 3 HP and full armor, and lights what's near the truck")
	p.temp_hp = 0.0
	p.take_hit(3)
	await _frames(2)
	check(not p.alive, "only once a run")
	await _end_run()


func _nutcracker() -> void:
	await _start_run({"nc_drop": 1, "nc_burst": 0.6, "nc_radius": 120})
	var at: Vector2 = _run.player.muzzle_position() + Vector2(260, 0)
	var a := _mutant(at)
	var b := _mutant(at + Vector2(60, 0))
	var far := _mutant(at + Vector2(600, 0))
	for e in [a, b, far]:
		e.max_pools["shield"] = 100.0
		e.pools["shield"] = 100.0
	var chem0: float = _run.mats["chem"]
	a.apply_burn(100.0, {"health": 1.0, "shield": 1.0, "armor": 1.0})
	check(a.shield_event and is_zero_approx(float(a.pools["shield"])), "(a shield breaks)")
	_run._rule_events(a)
	check(is_equal_approx(float(b.pools["shield"]), 40.0) and is_equal_approx(float(far.pools["shield"]), 100.0), "Nutcracker: a broken shield takes 60% of itself off a neighbour's shield within 120 px, and none beyond")
	check(float(_run.mats["chem"]) > chem0, "and drops Chemicals")
	# armor, and the chain
	_run.set_rules.m["nc_burst"] = 1.2
	_run.set_rules.m["nc_chain"] = 1.0
	var c := _mutant(at + Vector2(0, 200))
	var d := _mutant(at + Vector2(60, 200))
	var f := _mutant(at + Vector2(120, 200))
	for e in [c, d, f]:
		e.max_pools["armor"] = 100.0
		e.pools["armor"] = 100.0
	var scrap0: float = _run.mats["scrap"]
	c.apply_burn(300.0, {"health": 0.0, "shield": 1.0, "armor": 1.0})
	check(c.armor_event, "(armor breaks)")
	_run._rule_events(c)
	check(is_zero_approx(float(d.pools["armor"])) and is_zero_approx(float(f.pools["armor"])) and int(_run.set_rules.counts.get("nc_burst", 0)) >= 3, "Crack: at 120% a neighbour's armor breaks too, and its burst carries on")
	check(float(_run.mats["scrap"]) >= scrap0 + 3.0, "each broken armor drops Scrap")
	await _end_run()


func _freezer() -> void:
	await _start_run({"fz_chill": 0.06, "fz_cap": 0.4, "fz_freeze": 2.0, "fz_freeze_cd": 6, "fz_shatter": 0.25, "fz_radius": 100, "fz_kill": 0.15})
	var sr: RunSetRules = _run.set_rules
	var at: Vector2 = _run.player.muzzle_position() + Vector2(260, 0)
	var e := _mutant(at)
	var cold := _mutant(at + Vector2(0, 500))
	_stacks(e, 5, 600.0)
	var s := 0.0
	for i in 4:
		s = sr.slow_of(e, _run.clock)
	check(is_equal_approx(s, 0.06) and is_zero_approx(sr.slow_of(cold, _run.clock)), "Walk-In Freezer: a burning mutant is 6% slower after a second; one that isn't burning isn't")
	for i in 40:
		s = sr.slow_of(e, _run.clock)
	check(is_equal_approx(s, 0.4) and is_equal_approx(e.stun, 2.0) and int(sr.counts.get("freeze", 0)) == 1, "at 40% it stops slowing and freezes for 2 s, once")
	_run.clock += 6.1
	e.stun = 0.0
	sr.slow_of(e, _run.clock)
	check(int(sr.counts.get("freeze", 0)) == 2, "and again six seconds on")
	# breaks under 15%
	e.pools["shield"] = 0.0
	e.pools["armor"] = 0.0
	e.pools["health"] = float(e.max_pools["health"]) * 0.2
	sr.execute(e, _run.clock)
	check(float(e.pools["health"]) > 0.0, "a frozen mutant at 20% health holds")
	e.pools["health"] = float(e.max_pools["health"]) * 0.1
	var n := _mutant(e.position + e.hit_offset + Vector2(50, 0))
	n.pools["shield"] = 0.0
	n.pools["armor"] = 0.0
	var h0 := float(n.pools["health"])
	sr.execute(e, _run.clock)
	check(is_zero_approx(float(e.pools["health"])), "at 10% it breaks")
	sr.on_kill(e, e.position + e.hit_offset)
	check(float(n.pools["health"]) < h0 and int(sr.counts.get("shatter", 0)) == 1, "Shatter: dying frozen, it bursts onto a neighbour within 100 px")
	await _end_run()


func _potluck() -> void:
	await _start_run({"pk_pass": 5, "pk_touch": 10})
	var sr: RunSetRules = _run.set_rules
	var at: Vector2 = _run.player.muzzle_position() + Vector2(260, 0)
	var a := _mutant(at)
	var b := _mutant(at + Vector2(a.radius * 2.0, 0))            # touching
	var c := _mutant(at + Vector2(a.radius * 2.0 + 60.0, 300))   # not
	_stacks(a, 20, 600.0)
	for i in 4:
		sr.tick(_run.clock)
	check(b.stack_count() == 5 and c.stack_count() == 0 and a.stack_count() == 20, "Potluck: a burning mutant passes 5 stacks a second to one touching it, and keeps its own")
	# Patient Zero
	sr.m.erase("pk_pass")
	sr.m["pk_zero"] = 0.5
	sr.m["pk_zero_reach"] = 150.0
	var d := _mutant(at + Vector2(0, 120))
	var b0 := b.stack_count()
	for i in 4:
		sr.tick(_run.clock)
	check(d.stack_count() == 10 and b.stack_count() == b0 + 10, "Patient Zero: the mutant with the most stacks shares half of them with everything within 150 px")
	var again := 0
	for lot in (d.burns[0] as BurnStacks).sample(1.0, d.local_clock(_run.clock), BurnStacks.FLAG_PASSED):
		again += int(lot[2])
	check(again == 0 and d.stack_count() == 10, "a shared stack isn't shared again: none of the ten it was given can go on")
	sr._zero_word_t = -99.0
	d.position = a.position + Vector2(0, 2000)               # (alone, far from the rest)
	var lone := _mutant(d.position + d.hit_offset + Vector2(50, 0))
	a.dead = true
	b.dead = true
	for i in 8:
		sr.tick(_run.clock)
	check(lone.stack_count() == 0, "so a mutant carrying only shared stacks gives a neighbour nothing")
	await _end_run()


func _test_kitchen() -> void:
	await _start_run({"tk_pop": 0.23})
	var rx: RunReactions = _run.reactions
	var at: Vector2 = _run.player.muzzle_position() + Vector2(260, 0)
	var e := _mutant(at)
	e.pools["shield"] = 0.0
	e.pools["armor"] = 0.0
	e.max_pools["health"] = 1000000.0
	e.pools["health"] = 1000000.0
	_stacks(e, 40, 10.0)
	var left: float = (e.burns[0] as BurnStacks).remaining_damage(e.local_clock(_run.clock))
	var n0 := e.stack_count()
	rx._went(e, "breach", 0)
	var took := 1000000.0 - float(e.pools["health"])
	check(left > 0.0 and absf(took - left * 0.23 * float(_run.lo["tanks"][0]["mult_health"])) < maxf(0.5, took * 0.01) and e.stack_count() == n0, "Test Kitchen: a reaction lands 23%% of what's burning at once, and the stacks stay (%.1f of %.1f)" % [took, left])
	# waits
	rx._fb = "fuel_lard"
	check(rx._ready(e, "breach") and not rx._ready(e, "breach"), "(a reaction waits)")
	_run.set_rules.m["tk_pair"] = 1.0
	_run.set_rules.m["tk_cd"] = 0.5
	rx._fb = "fuel_hooch"
	check(rx._ready(e, "hot_oil"), "(a reaction is ready)")
	rx._fb = "fuel_ion"
	check(rx._ready(e, "hot_oil"), "from three pieces each pair of fuels has its own wait")
	_run.clock += Balance.REACT_CD * 0.6
	check(rx._ready(e, "hot_oil"), "and the wait is half as long")
	check(rx._ready(e, "spatter", Balance.SPATTER_CD), "(Spatter is ready)")
	rx._fb = "fuel_hooch"
	_run.clock += Balance.SPATTER_CD * 0.6
	check(not rx._ready(e, "spatter", Balance.SPATTER_CD), "Spatter keeps its own wait: not per pair, not halved")
	# the chain
	_run.set_rules.m["tk_chain"] = 2.0
	_run.set_rules.m["tk_chain_reach"] = 150.0
	var near1 := _mutant(at + Vector2(60, 0))
	var near2 := _mutant(at + Vector2(0, 80))
	var unlit := _mutant(at + Vector2(-60, 0))
	_stacks(near1, 3, 10.0)
	_stacks(near2, 3, 10.0)
	rx._went(e, "breach", 0)
	check(near1.breach_until > _run.clock and near2.breach_until > _run.clock and unlit.breach_until <= _run.clock and int(rx.counts.get("chain", 0)) == 2, "Chain Reaction: it goes off on the two nearest burning mutants, not on one that isn't burning")
	var spat := int(rx.counts.get("chain", 0))
	rx._went(e, "spatter", 0)
	check(int(rx.counts.get("chain", 0)) == spat, "Spatter never chains")
	await _end_run()


func _whole_hog() -> void:
	await _start_run({"wh_mats": 1})
	var at: Vector2 = _run.player.muzzle_position() + Vector2(260, 0)
	var n := 12
	var before := float(_run.mats["scrap"]) + float(_run.mats["bits"]) + float(_run.mats["chem"])
	for i in n:
		var e := _mutant(at)
		_run._drop_loot(e, e.position)
	var got := float(_run.mats["scrap"]) + float(_run.mats["bits"]) + float(_run.mats["chem"]) - before
	check(got >= float(n), "Whole Hog: every kill drops its materials (%d kills, %.0f materials)" % [n, got])
	# the second hoard
	_run.set_rules.m["wh_hoard"] = 1.0
	var el := _mutant(at)
	el.elite = true
	var raw0: Dictionary = _run.raw.duplicate(true)
	_run.rng.seed = 77
	_run._drop_loot(el, el.position)
	var meat_once := 0.0
	for k in _run.raw:
		meat_once += float(_run.raw[k][0]) - float(raw0.get(k, [0.0])[0])
	check(int(_run.set_rules.counts.get("hoard", 0)) == 1, "an elite drops its hoard twice")
	var el2 := _mutant(at)
	el2.elite = true
	_run.set_rules.m.erase("wh_hoard")
	var raw1: Dictionary = _run.raw.duplicate(true)
	_run.rng.seed = 77
	_run._drop_loot(el2, el2.position)
	var meat_plain := 0.0
	for k in _run.raw:
		meat_plain += float(_run.raw[k][0]) - float(raw1.get(k, [0.0])[0])
	check(is_equal_approx(meat_once, meat_plain), "but its meat once (%.1f and %.1f)" % [meat_once, meat_plain])
	# a trophy a boss (v0.9.89: it was a crate a boss, and nothing drops a part)
	_run.set_rules.m["wh_tail"] = 1.0
	_run.boss_kills = 2
	var tid := RecipeDB.trophy_id(_run.dest_id)
	var s0: int = int(_run.named.get(tid, 0))
	_run.state = RunController.State.EXTRACTING
	_run._extraction_complete()
	check(int(_run.set_rules.counts.get("tail", 0)) == 2 and int(_run.named.get(tid, 0)) == s0 + 2, "Nose to Tail: getting out with two bosses killed brings two more of the place's trophy")
	await _end_run()


func _last_call() -> void:
	await _start_run({"lc_meat": 4, "lc_window": 15, "lc_noheat": 1, "lc_encore": 1})
	var sr: RunSetRules = _run.set_rules
	check(is_equal_approx(sr.hot_meat(Balance.HOT_MEAT), 4.0) and is_equal_approx(sr.hot_window(Balance.HOT_WINDOW), 15.0) and is_equal_approx(Balance.HOT_MEAT, 3.0) and is_equal_approx(Balance.HOT_WINDOW, 10.0),
		"Last Call: the horn sounds 15 s out (10 without) and its window pays x4 (x3)")
	sr.frame(0.016)
	check(not _run.player.thrower.no_heat, "the gun heats as usual in the fight")
	_run.state = RunController.State.EXTRACTING
	sr.frame(0.016)
	var th = _run.player.thrower
	check(th.no_heat, "and not while the truck is starting")
	check(not sr.encore(), "Encore waits for the horn")
	_run.horned = true
	check(sr.encore() and sr.encored and not sr.encore(), "the truck arrives: the horn sounds again, once")
	await _end_run()
	await _start_run({})
	check(is_equal_approx(_run.set_rules.hot_meat(Balance.HOT_MEAT), 3.0) and is_equal_approx(_run.set_rules.hot_window(Balance.HOT_WINDOW), 10.0) and not _run.set_rules.encore(), "without the set the horn is as it was")
	await _end_run()


func _plain() -> void:
	await _start_run({})
	var sr: RunSetRules = _run.set_rules
	var p = _run.player
	p.temp_hp = 0.0
	var hp0: int = p.hp
	var e := _mutant(p.position + Vector2(200, 0))
	_stacks(e, 500)
	_run._on_contact(e)
	sr.after_volley(0, p.muzzle_position(), p.aim_radians(), float(_run.lo["range"]))
	sr.tick(_run.clock)
	sr.level_up()
	check(not sr.any and p.hp == hp0 - 1 and sr.patches.is_empty() and sr.counts.is_empty() and not sr.death_save(), "a kit with none of the sets: no patch, no heal, no cooked mutant, no second wind")
	await _end_run()


func _builds_and_guide() -> void:
	var G := GameState
	G.new_game()
	for t in G.TAB_ORDER:
		G.open_tab(String(t))
	var id: String = G.new_custom_ad()
	check(id != "" and G.set_custom_field(id, "set", "hot_plate") and String(G.custom_ad(id)["set"]) == "hot_plate", "a custom build can ask for a new set")
	check(G.set_custom_field(id, "set2", "oven_mitts") and String(G.custom_ad(id).get("set2", "")) == "oven_mitts", "and for another as its second")
	retired(not BuildAds.ADS.any(func(a): return NEW.has(String(a.get("set", "")))), "no Showroom ad wears one yet")
	check(G.set_faction("freezer") == Market.faction_of_dest("static_fields") and int(G.set_blueprint_cost("freezer_line").get("favor", 0)) > 0, "a piece's blueprint costs favor with its home map's faction")
	var md := Wiki.markdown()
	var named := true
	for sid in NEW:
		if not md.contains("### %s\n" % String(SetDB.SETS[sid]["name"])):
			named = false
	check(named and md.contains("**Eight sets outside the styles** (v0.9.39)") and md.contains("**Three of them need something burning**"), "the guide lists the eight, and says which need something burning")
	check(md.contains("SECOND WIND: once a run") and md.contains("PATIENT ZERO") and md.contains("ENCORE"), "with their lines")
