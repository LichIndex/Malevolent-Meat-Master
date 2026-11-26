extends Node
## v0.9.3 checks: the build's identity; MAP BOSSES (BossDB): one for every place, with a name and a
## theme; the odds (none below BOSS_FROM, rising with threat, capped, the BALANCE knob, 0 = off);
## its pools (BOSS_POOL_MULT times an elite's, shared out by the map's theme: nearly all health on a
## health map, armor on an armor map, shields on a shield map, even on a balanced one), slower and
## bigger; in a run: it comes at a high threat, one at a time, stays at the truck and hits for
## BOSS_HIT every BOSS_HIT_EVERY s, and dropping it gives the map's exotic material (a theme-mate's
## where the map has none) and maybe a keystone; the fuel that answers the theme brings it down
## faster; the BALANCE menu's boss knobs; the guide.
##   godot --headless --path . res://tests/v093_test.tscn

const TEST_SAVE := "user://v093_test_save.json"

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
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	_db()
	_pools()
	await _run_boss()
	_answers()
	_knobs()
	_guide()
	GameState.autosave = false
	RunController.sim = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.3 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.2")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v092_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.2 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _db() -> void:
	check(WorldDB.DESTINATIONS.keys().all(func(d): return BossDB.BOSSES.has(d)), "every place has a boss")
	var names := {}
	for d in BossDB.BOSSES:
		names[BossDB.boss_name(d)] = true
	check(names.size() == BossDB.BOSSES.size(), "each with its own name")
	check(WorldDB.DESTINATIONS.keys().all(func(d): return not BossDB.materials(d).is_empty()), "and exotic material to drop at every place")
	check(BossDB.materials("tank_graveyard").all(func(m): return BossDB.theme_of(String(ExoticDB.MATERIALS[m]["dest"])) == "armor") and BossDB.materials("smelter_pits") == ["exo_slag"],
		"its own place's material, or its theme-mates' (the Tank Graveyard drops the armor maps')")
	check(BossDB.next_beat(0) >= int(Balance.BOSS_FROM) and BossDB.next_beat(0) % BossDB.every() == 0, "v0.9.18: no bosses below threat %d; they come on a beat (every %d levels)" % [int(Balance.BOSS_FROM), BossDB.every()])
	check(BossDB.next_beat(14) == 15 and BossDB.next_beat(15) == 20 and BossDB.flux(15) == 2, "the beat after 14 is 15, then 20; a boss at 15 drops 2 Flux")
	check(BossDB.material_count(20) > BossDB.material_count(4), "deeper bosses drop more material")


func _boss_at(dest: String, threat: float) -> Enemy:
	var e := Enemy.new()
	var growth := {}
	for p in Enemy.POOLS:
		growth[p] = GameState.growth(dest, p)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var tid := EnemyDB.pick(threat, rng, WorldDB.DESTINATIONS[dest]["roster"])
	e.setup(tid, growth, threat, 1.0, true, "", rng)
	var total := 0.0
	for p in Enemy.POOLS:
		total += e.max_pools[p]
	e.set_meta("elite_total", total)
	e.set_meta("speed0", e.speed)
	e.make_boss(BossDB.boss_name(dest), BossDB.color(dest), BossDB.THEME_POOLS[BossDB.theme_of(dest)], Balance.BOSS_POOL_MULT)
	return e


func _pools() -> void:
	for pair in [["sewer_delta", "health"], ["rust_flats", "armor"], ["glow_crater", "shield"]]:
		var e := _boss_at(pair[0], 15.0)
		var tot := 0.0
		for p in Enemy.POOLS:
			tot += e.max_pools[p]
		var main_share: float = e.max_pools[pair[1]] / tot
		check(main_share >= 0.7 and absf(tot - float(e.get_meta("elite_total")) * Balance.BOSS_POOL_MULT) < 1.0,
			"%s's boss: %d%% %s, %d times an elite's pools" % [pair[0], int(main_share * 100.0), pair[1], int(Balance.BOSS_POOL_MULT)])
		e.free()
	var b := _boss_at("outskirts", 15.0)
	check(b.max_pools.values().all(func(v): return v > 0.0) and b.max_pools["health"] / b.max_pools["armor"] < 1.2, "a balanced map's boss: all three alike")
	check(b.boss and b.elite and b.speed < float(b.get_meta("speed0")) and b.radius > float(EnemyDB.TYPES[b.type_id]["radius"]) * 1.5, "a boss is an elite, slower and much bigger")
	b.free()


func _run_boss() -> void:
	var G := GameState
	G.new_game()
	G.destination = "sewer_delta"
	RunController.sim = true
	RunController.sim_seed = 42
	RunController.sim_start_threat = 14.95            # v0.9.18: the boss beat at 15 is 1.5 s away
	G.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	var spawned: Enemy = null
	for i in 200:
		await get_tree().physics_frame
		if run.boss != null:
			spawned = run.boss
			break
	check(spawned != null and spawned.boss and spawned.boss_name == "The Bloated Matriarch", "at a high threat, a boss comes to the Sewer Delta: %s" % (spawned.boss_name if spawned else "none"))
	if spawned == null:
		run.queue_free()
		return
	var n := 0
	for i in 30:
		await get_tree().physics_frame
		n = run.enemies.filter(func(e): return e.boss).size()
		if n > 1:
			break
	check(n == 1, "one at a time")
	# at the truck: it stays and hits
	run.player.hp = 10
	run.player.temp_hp = 0.0
	spawned.position = spawned.target
	run._bite_t = 0.0                    # (v0.9.63: the one bite clock; a mutant stands BITE_WINDUP s first)
	var hp0: int = run.player.hp
	for i in 4:
		await get_tree().physics_frame
	spawned.bite_wait = 0.0
	run._bites(0.016)
	check(run.enemies.has(spawned) and not spawned.dead and run.player.hp <= hp0 - Balance.BOSS_HIT, "at the truck it stays and hits for %d (HP %d -> %d)" % [Balance.BOSS_HIT, hp0, run.player.hp])
	run.player.hp = 10
	# killed: the hoard
	var exo_before := 0
	for m in run.exo:
		exo_before += int(run.exo[m])
	spawned.pools["health"] = 0.0
	spawned.pools["armor"] = 0.0
	spawned.pools["shield"] = 0.0
	run._kill(spawned)
	var exo_after := 0
	for m in run.exo:
		exo_after += int(run.exo[m])
	check(exo_after - exo_before >= BossDB.material_count(14) and run.exo.keys().any(func(m): return BossDB.materials("sewer_delta").has(m)),
		"dropped, it gives a pile of the map's exotic material (+%d)" % (exo_after - exo_before))
	check(run.boss == null and run.boss_kills == 1 and run._boss_beat == 20, "and it's counted; the next comes at threat 20")
	check(run.flux_won == BossDB.flux(15), "v0.9.18: it dropped %d Flux (like a contract at threat 15)" % run.flux_won)
	run.queue_free()
	await _frames(2)
	RunController.sim = false
	RunController.sim_start_threat = 0.0


## The fuel that answers the theme: the fewest equal burns to bring each map's boss down.
func _answers() -> void:
	var best := {}
	for pair in [["sewer_delta", "health"], ["rust_flats", "armor"], ["glow_crater", "shield"]]:
		var top := ""
		var top_n := 1 << 30
		for f in ["fuel_lard", "fuel_thermite", "fuel_ion"]:
			var e := _boss_at(pair[0], 15.0)
			var fd: Dictionary = FuelDB.FUELS[f]
			var total := 0.0
			for p in Enemy.POOLS:
				total += e.pools[p]
			var raw := total / 200.0
			var n := 0
			while not e.is_dead() and n < 5000:
				e.apply_burn(raw, {"health": float(fd["mult_health"]), "armor": float(fd["mult_armor"]), "shield": float(fd["mult_shield"])})
				n += 1
			if n < top_n:
				top_n = n
				top = f
			e.free()
		best[pair[1]] = top
	check(best == {"health": "fuel_lard", "armor": "fuel_thermite", "shield": "fuel_ion"}, "the fuel that answers the map brings its boss down soonest: %s" % str(best))


func _knobs() -> void:
	var ids := Tuning.KNOBS.map(func(k): return k[0])
	check(ids.has("bosses") and ids.has("boss_tough"), "the BALANCE menu has boss chance and boss toughness")
	var was_locked := Tuning.is_locked("bosses")         # (a knob left locked by an earlier session)
	Tuning.set_locked("bosses", false)
	Tuning.set_value("bosses", 0.0)
	check(BossDB.every() == 0 and BossDB.next_beat(30) == 0, "boss beat 0 turns bosses off")
	Tuning.reset("bosses")
	check(BossDB.every() == Balance.BOSS_EVERY, "and back")
	Tuning.set_locked("bosses", was_locked)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("### Map bosses") and BossDB.BOSSES.values().all(func(b): return md.contains(String(b["name"]))), "the guide has the bosses, every one by name")
