class_name RunController
extends Node2D
## One trip into the wasteland: the endless wall (design doc §3, §12).
## Owns spawning, the global DoT tick, meat/salvage, extraction and the result.

enum State { RUNNING, EXTRACTING, EXTRACTED, DEAD }

@onready var background: Sprite2D = $Background
@onready var decals: Node2D = $Decals
@onready var world: Node2D = $World
@onready var fx: Node2D = $FX
@onready var numbers: DamageNumbers = $Numbers
@onready var camera: Camera2D = $Camera2D
@onready var hud: RunHUD = $HUD

var state := State.RUNNING
var stats := {}
var player: Player
var enemies: Array[Enemy] = []
var rng := RandomNumberGenerator.new()

var elapsed := 0.0              # seconds survived
var clock := 0.0                # DoT clock (stack expiry times live on this)
var threat := 0.0               # fractional threat
var threat_level := 0
var extract_timer := 0.0
var proceeds := 0               # unsecured $
var meat_count := 0
var kills := 0
var salvage: Array = []

var _spawn_timer := 1.2
var _tick_acc := 0.0
var _shake := 0.0
var _wagon: AnimatedSprite2D
var _finished := false
var _add_mat: CanvasItemMaterial


func _ready() -> void:
	rng.randomize()
	stats = GameState.compute_stats()
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	background.texture = Art.texture("bg_wasteland")
	background.centered = false
	background.scale = Vector2.ONE * Art.scale_of("bg_wasteland")

	player = Player.new()
	player.position = Balance.PLAYER_POS
	player.setup(stats)
	world.add_child(player)
	player.thrower.units_fired.connect(_on_units_fired)
	player.thrower.ran_dry.connect(func(): hud.banner("OUT OF FUEL!", UITheme.BAD, 0.8))
	player.died.connect(_on_player_died)
	player.damaged.connect(_on_player_damaged)

	hud.setup(self)
	hud.banner("ROAST THEM ALL", UITheme.ACCENT, 1.6)


func _process(delta: float) -> void:
	_update_shake(delta)
	match state:
		State.RUNNING, State.EXTRACTING:
			_combat(delta)
		State.DEAD:
			# the horde keeps shambling over the corpse; no more damage to deal
			for e in enemies:
				e.advance(delta * 0.5)
		State.EXTRACTED:
			pass


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("extract") and state == State.RUNNING:
		start_extraction()


# ======================================================================= combat loop
func _combat(delta: float) -> void:
	elapsed += delta
	clock += delta
	threat = elapsed / Balance.THREAT_INTERVAL
	if int(threat) > threat_level:
		threat_level = int(threat)
		hud.banner("THREAT LEVEL %d" % threat_level, UITheme.HOT, 1.4)
		Sfx.play("threat_up", -2.0, 0.0)

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_wave()
		var interval := maxf(Balance.SPAWN_INTERVAL_MIN,
			Balance.SPAWN_INTERVAL_START * pow(Balance.SPAWN_INTERVAL_DECAY, threat))
		_spawn_timer = interval * rng.randf_range(0.7, 1.3)

	_tick_acc += delta
	while _tick_acc >= Balance.TICK_INTERVAL:
		_tick_acc -= Balance.TICK_INTERVAL
		_dot_tick(clock - _tick_acc)

	var arrived: Array[Enemy] = []
	for e in enemies:
		if e.advance(delta):
			arrived.append(e)
	for e in arrived:
		_on_contact(e)

	if state == State.EXTRACTING:
		extract_timer -= delta
		if extract_timer <= 3.2 and _wagon == null:
			_spawn_wagon()
		if extract_timer <= 0.0:
			_extraction_complete()


func _spawn_wave() -> void:
	if enemies.size() >= Balance.MAX_ENEMIES:
		return
	var count := 1
	if rng.randf() < minf(Balance.PACK_CHANCE_MAX, Balance.PACK_CHANCE_PER_THREAT * threat):
		count = rng.randi_range(2, mini(6, 2 + threat_level / 3))
	var durability := pow(Balance.DURABILITY_GROWTH, threat)
	var speed_mult := minf(Balance.SPEED_GROWTH_CAP, 1.0 + Balance.SPEED_GROWTH_PER_THREAT * threat)
	var base_y := rng.randf_range(Balance.ARENA_TOP, Balance.ARENA_BOTTOM)
	for i in count:
		var e := Enemy.new()
		e.setup(EnemyDB.pick(threat, rng), durability, speed_mult)
		var y := clampf(base_y + rng.randf_range(-50, 50), Balance.ARENA_TOP, Balance.ARENA_BOTTOM)
		e.position = Vector2(Balance.SPAWN_X + rng.randf_range(0, 40) + i * 28.0, y)
		e.target = Balance.ENEMY_TARGET + Vector2(e.radius * 0.6 + rng.randf_range(0, 20), rng.randf_range(-36, 36))
		world.add_child(e)
		enemies.append(e)


## One propellant unit = one stack on EVERY enemy inside the cone (§4, §5.1).
func _on_units_fired(units: int) -> void:
	var origin := player.muzzle_position()
	var aim := player.aim_radians()
	var half := deg_to_rad(float(stats["cone"]) * 0.5)
	var reach: float = stats["range"]
	var expiry: float = clock + float(stats["burn_duration"])
	var dmg: float = stats["stack_damage"]
	for e in enemies:
		if e.dead:
			continue
		var to := (e.position + e.hit_offset) - origin
		var dist := to.length()
		if dist > reach + e.radius:
			continue
		var off := absf(wrapf(to.angle() - aim, -PI, PI))
		if dist > e.radius and off > half + atan2(e.radius, dist):
			continue
		e.add_stacks(dmg, units, expiry)


## Global tick: every live stack deals its damage once (§5.2).
func _dot_tick(t: float) -> void:
	var mults := {"health": stats["mult_health"], "shield": stats["mult_shield"], "armor": stats["mult_armor"]}
	var dying: Array[Enemy] = []
	for e in enemies:
		if e.dead:
			continue
		e.burn.prune(t)
		var raw := e.burn.damage_sum
		if raw > 0.0001:
			e.apply_burn(raw, mults)
		e.num_timer += Balance.TICK_INTERVAL
		if e.num_timer >= 0.5:
			e.num_timer = 0.0
			if e.num_acc >= 0.5:
				var col: Color = Enemy.POOL_COLORS[e.num_pool].lightened(0.2)
				numbers.add(e.position + e.hit_offset + Vector2(0, -10), str(int(round(e.num_acc))), col, 20, 0.7)
			e.num_acc = 0.0
		if e.is_dead():
			dying.append(e)
	for e in dying:
		_kill(e)


func _kill(e: Enemy) -> void:
	kills += 1
	enemies.erase(e)
	var pos := e.position
	var center := e.position + e.hit_offset
	_death_fx(pos, center, e.height)
	e.die()
	Sfx.play("enemy_die", -8.0, 0.2, 0.05)
	if rng.randf() < Balance.MEAT_DROP_CHANCE:
		var value := int(maxf(1.0, round(Balance.MEAT_BASE_VALUE * e.meat_mult
			* (1.0 + Balance.MEAT_VALUE_PER_THREAT * threat) * float(stats["meat_mult"]))))
		proceeds += value
		meat_count += 1
		_fly_pickup("pickup_meat", rng.randi_range(0, Art.frame_count("pickup_meat") - 1), center, value)
	var crate_chance := Balance.SALVAGE_DROP_CHANCE + Balance.SALVAGE_CHANCE_PER_THREAT * threat
	if rng.randf() < crate_chance:
		var it := GameState.random_salvage(threat)
		salvage.append(it)
		_fly_pickup("pickup_crate", 0, center, 0)
		hud.banner("SALVAGE: " + GameState.item_name(it).to_upper(), ItemDB.quality_color(it["quality"]), 1.6)
		Sfx.play("crate", -4.0, 0.0)


func _on_contact(e: Enemy) -> void:
	enemies.erase(e)
	var splat := Art.make_static("fx_splat")
	splat.position = e.position + Vector2(-10, -e.height * 0.4)
	fx.add_child(splat)
	var tw := splat.create_tween()
	tw.tween_property(splat, "modulate:a", 0.0, 0.5)
	tw.tween_callback(splat.queue_free)
	e.vanish()
	player.take_hit(Balance.CONTACT_DAMAGE)


func _on_player_damaged(soaked: bool) -> void:
	_shake = 14.0 if not soaked else 7.0
	Sfx.play("armor_hit" if soaked else "hurt", -2.0, 0.1, 0.0)
	hud.flash_damage(soaked)


# ======================================================================= extraction / end
func start_extraction() -> void:
	if state != State.RUNNING:
		return
	state = State.EXTRACTING
	extract_timer = Balance.EXTRACTION_TIME
	Sfx.play("extract_start", 0.0, 0.0)
	hud.banner("MEAT WAGON CALLED - SURVIVE!", UITheme.ACCENT, 2.0)


func _spawn_wagon() -> void:
	_wagon = Art.make_sprite("meat_wagon", "drive")
	_wagon.position = Vector2(-320, Balance.PLAYER_POS.y + 70)
	_wagon.z_index = 3
	fx.add_child(_wagon)
	var tw := create_tween()
	tw.tween_property(_wagon, "position:x", Balance.PLAYER_POS.x - 10.0, 2.8).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	Sfx.play("extract_success", -4.0, 0.0)


func _extraction_complete() -> void:
	state = State.EXTRACTED
	player.thrower.stop()
	hud.banner("EXTRACTED!", UITheme.GOOD, 2.0)
	# the pig hops in, the wagon peels out
	var tw := create_tween()
	tw.tween_property(player, "modulate:a", 0.0, 0.35)
	if _wagon:
		tw.tween_interval(0.2)
		tw.tween_property(_wagon, "position:x", -400.0, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): _finish(true))
	for e in enemies:
		e.set_process(false)


func _on_player_died() -> void:
	if state == State.EXTRACTED or state == State.DEAD:
		return
	state = State.DEAD
	_shake = 22.0
	Sfx.play("death", 0.0, 0.0)
	hud.banner("ROASTED", UITheme.BAD, 2.5)
	get_tree().create_timer(1.8).timeout.connect(func(): _finish(false))


func abandon() -> void:
	# quitting from the pause menu forfeits like a death
	if _finished:
		return
	player.thrower.stop()
	state = State.DEAD
	_finish(false)


func _finish(extracted: bool) -> void:
	if _finished:
		return
	_finished = true
	Sfx.set_flame(false)
	var result := {
		"extracted": extracted, "proceeds": proceeds, "time": elapsed, "threat": threat_level,
		"kills": kills, "meat": meat_count, "salvage": salvage.duplicate(),
		"salvage_names": salvage.map(func(it): return GameState.item_name(it)),
	}
	GameState.bank_run(result)
	hud.show_result(result)


func return_to_hub() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/hub.tscn")


# ======================================================================= fx
func _death_fx(feet: Vector2, center: Vector2, h: float) -> void:
	var burst := CPUParticles2D.new()
	burst.texture = Art.texture("fx_ash")
	burst.amount = 18
	burst.lifetime = 0.9
	burst.one_shot = true
	burst.explosiveness = 0.9
	burst.direction = Vector2.UP
	burst.spread = 70.0
	burst.initial_velocity_min = 60.0
	burst.initial_velocity_max = 150.0
	burst.gravity = Vector2(0, 160)
	burst.scale_amount_min = 2.0
	burst.scale_amount_max = 4.0
	burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	burst.emission_rect_extents = Vector2(h * 0.2, h * 0.3)
	burst.position = center
	fx.add_child(burst)
	burst.emitting = true

	var embers := CPUParticles2D.new()
	embers.texture = Art.texture("fx_ember")
	embers.material = _add_mat
	embers.amount = 14
	embers.lifetime = 0.8
	embers.one_shot = true
	embers.explosiveness = 0.8
	embers.direction = Vector2.UP
	embers.spread = 50.0
	embers.initial_velocity_min = 80.0
	embers.initial_velocity_max = 200.0
	embers.gravity = Vector2(0, -40)
	embers.scale_amount_min = 2.0
	embers.scale_amount_max = 3.0
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.9, 0.5, 1.0))
	g.set_color(1, Color(1.0, 0.25, 0.05, 0.0))
	embers.color_ramp = g
	embers.position = center
	fx.add_child(embers)
	embers.emitting = true
	get_tree().create_timer(1.5).timeout.connect(burst.queue_free)
	get_tree().create_timer(1.5).timeout.connect(embers.queue_free)

	var scorch := Art.make_static("fx_scorch")
	scorch.position = feet
	scorch.scale *= clampf(h / 90.0, 0.7, 2.0)
	decals.add_child(scorch)
	if decals.get_child_count() > 50:
		decals.get_child(0).queue_free()
	var tw := scorch.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(scorch, "modulate:a", 0.0, 3.0)
	tw.tween_callback(scorch.queue_free)


func _fly_pickup(art_id: String, frame: int, from: Vector2, value: int) -> void:
	var s := Art.make_static(art_id, frame)
	s.position = from
	s.z_index = 25
	fx.add_child(s)
	var dest := hud.cash_anchor()
	var up := from + Vector2(rng.randf_range(-30, 30), -50)
	var tw := s.create_tween()
	tw.tween_property(s, "position", up, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "position", dest, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(s, "scale", s.scale * 0.6, 0.55)
	tw.tween_callback(_pickup_arrived.bind(s, value))
	if value > 0:
		numbers.add(from + Vector2(0, -20), "+" + UITheme.money(value), UITheme.CASH, 20, 1.0, 30.0)


func _pickup_arrived(s: Node, value: int) -> void:
	s.queue_free()
	hud.pulse_cash()
	if value > 0:
		Sfx.play("meat_sold", -10.0, 0.1, 0.06)


func _update_shake(delta: float) -> void:
	if _shake > 0.0:
		_shake = move_toward(_shake, 0.0, delta * 40.0)
		camera.offset = Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * _shake
	else:
		camera.offset = Vector2.ZERO
