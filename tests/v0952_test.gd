extends Node
## v0.9.52 checks (the interface's icons and frames, redrawn): every icon is the new art at 96 px
## with mipmaps; the frames keep the sizes the theme stretches; the cursor keeps its size.
##   godot --headless --path . res://tests/v0952_test.tscn

var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 952, "the build is v0.9.52 or later")
	check(GameState.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.51"), "a v0.9.51 save is offered")
	var icons := 0
	var bad := []
	for f in DirAccess.get_files_at("res://assets/sprites/ui"):
		if not f.begins_with("icon_") or not f.ends_with(".png.import"):
			continue
		var id := f.trim_suffix(".png.import")
		var tex := Art.texture(id)
		icons += 1
		if tex == null or tex.get_width() != 96 or tex.get_height() != 96 or Art.frame_size(id) != Vector2(96, 96):
			bad.append(id)
			continue
		var img := tex.get_image()
		if not img.has_mipmaps() or img.get_pixel(0, 0).a > 0.05:
			bad.append(id + " (mipmaps or corner)")
	check(icons == 65 and bad.is_empty(), "65 icons (58, and v0.9.58's seven fuels) at 96 px with mipmaps and clear corners (%d; %s)" % [icons, str(bad)])
	for pair in [["ui_button_normal", 36], ["ui_button_hover", 36], ["ui_button_pressed", 36], ["ui_button_disabled", 36], ["ui_panel", 54], ["ui_slot", 42], ["ui_spot", 36], ["ui_inset", 30], ["ui_tooltip", 30], ["ui_cursor", 34]]:
		var t := Art.texture(String(pair[0]))
		check(t != null and t.get_width() == int(pair[1]) and t.get_height() == int(pair[1]), "%s keeps its %d px" % [pair[0], pair[1]])
	# a stretched frame has no streaks: its middle is one colour
	var b := Art.texture("ui_button_normal").get_image()
	b.decompress() if b.is_compressed() else null
	check(b.get_pixel(12, 14).is_equal_approx(b.get_pixel(22, 20)) and not b.get_pixel(2, 2).is_equal_approx(b.get_pixel(18, 18)), "a button's middle is even, its corners are the art")
	var sb := UITheme.tex_box("ui_panel", 18, 16)
	check(is_equal_approx(sb.texture_margin_left, 17.0), "the panel's corners are 17 px")
	var btn := UITheme.button("X", "icon_cat")
	check(btn.expand_icon and btn.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "a button shrinks its icon smoothly")
	btn.free()
	var r := UITheme.icon_rect("icon_cash", 24)
	check(r.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "so does an icon in a list")
	r.free()
	print("v0.9.52 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
