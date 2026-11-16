extends Node
## v0.9.63 checks (the big rework; this file grows as the items land).
##   godot --headless --path . res://tests/v0963_test.tscn

var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("  FAIL: %s" % what)


func _ready() -> void:
	var G := GameState
	G.save_path = "user://v0963_test_save.json"
	G.new_game()
	G.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await get_tree().process_frame
	await get_tree().process_frame
	_marks(run)
	_feed(run)
	_reaction(run)
	await _rail(run)
	_field(run)
	_waves(run)
	await _bites(run)
	_calls(run)
	run.queue_free()
	await get_tree().process_frame
	await _equip()
	_parts()
	print("v0.9.63 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


## Item 2: no elite or boss glow, no shield bubble, no boss head piece; the overhead marks stay.
func _marks(run) -> void:
	run._spawn_boss()
	var boss: Enemy = run.enemies[-1]
	check(boss.boss and boss._aura == null and boss._piece == null and boss.boss_piece == "", "a boss has no glow and no head piece")
	check(boss._mark != null and boss._mark.texture == Art.frame_texture("fx_boss_mark"), "it keeps its mark overhead")
	check(boss._bubble == null, "and no shield bubble")
	var e := Enemy.new()
	e.setup("skitter", run.growth, 5.0, 1.0, true, EnemyDB.pick_art("skitter", run.spawn_rng, "shield"), run.jitter_rng)
	run.world.add_child(e)
	check(e.elite and e._aura == null and e._mark != null and e._mark.texture == Art.frame_texture("fx_elite_mark"), "an elite has no glow and keeps its mark")
	check(e._glow != null, "a mutant on fire still glows with the heat")
	var shielded := false
	for id in EnemyDB.TYPES:
		if float(EnemyDB.TYPES[id]["shield"]) > 0.0:
			var s := Enemy.new()
			s.setup(id, run.growth, 5.0, 1.0, false, EnemyDB.pick_art(id, run.spawn_rng, "shield"), run.jitter_rng)
			run.world.add_child(s)
			shielded = s.max_pools["shield"] > 0.0 and s._bubble == null
			s.queue_free()
			break
	check(shielded, "a shielded mutant has its shield (in its bar) and no bubble")
	e.queue_free()


## Item 3: drops and the Shoggoth's cut are a three-line feed in the RAW CUTS window.
func _feed(run) -> void:
	var hud = run.hud
	check(hud._feed_labels.size() == 3 and hud._loot_panel.is_ancestor_of(hud._feed_labels[0]), "three feed lines inside the RAW CUTS window")
	var floats: int = run.numbers.get_child_count() if run.numbers.has_method("get_child_count") else 0
	run._feed("SHOGGOTH -1", Color.GREEN)
	run._feed("+3 SCRAP", Color.WHITE)
	check(hud._feed_labels[2].text == "+3 SCRAP" and hud._feed_labels[1].text == "SHOGGOTH -1" and hud._feed_labels[0].text.strip_edges() == "", "the newest line is at the bottom")
	run._feed("+1 CHEM", Color.WHITE)
	run._feed("+1 GARLIC", Color.WHITE)
	check(hud._feed_labels[0].text == "+3 SCRAP" and hud._feed_labels[2].text == "+1 GARLIC", "a fourth line pushes the oldest out")
	hud._tick_feed(hud.FEED_SECONDS + 0.1)
	check(hud._feed_labels[2].text.strip_edges() == "" and hud._feed.is_empty(), "lines fade after %d seconds" % int(hud.FEED_SECONDS))
	var src := FileAccess.get_file_as_string("res://scripts/run/run.gd")
	run._feed("SHOGGOTH -1", Color.GREEN, "shog")
	run._feed("SHOGGOTH -2", Color.GREEN, "shog")
	check(hud._feed.size() == 1 and hud._feed_labels[2].text == "SHOGGOTH -2" and hud.feed_has("shog"), "the Shoggoth's cuts count up on one line while it shows")
	hud._tick_feed(hud.FEED_SECONDS + 0.1)
	check(not src.contains("_feed(\"+%d CHEM\"") and not src.contains("INGREDIENTS[ing][\"name\"]).to_upper(), Color(WorldDB.INGREDIENTS[ing][\"color\"]))\n\t\t_feed"), "materials and ingredients stay out of the feed")
	check(src.contains("_feed((\"FILTERED: \"") and src.contains("_feed(\"KEYSTONE: \""), "every part that drops is a feed line")
	check(not src.contains("_num(center + Vector2(0, -50), \"SHOGGOTH") and src.contains("_feed(\"SHOGGOTH -%d\""), "the Shoggoth's -1 no longer floats over the field")


## Item 4: a reaction is one line under the notices, with what it does in small text.
func _reaction(run) -> void:
	var hud = run.hud
	for id in RunReactions.NAMES:
		check(String(RunReactions.SAYS.get(id, "")) != "", "%s says what it does" % RunReactions.NAMES[id])
	var e: Enemy = run.enemies[0] if not run.enemies.is_empty() else null
	if e == null:
		run._spawn_wave()
		e = run.enemies[0]
	run.reaction_fx(e, "shock", 0)
	check(hud._react.text == "THERMAL SHOCK!" and hud._react_say.text == RunReactions.SAYS["shock"] and hud._react.modulate.a == 1.0, "a reaction shows its name and what it does")
	check(hud._react.get_theme_font_size("font_size") > hud._react_say.get_theme_font_size("font_size"), "the explanation is the smaller text")
	check(hud._react.position.y > hud._banner.position.y and hud._react.position.y < hud._banner.position.y + 80.0 and hud._react_say.position.y > hud._react.position.y, "it sits just under the notices, the explanation under the name")
	run.reaction_fx(e, "shock", 0)
	run.reaction_fx(e, "shock", 0)
	check(hud._react.text == "THERMAL SHOCK x3", "going off again counts up instead of stacking words (%s)" % hud._react.text)
	run.reaction_fx(e, "jolt", 0)
	check(hud._react.text == "JOLT!", "a different reaction takes the line")
	hud._tick_reaction(hud.REACT_SECONDS + 0.1)
	check(hud._react.modulate.a == 0.0 and hud._react_say.modulate.a == 0.0, "and it fades")


## Item 7: the deck's rail leaves with the truck.
func _rail(run) -> void:
	check(run.truck_rail != null and run.truck_rail.position == run.truck.position, "the rail sits on the truck")
	run.truck.position.x -= 400.0
	run._process(0.016)
	check(run.truck_rail.position == run.truck.position, "the truck moves: the rail goes with it")
	run.truck.visible = false
	run._process(0.016)
	check(not run.truck_rail.visible, "and hides with it")
	run.truck.visible = true
	await get_tree().process_frame


## Item 8: the field is drawn for a 1920 x 1080 screen.
func _field(run) -> void:
	check(is_equal_approx(Balance.FIELD, 1.5) and Balance.NATIVE == Vector2(1920, 1080), "the field is laid out for 1920 x 1080: a field unit is 1.5 px there")
	check(is_equal_approx(Balance.ARENA_BOTTOM - Balance.ARENA_TOP, 240.0) and is_equal_approx((Balance.ARENA_BOTTOM - Balance.ARENA_TOP) * Balance.FIELD, 360.0), "the lanes are the bottom third: 360 px of a 1080 screen")
	run._fit_view(Vector2(1920, 1080))
	check(is_equal_approx(run.scale.x, 1.5) and is_equal_approx(run.field_scale, 1.5), "at 1920 x 1080 the fight is drawn 1.5 times its own units")
	check(is_equal_approx(run.truck.global_scale.x, 1.0) and is_equal_approx(run.player.global_scale.x, 1.0), "the truck and the pig stay pixel for pixel")
	run._fit_view(Vector2(1280, 720))
	check(is_equal_approx(run.field_scale, 1.0), "a 1280 x 720 window shrinks the whole picture to fit")
	run._fit_view(Vector2(2560, 1440))
	check(is_equal_approx(run.field_scale, 1.5) and is_equal_approx(run._view.y, 960.0), "a 2560 x 1440 screen shows more of the field")
	check(run.fire_sim == null or (run.fire_sim.arena.y >= 960.0 and run.fire_sim.arena.x >= 1700.0 - run.VIEW_LEFT - 8.0), "and the fire and smoke cover all of it")
	check(FireSim.arena_for(Vector2(1250, 720)) == Vector2(1280, 720) and FireSim.arena_for(Vector2(9000, 9000)) == FireSim.ARENA_MAX, "the fire's field is never smaller than 1280 x 720 nor bigger than its cap")
	run._fit_view(Vector2(3840, 2160))
	check(is_equal_approx(run.field_scale, 2.25), "a 4K screen draws the 1440 field bigger")
	run._fit_view(Settings.screen_size())
	var e := Enemy.new()
	e.setup("shambler", run.growth, 0.0, 1.0, false)
	check(is_equal_approx(e.height * Balance.FIELD, e.body_h) and e.hit_offset.is_equal_approx(e.body_at / Balance.FIELD), "a mutant's height and hit point are in field units")
	e.free()


## Item 9: the waves, in five settings.
func _waves(run) -> void:
	check(is_equal_approx(Balance.WAVES_PER_MIN, 10.0) and Balance.WAVE_START == 1 and Balance.WAVE_CAP == 4 and is_equal_approx(Balance.TOUGH_PER_THREAT, 0.18) and is_equal_approx(Balance.BITE_EVERY, 1.5),
		"the five settings: 10 waves a minute, 1 mutant a wave growing to 4, +18% toughness a level, 1.5 s between bites")
	var src: String = (load("res://scripts/data/balance.gd") as GDScript).source_code
	for gone in ["SPAWN_INTERVAL_START", "PACK_CHANCE_MAX", "WAVE_SHARE_START", "WAVE_TOUGH_EXP", "TUNE_DENSITY", "BASE_DENSITY"]:
		check(not src.contains("static var " + gone) and not src.contains("const " + gone), "the old setting %s is gone" % gone)
	check(Balance.wave_size(0.0) == 1 and Balance.wave_size(2.0) == 2 and Balance.wave_size(6.0) == 4 and Balance.wave_size(40.0) == 4, "a wave grows by one mutant every 2 threat levels and stops at 4")
	check(is_equal_approx(Balance.wave_rate(40.0), 10.0 / 60.0 * 4.0), "at most 40 mutants a minute")
	check(is_equal_approx(Balance.wave_tough(0.0), 1.0) and is_equal_approx(Balance.wave_tough(12.0), 3.16) and is_equal_approx(Balance.wave_tough(30.0), 3.16), "toughness climbs to x3.16 by threat 12 and holds")
	check(Balance.loot_weight(12.0) > Balance.loot_weight(0.0) and Balance.loot_weight(0.0) > 1.0, "each mutant's drops count for the old crowd (x%.1f at threat 0, x%.1f at 12)" % [Balance.loot_weight(0.0), Balance.loot_weight(12.0)])
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()
	run._pile.clear()
	run.threat = 30.0
	run.threat_level = 30
	var most := 0
	for i in 30:
		run.next_wave = []
		var plan: Array = run._plan_wave()
		most = maxi(most, plan.size())
	check(most == Balance.WAVE_CAP, "no wave is planned bigger than the cap (%d)" % most)
	run._count_mult = 2.0
	var p2: Array = run._plan_wave()
	check(p2.size() == Balance.WAVE_CAP and is_equal_approx(run._wave_owed, 2.0), "a crowd multiplier keeps the cap and brings the next wave sooner (x%.1f)" % run._wave_owed)
	run._count_mult = 1.0
	var horn: Array = run._plan_wave(Balance.HOT_WAVE_MULT, true)
	check(horn.size() == Balance.HORN_WAVE, "the horn's wave stays big (%d)" % horn.size())
	run._wave_owed = 1.0
	for i in 12:
		run.next_wave = []
		run._spawn_wave()
	check(run._alive_ordinary() == Balance.ALIVE_CAP, "never more than %d ordinary mutants alive (%d)" % [Balance.ALIVE_CAP, run._alive_ordinary()])
	var ord: Array = run.enemies.filter(func(x): return not x.elite and not x.boss)
	check(not ord.is_empty() and ord[0].loot_mult >= Balance.loot_weight(30.0) - 0.01, "an ordinary mutant carries the loot weight (x%.1f)" % (ord[0].loot_mult if not ord.is_empty() else 0.0))
	var el: Array = run.enemies.filter(func(x): return x.elite and not x.boss)
	check(float(el.size()) <= Balance.ALIVE_CAP * 0.75, "elites are held to a share of the waves (%d of %d)" % [el.size(), run.enemies.size()])


## Item 9: mutants at the truck bite in turn.
func _bites(run) -> void:
	run.set_process(false)
	run.set_physics_process(false)
	var p = run.player
	p.hp = 10
	p.temp_hp = 0.0
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()
	run._pile.clear()
	run._bite_t = 0.0
	var pile := []
	for i in 5:
		var e := Enemy.new()
		e.setup("shambler", run.growth, 0.0, 1.0, false)
		e.position = Balance.ENEMY_TARGET
		e.target = Balance.ENEMY_TARGET
		run.world.add_child(e)
		run.enemies.append(e)
		e.at_truck = true
		e.bite_wait = 0.0
		run._pile.append(e)
		pile.append(e)
	run._bites(0.016)
	check(p.hp == 9 and run.enemies.size() == 4 and not run.enemies.has(pile[0]), "five at the truck: the first bites, the other four wait (HP %d)" % p.hp)
	run._bites(Balance.BITE_EVERY - 0.1)
	check(p.hp == 9, "no second heart goes inside %.1f s" % Balance.BITE_EVERY)
	run._bites(0.2)
	check(p.hp == 8 and run.enemies.size() == 3, "then the next one bites")
	var t := 0.0
	while run._pile.size() > 0 and t < 20.0:
		run._bites(0.1)
		t += 0.1
	check(p.hp == 5 and t >= Balance.BITE_EVERY * 3.0 - 0.3, "five mutants take five hearts over %.1f s, not at once" % (Balance.BITE_EVERY * 4.0))
	# a waiting mutant can still be burnt: a dead one never bites
	var late := Enemy.new()
	late.setup("shambler", run.growth, 0.0, 1.0, false)
	run.world.add_child(late)
	run.enemies.append(late)
	late.at_truck = true
	run._pile.append(late)
	late.dead = true
	run._bite_t = 0.0
	run._bites(0.016)
	check(p.hp == 5 and run._pile.is_empty(), "one burnt down while it waited never bites")
	run.enemies.erase(late)
	late.queue_free()
	# a boss shares the clock
	run._spawn_boss()
	var boss: Enemy = run.enemies[-1]
	boss.at_truck = true
	boss.bite_wait = 0.0
	run._pile.append(boss)
	run._bite_t = 0.0
	run._bites(0.016)
	run._bites(0.5)
	check(p.hp == 4 and run.enemies.has(boss) and Balance.BOSS_HIT == 1, "a boss bites on the same clock, a heart a turn, and stays")
	run._bites(Balance.BITE_EVERY)
	check(p.hp == 3, "and takes its turn again")
	boss.vanish()
	run.enemies.erase(boss)
	run._pile.clear()
	p.hp = 10
	await get_tree().process_frame


## Item 5: the Shoggoth's truck-call conditions.
func _calls(run) -> void:
	var G := GameState
	var rc: ShoggothRemote = run.remote
	var p = run.player
	check(G.remote_call == {"any": false, "hp": true, "hp_at": 5, "armor": false, "armor_at": 0, "boss": true, "crowd": true, "crowd_at": 3}, "as shipped: 5 HP, the boss call and (v0.9.73) the crowd call on, the other two off")
	G.set_remote_call("crowd", false)        # (the checks below are about the other four)
	p.hp_max = 10
	p.hp = 9
	p.temp_max = 2.0
	p.temp_hp = 2.0
	check(rc.hurt_why() == "", "9 of 10 HP with the HP call at 5: no call")
	G.set_remote_call("any", true)
	check(rc.hurt_why() != "", "HURT AT ALL on: any lost heart calls it")
	p.hp = 10
	p.temp_hp = 1.0
	check(rc.hurt_why() != "", "a lost armor heart counts as hurt")
	G.set_remote_call("any", false)
	check(rc.hurt_why() == "", "switched off again: no call")
	G.set_remote_call("armor", true)
	G.set_remote_call("armor_at", 1)
	check(rc.hurt_why().begins_with("armor"), "ARMOR on at 1: one armor heart left calls it")
	p.temp_hp = 2.0
	check(rc.hurt_why() == "", "full armor does not")
	G.set_remote_call("armor", false)
	G.set_remote_call("hp_at", 7)
	p.hp = 7
	check(rc.hurt_why() == "hurt (7 HP)" and G.remote_hurt == 7, "the HP number moves with - and +")
	G.set_remote_call("hp", false)
	check(rc.hurt_why() == "", "and its switch turns it off")
	G.set_remote_call("hp_at", 99)
	check(int(G.remote_call["hp_at"]) == int(G.REMOTE_CALL_RANGE["hp_at"][1]), "numbers stay in range")
	check(G.remote_call_text() == "A LOST BOSS FIGHT", "the settings read back (%s)" % G.remote_call_text())
	G.set_remote_call("boss", false)
	check(G.remote_call_text() == "NEVER FOR ITS HEALTH", "all four off: it never calls for the pig's health")
	var src: String = (load("res://scripts/run/shoggoth_remote.gd") as GDScript).source_code
	check(src.contains("bool(GameState.remote_call.get(\"boss\", true)) and boss_lost()"), "the boss call has its own switch")
	var rows := RemoteCallRows.new()
	add_child(rows)
	check(rows.get_child_count() == 5 and rows.get_node("Call_hp/Minus") != null and rows.get_node("Call_armor/Plus") != null and rows.get_node_or_null("Call_any/Plus") == null, "four rows; the HP and armor rows have - and +")
	(rows.get_node("Call_hp/Toggle") as Button).pressed.emit()
	check(bool(G.remote_call["hp"]), "a row's switch sets the condition")
	(rows.get_node("Call_hp/Minus") as Button).pressed.emit()
	check(int(G.remote_call["hp_at"]) == int(G.REMOTE_CALL_RANGE["hp_at"][1]) - 1, "and - steps its number")
	rows.queue_free()
	var hud = run.get_node("HUD")
	check(hud._call_btn != null and hud._call_panel.find_child("RemoteCalls", true, false) is RemoteCallRows, "the same rows are on the Shoggoth's panel in the fight")
	G.save_game()
	var keep: Dictionary = G.remote_call.duplicate()
	G.remote_call = {"any": true, "hp": false, "hp_at": 1, "armor": true, "armor_at": 9, "boss": true, "crowd": true, "crowd_at": 9}
	G.load_game()
	check(G.remote_call == keep, "the conditions are saved")
	G.set_remote_call("hp_at", 5)
	G.set_remote_call("boss", true)
	G.set_remote_call("crowd", true)


## Item 6: EQUIP BEST and its picker.
func _equip() -> void:
	var G := GameState
	G.new_game()
	check(G.equip_mode == "order", "EQUIP BEST starts as it was: the 8-Ball's order, else the most power")
	var ids: Array = G.equip_modes().map(func(m): return String(m[0]))
	check(ids.slice(0, 3) == ["order", "power", "place"], "the picker offers the order, the most power and the best for the place")
	G.save_loadout("Test Kit") if G.has_method("save_loadout") else null
	G.showroom = [String(BuildAds.ADS[0]["id"])]
	ids = G.equip_modes().map(func(m): return String(m[0]))
	check(ids.has("build:" + String(BuildAds.ADS[0]["id"])), "a Showroom build")
	check(G.loadouts.is_empty() or ids.has("loadout:" + str(G.loadouts[0]["name"])), "and a saved loadout")
	G.set_equip_mode("power")
	var r: Dictionary = G.equip_best()
	check(G.equip_mode == "power" and String(r["ad"]) == "", "MOST POWER dresses by power")
	G.set_equip_mode("build:" + String(BuildAds.ADS[0]["id"]))
	r = G.equip_best()
	check(String(r["ad"]) == String(BuildAds.ADS[0]["product"]), "a picked build dresses for that build (%s)" % String(r["ad"]))
	G.set_equip_mode("place")
	r = G.equip_best()
	check(String(r["ad"]) == "" and r.has("after"), "BEST FOR THE PLACE dresses by power with the place's fuels")
	G.save_game()
	G.equip_mode = "order"
	G.load_game()
	check(G.equip_mode == "place", "the choice is saved")
	var tab: Control = load("res://scripts/ui/loadout_tab.gd").new()
	add_child(tab)
	await get_tree().process_frame
	var pick := tab.find_child("EquipBestPick", true, false) as OptionButton
	var best := tab.find_child("EquipBest", true, false) as Button
	check(pick != null and best != null and pick.position.x >= best.position.x + best.size.x, "the picker sits to the right of EQUIP BEST")
	check(pick != null and pick.item_count == G.equip_modes().size() and pick.get_item_text(pick.selected) == G.equip_mode_text(), "and shows the current choice (%s)" % G.equip_mode_text())
	if pick:
		pick.item_selected.emit(1)
	check(G.equip_mode == "power", "changing it there changes the one setting")
	tab.queue_free()
	G.new_game()


## Item 1: the new parts art, cut at its on-screen size and shown as drawn.
func _parts() -> void:
	var ids := ["rig_nozzle_bell", "rig_nozzle_fan", "rig_nozzle_shower", "rig_nozzle_pinhole", "rig_nozzle_blower", "rig_igniter_spark", "rig_igniter_flare", "rig_igniter_arc",
		"rig_body", "rig_pump_turbo", "rig_shroud_cryo", "rig_shroud_radiator", "rig_shroud_tape", "rack_frame_1", "rack_frame_2", "rack_frame_3", "rack_frame_4", "rack_tank_a", "rack_tank_b", "rack_tank_c"]
	var ok := true
	for id in ids:
		var d: Dictionary = Art.def(id) if Art.has_sprite(id) else {}
		var t := Art.texture(id) if Art.has_sprite(id) else null
		if d.is_empty() or t == null or not GunRig.as_drawn(id) or not is_equal_approx(float(d["scale"]), 1.0) or Vector2(t.get_size()) != Vector2(d["size"]):
			ok = false
			print("    ", id)
	check(ok, "the twenty new sprites are cut at the size they are drawn (scale 1) and marked as drawn")
	check(not GunRig.as_drawn("rig_pump_hand") and not GunRig.as_drawn("roof_tank_lard"), "the parts with no new drawing keep their old look")
	var parts := {}
	for pair in [["nozzle", "fan"], ["igniter", "flare"], ["shroud", "cryo"], ["pump", "turbo"]]:
		for base in ItemDB.PARTS:
			var d: Dictionary = ItemDB.PARTS[base]
			if String(d.get("slot", "")) == pair[0] and String(d.get("art", "")).ends_with("_" + pair[1]):
				parts[pair[0]] = {"base": base}
				break
	var rig := GunRig.new()
	rig.preview = true
	add_child(rig)
	rig.build(parts, ["fuel_lard", "fuel_napalm", "fuel_ion"])
	var plain := true
	for slot in ["nozzle", "igniter", "shroud", "pump", "body"]:
		if not rig.part_nodes.has(slot) or (rig.part_nodes[slot] as CanvasItem).material != null:
			plain = false
	check(plain, "on the gun they wear no tier or set tint")
	check(rig.rack_frame != null and rig.rack_frame.texture == Art.texture("rack_frame_3") and rig.tank_nodes.size() == 3 and rig.roof_cap == null
		and String(rig.tank_nodes[0].get_meta("art")) == "rack_tank_a", "the Loadout picture shows the new rack for three tanks with upright tanks in it")
	rig.queue_free()
	var fight := GunRig.new()
	add_child(fight)
	fight.build(parts, ["fuel_lard", "fuel_napalm", "fuel_ion"])
	check(fight.rack_frame == null and String(fight.tank_nodes[0].get_meta("art")) == GunRig.roof_id("tank", "fuel_lard"), "in a fight the roof tanks are as they were")
	fight.queue_free()
