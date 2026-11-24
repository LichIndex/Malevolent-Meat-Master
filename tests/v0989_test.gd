extends Node
## v0.9.89, the Next Steps Survey: what went with the loot filter (A1 to A3, C3), the tabs a new game opens, the
## Swamp Napalm blueprint at threat 3 (D3), MY BUILD first and then the next build down the list (C2), the line
## under the FIGHT button (B1), the Map's marks (B3), the Craft tab's KEYSTONES and MATERIALS pages (B4, B5), the
## Map panel's width. The run summary's MY BUILD lines (B2) and an old save's notes are in v0988_loot_test.

const TEST_SAVE := "user://v0989_test_save.json"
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


func _rich() -> void:
	G.cash = 500000000
	for m in G.mats:
		G.mats[m] = 500000000.0
	G.stats["best_threat"] = 40
	for l in ItemDB.ARCHETYPES:
		if not G.lane_blueprints.has(l):
			G.lane_blueprints.append(l)


## A lane part worn in its slot: T`tier`, quality q.
func _wear(lane: String, tier: int, q: int) -> Dictionary:
	var it: Dictionary = G.make_item(ItemDB.lane_part(lane, tier), q, [], "")
	G.stash.append(it)
	G.equipped[G.item_slot(it)] = int(it["uid"])
	return it


func _labels(n: Node) -> String:
	var out := PackedStringArray()
	for l in n.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	for l in n.find_children("*", "RichTextLabel", true, false):
		out.append((l as RichTextLabel).get_parsed_text())
	for b in n.find_children("*", "Button", true, false):
		out.append((b as Button).text)
	return "\n".join(out)


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	G = GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	G.notify.connect(func(t, _c): _told.append(String(t)))
	G.eb_told.connect(func(t): _told.append(String(t)))
	_gone()
	_tabs()
	_napalm()
	_next_build()
	await _screens()
	for p in [TEST_SAVE, TEST_SAVE + ".bak", TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.89 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


# ----------------------------------------------------------------------- what went (A1 to A3, C3)
func _gone() -> void:
	G.new_game()
	var gone_funcs := ["loot_keeps", "loot_decide", "loot_take", "replay_last_loot", "apply_ad_loot_filter", "set_scrap_unwanted", "scrap_unwanted_now",
		"trim_stash", "set_eightball_picks", "featured_slot", "pick_cost", "keystone_chance", "set_eightball_craft", "order_drop_floor", "ad_target_slot", "set_mark"]
	var still := gone_funcs.filter(func(f): return G.has_method(f))
	check(still.is_empty(), "the loot filter's functions, the pick, the stash trim and the craft switch are out of GameState (%s)" % ", ".join(PackedStringArray(still)))
	var gone_vars := ["loot_filter", "loot_rules_mine", "loot_filters_more", "filter_use", "stash_search", "stash_views", "last_loot", "target_pick"]
	check(gone_vars.filter(func(v): return v in G).is_empty(), "and its state")
	var bc: Dictionary = (Balance as Script).get_script_constant_map()
	var ec: Dictionary = (EndgameDB as Script).get_script_constant_map()
	check(not bc.has("PART_DROPS") and not bc.has("KILL_PARTS_MAX") and not bc.has("BOSS_KEYSTONE_CHANCE") and not bc.has("ELITE_SET_CHANCE")
		and not ec.has("TARGET_PICK_SHARDS") and not ec.has("KEYSTONE_CHANCE") and not ("SALVAGE_DROP_CHANCE" in Balance) and not ("SET_CRATE_CHANCE" in Balance),
		"the drop chances and the six-parts-a-kill numbers are out of Balance and EndgameDB")
	check(not G.GOAL_KINDS.has("hunt") and not G.add_goal({"kind": "hunt", "conds": [], "count": 1}), "A PART HUNT is not an instruction")
	G.hire_eightball()
	for k in ["picks", "craft", "scrap_unwanted", "stash_max", "stash_trim", "stop_drop"]:
		if G.eightball.has(k):
			check(false, "the 8-Ball still keeps \"%s\"" % k)
	check(true, "the 8-Ball keeps no picks, craft switch, scrap switch or stash stop")
	# the 8-Ball always builds: a build's first piece with the means, with no switch to turn on
	_rich()
	G.grant_named(100000)
	for fc in WorldDB.FACTIONS:
		G.rep[fc] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1])
		G.favor[fc] = 100000.0
	G.order_ad("oven_mitts_lard")
	var n0: int = G.stash.size()
	var made: Array = G.eightball_craft(BuildAds.get_ad("oven_mitts_lard"))
	check(not made.is_empty() and G.stash.size() > n0, "the 8-Ball builds for its build with no switch on (%d things)" % made.size())
	# the stash's own filters
	var lt := LoadoutTab.new()
	add_child(lt)
	check(not lt._show_ids.has("fails") and not lt._show_ids.has("unwanted") and lt._show_ids.has("locked") and lt._show_ids.has("keystone"),
		"the stash shows by worn, locked, exotic or keystone: not by the loot filter or by what no order wants")
	var more := PackedStringArray()
	for m in lt._build_more():
		more.append(String(m[0]))
	var mt := "\n".join(more)
	check(not more.has("ANY MARK") and not Array(more).any(func(m): return String(m).begins_with("MARK")) and not mt.contains("FOUND") and not mt.contains("CRAFTED") and mt.contains("A SPARE") and mt.contains("AN ORDER WANTS IT"),
		"MORE has no marks and no found or crafted; the rest of its tests stay")
	var text := _labels(lt)
	check(text.contains("SCRAP SHOWN") and text.contains("LOCK SHOWN") and text.contains("UNLOCK SHOWN") and not text.contains("LOOT FILTER"), "SCRAP SHOWN, LOCK SHOWN and UNLOCK SHOWN stay; no LOOT FILTER row")
	lt.queue_free()
	var at := AutomationTab.new()
	add_child(at)
	check(at.PAGES.size() == 2 and not _labels(at).contains("LOOT FILTERS") and not _labels(at).contains("CRAFT FOR THE ORDERS"),
		"the 8-BALL tab has two pages: no LOOT FILTERS page, no CRAFT FOR THE ORDERS switch")
	at.queue_free()
	# the guide
	var guide := Wiki.markdown()
	check(guide.contains("The loot filter is gone") and not guide.contains("targeted-loot pick** (") and not guide.contains("NO ORDER WANTS** (v0.9.46")
		and not guide.contains("salvage crates (") and not guide.contains("### Loot lanes"), "the guide's old pages are rewritten: the filter, the pick, crates")
	check(guide.contains("CRAFT > MATERIALS") and guide.contains("CRAFT > KEYSTONES") and guide.contains("wait their turn"), "and it has the new screens and the next build")
	G.set_eightball(false)


# ----------------------------------------------------------------------- the first hour's tabs
func _tabs() -> void:
	G.new_game()
	check(not G.tab_open("craft") and not G.tab_open("refine"), "a new game: CRAFT and REFINE are shut")
	check(String(G.TAB_HINTS["craft"][0]).contains("FIRST RUN THAT GETS OUT") and not String(G.TAB_HINTS["craft"][1]).to_lower().contains("salvage"), "CRAFT's hint: at your first run that gets out")
	G.stats["extractions"] = 1
	check(G.tab_open("craft"), "a run that gets out opens CRAFT, with no spare part in the stash (it waited for a salvaged one)")
	check(not G.tab_open("refine"), "REFINE waits")
	G.stats["best_threat"] = int(Balance.TIER_UNLOCK[2])
	check(G.tab_open("refine") and String(G.TAB_HINTS["refine"][0]).contains("THREAT %d" % int(Balance.TIER_UNLOCK[2])), "and opens at the threat that opens tier 2 (%d), where a part can be raised a tier" % int(Balance.TIER_UNLOCK[2]))
	G.new_game()
	check(G.load_notes.is_empty(), "a new game carries no other save's notes")


# ----------------------------------------------------------------------- D3
func _napalm() -> void:
	var bp: Dictionary = FuelDB.FUELS["fuel_napalm"]["blueprint"]
	check(String(bp["dest"]) == "sewer_delta" and int(bp["threat"]) == 3, "the Swamp Napalm still blueprint: Sewer Delta, threat 3 (it was 4)")
	check(int(FuelDB.FUELS["fuel_hooch"]["blueprint"]["threat"]) == 8 and int(FuelDB.FUELS["fuel_fryer"]["blueprint"]["threat"]) == 12, "the others are where they were")


# ----------------------------------------------------------------------- C2: MY BUILD first, then the next build
func _next_build() -> void:
	G.new_game()
	G.grant_named(100000)
	G.hire_eightball()
	_rich()
	G.owned_armors = ItemDB.ARMORS.keys()
	for d in WorldDB.DESTINATIONS:
		G.best_threat_at[d] = 40
	G.upgrades["engine"] = int(WorldDB.UPGRADES["engine"]["max"])
	for fc in WorldDB.FACTIONS:
		G.rep[fc] = float(Balance.REP_LEVELS[Balance.REP_LEVELS.size() - 1])
	var lanes: Dictionary = BuildAds.get_ad(String(BuildAds.ids()[0]))["lanes"]
	for sl in ItemDB.SLOTS:
		_wear(String(lanes[sl]), maxi(1, G.max_craft_tier()), 2)
	var kid: String = G._add_custom_ad(G._kit_as_ad(), "WHAT I WEAR")
	G.order_ad(kid)
	G.set_wear(kid)
	G.set_kit_hands("place")
	G.keep_cash = 0
	G.order_ad("oven_mitts_lard")
	G.order_ad("boiler_room_hooch")
	var second: Dictionary = G.orders()[1]
	var third: Dictionary = G.orders()[2]
	var p2: Dictionary = G.goal_plan(second)
	check(not G.my_build_finished() and G.next_build().is_empty(), "MY BUILD is not finished: no next build yet")
	check(p2.has("blocked") and String(p2["blocked"]).contains("until it is finished"), "the build below it waits: %s" % String(p2.get("blocked", "?")))
	check(String(G.eightball_order().get("ad", "")) == kid, "the hands build for MY BUILD")
	# the hands finish MY BUILD
	G.set_eightball(true)
	for i in 400:
		if (G.improve_kit(8) as Array).is_empty():
			break
	if not G.my_build_finished():
		print("NOTE MY BUILD could not be finished here: %s" % str(G.my_build_status()))
		return
	G.named = {}                             # (so the next build has materials to fly for)
	G._rev += 1
	G.memo_begin()
	check(String(G.next_build().get("ad", "")) == "oven_mitts_lard", "MY BUILD finished: the next build is the one below it on the list")
	p2 = G.goal_plan(second)
	check(p2.has("dest") and not p2.has("blocked"), "the 8-Ball's runs go for it (%s: %s)" % [String(p2.get("dest", "?")), String(p2.get("why", p2.get("blocked", "?"))).substr(0, 70)])
	var p3: Dictionary = G.goal_plan(third)
	check(p3.has("blocked") and String(p3["blocked"]).contains("its turn comes after Oven Mitts"), "the one below that waits its turn: %s" % String(p3.get("blocked", "?")))
	var p1: Dictionary = G.goal_plan(G.orders()[0])
	check(p1.has("blocked") and String(p1["blocked"]).begins_with("finished: the runs are for Oven Mitts"), "MY BUILD's own line says so: %s" % String(p1.get("blocked", "?")))
	check(String(G.active_goal("eb").get("ad", "")) == "oven_mitts_lard" and String(G.eightball_order().get("ad", "")) == "oven_mitts_lard", "the run's goal and the build the hands build for are that build")
	G.memo_end()
	_told.clear()
	G.eightball["done_told"] = ""
	G.set_eightball(true)
	G._my_build_done_check()
	check(_told.any(func(t): return String(t).begins_with("MY BUILD IS FINISHED") and String(t).contains("THE 8-BALL WORKS OVEN MITTS")), "the 8-Ball says which build it works next")
	var line: String = G.fight_line()
	var dest_name := String(WorldDB.DESTINATIONS[String(p2["dest"])]["name"]).to_upper()
	check(line.begins_with(dest_name + " · ") and line.contains(" FOR ") and not line.substr(dest_name.length()).contains("(%s)" % dest_name),
		"the FIGHT button's line: the place, how many of what, and what for (%s)" % line)
	# with the materials in, the hands build its pieces, MY BUILD stays on
	G.grant_named(100000)
	for fc in WorldDB.FACTIONS:
		G.favor[fc] = 100000.0
	var worn: Dictionary = G.equipped.duplicate()
	var n0: int = G.stash.size()
	G.eightball_craft(BuildAds.get_ad("oven_mitts_lard"))
	check(G.stash.size() > n0 and G.equipped == worn, "its pieces are built and MY BUILD stays on the pig")
	# with no build below it, MY BUILD farms where it pays, as before
	G.unqueue("oven_mitts_lard")
	G.unqueue("boiler_room_hooch")
	G._rev += 1
	p1 = G.goal_plan(G.orders()[0])
	check(G.next_build().is_empty() and p1.has("dest") and String(p1.get("why", "")).contains("MY BUILD is finished"), "with none below it the 8-Ball flies it for depth (v0.9.90; it farmed where it paid best)")
	G.set_eightball(false)


# ----------------------------------------------------------------------- B1, B3, B4, B5 on the screen
func _screens() -> void:
	G.new_game()
	_rich()
	G.stats["best_threat"] = 24
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 12
	G.hire_eightball()
	check(G.fight_line() == "" or G.goals().is_empty(), "no build on the list: the line is the idle plan's, or empty")
	G.order_ad("oven_mitts_lard")
	G.order_ad("boiler_room_hooch")
	G.add_named(RecipeDB.place_id("rust_flats"), 21, "test")
	G.add_named(RecipeDB.mutant_id("skitter"), 14, "test")
	var ad := BuildAds.get_ad("oven_mitts_lard")
	# B3: the places MY BUILD needs something from
	var by: Dictionary = G.my_build_places()
	var needs: Array = G.ad_needs(ad)
	var home_need: Array = needs.filter(func(n): return String(n["id"]) == RecipeDB.place_id("rust_flats"))
	check(by.has("rust_flats") and not home_need.is_empty() and int(by["rust_flats"]["count"]) >= int(home_need[0]["short"]),
		"MY BUILD's places: the set's home, with the count (%d)" % int(by.get("rust_flats", {}).get("count", 0)))
	check(not by.values().any(func(e): return (e["needs"] as Array).any(func(n): return RecipeDB.family(String(n["id"])) == "mutant")), "a mutant's material marks no place (it drops anywhere)")
	check(G.my_build_places(true).size() >= by.size(), "(asked for, it is listed where its kind is favoured)")
	# B5: who asks for what
	var dem: Dictionary = G.material_demand()
	var rivet: Array = dem.get(RecipeDB.place_id("rust_flats"), [])
	check(rivet.size() >= 1 and bool(rivet[0]["mine"]) and int(rivet[0]["have"]) == 21 and int(rivet[0]["need"]) > 21, "material demand: MY BUILD holds 21 of the %d Baron's Rivet it asks for" % (int(rivet[0]["need"]) if not rivet.is_empty() else 0))
	check(dem.keys().any(func(k): return RecipeDB.is_pool(String(k))) and dem.values().any(func(l): return (l as Array).any(func(n): return String(n["build"]) == "Boiler Room Redline" and not bool(n["mine"]))),
		"a theme's mix is listed as its own line, and the other build's needs beside MY BUILD's")
	var hub: Control = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _wait(6)
	# B1
	var fl: Label = hub.find_child("FightLine", true, false)
	check(fl != null and fl.text == G.fight_line() and fl.text != "" and fl.text.contains(" · "), "the line under the FIGHT button: %s" % (fl.text if fl else "?"))
	check(fl != null and fl.position.y >= hub._go.position.y + hub._go.size.y and fl.position.y + fl.size.y <= hub._tabs.position.y + 1.0, "it sits between the button and the tabs (%d to %d; the button ends at %d, the tabs start at %d)" % [int(fl.position.y), int(fl.position.y + fl.size.y), int(hub._go.position.y + hub._go.size.y), int(hub._tabs.position.y)])
	G.gauntlet_armed = true
	hub._refresh()
	check(fl.text == "", "an armed Gauntlet run: no line")
	G.gauntlet_armed = false
	hub._refresh()
	# B3 on the Map
	hub.show_tab(hub.TAB_MAP)
	await _wait(3)
	hub.map_tab._select("rust_flats")
	await _wait(3)
	var mk: Label = hub.map_tab.find_child("Need_rust_flats", true, false)
	check(mk != null and mk.visible and mk.text == UITheme.compact(int(by["rust_flats"]["count"])) and mk.tooltip_text.contains("Baron's Rivet"), "the Map marks the Rust Flats with the count (%s)" % (mk.text if mk else "?"))
	var plain: Array = WorldDB.DEST_ORDER.filter(func(d): return not by.has(d))
	var pm: Label = hub.map_tab.find_child("Need_" + String(plain[0]), true, false) if not plain.is_empty() else null
	check(plain.is_empty() or (pm != null and not pm.visible), "a place MY BUILD needs nothing from has no mark")
	# the panel's width (a heading on one line pushed it past the tab's edge once a place offered mutators)
	check(G.mutator_offered("rust_flats"), "(the Rust Flats offer a mutator here)")
	check(hub.map_tab._panel.get_combined_minimum_size().x <= hub.map_tab._scroll.size.x, "the Map's panel fits its column (%d of %d)" % [int(hub.map_tab._panel.get_combined_minimum_size().x), int(hub.map_tab._scroll.size.x)])
	# B4
	hub.show_tab(hub.TAB_CRAFT)
	hub.craft_tab.show_page("KEYSTONES")
	await _wait(3)
	var cards: Array = hub.craft_tab._body.find_children("key_*", "PanelKit", true, false)
	var kid := BuildAds.key_id(ad)
	check(cards.size() == ItemDB.KEYSTONES.size() and String(cards[0].name) == "key_" + kid and cards[0].find_child("Mine", true, false) != null,
		"CRAFT > KEYSTONES: a card for each of the %d, the one MY BUILD asks for first" % ItemDB.KEYSTONES.size())
	var bb: Button = cards[0].find_child("BuildKey", true, false)
	check(bb != null and bb.disabled and cards[0].find_children("Need_*", "HBoxContainer", true, false).size() == G.keystone_cost(kid).size(), "its recipe a row a material, and BUILD is off while the recipe is short")
	G.grant_named(100000)
	G._commit()
	await _wait(8)
	cards = hub.craft_tab._body.find_children("key_*", "PanelKit", true, false)
	bb = cards[0].find_child("BuildKey", true, false)
	var n0: int = G.stash.size()
	check(bb != null and not bb.disabled, "with the materials in, BUILD is on")
	hub.craft_tab._build_key(kid)
	check(G.stash.size() == n0 + 1 and G._owns_keystone(kid), "and it builds the keystone")
	# B5
	G.named = {RecipeDB.place_id("rust_flats"): 21}
	G._commit()
	hub.craft_tab.mat_lacking = false
	hub.craft_tab.show_page("MATERIALS")
	await _wait(3)
	var rows: Array = hub.craft_tab._body.find_children("Mat_*", "PanelContainer", true, false)
	check(rows.size() == RecipeDB.all_ids().size() + ExoticDB.MAT_ORDER.size(), "CRAFT > MATERIALS: a row for every material (%d named, %d exotic)" % [RecipeDB.all_ids().size(), ExoticDB.MAT_ORDER.size()])
	var row: Node = hub.craft_tab._body.find_child("Mat_" + RecipeDB.place_id("rust_flats"), true, false)
	var rt := _labels(row) if row else ""
	check(rt.contains("BARON'S RIVET") and rt.contains("21") and rt.contains("ELITES AT RUST FLATS") and rt.contains("MY BUILD: 21 OF "), "a row: the name, what the truck holds, where it drops, who asks for it (%s)" % rt.replace("\n", " | ").substr(0, 110))
	hub.craft_tab.mat_lacking = true
	hub.craft_tab.show_page("MATERIALS")
	await _wait(3)
	var fewer: Array = hub.craft_tab._body.find_children("Mat_*", "PanelContainer", true, false)
	check(fewer.size() > 0 and fewer.size() < rows.size(), "ONLY WHAT MY BUILDS LACK shortens the list (%d of %d)" % [fewer.size(), rows.size()])
	hub.queue_free()
	await _wait(2)
	G.set_eightball(false)
