class_name GunRig
extends Node2D
## Modular visual of the pig and his flamethrower. Every part is its own
## sprite layer anchored by named points in the art manifest, so swapping a
## part swaps its sprite. Used in runs (Player) and in the Loadout preview.
##
## Layers back to front: chassis frame, tanks, hose, body, arm, pump, filter,
## shroud, igniter, nozzle.

const LAYER_ORDER := ["pump", "filter", "shroud", "igniter", "nozzle"]

var body: AnimatedSprite2D
var arm_pivot: Node2D
var arm: AnimatedSprite2D
var hose: Line2D
var chassis: Sprite2D
var tank_nodes: Array = []
var part_nodes := {}
var muzzle_local := Vector2.ZERO      # muzzle position in arm_pivot space
var active_tank := 0
var shoulder := Vector2.ZERO
var _hose_in := Vector2.ZERO


## parts: slot -> {base, tint}; tank_fuels: [fuel id...]; hose_color/width from the line part.
func build(parts: Dictionary, tank_fuels: Array) -> void:
	for c in get_children():
		c.queue_free()
	tank_nodes.clear()
	part_nodes.clear()
	shoulder = Art.point("player_body", "shoulder")

	var ch_art := _art_of(parts.get("chassis", {}), "part_chassis_strap")
	chassis = Art.make_static(ch_art)
	chassis.position = Art.point("player_body", "chassis")
	_tint(chassis, parts.get("chassis", {}))
	add_child(chassis)

	for i in range(tank_fuels.size() - 1, -1, -1):
		var fid: String = tank_fuels[i]
		if fid == "":
			continue
		var t := Art.make_static(FuelDB.FUELS[fid]["art_tank"])
		t.position = Art.point("player_body", "tank_%d" % mini(i, 2)) + Vector2(-18.0, -3.0) * float(maxi(0, i - 2))
		t.set_meta("index", i)
		t.set_meta("fuel", fid)
		add_child(t)
		tank_nodes.append(t)

	hose = Line2D.new()
	var line_def := ItemDB.part_def(parts.get("line", {}).get("base", "line_hose"))
	hose.default_color = Color(line_def.get("hose", "5f8a3a"))
	hose.width = float(line_def.get("hose_w", 3.0)) * 1.6
	hose.joint_mode = Line2D.LINE_JOINT_ROUND
	hose.begin_cap_mode = Line2D.LINE_CAP_ROUND
	hose.end_cap_mode = Line2D.LINE_CAP_ROUND
	add_child(hose)

	body = Art.make_sprite("player_body", "idle")
	add_child(body)

	arm_pivot = Node2D.new()
	arm_pivot.position = shoulder
	add_child(arm_pivot)
	arm = Art.make_sprite("player_arm", "idle")
	arm_pivot.add_child(arm)
	for slot in LAYER_ORDER:
		var pd: Dictionary = parts.get(slot, {})
		var art := _art_of(pd, "")
		if art == "":
			continue
		var spr := Art.make_static(art)
		spr.position = Art.point("player_arm", slot)
		_tint(spr, pd)
		arm_pivot.add_child(spr)
		part_nodes[slot] = spr
	var hands := Art.make_static("player_hands")
	arm_pivot.add_child(hands)
	var nozzle_art := _art_of(parts.get("nozzle", {}), "part_nozzle_bell")
	muzzle_local = Art.point("player_arm", "nozzle") + Art.point(nozzle_art, "tip")
	_hose_in = Art.point("player_arm", "hose_in")
	set_active_tank(0)


func _art_of(pd: Dictionary, fallback: String) -> String:
	if pd.is_empty():
		return fallback
	return ItemDB.part_def(pd["base"]).get("art", fallback)


func _tint(spr: CanvasItem, pd: Dictionary) -> void:
	var sid: String = ItemDB.part_def(pd.get("base", "")).get("set", "") if not pd.is_empty() else ""
	if sid != "":
		spr.modulate = SetDB.set_color(sid).lerp(Color.WHITE, 0.35)


func set_active_tank(i: int) -> void:
	active_tank = i
	for t in tank_nodes:
		var on: bool = int(t.get_meta("index")) == i
		t.modulate = Color.WHITE if on else Color(0.72, 0.72, 0.72)


func set_aim(rad: float) -> void:
	arm_pivot.rotation = rad


func set_firing(on: bool) -> void:
	var want := "fire" if on else "idle"
	if arm.animation != want:
		arm.play(want)


func set_bob(offset_y: float) -> void:
	body.position.y = offset_y
	arm_pivot.position = shoulder + Vector2(0, offset_y)


func _process(_delta: float) -> void:
	if hose == null or arm_pivot == null:
		return
	var start := Art.point("player_body", "tank_0") + Vector2(0, -36)
	for t in tank_nodes:
		if int(t.get_meta("index")) == active_tank:
			start = t.position + Art.point(FuelDB.FUELS[t.get_meta("fuel")]["art_tank"], "outlet")
	var end := arm_pivot.position + _hose_in.rotated(arm_pivot.rotation)
	var mid := (start + end) * 0.5 + Vector2(0, 18)
	hose.points = PackedVector2Array([start, start.lerp(mid, 0.5) + Vector2(0, -6), mid, mid.lerp(end, 0.6), end])
