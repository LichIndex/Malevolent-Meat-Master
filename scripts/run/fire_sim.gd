class_name FireSim
extends Node2D
## Live fire (v0.5): a small fluid simulation draws every flame in a run.
## Purely visual: damage, burn stacks and pools still come from the cone and
## the effects exactly as before.
##
## The grid covers the arena (1280 x 720) at 2 x 2 game pixels a cell (LIVE
## HIGH) or 4 x 4 (LIVE LOW). Each frame, in the Compatibility renderer:
##   mask: mutant bodies (fire slows hard inside them), burning mutants and
##         burning pools, drawn as ellipses
##   flow: move the air, push it (heat rises, liquid drags it down, swirls,
##         turbulence, the nozzle and blasts), then pressure passes so it
##         swirls instead of piling up
##   dye:  heat, smoke, liquid in the air and puddles on the ground
##   tint: which tank's fuel is where, so swaps and the Gatling Drum show
##         each fuel's own colour and behaviour
## Each fuel's look comes from its content file (FuelDef "Fire look" fields,
## FuelDB.FUELS[id]["fire"]). The sim sleeps when nothing is burning.

const ARENA := Vector2(1280, 720)
const SLOTS := 4
const BASE_RANGE := 500.0
const BASE_CONE := 24.0
const BURST_LIFE := 0.14
const SLEEP_AFTER := 5.0
## Off for recordings and test runs (a software renderer is always slow).
static var auto_quality := true
## v0.6.9: wide nozzles fire several tongues fanned across their cone so the fire fills it.
## Off = the v0.5-v0.6.8 single jet (and no cut-off past the range).
static var tongues_on := true
const TONGUE_FROM := 30.0              # cone degrees: narrower cones keep the single jet
const TONGUE_DEG := 20.0               # one tongue per this many degrees of cone (2 to 5)
static var TONGUE_FILL := 0.3          # each tongue's spread, as a share of its slice of the cone
static var FEED_FRAC := 0.2            # how far out each tongue is fed (share of the range)
static var STEER_FRAC := 0.5           # how far each tongue's lane steers the air (share of the range)
static var STEER_MIX := 0.3            # how hard (per frame)
static var REACH_CUT := 1.0            # heat past this share of the range dies off fast...
static var REACH_COOL := 10.0          # ...this fast (per second, on top of the fuel's own cooling)

var run: RunController
var quality := 2                       # 2 = LIVE HIGH, 1 = LIVE LOW
var cell_px := 2.0
var grid := Vector2i(640, 360)
var asleep := false
var _mask_vp: SubViewport
var _flow_vp: SubViewport
var _dye_vp: SubViewport
var _tint_vp: SubViewport
var _mask_draw: Node2D
var _adv: ShaderMaterial
var _div: ShaderMaterial
var _jac: ShaderMaterial
var _grad: ShaderMaterial
var _dye: ShaderMaterial
var _tint: ShaderMaterial
var _render: TextureRect
var _render_mat: ShaderMaterial
var _mask_mat: ShaderMaterial
var _recipes: Array = []               # per tank slot
var _bursts: Array = []                # {pos, radius, t, slot}
var _reset := 2
var _idle := 0.0
var _t := 0.0
var _fps_t := 0.0
var _fps_frames := 0
var _fps_checked := false
var _fire_t := 0.0                      # seconds since the trigger went down


func setup(r: RunController, q: int) -> void:
	run = r
	quality = clampi(q, 1, 2)
	cell_px = 2.0 if quality == 2 else 4.0
	grid = Vector2i(int(ARENA.x / cell_px), int(ARENA.y / cell_px))


func _ready() -> void:
	z_index = 6
	_recipes.clear()
	var tanks: Array = run.player.thrower.tanks
	for i in SLOTS:
		var fid := str(tanks[i]["fuel"]) if i < tanks.size() else ""
		_recipes.append(recipe(fid))
	_build()
	run.player.thrower.vented.connect(func(_spent: float, radius: float):
		add_burst(run.player.position + Vector2(0, -50), radius, run.player.thrower.active))


## A fuel's fire recipe, with every field filled in.
static func recipe(fuel_id: String) -> Dictionary:
	var r: Dictionary = FuelDef.new().fire_recipe()
	if FuelDB.FUELS.has(fuel_id):
		var f: Dictionary = FuelDB.FUELS[fuel_id]
		if f.has("fire"):
			r.merge(f["fire"], true)
		elif f.has("color"):
			var d := FuelDef.new()
			d.color = Color(f["color"])
			r = d.fire_recipe()
	return r


func add_burst(world_pos: Vector2, radius: float, slot: int) -> void:
	_bursts.append({"pos": world_pos, "radius": radius, "t": 0.0, "slot": clampi(slot, 0, SLOTS - 1)})


# ------------------------------------------------------------------ building
func _build() -> void:
	for c in get_children():
		c.queue_free()
	_mask_vp = SubViewport.new()
	_mask_vp.size = grid
	_mask_vp.transparent_bg = true
	_mask_vp.disable_3d = true
	_mask_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	_mask_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_mask_vp)
	_mask_vp.canvas_transform = Transform2D.IDENTITY.scaled(Vector2.ONE / cell_px)
	_mask_draw = Node2D.new()
	_mask_mat = ShaderMaterial.new()
	_mask_mat.shader = load("res://shaders/fire/fire_mask.gdshader")
	_mask_draw.material = _mask_mat
	_mask_draw.draw.connect(_draw_mask)
	_mask_vp.add_child(_mask_draw)

	_flow_vp = _sim_vp()
	_dye_vp = _sim_vp()
	_tint_vp = _sim_vp()
	_adv = _pass(_flow_vp, "res://shaders/fire/fire_flow_advect.gdshader", false)
	_div = _pass(_flow_vp, "res://shaders/fire/fire_flow_div.gdshader", true)
	_jac = ShaderMaterial.new()
	_jac.shader = load("res://shaders/fire/fire_flow_jacobi.gdshader")
	for i in (20 if quality == 2 else 12):
		_pass(_flow_vp, "", true, _jac)
	_grad = _pass(_flow_vp, "res://shaders/fire/fire_flow_grad.gdshader", true)
	_dye = _pass(_dye_vp, "res://shaders/fire/fire_dye.gdshader", false)
	_tint = _pass(_tint_vp, "res://shaders/fire/fire_tint.gdshader", false)
	_adv.set_shader_parameter("dye_tex", _dye_vp.get_texture())
	_adv.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_dye.set_shader_parameter("flow_tex", _flow_vp.get_texture())
	_dye.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_tint.set_shader_parameter("flow_tex", _flow_vp.get_texture())
	for m in _all_mats():
		m.set_shader_parameter("grid", Vector2(grid))
		m.set_shader_parameter("cell_px", cell_px)
		m.set_shader_parameter("mask_tex", _mask_vp.get_texture())

	_render = TextureRect.new()
	_render.texture = _dye_vp.get_texture()
	_render.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_render.stretch_mode = TextureRect.STRETCH_SCALE
	_render.size = ARENA
	_render.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_render.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_render_mat = ShaderMaterial.new()
	_render_mat.shader = load("res://shaders/fire/fire_render.gdshader")
	_render_mat.set_shader_parameter("grid", Vector2(grid))
	_render_mat.set_shader_parameter("tint_tex", _tint_vp.get_texture())
	_apply_looks()
	_render.material = _render_mat
	add_child(_render)
	_reset = 2
	asleep = false


func _sim_vp() -> SubViewport:
	var v := SubViewport.new()
	v.size = grid
	v.use_hdr_2d = true
	v.transparent_bg = true
	v.disable_3d = true
	v.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(v)
	return v


func _pass(v: SubViewport, path: String, copy_first: bool, mat: ShaderMaterial = null) -> ShaderMaterial:
	if copy_first:
		var b := BackBufferCopy.new()
		b.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
		v.add_child(b)
	var r := ColorRect.new()
	r.size = Vector2(grid)
	var m := mat
	if m == null:
		m = ShaderMaterial.new()
		m.shader = load(path)
	r.material = m
	v.add_child(r)
	return m


func _all_mats() -> Array:
	return [_adv, _div, _jac, _grad, _dye, _tint]


## Palettes (one row per tank slot) and the per-slot colours for the render pass.
func _apply_looks() -> void:
	var w := 64
	var img := Image.create(w, SLOTS, false, Image.FORMAT_RGBA8)
	var smoke := []
	var gel := []
	var gel_hot := []
	var opac := Vector4.ZERO
	var crack := Vector4.ZERO
	for s in SLOTS:
		var r: Dictionary = _recipes[s]
		var pal: Array = r["palette"]
		for x in w:
			var i := clampi(int(float(x) / w * pal.size()), 0, pal.size() - 1)
			img.set_pixel(x, s, Color(str(pal[i])))
		var sm: Array = r["smoke"]
		smoke.append(Vector4(sm[0], sm[1], sm[2], sm[3]))
		var g := Color(str(r["gel"]))
		var gh := Color(str(r["gel_hot"]))
		gel.append(Vector4(g.r, g.g, g.b, 1.0))
		gel_hot.append(Vector4(gh.r, gh.g, gh.b, 1.0))
		opac[s] = float(r["opacity"])
		crack[s] = float(r["crackle"])
	_render_mat.set_shader_parameter("palettes", ImageTexture.create_from_image(img))
	_render_mat.set_shader_parameter("smoke4", PackedVector4Array(smoke))
	_render_mat.set_shader_parameter("gel4", PackedVector4Array(gel))
	_render_mat.set_shader_parameter("gel_hot4", PackedVector4Array(gel_hot))
	_render_mat.set_shader_parameter("opacity4", opac)
	_render_mat.set_shader_parameter("crackle4", crack)


func _slot_vec(key: String, scale := 1.0) -> Vector4:
	var v := Vector4.ZERO
	for s in SLOTS:
		v[s] = float(_recipes[s][key]) * scale
	return v


func _blob(r: Dictionary, t: float) -> float:
	var hz := float(r["blob_hz"])
	if hz <= 0.0 or float(r["mass"]) <= 0.0:
		return 0.0
	return float(r["mass"]) * pow(0.5 + 0.5 * sin(TAU * hz * t), 6.0)


## Heat level 0..1 and which tank's fuel dominates on a mutant.
static func burn_view(e: Enemy) -> Vector2:
	var stacks := 0
	var best := 0
	var best_n := -1
	for k in e.burns:
		var n: int = e.burns[k].stack_count
		stacks += n
		if n > best_n:
			best_n = n
			best = int(k)
	return Vector2(clampf(log(1.0 + stacks) / log(60.0), 0.0, 1.0), clampi(best, 0, SLOTS - 1))


# ------------------------------------------------------------------ per frame
func _process(delta: float) -> void:
	var dt := clampf(delta, 1.0 / 240.0, 1.0 / 30.0)
	_t += dt
	var ft: Flamethrower = run.player.thrower
	var live_bursts: Array = []
	for b in _bursts:
		b["t"] += dt
		if b["t"] < BURST_LIFE:
			live_bursts.append(b)
	_bursts = live_bursts
	for b in run.effects.bursts:
		if not b.has("fire_seen"):
			b["fire_seen"] = true
			add_burst(b["pos"], float(b["radius"]), ft.active)
	var burning := false
	for e in run.enemies:
		if not e.dead and not e.burns.is_empty():
			burning = true
			break
	var busy := ft.firing or burning or not run.effects.areas.is_empty() or not _bursts.is_empty()
	_idle = 0.0 if busy else _idle + dt
	var sleep := _idle > SLEEP_AFTER
	if sleep != asleep:
		asleep = sleep
		_render.visible = not sleep
		if not sleep:
			_reset = 2
	if asleep:
		return
	_check_speed(dt, ft)
	_feed(dt, ft)
	_mask_draw.queue_redraw()
	for v in [_mask_vp, _flow_vp, _dye_vp, _tint_vp]:
		v.render_target_update_mode = SubViewport.UPDATE_ONCE


func _feed(dt: float, ft: Flamethrower) -> void:
	var tanks: Array = ft.tanks
	var gatling := ft.mech("gatling") > 0.0
	var slots: Array = []
	if ft.firing and not tanks.is_empty():
		if gatling:
			for i in mini(SLOTS, tanks.size()):
				if float(ft.fuel[i]) >= 1.0 or i == ft.active:
					slots.append(i)
		else:
			slots.append(mini(ft.active, SLOTS - 1))
	var ring := ft.cone_deg >= 359.0
	var range_k := ft.range_px / BASE_RANGE
	var cone_k := clampf(ft.cone_deg / BASE_CONE, 0.3, 3.0)
	var stripe_slot := Vector4.ZERO
	var stripe_speed := Vector4.ONE * 100.0
	var stripe_half := Vector4.ONE * 0.1
	for k in slots.size():
		var r: Dictionary = _recipes[slots[k]]
		stripe_slot[k] = float(slots[k])
		stripe_speed[k] = float(r["speed"]) * range_k * (1.4 if ring else 1.0) / cell_px
		stripe_half[k] = minf(1.2, deg_to_rad(float(r["cone"])) * 0.5 * (1.0 if ring else cone_k))
	var mz_world := run.player.muzzle_position()
	var ring_c := (run.player.position + Vector2(0, -50)) / cell_px
	var t := _t
	var wob := 0.25 * sin(TAU * 2.3 * t) + 0.15 * sin(TAU * 5.1 * t + 1.3)
	_fire_t = _fire_t + dt if not slots.is_empty() else 0.0
	# when the trigger goes down the jet shoots out as a column (so it doesn't punch a round
	# bubble into still air), then lets go and breaks up on its own
	var lead := 0.0
	if not ring and not slots.is_empty():
		var vmax := 0.0
		for k in slots.size():
			vmax = maxf(vmax, stripe_speed[k])
		var reach := ft.range_px * 0.55 / cell_px
		if _fire_t < 0.35:
			lead = minf(reach, vmax * _fire_t * 0.9)
		elif _fire_t < 0.6:
			lead = minf(reach, vmax * 0.35 * 0.9) * (1.0 - (_fire_t - 0.35) / 0.25)
	var puff := 1.0 + 0.12 * sin(TAU * 3.7 * t) + 0.06 * sin(TAU * 9.0 * t)
	var bursts := PackedVector4Array()
	var burst_slot := Vector4.ZERO
	for i in mini(4, _bursts.size()):
		var b: Dictionary = _bursts[i]
		var p: Vector2 = b["pos"] / cell_px
		bursts.append(Vector4(p.x, p.y, float(b["radius"]) / cell_px, 1.0 - float(b["t"]) / BURST_LIFE))
		burst_slot[i] = float(b["slot"])
	while bursts.size() < 4:
		bursts.append(Vector4(-1000, -1000, 0, 0))
	# v0.6.9: the tongue fan for wide cones
	var tg := tongue_setup(ft.cone_deg, float(_recipes[mini(ft.active, SLOTS - 1)]["cone"])) if tongues_on and not ring else {"n": 1, "span": 0.0, "half": 0.1}
	var r_on := 1.0 if _reset > 0 else 0.0
	_reset = maxi(0, _reset - 1)
	var common := {
		"dt": dt, "t": t, "reset": r_on, "firing": 1 if not slots.is_empty() else 0, "mode": 1 if ring else 0,
		"muzzle": mz_world / cell_px, "aim": run.player.aim_radians(), "ring_c": ring_c,
		"ring_r0": 64.0 / cell_px, "lead": lead,
		"tongues": int(tg["n"]), "tongue_span": float(tg["span"]), "tongue_half": float(tg["half"]),
		"steer_len": ft.range_px * STEER_FRAC / cell_px, "steer_mix": STEER_MIX, "tongue_feed": ft.range_px * FEED_FRAC / cell_px,
		"reach_cells": ft.range_px * REACH_CUT / cell_px if tongues_on and not ring else 0.0, "reach_cool": REACH_COOL, "nozzle_r": maxf(1.1, 4.4 / cell_px), "wob": wob, "puff": puff,
		"n_stripes": maxi(1, slots.size()), "stripe_slot": stripe_slot, "stripe_speed": stripe_speed,
		"stripe_half": stripe_half, "bursts": bursts, "n_bursts": mini(4, _bursts.size()), "burst_slot": burst_slot,
	}
	for m in _all_mats():
		for k in common:
			m.set_shader_parameter(k, common[k])
	var active := mini(ft.active, SLOTS - 1)
	_adv.set_shader_parameter("active_slot", active)
	_adv.set_shader_parameter("buoy4", _slot_vec("buoy", 1.0 / cell_px))
	_adv.set_shader_parameter("weight4", _slot_vec("weight", 1.0 / cell_px))
	_adv.set_shader_parameter("vort4", _slot_vec("vort", 2.0 / cell_px))
	_adv.set_shader_parameter("noise4", _slot_vec("noise", 8.0 / cell_px))
	_adv.set_shader_parameter("drag4", _slot_vec("drag"))
	_dye.set_shader_parameter("active_slot", active)
	_dye.set_shader_parameter("ground_drop", (run.player.position.y - mz_world.y) / cell_px)
	_dye.set_shader_parameter("cool4", _slot_vec("cool"))
	_dye.set_shader_parameter("soot4", _slot_vec("soot"))
	_dye.set_shader_parameter("smoke_fade4", _slot_vec("smoke_decay"))
	_dye.set_shader_parameter("liquid_fade4", _slot_vec("mass_decay"))
	_dye.set_shader_parameter("liquid_burn4", _slot_vec("mass_burn"))
	_dye.set_shader_parameter("fall4", _slot_vec("fall", 1.0 / cell_px))
	_dye.set_shader_parameter("pops4", _slot_vec("pops"))
	var blob := Vector4.ZERO
	for s in SLOTS:
		blob[s] = _blob(_recipes[s], t)
	_dye.set_shader_parameter("blob4", blob)
	_render_mat.set_shader_parameter("active_slot", active)


## v0.6.9: how many tongues a cone fires and how they fan: n, span (the outer tongues' angle
## off the aim, radians) and half (each tongue's spread). A fuel's own fire spread (24 = an
## ordinary flame) makes its tongues fatter or thinner.
static func tongue_setup(cone_deg: float, fuel_spread := 24.0) -> Dictionary:
	if cone_deg < TONGUE_FROM:
		return {"n": 1, "span": 0.0, "half": 0.1}
	var n := clampi(roundi(cone_deg / TONGUE_DEG), 2, 5)
	var half := deg_to_rad(minf(cone_deg, 150.0)) * 0.5
	var slice := half / n
	return {"n": n, "span": half - slice, "half": slice * TONGUE_FILL * clampf(fuel_spread / 24.0, 0.5, 1.3)}


## Mutants, burning halos and pools, drawn in world pixels into the mask.
func _draw_mask() -> void:
	var n := _mask_draw
	for a in run.effects.areas:
		var slot := clampi(int(a["key"]), 0, SLOTS - 1)
		_ellipse(n, a["pos"], Vector2(float(a["radius"]) * 0.9, float(a["radius"]) * 0.45), Color(0, 0, 1, (slot + 0.5) / SLOTS))
	var bodies: Array = []
	for e in run.enemies:
		if e.dead:
			continue
		var h := e.height
		var c := e.position + Vector2(0, -h * 0.47)
		var bv := burn_view(e)
		var sa := (bv.y + 0.5) / SLOTS
		if bv.x > 0.02:
			_ellipse(n, c + Vector2(0, -h * 0.06), Vector2(h * 0.24, h * 0.46), Color(0, bv.x, 0, sa))
		bodies.append([c, Vector2(h * 0.17, h * 0.38), Color(1, bv.x, 0, sa)])
	# the pig: fire and smoke flow round him instead of sitting on him
	bodies.append([run.player.position + Vector2(0, -62), Vector2(30, 58), Color(1, 0, 0, 0.125)])
	for b in bodies:
		_ellipse(n, b[0], b[1], b[2])
	n.draw_set_transform_matrix(Transform2D.IDENTITY)


func _ellipse(n: Node2D, c: Vector2, r: Vector2, col: Color) -> void:
	n.draw_set_transform(c, 0.0, r)
	n.draw_circle(Vector2.ZERO, 1.0, col)


## LIVE HIGH that can't keep up drops to LIVE LOW once, and remembers it.
func _check_speed(dt: float, ft: Flamethrower) -> void:
	if _fps_checked or quality < 2 or not ft.firing or not auto_quality or Engine.get_write_movie_path() != "":
		return
	_fps_t += dt
	_fps_frames += 1
	if _fps_t < 4.0:
		return
	_fps_checked = true
	var fps := Engine.get_frames_per_second()
	if fps > 0.0 and fps < 48.0:
		quality = 1
		cell_px = 4.0
		grid = Vector2i(int(ARENA.x / cell_px), int(ARENA.y / cell_px))
		_build()
		Settings.set_value("fire_quality", 1)
		run.hud.banner("FIRE EFFECTS: LIVE LOW (SEE SETTINGS)", UITheme.ACCENT, 2.0)
