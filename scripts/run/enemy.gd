class_name Enemy
extends Node2D
## A wasteland mutant. Walks toward the pig, soaks burn stacks, pops into ash
## (and sometimes meat). Movement is driven by the Run so it can be frozen.

const POOLS := ["shield", "armor", "health"]
const POOL_COLORS := {"shield": Color("4fe0ff"), "armor": Color("b5bcc4"), "health": Color("e8433a")}

var type_id := ""
var data := {}
var art_id := ""
var max_pools := {"shield": 0.0, "armor": 0.0, "health": 0.0}
var pools := {"shield": 0.0, "armor": 0.0, "health": 0.0}
var speed := 40.0
var radius := 30.0
var meat_mult := 1.0
var height := 90.0
var hit_offset := Vector2(0, -45)
var target := Vector2.ZERO
var dead := false
var burn := BurnStacks.new()

# damage-number batching
var num_acc := 0.0
var num_timer := 0.0
var num_pool := "health"

var _sprite: AnimatedSprite2D
var _flames: AnimatedSprite2D
var _glow: Sprite2D
var _bubble: Sprite2D
var _flash := 0.0
var _wobble_phase := 0.0
var _bar_w := 60.0


func setup(id: String, durability: float, speed_mult: float) -> void:
	type_id = id
	data = EnemyDB.TYPES[id]
	art_id = data["art"]
	for p in POOLS:
		max_pools[p] = float(data[p]) * durability
		pools[p] = max_pools[p]
	speed = float(data["speed"]) * speed_mult * randf_range(0.9, 1.1)
	radius = float(data["radius"])
	meat_mult = float(data["meat"])
	height = Art.height_above_origin(art_id)
	hit_offset = Vector2(0, -height * 0.5)
	_bar_w = clampf(radius * 1.8, 48.0, 120.0)
	_wobble_phase = randf() * TAU


func _ready() -> void:
	_glow = Art.make_static("fx_glow")
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = add
	_glow.position = hit_offset
	_glow.scale = Vector2.ONE * (height / 40.0)
	_glow.modulate = Color(1.0, 0.45, 0.1, 0.0)
	add_child(_glow)

	_sprite = Art.make_sprite(art_id, "walk")
	_sprite.frame = randi() % maxi(1, _sprite.sprite_frames.get_frame_count(_sprite.animation))
	_sprite.speed_scale = speed / maxf(1.0, float(data["speed"]))
	add_child(_sprite)

	if max_pools["shield"] > 0.0:
		_bubble = Art.make_static("fx_shield")
		_bubble.position = hit_offset
		var bubble_px := Art.frame_size("fx_shield").y * Art.scale_of("fx_shield")
		_bubble.scale *= (height * 1.15) / bubble_px
		add_child(_bubble)

	_flames = Art.make_sprite("fx_burn", "burn")
	_flames.position = Vector2(0, -height * 0.12)
	_flames.visible = false
	_flames.modulate = Color(1, 1, 1, 0.9)
	add_child(_flames)


## Returns true when the mutant has reached the pig this frame.
func advance(delta: float) -> bool:
	if dead:
		return false
	var to := target - position
	var d := to.length()
	if d < 6.0:
		return true
	var step := to / d * speed * delta
	# shuffle sideways a little so the horde does not move like a conveyor belt
	_wobble_phase += delta * 2.0
	step.y += sin(_wobble_phase) * speed * 0.15 * delta * clampf(d / 300.0, 0.0, 1.0)
	position += step
	_update_visuals(delta)
	return false


func add_stacks(damage_per_stack: float, stacks: int, expires_at: float) -> void:
	burn.add(damage_per_stack, stacks, expires_at)


## Spill raw burn damage through shield -> armor -> health. Each pool takes the
## fuel's final multiplier for that pool; leftover raw damage flows onward.
func apply_burn(raw: float, mults: Dictionary) -> float:
	var remaining := raw
	var dealt_total := 0.0
	for p in Balance.POOL_ORDER:
		if remaining <= 0.0:
			break
		var cur: float = pools[p]
		if cur <= 0.0:
			continue
		var m := maxf(float(mults.get(p, 1.0)), Balance.MIN_FUEL_MULT)
		var eff := remaining * m
		num_pool = p
		if eff >= cur:
			dealt_total += cur
			remaining -= cur / m
			pools[p] = 0.0
		else:
			pools[p] = cur - eff
			dealt_total += eff
			remaining = 0.0
	_flash = 0.08
	num_acc += dealt_total
	queue_redraw()
	return dealt_total


func is_dead() -> bool:
	return pools["health"] <= 0.0


func die() -> void:
	dead = true
	burn.clear()
	_flames.visible = false
	_sprite.pause()
	queue_redraw()
	var tw := create_tween()
	tw.tween_property(_sprite, "modulate", Color(0.08, 0.05, 0.04, 1.0), 0.12)
	tw.parallel().tween_property(_glow, "modulate:a", 0.0, 0.2)
	tw.tween_property(_sprite, "scale:y", 0.05, 0.25).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_sprite, "modulate:a", 0.0, 0.25)
	tw.tween_callback(queue_free)


func vanish() -> void:
	dead = true
	queue_free()


func _update_visuals(delta: float) -> void:
	var stacks := burn.stack_count
	var heat := clampf(log(1.0 + stacks) / log(60.0), 0.0, 1.0)
	_flames.visible = stacks > 0
	if stacks > 0:
		var size_k := height / 90.0
		var s := Art.scale_of("fx_burn") * (0.55 + heat * 0.9) * clampf(size_k, 0.7, 2.0)
		_flames.scale = Vector2(s, s)
	_glow.modulate.a = heat * 0.55
	var hp_frac: float = pools["health"] / maxf(1.0, max_pools["health"])
	var char_tint := Color.WHITE.lerp(Color(0.45, 0.36, 0.32), 1.0 - hp_frac)
	var heat_tint := Color(1.0, 1.0 - heat * 0.25, 1.0 - heat * 0.5)
	var c := char_tint * heat_tint
	if _flash > 0.0:
		_flash -= delta
		c = c.lerp(Color(1.6, 1.3, 1.0), 0.5)
	_sprite.modulate = c
	if _bubble:
		_bubble.visible = pools["shield"] > 0.0
		_bubble.modulate.a = 0.5 + 0.5 * pools["shield"] / maxf(1.0, max_pools["shield"])
	queue_redraw()


func _draw() -> void:
	if dead:
		return
	var y := -height - 8.0
	var x := -_bar_w * 0.5
	for p in ["health", "armor", "shield"]:
		if max_pools[p] <= 0.0:
			continue
		var frac: float = clampf(pools[p] / max_pools[p], 0.0, 1.0)
		var h := 6.0
		draw_rect(Rect2(x - 2, y - 2, _bar_w + 4, h + 4), Color("1a1012"))
		draw_rect(Rect2(x, y, _bar_w, h), Color("2a1a18"))
		if frac > 0.0:
			draw_rect(Rect2(x, y, _bar_w * frac, h), POOL_COLORS[p])
			draw_rect(Rect2(x, y, _bar_w * frac, 2), POOL_COLORS[p].lightened(0.35))
		y -= h + 4.0
	if burn.stack_count > 0:
		var f := Art.font()
		var txt := "×%d" % burn.stack_count
		var pos := Vector2(_bar_w * 0.5 + 6.0, -height - 1.0)
		draw_string_outline(f, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, Color("1a1012"))
		draw_string(f, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("ffb43b"))
