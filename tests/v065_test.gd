extends Node
## v0.6.5 checks (no display needed): the build's identity and the rebuilt flamethrower rig.
## v0.8.5: the rig follows Brian's layout sheet (the pack by tank count with the filter under it,
## the fuel line from the filter to the pump, the gun's grip, shroud, nozzle and igniter); these
## checks follow it.
##   godot --headless --path . res://tests/v065_test.tscn

var passed := 0
var failed := 0
const NOZZLES := ["nozzle_bell", "nozzle_lance_t1", "nozzle_fan_t2", "nozzle_bloom_t3", "nozzle_lance_t4"]


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	_identity()
	_art()
	await _pack()
	await _gun()
	await _hose()
	await _recoil()
	await _rebuild()
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _kit(n_tanks: int, nozzle := "nozzle_lance_t3") -> Array:
	var parts := {}
	for base in ["line_spool_t3", nozzle, "chassis_rack_t4", "pump_booster_t3", "igniter_smoulder_t3", "filter_distiller_t3", "shroud_insulated_t3"]:
		parts[ItemDB.part_def(base)["slot"]] = {"base": base}
	var fuels := ["fuel_thermite", "fuel_lard", "fuel_ion", "fuel_napalm"].slice(0, n_tanks)
	return [parts, fuels]


func _rig(n_tanks: int, nozzle := "nozzle_lance_t3") -> GunRig:
	var rig := GunRig.new()
	add_child(rig)
	var k := _kit(n_tanks, nozzle)
	rig.build(k[0], k[1])
	return rig


func _identity() -> void:
	# (v0.6.6 runs these checks too: whichever build this is keeps its own folder and file)
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v065", "MalevolentMeatMaster_v066", "MalevolentMeatMaster_v067", "MalevolentMeatMaster_v068", "MalevolentMeatMaster_v069", "MalevolentMeatMaster_v0610", "MalevolentMeatMaster_v070", "MalevolentMeatMaster_v071", "MalevolentMeatMaster_v072", "MalevolentMeatMaster_v073", "MalevolentMeatMaster_v074", "MalevolentMeatMaster_v075", "MalevolentMeatMaster_v076", "MalevolentMeatMaster_v077", "MalevolentMeatMaster_v078", "MalevolentMeatMaster_v079", "MalevolentMeatMaster_v0710", "MalevolentMeatMaster_v0711", "MalevolentMeatMaster_v0712", "MalevolentMeatMaster_v080", "MalevolentMeatMaster_v081", "MalevolentMeatMaster_v082", "MalevolentMeatMaster_v083", "MalevolentMeatMaster_v084", "MalevolentMeatMaster_v085", "MalevolentMeatMaster_v086", "MalevolentMeatMaster_v087", "MalevolentMeatMaster_v088", "MalevolentMeatMaster_v089", "MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"),
		"this build keeps its own save folder and file (%s)" % dir)
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.6.4", "v0.6.5", "v0.6.6", "v0.6.7", "v0.6.8", "v0.6.9", "v0.6.10", "v0.7.0", "v0.7.1", "v0.7.2", "v0.7.3", "v0.7.4", "v0.7.5", "v0.7.6", "v0.7.7", "v0.7.8", "v0.7.9", "v0.7.10", "v0.7.11", "v0.7.12", "v0.8.0", "v0.8.1", "v0.8.2", "v0.8.3", "v0.8.4", "v0.8.5", "v0.8.6", "v0.8.7", "v0.8.8", "v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(GameState.OLD_SAVES[0][1]) != dir, "the newest older build's save is the first one offered for import (%s)" % str(GameState.OLD_SAVES[0][0]))


func _art() -> void:
	for id in ["part_receiver", "part_barrel", "part_brace", "part_gauge"]:
		var tex := Art.texture(id)
		check(tex != null and Vector2(tex.get_size()) == Art.def(id)["size"], "%s is in the manifest at its stated size" % id)
	var bad := []                                   # v0.8.5: the generated rig parts
	for id in GunRig.RIG_IDS():
		var t := Art.texture(id)
		if t == null or Vector2(t.get_size()) != Art.def(id)["size"]:
			bad.append(id)
	check(bad.is_empty() and GunRig.RIG_IDS().size() >= 24, "every rig part is in the manifest at its stated size (%s)" % str(bad))
	for p in ["gun", "shroud", "nozzle"]:
		if not Art.def("player_arm")["points"].has(p):
			check(false, "the arm names its %s point" % p)
	var cut: Array = Art.def("player_arm")["cut"]
	check(cut.size() == Art.frame_count("player_arm") and Art.def("player_arm")["recoil"].size() == cut.size(), "every arm frame has a cut and a recoil")


func _pack() -> void:
	for n in [1, 2, 3, 4]:
		var want := GunRig.chassis_id(n)
		var rig := _rig(n)
		check(rig.chassis.texture == Art.frame_texture(want), "%d tank(s): the %s rack, whatever the chassis lane" % [n, want])
		# v0.9.62: the roof tanks have their own art and line up along the truck's rack from beside
		# him leftward (they sat in the old rack's bays); the old rack is kept but not drawn
		var seated: bool = not rig.chassis.visible and rig.tank_nodes.size() == n
		var edge := GunRig.ROOF_ROW_RIGHT.x
		for i in n:
			var t: Sprite2D = rig.tank_nodes[i]
			edge -= t.texture.get_width() * t.scale.x
			if int(t.get_meta("index")) != i or absf(t.position.x - edge) > 0.01 or t.position.y != GunRig.ROOF_ROW_RIGHT.y:
				seated = false
		check(seated, "and each tank sits in its place in the row (%d)" % n)
		check(rig.roof_cap != null and rig.roof_cap.position.x < rig.tank_nodes[-1].position.x, "the row ends with its pipes and gauge (%d)" % n)
		var t1: Node2D = rig.tank_nodes[0]
		var left_ok: bool = t1.position.x < -40.0
		for t in rig.tank_nodes:
			if int(t.get_meta("index")) > 0 and t.position.x >= t1.position.x:
				left_ok = false
		check(left_ok, "tank 1 stands beside him on the roof, the others to its left (%d)" % n)
		var f: Sprite2D = rig.part_nodes["filter"]
		check(f.get_parent() == rig and f.position == rig.chassis.position + Art.point(want, "filter"), "the filter stands at the rack's end (%d)" % n)
		rig.queue_free()
		await get_tree().process_frame


func _gun() -> void:
	for noz in NOZZLES:
		var rig := _rig(2, noz)
		var nid := "rig_nozzle_%s" % rig._kind({"base": noz}, "nozzle")
		# v0.8.7: the gun turns about the fist at his chest; the nozzle's mount is 84 px down the barrel
		check(rig.muzzle_local == Art.point("player_arm", "nozzle") + Art.point(nid, "tip") and Art.point("player_arm", "nozzle") == Vector2(82, -10),
			"the muzzle is the nozzle's mouth, past the arm's nozzle point (%s: %s)" % [noz, str(rig.muzzle_local)])
		rig.queue_free()
	var rig := _rig(2)
	for slot in ["pump", "shroud", "igniter", "nozzle"]:
		check(rig.part_nodes.has(slot) and rig.part_nodes[slot].get_parent() == rig.gun, "the %s is bolted to the gun" % slot)
	var order := rig.gun.get_children()
	var grip: Node = rig.part_nodes["body"]
	check(order.find(rig.part_nodes["igniter"]) < order.find(rig.part_nodes["nozzle"]) and order.find(rig.part_nodes["nozzle"]) < order.find(grip)
		and order.find(grip) < order.find(rig.part_nodes["shroud"]) and order.find(rig.part_nodes["shroud"]) < order.find(rig.part_nodes["pump"]),
		"back to front: igniter, nozzle, grip, shroud, pump")
	var at := Art.point("player_arm", "gun")
	var noz_at := Art.point("player_arm", "nozzle")
	var ign_id := "rig_igniter_%s" % rig._kind(_kit(2)[0]["igniter"], "igniter")
	var pilot := at + Art.point(ign_id, "pilot")
	# v0.8.7: the pilot sits past the mouth of every nozzle, a little under the stream
	var past := true
	for k in GunRig.KINDS["nozzle"]:
		if pilot.x <= noz_at.x + Art.point("rig_nozzle_" + k, "tip").x:
			past = false
	check(past and pilot.y > noz_at.y and pilot.y < noz_at.y + 8.0, "the igniter's pilot sits past the mouth, under the stream (%s)" % str(pilot))
	check(rig.part_nodes["pump"].position == at and grip.position == at, "the pump sits on the grip, at the cuff")
	# v0.8.7: his fists are the arm pivot's last children, over the gun (the hands over the grip last)
	var top := rig.arm_pivot.get_children()
	# v0.9.61: the far arm hangs on arm_back, drawn before (behind) his body
	check(top[-1] == rig.hands and rig.hands.texture == Art.frame_texture("player_hands") and rig.forearm.get_parent() == rig.arm_back
		and rig.arm_back.get_index() < rig.body.get_index() and top.find(rig.gun) < top.find(rig.hands), "the hands are drawn last, over the gun; his far arm is behind his body")
	check(rig.part_nodes["nozzle"].material == null and rig.tank_nodes[0].material == null, "v0.9.63: the nozzle is shown as drawn (it was recoloured by the shader); the tanks wear their fuel's own art")
	# the starter kit (no filter, no shroud) still builds a whole gun
	var starter := GunRig.new()
	add_child(starter)
	starter.build({"nozzle": {"base": "nozzle_bell"}, "pump": {"base": "pump_hand"}, "igniter": {"base": "igniter_spark"}, "chassis": {"base": "chassis_strap"}}, ["fuel_lard"])
	check(not starter.part_nodes.has("filter") and not starter.part_nodes.has("shroud") and starter.part_nodes.has("pump") and starter.part_nodes.has("body"), "a starter kit leaves the empty slots off (the grip is always there)")
	starter.queue_free()
	rig.queue_free()
	await get_tree().process_frame


func _hose() -> void:
	var rig := _rig(3)
	var kids := rig.get_children()
	check(kids.find(rig.body) < kids.find(rig.hose) and kids.find(rig.hose) < kids.find(rig.arm_pivot), "the hose is drawn over the body and under the arm (it can't clip through it)")
	check(kids.find(rig.chassis) < kids.find(rig.body), "the tank rack is behind him")
	# v0.8.7: from the loaded tank's valve (Brian's sheet), not the filter
	var t0: Node2D = rig.tank_nodes.filter(func(t): return int(t.get_meta("index")) == 0)[0]
	check(rig.hose.points[0].distance_to(rig.hose_start()) < 0.01 and rig.hose.points[-1].distance_to(rig.hose_end()) < 0.01
		and rig.hose_start().distance_to(t0.position + Art.point(String(t0.get_meta("art", "rig_tank")), "valve")) < 0.01, "the hose runs from the loaded tank's valve to the pump's fuel port")
	rig.set_active_tank(1)
	var dim_ok := true
	for t in rig.tank_nodes:
		if (int(t.get_meta("index")) == 1) != (t.modulate == Color.WHITE):
			dim_ok = false
	check(dim_ok, "a tank swap lights the loaded tank and dims the rest")
	var face_ok := true
	var under_ok := true
	for deg in range(-40, 41, 10):
		rig.set_aim(deg_to_rad(float(deg)))
		for p in rig.hose.points:
			if p.x > -5.0 and p.x < 35.0 and p.y < -93.0 and p.y > -122.0:
				face_ok = false
		var end := rig.hose_end()
		var port := rig.arm_pivot.position + Art.point("player_arm", "gun").rotated(rig.arm_pivot.rotation)
		if end.distance_to(port) > 30.0:
			under_ok = false
	check(face_ok, "at any normal aim the hose stays clear of the pig's face")
	check(under_ok, "and it always ends at the gun")
	rig.set_aim(0.0)
	var e0 := rig.hose_end()
	rig.set_bob(2.0)
	rig._process(0.0)
	check(rig.hose.points[-1].distance_to(e0 + Vector2(0, 2)) < 0.01, "the hose's gun end bobs with the arm")
	rig.arm_pivot.visible = false
	rig._process(0.0)
	check(not rig.hose.visible, "a dead pig's hose hides with his gun")
	rig.queue_free()
	await get_tree().process_frame


func _recoil() -> void:
	var rig := _rig(2)
	var recoil: Array = Art.def("player_arm")["recoil"]
	rig.set_firing(true)
	var ok := true
	for f in [0, 1, 0, 1]:
		rig.arm.frame = f
		var idx := int(Art.def("player_arm")["anims"]["fire"]["frames"][f])
		if not is_equal_approx(rig.gun.position.x, float(recoil[idx])):
			ok = false
	check(ok, "the gun follows the arm's recoil frames")
	rig.set_firing(false)
	check(is_equal_approx(rig.gun.position.x, float(recoil[0])), "and settles when the firing stops")
	var muzzle := rig.muzzle_local
	rig.set_firing(true)
	rig.arm.frame = 0
	check(rig.muzzle_local == muzzle, "the muzzle (and the flame) doesn't recoil")
	var w := []
	for idx in Art.frame_count("player_arm"):
		w.append(rig.arm.sprite_frames.get_frame_texture("fire" if idx > 0 else "idle", maxi(0, idx - 1)).get_size().x)
	check(w == Art.def("player_arm")["cut"].map(func(v): return float(v)), "the old bare wand is cut off every arm frame (%s)" % str(w))
	rig.queue_free()
	await get_tree().process_frame


func _rebuild() -> void:
	var rig := _rig(2)
	await get_tree().process_frame
	var before := rig.get_child_count()
	var k := _kit(3)
	rig.build(k[0], k[1])
	await get_tree().process_frame
	check(rig.get_child_count() == before + 1, "rebuilding with one more tank adds exactly one node (%d -> %d)" % [before, rig.get_child_count()])
	rig.queue_free()
