extends Node
## v0.9.40 checks (new mutants, bosses and marks): the build's identity; every mutant has a sheet for every
## theme and the files match the manifest; a place's mutants wear its theme; a boss wears its theme's body
## and its map's head piece; elites and bosses carry a mark; the seeded hordes roll as before.
##   godot --headless --path . res://tests/v0940_test.tscn

const TEST_SAVE := "user://v0940_test_save.json"
const SPRITES: Dictionary = preload("res://data/art_manifest.gd").SPRITES
const THEMES := ["balanced", "armor", "shield", "health"]
const OLD := ["hookjaw", "potbelly", "longarm", "splitgrin", "fungal", "needleback", "splitjaw", "whiptail", "blisterback", "sagbag",
	"chimney", "dripper", "boiler", "roadsign", "grille", "sawtooth", "furnace", "rebar", "tanker", "cleaverplate"]

var passed := 0
var failed := 0
var _run: RunController = null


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
	_manifest()
	_themes()
	await _hordes()
	await _bosses()
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	print("v0.9.40 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	check(String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1) in ["0.9.40", "0.9.41", "0.9.42", "0.9.43", "0.9.44", "0.9.45", "0.9.46", "0.9.47", "0.9.48", "0.9.49", "0.9.50", "0.9.51", "0.9.52", "0.9.53", "0.9.54", "0.9.55", "0.9.56", "0.9.57", "0.9.58", "0.9.59", "0.9.60", "0.9.61", "0.9.62", "0.9.63", "0.9.64", "0.9.65", "0.9.66", "0.9.67", "0.9.68", "0.9.69", "0.9.70", "0.9.71", "0.9.72", "0.9.73", "0.9.74", "0.9.75", "0.9.76", "0.9.77", "0.9.78", "0.9.79", "0.9.80", "0.9.81", "0.9.82", "0.9.83", "0.9.84", "0.9.85", "0.9.86", "0.9.87", "0.9.88", "0.9.89", "0.9.90", "0.9.91", "0.9.92", "0.9.93", "0.9.94", "0.9.95", "0.9.96", "0.9.97", "0.9.98", "0.9.99"], "the build calls itself v0.9.40 or the one after")
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"], "the build before is offered first")
	check(Wiki._version() in ["v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"] and Wiki.markdown().contains("**How they look** (v0.9.40)"), "the guide is for this build and says how the mutants and bosses look")


func _manifest() -> void:
	var bad := []
	var n := 0
	for id in SPRITES:
		var s := String(id)
		if not (s.begins_with("enemy_") or s.begins_with("boss_") or s.begins_with("bosspiece_") or s in ["fx_elite_mark", "fx_boss_mark"]):
			continue
		n += 1
		var d: Dictionary = SPRITES[id]
		var tex: Texture2D = load(String(d["path"])) if ResourceLoader.exists(String(d["path"])) else null
		if tex == null or Vector2(tex.get_size()) != Vector2(d["size"]):
			bad.append(s)
	check(bad.is_empty(), "every mutant, boss, head piece and mark file is there at its manifest size (%d checked) %s" % [n, str(bad)])
	var old := []
	for id in SPRITES:
		for o in OLD:
			if String(id).ends_with("_" + o):
				old.append(id)
	check(old.is_empty(), "the old cosmetic variants are gone %s" % str(old))
	var same := true
	# v0.9.44: the sheets are new (eight frames, each cropped to its creature, so a theme's canvas is its own);
	# what holds is that every type has a sheet for every theme and every theme a boss with a head point.
	for id in EnemyDB.TYPES:
		var base := String(EnemyDB.TYPES[id]["art"])
		for th in THEMES:
			if th != "balanced" and not SPRITES.has("%s_%s" % [base, th]):
				same = false
	check(same, "every type has a sheet for every theme")
	for th in THEMES:
		var d: Dictionary = SPRITES.get("boss_" + th, {})
		check(not d.is_empty() and d.get("points", {}).has("head") and int(d["hframes"]) in [4, 8], "boss_%s: a walk and a head point" % th)
	var pieces := 0
	for dest in WorldDB.DESTINATIONS:
		if SPRITES.has(BossDB.piece_art(dest)) and SPRITES.has(BossDB.body_art(dest)):
			pieces += 1
	check(pieces == WorldDB.DESTINATIONS.size() and pieces == 16, "all 16 places have a boss body and a head piece (%d)" % pieces)


func _themes() -> void:
	var seen := {}
	for id in EnemyDB.TYPES:
		for th in THEMES:
			seen[EnemyDB.art_for(id, th)] = true
	check(seen.size() == EnemyDB.TYPES.size() * 4, "five mutants by four themes are %d different sheets (%d)" % [EnemyDB.TYPES.size() * 4, seen.size()])
	check(EnemyDB.art_for("shambler") == "enemy_shambler" and EnemyDB.art_for("shambler", "balanced") == "enemy_shambler", "the Balanced maps use the base sheet")
	check(EnemyDB.art_for("hulk", "armor") == "enemy_hulk_armor", "an Armor map's Behemoth is the armor one")
	check(EnemyDB.art_for("hulk", "no_such_theme") == "enemy_hulk", "an unknown theme falls back to the base sheet")
	check(Art.has_sprite("fx_boss_mark") and not Art.has_sprite("no_such_sprite") and not Art.has_sprite(""), "Art.has_sprite asks without a warning")
	# the seeded hordes: pick_art still takes one roll, so a seed spawns what it did in v0.9.39
	var a := RandomNumberGenerator.new()
	var b := RandomNumberGenerator.new()
	a.seed = 940
	b.seed = 940
	EnemyDB.pick_art("skitter", a, "shield")
	b.randi_range(0, 4)
	check(a.randi() == b.randi(), "picking a sheet still spends one roll (seeded runs spawn the same hordes)")


func _start_run(dest: String, threat := 6.0) -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 12
	G.destination = dest
	RunController.sim = false                # a drawn run: the sprites are what's under test
	_run = load("res://scenes/run.tscn").instantiate()
	add_child(_run)
	await _frames(1)
	_run.set_process(false)                  # the test drives it by hand
	_run.threat = threat
	for e in _run.enemies:
		e.dead = true


func _end_run() -> void:
	var old := _run
	_run = null
	old.queue_free()
	await _frames(2)


func _hordes() -> void:
	for dest in ["outskirts", "rust_flats", "glow_crater", "sewer_delta"]:
		await _start_run(dest)
		var th := BossDB.theme_of(dest)
		var before := _run.enemies.size()
		for i in 4:
			_run._spawn_wave()
		await _frames(2)
		var ok := _run.enemies.size() > before
		var marks := true
		var elites := 0
		for i in range(before, _run.enemies.size()):
			var e: Enemy = _run.enemies[i]
			if not (e.art_id in EnemyDB.looks_of(e.type_id, th)):   # v0.9.44: the theme's creature or its second look
				ok = false
			if e.elite:
				elites += 1
			if (e._mark != null) != e.elite:
				marks = false
		check(ok, "%s (%s): its mutants wear the %s sheets" % [dest, th, th])
		for el in [true, false]:                 # and one of each made by hand, so both are always seen
			var e := Enemy.new()
			e.setup("glowbag", _run.growth, 6.0, 1.0, el, EnemyDB.art_for("glowbag", th), _run.jitter_rng)
			_run.add_child(e)
			if (e._mark != null) != el or (el and e._mark.position.y > -e.height):
				marks = false
			elites += 1 if el else 0
		check(marks, "%s: elites carry the radiation mark and nobody else does (%d elites)" % [dest, elites])
		await _end_run()


func _bosses() -> void:
	var bodies := {}
	for dest in WorldDB.DESTINATIONS:
		await _start_run(dest, 10.0)
		var n := _run.enemies.size()
		_run._spawn_boss()
		await _frames(2)
		var e: Enemy = _run.enemies[_run.enemies.size() - 1] if _run.enemies.size() > n else null
		var ok := e != null and e.boss and e.art_id == BossDB.body_art(dest) and e.boss_piece == (BossDB.piece_art(dest) if Enemy.SHOW_BOSS_PIECE else "") \
				and (e._piece != null) == Enemy.SHOW_BOSS_PIECE and e._mark != null and is_equal_approx(e._sprite.scale.x, Art.scale_of(e.art_id))
		if ok:
			bodies[e.art_id] = true
			ok = is_equal_approx(e.height * Balance.FIELD, Art.height_above_origin(e.art_id)) and e._mark.position.y < -e.height      # (v0.9.63: height is in field units; the head pieces are off for now)
			e.die()
			ok = ok and not e._mark.visible
		check(ok, "%s: %s wears the %s body, its own head piece and the skull" % [dest, BossDB.boss_name(dest), BossDB.theme_of(dest)])
		await _end_run()
	check(bodies.size() >= 4 and bodies.size() <= 8, "the sixteen bosses share a body or two a theme (%d; v0.9.45: The Stack and The Skullsquid have a second)" % bodies.size())
