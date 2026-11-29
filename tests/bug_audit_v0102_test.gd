extends Node
## v0.10.2 Codebase Audit Regression Suite:
## Verifies Seasoned Oil frame stability, instant lethal kill reaping & lethal shell rule events,
## Gatling Drum secondary barrel fuel/heat clamping, early swap & fl_snap volley counting,
## GameState UNDO named-material refunds, "exo" 8-Ball named-material routing, prestige cat traits,
## slot-reset cache isolation, multi-keystone ScoreFit, and clean Hub/tab signal disconnection.

const TEST_SAVE := "user://bug_audit_v0102_test_save.json"
const ALL_FUELS := ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch", "fuel_rad", "fuel_fryer"]
var passed := 0
var failed := 0
var G
var run: RunController


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _mutant(pos: Vector2, sh := 0.0, ar := 0.0, hp := 100.0) -> Enemy:
	var e := Enemy.new()
	var g := {"health": 1.0, "armor": 1.0, "shield": 1.0}
	e.setup(EnemyDB.TYPES.keys()[0], g, 0.0, 0.0, false, "", null)
	e.max_pools = {"shield": sh, "armor": ar, "health": hp}
	e.pools = {"shield": sh, "armor": ar, "health": hp}
	e.position = pos
	e.target = pos
	run.world.add_child(e)
	run.enemies.append(e)
	return e


func _open_fuels() -> void:
	for i in ALL_FUELS.size():
		var fid: String = String(ALL_FUELS[i])
		if fid != "fuel_lard":
			var p: Dictionary = G.plots[i]
			p["open"] = true
			p["fuel"] = fid
			p["level"] = 5
			p["tank_level"] = 5


func _stop_run() -> void:
	if is_instance_valid(run):
		run.set_process(false)
		run.queue_free()
		run = null
	await _frames(2)


func _ready() -> void:
	await get_tree().process_frame
	G = GameState
	G.autosave = false
	G.save_path = TEST_SAVE
	Settings.fire_quality = 0
	FireSim.auto_quality = false

	await _test_seasoned_oil()
	await _test_instant_kill_and_rules()
	await _test_gatling_drum()
	await _test_arch_swap_and_fl_snap()
	_test_gamestate_and_scorefit()
	await _test_hub_signal_cleanup()

	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _test_seasoned_oil() -> void:
	G.new_game()
	_open_fuels()
	var exo: Dictionary = G.make_item("exo_fryer_line_3", 4, [], "")
	G.stash.append(exo)
	G.equipped["line"] = exo["uid"]
	G.tanks = [{"fuel": "fuel_fryer"}]
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	run.set_process(false)
	var th := run.player.thrower
	run.xr._season = 8
	th.fuel[0] = 1.2
	for i in 20:
		run.xr.frame(0.016)
	check(run.xr._season == 8, "Seasoned Oil keeps stacks across frame(delta) while fuel < 2.0 (got %d)" % run.xr._season)
	run.xr.on_dry(th)
	check(run.xr._season == 4, "Seasoned Oil halves stacks once on ran_dry (8 -> %d)" % run.xr._season)
	await _stop_run()


func _test_instant_kill_and_rules() -> void:
	# 1. Plated mutant killed instantly by Flashpoint triggers plates_broken and dies immediately
	G.new_game()
	_open_fuels()
	var fp: Dictionary = G.make_item("key_flashpoint", 4, [], "")
	var pump: Dictionary = G.make_item("pump_booster_t4", 4, [], "")
	G.stash.append_array([fp, pump])
	G.equipped["igniter"] = fp["uid"]
	G.equipped["pump"] = pump["uid"]
	G.tanks = [{"fuel": "fuel_thermite"}]
	G.destination = "rust_flats"
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	run.set_process(false)
	run.rule = "plates"
	for old in run.enemies.duplicate():
		old.vanish()
	run.enemies.clear()
	var mz := run.player.muzzle_position()
	var aim_dir := Vector2.from_angle(run.player.aim_radians())
	var e := _mutant(mz + aim_dir * 90.0, 0.0, 20.0, 20.0)
	e.plate = true
	e.at_truck = true
	e.bite_wait = 0.0
	run._pile.append(e)
	var hp_before := run.player.hp
	run._on_units_fired(12, 0)
	check(e.dead, "Flashpoint lethal hit reaps mutant immediately without waiting for 0.25s _dot_tick")
	check(run.kills >= 1, "Instant kill increments run.kills immediately (%d)" % run.kills)
	check(run.plates_broken == 1, "Lethal plate break still awards plates_broken (%d)" % run.plates_broken)
	run._bite_t = 0.0
	run._bites(0.016)
	check(run.player.hp == hp_before, "Reaped 0-HP mutant in _pile cannot bite the pig")

	# 2. Shielded mutant killed instantly on radiation map triggers rad_jolts
	run.rule = "radiation"
	var es := _mutant(mz + aim_dir * 90.0, 10.0, 0.0, 10.0)
	run._on_units_fired(60, 0)
	check(es.dead and run.rad_jolts == 1, "Lethal shield break on radiation map triggers rad_jolts (%d)" % run.rad_jolts)
	await _stop_run()


func _test_gatling_drum() -> void:
	G.new_game()
	_open_fuels()
	var gt: Dictionary = G.make_item("key_gatling_drum", 4, [], "")
	G.stash.append(gt)
	G.equipped["chassis"] = gt["uid"]
	G.tanks = [{"fuel": "fuel_thermite"}, {"fuel": "fuel_ion"}]
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	run.set_process(false)
	for old in run.enemies.duplicate():
		old.vanish()
	run.enemies.clear()
	var th := run.player.thrower
	th.set_process(false)
	th.active = 0
	th.fuel[0] = 0.0
	th.fuel[1] = 1.4
	th.heat = 0.0
	th._streak_t = 0.0
	th._streak_heat = 0.0
	th._streak_extra = 0.0
	th._fuel_units.clear()
	th.bot_trigger = 1
	var gt_c := th.mech("gt_cost_share", 1.0) if th.mech("gt_cost_share") > 0.0 else 1.0
	th.fuel[1] = gt_c * 1.4
	var fired_sec := [0]
	var fired_act := [0]
	th.units_fired.connect(func(u: int, tk: int):
		if tk == 0:
			fired_act[0] += u
		elif tk == 1:
			fired_sec[0] += u)
	th._acc = 3.2
	th._process(0.001)
	check(fired_act[0] == 0, "Dry active barrel fires 0 own units (%d)" % fired_act[0])
	check(fired_sec[0] == 1, "Secondary barrel clamps fired units to available fuel (expected 1, got %d)" % fired_sec[0])
	check(int(th._fuel_units.get("fuel_ion", 0)) == 1, "Secondary Gatling barrel records _fuel_units (%d)" % int(th._fuel_units.get("fuel_ion", 0)))
	var gt_h := th.mech("gt_heat_share", 1.0) if th.mech("gt_heat_share") > 0.0 else 1.0
	var want_heat := float(th.tanks[1]["heat"]) * gt_h
	check(absf(th.heat - want_heat) < 0.5, "Dry active barrel adds no phantom own-barrel heat (got %.2f vs %.2f)" % [th.heat, want_heat])
	await _stop_run()


func _test_arch_swap_and_fl_snap() -> void:
	G.new_game()
	_open_fuels()
	var ch: Dictionary = G.make_item("chassis_carousel_t4", 4, [], "")
	var b_pieces: Array = []
	for pid in SetDB.SETS["bandolier"]["pieces"]:
		var sd: Dictionary = ItemDB.part_def(String(pid))
		if String(sd.get("slot", "")) not in ["chassis", "igniter"]:
			b_pieces.append(G.make_item(String(pid), 4, [], ""))
			if b_pieces.size() >= 2:
				break
	var ig: Dictionary = G.make_item("igniter_flash_t4", 4, [], "flashburn")
	G.stash.append_array([ch, b_pieces[0], b_pieces[1], ig])
	G.equipped["chassis"] = ch["uid"]
	G.equipped[ItemDB.part_def(String(b_pieces[0]["base"]))["slot"]] = b_pieces[0]["uid"]
	G.equipped[ItemDB.part_def(String(b_pieces[1]["base"]))["slot"]] = b_pieces[1]["uid"]
	G.equipped["igniter"] = ig["uid"]
	G.tanks = [{"fuel": "fuel_lard"}, {"fuel": "fuel_hooch"}]
	G.prepare_run()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await _frames(3)
	run.set_process(false)
	for old in run.enemies.duplicate():
		old.vanish()
	run.enemies.clear()
	run.clock = 0.05
	var th := run.player.thrower
	th.active = 1
	th._last_swap = 0.05
	run.arch_rules._sync_swap_state()
	check(run.arch_rules._swap_free_until > 0.05, "Swap at t=0.05s before first 0.25s tick triggers Bandolier 2 swap window")

	var mz := run.player.muzzle_position()
	var aim_dir := Vector2.from_angle(run.player.aim_radians())
	for k in 3:
		_mutant(mz + aim_dir * (80.0 + k * 15.0), 0.0, 0.0, 5000.0)
	run.clock = 2.0
	run._on_units_fired(2, 1)
	var snaps := int(run.arch_rules.counts.get("fl_snap", 0))
	check(snaps == 1, "fl_snap increments once per volley across 3 hit mutants (got %d)" % snaps)
	await _stop_run()


func _test_gamestate_and_scorefit() -> void:
	# 1. UNDO refunds spent named materials
	G.new_game()
	G.add_named("ichor", 3, "test")
	G.add_named("tro_rust_flats", 2, "test")
	var u: Dictionary = G._undo_begin()
	G.named["ichor"] = 1
	G.named["tro_rust_flats"] = 0
	G._undo_end(u, ["imbued nozzle"])
	var ok_undo: bool = G.kit_undo_apply()
	check(ok_undo and G.named_count("ichor") == 3 and G.named_count("tro_rust_flats") == 2,
		"kit_undo_apply refunds spent named materials (ichor=%d, tro=%d)" % [G.named_count("ichor"), G.named_count("tro_rust_flats")])

	# 2. "exo" goal_plan routes to farm missing named materials instead of blocking
	G.new_game()
	for d in WorldDB.DEST_ORDER:
		G.best_threat_at[d] = 40
	G.stats["best_threat"] = 40
	for id in WorldDB.UPGRADES:
		G.upgrades[id] = 5
	for f in WorldDB.FACTIONS:
		G.rep[f] = 99999.0
		G.favor[f] = 9999.0
	var xid := "exo_fryer_line_3"
	G.exotic_blueprints.append(xid)
	for m in ExoticDB.MAT_ORDER:
		G.exo_mats[m] = 99
	G.cash = 5000000
	G.mats = {"scrap": 99999.0, "bits": 99999.0, "chem": 99999.0}
	G.shards = 9999
	G.named.clear()
	var plan: Dictionary = G.goal_plan({"kind": "exo", "exo": xid, "count": 1}, 0, false)
	check(plan.has("dest") and not plan.has("blocked"),
		"8-Ball 'exo' goal routes to farm missing named materials instead of blocking (%s)" % str(plan))

	# 3. new_truck() preserves kept crew cat traits and empty tanks
	G.new_game()
	G.legacy = {"level": 0, "berries": 0, "spent": 0, "shop": {}, "oneoffs": {"cat": 1}, "respec": 0, "trucks": []}
	G.stats["best_threat"] = 35
	G.stats["runs"] = 10
	G.crew = [{"id": 1, "name": "Biscuit", "coat": "orange", "trait": "scrappy", "equipped": {}, "tanks": [], "trip": {}, "rest_until": 0.0, "trips": 4, "kills": 120, "report": {}}]
	var ok_nt: bool = G.new_truck()
	check(ok_nt and G.crew.size() == 1 and String(G.crew[0].get("trait", "")) == "scrappy" and (G.crew[0]["tanks"] as Array).is_empty(),
		"new_truck() preserves kept crew cat trait and empty tanks (%s)" % str(G.crew[0] if not G.crew.is_empty() else {}))

	# 4. _reset_state() clears _kit_before and bumps _rev
	G._kit_before = {"eq": {"line": 99}, "tanks": []}
	G.finished_cards = [{"product": "OLD"}]
	var rev0: int = G._rev
	G._reset_state()
	check(G._kit_before.is_empty() and G.finished_cards.is_empty() and G._rev > rev0,
		"_reset_state() clears _kit_before, finished_cards, and increments _rev")

	# 5. Multi-keystone ScoreFit sums all worn keystones
	var fx1 := ScoreFit.fx({"keystones": ["can_opener"], "keystone": "can_opener"})
	var fx2 := ScoreFit.fx({"keystones": ["can_opener", "trophy_rack"], "keystone": "trophy_rack"})
	check(absf(fx2 - (fx1 + float(ScoreFit.W_KEY["trophy_rack"]))) < 0.0001,
		"ScoreFit.fx sums multiple keystones when lo['keystones'] has >1 entry (%.4f vs %.4f)" % [fx2, fx1])


func _test_hub_signal_cleanup() -> void:
	G.new_game()
	var c0: int = G.changed.get_connections().size()
	var e0: int = G.eb_told.get_connections().size()
	var w0: int = G.wallet_changed.get_connections().size()
	var k0: int = G.kitchen_changed.get_connections().size()
	var s0: int = Settings.changed.get_connections().size()
	var d0: int = DebugLog.toggled.get_connections().size()
	var hub := (load("res://scenes/hub.tscn") as PackedScene).instantiate()
	add_child(hub)
	await _frames(3)
	remove_child(hub)
	hub.free()
	await _frames(2)
	check(G.changed.get_connections().size() == c0, "No leaked GameState.changed connections after freeing Hub (%d vs %d)" % [G.changed.get_connections().size(), c0])
	check(G.eb_told.get_connections().size() == e0, "No leaked GameState.eb_told connections after freeing Hub (%d vs %d)" % [G.eb_told.get_connections().size(), e0])
	check(G.wallet_changed.get_connections().size() == w0, "No leaked GameState.wallet_changed connections after freeing Hub (%d vs %d)" % [G.wallet_changed.get_connections().size(), w0])
	check(G.kitchen_changed.get_connections().size() == k0, "No leaked GameState.kitchen_changed connections after freeing Hub (%d vs %d)" % [G.kitchen_changed.get_connections().size(), k0])
	check(Settings.changed.get_connections().size() == s0, "No leaked Settings.changed connections after freeing Hub (%d vs %d)" % [Settings.changed.get_connections().size(), s0])
	check(DebugLog.toggled.get_connections().size() == d0, "No leaked DebugLog.toggled connections after freeing Hub (%d vs %d)" % [DebugLog.toggled.get_connections().size(), d0])
