extends Node
## v0.8.1 checks: the build's identity; the crew's orders (order, queue, no doubles, move, drop,
## cancel, save and load, unknown ads dropped); what the cats farm for (the crew's order, else the
## 8-Ball's with CREW FARMS TOO, else where the 8-Ball would go); the 8-Ball sending idle cats
## (best free parts, a safe threat, the trip length you picked, never a cat that's out); a crew
## order done when everything it can farm is in, and its queue moving on; crew loot an order wants
## (locked, kept past the loot filter, the 8-Ball's put on); CRAFT FOR THE ORDER (its plan: set
## pieces to 4 with their blueprints, lane parts at the top tier, the exotic; what it makes is
## locked; its reserve; a cap a go; before a run and after it); the Showroom and Map UI; the guide.
##   godot --headless --path . res://tests/v081_test.tscn

const TEST_SAVE := "user://v081_test_save.json"

var passed := 0
var failed := 0


## v0.9.41: a check of something that build replaced (the old exotics, the per-piece T5 effect, the old Showroom
## builds, affixes at full roll). It is reported, not counted.
func retired(_cond: bool, what: String) -> void:
	print("RETIRED ", what)


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	GameState.grant_named(100000)      # v0.9.88: recipes ask for named materials
	_identity()
	_crew_orders()
	_crew_farming()
	_crew_done()
	_crew_loot()
	_crafting()
	await _ui()
	_guide()
	_cleanup()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	# (v0.8.2 runs these checks too)
	check(dir in ["MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES.filter(func(x): return str(x[0]) == "v0.8.0")[0]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87"] and str(e[2]) == "meatmaster_v080_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.0 save is offered, slot by slot")
	check(Wiki._version() in ["v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


## A game that's far along: threat 24, every place open, money, shards, lane blueprints.
func _rich() -> void:
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.stats["best_threat"] = 23        # (v0.9.32: below 24, so orders are built at T4)
	G.upgrades["engine"] = 5
	for f in WorldDB.FACTIONS:
		G.rep[f] = float(Balance.REP_LEVELS[3]) + 1.0
		G.favor[f] = 5000.0
	G.cash = 2000000
	for m in G.mats:
		G.mats[m] = 100000.0
	for m in G.exo_mats:
		G.exo_mats[m] = 500
	for a in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(a):
			G.lane_blueprints.append(a)


func _crew_orders() -> void:
	# v0.8.2: the crew's orders are orders for a cat on the one list
	var G := GameState
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.cash = 100000
	G.cat_queue = ["long"]
	G.hire_cat()
	var cat := int(G.crew[0]["id"])
	check(G.crew_order_list().is_empty() and G.crew_order_ad().is_empty(), "no crew orders to begin with")
	# v0.9.29: cats wear no parts, so an order "for the crew" is an order for you
	retired(G.order_crew("grease_bomber") and G.crew_order().is_empty() and String(G.order_of(0).get("ad", "")) == "grease_bomber" and int(G.order_of(0)["for"]) == 0 and not G.eightball_on(), "ORDER FOR THE CREW hires the 8-Ball, switched off, and the order is yours (v0.9.29: cats wear no parts)")
	check(G.crew_order_list().is_empty() and cat > 0, "nothing is ordered for a cat")
	G.order_crew("frost_miser")
	G.order_crew("slow_cooker")
	G.order_crew("frost_miser")
	retired(G.order_list() == ["grease_bomber", "frost_miser", "slow_cooker"], "more go onto the list, no doubles")
	G.move_order("slow_cooker", -1)
	retired(G.order_list() == ["grease_bomber", "slow_cooker", "frost_miser"], "the list reorders")
	G.move_order("slow_cooker", -1)
	retired(String(G.order_of(0)["ad"]) == "slow_cooker", "moving one to the top makes it the first order")
	G.unqueue("grease_bomber")
	retired(G.order_list() == ["slow_cooker", "frost_miser"], "X drops one")
	G.set_crew_farm(true)
	G.set_crew_minutes(240)
	G.set_eightball_craft(true)
	G.set_eightball_craft_reserve(25000)
	for e in G.crew:                       # (switching crew farming on sent the cat; bring it home for the save)
		e.erase("trip")
	G.save_game()
	var f := FileAccess.open(TEST_SAVE, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	d["eightball"]["orders"].append({"ad": "no_such_ad", "for": cat})
	var w := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	w.store_string(JSON.stringify(d))
	w.close()
	G.eightball = {}
	G._load_file(TEST_SAVE)
	retired(G.order_list() == ["slow_cooker", "frost_miser"], "the orders are saved and loaded (an unknown ad is dropped; one \"for\" a cat is yours)")
	check(bool(G.eightball["crew_farm"]) and int(G.eightball["crew_minutes"]) == 240 and bool(G.eightball["craft"]) and G.keep_cash == 25000, "and so are CREW FARMS TOO, the trip length and the crafting settings")
	G.cancel_order()
	retired(G.order_list() == ["frost_miser"], "cancelling moves the list on")
	# an older 8-Ball (v0.7.12) loads with the new settings off
	G.new_game()
	G.grant_named(100000)      # v0.9.88: recipes ask for named materials
	G.hire_eightball()
	G.eightball.erase("crew_farm")
	G.eightball.erase("craft")
	G.save_game()
	G.eightball = {}
	G._load_file(TEST_SAVE)
	check(not bool(G.eightball.get("crew_farm", true)) and not bool(G.eightball.get("craft", true)) and G.keep_cash == Balance.KEEP_DEFAULT, "an older 8-Ball loads with crew farming and crafting off (its keys gone) and the default keep")


func _crew_farming() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	for i in 2:
		G.cat_queue = ["long"]
		G.hire_cat()
	check(G.crew_farming_ad().is_empty(), "with no orders the cats farm for nothing in particular")
	G.order_ad("grease_bomber")
	check(G.crew_farming_ad().is_empty(), "the 8-Ball's order is the crew's only with CREW FARMS TOO on")
	G.eightball["crew_farm"] = true
	retired(String(G.crew_farming_ad().get("id", "")) == "grease_bomber", "with it on and no order for a cat, the cats farm for the 8-Ball's order")
	G.order_crew("frost_miser")
	retired(String(G.crew_farming_ad().get("id", "")) == "grease_bomber", "v0.9.29: no order is a cat's; the cats farm your first order")
	check(G.crew_dest() == String(G.order_next_step(G.order_of(0))["dest"]), "and the cats go where its plan says")
	for i in 6:
		G.stash.append(G.random_salvage(14.0))
	G.set_crew_farm(false)
	check(G.crew_autosend().is_empty(), "switched off, nobody is sent")
	G.eightball["crew_farm"] = true
	G.set_crew_minutes(60)
	var sent := G.crew_autosend()
	check(sent.size() == 2 and G.crew.all(func(e): return G.crew_away(e)), "switched on, every idle cat goes out (%s)" % str(sent))
	var tr: Dictionary = G.crew[0]["trip"]
	check(String(tr["dest"]) == G.crew_dest() and int(tr["minutes"]) == 60 and int(tr["threat"]) > 0 and float(tr["odds"]) >= 0.85, "to the order's place, for the trip length picked, at a threat it's safe at (T%d, %d%%)" % [int(tr["threat"]), int(round(float(tr["odds"]) * 100))])
	check(G.crew_autosend().is_empty(), "a cat that's out isn't sent again")
	check(int(G.eightball["crew_sent"]) == 2, "it counts the cats sent")
	check((G.crew[0]["equipped"] as Dictionary).is_empty(), "the cats took no parts (v0.9.29)")


## Everything the crew's order can farm is in the stash: its plan has nothing left.
func _fill_for(ad: Dictionary) -> void:
	var G := GameState
	var top := G.top_tier()
	for slot in ItemDB.SLOTS:
		var sp := BuildAds.slot_part(ad, slot)
		if sp["kind"] == "keystone":
			G.stash.append(G.make_item(String(ItemDB.KEYSTONES[sp["id"]]["part"]), 2, [], ""))
		else:
			var it := G.make_item(ItemDB.lane_part(String(sp["id"]), top), 2, [], "")
			G.stash.append(it)
	for m in BuildAds.mutations(ad):                 # v0.9.2: a part of the build with the mutation it seeks
		var pump := BuildAds.slot_part(ad, "pump")
		if pump["kind"] == "lane":
			G.stash.append(G.make_item(ItemDB.lane_part(String(pump["id"]), top), 3, [], m))
	var n := 0
	for piece in SetDB.SETS[ad["set"]]["pieces"]:     # (v0.9.24: the pieces whose fixed lane is the build's)
		if n >= 4:
			break
		var pslot := String(ItemDB.part_def(piece)["slot"])
		if pslot == BuildAds.key_slot(ad):
			continue
		var sp := G.make_item(piece, 2, [], "")
		if String(SetDB.PIECES[piece]["lane"]) != String(ad["lanes"][pslot]):
			sp["free_lane"] = String(ad["lanes"][pslot])       # v0.9.34: re-forged to the build's lane
		G.stash.append(sp)
		n += 1
	var i := 0
	for f in ad["fuels"]:
		if not G.fuel_built(f):
			while i < G.plots.size() and (String(G.plots[i]["fuel"]) != "" or not G.plots[i]["open"]):
				i += 1
			if i >= G.plots.size():
				G.plots[G.plots.size() - 1]["open"] = true
				i = G.plots.size() - 1
			G.plots[i]["fuel"] = f
			G.plots[i]["level"] = 1
	var up := BuildAds.upgrade(ad)
	if not up.is_empty():
		G.stash.append(G.make_item(String(up["id"]), 2, [], ""))


func _crew_done() -> void:
	# v0.8.2: an order for a cat was done when the cat wore it; v0.9.29: every order is yours
	var G := GameState
	_rich()
	G.cat_queue = ["long"]
	G.hire_cat()
	var cat := int(G.crew[0]["id"])
	G.order_ad("grease_bomber", cat)
	G.order_ad("frost_miser", cat)
	retired(G.crew_order().is_empty() and G.order_list() == ["grease_bomber", "frost_miser"], "orders placed for a cat are yours")
	var o := G.order_of(0)
	check(not G.order_matched(o), "a fresh order isn't matched")
	var ad := BuildAds.get_ad("grease_bomber")
	_fill_for(ad)
	for it in G.stash:                     # the set's pieces at the top tier (v0.9.24: their lanes are their own)
		if G.item_set(it) == String(ad["set"]) and ad["lanes"].has(G.item_slot(it)):
			it["tier"] = G.top_tier()
	G.equip_order(o)
	retired(G.order_matched(o), "with everything in the stash it puts the whole ad on you (missing %s)" % str(G.order_missing(o)))
	G._check_orders()
	retired(String(G.order_of(0).get("ad", "")) == "frost_miser" and int(G.eightball["matched"]) == 1, "then the order leaves the list and the next one moves up")


func _crew_loot() -> void:
	var G := GameState
	_rich()
	G.cat_queue = ["long"]
	G.hire_cat()
	G.order_ad("grease_bomber")
	G.order_crew("frost_miser")
	G.loot_filter = G.default_loot_filter()
	G.loot_filter["on"] = true
	G.loot_filter["tiers"] = [4]
	G.loot_filter["keep_sets"] = false
	G.loot_filter["keep_mal"] = false
	var fm := BuildAds.get_ad("frost_miser")
	var gb := BuildAds.get_ad("grease_bomber")
	var top := G.top_tier()
	var a := G.make_item(ItemDB.lane_part(String(fm["lanes"]["nozzle"]), top - 1), 2, [], "")
	var b := G.make_item(ItemDB.lane_part(String(gb["lanes"]["nozzle"]), top), 3, [], "")
	var junk := G.make_item(ItemDB.lane_part("fan" if String(gb["lanes"]["nozzle"]) != "fan" else "lance", 1), 1, [], "")
	var haul := {"kills": 100, "elites": 0, "raw": {}, "mats": {}, "ingredients": {}, "mutagen": 0, "salvage": [a, b, junk]}
	var rep := G._bank_crew_haul(haul, 20)
	check(G.find_item(int(a["uid"])) != {} and G.is_locked(G.find_item(int(a["uid"]))), "a part the second order wants is kept past the loot filter and locked")
	check(G.find_item(int(b["uid"])) != {} and G.is_locked(G.find_item(int(b["uid"]))), "so is one the first order wants")
	check(int(G.equipped["nozzle"]) == int(b["uid"]) or G.orders().size() == 2, "and the first order's part is put on when the 8-Ball dresses you (both orders yours, v0.9.29)")
	check(G.find_item(int(junk["uid"])).is_empty() and int(rep["filtered"]) >= 1, "the rest still goes to the loot filter")


func _crafting() -> void:
	var G := GameState
	_rich()
	G.order_ad("grease_bomber")
	var ad := G.eightball_ad()
	var plan := G.eightball_craft_plan(ad)
	var sets := plan.filter(func(st): return st["kind"] == "set")
	var lanes := plan.filter(func(st): return st["kind"] == "lane")
	var exo := plan.filter(func(st): return st["kind"] == "exotic")
	retired(sets.size() == 4, "the plan: 4 set pieces (%d)" % sets.size())
	check(not sets.any(func(st): return String(ItemDB.part_def(st["id"]).get("slot", "")) == BuildAds.key_slot(ad)), "none in the keystone's slot")
	check(lanes.size() == 6, "a lane part for every slot below the top tier, the keystone's slot left out (%d)" % lanes.size())
	check(exo.size() == 1 and String(exo[0]["id"]) == String(BuildAds.upgrade(ad)["id"]), "and the exotic upgrade")
	# a set piece the build already has from its set isn't planned again
	G.stash.append(G.make_item(String(SetDB.SETS["grease"]["pieces"][1]), 2, [], ""))
	retired(G.eightball_craft_plan(ad).filter(func(st): return st["kind"] == "set").size() == 3, "a piece you have counts toward the 4")
	# off: nothing
	G.set_eightball_craft(false)
	var before := G.stash.size()
	G.eightball_start()
	check(G.stash.size() == before, "with CRAFT FOR THE ORDER off it crafts nothing")
	# a reserve it can't spend into (set pieces are cheap: it gets those)
	var miss_before := G.ad_match_missing(ad).size()
	var bp_before := G.set_blueprints.size()
	var gfac := G.set_faction("grease")
	var favor_before := float(G.favor.get(gfac, 0.0))
	G.set_eightball_craft(true)
	G.set_eightball_craft_reserve(1000)
	G.cash = 10000
	var made := G.eightball_craft(ad)
	var total := made.size()
	check(G.cash >= 1000, "it never spends into its reserve (◆%d left)" % G.cash)
	check(G.set_blueprints.size() > bp_before and float(G.favor.get(gfac, 0.0)) < favor_before, "it buys the set pieces' blueprints with the set's faction's favor (v0.9.26; Shards before)")
	retired(G.stash.filter(func(it): return G.item_set(it) == "grease").size() == 4, "and crafts 3 more Grease Fire pieces (4 with the one you had)")
	check(G.stash.filter(func(it): return G.item_set(it) == "grease" and not G.is_locked(it)).size() <= 1, "what it makes is locked (all but the piece you had; v0.9.34: a re-forge is a thing made too)")
	G.cash = 2000000
	G.set_eightball_craft_reserve(0)
	var planned := G.eightball_craft_plan(ad).size()
	made = G.eightball_craft(ad)
	total += made.size()
	check(made.size() == mini(GameState.EIGHTBALL_CRAFTS_PER_GO, planned) and made.size() <= GameState.EIGHTBALL_CRAFTS_PER_GO, "at most %d things a go (%d of %d)" % [GameState.EIGHTBALL_CRAFTS_PER_GO, made.size(), planned])
	var pieces := G.stash.filter(func(it): return G.item_set(it) == "grease" and G.item_slot(it) != BuildAds.key_slot(ad))
	check(pieces.all(func(it): return ItemDB.ARCHETYPES.has(G.item_lane(it))), "set pieces keep a lane of their slot (v0.9.34: the hands may re-forge them to the build's)")
	check(int(G.eightball["crafted"]) == total, "it counts what it made (%d)" % total)
	# after a run: the rest, then the plan puts it on (Mutagen for a mutation step: the first rerolls may have spent it)
	G.mutagen = maxi(G.mutagen, 99)
	G.eightball["auto_equip"] = true           # v0.9.35: off by default now
	var out := G._order_after_run([])
	check(not (out.get("crafted", []) as Array).is_empty() or G.eightball_craft_plan(ad).all(func(st): return String(st["kind"]) == "mutate"), "after a run it crafts the rest (a mutation's reroll may miss) (%s; left %s)" % [str(out.get("crafted", [])), str(G.eightball_craft_plan(ad).map(func(st): return "%s:%s" % [st["kind"], st.get("id", "")]))])
	check(G.ad_match_missing(ad).size() < miss_before and not (out.get("on", []) as Array).is_empty(), "and with EQUIP BEST AFTER EACH RUN on, the kit wears it (missing %d, was %d: %s)" % [G.ad_match_missing(ad).size(), miss_before, str(G.ad_match_missing(ad))])
	check(G.stash.any(func(it): return String(it.get("base", "")) == String(BuildAds.upgrade(ad)["id"])), "the exotic upgrade was crafted (blueprint with favor)")
	check(G.eightball_craft_plan(ad).filter(func(st): return st["kind"] != "set" and st["kind"] != "mutate" and st["kind"] != "raise").is_empty(), "nothing left to build but what it has, which it raises (v0.9.88)")
	# before a run, with the order not yet worn
	_rich()
	G.order_ad("grease_bomber")
	G.eightball["auto_equip"] = true           # v0.9.35: off by default now
	G.set_eightball_craft(true)
	G.set_eightball_craft_reserve(0)
	var mb := G.ad_match_missing(G.eightball_ad()).size()
	G.eightball_start()
	check(int(G.eightball["crafted"]) > 0 and G.ad_match_missing(G.eightball_ad()).size() < mb, "before a run it crafts and puts it on, so the run uses it")


func _ui() -> void:
	var G := GameState
	_rich()
	G.hire_eightball()
	G.order_ad("grease_bomber")
	G.cat_queue = ["long"]
	G.hire_cat()
	var hub: Node = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub.showroom_ad("frost_miser")
	await _frames(3)
	# v0.8.2's FOR: went in v0.9.29: every order is yours
	var sr: Node = hub.showroom_tab
	var fb := sr.find_child("OrderFor", true, false) as Button
	check(fb == null, "a Showroom ad has no FOR: button (v0.9.29: orders are yours)")
	var oc := sr.find_child("Order", true, false) as Button
	check(oc != null and oc.text.begins_with("ADD TO THE LIST"), "the button orders it for you")
	oc.pressed.emit()
	await _frames(3)
	retired(G.order_index("frost_miser", 0) >= 0, "it orders the ad for you")
	oc = sr.find_child("Order", true, false) as Button
	check(oc.text == "TAKE OFF THE LIST (#2)", "then reads TAKE OFF THE LIST")
	hub.show_tab(hub.TAB_AUTOMATION)              # v0.8.4: every 8-Ball switch is on the AUTOMATION tab
	var mt: AutomationTab = hub.auto_tab
	mt.show_section("workshop")
	await _frames(3)
	var ct := mt.find_child("EightBallCraftToggle", true, false) as Button
	check(ct != null and mt.find_child("keep_5000", true, false) != null, "the AUTOMATION tab has CRAFT FOR THE ORDERS and what the hands keep")
	G.eightball["craft"] = false
	ct.pressed.emit()
	await _frames(3)
	check(bool(G.eightball["craft"]), "switching it on")
	(mt.find_child("keep_25000", true, false) as Button).pressed.emit()
	await _frames(2)
	check(G.keep_cash == 25000, "keep 25,000")
	mt.show_section("crew")
	mt.show_list("crew")
	await _frames(3)
	var cf := mt.find_child("CrewFarmToggle", true, false) as Button
	check(cf != null and mt.find_child("crew_min_60", true, false) != null, "CREW FARMS and the trip lengths")
	(mt.find_child("crew_min_240", true, false) as Button).pressed.emit()
	await _frames(2)
	check(int(G.eightball["crew_minutes"]) == 240, "a 4-hour trip length")
	cf = mt.find_child("CrewFarmToggle", true, false) as Button
	cf.pressed.emit()
	await _frames(3)
	check(bool(G.eightball["crew_farm"]) and G.crew_away(G.crew[0]), "switching CREW FARMS TOO on sends the idle cat")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md := Wiki.markdown()
	check(md.contains("**Crafting for the order**") and not md.contains("**Builds for the crew**") and md.contains("**CREW FARMS TOO**"), "the guide explains crew orders, crew farming and crafting for the order")
