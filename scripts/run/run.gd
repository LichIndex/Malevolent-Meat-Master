class_name RunController
extends Node2D
## One trip to a destination. Mutants grow health/armor/shields at the
## destination's rates. Kills drop raw meat, materials, ingredients and
## salvage; the truck's smoker cooks last run's sauced meat while you survive.

enum State { RUNNING, EXTRACTING, EXTRACTED, DEAD }

## Balance lab switches (dev/balance_lab.tscn). With `sim` on, everything that is
## only for eyes and ears is skipped (particles, numbers, banners, sounds,
## decals, shake, the result screen) and the run is seeded, so a headless
## bot can play many runs quickly and repeatably. Combat rules are unchanged.
static var sim := false
static var sim_seed := 0

@onready var background: Sprite2D = $Background
@onready var decals: Node2D = $Decals
@onready var world: Node2D = $World
@onready var fx: Node2D = $FX
@onready var numbers: DamageNumbers = $Numbers
@onready var camera: Camera2D = $Camera2D
@onready var hud: RunHUD = $HUD

var state := State.RUNNING
var lo := {}
var dest_id := "outskirts"
var dest := {}
var dial := 0
var growth := {}
var player: Player
var effects: RunEffects
var enemies: Array[Enemy] = []
var rng := RandomNumberGenerator.new()

var elapsed := 0.0
var clock := 0.0
var threat := 0.0
var threat_level := 0
var extract_timer := 0.0
var kills := 0
var raw := {}                        # "cut@value" -> [qty, value]
var mats := {"scrap": 0.0, "bits": 0.0, "chem": 0.0}
var ings := {}
var salvage: Array = []
var blueprint := ""
var bp_info := {}
var smoker_total := 0

var _spawn_timer := 1.2
var _tick_acc := 0.0
var _shake := 0.0
var _wagon: AnimatedSprite2D
var _finished := false
var _add_mat: CanvasItemMaterial


func _ready() -> void:
	if sim:
		rng.seed = sim_seed
		seed(sim_seed)               # enemy speed jitter uses the global generator
	else:
		rng.randomize()
	lo = GameState.compute_loadout()
	dest_id = GameState.destination
	dest = WorldDB.DESTINATIONS[dest_id]
	dial = GameState.dial(dest_id)
	for p in Enemy.POOLS:
		growth[p] = GameState.growth(dest_id, p)
	bp_info = GameState.blueprint_for_dest(dest_id)
	smoker_total = GameState.smoker_count()
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	background.texture = Art.texture("bg_wasteland")
	background.centered = false
	background.scale = Vector2.ONE * Art.scale_of("bg_wasteland")
	background.modulate = Color(dest["tint"])

	effects = RunEffects.new()
	effects.run = self
	add_child(effects)
	move_child(effects, fx.get_index())

	player = Player.new()
	player.position = Balance.PLAYER_POS
	player.setup(lo)
	world.add_child(player)
	player.thrower.units_fired.connect(_on_units_fired)
	player.thrower.ran_dry.connect(func(): _banner("OUT OF FUEL!", UITheme.BAD, 0.8))
	player.thrower.swapped.connect(func(i): _banner(String(lo["tanks"][i]["name"]).to_upper(), lo["tanks"][i]["color"], 0.6))
	player.died.connect(_on_player_died)
	player.damaged.connect(_on_player_damaged)
	player.heat_damaged.connect(_on_heat_damaged)

	if sim:
		hud.visible = false
		hud.process_mode = Node.PROCESS_MODE_DISABLED
		numbers.process_mode = Node.PROCESS_MODE_DISABLED
		return
	hud.setup(self)
	_banner(String(dest["name"]).to_upper(), UITheme.ACCENT, 1.6)


func _process(delta: float) -> void:
	if not sim:
		_update_shake(delta)
	match state:
		State.RUNNING, State.EXTRACTING:
			_combat(delta)
		State.DEAD:
			for e in enemies:
				e.advance(delta * 0.5, clock, false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("extract") and state == State.RUNNING:
		start_extraction()


func cook_frac() -> float:
	return clampf(elapsed / Balance.COOK_TIME, 0.0, 1.0)


func _banner(text: String, color: Color, duration: float) -> void:
	if not sim:
		hud.banner(text, color, duration)


func _sfx(id: String, volume_db := 0.0, pitch_jitter := 0.08, min_gap := 0.03) -> void:
	if not sim:
		Sfx.play(id, volume_db, pitch_jitter, min_gap)


func _num(pos: Vector2, text: String, color: Color, size := 20, life := 0.8, rise := 40.0) -> void:
	if not sim:
		numbers.add(pos, text, color, size, life, rise)


func raw_count() -> int:
	var n := 0
	for k in raw:
		n += int(raw[k][0])
	return n


# ======================================================================= combat loop
func _combat(delta: float) -> void:
	elapsed += delta
	clock += delta
	threat = elapsed / Balance.THREAT_INTERVAL
	if int(threat) > threat_level:
		threat_level = int(threat)
		_banner("THREAT LEVEL %d" % threat_level, UITheme.HOT, 1.4)
		_sfx("threat_up", -2.0, 0.0)
		if not bp_info.is_empty() and blueprint == "" and threat_level >= int(bp_info["threat"]):
			blueprint = bp_info["fuel"]
			_banner("STILL BLUEPRINT: " + String(FuelDB.FUELS[blueprint]["name"]).to_upper(), UITheme.GOOD, 2.5)
			_sfx("crate", 0.0, 0.0)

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

	var hell: bool = lo.get("hellmouth", false)
	var arrived: Array[Enemy] = []
	for e in enemies:
		if e.advance(delta, clock, hell):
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
		count = rng.randi_range(2, mini(6, 2 + floori(threat_level / 3.0)))
	var speed_mult := minf(Balance.SPEED_GROWTH_CAP, 1.0 + Balance.SPEED_GROWTH_PER_THREAT * threat)
	var elite_chance := Balance.ELITE_CHANCE_BASE + Balance.ELITE_CHANCE_PER_THREAT * threat + Balance.ELITE_CHANCE_PER_HEAT * dial
	var base_y := rng.randf_range(Balance.ARENA_TOP, Balance.ARENA_BOTTOM)
	for i in count:
		var e := Enemy.new()
		var type_id := EnemyDB.pick(threat, rng, dest["roster"])
		e.setup(type_id, growth, threat, speed_mult, rng.randf() < elite_chance, EnemyDB.pick_art(type_id, rng))
		var y := clampf(base_y + rng.randf_range(-50, 50), Balance.ARENA_TOP, Balance.ARENA_BOTTOM)
		e.position = Vector2(Balance.SPAWN_X + rng.randf_range(0, 40) + i * 28.0, y)
		e.target = Balance.ENEMY_TARGET + Vector2(e.radius * 0.6 + rng.randf_range(0, 20), rng.randf_range(-36, 36))
		world.add_child(e)
		enemies.append(e)


## One propellant unit = one stack of the ACTIVE tank's fuel on every mutant in the cone.
func _on_units_fired(units: int, tank: int) -> void:
	var prof: Dictionary = lo["tanks"][tank]
	var origin := player.muzzle_position()
	var aim := player.aim_radians()
	var half := deg_to_rad(float(lo["cone"]) * 0.5)
	var reach: float = lo["range"]
	var near_reach := float(lo.get("near_range", 0.0))
	var near_dmg := float(prof["dmg"]) * (1.0 + float(lo.get("near_pct", 0.0)))
	var hits := []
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
		var dmg: float = near_dmg if dist <= near_reach + e.radius else float(prof["dmg"])
		e.add_stacks(tank, dmg, units, e.local_clock(clock) + float(prof["burn"]))
		e.last_hit = clock
		hits.append(e)
	var links := int(prof["behaviors"].get("chain", 0))
	if links > 0 and not hits.is_empty():
		effects.chain(hits, tank, units, links)


## Global tick: every live stack of every fuel deals its damage once.
func _dot_tick(t: float) -> void:
	var dying: Array[Enemy] = []
	var tanks: Array = lo["tanks"]
	for e in enemies:
		if e.dead:
			continue
		var lc := e.local_clock(t)
		var slow := 0.0
		var shatter := 0.0
		for key in e.burns:
			var b: BurnStacks = e.burns[key]
			b.prune(lc)
			if b.stack_count <= 0:
				continue
			var prof: Dictionary = tanks[key]
			var beh: Dictionary = prof["behaviors"]
			var raw_dmg := b.damage_sum
			if raw_dmg > 0.0001:
				var mults := {"health": prof["mult_health"], "shield": prof["mult_shield"], "armor": prof["mult_armor"]}
				if e.apply_burn(raw_dmg, mults) and beh.has("stun_on_shield_break"):
					e.stun = float(beh["stun_on_shield_break"])
			if beh.has("chill"):
				slow = maxf(slow, float(beh["chill"]))
			if beh.has("shatter"):
				shatter = maxf(shatter, float(beh["shatter"]))
		e.slow = slow
		if shatter > 0.0 and e.health_frac() < shatter and e.pools["health"] > 0.0:
			e.pools["health"] = 0.0
			_num(e.position + e.hit_offset, "SHATTER", Color("9fe8ff"), 20, 0.7)
		e.num_timer += Balance.TICK_INTERVAL
		if e.num_timer >= 0.5:
			e.num_timer = 0.0
			if e.num_acc >= 0.5 and Settings.damage_numbers:
				var col: Color = Enemy.POOL_COLORS[e.num_pool].lightened(0.2)
				_num(e.position + e.hit_offset + Vector2(0, -10), str(int(round(e.num_acc))), col, 20, 0.7)
			e.num_acc = 0.0
		if e.is_dead():
			dying.append(e)
	for e in dying:
		_kill(e)
	effects.tick()


func _kill(e: Enemy) -> void:
	kills += 1
	enemies.erase(e)
	var center := e.position + e.hit_offset
	var counts := {}
	for key in e.burns:
		if e.burns[key].stack_count > 0:
			counts[key] = e.burns[key].stack_count
	_death_behaviors(e, counts, center)
	if not sim:
		_death_fx(e.position, center, e.height)
	e.die()
	_sfx("enemy_die", -8.0, 0.2, 0.05)
	_drop_loot(e, center)


func _death_behaviors(e: Enemy, counts: Dictionary, center: Vector2) -> void:
	var tanks: Array = lo["tanks"]
	var spread_done := false
	for key in counts:
		var prof: Dictionary = tanks[key]
		var beh: Dictionary = prof["behaviors"]
		# mechanics come from content (EffectMechanics); see CONTENT_GUIDE.md
		if int(beh.get("spread_targets", 0)) > 0 and not spread_done:
			effects.spread(e, counts, float(beh.get("spread_share", 0.5)), int(beh["spread_targets"]), 160.0)
			spread_done = true
		if int(beh.get("cloud_stacks", 0)) > 0:
			effects.add_area(e.position, float(beh.get("cloud_radius", 70.0)), key, int(beh["cloud_stacks"]),
				float(beh.get("cloud_seconds", 3.0)), prof["color"])
		if int(beh.get("explode_stacks", 0)) > 0:
			effects.explode(center, float(beh.get("explode_radius", 80.0)), key, int(beh["explode_stacks"]), prof["color"])


func _drop_loot(e: Enemy, center: Vector2) -> void:
	var drops_mult := 1.0 + Balance.HEAT_DIAL_DROPS * dial
	# meat
	if e.elite or rng.randf() < Balance.MEAT_DROP_CHANCE:
		var cut: String = e.cut
		var value: float = float(WorldDB.CUTS[cut]["base"]) * (1.0 + Balance.MEAT_VALUE_PER_THREAT * threat_level) \
			* (1.0 + Balance.HEAT_DIAL_MEAT * dial)
		value = snappedf(value, 0.01)
		var key := "%s@%.2f" % [cut, value]
		if not raw.has(key):
			raw[key] = [0, value]
		raw[key][0] = int(raw[key][0]) + (2 if e.elite else 1)
		_fly_pickup("pickup_meat", int(WorldDB.CUTS[cut]["frame"]), center)
	# materials, by the pools the mutant carried
	for m in EnemyDB.material_of(e.type_id):
		var chance := Balance.MAT_DROP_CHANCE * float(dest["mats"].get(m, 1.0)) * (1.0 + Balance.HEAT_DIAL_MATS * dial)
		if e.elite or rng.randf() < chance:
			var amount := (1.0 + floorf(threat_level / 6.0)) * (3.0 if e.elite else 1.0)
			mats[m] += amount
			_num(center + Vector2(rng.randf_range(-20, 20), 10), "+%d %s" % [int(amount), m.to_upper()],
				Color(WorldDB.MATERIALS[m]["color"]), 20, 0.9, 25.0)
	# ingredients
	if rng.randf() < Balance.INGREDIENT_DROP_CHANCE * (2.0 if e.elite else 1.0):
		var ing := _pick_weighted(dest["ingredients"])
		ings[ing] = int(ings.get(ing, 0)) + 1
		_num(center + Vector2(0, 26), "+1 " + String(WorldDB.INGREDIENTS[ing]["name"]).to_upper(),
			Color(WorldDB.INGREDIENTS[ing]["color"]), 20, 1.0, 25.0)
	# salvage + set pieces
	var it := {}
	if e.elite:
		if rng.randf() < minf(0.95, Balance.ELITE_SET_CHANCE * drops_mult):
			it = GameState.random_set_piece(dest_id, threat)
		else:
			it = GameState.random_salvage(threat + 2.0)
	elif rng.randf() < minf(Balance.SALVAGE_CHANCE_MAX, Balance.SALVAGE_DROP_CHANCE + Balance.SALVAGE_CHANCE_PER_THREAT * threat) * drops_mult:
		if rng.randf() < Balance.SET_CRATE_CHANCE * drops_mult:
			it = GameState.random_set_piece(dest_id, threat)
		else:
			it = GameState.random_salvage(threat)
	if not it.is_empty():
		salvage.append(it)
		_fly_pickup("pickup_crate", 0, center)
		var is_set := GameState.item_set(it) != ""
		_banner(("SET PIECE: " if is_set else "SALVAGE: ") + GameState.item_name(it).to_upper(),
			SetDB.set_color(GameState.item_set(it)) if is_set else ItemDB.quality_color(it["quality"]), 1.6)
		_sfx("crate", -4.0, 0.0)


func _pick_weighted(w: Dictionary) -> String:
	var total := 0.0
	for k in w:
		total += float(w[k])
	var r := rng.randf() * total
	for k in w:
		r -= float(w[k])
		if r <= 0.0:
			return k
	return w.keys()[0]


func _on_contact(e: Enemy) -> void:
	enemies.erase(e)
	if sim:
		e.vanish()
		player.take_hit(Balance.CONTACT_DAMAGE)
		return
	var splat := Art.make_static("fx_splat")
	splat.position = e.position + Vector2(-10, -e.height * 0.4)
	fx.add_child(splat)
	var tw := splat.create_tween()
	tw.tween_property(splat, "modulate:a", 0.0, 0.5)
	tw.tween_callback(splat.queue_free)
	e.vanish()
	player.take_hit(Balance.CONTACT_DAMAGE)


func _on_player_damaged(soaked: bool) -> void:
	if sim:
		return
	_shake = 14.0 if not soaked else 7.0
	_sfx("armor_hit" if soaked else "hurt", -2.0, 0.1, 0.0)
	hud.flash_damage(soaked)


func _on_heat_damaged(soaked: bool) -> void:
	if sim:
		return
	_shake = 8.0
	_sfx("armor_hit" if soaked else "hurt", -4.0, 0.1, 0.0)
	hud.flash_damage(soaked)
	_banner("OVERHEATING!", UITheme.BAD, 0.6)


# ======================================================================= extraction / end
func start_extraction() -> void:
	if state != State.RUNNING:
		return
	state = State.EXTRACTING
	extract_timer = Balance.EXTRACTION_TIME
	_sfx("extract_start", 0.0, 0.0)
	_banner("FOOD TRUCK CALLED - SURVIVE!", UITheme.ACCENT, 2.0)


func _spawn_wagon() -> void:
	if sim:
		_wagon = AnimatedSprite2D.new()   # marker only; never drawn
		fx.add_child(_wagon)
		return
	_wagon = Art.make_sprite("food_truck", "drive")
	_wagon.position = Vector2(-320, Balance.PLAYER_POS.y + 70)
	_wagon.z_index = 3
	fx.add_child(_wagon)
	var tw := create_tween()
	tw.tween_property(_wagon, "position:x", Balance.PLAYER_POS.x - 10.0, 2.8).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_sfx("extract_success", -4.0, 0.0)


func _extraction_complete() -> void:
	state = State.EXTRACTED
	player.thrower.stop()
	if sim:
		_finish(true)
		return
	_banner("EXTRACTED!", UITheme.GOOD, 2.0)
	var tw := create_tween()
	tw.tween_property(player, "modulate:a", 0.0, 0.35)
	if _wagon:
		tw.tween_interval(0.2)
		tw.tween_property(_wagon, "position:x", -400.0, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): _finish(true))


func _on_player_died() -> void:
	if state == State.EXTRACTED or state == State.DEAD:
		return
	state = State.DEAD
	if sim:
		_finish(false)
		return
	_shake = 22.0
	_sfx("death", 0.0, 0.0)
	_banner("ROASTED", UITheme.BAD, 2.5)
	get_tree().create_timer(1.8).timeout.connect(func(): _finish(false))


func abandon() -> void:
	if _finished:
		return
	player.thrower.stop()
	state = State.DEAD
	_finish(false)


func _finish(extracted: bool) -> void:
	if _finished:
		return
	_finished = true
	if not sim:
		Sfx.set_flame(false)
	var result := {
		"extracted": extracted, "time": elapsed, "threat": threat_level, "kills": kills, "dest": dest_id,
		"raw": raw.duplicate(true), "raw_count": raw_count(), "mats": mats.duplicate(), "ingredients": ings.duplicate(),
		"salvage": salvage.duplicate(), "salvage_names": salvage.map(func(it): return GameState.item_name(it)),
		"blueprint": blueprint, "cook_frac": cook_frac(), "smoker_total": smoker_total,
	}
	GameState.bank_run(result)
	if not sim:
		hud.show_result(GameState.last_run)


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


func _fly_pickup(art_id: String, frame: int, from: Vector2) -> void:
	if sim:
		return
	var s := Art.make_static(art_id, frame)
	s.position = from
	s.z_index = 25
	fx.add_child(s)
	var dest_pos := hud.loot_anchor()
	var up := from + Vector2(rng.randf_range(-30, 30), -50)
	var tw := s.create_tween()
	tw.tween_property(s, "position", up, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "position", dest_pos, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(s, "scale", s.scale * 0.6, 0.55)
	tw.tween_callback(_pickup_arrived.bind(s))


func _pickup_arrived(s: Node) -> void:
	s.queue_free()
	hud.pulse_loot()
	_sfx("meat_sold", -14.0, 0.1, 0.06)


func _update_shake(delta: float) -> void:
	if not Settings.screen_shake:
		_shake = 0.0
	if _shake > 0.0:
		_shake = move_toward(_shake, 0.0, delta * 40.0)
		camera.offset = Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * _shake
	else:
		camera.offset = Vector2.ZERO
