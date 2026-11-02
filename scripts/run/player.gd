class_name Player
extends Node2D
## The Malevolent Meat Master. Stationary (design doc §4): he can only aim,
## fire and call for extraction. 10 core HP forever, plus optional armour that
## soaks hits first and regenerates.

signal died
signal damaged(absorbed_by_armor: bool)

var stats := {}
var hp: int = Balance.PLAYER_MAX_HP
var temp_hp := 0.0
var temp_max := 0.0
var temp_regen := 0.0
var alive := true
var aim_deg := 0.0

var body: AnimatedSprite2D
var arm_pivot: Node2D
var arm: AnimatedSprite2D
var thrower: Flamethrower

var _shoulder := Vector2.ZERO
var _armor_wait := 0.0
var _hurt_t := 0.0
var _bob_t := 0.0
var _mouse_aim := true


func setup(s: Dictionary) -> void:
	stats = s
	temp_max = s["armor_pool"]
	temp_hp = temp_max
	temp_regen = s["armor_regen"]


func _ready() -> void:
	body = Art.make_sprite("player_body", "idle")
	add_child(body)
	_shoulder = Art.point("player_body", "shoulder")
	arm_pivot = Node2D.new()
	arm_pivot.position = _shoulder
	add_child(arm_pivot)
	arm = Art.make_sprite("player_arm", "idle")
	arm_pivot.add_child(arm)
	thrower = Flamethrower.new()
	thrower.position = Art.point("player_arm", "muzzle")
	thrower.setup(stats)
	arm_pivot.add_child(thrower)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_aim = true
	elif event.is_action_pressed("aim_up") or event.is_action_pressed("aim_down"):
		_mouse_aim = false


func _process(delta: float) -> void:
	if not alive:
		return
	_update_aim(delta)
	# armour regeneration (after a short delay since the last hit)
	if temp_max > 0.0:
		if _armor_wait > 0.0:
			_armor_wait -= delta
		elif temp_hp < temp_max:
			temp_hp = minf(temp_max, temp_hp + temp_regen * delta)
	# breathing bob: one source pixel, so it stays crisp
	_bob_t += delta
	var px := Art.scale_of("player_body")
	var bob := px if fmod(_bob_t, 1.4) > 0.7 else 0.0
	body.position.y = bob
	arm_pivot.position = _shoulder + Vector2(0, bob)
	# arm animation follows the trigger
	var want := "fire" if thrower.firing else "idle"
	if arm.animation != want:
		arm.play(want)
	if _hurt_t > 0.0:
		_hurt_t -= delta
		if _hurt_t <= 0.0:
			body.play("idle")


func _update_aim(delta: float) -> void:
	if _mouse_aim:
		var to := get_global_mouse_position() - arm_pivot.global_position
		to.x = maxf(to.x, 12.0)
		aim_deg = rad_to_deg(to.angle())
	else:
		var dir := Input.get_axis("aim_up", "aim_down")
		aim_deg += dir * Balance.KEYBOARD_AIM_SPEED * delta
	aim_deg = clampf(aim_deg, Balance.AIM_MIN_DEG, Balance.AIM_MAX_DEG)
	arm_pivot.rotation = deg_to_rad(aim_deg)


func muzzle_position() -> Vector2:
	return thrower.global_position


func aim_radians() -> float:
	return thrower.global_rotation


func take_hit(amount: int) -> void:
	if not alive:
		return
	_armor_wait = Balance.ARMOR_REGEN_DELAY
	var soaked := false
	for i in amount:
		if temp_hp >= 1.0:         # only a full pip of temporary HP absorbs a hit
			temp_hp -= 1.0
			soaked = true
		else:
			hp -= 1
	damaged.emit(soaked)
	if not soaked:
		body.play("hurt")
		_hurt_t = 0.25
	var tw := create_tween()
	body.modulate = Color(2.0, 0.6, 0.6) if not soaked else Color(0.7, 1.4, 2.0)
	tw.tween_property(body, "modulate", Color.WHITE, 0.25)
	if hp <= 0:
		hp = 0
		_die()


func _die() -> void:
	alive = false
	thrower.stop()
	arm_pivot.visible = false
	body.play("dead")
	died.emit()
