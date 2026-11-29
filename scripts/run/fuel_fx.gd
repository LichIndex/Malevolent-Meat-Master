class_name FuelFx
extends Node2D
## Per-fuel pixel-art particle signatures and 42-pair reaction overlays, drawn on the 2 px grid
## over the live fire simulation on LIVE HIGH and LIVE ULTRA (`glow` = additive light layer,
## `!glow` = smoke/tar/gel layer). Purely visual.
##
##   Lard       chunky black grease-smoke puffs rolling off burning mutants
##   Thermite   blinding white-gold ballistic slag sparks showering off the stream
##   Ion Gel    jagged pixel-snapped cyan lightning arcs jumping from the stream to mutants
##   Napalm     viscous bog-gas blisters swelling on burning targets and popping into lime flares
##   Hooch      clean supersonic Mach shock-sparks (shock diamonds render inside fire_render.gdshader)
##   Rad Syrup  luminous Cherenkov fallout motes drifting downward and lingering
##   Fryer Oil  boiling golden oil droplets popping and spattering off stream & targets

const MAX_PARTS := 420
const GRID := 2.0

var run: RunController
var glow := false
var sim: FireSim
var _parts: Array = []               # {kind, pos, vel, life, max, size, col, grav}
var _bolts: Array = []               # {pts: PackedVector2Array, life, max, col, width}
var _rings: Array = []               # {pos, r0, r1, life, max, col, width, fill}
var _t := 0.0
var _emit := {}
var _seams: Array = []               # [pos, radius, col_a, col_b]


func setup(r: RunController, s: FireSim, is_glow: bool) -> void:
	run = r
	sim = s
	glow = is_glow
	z_index = 7 if glow else 6
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if glow:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m


func _col(key: int) -> Color:
	var tanks: Array = run.lo["tanks"]
	return Color(tanks[key]["color"]) if key >= 0 and key < tanks.size() else Color.WHITE


func _fuel(key: int) -> String:
	var tanks: Array = run.lo["tanks"]
	return String(tanks[key].get("fuel", "")) if key >= 0 and key < tanks.size() else ""


func _add(p: Dictionary) -> void:
	if _parts.size() < MAX_PARTS:
		_parts.append(p)


func _rate(id: String, per_s: float, delta: float) -> int:
	var acc := float(_emit.get(id, 0.0)) + per_s * delta
	var n := int(acc)
	_emit[id] = acc - n
	return n


func _snap(p: Vector2) -> Vector2:
	return (p / GRID).floor() * GRID


func _process(delta: float) -> void:
	if not is_instance_valid(sim) or not is_instance_valid(run) or run.player == null:
		return
	_t += delta
	var th: Flamethrower = run.player.thrower
	var firing: bool = th.firing and run.state <= RunController.State.EXTRACTING
	var fa := _fuel(th.active)
	var origin := run.player.muzzle_position()
	var aim := run.player.aim_radians()
	var reach := float(run.lo["range"])
	var half_c := deg_to_rad(minf(th.cone_deg, 140.0)) * 0.5
	var dir := Vector2.from_angle(aim)
	_seams.clear()
	if glow and firing:
		if fa == "fuel_ion":
			for i in _rate("ion_arc", 38.0, delta):
				_ion_arc(origin, aim, half_c, reach)
		elif fa == "fuel_thermite":
			for i in _rate("thermite_core", 65.0, delta):
				var ang := aim + randf_range(-half_c, half_c) * 0.65
				var sd := Vector2.from_angle(ang)
				var d := randf_range(14.0, reach * 0.65)
				_add({"kind": "spark", "pos": origin + sd * d, "vel": sd.rotated(randf_range(-0.35, 0.35)) * randf_range(220.0, 480.0),
					"life": 0.0, "max": randf_range(0.14, 0.32), "size": 2.0, "col": Color(1.0, 0.96, 0.84), "grav": 240.0})
		elif fa == "fuel_fryer":
			for i in _rate("fryer_pop", 44.0, delta):
				var ang2 := aim + randf_range(-half_c, half_c) * 0.95
				var p := origin + Vector2.from_angle(ang2) * randf_range(28.0, reach * 0.85)
				_add({"kind": "oil", "pos": p, "vel": Vector2(randf_range(-110, 110), randf_range(-210, -70)), "life": 0.0, "max": randf_range(0.32, 0.58),
					"size": 2.0, "col": Color(1.0, 0.84, 0.32), "grav": 540.0})
		elif fa == "fuel_rad":
			for i in _rate("rad_mote", 34.0, delta):
				var ang3 := aim + randf_range(-half_c, half_c) * 0.85
				var d3 := randf_range(22.0, reach * 0.88)
				_add({"kind": "mote", "pos": origin + Vector2.from_angle(ang3) * d3, "vel": Vector2(randf_range(-10, 10), randf_range(24, 58)),
					"life": 0.0, "max": randf_range(1.4, 2.4), "size": 2.0, "col": Color(0.68, 1.0, 0.28), "grav": 18.0})
		elif fa == "fuel_hooch":
			for i in _rate("hooch_mach", 26.0, delta):
				var ang4 := aim + randf_range(-half_c, half_c) * 0.55
				var sd4 := Vector2.from_angle(ang4)
				_add({"kind": "spark", "pos": origin + sd4 * randf_range(18.0, reach * 0.5), "vel": sd4 * randf_range(380.0, 680.0),
					"life": 0.0, "max": randf_range(0.08, 0.18), "size": 2.0, "col": Color(0.82, 0.94, 1.0)})

	var akey: int = th.active
	var react_on: bool = run.reactions != null and run.reactions.on()
	for e in run.enemies:
		if e.dead:
			continue
		var c: Vector2 = e.position + e.hit_offset
		var on := {}
		for k in e.burns:
			if (e.burns[k] as BurnStacks).stack_count > 0:
				on[_fuel(int(k))] = int(k)
		if on.is_empty():
			continue
		var big: float = clampf(e.height / 90.0, 0.8, 2.0)
		if not glow:
			if on.has("fuel_lard"):
				for i in _rate("lard_smoke_%d" % e.get_instance_id(), 4.5 * big, delta):
					_add({"kind": "smoke", "pos": c + Vector2(randf_range(-12, 12), -e.height * 0.42), "vel": Vector2(randf_range(-14, 14), randf_range(-52, -28)),
						"life": 0.0, "max": randf_range(1.5, 2.3), "size": randf_range(7.0, 12.0) * big, "col": Color(0.04, 0.03, 0.028, 0.32)})
			if on.has("fuel_napalm"):
				for i in _rate("bubble_%d" % e.get_instance_id(), 4.5 * big, delta):
					_add({"kind": "bubble", "pos": c + Vector2(randf_range(-e.radius, e.radius) * 0.72, randf_range(-6, 18)), "vel": Vector2(randf_range(-6, 6), randf_range(-34, -18)),
						"life": 0.0, "max": randf_range(0.55, 1.0), "size": randf_range(3.0, 5.0), "col": Color(0.58, 0.88, 0.18, 0.52)})
		else:
			if on.has("fuel_rad"):
				for i in _rate("rad_%d" % e.get_instance_id(), 4.0, delta):
					_add({"kind": "mote", "pos": c + Vector2(randf_range(-16, 16), randf_range(-20, 10)), "vel": Vector2(randf_range(-8, 8), randf_range(16, 36)),
						"life": 0.0, "max": randf_range(1.3, 2.2), "size": 2.0, "col": Color(0.68, 1.0, 0.28), "grav": 14.0})
			if on.has("fuel_fryer"):
				for i in _rate("fry_%d" % e.get_instance_id(), 7.0, delta):
					_add({"kind": "oil", "pos": c + Vector2(randf_range(-14, 14), randf_range(-16, 8)), "vel": Vector2(randf_range(-85, 85), randf_range(-170, -55)), "life": 0.0,
						"max": randf_range(0.28, 0.48), "size": 2.0, "col": Color(1.0, 0.84, 0.35), "grav": 520.0})
			if react_on and fa != "" and e.last_fuel != "" and e.last_fuel != fa:
				for f in on:
					if f != fa and f != "":
						_seams.append([c, e.radius * 0.9 + 6.0, _col(int(on[f])), _col(akey)])
						break

	var keep := []
	for p in _parts:
		p["life"] += delta
		if p["life"] >= p["max"]:
			continue
		p["vel"] = p["vel"] + Vector2(0, float(p.get("grav", 0.0)) * delta)
		if p["kind"] == "smoke":
			p["vel"] *= 1.0 - 0.6 * delta
			p["size"] += 7.0 * delta
		p["pos"] = p["pos"] + p["vel"] * delta
		keep.append(p)
	_parts = keep
	_bolts = _bolts.filter(func(b):
		b["life"] += delta
		return b["life"] < b["max"])
	_rings = _rings.filter(func(r):
		r["life"] += delta
		return r["life"] < r["max"])
	queue_redraw()


func _bolt(a: Vector2, b: Vector2, col: Color, life := 0.12, width := 2.0, jag := 9.0) -> void:
	var pts := PackedVector2Array([_snap(a)])
	var n := clampi(int(a.distance_to(b) / 14.0), 3, 14)
	var nrm := (b - a).orthogonal().normalized()
	for i in range(1, n):
		pts.append(_snap(a.lerp(b, float(i) / n) + nrm * randf_range(-jag, jag)))
	pts.append(_snap(b))
	_bolts.append({"pts": pts, "life": 0.0, "max": life, "col": col, "width": width})


func _ion_arc(origin: Vector2, aim: float, half_c: float, reach: float) -> void:
	var ang := aim + randf_range(-half_c, half_c) * 0.85
	var dir := Vector2.from_angle(ang)
	var a := origin + dir * randf_range(28.0, reach * 0.78)
	var targets := run.enemies.filter(func(e): return not e.dead and (e.position + e.hit_offset).distance_to(a) < 165.0)
	var b: Vector2
	if not targets.is_empty():
		var e: Enemy = targets[randi() % targets.size()]
		b = e.position + e.hit_offset + Vector2(randf_range(-10, 10), randf_range(-14, 14))
	else:
		b = a + dir.rotated(randf_range(-1.1, 1.1)) * randf_range(24.0, 62.0)
	_bolt(a, b, Color(0.38, 0.86, 1.0), 0.11, 2.0, 8.0)


func reaction(pos: Vector2, id: String, col: Color, height: float) -> void:
	var big := clampf(height / 90.0, 0.8, 2.0)
	match id:
		"spatter":
			if not glow:
				for i in 10:
					_add({"kind": "glob", "pos": pos, "vel": Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(80, 200), "life": 0.0, "max": 0.5,
						"size": 4.0, "col": Color(0.85, 0.55, 0.2), "grav": 600.0})
		"breach":
			if glow:
				_rings.append({"pos": pos, "r0": 6.0, "r1": 46.0 * big, "life": 0.0, "max": 0.3, "col": Color(1.0, 0.98, 0.9), "width": 4.0})
				for i in 16:
					_add({"kind": "spark", "pos": pos, "vel": Vector2.from_angle(randf() * TAU) * randf_range(160, 380), "life": 0.0, "max": randf_range(0.15, 0.35),
						"size": 2.0, "col": Color(1.0, 0.95, 0.75)})
		"jolt":
			if glow:
				for i in 4:
					_bolt(pos + Vector2(0, -height * 0.5), pos + Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(30, 60) * big, Color(0.6, 0.9, 1.0), 0.18, 2.0, 8.0)
		"burnoff":
			if glow:
				for i in 14:
					_add({"kind": "flare", "pos": pos + Vector2(randf_range(-12, 12) * big, 0), "vel": Vector2(randf_range(-20, 20), randf_range(-300, -150)), "life": 0.0,
						"max": randf_range(0.32, 0.55), "size": 6.0 * big, "col": Color(0.95, 0.75, 0.25)})
		"flashover", "inferno":
			if glow:
				_rings.append({"pos": pos, "r0": 10.0, "r1": 76.0 * big, "life": 0.0, "max": 0.34, "col": col.lightened(0.4), "width": 8.0, "fill": false})
		"fallout":
			if glow:
				for i in 22:
					_add({"kind": "mote", "pos": pos, "vel": Vector2.from_angle(randf() * TAU) * randf_range(40, 120), "life": 0.0, "max": randf_range(1.0, 2.0),
						"size": 2.0, "col": Color(0.7, 1.0, 0.3), "grav": 40.0})
		"hot_oil":
			if glow:
				for i in 18:
					_add({"kind": "oil", "pos": pos, "vel": Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(100, 260), "life": 0.0, "max": randf_range(0.35, 0.6),
						"size": 2.0, "col": Color(1.0, 0.85, 0.4), "grav": 600.0})
		"shock":
			if glow:
				_rings.append({"pos": pos, "r0": 8.0, "r1": 68.0 * big, "life": 0.0, "max": 0.38, "col": Color(0.95, 0.97, 1.0), "width": 4.0})
				_rings.append({"pos": pos, "r0": 4.0, "r1": 50.0 * big, "life": 0.0, "max": 0.30, "col": Color(0.45, 0.85, 1.0), "width": 2.0})
		"tar":
			if not glow:
				for i in 6:
					_add({"kind": "smoke", "pos": pos + Vector2(randf_range(-14, 14), 0), "vel": Vector2(randf_range(-10, 10), randf_range(-30, -10)), "life": 0.0,
						"max": randf_range(1.2, 2.0), "size": 10.0 * big, "col": Color(0.06, 0.05, 0.02, 0.65)})
				for i in 6:
					_add({"kind": "glob", "pos": pos + Vector2(randf_range(-12, 12), 6), "vel": Vector2(0, randf_range(30, 80)), "life": 0.0, "max": 0.7,
						"size": 4.0, "col": Color(0.1, 0.08, 0.04), "grav": 120.0})


func reaction_link(a: Vector2, b: Vector2, id: String, _col: Color) -> void:
	match id:
		"arc":
			if glow:
				_bolt(a, b, Color(0.7, 1.0, 0.35), 0.25, 2.0, 12.0)
				_bolt(a, b, Color(0.85, 1.0, 0.6), 0.18, 2.0, 6.0)
		"spatter", "inferno":
			if not glow:
				for i in 5:
					var t := randf_range(0.35, 0.55)
					var v := (b - a) / t + Vector2(0, -0.5 * 600.0 * t)
					_add({"kind": "glob", "pos": a, "vel": v, "life": 0.0, "max": t, "size": 4.0,
						"col": Color(0.85, 0.55, 0.2) if id == "spatter" else Color(0.55, 0.8, 0.2), "grav": 600.0})


## Pixel-snapped disc (rows of 2px rects, matching FirePuffs pixel-art style).
func _disc_px(center: Vector2, r: float, col: Color) -> void:
	var c := _snap(center)
	var rr: float = maxf(GRID, floorf(r / GRID) * GRID)
	if rr <= GRID:
		draw_rect(Rect2(c, Vector2(GRID, GRID)), col)
		return
	var rows := int(rr / GRID)
	for j in range(-rows, rows + 1):
		var y := float(j) * GRID
		var half := sqrt(maxf(0.0, rr * rr - y * y))
		var w: float = floorf(half / GRID) * GRID
		if w > 0.0:
			draw_rect(Rect2(c.x - w, c.y + y, w * 2.0, GRID), col)


func _ring_px(center: Vector2, r: float, col: Color, thick := 2.0) -> void:
	var c := _snap(center)
	var steps := clampi(int(r * 0.5), 12, 32)
	var pts := PackedVector2Array()
	for i in steps + 1:
		var a := TAU * float(i) / float(steps)
		pts.append(_snap(c + Vector2.from_angle(a) * r))
	draw_polyline(pts, col, maxf(GRID, roundf(thick / GRID) * GRID))


func _draw() -> void:
	for p in _parts:
		var k: float = clampf(1.0 - float(p["life"]) / float(p["max"]), 0.0, 1.0)
		var c: Color = p["col"]
		var at := _snap(p["pos"])
		var sz: float = maxf(GRID, roundf(float(p["size"]) / GRID) * GRID)
		match String(p["kind"]):
			"smoke":
				var a_q: float = floorf(c.a * k * 4.0 + 0.5) / 4.0
				if a_q > 0.0:
					_disc_px(at, sz * 0.5, Color(c.r, c.g, c.b, a_q))
			"bubble":
				var br := sz * (0.8 + 0.5 * (1.0 - k))
				_ring_px(at, br, Color(c.r, c.g, c.b, c.a * k), GRID)
				if k < 0.18:
					_disc_px(at, br * 1.2, Color(0.95, 1.0, 0.45, 0.65))
			"glob":
				_disc_px(at, sz * 0.5, Color(c.r, c.g, c.b, 0.9 * k + 0.1))
			"spark", "oil":
				var tail := _snap((p["pos"] as Vector2) - (p["vel"] as Vector2) * 0.024)
				draw_line(at, tail if tail != at else at + Vector2(GRID, 0), Color(c.r, c.g, c.b, k), GRID)
			"mote":
				draw_rect(Rect2(at - Vector2(GRID, GRID) * 0.5, Vector2(sz + GRID, sz + GRID)), Color(c.r * 0.5, c.g * 0.8, c.b * 0.3, k * 0.32))
				draw_rect(Rect2(at, Vector2(sz, sz)), Color(c.r, c.g, c.b, k))
			_:
				_disc_px(at, sz * 0.5, Color(c.r, c.g, c.b, k))
	for b in _bolts:
		var k2: float = 1.0 - float(b["life"]) / float(b["max"])
		var c2: Color = b["col"]
		draw_polyline(b["pts"], Color(c2.r, c2.g, c2.b, k2 * 0.85), float(b["width"]) + 2.0)
		draw_polyline(b["pts"], Color(1, 1, 1, k2), GRID)
	for r in _rings:
		var k3: float = float(r["life"]) / float(r["max"])
		var rad: float = lerpf(float(r["r0"]), float(r["r1"]), sqrt(k3))
		var c3: Color = r["col"]
		_ring_px(r["pos"], rad, Color(c3.r, c3.g, c3.b, 1.0 - k3), float(r["width"]) * (1.0 - k3 * 0.5))
	for s in _seams:
		var fl := 0.5 + 0.5 * sin(_t * 30.0 + float(s[1]))
		var ca: Color = s[2]
		var cb: Color = s[3]
		draw_arc(_snap(s[0]), s[1], _t * 4.0, _t * 4.0 + PI, 16, Color(ca.r, ca.g, ca.b, 0.48 * fl), 2.0)
		draw_arc(_snap(s[0]), s[1], _t * 4.0 + PI, _t * 4.0 + TAU, 16, Color(cb.r, cb.g, cb.b, 0.48 * fl), 2.0)
