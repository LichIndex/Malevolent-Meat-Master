class_name BalancePanel
extends Control
## v0.7.7: the BALANCE menu (Esc menu and main menu). A slider for each of Tuning's knobs, with
## its value, a LOCK (a locked knob can't be dragged or reset, as a locked part can't be
## scrapped) and a reset. RESET ALL puts every unlocked knob back. Changes apply at once (mutant
## changes from the next wave); they're saved with this build and written to the debug log.
## v0.9.2: LOCK ALL / UNLOCK ALL (one button: it unlocks when every number is locked).

signal closed

var _rows := {}                      # id -> {slider, value, lock, reset}
var last_id := ""                    # the knob last dragged, reset or locked (Space's fallback)
var _all: Button
var _lock_all: Button                # v0.9.2
var _status: Label


func _ready() -> void:
	name = "Balance"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # v0.7.10: and the offsets (it had no size on the main menu, so its dim and click-block did nothing)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UITheme.get_theme()
	visible = false
	_build()
	Tuning.changed.connect(_sync)


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(150, 18)
	panel.size = Vector2(980, 684)
	Fit.overlay.call_deferred(panel)             # v0.9.56: in the middle of a bigger screen
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var t := UITheme.label("BALANCE", UITheme.SIZE_BIG, UITheme.ACCENT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	_all = UITheme.button("RESET ALL")
	_all.name = "ResetAll"
	_all.custom_minimum_size = Vector2(150, 38)
	_all.tooltip_text = "Every unlocked number back to the game as shipped."
	_all.pressed.connect(Tuning.reset_all)
	head.add_child(_all)
	_lock_all = UITheme.button("LOCK ALL")
	_lock_all.name = "LockAll"
	_lock_all.custom_minimum_size = Vector2(170, 38)
	_lock_all.tooltip_text = "Lock every number (or, when they're all locked, unlock them all). A locked number can't be dragged or reset."
	_lock_all.pressed.connect(func(): Tuning.set_all_locked(not Tuning.all_locked()))
	head.add_child(_lock_all)
	var back := UITheme.button("BACK  [ESC]")
	back.name = "Close"
	back.custom_minimum_size = Vector2(150, 38)
	back.pressed.connect(close)
	head.add_child(back)
	_status = UITheme.label("", UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_status)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 3)
	sc.add_child(list)
	var group := ""
	for k in Tuning.KNOBS:
		if k[2] != group:
			group = k[2]
			var g := UITheme.label(group, UITheme.SIZE_SMALL, UITheme.ACCENT)
			list.add_child(g)
		list.add_child(_row(k))
	UITheme.wire_buttons(self)


func _row(k: Array) -> HBoxContainer:
	var id: String = k[0]
	var row := HBoxContainer.new()
	row.name = "knob_" + id
	row.add_theme_constant_override("separation", 8)
	var l := UITheme.label(String(k[1]).to_upper(), 15, UITheme.TEXT)
	l.custom_minimum_size = Vector2(370, 0)
	l.clip_text = true
	l.tooltip_text = String(k[9]) if String(k[9]) != "" else String(k[1])
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(l)
	var s := HSlider.new()
	s.name = "Slider"
	s.min_value = float(k[4])
	s.max_value = float(k[5])
	s.step = float(k[6])
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.custom_minimum_size = Vector2(0, 26)
	s.focus_mode = Control.FOCUS_NONE
	s.tooltip_text = l.tooltip_text
	s.value_changed.connect(func(x: float):
		last_id = id
		Tuning.set_value(id, x))
	row.add_child(s)
	var val := UITheme.label("", 15, UITheme.TEXT)
	val.name = "Value"
	val.custom_minimum_size = Vector2(80, 0)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(val)
	var lock := UITheme.button("LOCK")
	lock.name = "Lock"
	lock.toggle_mode = true
	lock.custom_minimum_size = Vector2(92, 30)
	lock.add_theme_font_size_override("font_size", 14)
	lock.tooltip_text = "A locked number can't be dragged or reset (RESET ALL skips it). Press again to unlock."
	lock.toggled.connect(func(on: bool):
		last_id = id
		Tuning.set_locked(id, on))
	row.add_child(lock)
	var reset := UITheme.button("RESET")
	reset.name = "Reset"
	reset.custom_minimum_size = Vector2(86, 30)
	reset.add_theme_font_size_override("font_size", 14)
	reset.tooltip_text = "Back to %s (as shipped)." % Tuning.fmt(k, float(k[7]))
	reset.pressed.connect(func():
		last_id = id
		Tuning.reset(id))
	row.add_child(reset)
	_rows[id] = {"slider": s, "value": val, "lock": lock, "reset": reset, "label": l, "row": row}
	return row


## v0.7.7: Space locks or unlocks the number under the mouse, else the last one touched.
func space_target() -> String:
	var at := get_global_mouse_position()
	for id in _rows:
		var row: Control = _rows[id]["row"]
		if row.is_visible_in_tree() and row.get_global_rect().has_point(at):
			return id
	return last_id


func toggle_lock_key() -> void:
	var id := space_target()
	if id == "":
		return
	last_id = id
	Tuning.set_locked(id, not Tuning.is_locked(id))
	Sfx.play("ui_click", -6.0)


func open() -> void:
	visible = true
	_sync()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _sync() -> void:
	if _rows.is_empty():
		return
	for k in Tuning.KNOBS:
		var id: String = k[0]
		var r: Dictionary = _rows[id]
		var v := Tuning.value(id)
		var locked := Tuning.is_locked(id)
		(r["slider"] as HSlider).set_value_no_signal(v)
		(r["slider"] as HSlider).editable = not locked
		var changed := not Tuning.is_default(id)
		(r["value"] as Label).text = Tuning.fmt(k, v)
		(r["value"] as Label).add_theme_color_override("font_color", UITheme.ACCENT if changed else UITheme.TEXT_DIM)
		(r["label"] as Label).add_theme_color_override("font_color", UITheme.ACCENT if changed else UITheme.TEXT)
		var lb: Button = r["lock"]
		lb.set_pressed_no_signal(locked)
		lb.text = "LOCKED" if locked else "LOCK"
		(r["reset"] as Button).disabled = locked or not changed
	var all_locked := true
	for k in Tuning.KNOBS:
		if not Tuning.is_locked(k[0]) and not Tuning.is_default(k[0]):
			all_locked = false
	_all.disabled = all_locked
	_lock_all.text = "UNLOCK ALL" if Tuning.all_locked() else "LOCK ALL"
	_status.text = ("AS SHIPPED. " if Tuning.all_default() else "CHANGED: " + Tuning.text().to_upper() + ". ") + \
		"CHANGES APPLY AT ONCE (MUTANT CHANGES FROM THE NEXT WAVE), ARE SAVED WITH THIS BUILD AND GO IN THE DEBUG LOG. SPACE LOCKS OR UNLOCKS THE NUMBER UNDER THE MOUSE."


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		toggle_lock_key()
		get_viewport().set_input_as_handled()
