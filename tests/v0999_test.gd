extends Node
## v0.9.99: the Flamethrower Status sheet as a rail and cards (the status sheet survey).

const TEST_SAVE := "user://v0999_test_save.json"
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


func _texts(n: Node) -> String:
	var t := ""
	for l in n.find_children("*", "Label", true, false):
		t += (l as Label).text + "\n"
	return t


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	G.new_game()
	check(FlamethrowerStatus.columns_for(826.0) == 2 and FlamethrowerStatus.columns_for(1466.0) == 3 and FlamethrowerStatus.columns_for(2106.0) == 4 and FlamethrowerStatus.columns_for(5000.0) == 4 and FlamethrowerStatus.columns_for(300.0) == 1,
		"two columns of cards at 1280 wide, three at 1920, four at 2560 and no more")
	var kits: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/v0986_kits.json"))
	var lab = load("res://dev/balance_lab.gd").new()
	lab._setup_state(kits[kits.keys()[0]]["job"])
	lab.free()
	G.legacy = G._sanitize_legacy({"level": 2})
	var bought := 0
	for id in PrestigeDB.ids("gun"):
		if bought < 4:
			G.legacy["shop"][id] = 1
			bought += 1
	G._rev += 1
	var st: FlamethrowerStatus = load("res://scenes/ui/flamethrower_status.tscn").instantiate()
	add_child(st)
	st.open()
	for i in 4:
		await get_tree().process_frame
	var lo: Dictionary = G.compute_loadout()
	# the rail
	check(st.heads.get_child_count() == 5, "five headline numbers")
	var hv := ""
	for l in st.heads.get_node("HeadHolds").find_children("Value", "Label", true, false):
		hv = (l as Label).text
	check(hv == String.num(G.holds_for(lo, G.destination), 1).trim_suffix(".0") and hv.to_float() > 5.0, "the score is one of them: HOLDS THREAT %s" % hv)
	var pv := ""
	for l in st.heads.get_node("HeadPeakDps").find_children("Value", "Label", true, false):
		pv = (l as Label).text
	check(pv == UITheme.grouped(int(lo["peak_dps"])), "and peak DPS (%s)" % pv)
	check(st.part_list.get_child_count() == ItemDB.SLOTS.size(), "seven parts in the rail")
	var bars := st.part_list.find_children("Roll", "PixelBar", true, false)
	var n_aff := 0
	for slot in ItemDB.SLOTS:
		n_aff += (G.find_item(int(G.equipped[slot])).get("affixes", []) as Array).size()
	check(bars.size() == n_aff and n_aff >= 14, "an affix a line, each with its roll's bar (%d)" % bars.size())
	var b0 := bars[0] as PixelBar
	check(b0.value > 0.0 and b0.value <= 100.0 and b0.tooltip_text.contains("75%"), "the bar is the roll, of a hundred (%d)" % int(b0.value))
	# the cards, by where an effect comes from
	var names := []
	for c in st.cards:
		names.append(String((c["node"] as Node).name))
	for want in ["CardExotic", "CardKeystone", "CardLanes", "CardBehaviors", "CardCore", "CardTank1", "CardAffixes", "CardBerries", "CardArmor"]:
		check(names.has(want), "a card: %s" % want)
	var has_set := false
	for nm in names:
		if String(nm).begins_with("CardSet_"):
			has_set = true
	check(has_set, "and the set's own")
	var berries: Node = null
	for c in st.cards:
		if String((c["node"] as Node).name) == "CardBerries":
			berries = c["node"]
	check(berries.find_children("*", "Label", true, false).size() == 1 + 4 + 1, "the Emporium's lines: a line each (4 bought)")
	var every := true
	for c in st.cards:
		if (c["node"] as Node).get_parent() == null or not st.cols_box.is_ancestor_of(c["node"]):
			every = false
	check(every and st.ncols >= 1 and st.cols_box.get_child_count() == st.ncols, "every card is in one of the %d columns" % st.ncols)
	var all := _texts(st)
	check(all.contains("HOLDS THREAT") and all.contains("FLOW & HEAT") and all.contains("AFFIX TOTALS") and all.contains("ON THIS ONE:"), "the sheet's words are there")
	check(FlamethrowerStatus._sentence("kills explode") == "Kills explode." and FlamethrowerStatus._sentence("Done.") == "Done.", "a sentence gets its capital and its full stop")
	# opened again: nothing doubled
	var n0 := st.cards.size()
	st.open()
	await get_tree().process_frame
	check(st.cards.size() == n0 and st.heads.get_child_count() == 5 and st.part_list.get_child_count() == ItemDB.SLOTS.size(), "opened again: the same cards, nothing doubled")
	# a run's own loadout, as the pause menu passes it
	st.open(lo)
	await get_tree().process_frame
	check(st.cards.size() == n0, "the same sheet from a run's loadout")
	st.queue_free()
	await get_tree().process_frame
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("v0999_test: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
