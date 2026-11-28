extends Node
## v0.7.4 checks: the build's identity; the guide (the wiki): its pages, that it names every
## lane, set, fuel, mutant, destination, faction, affix, behavior, keystone, mutator, recipe,
## ingredient, upgrade and cat in the game, that its numbers follow the data, that it uses only
## characters the game font has, the BBCode and Markdown it makes, --write-wiki, the WIKI.md in
## the repo matching the game; the GUIDE screen in the Smokehouse (button, F1, the tab's page,
## paging, Esc), the Esc menu, a run (F1 pauses) and the main menu; the release publishing it.
##   godot --headless --path . res://tests/v074_test.tscn

const TEST_SAVE := "user://v074_test_save.json"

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
	_pages()
	_coverage()
	_follows_data()
	_font()
	_bbcode()
	_markdown()
	_command_line()
	await _hub()
	await _run()
	await _main_menu()
	_release()
	_cleanup()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _cleanup() -> void:
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	var dir := real.get_base_dir()
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(real.get_file()) or f.begins_with("v074_wiki"):
			DirAccess.remove_absolute(dir.path_join(f))


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _key(k: Key, pressed := true) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _press(k: Key) -> void:
	_key(k, true)
	await _frames(2)
	_key(k, false)
	await _frames(1)


func _identity() -> void:
	# (v0.7.5 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


# ----------------------------------------------------------------------- the pages
func _md(id: String) -> String:
	return String(Wiki.page(id).get("md", ""))


func _pages() -> void:
	var ps := Wiki.pages()
	var ids := ps.map(func(p): return String(p["id"]))
	var core := ids.filter(func(x): return x not in ["exotics", "showroom", "automation", "reactions", "prestige"])          # (v0.7.8 adds Exotic parts after Sets, v0.7.9 the Showroom, v0.8.4 Automation, v0.9.4 Fuel reactions, v0.9.21 the prestige)
	check(core == ["start", "runs", "gun", "parts", "sets", "fuels", "mutants", "places", "meat", "smokehouse", "cats", "endgame", "help"], "the thirteen pages, in reading order")
	check(ps.all(func(p): return String(p["md"]).length() > 600 and String(p["title"]) != ""), "every page has a title and real content")
	var titles := {}
	for p in ps:
		titles[p["title"]] = true
	check(titles.size() == ps.size(), "titles are unique")
	var s := _md("start")
	check(s.contains("### The loop") and s.contains("### Controls") and s.contains("| Shoggoth Remote Control (it plays for you) | R |") and s.contains("| This guide | F1 |"),
		"Start here: the loop and the controls (R, F1)")


func _coverage() -> void:
	var parts := _md("parts")
	var missing := []
	for lane in ItemDB.ARCHETYPES:
		var a: Dictionary = ItemDB.ARCHETYPES[lane]
		if not parts.contains("| %s | %s |" % [a["name"], a["plays_like"]]) or not parts.contains(String(a["benefit"])) or not parts.contains(String(a["drawback"])):
			missing.append(a["name"])
	check(missing.is_empty() and ItemDB.ARCHETYPES.size() == 21, "every loot lane (%d) with how it plays, its benefit and drawback %s" % [ItemDB.ARCHETYPES.size(), str(missing)])
	for slot in ItemDB.SLOTS:
		if not parts.contains("#### " + String(ItemDB.SLOT_NAMES[slot])):
			missing.append(slot)
	check(missing.is_empty(), "lanes grouped under each slot")
	var lists := {
		"parts": [ItemDB.KEYSTONES.values().map(func(k): return k["name"]), ItemDB.AFFIXES.values().map(func(a): return a["label"]),
			ItemDB.BEHAVIORS.values().map(func(b): return b["label"]), ItemDB.QUALITIES.map(func(q): return q["name"]), ["Brawler", "Lancer", "Furnace", "Miser", "Juggler"]],
		"sets": [SetDB.SETS.values().map(func(x): return "### " + String(x["name"])), SetDB.SETS.values().map(func(x): return String(x["bonus"][4]["text"]))],
		"fuels": [FuelDB.ORDER.map(func(f): return FuelDB.FUELS[f]["name"]), FuelDB.ORDER.map(func(f): return FuelDB.FUELS[f]["still"]), FuelDB.ATTACHMENTS.values().map(func(a): return a["name"])],
		"mutants": [EnemyDB.TYPES.values().map(func(t): return t["name"])],
		"places": [WorldDB.DEST_ORDER.map(func(d): return "#### " + String(WorldDB.DESTINATIONS[d]["name"])), WorldDB.FACTION_ORDER.map(func(f): return WorldDB.FACTIONS[f]["name"])],
		"meat": [WorldDB.RECIPES.values().map(func(r): return r["name"]), WorldDB.INGREDIENTS.values().map(func(i): return i["name"]), WorldDB.CUTS.values().map(func(c): return c["name"])],
		"smokehouse": [WorldDB.UPGRADES.values().map(func(u): return u["name"])],
		"cats": [WorldDB.CATS.values().map(func(c): return c["name"]), WorldDB.LURES.values().map(func(l): return l["name"]), WorldDB.CREW_PERKS.values().map(func(p): return p["text"])],
		"endgame": [EndgameDB.MUTATORS.values().map(func(m): return m["name"])],
	}
	var counts := []
	for id in lists:
		var md := _md(id)
		var miss := []
		var n := 0
		for arr in lists[id]:
			for name in arr:
				n += 1
				if not md.contains(String(name)):
					miss.append(name)
		counts.append("%s %d" % [id, n])
		check(miss.is_empty(), "the %s page names everything there is (%d names) %s" % [id, n, str(miss)])
	var g := _md("gun")
	check(g.contains("| Fuel Line |") and g.contains("| Tank Chassis |") and g.contains("+160% capacity") and not g.contains("| Tank Mod |") and g.contains("### Heat") and g.contains("Fuel regen (units/s)") and g.contains("Fuel regen (%)"),
		"the flamethrower page: every slot's tier baselines, heat, and every stat")


func _follows_data() -> void:
	var tax := Balance.REMOTE_TAX
	Balance.REMOTE_TAX = 0.25
	var t := _md("runs")
	Balance.REMOTE_TAX = tax
	check(t.contains("1 cut of meat in 4") and _md("runs").contains("1 cut of meat in 5"), "numbers come from the data: change the Shoggoth's fee and the page follows")
	var tu: Array = Balance.TIER_UNLOCK.duplicate()
	Balance.TIER_UNLOCK = [0, 0, 5, 11, 17, 24]
	var p := _md("parts")
	Balance.TIER_UNLOCK = tu
	check(p.contains("T2 at 5, T3 at 11, T4 at 17") and _md("parts").contains("T2 at %d, T3 at %d, T4 at %d" % [tu[2], tu[3], tu[4]]), "(and the tier gates)")
	var r := _md("runs")
	check(r.contains("every **%d s**" % int(Balance.THREAT_INTERVAL)) and r.contains("takes %d s to catch" % int(Balance.EXTRACTION_TIME)) and r.contains("%d HP" % Balance.PLAYER_MAX_HP),
		"the runs page: threat every %d s, the truck in %d s, %d HP" % [int(Balance.THREAT_INTERVAL), int(Balance.EXTRACTION_TIME), Balance.PLAYER_MAX_HP])
	var f := _md("fuels")
	var syrup: Dictionary = FuelDB.FUELS["fuel_rad"]
	check(f.contains("| Rad Syrup | %s |" % syrup["still"]) and f.contains("for every second it has burned") and f.contains("point of kill streak"), "fuel rules in words (Rad Syrup ages, Fryer Oil builds streak flow)")
	var m := _md("mutants")
	var hulk: Dictionary = EnemyDB.TYPES["hulk"]
	check(m.contains("| Behemoth | %d |" % int(round(float(hulk["health"]) * Balance.MUTANT_POOL_MULT))), "mutant pools as they are at threat 0 (Behemoth health %d)" % int(round(float(hulk["health"]) * Balance.MUTANT_POOL_MULT)))
	var c := _md("cats")
	var cw := 0.0
	for k in WorldDB.CATS:
		cw += float(WorldDB.CATS[k]["weight"])
	check(c.contains("| Persian cat | sprinkles / meat boost") and c.contains("%d%%" % int(round(float(WorldDB.CATS["long"]["weight"]) / cw * 100.0))) and c.contains("◆300, ◆2,000, ◆8,000"), "cats: what each brings, how often, the crew's prices")


## Every character the guide shows must be one the game font (or its ◆ fallback) can draw.
func _font() -> void:
	var main: FontFile = load("res://assets/fonts/gristle.ttf")
	var mark: FontFile = load("res://assets/fonts/sprinkle_mark.ttf")
	var tag := RegEx.create_from_string("\\[[^\\]]*\\]")
	var bad := {}
	for p in Wiki.pages():
		var plain := tag.sub(Wiki.to_bbcode(String(p["md"])), "", true)
		for i in plain.length():
			var code := plain.unicode_at(i)
			if code == 10 or code == 32:
				continue
			if not main.has_char(code) and not mark.has_char(code):
				bad[plain[i]] = String(p["id"])
	check(bad.is_empty(), "every character on every page is in the game font %s" % str(bad))


func _bbcode() -> void:
	var bb := Wiki.to_bbcode("### Head\n#### Sub\n- one [R] **two**\n  - deeper `code`\n1. step\n\n| A | B |\n|---|---|\n| x | y<br>z |\nplain – dash")
	check(bb.contains("[font_size=24][color=#ffb43b]Head[/color][/font_size]") and bb.contains("[font_size=19]"), "headings")
	check(bb.contains("[indent]• one [lb]R[rb] [color=#") and bb.contains("[indent][indent]· deeper") and bb.contains("[indent]1. step[/indent]"),
		"bullets, sub-bullets, steps; brackets escaped so [R] shows as text")
	check(bb.contains("[table=2]") and bb.contains("[/table]") and bb.contains("y\nz") and not bb.contains("|---|"), "tables become BBCode tables (separator dropped, <br> a new line)")
	check(bb.contains("plain - dash") and not bb.contains("–"), "characters the font lacks are swapped for plain ones")


func _markdown() -> void:
	var md := Wiki.markdown()
	check(md.begins_with("# Malevolent Meat Master %s: the wiki" % Wiki._version()) and (Wiki._version().begins_with("v0.7.") or Wiki._version().begins_with("v0.8.") or Wiki._version().begins_with("v0.9.")), "WIKI.md: titled with the version")
	var anchors_ok := true
	for p in Wiki.pages():
		var t := String(p["title"])
		if not md.contains("- [%s](#%s)" % [t, Wiki._anchor(t)]) or not md.contains("\n## %s\n" % t):
			anchors_ok = false
	check(anchors_ok and Wiki._anchor("Meat, sauce and selling") == "meat-sauce-and-selling", "a contents list linking each page's heading")
	var lines := md.split("\n")
	var table_after_text := 0
	for i in range(1, lines.size()):
		if String(lines[i]).begins_with("| ") and not String(lines[i - 1]).begins_with("|") and String(lines[i - 1]).strip_edges() != "":
			table_after_text += 1
	check(table_after_text == 0 and not md.contains("\n\n\n"), "every table starts after a blank line (GitHub needs it), no double blanks")
	check(md.contains(Wiki.SITE), "it links the download page")


func _command_line() -> void:
	var out := ProjectSettings.globalize_path("user://v074_wiki.md")
	var save_dir := ProjectSettings.globalize_path("user://")
	var before := DirAccess.get_files_at(save_dir).size()
	var output := []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--", "--write-wiki=" + out], output, true)
	var said := "\n".join(PackedStringArray(output))
	check(code == 0 and said.contains("wiki: " + out) and not said.contains("SCRIPT ERROR") and FileAccess.get_file_as_string(out) == Wiki.markdown(),
		"--write-wiki writes WIKI.md from the command line, cleanly")
	check(DirAccess.get_files_at(save_dir).size() == before + 1, "and writes nothing else (no save, no journal)")
	var repo := FileAccess.get_file_as_string("res://WIKI.md")
	check(repo == Wiki.markdown(), "WIKI.md in the repo matches the game (if not: godot --headless --path . -- --write-wiki=$PWD/WIKI.md)")


# ----------------------------------------------------------------------- the GUIDE screen
func _hub() -> void:
	var G := GameState
	G.new_game()
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(3)
	hub._tabs.set_tab_title(3, "CREW (3)")
	await _frames(2)
	var btn := hub.find_child("GuideButton", false, false) as Button
	var tb: TabBar = hub._tabs.get_tab_bar()
	var tabs_end: float = hub._tabs.position.x + tb.get_tab_rect(tb.tab_count - 1).end.x
	check(btn != null and btn.text.begins_with("GUIDE") and btn.position.x > tabs_end and btn.get_rect().end.x < (hub.find_child("MenuButton", false, false) as Control).position.x and btn.tooltip_text.contains("F1"),
		"the Smokehouse has a GUIDE button in the tab row, clear of the tabs (even CREW (3)) and the MENU button")
	var gm: GameMenu = hub.game_menu
	var gp: GuidePanel = gm.guide
	btn.pressed.emit()
	await _frames(2)
	check(gm.visible and gp.visible and gp.current == "parts" and gp._title.text == "GUIDE  ·  PARTS AND LANES", "it opens the guide on the Loadout tab's page (parts and lanes)")
	check(gp._text.get_parsed_text().contains("LANES") or gp._text.get_parsed_text().contains("Lanes"), "showing the page")
	check(gp.find_child("Pages", true, false).get_child_count() == Wiki.pages().size(), "with a button for every page")
	(gp._buttons["fuels"] as Button).pressed.emit()
	await _frames(1)
	check(gp.current == "fuels" and (gp._buttons["fuels"] as Button).button_pressed and not (gp._buttons["parts"] as Button).button_pressed, "the page buttons switch pages")
	await _press(KEY_PAGEDOWN)
	var order: Array = Wiki.pages().map(func(p): return String(p["id"]))
	check(gp.current == order[order.find("fuels") + 1], "Page Down goes to the next page")
	await _press(KEY_ESCAPE)
	check(not gp.visible and not gm.visible, "Esc closes it (and the menu it came through)")
	hub.show_tab(hub.TAB_MAP)
	await _frames(2)
	await _press(KEY_F1)
	check(gp.visible and gp.current == "places", "F1 opens it on the Map tab's page (destinations and factions)")
	await _press(KEY_F1)
	check(not gp.visible and not gm.visible, "F1 again closes it")
	hub.open_menu()
	await _frames(2)
	var mb := gm.find_child("GuideButton", true, false) as Button
	check(mb != null and mb.text.contains("GUIDE") and mb.get_index() == gm.status_button.get_index() + 1, "the Esc menu has GUIDE [F1] under the flamethrower sheet")
	mb.pressed.emit()
	await _frames(2)
	check(gp.visible and not gm.menu_panel.visible and gp.current == "places", "it opens the guide on the tab's page")
	gp.close_guide()
	await _frames(1)
	check(gm.visible and gm.menu_panel.visible, "closing it goes back to the menu")
	gm.close()
	hub.queue_free()
	await _frames(2)


func _run() -> void:
	var G := GameState
	G.new_game()
	G.prepare_run()
	var run: RunController = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	await _press(KEY_F1)
	var gm: GameMenu = run.hud._menu
	check(get_tree().paused and gm.visible and gm.guide.visible and gm.guide.current == "runs", "F1 in a run pauses it and opens the runs page")
	await _press(KEY_F1)
	check(not get_tree().paused and not gm.visible, "and F1 again closes it and the fight goes on")
	run.hud.toggle_pause()
	await _frames(1)
	(gm.find_child("GuideButton", true, false) as Button).pressed.emit()
	await _frames(1)
	check(gm.guide.visible and gm.guide.current == "runs", "the pause menu's GUIDE opens the runs page too")
	gm.guide.close_guide()
	gm.close()
	await _frames(1)
	check(not get_tree().paused, "(unpaused after)")
	run.abandon()
	await _frames(2)
	run.queue_free()
	await _frames(2)


func _main_menu() -> void:
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	add_child(menu)
	await _frames(3)
	var b := menu.find_child("GuideButton", true, false) as Button
	check(b != null and b.get_index() == menu.settings_button.get_index() + 1, "the main menu has GUIDE under SETTINGS")
	b.pressed.emit()
	await _frames(1)
	check(menu.guide.visible and menu.guide.current == "start", "it opens on Start here")
	await _press(KEY_ESCAPE)
	check(not menu.guide.visible, "Esc closes it")
	await _press(KEY_F1)
	check(menu.guide.visible, "F1 opens it from the main menu too")
	menu.guide.close_guide()
	menu.queue_free()
	await _frames(2)


func _release() -> void:
	var py := FileAccess.get_file_as_string("res://tools/release/windows_release.py")
	var wf := FileAccess.get_file_as_string("res://.github/workflows/windows-release.yml")
	var pub := FileAccess.get_file_as_string("res://tools/release/public_readme.md")
	check(py.contains("def write_wiki(path)") and py.contains("--write-wiki=") and wf.contains("--wiki build/WIKI.md") and wf.contains("put WIKI.md build/WIKI.md"),
		"every release writes WIKI.md with the game and publishes it to the download repo")
	check(pub.contains("**[The wiki](WIKI.md)**") and pub.contains("| The guide (the wiki, in the game) | F1 |"), "the download page links it, and lists F1")
	var evs := InputMap.action_get_events("guide") if InputMap.has_action("guide") else []
	check(evs.any(func(e): return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_F1), "F1 is the guide's key")
