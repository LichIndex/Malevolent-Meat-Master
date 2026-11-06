class_name FireEmbers
extends Node2D
## LIVE ULTRA (v0.7.5): embers and sparks. A small particle system of its own (plain arrays,
## drawn as pixel squares and short streaks, bright enough to show on any ground): FireSim
## emits them along the jet, off burning mutants and pools, from blasts and from burning
## mutants as they die. Embers rise
## and drift and cool from the fuel's hottest colour to its darkest; sparks fly fast and fall.
## Purely visual.

const MAX := 900

var count := 0
var _p := PackedVector2Array()
var _v := PackedVector2Array()
var _life := PackedFloat32Array()
var _max := PackedFloat32Array()
var _size := PackedFloat32Array()
var _grav := PackedFloat32Array()
var _c0 := PackedColorArray()
var _c1 := PackedColorArray()
var _spark := PackedByteArray()
var _seed := PackedFloat32Array()
var _drawn := false


func _ready() -> void:
	name = "Embers"
	# (each one by name: a packed array put in a list is a copy)
	_p.resize(MAX)
	_v.resize(MAX)
	_life.resize(MAX)
	_max.resize(MAX)
	_size.resize(MAX)
	_grav.resize(MAX)
	_seed.resize(MAX)
	_c0.resize(MAX)
	_c1.resize(MAX)
	_spark.resize(MAX)


## One ember (spark = a fast streak). grav: + falls, - rises (pixels/s²).
func emit(pos: Vector2, vel: Vector2, life: float, size: float, grav: float, c0: Color, c1: Color, spark := false) -> void:
	if count >= MAX:
		return
	var i := count
	count += 1
	_p[i] = pos
	_v[i] = vel
	_life[i] = life
	_max[i] = life
	_size[i] = size
	_grav[i] = grav
	_c0[i] = c0
	_c1[i] = c1
	_spark[i] = 1 if spark else 0
	_seed[i] = randf() * TAU


func clear() -> void:
	count = 0


func _process(delta: float) -> void:
	if count == 0:
		if _drawn:
			_drawn = false
			queue_redraw()
		return
	var dt := minf(delta, 1.0 / 20.0)
	var i := 0
	while i < count:
		_life[i] -= dt
		if _life[i] <= 0.0:
			count -= 1
			_p[i] = _p[count]
			_v[i] = _v[count]
			_life[i] = _life[count]
			_max[i] = _max[count]
			_size[i] = _size[count]
			_grav[i] = _grav[count]
			_c0[i] = _c0[count]
			_c1[i] = _c1[count]
			_spark[i] = _spark[count]
			_seed[i] = _seed[count]
			continue
		var v := _v[i]
		v.y += _grav[i] * dt
		if _spark[i] == 0:
			v *= pow(0.35, dt)                                   # embers lose their push and float
			v.x += sin(_seed[i] + _life[i] * 5.0) * 40.0 * dt    # and wander
		else:
			v *= pow(0.6, dt)
		_v[i] = v
		_p[i] += v * dt
		i += 1
	_drawn = true
	queue_redraw()


func _draw() -> void:
	for i in count:
		var k := 1.0 - _life[i] / maxf(0.001, _max[i])
		var c := _c0[i].lerp(_c1[i], clampf(k * 1.2, 0.0, 1.0))
		c.a = clampf((1.0 - k) * 3.0, 0.0, 1.0)            # bright most of the way, fading at the end
		if _spark[i] == 1:
			draw_line(_p[i], _p[i] - _v[i] * 0.035, c, 2.0)
		else:
			var s := maxf(2.0, round(_size[i] * (1.0 - k * 0.4)))
			var at := _p[i].floor()
			draw_rect(Rect2(at - Vector2(1, 1), Vector2(s + 2, s + 2)), Color(c.r, c.g * 0.6, c.b * 0.4, c.a * 0.35))   # a dim halo
			draw_rect(Rect2(at, Vector2(s, s)), c)
