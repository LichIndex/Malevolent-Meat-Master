class_name FirePuffs
extends Node2D
## v0.9.19 (E3, LIVE ULTRA): smoke drawn as puffs. The sim's smoke is a dithered brown wash with no edges;
## these are pixel-art puffs (a cluster of chunky discs on a 2 px grid, a dark body and a lit rim on the
## fire's side) spawned where smoke is made, from the same sources as the embers: the far end of the jet,
## where the flame burns out; burning mutants; burning pools; blasts. They rise, drift, grow and thin out
## over a couple of seconds, over a thinner sim wash. Drawn under the embers, over the flame.

const MAX := 220
const GRID := 2.0

var count := 0
var _p: PackedVector2Array = PackedVector2Array()
var _v: PackedVector2Array = PackedVector2Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _max: PackedFloat32Array = PackedFloat32Array()
var _size: PackedFloat32Array = PackedFloat32Array()       # final radius, px
var _col: PackedColorArray = PackedColorArray()
var _seed: PackedFloat32Array = PackedFloat32Array()
var _drawn := false
var wind := 12.0                                             # px/s, the drift to the right (the arena's air)


func _ready() -> void:
	_p.resize(MAX)
	_v.resize(MAX)
	_life.resize(MAX)
	_max.resize(MAX)
	_size.resize(MAX)
	_col.resize(MAX)
	_seed.resize(MAX)
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## One puff: where, its first push, how long it lives, how big it grows and its smoke colour.
func emit(pos: Vector2, vel: Vector2, life: float, size: float, c: Color) -> void:
	if count >= MAX:
		return
	var i := count
	count += 1
	_p[i] = pos
	_v[i] = vel
	_life[i] = life
	_max[i] = life
	_size[i] = size
	_col[i] = c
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
			_col[i] = _col[count]
			_seed[i] = _seed[count]
			continue
		var v := _v[i]
		v *= pow(0.45, dt)                                       # the push dies; the rise and the wind stay
		v.y -= 22.0 * dt
		v.x += (wind - v.x) * 0.5 * dt + sin(_seed[i] + _life[i] * 2.1) * 14.0 * dt
		_v[i] = v
		_p[i] += v * dt
		i += 1
	_drawn = true
	queue_redraw()


func _draw() -> void:
	for i in count:
		var k := 1.0 - _life[i] / maxf(0.001, _max[i])          # 0 new -> 1 gone
		var r := _size[i] * (0.35 + 0.65 * sqrt(k))               # grows fast, then slowly
		var a := clampf(minf(k * 6.0, 1.0) * (1.0 - k) * 0.65, 0.0, 0.34)
		a = floor(a * 3.0 + 0.5) / 3.0 * 0.34                     # gentle pixel steps so smoke never hides mutants
		if a <= 0.0:
			continue
		var c := _col[i]
		var at := (_p[i] / GRID).floor() * GRID
		# a cluster: the body, two lobes and a cap, each a chunky disc on the 2 px grid
		var body := Color(c.r, c.g, c.b, a)
		var rim := Color(minf(1.0, c.r * 1.5 + 0.25), minf(1.0, c.g * 1.3 + 0.12), c.b * 1.1 + 0.02, a)
		var rr := maxf(2.0, floor(r / GRID) * GRID)
		var lobe := maxf(2.0, floor(rr * 0.62 / GRID) * GRID)
		var s := _seed[i]
		var l1 := at + Vector2(cos(s) * rr * 0.55, -rr * 0.25).snapped(Vector2(GRID, GRID))
		var l2 := at + Vector2(-cos(s * 1.3) * rr * 0.6, rr * 0.15).snapped(Vector2(GRID, GRID))
		var cap := at + Vector2(sin(s) * rr * 0.2, -rr * 0.6).snapped(Vector2(GRID, GRID))
		_disc(l1, lobe, body)
		_disc(l2, lobe, body)
		_disc(cap, lobe * 0.8, body)
		_disc(at, rr, body)
		# the rim: the lower edge, where the fire below lights it (a thin lit crescent while it's young)
		if k < 0.55:
			_disc(at + Vector2(0, GRID * 2.0), rr * 0.7, Color(rim.r, rim.g, rim.b, rim.a * (1.0 - k / 0.55)))
			_disc(at + Vector2(0, GRID), rr * 0.6, body)


## A disc on the pixel grid: rows of GRID-high rects (no anti-aliasing, so it reads as pixel art).
func _disc(c: Vector2, r: float, col: Color) -> void:
	if r < GRID:
		draw_rect(Rect2(c - Vector2(GRID, GRID) * 0.5, Vector2(GRID, GRID)), col)
		return
	var rows := int(r / GRID)
	for j in range(-rows, rows + 1):
		var y := float(j) * GRID
		var half := sqrt(maxf(0.0, r * r - y * y))
		var w: float = floor(half / GRID) * GRID
		if w <= 0.0:
			continue
		draw_rect(Rect2(c.x - w, c.y + y - GRID * 0.5, w * 2.0, GRID), col)
