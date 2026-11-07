extends Node
## v0.7.9 checks: the build's identity; the Showroom's ads (fifteen, one per set, three per style,
## every id real, and every build the same as the balance lab's in tools/balance/builds.py); the
## parts check against the stash (lanes with the best tier, keystones, set pieces in different
## slots, stills); the SHOWROOM tab (seventh tab, the tab row still fits, the ad's parts, filters,
## the list's counts, the links to Craft and the guide); the guide's Showroom page.
##   godot --headless --path . res://tests/v079_test.tscn

const TEST_SAVE := "user://v079_test_save.json"

var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.new_game()
	_identity()
	_ads()
	_lab_match()
	_check()
	await _tab()
	await _links()
	_guide()
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _hub() -> Node:
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	return hub


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	# (v0.7.10 runs these checks too)
	check(dir in ["MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8"] and GameState.OLD_SAVES.any(func(e): return str(e[2]) == "meatmaster_v078_save.json"), "the newest older build's save is offered first, and v0.7.8 is on the list")
	check(Wiki._version() in ["v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	var foot := ""
	for l in mm.find_children("*", "Label", true, false):
		if (l as Label).text.begins_with(Wiki._version()):
			foot = (l as Label).text
	check(foot != "", "the main menu says the build's version (%s)" % foot)
	mm.free()


# ----------------------------------------------------------------------- the ads
func _ads() -> void:
	var ads := BuildAds.all()
	check(ads.size() == 15 and BuildAds.ids().size() == 15, "fifteen ads")
	var ids := {}
	var sets := {}
	var per_arch := {}
	for a in ads:
		ids[a["id"]] = true
		sets[a["set"]] = int(sets.get(a["set"], 0)) + 1
		per_arch[a["arch"]] = int(per_arch.get(a["arch"], 0)) + 1
	check(ids.size() == 15, "with unique ids")
	check(sets.size() == SetDB.SETS.size() and sets.values().all(func(n): return n == 1), "one for every set (%d sets)" % SetDB.SETS.size())
	check(BuildAds.ARCH_ORDER.all(func(x): return int(per_arch.get(x, 0)) == 3), "three for every style")
	var bad := []
	for a in ads:
		var why := ""
		if not SetDB.SETS.has(a["set"]) or String(SetDB.SETS[a["set"]].get("build", "")) != a["arch"]:
			why += " set/style"
		for slot in ItemDB.SLOTS:
			var lane := String(a["lanes"].get(slot, ""))
			if not ItemDB.ARCHETYPES.has(lane) or ItemDB.ARCHETYPES[lane]["slot"] != slot:
				why += " lane:" + slot
		if not ItemDB.ARCHETYPES.has(a["mod"]) or ItemDB.ARCHETYPES[a["mod"]]["slot"] != "tankmod":
			why += " mod"
		var ks := BuildAds.key_slot(a)
		if ks != "" and (not ItemDB.KEYSTONES.has(BuildAds.key_id(a)) or ItemDB.KEYSTONES[BuildAds.key_id(a)]["slot"] != ks):
			why += " keystone"
		for f in a["fuels"]:
			if not FuelDB.FUELS.has(f):
				why += " fuel:" + f
		for x in a["aff"]:
			if not ItemDB.AFFIXES.has(x):
				why += " affix:" + x
		if not WorldDB.DESTINATIONS.has(a["dest"]):
			why += " dest"
		if float(a["lab"]) < 20.0 or float(a["lab"]) > 26.0:
			why += " lab"
		if String(a["product"]) == "" or String(a["tagline"]) == "" or String(a["pitch"]).length() < 40 or a["how"].size() < 3 or a["how"].size() > 6:
			why += " text"
		if why != "":
			bad.append(a["id"] + why)
	check(bad.is_empty(), "every ad's set (of its style), lanes, tank mod, keystone, fuels, affixes, home and text are real %s" % str(bad))
	var ups := ads.filter(func(a): return not a["upgrade"].is_empty())
	check(ups.size() == 7, "seven ads carry an exotic upgrade (the ones the lab tested)")
	check(ups.all(func(a):
		var u := BuildAds.upgrade(a)
		var ex := ExoticDB.get_exotic(a["upgrade"]["exotic"])
		return not u.is_empty() and ex["fuel"] == a["fuels"][0] and ex["slot"] == "igniter" and int(ex["rank"]) == 3 and u["transform"] != ""),
		"each is its signature fuel's rank III igniter, which transforms the fuel")
	var gb := BuildAds.get_ad("grease_bomber")
	check(BuildAds.upgrade(gb)["name"] == "Schmaltz Crown" and BuildAds.upgrade(gb)["transform"] == "Grease Bomb" and absf(float(BuildAds.upgrade(gb)["gain"]) - 1.26) < 0.001,
		"the Grease Bomber's upgrade is the Schmaltz Crown (Grease Bomb, +1.26 in the lab)")
	check(BuildAds.slot_part(gb, "line")["kind"] == "keystone" and BuildAds.slot_part(gb, "line")["name"] == "Blood Line" and BuildAds.slot_part(gb, "nozzle")["name"] == "Bloom"
		and BuildAds.slot_part(gb, "tankmod")["name"] == "Jerrycan", "slot_part: a keystone in its slot, lanes elsewhere, the tank mod")
	var fm := BuildAds.get_ad("frost_miser")
	check(BuildAds.key_slot(fm) == "" and BuildAds.slot_part(fm, "igniter")["kind"] == "lane", "the Frost Miser has no keystone")
	var bj := BuildAds.get_ad("bandolier_juggler")
	check(BuildAds.slot_part(bj, "tankmod")["kind"] == "keystone" and BuildAds.slot_part(bj, "tankmod")["name"] == "Shoggoth Bladder", "the Bandolier's keystone is a tank mod")
	check(BuildAds.of_arch("Miser").size() == 3 and BuildAds.of_arch("").size() == 15, "filtering by style")
	check(BuildAds.spec_text(gb).contains("Blood Line (keystone)") and BuildAds.spec_text(gb).contains("Tank Mod Jerrycan"), "a one-line spec")


## Every ad is the lab's build of the same name (tools/balance/builds.py BUILDS), part for part.
func _lab_match() -> void:
	var src := FileAccess.get_file_as_string("res://tools/balance/builds.py")
	check(src.contains("BUILDS = {"), "the lab's builds file is there")
	var re := RegEx.create_from_string("\"(\\w+)\":\\s*dict\\(arch=\"(\\w+)\", set=\"(\\w+)\", dest=\"(\\w+)\", fuels=\\[([^\\]]*)\\],\\s*lanes=dict\\(([^)]*)\\),\\s*key=(None|\\(\"(\\w+)\", \"(\\w+)\"\\)), mod=\"(\\w+)\", aff=\\[([^\\]]*)\\]")
	var found := 0
	var bad := []
	for m in re.search_all(src):
		var id := m.get_string(1)
		var a := BuildAds.get_ad(id)
		if a.is_empty():
			bad.append(id + " missing")
			continue
		found += 1
		var fuels := []
		for f in m.get_string(5).split(","):
			fuels.append(f.strip_edges().trim_prefix("\"").trim_suffix("\""))
		var lanes := {}
		for kv in m.get_string(6).split(","):
			var p := kv.split("=")
			lanes[p[0].strip_edges()] = p[1].strip_edges().trim_prefix("\"").trim_suffix("\"")
		var aff := []
		for x in m.get_string(11).split(","):
			aff.append(x.strip_edges().trim_prefix("\"").trim_suffix("\""))
		var key := [] if m.get_string(7) == "None" else [m.get_string(8), m.get_string(9)]
		var why := ""
		if a["arch"] != m.get_string(2): why += " arch"
		if a["set"] != m.get_string(3): why += " set"
		if a["dest"] != m.get_string(4): why += " dest"
		if a["fuels"] != fuels: why += " fuels"
		if a["lanes"] != lanes: why += " lanes"
		if a["key"] != key: why += " key"
		if a["mod"] != m.get_string(10): why += " mod"
		if a["aff"] != aff: why += " aff"
		if why != "":
			bad.append(id + why)
	check(found == 15 and bad.is_empty(), "every ad is the lab's build of the same name, part for part (%d found) %s" % [found, str(bad)])


# ----------------------------------------------------------------------- the parts check
func _check() -> void:
	var G := GameState
	G.new_game()
	var gb := BuildAds.get_ad("grease_bomber")
	var ck := BuildAds.check(gb)
	check(ck["total"] == 8 + 1 + 2, "the Grease Bomber's box: 7 slots and the tank mod, the set, two fuels (%d)" % ck["total"])
	check(ck["fuels"][0]["have"] == G.fuel_built("fuel_lard") and not ck["fuels"][1]["have"], "a fuel counts when you have its still")
	var noz: Dictionary = ck["lines"].filter(func(l): return l["slot"] == "nozzle")[0]
	check(not noz["have"] and noz["name"] == "Bloom", "no Bloom nozzle yet: NEED")
	var it := G.make_item("nozzle_bloom_t3", 2, [], "")
	G.stash.append(it)
	var t1 := G.make_item("nozzle_bloom_t1", 2, [], "")
	G.stash.append(t1)
	ck = BuildAds.check(gb)
	noz = ck["lines"].filter(func(l): return l["slot"] == "nozzle")[0]
	check(noz["have"] and int(noz["tier"]) == 3, "a Bloom nozzle: HAVE, at the best tier owned (T3)")
	var before := int(ck["have"])
	var key := G.make_item(String(ItemDB.KEYSTONES["blood_line"]["part"]), 2, [], "")
	G.stash.append(key)
	ck = BuildAds.check(gb)
	check(ck["lines"].filter(func(l): return l["slot"] == "line")[0]["have"] and int(ck["have"]) == before + 1, "the Blood Line keystone counts")
	# set pieces count once per slot, up to 4
	var pieces: Array = SetDB.SETS["grease"]["pieces"]
	G.stash.append(G.make_item(pieces[0], 2, [], ""))
	G.stash.append(G.make_item(pieces[0], 2, [], ""))
	check(int(BuildAds.check(gb)["set"]["have"]) == 1, "two copies of one piece are 1 of 4")
	for i in range(1, 5):
		G.stash.append(G.make_item(pieces[i], 2, [], ""))
	ck = BuildAds.check(gb)
	check(int(ck["set"]["have"]) == 4 and int(ck["have"]) == before + 2, "five different pieces: 4 of 4, and the set counts")
	# another build doesn't see those
	check(int(BuildAds.check(BuildAds.get_ad("frost_miser"))["set"]["have"]) == 0, "another set's ad doesn't count them")


# ----------------------------------------------------------------------- the tab
func _tab() -> void:
	var G := GameState
	G.new_game()
	var hub = await _hub()
	var titles := []
	for i in hub._tabs.get_tab_count():
		titles.append(hub._tabs.get_tab_title(i))
	check(titles.slice(0, 7) == ["LOADOUT", "CRAFT", "REFINE", "PRODUCTION", "MAP", "CREW", "SHOWROOM"], "seven tabs, SHOWROOM seventh (v0.8.4 adds AUTOMATION after it): %s" % ", ".join(PackedStringArray(titles)))
	check(hub._tabs.get_tab_control(hub.TAB_SHOWROOM) == hub.showroom_tab and hub.showroom_tab.hub == hub, "TAB_SHOWROOM is the Showroom")
	hub._tabs.set_tab_title(hub.TAB_CREW, "CREW (3)")
	await _frames(2)
	var tb: TabBar = hub._tabs.get_tab_bar()
	var end: float = tb.get_tab_rect(tb.tab_count - 1).end.x + hub._tabs.position.x
	var guide := hub.find_child("GuideButton", false, false) as Button
	var loot := hub.find_child("LootFilterButton", false, false) as Button
	var gun := hub.find_child("StatusButton", false, false) as Button
	var menu := hub.find_child("MenuButton", false, false) as Button
	check(guide.position.x > end, "GUIDE sits clear of the tabs, even with CREW (3) (%d > %d)" % [int(guide.position.x), int(end)])
	check(guide.get_rect().end.x <= loot.position.x and loot.get_rect().end.x <= gun.position.x and gun.get_rect().end.x <= menu.position.x and menu.get_rect().end.x <= 1034.0,
		"GUIDE, LOOT, GUN and MENU don't overlap and stay left of the cat counter")
	var font: Font = menu.get_theme_font("font")
	var fs := menu.get_theme_font_size("font_size")
	check(font.get_string_size(menu.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= menu.size.x - 8.0
		and font.get_string_size(gun.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 28.0 <= gun.size.x, "MENU [ESC] and GUN [TAB] still fit their buttons")
	hub._tabs.set_tab_title(hub.TAB_CREW, "CREW")
	hub.show_tab(hub.TAB_SHOWROOM)
	check(hub.guide_page() == "showroom", "F1 on the Showroom opens its guide page")
	var sr: ShowroomTab = hub.showroom_tab
	sr.set_arch("")
	sr.show_ad("grease_bomber")
	await _frames(3)
	var prod := sr.find_child("Product", true, false) as Label
	check(prod != null and prod.text == "GREASE BOMBER 3000", "the ad's product name")
	check(sr.find_child("Starburst", true, false) != null and (sr.find_child("Starburst", true, false).find_child("Text", true, false) as Label).text.contains("23"),
		"a starburst with the threat it holds")
	var how := sr.find_child("How", true, false) as RichTextLabel
	check(how != null and how.get_parsed_text().contains("GREASE FIRE SET") and how.get_parsed_text().contains("BLOOD LINE KEYSTONE"), "HOW IT WORKS explains the set and the keystone")
	var box := sr.find_child("Box", true, false) as GridContainer
	check(box != null and box.columns == 3 and box.get_child_count() == 3 * (8 + 1 + 2), "WHAT'S IN THE BOX: 8 slots, the set and 2 fuels, three columns (%d cells)" % (box.get_child_count() if box else -1))
	var cells := []
	for c in box.get_children():
		if c is Label:
			cells.append((c as Label).text)
	check(cells.has("BLOOD LINE (KEYSTONE)") and cells.has("BLOOM LANE") and cells.has("JERRYCAN ON EVERY TANK") and cells.has("4 GREASE FIRE PIECES, IN ANY SLOTS"), "with the keystone, the lanes, the tank mod and the set")
	check(cells.has("NEED") and (sr.find_child("SetMark", true, false) as Label).text == "0/4", "marked NEED on a new game, set 0/4")
	var up := sr.find_child("Upgrade", true, false) as RichTextLabel
	check(up != null and up.get_parsed_text().contains("SCHMALTZ CROWN") and up.get_parsed_text().contains("GREASE BOMB") and up.get_parsed_text().contains("+1.3"), "the exotic upgrade with its lab gain")
	check((sr.find_child("Lab", true, false) as Label).text.contains("23.2") and (sr.find_child("FinePrint", true, false) as Label).text.contains("ROBOT PIG"), "the lab line and the fine print")
	# give a Bloom nozzle: the ad and the list update
	var it := G.make_item("nozzle_bloom_t2", 2, [], "")
	G.stash.append(it)
	G.changed.emit()
	await _frames(3)
	cells = []
	for c in (sr.find_child("Box", true, false) as GridContainer).get_children():
		if c is Label:
			cells.append((c as Label).text)
	check(cells.has("HAVE T2"), "a Bloom nozzle in the stash shows HAVE T2")
	var own := sr.find_child("own_grease_bomber", true, false) as Label
	var ck := BuildAds.check(BuildAds.get_ad("grease_bomber"))
	check(own != null and own.text == "%d/%d" % [ck["have"], ck["total"]], "the list shows how much of each ad you own (%s)" % (own.text if own else "?"))
	# the style filter
	sr.set_arch("Miser")
	await _frames(2)
	var shown := []
	for b in sr._left.find_children("ad_*", "Button", true, false):
		shown.append(String(b.name).trim_prefix("ad_"))
	check(shown.size() == 3 and shown.has("frost_miser") and sr.current == "frost_miser", "MISER lists its three ads and shows the first (%s)" % str(shown))
	sr.show_ad("arc_lancer")
	await _frames(2)
	check(sr.arch == "" and sr.current == "arc_lancer", "showing an ad of another style clears the filter")
	hub.queue_free()
	await _frames(2)


func _links() -> void:
	var G := GameState
	G.new_game()
	var hub = await _hub()
	hub.show_tab(hub.TAB_SHOWROOM)
	var sr: ShowroomTab = hub.showroom_tab
	sr.show_ad("frost_miser")
	await _frames(3)
	(sr.find_child("GoSets", true, false) as Button).pressed.emit()
	await _frames(2)
	check(hub._tabs.current_tab == hub.TAB_CRAFT and hub.craft_tab.page == "SETS", "SET BLUEPRINTS opens Craft > Set Blueprints")
	hub.show_tab(hub.TAB_SHOWROOM)
	await _frames(2)
	var ex := sr.find_child("GoExotics", true, false) as Button
	check(ex.text == "SWAMP NAPALM EXOTICS", "the exotics link names the signature fuel")
	ex.pressed.emit()
	await _frames(2)
	check(hub._tabs.current_tab == hub.TAB_CRAFT and hub.craft_tab.page == "EXOTICS" and hub.craft_tab.exo_fuel == "fuel_napalm", "and opens Craft > Exotics on it")
	hub.show_tab(hub.TAB_SHOWROOM)
	await _frames(2)
	(sr.find_child("GoGuide", true, false) as Button).pressed.emit()
	await _frames(2)
	check(hub.game_menu.visible and hub.game_menu.guide.visible and hub.game_menu.guide.current == "showroom", "the guide link opens the Showroom page")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var p := Wiki.page("showroom")
	check(not p.is_empty() and p["title"] == "The Showroom (tested builds)", "the guide has a Showroom page")
	var md: String = p["md"]
	check(BuildAds.all().all(func(a): return md.contains("### " + a["product"]) and md.contains("%.1f" % float(a["lab"]))), "with every ad and its lab number")
	check(md.contains("Blood Line (keystone)") and md.contains("Shoggoth Bladder (keystone) on the first tank") and md.contains("**Exotic upgrade:** Swamp-King Crown"), "its parts tables and upgrades")
	check(Wiki.markdown().contains("## The Showroom (tested builds)"), "and so does WIKI.md")
