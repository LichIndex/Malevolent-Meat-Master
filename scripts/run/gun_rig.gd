class_name GunRig
extends Node2D
## Modular visual of the pig and his flamethrower. Every part is its own sprite layer
## anchored by named points, so swapping a part swaps its sprite.
## Used in runs (Player), the Loadout preview, the status sheet and the title screen.
##
## v0.8.5 layout (Brian's layout sheet; parts from tools/art_v4/rig_parts.py, data/rig_art.gd):
##   * The pack rides on the back: a chassis frame with the tanks fixed in it, a band across each
##     tank that has a tank mod, and the filter hanging under the frame.
##   * The fuel line runs from the filter, sags across the belly and rises into the pump.
##   * The gun: the grip (the gun's body) under the pump at the back, the shroud's cover over the
##     barrel, the nozzle's barrel forward to its mouth, and the igniter's pipe under the barrel up
##     to a pilot below the mouth.
##   * v0.8.6: one house style (the three styles by tank count are gone). The pack is seen from the
##     side: tank 1 in the middle of the back, tank 2 on the far side (up, away from the body, a shade
##     darker), tank 3 on the near side (down, toward the body), tank 4 a second row behind
##     tank 1. The open pipe frame is drawn in front of the tanks. The gun is longer and the
##     igniter's pilot sits past the nozzle's mouth.
##   * Parts are drawn in greys; a shader recolours each from its tier (a set piece from its set,
##     an exotic pink), and each tank from its fuel.
##
## Layers back to front: tanks (far side first), bands, frame, filter, body, hose, arm, then the gun (igniter,
## nozzle, grip, shroud, pump) and the hands. The gun and hands move with the arm's recoil frames;
## the muzzle (and the flame) does not.

const LAYER_SLOTS := ["pump", "filter", "shroud", "igniter", "nozzle"]
const RECOLOR := preload("res://shaders/rig/rig_recolor.gdshader")
const STEEL := Color("8e959c")
const BODY_STEEL := Color("6f747a")
## The old part art names the kind of part (bell, hand, tape...); the rig draws that kind.
const KINDS := {
	"nozzle": ["bell", "fan", "blower", "pinhole", "shower"],
	"pump": ["hand", "bilge", "turbo"],
	"shroud": ["tape", "radiator", "cryo"],
	"igniter": ["spark", "flare", "arc"],
	"filter": ["sock", "charcoal", "centrifuge"],
}

var body: AnimatedSprite2D
var arm_pivot: Node2D
var arm: AnimatedSprite2D
var gun: Node2D                           # everything bolted to the arm
var hose: Line2D
var chassis: Sprite2D
var tank_nodes: Array = []
var mod_nodes: Array = []
var part_nodes := {}
var muzzle_local := Vector2.ZERO          # muzzle position in arm_pivot space
var active_tank := 0
var shoulder := Vector2.ZERO
var _hose_in := Vector2.ZERO              # the pump's fuel port, in gun space
var _hose_out := Vector2.ZERO             # the filter's outlet, in rig space
var _bob := 0.0
var _recoil: Array = []
var _anim_frames := {}                    # animation -> sheet frame indexes

static var _arm_frames_cache: SpriteFrames = null


## Every generated rig part's sprite id.
static func RIG_IDS() -> Array:
	return Art.RigArt.SPRITES.keys()
static var _materials := {}


## The tank mods on your mounts that carry a fuel, in order (their part bases, "" for none): what
## build() wants beside the fuels.
static func kit_mods() -> Array:
	var out := []
	for t in GameState.tanks:
		if String(t.get("fuel", "")) == "":
			continue
		var m := GameState.find_item(int(t.get("mod", 0)))
		out.append(String(m.get("base", "")) if not m.is_empty() else "")
	return out


## v0.8.6: each mount's depth in the pack (-1 the far side, 0 the middle, +1 the near side) and
## how much darker the far side is drawn.
const DEPTH := [0, -1, 1, 0]
const FAR_SHADE := 0.82


## The frame for a tank count (1-4).
static func chassis_id(n: int) -> String:
	return "rig_chassis_%d" % clampi(n, 1, 4)


## Mount indexes back to front for n tanks: the far side, then the middle (the second row first),
## then the near side.
static func draw_order(n: int) -> Array:
	var out := range(n)
	out.sort_custom(func(a, b):
		var da := int(DEPTH[a]) * 10 - (1 if a == 3 else 0)
		var db := int(DEPTH[b]) * 10 - (1 if b == 3 else 0)
		return da < db if da != db else a < b)
	return out


## parts: slot -> {base}; tank_fuels: [fuel id...] in mount order (the first is loaded);
## tank_mods: the tank mod's part base for each mount ("" = none).
func build(parts: Dictionary, tank_fuels: Array, tank_mods: Array = []) -> void:
	for c in get_children():
		c.queue_free()
	tank_nodes.clear()
	mod_nodes.clear()
	part_nodes.clear()
	shoulder = Art.point("player_body", "shoulder")
	var n := clampi(tank_fuels.size(), 1, 4)

	# ---- the pack: the tanks back to front, their bands, the frame in front, the filter
	var cid := chassis_id(n)
	chassis = Art.make_static(cid)
	chassis.position = Art.point("player_body", "pack") - Art.point(cid, "bay_0")
	_paint(chassis, part_color(parts.get("chassis", {})))
	for i in draw_order(mini(n, tank_fuels.size())):
		var fid: String = tank_fuels[i]
		if fid == "":
			continue
		var t := Art.make_static("rig_tank")
		t.position = chassis.position + bay(cid, i)
		t.set_meta("index", i)
		t.set_meta("fuel", fid)
		t.set_meta("depth", int(DEPTH[i]))
		_paint(t, FuelDB.color_of(fid).lerp(STEEL, 0.2))
		add_child(t)
		tank_nodes.append(t)
		var mb := String(tank_mods[i]) if i < tank_mods.size() and tank_mods[i] != null else ""
		if mb != "":
			var m := Art.make_static("rig_mod")
			m.position = t.position
			m.set_meta("depth", int(DEPTH[i]))
			_paint(m, part_color({"base": mb}))
			add_child(m)
			mod_nodes.append(m)
	add_child(chassis)
	var fpt := chassis.position + Art.point(cid, "filter")
	_hose_out = fpt
	if _has(parts, "filter"):
		var fid := "rig_filter_%s" % _kind(parts["filter"], "filter")
		var f := Art.make_static(fid)
		f.position = fpt
		_paint(f, part_color(parts["filter"]))
		add_child(f)
		part_nodes["filter"] = f
		_hose_out = fpt + Art.point(fid, "out")

	body = Art.make_sprite("player_body", "idle")
	add_child(body)

	# ---- the fuel line, over the body and under the arm
	hose = Line2D.new()
	var line_def := ItemDB.part_def(parts.get("line", {}).get("base", "line_hose"))
	hose.width = maxf(4.0, float(line_def.get("hose_w", 3.0)) * 1.6)
	hose.texture = hose_texture(Color(line_def.get("hose", "5f8a3a")))
	hose.texture_mode = Line2D.LINE_TEXTURE_TILE
	hose.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	hose.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hose.joint_mode = Line2D.LINE_JOINT_ROUND
	hose.begin_cap_mode = Line2D.LINE_CAP_ROUND
	hose.end_cap_mode = Line2D.LINE_CAP_ROUND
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
	var nid := _build_gun(parts)
	gun.add_child(Art.make_static("player_hands"))
	muzzle_local = Art.point("player_arm", "nozzle") + Art.point(nid, "tip")
	set_active_tank(0)
	_update_hose()


## The gun's parts; returns the nozzle's sprite id (its tip is the muzzle).
func _build_gun(parts: Dictionary) -> String:
	var at := Art.point("player_arm", "gun")
	var noz_at := Art.point("player_arm", "nozzle")
	if _has(parts, "igniter"):
		_part(parts, "igniter", "rig_igniter_%s" % _kind(parts["igniter"], "igniter"), at)
	var nid := "rig_nozzle_%s" % _kind(parts.get("nozzle", {}), "nozzle")
	_part(parts, "nozzle", nid, noz_at)
	var grip := Art.make_static("rig_body")
	grip.position = at
	_paint(grip, BODY_STEEL)
	gun.add_child(grip)
	part_nodes["body"] = grip
	_hose_in = at + Art.point("rig_body", "hose_in")
	if _has(parts, "shroud"):
		_part(parts, "shroud", "rig_shroud_%s" % _kind(parts["shroud"], "shroud"), at)
	if _has(parts, "pump"):
		var pid := "rig_pump_%s" % _kind(parts["pump"], "pump")
		_part(parts, "pump", pid, at)
		_hose_in = at + Art.point(pid, "hose_in")
	return nid


func _has(parts: Dictionary, slot: String) -> bool:
	return not parts.get(slot, {}).is_empty()


## The kind of part to draw for a slot, from its part's old art name (part_nozzle_fan -> "fan").
func _kind(pd: Dictionary, slot: String) -> String:
	var kinds: Array = KINDS[slot]
	var art := String(ItemDB.part_def(String(pd.get("base", ""))).get("art", ""))
	for k in kinds:
		if art.ends_with("_" + k):
			return k
	return kinds[0]


func _part(parts: Dictionary, slot: String, id: String, pos: Vector2) -> void:
	var spr := Art.make_static(id)
	spr.position = pos
	_paint(spr, part_color(parts.get(slot, {})))
	gun.add_child(spr)
	part_nodes[slot] = spr


## A part's colour: its set's for a set piece, pink for an exotic, else its tier's, over steel.
static func part_color(pd: Dictionary) -> Color:
	if pd.is_empty():
		return STEEL
	var base := String(pd.get("base", ""))
	var d := ItemDB.part_def(base)
	var sid := String(d.get("set", ""))
	if sid != "":
		return STEEL.lerp(SetDB.set_color(sid), 0.6)
	if base.begins_with("exo_"):
		return STEEL.lerp(Color(ItemDB.EXOTIC_COLOR), 0.6)
	return STEEL.lerp(ItemDB.tier_color(int(d.get("tier", 0))), 0.45)


## Recolour a grey sprite onto a ramp made from one colour (materials are shared by colour).
static func _paint(spr: CanvasItem, c: Color) -> void:
	var key := c.to_html(false)
	if not _materials.has(key):
		var m := ShaderMaterial.new()
		m.shader = RECOLOR
		m.set_shader_parameter("shadow", c.darkened(0.55))
		m.set_shader_parameter("base", c.darkened(0.25))
		m.set_shader_parameter("light", c)
		m.set_shader_parameter("highlight", c.lightened(0.45))
		_materials[key] = m
	spr.material = _materials[key]


## Bottom-centre of the i-th tank relative to the frame's position.
static func bay(frame_art: String, i: int) -> Vector2:
	var pts: Dictionary = Art.def(frame_art).get("points", {})
	if pts.has("bay_%d" % i):
		return Art.point(frame_art, "bay_%d" % i)
	return Art.point(frame_art, "bay_0")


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


## The loaded tank looks full; the others are dimmed. The far side is a shade darker.
func set_active_tank(i: int) -> void:
	active_tank = i
	for t in tank_nodes:
		var on: bool = int(t.get_meta("index")) == i
		var v := (1.0 if on else 0.72) * (FAR_SHADE if int(t.get_meta("depth", 0)) < 0 else 1.0)
		t.modulate = Color(v, v, v)
	for m in mod_nodes:
		var mv := FAR_SHADE if int(m.get_meta("depth", 0)) < 0 else 1.0
		m.modulate = Color(mv, mv, mv)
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


## Where the fuel line leaves the pack: the filter's outlet (the frame's bottom without one).
func hose_start() -> Vector2:
	return _hose_out


## The pump's fuel port (the grip's without a pump) in rig space.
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
	var low := maxf(start.y, end.y) + 14.0
	var way := [start, start + Vector2(8, 5), Vector2(lerpf(start.x, end.x, 0.5), low), end + Vector2(-10, 12), end]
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
