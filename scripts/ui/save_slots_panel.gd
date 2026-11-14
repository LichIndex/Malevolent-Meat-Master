class_name SaveSlotsPanel
extends Control
## v0.7.10: SAVE SLOTS (main menu). Three games, each in its own file. Every slot shows what it
## holds (runs, best threat, Energy Sprinkles, time played, cats, when it was saved) and has PLAY,
## NEW GAME, IMPORT (the newest older build's save) and DELETE. Replacing or deleting a slot that
## holds a game asks first. Settings and the BALANCE menu are shared by all three.

signal closed
signal play(slot: int)               # the main menu loads it and goes to the Smokehouse
signal slots_changed                 # a slot was replaced, imported or deleted (the menu redraws the pig)

var _rows := {}                      # slot -> {box, title, tag, line1, line2, play, new, imp, del}
var _status: Label
var _confirm: Control
var _q: Label
var _detail: Label
var _yes: Button
var _no: Button
var _pending := Callable()


func _ready() -> void:
	name = "SaveSlots"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UITheme.get_theme()
	visible = false
	_build()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(170, 110)
	panel.size = Vector2(940, 500)
	Fit.overlay.call_deferred(panel)             # v0.9.56
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var t := UITheme.label("SAVE SLOTS", UITheme.SIZE_BIG, UITheme.ACCENT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var back := UITheme.button("BACK  [ESC]")
	back.name = "Close"
	back.custom_minimum_size = Vector2(160, 40)
	back.pressed.connect(close)
	back.focus_mode = Control.FOCUS_ALL
	head.add_child(back)
	var note := UITheme.label("THREE GAMES, EACH IN ITS OWN SAVE. THE GAME OPENS ON THE ONE YOU PLAYED LAST. SETTINGS AND THE BALANCE MENU ARE SHARED BY ALL THREE.",
		UITheme.SIZE_SMALL - 3, UITheme.TEXT_DIM)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(note)
	for n in range(1, GameState.SLOT_COUNT + 1):
		v.add_child(_row(n))
	_status = UITheme.label("", UITheme.SIZE_SMALL - 2, UITheme.GOOD)
	_status.name = "Status"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_status)
	_build_confirm()
	UITheme.wire_buttons(self)


func _row(n: int) -> PanelContainer:
	var box := PanelContainer.new()
	box.name = "slot_%d" % n
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.078, 0.106, 0.125, 0.92)
	sb.set_border_width_all(2)
	sb.border_color = UITheme.TEXT_DIM
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	box.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	box.add_child(h)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	h.add_child(info)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	info.add_child(top)
	var title := UITheme.label("SLOT %d" % n, 26, UITheme.ACCENT)
	top.add_child(title)
	var tag := UITheme.label("PLAYING", 17, UITheme.GOOD)
	tag.name = "Playing"
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(tag)
	var line1 := UITheme.label("", 18, UITheme.TEXT)
	line1.name = "Line1"
	info.add_child(line1)
	var line2 := UITheme.label("", 16, UITheme.TEXT_DIM)
	line2.name = "Line2"
	info.add_child(line2)
	var btns := GridContainer.new()
	btns.columns = 2
	btns.add_theme_constant_override("h_separation", 6)
	btns.add_theme_constant_override("v_separation", 6)
	h.add_child(btns)
	var play_b := _btn("PLAY", "Play", btns)
	play_b.pressed.connect(_on_play.bind(n))
	var new_b := _btn("NEW GAME", "New", btns)
	new_b.pressed.connect(_on_new.bind(n))
	var imp_b := _btn("IMPORT", "Import", btns)
	imp_b.pressed.connect(_on_import.bind(n))
	var del_b := _btn("DELETE", "Delete", btns)
	del_b.pressed.connect(_on_delete.bind(n))
	_rows[n] = {"box": box, "style": sb, "tag": tag, "line1": line1, "line2": line2, "play": play_b, "new": new_b, "imp": imp_b, "del": del_b}
	return box


func _btn(text: String, nm: String, parent: Node) -> Button:
	var b := UITheme.button(text)
	b.name = nm
	b.custom_minimum_size = Vector2(150, 40)
	b.add_theme_font_size_override("font_size", 16)
	b.clip_text = true
	b.focus_mode = Control.FOCUS_ALL         # (the menu works from the keyboard)
	parent.add_child(b)
	return b


func _build_confirm() -> void:
	_confirm = Control.new()
	_confirm.name = "Confirm"
	_confirm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm.visible = false
	add_child(_confirm)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm.add_child(dim)
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm.add_child(c)
	var box := PanelContainer.new()
	c.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.custom_minimum_size = Vector2(620, 0)
	box.add_child(v)
	_q = UITheme.label("", UITheme.SIZE_BIG - 4, UITheme.ACCENT)
	_q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_q)
	_detail = UITheme.label("", UITheme.SIZE_SMALL - 2, UITheme.TEXT)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_detail)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	_yes = UITheme.button("YES")
	_yes.name = "Yes"
	_yes.custom_minimum_size = Vector2(240, 44)
	_yes.pressed.connect(_on_yes)
	_yes.focus_mode = Control.FOCUS_ALL
	row.add_child(_yes)
	_no = UITheme.button("NO, KEEP IT")
	_no.name = "No"
	_no.custom_minimum_size = Vector2(240, 44)
	_no.pressed.connect(_cancel_confirm)
	_no.focus_mode = Control.FOCUS_ALL
	row.add_child(_no)


func open() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size          # (full screen, whatever the parent's size is right now)
	visible = true
	_status.text = ""
	_confirm.visible = false
	refresh()
	(_rows[GameState.slot]["play"] as Button).grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	_confirm.visible = false
	closed.emit()


func refresh() -> void:
	for n in _rows:
		var r: Dictionary = _rows[n]
		var info := GameState.slot_info(n)
		var has: bool = info["exists"]
		var cur: bool = info["current"] and GameState.slot_live
		(r["tag"] as Label).visible = cur
		(r["style"] as StyleBoxFlat).border_color = UITheme.ACCENT if cur else UITheme.TEXT_DIM
		var l1 := r["line1"] as Label
		var l2 := r["line2"] as Label
		if not has:
			l1.text = "EMPTY"
			l1.add_theme_color_override("font_color", UITheme.TEXT_DIM)
			l2.text = "PLAY OR NEW GAME STARTS A GAME HERE."
		elif info.has("problem"):
			l1.text = "THIS SAVE " + String(info["problem"])
			l1.add_theme_color_override("font_color", UITheme.BAD)
			l2.text = "PLAY TRIES ITS BACKUP; AN UNREADABLE FILE IS KEPT ASIDE, NEVER OVERWRITTEN."
		else:
			l1.text = "RUNS %d  ·  BEST THREAT %d  ·  %s ENERGY SPRINKLES%s" % [int(info["runs"]), int(info["best_threat"]), UITheme.money(int(info["cash"])), ("  ·  SPICY LEVEL %d" % int(info.get("spicy", 0))) if int(info.get("spicy", 0)) > 0 else ""]
			l1.add_theme_color_override("font_color", UITheme.TEXT)
			l2.text = "%s PLAYED  ·  %d CATS  ·  %d PARTS  ·  %s" % [DebugLog.dur(float(info["play_time"])).to_upper(), int(info["crew"]), int(info["parts"]),
				("PLAYING NOW" if cur else "SAVED " + _when(int(info["saved"])))]
		(r["play"] as Button).text = "CONTINUE" if cur else "PLAY"
		(r["play"] as Button).tooltip_text = "Back to this game." if cur else ("Load this game (time away counts, as it would at start-up)." if has else "Start a new game in this slot.")
		(r["new"] as Button).tooltip_text = "Start over in this slot (asks first)." if has else "Start a new game in this slot."
		var older := GameState.older_save(n)
		var ib := r["imp"] as Button
		ib.visible = not older.is_empty()
		ib.text = "IMPORT %s" % String(older.get("label", "")) if not older.is_empty() else "IMPORT"
		ib.tooltip_text = "Bring your %s game into this slot as it is. The %s save is not changed.%s" % [older.get("label", ""), older.get("label", ""),
			" This replaces what the slot holds (asks first)." if has else ""]
		var db := r["del"] as Button
		db.disabled = not has
		db.tooltip_text = "Delete this slot's save, its backup and its career journal (asks first)." if has else "Nothing to delete."


func _when(unix: int) -> String:
	if unix <= 0:
		return "?"
	var d := Time.get_datetime_dict_from_unix_time(unix + int(Time.get_time_zone_from_system().get("bias", 0)) * 60)
	return "%04d-%02d-%02d %02d:%02d" % [d["year"], d["month"], d["day"], d["hour"], d["minute"]]


# ----------------------------------------------------------------------- actions
func _on_play(n: int) -> void:
	Sfx.play("ui_click", 0.0, 0.0)
	play.emit(n)


func _on_new(n: int) -> void:
	if GameState.slot_info(n)["exists"]:
		_ask("START OVER IN SLOT %d?" % n, "THIS WIPES THE GAME IN SLOT %d: STASH, YARD, KITCHEN, CATS AND ENERGY SPRINKLES. THE OTHER SLOTS AND YOUR SETTINGS ARE KEPT." % n,
			"YES, START OVER", _do_new.bind(n))
	else:
		_do_new(n)


func _do_new(n: int) -> void:
	GameState.new_game_in(n)
	Sfx.play("death", -6.0, 0.0)
	slots_changed.emit()
	play.emit(n)


func _on_import(n: int) -> void:
	var older := GameState.older_save(n)
	if older.is_empty():
		return
	if GameState.slot_info(n)["exists"]:
		_ask("IMPORT INTO SLOT %d?" % n, "THE %s GAME REPLACES WHAT SLOT %d HOLDS. THE %s SAVE ITSELF IS NOT CHANGED." % [older["label"], n, older["label"]],
			"YES, IMPORT", _do_import.bind(n))
	else:
		_do_import(n)


func _do_import(n: int) -> void:
	var older := GameState.older_save(n)
	if GameState.import_older_into(n):
		Sfx.play("buy", -4.0, 0.0)
		_status.text = "%s SAVE IMPORTED INTO SLOT %d. PRESS CONTINUE TO PLAY IT." % [older.get("label", ""), n]
		_status.add_theme_color_override("font_color", UITheme.GOOD)
	else:
		_status.text = "COULDN'T READ THE SAVE AT " + str(older.get("path", "?")).to_upper()
		_status.add_theme_color_override("font_color", UITheme.BAD)
	slots_changed.emit()
	refresh()


func _on_delete(n: int) -> void:
	if not GameState.slot_info(n)["exists"]:
		return
	_ask("DELETE SLOT %d?" % n, "ITS SAVE, ITS BACKUP AND ITS CAREER JOURNAL ARE DELETED FOR GOOD. THE OTHER SLOTS ARE KEPT.", "YES, DELETE IT", _do_delete.bind(n))


func _do_delete(n: int) -> void:
	GameState.delete_slot(n)
	Sfx.play("death", -8.0, 0.0)
	_status.text = "SLOT %d DELETED." % n
	_status.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	slots_changed.emit()
	refresh()


func _ask(q: String, detail: String, yes: String, then: Callable) -> void:
	_q.text = q
	_detail.text = detail
	_yes.text = yes
	_pending = then
	_confirm.visible = true
	_no.grab_focus()


func _on_yes() -> void:
	_confirm.visible = false
	var f := _pending
	_pending = Callable()
	if f.is_valid():
		f.call()


func _cancel_confirm() -> void:
	_confirm.visible = false
	_pending = Callable()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("pause"):
		if _confirm.visible:
			_cancel_confirm()
		else:
			close()
		get_viewport().set_input_as_handled()
