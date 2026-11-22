extends Node
## v0.9.85 (the meat pile): sauced cuts of the same meat share a lot; a save's thousands of small lots are put
## together when it loads; the smoker's load prices each lot once. A long career's pile (260,000 cuts in 5,000
## lots) made every load of the smoker 0.6 s and two hours away 19 s of catching up. Nothing about what the
## meat is worth, what is smoked first or what is sold changes.
##   godot --headless --path . res://tests/v0985_test.tscn

const TEST_SAVE := "user://v0985_test_save.json"
var passed := 0
var failed := 0
var G


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _worth(lots: Array) -> float:
	var fac: String = G.target_faction()
	var t: float = G.now()
	var v := 0.0
	for l in lots:
		v += Market.unit_price(l, fac, t) * int(l["qty"])
	return v


func _lot(cut: String, qty: int, value: float, fresh := 1.0, recipe := "basic_rub", mult := 1.4, taste := [1.0, 0.0, 1.0]) -> Dictionary:
	return {"cut": cut, "qty": qty, "value": value, "fresh": fresh, "taste": taste.duplicate(), "value_mult": mult, "recipe": recipe}


## A long career's kitchen and pile: `cuts` sauced cuts in lots of 60, as every batch of sauce used to leave them.
func _pile(cuts: int) -> void:
	for k in [["kitchen", 14], ["smoker", 16], ["counter", 16], ["pantry", 14]]:
		G.upgrades[k[0]] = k[1]
	if G.chef.is_empty():
		G.hire_chef()
	G.parked = "junk_bazaar"
	var kinds := [["brisket", 18.0], ["ribs", 7.0], ["belly", 6.0]]
	var i := 0
	while G.sauced_count() < cuts:
		var kd: Array = kinds[i % kinds.size()]
		var th := 30 + i % 16
		G.sauced_meat.append(_lot(String(kd[0]), 60, snappedf(float(kd[1]) * Balance.MEAT_VALUE_BASE * (1.0 + Balance.MEAT_VALUE_PER_THREAT * th), 0.001), 1.0 - 0.0001 * (i % 50)))
		i += 1


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false

	# ---- the same meat shares a lot
	G.new_game()
	G.parked = "junk_bazaar"
	G._sauced_add(_lot("ribs", 60, 4.5, 1.0))
	G._sauced_add(_lot("ribs", 40, 4.5, 0.5))
	check(G.sauced_meat.size() == 1 and G.sauced_count() == 100, "sauced cuts of the same meat go on one lot (%d lot, %d cuts)" % [G.sauced_meat.size(), G.sauced_count()])
	check(is_equal_approx(float(G.sauced_meat[0]["fresh"]), 0.8), "its freshness is the cuts' average (%.2f)" % float(G.sauced_meat[0]["fresh"]))
	var apart := [_lot("ribs", 60, 4.5, 1.0), _lot("ribs", 40, 4.5, 0.5)]
	check(absf(_worth(G.sauced_meat) - _worth(apart)) < 0.001, "and the lot sells for what the two did (%.2f)" % _worth(G.sauced_meat))
	G._sauced_add(_lot("brisket", 10, 4.5))
	G._sauced_add(_lot("ribs", 10, 4.6))
	G._sauced_add(_lot("ribs", 10, 4.5, 1.0, "haggle_hash"))
	G._sauced_add(_lot("ribs", 10, 4.5, 1.0, "basic_rub", 1.6))
	G._sauced_add(_lot("ribs", 10, 4.5, 1.0, "basic_rub", 1.4, [2.0, 0.0, 1.0]))
	check(G.sauced_meat.size() == 6 and G.sauced_count() == 150, "another cut, worth, recipe, sauce strength or taste is another lot (%d lots)" % G.sauced_meat.size())
	G._sauced_add(_lot("ribs", 0, 4.5))
	check(G.sauced_meat.size() == 6, "no cuts, no lot")

	# ---- the chef's saucing leaves few lots
	G.new_game()
	G.parked = "junk_bazaar"
	G.sauces.clear()
	G.raw_meat.clear()
	for i in 40:
		G.raw_meat.append({"cut": "ribs", "qty": 30, "value": 4.5, "fresh": 1.0})
		G.sauces.append({"recipe": "basic_rub", "taste": [1.0, 0.0, 1.0], "portions": 30, "value_mult": 1.0})
		G._apply_sauce(0)
	check(G.sauced_count() == 1200 and G.sauced_meat.size() == 1, "forty batches of the same sauce on the same cut: one lot of 1,200 (%d lots)" % G.sauced_meat.size())

	# ---- a save's small lots are put together when it loads
	G.new_game()
	_pile(180000)
	var lots0: int = G.sauced_meat.size()
	var cuts0: int = G.sauced_count()
	var worth0 := _worth(G.sauced_meat)
	G.autosave = true
	G.save_game()
	G.sauced_meat.clear()
	G.load_game()
	G.autosave = false
	check(lots0 == 3000 and G.sauced_meat.size() <= 48 and G.sauced_count() == cuts0, "a save with %d cuts in %d lots loads as %d lots, every cut there" % [cuts0, lots0, G.sauced_meat.size()])
	check(absf(_worth(G.sauced_meat) - worth0) < worth0 * 0.000001, "worth what it was (%.0f against %.0f)" % [_worth(G.sauced_meat), worth0])

	# ---- the smoker's load: the dearest first, as before, and quick whatever the pile's shape
	G.new_game()
	_pile(260000)
	check(G.sauced_meat.size() > 4000, "(a long career's pile: %d cuts in %d lots)" % [G.sauced_count(), G.sauced_meat.size()])
	var cuts1: int = G.sauced_count()
	var worth1 := _worth(G.sauced_meat)
	var t0 := Time.get_ticks_usec()
	var moved: int = G._fill_smoker()
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	check(moved == G.smoker_capacity() and G.smoker_count() == moved and G.sauced_count() == cuts1 - moved, "the smoker takes its load (%d cuts)" % moved)
	check(ms < 150.0, "in %.1f ms (it was 600)" % ms)
	check(G.sauced_meat.size() <= 48, "and the pile is put together on the way (%d lots)" % G.sauced_meat.size())
	var fac: String = G.target_faction()
	var cheapest_in := INF
	for l in G.smoker:
		cheapest_in = minf(cheapest_in, Market.unit_price(l, fac, G.now()))
	var dearest_left := 0.0
	for l in G.sauced_meat:
		dearest_left = maxf(dearest_left, Market.unit_price(l, fac, G.now()))
	check(cheapest_in >= dearest_left - 0.0001, "the dearest cuts go in first (%.1f in the smoker, %.1f the best left)" % [cheapest_in, dearest_left])
	check(absf(_worth(G.sauced_meat) + _worth(G.smoker) - worth1) < worth1 * 0.000001, "nothing is gained or lost by it")
	t0 = Time.get_ticks_usec()
	G.unload_smoker()
	G._fill_smoker()
	ms = (Time.get_ticks_usec() - t0) / 1000.0
	check(ms < 20.0, "the next load: %.1f ms" % ms)
	var lots2: int = G.sauced_meat.size()
	for i in 20:
		G.unload_smoker()
		G._fill_smoker()
	check(G.sauced_meat.size() <= lots2 + 1 and G.sauced_count() + G.smoker_count() == cuts1, "loading and unloading does not make lots (%d, then %d)" % [lots2, G.sauced_meat.size()])

	# ---- a run that cooks half its load: the rest goes back onto its lots
	G.smoker_hold = false
	var lots3: int = G.sauced_meat.size()
	var before: int = G.sauced_count() + G.smoker_count()
	var sold0: int = int(G.stats["cuts_sold"])
	G.bank_run({"extracted": true, "threat": 5, "time": 45.0, "kills": 10, "dest": "junk_bazaar", "raw": {}, "mats": {}, "ingredients": {}, "salvage": [], "cook_frac": 0.5})
	check(G.sauced_meat.size() <= lots3 + 1 and G.smoker_count() == 0, "what a short run left uncooked goes back onto the lots it came from (%d lots, then %d)" % [lots3, G.sauced_meat.size()])
	check(G.sauced_count() + (int(G.stats["cuts_sold"]) - sold0) + G.cooked_count() == before, "every cut is in the pile or sold (%d sold)" % (int(G.stats["cuts_sold"]) - sold0))

	# ---- two hours away
	G.new_game()
	_pile(260000)
	G.last_tick = G.now()
	var cash0: int = G.cash
	var sauced0: int = G.sauced_count()
	G.time_offset += 2.0 * 3600.0
	t0 = Time.get_ticks_usec()
	G.advance_time()
	ms = (Time.get_ticks_usec() - t0) / 1000.0
	var loads := int(floor(2.0 * 3600.0 / G.smoker_idle_time()))
	check(ms < 3000.0, "back after two hours away: %.0f ms of catching up (it was 19 s)" % ms)
	check(sauced0 - G.sauced_count() - G.smoker_count() >= (loads - 1) * G.smoker_capacity() and G.cash > cash0, "the smoker worked through it: %d loads smoked and sold (+%d Sprinkles)" % [loads, G.cash - cash0])

	check(Wiki.markdown().contains("one load a run"), "the guide says what the smoker gets through")
	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(ProjectSettings.globalize_path(p)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.85 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
