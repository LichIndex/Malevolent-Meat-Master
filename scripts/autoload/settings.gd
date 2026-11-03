extends Node
## Player settings (volume, window mode, screen shake, damage numbers, fire effects, FPS counter).
## Stored apart from the game save in user://settings.cfg, so wiping the save
## or starting a new game keeps them.

signal changed

const PATH := "user://settings.cfg"

var volume := 0.8                    # master volume, 0..1
var fullscreen := false
var screen_shake := true
var damage_numbers := true
## Fire effects: 0 = CLASSIC (the old particle flame), 1 = LIVE LOW, 2 = LIVE HIGH (v0.5 live fire).
var fire_quality := 2
## v0.6: a small frames-per-second readout on every screen (top right; beside the tabs in the hub).
var show_fps := true

var _fps_layer: CanvasLayer
var _fps_label: Label
var _fps_t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cf := ConfigFile.new()
	if cf.load(PATH) == OK:
		volume = clampf(float(cf.get_value("audio", "volume", volume)), 0.0, 1.0)
		fullscreen = bool(cf.get_value("video", "fullscreen", fullscreen))
		screen_shake = bool(cf.get_value("game", "screen_shake", screen_shake))
		damage_numbers = bool(cf.get_value("game", "damage_numbers", damage_numbers))
		fire_quality = clampi(int(cf.get_value("video", "fire_quality", fire_quality)), 0, 2)
		show_fps = bool(cf.get_value("video", "show_fps", show_fps))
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
	var want := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	var mode := DisplayServer.window_get_mode()
	var is_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if is_full != fullscreen:
		DisplayServer.window_set_mode(want)


func save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "volume", volume)
	cf.set_value("video", "fullscreen", fullscreen)
	cf.set_value("game", "screen_shake", screen_shake)
	cf.set_value("game", "damage_numbers", damage_numbers)
	cf.set_value("video", "fire_quality", fire_quality)
	cf.set_value("video", "show_fps", show_fps)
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
