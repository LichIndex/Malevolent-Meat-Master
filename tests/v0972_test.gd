extends Node
## v0.9.72: orders count a set's five pieces (the custom order's picker stopped at 4, and so did EQUIP BEST's
## floor), and the Showroom's 36 builds flown again on the game as it stands.
## Run: godot --headless --path . res://tests/v0972_test.tscn

const TEST_SAVE := "user://test_save_v0972.json"
var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.new_game()

	# a custom order can ask for five
	var base: Dictionary = BuildAds.all()[0]
	var id := G.new_custom_ad(String(base["id"]))
	var sid := String(G.custom_ad(id)["set"])
	check(BuildAds.SET_NEEDS == 5 and int(BuildAds.set_wants(G.custom_ad(id))[0][1]) == 5, "a custom order made from an ad wants five pieces of its set, as the ad does")
	G.set_custom_field(id, "set_n", 4)
	check(int(BuildAds.set_wants(G.custom_ad(id))[0][1]) == 4, "it can be set to four")
	G.set_custom_field(id, "set_n", 5)
	check(int(BuildAds.set_wants(G.custom_ad(id))[0][1]) == 5 and BuildAds.set_need(G.custom_ad(id), sid) == 5, "and back to five")
	var five := {}
	for slot in ItemDB.SLOTS.slice(0, 5):
		five[slot] = true
	var six := five.duplicate()
	six[ItemDB.SLOTS[5]] = true
	var ck: Dictionary = BuildAds.check(G.custom_ad(id), {"best": {}, "keys": {}, "sets": {sid: five.duplicate()}, "behs": {}})
	var four := five.duplicate()
	four.erase(ItemDB.SLOTS[0])
	var ck4: Dictionary = BuildAds.check(G.custom_ad(id), {"best": {}, "keys": {}, "sets": {sid: four}, "behs": {}})
	var ck6: Dictionary = BuildAds.check(G.custom_ad(id), {"best": {}, "keys": {}, "sets": {sid: six}, "behs": {}})
	check(int(ck["set"]["have"]) == 5 and int(ck["set"]["need"]) == 5 and int(ck4["set"]["have"]) == 4 and int(ck6["set"]["have"]) == 5 and int(ck["have"]) == int(ck4["have"]) + 1,
		"the order's list counts the fifth piece: four of five is not done, five is")

	# the picker
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	hub.show_tab(hub.TAB_SHOWROOM)
	var sr: ShowroomTab = hub.showroom_tab
	sr.show_ad(id)
	await _frames(3)
	var opt := sr.find_child("CustomSetN", true, false) as SearchPicker
	check(opt != null and opt.get_item_count() == 4 and opt.get_item_text(3).begins_with("5") and opt.selected == 3, "SET PIECES offers 2, 3, 4 and 5, and shows the 5 an order has")
	check(String(opt.choices[3].get("desc", "")) == SetDB.flare_text(sid) and SetDB.flare_text(sid) != "", "the 5 says what the five-piece bonus does")
	opt.select(2)
	opt.item_selected.emit(2)
	await _frames(3)
	check(int(G.custom_ad(id).get("set_n", 0)) == 4, "picking 4 sets four")
	opt = sr.find_child("CustomSetN", true, false) as SearchPicker
	opt.select(3)
	opt.item_selected.emit(3)
	await _frames(3)
	check(int(G.custom_ad(id).get("set_n", 0)) == 5, "picking 5 sets five")
	G.set_custom_field(id, "set2", SetDB.SETS.keys().filter(func(x): return x != sid)[0])
	G.set_custom_field(id, "set2_n", 5)
	var w: Array = BuildAds.set_wants(G.custom_ad(id))
	var room: int = ItemDB.SLOTS.size() - (1 if BuildAds.key_id(G.custom_ad(id)) != "" else 0)
	check(w.size() == 2 and int(w[0][1]) + int(w[1][1]) <= room and int(w[0][1]) >= 2 and int(w[1][1]) >= 2, "two sets still never ask for more pieces than there are slots (%d + %d of %d)" % [int(w[0][1]), int(w[1][1]), room])
	hub.queue_free()
	await _frames(2)

	# EQUIP BEST keeps the five-piece bonus
	check(GameState._set_step(5) == 5 and GameState._set_step(7) == 5 and GameState._set_step(4) == 4 and GameState._set_step(3) == 3 and GameState._set_step(1) == 0,
		"EQUIP BEST counts a set's steps up to five, so it will not trade the fifth piece away for power")

	# the Showroom, flown again
	var ads: Array = BuildAds.all()
	var lo5 := 99.0
	var hi5 := 0.0
	var sum5 := 0.0
	var ok := true
	for ad in ads:
		var l5 := float(ad.get("lab5", 0.0))
		lo5 = minf(lo5, l5)
		hi5 = maxf(hi5, l5)
		sum5 += l5
		if float(ad.get("lab", 0.0)) <= 0.0 or float(ad.get("lab", 0.0)) > l5 or (ad.get("channels", []) as Array).is_empty() or String(ad.get("fire", "")) == "":
			ok = false
	check(ads.size() == 36 and ok, "all 36 ads carry a T4 and a T5 lab figure, their channels and how to fire them")
	check(lo5 >= LO5 and hi5 <= HI5 and absf(sum5 / ads.size() - MEAN5) < 0.06, "the figures are this release's: T5 from %.1f to %.1f, mean %.1f" % [lo5, hi5, sum5 / ads.size()])
	check(FileAccess.file_exists("res://tools/showroom/builds0972.json") and FileAccess.file_exists("res://tools/balance/results/ads0972_fly_runs.csv"), "and the runs behind them are in the repo")

	print("\nv0.9.72 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)

const LO5 := 29.0          # (v0.9.88: flown again under today's rules: even bosses, the places levelled)
const HI5 := 41.5
const MEAN5 := 33.87          # (v0.9.90: Boiler Room Hooch's new kit, 34.4 for 29.3)
