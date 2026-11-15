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
