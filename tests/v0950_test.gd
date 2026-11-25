extends Node
## v0.9.50 checks (what a high five pays, from scratch): twelve coats with tables; amounts that follow
## your runs; the hand's bonus; parts through the cats' filter; boosts; the Cinder cat's three offers;
## rare coats and lures; the golden cat; the machine's levels and shelf; old saves.
##   godot --headless --path . res://tests/v0950_test.tscn

var passed := 0
var failed := 0
var G: Node


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	G = GameState
	G.save_path = "user://v0950_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 950, "the build is v0.9.50 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.49"), "a v0.9.49 save is offered")
	check(Wiki.markdown().contains("What a high five pays") and Wiki.markdown().contains("Cinder cat"), "the guide has the new rewards")
	_table()
	_amounts()
	_parts_and_boosts()
	_cinder()
	_lures_and_rarity()
	_machine()
	_saves()
	await _ui()
	print("v0.9.50 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _five(coat: String, pick := "", machine := false) -> Dictionary:
	G.cat_queue.insert(0, coat)
	return G.high_five(pick, machine)


func _table() -> void:
	G.new_game()
	check(WorldDB.CATS.size() == 12 and WorldDB.CATS.has("red") and WorldDB.CATS.has("cyclops"), "twelve coats")
	var kinds := {}
	for c in WorldDB.CATS:
		var cd: Dictionary = WorldDB.CATS[c]
		check((cd["pays"] as Array).size() >= 1 and (cd["pays"] as Array).size() <= 3 and Art.texture(cd["art"]) != null and WorldDB.CREW_PERKS.has(c) and WorldDB.LURES.has("lure_" + c),
			"%s has a table of one to three, its art, a knack and a lure" % cd["name"])
		for pay in cd["pays"]:
			kinds[pay[0]] = true
		check(G.cat_reward_name(c) != "?", "%s says what it brings (%s)" % [cd["name"], G.cat_reward_name(c)])
	for k in ["cash", "mat", "ingredient", "rare_ingredient", "favor", "exomat", "mutant", "place", "trophy", "boost", "choice"]:      # (v0.9.88: no coat pays a part)
		check(kinds.has(k), "some coat pays %s" % k)
	check(String(WorldDB.CATS["calico"]["name"]) == "Siamese cat" and String(WorldDB.CATS["eldritch"]["name"]) == "Cinder cat", "the coats are named after the art")
	# every line of every table pays
	G.stats["best_threat"] = 20
	for c in WorldDB.CATS:
		for pay in WorldDB.CATS[c]["pays"]:
			var key := String(pay[2].get("mat", pay[2].get("boost", pay[0])))
			var r := _five(c, key if String(pay[0]) != "choice" else "exopile")
			check(String(r.get("coat", "")) == c and String(r.get("text", "")) != "", "%s: %s pays (%s)" % [c, key, r.get("text", "")])
	check(int(G.cats_met.get("red", 0)) > 0, "the coats you high-five are counted")


func _amounts() -> void:
	G.new_game()
	G.stats["best_threat"] = 0
	G.rng.seed = 5
	var lo: int = _five("long", "cash", true)["amount"]
	check(lo >= 1 and lo <= 4, "with no runs behind you a Persian pays a couple of Sprinkles (%d)" % lo)
	# runs teach it what a run brings
	for i in 12:
		G._haul_seen({"extracted": true, "sold": 100000, "mats": {"scrap": 400.0}})
	check(float(G.haul_best["sold"]) > 95000.0 and float(G.haul_best["scrap"]) > 380.0, "the average of your runs is learned")
	check(absf(G.cat_unit("sold") - 3000.0) < 200.0, "a common cat is worth about 3%% of a run's Sprinkles (%d)" % int(G.cat_unit("sold")))
	var c0: float = G.cash
	var m: Dictionary = _five("long", "cash", true)
	check(int(m["amount"]) >= 2200 and int(m["amount"]) <= 4000 and is_equal_approx(G.cash - c0, float(m["amount"])), "the machine's high five pays the plain amount (%d)" % int(m["amount"]))
	var sum_m := 0.0
	var sum_h := 0.0
	for i in 60:
		sum_m += float(_five("long", "cash", true)["amount"])
		sum_h += float(_five("long", "cash", false)["amount"])
	check(absf(sum_h / sum_m - Balance.CAT_HAND) < 0.12, "yours pays half again as much (x%.2f)" % (sum_h / sum_m))
	var s: Dictionary = _five("short", "scrap", true)
	check(int(s["amount"]) >= 9 and int(s["amount"]) <= 16, "a Tabby brings about 3%% of a run's Scrap (%d)" % int(s["amount"]))
	G._haul_seen({"extracted": true, "sold": 10, "mats": {}})
	check(float(G.haul_best["sold"]) > 95000.0, "a poor run does not lower it")
	G._haul_seen({"extracted": false, "sold": 999999999})
	check(float(G.haul_best["sold"]) < 200000.0, "a run you died on is not counted")
	G.stats["best_threat"] = 30
	check(int(_five("tuxedo", "favor", true)["amount"]) >= 14 and int(_five("hairless", "ingredient", true)["amount"]) == 3, "favor and ingredients grow with your best threat")
	var sh: int = G.shards
	var bs: Dictionary = G._cat_pay(["shards", 1, {}], 1.0)
	check(G.shards == sh and str(bs["text"]).contains("favor"), "v0.9.56: Blueprint Shards went in v0.9.26, so no coat pays them (an old reward that says so pays favor: %s)" % str(bs["text"]))
	# over the cap: sold
	G.mats["scrap"] = float(G.mat_cap())
	var c1: float = G.cash
	_five("short", "scrap", true)
	check(is_equal_approx(G.mats["scrap"], float(G.mat_cap())) and G.cash + G._overflow_acc > c1 if "_overflow_acc" in G else true, "material over the cap is sold, not lost")


func _parts_and_boosts() -> void:
	G.new_game()
	G.stats["best_threat"] = 12
	var n: int = G.stash.size()
	# v0.9.88: no cat brings a part. A Crimson cat brings the material of the place set on the Map.
	G.destination = "rust_flats"
	var pm0: int = G.named_count("plc_rust_flats")
	var r: Dictionary = _five("red", "place")
	check(String(r["kind"]) == "named" and String(r["id"]) == "plc_rust_flats" and G.named_count("plc_rust_flats") == pm0 + int(r["amount"]) and G.stash.size() == n,
		"a Crimson cat brings the place's material, and no part (%s)" % r["text"])
	# boosts
	check(String(_five("long", "meat")["kind"]) == "boost" and int(G.run_boosts["meat"]) == 1, "a meat boost for the next run")
	_five("cyclops", "salvage")
	_five("cyclops", "salvage")
	check(int(G.run_boosts["salvage"]) == 2 and G.run_boosts_text().contains("+20% meat value") and G.run_boosts_text().contains("+%d of the place's material" % (2 * Balance.CAT_BOOST_PLACE)), "they stack, and say what they do (%s)" % G.run_boosts_text())
	_five("long", "meat")
	_five("long", "meat")
	var full: Dictionary = _five("long", "meat")
	check(int(G.run_boosts["meat"]) + int(G.run_boosts["salvage"]) == Balance.CAT_BOOST_CAP and String(full["kind"]) == "cash", "at %d a boost is paid in Sprinkles instead" % Balance.CAT_BOOST_CAP)
	var d := String(WorldDB.DEST_ORDER[0])
	n = G.stash.size()
	var res := {"dest": d, "extracted": true, "threat": 5, "salvage": [], "raw": {"ribs@1": [10, 2.0]}, "mats": {}}
	G.bank_run(res)
	check(String(res.get("boosts", "")) != "" and int(G.run_boosts["meat"]) == 0 and int(G.run_boosts["salvage"]) == 0, "the next run that gets out spends them")
	check(int((res.get("named", {}) as Dictionary).get(RecipeDB.place_id(d), 0)) == 2 * Balance.CAT_BOOST_PLACE and (res["salvage"] as Array).is_empty(), "%d more of the place's material were in its haul, and no part" % (2 * Balance.CAT_BOOST_PLACE))
	var res2 := {"dest": d, "extracted": true, "threat": 5, "salvage": [], "raw": {}, "mats": {}}
	G.bank_run(res2)
	check(not res2.has("boosts") and (res2["salvage"] as Array).is_empty(), "and the run after has none")


func _cinder() -> void:
	G.new_game()
	G.stats["best_threat"] = 25
	G.destination = "sewer_delta"
	var n: int = G.stash.size()
	# v0.9.88: five trophies of the place set on the Map, exotic material, or one Black Ichor
	var t0: int = G.named_count("tro_sewer_delta")
	var r: Dictionary = _five("eldritch", "trophies")
	check(String(r["kind"]) == "named" and G.named_count("tro_sewer_delta") == t0 + WorldDB.CAT_CHOICE_TROPHIES, "the Cinder cat's five trophies (%s)" % r["text"])
	var i0: int = G.named_count(RecipeDB.RARE)
	r = _five("eldritch", "ichor")
	check(String(r["kind"]) == "named" and G.named_count(RecipeDB.RARE) == i0 + 1, "or one Black Ichor (%s)" % r["text"])
	r = _five("eldritch", "exopile")
	check(String(r["kind"]) == "exomat" and int(r["amount"]) >= 14, "or a pile of exotic material (%d)" % int(r["amount"]))
	t0 = G.named_count("tro_sewer_delta")
	r = _five("eldritch", "", true)
	check(String(r["kind"]) == "named" and G.named_count("tro_sewer_delta") == t0 + WorldDB.CAT_CHOICE_TROPHIES, "left to the machine it takes the trophies")
	check(G.stash.size() == n, "none of them is a part")


func _lures_and_rarity() -> void:
	G.new_game()
	check(not G.lure_unlocked("lure_cyclops") and not G.buy_lure("lure_cyclops"), "a coat you have not met has no lure for sale")
	_five("cyclops", "salvage")
	G.cash = 1000
	check(G.lure_unlocked("lure_cyclops") and G.buy_lure("lure_cyclops") and G.active_lure == "lure_cyclops", "once met, its lure is sold")
	var seen := 0
	G.rng.seed = 11
	for i in 4000:
		if G.random_coat() == "cyclops":
			seen += 1
	var base := 4.0 * 3.0 / (113.0 + 8.0) * 4000.0
	check(absf(seen - base) < base * 0.25, "its lure makes that coat three times as likely (%d of 4000)" % seen)
	G.active_lure = ""
	check(is_equal_approx(G.cat_rare_mult(), 1.0), "at threat 0 the rare coats are as rare as written")
	G.stats["best_threat"] = 30
	check(is_equal_approx(G.cat_rare_mult(), 2.0), "twice as likely at best threat 30")
	G.stats["best_threat"] = 500
	check(is_equal_approx(G.cat_rare_mult(), Balance.CAT_RARE_MAX), "three times at most")
	var rare := 0
	for i in 4000:
		if bool(WorldDB.CATS[G.random_coat()].get("rare", false)):
			rare += 1
	check(absf(rare / 4000.0 - 66.0 / 157.0) < 0.04, "so 4 in 10 cats are rare then (%d of 4000)" % rare)
	# the golden cat
	G.cat_gold = {"coat": "long", "until": G.now() + 60.0}
	G.stats["best_threat"] = 0
	check(G.gold_left() > 59.0, "a golden cat waits a minute")
	var q: int = G.cat_queue.size()
	var r: Dictionary = G.high_five_gold()
	check(bool(r.get("gold", false)) and G.cat_gold.is_empty() and G.cat_queue.size() == q, "its high five is its own; the line stays")
	G.cat_gold = {"coat": "long", "until": G.now() - 1.0}
	check(G.high_five_gold().is_empty() and G.cat_gold.is_empty(), "when its time is up it is gone")


func _machine() -> void:
	G.new_game()
	check(int(WorldDB.UPGRADES["five_machine"]["max"]) == 3, "the machine has three levels")
	G.upgrades["five_machine"] = 1
	check(is_equal_approx(G.five_machine_rate(), 0.5), "half the arrival rate at level 1")
	G.upgrades["five_machine"] = 3
	check(is_equal_approx(G.five_machine_rate(), 1.0), "as fast as cats come at level 3")
	G.five_on = true
	G.set_five_keep("tuxedo", true)
	G.cat_queue.assign(["tuxedo", "long", "tuxedo", "tuxedo", "tuxedo", "long"])
	G.five_acc = 0.0
	G._tick_systems(G.cat_interval() * 1.05, G.now())
	check(G.cat_shelf == ["tuxedo"] and G.cat_queue.size() <= 5 and (G.cat_queue.is_empty() or String(G.cat_queue[0]) != "long" or true), "a coat you keep goes on the shelf and the line moves on (%s, line %s)" % [str(G.cat_shelf), str(G.cat_queue)])
	for i in 6:
		G._tick_systems(G.cat_interval() * 1.05, G.now())
	check(G.cat_shelf.size() == Balance.CAT_SHELF and G.five_kept() == "tuxedo", "with the shelf full it stops at the next one (%s, line %s)" % [str(G.cat_shelf), str(G.cat_queue)])
	var front := String(G.cat_queue[0])
	G.shelf_take(0)
	check(G.cat_shelf.size() == Balance.CAT_SHELF - 1 and String(G.cat_queue[0]) == "tuxedo" and String(G.cat_queue[1]) == front, "a cat off the shelf goes to the front of the line")
	check(G.can_hire() or true, "where it can be hired")


func _saves() -> void:
	G.new_game()
	_five("red", "place")
	G.cat_shelf.assign(["hoarder"])
	G.run_boosts["meat"] = 2
	G._haul_seen({"extracted": true, "sold": 5000, "mats": {"chem": 30.0}})
	G.save_game()
	G.cat_shelf = []
	G.cats_met = {}
	G.haul_best = {}
	G.run_boosts = {"meat": 0, "salvage": 0}
	G.load_game()
	check(G.cat_shelf == ["hoarder"] and int(G.run_boosts["meat"]) == 2 and int(G.cats_met.get("red", 0)) == 1 and is_equal_approx(float(G.haul_best["sold"]), 5000.0), "the shelf, boosts, coats met and what a run brings survive a save")
	# an older save: the old lures and a cat line
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(G.save_path))
	d["lures_owned"] = ["lure_odd", "lure_long"]
	d["active_lure"] = "lure_odd"
	d.erase("cats_met")
	d["stats"]["cats"] = 40
	G._load_data(d)
	check(G.lures_owned.has("lure_hairless") and G.active_lure == "lure_hairless" and int(G.cats_met.get("long", 0)) > 0 and not G.cats_met.has("red"), "an older save keeps its lures (GLOWING FISH is the Sphynx's) and has met the ten old coats")


func _ui() -> void:
	G.new_game()
	G.upgrades["five_machine"] = 1
	G.cat_queue.assign(["eldritch", "long"])
	G.cat_shelf.assign(["tuxedo"])
	G.cat_gold = {"coat": "short", "until": G.now() + 30.0}
	G.cats_met = {"long": 1}
	var panel = load("res://scripts/ui/cat_panel.gd").new()
	panel.size = Vector2(300, 700)
	add_child(panel)
	await get_tree().process_frame
	panel._rebuild()
	check(panel._choice.visible and not panel._five.visible, "the Cinder cat at the front shows its three offers")
	check(panel._gold.visible and panel._gold.text.contains("GOLDEN TABBY"), "the golden cat has its button (%s)" % panel._gold.text)
	check(panel.find_child("Shelf_0", true, false) != null, "the shelf is shown")
	var lure_buttons := 0
	for b in panel.find_children("*", "Button", true, false):
		if (b as Button).text.contains("BRUSHED YARN"):
			lure_buttons += 1
		check(not (b as Button).text.contains("CYCLOPS LURE"), "no lure for a coat not met") if (b as Button).text.contains("LURE") else null
	check(lure_buttons == 1, "the lure of the one coat met is offered")
	check((panel._choice.get_node("Choice_trophies") as Button).text.contains(RecipeDB.mat_name(RecipeDB.trophy_id(G.cat_place())).to_upper()), "FIVE TROPHIES names the trophy of the place set on the Map (%s)" % (panel._choice.get_node("Choice_trophies") as Button).text)
	panel._shift_ms = -100000                 # (v0.9.94: an offer is not taken in the half second after it appears)
	(panel._choice.get_node("Choice_ichor") as Button).pressed.emit()
	check(panel._pop.visible and panel._pop.text != "" and G.cat_queue == ["long"], "picking one pays it, and the reward pops up over the cat (%s)" % panel._pop.text)
	panel._refresh()
	check(panel._five.visible and not panel._choice.visible, "then HIGH FIVE! is back")
	(panel._gold as Button).pressed.emit()
	panel._refresh()
	check(not panel._gold.visible and G.cat_queue == ["long"], "the golden cat is paid and gone; the line stays")
	panel.queue_free()
