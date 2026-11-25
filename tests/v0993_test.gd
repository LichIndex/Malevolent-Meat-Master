extends Node
## v0.9.93: Harry Berries for the first time a build is finished, and the leftovers pass over the GUI's and the guide's text.

const TEST_SAVE := "user://v0993_test_save.json"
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
	check(Balance.FINISH_BERRIES == 15, "a first finish pays 15 Harry Berries")
	check(G.berries() == 0 and G.legacy.is_empty(), "a new game holds no Berries")
	G.finished_cards = []
	G._build_finished(ad, "")
	check(G.berries() == 15, "the first time a build is finished: 15 Berries in hand (%d)" % G.berries())
	check(G.finished_cards.size() == 1 and int(G.finished_cards[0].get("berries", 0)) == 15, "the card carries them")
	check(G.spicy_level() == 0 and G.first_truck(), "no truck has been sold: Spicy Level 0, and the first truck is still the first")
	G._build_finished(ad, "")
	check(G.berries() == 15, "finished twice on one truck pays once")
	var ad2 := BuildAds.get_ad("grease_thermite")
	G._build_finished(ad2, "")
	check(G.berries() == 30, "another build pays its own 15 (%d)" % G.berries())
	# the Emporium is open with Berries in hand and takes them
	var line := ""
	for id in PrestigeDB.LINES:
		line = String(id)
		break
	var before: int = G.berries()
	check(G.buy_shop(line) and G.berries() < before and G.shop_level(line) == 1, "the Emporium sells a line for them before any truck is sold")
	var after_buy: int = G.berries()
	G.autosave = true
	G.save_game()
	G.load_game()
	G.autosave = false
	check(G.berries() == after_buy and G.shop_level(line) == 1 and G.builds_finished() == 2, "kept in the save")
	var held: int = G.berries()
	# across a New Truck: the Berries stay, the same build pays nothing more
	G.stats["best_threat"] = 31
	for d in WorldDB.DESTINATIONS:
		G.best_threat_at[d] = 0
	G.best_threat_at["outskirts"] = 31
	var pay: int = int(G.berries_now()["total"])
	check(G.can_new_truck() and G.new_truck(), "the truck is sold")
	check(G.berries() == held + pay and G.spicy_level() == 1, "the Berries from finishing cross with the truck's own (%d + %d = %d)" % [held, pay, G.berries()])
	var now_b: int = G.berries()
	G.hire_eightball()
	G.set_eightball(true)
	G.order_ad(AD)
	G.finished_cards = []
	G._build_finished(ad, "")
	check(G.berries() == now_b and G.finished_cards.size() == 1 and int(G.finished_cards[0].get("berries", 0)) == 0, "finished again on the next truck: the card comes, no Berries")
	var ad3 := BuildAds.get_ad(String(BuildAds.ADS[BuildAds.ADS.size() - 1]["id"]))
	if String(ad3["id"]) == AD or String(ad3["id"]) == "grease_thermite":
		ad3 = BuildAds.get_ad(String(BuildAds.ADS[0]["id"]))
	G._build_finished(ad3, "")
	check(G.berries() == now_b + 15, "a build never finished before still pays on a later truck")
	# the finished card says so
	G.new_game()
	G.legacy = {}
	var hub = load("res://scenes/hub.tscn").instantiate() if ResourceLoader.exists("res://scenes/hub.tscn") else null
	if hub != null:
		add_child(hub)
		await get_tree().process_frame
		G.finished_cards = [{"product": "Oven Mitts", "hours": 9.5, "best": 31, "runs": 140, "next": "", "berries": 15}]
		hub._show_finished()
		await get_tree().process_frame
		var fb = _find(hub, "FinishedBerries")
		check(fb != null and String(fb.text).contains("+15 HARRY BERRIES"), "the MY BUILD IS FINISHED card names the Berries")
		var cl = _find(hub, "FinishedClose")
		if cl != null:
			cl.pressed.emit()
		await get_tree().process_frame
		G.finished_cards = [{"product": "Oven Mitts", "hours": 9.5, "best": 31, "runs": 140, "next": "", "berries": 0}]
		hub._show_finished()
		await get_tree().process_frame
		check(_find(hub, "FinishedCard") != null and _find(hub, "FinishedBerries") == null, "a second finish's card has no Berries line")
		hub.queue_free()
		await get_tree().process_frame
	# the guide and the GUI: nothing left of what is gone
	var md := ""
	for p in Wiki.pages():
		md += String(p["md"]) + "\n"
	check(md.contains("A finished build pays too") and md.contains("15 Harry Berries"), "the guide has the Berries for a finish")
	check(md.contains("exotic material, the slot's T4 material, and (v0.9.91) %d trophies and %d of the place material" % [int(RecipeDB.EXOTIC[0]), int(RecipeDB.EXOTIC[1])]), "the guide's exotic recipe has its trophies and turf material")
	for gone in ["Malevolent T4 and T5 parts you wear", "farming parts", "part luck", "It drops **Flux**", "meat and parts are lost", "(a build for a cat)", "CRAFT FOR THE ORDER** on", "(2, 3 or 4: each turns on", "**FORGE UP** (v0.9.34", "rolls rarity", "EQUIP BEST: ITS ORDER", "Mutants with only health"]:
		check(not md.contains(gone), "the guide no longer says: %s" % gone)
	var ui := ""
	for f in DirAccess.get_files_at("res://scripts/ui"):
		if f.ends_with(".gd"):
			ui += FileAccess.get_file_as_string("res://scripts/ui/" + f)
	for gone2 in ["Malevolent T4 and T5 parts", "IT PAYS FLUX", "DROPS ONLY; A REROLL", "THE THIRD ADDS SHARDS", "IT WAS SHARDS", "AFFIXES TO HUNT", "trades up", "RUN LOOT"]:
		check(not ui.contains(gone2), "no panel says: %s" % gone2)
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0993_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
