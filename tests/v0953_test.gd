extends Node
## v0.9.53 checks (the interface in the SCRAP STEEL & COPPER palette; the counter cat's cycle): the
## theme's colours; the redrawn frames; the cat paces both ways, sits, and holds its paw up when
## high-fived.
##   godot --headless --path . res://tests/v0953_test.tscn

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
	G.save_path = "user://v0953_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 953, "the build is v0.9.53 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.52"), "a v0.9.52 save is offered")
	# the palette
	check(UITheme.TEXT == Color("f2e7d1") and UITheme.TEXT_DIM == Color("aab7be") and UITheme.ACCENT == Color("e4a65f"), "text, secondary text and brass are the palette's")
	check(UITheme.GOOD == Color("79c8a5") and UITheme.BAD == Color("e97d6d") and UITheme.OUTLINE.get_luminance() < 0.08, "positive, negative and a dark outline")
	var t := UITheme.get_theme()
	check(t.get_color("font_color", "Label") == UITheme.TEXT and t.get_color("font_disabled_color", "Button") == Color("9b7ac8"), "the theme uses them; disabled is the palette's violet")
	var tab: StyleBoxFlat = t.get_stylebox("tab_unselected", "TabContainer")
	check(tab.bg_color == Color("263139") and tab.border_color == Color("39464f"), "a tab is panel fill with a button-surface edge")
	var old := 0
	for f in DirAccess.get_files_at("res://scripts/ui"):
		if f.ends_with(".gd"):
			var src := FileAccess.get_file_as_string("res://scripts/ui/" + f)
			for hex in ["140e0c", "2f2420", "4a3a30", "a8977c", "f1e6cc", "1a1012"]:
				if src.contains('Color("%s")' % hex):
					old += 1
	check(old == 0, "none of the old browns is left in the interface's code (%d)" % old)
	# the frames
	var normal := Art.texture("ui_button_normal").get_image()
	var hover := Art.texture("ui_button_hover").get_image()
	var pressed := Art.texture("ui_button_pressed").get_image()
	var off := Art.texture("ui_button_disabled").get_image()
	for im in [normal, hover, pressed, off]:
		if im.is_compressed():
			im.decompress()
	var cn := normal.get_pixel(18, 18)
	var ch := hover.get_pixel(18, 18)
	var cp := pressed.get_pixel(18, 18)
	var cd := off.get_pixel(18, 18)
	check(ch.g > ch.r and ch.g > ch.b and cp.r > cp.g * 1.5 and cd.b > cd.g and absf(cn.r - cn.b) < 0.12, "buttons: steel, green when hovered, red when pressed, violet when disabled")
	var slot := Art.texture("ui_slot").get_image()
	if slot.is_compressed():
		slot.decompress()
	var cs := slot.get_pixel(21, 21)
	check(cs.get_luminance() < 0.2 and cs.b >= cs.r, "a slot's well is the palette's dark blue-black")
	# the counter cat
	G.new_game()
	G.cat_queue.assign(["long", "short", "glow"])
	var panel = load("res://scripts/ui/cat_panel.gd").new()
	panel.size = Vector2(300, 700)
	add_child(panel)
	await get_tree().process_frame
	panel._show_front()
	var seen := {}
	var turns := 0
	var last_dir := 0
	var min_x := 0.0
	var max_x := 0.0
	var sat := 0.0
	var walked := 0.0
	for i in 2400:                                    # two minutes
		panel._idle(0.05)
		seen[panel._frame] = true
		if panel._walk_dir != 0:
			walked += 0.05
			if last_dir != 0 and panel._walk_dir != last_dir:
				turns += 1
			last_dir = panel._walk_dir
			check(panel._frame in ([3, 4] if panel._walk_dir > 0 else [6, 7]), "a walking cat shows a walk frame for its direction") if i % 400 == 0 else null
		else:
			sat += 0.05
		min_x = minf(min_x, panel._walk_x)
		max_x = maxf(max_x, panel._walk_x)
	check(seen.has(3) and seen.has(4) and seen.has(6) and seen.has(7), "it walks right and left with both steps of each")
	check(seen.has(0) and (seen.has(2) or seen.has(5)), "it sits facing you and turned to a side")
	check(turns >= 4 and min_x < -30.0 and max_x > 30.0, "it paces back and forth across the counter (%d turns, %d to %d px)" % [turns, int(min_x), int(max_x)])
	check(walked > 30.0 and sat > 20.0, "it both walks and sits for a good share of the time (%.0f s walking, %.0f s sitting)" % [walked, sat])
	print("  cat: %.0f s walking, %.0f s sitting, %d turns" % [walked, sat, turns])
	check(not panel._cat.flip_h, "with its own frames, never mirrored")
	# a high five
	var x0: float = panel._walk_x
	panel._high_five()
	check(panel._frame == 1 and panel._cat.texture == Art.frame_texture("cat_long", 1), "a high five puts the paw up")
	panel._process(0.3)
	check(panel._frame == 1 and is_equal_approx(panel._walk_x, x0) and panel._shown_coat == "long", "and it stays up, the cat standing still (%.1f s)" % panel.FIVE_HOLD)
	panel._process(0.5)
	check(panel._shown_coat == "short" and panel._frame != 1, "then the next cat is at the counter")
	G.cat_fived.emit({"coat": "short", "text": "+1", "kind": "cash"})
	check(panel._frame == 1 or not panel.is_visible_in_tree(), "the machine's high five shows the paw too")
	print("v0.9.53 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
