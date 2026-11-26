extends Node
## v0.9.97: the 8-Ball's hands before the Overseer; the Overseer and the stills (MY BUILD's fuels, the fuel regen
## slots); the time away caught up without a line for every high five; the career log's columns.

const TEST_SAVE := "user://v0997_test_save.json"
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
	# --- the hands before the Overseer
	G.cash = 5000000
	for m in G.mats:
		G.mats[m] = float(G.mat_cap())
	G.hire_overseer()
	G.set_overseer(true)
	G.set_kit_hands("swap")
	for fac in WorldDB.FACTIONS:
		G.favor[fac] = 100000.0
	for b in G.eightball_craft_plan(ad):
		if String(b.get("kind", "")) == "set":
			for cst in [G.craft_cost(String(b["id"])), G.set_blueprint_cost(String(b["id"]))]:
				for k in cst:
					if not k in ["cash", "favor", "favor_fac"] and not G.mats.has(k):
						G.named[k] = 500
	var kid := "flashpoint"                 # (a goal the hands can act on at once: a keystone to build)
	for k in G.keystone_cost(kid):
		if not k in ["cash", "favor", "favor_fac"] and not G.mats.has(k):
			G.named[k] = 500
	G.add_goal({"kind": "key", "key": kid})
	G._rev += 1
	G.auto_log = []
	G._goals_t = 5.0
	G._overseer_t = Balance.OVERSEER_EVERY
	G._hands_work(0.01)
	var who := []
	for e in G.auto_log:
		if not who.has(String(e["who"])):
			who.append(String(e["who"]))
	check(who.size() >= 2 and who[0] == "EIGHTBALL" and who.has("OVERSEER"), "both due at once: the 8-Ball's hands spend first, the Overseer after (%s)" % str(who))
	G._goals_t = 0.0
	G._overseer_t = 3.0
	G.in_run = true
	G.bank_run({"extracted": true, "threat": 3, "dest": "outskirts", "kills": 5, "time": 60.0})
	check(G._goals_t >= 5.0 and G._overseer_t == 0.0, "a run banked: the hands' turn is due and the Overseer's four seconds start again")

	# --- the Overseer and the stills
	var fuels: Array = ad["fuels"]
	var other := ""
	for f in FuelDB.ORDER:
		if not fuels.has(f):
			other = String(f)
			break
	check(G.overseer_wants_fuel(String(fuels[0])) and not G.overseer_wants_fuel(other), "MY BUILD burns %s: the Overseer leaves the %s still alone" % [str(fuels), other])
	for f in [String(fuels[0]), other]:
		if not G.still_blueprints.has(f):
			G.still_blueprints.append(f)
	var pi := -1
	var po := -1
	for i in G.plots.size():
		if G.plots[i]["open"] and String(G.plots[i]["fuel"]) == "":
			if pi < 0 and not G.fuel_built(String(fuels[0])):
				G.plots[i]["fuel"] = String(fuels[0])
				pi = i
			elif po < 0:
				G.plots[i]["fuel"] = other
				po = i
	for i in G.plots.size():
		if String(G.plots[i]["fuel"]) == String(fuels[0]):
			pi = i
	G.plots[pi]["level"] = 2
	G.plots[pi]["attach"] = [null, null, null, null]
	if po >= 0:
		G.plots[po]["level"] = 2
		G.plots[po]["attach"] = [null, null, null, null]
	G._rev += 1
	var labels := []
	for o in G.overseer_options():
		if String(o["cat"]) == "stills":
			labels.append(String(o["label"]))
	var mine := String(FuelDB.FUELS[String(fuels[0])]["still"])
	var theirs := String(FuelDB.FUELS[other]["still"])
	var has_theirs := false
	var regen_n := 0
	var tuning := false
	for l in labels:
		if String(l).contains(theirs):
			has_theirs = true
		if String(l).begins_with(mine) and String(l).contains("Drip Feeder (regen slot"):
			regen_n += 1
		for t in ["Potency Mixer", "Gel Thickener", "Breaker Catalyst", "Cool Runner"]:
			if String(l).contains(t):
				tuning = true
	check(po < 0 or not has_theirs, "nothing for the %s on its list" % theirs)
	check(regen_n == 2, "a Drip Feeder for each of the %s's two open fuel regen slots (%d)" % [mine, regen_n])
	check(not tuning, "no tuning attachment is fitted for you")
	# it fits one
	for o in G.overseer_options():
		if String(o["label"]).begins_with(mine) and String(o["label"]).contains("regen slot 1"):
			check(bool((o["act"] as Callable).call()), "the Overseer fits it")
	var a0 = G.plots[pi]["attach"][0]
	check(a0 != null and String(a0["id"]) == "drip_feeder" and int(a0["lvl"]) == 1, "the Drip Feeder is in the first regen slot")
	G.plots[pi]["level"] = 4
	G.plots[pi]["attach"][2] = {"id": "potency_mixer", "lvl": 1}
	G._rev += 1
	var raises := false
	var fits_tuning := false
	for o in G.overseer_options():
		if String(o["label"]).begins_with(mine) and String(o["label"]).contains("Potency Mixer level 2"):
			raises = true
		if String(o["label"]).begins_with(mine) and String(o["label"]).contains("(regen slot") == false and String(o["label"]).contains("Drip Feeder") == false and String(o["label"]).contains("level") == false:
			fits_tuning = true
	check(raises and not fits_tuning and G.plots[pi]["attach"][3] == null, "a tuning attachment you fitted is raised; the empty tuning slot stays empty")
	# no build of yours: every fuel as before
	G.new_game()
	G.hire_overseer()
	check(G.overseer_wants_fuel(other) and G.overseer_wants_fuel("fuel_lard"), "with no build of yours the Overseer works every still")

	# --- the time away
	G.new_game()
	G.cash = 0
	G.upgrades["five_machine"] = 3
	G.five_on = true
	G.upgrades["cat_queue"] = 6
	var seen := [0]
	var on_five := func(_r): seen[0] += 1
	G.cat_fived.connect(on_five)
	var cats0: int = int(G.stats["cats"])
	G.last_tick = G.now() - 6.0 * 3600.0
	G.auto_log = []
	var t0 := Time.get_ticks_msec()
	G.advance_time()
	var took := Time.get_ticks_msec() - t0
	var fived: int = int(G.stats["cats"]) - cats0
	check(fived > 200, "six hours away: the High-Five Machine high-fived %d cats" % fived)
	check(seen[0] == 0, "and none of them was signalled to the panels one by one (%d)" % seen[0])
	check(G._catching_up == false and took < 4000, "the catch-up is over at once (%d ms)" % took)
	# a tick of the game's own second is as it was
	G.cat_queue = [String(WorldDB.CATS.keys()[0]), String(WorldDB.CATS.keys()[0])]
	G.five_acc = 1.0
	G.last_tick = G.now() - 1.0
	G.advance_time()
	check(seen[0] >= 1, "a high five while you play is signalled as before")
	G.cat_fived.disconnect(on_five)

	# --- wording
	G.new_game()
	G.cash = 100000
	for m in G.mats:
		G.mats[m] = 4000.0
	var it: Dictionary = G.craft_part(String(ItemDB.lane_part("capillary", 1))) if G.has_method("craft_part") else {}
	var e := {"coat": "tuxedo", "trait": ""}
	check(not G.crew_kit_text(e).contains(", ,") if G.has_method("crew_kit_text") else true, "a cat with no trait: no empty place in its line")
	# the career log
	var src := FileAccess.get_file_as_string("res://scripts/data/career_log.gd")
	check(not src.contains("kept/salvaged by the loot filter") and not src.contains("\"parts kept\"") and src.contains("named materials banked"), "the career log's columns are the named materials, not parts kept and salvaged")
	check(CareerLog._named_n({"named": {"mut_hulk": 3, "plc_glow_crater": 5}}) == 8 and CareerLog._named_n({}) == 0, "a run's named materials counted")
	var st := FileAccess.get_file_as_string("res://scripts/ui/flamethrower_status.gd")
	check(st.contains("val.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART") and st.contains("fx_col.custom_minimum_size.x = 340"), "the status sheet's columns share the width")
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0997_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
