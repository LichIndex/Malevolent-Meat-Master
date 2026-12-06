class_name GunRig
extends Node2D
## Modular visual of the pig and his flamethrower. Every part is its own sprite layer
## anchored by named points, so swapping a part swaps its sprite.
## Used in runs (Player), the Loadout preview, the status sheet and the title screen.
##
## v0.8.5 layout (Brian's layout sheet; parts from tools/art_v4/rig_parts.py, data/rig_art.gd):
##   * (v0.8.5-v0.8.6: the pack rode on the back, the filter under it.)
##   * The gun: the grip (the gun's body) under the pump at the back, the shroud's cover over the
##     barrel, the nozzle's barrel forward to its mouth, and the igniter's pipe under the barrel up
##     to a pilot below the mouth.
##   * v0.8.7: the MEAT truck. No backpack: the pig fights from the truck's roof and his tanks stand
##     in a rack behind him (tank 1 next to him, the rest to the left), the filter on the roof at
##     the rack's end, the fuel line from it to the pump. One style, from Brian's image: a dark
##     receiver, a long barrel, a rust-red sleeve at the muzzle, tall propane-style tanks.
##   * v0.8.7 (Brian's sheet, tools/art_v4/sheet_cut.py): the pig in his Holding Pose. The gun turns
##     about the fist at his chest (its pistol grip in that fist); his reaching arm turns about its
##     shoulder so its fist stays on the barrel; the hose runs from the loaded tank's valve.
##   * Parts are drawn in greys; a shader recolours each from its tier (a set piece from its set,
##     an exotic pink), and each tank from its fuel.
##
##   * v0.9.4: FUEL STYLES (tools/art_v4/fuel_styles.py, from the user's style guides). Each tank wears
##     its own fuel's details; the rack, the shroud, the receiver, the pilot and the hose wear the
##     LOADED tank's, and change on a swap. Settings.rig_styles off: the neutral look.
##
## Layers back to front: tanks, bands, the rack, the filter, body, hose, arm, then the gun (igniter,
## nozzle, grip, shroud, pump), the reaching arm and the fist at his chest. The gun moves with the
## arm's recoil frames; the muzzle (and the flame) and his fists do not.

const LAYER_SLOTS := ["pump", "filter", "shroud", "igniter", "nozzle"]
const RECOLOR := preload("res://shaders/rig/rig_recolor.gdshader")
const STEEL := Color("7c7884")             # v0.8.7: darker gunmetal (Brian's image)
const BODY_STEEL := Color("5a5662")
const TANK_BASE := Color("8a8470")         # the tanks' khaki, under their fuel's colour
## v0.8.7: tank 1's bottom centre beside the pig's feet (the rack's origin); the others go left.
const RACK_AT := Vector2(-62, 0)
const RACK_PITCH := 22.0                   # v0.9.63: px between the upright tanks in the Loadout picture's rack
const PREVIEW_ROW_RIGHT := Vector2(-46.0, -80.0)  # the same row in a preview: behind him, on the ground
const ROOF_ROW_RIGHT := Vector2(-93.2, -82.4)   # v0.9.62: the roof tanks' row: its right end and top, from his feet (the truck's rack)
## v0.9.4: each fuel style's hose: [colour, pattern] ("" ribbed, "smooth", "tape" bands, "drip").
const STYLE_HOSE := {
	"fuel_rad": ["3a4038", ""], "fuel_fryer": ["5a3a44", ""], "fuel_hooch": ["8a4a2a", ""], "fuel_ion": ["2e2c30", "tape"],
	"fuel_thermite": ["26222a", "drip"], "fuel_napalm": ["9a7a50", "smooth"], "fuel_lard": ["6a4630", ""],
}
## The old part art names the kind of part (bell, hand, tape...); the rig draws that kind.
const KINDS := {
	"nozzle": ["bell", "fan", "blower", "pinhole", "shower"],
	"pump": ["hand", "bilge", "turbo"],
	"shroud": ["tape", "radiator", "cryo"],
	"igniter": ["spark", "flare", "arc"],
	"filter": ["sock", "charcoal", "centrifuge"],
}

var body: AnimatedSprite2D
var arm_back: Node2D                      # v0.9.61: the far arm's holder, under the body
var rack_frame: Sprite2D                   # v0.9.63: the new rack in a preview (null in a fight)
var forearm: Sprite2D                     # v0.8.7: his reaching arm (turned to keep its fist on the barrel)
var hands: Sprite2D                       # v0.8.7: the fist at his chest, over the grip
var arm_pivot: Node2D
var arm: AnimatedSprite2D
var gun: Node2D                           # everything bolted to the arm
var hose: Line2D
var chassis: Sprite2D                     # v0.8.7: the tank rack (the chassis slot)
var tank_nodes: Array = []
var preview := false                      # v0.9.62: set before build(): this rig is shown without the truck (a panel, the menu)
var roof_cap: Sprite2D                    # v0.9.62: the left end of the roof tanks' row
var part_nodes := {}
var muzzle_local := Vector2.ZERO          # muzzle position in arm_pivot space
var active_tank := 0
var shoulder := Vector2.ZERO
var _hose_in := Vector2.ZERO              # the pump's fuel port, in gun space
var _hose_out := Vector2.ZERO             # the filter's outlet, in rig space
var _bob := 0.0
var _recoil: Array = []
var _anim_frames := {}                    # animation -> sheet frame indexes
var _arm_shoulder := Vector2.ZERO         # the reaching arm's shoulder, from the pivot (unturned)
var _arm_len := 0.0                       # its shoulder to its fist
var _arm_rest := 0.0                      # the angle of that in its sprite
var _fist_y := 0.0                        # where the fist holds the barrel, below the pivot line
var style_fuel := ""                      # v0.9.4: the fuel whose style the gun, hose and rack wear
var _style_nodes := {}                    # "rack", "shroud", "body", "pilot" -> its style sprite
var _hose_plain: Color                    # the fuel line's own colour (the neutral look)
var _tank_count := 1

static var _arm_frames_cache: SpriteFrames = null


## Every generated rig part's sprite id.
static func RIG_IDS() -> Array:
	return Art.RigArt.SPRITES.keys()
static var _materials := {}


## v0.9.4: the style sprite id for a part and a fuel, or "" when there's none (or styles are off).
static func style_id(part: String, fuel: String) -> String:
	if not Settings.rig_styles or fuel == "":
		return ""
	var id := "rig_style_%s_%s" % [part, fuel.trim_prefix("fuel_")]
	return id if Art.RigStyleArt.SPRITES.has(id) else ""


## The rack for a tank count (1-4).
## v0.9.62: a roof tank's art for a fuel: kind "tank" or "cap" (the row's left end).
static func roof_id(kind: String, fuel_id: String) -> String:
	return "roof_%s_%s" % [kind, fuel_id.replace("fuel_", "")]


static func chassis_id(n: int) -> String:
	return "rig_chassis_%d" % clampi(n, 1, 4)


## parts: slot -> {base}; tank_fuels: [fuel id...] in mount order (the first is loaded).
func build(parts: Dictionary, tank_fuels: Array) -> void:
	for c in get_children():
		c.queue_free()
	tank_nodes.clear()
	roof_cap = null
	rack_frame = null
	part_nodes.clear()
	_style_nodes.clear()
	style_fuel = ""
	shoulder = Art.point("player_body", "shoulder")
	var n := clampi(tank_fuels.size(), 1, 4)

	# ---- the roof: the tanks (tank 1 beside him), the rack in front, the filter
	var cid := chassis_id(n)
	chassis = Art.make_static(cid)
	chassis.position = RACK_AT
	_paint(chassis, part_color(parts.get("chassis", {})))
	var roof := Art.has_sprite("roof_tank_lard")       # v0.9.62: the roof tanks have their own art
	# v0.9.63: a preview (the Loadout picture) shows the new rack: its frame for this many tanks and
	# the upright tanks standing in it. The truck's roof tanks in a fight are as they were.
	var rack_new := preview and roof and Art.has_sprite("rack_frame_%d" % n)
	if rack_new:
		var fid0 := "rack_frame_%d" % n
		var right0 := PREVIEW_ROW_RIGHT + Vector2(0, 84.0)      # the row's right end, on the ground
		var fw := float(Art.def(fid0)["size"].x) * Art.scale_of(fid0)
		var x0 := right0.x - fw
		var made0 := []
		for i in mini(n, tank_fuels.size()):
			var fuel_id: String = tank_fuels[i]
			if fuel_id == "":
				continue
			var tid := "rack_tank_%s" % ["a", "b", "c"][i % 3]
			var t := Art.make_static(tid)
			# tank 1 is beside him (the right end); the rest step left, RACK_PITCH apart
			t.position = Vector2(right0.x - 3.0 - float(Art.def(tid)["size"].x) * Art.scale_of(tid) - RACK_PITCH * i, right0.y - 3.0)
			t.set_meta("index", i)
			t.set_meta("fuel", fuel_id)
			t.set_meta("art", tid)
			made0.append(t)
			tank_nodes.append(t)
		for k in range(made0.size() - 1, -1, -1):
			add_child(made0[k])
		rack_frame = Art.make_static(fid0)
		rack_frame.position = Vector2(x0, right0.y)
		add_child(rack_frame)
		chassis.visible = false
	elif roof:
		# One tank a fuel, each in its fuel's own look, lined up from beside him leftward along the
		# truck's roof rack, with the left end (pipes and gauge) of the last one's fuel on the row's end.
		# In a preview (no truck under him) the row stands on the ground behind him and the tanks
		# overlap, so four still fit a small panel.
		var right := PREVIEW_ROW_RIGHT if preview else ROOF_ROW_RIGHT
		var step := 0.45 if preview else 1.0
		var x := right.x
		var last := ""
		var made := []
		for i in mini(n, tank_fuels.size()):
			var fid: String = tank_fuels[i]
			if fid == "" or not Art.has_sprite(roof_id("tank", fid)):
				continue
			var id := roof_id("tank", fid)
			var w := float(Art.def(id)["size"].x) * Art.scale_of(id)
			x -= w if made.is_empty() else w * step
			var t := Art.make_static(id)
			t.position = Vector2(x, right.y)
			t.set_meta("index", i)
			t.set_meta("fuel", fid)
			t.set_meta("art", id)
			made.append(t)
			tank_nodes.append(t)
			last = fid
		if last != "":
			var cid2 := roof_id("cap", last)
			var cap := Art.make_static(cid2)
			cap.position = Vector2(x - float(Art.def(cid2)["size"].x) * Art.scale_of(cid2) * (0.6 if preview else 1.0), right.y)
			add_child(cap)
			roof_cap = cap
		for k in range(made.size() - 1, -1, -1):        # the one beside him is drawn last, over the rest
			add_child(made[k])
		chassis.visible = false                        # (the old rack: kept for what reads it, not drawn)
	for i in range(mini(n, tank_fuels.size()) - 1, -1, -1):
		if roof or rack_new:
			break
		var fid: String = tank_fuels[i]
		if fid == "":
			continue
		var t := Art.make_static("rig_tank")
		t.position = chassis.position + bay(cid, i)
		t.set_meta("index", i)
		t.set_meta("fuel", fid)
		_paint(t, FuelDB.color_of(fid).lerp(TANK_BASE, 0.3))
		var sid := style_id("tank", fid)
		if sid != "":                     # v0.9.4: the fuel's own details, over the tank (and dimmed with it)
			t.add_child(Art.make_static(sid))
		add_child(t)
		tank_nodes.append(t)
	add_child(chassis)
	_tank_count = n
	_style_nodes["rack"] = _style_slot(chassis, Vector2.ZERO)
	var fpt := chassis.position + Art.point(cid, "filter")
	_hose_out = fpt
	if _has(parts, "filter"):
		var fid := "rig_filter_%s" % _kind(parts["filter"], "filter")
		var f := Art.make_static(fid)
		f.position = fpt
		f.visible = not roof                           # (v0.9.62: the roof tanks' own pipework stands in for it)
		_paint(f, part_color(parts["filter"]))
		add_child(f)
		part_nodes["filter"] = f
		_hose_out = fpt + Art.point(fid, "out")

	# v0.9.61: his far arm is behind his body (it comes out from behind the apron): it hangs on a
	# node that copies the arm's pivot but is drawn first
	arm_back = Node2D.new()
	add_child(arm_back)
	body = Art.make_sprite("player_body", "idle")
	add_child(body)

	# ---- the fuel line, over the body and under the arm
	hose = Line2D.new()
	var line_def := ItemDB.part_def(parts.get("line", {}).get("base", "line_hose"))
	hose.width = maxf(4.0, float(line_def.get("hose_w", 3.0)) * 1.6)
	_hose_plain = Color(line_def.get("hose", "5f8a3a"))
	hose.texture = hose_texture(_hose_plain)
	hose.texture_mode = Line2D.LINE_TEXTURE_TILE
	hose.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	hose.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hose.joint_mode = Line2D.LINE_JOINT_ROUND
	hose.begin_cap_mode = Line2D.LINE_CAP_ROUND
	hose.end_cap_mode = Line2D.LINE_CAP_ROUND
	add_child(hose)

	# ---- the arm (its old bare wand cut off at the cuff) and the gun
	arm_pivot = Node2D.new()
	arm_pivot.position = shoulder
	add_child(arm_pivot)
	arm_pivot.visibility_changed.connect(func():
		if arm_back != null and arm_pivot != null:
			arm_back.visible = arm_pivot.visible)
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
	# v0.8.7: his fists. The reaching arm turns about its shoulder; the fist at his chest holds the
	# grip at the pivot and stays upright.
	forearm = Art.make_static("player_forearm")
	arm_back.add_child(forearm)
	hands = Art.make_static("player_hands")
	arm_pivot.add_child(hands)
	_arm_shoulder = Art.point("player_body", "arm_shoulder") - shoulder
	var fp := Art.point("player_forearm", "fist")
	_arm_len = fp.length()
	_arm_rest = fp.angle()
	_fist_y = Art.point("player_arm", "fist_line").y
	muzzle_local = Art.point("player_arm", "nozzle") + Art.point(nid, "tip")
	_pose_arms()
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
	if not as_drawn("rig_body"):
		_paint(grip, BODY_STEEL)
	gun.add_child(grip)
	part_nodes["body"] = grip
	if not as_drawn("rig_body"):                     # (v0.9.63: a part shown as drawn wears no fuel style over it)
		_style_nodes["body"] = _style_slot(grip, Vector2.ZERO)
	_hose_in = at + Art.point("rig_body", "hose_in")
	if _has(parts, "shroud"):
		_part(parts, "shroud", "rig_shroud_%s" % _kind(parts["shroud"], "shroud"), at)
		if not as_drawn("rig_shroud_%s" % _kind(parts["shroud"], "shroud")):
			_style_nodes["shroud"] = _style_slot(part_nodes["shroud"], Vector2.ZERO)
	if _has(parts, "igniter"):
		var iid := "rig_igniter_%s" % _kind(parts["igniter"], "igniter")
		if not as_drawn(iid):
			_style_nodes["pilot"] = _style_slot(part_nodes["igniter"], Art.point(iid, "pilot"))
	if _has(parts, "pump"):
		var pid := "rig_pump_%s" % _kind(parts["pump"], "pump")
		_part(parts, "pump", pid, at)
		_hose_in = at + Art.point(pid, "hose_in")
	return nid


## v0.9.63: a sprite shown as it was drawn, not recoloured to its part's tier or set ("drawn" in data/rig_art.gd).
static func as_drawn(id: String) -> bool:
	return Art.has_sprite(id) and bool(Art.def(id).get("drawn", false))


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
	if not as_drawn(id):                             # v0.9.63: the new parts are shown as drawn (steel and rust)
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
		# v0.8.7: a darker ramp (Brian's image: dark metal, light only on the edges)
		m.set_shader_parameter("shadow", c.darkened(0.68))
		m.set_shader_parameter("base", c.darkened(0.42))
		m.set_shader_parameter("light", c.darkened(0.12))
		m.set_shader_parameter("highlight", c.lightened(0.3))
		_materials[key] = m
	spr.material = _materials[key]


## Bottom-centre of the i-th tank relative to the frame's position.
static func bay(frame_art: String, i: int) -> Vector2:
	var pts: Dictionary = Art.def(frame_art).get("points", {})
	if pts.has("bay_%d" % i):
		return Art.point(frame_art, "bay_%d" % i)
	return Art.point(frame_art, "bay_0")


## A ribbed hose: dark edges, a highlight along the top, a darker ring every 6 px. v0.9.4: a style's
## pattern: "smooth" (no rings), "tape" (a band of silver duct tape now and then), "drip" (a glowing
## drop of molten metal now and then).
static func hose_texture(c: Color, pattern := "") -> ImageTexture:
	var w := 96 if pattern == "tape" or pattern == "drip" else 16
	var h := 24
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for x in w:
		var rib := 0.5 + 0.5 * cos(float(x) * TAU / 8.0)
		for y in h:
			var v := (float(y) + 0.5) / float(h)
			var cyl := sin(clampf(v, 0.0, 1.0) * PI)
			var spec := exp(-pow((v - 0.28) / 0.14, 2.0))
			var edge_ao := smoothstep(0.0, 0.14, v) * smoothstep(0.0, 0.14, 1.0 - v)
			var col := c.darkened(0.62 * (1.0 - cyl)).lightened(0.28 * spec)
			if pattern != "smooth":
				col = col.darkened(0.22 * (1.0 - rib))
			col = Color("181316").lerp(col, edge_ao)
			var alpha := smoothstep(0.0, 0.07, v) * smoothstep(0.0, 0.07, 1.0 - v)
			if pattern == "tape" and x >= 38 and x < 54 and v > 0.06 and v < 0.94:
				var tape_base := Color("d8dce2").darkened(0.45 * (1.0 - cyl)).lightened(0.22 * spec)
				col = Color("1e1a1e").lerp(tape_base, edge_ao)
			if pattern == "drip" and x >= 60 and x < 68 and v >= 0.58:
				var glow := smoothstep(0.58, 0.95, v)
				col = col.lerp(Color("ffb838") if v < 0.82 else Color("ff6e18"), glow)
			col.a = alpha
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


## The loaded tank looks full; the others are dimmed. v0.9.4: the gun, hose and rack take its style.
func set_active_tank(i: int) -> void:
	active_tank = i
	var fuel := ""
	for t in tank_nodes:
		var on: bool = int(t.get_meta("index")) == i
		t.modulate = Color.WHITE if on else Color(0.72, 0.72, 0.72)
		if on:
			fuel = String(t.get_meta("fuel"))
	apply_style(fuel)
	_update_hose()


## v0.9.4: an empty sprite on a part for its style (its texture set by apply_style).
func _style_slot(parent: Node2D, at: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.position = at
	s.visible = false
	parent.add_child(s)
	return s


## v0.9.4: the rack, the gun's parts and the hose wear this fuel's style ("" or styles off: neutral).
func apply_style(fuel: String) -> void:
	style_fuel = fuel if style_id("tank", fuel) != "" else ""
	for part in _style_nodes:
		var s: Sprite2D = _style_nodes[part]
		if not is_instance_valid(s):
			continue
		var id := ""
		if style_fuel != "":
			id = style_id(part, style_fuel)
			if part == "rack":
				id = "rig_style_rack_%s_%d" % [style_fuel.trim_prefix("fuel_"), _tank_count]
				if not Art.RigStyleArt.SPRITES.has(id):
					id = ""
		s.visible = id != ""
		if id != "":
			s.texture = Art.texture(id)
			s.offset = -Art.origin_of(id)
	if hose != null:
		var hs: Array = STYLE_HOSE.get(style_fuel, [])
		hose.texture = hose_texture(Color(hs[0]), String(hs[1])) if not hs.is_empty() else hose_texture(_hose_plain)


func set_aim(rad: float) -> void:
	arm_pivot.rotation = rad
	if RunController.sim:
		return
	_pose_arms()
	_update_hose()


## v0.8.7: the reaching arm's fist on the barrel, wherever the gun points. In the pivot's (turned)
## space the barrel is the line y = _fist_y; the shoulder, fixed to his body, is turned back; the
## fist goes where that line is an arm's length from the shoulder (the front crossing).
func _pose_arms() -> void:
	if forearm == null or arm_pivot == null:
		return
	var s := _arm_shoulder.rotated(-arm_pivot.rotation)
	var dy := _fist_y - s.y
	var fist := Vector2(s.x + sqrt(maxf(0.0, _arm_len * _arm_len - dy * dy)), _fist_y)
	forearm.position = s
	forearm.rotation = (fist - s).angle() - _arm_rest
	arm_back.transform = arm_pivot.transform
	arm_back.visible = arm_pivot.visible
	hands.rotation = -arm_pivot.rotation


func set_firing(on: bool) -> void:
	var want := "fire" if on else "idle"
	if arm.animation != want:
		arm.play(want)
	if body != null and body.animation != "hurt" and body.animation != "dead" and body.sprite_frames != null and body.sprite_frames.has_animation(want):
		if body.animation != want:
			body.play(want)


func set_bob(offset_y: float) -> void:
	_bob = offset_y
	body.position.y = offset_y
	arm_pivot.position = shoulder + Vector2(0, offset_y)


func _process(_delta: float) -> void:
	if RunController.sim:
		return
	_update_hose()
	if arm_back != null and arm_pivot != null:
		arm_back.transform = arm_pivot.transform
		arm_back.visible = arm_pivot.visible
	if forearm != null and body != null and forearm.modulate != body.modulate:
		forearm.modulate = body.modulate          # his fists flash with him when he's hit
		hands.modulate = body.modulate


## Where the fuel line starts: v0.8.7, the loaded tank's valve (Brian's sheet: "Hose to Tank 1",
## "Hose to Tank 4"); the filter's outlet without tanks.
func hose_start() -> Vector2:
	for t in tank_nodes:
		if int(t.get_meta("index")) == active_tank:
			return (t as Node2D).position + Art.point(String(t.get_meta("art", "rig_tank")), "valve")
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
	# v0.8.7: out of the valve, down the tank's side to the roof, along it and up to the gun (never
	# below the roof)
	var low := -28.0
	var side := Vector2(start.x + 18.0, lerpf(start.y, low, 0.5))
	var way := [start, start + Vector2(9, -3), side, Vector2(lerpf(side.x, end.x, 0.5), low), end + Vector2(-8, 16), end]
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
