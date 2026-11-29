class_name SettingsPanel
extends PanelContainer
## Volume, fullscreen and window size, screen shake, damage numbers, fire effects, the FPS counter,
## (v0.7.6) VSync and the frame limit, and (v0.7.1) the debug log with OPEN LOG FOLDER, COPY RUN LOG and
## (v0.7.2) DUMP CAREER. The base layout lives in scenes/ui/settings_panel.tscn; this script adds the
## later rows, packs the switches two to a row so it all fits the screen (_arrange), and wires the
## controls to the Settings autoload, which saves them to user://settings.cfg.

signal closed

@onready var volume_slider: HSlider = %VolumeSlider
@onready var volume_value: Label = %VolumeValue
@onready var fullscreen_check: CheckButton = %FullscreenCheck
@onready var shake_check: CheckButton = %ShakeCheck
@onready var numbers_check: CheckButton = %NumbersCheck
@onready var back_button: Button = %BackButton
var fire_option: OptionButton
var fps_check: CheckButton
var ui_scale_option: OptionButton
var size_option: OptionButton        # v0.6.3
var log_check: CheckButton           # v0.7.1
var style_check: CheckButton         # v0.9.4: the rig's fuel styles
var log_path: Label
var log_copy: Button
var log_career: Button               # v0.7.2: DUMP CAREER LOG
var log_warn: Label
var vsync_check: CheckButton         # v0.7.6
var limit_option: OptionButton       # v0.7.6
var _size_row: HBoxContainer
var _fire_row: HBoxContainer
var flame_option: OptionButton
var flow_option: OptionButton
var _limit_row: HBoxContainer
var _log_row: HBoxContainer
var _size_choices: Array = []

const FIRE_CHOICES := ["CLASSIC", "LIVE LOW", "LIVE HIGH", "LIVE ULTRA"]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UITheme.get_theme()      # the scene's ui_theme.tres is an editor preview
	fullscreen_check.visible = OS.get_name() != "Web"
	_sync()
	volume_slider.value_changed.connect(func(v: float):
		Settings.set_value("volume", v / 100.0)
		volume_value.text = "%d%%" % int(v)
		Sfx.play("ui_click", -6.0, 0.05, 0.08))
	fullscreen_check.toggled.connect(func(on: bool):
		Settings.set_value("fullscreen", on)
		_sync())
	fullscreen_check.tooltip_text = "Fill the screen (F11 or Alt+Enter switches it anywhere). The game scales to fit; on a 2560 x 1440 screen everything is exactly twice the size."
	shake_check.toggled.connect(func(on: bool): Settings.set_value("screen_shake", on))
	numbers_check.toggled.connect(func(on: bool): Settings.set_value("damage_numbers", on))
	_add_size_row()
	_add_fire_row()
	_add_music_row()
	_add_fps_row()
	_add_pacing_rows()
	_add_log_rows()
	_add_style_row()
	_arrange()
	Settings.changed.connect(_on_settings_changed)
	back_button.pressed.connect(close)
	UITheme.wire_buttons(self)


func _on_settings_changed() -> void:
	if is_visible_in_tree():
		_sync()


func _on_debug_log_toggled() -> void:
	if is_inside_tree():
		_sync()


## v0.6.3: the window's size when not fullscreen. The game is laid out at 1280 x 720
## and scales to fill the window; only sizes that fit this screen are offered.
func _add_size_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.visible = OS.get_name() != "Web"
	var l := Label.new()
	l.text = "WINDOW SIZE"
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	size_option = OptionButton.new()
	size_option.tooltip_text = "The window's size when not fullscreen (you can also drag or maximize the window). A bigger window shows more; UI SIZE is how big things are drawn."
	size_option.item_selected.connect(func(i: int):
		if i >= 0 and i < _size_choices.size():
			Settings.set_window_size(_size_choices[i]))
	row.add_child(size_option)
	_size_row = row
	var box := fullscreen_check.get_parent()
	box.add_child(row)
	box.move_child(row, fullscreen_check.get_index() + 1)
	# v0.9.56: UI SIZE, on the same row (the panel has to fit a 720-high screen)
	l.text = "WINDOW AND UI SIZE"
	ui_scale_option = OptionButton.new()
	ui_scale_option.name = "UiScale"
	ui_scale_option.tooltip_text = "UI SIZE: how big everything is drawn. Smaller shows more of the game in the same window; larger is easier to read. Things never get so big that the game's 1280 x 720 screen no longer fits the window."
	for sc in Settings.UI_SCALES:
		ui_scale_option.add_item("%d%%" % int(round(float(sc) * 100.0)))
	ui_scale_option.select(maxi(0, Settings.UI_SCALES.find(Settings.ui_scale)))
	ui_scale_option.item_selected.connect(func(i: int): Settings.set_value("ui_scale", float(Settings.UI_SCALES[i])))
	row.add_child(ui_scale_option)


func _fill_sizes() -> void:
	if size_option == null:
		return
	size_option.clear()
	_size_choices = Settings.window_sizes()
	var cur := Settings.window_size()
	for i in _size_choices.size():
		var s: Vector2i = _size_choices[i]
		size_option.add_item("%d x %d" % [s.x, s.y] + ("  (2x)" if s == Settings.BASE * 2 else ""), i)
		if s == cur:
			size_option.select(i)
	size_option.disabled = Settings.fullscreen


## v0.5: fire effects. LIVE runs a small fire simulation; LOW uses bigger fire
## pixels and fewer passes for slower graphics chips; CLASSIC is the old flame.
func _add_fire_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = "FIRE EFFECTS"
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	fire_option = OptionButton.new()
	for i in FIRE_CHOICES.size():
		fire_option.add_item(FIRE_CHOICES[i], i)
	fire_option.tooltip_text = "LIVE ULTRA: the fire simulation with burning fuel, fire light on the scene, heat haze, scorch marks and embers. LIVE HIGH: the fire simulation. LIVE LOW: chunkier fire, lighter on the graphics chip. CLASSIC: the old particle flame. Takes effect on the next run."
	fire_option.item_selected.connect(func(i: int): Settings.set_value("fire_quality", i))
	row.add_child(fire_option)
	# v0.9.37: the flames' look
	flame_option = OptionButton.new()
	flame_option.name = "FlameStyle"
	flame_option.add_item("NEW FLAMES", 1)
	flame_option.add_item("OLD FLAMES", 0)
	flame_option.tooltip_text = "NEW FLAMES: a wide cone burns as licks of flame rolling out in gouts, fatter with more flow; a multi-fuel kit weaves its fuels' colours; each fuel reaction has its own shape. OLD FLAMES: the fire as it was before v0.9.37. Narrow jets look the same either way. (LIVE fire only.)"
	flame_option.item_selected.connect(func(i: int): Settings.set_value("flame_style", flame_option.get_item_id(i)))
	row.add_child(flame_option)
	# v0.9.83: the grid the fire's air is worked out on
	flow_option = OptionButton.new()
	flow_option.name = "FireFlow"
	flow_option.add_item("FULL AIR GRID", 0)
	flow_option.add_item("HALF AIR GRID", 1)
	flow_option.tooltip_text = "FULL AIR GRID: the fire's air is worked out on the same grid as the flame (the default). HALF AIR GRID: on half of it, a quarter of the work for the heaviest part of the fire simulation. Lighter on the graphics chip, but a wide flame fills less of its cone and thin jets are coarser. LIVE HIGH and ULTRA only; takes effect on the next run. Damage is the same either way."
	flow_option.item_selected.connect(func(i: int): Settings.set_value("fire_flow", flow_option.get_item_id(i)))
	row.add_child(flow_option)
	_fire_row = row
	var box := numbers_check.get_parent()
	box.add_child(row)
	box.move_child(row, numbers_check.get_index() + 1)


## v0.9.18: the ambient score's own slider, on the VOLUME row (the panel has to fit a 720-high screen).
var music_slider: HSlider
var music_value: Label


func _add_music_row() -> void:
	var row: HBoxContainer = volume_slider.get_parent()
	var l := Label.new()
	l.text = "MUSIC"
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color(0.949, 0.906, 0.82))
	row.add_child(l)
	music_slider = HSlider.new()
	music_slider.name = "MusicSlider"
	music_slider.custom_minimum_size = Vector2(0, 26)
	music_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	music_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	music_slider.step = 5.0
	music_slider.tooltip_text = "The ambient score (the wastes in the Smokehouse, the burn in a run). 0 turns it off."
	row.add_child(music_slider)
	music_value = Label.new()
	music_value.custom_minimum_size = Vector2(70, 0)
	music_value.add_theme_font_size_override("font_size", 20)
	row.add_child(music_value)
	music_slider.value_changed.connect(func(v: float):
		Settings.set_value("music", v / 100.0)
		music_value.text = "%d%%" % int(v))
	music_slider.set_value_no_signal(round(Settings.music * 100.0))
	music_value.text = "%d%%" % int(round(Settings.music * 100.0))


## v0.6: FPS counter on/off (a CheckButton styled like the others).
func _add_fps_row() -> void:
	fps_check = CheckButton.new()
	fps_check.custom_minimum_size = Vector2(0, 44)
	fps_check.text = "SHOW FPS"
	fps_check.tooltip_text = "Frames per second and frame time: top right in runs and menus, beside the tabs in the Smokehouse."
	fps_check.button_pressed = Settings.show_fps
	fps_check.toggled.connect(func(on: bool): Settings.set_value("show_fps", on))
	var box := numbers_check.get_parent()
	box.add_child(fps_check)
	box.move_child(fps_check, numbers_check.get_index() + 2)


## v0.7.6: VSync on/off and a frame limit. VSync off with no limit shows what the machine can
## really do (the FPS counter is held to the refresh rate otherwise).
func _add_pacing_rows() -> void:
	var box := fps_check.get_parent()
	vsync_check = CheckButton.new()
	vsync_check.name = "VsyncCheck"
	vsync_check.custom_minimum_size = Vector2(0, 44)
	vsync_check.text = "VSYNC"
	vsync_check.tooltip_text = "On: one frame per screen refresh (60 a second on a 60 Hz screen), no tearing.\nOff: as many frames as the machine can draw, up to the frame limit, so the FPS counter shows what each fire setting really costs. The picture may tear.\n(A graphics driver set to force VSync on overrides this.)"
	vsync_check.button_pressed = Settings.vsync
	vsync_check.visible = OS.get_name() != "Web"
	vsync_check.toggled.connect(func(on: bool): Settings.set_value("vsync", on))
	box.add_child(vsync_check)
	var row := HBoxContainer.new()
	row.name = "FrameLimitRow"
	row.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = "FRAME LIMIT"
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	limit_option = OptionButton.new()
	limit_option.name = "FrameLimit"
	for i in Settings.FPS_LIMITS.size():
		var n: int = Settings.FPS_LIMITS[i]
		limit_option.add_item("NONE" if n == 0 else "%d FPS" % n, i)
	limit_option.tooltip_text = "The most frames a second the game draws. With VSync on, the screen's refresh rate is a limit too.\nNONE with VSync off runs flat out: good for measuring, but a limit keeps the graphics card cooler and quieter."
	limit_option.item_selected.connect(func(i: int):
		if i >= 0 and i < Settings.FPS_LIMITS.size():
			Settings.set_value("max_fps", Settings.FPS_LIMITS[i]))
	row.add_child(limit_option)
	_limit_row = row
	box.add_child(row)


## v0.7.1: the debug log. On, every session writes a file to a logs folder next to the game
## (see DebugLog); the buttons open that folder and copy the last run's log for pasting.
func _add_log_rows() -> void:
	log_check = CheckButton.new()
	log_check.custom_minimum_size = Vector2(0, 44)
	log_check.text = "DEBUG LOG"
	log_check.tooltip_text = "Writes what happens (your runs, hub actions, the crew, errors) to a text file in a logs folder next to the game, one file per session, so you can send it in after playing."
	log_check.toggled.connect(func(on: bool): Settings.set_value("debug_log", on))
	var box := numbers_check.get_parent()
	box.add_child(log_check)
	box.move_child(log_check, fps_check.get_index() + 1)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var open_b := Button.new()
	open_b.text = "OPEN LOG FOLDER"
	open_b.name = "OpenLogs"
	open_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	open_b.custom_minimum_size = Vector2(0, 40)
	open_b.tooltip_text = "Opens the folder with the log files (newest last)."
	open_b.pressed.connect(DebugLog.open_folder)
	row.add_child(open_b)
	log_copy = Button.new()
	log_copy.text = "COPY RUN LOG"
	log_copy.name = "CopyRunLog"
	log_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_copy.custom_minimum_size = Vector2(0, 40)
	log_copy.tooltip_text = "Copies the last run's part of the log, ready to paste."
	log_copy.pressed.connect(func():
		if DebugLog.copy_run():
			log_copy.text = "COPIED!"
			get_tree().create_timer(1.5, true).timeout.connect(func():
				if is_instance_valid(log_copy):
					log_copy.text = "COPY RUN LOG"))
	row.add_child(log_copy)
	log_career = Button.new()
	log_career.text = "DUMP CAREER"
	log_career.name = "DumpCareer"
	log_career.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_career.custom_minimum_size = Vector2(0, 40)
	log_career.tooltip_text = "Writes your whole career (every run, milestone, crew trip, the economy hour by hour and what the save holds now) to a log file in the log folder."
	log_career.pressed.connect(func():
		var p := CareerLog.dump()
		log_career.text = "WRITTEN!" if p != "" else "FAILED"
		if p != "":
			log_path.text = "CAREER LOG: " + p
		get_tree().create_timer(2.0, true).timeout.connect(func():
			if is_instance_valid(log_career):
				log_career.text = "DUMP CAREER"))
	row.add_child(log_career)
	for b in [open_b, log_copy, log_career]:
		b.add_theme_font_size_override("font_size", 15)
	box.add_child(row)
	box.move_child(row, log_check.get_index() + 1)
	_log_row = row
	# v0.7.2: the Windows download is a debug build, for full error logging
	log_warn = Label.new()
	log_warn.add_theme_font_size_override("font_size", 13)
	log_warn.add_theme_color_override("font_color", UITheme.ACCENT)
	log_warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_warn.custom_minimum_size = Vector2(300, 0)
	log_warn.text = "DEBUG BUILD: IT LOGS EVERY ERROR, WHICH CAN SLOW GAMEPLAY A LITTLE (ABOUT 10% MORE WORK FOR THE PROCESSOR). TURNING THE LOG OFF ONLY STOPS THE WRITING."
	log_warn.visible = OS.is_debug_build() and OS.has_feature("template")
	box.add_child(log_warn)
	box.move_child(log_warn, row.get_index() + 1)
	log_path = Label.new()
	log_path.add_theme_font_size_override("font_size", 13)
	log_path.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	log_path.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	log_path.custom_minimum_size = Vector2(300, 0)
	box.add_child(log_path)
	box.move_child(log_path, row.get_index() + 1)
	DebugLog.toggled.connect(_on_debug_log_toggled)


## v0.7.6: the switches two to a row and the rows in order, so the panel fits a 720-high screen
## with the debug-build note showing.
func _arrange() -> void:
	var box: VBoxContainer = $Box
	box.add_theme_constant_override("separation", 9)
	var a := _pair("ShakeNumbersRow", shake_check, numbers_check)
	var b := _pair("FpsVsyncRow", fps_check, vsync_check)
	var c := _pair("LogStylesRow", log_check, style_check)
	var order: Array = [$Box/Title, $Box/VolumeRow, fullscreen_check, _size_row, a, _fire_row, b, _limit_row,
		c, _log_row, log_warn, log_path, $Box/Hint, back_button]
	for i in order.size():
		box.move_child(order[i], i)


## v0.9.4: the rig's fuel styles on/off.
func _add_style_row() -> void:
	style_check = CheckButton.new()
	style_check.name = "RigStyles"
	style_check.custom_minimum_size = Vector2(0, 44)
	style_check.text = "FUEL STYLES"
	style_check.tooltip_text = "The flamethrower wears its fuels' looks: each tank its own fuel's, the gun, hose and rack the loaded tank's (they change when you swap). Off: the plain look."
	style_check.button_pressed = Settings.rig_styles
	style_check.toggled.connect(func(on: bool): Settings.set_value("rig_styles", on))
	numbers_check.get_parent().add_child(style_check)


func _pair(row_name: String, left: Control, right: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = row_name
	row.add_theme_constant_override("separation", 10)
	$Box.add_child(row)
	for c in [left, right]:
		c.reparent(row, false)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_stretch_ratio = 1.0
	return row


func open() -> void:
	_sync()
	visible = true
	back_button.grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _sync() -> void:
	volume_slider.set_value_no_signal(round(Settings.volume * 100.0))
	volume_value.text = "%d%%" % int(round(Settings.volume * 100.0))
	if music_slider:
		music_slider.set_value_no_signal(round(Settings.music * 100.0))
		music_value.text = "%d%%" % int(round(Settings.music * 100.0))
	fullscreen_check.set_pressed_no_signal(Settings.fullscreen)
	_fill_sizes()
	shake_check.set_pressed_no_signal(Settings.screen_shake)
	numbers_check.set_pressed_no_signal(Settings.damage_numbers)
	if fire_option:
		fire_option.select(Settings.fire_quality)
	if flame_option:
		flame_option.select(flame_option.get_item_index(Settings.flame_style))
	if flow_option:
		flow_option.select(flow_option.get_item_index(Settings.fire_flow))
	if fps_check:
		fps_check.set_pressed_no_signal(Settings.show_fps)
	if vsync_check:
		vsync_check.set_pressed_no_signal(Settings.vsync)
		limit_option.select(maxi(0, Settings.FPS_LIMITS.find(Settings.max_fps)))
	if style_check:
		style_check.set_pressed_no_signal(Settings.rig_styles)
	if log_check:
		log_check.set_pressed_no_signal(Settings.debug_log)
		log_path.text = ("LOG: " + DebugLog.path) if DebugLog.enabled else "THE DEBUG LOG IS OFF"
		log_copy.disabled = DebugLog.run_text() == ""


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
