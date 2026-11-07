class_name FuelFx
extends Node2D
## v0.9.4: each fuel's signature in the fire, and every fuel reaction's look (claude/fire-flavour-
## spec.md), drawn over the live fire sim on LIVE HIGH and LIVE ULTRA (FireSim makes two of these:
## `glow` adds light, the other draws smoke and gel over it). Purely visual.
##
##   Lard       black smoke rolls off what it burns and hangs over the crowd
##   Thermite   a blinding white core down the stream (with the render shader's core)
##   Ion Gel    small blue arcs jump from the flame to what it touches
##   Napalm     bog-gas bubbles rise from what it burns and pop into little flares
##   Hooch      an afterburner jet: shock diamonds pulse down the stream
##   Rad Syrup  fallout motes drift down and linger (the flame itself sinks: its recipe)
##   Fryer Oil  hot oil pops and spatters off the stream and what it burns
## Before a reaction: a mutant that would react to the fuel you're firing now flickers with a seam
## of both fuels' colours. A reaction: its own burst (see reaction()).

const MAX_PARTS := 420
const FUELS_FX := ["fuel_lard", "fuel_thermite", "fuel_ion", "fuel_napalm", "fuel_hooch", "fuel_rad", "fuel_fryer"]

var run: RunController
var glow := false                    # the additive layer (light) or the plain one (smoke, gel)
var sim: FireSim
var _parts: Array = []               # {kind, pos, vel, life, max, size, col, ...}
var _bolts: Array = []               # {pts: PackedVector2Array, life, col, width}
var _rings: Array = []               # {pos, r0, r1, life, max, col, width}
var _t := 0.0
var _emit := {}                      # emitter id -> accumulated time
var _seams: Array = []               # [pos, radius, col_a, col_b] for this frame
var _fuels: Array = []               # tank key -> fuel id
var _jet := {}                       # this frame's stream, for _draw: {fuel, origin, dir} while firing


func setup(r: RunController, s: FireSim, is_glow: bool) -> void:
	run = r
	sim = s
	glow = is_glow
	z_index = 7 if glow else 6
	if glow:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m
	for prof in run.lo["tanks"]:
		_fuels.append(String(prof.get("fuel", "")))


func _col(key: int) -> Color:
	return Color(run.lo["tanks"][key]["color"]) if key >= 0 and key < run.lo["tanks"].size() else Color.WHITE


func _fuel(key: int) -> String:
	return String(_fuels[key]) if key >= 0 and key < _fuels.size() else ""


func _key_of(fid: String) -> int:
	return _fuels.find(fid)


func _add(p: Dictionary) -> void:
	if _parts.size() < MAX_PARTS:
		_parts.append(p)


func _rate(id: String, per_s: float, delta: float) -> int:
	var acc := float(_emit.get(id, 0.0)) + per_s * delta
	var n := int(acc)
	_emit[id] = acc - n
	return n


func _process(delta: float) -> void:
	if run == null or run.player == null:
		return
	_t += delta
	var th = run.player.thrower
	var firing: bool = th.firing and run.state <= RunController.State.EXTRACTING
	var fa := _fuel(th.active)
	var origin := run.player.muzzle_position()
	var aim := run.player.aim_radians()
	var reach := float(run.lo["range"])
	var dir := Vector2.from_angle(aim)
	_seams.clear()
	_jet = {"fuel": fa, "origin": origin, "dir": dir} if firing else {}
	if glow:
		# --- the stream's own signatures
		if firing and fa == "fuel_ion":
			for i in _rate("ion_arc", 40.0, delta):
				_ion_arc(origin, dir, reach)
		if firing and fa == "fuel_thermite":
			for i in _rate("thermite_core", 70.0, delta):
				var d := randf_range(10.0, reach * 0.55)
				_add({"kind": "spark", "pos": origin + dir * d + dir.orthogonal() * randf_range(-3.0, 3.0), "vel": dir.rotated(randf_range(-0.6, 0.6)) * randf_range(120.0, 320.0),
					"life": 0.0, "max": randf_range(0.12, 0.3), "size": randf_range(1.5, 3.0), "col": Color(1.0, 0.97, 0.9)})
		if firing and fa == "fuel_fryer":
			for i in _rate("fryer_pop", 40.0, delta):
				var d2 := randf_range(30.0, reach * 0.8)
				var p := origin + dir * d2 + dir.orthogonal() * randf_range(-14.0, 14.0)
				_add({"kind": "oil", "pos": p, "vel": Vector2(randf_range(-90, 90), randf_range(-190, -60)), "life": 0.0, "max": randf_range(0.35, 0.6),
					"size": randf_range(1.5, 3.0), "col": Color(1.0, 0.82, 0.35), "grav": 520.0})
		if firing and fa == "fuel_rad":
			for i in _rate("rad_mote", 30.0, delta):
				var d3 := randf_range(20.0, reach * 0.9)
				_add({"kind": "mote", "pos": origin + dir * d3 + Vector2(randf_range(-12, 12), randf_range(-12, 12)), "vel": Vector2(randf_range(-12, 12), randf_range(14, 36)),
					"life": 0.0, "max": randf_range(1.6, 2.8), "size": randf_range(1.5, 2.6), "col": Color(0.7, 1.0, 0.3)})
	# --- what burns: per mutant, by the fuels on it
	var akey: int = th.active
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
				for i in _rate("lard_smoke_%d" % e.get_instance_id(), 5.0 * big, delta):
					_add({"kind": "smoke", "pos": c + Vector2(randf_range(-10, 10), -e.height * 0.3), "vel": Vector2(randf_range(-14, 14), randf_range(-46, -24)),
						"life": 0.0, "max": randf_range(1.8, 2.8), "size": randf_range(12.0, 20.0) * big, "col": Color(0.05, 0.04, 0.035, 0.55)})
			if on.has("fuel_napalm"):
				for i in _rate("bubble_%d" % e.get_instance_id(), 4.0 * big, delta):
					_add({"kind": "bubble", "pos": c + Vector2(randf_range(-e.radius, e.radius) * 0.6, randf_range(-10, 16)), "vel": Vector2(randf_range(-8, 8), randf_range(-40, -22)),
						"life": 0.0, "max": randf_range(0.6, 1.1), "size": randf_range(3.0, 6.0), "col": Color(0.55, 0.8, 0.2, 0.85)})
		else:
			if on.has("fuel_rad"):
				for i in _rate("rad_%d" % e.get_instance_id(), 3.0, delta):
					_add({"kind": "mote", "pos": c + Vector2(randf_range(-16, 16), randf_range(-20, 10)), "vel": Vector2(randf_range(-10, 10), randf_range(10, 26)),
						"life": 0.0, "max": randf_range(1.4, 2.4), "size": randf_range(1.4, 2.4), "col": Color(0.7, 1.0, 0.3)})
			if on.has("fuel_fryer"):
				for i in _rate("fry_%d" % e.get_instance_id(), 6.0, delta):
					_add({"kind": "oil", "pos": c + Vector2(randf_range(-14, 14), randf_range(-16, 8)), "vel": Vector2(randf_range(-80, 80), randf_range(-160, -50)), "life": 0.0,
						"max": randf_range(0.3, 0.5), "size": randf_range(1.4, 2.6), "col": Color(1.0, 0.82, 0.35), "grav": 520.0})
			# the seam: the fuel you're firing would set off a reaction here
			var af := _fuel(akey)
			if Balance.TUNE_REACTIONS > 0.0 and af != "" and e.last_fuel != "" and e.last_fuel != af:
				for f in on:
					if f != af and f != "":
						_seams.append([c, e.radius * 0.9 + 6.0, Color(run.lo["tanks"][on[f]]["color"]), _col(akey)])
						break
	# --- move and age everything
	var keep := []
	for p in _parts:
		p["life"] += delta
		if p["life"] >= p["max"]:
			if p["kind"] == "bubble" and glow == false and sim:
				pass
			continue
		p["vel"] = p["vel"] + Vector2(0, float(p.get("grav", 0.0)) * delta)
		if p["kind"] == "smoke":
			p["vel"] *= 1.0 - 0.6 * delta
			p["size"] += 9.0 * delta
		p["pos"] = p["pos"] + p["vel"] * delta
		keep.append(p)
	_parts = keep
	var kb := []
	for b in _bolts:
		b["life"] += delta
		if b["life"] < b["max"]:
			kb.append(b)
	_bolts = kb
	var kr := []
	for r in _rings:
		r["life"] += delta
		if r["life"] < r["max"]:
			kr.append(r)
	_rings = kr
	queue_redraw()


## A jagged bolt from a to b.
func _bolt(a: Vector2, b: Vector2, col: Color, life := 0.12, width := 2.0, jag := 9.0) -> void:
	var pts := PackedVector2Array([a])
	var n := clampi(int(a.distance_to(b) / 14.0), 3, 14)
	var nrm := (b - a).orthogonal().normalized()
	for i in range(1, n):
		pts.append(a.lerp(b, float(i) / n) + nrm * randf_range(-jag, jag))
	pts.append(b)
	_bolts.append({"pts": pts, "life": 0.0, "max": life, "col": col, "width": width})


func _ion_arc(origin: Vector2, dir: Vector2, reach: float) -> void:
	var a := origin + dir * randf_range(30.0, reach * 0.7)
	var targets := run.enemies.filter(func(e): return not e.dead and (e.position + e.hit_offset).distance_to(a) < 170.0)
	var b: Vector2
	if not targets.is_empty():
		var e: Enemy = targets[randi() % targets.size()]
		b = e.position + e.hit_offset + Vector2(randf_range(-10, 10), randf_range(-14, 14))
	else:
		b = a + dir.rotated(randf_range(-1.0, 1.0)) * randf_range(30.0, 70.0)
	_bolt(a, b, Color(0.4, 0.8, 1.0), 0.12, 3.0, 9.0)


## v0.9.4: a reaction's look. `pos` the mutant (its middle), `col` the reacting fuel's colour.
func reaction(pos: Vector2, id: String, col: Color, height: float) -> void:
	var big := clampf(height / 90.0, 0.8, 2.0)
	match id:
		"spatter":
			if not glow:
				for i in 10:
					_add({"kind": "glob", "pos": pos, "vel": Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(80, 200), "life": 0.0, "max": 0.5,
						"size": randf_range(2.5, 4.5), "col": Color(0.85, 0.55, 0.2), "grav": 600.0})
		"breach":
			if glow:
				_rings.append({"pos": pos, "r0": 6.0, "r1": 46.0 * big, "life": 0.0, "max": 0.3, "col": Color(1.0, 0.98, 0.9), "width": 5.0})
				for i in 16:
					_add({"kind": "spark", "pos": pos, "vel": Vector2.from_angle(randf() * TAU) * randf_range(160, 380), "life": 0.0, "max": randf_range(0.15, 0.35),
						"size": 2.5, "col": Color(1.0, 0.95, 0.75)})
		"jolt":
			if glow:
				for i in 4:
					_bolt(pos + Vector2(0, -height * 0.5), pos + Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(30, 60) * big, Color(0.6, 0.9, 1.0), 0.18, 2.5, 8.0)
		"burnoff":
			if glow:
				for i in 18:
					_add({"kind": "flare", "pos": pos + Vector2(randf_range(-12, 12) * big, 0), "vel": Vector2(randf_range(-20, 20), randf_range(-320, -160)), "life": 0.0,
						"max": randf_range(0.35, 0.6), "size": randf_range(5, 9) * big, "col": Color(0.95, 0.75, 0.25)})
		"flashover", "inferno":
			if glow:
				_rings.append({"pos": pos, "r0": 10.0, "r1": 80.0 * big, "life": 0.0, "max": 0.35, "col": col.lightened(0.4), "width": 12.0, "fill": true})
		"fallout":
			if glow:
				for i in 24:
					_add({"kind": "mote", "pos": pos, "vel": Vector2.from_angle(randf() * TAU) * randf_range(40, 120), "life": 0.0, "max": randf_range(1.0, 2.0),
						"size": randf_range(1.6, 2.8), "col": Color(0.7, 1.0, 0.3), "grav": 40.0})
		"hot_oil":
			if glow:
				for i in 18:
					_add({"kind": "oil", "pos": pos, "vel": Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(100, 260), "life": 0.0, "max": randf_range(0.35, 0.6),
						"size": randf_range(2.0, 3.2), "col": Color(1.0, 0.85, 0.4), "grav": 600.0})
		"shock":
			if glow:
				_rings.append({"pos": pos, "r0": 8.0, "r1": 70.0 * big, "life": 0.0, "max": 0.4, "col": Color(0.95, 0.97, 1.0), "width": 6.0})
				_rings.append({"pos": pos, "r0": 4.0, "r1": 52.0 * big, "life": 0.0, "max": 0.32, "col": Color(0.45, 0.85, 1.0), "width": 4.0})
		"tar":
			if not glow:
				for i in 8:
					_add({"kind": "smoke", "pos": pos + Vector2(randf_range(-14, 14), 0), "vel": Vector2(randf_range(-10, 10), randf_range(-30, -10)), "life": 0.0,
						"max": randf_range(1.2, 2.0), "size": randf_range(10, 16) * big, "col": Color(0.06, 0.05, 0.02, 0.7)})
				for i in 6:
					_add({"kind": "glob", "pos": pos + Vector2(randf_range(-12, 12), 6), "vel": Vector2(0, randf_range(30, 80)), "life": 0.0, "max": 0.7,
						"size": randf_range(3, 5), "col": Color(0.1, 0.08, 0.04), "grav": 120.0})
		"arc":
			pass


## v0.9.4: a reaction that carries something from a to b.
func reaction_link(a: Vector2, b: Vector2, id: String, col: Color) -> void:
	match id:
		"arc":
			if glow:
				_bolt(a, b, Color(0.7, 1.0, 0.35), 0.25, 3.0, 12.0)
				_bolt(a, b, Color(0.85, 1.0, 0.6), 0.18, 1.5, 6.0)
		"spatter", "inferno":
			if not glow:
				for i in 5:
					var t := randf_range(0.35, 0.55)
					var v := (b - a) / t + Vector2(0, -0.5 * 600.0 * t)
					_add({"kind": "glob", "pos": a, "vel": v, "life": 0.0, "max": t, "size": randf_range(3, 5),
						"col": Color(0.85, 0.55, 0.2) if id == "spatter" else Color(0.55, 0.8, 0.2), "grav": 600.0})


func _draw() -> void:
	for p in _parts:
		var k: float = clampf(1.0 - float(p["life"]) / float(p["max"]), 0.0, 1.0)
		var c: Color = p["col"]
		match String(p["kind"]):
			"smoke":
				draw_circle(p["pos"], p["size"], Color(c.r, c.g, c.b, c.a * k))
			"bubble":
				var r: float = p["size"] * (1.0 + 0.4 * (1.0 - k))
				draw_arc(p["pos"], r, 0.0, TAU, 12, Color(c.r, c.g, c.b, c.a * k), 1.5)
				if k < 0.15:                     # it pops into a little flare
					draw_circle(p["pos"], r * 1.6, Color(1.0, 0.75, 0.25, 0.5))
			"glob":
				draw_circle(p["pos"], p["size"], Color(c.r, c.g, c.b, 0.9 * k + 0.1))
			"spark", "oil":
				draw_line(p["pos"], p["pos"] - (p["vel"] as Vector2) * 0.02, Color(c.r, c.g, c.b, k), p["size"])
			_:
				draw_circle(p["pos"], p["size"], Color(c.r, c.g, c.b, k))
	for b in _bolts:
		var k2: float = 1.0 - float(b["life"]) / float(b["max"])
		var c2: Color = b["col"]
		draw_polyline(b["pts"], Color(c2.r, c2.g, c2.b, k2), float(b["width"]) + 2.0)
		draw_polyline(b["pts"], Color(1, 1, 1, k2), maxf(1.0, float(b["width"]) * 0.5))
	for r in _rings:
		var k3: float = float(r["life"]) / float(r["max"])
		var rad: float = lerpf(float(r["r0"]), float(r["r1"]), sqrt(k3))
		var c3: Color = r["col"]
		if bool(r.get("fill", false)):
			draw_circle(r["pos"], rad, Color(c3.r, c3.g, c3.b, 0.55 * (1.0 - k3)))
		draw_arc(r["pos"], rad, 0.0, TAU, 32, Color(c3.r, c3.g, c3.b, 1.0 - k3), float(r["width"]) * (1.0 - k3 * 0.6))
	# Hooch: the afterburner's shock diamonds (drawn plain, not added: the jet is white-hot there)
	if not glow and String(_jet.get("fuel", "")) == "fuel_hooch":
		var o: Vector2 = _jet["origin"]
		var d: Vector2 = _jet["dir"]
		var nrm := d.orthogonal()
		var pulse := 0.75 + 0.25 * sin(_t * 40.0)
		for i in 6:
			var cpos := o + d * (26.0 + i * 30.0)
			var w := (16.0 - i * 2.0) * pulse
			var l := 13.0 - i
			var a := 0.95 - i * 0.13
			draw_colored_polygon(PackedVector2Array([cpos - d * l, cpos + nrm * w * 0.5, cpos + d * l, cpos - nrm * w * 0.5]), Color(1.0, 0.72, 0.3, a))
			draw_colored_polygon(PackedVector2Array([cpos - d * l * 0.5, cpos + nrm * w * 0.22, cpos + d * l * 0.5, cpos - nrm * w * 0.22]), Color(1.0, 1.0, 0.9, a))
	# the seams: a reaction waits here
	for s in _seams:
		var fl := 0.5 + 0.5 * sin(_t * 30.0 + float(s[1]))
		var ca: Color = s[2]
		var cb: Color = s[3]
		draw_arc(s[0], s[1], _t * 4.0, _t * 4.0 + PI, 20, Color(ca.r, ca.g, ca.b, 0.45 * fl), 2.0)
		draw_arc(s[0], s[1], _t * 4.0 + PI, _t * 4.0 + TAU, 20, Color(cb.r, cb.g, cb.b, 0.45 * fl), 2.0)
