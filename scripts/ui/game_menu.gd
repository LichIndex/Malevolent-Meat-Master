class_name GameMenu
extends Control
## The in-game menu (Esc). In the Smokehouse it offers Resume, Flamethrower
## status, Settings, Save & main menu and Save & quit. During a run it pauses
## the fight and offers Resume, Flamethrower status, Settings and Abandon run.
##
## The layout lives in scenes/ui/game_menu.tscn; buttons are shown or hidden
## per context by this script.

signal resumed
signal abandon_requested

@onready var heading: Label = %Heading
@onready var subheading: Label = %Subheading
@onready var menu_panel: PanelContainer = %MenuPanel
@onready var resume_button: Button = %ResumeButton
@onready var status_button: Button = %StatusButton
@onready var settings_button: Button = %SettingsButton
@onready var abandon_button: Button = %AbandonButton
@onready var main_menu_button: Button = %MainMenuButton
@onready var quit_button: Button = %QuitButton
@onready var settings: SettingsPanel = %Settings
@onready var status: FlamethrowerStatus = %Status

var in_run := false
var run_loadout := {}                # the run's loadout, for the status sheet
var _confirm_abandon := false
var _status_only := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UITheme.get_theme()      # the scene's ui_theme.tres is an editor preview
	visible = false
	settings.visible = false
	status.visible = false
	resume_button.pressed.connect(close)
	status_button.pressed.connect(_open_status)
	settings_button.pressed.connect(_open_settings)
	abandon_button.pressed.connect(_on_abandon)
	main_menu_button.pressed.connect(_on_main_menu)
	quit_button.pressed.connect(_on_quit)
	settings.closed.connect(_back_to_menu)
	status.closed.connect(_back_to_menu)
	UITheme.wire_buttons(self)


## context: "hub" or "run"
func open(context: String, subtitle := "") -> void:
	in_run = context == "run"
	_status_only = false
	_confirm_abandon = false
	abandon_button.text = "ABANDON RUN (COUNTS AS A DEATH)"
	heading.text = "PAUSED" if in_run else "MENU"
	subheading.text = subtitle
	subheading.visible = subtitle != ""
	abandon_button.visible = in_run
	main_menu_button.visible = not in_run
	quit_button.visible = not in_run and OS.get_name() != "Web"
	menu_panel.visible = true
	settings.visible = false
	status.visible = false
	visible = true
	resume_button.grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	settings.visible = false
	status.visible = false
	resumed.emit()


## Jumps straight to the flamethrower sheet (Tab or C); closing the sheet
## closes the whole menu.
func open_status_only(loadout: Dictionary = {}) -> void:
	run_loadout = loadout
	_status_only = true
	visible = true
	menu_panel.visible = false
	settings.visible = false
	status.open(run_loadout)


func _open_status() -> void:
	menu_panel.visible = false
	status.open(run_loadout if in_run else {})


func _open_settings() -> void:
	menu_panel.visible = false
	settings.open()


func _back_to_menu() -> void:
	if not visible:
		return
	if not menu_panel.visible and not settings.visible and not status.visible:
		if _status_only:
			close()
			return
		menu_panel.visible = true
		resume_button.grab_focus()


func _on_abandon() -> void:
	if not _confirm_abandon:
		_confirm_abandon = true
		abandon_button.text = "REALLY? CLICK AGAIN TO ABANDON"
		return
	visible = false
	abandon_requested.emit()


func _on_main_menu() -> void:
	GameState.save_game()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_quit() -> void:
	GameState.save_game()
	get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not menu_panel.visible:
		return
	if event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
