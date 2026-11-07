extends Node
## v0.8.3: where the hub's frame time goes. Opens the Smokehouse on a late-game-like state (a big
## stash, a full crew, four orders, two of them for a cat) and times every tab's rebuild, the hub's
## refresh, and whole frames after GameState.changed (what every high five, Overseer buy and crew
## return sends).
##   godot --headless --path . res://dev/hub_perf.tscn -- [stash=230] [orders=4] [fives=20]

var hub: Control
var stash_n := 230
var orders_n := 4
var fives := 20


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stash="):
			stash_n = int(a.substr(6))
		elif a.begins_with("orders="):
			orders_n = int(a.substr(7))
		elif a.begins_with("fives="):
			fives = int(a.substr(6))
	GameState.save_path = "user://perf_save.json"
	GameState.new_game()
	var g := GameState
	g.cash = 5000000
	g.mats = {"scrap": 60000.0, "bits": 60000.0, "chem": 30000.0}
	for k in g.upgrades:
		g.upgrades[k] = 8
	g.shards = 14000
	g.mutagen = 1200
	g.stats["best_threat"] = 22
	g.still_blueprints = FuelDB.ORDER.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in stash_n:
		if i % 3 == 0:
			g.stash.append(g.random_set_piece(["outskirts", "rust_flats", "glow_crater", "sewer_delta"][i % 4], 18.0))
		else:
			g.stash.append(g.random_salvage(18.0))
	for i in 3:
		g.cat_queue.append("long")
	g.cat_queue.append_array(["short", "hairless", "mutant", "glow", "calico", "tuxedo"])
	for i in 3:
		g.cash += 100000
		g.hire_cat()
	var ads := BuildAds.ids()
	g.hire_eightball()
	for i in orders_n:
		var for_id := 0 if i % 2 == 0 else g._first_cat_id()
		g.order_ad(String(ads[i % ads.size()]), for_id)
	print("state: stash %d, crew %d, orders %d, cats waiting %d" % [g.stash.size(), g.crew.size(), g.orders().size(), g.cat_queue.size()])
	hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _time(label: String, cb: Callable) -> float:
	var t := Time.get_ticks_usec()
	cb.call()
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	print("  %-34s %8.1f ms" % [label, ms])
	return ms


func _run() -> void:
	await _frames(5)
	print("one rebuild of each part of the hub:")
	var tabs := {"map (8-Ball, orders, crew)": hub.map_tab, "production (kitchen, buildings)": hub.production_tab,
		"loadout": hub.loadout_tab, "craft": hub.craft_tab, "refine": hub.refine_tab, "showroom": hub.showroom_tab,
		"cat panel": hub.cat_panel, "automation (goal lists, hands)": hub.auto_tab}
	for k in tabs:
		var t: Object = tabs[k]
		_time(k, Callable(t, "_rebuild"))
	_time("crew tab", Callable(hub.crew_tab, "_on_changed"))
	# v0.8.4: what the hub asks of the 8-Ball every second, and its goal tick
	GameState.add_goal({"kind": "rep", "fac": "", "level": 3})
	GameState.add_goal({"kind": "contract", "fac": "", "count": 0})
	GameState.add_goal({"kind": "exo", "exo": "exo_lard_nozzle_2", "count": 1})
	_time("8-Ball dest + reason (the FIGHT button, each second when on)", func():
		GameState.eightball_dest()
		GameState.eightball_reason())
	_time("goals tick (every 5 s while it works)", GameState.goals_tick)
	_time("automation tab with 3 more goals", Callable(hub.auto_tab, "_rebuild"))
	print("inside the loadout and refine rebuilds:")
	for f in ["_build_rig", "_refresh_slots", "_refresh_stash", "_refresh_details", "_refresh_stats"]:
		if hub.loadout_tab.has_method(f):
			_time("loadout " + f, Callable(hub.loadout_tab, f))
	for f in hub.refine_tab.get_method_list():
		var n: String = f["name"]
		if n.begins_with("_refresh") or n.begins_with("_build") or n == "_list":
			if f["args"].is_empty():
				_time("refine " + n, Callable(hub.refine_tab, n))
	var lt = hub.loadout_tab
	var arr: Array = GameState.stash.duplicate()
	_time("loadout sort", func(): arr.sort_custom(lt._sort_items))
	_time("loadout filter+mass checks", func():
		for it in arr:
			lt._item_matches_filter(it)
			GameState.mass_scrap_ok(it))
	var rows := []
	_time("rows make (detached)", func():
		for it in arr:
			rows.append(ItemRow.make(it, false)))
	_time("rows add to the loadout list", func():
		for r in rows:
			lt._stash.add_child(r))
	_time("rows clear", func():
		for r in rows:
			lt._stash.remove_child(r)
			r.queue_free())
	var items: Array = GameState.stash
	_time("ItemRow.make x%d" % items.size(), func():
		for it in items:
			var r := ItemRow.make(it, false)
			r.free())
	_time("item_power x%d" % items.size(), func():
		for it in items:
			GameState.item_power(it) if GameState.has_method("item_power") else null)
	_time("hub top bar", Callable(hub, "_refresh"))
	await _frames(3)
	print("the order code those rebuilds call:")
	for o in GameState.orders():
		_time("order_missing %s for %d" % [o["ad"], int(o.get("for", 0))], func(): GameState.order_missing(o))
	_time("unwanted_parts", func(): GameState.unwanted_parts())
	_time("old_order_locks", func(): GameState.old_order_locks())
	for o in GameState.orders():
		_time("order_next_step %s" % o["ad"], func(): GameState.order_next_step(o))
	_time("map _dest_panel", func():
		hub.map_tab._panel.clear()
		hub.map_tab._dest_panel(hub.map_tab._sel))
	_time("BuildAds.check x15", func():
		for id in BuildAds.ids():
			BuildAds.check(BuildAds.get_ad(id)))
	print("whole frames after a high five (%d in a row):" % fives)
	var worst := 0.0
	var total := 0.0
	for i in fives:
		GameState.cat_queue.append("short")
		var t := Time.get_ticks_usec()
		GameState.high_five()
		await get_tree().process_frame
		await get_tree().process_frame
		var ms := (Time.get_ticks_usec() - t) / 1000.0
		worst = maxf(worst, ms)
		total += ms
	print("  average %.1f ms, worst %.1f ms (two frames each)" % [total / fives, worst])
	print("4 s on each tab: the till and kitchen tick every second, an Overseer buy (a real change) every 2 s:")
	for ti in hub._tabs.get_tab_count():
		hub._tabs.current_tab = ti
		await _frames(3)
		var worst2 := 0.0
		var n := 0
		var start := Time.get_ticks_usec()
		var last := start
		var next_tick := 1.0
		while (Time.get_ticks_usec() - start) / 1000000.0 < 4.0:
			var el := (Time.get_ticks_usec() - start) / 1000000.0
			if el >= next_tick:
				GameState.wallet_changed.emit()
				GameState.kitchen_changed.emit()
				if int(next_tick) % 2 == 0:
					GameState.changed.emit()
				next_tick += 1.0
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			worst2 = maxf(worst2, (now - last) / 1000.0)
			last = now
			n += 1
		print("  %-12s %5d frames, worst %6.1f ms" % [hub._tabs.get_tab_title(ti), n, worst2])
	print("who answers GameState.changed while the CRAFT tab is open (each handler, then its deferred rebuild):")
	hub._tabs.current_tab = 1
	await _frames(3)
	for c in GameState.get_signal_connection_list("changed"):
		var cb: Callable = c["callable"]
		var t := Time.get_ticks_usec()
		cb.call()
		await get_tree().process_frame
		print("  %-60s %6.1f ms" % [str(cb.get_object()).left(40) + " " + str(cb.get_method()), (Time.get_ticks_usec() - t) / 1000.0])
	print("idle frames (nothing happening):")
	var t0 := Time.get_ticks_usec()
	await _frames(60)
	print("  %.2f ms a frame" % ((Time.get_ticks_usec() - t0) / 60000.0))
	get_tree().quit()
