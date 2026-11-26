extends Node
## v0.9.98: the High-Five Machine works the first eight hours of time away; a truck's first run waits for a build.

const TEST_SAVE := "user://v0998_test_save.json"
const AD := "oven_mitts_lard"
var passed := 0
var failed := 0
var G
var _told := []


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _lanes_known() -> void:
	for l in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(l):
			G.lane_blueprints.append(l)


func _rich() -> void:
	G.cash = 500000000
	for m in G.mats:
		G.mats[m] = 500000000.0
	G.stats["best_threat"] = 40
	_lanes_known()
	G.grant_named(100000)
	for fc in WorldDB.FACTIONS:
		G.rep[fc] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1])
		G.favor[fc] = 100000.0
	for x in ExoticDB.MATERIALS:
		G.exo_mats[x] = 1000


## A fresh truck with the 8-Ball on and the build ordered (it is MY BUILD).
func _fresh(ad_id := AD) -> Dictionary:
	G.new_game()
	G.hire_eightball()
	G.set_eightball(true)
	G.order_ad(ad_id)
	return BuildAds.get_ad(ad_id)


## A set piece, with its blueprint bought first.
func _piece(pid: String) -> Dictionary:
	if not G.set_blueprints.has(pid):
		G.buy_set_blueprint(pid)
	return G.craft_set_piece(pid)


func _worn(slot: String) -> Dictionary:
	return G.find_item(int(G.equipped.get(slot, 0)))


func _find(n: Node, nm: String) -> Node:
	if n.name == nm:
		return n
	for c in n.get_children():
		var f := _find(c, nm)
		if f != null:
			return f
	return null


func _away(hours: float) -> Array:
	G.new_game()
	G.cash = 0
	G.upgrades["five_machine"] = 3
	G.five_on = true
	G.upgrades["cat_queue"] = 6
	G.rng.seed = 7
	var c0: int = int(G.stats["cats"])
	G.last_tick = G.now() - hours * 3600.0
	var got := [""]
	var on_note := func(t, _c): if String(t).contains("while you were away"): got[0] = String(t)
	G.notify.connect(on_note)
	G.advance_time()
	G.notify.disconnect(on_note)
	return [int(G.stats["cats"]) - c0, got[0]]


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	check(Balance.AWAY_FIVE_HOURS == 8.0, "the High-Five Machine works eight hours of time away")
	var a4 := _away(4.0)
	var a8 := _away(8.0)
	var a40 := _away(40.0)
	check(int(a4[0]) > 100 and int(a8[0]) > int(a4[0]) * 1.6, "four hours away: %d high fives; eight: %d" % [a4[0], a8[0]])
	check(absf(float(a40[0]) - float(a8[0])) <= float(a8[0]) * 0.08 + 8.0, "forty hours away pay what eight do (%d against %d)" % [a40[0], a8[0]])
	check(String(a40[1]).contains("first 8 hours") and not String(a4[1]).contains("first 8 hours"), "the line says so when the cap was reached, and not when it was not")
	check(not G.cat_queue.is_empty(), "the cats that came after are waiting in line (%d)" % G.cat_queue.size())
	# the game's own second is not time away
	G.five_acc = 0.0
	G.cat_queue = [String(WorldDB.CATS.keys()[0])]
	var c1: int = int(G.stats["cats"])
	G.five_acc = 1.0
	G.last_tick = G.now() - 1.0
	G.advance_time()
	check(int(G.stats["cats"]) == c1 + 1, "while you play the machine high-fives as before")

	# --- a truck's first run waits for a build
	G.new_game()
	check(not G.eightball_waits_for_build(), "no 8-Ball: nothing waits")
	G.hire_eightball()
	G.set_eightball(true)
	check(G.eightball_waits_for_build(), "the 8-Ball on, no run flown, no build of yours: it waits")
	var hub = (load("res://scenes/hub.tscn") as PackedScene).instantiate()
	add_child(hub)
	for i in 4:
		await get_tree().process_frame
	hub._eb_t = 0.05
	for i in 20:
		await get_tree().process_frame
	check(hub._eb_t > 1.0 and not G.in_run and is_instance_valid(hub) and hub.is_inside_tree(), "its countdown does not run down (%.1f s left)" % hub._eb_t)
	hub._refresh()
	check(String(hub._go.text).contains("WAITS FOR A BUILD"), "the button says it waits for a build (%s)" % hub._go.text)
	hub.queue_free()
	await get_tree().process_frame
	G.order_ad(AD)
	check(not G.my_build().is_empty() and not G.eightball_waits_for_build(), "a build chosen: it waits no more")
	G.new_game()
	G.hire_eightball()
	G.set_eightball(true)
	G.stats["runs"] = 1
	check(not G.eightball_waits_for_build(), "after a run on this truck it does not wait, build or not")
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0998_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
