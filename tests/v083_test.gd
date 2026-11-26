extends Node
## v0.8.3 checks: the build's identity; panels that only rebuild while shown (and catch up when
## opened); the till and the kitchen sending number-only signals instead of a full rebuild; a high
## five that only touches the cat counter; part lists that keep their rows; the 8-Ball's own locks
## (marked, saved, let go when obsolete or when their order goes, scrapped with SCRAP WHAT NO ORDER
## WANTS on, never keystones or exotics); UNLOCK for parts locked before; how long the hub takes.
##   godot --headless --path . res://tests/v083_test.tscn

const TEST_SAVE := "user://v083_test_save.json"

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
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	await _panel_kit()
	_signals()
	await _row_cache()
	_locks()
	_old_locks()
	await _hub()
	_cleanup()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.8.2")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v082_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.2 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _rich() -> void:
	var G := GameState
	G.new_game()
	G.stats["best_threat"] = 24
	G.cash = 2000000
	G.shards = 5000
	for m in G.mats:
		G.mats[m] = 1000.0
	for a in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(a):
			G.lane_blueprints.append(a)


# ----------------------------------------------------------------------- panels rebuild while shown
func _panel_kit() -> void:
	var tabs := TabContainer.new()
	add_child(tabs)
	var a := Control.new()
	a.name = "A"
	tabs.add_child(a)
	var b := Control.new()
	b.name = "B"
	tabs.add_child(b)
	var shown_kit := PanelKit.new()
	var box := MarginContainer.new()
	b.add_child(box)
	box.add_child(shown_kit)
	var helper := PanelKit.new()                 # a tab's hidden helper kit, watching its tab
	helper.visible = false
	b.add_child(helper)
	helper.watch = b
	await _frames(2)
	var n := [0, 0]
	var cb0 := func(): n[0] += 1
	var cb1 := func(): n[1] += 1
	shown_kit.request_rebuild(cb0)
	helper.request_rebuild(cb1)
	shown_kit.request_rebuild(cb0)
	await _frames(2)
	check(n == [0, 0], "a panel on a hidden tab doesn't rebuild (nor its tab's hidden helper)")
	tabs.current_tab = 1
	await _frames(2)
	check(n == [1, 1], "opening the tab rebuilds each once, with what it missed")
	shown_kit.request_rebuild(cb0)
	shown_kit.request_rebuild(cb0)
	await _frames(2)
	check(n[0] == 2, "on screen it rebuilds as before (one rebuild for several changes in a frame)")
	shown_kit.request_soft(cb0, 30.0)
	await _frames(2)
	check(n[0] == 2, "a number-only change waits out the gap after a rebuild")
	tabs.current_tab = 0
	shown_kit.request_soft(cb0, 0.0)
	await _frames(2)
	check(n[0] == 2, "and waits while hidden too")
	tabs.current_tab = 1
	await _frames(2)
	check(n[0] == 3, "then lands when shown")
	tabs.queue_free()
	await _frames(1)


# ----------------------------------------------------------------------- signals
func _signals() -> void:
	var G := GameState
	_rich()
	var got := {"changed": 0, "kitchen": 0, "wallet": 0}
	var c1 := func(): got["changed"] += 1
	var c2 := func(): got["kitchen"] += 1
	var c3 := func(): got["wallet"] += 1
	G.changed.connect(c1)
	G.kitchen_changed.connect(c2)
	G.wallet_changed.connect(c3)
	G.cat_queue = ["long", "short"]
	G.high_five()
	check(got["changed"] == 0 and got["kitchen"] == 1 and got["wallet"] == 1, "a high five sends the kitchen and wallet signals, not a full rebuild")
	# the once-a-second tick: the counter sells, the kitchen cooks; neither rebuilds every tab
	got = {"changed": 0, "kitchen": 0, "wallet": 0}
	G.cooked_meat = [{"cut": "ribs", "qty": 500, "value": 7.0, "fresh": 1.0, "taste": [1.0, 1.0, 1.0], "value_mult": 1.0, "recipe": "basic_rub"}]
	G.last_tick = G.now() - 30.0
	G.advance_time()
	check(got["changed"] == 0, "the once-a-second tick doesn't rebuild every tab")
	G.changed.disconnect(c1)
	G.kitchen_changed.disconnect(c2)
	G.wallet_changed.disconnect(c3)


# ----------------------------------------------------------------------- rows kept
func _row_cache() -> void:
	var G := GameState
	_rich()
	var items := []
	for lane in ["gusher", "fan", "rack", "booster"]:
		var it := G.make_item(ItemDB.lane_part(lane, 3), 2, [], "")
		G.stash.append(it)
		items.append(it)
	var box := VBoxContainer.new()
	add_child(box)
	var rc := RowCache.new()
	var clicked := []
	rc.fill(box, items, 0, func(uid: int): clicked.append(uid))
	var first := box.get_children()
	check(first.size() == 4, "a row for every part")
	var odd := Label.new()
	box.add_child(odd)
	items.reverse()
	rc.fill(box, items, 0, func(uid: int): clicked.append(uid))
	var second := box.get_children()
	check(second.size() == 4 and second[0] == first[3] and second[3] == first[0], "a second fill reuses the rows in the new order (and drops the stray label)")
	items[0]["quality"] = 4
	rc.fill(box, items, int(items[1]["uid"]), func(uid: int): clicked.append(uid))
	var third := box.get_children()
	check(third[0] != second[0] and third[1] != second[1] and third[2] == second[2], "only a changed part (or the selection) gets a new row")
	(third[2] as ItemRow).pressed.emit()
	check(clicked == [int(items[2]["uid"])], "a reused row still answers clicks")
	rc.fill(box, items.slice(0, 2), 0, func(uid: int): clicked.append(uid))
	await _frames(1)
	check(box.get_child_count() == 2, "parts that left the list lose their rows")
	box.queue_free()


# ----------------------------------------------------------------------- the 8-Ball's locks
func _locks() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.order_ad("grease_bomber")
	var gb := BuildAds.get_ad("grease_bomber")
	var lane := String(gb["lanes"]["nozzle"])
	var best := G.make_item(ItemDB.lane_part(lane, 4), 4, [], "")
	var worse := G.make_item(ItemDB.lane_part(lane, 3), 2, [], "")
	var mine := G.make_item(ItemDB.lane_part(lane, 2), 1, [], "")
	G.stash.append_array([best, worse, mine])
	G._eb_lock(best)
	G._eb_lock(worse)
	mine["locked"] = true                                  # your own lock
	check(G.any_order_wants(best) and not G.order_obsolete(best), "the best part for a job is wanted")
	check(G.order_obsolete(worse) and not G.any_order_wants(worse), "a worse copy of a covered job is obsolete")
	var newer := G.make_item(ItemDB.lane_part(lane, 4), 3, [], "")
	check(not G.any_order_wants(newer), "new loot worse than what's there isn't wanted")
	var better := G.make_item(ItemDB.lane_part(lane, 4), 4, [], "")
	better["temper"] = 2
	check(G.any_order_wants(better), "new loot better than what's there is")
	G.stash.erase(newer)
	G.stash.erase(better)
	var freed := G.release_order_locks()
	check(freed == [int(worse["uid"])] and not G.is_locked(worse) and G.is_locked(best) and G.is_locked(mine), "the 8-Ball lets go of its obsolete part, keeps its best and never touches your locks")
	# a worn part is never obsolete
	G._eb_lock(worse)
	G.equipped["nozzle"] = int(worse["uid"])
	check(not G.order_obsolete(worse) and G.release_order_locks().is_empty(), "a part you wear is never let go")
	G.equipped["nozzle"] = 0
	# your lock or unlock takes the part over
	G.set_locked(int(best["uid"]), true)
	check(not best.has("eb_lock"), "locking it yourself makes it yours")
	G._eb_lock(best)
	# saved and loaded
	G.save_game()
	G.load_game()
	var b2 := G.find_item(int(best["uid"]))
	check(bool(b2.get("eb_lock", false)) and G.is_locked(b2), "the 8-Ball's mark survives a save")
	# when the order goes, its parts go back (and scrapped with SCRAP WHAT NO ORDER WANTS on)
	var exo := G.make_item("exo_rad_shroud_1", 4, [], "")       # v0.9.24: an exotic no ad wants (the Fry Cook's is the lard igniter now)
	G.stash.append(exo)
	G._eb_lock(exo)
	var other := ""
	for id in BuildAds.ids():
		var ad := BuildAds.get_ad(id)
		if String(ad["lanes"]["nozzle"]) != lane and String(ad["set"]) != String(gb["set"]):
			other = id
			break
	G.order_ad(other)                                      # a second order that wants none of these
	var n := G.stash.size()
	G.cancel_order()
	check(G.find_item(int(b2["uid"])).is_empty() or not G.is_locked(G.find_item(int(b2["uid"]))), "cancelling an order lets go of its parts")
	check(not G.find_item(int(b2["uid"])).is_empty() and G.stash.size() == n, "and nothing is scrapped for you (v0.9.89: SCRAP WHAT NO ORDER WANTS went with the loot filter)")
	check(not G.find_item(int(exo["uid"])).is_empty() and not G.is_locked(G.find_item(int(exo["uid"]))), "exotics are let go but never scrapped")


func _old_locks() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.order_ad("grease_bomber")
	var gb := BuildAds.get_ad("grease_bomber")
	var used := G.make_item(ItemDB.lane_part(String(gb["lanes"]["nozzle"]), 4), 4, [], "")
	var spare := G.make_item(ItemDB.lane_part("lance" if String(gb["lanes"]["nozzle"]) != "lance" else "fan", 2), 1, [], "")
	var key := G.make_item(String(ItemDB.KEYSTONES[ItemDB.KEYSTONES.keys()[0]]["part"]), 2, [], "")
	for it in [used, spare, key]:
		it["locked"] = true                                # locked before v0.8.3: nobody knows who
		G.stash.append(it)
	var l := G.old_order_locks()
	check(l.has(spare) and not l.has(used) and not l.has(key), "UNLOCK lists locked parts no order uses (not ones an order uses, not keystones)")
	check(G.unlock_old_order_locks() == 1 and not G.is_locked(spare) and G.is_locked(used), "and unlocks them")


# ----------------------------------------------------------------------- the hub
func _hub() -> void:
	var G := GameState
	_rich()
	for i in 200:
		G.stash.append(G.random_salvage(18.0))
	G.hire_eightball()
	G.order_ad("grease_bomber")
	var old := G.make_item(ItemDB.lane_part("lance", 1), 1, [], "")
	old["locked"] = true
	G.stash.append(old)
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.show_tab(hub.TAB_PRODUCTION)
	await _frames(3)
	var lk: PanelKit = hub.loadout_tab._kit
	G.changed.emit()
	await _frames(2)
	check(lk._dirty, "with another tab open the Loadout tab only notes a change")
	var t := Time.get_ticks_usec()
	G.cat_queue.append("long")
	G.high_five()
	await _frames(2)
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	print("  a high five took %.1f ms (two frames)" % ms)
	check(ms < 400.0, "a high five with 200+ parts in the stash takes well under half a second (was seconds)")
	hub.show_tab(hub.TAB_LOADOUT)
	await _frames(3)
	check(not lk._dirty and hub.loadout_tab._rows.count() > 100 and hub.loadout_tab._stash.get_child_count() > 10, "opening the Loadout tab catches up")
	t = Time.get_ticks_usec()
	G.changed.emit()
	await _frames(2)
	print("  a full change on the Loadout tab took %.1f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	hub.show_tab(hub.TAB_AUTOMATION)              # v0.8.4: the AUTOMATION tab's WORKSHOP
	hub.auto_tab.show_section("workshop")
	await _frames(3)
	var ub := hub.auto_tab.find_child("UnlockOldLocks", true, false) as Button
	check(ub != null and ub.text.begins_with("UNLOCK 1"), "the AUTOMATION tab offers UNLOCK for old locks")
	if ub:
		ub.pressed.emit()
		check(G.is_locked(old) and ub.text.begins_with("CONFIRM"), "the first press asks")
		ub.pressed.emit()
		check(not G.is_locked(old), "the second unlocks")
	hub.queue_free()
	await _frames(2)
