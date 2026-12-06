extends Control
## Main menu: Continue (or Start), Save Slots (v0.7.10: three games; new games and imports happen
## there), Settings, Guide, Balance, Quit. The pig poses with whatever flamethrower the slot in
## use has equipped.
##
## The layout lives in scenes/main_menu.tscn and can be edited in the 2D
## editor (move the panel, restyle buttons, change texts). The background and
## the theme are re-applied from the art manifest at runtime, so swapped art
## shows up even if the scene still previews the old files.

@onready var background: TextureRect = %Background
@onready var pig_stage: Node2D = %PigStage
@onready var title_box: VBoxContainer = %TitleBox
@onready var continue_button: Button = %ContinueButton
@onready var new_game_button: Button = %NewGameButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton
@onready var save_summary: Label = %SaveSummary
@onready var confirm_layer: Control = %ConfirmNewGame
@onready var confirm_yes: Button = %ConfirmYes
@onready var confirm_no: Button = %ConfirmNo
@onready var settings_layer: Control = %SettingsLayer
@onready var settings: SettingsPanel = %Settings

var _import_button: Button          # v0.4: bring an older build's save over (into the slot in use)
var slots: SaveSlotsPanel            # v0.7.10: SAVE SLOTS
var leave_for_hub := true            # tests turn this off so CONTINUE doesn't change the scene
var guide: GuidePanel                # v0.7.4: the guide (GUIDE or F1)
var balance: BalancePanel            # v0.7.7: the BALANCE menu
var _flame: CPUParticles2D
var _rig: GunRig
var _t := 0.0
var _title_y := 0.0
var _base := {}
var _footer: Control


func _fit_menu(_s = null) -> void:
	var extra := Settings.screen_size() - Vector2(Settings.BASE)
	var off := (extra * 0.5).round()
	for n in _base:
		n.position = _base[n] + off
	_title_y = float(_base[title_box].y) + off.y
	if _footer:
		_footer.position = Vector2(16, 690 + extra.y)


func _ready() -> void:
	theme = UITheme.get_theme()
	background.texture = Art.texture("bg_wasteland")
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_pig()
	_title_y = title_box.position.y
	# v0.9.56: on a bigger screen the menu keeps its size and sits in the middle; the footer keeps its corner
	save_summary.size = Vector2(690, 26)
	save_summary.clip_text = true
	save_summary.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_base = {pig_stage: pig_stage.position, title_box: title_box.position, %MenuPanel: (%MenuPanel as Control).position, save_summary: save_summary.position}
	_footer = get_node_or_null("Footer")
	Settings.screen_resized.connect(_fit_menu)
	_fit_menu.call_deferred()
	continue_button.pressed.connect(_on_continue)
	# v0.7.10: NEW GAME became SAVE SLOTS (a new game is started in a slot there)
	new_game_button.text = "SAVE SLOTS"
	new_game_button.tooltip_text = "Three games, each in its own save: play, start over, import an older build's save or delete."
	new_game_button.pressed.connect(_open_slots)
	slots = SaveSlotsPanel.new()
	add_child(slots)
	slots.closed.connect(func():
		_refresh()
		new_game_button.grab_focus())
	slots.slots_changed.connect(func():
		_build_pig()
		_refresh())
	slots.play.connect(_play_slot)
	settings_button.pressed.connect(_open_settings)
	# v0.7.2: the Windows download is a debug build (full error logging); say so
	var footer := get_node_or_null("Footer") as Label
	if footer and OS.is_debug_build() and OS.has_feature("template"):
		footer.text += "\nDEBUG BUILD: FULL ERROR LOGGING, CAN RUN A LITTLE SLOWER (SETTINGS)"
		footer.position.y -= 24.0
	quit_button.pressed.connect(func(): get_tree().quit())
	confirm_yes.pressed.connect(_on_new_game)
	confirm_no.pressed.connect(func(): _show_confirm(false))
	settings.closed.connect(func():
		settings_layer.visible = false
		settings_button.grab_focus())
	quit_button.visible = OS.get_name() != "Web"
	_import_button = Button.new()
	var older := GameState.older_save()
	var label := str(older.get("label", "v0.4"))
	_import_button.text = "IMPORT %s SAVE" % label
	# v0.6.2 fix: every build since v0.4 shares the v0.4 save format, so only a v0.3 save gets the conversion text
	_import_button.tooltip_text = ("Bring your v0.3 game over. Old parts become the nearest lane part, keeping quality and affixes. The v0.3 save is not changed." if int(older.get("version", 3)) < 3
			else "Bring your %s game over as it is. The %s save is not changed." % [label, label])
	_import_button.custom_minimum_size = new_game_button.custom_minimum_size
	_import_button.focus_mode = new_game_button.focus_mode
	new_game_button.get_parent().add_child(_import_button)
	new_game_button.get_parent().move_child(_import_button, new_game_button.get_index() + 1)
	_import_button.pressed.connect(_on_import)
	var guide_btn := Button.new()
	guide_btn.name = "GuideButton"
	guide_btn.text = "GUIDE"
	guide_btn.tooltip_text = "How to play, and how everything works (F1 anywhere)."
	guide_btn.custom_minimum_size = settings_button.custom_minimum_size
	guide_btn.focus_mode = settings_button.focus_mode
	settings_button.get_parent().add_child(guide_btn)
	settings_button.get_parent().move_child(guide_btn, settings_button.get_index() + 1)
	guide = GuidePanel.new()
	add_child(guide)
	guide.closed.connect(func(): guide_btn.grab_focus())
	guide_btn.pressed.connect(func(): guide.open("start"))
	var bal_btn := Button.new()
	bal_btn.name = "BalanceButton"
	bal_btn.text = "BALANCE"
	bal_btn.tooltip_text = "Tune enemies, waves, reputation, the market and crafting costs (saved with this build, written to the debug log)."
	bal_btn.custom_minimum_size = settings_button.custom_minimum_size
	bal_btn.focus_mode = settings_button.focus_mode
	settings_button.get_parent().add_child(bal_btn)
	settings_button.get_parent().move_child(bal_btn, guide_btn.get_index() + 1)
	balance = BalancePanel.new()
	add_child(balance)
	balance.closed.connect(func(): bal_btn.grab_focus())
	bal_btn.pressed.connect(balance.open)
	confirm_layer.visible = false
	settings_layer.visible = false
	UITheme.wire_buttons(self)
	_refresh()
	if GameState.load_problem != "":      # v0.6.2: say so when the save on disk couldn't be read
		save_summary.visible = true
		save_summary.text = GameState.load_problem
		save_summary.add_theme_color_override("font_color", UITheme.BAD)
	elif GameState.run_cut_off:
		GameState.run_cut_off = false
		save_summary.visible = true
		save_summary.text = "THE GAME CLOSED MID-RUN, SO THAT RUN COUNTS AS ABANDONED  ·  " + save_summary.text
	continue_button.grab_focus()


func _has_progress() -> bool:
	return int(GameState.stats["runs"]) > 0 or GameState.cash > 0


func _refresh() -> void:
	var progress := _has_progress() and GameState.slot_live
	continue_button.text = "CONTINUE" if progress else "START"
	save_summary.visible = true
	save_summary.text = ("SLOT %d  ·  RUNS %d  ·  BEST THREAT %d  ·  %s ENERGY SPRINKLES" % [GameState.slot,
		int(GameState.stats["runs"]), int(GameState.stats["best_threat"]), UITheme.money(GameState.cash)]) if progress else "SLOT %d  ·  A NEW GAME" % GameState.slot
	save_summary.add_theme_color_override("font_color", Color(0.667, 0.718, 0.745))
	if _import_button:
		var older := GameState.older_save()
		_import_button.visible = not progress and not older.is_empty()
		_import_button.text = "IMPORT %s SAVE" % str(older.get("label", ""))


func _build_pig() -> void:
	for c in pig_stage.get_children():
		c.queue_free()
	var rig := GunRig.new()
	rig.preview = true
	_rig = rig
	pig_stage.add_child(rig)
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		if not it.is_empty():
			parts[slot] = {"base": it["base"]}
	var fuels := []
	for tk in GameState.tanks:
		if String(tk["fuel"]) != "":
			fuels.append(tk["fuel"])
	rig.build(parts, fuels)
	rig.set_aim(deg_to_rad(-18))
	rig.set_firing(true)
	_flame = CPUParticles2D.new()
	_flame.position = rig.muzzle_local
	_flame.texture = Art.texture("fx_flame")
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_flame.material = add
	_flame.amount = 160
	_flame.lifetime = 0.6
	_flame.direction = Vector2.RIGHT
	_flame.spread = 12.0
	_flame.gravity = Vector2(0, -60)
	_flame.initial_velocity_min = 300.0
	_flame.initial_velocity_max = 420.0
	_flame.scale_amount_min = 1.2
	_flame.scale_amount_max = 2.2
	_flame.angle_min = -180.0
	_flame.angle_max = 180.0
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.98, 0.85, 1.0))
	g.set_color(1, Color(0.35, 0.08, 0.04, 0.0))
	g.add_point(0.15, Color(1.0, 0.82, 0.3, 1.0))
	g.add_point(0.45, Color(1.0, 0.5, 0.1, 0.9))
	_flame.color_ramp = g
	rig.arm_pivot.add_child(_flame)


func _process(delta: float) -> void:
	_t += delta
	if _flame:
		_flame.emitting = fmod(_t, 2.4) < 1.5
		if _rig != null and is_instance_valid(_rig):
			_rig.set_firing(_flame.emitting)
			_rig.set_bob(sin(_t * 22.0) * 1.1 if _flame.emitting else sin(_t * 3.2) * 0.9)
	title_box.position.y = _title_y + round(sin(_t * 1.6) * 2.0) * 3.0


func _on_continue() -> void:
	Sfx.play("ui_click", 0.0, 0.0)
	if not GameState.slot_live:            # the slot in use was deleted: a new game there
		GameState.use_slot(GameState.slot)
	if leave_for_hub:
		get_tree().change_scene_to_file("res://scenes/hub.tscn")


func _open_slots() -> void:
	Sfx.play("ui_click", -6.0, 0.0)
	slots.open()


## SAVE SLOTS > PLAY (or NEW GAME): load that slot and go in.
func _play_slot(n: int) -> void:
	GameState.use_slot(n)
	slots.close()
	_build_pig()
	_refresh()
	_on_continue()


func _show_confirm(on: bool) -> void:
	confirm_layer.visible = on
	if on:
		confirm_no.grab_focus()
	else:
		new_game_button.grab_focus()


func _on_new_game() -> void:
	GameState.new_game_in(GameState.slot)
	Sfx.play("death", -6.0, 0.0)
	confirm_layer.visible = false
	_build_pig()
	_refresh()
	continue_button.grab_focus()


func _on_import() -> void:
	var older := GameState.older_save()
	if GameState.import_older_into(GameState.slot):
		Sfx.play("buy", -4.0, 0.0)
		_build_pig()
		_refresh()
		save_summary.visible = true
		save_summary.text = "%s SAVE IMPORTED  ·  %s" % [str(older.get("label", "")), save_summary.text]
		_import_button.visible = false
		continue_button.grab_focus()
	else:
		save_summary.visible = true
		save_summary.text = "COULDN'T READ THE SAVE AT " + str(older.get("path", "?")).to_upper()


func _open_settings() -> void:
	settings_layer.visible = true
	settings.open()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("guide") and not guide.visible and not settings_layer.visible and not slots.visible:
		guide.open("start")
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause") and confirm_layer.visible:
		_show_confirm(false)
		get_viewport().set_input_as_handled()
