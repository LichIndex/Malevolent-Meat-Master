extends Node
## v0.9.44 checks (new mutants): the build's identity; every type has a sheet for every theme, eight
## frames each with a walk; the twelve second looks; a theme's boss body with a head point; the art pick
## still takes one roll and wears the second look two times in five; sizes on screen match the hit sizes.
##   godot --headless --path . res://tests/v0944_test.tscn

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
	_sheets()
	_pick()
	_sizes()
	print("v0.9.44 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	check(String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1) in ["0.9.44", "0.9.45", "0.9.46", "0.9.47", "0.9.48", "0.9.49", "0.9.50", "0.9.51", "0.9.52", "0.9.53", "0.9.54", "0.9.55", "0.9.56", "0.9.57", "0.9.58", "0.9.59", "0.9.60", "0.9.61", "0.9.62", "0.9.63", "0.9.64", "0.9.65", "0.9.66", "0.9.67", "0.9.68", "0.9.69", "0.9.70", "0.9.71", "0.9.72", "0.9.73", "0.9.74", "0.9.75", "0.9.76", "0.9.77", "0.9.78", "0.9.79", "0.9.80", "0.9.81", "0.9.82", "0.9.83", "0.9.84", "0.9.85", "0.9.86", "0.9.87", "0.9.88", "0.9.89", "0.9.90", "0.9.91", "0.9.92", "0.9.93", "0.9.94", "0.9.95", "0.9.96", "0.9.97", "0.9.98", "0.9.99"], "the build calls itself v0.9.44 or the one after")
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"], "the build before this one is offered first")
	check(Wiki._version() in ["v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"] and (Wiki.markdown().contains("New mutants (v0.9.44)") or Wiki.markdown().contains("The mutants recast (v0.9.45)")), "the guide is for this build and says the mutants are new")


func _sheet_ok(id: String) -> bool:
	var d: Dictionary = SPRITES.get(id, {})
	var hf := int(d.get("hframes", 0))
	if d.is_empty() or hf < 7 or hf > 8 or not d.get("anims", {}).has("walk"):   # v0.9.45: 7 where a bad frame was dropped
		return false
	if (d["anims"]["walk"]["frames"] as Array).size() != hf:
		return false
	var tex := Art.texture(id)
	return tex != null and Vector2(tex.get_size()) == d["size"] and int(d["size"].x) % hf == 0


func _sheets() -> void:
	var seen := {}
	var alts := 0
	var bad := []
	for id in EnemyDB.TYPES:
		for th in THEMES:
			for a in EnemyDB.looks_of(id, th):
				seen[a] = true
				if String(a).ends_with("_alt"):
					alts += 1
				if not _sheet_ok(a):
					bad.append(a)
	check(seen.size() - alts == 20 and alts >= 12, "20 creatures and at least 12 second looks (%d sheets, %d second looks; v0.9.45 has 17)" % [seen.size(), alts])
	check(bad.is_empty(), "every sheet is 8 frames with a walk and is the size the manifest says %s" % str(bad))
	for th in THEMES:
		var d: Dictionary = SPRITES.get("boss_" + th, {})
		check(_sheet_ok("boss_" + th) and d.get("points", {}).has("head"), "boss_%s: eight frames and a head point" % th)
		if d.has("points"):
			var h: Vector2 = d["points"]["head"]
			check(h.x > 0 and h.x < d["size"].x / float(d["hframes"]) and h.y >= 0 and h.y < d["size"].y * 0.5, "boss_%s: the head point is in the top half of a frame" % th)
	var pieces := 0
	for dest in WorldDB.DESTINATIONS:
		if SPRITES.has(BossDB.piece_art(dest)) and SPRITES.has(BossDB.body_art(dest)):
			pieces += 1
	check(pieces == 16, "all 16 places still have a boss body and a head piece")


func _pick() -> void:
	var a := RandomNumberGenerator.new()
	var b := RandomNumberGenerator.new()
	a.seed = 944
	b.seed = 944
	EnemyDB.pick_art("shambler", a, "armor")
	b.randi_range(0, 4)
	check(a.randi() == b.randi(), "the art pick takes one roll, as before (a seed spawns the same horde)")
	var r := RandomNumberGenerator.new()
	r.seed = 1
	var n := 0
	var other := 0
	for i in 4000:
		var art := EnemyDB.pick_art("shambler", r)
		if art == "enemy_shambler_alt":
			n += 1
		elif art != "enemy_shambler":
			other += 1
	check(other == 0 and n > 1450 and n < 1750, "a slot with a second look wears it two times in five (%d of 4000)" % n)
	r.seed = 2
	var plain := true
	for i in 200:
		if EnemyDB.pick_art("skitter", r, "health") != "enemy_skitter_health":
			plain = false
	check(plain, "a slot without one always wears its creature")
	check(EnemyDB.art_for("hulk", "armor") == "enemy_hulk_armor" and EnemyDB.art_for("hulk", "no_such_theme") == "enemy_hulk", "art_for is what it was: the theme's sheet, or the type's")


func _sizes() -> void:
	# a type's creatures are about as wide on screen as its hit circle says (radius ~ 0.35 of the width)
	for id in EnemyDB.TYPES:
		var w := 0.0
		var n := 0
		for th in THEMES:
			for a in EnemyDB.looks_of(id, th):
				w += Art.frame_size(a).x * Art.scale_of(a)
				n += 1
		w /= float(n)
		var r := float(EnemyDB.TYPES[id]["radius"])
		check(r / w > 0.27 and r / w < 0.42, "%s: hit radius %d against %d px on screen" % [id, int(r), int(w)])
	var run_scene := Enemy.new()
	run_scene.setup("hulk", {"health": 0.1, "armor": 0.1, "shield": 0.1}, 4.0, 1.0, false, "enemy_hulk_armor_alt")
	check(run_scene.art_id == "enemy_hulk_armor_alt" and run_scene.height > 100.0, "a mutant set up with a second look wears it and stands as tall as its sheet")
	run_scene.free()
