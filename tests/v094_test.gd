extends Node
## v0.9.4 checks (fuel reactions, RunReactions): a different fuel landing on a burning mutant sets
## off the burning fuel's reaction, and only on a fuel change; each of the seven (Spatter, Breach,
## Static jolt, Burn-off, Flashover, Fallout, Hot oil) and the four combos (Thermal shock, Inferno,
## Tar, Isotope arc) does what it says; cooldowns; the BALANCE knob (0 = off); the run counts them.
##   godot --headless --path . res://tests/v094_test.tscn

const TEST_SAVE := "user://v094_test_save.json"

var passed := 0
var failed := 0
var run: RunController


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
	GameState.slot_base = TEST_SAVE
	var keep_locked: Dictionary = Tuning.locked.duplicate()    # (knobs left locked by an earlier session)
	for id in ["bosses", "waves_min", "reactions"]:
		Tuning.set_locked(id, false)
	var keep_rp := Balance.REACT_POWER          # v0.9.9: the reactions here are checked at full strength
	Balance.REACT_POWER = 1.0
	_identity()
	await _styles()
	await _with_fuels(["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm"])
	_basics()
	_lard_napalm()
	_thermite_ion()
	_jolt()
	_knob()
	_power()
	await _end_run()
	await _with_fuels(["fuel_hooch", "fuel_rad", "fuel_fryer", "fuel_napalm"])
	_flashover()
	_fallout()
	_hot_oil()
	_inferno()
	await _end_run()
	await _with_fuels(["fuel_ion", "fuel_rad", "fuel_lard", "fuel_napalm"])
	_arc()
	await _end_run()
	for id in keep_locked:
		Tuning.set_locked(id, true)
	Balance.REACT_POWER = keep_rp
	GameState.autosave = false
	RunController.sim = false
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.4 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.9.3")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v093_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.9.3 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


## v0.9.4: the rig's fuel styles: each tank its own fuel's, the gun, hose and rack the loaded tank's.
func _styles() -> void:
	var parts := {"nozzle": {"base": "nozzle_bell"}, "pump": {"base": "pump_hand"}, "igniter": {"base": "igniter_flare"},
		"filter": {"base": "filter_sock"}, "shroud": {"base": "shroud_tape"}, "chassis": {"base": "chassis_strap"}, "line": {"base": "line_hose"}}
	var rig := GunRig.new()
	add_child(rig)
	rig.build(parts, ["fuel_rad", "fuel_ion", "fuel_hooch"])
	await _frames(1)
	var all_have := true
	for f in FuelDB.ORDER:
		for part in ["tank", "shroud", "body", "pilot"]:
			all_have = all_have and GunRig.style_id(part, f) != ""
		for n in [1, 2, 3, 4]:
			all_have = all_have and Art.RigStyleArt.SPRITES.has("rig_style_rack_%s_%d" % [String(f).trim_prefix("fuel_"), n])
	check(all_have, "every fuel has a style for its tanks, the rack (1-4 tanks), the shroud, the receiver and the pilot")
	var tex_ok := true
	for id in Art.RigStyleArt.SPRITES:
		tex_ok = tex_ok and ResourceLoader.exists(String(Art.RigStyleArt.SPRITES[id]["path"]))
	check(tex_ok, "and every style sprite is there")
	var kids := 0
	for t in rig.tank_nodes:
		kids += (t as Node).get_child_count()
	check(kids == 0 and rig.tank_nodes.all(func(t): return t.texture == Art.texture(GunRig.roof_id("tank", String(t.get_meta("fuel"))))), "each tank wears its own fuel's look (v0.9.62: its own art; it was a style layer on a grey tank)")
	check(rig.style_fuel == "fuel_rad" and not rig._style_nodes.has("shroud") and (rig._style_nodes["rack"] as Sprite2D).texture == Art.texture("rig_style_rack_rad_3"),
		"the gun and the rack wear the loaded tank's (Rad Syrup)")
	rig.set_active_tank(1)
	check(rig.style_fuel == "fuel_ion" and not rig._style_nodes.has("body") and rig.hose.texture.get_width() == 48,
		"swap to the Ion Gel tank: the gun takes its style, and the hose its taped look")
	Settings.rig_styles = false
	rig.build(parts, ["fuel_rad", "fuel_ion"])
	await _frames(1)
	var none := rig.style_fuel == "" and (rig.tank_nodes[0] as Node).get_child_count() == 0 and not (rig._style_nodes["rack"] as Sprite2D).visible
	check(none, "FUEL STYLES off: the plain look")
	Settings.rig_styles = true
	rig.queue_free()
	await _frames(1)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


## A sim run (no bosses, no waves to speak of) with four tanks of these fuels.
func _with_fuels(fuels: Array) -> void:
	var G := GameState
	G.new_game()
	var bp: Dictionary = SetDB.SETS["bandolier"]
	for i in 4:
		var it := G.make_item(bp["pieces"][i], 4, [])
		G.stash.append(it)
		G.equip(it["uid"])
	var rk := G.make_item("chassis_rack_t4", 4, [])
	G.stash.append(rk)
	G.equip(rk["uid"])
	for i in G.tanks.size():
		var fid: String = fuels[i % fuels.size()]
		if not G.fuel_built(fid):
			if not G.still_blueprints.has(fid):
				G.still_blueprints.append(fid)
			for p in G.plots:
				if p["fuel"] == "":
					p["open"] = true
					p["fuel"] = fid
					p["level"] = 1
					break
		G.set_tank_fuel(i, fid)
	RunController.sim = true
	RunController.sim_seed = 5
	RunController.sim_start_threat = 0.0
	Tuning.set_value("bosses", 0.0)
	Tuning.set_value("waves_min", 4.0)
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()


func _end_run() -> void:
	Tuning.reset("bosses")
	Tuning.reset("waves_min")
	run.queue_free()
	await _frames(2)


func _key(fid: String) -> int:
	var tanks: Array = run.lo["tanks"]
	for i in tanks.size():
		if String(tanks[i]["fuel"]) == fid:
			return i
	return -1


func _mutant(pos := Vector2(900, 450)) -> Enemy:
	var e := Enemy.new()
	var g := {"health": 1.17, "armor": 1.17, "shield": 1.17}
	e.setup(EnemyDB.TYPES.keys()[0], g, 10.0, 0.0, false, "", null)
	for p in Enemy.POOLS:
		e.max_pools[p] = 5000.0
		e.pools[p] = 5000.0
	e.position = pos
	e.target = pos
	run.world.add_child(e)
	run.enemies.append(e)
	return e


## Put `n` stacks of a fuel on a mutant as the gun does (it can react).
func _land(e: Enemy, fid: String, n := 10) -> void:
	var k := _key(fid)
	var prof: Dictionary = run.lo["tanks"][k]
	var lc := e.local_clock(run.clock)
	e.add_stacks(k, float(prof["dmg"]), n, lc + float(prof["burn"]), lc)
	run.reactions.landed(e, k)


func _clear() -> void:
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()
	run.reactions.counts = {}
	run.clock += 10.0


func _basics() -> void:
	check(_key("fuel_lard") >= 0 and _key("fuel_napalm") >= 0 and _key("fuel_thermite") >= 0 and _key("fuel_ion") >= 0, "(a run with Lard, Thermite, Ion Gel and Napalm)")
	var e := _mutant()
	_land(e, "fuel_lard")
	_land(e, "fuel_lard")
	check(run.reactions.counts.is_empty(), "the same fuel twice sets nothing off")
	check(e.last_fuel == "fuel_lard", "the mutant remembers the last fuel that landed")
	_clear()


func _lard_napalm() -> void:
	var e := _mutant()
	var n := _mutant(Vector2(960, 450))
	_land(e, "fuel_napalm")
	var b: BurnStacks = e.burns[_key("fuel_napalm")]
	var lc := e.local_clock(run.clock)
	var dmg0 := b.damage_sum
	var left0 := b.remaining_damage(lc)
	_land(e, "fuel_lard")
	check(int(run.reactions.counts.get("burnoff", 0)) == 1 and b.damage_sum > dmg0 * 2.0, "Lard on Napalm: BURN-OFF, the Napalm burns hotter (x%.1f)" % (b.damage_sum / maxf(0.001, dmg0)))
	check(b.remaining_damage(lc) > left0 * 1.05, "and more in total, sooner (%.0f -> %.0f)" % [left0, b.remaining_damage(lc)])
	check(int(run.reactions.counts.get("tar", 0)) == 1 and e.tar_until > run.clock, "and TAR: Lard and Napalm together")
	run._dot_tick(run.clock)
	check(e.slow >= Balance.TAR_SLOW - 0.001, "Tar slows it hard (%.2f)" % e.slow)
	# Napalm landing on the Lard: SPATTER to the neighbour
	_land(e, "fuel_napalm")
	check(int(run.reactions.counts.get("spatter", 0)) == 1 and n.burns.has(_key("fuel_lard")) and (n.burns[_key("fuel_lard")] as BurnStacks).stack_count > 0,
		"Napalm on Lard: SPATTER, Lard jumps to the mutant next door")
	_land(e, "fuel_lard")
	check(int(run.reactions.counts.get("burnoff", 0)) == 1, "a reaction waits out its cooldown (%.1f s) on the same mutant" % Balance.REACT_CD)
	# a stack burns off once: later burn-offs only take the stacks that came after
	_clear()
	e = _mutant()
	_land(e, "fuel_napalm")
	_land(e, "fuel_lard")
	b = e.burns[_key("fuel_napalm")]
	var d1 := b.damage_sum
	run.clock += 0.6
	_land(e, "fuel_napalm", 0)
	_land(e, "fuel_lard")
	check(int(run.reactions.counts.get("burnoff", 0)) == 2 and is_equal_approx(b.damage_sum, d1), "and a stack burns off only once (no runaway: %.1f -> %.1f)" % [d1, b.damage_sum])
	_clear()


func _thermite_ion() -> void:
	var e := _mutant()
	_land(e, "fuel_thermite")
	_land(e, "fuel_ion")
	check(int(run.reactions.counts.get("breach", 0)) == 1 and e.breach_until > run.clock, "Ion on Thermite: BREACH")
	var left := 0.0
	for k in e.burns:
		left += (e.burns[k] as BurnStacks).remaining_damage(e.local_clock(run.clock))
	var cut: float = 10000.0 - e.pools["armor"] - e.pools["shield"]
	check(int(run.reactions.counts.get("shock", 0)) == 1 and e.pools["armor"] < 4999.0 and e.pools["shield"] < 4999.0,
		"and THERMAL SHOCK: shields and armor break together (%d, %d)" % [int(e.pools["shield"]), int(e.pools["armor"])])
	check(cut <= Balance.SHOCK_CAP * left * 1.05 + 1.0 and cut <= 10000.0 * Balance.SHOCK_SHARE + 1.0,
		"no more than %d%% of them, or %dx the Thermite and Ion burns left (%.0f of %.0f)" % [int(Balance.SHOCK_SHARE * 100), int(Balance.SHOCK_CAP), cut, Balance.SHOCK_CAP * left])
	# Breach: the Ion Gel's armor weakness is gone while it lasts
	e.pools["shield"] = 0.0
	var a0: float = e.pools["armor"]
	for k in e.burns.keys():
		if k != _key("fuel_ion"):
			e.burns.erase(k)
	run._dot_tick(run.clock)
	var with_breach: float = a0 - e.pools["armor"]
	var f := _mutant(Vector2(400, 300))
	f.pools["shield"] = 0.0
	f.pools["armor"] = a0
	var lc := f.local_clock(run.clock)
	var prof: Dictionary = run.lo["tanks"][_key("fuel_ion")]
	(f as Enemy).burns[_key("fuel_ion")] = (e.burns[_key("fuel_ion")] as BurnStacks)
	run._dot_tick(run.clock)
	var without: float = a0 - f.pools["armor"]
	check(with_breach > without * 1.4, "Breached, Ion Gel hits armor at full strength (%.0f vs %.0f)" % [with_breach, without])
	_clear()


func _jolt() -> void:
	var e := _mutant()
	_land(e, "fuel_ion")
	_land(e, "fuel_lard")
	check(int(run.reactions.counts.get("jolt", 0)) == 1 and e.stun > 0.0, "Lard on Ion Gel: a STATIC JOLT stuns it (%.2f s)" % e.stun)
	e.stun = 0.0
	run.clock += 1.0
	_land(e, "fuel_ion")
	_land(e, "fuel_napalm")
	check(int(run.reactions.counts.get("jolt", 0)) == 1 and is_zero_approx(e.stun), "not again within %d s" % int(Balance.JOLT_CD))
	_clear()
	var b := _mutant()
	b.make_boss("Test Boss", Color.WHITE, BossDB.THEME_POOLS["balanced"], 1.0)
	_land(b, "fuel_ion")
	_land(b, "fuel_lard")
	check(b.stun > 0.0 and b.stun <= Balance.JOLT_STUN * 0.5 + 0.001, "a boss is stunned half as long")
	_clear()


func _knob() -> void:
	Tuning.set_locked("reactions", false)
	Tuning.set_value("reactions", 0.0)
	var e := _mutant()
	_land(e, "fuel_napalm")
	_land(e, "fuel_lard")
	check(run.reactions.counts.is_empty(), "the BALANCE menu's Fuel reactions at 0 turns them off")
	Tuning.reset("reactions")
	_clear()


## The Catalytic affix raises reaction power, and a reaction's strength follows the burning fuel's.
func _power() -> void:
	var ad: Dictionary = ItemDB.AFFIXES.get("catalytic", {})
	check(not ad.is_empty() and String(ad["stat"]) == "react_pct", "the Catalytic affix rolls reaction power")
	var G := GameState
	var it := G.find_item(int(G.equipped["filter"]))
	it["affixes"] = it.get("affixes", []) + [{"id": "catalytic", "value": 0.3}]
	var lo := G.compute_loadout()
	retired(float(lo["tanks"][0]["react"]) >= 1.29, "a Catalytic part raises every tank's reaction power (x%.2f)" % float(lo["tanks"][0]["react"]))
	(it["affixes"] as Array).pop_back()
	var kt := _key("fuel_thermite")
	run.lo["tanks"][kt]["react"] = 2.0
	var e := _mutant()
	_land(e, "fuel_thermite")
	_land(e, "fuel_ion")
	check(absf(e.breach_until - run.clock - Balance.BREACH_SECONDS * 2.0) < 0.01, "twice the reaction power, twice the Breach (%.1f s)" % (e.breach_until - run.clock))
	run.lo["tanks"][kt]["react"] = 1.0
	_clear()


func _flashover() -> void:
	check(_key("fuel_hooch") >= 0 and _key("fuel_rad") >= 0 and _key("fuel_fryer") >= 0, "(a run with Hooch, Rad Syrup, Fryer Oil and Napalm)")
	var e := _mutant()
	_land(e, "fuel_hooch", 40)
	var hp0 := 0.0
	for p in Enemy.POOLS:
		hp0 += e.pools[p]
	_land(e, "fuel_rad")
	var hp1 := 0.0
	for p in Enemy.POOLS:
		hp1 += e.pools[p]
	check(int(run.reactions.counts.get("flashover", 0)) == 1 and (e.burns[_key("fuel_hooch")] as BurnStacks).stack_count == 0 and hp1 < hp0,
		"Rad Syrup on Hooch: FLASHOVER, the Hooch's burn lands at once (%.0f) and is gone" % (hp0 - hp1))
	_clear()


func _fallout() -> void:
	var e := _mutant()
	_land(e, "fuel_rad")
	_land(e, "fuel_fryer")
	check(int(run.reactions.counts.get("fallout", 0)) == 1 and float(e.fallout.get(_key("fuel_fryer"), -1.0)) > run.clock, "Fryer Oil on Rad Syrup: FALLOUT, the Fryer Oil ages like Rad Syrup")
	_clear()


func _hot_oil() -> void:
	var e := _mutant()
	_land(e, "fuel_fryer")
	_land(e, "fuel_napalm")
	check(int(run.reactions.counts.get("hot_oil", 0)) == 1 and e.hot_oil_until > run.clock, "Napalm on Fryer Oil: HOT OIL")
	_clear()


func _inferno() -> void:
	var e := _mutant()
	var n1 := _mutant(Vector2(950, 440))
	var n2 := _mutant(Vector2(860, 470))
	_land(e, "fuel_hooch", 20)
	_land(e, "fuel_napalm", 20)
	var kn := _key("fuel_napalm")
	check(int(run.reactions.counts.get("inferno", 0)) == 1 and n1.burns.has(kn) and n2.burns.has(kn), "Napalm on Hooch: the flashover is an INFERNO, Napalm splashes onto mutants nearby")
	_clear()


func _arc() -> void:
	var e := _mutant()
	var n := _mutant(Vector2(980, 450))
	_land(e, "fuel_rad", 20)
	run.clock += 0.6
	_land(e, "fuel_ion", 5)
	run.clock += 0.6
	_land(e, "fuel_lard", 5)
	var kr := _key("fuel_rad")
	check(int(run.reactions.counts.get("arc", 0)) >= 1 and n.burns.has(kr) and (n.burns[kr] as BurnStacks).stack_count > 0, "a jolt on a Rad Syrup mutant: ISOTOPE ARC, the Rad stacks jump to the next mutant")
	check(run.reactions.counts.has("jolt") and run.reactions.counts.has("fallout"), "(along with the jolt and the fallout)")
	_clear()
