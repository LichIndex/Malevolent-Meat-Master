extends Node
## v0.9.92 (Career Progression Survey E3): the Showroom's FINISHED count and stamp, kept across a New Truck.

const TEST_SAVE := "user://v0992_test_save.json"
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


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	var ad := _fresh()
	check(G.builds_finished() == 0 and G.build_finished_ever(AD).is_empty(), "a new truck has finished nothing")
	G.stats["best_threat"] = 31
	G.stats["runs"] = 140
	G._build_finished(ad, "")
	check(G.builds_finished() == 1 and int(G.build_finished_ever(AD).get("best", 0)) == 31, "a build finished: 1 of %d, with its best threat" % BuildAds.ADS.size())
	G._build_finished(ad, "")
	check(G.builds_finished() == 1, "finished twice is still one")
	G.autosave = true
	G.save_game()
	G.load_game()
	G.autosave = false
	check(G.builds_finished() == 1, "kept in the save")
	# the Showroom
	G.open_tab("showroom")
	var tab = load("res://scripts/ui/showroom_tab.gd").new()
	add_child(tab)
	await get_tree().process_frame
	tab.show_ad(AD)
	await get_tree().process_frame
	var fc = _find(tab, "FinishedCount")
	check(fc != null and String(fc.text).contains("FINISHED 1 OF %d" % BuildAds.ADS.size()), "the Showroom's list says FINISHED 1 OF %d (%s)" % [BuildAds.ADS.size(), String(fc.text) if fc != null else "no label"])
	var row = _find(tab, "ad_" + AD)
	check(row != null and String(row.text).contains("★"), "its row carries the star")
	var stamp = _find(tab, "FinishedStamp")
	check(stamp != null and String(stamp.text).contains("FINISHED") and String(stamp.text).contains("BEST THREAT 31") and String(stamp.text).contains("RUN 140"), "its ad is stamped FINISHED with the best threat and the run (%s)" % (String(stamp.text) if stamp != null else "no stamp"))
	tab.show_ad("grease_thermite")
	await get_tree().process_frame
	check(_find(tab, "FinishedStamp") == null, "another build's ad has no stamp")
	tab.queue_free()
	# across a New Truck
	G.stats["best_threat"] = 31
	for d in WorldDB.DESTINATIONS:
		G.best_threat_at[d] = 0
	G.best_threat_at["outskirts"] = 31
	check(G.can_new_truck() and G.new_truck(), "the truck is sold")
	check((G.stats.get("finished", {}) as Dictionary).is_empty() and G.builds_finished() == 1 and not G.build_finished_ever(AD).is_empty(), "the new truck has finished nothing itself, and the Showroom still counts 1")
	G.hire_eightball()
	G.set_eightball(true)
	G.order_ad(AD)
	G.finished_cards = []
	G._build_finished(ad, "")
	check(G.builds_finished() == 1 and G.finished_cards.size() == 1, "finished again on the new truck: the card comes again, the count stays 1")
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0992_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
