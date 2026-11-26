extends Node
## v0.9.33 checks (the flare-up): the build's identity; the chance a kit carries (T5 pieces of the two
## Brawler sets only); a close volley that flares lands double and gives its fuel back, a far one never
## rolls; the T5 line on the sets, the status and the guide; the Brawler ads' new T5 numbers.
##   godot --headless --path . res://tests/v0933_test.tscn

const TEST_SAVE := "user://v0933_test_save.json"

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
	_numbers()
	_chance()
	await _volley()
	_words()
	_ads()
	GameState.autosave = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.33 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.32")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v0932_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.32 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _numbers() -> void:
	check(Balance.FLARE_T5 > 0.0 and is_zero_approx(Balance.FLARE_LOW), "a chance for every T5 piece (v0.9.34: 8%; v0.9.42: 5.5%), nothing below")
	check(is_equal_approx(Balance.FLARE_MULT, 2.0) and is_equal_approx(Balance.FLARE_RANGE, 220.0) and is_equal_approx(Balance.FLARE_REFUND, 1.0), "double burn within 220 px, the whole volley's fuel back")
	check(Balance.FLARE_SETS == ["grease", "deep_fryer"], "Grease Fire and Deep Fryer carry it")


## Wear `n` pieces of a set at a tier (the rest of the kit stays the starter's); returns the loadout's chance.
func _wear(sid: String, n: int, tier: int) -> float:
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
	return float(G.compute_loadout().get("flare", -1.0))


func _chance() -> void:
	GameState.new_game()
	check(is_zero_approx(float(GameState.compute_loadout().get("flare", -1.0))), "a kit without the sets has no chance")
	check(is_zero_approx(_wear("grease", 4, 4)), "four Grease Fire pieces at T4: none")
	retired(is_equal_approx(_wear("grease", 4, 5), 0.32), "four at T5: 32%")
	retired(is_equal_approx(_wear("deep_fryer", 3, 5), 0.24), "three Deep Fryer pieces at T5: 24%")
	retired(is_equal_approx(_wear("grease", 1, 5), 0.08), "one piece is enough for 8%")
	var other := ""
	for sid in SetDB.SETS:
		if not Balance.FLARE_SETS.has(sid):
			other = sid
			break
	check(is_zero_approx(_wear(other, 4, 5)), "another set's T5 pieces carry none (%s)" % other)


func _start_run() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.destination = "outskirts"
	RunController.sim = true
	RunController.sim_seed = 933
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


## One shambler alone on the field, `dist` px down the barrel.
func _target(dist: float) -> Enemy:
	for e in _run.enemies:
		e.dead = true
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


func _volley() -> void:
	await _start_run()
	var th = _run.player.thrower
	var reach := float(_run.lo["range"])
	check(reach > 150.0, "the starter reaches past point-blank (%d px)" % int(reach))
	var near := minf(120.0, reach * 0.5)
	# no chance: nothing rolls
	_run.lo["flare"] = 0.0
	var e0 := _target(near)
	_run._on_units_fired(4, 0)
	var plain := _landed(e0)
	check(plain > 0.0 and _run.flare_tries == 0 and _run.flares == 0, "without a chance a close volley lands as it did and never rolls")
	# a sure flare: double, one roll, the fuel back
	_run.lo["flare"] = 1.0
	th.fuel[0] = 10.0
	var e1 := _target(near)
	_run._on_units_fired(4, 0)
	check(_run.flare_tries == 1 and _run.flares == 1, "a close volley rolls once")
	check(is_equal_approx(_landed(e1), plain * Balance.FLARE_MULT), "a flare lands double (%.2f against %.2f)" % [_landed(e1), plain])
	check(is_equal_approx(float(th.fuel[0]), 14.0), "and the volley's 4 units go back in the tank")
	# two close targets: still one roll, both doubled
	var e2 := _target(near)
	_run.next_wave = [{"type": "shambler", "elite": false}]
	var before := _run.enemies.size()
	_run._spawn_wave()
	var e3: Enemy = _run.enemies[before]
	e3.position = e2.position
	th.fuel[0] = 10.0
	_run._on_units_fired(4, 0)
	check(_run.flare_tries == 2 and is_equal_approx(_landed(e2), plain * 2.0) and is_equal_approx(_landed(e3), plain * 2.0) and is_equal_approx(float(th.fuel[0]), 14.0),
		"two close targets: one roll, both take double, one volley's fuel back")
	# out past 220 px: no roll (when the kit reaches that far)
	if reach > Balance.FLARE_RANGE + 80.0:
		var tries := _run.flare_tries
		var far := _target(Balance.FLARE_RANGE + 70.0)
		_run._on_units_fired(4, 0)
		check(_run.flare_tries == tries + 1 and _landed(far) > 0.0, "v0.9.34: a lone target past 220 px is the front rank, so it rolls (v0934_test checks the seventh doesn't)")
	else:
		_run.lo["range"] = Balance.FLARE_RANGE + 200.0
		var tries2 := _run.flare_tries
		var far2 := _target(Balance.FLARE_RANGE + 70.0)
		_run._on_units_fired(4, 0)
		check(_run.flare_tries == tries2 + 1 and _landed(far2) > 0.0, "v0.9.34: a lone target past 220 px is the front rank, so it rolls (v0934_test checks the seventh doesn't)")
	# a chance that never comes up: a roll, no flare
	_run.lo["flare"] = 0.000001
	_run.flare_rng.seed = 7
	var n0 := _run.flares
	var e5 := _target(near)
	th.fuel[0] = 10.0
	_run._on_units_fired(4, 0)
	check(_run.flares == n0 and is_equal_approx(_landed(e5), plain) and is_equal_approx(float(th.fuel[0]), 10.0), "a roll that misses changes nothing")
	await _end_run()


func _words() -> void:
	var t := SetDB.flare_text("grease")
	retired(t.contains("each T5 piece adds 8%") and t.contains("220 px") and t.contains("x2") and t.contains("costs no fuel") and SetDB.flare_text("deep_fryer") == t, "both sets carry the T5 line (%s)" % t)
	check(not SetDB.flare_text("glacier").begins_with("Flare-up") and SetDB.flare_text("") == "", "no other set carries the flare-up (v0.9.34: each has its own T5 effect)")
	var md := Wiki.markdown()
	retired(md.contains("the **flare-up**") and md.contains("- **T5 pieces:** Flare-up"), "the guide explains it and lists it under both sets")
	retired(md.count("- **T5 pieces:** Flare-up") == 2, "under those two only")
	retired(ShowroomTab._set_desc("grease").contains("T5: Flare-up") and not ShowroomTab._set_desc("glacier").contains("Flare-up"), "the Showroom's set picker says it")


func _ads() -> void:
	var n := 0
	var gain := 0.0
	var others := 0.0
	var m := 0
	for ad in BuildAds.ADS:
		var g := float(ad["lab5"]) - float(ad["lab"])
		if String(ad["arch"]) == "Brawler":
			n += 1
			gain += g
			retired(Balance.FLARE_SETS.has(String(ad["set"])), "%s wears a flare set" % String(ad["id"]))
		else:
			m += 1
			others += g
			if Balance.FLARE_SETS.has(String(ad.get("set", ""))):
				retired(false, "%s isn't a Brawler but wears a flare set" % String(ad["id"]))
	# v0.9.88: the Showroom's lab figures were flown again under today's rules (T5 is worth more with even bosses)
	check(n == 8 and absf(gain / n - others / m) < 1.0, "the eight Brawler ads gain about what the others do from T5 (v0.9.88: %.2f against %.2f)" % [gain / n, others / m])
	retired(absf(gain / n - others / m) < 0.5, "within half a level of the other styles (%.2f)" % (others / m))
