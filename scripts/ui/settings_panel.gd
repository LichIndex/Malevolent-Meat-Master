class_name SettingsPanel
extends PanelContainer
## Volume, fullscreen and window size, screen shake, damage numbers, fire effects and the FPS counter. The layout lives in
## scenes/ui/settings_panel.tscn; this script only wires the controls to the
## Settings autoload, which saves them to user://settings.cfg.

signal closed

@onready var volume_slider: HSlider = %VolumeSlider
@onready var volume_value: Label = %VolumeValue
@onready var fullscreen_check: CheckButton = %FullscreenCheck
@onready var shake_check: CheckButton = %ShakeCheck
@onready var numbers_check: CheckButton = %NumbersCheck
@onready var back_button: Button = %BackButton
var fire_option: OptionButton
var fps_check: CheckButton
var size_option: OptionButton        # v0.6.3
var _size_choices: Array = []

const FIRE_CHOICES := ["CLASSIC", "LIVE LOW", "LIVE HIGH"]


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
	_add_fps_row()
	Settings.changed.connect(func():       # F11 / Alt+Enter while the panel is open
		if is_visible_in_tree():
			_sync())
	back_button.pressed.connect(close)
	UITheme.wire_buttons(self)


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
	size_option.tooltip_text = "The window's size when not fullscreen. Everything scales with it (you can also drag or maximize the window). Whole multiples of 1280 x 720 give the sharpest pixels."
	size_option.item_selected.connect(func(i: int):
		if i >= 0 and i < _size_choices.size():
			Settings.set_window_size(_size_choices[i]))
	row.add_child(size_option)
	var box := fullscreen_check.get_parent()
	box.add_child(row)
	box.move_child(row, fullscreen_check.get_index() + 1)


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
	fire_option.tooltip_text = "LIVE HIGH: the full fire simulation. LIVE LOW: chunkier fire, lighter on the graphics chip. CLASSIC: the old particle flame. Takes effect on the next run."
	fire_option.item_selected.connect(func(i: int): Settings.set_value("fire_quality", i))
	row.add_child(fire_option)
	var box := numbers_check.get_parent()
	box.add_child(row)
	box.move_child(row, numbers_check.get_index() + 1)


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
	fullscreen_check.set_pressed_no_signal(Settings.fullscreen)
	_fill_sizes()
	shake_check.set_pressed_no_signal(Settings.screen_shake)
	numbers_check.set_pressed_no_signal(Settings.damage_numbers)
	if fire_option:
		fire_option.select(Settings.fire_quality)
	if fps_check:
		fps_check.set_pressed_no_signal(Settings.show_fps)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
