class_name GameMenu
extends Control
## The in-game menu (Esc). In the Smokehouse it offers Resume, Flamethrower
## status, Settings, Save & main menu and Save & quit. During a run it pauses
## the fight and offers Resume, Flamethrower status, Settings and Abandon run.
##
## The layout lives in scenes/ui/game_menu.tscn; buttons are shown or hidden
## per context by this script. v0.7.4: GUIDE [F1] (the GuidePanel, added here in code).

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
var guide: GuidePanel                # v0.7.4
var guide_button: Button
var guide_page := ""                 # the page GUIDE opens on ("" = the run page in a run, else the last one)
var balance: BalancePanel            # v0.7.7: the BALANCE menu
var balance_button: Button
var prestige: PrestigePanels         # v0.9.21: NEW TRUCK and the Emporium
var truck_button: Button
var shop_button: Button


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
	guide_button = UITheme.button("GUIDE  [F1]", "icon_bench")
	guide_button.name = "GuideButton"
	guide_button.custom_minimum_size = Vector2(0, 46)
	guide_button.tooltip_text = "How everything works: runs, the flamethrower, every lane, set, fuel and mutant."
	status_button.get_parent().add_child(guide_button)
	status_button.get_parent().move_child(guide_button, status_button.get_index() + 1)
	guide_button.pressed.connect(_open_guide)
	guide = GuidePanel.new()
	add_child(guide)
	guide.closed.connect(_back_to_menu)
	balance_button = UITheme.button("BALANCE")
	balance_button.name = "BalanceButton"
	balance_button.custom_minimum_size = Vector2(0, 46)
	balance_button.tooltip_text = "Tune enemy density, toughness and speed, waves, reputation, the market and crafting costs. Every change goes in the debug log."
	settings_button.get_parent().add_child(balance_button)
	settings_button.get_parent().move_child(balance_button, settings_button.get_index() + 1)
	balance_button.pressed.connect(_open_balance)
	balance = BalancePanel.new()
	add_child(balance)
	balance.closed.connect(_back_to_menu)
	# v0.9.21: the prestige
	truck_button = UITheme.button("NEW TRUCK", "icon_wagon")
	truck_button.name = "NewTruckButton"
	truck_button.custom_minimum_size = Vector2(0, 46)
	truck_button.tooltip_text = "Sell the truck and start the Smokehouse over, keeping what you've learned, for Harry Berries (from best threat %d; the first truck from %d)." % [PrestigeDB.UNLOCK_THREAT, PrestigeDB.FIRST_UNLOCK_THREAT]
	main_menu_button.get_parent().add_child(truck_button)
	main_menu_button.get_parent().move_child(truck_button, main_menu_button.get_index())
	truck_button.pressed.connect(func(): open_prestige("truck"))
	shop_button = UITheme.button("NEEDLESS COMPLEXITY EMPORIUM", "icon_cat")
	shop_button.name = "EmporiumButton"
	shop_button.custom_minimum_size = Vector2(0, 46)
	shop_button.tooltip_text = "Spend Harry Berries on lasting buffs for the flamethrower and the economy."
	main_menu_button.get_parent().add_child(shop_button)
	main_menu_button.get_parent().move_child(shop_button, truck_button.get_index() + 1)
	shop_button.pressed.connect(func(): open_prestige("shop"))
	prestige = PrestigePanels.new()
	add_child(prestige)
	prestige.closed.connect(_back_to_menu)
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
	truck_button.visible = not in_run                        # v0.9.21
	shop_button.visible = not in_run
	main_menu_button.visible = not in_run
	quit_button.visible = not in_run and OS.get_name() != "Web"
	menu_panel.visible = true
	settings.visible = false
	status.visible = false
	guide.visible = false
	balance.visible = false
	prestige.visible = false
	visible = true
	resume_button.grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	settings.visible = false
	status.visible = false
	guide.visible = false
	balance.visible = false
	prestige.visible = false
	resumed.emit()


## Jumps straight to the flamethrower sheet (Tab or C); closing the sheet
## closes the whole menu.
func open_status_only(loadout: Dictionary = {}) -> void:
	run_loadout = loadout
	_status_only = true
	visible = true
	menu_panel.visible = false
	settings.visible = false
	guide.visible = false
	status.open(run_loadout)


## v0.7.4: straight to the guide (F1); closing it closes the whole menu.
func open_guide_only(page := "") -> void:
	_status_only = true
	visible = true
	menu_panel.visible = false
	settings.visible = false
	status.visible = false
	guide.open(page)


func _open_guide() -> void:
	menu_panel.visible = false
	guide.open(guide_page if guide_page != "" else ("runs" if in_run else ""))


func _open_status() -> void:
	menu_panel.visible = false
	status.open(run_loadout if in_run else {})


func _open_settings() -> void:
	menu_panel.visible = false
	settings.open()


func _open_balance() -> void:
	menu_panel.visible = false
	balance.open()


## v0.9.21: NEW TRUCK or the Emporium, from the menu or straight from the Smokehouse's top bar.
func open_prestige(which: String) -> void:
	if not visible:
		visible = true
		in_run = false
		_status_only = true                 # (closing the sheet closes the menu, like the flamethrower sheet)
		settings.visible = false
		status.visible = false
		guide.visible = false
		balance.visible = false
	menu_panel.visible = false
	prestige.open(which)


func _back_to_menu() -> void:
	if not visible:
		return
	if not menu_panel.visible and not settings.visible and not status.visible and not guide.visible and not balance.visible and not prestige.visible:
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
