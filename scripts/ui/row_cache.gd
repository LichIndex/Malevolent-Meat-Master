class_name RowCache
extends RefCounted
## v0.8.3: keeps a part list's rows between rebuilds. A hub with a few hundred parts used to make
## every row again on every change (most of a second on the Loadout and Refine tabs); now a row is
## only made again when its part, its marks or its selection changed, and the rest are reused in
## the new order.

var _rows := {}                  # uid -> {"sig": String, "row": ItemRow}

## v0.9.95: a long list holds rows only for the parts in view. From VIRTUAL_FROM parts the box, when it sits in a
## ScrollContainer, gets a row for each part in the window (and VIRTUAL_PAD rows each side) and an empty space
## above and below as tall as the rows left out; scrolling fills the window again. (1,000 parts were 18,000 nodes
## in the Loadout tab and 18,000 more in Refine, about 25 rows of them on screen.) Shorter lists are as before.
static var VIRTUAL_FROM := 150      # (a test of every row sets it out of reach)
const VIRTUAL_PAD := 8
var _v_items: Array = []
var _v_pressed := 0
var _v_cb: Callable
var _v_box: Container
var _v_scroll: ScrollContainer
var _v_first := -1
var _v_last := -1
var _filling := false


## Everything a row shows: the part itself, and whether it's worn, on a cat (and out), in a saved
## loadout or selected.
static func sig(it: Dictionary, pressed: bool) -> String:
	var uid := int(it.get("uid", 0))
	var cat := GameState.crew_of(uid)
	var away := false if cat.is_empty() else GameState.crew_away(cat)
	# v0.8.6: the part's hash, not its JSON (a tenth of the time over a few hundred parts)
	return "%d|%s|%s|%s|%s|%s" % [it.hash(), pressed, GameState.is_equipped(uid), int(cat.get("id", 0)), away,
		GameState.in_loadout(uid)]


## Puts rows for `items` (in that order) into `box`, reusing what it can. on_press(uid) runs
## when a row is clicked. Anything in the box that isn't a cached row (a "nothing here" label) goes.
func fill(box: Container, items: Array, pressed_uid: int, on_press: Callable) -> void:
	var sc := box.get_parent() as ScrollContainer
	if sc != null and items.size() >= VIRTUAL_FROM:
		_v_items = items
		_v_pressed = pressed_uid
		_v_cb = on_press
		_v_box = box
		if _v_scroll != sc:
			_v_scroll = sc
			sc.get_v_scroll_bar().value_changed.connect(_on_scroll)
			sc.resized.connect(_on_scroll.bind(0.0))
		_fill_window(true)
		return
	_v_items = []
	_v_first = -1
	_fill_all(box, items, pressed_uid, on_press, 0)


## How many rows the list stands for (the rows in it when it is short, every part when it is windowed).
func count() -> int:
	return _v_items.size() if not _v_items.is_empty() else _rows.size()


func _on_scroll(_v: float) -> void:
	if not _v_items.is_empty() and is_instance_valid(_v_box) and not _filling:
		_fill_window(false)


func _pitch() -> float:
	return ItemRow.ROW_H + float(_v_box.get_theme_constant("separation"))


## The first and last part in view, with the pad.
func window() -> Array:
	var n := _v_items.size()
	var pitch := _pitch()
	var h := _v_scroll.size.y if _v_scroll.size.y > 1.0 else 900.0
	var first := clampi(int(floor(float(_v_scroll.scroll_vertical) / pitch)) - VIRTUAL_PAD, 0, n - 1)
	var last := clampi(int(ceil((float(_v_scroll.scroll_vertical) + h) / pitch)) + VIRTUAL_PAD, first, n - 1)
	return [first, last]


func _spacer(nm: String, h: float) -> Control:
	var c := Control.new()
	c.name = nm
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size = Vector2(0, maxf(0.0, h))
	return c


func _fill_window(force: bool) -> void:
	var w := window()
	if not force and int(w[0]) == _v_first and int(w[1]) == _v_last:
		return
	_filling = true
	_v_first = int(w[0])
	_v_last = int(w[1])
	var n := _v_items.size()
	var pitch := _pitch()
	var sep := pitch - ItemRow.ROW_H
	var keep_scroll := _v_scroll.scroll_vertical
	for nm in ["RowsAbove", "RowsBelow"]:
		var old := _v_box.get_node_or_null(nm)
		if old != null:
			_v_box.remove_child(old)
			old.free()
	var above := _v_first > 0
	_fill_all(_v_box, _v_items.slice(_v_first, _v_last + 1), _v_pressed, _v_cb, 0)
	if above:
		var a := _spacer("RowsAbove", _v_first * pitch - sep)
		_v_box.add_child(a)
		_v_box.move_child(a, 0)
	if _v_last < n - 1:
		_v_box.add_child(_spacer("RowsBelow", (n - 1 - _v_last) * pitch - sep))
	_v_scroll.scroll_vertical = keep_scroll
	_filling = false


func _fill_all(box: Container, items: Array, pressed_uid: int, on_press: Callable, _at: int) -> void:
	var mine := {}
	for uid in _rows:
		var r = _rows[uid]["row"]
		if is_instance_valid(r):
			mine[r] = true
	for c in box.get_children():
		if not mine.has(c):
			box.remove_child(c)
			c.queue_free()
	var keep := {}
	var i := 0
	for it in items:
		var uid := int(it["uid"])
		var s := sig(it, uid == pressed_uid)
		var e = _rows.get(uid)
		var row: ItemRow = null
		if e != null and String(e["sig"]) == s and is_instance_valid(e["row"]):
			row = e["row"]
		else:
			if e != null and is_instance_valid(e["row"]):
				var old: Node = e["row"]
				if old.get_parent():
					old.get_parent().remove_child(old)
				old.queue_free()
			row = ItemRow.make(it, uid == pressed_uid)
			row.pressed.connect(on_press.bind(uid))
			_rows[uid] = {"sig": s, "row": row}
		if row.get_parent() != box:
			box.add_child(row)
		box.move_child(row, i)
		keep[uid] = true
		i += 1
	for uid in _rows.keys():
		if keep.has(uid):
			continue
		var r = _rows[uid]["row"]
		if is_instance_valid(r):
			if r.get_parent():
				r.get_parent().remove_child(r)
			r.queue_free()
		_rows.erase(uid)


## Forget every row (they're freed with their box).
func reset() -> void:
	_rows.clear()
