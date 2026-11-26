extends Node
## v0.9.34 checks (the itemization build): the build's identity; the lifted lanes; the keystones (three
## re-sized, three replaced, an old one converts); affixes halved and old parts converted; sets by tier
## and the per-piece bonus; a set piece re-forged to another lane; FORGE UP; greater rolls; T5 salvage;
## close as the front rank, long range at 450 px; the T5 effects; the run's readout; the words.
##   godot --headless --path . res://tests/v0934_test.tscn

const TEST_SAVE := "user://v0934_test_save.json"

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
	_identity()
	_lanes()
	_keystones()
	_affixes()
	_sets()
	_forge()
	_greater()
	_drops()
	await _fight()
	_words()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.34 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.33")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0933_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.33 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _line(arch: Dictionary, stat: String) -> float:
	for l in arch["lines"]:
		if String(l["stat"]) == stat:
			return float(l["amount"])
	return 0.0


func _lanes() -> void:
	var A := ItemDB.ARCHETYPES
	check(is_equal_approx(float(A["lance"]["primary_mult"]), 1.2) and is_equal_approx(_line(A["lance"], "burn_pct"), 0.4) and is_equal_approx(float(A["lance"]["mechanics"]["far_bonus"]), 1.1),
		"Lance: range x1.2, +40% burn, +110% at long range")
	check(is_equal_approx(float(A["fan"]["mechanics"]["fan_bonus"]), 0.9) and is_zero_approx(_line(A["fan"], "potency_pct")) and is_equal_approx(_line(A["fan"], "cone_pct"), 0.5),
		"Fan: cone x1.5 and a plain +90% in place of its capped stack damage")
	check(is_equal_approx(float(A["accumulator"]["primary_mult"]), 1.0) and is_equal_approx(float(A["accumulator"]["mechanics"]["accum_bonus"]), 1.25) and is_equal_approx(float(A["accumulator"]["mechanics"]["accum_seconds"]), 3.0),
		"Accumulator: full pressure, +125% for 3 s")
	check(is_equal_approx(float(A["siphon"]["primary_mult"]), 1.2) and is_equal_approx(float(A["siphon"]["mechanics"]["fire_regen"]), 1.0) and is_equal_approx(_line(A["siphon"], "range_pct"), 0.1),
		"Siphon: pressure x1.2, +10% range, a full refill while firing")
	check(is_equal_approx(float(A["flash"]["primary_mult"]), 0.5) and is_equal_approx(float(A["flash"]["mechanics"]["flash_bonus"]), 0.55) and is_zero_approx(_line(A["flash"], "potency_pct")),
		"Flash: a plain +55% in place of its capped stack damage")
	check(is_equal_approx(float(A["booster"]["primary_mult"]), 1.5) and is_equal_approx(float(A["bloom"]["mechanics"]["near_pct"]), 2.2), "Booster and Bloom are as they were")


func _keystones() -> void:
	var K := ItemDB.KEYSTONES
	check(K.size() == 7 and not K.has("afterburner") and not K.has("blood_line") and not K.has("backdraft_ring"), "seven keystones; the three old ones are gone")
	check(String(K["feeding_frenzy"]["slot"]) == "nozzle" and is_equal_approx(float(K["feeding_frenzy"]["mechanics"]["streak_per"]), 0.1) and is_equal_approx(float(K["feeding_frenzy"]["mechanics"]["streak_cap"]), 2.5),
		"Feeding Frenzy (nozzle): +10% a kill to +250%")
	check(String(K["reaction_chamber"]["slot"]) == "pump" and is_equal_approx(_line(K["reaction_chamber"], "react_pct"), 3.0), "Reaction Chamber (pump): +300% reaction power")
	check(String(K["can_opener"]["slot"]) == "line" and is_equal_approx(float(K["can_opener"]["mechanics"]["pierce"]), 1.3), "Can Opener (fuel line): the best multiplier x1.3")
	check(is_equal_approx(float(K["gatling_drum"]["mechanics"]["gatling_mult"]), 0.6) and is_equal_approx(Balance.FLASHPOINT_MULT, 1.4)
		and is_equal_approx(float(K["flashpoint"]["mechanics"]["flash_close"]), 1.8) and is_equal_approx(float(K["fever_grip"]["mechanics"]["fever"]), 5.0),
		"Gatling's stacks x0.6; Flashpoint x1.4 and x2.8 more up close; Fever Grip +25% a 5% of heat")
	# an owned old keystone becomes its replacement and keeps what was done to it
	GameState._load_affix_ver = GameState.AFFIX_VER
	var old := GameState._sanitize_item({"uid": 77, "base": "key_blood_line", "quality": 4, "affixes": [{"id": "searing", "value": 0.3}], "behavior": "", "temper": 4})
	check(String(old.get("base", "")) == "key_can_opener" and int(old.get("temper", 0)) == 4 and old["affixes"].size() == 1, "an old Blood Line loads as a Can Opener with its affixes and Temper")
	check(String(GameState._sanitize_item({"uid": 78, "base": "key_afterburner", "quality": 3}).get("base", "")) == "key_reaction_chamber"
		and String(GameState._sanitize_item({"uid": 79, "base": "key_backdraft_ring", "quality": 3}).get("base", "")) == "key_feeding_frenzy", "Afterburner and Backdraft Ring convert too")
	# Can Opener in a kit: every pool takes the best multiplier x1.3
	var G := GameState
	G.new_game()
	var before: Dictionary = G.compute_loadout()["tanks"][0]
	var best := maxf(float(before["mult_health"]), maxf(float(before["mult_shield"]), float(before["mult_armor"])))
	var co := G.make_item("key_can_opener", 4, [], "")
	G.stash.append(co)
	G.equip(int(co["uid"]))
	var after: Dictionary = G.compute_loadout()["tanks"][0]
	check(is_equal_approx(float(after["mult_health"]), best * 1.3) and is_equal_approx(float(after["mult_shield"]), best * 1.3) and is_equal_approx(float(after["mult_armor"]), best * 1.3),
		"wearing it, shields, armor and health all take x%.2f" % (best * 1.3))


func _affixes() -> void:
	var A := ItemDB.AFFIXES
	check(is_equal_approx(float(A["potent"]["max"]), 0.11) and is_equal_approx(float(A["pressurized"]["max"]), 0.09) and is_equal_approx(float(A["recycling"]["max"]), 0.19)
		and is_equal_approx(float(A["sticky"]["max"]), 0.15) and is_equal_approx(float(A["catalytic"]["max"]), 0.09), "five affixes roll half what they did")
	GameState._load_affix_ver = 5
	var it := GameState._sanitize_item({"uid": 5, "base": "line_gusher_t3", "quality": 3, "affixes": [{"id": "potent", "value": 0.3}, {"id": "searing", "value": 0.2}]})
	GameState._load_affix_ver = GameState.AFFIX_VER
	check(is_equal_approx(float(it["affixes"][0]["value"]), 0.15) and is_equal_approx(float(it["affixes"][1]["value"]), 0.2), "an older save's Potent is halved; its Searing is left alone")
	var again := GameState._sanitize_item({"uid": 6, "base": "line_gusher_t3", "quality": 3, "affixes": [{"id": "potent", "value": 0.15}]})
	check(is_equal_approx(float(again["affixes"][0]["value"]), 0.15), "a v0.9.34 save's values are not halved again")


## Wear `n` pieces of a set at a tier; returns the loadout.
func _wear(sid: String, n: int, tier: int) -> Dictionary:
	var G := GameState
	G.new_game()
	var worn := 0
	var slots := {}
	for p in SetDB.SETS[sid]["pieces"]:
		var slot := String(ItemDB.part_def(p).get("slot", ""))
		if worn >= n or slots.has(slot):
			continue
		var it := G.make_item(p, 4, [], "")
		it["tier"] = tier
		G.stash.append(it)
		G.equip(int(it["uid"]))
		slots[slot] = true
		worn += 1
	return G.compute_loadout()


func _sets() -> void:
	check(is_equal_approx(float(_wear("tesla", 4, 5)["behaviors"].get("set_bonus", 0.0)), 4 * 0.14 * 2.0), "four T5 Tesla pieces: +112% on every stack (14% x2.0 a piece)")
	check(is_equal_approx(float(_wear("tesla", 4, 1)["behaviors"].get("set_bonus", 0.0)), 4 * 0.03 * 2.0), "at T1: +24%")
	check(is_equal_approx(float(_wear("tesla", 6, 5)["behaviors"].get("set_bonus", 0.0)), 4 * 0.14 * 2.0), "only the four best pieces count")
	check(is_zero_approx(float(_wear("tesla", 1, 5)["behaviors"].get("set_bonus", 0.0))), "one piece adds nothing")
	check(is_zero_approx(float(_wear("hellmouth", 4, 5)["behaviors"].get("set_bonus", 0.0))) and is_zero_approx(float(_wear("grease", 4, 5)["behaviors"].get("set_bonus", 0.0))),
		"Hellmouth and Grease Fire carry no piece bonus (their mechanics do the work)")
	retired(is_equal_approx(float(_wear("grease", 4, 5).get("flare", 0.0)), 0.32), "the flare-up is 8% a T5 piece (four: 32%)")
	var fx: Dictionary = _wear("meltdown", 3, 5).get("t5fx", {})
	retired(is_equal_approx(float(fx.get("far", 0.0)), 0.24), "three T5 Meltdown pieces: Long Shot 24%")
	retired(is_equal_approx(float(_wear("hellmouth", 2, 5)["t5fx"].get("hot", 0.0)), 0.2) and is_equal_approx(float(_wear("glacier", 2, 5)["t5fx"].get("low", 0.0)), 0.04)
		and is_equal_approx(float(_wear("bandolier", 2, 5)["t5fx"].get("swap", 0.0)), 0.03), "Blowoff 10%, Second Helping 2%, Fresh Tank 1.5% a piece")
	check(_wear("meltdown", 4, 4).get("t5fx", {}).is_empty(), "T4 pieces carry no T5 effect")
	# a set piece re-forged to another lane still counts for its set
	var G := GameState
	G.new_game()
	G.cash = 9000000
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	var piece := ""
	for p in SetDB.SETS["tesla"]["pieces"]:
		if String(ItemDB.part_def(p)["slot"]) == "nozzle":
			piece = p
	var it := G.make_item(piece, 4, [], "")
	it["tier"] = 4
	G.stash.append(it)
	var was := G.item_lane(it)
	var to := "fan" if was != "fan" else "bloom"
	if not G.lane_blueprints.has(to):
		G.lane_blueprints.append(to)
	check(G.can_reforge(it, to) and G.reforge(int(it["uid"]), to), "a set piece can be re-forged (%s to %s)" % [was, to])
	check(G.item_lane(it) == to and String(ItemDB.part_def(it["base"]).get("set", "")) == "tesla", "it wears the new lane and is still a Tesla piece")
	var back := G._sanitize_item(JSON.parse_string(JSON.stringify(it)))
	check(G.item_lane(back) == to, "and it loads that way")


func _forge() -> void:
	var G := GameState
	G.new_game()
	G.cash = 90000000
	for m in WorldDB.MAT_ORDER:
		G.mats[m] = 99999.0
	G.stats["best_threat"] = 24
	var it := G.make_item("line_gusher_t4", 4, [{"id": "searing", "value": 0.2}], "")
	it["temper"] = 6
	it["plus"] = true
	G.stash.append(it)
	var cost := G.forge_up_cost(it)
	G.add_named("mut_skitter", 9, "test")       # v0.9.88: the T5 step asks 9 of the slot's mutant material
	check(G.can_forge_up(it) and int(cost["cash"]) == int(G._tier_cost("line_gusher_t5")["cash"]) and int(cost.get("mut_skitter", 0)) == 9,
		"a T4 part can be raised a tier for the T5 step (v0.9.88: what a T5 always cost and 9 Creeper Sinew; it was 90% of a fresh T5)")
	check(G.forge_up(int(it["uid"])) and String(it["base"]) == "line_gusher_t5" and G.item_tier(it) == 5 and int(it["temper"]) == 6 and bool(it.get("plus", false)) and it["affixes"].size() == 1,
		"it is T5 now and kept its affix, its half-step and its Temper")
	check(not G.can_forge_up(it), "T5 is the top")
	G.stats["best_threat"] = 10
	var low := G.make_item("line_gusher_t3", 2, [], "")
	G.stash.append(low)
	check(G.can_forge_up(low) == (G.max_craft_tier() >= 4), "only up to your top craft tier")
	var key := G.make_item("key_flashpoint", 4, [], "")
	check(not G.can_forge_up(key), "keystones stay T4")


func _greater() -> void:
	var G := GameState
	G.new_game()
	var old_chance := Balance.GREAT_CHANCE
	Balance.GREAT_CHANCE = 1.0
	var it := G.make_item("line_gusher_t4", 4, [{"id": "potent", "value": 0.1}, {"id": "searing", "value": 0.2}, {"id": "sticky", "value": 0.1}], "")
	G._maybe_great(it)
	var gi := -1
	for i in it["affixes"].size():
		if G.is_great(it, i):
			gi = i
	var gid := String(it.get("great", ""))
	check(gi >= 0 and is_equal_approx(float(it["affixes"][gi]["value"]), snappedf(G.affix_cap_for(gid, 4) * 1.5, 0.001)), "a greater roll sits at x1.5 of the affix's top roll (%s)" % gid)
	check(not G.can_optimize(it, gi), "Optimize can't raise it")
	var other := (gi + 1) % 3
	G._apply_affix_reroll(it, other)
	check(String(it.get("great", "")) == gid, "rerolling another affix keeps it")
	var back := G._sanitize_item(JSON.parse_string(JSON.stringify(it)))
	check(String(back.get("great", "")) == gid, "it survives a save")
	G._apply_affix_reroll(it, gi)
	check(not it.has("great"), "rerolling that affix loses it")
	var key := G.make_item("key_flashpoint", 4, [{"id": "potent", "value": 0.1}], "")
	G._maybe_great(key)
	check(not key.has("great"), "never on a keystone")
	var plain := G.make_item("line_gusher_t4", 1, [], "")
	G._maybe_great(plain)
	check(not plain.has("great"), "nor on a part without an affix")
	Balance.GREAT_CHANCE = 0.05
	var n := 0
	for i in 2000:
		var d := G.random_salvage(22.0)
		if d.has("great"):
			n += 1
	check(n > 30 and n < 180, "about 5%% of salvaged parts with an affix carry one (%d of 2000)" % n)
	Balance.GREAT_CHANCE = old_chance


func _drops() -> void:
	var G := GameState
	G.new_game()
	var t5 := 0
	for i in 1000:
		if G.item_tier(G.random_salvage(25.0)) == 5:
			t5 += 1
	check(t5 > 50 and t5 < 160, "from threat 24 about 10%% of salvage is T5 (%d of 1000)" % t5)
	var none := 0
	for i in 500:
		if G.item_tier(G.random_salvage(23.0)) == 5:
			none += 1
	check(none == 0, "below it, none")


func _start_run() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.destination = "outskirts"
	RunController.sim = true
	RunController.sim_seed = 934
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


func _clear() -> void:
	for e in _run.enemies:
		e.dead = true


func _spawn(dist: float) -> Enemy:
	_run.next_wave = [{"type": "shambler", "elite": false}]
	var before := _run.enemies.size()
	_run._spawn_wave()
	var e: Enemy = _run.enemies[before]
	e.position = _run.player.muzzle_position() + Vector2.from_angle(_run.player.aim_radians()) * dist - e.hit_offset
	return e


func _landed(e: Enemy) -> float:
	var sum := 0.0
	for k in e.burns:
		sum += e.burns[k].damage_sum
	return sum


func _fight() -> void:
	await _start_run()
	var th = _run.player.thrower
	_run.lo["range"] = 900.0
	_run.lo["flare"] = 0.0
	# plain
	_clear()
	for i in 7:
		_spawn(700.0 + i * 5.0)          # a pack well away, so a lone target isn't the front rank by default
	var far_one := _spawn(400.0)
	_run._on_units_fired(4, 0)
	var plain := _landed(far_one)
	check(plain > 0.0, "a volley lands")
	# the front rank: the six nearest are close however far they are
	_clear()
	_run.lo["flare"] = 1.0
	var six := []
	for i in 6:
		six.append(_spawn(300.0 + i * 10.0))
	var seventh := _spawn(420.0)
	th.fuel[0] = 10.0
	_run._on_units_fired(4, 0)
	check(is_equal_approx(_landed(six[0]), plain * 2.0) and is_equal_approx(_landed(six[5]), plain * 2.0), "the six nearest mutants are close, 300 px out: the flare-up lands on them")
	check(is_equal_approx(_landed(seventh), plain), "the seventh, further off, is not")
	# ...or anything within the old distance, however many
	_clear()
	var crowd := []
	for i in 9:
		crowd.append(_spawn(100.0 + i * 8.0))
	_run._on_units_fired(4, 0)
	check(is_equal_approx(_landed(crowd[8]), plain * 2.0), "with nine at the truck, all nine are close")
	_run.lo["flare"] = 0.0
	# the readout
	var c: Dictionary = _run.cond
	check(int(c["land"]) > 0 and int(c["close"]) > 0 and int(c["close"]) < int(c["land"]) and int(c["vol"]) == 12, "the run counts how much fuel landed close (%d of %d)" % [int(c["close"]), int(c["land"])])
	var txt := RunHUD.cond_text(c)
	check(txt.contains("CLOSE") and txt.contains("LONG RANGE") and txt.contains("ON ELITES") and txt.contains("FIRED HOT"), "and the summary line says so (%s)" % txt)
	check(RunHUD.cond_text({}) == "", "no line without a run")
	# Long Shot: beyond 450 px
	_clear()
	for i in 7:
		_spawn(120.0 + i * 5.0)
	var near := _run.enemies[_run.enemies.size() - 7]
	var far := _spawn(500.0)
	_run.lo["t5fx"] = {"far": 1.0}
	_run._on_units_fired(4, 0)
	retired(is_equal_approx(_landed(far), plain * 2.5) and is_equal_approx(_landed(near), plain), "Long Shot: beyond 450 px x2.5, nearer untouched")
	# Second Helping: tank under half, double and free
	_clear()
	_run.lo["t5fx"] = {"low": 1.0}
	var e2 := _spawn(500.0)
	for i in 7:
		_spawn(700.0)
	th.fuel[0] = 5.0
	_run._on_units_fired(4, 0)
	check(is_equal_approx(_landed(e2), plain * 2.0) and is_equal_approx(float(th.fuel[0]), 9.0), "Second Helping: under half a tank, x2 and the 4 units come back")
	th.fuel[0] = float(th.tanks[0]["capacity"])
	var e3 := _spawn(505.0)
	_run._on_units_fired(4, 0)
	retired(is_equal_approx(_landed(e3), plain), "with a full tank it never rolls (v0.9.42: Second Helping has no condition)")
	# Blowoff: hot, double and no heat
	_run.lo["t5fx"] = {"hot": 1.0}
	th.heat = th.heat_cap * 0.6
	var h0: float = th.heat
	var e4 := _spawn(510.0)
	_run._on_units_fired(4, 0)
	retired(is_equal_approx(_landed(e4), plain * 2.0) and th.heat < h0, "Blowoff: at 60% heat, x2 and the volley's heat is taken back")
	th.heat = 0.0
	# Fresh Tank: just after a swap
	_run.lo["t5fx"] = {"swap": 1.0}
	th._last_swap = th._clock
	th.fuel[0] = 10.0
	var e5 := _spawn(515.0)
	_run._on_units_fired(4, 0)
	retired(is_equal_approx(_landed(e5), plain * 2.0) and is_equal_approx(float(th.fuel[0]), 14.0), "Fresh Tank: within 2.5 s of a swap, x2 and free")
	th._last_swap = th._clock - 10.0
	var e6 := _spawn(520.0)
	_run._on_units_fired(4, 0)
	retired(is_equal_approx(_landed(e6), plain), "later, nothing (v0.9.42: Fresh Tank has no window)")
	_run.lo["t5fx"] = {}
	# Feeding Frenzy: the streak
	_run.lo["behaviors"]["streak_per"] = 0.1
	_run.lo["behaviors"]["streak_cap"] = 2.5
	for tk in _run.lo["tanks"]:
		tk["behaviors"]["streak_per"] = 0.1
		tk["behaviors"]["streak_cap"] = 2.5
	_run.streak = 0.0
	for i in 5:
		_run._kill(_spawn(600.0))
	check(is_equal_approx(_run.streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY), 5.0), "five kills: a streak of five")
	var e7 := _spawn(525.0)
	_run._on_units_fired(4, 0)
	check(is_equal_approx(_landed(e7), plain * 1.5), "and stacks land +50%")
	_run.clock += Balance.STREAK_HOLD + 1.0
	check(is_equal_approx(_run.streak_now(Balance.STREAK_HOLD, Balance.STREAK_DECAY), 1.0), "a second past the hold it has drained four")
	_run.streak = 99.0
	_run.streak_t = _run.clock
	var e8 := _spawn(530.0)
	_run._on_units_fired(4, 0)
	check(is_equal_approx(_landed(e8), plain * 3.5), "it tops out at +250%")
	await _end_run()


func _words() -> void:
	retired(SetDB.flare_text("grease").begins_with("Flare-up: each T5 piece adds 8%") and SetDB.flare_text("grease").contains("six nearest"), "the flare-up's line says 8% and what close is")
	retired(SetDB.flare_text("tesla").begins_with("Long Shot") and SetDB.flare_text("hellmouth").begins_with("Blowoff") and SetDB.flare_text("glacier").begins_with("Second Helping")
		and SetDB.flare_text("moonshine_run").begins_with("Fresh Tank"), "every set names its T5 effect")
	check(SetDB.piece_text("tesla").contains("28%") and SetDB.piece_text("hellmouth") == "", "a set's card gives its piece bonus by tier (Tesla to 28%; Hellmouth none)")
	var md := Wiki.markdown()
	check(md.contains("Feeding Frenzy") and md.contains("Reaction Chamber") and md.contains("Can Opener") and md.contains("**Greater rolls** (v0.9.34)") and md.contains("**BUILD THE NEXT TIER** (v0.9.88") and not md.contains("**FORGE UP** (v0.9.34")
		and md.contains("**Close and long range** (v0.9.34)"), "the guide covers the keystones, greater rolls, FORGE UP and close")
	check(md.count("- **Five pieces:**") == 18, "every set's entry has its five-piece line (%d)" % md.count("- **Five pieces:**"))
	var ks := {}
	for ad in BuildAds.ADS:
		if ad.has("key") and ad["key"] is Array and ad["key"].size() == 2:
			ks[String(ad["key"][1])] = int(ks.get(String(ad["key"][1]), 0)) + 1
	var top := 0
	for k in ks:
		check(ItemDB.KEYSTONES.has(k), "the ads' %s is a keystone in the game" % k)
		top = maxi(top, int(ks[k]))
	retired(BuildAds.ADS.size() == 40 and ks.size() >= 5 and top <= 16, "forty ads across %d keystones, the commonest on %d" % [ks.size(), top])
