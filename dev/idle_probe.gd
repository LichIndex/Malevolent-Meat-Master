extends Node
## v0.8.6: what an idle Smokehouse frame costs, node by node (copied from hub_perf's setup). Opens the Smokehouse on a late-game-like state (a big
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


class Stamp extends Node:
	var t := 0
	func _process(_d: float) -> void:
		t = Time.get_ticks_usec()


var _first: Stamp
var _last: Stamp


## [frame ms, ms from the first node's _process to the last's]
func _measure(n: int) -> Array:
	var t0 := Time.get_ticks_usec()
	var proc := 0.0
	for i in n:
		await get_tree().process_frame
		proc += (_last.t - _first.t) / 1000.0
	return [(Time.get_ticks_usec() - t0) / 1000.0 / n, proc / n]


func _run() -> void:
	_first = Stamp.new()
	_first.process_priority = -100000
	get_tree().root.add_child(_first)
	_last = Stamp.new()
	_last.process_priority = 100000
	get_tree().root.add_child(_last)
	await _frames(10)
	for ti in hub._tabs.get_tab_count():
		hub._tabs.current_tab = ti
		await _frames(5)
		var m: Array = await _measure(120)
		print("%-12s frame %.2f ms, process %.2f ms" % [hub._tabs.get_tab_title(ti), m[0], m[1]])
	hub._tabs.current_tab = 0
	await _frames(5)
	var procs := []
	for n in _all(get_tree().root):
		if (n.is_processing() or n.is_physics_processing()) and not (n is Stamp):
			procs.append(n)
	print("%d nodes process every frame" % procs.size())
	var base: Array = await _measure(120)
	print("baseline: frame %.2f ms, process %.2f ms" % [base[0], base[1]])
	var by_script := {}
	for n in procs:
		var s: Script = n.get_script()
		var k: String = s.resource_path.get_file() if s else n.get_class()
		by_script[k] = by_script.get(k, []) + [n]
	for k in by_script:
		for n in by_script[k]:
			n.set_process(false)
		var m: Array = await _measure(60)
		for n in by_script[k]:
			n.set_process(true)
		print("  without %-28s x%3d: frame %.2f ms, process %.2f ms" % [k, by_script[k].size(), m[0], m[1]])
	get_tree().quit()


func _all(n: Node) -> Array:
	var out := [n]
	for c in n.get_children():
		out.append_array(_all(c))
	return out
