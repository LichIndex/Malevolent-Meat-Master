extends Node
## v0.6.3 display checks (needs a real display, e.g. xvfb-run -s "-screen 0 2560x1440x24"):
## the window opens at the biggest size that fits, a chosen size applies, fullscreen
## fills the screen, every screen still sees a 1280 x 720 canvas, mouse clicks land
## on the right button at any scale, and the live fire lines up with the gun.
##   godot --path . res://tests/display_test.tscn -- /abs/shot/dir

var passed := 0
var failed := 0
var out := ""


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0] if args.size() > 0 else ""
	if out != "":
		DirAccess.make_dir_recursive_absolute(out)
	# stay alive across scene changes
	await get_tree().process_frame
	get_tree().current_scene = null
	var cfg_had := FileAccess.file_exists(Settings.PATH)
	var cfg := FileAccess.get_file_as_string(Settings.PATH) if cfg_had else ""
	GameState.save_path = "user://display_test_save.json"
	GameState.new_game()
	GameState.cash = 5000
	Settings.set_value("show_fps", true)
	Settings.set_value("fullscreen", false)
	Settings.set_window_size(Vector2i.ZERO)
	await _frames(20)
	var scr := DisplayServer.window_get_current_screen()
	print("screen ", DisplayServer.screen_get_size(scr), " usable ", DisplayServer.screen_get_usable_rect(scr), " sizes ", Settings.window_sizes())
	check(DisplayServer.window_get_size() == Settings.window_size(), "the window opens at the biggest size that fits (%s)" % str(DisplayServer.window_get_size()))
	check(Settings.window_size().x > 1280, "which is bigger than 1280 x 720 on this screen")
	await _scene("res://scenes/main_menu.tscn", "menu_windowed")
	await _click_check("windowed")
	# a chosen size
	Settings.set_window_size(Vector2i(1600, 900))
	await _frames(10)
	check(DisplayServer.window_get_size() == Vector2i(1600, 900), "choosing 1600 x 900 resizes the window (%s)" % str(DisplayServer.window_get_size()))
	await _click_check("1600 x 900")
	# fullscreen
	Settings.set_value("fullscreen", true)
	await _frames(20)
	var full := DisplayServer.window_get_size()
	check(full == DisplayServer.screen_get_size(scr), "fullscreen fills the screen (%s)" % str(full))
	var want_canvas := (Vector2(get_window().size) / Settings.ui_scale).round()
	check(get_viewport().get_visible_rect().size.distance_to(want_canvas) <= 2.0, "and the viewport matches window / ui_scale (%s)" % str(get_viewport().get_visible_rect().size))
	await _shot("menu_fullscreen")
	await _click_check("fullscreen")
	await _scene("res://scenes/hub.tscn", "hub_fullscreen")
	var hub := get_tree().current_scene
	hub.show_tab(hub.TAB_MAP)
	await _frames(10)
	await _shot("hub_map_fullscreen")
	hub.show_tab(hub.TAB_LOADOUT)
	# a run with live fire
	GameState.prepare_run()
	await _scene("res://scenes/run.tscn", "")
	var run: RunController = get_tree().current_scene
	var p := run.player
	p._mouse_aim = false
	p.aim_deg = -8.0
	p.rig.set_aim(deg_to_rad(p.aim_deg))
	Input.action_press("fire")
	await _frames(70)
	await _shot("run_fire_fullscreen")
	var muzzle: Vector2 = p.rig.get_global_transform_with_canvas() * p.rig.muzzle_local
	check(get_viewport().get_visible_rect().has_point(muzzle), "the muzzle is on the visible canvas (%s)" % str(muzzle))
	Input.action_release("fire")
	run.abandon()
	get_tree().paused = false
	# F11 back to the window
	var k := InputEventKey.new()
	k.keycode = KEY_F11
	k.pressed = true
	Input.parse_input_event(k)
	await _frames(20)
	check(not Settings.fullscreen and DisplayServer.window_get_size() == Settings.window_size(), "F11 goes back to the window at its size (%s)" % str(DisplayServer.window_get_size()))
	# put the player's settings back
	if cfg_had:
		var f := FileAccess.open(Settings.PATH, FileAccess.WRITE)
		f.store_string(cfg)
		f.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://display_test_save.json"))
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _scene(path: String, shot: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await _frames(45)
	if shot != "":
		await _shot(shot)


func _shot(name: String) -> void:
	if out == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("shot ", name, " ", get_viewport().get_texture().get_size())


## A click at the window position of a button's centre (canvas -> window through
## the stretch transform) has to press that button.
func _click_check(label: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var b := Button.new()
	b.text = "CLICK ME"
	b.position = Vector2(900, 560)
	b.size = Vector2(120, 40)
	layer.add_child(b)
	var hit := [false]
	b.pressed.connect(func(): hit[0] = true)
	await _frames(3)
	var win_pos: Vector2 = get_viewport().get_final_transform() * (b.position + b.size * 0.5)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = win_pos
		e.global_position = win_pos
		Input.parse_input_event(e)
		await _frames(2)
	var scale := get_viewport().get_final_transform().get_scale()
	var want := Settings.ui_scale
	check(get_window().size == DisplayServer.window_get_size() and absf(scale.x - want) < 0.02,
		"%s: the game is scaled x%.2f (ui_scale %.2f) in its %s window" % [label, scale.x, want, str(get_window().size)])
	check(hit[0], "%s: a click lands on the right button (window point %s)" % [label, str(win_pos.round())])
	layer.queue_free()
	await _frames(1)
