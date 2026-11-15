extends Node
## v0.9.61 checks: the new pig man, MEAT truck and chef cat, cut from the full-size pictures.
##   godot --headless --path . res://tests/v0961_test.tscn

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
	G.save_path = "user://v0961_test_save.json"
	var v := String(ProjectSettings.get_setting("application/config/name")).get_slice(" v", 1).split(".")
	check(v.size() == 3 and int(v[0]) * 10000 + int(v[1]) * 100 + int(v[2]) >= 961, "the build is v0.9.61 or later")
	check(G.OLD_SAVES.any(func(e): return str(e[0]) == "v0.9.60"), "a v0.9.60 save is offered")
	# v0.9.62: the art is at its size on screen and drawn pixel for pixel (v0.9.61 saved it at twice
	# that and smoothed it down, which blurred it)
	for id in ["player_body", "player_forearm", "player_hands", "meat_truck", "meat_truck_rail", "truck_cat"]:
		var t := Art.texture(id)
		check(Art.has_sprite(id) and t != null and Vector2(t.get_size()) == Art.def(id)["size"] and is_equal_approx(Art.scale_of(id), 1.0), "%s: in the manifest at its size, drawn pixel for pixel" % id)
		var spr := Art.make_static(id)
		check(spr.texture_filter == CanvasItem.TEXTURE_FILTER_PARENT_NODE, "%s is not smoothed" % id)
		spr.free()
		var im := t.get_image()
		var soft := 0
		for y in range(0, im.get_height(), 2):
			for x in range(0, im.get_width(), 2):
				var al := im.get_pixel(x, y).a
				if al > 0.02 and al < 0.98:
					soft += 1
		check(soft == 0, "%s has hard edges (a pixel is there or it is not)" % id)
	var h := Art.height_above_origin("player_body")
	var img := Art.texture("player_body").get_image()
	var top := 0
	for y in img.get_height():
		var any := false
		for x in range(0, 256, 2):
			if img.get_pixel(x, y).a > 0.5:
				any = true
				break
		if any:
			top = y
			break
	var tall: float = Art.origin_of("player_body").y - top
	check(tall > 128.0 and tall < 138.0 and h > tall, "he stands about 133 px tall on screen, as the old pig did (%.1f)" % tall)
	check(Art.frame_count("player_body") == 5 and Art.frame_count("truck_cat") == 2, "five frames of pig, two of cat")

	G.new_game()
	G.prepare_run()
	var run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	await get_tree().process_frame
	await get_tree().process_frame
	var rig = run.player.rig
	check(rig.forearm.get_parent() == rig.arm_back and rig.arm_back.get_index() < rig.body.get_index(), "his far arm is drawn behind his body")
	var worst := 0.0
	for deg in range(-40, 41, 5):
		rig.set_aim(deg_to_rad(float(deg)))
		var fist: Vector2 = rig.to_local(rig.forearm.to_global(Art.point("player_forearm", "fist") / Art.scale_of("player_forearm")))
		var local: Vector2 = (fist - rig.arm_pivot.position).rotated(-rig.arm_pivot.rotation)
		worst = maxf(worst, absf(local.y - Art.point("player_arm", "fist_line").y))
		check(rig.arm_back.transform.is_equal_approx(rig.arm_pivot.transform), "at %d degrees the far arm's holder follows the gun's pivot" % deg) if deg % 20 == 0 else null
	check(worst < 0.6, "from -40 to +40 degrees his far hand stays on the barrel (worst %.2f px)" % worst)
	rig.arm_pivot.visible = false
	check(not rig.forearm.is_visible_in_tree(), "the far arm goes with the gun when he dies")
	rig.arm_pivot.visible = true

	# the truck, its rail, the cat
	check(run.truck != null and run.truck.texture == Art.texture("meat_truck") and run.truck.position == Balance.PLAYER_POS, "the new truck is parked under him")
	check(run.truck_rail != null and run.truck_rail.get_index() > run.player.get_index() and run.truck_rail.position == run.truck.position, "the deck's rail is drawn over his feet")
	var sill: Vector2 = Balance.PLAYER_POS + Art.point("meat_truck", "sill") / Balance.FIELD      # (v0.9.63: field units)
	check(Rect2(0, 0, 1280, 720).has_point(sill) and sill.x > 30.0, "the serving counter is on screen (%s)" % str(sill))
	check(run.truck_cat != null and run.truck.is_ancestor_of(run.truck_cat) and (run.truck_cat.get_parent() as Control).clip_contents, "the cat is his own sprite in the window, clipped at the counter")
	var paws: Vector2 = run.to_local(run.truck_cat.global_position)
	check(paws.distance_to(sill) < 2.0, "his paws rest on the counter (%s; the sill is at %s)" % [str(paws), str(sill)])
	check(absf(run.truck_cat.global_scale.y / run.field_scale * Balance.FIELD - 1.0) < 0.03, "he is drawn at his art's size, like the truck (%.3f)" % (run.truck_cat.global_scale.y / run.field_scale * Balance.FIELD))
	run._cat_look(1, true)
	check(run.truck_cat.texture == Art.frame_texture("truck_cat", 1) and run.truck_cat.flip_h, "he can look aside, toward the fight")
	run._cat_look(0, false)
	check(run.truck_cat.texture == Art.frame_texture("truck_cat", 0) and not run.truck_cat.flip_h, "and face front")
	var y0: float = run.to_local(run.truck_cat.global_position).y
	run._on_player_damaged(false)
	for i in 10:
		run._truck_cat_idle(0.05)
	check(run.to_local(run.truck_cat.global_position).y > y0 + (run.CAT_DUCK - 3.0) / Balance.FIELD, "the pig is hit: the cat ducks under the counter (%.0f px down)" % ((run.to_local(run.truck_cat.global_position).y - y0) * Balance.FIELD))
	for i in 80:
		run._truck_cat_idle(0.05)
	check(absf(run.truck_cat.global_position.y - y0) < 3.0, "and comes back up")
	var xs := []
	for i in 3000:
		run._truck_cat_idle(0.05)
		xs.append(run.to_local(run.truck_cat.global_position).x)
	check(xs.max() - xs.min() > 4.0 and xs.max() <= sill.x + (run.CAT_RANGE + 0.5) / Balance.FIELD and xs.min() >= sill.x - (run.CAT_RANGE + 0.5) / Balance.FIELD, "left alone he pads along the counter and stays in the window (%.0f px of it)" % (xs.max() - xs.min()))
	run.queue_free()
	await get_tree().process_frame
	print("v0.9.61 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
