extends Node
## v0.9.64: the cone's outline at the cone's real reach; the Shoggoth plays fuel reactions and leaves
## a lost boss fight sooner. Run: godot --headless --path . res://tests/v0964_test.tscn

const TEST_SAVE := "user://test_save_v0964.json"
var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	RunController.sim = false
	GameState.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	for i in 4:
		await get_tree().process_frame
	# the cone's outline
	var th: Flamethrower = run.player.thrower
	check(is_equal_approx(Flamethrower.FX, Balance.FIELD), "the gun's own drawings are scaled by the field (x%.1f)" % Flamethrower.FX)
	check(is_equal_approx(th.global_scale.x * Flamethrower.FX, run.field_scale), "so the cone's outline reaches as far on screen as the cone does (%.2f px a unit, the field's %.2f)" % [th.global_scale.x * Flamethrower.FX, run.field_scale])
	var src: String = (load("res://scripts/run/flamethrower.gd") as GDScript).source_code
	var draw: String = src.substr(src.find("func _draw() -> void:"))
	check(draw.contains("var reach := range_px * FX") and not draw.contains("* range_px)") and draw.contains("draw_arc(Vector2.ZERO, reach"), "the outline is drawn to the reach, not to the bare range")
	check(src.contains("var v := range_px * FX / _flames.lifetime") and src.contains("_glow.position = Vector2(range_px * FX * 0.35, 0)"), "and so are the plain flame and its glow (FIRE off)")
	# the Shoggoth and reactions
	var bot: LabBot = run.remote.bot
	check(is_equal_approx(bot.react_bonus, 3.0) and is_equal_approx(bot.react_cd, 2.0), "the Shoggoth counts reactions when it picks a tank (x%.0f, a swap every %.0f s at most)" % [bot.react_bonus, bot.react_cd])
	for e in run.enemies.duplicate():
		e.vanish()
	run.enemies.clear()
	check(is_equal_approx(bot._react_share(th, 0), 0.0), "nothing in reach: no reaction to play")
	# a second tank, and a mutant in reach burning with the first tank's fuel
	run.set_process(false)               # (the test adds a tank by hand: nothing may tick the gun meanwhile)
	run.set_physics_process(false)
	th.set_process(false)
	run.remote.set_process(false)
	run.player.set_process(false)
	run.get_node("HUD").set_process(false)
	var t0: Dictionary = th.tanks[0]
	var t1: Dictionary = t0.duplicate(true)
	t1["fuel"] = "fuel_napalm" if String(t0.get("fuel", "")) != "fuel_napalm" else "fuel_lard"
	th.tanks.append(t1)
	th.fuel.append(float(t1["capacity"]))
	if not run.lo["tanks"].has(t1) and run.lo["tanks"].size() < th.tanks.size():
		run.lo["tanks"].append(t1)
	var e := Enemy.new()
	e.setup("shambler", run.growth, 0.0, 1.0, false)
	e.position = run.player.muzzle_position() + Vector2(120, 0)
	run.world.add_child(e)
	run.enemies.append(e)
	check(is_equal_approx(bot._react_share(th, 1), 0.0), "a mutant that isn't burning: nothing to react with")
	var b := BurnStacks.new()
	b.stack_count = 3
	e.burns[0] = b
	e.last_fuel = String(t0.get("fuel", ""))
	check(is_equal_approx(bot._react_share(th, 1), 1.0), "burning with the first tank's fuel: the second tank would set its reaction off")
	check(is_equal_approx(bot._react_share(th, 0), 0.0), "the first tank would not (the same fuel again)")
	e.last_fuel = String(t1["fuel"])
	check(is_equal_approx(bot._react_share(th, 1), 0.0), "and once the second fuel has landed, it would not either until another does")
	var bs: String = (load("res://scripts/run/lab_bot.gd") as GDScript).source_code
	check(bs.contains("v *= 1.0 + react_bonus * rs") and bs.contains("_swap_cd <= swap_cooldown - react_cd"), "the share raises that tank's worth, and such a swap may come inside the usual cooldown")
	bot.react_bonus = 0.0
	check(not (bot.react_bonus > 0.0 and bot._swap_cd <= bot.swap_cooldown - bot.react_cd), "with the knob at 0 it swaps as it did before")
	# the boss call
	check(is_equal_approx(Balance.REMOTE_BOSS_MARGIN, 14.0), "it judges a boss fight with 14 s of slack (v0.9.73; 16 in v0.9.64, 4 before)")
	check(Wiki.markdown().contains("It plays fuel reactions now") and Wiki.markdown().contains("v0.9.64"), "the guide says so")
	e.burns.clear()
	run.queue_free()
	await get_tree().process_frame
	print("\nv0.9.64 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
