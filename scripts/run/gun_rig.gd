class_name GunRig
extends Node2D
## Modular visual of the pig and his flamethrower. Every part is its own sprite layer
## anchored by named points in the art manifest, so swapping a part swaps its sprite.
## Used in runs (Player), the Loadout preview, the status sheet and the title screen.
##
## v0.6.5 layout ("over the shoulder" pack, receiver gun):
##   * The pack rides high on the back. The frame is picked by how many tanks are carried
##     (strap, twin, triple) and each tank sits in one of its bays.
##   * The hose leaves the loaded tank's top, goes over the back of the shoulder, down its
##     front and under the arm into the fuel port under the gun's receiver.
##   * The gun is a receiver housing just past the cuff. The pump hangs under it on braces,
##     the filter sits on top, a pressure gauge at the back. The barrel runs to the nozzle with
##     the shroud as its jacket, and the igniter is a pilot burner under the muzzle.
##
## Layers back to front: frame, tanks, body, hose, arm, then the gun (barrel, shroud,
## receiver, braces, pump, filter, gauge, igniter, nozzle) and the hands. The gun and hands
## move with the arm's recoil frames; the muzzle (and the flame) does not.

const LAYER_SLOTS := ["pump", "filter", "shroud", "igniter", "nozzle"]
const FRAME_ART := {1: "part_chassis_strap", 2: "part_chassis_twin", 3: "part_chassis_triple"}
const BRACE_GAP := 3.0                   # px of brace showing between the receiver and the pump / filter

var body: AnimatedSprite2D
var arm_pivot: Node2D
var arm: AnimatedSprite2D
var gun: Node2D                           # v0.6.5: everything bolted to the arm
var hose: Line2D
var chassis: Sprite2D
var tank_nodes: Array = []
var part_nodes := {}
var muzzle_local := Vector2.ZERO          # muzzle position in arm_pivot space
var active_tank := 0
var shoulder := Vector2.ZERO
var _hose_in := Vector2.ZERO              # the receiver's fuel port, in gun space
var _bob := 0.0
var _recoil: Array = []
var _anim_frames := {}                    # animation -> sheet frame indexes

static var _arm_frames_cache: SpriteFrames = null


## parts: slot -> {base}; tank_fuels: [fuel id...] in mount order (the first is loaded).
func build(parts: Dictionary, tank_fuels: Array) -> void:
	for c in get_children():
		c.queue_free()
	tank_nodes.clear()
	part_nodes.clear()
	shoulder = Art.point("player_body", "shoulder")

	# ---- the pack: frame by tank count, tanks in its bays
	var n := clampi(tank_fuels.size(), 1, 4)
	var frame_art: String = FRAME_ART[mini(n, 3)]
	chassis = Art.make_static(frame_art)
	chassis.position = Art.point("player_body", "pack") - Art.point(frame_art, "bay_0")
	_tint(chassis, parts.get("chassis", {}))
	add_child(chassis)
	for i in range(tank_fuels.size() - 1, -1, -1):
		var fid: String = tank_fuels[i]
		if fid == "":
			continue
		var t := Art.make_static(FuelDB.FUELS[fid]["art_tank"])
		t.position = chassis.position + bay(frame_art, i)
		t.set_meta("index", i)
		t.set_meta("fuel", fid)
		add_child(t)
		tank_nodes.append(t)

	body = Art.make_sprite("player_body", "idle")
	add_child(body)

	# ---- the hose, between the body and the arm
	hose = Line2D.new()
	var line_def := ItemDB.part_def(parts.get("line", {}).get("base", "line_hose"))
	hose.width = maxf(4.0, float(line_def.get("hose_w", 3.0)) * 1.6)
	hose.texture = hose_texture(Color(line_def.get("hose", "5f8a3a")))
	hose.texture_mode = Line2D.LINE_TEXTURE_TILE
	hose.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	hose.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hose.joint_mode = Line2D.LINE_JOINT_ROUND
	hose.begin_cap_mode = Line2D.LINE_CAP_ROUND
	add_child(hose)

	# ---- the arm (its old bare wand cut off at the cuff) and the gun
	arm_pivot = Node2D.new()
	arm_pivot.position = shoulder
	add_child(arm_pivot)
	arm = AnimatedSprite2D.new()
	arm.sprite_frames = _arm_frames()
	arm.centered = false
	arm.offset = -Art.origin_of("player_arm")
	arm_pivot.add_child(arm)
	_recoil = Art.def("player_arm").get("recoil", [])
	var anims: Dictionary = Art.def("player_arm").get("anims", {})
	for a in anims:
		_anim_frames[a] = anims[a].get("frames", [0])
	arm.frame_changed.connect(_on_arm_frame)
	arm.animation_changed.connect(_on_arm_frame)
	arm.play("idle")
	gun = Node2D.new()
	arm_pivot.add_child(gun)
	_build_gun(parts)
	gun.add_child(Art.make_static("player_hands"))
	var nozzle_art := _art_of(parts.get("nozzle", {}), "part_nozzle_bell")
	muzzle_local = Art.point("player_arm", "nozzle") + Art.point(nozzle_art, "tip")
	set_active_tank(0)
	_update_hose()


func _build_gun(parts: Dictionary) -> void:
	var at := Art.point("player_arm", "gun")
	var front := at + Art.point("part_receiver", "front")
	var noz_at := Art.point("player_arm", "nozzle")
	_hose_in = at + Art.point("part_receiver", "hose_in")
	# barrel, from the receiver's collar to the nozzle
	var barrel := Art.make_static("part_barrel")
	barrel.region_enabled = true
	barrel.region_rect = Rect2(0, 0, maxf(4.0, noz_at.x - front.x + 4.0), Art.frame_size("part_barrel").y)
	barrel.position = front + Vector2(-2.0, 0.0)
	gun.add_child(barrel)
	# the shroud jackets the barrel, its back end tucked into the receiver
	_part(parts, "shroud", Art.point("player_arm", "shroud"))
	gun.add_child(_placed("part_receiver", at))
	# pump slung underneath, filter on top, each on two braces
	var pump_at := at + Art.point("part_receiver", "pump")
	if _has(parts, "pump"):
		for dx in [-8.0, 8.0]:
			gun.add_child(_placed("part_brace", pump_at + Vector2(dx, -1.0)))
		_part(parts, "pump", pump_at + Vector2(0.0, BRACE_GAP))
	var filt_at := at + Art.point("part_receiver", "filter")
	if _has(parts, "filter"):
		for dx in [-5.0, 5.0]:
			gun.add_child(_placed("part_brace", filt_at + Vector2(dx, -BRACE_GAP - 3.0)))
		_part(parts, "filter", filt_at + Vector2(0.0, -BRACE_GAP - 3.0))
	gun.add_child(_placed("part_gauge", at + Art.point("part_receiver", "gauge")))
	# the igniter is a pilot burner under the nozzle, its tip near the mouth
	var nozzle_art := _art_of(parts.get("nozzle", {}), "part_nozzle_bell")
	if _has(parts, "igniter"):
		var ign_art := _art_of(parts["igniter"], "")
		var tip := Art.point(nozzle_art, "tip")
		var w := Art.frame_size(ign_art).x * Art.scale_of(ign_art)
		gun.add_child(_placed("part_brace", noz_at + Vector2(3.0, 2.0)))
		_part(parts, "igniter", noz_at + Vector2(maxf(-2.0, tip.x - 4.0 - w), 9.0))
	_part(parts, "nozzle", noz_at, "part_nozzle_bell")


func _has(parts: Dictionary, slot: String) -> bool:
	return _art_of(parts.get(slot, {}), "") != ""


func _part(parts: Dictionary, slot: String, pos: Vector2, fallback := "") -> void:
	var pd: Dictionary = parts.get(slot, {})
	var art := _art_of(pd, fallback)
	if art == "":
		return
	var spr := _placed(art, pos)
	_tint(spr, pd)
	gun.add_child(spr)
	part_nodes[slot] = spr


func _placed(id: String, pos: Vector2) -> Sprite2D:
	var spr := Art.make_static(id)
	spr.position = pos
	return spr


## Bottom-centre of the i-th tank relative to the frame's position; past the frame's last
## bay a tank steps on by the frame's own bay spacing (a 4th tank on the triple frame).
static func bay(frame_art: String, i: int) -> Vector2:
	var pts: Dictionary = Art.def(frame_art).get("points", {})
	var count := 0
	while pts.has("bay_%d" % count):
		count += 1
	if count == 0:
		return Vector2.ZERO
	if i < count:
		return Art.point(frame_art, "bay_%d" % i)
	var last := Art.point(frame_art, "bay_%d" % (count - 1))
	var step := Vector2(-18.0, -3.0)
	if count > 1:
		step = last - Art.point(frame_art, "bay_%d" % (count - 2))
	return last + step * float(i - count + 1)


## A ribbed hose: dark edges, a highlight along the top, a darker ring every 6 px.
static func hose_texture(c: Color) -> ImageTexture:
	var img := Image.create(6, 8, false, Image.FORMAT_RGBA8)
	for x in 6:
		for y in 8:
			var col := c
			if y == 0 or y == 7:
				col = c.darkened(0.65)
			elif y == 1 or y == 2:
				col = c.lightened(0.25)
			elif y == 6:
				col = c.darkened(0.35)
			if x == 5 and y > 0 and y < 7:
				col = col.darkened(0.4)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


## The arm sheet's frames cut off at the cuff (the sheet still draws the old bare wand).
static func _arm_frames() -> SpriteFrames:
	if _arm_frames_cache != null:
		return _arm_frames_cache
	var d := Art.def("player_arm")
	var tex := Art.texture("player_arm")
	var fs := Art.frame_size("player_arm")
	var hf := Art.hframes("player_arm")
	var cut: Array = d.get("cut", [])
	var sf := SpriteFrames.new()
	var anims: Dictionary = d.get("anims", {"idle": {"frames": [0]}})
	for a in anims:
		if not sf.has_animation(a):
			sf.add_animation(a)
		sf.set_animation_speed(a, float(anims[a].get("fps", 8.0)))
		sf.set_animation_loop(a, bool(anims[a].get("loop", true)))
		for idx in anims[a].get("frames", [0]):
			var at := AtlasTexture.new()
			at.atlas = tex
			var w := float(cut[idx]) if int(idx) < cut.size() else fs.x
			at.region = Rect2(Vector2(int(idx) % hf, floori(float(idx) / hf)) * fs, Vector2(w, fs.y))
			sf.add_frame(a, at)
	if sf.has_animation("default") and not anims.has("default"):
		sf.remove_animation("default")
	_arm_frames_cache = sf
	return sf


func _on_arm_frame() -> void:
	if gun == null or arm == null:
		return
	var frames: Array = _anim_frames.get(arm.animation, [0])
	var idx := int(frames[clampi(arm.frame, 0, frames.size() - 1)])
	gun.position.x = float(_recoil[idx]) if idx < _recoil.size() else 0.0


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
	_update_hose()


func set_aim(rad: float) -> void:
	arm_pivot.rotation = rad
	_update_hose()


func set_firing(on: bool) -> void:
	var want := "fire" if on else "idle"
	if arm.animation != want:
		arm.play(want)


func set_bob(offset_y: float) -> void:
	_bob = offset_y
	body.position.y = offset_y
	arm_pivot.position = shoulder + Vector2(0, offset_y)


func _process(_delta: float) -> void:
	_update_hose()


## The loaded tank's outlet in rig space (the first tank's if that one isn't mounted).
func hose_start() -> Vector2:
	var fallback := Vector2.ZERO
	for t in tank_nodes:
		var p: Vector2 = t.position + Art.point(FuelDB.FUELS[t.get_meta("fuel")]["art_tank"], "outlet")
		if int(t.get_meta("index")) == active_tank:
			return p
		if fallback == Vector2.ZERO or int(t.get_meta("index")) == 0:
			fallback = p
	return fallback


## The receiver's fuel port in rig space.
func hose_end() -> Vector2:
	return arm_pivot.position + (_hose_in + gun.position).rotated(arm_pivot.rotation)


func _update_hose() -> void:
	if hose == null or arm_pivot == null or gun == null:
		return
	hose.visible = arm_pivot.visible and not tank_nodes.is_empty()
	if not hose.visible:
		return
	var start := hose_start()
	var end := hose_end()
	var bob := Vector2(0, _bob)
	var way := [start, start + Vector2(6, -12)]
	for k in 4:
		way.append(Art.point("player_body", "hose_%d" % k) + bob)
	way.append(end + Vector2(-12, 6))
	way.append(end)
	hose.points = _spline(way)


## Catmull-Rom through the points, 8 samples a span.
static func _spline(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in pts.size() - 1:
		var p0: Vector2 = pts[maxi(0, i - 1)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[mini(pts.size() - 1, i + 2)]
		for k in 8:
			var t := float(k) / 8.0
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(pts[-1])
	return out
