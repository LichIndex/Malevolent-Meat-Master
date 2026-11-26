extends Node
## v0.9.99 (dev): pictures of the Flamethrower Status sheet with a finished lab kit on, at three window sizes.
##   xvfb-run -a godot --path . res://dev/status_shot.tscn -- /abs/out/dir


func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "user://"
	var G := GameState
	G.save_path = "user://status_shot_save.json"
	G.slot_base = G.save_path
	G.autosave = false
	G.new_game()
	var kits: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/v0986_kits.json"))
	var lab = load("res://dev/balance_lab.gd").new()
	lab._setup_state(kits[kits.keys()[int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 0]]["job"])
	lab.free()
	G.legacy = G._sanitize_legacy({"level": 3})
	for id in PrestigeDB.ids("gun"):
		G.legacy["shop"][id] = 2
	G._rev += 1
	for sz in [Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(1280, 720)]:
		get_window().size = sz
		await get_tree().process_frame
		await get_tree().process_frame
		var st: Control = load("res://scenes/ui/flamethrower_status.tscn").instantiate()
		add_child(st)
		st.open()
		for i in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/status_%d.png" % [out, sz.x])
		print("SHOT %d cols %d cards %d" % [sz.x, st.ncols, st.cards.size()])
		st.queue_free()
		await get_tree().process_frame
	get_tree().quit()
