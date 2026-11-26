extends Node
## v0.6.7 checks (no display needed): the build's identity, part locks, the stash filters,
## SCRAP SHOWN (mass scrap) and the loot filter.
##   godot --headless --path . res://tests/v067_test.tscn

const TEST_SAVE := "user://v067_test_save.json"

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
	_locks()
	_scrap_many()
	await _ui()
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _part(lane: String, tier: int, quality := 2) -> Dictionary:
	var it := GameState.make_item(ItemDB.lane_part(lane, tier), quality, [])
	GameState.stash.append(it)
	return it


func _identity() -> void:
	# (v0.6.8 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v067", "MalevolentMeatMaster_v068", "MalevolentMeatMaster_v069", "MalevolentMeatMaster_v0610", "MalevolentMeatMaster_v070", "MalevolentMeatMaster_v071", "MalevolentMeatMaster_v072", "MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


func _locks() -> void:
	var G := GameState
	G.new_game()
	var a := _part("lance", 3)
	var b := _part("fan", 2)
	check(not G.is_locked(a) and G.can_scrap(a), "a new part is unlocked and can be scrapped")
	G.set_locked(int(a["uid"]), true)
	check(G.is_locked(a) and not G.can_scrap(a) and not G.mass_scrap_ok(a), "a locked part can't be scrapped or mass-scrapped")
	check(G.scrap(int(a["uid"])) == 0 and not G.find_item(int(a["uid"])).is_empty(), "scrap() refuses it and it stays in the stash")
	var sp := G.random_set_piece("outskirts", 8.0)
	G.stash.append(sp)
	G.set_locked(int(sp["uid"]), true)
	check(G.scrap(int(sp["uid"])) == 0 and G.shards == 0, "a locked set piece can't be broken down for shards")
	G.equip(int(a["uid"]))
	check(G.is_equipped(int(a["uid"])) and G.is_locked(a), "a locked part can still be worn")
	G.save_game()
	G.load_game()
	var a2 := G.find_item(int(a["uid"]))
	var b2 := G.find_item(int(b["uid"]))
	check(G.is_locked(a2) and not G.is_locked(b2) and not b2.has("locked"), "locks save and load (and unlocked parts carry no key)")
	G.set_locked(int(a2["uid"]), false)
	check(not G.is_locked(a2) and not a2.has("locked"), "unlocking clears it")
	# an old save's stray non-bool "locked" value doesn't lock anything
	var raw := {"uid": 999, "base": ItemDB.lane_part("bloom", 2), "quality": 1, "affixes": [], "locked": [1, 2]}
	check(not G.is_locked(G._sanitize_item(raw)), "a stray old \"locked\" value isn't read as a lock")


func _scrap_many() -> void:
	var G := GameState
	G.new_game()
	var t1 := [_part("lance", 1), _part("fan", 1), _part("booster", 1)]
	var t3 := [_part("lance", 3), _part("bloom", 3)]
	var worn := _part("gusher", 1)
	G.equip(int(worn["uid"]))
	var locked := _part("siphon", 1)
	G.set_locked(int(locked["uid"]), true)
	var saved := _part("fan", 1)
	G.equip(int(saved["uid"]))
	G.save_loadout("keep me")
	G.equip(int(t1[1]["uid"]))                  # swap the nozzle back: the saved one is unequipped but in a loadout
	var key := G.random_keystone(20)
	G.stash.append(key)
	check(not G.mass_scrap_ok(key) and G.can_scrap(key), "mass scrap leaves keystones alone (one-by-one scrapping still works)")
	var before := G.stash.size()
	var uids := []
	var ok_n := 0
	for it in G.stash:
		uids.append(int(it["uid"]))
		if G.mass_scrap_ok(it):
			ok_n += 1
	var mats0 := float(G.mats["scrap"])
	var sum := G.scrap_many(uids)
	var left := []
	for it in G.stash:
		left.append(int(it["uid"]))
	var protected_ok := left.has(int(worn["uid"])) and left.has(int(locked["uid"])) and left.has(int(saved["uid"])) and left.has(int(key["uid"])) and left.has(int(t1[1]["uid"]))
	check(protected_ok, "it never takes worn, locked or loadout parts, or keystones")
	var gone := G.find_item(int(t1[0]["uid"])).is_empty() and G.find_item(int(t1[2]["uid"])).is_empty() and G.find_item(int(t3[0]["uid"])).is_empty() and G.find_item(int(t3[1]["uid"])).is_empty()
	check(gone and int(sum["n"]) == ok_n and int(sum["skipped"]) == before - ok_n and G.stash.size() == before - ok_n, "and scraps the rest (%d scrapped, %d skipped)" % [int(sum["n"]), int(sum["skipped"])])
	check(int(round(float(G.mats["scrap"]) - mats0)) == int(sum["mats"].get("scrap", 0)) and int(sum["mat_total"]) > 0, "its totals match what was added (%s)" % G.gains_text(sum))
	check(G.lane_blueprints.has("bloom") and G.lane_blueprints.has("lance"), "mass scrapping teaches lanes like scrapping one part")
	var n0 := G.stash.size()
	var empty := G.scrap_many([])
	check(int(empty["n"]) == 0 and G.stash.size() == n0 and G.gains_text(empty) == "NOTHING", "an empty list scraps nothing")
	# a set piece breaks down for shards in a mass scrap
	var sp := G.random_set_piece("outskirts", 8.0)
	G.stash.append(sp)
	var sfac := G.set_faction(G.item_set(sp))
	var sh := float(G.favor.get(sfac, 0.0))
	var s2 := G.scrap_many([int(sp["uid"])])
	check(int(s2["shards"]) == G.shard_value(sp) and is_equal_approx(float(G.favor.get(sfac, 0.0)), sh + G.shard_value(sp)), "a set piece in a mass scrap breaks down for its faction's favor (v0.9.26; Shards before)")


func _bank(salvage: Array, extracted := true) -> void:
	GameState.bank_run({"extracted": extracted, "threat": 8, "time": 200.0, "kills": 40, "dest": "outskirts",
		"raw": {}, "mats": {}, "ingredients": {}, "salvage": salvage, "cook_frac": 0.0})


func _labels(n: Node, out: Array) -> void:
	if n is Label:
		out.append((n as Label).text.to_upper())
	elif n is Button:
		out.append((n as Button).text.to_upper())
	for c in n.get_children():
		_labels(c, out)


func _text(n: Node) -> String:
	var t := []
	_labels(n, t)
	return " | ".join(PackedStringArray(t))


func _stash_rows(tab: LoadoutTab) -> Array:
	var out := []
	for c in tab._stash.get_children():
		if c.has_method("marker_ids"):          # v0.6.8: two-line part rows; read them as the old text rows
			var ids: Array = c.marker_ids()
			var t: String = ("• " if ids.has("equipped") else "") + String(c.name_label.text)
			if ids.has("saved"):
				t += " [SAVED]"
			if ids.has("locked"):
				t += " [LOCK]"
			out.append(t)
		elif c is Button:
			out.append((c as Button).text)
	return out


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ui() -> void:
	var G := GameState
	G.new_game()
	var a := _part("lance", 3)
	var b := _part("fan", 1)
	var c := _part("bloom", 1)
	var d := _part("booster", 2)
	G.set_locked(int(c["uid"]), true)
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_LOADOUT)
	var tab: LoadoutTab = hub.loadout_tab
	await _frames()
	var all := _stash_rows(tab)
	check(all.size() == G.stash.size(), "the stash lists every part by default (%d)" % all.size())
	check(" ".join(PackedStringArray(all)).contains("[LOCK]"), "a locked part is marked [LOCK]")
	tab._show.select(1)
	tab._show.item_selected.emit(1)
	await _frames()
	var uneq := _stash_rows(tab)
	var any_worn := false
	for r in uneq:
		if String(r).begins_with("•"):
			any_worn = true
	var n_uneq := 0
	for it in G.stash:
		if not G.is_equipped(int(it["uid"])):
			n_uneq += 1
	check(not any_worn and uneq.size() == n_uneq and n_uneq < all.size(), "UNEQUIPPED hides worn parts (%d of %d shown)" % [uneq.size(), all.size()])
	tab._tier.select(2)
	tab._tier.item_selected.emit(2)
	await _frames()
	var t1 := _stash_rows(tab)
	check(t1.size() == 2 and tab._mass.text == "SCRAP SHOWN (1)", "a tier filter shows the T1 parts; SCRAP SHOWN counts only the unlocked one (%s, %s)" % [str(t1), tab._mass.text])
	tab._tier.select(0)
	tab._tier.item_selected.emit(0)
	tab._filter.select(tab._filter_ids.find("nozzle"))
	tab._filter.item_selected.emit(tab._filter_ids.find("nozzle"))
	await _frames()
	check(tab._lane.item_count == 1 + ItemDB.lanes_for_slot("nozzle").size(), "the lane list follows the slot filter (%d choices)" % tab._lane.item_count)
	var li: int = tab._lane_ids.find("lance")
	tab._lane.select(li)
	tab._lane.item_selected.emit(li)
	await _frames()
	var lance := _stash_rows(tab)
	check(lance.size() == 1 and String(lance[0]).to_upper().contains("LANCE"), "a lane filter shows only that lane (%s)" % str(lance))
	# SCRAP SHOWN: first press arms, second scraps
	tab._show.select(1)
	tab._show.item_selected.emit(1)
	tab._filter.select(0)
	tab._filter.item_selected.emit(0)
	tab._tier.select(2)
	tab._tier.item_selected.emit(2)
	await _frames()
	var n0 := G.stash.size()
	tab._mass.pressed.emit()
	await _frames()
	check(G.stash.size() == n0 and tab._mass.text.begins_with("CONFIRM"), "the first SCRAP SHOWN press only arms it (%s)" % tab._mass.text)
	tab._mass.pressed.emit()
	await _frames(3)
	check(G.stash.size() == n0 - 1 and G.find_item(int(b["uid"])).is_empty() and not G.find_item(int(c["uid"])).is_empty(),
		"the second scraps the shown T1 part and keeps the locked one")
	tab._tier.select(0)
	tab._tier.item_selected.emit(0)
	await _frames()
	tab._mass.pressed.emit()
	tab._show.select(0)
	tab._show.item_selected.emit(0)
	await _frames()
	check(not tab._mass.text.begins_with("CONFIRM"), "changing a filter disarms it")
	# the lock button
	tab._select({"kind": "item", "uid": int(a["uid"])})
	await _frames()
	check(_text(tab._details).contains("LOCK"), "a part's panel has a LOCK button")
	tab._toggle_lock(int(a["uid"]))
	await _frames(3)
	var jt := _text(tab._details)
	check(G.is_locked(G.find_item(int(a["uid"]))) and jt.contains("UNLOCK") and jt.contains("LOCKED: IT CAN'T BE SCRAPPED") and not jt.contains("SCRAP  +"),
		"locking it swaps SCRAP for a note and the button for UNLOCK")
	# (v0.9.89: the LOOT FILTER row and its panel are gone, and FAILS LOOT FILTER with them)
	check(not _text(tab._slots).contains("LOOT FILTER") and tab._show_ids == ["all", "unequipped", "equipped", "locked", "unlocked", "exotic", "keystone"], "the loot filter is off the Loadout tab, and the stash list's show is seven kinds")
	hub.queue_free()
	await _frames()
