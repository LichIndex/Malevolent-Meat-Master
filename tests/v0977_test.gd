extends Node
## v0.9.77 (from the v0.9.76 logs): the 8-Ball buys armor first. After a new truck it flew 46 runs in Bare Bristles
## and died in 15 of them, with the price of a Bottlecap Poncho on hand from about run 10.
##   godot --headless --path . res://tests/v0977_test.tscn

const TEST_SAVE := "user://v0977_test_save.json"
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
	G.slot_base = TEST_SAVE
	G.autosave = false
	G.new_game()
	G.keep_cash = 0
	check(G.armor_id == "armor_none" and G.eb_armor_next() == "armor_poncho", "a new truck: Bare Bristles, and the next armor up is the Bottlecap Poncho")
	G.cash = 5000
	check(G.eb_armor_floor() == 0 and G.hands_floor() == 0, "the 8-Ball off: nothing is held for armor")
	G.hire_eightball()
	G.set_eightball(true)
	check(G.eightball_on() and G.eb_armor_floor() == 180 and G.hands_floor() == 180, "the 8-Ball on: the poncho's 180 is held")
	G.cash = 179
	check(G.eightball_armor().is_empty() and G.armor_id == "armor_none" and G.cash == 179, "179 Sprinkles: it waits")
	check(not G.overseer_affords({"cash": 10}), "and the Overseer leaves that alone")
	G.cash = 180
	var got: Array = G.eightball_armor()
	check(got == ["Bottlecap Poncho"] and G.armor_id == "armor_poncho" and G.cash == 0 and G.owned_armors.has("armor_poncho"), "180: bought and worn (%s)" % str(got))
	check(G.eb_armor_next() == "armor_hubcap" and G.eb_armor_floor() == 420, "then the Hubcap Vest's 420 is held")
	G.keep_cash = 5000                        # v0.9.79: THE HANDS KEEP (5,000 on a new truck) does not hold armor back
	G.cash = 419
	check(G.eb_armor_floor() == 420 and G.eightball_armor().is_empty(), "THE HANDS KEEP 5,000, 419 on hand: it waits for the price, no more")
	G.cash = 420
	check(G.eightball_armor() == ["Hubcap Vest"] and G.cash == 0 and G.armor_id == "armor_hubcap", "at 420 it buys, out of what the hands keep")
	G.keep_cash = 0
	G.cash = 5000
	got = G.eightball_armor()
	check(got == ["Tire-Rubber Plate", "Fridge-Door Cuirass"] and G.armor_id == "armor_fridge" and G.cash == 5000 - 950 - 2200, "with plenty it buys every step left at once (%s)" % str(got))
	check(G.eb_armor_next() == "" and G.eb_armor_floor() == 0 and G.hands_floor() == 0, "the best owned: nothing more is held")
	check(G.eightball_armor().is_empty() and G.cash == 5000 - 950 - 2200, "and nothing more is bought")
	G.armor_id = "armor_poncho"
	G.eightball_armor()
	check(G.armor_id == "armor_fridge", "it puts on the best armor you own")
	check(int(G.eightball.get("armor", 0)) == 4, "it counts what it bought")
	# skipping a step you bought yourself
	G.new_game()
	G.keep_cash = 0
	G.owned_armors.append("armor_tire")
	check(G.eb_armor_next() == "armor_fridge", "you own the Tire-Rubber Plate: the next up is the Fridge-Door Cuirass, not a poncho")
	# a run start goes through it, before anything else is bought
	G.new_game()
	G.keep_cash = 0
	G.hire_eightball()
	G.set_eightball(true)
	G.cash = 200
	var dest := String(G.eightball_start())
	check(dest != "" and G.armor_id == "armor_poncho" and G.cash <= 20, "the 8-Ball's run start buys it (%s, %d Sprinkles left)" % [G.armor_id, G.cash])
	G._goal_after_run({"dest": dest, "extracted": true, "threat": 3, "time": 60.0})
	G.set_eightball(false)
	# staying out for an order's deep parts is for a build that can get there
	G.new_game()
	G._eb_run = true
	G._eb_deep = 21.0
	G._eb_adj = 0
	G._eb_truck_set = -2.0
	G.remote_truck = -1.0
	var lo: Dictionary = G.compute_loadout()
	check(is_equal_approx(G.run_truck_at("outskirts"), 21.0 + G.ORDER_DEEP_STAY), "an order out for parts that drop past 21: the truck waits for threat 25")
	G.shog_held(lo, "outskirts", 10.4, true, false, 300.0)
	check(G.run_truck_at("outskirts") < 21.0, "not with a build last forced home at 10 (%.1f)" % G.run_truck_at("outskirts"))
	G.shog_held(lo, "outskirts", 40.0, false)
	check(is_equal_approx(G.run_truck_at("outskirts"), 25.0), "a build that lasts to 40: it waits again")
	G.shog_died(lo, "outskirts", 11.3)
	check(G.run_truck_at("outskirts") <= 11.3, "nor after a death there: the careful runs come first (%.1f)" % G.run_truck_at("outskirts"))
	G._eb_run = false
	G._eb_deep = 0.0
	# a build it has not flown starts no deeper than the last one lasted
	G.new_game()
	lo = G.compute_loadout()
	var sheet := int(floor(G.hold_for_power(G.kit_power(lo), "outskirts", true)))
	var other := {"tanks": [{"fuel": "fuel_lard"}], "set_counts": {}, "behavior_ids": ["key_other"], "peak_dps": 1.0}
	G.shog_held(other, "outskirts", float(sheet) + 20.0, true, false, 300.0)
	# (v0.9.86: a build with no mark starts six under the estimate, as a marked one starts six under its mark)
	var under := maxi(0, int(floor(G.hold_for_power(G.kit_power(lo), "outskirts", true) - 6.0)))
	check(G.eb_hold_start(lo, "outskirts") == under, "a new build, the last one lasted far past the estimate: six under the estimate (%d)" % under)
	G.shog_held(other, "outskirts", float(sheet) + 2.5, true, false, 300.0)
	check(G.eb_hold_start(lo, "outskirts") == mini(under, maxi(0, sheet + 2 - 6)), "the last one lasted to just past it: six under that mark or the estimate, whichever is lower (%d)" % G.eb_hold_start(lo, "outskirts"))
	check(G.eb_hold_start(lo, "rust_flats") == maxi(0, int(floor(G.hold_for_power(G.kit_power(lo), "rust_flats", true) - 6.0))), "a mark is that place's")
	G.shog_held(lo, "outskirts", float(sheet) + 9.0, true, false, 300.0)
	check(G.eb_hold_start(lo, "outskirts") == sheet + 3, "its own mark, once it has one")

	check(Wiki.markdown().contains("**Armor first** (v0.9.77)") and Wiki.markdown().contains("Bottlecap Poncho 180"), "the guide says so, with the prices")

	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.77 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
