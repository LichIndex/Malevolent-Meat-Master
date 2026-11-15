class_name Player
extends Node2D
## The Malevolent Meat Master. Stationary: aims, fires, swaps tanks, calls
## extraction. 10 core HP forever; armour soaks whole hits first. An
## overheated flamethrower burns armour, then core HP.

signal died
signal damaged(absorbed_by_armor: bool)
signal heat_damaged(absorbed_by_armor: bool)

const BOB_PX := 3.0                  # idle bob height, in screen pixels
var loadout := {}
var hp: int = Balance.PLAYER_MAX_HP
var hp_max: int = Balance.PLAYER_MAX_HP          # v0.9.43: what it started the run with
var temp_hp := 0.0
var temp_max := 0.0
var temp_regen := 0.0
var alive := true
var aim_deg := 0.0

var rig: GunRig
var thrower: Flamethrower

var death_save := Callable()         # v0.9.39: Oven Mitts: asked when the pig would die; true = it doesn't
var _armor_wait := 0.0
var _hurt_t := 0.0
var _bob_t := 0.0
var _mouse_aim := true
var rng := RandomNumberGenerator.new()   # v0.6.2: seeded by the run (Burning Man's rolls)
var _overheat_acc := 0.0


func setup(lo: Dictionary) -> void:
	loadout = lo
	hp = Balance.PLAYER_MAX_HP + int(lo.get("bonus_hp", 0))     # v0.9.21: the Emporium's hit points
	hp_max = hp
	temp_max = lo["armor_pool"]
	temp_hp = temp_max
	temp_regen = lo["armor_regen"]


func _ready() -> void:
	rig = GunRig.new()
	add_child(rig)
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		if not it.is_empty():
			parts[slot] = {"base": it["base"]}
	var fuels := []
	for t in loadout["tanks"]:
		fuels.append(t["fuel"])
	rig.build(parts, fuels)
	thrower = Flamethrower.new()
	thrower.position = rig.muzzle_local
	thrower.setup(loadout)
	rig.arm_pivot.add_child(thrower)
	thrower.swapped.connect(func(i): rig.set_active_tank(i))
	thrower.overheating.connect(_on_overheating)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_aim = true
	elif event.is_action_pressed("aim_up") or event.is_action_pressed("aim_down"):
		_mouse_aim = false


func _process(delta: float) -> void:
	if not alive:
		return
	_update_aim(delta)
	if temp_max > 0.0:
		if _armor_wait > 0.0:
			_armor_wait -= delta
		elif temp_hp < temp_max:
			temp_hp = minf(temp_max, temp_hp + temp_regen * delta)
	if not thrower.overheated():
		_overheat_acc = 0.0
	if RunController.sim:
		return
	_bob_t += delta
	rig.set_bob(BOB_PX if fmod(_bob_t, 1.4) > 0.7 else 0.0)
	rig.set_firing(thrower.firing)
	if _hurt_t > 0.0:
		_hurt_t -= delta
		if _hurt_t <= 0.0:
			rig.body.play("idle")


func _update_aim(delta: float) -> void:
	if _mouse_aim:
		var to := get_global_mouse_position() - rig.arm_pivot.global_position
		to.x = maxf(to.x, 12.0)
		aim_deg = rad_to_deg(to.angle())
	else:
		aim_deg += Input.get_axis("aim_up", "aim_down") * Balance.KEYBOARD_AIM_SPEED * delta
	aim_deg = clampf(aim_deg, Balance.AIM_MIN_DEG, Balance.AIM_MAX_DEG)
	rig.set_aim(deg_to_rad(aim_deg))


## v0.9.63: where the flame leaves the gun, in FIELD units (the fight's own coordinates; the pig and
## his gun are drawn at their own size on a field drawn Balance.FIELD times bigger).
func muzzle_position() -> Vector2:
	return _field(thrower.global_position)


func _field(global_at: Vector2) -> Vector2:
	var p := get_parent() as Node2D
	return p.to_local(global_at) if p != null else global_at


func aim_radians() -> float:
	return thrower.global_rotation


func shoulder_global() -> Vector2:
	return _field(rig.arm_pivot.global_position)


func _on_overheating(delta: float) -> void:
	if not alive:
		return
	_overheat_acc += delta
	var fever := thrower.mech("fever") > 0.0          # Fever Grip: overheating skips armor
	var interval := Balance.OVERHEAT_ARMOR_INTERVAL if temp_hp >= 1.0 and not fever else Balance.OVERHEAT_CORE_INTERVAL
	if thrower.mech("afterburner") > 0.0:
		interval *= 0.5                                  # Afterburner: overheat damage x2
	if _overheat_acc >= interval:
		_overheat_acc = 0.0
		var soaked := false
		if fever:
			hp -= 1
			_armor_wait = Balance.ARMOR_REGEN_DELAY
			if hp <= 0:
				hp = 0
				call_deferred("_die")
		else:
			soaked = _absorb(1)
		heat_damaged.emit(soaked)
		_flash(soaked)


## Blood Line: firing on an empty tank costs armor, then HP.
func blood(points: int) -> void:
	if not alive or points <= 0:
		return
	var soaked := _absorb(points)
	heat_damaged.emit(soaked)
	_flash(soaked)


func take_hit(amount: int) -> void:
	if not alive:
		return
	var bm := int(thrower.mech("burning_man"))
	if bm > 0 and thrower.crowd >= bm and rng.randf() < 0.3:
		return                                           # Burning Man: 30% less damage in a crowd
	var soaked := _absorb(amount)
	damaged.emit(soaked)
	_flash(soaked)


func _absorb(amount: int) -> bool:
	_armor_wait = Balance.ARMOR_REGEN_DELAY
	var soaked := false
	for i in amount:
		if temp_hp >= 1.0:
			temp_hp -= 1.0
			soaked = true
		else:
			hp -= 1
	if hp <= 0:
		hp = 0
		if death_save.is_valid() and death_save.call():
			return soaked
		call_deferred("_die")
	return soaked


func _flash(soaked: bool) -> void:
	if RunController.sim:
		return
	if not soaked:
		rig.body.play("hurt")
		_hurt_t = 0.25
	rig.body.modulate = Color(2.0, 0.6, 0.6) if not soaked else Color(0.7, 1.4, 2.0)
	var tw := create_tween()
	tw.tween_property(rig.body, "modulate", Color.WHITE, 0.25)


func _die() -> void:
	if not alive:
		return
	alive = false
	thrower.stop()
	rig.arm_pivot.visible = false
	rig.body.play("dead")
	died.emit()
