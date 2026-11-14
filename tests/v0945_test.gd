extends Node
## v0.9.45 checks (the mutants recast): the build's identity; the 43 sheets of the new cast, each the
## size its manifest entry says, with a name; the types' new names and their meats; nothing is drawn
## above its own size; a sheet drawn below it is filtered; a theme's second boss body goes to every
## other map; the numbers a mutant fights with are what they were.
##   godot --headless --path . res://tests/v0945_test.tscn

const SPRITES: Dictionary = preload("res://data/art_manifest.gd").SPRITES
const THEMES := ["balanced", "armor", "shield", "health"]

var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	_identity()
	_cast()
	_names()
	_bosses()
	_numbers()
	print("v0.9.45 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	# (v0.9.46: written so it holds for this build and the ones after)
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 945, "the build is v0.9.45 or later")
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir.begins_with("MalevolentMeatMaster_v") and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	check(GameState.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.44"), "a v0.9.44 save is offered")
	check(Wiki.markdown().contains("The mutants recast (v0.9.45)"), "the guide says the cast is new")


func _cast() -> void:
	var sheets := []
	for id in EnemyDB.TYPES:
		for th in THEMES:
			for a in EnemyDB.looks_of(id, th):
				if not sheets.has(a):
					sheets.append(a)
	for th in THEMES:
		sheets.append("boss_" + th)
		if SPRITES.has("boss_%s_alt" % th):
			sheets.append("boss_%s_alt" % th)
	check(sheets.size() == 43, "43 sheets: every creature of the three new sheets is in the game (%d)" % sheets.size())
	var bad := []
	var big := []
	var unnamed := []
	var seven := 0
	for a in sheets:
		var d: Dictionary = SPRITES.get(a, {})
		var hf := int(d.get("hframes", 0))
		var tex := Art.texture(a)
		if d.is_empty() or tex == null or Vector2(tex.get_size()) != d["size"] or hf < 7 or hf > 8 or (d["anims"]["walk"]["frames"] as Array).size() != hf:
			bad.append(a)
			continue
		if hf == 7:
			seven += 1
		if float(d["scale"]) > 1.0:
			big.append(a)
		if String(d.get("name", "")) == "":
			unnamed.append(a)
		var o: Vector2 = d["origin"]
		if o.x < 0 or o.x > d["size"].x / hf or o.y < d["size"].y * 0.8:
			bad.append(a)
	check(bad.is_empty(), "every sheet is the size its entry says, 7 or 8 walk frames, feet at the bottom %s" % str(bad))
	check(seven == 3, "three walks lost a bad frame and have seven (%d)" % seven)
	check(big.is_empty(), "nothing is drawn above the art's own size %s" % str(big))
	check(unnamed.is_empty(), "every creature has a name %s" % str(unnamed))
	check(not SPRITES.has("enemy_hulk_alt"), "a v0.9.44 second look with no successor is gone")
	# a sheet drawn below its own size is filtered; one at its own size keeps hard pixels
	var small := Enemy.new()
	small.setup("skitter", {"health": 0.1, "armor": 0.1, "shield": 0.1}, 4.0, 1.0, false, "enemy_skitter_armor")
	add_child(small)
	var full := Enemy.new()
	full.setup("hulk", {"health": 0.1, "armor": 0.1, "shield": 0.1}, 4.0, 1.0, false, "enemy_hulk_health")
	add_child(full)
	check(small._sprite.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR and full._sprite.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR, "a shrunk sheet is filtered, a full-size one is not")
	small.queue_free()
	full.queue_free()


func _names() -> void:
	var want := {"shambler": "Drudge", "skitter": "Creeper", "glowbag": "Leaker", "scrapper": "Platehide", "hulk": "Behemoth"}
	var ok := true
	for id in want:
		if String(EnemyDB.TYPES[id]["name"]) != want[id]:
			ok = false
	check(ok, "the five types are Drudge, Creeper, Leaker, Platehide and Behemoth")
	check(String(WorldDB.CUTS["shank"]["name"]) == "Drudge Shank" and String(WorldDB.CUTS["brisket"]["name"]) == "Behemoth Brisket" and String(WorldDB.CUTS["belly"]["name"]) == "Leaker Belly", "the meats are named after them")
	check(EnemyDB.creature_name("enemy_shambler", "shambler") == "Fallout Lug" and EnemyDB.creature_name("enemy_skitter_armor") == "Shellhound" and EnemyDB.creature_name("no_such_sheet", "hulk") == "Behemoth", "a sheet's creature has its own name; without one it is the type's")
	var md := Wiki.markdown()
	var old := false
	for w in ["Shambler Shank", "| Skitter |", "| Glowbag |", "| Scrapper |", "| Tumor Hulk |"]:
		if md.contains(w):
			old = true
	check(not old and md.contains("| Behemoth |") and md.contains("Geiger Ghost") and md.contains("Shellhound"), "the guide lists the new types and who is who")
	var prose := true
	for d in WorldDB.DESTINATIONS:
		var s := String(WorldDB.DESTINATIONS[d]["desc"]).to_lower()
		for w in ["skitter", "shambler", "glowbag", "scrapper", "hulk"]:
			if s.contains(w):
				prose = false
	check(prose, "no place's description uses an old name")


func _bosses() -> void:
	for th in THEMES:
		for a in ["boss_" + th, "boss_%s_alt" % th]:
			if not SPRITES.has(a):
				continue
			var d: Dictionary = SPRITES[a]
			var h: Vector2 = d.get("points", {}).get("head", Vector2(-1, -1))
			check(h.x > 0 and h.x < d["size"].x / float(d["hframes"]) and h.y >= 0 and h.y < d["size"].y * 0.6, "%s has a head point in the upper part of a frame" % a)
	var by_theme := {}
	for dest in WorldDB.DESTINATIONS:
		var th := BossDB.theme_of(dest)
		if not by_theme.has(th):
			by_theme[th] = []
		by_theme[th].append(BossDB.body_art(dest))
		check(BossDB.body_art(dest) == BossDB.body_art(dest) and SPRITES.has(BossDB.body_art(dest)) and SPRITES.has(BossDB.piece_art(dest)), "%s: a body that exists, the same every time, and its head piece" % dest)
	check(by_theme["armor"].count("boss_armor") == 2 and by_theme["armor"].count("boss_armor_alt") == 2 and by_theme["health"].count("boss_health_alt") == 2, "a theme's second body goes to two of its four maps")
	check(by_theme["balanced"].count("boss_balanced") == 4 and by_theme["shield"].count("boss_shield") == 4, "a theme with one body gives it to all four")


func _numbers() -> void:
	# pools, speeds, hit sizes and spawn weights as v0.9.44 had them
	var was := {"shambler": [40.0, 0.0, 0.0, 46.0, 30.0, 0, 10.0], "skitter": [16.0, 0.0, 0.0, 105.0, 24.0, 1, 4.0],
		"glowbag": [30.0, 45.0, 0.0, 40.0, 34.0, 2, 3.5], "scrapper": [35.0, 0.0, 70.0, 34.0, 40.0, 3, 3.0], "hulk": [260.0, 0.0, 80.0, 24.0, 60.0, 6, 1.2]}
	var same := EnemyDB.TYPES.size() == 5
	for id in was:
		var t: Dictionary = EnemyDB.TYPES[id]
		if [float(t["health"]), float(t["shield"]), float(t["armor"]), float(t["speed"]), float(t["radius"]), int(t["min_threat"]), float(t["weight"])] != was[id]:
			same = false
	check(same, "every type's pools, speed, hit size, first threat and weight are unchanged")
	var a := RandomNumberGenerator.new()
	var b := RandomNumberGenerator.new()
	a.seed = 945
	b.seed = 945
	EnemyDB.pick_art("glowbag", a, "health")
	b.randi_range(0, 4)
	check(a.randi() == b.randi(), "the art pick still takes one roll (a seed spawns the same horde)")
	for id in EnemyDB.TYPES:
		var w := 0.0
		var n := 0
		for th in THEMES:
			for art in EnemyDB.looks_of(id, th):
				w += Art.frame_size(art).x * Art.scale_of(art)
				n += 1
		w /= float(n)
		var r := float(EnemyDB.TYPES[id]["radius"])
		check(r / w > 0.27 and r / w < 0.42, "%s: hit radius %d against %d px on screen" % [EnemyDB.TYPES[id]["name"], int(r), int(w)])
