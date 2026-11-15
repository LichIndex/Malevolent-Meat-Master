extends Node
## v0.9.59 checks: every place has its own fight backdrop, anchored at the screen's bottom-left and
## covering any screen.
##   godot --headless --path . res://tests/v0959_test.tscn

var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	var G := GameState
	G.save_path = "user://v0959_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 959, "the build is v0.9.59 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.58"), "a v0.9.58 save is offered")
	check(WorldDB.DESTINATIONS.size() == 16, "sixteen places")
	var seen := {}
	for d in WorldDB.DESTINATIONS:
		var id := "bg_" + String(d)
		var ok := Art.has_sprite(id) and Art.texture(id) != null
		check(ok, "%s has its own backdrop" % WorldDB.DESTINATIONS[d]["name"])
		if ok:
			var t := Art.texture(id)
			var k := Art.scale_of(id)
			seen[t] = true
			check(t.get_width() * k >= 2560.0 and t.get_height() * k >= 720.0 and k <= 1.0, "%s: at least two 1280 screens wide and one high at its scale (%d x %d)" % [d, t.get_width() * k, t.get_height() * k])
	check(seen.size() == 16, "sixteen different paintings")
	# v0.9.60: the adjusted paintings have flat ground for the whole field
	for d in WorldDB.DESTINATIONS:
		var def: Dictionary = Art.def("bg_" + String(d))
		var top: float = 720.0 - float(def.get("ground", 0)) * float(def.get("scale", 1.0)) * RunController.BG_FIT
		check(def.has("ground") and top <= Balance.ARENA_TOP - 8.0 and top >= Balance.ARENA_TOP - 40.0, "%s: its painted ground starts just above the far lane (y %d; the field is %d to %d)" % [d, top, Balance.ARENA_TOP, Balance.ARENA_BOTTOM])
	G.new_game()
	for case in [["outskirts", Vector2(1280, 720)], ["scrap_mountain", Vector2(1920, 1080)], ["neon_strip", Vector2(2560, 1440)], ["bloat_marsh", Vector2(3440, 1440)], ["food_court", Vector2(1280, 1024)]]:
		G.destination = case[0]
		G.prepare_run()
		Settings.test_screen = case[1]
		var run = load("res://scenes/run.tscn").instantiate()
		add_child(run)
		await get_tree().process_frame
		await get_tree().process_frame
		var bg: Sprite2D = run.background
		var sz: Vector2 = case[1]
		var tw: float = bg.texture.get_width() * bg.scale.x
		var th: float = bg.texture.get_height() * bg.scale.y
		check(bg.texture == Art.texture("bg_" + String(case[0])) and bg.modulate == Color.WHITE, "%s: the fight shows its own backdrop, untinted" % case[0])
		check(is_equal_approx(bg.position.x, -run.VIEW_LEFT) and is_equal_approx(bg.position.y + th, 720.0), "%s at %s: its bottom-left corner is the view's (v0.9.62: the view sits VIEW_LEFT px left)" % [case[0], sz])
		check(th * run.field_scale >= sz.y - 0.5 and tw * run.field_scale * (run._bg_more.size() + 1) >= sz.x - 2.0, "%s at %s: it covers the screen (%d x %d, %d more beside it)" % [case[0], sz, tw, th, run._bg_more.size()])
		check(run._sky == null or not run._sky.visible, "%s at %s: no flat sky above it" % [case[0], sz])
		check(is_equal_approx(run._field_top, Balance.ARENA_TOP) and run.ground_top() <= run._field_top - run.GROUND_FEET + 0.01, "%s: the field keeps its lanes and they are on the painted ground (ground from y %d)" % [case[0], run.ground_top()])
		var ys := []
		for i in 40:
			run._spawn_wave()
		run._spawn_boss()
		for e in run.enemies:
			ys.append(e.position.y)
		check(not ys.is_empty() and (ys.min() >= run.ground_top() + run.GROUND_FEET - 0.01 and ys.max() <= Balance.ARENA_BOTTOM + 0.01), "%s: every mutant starts on the ground (%d mutants, y %d to %d)" % [case[0], ys.size(), ys.min() if not ys.is_empty() else 0, ys.max() if not ys.is_empty() else 0])
		check(bg.scale.x >= Art.scale_of("bg_" + String(case[0])) * RunController.BG_FIT - 0.001, "%s at %s: never drawn smaller than on a 1280 screen" % [case[0], sz])
		if sz == Vector2(1280, 1024):
			Settings.test_screen = Vector2(1280, 720)
			Settings.screen_resized.emit(Settings.screen_size())
			check(is_equal_approx(bg.scale.x, Art.scale_of("bg_food_court") * RunController.BG_FIT) and is_equal_approx(bg.position.y + bg.texture.get_height() * bg.scale.y, 720.0), "a smaller screen puts it back at its own scale")
		run.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	Settings.test_screen = Vector2.ZERO
	# a backdrop with less ground than the field pulls the far lane down onto it
	G.destination = "outskirts"
	G.prepare_run()
	var thin = load("res://scenes/run.tscn").instantiate()
	add_child(thin)
	await get_tree().process_frame
	thin.set_ground(300.0)                              # 300 x 0.748 = 224 px of ground: it starts at y 496
	check(thin._field_top > Balance.ARENA_TOP + 80.0 and is_equal_approx(thin._field_top, thin.ground_top() + thin.GROUND_FEET), "thin ground: the field's far edge comes down to it (y %d)" % thin._field_top)
	for e in thin.enemies.duplicate():
		e.queue_free()
	thin.enemies.clear()
	for i in 40:
		thin._spawn_wave()
	var lo := 9999.0
	for e in thin.enemies:
		lo = minf(lo, e.position.y)
	check(lo >= thin._field_top - 0.01 and lo < 9000.0, "and no mutant starts above it (highest at y %d)" % lo)
	thin.queue_free()
	await get_tree().process_frame
	print("v0.9.59 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
