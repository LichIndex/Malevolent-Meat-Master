class_name SettingsPanel
extends PanelContainer
## Volume, fullscreen, screen shake and damage numbers. The layout lives in
## scenes/ui/settings_panel.tscn; this script only wires the controls to the
## Settings autoload, which saves them to user://settings.cfg.

signal closed

@onready var volume_slider: HSlider = %VolumeSlider
@onready var volume_value: Label = %VolumeValue
@onready var fullscreen_check: CheckButton = %FullscreenCheck
@onready var shake_check: CheckButton = %ShakeCheck
@onready var numbers_check: CheckButton = %NumbersCheck
@onready var back_button: Button = %BackButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UITheme.get_theme()      # the scene's ui_theme.tres is an editor preview
	fullscreen_check.visible = OS.get_name() != "Web"
	_sync()
	volume_slider.value_changed.connect(func(v: float):
		Settings.set_value("volume", v / 100.0)
		volume_value.text = "%d%%" % int(v)
		Sfx.play("ui_click", -6.0, 0.05, 0.08))
	fullscreen_check.toggled.connect(func(on: bool): Settings.set_value("fullscreen", on))
	shake_check.toggled.connect(func(on: bool): Settings.set_value("screen_shake", on))
	numbers_check.toggled.connect(func(on: bool): Settings.set_value("damage_numbers", on))
	back_button.pressed.connect(close)
	UITheme.wire_buttons(self)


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
	shake_check.set_pressed_no_signal(Settings.screen_shake)
	numbers_check.set_pressed_no_signal(Settings.damage_numbers)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
