class_name Enemy
extends Node2D
## A wasteland mutant. Each fuel's stacks live in their own BurnStacks so
## every fuel keeps its own multipliers. Elites are tougher, glow, and carry
## set pieces. Movement is driven by the Run so it can be frozen.

const POOLS := ["shield", "armor", "health"]
const POOL_COLORS := {"shield": Color("4fe0ff"), "armor": Color("b5bcc4"), "health": Color("e8433a")}

var type_id := ""
var data := {}
var art_id := ""
var cut := ""
var max_pools := {"shield": 0.0, "armor": 0.0, "health": 0.0}
var pools := {"shield": 0.0, "armor": 0.0, "health": 0.0}
var speed := 40.0
var run_in := 0.0                    # v0.9.57: px still to cover at a run, from a wide screen's edge to where the field starts
var radius := 30.0
var body_h := 90.0                   # its sprite's height and middle, in the sprite's own px (what its own parts are placed by)
var body_at := Vector2(0, -45)
# v0.9.63: the same two in FIELD units, for everything that places things on the field (the cone,
# reactions, effects, the fire): the field is drawn Balance.FIELD times bigger than its sprites.
var height := 60.0
var hit_offset := Vector2(0, -30)
var target := Vector2.ZERO
var dead := false
var elite := false
var burns := {}                      # tank index -> BurnStacks
var frozen := 0.0                    # Hellmouth: local clock offset while held in the cone
var last_hit := -99.0
var last_damage := -99.0             # Static Front: shields refill after a quiet spell
var deadeye_t := -99.0               # Deadeye: last time an elite took the bonus stacks
var slow := 0.0
var stun := 0.0
var at_truck := false                # v0.9.63: standing at the truck, waiting its turn to bite
var bite_wait := 0.0                 # seconds it still stands there before it may bite
var loot_mult := 1.0                 # v0.7.7: drops and reputation it counts for (1 / the wave share)
var shove_until := -99.0             # v0.9.42: a five-piece effect's slow: until when, and how hard
var shove_pow := 0.0
var plate := false                   # v0.9.28: wears a plate (the Armor theme's rule)
var plate_off := false               # its plate has burned off
var plate_event := false             # ...this frame (the run reads and clears it)
var armor_event := false             # v0.9.39: its armor broke this frame (Nutcracker)
var shield_event := false            # v0.9.28: its shield popped this frame (the run reads and clears it)
var boss := false                    # v0.9.3: a map boss (also an elite)
var boss_name := ""
var boss_color := Color.WHITE
var boss_body := false               # v0.9.40: it wears its theme's own boss sheet, at that sheet's size
var boss_piece := ""                 # v0.9.40: the manifest id of the piece this map's boss wears on its head
var blow_t := 0.0                    # to its next blow at the truck
# fuel reactions
var last_fuel := ""                  # the fuel of the last stacks that landed (a reaction needs a change)
var react_t := {}                    # reaction id -> when it last went off here (cooldowns)
var fallout := {}                    # Fallout: tank key -> until when its stacks age like Rad Syrup's
var mark_until := -99.0               # Marked: every stack on it deals more until then
var mark_pow := 0.0
var cracked := 0.0                    # v0.9.70: Cracked Open: this much more from everything, for good (a true multiplier)
var chill_bite := 0.0                 # v0.9.70: Chilling: how much slower this elite or boss bites while chilled
var chill_bite_until := -99.0
var overkill_raw := 0.0               # v0.9.9: raw damage that landed after its health ran out (Overkill)
var blast_killed := false            # v0.9.9: a Volatile blast took its last health (it does not explode in turn)
var flash_key := -1                  # v0.9.88: the tank whose Flashpoint volley last hit it (a flash leaves no fuel on it)
var flash_t := -99.0                 # ...and when
var word_t := -99.0                  # when a reaction's word last popped here, and how many are up
var word_n := 0                      # (two at once stack, one above the other)

var num_acc := 0.0
var num_timer := 0.0
var num_pool := "health"

var _sprite: AnimatedSprite2D
var _flames: AnimatedSprite2D
# v0.10.2: elite/boss pixel corona, crackling plasma shield bubble, and destination boss headpieces all active.
const SHOW_AURA := true
const SHOW_SHIELD_BUBBLE := true
const SHOW_BOSS_PIECE := true
var _glow: Sprite2D
var _aura: Sprite2D
var _bubble: Sprite2D
var _piece: Sprite2D                  # v0.9.40: a boss's head piece
var _mark: Sprite2D                   # v0.9.40: the mark over an elite or a boss
var _bar_lift := 0.0                  # v0.9.40: how far a boss's head piece pushes its bars up
var _bars: Node2D                     # health bars and stack count, drawn above the live fire
var _flash := 0.0


## v0.9.19: the flash of the cone first landing (the hit flash, a little longer).
func flash_hit(t: float) -> void:
	_flash = maxf(_flash, t)


## v0.9.19 (E4): the fire's rim light on this mutant + Stage 3 persistent reaction Mark rim.
## `Art._exit_tree()` clears `_rim_shader = null` at shutdown.
var _rim: ShaderMaterial = null
static var _rim_shader: Shader = null
var _run_clock := 0.0


func _ensure_rim() -> void:
	if _rim == null and _sprite != null:
		if _rim_shader == null:
			_rim_shader = load("res://shaders/fire/sprite_rim.gdshader")
		_rim = ShaderMaterial.new()
		_rim.shader = _rim_shader
		_sprite.material = _rim


func sync_mark_clock(c: float) -> void:
	_run_clock = c


func set_rim(toward: Vector2, strength: float, col := Color(1.0, 0.62, 0.28)) -> void:
	if _sprite == null:
		return
	if strength <= 0.0:
		if _rim != null:
			_rim.set_shader_parameter("strength", 0.0)
		return
	_ensure_rim()
	var d := toward
	if _sprite.flip_h:
		d.x = -d.x
	_rim.set_shader_parameter("light_dir", d)
	_rim.set_shader_parameter("rim_color", col)
	_rim.set_shader_parameter("strength", strength)


func active_mark_fa() -> String:
	var until := float(get_meta("pair_mark_until", -99.0))
	if until <= _run_clock:
		return ""
	return String(get_meta("pair_mark_fa", ""))


## Draws this mutant's exact current sprite frame (and boss crown, if any) in field units
## into FireSim's obstacle/silhouette viewport so live fire parts and wakes around the creature.
func draw_silhouette(canvas: CanvasItem, mod := Color.WHITE) -> void:
	if dead or _sprite == null or _sprite.sprite_frames == null:
		return
	var tex := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	if tex != null:
		var sz := tex.get_size() * _sprite.scale * scale
		var pos := position + (_sprite.position + _sprite.offset * _sprite.scale) * scale
		if _sprite.flip_h:
			canvas.draw_texture_rect(tex, Rect2(Vector2(pos.x + sz.x, pos.y), Vector2(-sz.x, sz.y)), false, mod)
		else:
			canvas.draw_texture_rect(tex, Rect2(pos, sz), false, mod)
	if _piece != null and _piece.visible and _piece.texture != null:
		var psz := _piece.texture.get_size() * _piece.scale * scale
		var ppos := position + (_piece.position + _piece.offset * _piece.scale) * scale
		canvas.draw_texture_rect(_piece.texture, Rect2(ppos, psz), false, mod)
var _wobble_phase := 0.0
var _bar_w := 60.0
var _t := 0.0


## `r` (v0.6.2): the run's jitter generator, so speed jitter is part of the seed
## (it used the global generator: unseeded in the Gauntlet, and Burning Man's
## rolls shared it, which put Pit Boss builds' hordes out of step in the lab).
func setup(id: String, growth: Dictionary, threat: float, speed_mult: float, is_elite: bool, art := "", r: RandomNumberGenerator = null) -> void:
	type_id = id
	data = EnemyDB.TYPES[id]
	art_id = art if art != "" else String(data["art"])   # cosmetic variant; stats come from the type
	cut = data["cut"]
	elite = is_elite
	for p in POOLS:
		var mult := pow(float(growth[p]), threat) * Balance.curve_mult(threat) * (Balance.ELITE_POOL_MULT if elite else 1.0) * Balance.MUTANT_POOL_MULT
		max_pools[p] = float(data[p]) * mult
		pools[p] = max_pools[p]
	speed = float(data["speed"]) * speed_mult * (r.randf_range(0.9, 1.1) if r else randf_range(0.9, 1.1)) * (0.85 if elite else 1.0)
	radius = float(data["radius"]) * (1.2 if elite else 1.0)
	body_h = Art.height_above_origin(art_id) * (1.25 if elite else 1.0)
	body_at = Vector2(0, -body_h * 0.5)
	height = body_h / Balance.FIELD
	hit_offset = body_at / Balance.FIELD
	_bar_w = clampf(radius * 1.8, 48.0, 130.0)
	_wobble_phase = (r.randf() if r else randf()) * TAU


## v0.9.3: make this elite the map's boss: its pools, all together, times `mult`, shared out as
## `shares` says (BossDB.THEME_POOLS), slower and much bigger.
## v0.9.40: `body` is its theme's boss sheet ("boss_<theme>"), drawn at its own size, and `piece` what
## this map's boss wears on its head; without a body it is the mutant's own sheet at BOSS_SIZE, as before.
func make_boss(nm: String, col: Color, shares: Dictionary, mult: float, body := "", piece := "") -> void:
	boss = true
	elite = true
	boss_name = nm
	boss_color = col
	var total := 0.0
	for p in POOLS:
		total += max_pools[p]
	for p in POOLS:
		max_pools[p] = total * mult * float(shares.get(p, 0.0))
		pools[p] = max_pools[p]
	speed *= Balance.BOSS_SPEED_MULT
	radius = float(data["radius"]) * Balance.BOSS_SIZE
	if body != "" and Art.has_sprite(body):
		art_id = body
		boss_body = true
		boss_piece = piece if (SHOW_BOSS_PIECE and Art.has_sprite(piece)) else ""
		body_h = Art.height_above_origin(art_id)
	else:
		body_h = Art.height_above_origin(art_id) * Balance.BOSS_SIZE
	body_at = Vector2(0, -body_h * 0.5)
	height = body_h / Balance.FIELD
	hit_offset = body_at / Balance.FIELD
	_bar_w = 170.0


func _ready() -> void:
	if RunController.sim:            # balance lab: numbers only, no sprites
		return
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	if elite and SHOW_AURA:
		_aura = Art.make_static("fx_glow")
		_aura.material = add
		_aura.position = body_at
		_aura.scale = Vector2.ONE * (body_h / 36.0)
		_aura.modulate = Color(boss_color, 0.42) if boss else Color(0.55, 1.0, 0.28, 0.38)
		add_child(_aura)
	_glow = Art.make_static("fx_glow")
	_glow.material = add
	_glow.position = body_at
	_glow.scale = Vector2.ONE * (body_h / 40.0)
	_glow.modulate = Color(1.0, 0.45, 0.1, 0.0)
	add_child(_glow)

	_sprite = Art.make_sprite(art_id, "walk")
	_sprite.frame = randi() % maxi(1, _sprite.sprite_frames.get_frame_count(_sprite.animation))
	_sprite.speed_scale = speed / maxf(1.0, float(data["speed"]))
	if boss and not boss_body:
		_sprite.scale *= Balance.BOSS_SIZE
	elif elite and not boss:
		_sprite.scale *= 1.25
	if _sprite.scale.x < 0.999:        # v0.9.45: a sheet drawn below its own size is filtered, so it keeps its detail on a big window
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_sprite)
	if boss_piece != "":             # v0.9.40: the map's piece on the boss's head
		_piece = Art.make_static(boss_piece)
		_piece.position = Art.point(art_id, "head")
		add_child(_piece)
		_bar_lift = maxf(0.0, Art.height_above_origin(boss_piece) - _piece.position.y - body_h)

	if max_pools["shield"] > 0.0 and SHOW_SHIELD_BUBBLE:
		_bubble = Art.make_static("fx_shield")
		_bubble.position = body_at
		var bubble_px := Art.frame_size("fx_shield").y * Art.scale_of("fx_shield")
		_bubble.scale *= (body_h * 1.15) / bubble_px
		if _bubble.scale.x < 0.999:
			_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(_bubble)

	_flames = Art.make_sprite("fx_burn", "burn")
	_flames.position = Vector2(0, -body_h * 0.12)
	_flames.visible = false
	_flames.modulate = Color(1, 1, 1, 0.9)
	add_child(_flames)
	_bars = Node2D.new()
	_bars.z_as_relative = false
	_bars.z_index = 12
	_bars.draw.connect(_draw_bars)
	add_child(_bars)
	if elite:                        # v0.9.40: a mark floats over an elite (radiation) and a boss (a skull)
		_mark = Art.make_static("fx_boss_mark" if boss else "fx_elite_mark")
		var n_bars := 0
		for p in POOLS:
			if max_pools[p] > 0.0:
				n_bars += 1
		var rest := Vector2(0, -body_h - _bar_lift - 8.0 - n_bars * 10.0 - 30.0)   # clear of the bars and the name
		_mark.position = rest
		_bars.add_child(_mark)
		var bob := _mark.create_tween().set_loops()
		bob.tween_property(_mark, "position:y", rest.y - 5.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		bob.tween_property(_mark, "position:y", rest.y, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func local_clock(clock: float) -> float:
	return clock - frozen


func add_stacks(key: int, damage_per_stack: float, stacks: int, expires_at: float, born := -1.0, flags := 0) -> void:
	if not burns.has(key):
		burns[key] = BurnStacks.new()
	burns[key].add(damage_per_stack, stacks, expires_at, born, flags)


func stack_count() -> int:
	var n := 0
	for k in burns:
		n += burns[k].stack_count
	return n


## Returns true when the mutant has reached the pig this frame.
func advance(delta: float, clock: float, hellmouth: bool) -> bool:
	if dead or is_dead():
		return false
	_run_clock = clock
	_t += delta
	if hellmouth and clock - last_hit < 0.2:
		frozen += delta
	if stun > 0.0:
		stun -= delta
		if _sprite:
			_update_visuals(delta)
		return false
	if run_in > 0.0:
		# v0.9.57: on a screen wider than 1280 a mutant comes in from the screen's edge. It covers the
		# extra ground at a run, so it reaches the field (and the pig) about when it would on any
		# screen: a wide window shows more of the fight, it doesn't slow it down.
		var step_in := minf(run_in, Balance.RUN_IN_SPEED * delta)
		position.x -= step_in
		run_in -= step_in
		if _sprite:
			_update_visuals(delta)
		return false
	var to := target - position
	var d := to.length()
	if d < 6.0:
		return true
	var spd := speed * (1.0 - clampf(slow, 0.0, 0.8))
	var step := to / d * spd * delta
	_wobble_phase += delta * 2.0
	step.y += sin(_wobble_phase) * spd * 0.15 * delta * clampf(d / 300.0, 0.0, 1.0)
	position += step
	if _sprite:
		_update_visuals(delta)
	return false


## Spill raw burn damage shield -> armor -> health with one fuel's multipliers.
## Returns true if this damage broke the shield.
## ---- LAB ONLY -------------------------------------------------------------------------------------------
## `ledger`, `split` for the ledger, `ch_mult` and the sim branch of lab_cut are the balance lab's instruments.
## Every write to `ledger` sits under `if RunController.sim`, and `ch_mult` is empty outside the lab, so a real
## fight pays one empty-dictionary check for them. The result screen's own
## count is `tally` / `tally_boss` below, which is always on.
## LAB (dmg0965): what every mutant took this run, by how it landed (burn: stacks ticking; flash: Flashpoint;
## blast: blasts and pools; exotic: an exotic's own damage; reaction: Flashover and Thermal shock; overkill:
## damage carried to the next mutant) and by pool. A caller names its source in `src` just before the call;
## it is "burn" again after every call. Counted in lab runs only.
static var ledger := {}
static var src := "burn"
## LAB (dmg0966): for burning stacks, the tick's damage by who placed the stacks (BurnStacks.src_split());
## the caller sets it for one call. The ledger then holds "burn:gun", "burn:set"... and besides, for every
## channel, "boss/<channel>" (what bosses took), "pool/<pool>", and "waste" (raw damage past a mutant's death).
static var split := PackedFloat32Array()
## The lab's channel dial: {"burn": 2.0} doubles what lands down that channel (burn, flash, blast, exotic,
## reaction, overkill). Empty in the game.
static var ch_mult := {}
## v0.9.67: what the run's damage landed as, by channel (the result screen's DAMAGE line). Kept in every run.
## v0.9.69: burning stacks are counted by who placed them ("burn:gun", "burn:set", "burn:exotic", "burn:reaction",
## "burn:gear", "burn:spread"), and tally_boss holds what bosses took the same way.
static var tally := {}
static var tally_boss := {}
## v0.9.71: the same by fuel, for the meter's other view. `fuel` is set by whoever deals the damage (a tick, a
## Flashpoint volley, a blast, a reaction that knows its tank); "" counts as "other".
static var tally_fuel := {}
static var tally_fuel_boss := {}
static var fuel := ""


func _tally(key: String, amount: float) -> void:
	tally[key] = float(tally.get(key, 0.0)) + amount
	if boss:
		tally_boss[key] = float(tally_boss.get(key, 0.0)) + amount


func _tally_fuel(amount: float) -> void:
	var f := fuel if fuel != "" else "other"
	tally_fuel[f] = float(tally_fuel.get(f, 0.0)) + amount
	if boss:
		tally_fuel_boss[f] = float(tally_fuel_boss.get(f, 0.0)) + amount


func apply_burn(raw: float, mults: Dictionary) -> bool:
	if cracked > 0.0:
		raw *= 1.0 + cracked
	if not ch_mult.is_empty():
		raw *= float(ch_mult.get(src, 1.0))
	var had_shield: bool = pools["shield"] > 0.0
	var had_armor: bool = pools["armor"] > 0.0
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
			if RunController.sim:
				ledger["pool/" + p] = float(ledger.get("pool/" + p, 0.0)) + cur
		else:
			pools[p] = cur - eff
			dealt_total += eff
			remaining = 0.0
			if RunController.sim:
				ledger["pool/" + p] = float(ledger.get("pool/" + p, 0.0)) + eff
	if remaining > 0.0 and pools["health"] <= 0.0:
		overkill_raw += remaining
	_tally_fuel(dealt_total)
	fuel = ""
	if src != "burn":
		_tally(src, dealt_total)
	else:
		var whole := 0.0
		for v in split:
			whole += v
		if whole <= 0.0:
			_tally("burn:gun", dealt_total)
		else:
			for i in split.size():
				if split[i] > 0.0:
					_tally("burn:" + String(BurnStacks.SRC[i]), dealt_total * split[i] / whole)
	if RunController.sim:
		ledger[src] = float(ledger.get(src, 0.0)) + dealt_total
		ledger["raw/" + src] = float(ledger.get("raw/" + src, 0.0)) + raw
		if boss:
			ledger["boss/" + src] = float(ledger.get("boss/" + src, 0.0)) + dealt_total
		if remaining > 0.0:
			ledger["waste"] = float(ledger.get("waste", 0.0)) + remaining
		if src == "burn" and not split.is_empty():
			var all := 0.0
			for v in split:
				all += v
			if all > 0.0:
				for i in split.size():
					if split[i] > 0.0:
						var k: String = "burn:" + String(BurnStacks.SRC[i])
						ledger[k] = float(ledger.get(k, 0.0)) + dealt_total * split[i] / all
	if not split.is_empty():
		split = PackedFloat32Array()
	src = "burn"
	_flash = 0.08
	num_acc += dealt_total
	if _bars:
		_bars.queue_redraw()
	if had_shield and pools["shield"] <= 0.0:
		shield_event = true
	if had_armor and pools["armor"] <= 0.0:
		armor_event = true
	if plate and not plate_off and had_armor and pools["armor"] <= 0.0:
		plate_off = true
		plate_event = true
	return had_shield and pools["shield"] <= 0.0


## LAB (dmg0966): an effect that sets a pool itself (an execute, a share of a shell, Thermal shock) goes
## through here so lab runs count it down its channel. In the game it only sets the pool.
func lab_cut(pool: String, value: float, source: String) -> void:
	_tally(source, maxf(0.0, float(pools[pool]) - maxf(0.0, value)))
	if RunController.sim:
		var took := maxf(0.0, float(pools[pool]) - maxf(0.0, value))
		ledger[source] = float(ledger.get(source, 0.0)) + took
		ledger["raw/" + source] = float(ledger.get("raw/" + source, 0.0)) + took
		ledger["pool/" + pool] = float(ledger.get("pool/" + pool, 0.0)) + took
		if boss:
			ledger["boss/" + source] = float(ledger.get("boss/" + source, 0.0)) + took
	pools[pool] = value


func health_frac() -> float:
	return pools["health"] / maxf(1.0, max_pools["health"])


func is_dead() -> bool:
	return pools["health"] <= 0.0


func die() -> void:
	if RunController.sim:                 # LAB (dmg0966): fire still on it when it dies is fire that did nothing
		var left := 0.0
		for k in burns:
			left += (burns[k] as BurnStacks).damage_sum
		ledger["left_on_dead"] = float(ledger.get("left_on_dead", 0.0)) + left
	dead = true
	burns.clear()
	if _sprite == null:
		queue_free()
		return
	_flames.visible = false
	_sprite.pause()
	if _mark:
		_mark.visible = false
	if _bubble:
		_bubble.visible = false
	if _bars:
		_bars.queue_redraw()
	var tw := create_tween()
	tw.tween_property(_sprite, "modulate", Color(0.08, 0.05, 0.04, 1.0), 0.12)
	tw.parallel().tween_property(_glow, "modulate:a", 0.0, 0.2)
	if _aura:
		tw.parallel().tween_property(_aura, "modulate:a", 0.0, 0.2)
	if _piece:                       # v0.9.40: the head piece chars and drops with the body
		tw.parallel().tween_property(_piece, "modulate", Color(0.08, 0.05, 0.04, 1.0), 0.12)
	tw.tween_property(_sprite, "scale:y", 0.05, 0.25).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_sprite, "modulate:a", 0.0, 0.25)
	if _piece:
		tw.parallel().tween_property(_piece, "position:y", 0.0, 0.25).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(_piece, "modulate:a", 0.0, 0.25)
	tw.tween_callback(queue_free)


func vanish() -> void:
	dead = true
	queue_free()


func _update_visuals(delta: float) -> void:
	var stacks := stack_count()
	var heat := clampf(log(1.0 + stacks) / log(60.0), 0.0, 1.0)
	_flames.visible = stacks > 0 and not RunController.live_fire
	if stacks > 0:
		var size_k := body_h / 90.0
		var s := Art.scale_of("fx_burn") * (0.55 + heat * 0.9) * clampf(size_k, 0.7, 2.2)
		_flames.scale = Vector2(s, s)
	# v0.9.19 (E5): a brighter, pulsing glow once it carries 20 or more stacks (a lot of fire on it)
	var hot := clampf((float(stacks) - 20.0) / 40.0, 0.0, 1.0)
	_glow.modulate.a = heat * 0.55 + hot * (0.25 + 0.1 * sin(_t * 9.0))
	_glow.scale = Vector2.ONE * (body_h / 40.0) * (1.0 + 0.25 * hot)
	if _aura:
		_aura.modulate.a = (0.34 if boss else 0.30) + 0.12 * sin(_t * 5.0)
	var char_tint := Color.WHITE.lerp(Color(0.45, 0.36, 0.32), 1.0 - health_frac())
	var heat_tint := Color(1.0, 1.0 - heat * 0.25, 1.0 - heat * 0.5)
	var c := char_tint * heat_tint
	if slow > 0.05:
		c = c.lerp(Color(0.7, 0.9, 1.3), 0.35)
	if stun > 0.0:
		c = c.lerp(Color(0.8, 1.4, 1.6), 0.5)
	if _flash > 0.0:
		_flash -= delta
		c = c.lerp(Color(1.6, 1.3, 1.0), 0.5)
	_sprite.modulate = c
	if _piece:
		_piece.modulate = c
	if _bubble:
		_bubble.visible = pools["shield"] > 0.0
		_bubble.modulate.a = 0.5 + 0.5 * pools["shield"] / maxf(1.0, max_pools["shield"])
	# Stage 3: Drive 7 Persistent Mutant Marks on outer 1-2px sprite silhouette (0% interior obscuration)
	var mfa := active_mark_fa()
	if mfa != "":
		var minfo: Dictionary = ReactionVisualDB.mark_info(mfa)
		if not minfo.is_empty():
			_ensure_rim()
			if _rim != null:
				var rem := clampf((float(get_meta("pair_mark_until", 0.0)) - _run_clock) / 0.6, 0.0, 1.0)
				_rim.set_shader_parameter("mark_kind", int(minfo["kind"]))
				_rim.set_shader_parameter("mark_str", 0.92 * rem)
				_rim.set_shader_parameter("mark_col", Color(minfo["color"]))
				_rim.set_shader_parameter("mark_stacks", float(stacks))
	elif _rim != null:
		_rim.set_shader_parameter("mark_kind", 0)
		_rim.set_shader_parameter("mark_str", 0.0)
	if _bars:
		_bars.queue_redraw()


func _draw_bars() -> void:
	if dead or _sprite == null:
		return
	var y0 := -body_h - 8.0 - _bar_lift
	var y := y0
	var x := -_bar_w * 0.5
	for p in ["health", "armor", "shield"]:
		if max_pools[p] <= 0.0:
			continue
		var frac: float = clampf(pools[p] / max_pools[p], 0.0, 1.0)
		var h := 6.0
		_bars.draw_rect(Rect2(x - 2, y - 2, _bar_w + 4, h + 4), Color("1a1012"))
		_bars.draw_rect(Rect2(x, y, _bar_w, h), Color("2a1a18"))
		if frac > 0.0:
			_bars.draw_rect(Rect2(x, y, _bar_w * frac, h), POOL_COLORS[p])
			_bars.draw_rect(Rect2(x, y, _bar_w * frac, 2), POOL_COLORS[p].lightened(0.35))
		y -= h + 4.0
	var f := Art.font()
	if boss:                          # v0.9.3: the boss's name over its bars
		var bp := Vector2(-_bar_w * 0.5, y - 2.0)
		_bars.draw_string_outline(f, bp, boss_name.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 6, Color("1a1012"))
		_bars.draw_string(f, bp, boss_name.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, boss_color)
	elif elite:
		var ep := Vector2(-_bar_w * 0.5, y - 2.0)
		_bars.draw_string_outline(f, ep, "ELITE", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, Color("1a1012"))
		_bars.draw_string(f, ep, "ELITE", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("9cff4f"))
	var n := stack_count()
	if n > 0:
		var txt := "×%d" % n
		var pos := Vector2(_bar_w * 0.5 + 6.0, -body_h - 1.0)
		_bars.draw_string_outline(f, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, Color("1a1012"))
		_bars.draw_string(f, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("ffb43b"))

	# Stage 3: Compact Mark Pip beside HP bar + Peripheral Foot/Shoulder Pixel FX (0% sprite interior cover!)
	var mfa := active_mark_fa()
	if mfa != "":
		var minfo: Dictionary = ReactionVisualDB.mark_info(mfa)
		if not minfo.is_empty():
			var mcol: Color = minfo["color"]
			var macc: Color = minfo["accent"]
			var mkind := int(minfo["kind"])
			var mdur := maxf(0.5, float(get_meta("pair_mark_dur", 5.0)))
			var mfrac := clampf((float(get_meta("pair_mark_until", 0.0)) - _run_clock) / mdur, 0.0, 1.0)
			# 1. Compact Pip + 3-letter badge to the left of the HP bar
			var px_pip := Vector2(x - 42.0, y0 - 3.0)
			_bars.draw_rect(Rect2(px_pip - Vector2(2, 2), Vector2(38, 14)), Color("140d0f"))
			_bars.draw_rect(Rect2(px_pip, Vector2(8, 8)), mcol)
			_bars.draw_rect(Rect2(px_pip + Vector2(2, 2), Vector2(4, 4)), macc)
			_bars.draw_rect(Rect2(px_pip.x, px_pip.y + 9.0, 34.0 * mfrac, 2.0), mcol)
			_bars.draw_string_outline(f, px_pip + Vector2(10.0, 8.0), String(minfo["pip"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color("140d0f"))
			_bars.draw_string(f, px_pip + Vector2(10.0, 8.0), String(minfo["pip"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, mcol.lightened(0.25))
			# 2. Peripheral Foot / Flank / Shoulder Pixel FX (strictly outside sprite interior!)
			var hw := radius * Balance.FIELD * 0.92
			match mkind:
				1: # Grease Coat: dripping amber drops off flanks
					for gi in 2:
						var side_g := -1.0 if gi == 0 else 1.0
						var gy := fposmod(_t * 34.0 + float(gi) * 19.0, body_h * 0.65)
						var gp := (Vector2(side_g * hw, -body_h * 0.70 + gy) / 2.0).floor() * 2.0
						_bars.draw_rect(Rect2(gp, Vector2(3, 5)), mcol)
				2: # Tarred: sticky olive-lime tar strands tethering feet to the road
					for ti in 3:
						var tx := (float(ti) - 1.0) * hw * 0.65
						var sway := sin(_t * 5.0 + float(ti) * 2.1) * 3.0
						_bars.draw_line(Vector2(tx, 2.0), Vector2(tx + sway, -body_h * 0.20), Color("1f2b0d"), 3.0)
						_bars.draw_rect(Rect2(Vector2(tx + sway * 0.5 - 1.5, -body_h * 0.10), Vector2(3, 3)), mcol)
				3: # Slagged: falling molten white-orange slag sparks off flanks
					for si in 3:
						var sx := (-1.0 if si % 2 == 0 else 1.0) * (hw + float(si) * 2.0)
						var sy := fposmod(_t * 48.0 + float(si) * 13.0, body_h * 0.55)
						var sp := (Vector2(sx, -body_h * 0.60 + sy) / 2.0).floor() * 2.0
						_bars.draw_rect(Rect2(sp, Vector2(3, 3)), macc if si == 0 else mcol)
				4: # Magnetized: snapping cyan shoulder corona ticks
					var step_m := floorf(_t * 14.0)
					for mi in 2:
						var ms := -1.0 if mi == 0 else 1.0
						var p0 := Vector2(ms * hw * 0.88, -body_h * 0.76)
						var p1 := p0 + Vector2(ms * (6.0 + fmod(step_m * 3.0 + float(mi) * 5.0, 6.0)), -5.0 + fmod(step_m * 7.0, 10.0))
						_bars.draw_line(p0, p1, mcol, 2.0)
						_bars.draw_rect(Rect2(p1 - Vector2.ONE, Vector2(3, 3)), macc)
				5: # Fuming: rising blue-violet volatile vapour pixels above shoulders
					for fi in 3:
						var fx_x := (float(fi) - 1.0) * hw * 0.72 + sin(_t * 7.0 + float(fi)) * 4.0
						var fy_y := -body_h * 0.82 - fposmod(_t * 36.0 + float(fi) * 11.0, 22.0)
						_bars.draw_rect(Rect2((Vector2(fx_x, fy_y) / 2.0).floor() * 2.0, Vector2(3, 4)), mcol)
				6: # Irradiated: orbiting chartreuse Cherenkov motes (count scales 2..5 with stacks!)
					var n_orb := clampi(2 + int(n / 12), 2, 5)
					for ri in n_orb:
						var oa := _t * 3.6 + TAU * float(ri) / float(n_orb)
						var op := Vector2(cos(oa) * (hw + 6.0), -body_h * 0.52 + sin(oa * 1.5) * (body_h * 0.30))
						op = (op / 2.0).floor() * 2.0
						_bars.draw_rect(Rect2(op - Vector2.ONE, Vector2(5, 5)), Color(mcol.r, mcol.g, mcol.b, 0.35))
						_bars.draw_rect(Rect2(op, Vector2(3, 3)), macc)
				7: # Basted: sizzling golden `+` cross-sparkles off shoulders
					var sp_step := int(floorf(_t * 10.0))
					for bi in 2:
						var bs := -1.0 if bi == 0 else 1.0
						var bp2 := Vector2(bs * (hw + 3.0), -body_h * (0.62 + 0.14 * float((sp_step + bi) % 2)))
						bp2 = (bp2 / 2.0).floor() * 2.0
						_bars.draw_rect(Rect2(bp2 - Vector2(3, 1), Vector2(7, 2)), macc)
						_bars.draw_rect(Rect2(bp2 - Vector2(1, 3), Vector2(2, 7)), mcol)
