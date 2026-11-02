extends Node
## Headless economy test: crafting, equipping, scrapping, shops, upgrades, save/load.

func check(cond: bool, msg: String) -> void:
	print(("PASS " if cond else "FAIL ") + msg)

func _ready() -> void:
	GameState.save_path = "user://test_save.json"   # never touch the real save
	var G := GameState
	G.new_game()
	check(G.stash.size() == 3, "starter stash has 3 parts")
	var s0 := G.compute_stats()
	check(is_equal_approx(s0["flow"], 8.0) and is_equal_approx(s0["capacity"], 120.0), "starter flow 8 / tank 120")
	check(G.craft("line_braided").is_empty(), "cannot craft without funds")
	G.funds = 100000
	var it := G.craft("line_braided")
	check(not it.is_empty() and G.funds == 100000 - 300, "craft spends cost")
	G.equip(it["uid"])
	var s1 := G.compute_stats()
	check(s1["flow"] >= 12.0 * 0.85 - 0.01, "equipping braided line raises flow (%.2f)" % s1["flow"])
	var old_line := 0
	for x in G.stash:
		if x["base"] == "line_hose": old_line = x["uid"]
	var before := G.funds
	var got := G.scrap(old_line)
	check(got > 0 and G.funds == before + got, "scrap refunds %d" % got)
	check(G.scrap(it["uid"]) == 0, "cannot scrap equipped part")
	check(G.buy_or_select_fuel("fuel_thermite") and G.fuel_id == "fuel_thermite", "buy + equip thermite")
	check(G.compute_stats()["mult_armor"] == 2.0, "thermite armor multiplier applied")
	check(G.buy_or_select_armor("armor_fridge") and G.compute_stats()["armor_pool"] == 10.0, "fridge armor 10 temp HP")
	var c0 := G.upgrade_cost("still")
	check(G.buy_upgrade("still") and G.upgrades["still"] == 1 and G.upgrade_cost("still") > c0, "still upgrade + cost growth")
	check(G.compute_stats()["regen"] > s0["regen"], "still raises regen")
	# quality distribution sanity
	var counts := [0, 0, 0, 0, 0]
	for i in 2000:
		counts[G.roll_quality(0.0)] += 1
	print("quality roll @bench0: ", counts)
	var counts8 := [0, 0, 0, 0, 0]
	for i in 2000:
		counts8[G.roll_quality(8.0)] += 1
	print("quality roll @bench8: ", counts8)
	var sal := G.random_salvage(9.0)
	print("salvage @threat9: ", G.item_name(sal), " ", sal["affixes"])
	# run banking
	var f := G.funds
	G.bank_run({"extracted": true, "proceeds": 250, "salvage": [sal], "threat": 9, "time": 280.0, "kills": 300})
	check(G.funds == f + 250 and G.find_item(sal["uid"]).size() > 0, "extraction banks proceeds + salvage")
	var sal2 := G.random_salvage(2.0)
	G.bank_run({"extracted": false, "proceeds": 999, "salvage": [sal2], "threat": 2})
	check(G.funds == f + 250 and G.find_item(sal2["uid"]).is_empty(), "death forfeits proceeds + salvage")
	# save / load round trip
	var snapshot := JSON.stringify([G.funds, G.stash.size(), G.equipped, G.fuel_id, G.armor_id, G.upgrades])
	G.save_game()
	G.funds = 0
	G.stash.clear()
	check(G.load_game(), "load_game ok")
	var after := JSON.stringify([G.funds, G.stash.size(), G.equipped, G.fuel_id, G.armor_id, G.upgrades])
	check(snapshot == after, "save/load round trip")
	# stacks
	var b := BurnStacks.new()
	b.add(1.0, 5, 3.0)
	b.add(2.0, 2, 2.0)   # out-of-order insert
	b.add(1.0, 1, 4.0)
	b.prune(2.0)
	check(b.stack_count == 6 and is_equal_approx(b.damage_sum, 6.0), "stacks prune out-of-order")
	b.prune(3.5)
	check(b.stack_count == 1, "stacks expire independently")
	G.new_game()
	get_tree().quit()
