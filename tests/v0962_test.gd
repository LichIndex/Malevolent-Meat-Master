extends Node
## v0.9.62 checks: the roof tanks (one look a fuel), and the view that takes them in.
##   godot --headless --path . res://tests/v0962_test.tscn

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
	G.save_path = "user://v0962_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 962, "the build is v0.9.62 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.61"), "a v0.9.61 save is offered")
	for f in FuelDB.FUELS:
		for kind in ["tank", "cap"]:
			var id := GunRig.roof_id(kind, f)
			check(Art.has_sprite(id) and Art.texture(id) != null and Vector2(Art.texture(id).get_size()) == Art.def(id)["size"], "%s has its roof %s" % [FuelDB.FUELS[f]["name"], kind])
	# a row of four different fuels
	var rig := GunRig.new()
	add_child(rig)
	var fuels := ["fuel_ion", "fuel_rad", "fuel_hooch", "fuel_thermite"]
	rig.build({}, fuels)
	check(rig.tank_nodes.size() == 4 and not rig.chassis.visible, "four tanks on the roof; the old rack is not drawn")
	var x := GunRig.ROOF_ROW_RIGHT.x
	var ok := true
	for i in 4:
		var t: Sprite2D = rig.tank_nodes[i]
		var id := GunRig.roof_id("tank", fuels[i])
		x -= float(Art.def(id)["size"].x) * Art.scale_of(id)
		if t.texture != Art.texture(id) or absf(t.position.x - x) > 0.01 or absf(t.position.y - GunRig.ROOF_ROW_RIGHT.y) > 0.01 or int(t.get_meta("index")) != i:
			ok = false
	check(ok, "each wears its own fuel's look, lined up edge to edge from beside him leftward")
	check(rig.roof_cap != null and rig.roof_cap.texture == Art.texture("roof_cap_thermite") and is_equal_approx(rig.roof_cap.position.x + rig.roof_cap.texture.get_width(), x), "the row's left end is the last tank's fuel's (pipes and gauge)")
	check(x > -GunRig.ROOF_ROW_RIGHT.x - 400.0 and Balance.PLAYER_POS.x + rig.roof_cap.position.x / Balance.FIELD > -RunController.VIEW_LEFT, "the whole row is inside the fight's view (its left end at screen x %d)" % ((Balance.PLAYER_POS.x + rig.roof_cap.position.x / Balance.FIELD + RunController.VIEW_LEFT) * Balance.FIELD))
	rig.set_active_tank(2)
	check(rig.tank_nodes[2].modulate == Color.WHITE and rig.tank_nodes[0].modulate != Color.WHITE, "the loaded tank is lit, the rest dimmed")
	var hs := rig.hose_start()
	var t2: Sprite2D = rig.tank_nodes[2]
	check(hs.x > t2.position.x and hs.x < t2.position.x + t2.texture.get_width() and hs.y > t2.position.y and hs.y < t2.position.y + 40.0, "the fuel line leaves the loaded tank's top (%s)" % str(hs))
	rig.build({}, ["fuel_lard"])
	check(rig.tank_nodes.size() == 1 and rig.roof_cap.texture == Art.texture("roof_cap_lard"), "one tank: one tank and its end")
	rig.queue_free()
	# a preview: on the ground behind him, overlapped
	var pv := GunRig.new()
	pv.preview = true
	add_child(pv)
	pv.build({}, fuels)
	var left: float = pv.rack_frame.position.x      # (v0.9.63: a preview shows the new rack and upright tanks)
	check(pv.tank_nodes[0].position.x + Art.texture("rack_tank_a").get_width() <= GunRig.PREVIEW_ROW_RIGHT.x + 0.01 and left > -190.0, "in a panel the row stands behind him and overlaps to fit (%d px wide)" % (GunRig.PREVIEW_ROW_RIGHT.x - left))
	check(pv.tank_nodes[0].get_index() > pv.tank_nodes[3].get_index(), "the tank beside him is drawn over the others")
	pv.queue_free()

	# the fight's view
	G.new_game()
	G.prepare_run()
	Settings.test_screen = Vector2(1280, 720)
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await get_tree().process_frame
	await get_tree().process_frame
	check(run.camera.position == Vector2(-run.VIEW_LEFT, 0) and is_equal_approx(run.background.position.x, -run.VIEW_LEFT), "the view and the backdrop sit %d px left of the field's zero" % run.VIEW_LEFT)
	check(is_equal_approx(Balance.SPAWN_X, Balance.SPAWN_X_BASE) and run.player.position == Balance.PLAYER_POS, "nothing in the fight moved: the pig and the spawn line are where they were")
	check(Balance.SPAWN_X > 1280.0 - run.VIEW_LEFT + 100.0, "mutants still appear off the right edge")
	run.queue_free()
	await get_tree().process_frame
	Settings.test_screen = Vector2.ZERO
	print("v0.9.62 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
