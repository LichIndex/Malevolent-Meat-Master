extends Node
## Player settings (volume, window mode and size, screen shake, damage numbers, fire effects, FPS counter,
## v0.7.1: the debug log, v0.7.6: VSync and a frame limit).
## Stored apart from the game save in user://settings.cfg, so wiping the save
## or starting a new game keeps them.

signal changed

const PATH := "user://settings.cfg"

var volume := 0.8                    # master volume, 0..1
var music := 0.7                     # v0.9.18: the ambient score, 0..1 (0 = off)
var dps_meter := true                # v0.9.71: the damage meter under the loot readout
var hud_small := false               # v0.9.22: the run's stat window folded to icons and bars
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
## v0.9.56: a bigger window shows more; it does not make things bigger. UI SIZE is how big things are
## drawn (0.5 to 2.0 in quarters). The screen the game lays out is the window's pixels divided by it,
## and never smaller than 1280 x 720 (in a window too small for the size picked, things shrink to fit).
const UI_SCALES := [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0]
var ui_scale := 1.0
signal screen_resized(size: Vector2)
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
## v0.7.6: VSync. On (the default), the game draws one frame per screen refresh (60 a second on a
## 60 Hz screen) with no tearing. Off, it draws as fast as it can, up to the frame limit, so the
## FPS counter shows what the machine can really do (the picture may tear).
var vsync := true
## v0.7.6: the most frames a second the game draws (0 = no limit). With VSync on, the screen's
## refresh rate is a limit too.
var max_fps := 0
const FPS_LIMITS := [0, 30, 60, 120, 144, 165, 240]
## v0.7.7: the Production tab shows the yard picture (true) or a compact list of the buildings.
var production_map := true
## v0.7.10: the save slot last played (1..3), opened at start-up.
var save_slot := 1
## v0.9.4: the rig wears its fuels' styles (each tank its own fuel's; the gun, hose and rack the
## loaded tank's). Off, every part keeps the neutral look.
var rig_styles := true
var fire_flow := 0                   # v0.9.83: 0 = the fire's air on the full grid, 1 = on half (lighter on the graphics chip; a wide flame fills its cone less)
var flame_style := 1                 # v0.9.37: 1 = the new flames (licks and rolling gouts on wide cones, woven fuels, reaction shapes), 0 = classic

var _fps_layer: CanvasLayer
var _fps_label: Label
var _fps_t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cf := ConfigFile.new()
	if cf.load(PATH) == OK:
		read_config(cf)
	_make_fps_counter()
	apply()


## Takes the values from a loaded settings file (anything missing keeps its current value;
## anything out of range is pulled back in).
func read_config(cf: ConfigFile) -> void:
	volume = clampf(float(cf.get_value("audio", "volume", volume)), 0.0, 1.0)
	music = clampf(float(cf.get_value("audio", "music", music)), 0.0, 1.0)
	hud_small = bool(cf.get_value("video", "hud_small", hud_small))
	dps_meter = bool(cf.get_value("video", "dps_meter", dps_meter))
	fullscreen = bool(cf.get_value("video", "fullscreen", fullscreen))
	window_w = int(cf.get_value("video", "window_w", window_w))
	window_h = int(cf.get_value("video", "window_h", window_h))
	screen_shake = bool(cf.get_value("game", "screen_shake", screen_shake))
	damage_numbers = bool(cf.get_value("game", "damage_numbers", damage_numbers))
	fire_quality = clampi(int(cf.get_value("video", "fire_quality", fire_quality)), 0, 3)
	show_fps = bool(cf.get_value("video", "show_fps", show_fps))
	debug_log = bool(cf.get_value("game", "debug_log", debug_log))
	vsync = bool(cf.get_value("video", "vsync", vsync))
	max_fps = int(cf.get_value("video", "max_fps", max_fps))
	if not FPS_LIMITS.has(max_fps):
		max_fps = 0
	production_map = bool(cf.get_value("ui", "production_map", production_map))
	save_slot = clampi(int(cf.get_value("game", "save_slot", save_slot)), 1, 3)
	rig_styles = bool(cf.get_value("video", "rig_styles", rig_styles))
	flame_style = clampi(int(cf.get_value("video", "flame_style", flame_style)), 0, 1)
	fire_flow = clampi(int(cf.get_value("video", "fire_flow", fire_flow)), 0, 1)
	ui_scale = float(cf.get_value("video", "ui_scale", ui_scale))
	if not UI_SCALES.has(ui_scale):
		ui_scale = 1.0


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
	FireSim.FLOW_HALF = 2 if fire_flow == 1 else 9                              # v0.9.83 (LIVE HIGH and ULTRA; LIVE LOW's grid is coarse already)
	FireSim.STYLE = 7 if flame_style == 1 and fire_quality >= 2 else 0          # v0.9.37 (LIVE LOW keeps the old flames: its cells are too coarse for licks)
	_apply_frame_pacing()
	_fit_screen()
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
var _fit_hooked := false
## A screen size for the tests (no window there): set it, then emit screen_resized.
var test_screen := Vector2.ZERO


## The screen the game lays out for a window of these pixels at this UI size.
static func layout_size(window_px: Vector2, scale: float) -> Vector2i:
	return Vector2i(maxi(BASE.x, int(round(window_px.x / scale))), maxi(BASE.y, int(round(window_px.y / scale))))


## The size of the screen as the game sees it now (1280 x 720 or more).
func screen_size() -> Vector2:
	if test_screen != Vector2.ZERO:
		return Vector2(maxf(test_screen.x, BASE.x), maxf(test_screen.y, BASE.y))
	if DisplayServer.get_name() == "headless":
		return Vector2(BASE)                 # (no window: the tests lay out at the base size, or set test_screen)
	var tree := get_tree()
	if tree == null or tree.root == null:
		return Vector2(BASE)
	var s := tree.root.get_visible_rect().size
	return Vector2(maxf(s.x, BASE.x), maxf(s.y, BASE.y))


func _fit_screen() -> void:
	var tree := get_tree()
	if tree == null or tree.root == null:
		return
	var win := tree.root
	if not _fit_hooked:
		_fit_hooked = true
		win.size_changed.connect(_fit_screen)
	var want := Vector2i(BASE) if DisplayServer.get_name() == "headless" else layout_size(Vector2(win.size), ui_scale)
	if win.content_scale_size != want:
		win.content_scale_size = want
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	_say_screen.call_deferred()


## (v0.9.57: the size is read when the signal goes out, not when it was queued: a size queued a frame
## earlier could arrive after the screen had changed again and lay everything out for the old one.)
func _say_screen() -> void:
	screen_resized.emit(screen_size())


## v0.7.6: VSync and the frame limit. Left alone without a window (headless tests) and while
## recording a movie (which sets its own pace). On the web the browser decides VSync.
func _apply_frame_pacing() -> void:
	if DisplayServer.get_name() == "headless" or Engine.get_write_movie_path() != "":
		return
	Engine.max_fps = max_fps
	if OS.get_name() != "Web":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)


## The VSync mode the window is in ("on", "off", "adaptive", "mailbox"; "n/a" without one).
## (A graphics driver set to force VSync can still hold the game to the refresh rate; the game
## can't see that, but the FPS counter will stay at the refresh rate.)
func vsync_actual() -> String:
	if DisplayServer.get_name() == "headless":
		return "n/a"
	match DisplayServer.window_get_vsync_mode():
		DisplayServer.VSYNC_DISABLED:
			return "off"
		DisplayServer.VSYNC_ADAPTIVE:
			return "adaptive"
		DisplayServer.VSYNC_MAILBOX:
			return "mailbox"
	return "on"


## The most frames a second the game should manage: the frame limit, and with VSync on the
## screen's refresh rate, whichever is lower (0 = no ceiling).
func fps_ceiling(hz := -1.0) -> float:
	if hz < 0.0:
		hz = _refresh_rate()
	var c := float(max_fps)
	if vsync and hz > 1.0:
		c = hz if c <= 0.0 else minf(c, hz)
	return c


## "vsync on, no frame limit" and so on, for the run log's frame summary.
func pacing_text() -> String:
	return "vsync %s, %s" % ["on" if vsync else "off", ("frame limit %d" % max_fps) if max_fps > 0 else "no frame limit"]


## Frames a second below which a run counts as slow (LIVE ULTRA and LIVE HIGH step down): 48, or
## 80% of a lower ceiling, so a 30 fps limit doesn't count as slow.
func slow_fps(hz := -1.0) -> float:
	var c := fps_ceiling(hz)
	return 48.0 if c <= 0.0 else minf(48.0, c * 0.8)


func _refresh_rate() -> float:
	if DisplayServer.get_name() == "headless":
		return -1.0
	var hz := DisplayServer.screen_get_refresh_rate(DisplayServer.window_get_current_screen())
	return -1.0 if is_nan(hz) else hz


## How the FPS counter colours a reading: 2 = good (green), 1 = so-so (yellow), 0 = slow (red),
## measured against the ceiling so a 30 fps limit reads green at 30.
func fps_grade(fps: float, hz := -1.0) -> int:
	var c := fps_ceiling(hz)
	var good := 55.0 if c <= 0.0 else minf(55.0, c * 0.92)
	var ok := 30.0 if c <= 0.0 else minf(30.0, c * 0.5)
	return 2 if fps >= good else (1 if fps >= ok else 0)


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
	if OS.get_cmdline_user_args().has("offscreen"):
		win.size = BASE
		win.position = Vector2i(-32000, -32000)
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
	cf.set_value("audio", "music", music)
	cf.set_value("video", "hud_small", hud_small)
	cf.set_value("video", "dps_meter", dps_meter)
	cf.set_value("video", "fullscreen", fullscreen)
	cf.set_value("video", "window_w", window_w)
	cf.set_value("video", "window_h", window_h)
	cf.set_value("game", "screen_shake", screen_shake)
	cf.set_value("game", "damage_numbers", damage_numbers)
	cf.set_value("video", "fire_quality", fire_quality)
	cf.set_value("video", "show_fps", show_fps)
	cf.set_value("game", "debug_log", debug_log)
	cf.set_value("video", "vsync", vsync)
	cf.set_value("video", "max_fps", max_fps)
	cf.set_value("ui", "production_map", production_map)
	cf.set_value("game", "save_slot", save_slot)
	cf.set_value("video", "rig_styles", rig_styles)
	cf.set_value("video", "flame_style", flame_style)
	cf.set_value("video", "fire_flow", fire_flow)
	cf.set_value("video", "ui_scale", ui_scale)
	cf.save(PATH)


## The FPS readout sits on its own top layer so it shows over the hub, menus and runs.
const HUB_FPS_POS := Vector2(842, 701)  # v0.9.1, right-aligned to x 1030 (was 318, 66: on the tabs once there were eight)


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
	# Hub: v0.9.1 the strip along the bottom edge, right-aligned under the middle panel (the strip
	# by the tabs it had used filled up with tabs). Runs and menus: right-aligned under the top-right panel.
	var cs := get_tree().current_scene if get_tree() else null
	var in_hub := cs != null and cs.scene_file_path == "res://scenes/hub.tscn"
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var ss := screen_size()                               # v0.9.56: it keeps its corner on a bigger screen
	_fps_label.position = (HUB_FPS_POS + ss - Vector2(BASE)) if in_hub else Vector2(ss.x - 200.0, 150)
	var covered := false                 # v0.6.2: full-screen sheets (group "covers_fps") hide it
	for n in get_tree().get_nodes_in_group("covers_fps"):
		if n is CanvasItem and n.is_visible_in_tree():
			covered = true
			break
	_fps_label.visible = not covered
	var fps := Engine.get_frames_per_second()
	var col: Color = [Color("ff6b5a"), Color("f6c453"), Color("9be564")][fps_grade(fps)]
	_fps_label.add_theme_color_override("font_color", col)
	_fps_label.text = "%d FPS  %.1f MS" % [int(round(fps)), 1000.0 / maxf(fps, 1.0)]
