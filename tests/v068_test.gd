extends Node
## v0.6.8 checks (no display needed): the build's identity and the two-line part rows: names
## without the quality word, in tier colours (sets teal), the quality and lane on a second
## line, tier pips, markers instead of text tags, and no part name cut off.
##   godot --headless --path . res://tests/v068_test.tscn

const TEST_SAVE := "user://v068_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.new_game()
	_identity()
	_colors()
	await _rows()
	await _fit()
	await _lists()
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	# (v0.6.9 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v068", "MalevolentMeatMaster_v069", "MalevolentMeatMaster_v0610", "MalevolentMeatMaster_v070", "MalevolentMeatMaster_v071", "MalevolentMeatMaster_v072", "MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


func _colors() -> void:
	var G := GameState
	var want := {1: "f4f1e8", 2: "6fe06a", 3: "c58cff", 4: "ffc93a"}
	var ok := true
	for t in want:
		if ItemDB.tier_color(t) != Color(want[t]):
			ok = false
	check(ok, "tier colours: T1 white, T2 green, T3 purple, T4 gold")
	var w := ItemDB.tier_color(1)
	var g := ItemDB.tier_color(2)
	var p := ItemDB.tier_color(3)
	var au := ItemDB.tier_color(4)
	check(w.s < 0.1 and w.v > 0.9 and g.g > g.r and g.g > g.b and p.b > p.g and p.r > p.g and au.r > 0.9 and au.g > 0.7 and au.b < 0.4,
		"(and they really are white, green, purple and gold)")
	var teal := Color(ItemDB.SET_PIECE_COLOR)
	check(teal.g > teal.r and teal.b > teal.r and teal.g >= teal.b and absf(teal.h - 0.46) < 0.08, "set pieces are a greenish teal (hue %.2f)" % teal.h)
	var lance := G.make_item(ItemDB.lane_part("lance", 3), 4, [])
	var sp := G.random_set_piece("outskirts", 18.0)
	check(G.item_color(lance) == ItemDB.tier_color(3) and G.item_color(sp) == teal, "a part's colour is its tier's (a Malevolent T3 is purple, not Malevolent red); a set piece is teal whatever its tier")
	check(G.item_short_name(lance) == String(ItemDB.part_def(lance["base"])["name"]) and not G.item_short_name(lance).begins_with("Malevolent"), "the short name drops the quality word (%s)" % G.item_short_name(lance))
	var pon := Color(ItemDB.PIP_ON)
	check(pon.g > pon.r and pon.g > pon.b, "tier pips are green")
	# every place that used to colour a part by quality now uses item_color
	var ok_src := true
	for path in ["res://scripts/ui/loadout_tab.gd", "res://scripts/ui/workbench_panel.gd", "res://scripts/ui/flamethrower_status.gd", "res://scripts/run/run.gd"]:
		var src := FileAccess.get_file_as_string(path)
		if src.contains("else ItemDB.quality_color(it") or src.contains("else ItemDB.quality_color(x"):
			ok_src = false
	check(ok_src, "no part list, header, banner or status line colours a part by quality any more")


func _rows() -> void:
	var G := GameState
	G.new_game()
	var host := VBoxContainer.new()
	host.size = Vector2(296, 600)
	add_child(host)
	var by_tier := []
	for t in [1, 2, 3, 4]:
		var it := G.make_item(ItemDB.lane_part("fan", t), 2, [])
		G.stash.append(it)
		var r := ItemRow.make(it)
		host.add_child(r)
		by_tier.append(r)
	var starter := G.find_item(int(G.equipped["nozzle"]))
	var r0 := ItemRow.make(starter)
	host.add_child(r0)
	await _frames()
	var pips_ok := r0.pips_filled() == 0
	for i in by_tier.size():
		if by_tier[i].pips_filled() != i + 1 or by_tier[i].pips.get_children().filter(func(c): return c is ColorRect).size() != 4:
			pips_ok = false
	check(pips_ok, "four pips, as many green as the tier (a T0 starter none)")
	var r3: ItemRow = by_tier[2]
	check(r3.name_label.text == G.item_short_name(G.stash[-2]).to_upper() and not r3.name_label.text.contains("TUNED"), "line 1 is the name without the quality (%s)" % r3.name_label.text)
	check(r3.name_label.get_theme_color("font_color") == ItemDB.tier_color(3), "in its tier colour")
	check(r3.quality_label.text == "TUNED" and r3.quality_label.get_theme_color("font_color") == ItemDB.quality_color(2) and r3.sub_label.text.contains("FAN"),
		"line 2 is the quality (in its colour) and the lane (%s%s)" % [r3.quality_label.text, r3.sub_label.text])
	check(r3.name_label.get_theme_font_size("font_size") == 16 and r3.quality_label.get_theme_font_size("font_size") == 14 and r3.custom_minimum_size.y >= 44.0,
		"16 px names, 14 px second line, rows 46 px tall")
	check(r3.quality_label.size.x > 30.0, "the quality word keeps its width (it never trims to nothing)")
	check(r0.sub_label.text.contains("STARTER") and r0.marker_ids() == ["equipped"], "a worn starter part says STARTER and shows the equipped dot")
	# markers
	var it: Dictionary = G.stash[-1]
	it["behavior"] = "toxic"
	it["locked"] = true
	G.equip(int(it["uid"]))
	G.save_loadout("m")
	var rm := ItemRow.make(it)
	host.add_child(rm)
	check(rm.marker_ids() == ["equipped", "behavior", "saved", "locked"], "markers for equipped, a behavior, a saved loadout and a lock (%s)" % str(rm.marker_ids()))
	check(rm.tooltip_text.contains(G.item_name(it)) and rm.tooltip_text.contains("Locked") and rm.tooltip_text.contains("In a saved loadout") and rm.tooltip_text.contains("T4"),
		"the tooltip spells out the full name, tier and markers")
	var rn := ItemRow.make(it, false, {"equipped_mark": false})
	host.add_child(rn)
	check(not rn.marker_ids().has("equipped"), "the slot list leaves the equipped dot off")
	var re := ItemRow.empty("filter")
	host.add_child(re)
	check(re.name_label.text == "EMPTY" and re.sub_label.text == "FILTER SLOT" and re.pips_filled() == 0, "an empty slot gets a row too")
	var sp := G.random_set_piece("outskirts", 18.0)
	var rs := ItemRow.make(sp)
	host.add_child(rs)
	check(rs.name_label.get_theme_color("font_color") == Color(ItemDB.SET_PIECE_COLOR) and rs.sub_label.text.contains(String(SetDB.SETS[G.item_set(sp)]["name"]).to_upper()),
		"a set piece is teal and its second line names the set (%s)" % rs.sub_label.text)
	var key := G.random_keystone(22)
	if not key.is_empty():
		var rk := ItemRow.make(key)
		host.add_child(rk)
		check(rk.sub_label.text.contains("KEYSTONE") and rk.pips_filled() == 4, "a keystone says KEYSTONE and has four pips")
	var clicks := [0]
	rs.pressed.connect(func(): clicks[0] += 1)
	rs.pressed.emit()
	check(clicks[0] == 1 and rs.toggle_mode and rs.name_label.mouse_filter == Control.MOUSE_FILTER_IGNORE, "a row is one button (its labels don't eat the click)")
	host.queue_free()
	await _frames()


## Every part in the game, in the real stash column: no name is cut off, even with the lock
## and behavior markers showing.
func _fit() -> void:
	var G := GameState
	G.new_game()
	var bases := []
	for b in ItemDB.PARTS:
		bases.append(b)
	for b in SetDB.PIECES:
		if not bases.has(b):
			bases.append(b)
	for b in bases:
		var it := G.make_item(b, 4, [], "toxic")
		var p := ItemDB.part_def(b)
		if p.has("set"):
			it["lane"] = G.random_lane(p["slot"])
			it["tier"] = 4
		it["locked"] = true
		G.stash.append(it)
	RowCache.VIRTUAL_FROM = 1000000              # (v0.9.95: every row is wanted here, not the ones in view)
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_LOADOUT)
	await _frames(3)
	var tab: LoadoutTab = hub.loadout_tab
	var rows := 0
	var cut := []
	for box in [tab._stash, tab._slots]:
		for c in box.get_children():
			if c is ItemRow:
				rows += 1
				var l: Label = (c as ItemRow).name_label
				var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
				if w > l.size.x + 0.5:
					cut.append("%s (%d > %d)" % [l.text, int(w), int(l.size.x)])
	check(rows >= bases.size() and cut.is_empty(), "all %d part names fit their rows in the stash and slot list, markers and all %s" % [rows, str(cut)])
	hub.queue_free()
	await _frames()


func _lists() -> void:
	var G := GameState
	G.new_game()
	G.stash.append(G.make_item(ItemDB.lane_part("lance", 3), 3, []))
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_LOADOUT)
	await _frames(2)
	var tab: LoadoutTab = hub.loadout_tab
	var n_items := 0
	for c in tab._stash.get_children():
		if c is ItemRow:
			n_items += 1
	var n_slots := 0
	for c in tab._slots.get_children():
		if c is ItemRow:
			n_slots += 1
	check(n_items == G.stash.size() and n_slots == ItemDB.SLOTS.size(), "the stash and the slot list are built from part rows (%d, %d)" % [n_items, n_slots])
	hub.show_tab(hub.TAB_REFINE)               # v0.7.7: refining has its own tab
	var pt: RefineTab = hub.refine_tab
	pt.clear_filters()
	await _frames(2)
	var refine_rows := 0
	var stack := [pt]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is ItemRow:
			refine_rows += 1
		stack.append_array(n.get_children())
	check(refine_rows == G.stash.size(), "the Workbench's Refine list uses them too (%d)" % refine_rows)
	hub.queue_free()
	await _frames()
