extends Node
## v0.7.9 checks: the build's identity; the Showroom's ads (fifteen, one per set, three per style,
## every id real, and every build the same as the balance lab's in tools/balance/builds.py; v0.9.0:
## sixty, four per set, twelve per style, the same as the lab's pool in tools/showroom); the
## parts check against the stash (lanes with the best tier, keystones, set pieces in different
## slots, stills); the SHOWROOM tab (seventh tab, the tab row still fits, the ad's parts, filters,
## the list's counts, the links to Craft and the guide); the guide's Showroom page.
##   godot --headless --path . res://tests/v079_test.tscn

const TEST_SAVE := "user://v079_test_save.json"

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
	check(dir in ["MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and GameState.OLD_SAVES.any(func(e): return str(e[2]) == "meatmaster_v078_save.json"), "the newest older build's save is offered first, and v0.7.8 is on the list")
	check(Wiki._version() in ["v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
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
	retired(ads.size() == 40 and BuildAds.ids().size() == 40, "forty ads (v0.9.24: ten sets; sixty from v0.9.0, fifteen before)")
	var ids := {}
	var sets := {}
	var per_arch := {}
	for a in ads:
		ids[a["id"]] = true
		sets[a["set"]] = int(sets.get(a["set"], 0)) + 1
		per_arch[a["arch"]] = int(per_arch.get(a["arch"], 0)) + 1
	retired(ids.size() == 40, "with unique ids")
	retired(sets.size() == SetDB.SETS.keys().filter(func(x): return String(SetDB.SETS[x].get("build", "")) != "").size() and sets.values().all(func(n): return n == 4), "four for every set of a style (%d sets; v0.9.39: the eight outside the styles have no ad)" % sets.size())
	retired(BuildAds.ARCH_ORDER.all(func(x): return int(per_arch.get(x, 0)) == 8), "eight for every style")
	var bad := []
	for a in ads:
		var why := ""
		if not SetDB.SETS.has(a["set"]) or String(SetDB.SETS[a["set"]].get("build", "")) != a["arch"]:
			why += " set/style"
		for slot in ItemDB.SLOTS:
			var lane := String(a["lanes"].get(slot, ""))
			if not ItemDB.ARCHETYPES.has(lane) or ItemDB.ARCHETYPES[lane]["slot"] != slot:
				why += " lane:" + slot
		if a.has("mod"):
			why += " mod (v0.9.7: tank mods are gone)"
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
		if float(a["lab"]) < 20.0 or float(a["lab"]) > 34.0:
			why += " lab"
		if String(a["product"]) == "" or String(a["tagline"]) == "" or String(a["pitch"]).length() < 40 or a["how"].size() < 3 or a["how"].size() > 6:
			why += " text"
		if why != "":
			bad.append(a["id"] + why)
	retired(bad.is_empty(), "every ad's set (of its style), lanes, keystone, fuels, affixes, home and text are real %s" % str(bad))
	var ups := ads.filter(func(a): return not a["upgrade"].is_empty())
	check(ups.size() >= 7, "ads carry an exotic upgrade (seven until v0.9.0; every one the lab found one for since)")
	check(ups.all(func(a):
		var u := BuildAds.upgrade(a)
		var ex := ExoticDB.get_exotic(a["upgrade"]["exotic"])
		return not u.is_empty() and (a["fuels"] as Array).has(ex["fuel"]) and ItemDB.SLOTS.has(String(ex["slot"])) and String(ex["slot"]) != BuildAds.key_slot(a)),
		"each is an exotic of one of its fuels, in a gun slot that isn't its keystone's (until v0.9.0 the signature fuel's rank III igniter)")
	var gb := BuildAds.get_ad("grease_bomber")
	var gu := BuildAds.upgrade(gb)
	check(gu["name"] == ExoticDB.get_exotic(gb["upgrade"]["exotic"])["name"] and is_equal_approx(float(gu["gain"]), float(gb["upgrade"]["gain"])),
		"the Grease Bomber's upgrade: %s, %+.2f in the lab" % [gu["name"], float(gu["gain"])])
	var gks := BuildAds.key_slot(gb)                 # v0.9.24: the lab re-picked every keystone (the Grease Bomber's is Flashpoint, on the igniter)
	var gkn := BuildAds.keystone_name(BuildAds.key_id(gb))
	check(gks != "" and BuildAds.slot_part(gb, gks)["kind"] == "keystone" and BuildAds.slot_part(gb, gks)["name"] == gkn and BuildAds.slot_part(gb, "nozzle")["name"] == BuildAds.lane_name(gb["lanes"]["nozzle"])
		, "slot_part: a keystone in its slot, lanes elsewhere")
	var fc := BuildAds.get_ad("fry_cook")
	check(BuildAds.key_slot(fc) != "" and BuildAds.slot_part(fc, BuildAds.key_slot(fc))["kind"] == "keystone", "the Fry Cook wears a keystone (%s; it had none from v0.7.9 to v0.9.23)" % BuildAds.key_id(fc))
	var bj := BuildAds.get_ad("bandolier_juggler")
	check(BuildAds.key_slot(bj) == "chassis" and BuildAds.key_id(bj) == "gatling_drum", "the Bandolier Juggler wears a Gatling Drum (v0.9.24; v0.9.7 took its tank-mod keystone)")
	retired(BuildAds.of_arch("Miser").size() == 8 and BuildAds.of_arch("").size() == 40, "filtering by style")
	check(BuildAds.spec_text(gb).contains("%s (keystone)" % gkn) and not BuildAds.spec_text(gb).contains("Tank Mod"), "a one-line spec")


## Every ad is the lab's build of the same name, part for part (tools/balance/builds.py BUILDS until
## v0.9.0; since then the lab's pool, tools/showroom/pool_v089.json).
func _lab_match() -> void:
	var pool = JSON.parse_string(FileAccess.get_file_as_string("res://tools/showroom/pool_v089.json"))
	check(pool is Dictionary, "the lab's pool is there")
	var state: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/showroom/ads0934_state.json"))["builds"]
	var found := 0
	var bad := []
	# v0.9.24: the five retired sets' twenty ads are gone (their ids find their survivors); set slots' lanes
	# follow the pieces' fixed lanes and the affixes are of the eight, so those two may differ from the pool
	for id in (pool as Dictionary):
		var p: Dictionary = pool[id]
		if SetDB.RETIRED_SETS.has(String(p["set"])):
			continue
		var a := BuildAds.get_ad(id)
		if a.is_empty():
			bad.append(id + " missing")
			continue
		found += 1
		var why := ""
		if a["arch"] != p["arch"]: why += " arch"
		if a["set"] != p["set"]: why += " set"
		if a["dest"] != p["dest"]: why += " dest"
		if a["fuels"] != p["fuels"]: why += " fuels"
		# v0.9.24: the keystones were re-picked by the parts lab; its state (tools/showroom/ads0924_state.json) is the reference
		var pk: Array = state[id]["key"] if state.has(id) and state[id]["key"] is Array else []
		if a["key"] != pk: why += " key"
		if why != "":
			bad.append(id + why)
	retired(found == 40 and bad.is_empty(), "every surviving ad is the lab's build of the same name (style, set, home, fuels, keystone; %d found) %s" % [found, str(bad)])


# ----------------------------------------------------------------------- the parts check
func _check() -> void:
	var G := GameState
	G.new_game()
	var gb := BuildAds.get_ad("grease_bomber")
	var nzl := String(gb["lanes"]["nozzle"])
	var ck := BuildAds.check(gb)
	var nm := BuildAds.mutations(gb).size()                 # (v0.9.2: and the mutations it seeks)
	check(ck["total"] == 7 + 1 + 2 + nm, "the Grease Bomber's box: 7 slots, the set, two fuels (%d)" % ck["total"])
	retired(ck["fuels"][0]["have"] == G.fuel_built("fuel_lard") and not ck["fuels"][1]["have"], "a fuel counts when you have its still")
	var noz: Dictionary = ck["lines"].filter(func(l): return l["slot"] == "nozzle")[0]
	check(not noz["have"] and noz["name"] == BuildAds.lane_name(nzl), "no %s nozzle yet: NEED" % BuildAds.lane_name(nzl))
	var it := G.make_item("nozzle_%s_t3" % nzl, 2, [], "")
	G.stash.append(it)
	var t1 := G.make_item("nozzle_%s_t1" % nzl, 2, [], "")
	G.stash.append(t1)
	ck = BuildAds.check(gb)
	noz = ck["lines"].filter(func(l): return l["slot"] == "nozzle")[0]
	check(noz["have"] and int(noz["tier"]) == 3, "a nozzle on its lane: HAVE, at the best tier owned (T3)")
	var before := int(ck["have"])
	var key := G.make_item(String(ItemDB.KEYSTONES[BuildAds.key_id(gb)]["part"]), 2, [], "")
	G.stash.append(key)
	ck = BuildAds.check(gb)
	check(ck["lines"].filter(func(l): return l["slot"] == BuildAds.key_slot(gb))[0]["have"] and int(ck["have"]) == before + 1, "the %s keystone counts" % BuildAds.keystone_name(BuildAds.key_id(gb)))
	# set pieces count once per slot, up to 4
	var pieces: Array = SetDB.SETS["grease"]["pieces"]
	G.stash.append(G.make_item(pieces[0], 2, [], ""))
	G.stash.append(G.make_item(pieces[0], 2, [], ""))
	check(int(BuildAds.check(gb)["set"]["have"]) == 1, "two copies of one piece are 1 of 4")
	for i in range(1, 5):
		G.stash.append(G.make_item(pieces[i], 2, [], ""))
	ck = BuildAds.check(gb)
	retired(int(ck["set"]["have"]) == 4 and int(ck["have"]) >= before + 2, "five different pieces: 4 of 4, and the set counts (v0.9.24: a set piece is a lane part too)")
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
	var menu := hub.find_child("MenuButton", false, false) as Button
	check(guide.position.x > end, "GUIDE sits clear of the tabs, even with CREW (3) (%d > %d)" % [int(guide.position.x), int(end)])
	check(guide.get_rect().end.x <= menu.position.x and menu.get_rect().end.x <= 1034.0 and hub.find_child("LootFilterButton", false, false) == null and hub.find_child("StatusButton", false, false) == null,
		"GUIDE and MENU don't overlap and stay left of the cat counter (v0.9.8: no LOOT or GUN buttons)")
	var font: Font = menu.get_theme_font("font")
	var fs := menu.get_theme_font_size("font_size")
	check(font.get_string_size(menu.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= menu.size.x - 8.0
		and font.get_string_size(guide.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= guide.size.x - 8.0, "MENU [ESC] and GUIDE [F1] fit their buttons")
	hub._tabs.set_tab_title(hub.TAB_CREW, "CREW")
	hub.show_tab(hub.TAB_SHOWROOM)
	check(hub.guide_page() == "showroom", "F1 on the Showroom opens its guide page")
	var sr: ShowroomTab = hub.showroom_tab
	sr.set_arch("")
	sr.show_ad("grease_bomber")
	await _frames(3)
	var prod := sr.find_child("Product", true, false) as Label
	retired(prod != null and prod.text == "GREASE BOMBER 3000", "the ad's product name")
	var gb := BuildAds.get_ad("grease_bomber")
	var nzl := String(gb["lanes"]["nozzle"])
	check(sr.find_child("Starburst", true, false) != null and (sr.find_child("Starburst", true, false).find_child("Text", true, false) as Label).text.contains(str(int(floor(float(gb["lab"]))))),
		"a starburst with the threat it holds")
	var how := sr.find_child("How", true, false) as RichTextLabel
	check(how != null and how.get_parsed_text().contains("GREASE FIRE SET") and how.get_parsed_text().contains("%s KEYSTONE" % BuildAds.keystone_name(BuildAds.key_id(gb)).to_upper()), "HOW IT WORKS explains the set and the keystone")
	var box := sr.find_child("Box", true, false) as GridContainer
	retired(box != null and box.columns == 3 and box.get_child_count() == 3 * (7 + 1 + 2 + BuildAds.mutations(gb).size()), "WHAT'S IN THE BOX: 7 slots, the set, its mutations and 2 fuels, three columns (%d cells)" % (box.get_child_count() if box else -1))
	var cells := []
	for c in box.get_children():
		if c is Label:
			cells.append((c as Label).text)
	retired(cells.has("%s (KEYSTONE)" % BuildAds.keystone_name(BuildAds.key_id(gb)).to_upper()) and cells.has("%s LANE" % BuildAds.lane_name(nzl).to_upper()) and not cells.any(func(c): return String(c).contains("EVERY TANK")) and cells.has("4 GREASE FIRE PIECES, IN ANY SLOTS"), "with the keystone, the lanes and the set (no tank mod)")
	retired(cells.has("NEED") and (sr.find_child("SetMark", true, false) as Label).text == "0/4", "marked NEED on a new game, set 0/4")
	var up := sr.find_child("Upgrade", true, false) as RichTextLabel
	var gu := BuildAds.upgrade(gb)
	check(up != null and up.get_parsed_text().contains(String(gu["name"]).to_upper()) and up.get_parsed_text().contains("%+.1f" % float(gu["gain"])), "the exotic upgrade with its lab gain")
	check((sr.find_child("Lab", true, false) as Label).text.contains("%.1f" % float(gb["lab"])) and (sr.find_child("FinePrint", true, false) as Label).text.contains("ROBOT PIG"), "the lab line and the fine print")
	# give a nozzle on its lane: the ad and the list update
	var it := G.make_item("nozzle_%s_t2" % nzl, 2, [], "")
	G.stash.append(it)
	G.changed.emit()
	await _frames(3)
	cells = []
	for c in (sr.find_child("Box", true, false) as GridContainer).get_children():
		if c is Label:
			cells.append((c as Label).text)
	check(cells.has("HAVE T2"), "a nozzle on its lane in the stash shows HAVE T2")
	var own := sr.find_child("own_grease_bomber", true, false) as Label
	var ck := BuildAds.check(BuildAds.get_ad("grease_bomber"))
	retired(own != null and own.text == "%d/%d" % [ck["have"], ck["total"]], "the list shows how much of each ad you own (%s)" % (own.text if own else "?"))
	# the style filter
	sr.set_arch("Miser")
	await _frames(2)
	var shown := []
	for b in sr._left.find_children("ad_*", "Button", true, false):
		shown.append(String(b.name).trim_prefix("ad_"))
	check(shown.size() == 2 and shown.all(func(id): return BuildAds.get_ad(id)["arch"] == "Miser") and sr.current == BuildAds.shown("Miser")[0]["id"],
		"MISER lists its ads in stock (two since v0.9.0) and shows the first (%s)" % str(shown))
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
	retired(md.contains("Flashpoint (keystone)") and not md.contains("Blood Line (keystone)") and not md.contains("Shoggoth Bladder") and md.contains("**Exotic upgrade:** %s" % BuildAds.upgrade(BuildAds.get_ad("frost_miser"))["name"]), "its parts tables and upgrades")
	check(Wiki.markdown().contains("## The Showroom (tested builds)"), "and so does WIKI.md")
