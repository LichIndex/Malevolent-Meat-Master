extends Node
## Headless UI smoke test: opens the Smokehouse with a rich test save, visits
## every tab, production spot and sub-tab, then "monkey clicks" random enabled
## buttons for a while. Any script error shows up in the log.
##   godot --headless --path . res://tests/hub_test.tscn -- [clicks=600]

var hub: Control
var clicks := 600
var rng := RandomNumberGenerator.new()
var pressed_log := {}
var _settings_backup = null          # v0.6.3: monkey clicks reach the Settings panel; put the player's settings back


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("clicks="):
			clicks = int(a.substr(7))
	rng.seed = 4242
	if FileAccess.file_exists(Settings.PATH):
		_settings_backup = FileAccess.get_file_as_string(Settings.PATH)
	GameState.save_path = "user://test_save.json"
	GameState.new_game()
	var g := GameState
	g.cash = 2000000
	g.mats = {"scrap": 900.0, "bits": 900.0, "chem": 900.0}
	g.upgrades["shed"] = 5
	g.shards = 500
	g.stats["best_threat"] = 12
	g.still_blueprints = FuelDB.ORDER.duplicate()
	g.raw_meat = [{"cut": "ribs", "qty": 30, "value": 7.0, "fresh": 0.9}, {"cut": "brisket", "qty": 6, "value": 18.0, "fresh": 0.5}]
	g.ingredients = {"rad_pepper": 9, "rust_salt": 9, "glow_honey": 9, "sludge_molasses": 9, "bone_marrow": 9, "mushroom_mash": 9}
	g.cooked_meat = [{"cut": "belly", "qty": 12, "value": 6.0, "fresh": 1.0, "taste": [1.0, 4.0, 2.0], "value_mult": 1.0, "recipe": "basic_rub"}]
	g.cat_queue = ["long", "short", "hairless", "mutant", "long"]
	for i in 6:
		g.stash.append(g.random_salvage(10.0))
	g.stash.append(g.random_set_piece("rust_flats", 10.0))
	hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _run() -> void:
	await _frames(3)
	# deterministic tour first
	var pt: ProductionTab = hub.production_tab
	hub.show_tab(hub.TAB_PRODUCTION)
	var sels := [{"kind": "garage"}, {"kind": "freezer"}, {"kind": "pantry"}, {"kind": "shoggoth"}, {"kind": "farm"}]
	for i in WorldDB.PLOT_COUNT:
		sels.append({"kind": "plot", "i": i})
	for id in ["shed", "vat_scrap", "vat_bits", "vat_chem", "catnip"]:
		sels.append({"kind": "dev", "id": id})
	for s in sels:
		pt.select(s)
		await _frames(1)
	for s in WorkbenchPanel.SUBS:
		pt.workbench.sub = s
		pt.select({"kind": "workbench"})
		await _frames(1)
	for s in KitchenPanel.SUBS:
		pt.kitchen.sub = s
		pt.select({"kind": "kitchen"})
		await _frames(1)
	hub.show_tab(hub.TAB_MAP)
	for d in WorldDB.DEST_ORDER:
		hub.map_tab._select(d)
		await _frames(1)
	# v0.8.4: the AUTOMATION tab, every section, both lists, every kind of goal in ADD GOAL
	hub.show_tab(hub.TAB_AUTOMATION)
	GameState.hire_eightball()
	for k in hub.auto_tab.ADD_KINDS:
		hub.auto_tab._form["kind"] = k
		for w in ["eb", "crew"]:
			hub.auto_tab.show_list(w)
			await _frames(1)
	for s in hub.auto_tab.SECTIONS:
		hub.auto_tab.show_section(String(s[0]))
		await _frames(1)
	# v0.7.0: the crew tab, with two cats hired so it has buttons to press
	hub.show_tab(hub.TAB_CREW)
	await _frames(1)
	GameState.hire_cat()
	GameState.hire_cat()
	await _frames(2)
	for e in GameState.crew:
		hub.crew_tab.select(int(e["id"]))
		await _frames(1)
		for slot in ItemDB.SLOTS:
			hub.crew_tab._pick({"slot": slot})
			await _frames(1)
		hub.crew_tab._pick({"tank": 0})
		await _frames(1)
		hub.crew_tab._pick({})
		await _frames(1)
	print("tour ok")
	# monkey clicking
	var done := 0
	var tab_switches := 0
	while done < clicks:
		if rng.randf() < 0.08:
			hub.show_tab(rng.randi_range(0, 5))
			tab_switches += 1
			await _frames(2)
			continue
		var buttons := []
		_collect(hub, buttons)
		if buttons.is_empty():
			await _frames(1)
			continue
		var b: BaseButton = buttons[rng.randi_range(0, buttons.size() - 1)]
		var key: String = (b as Button).text if b is Button and (b as Button).text != "" else String(b.name)
		pressed_log[key] = int(pressed_log.get(key, 0)) + 1
		if b is OptionButton:
			var ob := b as OptionButton
			if ob.item_count > 0:
				var idx := rng.randi_range(0, ob.item_count - 1)
				ob.select(idx)
				ob.item_selected.emit(idx)
		else:
			if b.toggle_mode:
				b.button_pressed = not b.button_pressed
			b.pressed.emit()
		done += 1
		# v0.7.12: the 8-Ball (hired and switched on by a click) would start a run on its own and
		# leave the hub; keep it off so the monkey stays in the Smokehouse
		if GameState.eightball_on():
			GameState.set_eightball(false)
		await _frames(2)
		if done % 50 == 0:
			GameState.time_offset += 120.0     # let pots finish, cats arrive, sales tick
	await _frames(5)
	var g := GameState
	print("monkey: %d clicks, %d tab switches, %d distinct buttons" % [done, tab_switches, pressed_log.size()])
	print("state after: cash=%d stash=%d plots_built=%d sauces=%d pots=%d raw=%d sauced=%d smoker=%d cooked=%d cats=%d" % [
		g.cash, g.stash.size(), g.built_fuels().size(), g.sauces.size(), g.pots.size(), g.raw_count(), g.sauced_count(),
		g.smoker_count(), g.cooked_count(), g.cat_queue.size()])
	var top := pressed_log.keys()
	top.sort_custom(func(a, b): return pressed_log[a] > pressed_log[b])
	print("most clicked: ", top.slice(0, 12))
	# loadout sanity after chaos
	var lo := g.compute_loadout()
	print("loadout ok: flow=%.1f tanks=%d" % [lo["flow"], lo["tanks"].size()])
	# v0.7.0: after the chaos no part is worn by two fighters
	var worn := {}
	var twice := 0
	for slot in g.equipped:
		worn[int(g.equipped[slot])] = true
	for e in g.crew:
		for slot in e["equipped"]:
			var uid := int(e["equipped"][slot])
			if worn.has(uid):
				twice += 1
			worn[uid] = true
	print("crew ok: %d cats, %d trips, parts worn twice: %d" % [g.crew.size(), g.crew.reduce(func(a, e): return a + int(e["trips"]), 0), twice])
	if twice > 0:
		print("FAIL a part is worn by two fighters")
	print("HUB TEST DONE")
	if _settings_backup != null:
		var f := FileAccess.open(Settings.PATH, FileAccess.WRITE)
		f.store_string(_settings_backup)
		f.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.PATH))
	get_tree().quit()


func _collect(n: Node, out: Array) -> void:
	if n is CanvasItem and not (n as CanvasItem).visible:
		return
	if n is BaseButton:
		var b := n as BaseButton
		# skip the scene change and anything that would leave the hub
		var leaves := (b is Button and (b as Button).text.begins_with("FIGHT:")) \
			or String(b.name) in ["MainMenuButton", "QuitButton"]
		if not b.disabled and not leaves:
			out.append(b)
	for c in n.get_children():
		_collect(c, out)
