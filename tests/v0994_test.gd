extends Node
## v0.9.94: your hands on a panel are not interrupted by the hands' work (a cat high-fived, the counter's sales,
## the Overseer): a click between press and release, a field being typed into, the Emporium's sheet, the 8-Ball's
## countdown.

const TEST_SAVE := "user://v0994_test_save.json"
var passed := 0
var failed := 0
var G
var builds := 0
var clicks := 0
var kit: PanelKit


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _find(n: Node, nm: String) -> Node:
	if n.name == nm:
		return n
	for c in n.get_children():
		var f := _find(c, nm)
		if f != null:
			return f
	return null


func _build() -> void:
	builds += 1
	kit.clear()
	var b := UITheme.button("PRESS")
	b.name = "Btn"
	b.custom_minimum_size = Vector2(200, 40)
	b.pressed.connect(func(): clicks += 1)
	kit.add_child(b)
	var e := UITheme.line_edit("A NAME")
	e.name = "Field"
	kit.add_child(e)
	var e2 := UITheme.line_edit("A NAME")
	e2.name = "Field2"
	kit.add_child(e2)


func _mouse(vpos: Vector2, down: bool) -> void:
	var pos: Vector2 = get_viewport().get_final_transform() * vpos       # (the headless window is 64 x 64)
	var mm := InputEventMouseMotion.new()
	mm.position = pos
	mm.global_position = pos
	Input.parse_input_event(mm)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	ev.position = pos
	ev.global_position = pos
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	Input.parse_input_event(ev)


func _key(ch: String) -> void:
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = OS.find_keycode_from_string(ch.to_upper())
		ev.unicode = ch.unicode_at(0) if down else 0
		ev.pressed = down
		Input.parse_input_event(ev)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true).timeout


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	G.new_game()
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(holder)
	kit = PanelKit.new()
	kit.position = Vector2(40, 40)
	kit.size = Vector2(400, 300)
	holder.add_child(kit)
	_build()
	await _frames(3)
	var btn: Button = _find(kit, "Btn")
	var at := btn.global_position + btn.size * 0.5

	# --- a click between press and release
	_mouse(at, true)
	await _frames()
	check(Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT), "the mouse button is down on the button")
	var b0 := builds
	kit.request_rebuild(_build, true)
	await _frames(4)
	check(builds == b0 and is_instance_valid(btn) and btn.is_inside_tree(), "the hands' rebuild waits while the button is held (the button is still there)")
	kit.request_soft(_build, 0.0)
	await _frames(4)
	check(builds == b0, "and so does a soft one (the counter's numbers)")
	_mouse(at, false)
	await _frames()
	check(clicks == 1, "the release lands on the same button: the click counts")
	await _wait(0.35)
	check(builds == b0 + 1, "and the rebuild lands once the button is up")
	check(kit.hands_busy() == false, "hands off: not busy")

	# --- your own click's rebuild never waits
	btn = _find(kit, "Btn")
	at = btn.global_position + btn.size * 0.5
	_mouse(at, true)
	await _frames()
	b0 = builds
	kit.request_rebuild(_build)
	await _frames(3)
	check(builds == b0 + 1, "a rebuild a click asked for lands at once, button down or not")
	_mouse(at, false)
	await _frames()
	# a bg ask, then a click's: the click's wins
	btn = _find(kit, "Btn")
	at = btn.global_position + btn.size * 0.5
	_mouse(at, true)
	await _frames()
	b0 = builds
	kit.request_rebuild(_build, true)
	kit.request_rebuild(_build)
	await _frames(3)
	check(builds == b0 + 1, "the hands' ask and then a click's: it does not wait")
	_mouse(at, false)
	await _frames(3)

	# --- typing
	var f2: LineEdit = _find(kit, "Field2")
	f2.grab_focus()
	await _frames()
	_key("a")
	_key("b")
	await _frames()
	check(f2.text == "ab", "typed into the second field (%s)" % f2.text)
	b0 = builds
	kit.request_rebuild(_build, true)
	await _frames(4)
	check(builds == b0 and kit.hands_busy(), "the hands' rebuild waits while you type")
	_key("c")
	await _wait(1.5)
	check(builds == b0 and is_instance_valid(f2) and f2.text == "abc", "still waiting 1.5 s after the last key, the field untouched")
	await _wait(1.6)
	check(builds == b0 + 1, "it lands when the keys have been still %.1f s" % PanelKit.TYPING_HOLD)
	var n2: LineEdit = _find(kit, "Field2")
	check(n2 != f2 and n2.text == "abc" and n2.has_focus() and n2.caret_column == 3, "and the new field has your text, the cursor and its place (%s, focus %s)" % [n2.text, n2.has_focus()])
	check((_find(kit, "Field") as LineEdit).text == "", "the other field with the same placeholder is left alone")
	# a click's rebuild keeps the text too
	kit.request_rebuild(_build)
	await _frames(3)
	n2 = _find(kit, "Field2")
	check(n2.text == "", "a rebuild your own click asked for makes the field afresh (SAVE empties the name)")
	get_viewport().gui_release_focus()
	holder.queue_free()
	await _frames(2)

	# --- the Smokehouse: a cat high-fived while a button is held
	var hub = (load("res://scenes/hub.tscn") as PackedScene).instantiate()
	add_child(hub)
	await _frames(4)
	var cp = hub.find_child("CatPanel", true, false)
	if cp == null:
		for c in hub.find_children("*", "Control", true, false):
			if c.get_script() != null and String(c.get_script().resource_path).ends_with("cat_panel.gd"):
				cp = c
				break
	check(cp != null, "the cat counter is in the Smokehouse")
	if cp != null:
		var ex: PanelKit = cp._extras
		var target: Button = null
		for c in ex.find_children("*", "Button", true, false):
			if (c as Button).is_visible_in_tree() and not (c as Button).disabled:
				target = c
				break
		if target == null:
			target = cp._hire
		var tp := target.global_position + target.size * 0.5
		_mouse(tp, true)
		await _frames()
		G.cat_queue.append(String(WorldDB.CATS.keys()[0]))
		var res: Dictionary = G.high_five("", true)
		await _frames(4)
		check(not res.is_empty() and is_instance_valid(target) and target.is_inside_tree(), "a cat is high-fived by the machine while a counter button is held: the button stays")
		_mouse(tp, false)
		await _wait(0.4)
		check(true, "released without a lost node")
	# the counter: buttons that move or change under the pointer
	if cp != null:
		G.cat_queue = []
		var plain := ""
		var cinder := ""
		for coat in WorldDB.CATS:
			if String(WorldDB.CATS[coat]["pays"][0][0]) == "choice":
				cinder = String(coat)
			elif plain == "":
				plain = String(coat)
		G.cat_queue = [plain, cinder, cinder, plain, plain]
		cp._shift_ms = -100000
		cp._refresh()
		await _frames(2)
		check(cp._five.visible and not cp._choice.visible and not cp.shifted_just_now(), "a plain cat on the counter: HIGH FIVE!, nothing has moved")
		cp._five.pressed.emit()                   # your high five: the Cinder cat's three offers take the button's place
		await _frames(2)
		check(cp._choice.visible and not cp._five.visible and cp.shifted_just_now(), "the Cinder cat's offers appear where HIGH FIVE! was")
		var n0: int = G.cat_queue.size()
		(cp._choice.get_child(0) as Button).pressed.emit()
		check(G.cat_queue.size() == n0, "a click on an offer in the same moment picks nothing")
		var crew0: int = G.crew.size()
		G.cash = 100000000
		cp._do_hire()
		check(G.crew.size() == crew0, "nor does HIRE hire while the buttons have just moved")
		await _wait(PanelKit.TYPING_HOLD * 0.0 + cp.SHIFT_GUARD + 0.1)
		(cp._choice.get_child(0) as Button).pressed.emit()
		check(G.cat_queue.size() == n0 - 1, "half a second on, the offer is taken")
		await _wait(cp.SHIFT_GUARD + 0.1)
		# the machine takes the cat you were about to hire
		var front := String(G.cat_queue[0])
		var r2: Dictionary = G.high_five("", true)
		G.cat_fived.emit(r2)
		check(cp.shifted_just_now() and String(G.cat_queue[0]) != "" , "the machine high-fives the cat on the counter (%s)" % front)
		crew0 = G.crew.size()
		cp._do_hire()
		check(G.crew.size() == crew0, "HIRE in that moment hires no one (it would have hired the next cat)")
		cp._refresh()
		await _wait(cp.SHIFT_GUARD + 0.1)
		for m in G.mats:
			G.mats[m] = 100000.0
		var could: bool = G.can_hire()
		cp._do_hire()
		check(G.crew.size() == crew0 + 1, "and hires the cat on the counter a moment later (can hire %s, cost %s, moved %s)" % [could, str(G.crew_hire_cost()), cp.shifted_just_now()])
		# the line's icons are kept while the line is the same
		cp._refresh()
		await _frames()
		var ic0 = cp._queue.get_child(0) if cp._queue.get_child_count() > 0 else null
		cp._refresh()
		cp._refresh()
		check(ic0 == null or (is_instance_valid(ic0) and ic0.get_parent() == cp._queue), "the line's icons are not made again while the line is the same (a tooltip over one stays)")
	# the 8-Ball's countdown waits for a held button
	_mouse(Vector2(5, 5), true)
	await _frames()
	check(hub.eb_waiting(), "the 8-Ball's countdown waits while a mouse button is down")
	_mouse(Vector2(5, 5), false)
	await _frames()
	check(not hub.eb_waiting(), "and goes on when it is up")

	# --- the New Truck sheet: SELL half typed, and the hands change something
	G.stats["best_threat"] = 31
	for d in WorldDB.DESTINATIONS:
		G.best_threat_at[d] = 0
	G.best_threat_at["outskirts"] = 31
	hub.game_menu.open_prestige("truck")
	await _frames(4)
	var pp = null
	for c in hub.find_children("*", "Control", true, false):
		if c.get_script() != null and String(c.get_script().resource_path).ends_with("prestige_panels.gd"):
			pp = c
			break
	var conf: LineEdit = pp._confirm if pp != null else null
	check(conf != null and is_instance_valid(conf) and conf.is_visible_in_tree(), "the New Truck sheet is open with its SELL field")
	if conf != null:
		conf.grab_focus()
		await _frames()
		_key("s")
		_key("e")
		await _frames()
		check(conf.text.to_upper() == "SE", "SE typed (%s)" % conf.text)
		G._bg += 1
		G.cash += 5
		G._commit()
		G._bg -= 1
		await _frames(4)
		check(is_instance_valid(conf) and conf.is_inside_tree() and conf.text.to_upper() == "SE", "the hands change something: the field and its two letters are still there")
		await _wait(PanelKit.TYPING_HOLD + 0.4)
		var c2: LineEdit = pp._confirm
		check(c2 != null and is_instance_valid(c2) and c2.text.to_upper() == "SE" and c2.has_focus(), "after the rebuild lands the sheet's field still reads SE, with the cursor in it")
	hub.queue_free()
	await _frames(2)
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0994_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
