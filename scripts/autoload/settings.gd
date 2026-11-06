extends Node
## Player settings (volume, window mode and size, screen shake, damage numbers, fire effects, FPS counter,
## v0.7.1: the debug log).
## Stored apart from the game save in user://settings.cfg, so wiping the save
## or starting a new game keeps them.

signal changed

const PATH := "user://settings.cfg"

var volume := 0.8                    # master volume, 0..1
var fullscreen := false
## v0.6.3: the windowed size. 0 x 0 = the largest of SIZES that fits the screen.
## The game is laid out at 1280 x 720 and scales to fill the window (16:9 kept);
## whole multiples (1280 x 720, 2560 x 1440, 3840 x 2160) give the sharpest pixels.
var window_w := 0
var window_h := 0
const BASE := Vector2i(1280, 720)
const SIZES := [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440),
		Vector2i(3200, 1800), Vector2i(3840, 2160)]
## Room left for the title bar and borders when picking a windowed size that fits.
const DECOR := Vector2i(16, 48)
var screen_shake := true
var damage_numbers := true
## Fire effects: 0 = CLASSIC (the old particle flame), 1 = LIVE LOW, 2 = LIVE HIGH (v0.5 live fire),
## 3 = LIVE ULTRA (v0.7.5: combustion, fire light, heat haze, scorch, embers; the default, and it
## steps down to LIVE HIGH by itself if the machine can't keep up).
var fire_quality := 3
## v0.6: a small frames-per-second readout on every screen (top right; beside the tabs in the hub).
var show_fps := true
## v0.7.1: write a debug log next to the game (DebugLog).
var debug_log := true

var _fps_layer: CanvasLayer
var _fps_label: Label
var _fps_t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cf := ConfigFile.new()
	if cf.load(PATH) == OK:
		volume = clampf(float(cf.get_value("audio", "volume", volume)), 0.0, 1.0)
		fullscreen = bool(cf.get_value("video", "fullscreen", fullscreen))
		window_w = int(cf.get_value("video", "window_w", window_w))
		window_h = int(cf.get_value("video", "window_h", window_h))
		screen_shake = bool(cf.get_value("game", "screen_shake", screen_shake))
		damage_numbers = bool(cf.get_value("game", "damage_numbers", damage_numbers))
		fire_quality = clampi(int(cf.get_value("video", "fire_quality", fire_quality)), 0, 3)
		show_fps = bool(cf.get_value("video", "show_fps", show_fps))
		debug_log = bool(cf.get_value("game", "debug_log", debug_log))
	_make_fps_counter()
	apply()


func set_value(key: String, value) -> void:
	set(key, value)
	apply()
	save()
	changed.emit()


func apply() -> void:
	if _fps_layer:
		_fps_layer.visible = show_fps
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(bus, volume <= 0.001)
	if DisplayServer.get_name() == "headless" or OS.get_name() == "Web":
		return
	# v0.6.3: through the root Window, so Godot's own idea of the size (and the
	# 1280 x 720 -> window scaling) follows; DisplayServer calls left it behind.
	var win := get_tree().root
	var is_full := win.mode == Window.MODE_FULLSCREEN or win.mode == Window.MODE_EXCLUSIVE_FULLSCREEN
	if is_full != fullscreen:
		win.mode = Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED
		if not fullscreen:
			_applied_size = Vector2i.ZERO          # coming back from fullscreen: size and centre it again
	if not fullscreen and win.mode != Window.MODE_MAXIMIZED and not embedded():
		var size := window_size()
		if size != _applied_size:              # only when it changes, so other settings don't move the window
			_applied_size = size
			_place_window.call_deferred(size)


var _applied_size := Vector2i.ZERO


## v0.6.3: pick a windowed size (Vector2i.ZERO = the biggest that fits).
func set_window_size(size: Vector2i) -> void:
	window_w = size.x
	window_h = size.y
	apply()
	save()
	changed.emit()


## True while the game runs inside the Godot editor's Game tab (Godot 4.4+): the
## editor sizes that view, so the game leaves its window alone.
func embedded() -> bool:
	return Engine.has_method("is_embedded_in_editor") and bool(Engine.call("is_embedded_in_editor"))


## The windowed size to use: the chosen one if it still fits this screen, else the biggest that does.
func window_size() -> Vector2i:
	var fits := window_sizes()
	var want := Vector2i(window_w, window_h)
	if want != Vector2i.ZERO and fits.has(want):
		return want
	return fits[-1]


## The sizes in SIZES that fit the screen the window is on (1280 x 720 always offered).
func window_sizes() -> Array:
	var out := [SIZES[0]]
	var room := _screen_room()
	for s in SIZES.slice(1):
		if s.x <= room.x and s.y <= room.y:
			out.append(s)
	return out


func _screen_room() -> Vector2i:
	if DisplayServer.get_name() == "headless":
		return BASE
	var scr := get_tree().root.current_screen if get_tree() else DisplayServer.window_get_current_screen()
	var usable := DisplayServer.screen_get_usable_rect(scr).size
	if usable.x <= 0 or usable.y <= 0:
		usable = DisplayServer.screen_get_size(scr)
	return usable - DECOR


func _place_window(size: Vector2i) -> void:
	var win := get_tree().root
	if win.mode != Window.MODE_WINDOWED:
		return
	var scr := win.current_screen
	var area := DisplayServer.screen_get_usable_rect(scr)
	if area.size.x <= 0 or area.size.y <= 0:
		area = Rect2i(DisplayServer.screen_get_position(scr), DisplayServer.screen_get_size(scr))
	win.size = size
	win.position = area.position + (area.size - size) / 2


## v0.6.3: F11 or Alt+Enter switches fullscreen anywhere in the game.
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k := event as InputEventKey
	if k.keycode == KEY_F11 or (k.keycode == KEY_ENTER and k.alt_pressed) or (k.keycode == KEY_KP_ENTER and k.alt_pressed):
		if OS.get_name() == "Web":
			return
		set_value("fullscreen", not fullscreen)
		get_viewport().set_input_as_handled()


func save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "volume", volume)
	cf.set_value("video", "fullscreen", fullscreen)
	cf.set_value("video", "window_w", window_w)
	cf.set_value("video", "window_h", window_h)
	cf.set_value("game", "screen_shake", screen_shake)
	cf.set_value("game", "damage_numbers", damage_numbers)
	cf.set_value("video", "fire_quality", fire_quality)
	cf.set_value("video", "show_fps", show_fps)
	cf.set_value("game", "debug_log", debug_log)
	cf.save(PATH)


## The FPS readout sits on its own top layer so it shows over the hub, menus and runs.
func _make_fps_counter() -> void:
	_fps_layer = CanvasLayer.new()
	_fps_layer.layer = 120
	add_child(_fps_layer)
	_fps_label = Label.new()
	_fps_label.name = "FpsCounter"
	_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps_label.position = Vector2(1080, 150)
	_fps_label.size = Vector2(188, 22)
	_fps_label.add_theme_font_override("font", Art.font())
	_fps_label.add_theme_font_size_override("font_size", 16)
	_fps_label.add_theme_color_override("font_outline_color", Color("1a1012"))
	_fps_label.add_theme_constant_override("outline_size", 6)
	_fps_layer.add_child(_fps_label)
	_update_fps()


func _process(delta: float) -> void:
	if not show_fps or _fps_label == null:
		return
	_fps_t += delta
	if _fps_t >= 0.25:
		_fps_t = 0.0
		_update_fps()


func _update_fps() -> void:
	# Hub: the empty strip between the tabs and the FLAMETHROWER button.
	# Runs and menus: right-aligned under the top-right panel.
	var cs := get_tree().current_scene if get_tree() else null
	var in_hub := cs != null and cs.scene_file_path == "res://scenes/hub.tscn"
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if in_hub else HORIZONTAL_ALIGNMENT_RIGHT
	_fps_label.position = Vector2(318, 66) if in_hub else Vector2(1080, 150)
	var covered := false                 # v0.6.2: full-screen sheets (group "covers_fps") hide it
	for n in get_tree().get_nodes_in_group("covers_fps"):
		if n is CanvasItem and n.is_visible_in_tree():
			covered = true
			break
	_fps_label.visible = not covered
	var fps := Engine.get_frames_per_second()
	var col := Color("9be564") if fps >= 55.0 else (Color("f6c453") if fps >= 30.0 else Color("ff6b5a"))
	_fps_label.add_theme_color_override("font_color", col)
	_fps_label.text = "%d FPS  %.1f MS" % [int(round(fps)), 1000.0 / maxf(fps, 1.0)]
