extends Node
## v0.9.79: a tooltip on screen does not make the 8-Ball wait. (The engine shows a tooltip as a pop-up, and any
## visible pop-up counted as you being busy.)
##   godot --headless --path . res://tests/v0979_test.tscn

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	var G := GameState
	G.save_path = "user://v0979_test_save.json"
	G.slot_base = "user://v0979_test_save.json"
	G.autosave = false
	G.new_game()
	G.hire_eightball()
	G.add_goal({"kind": "cash", "amount": 2000000000})
	G.set_eightball(true)
	G.stats["runs"] = maxi(1, int(G.stats.get("runs", 0)))      # (v0.9.98: a truck's first run waits for a build)
	G.set_eightball_opt("delay", 60)
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	check(G.eightball_on() and not hub.eb_waiting() and String(hub._go.text).begins_with("8-BALL:"), "8-Ball on, nothing open: it counts down (%s)" % hub._go.text)

	# the engine's own tooltip: rest the pointer on something that has one
	var target: Control = hub._res_labels["cash"]
	check(target.tooltip_text != "", "(the Sprinkles readout has a tooltip)")
	var at := target.get_global_rect().get_center()
	var shown := false
	for i in 4:
		var ev := InputEventMouseMotion.new()
		ev.position = at + Vector2(i, 0)
		ev.global_position = ev.position
		ev.relative = Vector2(1, 0)
		get_viewport().push_input(ev)
		await get_tree().process_frame
	for i in 20:                                  # (the engine waits half a second before it shows one)
		await get_tree().create_timer(0.1).timeout
		for w in get_viewport().get_embedded_subwindows():
			if w is Popup and w.visible:
				shown = true
		if shown:
			break
	var tips := get_viewport().get_embedded_subwindows().filter(func(w): return w is Popup and w.visible)
	if shown:
		check(tips.size() == 1 and hub._is_tooltip(tips[0]), "the engine's tooltip is up, and is known for one (%s, %s)" % [tips[0].get_class(), (tips[0] as PopupPanel).theme_type_variation if tips[0] is PopupPanel else ""])
		var t0: float = hub._eb_t
		await _frames(30)
		check(not hub.eb_waiting() and hub._eb_t < t0 and not String(hub._go.text).contains("BUSY"), "with a tooltip up the 8-Ball keeps counting (%s)" % hub._go.text)
		for w in tips:
			w.hide()
	else:
		print("NOTE no tooltip came up here (no pointer in this display): the stand-in below covers it")

	# a stand-in built as the engine builds one
	var tip := PopupPanel.new()
	tip.theme_type_variation = &"TooltipPanel"
	hub.add_child(tip)
	tip.popup(Rect2i(40, 40, 120, 30))
	await _frames(3)
	check(tip.visible and get_viewport().get_embedded_subwindows().has(tip), "(a tooltip pop-up is on screen)")
	var t1: float = hub._eb_t
	await _frames(30)
	check(not hub.eb_waiting() and hub._eb_t < t1, "a tooltip pop-up: the 8-Ball keeps counting")
	tip.hide()
	tip.queue_free()
	await _frames(2)

	# what should hold it still does
	var menu := PopupMenu.new()
	menu.add_item("ONE")
	hub.add_child(menu)
	menu.popup(Rect2i(40, 40, 120, 60))
	await _frames(3)
	var t2: float = hub._eb_t
	await _frames(30)
	hub._refresh()
	check(hub.eb_waiting() and is_equal_approx(hub._eb_t, t2) and String(hub._go.text) == "8-BALL WAITS: YOU'RE BUSY", "an open drop-down list still holds it")
	menu.hide()
	menu.queue_free()
	var plain := PopupPanel.new()
	hub.add_child(plain)
	plain.popup(Rect2i(40, 40, 120, 60))
	await _frames(3)
	check(hub.eb_waiting(), "so does any other pop-up")
	plain.hide()
	plain.queue_free()
	var le := LineEdit.new()
	hub.add_child(le)
	le.grab_focus()
	await _frames(2)
	check(hub.eb_waiting(), "and typing")
	le.release_focus()
	le.queue_free()
	await _frames(3)
	check(not hub.eb_waiting(), "and it goes on after")
	hub.queue_free()
	await _frames(2)

	# armor comes out of THE HANDS KEEP
	G.new_game()
	G.hire_eightball()
	G.set_eightball(true)
	check(G.keep_cash == 5000, "(a new truck: THE HANDS KEEP is 5,000)")
	G.cash = 200
	check(G.eightball_armor() == ["Bottlecap Poncho"] and G.cash == 20 and G.armor_id == "armor_poncho", "200 Sprinkles on a new truck: the 8-Ball buys the poncho (it waited for 5,180)")
	check(G.eb_armor_floor() == 420 and G.hands_floor() == 5000, "the Overseer and the crafting are held by THE HANDS KEEP as before")
	G.set_eightball(false)

	# a pig that keeps dying there: the careful runs double
	G.new_game()
	var lo := {"tanks": [{"fuel": "fuel_lard"}], "set_counts": {}, "behavior_ids": ["key_a"], "peak_dps": 1.0}
	var seen := []
	for n in 6:
		G.shog_died(lo, "sewer_delta", 11.0)
		var runs := 0
		while G.shog_cap(lo, "sewer_delta") > 0.0 and runs < 99:
			G.shog_home(lo, "sewer_delta", 9.5)
			runs += 1
		G.shog_home(lo, "sewer_delta", 10.2)           # (an ordinary run home from short of where it died: nothing learned)
		seen.append(runs)
	check(seen == [2, 4, 8, 16, 16, 16], "dying there again and again: 2 careful runs, then 4, 8, 16, 16 (%s)" % str(seen))
	check(is_zero_approx(G.shog_cap(lo, "outskirts")), "that is that place's")
	G.shog_home(lo, "sewer_delta", 11.4)
	G.shog_died(lo, "sewer_delta", 14.0)
	var again := 0
	while G.shog_cap(lo, "sewer_delta") > 0.0 and again < 99:
		G.shog_home(lo, "sewer_delta", 12.0)
		again += 1
	check(again == 2, "an ordinary run home from as deep as it died: the next death is 2 careful runs again")
	G.shog_died(lo, "sewer_delta", 14.0)
	G.autosave = true
	G.save_game()
	G.autosave = false
	G.shog_mem = {}
	G.load_game()
	var left := 0
	while G.shog_cap(lo, "sewer_delta") > 0.0 and left < 99:
		G.shog_home(lo, "sewer_delta", 12.0)
		left += 1
	check(left == 4, "the count is saved with the game (%d)" % left)
	G.shog_mem = {"old|save|": {"c": 0.0, "n": 0, "died": {"outskirts": [20.0, 1]}, "hold": {}, "at": 1}}        # a v0.9.78 save
	G.autosave = true
	G.save_game()
	G.autosave = false
	G.load_game()
	var old_rec: Array = G.shog_mem["b:old|save|"]["died"]["outskirts"]
	check(old_rec.size() == 4 and int(old_rec[1]) == 1 and int(old_rec[2]) == 0 and float(old_rec[3]) == 0.0,
		"a v0.9.78 save's death record loads (v0.9.90: under the build's key, with room for what the kit held)")
	for p in ["user://v0979_test_save.json", "user://v0979_test_save.json.bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.79 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
