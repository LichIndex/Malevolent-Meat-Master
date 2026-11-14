extends Node
## v0.9.49 checks (the counter's cats, redrawn): every coat has an eight-frame sheet at the art's own
## size; the counter walks, turns and high-fives with them.
##   godot --headless --path . res://tests/v0949_test.tscn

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
	G.save_path = "user://v0949_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 949, "the build is v0.9.49 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.48"), "a v0.9.48 save is offered")
	for coat in WorldDB.CATS:
		var art := String(WorldDB.CATS[coat]["art"])
		var tex := Art.texture(art)
		check(tex != null and tex.get_width() == 1024 and tex.get_height() == 128 and Art.hframes(art) == 8, "%s: eight frames of 128" % art)
		var seen := {}
		var ok := true
		for f in 8:
			var at: Texture2D = Art.frame_texture(art, f)
			var img := at.get_image()
			var solid := 0
			for y in range(0, 128, 2):
				for x in range(0, 128, 2):
					if img.get_pixel(x, y).a > 0.5:
						solid += 1
			ok = ok and solid > 400 and solid < 3600 and img.get_pixel(0, 0).a < 0.1
			seen[hash(img.get_data())] = true
		check(ok and seen.size() == 8, "%s: every frame is a cut-out cat, and no two are the same" % art)
	# the counter
	G.new_game()
	G.cat_queue.assign(["long", "eldritch"])
	var panel = load("res://scripts/ui/cat_panel.gd").new()
	panel.size = Vector2(300, 400)
	add_child(panel)
	await get_tree().process_frame
	panel._show_front()
	check(panel._frame == 0 and panel._cat.texture == Art.frame_texture("cat_long", 0), "the cat at the front sits facing you")
	var frames := {}
	for i in 6000:
		panel._idle(0.05)
		frames[panel._frame] = true
		if panel._walk_dir > 0:
			check(panel._frame in [3, 4], "walking right shows a walk-right frame") if not frames.has("r") else null
			frames["r"] = true
		elif panel._walk_dir < 0:
			check(panel._frame in [6, 7], "walking left shows a walk-left frame") if not frames.has("l") else null
			frames["l"] = true
	check(frames.has("r") and frames.has("l") and frames.has(2) and frames.has(5) and frames.has(0), "in a while it sits, turns both ways and walks both ways")
	check(not panel._cat.flip_h, "nothing is mirrored any more")
	panel._high_five()
	check(panel._frame == 1 and panel._cat.texture == Art.frame_texture("cat_long", 1), "a high five shows the paw up")
	panel._process(0.8)                  # (v0.9.53: the paw stays up 0.7 s)
	check(panel._shown_coat == "eldritch" and panel._frame != 1, "then the next cat is up")
	print("v0.9.49 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
