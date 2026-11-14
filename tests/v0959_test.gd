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
		check(is_equal_approx(bg.position.x, 0.0) and is_equal_approx(bg.position.y + th, 720.0), "%s at %s: its bottom-left corner is the screen's" % [case[0], sz])
		check(th >= sz.y - 0.5 and tw * (run._bg_more.size() + 1) >= sz.x - 2.0, "%s at %s: it covers the screen (%d x %d, %d more beside it)" % [case[0], sz, tw, th, run._bg_more.size()])
		check(run._sky == null or not run._sky.visible, "%s at %s: no flat sky above it" % [case[0], sz])
		check(bg.scale.x >= Art.scale_of("bg_" + String(case[0])) - 0.001, "%s at %s: never drawn smaller than on a 1280 screen" % [case[0], sz])
		if sz == Vector2(1280, 1024):
			Settings.test_screen = Vector2(1280, 720)
			Settings.screen_resized.emit(Settings.screen_size())
			check(is_equal_approx(bg.scale.x, Art.scale_of("bg_food_court")) and is_equal_approx(bg.position.y + bg.texture.get_height() * bg.scale.y, 720.0), "a smaller screen puts it back at its own scale")
		run.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	Settings.test_screen = Vector2.ZERO
	print("v0.9.59 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
