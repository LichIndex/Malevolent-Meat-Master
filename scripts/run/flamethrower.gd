class_name Flamethrower
extends Node2D
## The weapon, sitting at the muzzle. Several tanks may be mounted; one fires
## at a time and the pig swaps between them. Every unit spent is reported via
## `units_fired`; the Run applies one burn stack per unit to every mutant in
## the cone. Heat builds while firing and escalates into damage at the cap.

signal units_fired(units: int, tank: int)
signal ran_dry
signal swapped(tank: int)
signal overheating(delta: float)     # emitted every frame the gun sits at max heat while firing

var tanks: Array = []                # profiles from GameState.compute_loadout()
var fuel: Array = []                 # current fuel per tank
var active := 0
var flow := 8.0
var cone_deg := 24.0
var range_px := 500.0
var heat := 0.0
var heat_cap := 100.0
var cool := 25.0
var enabled := true
var trigger := false
var firing := false
var dry := false
var swap_t := 0.0
var bot_trigger := -1                # balance lab bots: 0 or 1 overrides the fire button

var _acc := 0.0
var _since_fire := 99.0
var _fire_t := 0.0
var _flames: CPUParticles2D
var _smoke: CPUParticles2D
var _pilot: AnimatedSprite2D
var _glow: Sprite2D


func setup(lo: Dictionary) -> void:
	tanks = lo["tanks"]
	fuel = []
	for t in tanks:
		fuel.append(float(t["capacity"]))
	flow = lo["flow"]
	cone_deg = lo["cone"]
	range_px = lo["range"]
	heat_cap = lo["heat_cap"]
	cool = lo["cool"]


func profile() -> Dictionary:
	return tanks[active]


func warm() -> bool:
	return heat >= heat_cap * Balance.HEAT_WARN


func overheated() -> bool:
	return heat >= heat_cap - 0.001


func _ready() -> void:
	z_index = 5
	if RunController.sim:            # balance lab: no particles, glow or pilot light
		return
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	_glow = Art.make_static("fx_glow")
	_glow.material = add
	_glow.position = Vector2(range_px * 0.35, 0)
	_glow.scale = Vector2(range_px / 40.0, maxf(2.5, range_px * tan(deg_to_rad(cone_deg * 0.5)) / 18.0))
	_glow.modulate = Color(1.0, 0.5, 0.15, 0.0)
	add_child(_glow)

	_smoke = CPUParticles2D.new()
	_smoke.texture = Art.texture("fx_smoke")
	_smoke.amount = 40
	_smoke.lifetime = 1.3
	_smoke.local_coords = false
	_smoke.emitting = false
	_smoke.direction = Vector2.RIGHT
	_smoke.spread = cone_deg * 0.5
	_smoke.initial_velocity_min = range_px * 0.35
	_smoke.initial_velocity_max = range_px * 0.6
	_smoke.damping_min = range_px * 0.2
	_smoke.damping_max = range_px * 0.3
	_smoke.gravity = Vector2(0, -50)
	_smoke.scale_amount_min = 3.0
	_smoke.scale_amount_max = 5.5
	_smoke.angle_min = -180.0
	_smoke.angle_max = 180.0
	var sg := Gradient.new()
	sg.set_color(0, Color(0.25, 0.2, 0.2, 0.0))
	sg.set_color(1, Color(0.15, 0.12, 0.12, 0.0))
	sg.add_point(0.25, Color(0.3, 0.25, 0.24, 0.35))
	_smoke.color_ramp = sg
	add_child(_smoke)

	_flames = CPUParticles2D.new()
	_flames.texture = Art.texture("fx_flame")
	_flames.material = add
	_flames.amount = 280
	_flames.lifetime = 0.5
	_flames.local_coords = false
	_flames.emitting = false
	_flames.direction = Vector2.RIGHT
	_flames.spread = cone_deg * 0.5
	_flames.gravity = Vector2(0, -70)
	_flames.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_flames.emission_sphere_radius = 4.0
	var v := range_px / _flames.lifetime
	_flames.initial_velocity_min = v * 0.72
	_flames.initial_velocity_max = v * 1.0
	_flames.angle_min = -180.0
	_flames.angle_max = 180.0
	_flames.scale_amount_min = 2.2
	_flames.scale_amount_max = 3.8
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.35))
	curve.add_point(Vector2(0.35, 1.0))
	curve.add_point(Vector2(1.0, 1.7))
	_flames.scale_amount_curve = curve
	add_child(_flames)
	_apply_fuel_look()

	_pilot = Art.make_sprite("fx_pilot", "flicker")
	_pilot.scale *= 0.8
	add_child(_pilot)


func _apply_fuel_look() -> void:
	if tanks.is_empty() or _flames == null:
		return
	var tint: Color = profile()["color"]
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.98, 0.85, 1.0))
	g.set_color(1, tint.darkened(0.7) * Color(1, 1, 1, 0))
	g.add_point(0.12, Color(1.0, 0.85, 0.35, 1.0).lerp(tint, 0.35))
	g.add_point(0.35, Color(1.0, 0.55, 0.12, 0.95).lerp(tint, 0.55))
	g.add_point(0.65, Color(0.9, 0.25, 0.08, 0.75).lerp(tint, 0.3))
	_flames.color_ramp = g
	_glow.modulate = Color(tint.r, tint.g * 0.7, tint.b * 0.5, _glow.modulate.a)


func swap_to(i: int) -> void:
	if i == active or i < 0 or i >= tanks.size():
		return
	active = i
	swap_t = Balance.TANK_SWAP_TIME
	_acc = 0.0
	_apply_fuel_look()
	swapped.emit(i)


func _process(delta: float) -> void:
	if enabled and tanks.size() > 1:
		if Input.is_action_just_pressed("swap_next"):
			swap_to((active + 1) % tanks.size())
		elif Input.is_action_just_pressed("swap_prev"):
			swap_to((active - 1 + tanks.size()) % tanks.size())
		for k in mini(3, tanks.size()):
			if Input.is_action_just_pressed("tank_%d" % (k + 1)):
				swap_to(k)
	swap_t = maxf(0.0, swap_t - delta)
	trigger = enabled and (Input.is_action_pressed("fire") if bot_trigger < 0 else bot_trigger == 1)
	var prof: Dictionary = profile() if not tanks.is_empty() else {}
	if trigger and swap_t <= 0.0 and not tanks.is_empty() and fuel[active] >= 1.0:
		if not firing and not RunController.sim:
			Sfx.play("flame_start", -6.0)
		firing = true
		dry = false
		_since_fire = 0.0
		var eff_flow := flow * (Balance.HEAT_WARN_FLOW if warm() else 1.0)
		_acc += eff_flow * delta
		var units := 0
		while _acc >= 1.0 and fuel[active] >= 1.0:
			_acc -= 1.0
			fuel[active] -= 1.0
			units += 1
		if units > 0:
			heat = minf(heat_cap, heat + units * float(prof["heat"]))
			units_fired.emit(units, active)
		if overheated():
			overheating.emit(delta)
	else:
		if trigger and not tanks.is_empty() and fuel[active] < 1.0 and not dry and swap_t <= 0.0:
			dry = true
			if not RunController.sim:
				Sfx.play("sputter", 0.0)
			ran_dry.emit()
		if not trigger:
			dry = false
		firing = false
		_acc = 0.0
		_since_fire += delta
		if _since_fire >= Balance.HEAT_COOL_DELAY:
			heat = maxf(0.0, heat - cool * delta)
	# regeneration: the active tank only while idle, inactive tanks always
	for i in tanks.size():
		var t: Dictionary = tanks[i]
		if i == active and (firing or _since_fire < Balance.FUEL_REGEN_DELAY):
			continue
		fuel[i] = minf(float(t["capacity"]), fuel[i] + float(t["regen"]) * delta)

	if _flames == null:
		return
	_flames.emitting = firing
	_smoke.emitting = firing
	Sfx.set_flame(firing)
	_pilot.visible = enabled and not tanks.is_empty() and fuel[active] >= 1.0
	_fire_t += delta
	var target_a := 0.55 + 0.1 * sin(_fire_t * 30.0) if firing else 0.0
	_glow.modulate.a = move_toward(_glow.modulate.a, target_a, delta * 4.0)
	queue_redraw()


func stop() -> void:
	enabled = false
	firing = false
	if _flames:
		_flames.emitting = false
		_smoke.emitting = false
		Sfx.set_flame(false)


func _draw() -> void:
	if not enabled or tanks.is_empty():
		return
	var half := deg_to_rad(cone_deg * 0.5)
	var pts := PackedVector2Array([Vector2.ZERO])
	var steps := 18
	for i in steps + 1:
		var a := -half + (2.0 * half) * i / steps
		pts.append(Vector2.from_angle(a) * range_px)
	var tint: Color = profile()["color"]
	var fill := Color(tint.r, tint.g * 0.7, tint.b * 0.4, 0.10 if firing else 0.035)
	draw_colored_polygon(pts, fill)
	var edge := Color(tint.r, tint.g, tint.b * 0.7, 0.45 if firing else 0.22)
	draw_dashed_line(Vector2.ZERO, Vector2.from_angle(-half) * range_px, edge, 2.0, 8.0)
	draw_dashed_line(Vector2.ZERO, Vector2.from_angle(half) * range_px, edge, 2.0, 8.0)
	draw_arc(Vector2.ZERO, range_px, -half, half, steps, edge, 2.0)
