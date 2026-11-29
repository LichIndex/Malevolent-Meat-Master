class_name FuelFx
extends Node2D
## Per-fuel pixel-art particle signatures, 42-pair reaction pop overlays, and universal neighbour links,
## drawn on the 2 px Crunch-Ink grid (`glow` = additive light layer, `!glow` = smoke/tar/gel layer).
## Also supports `sim == null` in CLASSIC mode (`quality == 0`) for lightweight pixel reaction pops & links!

const MAX_PARTS := 460
const GRID := 2.0

var run: RunController
var glow := false
var sim: FireSim
var _parts: Array = []               # {kind, pos, vel, life, max, size, col, grav}
var _bolts: Array = []               # {pts: PackedVector2Array, life, max, col, width}
var _rings: Array = []               # {pos, r0, r1, life, max, col, width, fill}
var _slashes: Array = []             # {a, b, life, max, col, width} (X-shatter, weld bars, shaped lances)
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


func _scaled_count(base_n: int, scale_k: float) -> int:
	return maxi(1, int(roundf(float(base_n) * scale_k)))


func _process(delta: float) -> void:
	if not is_instance_valid(run) or run.player == null:
		return
	_t += delta
	_seams.clear()
	if is_instance_valid(sim):
		_process_live_stream_fx(delta)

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
	_slashes = _slashes.filter(func(s):
		s["life"] += delta
		return s["life"] < s["max"])
	queue_redraw()


func _process_live_stream_fx(delta: float) -> void:
	var th: Flamethrower = run.player.thrower
	var firing: bool = th.firing and run.state <= RunController.State.EXTRACTING
	var fa := _fuel(th.active)
	var origin := run.player.muzzle_position()
	var aim := run.player.aim_radians()
	var reach := float(run.lo["range"])
	var half_c := deg_to_rad(minf(th.cone_deg, 140.0)) * 0.5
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


func _bolt(a: Vector2, b: Vector2, col: Color, life := 0.14, width := 2.0, jag := 9.0) -> void:
	var pts := PackedVector2Array([_snap(a)])
	var n := clampi(int(a.distance_to(b) / 14.0), 3, 14)
	var nrm := (b - a).orthogonal().normalized() if a.distance_to(b) > 0.1 else Vector2.UP
	for i in range(1, n):
		pts.append(_snap(a.lerp(b, float(i) / n) + nrm * randf_range(-jag, jag)))
	pts.append(_snap(b))
	_bolts.append({"pts": pts, "life": 0.0, "max": life, "col": col, "width": width})


func _slash(a: Vector2, b: Vector2, col: Color, life := 0.28, width := 4.0) -> void:
	_slashes.append({"a": _snap(a), "b": _snap(b), "life": 0.0, "max": life, "col": col, "width": width})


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


## Backwards-compatible entry point (forwards into the composable 42-pair Stage 3 renderer).
func reaction(pos: Vector2, id: String, col: Color, height: float) -> void:
	var spec := ReactionVisualDB.pair_spec(id, "", "", id)
	spec["col_b"] = col
	reaction_pair(pos, spec, height, Vector2.RIGHT, 1.0)


## Stage 3: Composable 7 Pop Engines + 42 Bespoke Pair Twists with `< 0.35 s` Crowd-Cascade Throttling.
func reaction_pair(pos: Vector2, spec: Dictionary, height: float, aim_dir := Vector2.RIGHT, scale_k := 1.0) -> void:
	var big := clampf(height / 90.0, 0.8, 2.0) * (0.78 + 0.22 * scale_k)
	var col_a: Color = spec.get("col_a", Color.WHITE)
	var col_b: Color = spec.get("col_b", Color.WHITE)
	var dual := col_a.lerp(col_b, 0.55)
	var eng := int(spec.get("pop_engine", 2))
	var twist := String(spec.get("twist", ""))
	var fw := aim_dir.normalized() if aim_dir.length() > 0.01 else Vector2.RIGHT

	# 1. Base Pop Engine Layer (keyed by landing fuel `fb`: 1..7)
	match eng:
		1: # Spatter (> Lard): dual-tinted burning grease globs
			if not glow:
				for i in _scaled_count(10, scale_k):
					var c_g := col_b if i % 2 == 0 else col_a
					_add({"kind": "glob", "pos": pos, "vel": Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(90, 220),
						"life": 0.0, "max": 0.52, "size": 4.0, "col": c_g, "grav": 580.0})
			elif scale_k > 0.5:
				_rings.append({"pos": pos, "r0": 6.0, "r1": 36.0 * big, "life": 0.0, "max": 0.24, "col": dual.lightened(0.25), "width": 2.0})
		2: # Gel Eruption (> Napalm): erupting dual-colored viscoelastic ropes & blisters
			if glow:
				for i in _scaled_count(13, scale_k):
					var c_n := col_b if i % 3 != 0 else col_a.lightened(0.2)
					_add({"kind": "flare", "pos": pos + Vector2(randf_range(-14, 14) * big, 4), "vel": Vector2(randf_range(-34, 34), randf_range(-290, -130)),
						"life": 0.0, "max": randf_range(0.32, 0.56), "size": 6.0 * big, "col": c_n, "grav": 180.0})
			else:
				for i in _scaled_count(6, scale_k):
					_add({"kind": "bubble", "pos": pos + Vector2(randf_range(-18, 18) * big, randf_range(-6, 12)),
						"vel": Vector2(randf_range(-16, 16), randf_range(-48, -18)), "life": 0.0, "max": 0.65, "size": 5.0, "col": col_b})
		3: # Slag Blast (> Thermite): blinding molten-iron burst + ballistic slag shower
			if glow:
				_rings.append({"pos": pos, "r0": 6.0, "r1": 48.0 * big, "life": 0.0, "max": 0.28, "col": Color(1.0, 0.96, 0.86), "width": 4.0 * scale_k})
				for i in _scaled_count(16, scale_k):
					var c_t := Color(1.0, 0.95, 0.78) if i % 2 == 0 else col_a.lightened(0.25)
					_add({"kind": "spark", "pos": pos, "vel": Vector2.from_angle(randf() * TAU) * randf_range(170, 410),
						"life": 0.0, "max": randf_range(0.16, 0.36), "size": 2.0, "col": c_t, "grav": 260.0})
		4: # Arc Jolt (> Ion): snapping high-voltage corona forks + EMP ring
			if glow:
				_rings.append({"pos": pos, "r0": 6.0, "r1": 52.0 * big, "life": 0.0, "max": 0.24, "col": col_b.lightened(0.3), "width": 2.0})
				for i in _scaled_count(5, scale_k):
					var b_col := col_b if i % 2 == 0 else col_a.lightened(0.3)
					_bolt(pos + Vector2(0, -height * 0.25), pos + Vector2.from_angle(randf() * TAU) * randf_range(34, 68) * big, b_col, 0.18, 2.0, 9.0)
		5: # Flashover (> Hooch): crisp supersonic shockwave halo + dual-tinted inner ring
			if glow:
				_rings.append({"pos": pos, "r0": 10.0, "r1": 80.0 * big, "life": 0.0, "max": 0.32, "col": col_b.lightened(0.42), "width": 6.0 * scale_k})
				_rings.append({"pos": pos, "r0": 6.0, "r1": 56.0 * big, "life": 0.0, "max": 0.26, "col": col_a.lightened(0.28), "width": 2.0})
		6: # Fallout Pulse (> Rad): stepped Geiger fallout ring + Cherenkov mote cloud
			if glow:
				_rings.append({"pos": pos, "r0": 8.0, "r1": 58.0 * big, "life": 0.0, "max": 0.36, "col": col_b, "width": 2.0})
				for i in _scaled_count(18, scale_k):
					var m_c := col_b if i % 3 != 0 else col_a.lightened(0.25)
					_add({"kind": "mote", "pos": pos, "vel": Vector2.from_angle(randf() * TAU) * randf_range(42, 130),
						"life": 0.0, "max": randf_range(0.95, 1.8), "size": 2.0, "col": m_c, "grav": 36.0})
		7: # Boil-Over (> Fryer): frothy scalding oil fountain
			if glow:
				for i in _scaled_count(18, scale_k):
					var o_c := col_b.lightened(0.2) if i % 2 == 0 else col_a.lightened(0.2)
					_add({"kind": "oil", "pos": pos, "vel": Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(110, 280),
						"life": 0.0, "max": randf_range(0.32, 0.58), "size": 2.0, "col": o_c, "grav": 580.0})

	# 2. Layer 3 Bespoke Twist Accent (distinct per ordered pair across all 42 reactions!)
	match twist:
		"tar_bind": # Lard > Napalm (TAR!)
			if not glow:
				for i in _scaled_count(7, scale_k):
					_add({"kind": "smoke", "pos": pos + Vector2(randf_range(-16, 16), 4), "vel": Vector2(randf_range(-12, 12), randf_range(-34, -12)),
						"life": 0.0, "max": 1.3, "size": 10.0 * big, "col": Color(0.06, 0.07, 0.02, 0.68)})
		"anvil_sear": # Lard > Thermite (SEAR!)
			if glow:
				_slash(pos + Vector2(0, -56.0 * big), pos + Vector2(0, 18.0 * big), Color(1.0, 0.92, 0.68), 0.28, 6.0)
		"ground_arc": # Lard > Ion (LIVE WIRE!)
			if glow:
				for sgn in [-1.0, 1.0]:
					_bolt(pos + Vector2(0, 16), pos + Vector2(sgn * 62.0 * big, 18), Color(1.0, 0.82, 0.30), 0.22, 2.0, 6.0)
		"kitchen_plume": # Lard > Hooch (CHIP-PAN!)
			if glow:
				for i in _scaled_count(10, scale_k):
					_add({"kind": "flare", "pos": pos + Vector2(randf_range(-18, 18), 0), "vel": Vector2(randf_range(-30, 30), randf_range(-340, -180)),
						"life": 0.0, "max": 0.42, "size": 7.0 * big, "col": Color(1.0, 0.78, 0.28)})
		"age_surge", "geiger_spike", "rancid_boil": # Marrow / Spiked / Rancid Glow: inward+outward clockwork age rings!
			if glow:
				_rings.append({"pos": pos, "r0": 48.0 * big, "r1": 8.0, "life": 0.0, "max": 0.28, "col": col_a.lightened(0.35), "width": 2.0})
		"twin_boil": # Lard > Fryer (DOUBLE DIP!)
			if glow:
				_rings.append({"pos": pos, "r0": 6.0, "r1": 44.0 * big, "life": 0.0, "max": 0.24, "col": col_b, "width": 4.0})
				_rings.append({"pos": pos, "r0": 14.0, "r1": 64.0 * big, "life": 0.0, "max": 0.34, "col": col_a, "width": 2.0})
		"weld_seam", "twin_weld": # Napalm > Thermite (WELD!) & Ion > Thermite (ARC WELD!)
			if glow:
				_slash(pos + Vector2(-38.0 * big, 0), pos + Vector2(38.0 * big, 0), Color(1.0, 0.98, 0.86), 0.32, 6.0)
				if twist == "twin_weld":
					_bolt(pos + Vector2(-42.0 * big, -26.0 * big), pos, col_a.lightened(0.3), 0.24, 2.0, 7.0)
					_bolt(pos + Vector2(42.0 * big, -26.0 * big), pos, col_a.lightened(0.3), 0.24, 2.0, 7.0)
		"plasma_orb": # Napalm > Ion (BALL LIGHTNING!)
			if glow:
				_rings.append({"pos": pos + Vector2(0, -14), "r0": 14.0 * big, "r1": 22.0 * big, "life": 0.0, "max": 0.36, "col": Color(0.75, 1.0, 0.65), "width": 6.0})
		"firestorm": # Napalm > Hooch (INFERNO!)
			if glow:
				for i in _scaled_count(8, scale_k):
					var va := TAU * float(i) / 8.0
					_add({"kind": "flare", "pos": pos + Vector2.from_angle(va) * 18.0, "vel": Vector2.from_angle(va + 0.9) * 210.0,
						"life": 0.0, "max": 0.38, "size": 6.0, "col": col_a.lightened(0.25)})
		"x_shatter", "demon_core": # Thermite > Ion (THERMAL SHOCK!) & Rad > Thermite (MELTDOWN CORE!)
			if glow:
				var span := 46.0 * big
				_slash(pos + Vector2(-span, -span), pos + Vector2(span, span), col_a.lightened(0.35), 0.32, 4.0)
				_slash(pos + Vector2(-span, span), pos + Vector2(span, -span), col_b.lightened(0.35), 0.32, 4.0)
		"shaped_charge", "cutting_lance": # Thermite > Hooch (BREACHING CHARGE!) & Hooch > Thermite (BLOWTORCH!)
			if glow:
				var tip := pos + fw * (115.0 * big)
				_slash(pos - fw * 12.0, tip, Color(1.0, 0.98, 0.90), 0.28, 6.0)
				_slash(pos, pos + fw.rotated(0.32) * (76.0 * big), col_a.lightened(0.25), 0.24, 2.0)
				_slash(pos, pos + fw.rotated(-0.32) * (76.0 * big), col_b.lightened(0.25), 0.24, 2.0)
				for i in _scaled_count(12, scale_k):
					var sd_c := fw.rotated(randf_range(-0.28, 0.28))
					_add({"kind": "spark", "pos": pos + fw * 10.0, "vel": sd_c * randf_range(340, 680),
						"life": 0.0, "max": randf_range(0.16, 0.30), "size": 2.0, "col": Color(1.0, 0.96, 0.82)})
		"steam_quench", "oil_temper": # Quench & Temper Oil
			if not glow:
				for i in _scaled_count(8, scale_k):
					var st_c := Color(0.86, 0.90, 0.95, 0.52) if twist == "steam_quench" else Color(0.12, 0.10, 0.08, 0.58)
					_add({"kind": "smoke", "pos": pos + Vector2(randf_range(-16, 16), 0), "vel": Vector2(randf_range(-24, 24), randf_range(-95, -45)),
						"life": 0.0, "max": 0.85, "size": 9.0 * big, "col": st_c})
		"plasma_dome", "stun_nova": # Plasma Gel & Vapour Arc
			if glow:
				_rings.append({"pos": pos, "r0": 14.0, "r1": 96.0 * big, "life": 0.0, "max": 0.34, "col": dual.lightened(0.35), "width": 4.0})
		"flambe_sheet", "wok_hei": # Flambé & Flash-Fry
			if glow:
				_slash(pos + Vector2(-64.0 * big, 8), pos + Vector2(64.0 * big, 8), col_b.lightened(0.35), 0.28, 6.0)
				_slash(pos + Vector2(-48.0 * big, -8), pos + Vector2(48.0 * big, -8), col_a.lightened(0.30), 0.24, 4.0)
		"dirty_bomb": # Rad > Hooch (DIRTY FLASH!)
			if not glow:
				for i in _scaled_count(7, scale_k):
					_add({"kind": "smoke", "pos": pos + Vector2(randf_range(-20, 20), -8), "vel": Vector2(randf_range(-22, 22), randf_range(-75, -30)),
						"life": 0.0, "max": 1.15, "size": 11.0 * big, "col": Color(0.08, 0.12, 0.04, 0.62)})


## Backwards-compatible link entry point.
func reaction_link(a: Vector2, b: Vector2, id: String, col: Color) -> void:
	reaction_link_spec(a, b, id, col, col.lightened(0.3))


## Stage 3: Universal Neighbour Link Renderer across all jumping, arcing, splashing, and chaining pairs!
func reaction_link_spec(a: Vector2, b: Vector2, link_kind: String, col_a: Color, col_b: Color) -> void:
	match link_kind:
		"ground_bolt": # Live Wire: ground-hugging amber + cyan grease lightning!
			if glow:
				var ga := a + Vector2(0, 18)
				var gb := b + Vector2(0, 18)
				_bolt(ga, gb, col_b.lightened(0.25), 0.24, 2.0, 7.0)
				_bolt(ga, gb, col_a.lightened(0.20), 0.18, 2.0, 4.0)
		"orb_bolt", "arc", "bolt": # Ball Lightning, Isotope Arc, Ionized, Arc Flash, Vapour Arc, Chain
			if glow:
				_bolt(a, b, col_b.lightened(0.25), 0.24, 2.0, 11.0)
				_bolt(a, b, col_a.lightened(0.35), 0.17, 2.0, 5.0)
		"lance":
			if glow:
				_slash(a, b, col_b.lightened(0.35), 0.20, 4.0)
		"spark_glob", "blue_glob", "rad_glob":
			if not glow:
				for i in 4:
					var t_f := randf_range(0.30, 0.48)
					var v_f := (b - a) / t_f + Vector2(0, -0.5 * 560.0 * t_f)
					_add({"kind": "glob", "pos": a, "vel": v_f, "life": 0.0, "max": t_f, "size": 4.0, "col": col_b, "grav": 560.0})
			else:
				_bolt(a, a.lerp(b, 0.65), col_a.lightened(0.3), 0.16, 2.0, 6.0)
		"oil", "napalm_oil", "spark_oil":
			if glow:
				for i in 5:
					var t_o := randf_range(0.26, 0.42)
					var v_o := (b - a) / t_o + Vector2(randf_range(-18, 18), -0.5 * 540.0 * t_o)
					_add({"kind": "oil", "pos": a, "vel": v_o, "life": 0.0, "max": t_o, "size": 2.0, "col": col_b.lightened(0.25), "grav": 540.0})
				if link_kind == "spark_oil":
					_bolt(a, b, col_a.lightened(0.3), 0.15, 2.0, 8.0)
		"flambe", "inferno", "flare":
			if glow:
				for i in 5:
					var frac := float(i + 1) / 5.0
					_add({"kind": "flare", "pos": a.lerp(b, frac * 0.35), "vel": (b - a) * 2.2 + Vector2(0, -45),
						"life": 0.0, "max": 0.28, "size": 5.0, "col": col_b.lerp(col_a, 0.4)})
		_: # "spatter", "glob", "mote", "spark"
			if not glow:
				for i in 5:
					var t := randf_range(0.34, 0.52)
					var v := (b - a) / t + Vector2(0, -0.5 * 600.0 * t)
					_add({"kind": "glob", "pos": a, "vel": v, "life": 0.0, "max": t, "size": 4.0,
						"col": col_a.lerp(col_b, 0.5), "grav": 600.0})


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
	for s in _slashes:
		var ks: float = 1.0 - float(s["life"]) / float(s["max"])
		var cs: Color = s["col"]
		var w_s: float = maxf(GRID, roundf(float(s["width"]) * ks / GRID) * GRID)
		draw_line(s["a"], s["b"], Color(cs.r, cs.g, cs.b, ks * 0.90), w_s + GRID)
		draw_line(s["a"], s["b"], Color(1.0, 0.99, 0.92, ks), GRID)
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
