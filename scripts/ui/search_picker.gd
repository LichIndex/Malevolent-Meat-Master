class_name SearchPicker
extends Button
## v0.9.7: a dropdown for long lists (the Showroom's custom order editor). It looks like an
## OptionButton, but its list opens in a panel that shows what every choice does under its name,
## and a box at the top filters the list as you type (on lists longer than FILTER_FROM).
## API like an OptionButton's: add_choice(), select(), selected, item_selected(index).
## While the list is open, PanelKit holds its rebuilds (the "holds_rebuild" meta), so nothing
## pulls it out from under you.

signal item_selected(index: int)

const FILTER_FROM := 6
const LIST_W := 460.0
const LIST_H := 430.0

var selected := -1
var choices: Array = []              # [{text, desc, color}]
var _popup: PopupPanel
var _filter: LineEdit
var _list: VBoxContainer


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	clip_text = true
	text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	pressed.connect(open)


func add_choice(t: String, desc := "", color := Color(0, 0, 0, 0)) -> void:
	choices.append({"text": t, "desc": desc, "color": color})


func get_item_count() -> int:
	return choices.size()


func get_item_text(i: int) -> String:
	return String(choices[i]["text"]) if i >= 0 and i < choices.size() else ""


func select(i: int) -> void:
	selected = clampi(i, -1, choices.size() - 1)
	text = ("%s  ▼" % get_item_text(selected)) if selected >= 0 else "▼"
	var d := String(choices[selected]["desc"]) if selected >= 0 else ""
	tooltip_text = (get_item_text(selected) + ("\n" + d if d != "" else "")) if selected >= 0 else ""


## Opens the list under the button (the filter box takes the keyboard).
func open() -> void:
	if _popup == null:
		_build()
	_filter.text = ""
	_fill("")
	var r := get_global_rect()
	var w := maxf(LIST_W, r.size.x)
	var vp := get_viewport_rect().size
	var at := Vector2(clampf(r.position.x, 4.0, maxf(4.0, vp.x - w - 4.0)), r.end.y + 2.0)
	var h := minf(LIST_H, vp.y - at.y - 8.0)
	if h < 220.0:                          # no room below: open above
		h = minf(LIST_H, r.position.y - 10.0)
		at.y = r.position.y - h - 2.0
	_popup.popup(Rect2i(Vector2i(at), Vector2i(int(w), int(h))))
	if _filter.visible:
		_filter.grab_focus()


func is_open() -> bool:
	return _popup != null and _popup.visible


## The rows shown now (for tests): their choice indexes.
func shown() -> Array:
	var out := []
	if _list == null:
		return out
	for c in _list.get_children():
		if c.has_meta("index"):
			out.append(int(c.get_meta("index")))
	return out


func set_filter(t: String) -> void:
	if _popup == null:
		_build()
	_filter.text = t
	_fill(t)


func _build() -> void:
	_popup = PopupPanel.new()
	_popup.set_meta("holds_rebuild", true)
	add_child(_popup)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_popup.add_child(v)
	_filter = UITheme.line_edit("TYPE TO FILTER")
	_filter.name = "Filter"
	_filter.visible = choices.size() > FILTER_FROM
	_filter.text_changed.connect(_fill)
	_filter.text_submitted.connect(func(_t):
		var s := shown()
		if s.size() == 1:
			_pick(int(s[0])))
	v.add_child(_filter)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 2)
	sc.add_child(_list)


func _fill(q: String) -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var words := q.strip_edges().to_lower().split(" ", false)
	var n := 0
	for i in choices.size():
		var ch: Dictionary = choices[i]
		var hay := (String(ch["text"]) + " " + String(ch["desc"])).to_lower()
		if not Array(words).all(func(w): return hay.contains(w)):
			continue
		_list.add_child(_row(i, ch))
		n += 1
	if n == 0:
		var l := UITheme.label("NOTHING MATCHES \"%s\"" % q.to_upper(), 14, UITheme.TEXT_DIM)
		_list.add_child(l)


func _row(i: int, ch: Dictionary) -> Button:
	var b := Button.new()
	b.set_meta("index", i)
	b.name = "Choice%d" % i
	b.focus_mode = Control.FOCUS_NONE
	b.toggle_mode = true
	b.set_pressed_no_signal(i == selected)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 8)
	for side in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 4)
	b.add_child(m)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	m.add_child(v)
	var col: Color = ch["color"]
	var t := UITheme.label(String(ch["text"]).to_upper(), 15, col if col.a > 0.0 else UITheme.TEXT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(t)
	var d := String(ch["desc"])
	if d != "":
		var dl := UITheme.label(d, 13, UITheme.TEXT_DIM)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.custom_minimum_size = Vector2(LIST_W - 40.0, 0)
		dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(dl)
	# the row is as tall as its text
	var fit := func():
		if is_instance_valid(b) and is_instance_valid(m):
			b.custom_minimum_size = Vector2(0, m.get_combined_minimum_size().y)
	m.minimum_size_changed.connect(fit)
	fit.call_deferred()
	b.pressed.connect(_pick.bind(i))
	return b


func _pick(i: int) -> void:
	_popup.hide()
	if i == selected:
		return
	select(i)
	item_selected.emit(i)
