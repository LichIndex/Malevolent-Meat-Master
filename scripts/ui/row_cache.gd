class_name RowCache
extends RefCounted
## v0.8.3: keeps a part list's rows between rebuilds. A hub with a few hundred parts used to make
## every row again on every change (most of a second on the Loadout and Refine tabs); now a row is
## only made again when its part, its marks or its selection changed, and the rest are reused in
## the new order.

var _rows := {}                  # uid -> {"sig": String, "row": ItemRow}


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
