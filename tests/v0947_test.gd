extends Node
## v0.9.47 checks (orders that ask for rolls): the build's identity; MUST and NICE, the roll, the
## quality floor, + parts and a slot's own MUSTs; the rank; the plan's new step and what is missing;
## an order for one part; KEEP IMPROVING; the budget; the switches for each kind of work; tempering.
##   godot --headless --path . res://tests/v0947_test.tscn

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
	G.save_path = "user://v0947_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 947, "the build is v0.9.47 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.46"), "a v0.9.46 save is offered")
	check(Wiki.markdown().contains("What an order asks of a part"), "the guide says what an order can ask")
	_wants()
	_one_part()
	_goal()
	print("v0.9.47 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _open_all() -> void:
	G.stats["best_threat"] = 23        # (below 24, so orders are built at T4)
	G.upgrades["engine"] = 9
	G.rep = {"rust": 9999.0, "glow": 9999.0, "sewer": 9999.0}


func _give(base: String, quality: int, affixes: Array, extra := {}) -> Dictionary:
	var it: Dictionary = G.make_item(base, quality, [], "")
	it["affixes"] = affixes.map(func(a): return {"id": a[0], "value": a[1]})
	it.merge(extra, true)
	G.stash.append(it)
	return it


func _wants() -> void:
	G.new_game()
	_open_all()
	var id: String = G.new_custom_ad("")
	var affs := ItemDB.AFFIXES.keys()
	var a0: String = affs[0]
	var a1: String = affs[1]
	G.set_custom_field(id, "aff:0", a0)
	G.set_custom_field(id, "aff:1", a1)
	var ad: Dictionary = BuildAds.get_ad(id)
	check(not G.ad_has_wants(ad) and G.part_meets({"uid": 1, "base": ItemDB.lane_part(String(ad["lanes"]["nozzle"]), 1), "quality": 1, "affixes": []}, ad, "nozzle"), "a build's affixes are NICE at first: every part meets it")
	G.set_custom_field(id, "must:" + a0, "true")
	ad = BuildAds.get_ad(id)
	check((ad["must"] as Array) == [a0] and G.ad_has_wants(ad) and G.ad_musts(ad, "nozzle") == [a0], "marking an affix A MUST")
	var top: int = G.order_tier()
	var lane := String(ad["lanes"]["nozzle"])
	var base := ItemDB.lane_part(lane, top)
	var strong := ItemDB.affix_best(a0) * float(ItemDB.QUALITIES[2]["power"])
	var weak := ItemDB.affix_worst(a0) * float(ItemDB.QUALITIES[2]["power"])
	var plain := _give(base, 4, [[a1, 0.1]])
	var has := _give(base, 2, [[a0, weak]])
	check(not G.part_meets(plain, ad, "nozzle") and G.part_meets(has, ad, "nozzle"), "a part meets the slot only with the MUST")
	check(G._ad_rank(has, ad, lane) > G._ad_rank(plain, ad, lane), "a Tuned part with the MUST outranks a Malevolent one without")
	check(G._ad_rank(_give(ItemDB.lane_part(lane, top - 1), 2, [[a0, strong]]), ad, lane) < G._ad_rank(plain, ad, lane), "but never a higher tier")
	check(G._order_rank(has, ad) > G._order_rank(plain, ad), "the order keeps it first too")
	G.set_custom_field(id, "roll", 75)
	ad = BuildAds.get_ad(id)
	check(not G.part_meets(has, ad, "nozzle"), "a roll asked for in the top quarter: a weak roll no longer meets it")
	var good := _give(base, 2, [[a0, strong]])
	check(G.part_meets(good, ad, "nozzle"), "a strong roll does")
	G.set_custom_field(id, "qmin", 3)
	ad = BuildAds.get_ad(id)
	check(not G.part_meets(good, ad, "nozzle") and int(ad["qmin"]) == 3, "a quality floor of Mutated: a Tuned part is not enough")
	G.set_custom_field(id, "qmin", 0)
	G.set_custom_field(id, "plus", "true")
	ad = BuildAds.get_ad(id)
	check(not G.part_meets(good, ad, "nozzle"), "+ parts asked for")
	good["plus"] = true
	check(G.part_meets(good, ad, "nozzle"), "a + part meets it")
	G.set_custom_field(id, "saff:pump", a1)
	ad = BuildAds.get_ad(id)
	check(G.ad_musts(ad, "pump") == [a1] and G.ad_musts(ad, "nozzle") == [a0], "a slot's own MUSTs replace the build's for that slot")
	G.set_custom_field(id, "saff:pump", a1)
	ad = BuildAds.get_ad(id)
	check(G.ad_musts(ad, "pump") == [a0], "and come off again")
	var plan: Array = G.ad_plan(ad)
	var ws := plan.filter(func(st): return String(st["kind"]) == "wants")
	# (v0.9.84: rolls are bought, never farmed, for every build: the step is there and counts, and no run goes for it)
	check(ws.size() == 1 and not bool(ws[0]["done"]) and not bool(ws[0]["farm"]) and String(ws[0]["text"]).contains("1 OF"), "the plan has a step for the rolls, counting the slots that have them (%s)" % (String(ws[0]["text"]) if ws.size() == 1 else "none"))
	G.equipped["nozzle"] = int(plain["uid"])
	var miss: Array = G.ad_match_missing(ad)
	check(miss.any(func(m): return String(m).contains(String(ItemDB.AFFIXES[a0]["label"]))), "what is missing names the affix a worn part lacks")
	G.set_custom_field(id, "temper", 2)
	ad = BuildAds.get_ad(id)
	G.equipped["nozzle"] = int(good["uid"])
	if G.can_temper(good):
		check(G.ad_match_missing(ad).any(func(m): return String(m).contains("tempered to +2")), "and a temper level not reached")
	var d: Dictionary = G._sanitize_custom_ad({"id": "custom_9", "lanes": ad["lanes"], "aff": [a0], "must": [a0, a1, "nope"], "roll": 33, "qmin": 9, "temper": 99, "fuels": ["fuel_lard"]})
	check((d["must"] as Array) == [a0] and not d.has("roll") and not d.has("qmin") and int(d["temper"]) == Balance.TEMPER_MAX, "a custom build's new fields are cleaned on load")


func _one_part() -> void:
	G.new_game()
	_open_all()
	var top: int = G.order_tier()
	var lane := String(ItemDB.lanes_for_slot("pump")[1])
	var affs := ItemDB.AFFIXES.keys()
	var mine := _give(ItemDB.lane_part(lane, maxi(1, top - 1)), 2, [[affs[2], 0.1]])
	var id: String = G.order_better_part(int(mine["uid"]))
	var ad: Dictionary = BuildAds.get_ad(id)
	check(id != "" and String(ad.get("only", "")) == "pump" and String(ad["lanes"]["pump"]) == lane and (ad["aff"] as Array) == [affs[2]] and G.orders().size() == 1, "ORDER A BETTER ONE: a one-slot order on the part's lane, its affix as a want, on the list")
	var other: Dictionary = G.make_item(ItemDB.lane_part(String(ItemDB.lanes_for_slot("nozzle")[0]), top), 4, [], "")
	var same: Dictionary = G.make_item(ItemDB.lane_part(lane, top), 1, [], "")
	var wrong: Dictionary = G.make_item(ItemDB.lane_part(String(ItemDB.lanes_for_slot("pump")[0]), top), 4, [], "")
	check(G.ad_wants(same, ad) and not G.ad_wants(other, ad) and not G.ad_wants(wrong, ad), "it wants that slot's lane and nothing else")
	var plan: Array = G.ad_plan(ad)
	check(plan.size() == 1 and String(plan[0]["kind"]) == "lanes" and not bool(plan[0]["done"]), "its plan is the one part")
	check(not G.order_matched(G.orders()[0]), "not met while the part is below the tier")
	G.stash.append(same)
	check(G.order_matched(G.orders()[0]) and bool(G.ad_plan(ad)[0]["done"]), "met by one part on the lane at the tier")
	var eq: Dictionary = G.plan_for_ad(ad)["eq"]
	var changed := 0
	for slot in ItemDB.SLOTS:
		if int(eq.get(slot, 0)) != int(G.equipped.get(slot, 0)):
			changed += 1
	check(changed == 1 and int(eq["pump"]) == int(same["uid"]), "its kit changes that one slot")
	check(G.order_better_part(999999) == "", "no order from a part that isn't there")


func _goal() -> void:
	G.new_game()
	_open_all()
	G.order_ad(String(BuildAds.ids()[0]))
	var o: Dictionary = G.orders()[0]
	var ad_id := String(o["ad"])
	G.set_order_keep(ad_id, true)
	check(bool(G.orders()[0].get("keep", false)) and not G.goal_done(G.orders()[0]), "KEEP IMPROVING: the order is never done by itself")
	var clean: Dictionary = G._sanitize_goal(G.orders()[0]) if G.goal_kind(G.orders()[0]) != "gear" else G.orders()[0]
	check(bool(clean.get("keep", false)), "the mark is kept")
	G.set_order_keep(ad_id, false)
	check(not G.orders()[0].has("keep"), "STOPS WHEN MET again")
	G.set_order_cash_cap(ad_id, 10000)
	check(int(G.orders()[0]["cash_cap"]) == 10000 and G._order_budget_left(BuildAds.get_ad(ad_id)) == 10000, "a budget on the order")
	G.orders()[0]["cash_spent"] = 10000
	check(G._order_budget_left(BuildAds.get_ad(ad_id)) == 0, "used up")
	var made := []
	G.cash = 10000000
	G._eightball_craft_pass(BuildAds.get_ad(ad_id), 0, made)
	check(made.is_empty(), "with the budget used up the 8-Ball crafts nothing for it")
	G.set_order_cash_cap(ad_id, 0)
	check(G._order_budget_left(BuildAds.get_ad(ad_id)) == -1, "no budget: no limit")
	for kind in G.CRAFT_KINDS:
		check(G.craft_kind_on(kind), "%s is on at first" % kind)
	for kind in G.CRAFT_KINDS:
		G.set_craft_kind(kind, false)
	made = []
	G._eightball_craft_pass(BuildAds.get_ad(ad_id), 0, made)
	check(made.is_empty() and not G.craft_kind_on("set"), "with every kind of work switched off it crafts nothing")
	G.set_craft_kind("set", true)
	check(G.craft_kind_on("set") and not G.craft_kind_on("lane"), "the switches are one a kind")
	check(G.temper_for_order(BuildAds.get_ad(ad_id)).is_empty(), "an order that asks for no temper level tempers nothing")
