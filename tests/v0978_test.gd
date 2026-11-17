extends Node
## v0.9.78: the stash list's tier and quality drop-downs are in order, with T4 & BELOW; the Refine tab shows the
## same tier list (it stopped at T4).
##   godot --headless --path . res://tests/v0978_test.tscn

var passed := 0
var failed := 0
var G
var tab: LoadoutTab


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _tiers(label: String) -> Array:
	tab._tier_i = LoadoutTab.TIER_NAMES.find(label)
	tab._refresh_stash()
	var out := {}
	for it in G.stash:
		if tab._item_matches_filter(it):
			out[G.item_tier(it)] = true
	var k := out.keys()
	k.sort()
	return k


func _quals(label: String) -> Array:
	tab._qual_i = LoadoutTab.QUAL_NAMES.find(label)
	tab._refresh_stash()
	var out := {}
	for it in G.stash:
		if tab._item_matches_filter(it):
			out[int(it["quality"])] = true
	var k := out.keys()
	k.sort()
	return k


func _ready() -> void:
	G = GameState
	G.save_path = "user://v0978_test_save.json"
	G.autosave = false
	G.new_game()
	G.stash.clear()
	var lanes: Array = ItemDB.ARCHETYPES.keys()
	for t in range(1, 6):
		for q in range(0, 5):
			G.stash.append(G.make_item(ItemDB.lane_part(lanes[t % lanes.size()], t), q, [], ""))
	check(LoadoutTab.TIER_NAMES == ["ANY TIER", "T0", "T1", "T2", "T3", "T4", "T5", "T2 & BELOW", "T3 & BELOW", "T4 & BELOW", "T3 & UP", "T4 & UP"],
		"the tier list in order: the tiers, then & BELOW, then & UP")
	check(LoadoutTab.TIER_SETS.size() == LoadoutTab.TIER_NAMES.size() and LoadoutTab.QUAL_SETS.size() == LoadoutTab.QUAL_NAMES.size(), "a set of tiers (and qualities) for every name")
	for i in range(1, 7):
		check(LoadoutTab.TIER_SETS[i] == [i - 1] and LoadoutTab.TIER_NAMES[i] == "T%d" % (i - 1), "T%d is T%d" % [i - 1, i - 1])
	tab = LoadoutTab.new()
	tab.size = Vector2(1000, 600)
	add_child(tab)
	await get_tree().process_frame
	check(tab._tier.item_count == 12 and tab._tier.get_item_text(9) == "T4 & BELOW" and tab._tier.get_item_text(6) == "T5", "the drop-down offers them so")
	check(_tiers("ANY TIER") == [1, 2, 3, 4, 5], "(the stash has T1 to T5 parts)")
	check(_tiers("T4 & BELOW") == [1, 2, 3, 4], "T4 & BELOW: everything but T5")
	check(_tiers("T3 & BELOW") == [1, 2, 3] and _tiers("T2 & BELOW") == [1, 2], "T3 & BELOW, T2 & BELOW")
	check(_tiers("T3 & UP") == [3, 4, 5] and _tiers("T4 & UP") == [4, 5], "T3 & UP, T4 & UP")
	check(_tiers("T5") == [5] and _tiers("T4") == [4] and _tiers("T1") == [1], "single tiers")
	tab._tier_i = 0
	check(LoadoutTab.QUAL_NAMES == ["ANY QUALITY", "JUNK", "SCAVENGED", "TUNED", "MUTATED", "MALEVOLENT", "SCAVENGED & BELOW", "TUNED & BELOW", "MUTATED & BELOW", "TUNED & UP", "MUTATED & UP"],
		"the quality list in order too")
	check(_quals("MUTATED & BELOW") == [0, 1, 2, 3] and _quals("TUNED & BELOW") == [0, 1, 2] and _quals("SCAVENGED & BELOW") == [0, 1], "MUTATED & BELOW (everything but Malevolent), TUNED & BELOW, SCAVENGED & BELOW")
	check(_quals("TUNED & UP") == [2, 3, 4] and _quals("MUTATED & UP") == [3, 4] and _quals("MALEVOLENT") == [4], "TUNED & UP, MUTATED & UP, MALEVOLENT")
	tab._qual_i = 0
	# SCRAP SHOWN goes by what is shown: T4 & BELOW leaves the T5 parts
	tab._tier_i = LoadoutTab.TIER_NAMES.find("T4 & BELOW")
	tab._refresh_stash()
	var t5: int = G.stash.filter(func(it): return G.item_tier(it) == 5).size()
	check(t5 == 5 and G.stash.filter(func(it): return tab._item_matches_filter(it)).size() == 20, "T4 & BELOW shows 20 of the 25 parts, none of the 5 T5")
	tab.queue_free()
	# the Refine tab has the same list
	check(RefineTab.TIER_NAMES == LoadoutTab.TIER_NAMES and RefineTab.TIER_SETS == LoadoutTab.TIER_SETS and RefineTab.TIER_NAMES.has("T5"), "the Refine tab shows the same tier list (it stopped at T4)")
	var rt := RefineTab.new()
	check(rt != null and RefineTab.TIER_SETS[RefineTab.TIER_NAMES.find("T4 & BELOW")] == [0, 1, 2, 3, 4], "and its T4 & BELOW is T0 to T4")
	rt.free()
	await get_tree().process_frame
	print("\nv0.9.78 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
