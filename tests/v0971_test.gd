extends Node
## v0.9.71: the damage meter (survey dps0971): bars under the loot readout in a fight, two meters on the result
## screen, the fuel view, the keys, and the journal's copy.
## Run: godot --headless --path . res://tests/v0971_test.tscn

const TEST_SAVE := "user://test_save_v0971.json"
var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _press(act: String) -> void:
	var ev := InputEventAction.new()
	ev.action = act
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	await get_tree().process_frame


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.new_game()
	Settings.dps_meter = true

	# the bars
	var t := {"burn:gun": 48.0, "reaction": 21.0, "burn:set": 14.0, "blast": 9.0, "exotic": 5.0, "gear": 2.0, "overkill": 1.0, "set": 0.1}
	var rows: Array = DpsMeter.rows_for(t, DpsMeter.CHANNELS)
	check(rows.size() == 6 and rows.map(func(r): return r[0]) == ["GUN STACKS", "REACTIONS", "SET STACKS", "BLASTS", "EXOTIC", "OTHER"], "the meter shows the top five channels, biggest first, and the rest as OTHER")
	check(String(rows[0][3]) == "48%" and String(rows[5][3]) == "3%" and float(rows[0][4]) < 0.0, "each bar carries its share of the whole")
	var marked: Array = DpsMeter.rows_for(t, DpsMeter.CHANNELS, {"burn:gun": 30.0, "reaction": 10.0}, {"burn:gun": 9800.0, "reaction": 420.0})
	check(is_equal_approx(float(marked[0][4]), 0.75) and is_equal_approx(float(marked[1][4]), 0.25) and is_equal_approx(float(marked[2][4]), 0.0), "and the bosses' share of each channel, for the white line")
	check(String(marked[0][3]) == "9.8K  48%" and String(marked[1][3]) == "420  21%", "with damage a second beside it in a fight")
	check(DpsMeter.short(950.0) == "950" and DpsMeter.short(9100.0) == "9.1K" and DpsMeter.short(2100000.0) == "2.1M", "numbers are short: 950, 9.1K, 2.1M")
	check(DpsMeter.rows_for({}, DpsMeter.CHANNELS).is_empty(), "no damage, no bars")
	var cols := {}
	for k in DpsMeter.CHANNELS:
		cols[String(DpsMeter.CHANNELS[k][1])] = true
	check(cols.size() >= DpsMeter.CHANNELS.size() - 1, "each channel has its own colour (STACKS, the old name, shares GUN STACKS')")

	RunController.sim = false
	G.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 3:
		await get_tree().process_frame
	for e0 in run.enemies:
		e0.dead = true
	var hud: RunHUD = run.hud

	# the fuel tally
	var tank_fuel := String(run.lo["tanks"][0]["fuel"])
	Enemy.tally = {}
	Enemy.tally_boss = {}
	Enemy.tally_fuel = {}
	Enemy.tally_fuel_boss = {}
	var e := Enemy.new()
	e.setup("shambler", run.growth, 0.0, 1.0, false)
	add_child(e)
	e.pools["health"] = 100000.0
	var mults := {"health": 1.0, "shield": 1.0, "armor": 1.0}
	Enemy.fuel = tank_fuel
	e.apply_burn(6.0, mults)
	e.apply_burn(2.0, mults)
	e.boss = true
	Enemy.fuel = tank_fuel
	e.apply_burn(4.0, mults)
	check(is_equal_approx(float(Enemy.tally_fuel.get(tank_fuel, 0.0)), 10.0) and is_equal_approx(float(Enemy.tally_fuel.get("other", 0.0)), 2.0)
		and is_equal_approx(float(Enemy.tally_fuel_boss.get(tank_fuel, 0.0)), 4.0) and Enemy.fuel == "",
		"damage is tallied by the fuel that dealt it (and as OTHER when no fuel did), with the bosses' share apart")
	var look: Dictionary = run.fuel_look()
	check(look.has(tank_fuel) and look.has("other") and String(look[tank_fuel][0]) == String(run.lo["tanks"][0]["name"]).to_upper(), "the fuel view names the tanks on the gun")

	# in the fight
	var panel: Control = hud._meter_panel
	var loot: Control = hud._loot_panel
	hud.update_meter(true)
	await get_tree().process_frame
	check(panel.visible and panel.position.y >= loot.position.y + loot.size.y and hud._wave_label.position.y >= panel.position.y + panel.size.y, "the meter sits under the loot readout, and the wave line under the meter")
	check(hud._meter.title == "DAMAGE" and hud._meter.right.ends_with("/S") and hud._meter.row_count() >= 1 and hud._meter.foot.contains("[M]") and hud._meter.foot.contains("[N]") and hud._meter.foot.contains("[V]"),
		"it shows damage a second at the top and its keys at the foot")
	await _press("meter_tab")
	check(hud.meter_tab == 1 and hud._meter.title == "ON BOSSES" and hud._meter.tab == 1, "N flips it to what bosses took")
	await _press("meter_view")
	check(hud.meter_fuels and hud._meter.row_names() == [String(look[tank_fuel][0])], "V flips it to fuels")
	await _press("meter_view")
	await _press("meter_tab")
	check(hud.meter_tab == 0 and not hud.meter_fuels, "and both flip back")
	await _press("meter")
	check(not panel.visible and not Settings.dps_meter and is_equal_approx(hud._wave_label.position.y, 330.0), "M hides it, and the wave line goes back up")
	var cf := ConfigFile.new()
	cf.load(Settings.PATH)
	check(cf.get_value("video", "dps_meter", true) == false, "the game remembers")
	await _press("meter")
	check(panel.visible and Settings.dps_meter, "M shows it again")
	check(InputMap.has_action("meter") and InputMap.has_action("meter_tab") and InputMap.has_action("meter_view"), "the three keys are actions you can rebind")

	# the result screen
	var res := {"channels": {"burn:gun": 600.0, "blast": 400.0}, "channels_boss": {"burn:gun": 80.0}, "time": 10.0}
	hud.fill_result_meters(res)
	var ms: Array = hud._result_meters.get_children().filter(func(c): return not c.is_queued_for_deletion())
	check(ms.size() == 2 and ms[0].title == "DAMAGE" and ms[1].title == "ON BOSSES" and ms[0].right == "1.0K   100/S" and ms[1].right == "80", "the result screen shows two meters: the whole run with its total and average damage a second, and what bosses took")
	check(ms[0].row_names() == ["GUN STACKS", "BLASTS"] and not panel.visible, "with the same bars, and the fight's meter gone")
	var hs: String = (load("res://scripts/run/hud.gd") as GDScript).source_code
	check(not hs.contains("_stat_line(\"DAMAGE\"") and hs.contains("fill_result_meters(r)"), "and the two text lines are gone")
	hud.fill_result_meters({"channels": {"burn:gun": 5.0}, "channels_boss": {}, "time": 3.0})
	ms = hud._result_meters.get_children().filter(func(c): return not c.is_queued_for_deletion())
	check(ms.size() == 1, "no boss damage, no boss meter")

	# the journal
	var sh: Dictionary = G.meter_shares({"burn:gun": 600.0, "blast": 397.0, "set": 3.0})
	check(sh == {"burn:gun": 60, "blast": 40}, "the journal keeps a run's meter as whole percents")
	check(CareerLog.meter_line(sh) == "GUN STACKS 60%, BLASTS 40%" and CareerLog.meter_line({}) == "none", "and the career log writes it out")
	var gs: String = (load("res://scripts/autoload/game_state.gd") as GDScript).source_code
	check(gs.contains("d[\"dmg\"] = meter_shares") and gs.contains("d[\"dmg_boss\"] = meter_shares") and (load("res://scripts/data/career_log.gd") as GDScript).source_code.contains("damage by run"), "for every run")

	e.queue_free()
	run.queue_free()
	await get_tree().process_frame
	print("\nv0.9.71 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
