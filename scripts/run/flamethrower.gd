class_name Flamethrower
extends Node2D
## The weapon. Sits at the muzzle and rotates with the arm.
##
## While the trigger is held and fuel remains it spends whole propellant units
## at `flow` units per second. Every unit spent is reported through
## `units_fired`; the Run applies one burn stack per unit to every enemy in the
## cone. There is no direct-hit damage anywhere (design doc §2).

signal units_fired(units: int)
signal ran_dry

var flow := 8.0
var capacity := 120.0
var fuel := 120.0
var regen := 5.0
var cone_deg := 24.0
var range_px := 500.0
var fuel_color := Color("e8c070")
var enabled := true
var trigger := false
var firing := false
var dry := false

var _acc := 0.0
var _since_fire := 99.0
var _fire_t := 0.0
var _flames: CPUParticles2D
var _smoke: CPUParticles2D
var _pilot: AnimatedSprite2D
var _glow: Sprite2D


func setup(s: Dictionary) -> void:
	flow = s["flow"]
	capacity = s["capacity"]
	fuel = capacity
	regen = s["regen"]
	cone_deg = s["cone"]
	range_px = s["range"]
	fuel_color = s["fuel_color"]


func _ready() -> void:
	z_index = 5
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
	_flames.color_ramp = _flame_gradient()
	add_child(_flames)

	_pilot = Art.make_sprite("fx_pilot", "flicker")
	_pilot.scale *= 0.8
	add_child(_pilot)


func _flame_gradient() -> Gradient:
	# white-hot core -> fuel-tinted body -> deep red -> fade
	var g := Gradient.new()
	var tint := fuel_color
	g.set_color(0, Color(1.0, 0.98, 0.85, 1.0))
	g.set_color(1, Color(0.35, 0.08, 0.04, 0.0))
	g.add_point(0.12, Color(1.0, 0.85, 0.35, 1.0).lerp(tint, 0.25))
	g.add_point(0.35, Color(1.0, 0.55, 0.12, 0.95).lerp(tint, 0.35))
	g.add_point(0.65, Color(0.9, 0.25, 0.08, 0.75))
	return g


func _process(delta: float) -> void:
	trigger = enabled and Input.is_action_pressed("fire")
	if trigger and fuel >= 1.0:
		if not firing:
			Sfx.play("flame_start", -6.0)
		firing = true
		dry = false
		_since_fire = 0.0
		_acc += flow * delta
		var units := 0
		while _acc >= 1.0 and fuel >= 1.0:
			_acc -= 1.0
			fuel -= 1.0
			units += 1
		if units > 0:
			units_fired.emit(units)
	else:
		if trigger and fuel < 1.0 and not dry:
			dry = true
			Sfx.play("sputter", 0.0)
			ran_dry.emit()
		if not trigger:
			dry = false
		firing = false
		_acc = 0.0
		_since_fire += delta
		if _since_fire >= Balance.FUEL_REGEN_DELAY:
			fuel = minf(capacity, fuel + regen * delta)

	_flames.emitting = firing
	_smoke.emitting = firing
	Sfx.set_flame(firing)
	_pilot.visible = fuel >= 1.0 and enabled
	_fire_t += delta
	var target_a := 0.55 + 0.1 * sin(_fire_t * 30.0) if firing else 0.0
	_glow.modulate.a = move_toward(_glow.modulate.a, target_a, delta * 4.0)
	queue_redraw()


func stop() -> void:
	enabled = false
	firing = false
	_flames.emitting = false
	_smoke.emitting = false
	Sfx.set_flame(false)


func _draw() -> void:
	if not enabled:
		return
	# the cone's true boundaries (design doc §13: cone must be legible)
	var half := deg_to_rad(cone_deg * 0.5)
	var pts := PackedVector2Array([Vector2.ZERO])
	var steps := 18
	for i in steps + 1:
		var a := -half + (2.0 * half) * i / steps
		pts.append(Vector2.from_angle(a) * range_px)
	var fill := Color(1.0, 0.55, 0.15, 0.10 if firing else 0.035)
	draw_colored_polygon(pts, fill)
	var edge := Color(1.0, 0.75, 0.35, 0.45 if firing else 0.22)
	var a_end := Vector2.from_angle(-half) * range_px
	var b_end := Vector2.from_angle(half) * range_px
	draw_dashed_line(Vector2.ZERO, a_end, edge, 2.0, 8.0)
	draw_dashed_line(Vector2.ZERO, b_end, edge, 2.0, 8.0)
	draw_arc(Vector2.ZERO, range_px, -half, half, steps, edge, 2.0)
