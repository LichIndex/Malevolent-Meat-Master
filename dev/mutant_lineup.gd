extends Node2D
## v0.9.45: every mutant and boss in a row a theme, as the game draws them, saved as PNGs.
## Needs a display (xvfb-run).   godot --path . res://dev/mutant_lineup.tscn -- /abs/out/dir

const THEMES := ["balanced", "armor", "shield", "health"]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://lineup"
	DirAccess.make_dir_recursive_absolute(out)
	RenderingServer.set_default_clear_color(Color(0.23, 0.21, 0.2))
	for th in THEMES:
		for c in get_children():
			c.queue_free()
		await get_tree().process_frame
		var x := 60.0
		for id in EnemyDB.TYPES:
			for art in EnemyDB.looks_of(id, th):
				var e := Enemy.new()
				e.setup(id, {"health": 1.1, "armor": 1.1, "shield": 1.1}, 4.0, 1.0, false, art)
				var w: float = Art.frame_size(art).x * Art.scale_of(art)
				e.position = Vector2(x + w * 0.5, 330)
				e.set_physics_process(false)
				e.set_process(false)
				add_child(e)
				x += w + 14.0
		x = 150.0
		for dest in WorldDB.DESTINATIONS:
			if BossDB.theme_of(dest) != th:
				continue
			var b := Enemy.new()
			b.setup("hulk", {"health": 1.1, "armor": 1.1, "shield": 1.1}, 4.0, 1.0, true, "")
			b.make_boss(BossDB.boss_name(dest), BossDB.color(dest), BossDB.THEME_POOLS[th], 1.0, BossDB.body_art(dest), BossDB.piece_art(dest))
			b.position = Vector2(x, 690)
			b.set_physics_process(false)
			b.set_process(false)
			add_child(b)
			x += 300.0
		for i in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/lineup_%s.png" % [out, th])
	get_tree().quit()
