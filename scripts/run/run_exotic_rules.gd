class_name RunExoticRules
extends RefCounted
## Fuel-character exotic rules (`x_*` mechanics on `run.lo["tanks"][i]["behaviors"]`).
## Exotics whose rules live in `RunArchRules` or `EffectMechanics` carry `x_arch` as a table marker only.

var run                               # RunController
var any := false
var keys := {}                        # mechanic -> [tank indexes that carry it]
var counts := {}                      # what went off this run (the lab reads it)
var negated := 0
var fired := {}                       # tank -> units fired
var _sec := 0.0                       # once-a-second rules
var _glob_units := 0
var _glob_t := 0.0
var _pulse_units := 0
var _pulse_t := 0.0
var _rvent_cd := 0.0
var _season := 0
var _units_override := 0
var _stun_volley := 0.0
var _stun_skip := {}
var _slip_flip := false
var _kick_rest := {}                  # mutant instance id -> when a kick last stunned it
var _kick_units := 0
var _kick_now := false
var _storm_t := 0.0
var _field_t := 0.0
var _auto_t := 0.0
var _gout_t := 0.0


func _init(r) -> void:
	run = r
	var tanks: Array = run.lo.get("tanks", [])
	for i in tanks.size():
		for k in tanks[i].get("behaviors", {}):
			var ks := String(k)
			if ks.begins_with("x_") and ks != "x_arch" and float(tanks[i]["behaviors"][k]) != 0.0:
				if not keys.has(ks):
					keys[ks] = []
				keys[ks].append(i)
	any = not keys.is_empty()
	for k in keys.get("x_floor", []):
		var p: Dictionary = tanks[k]
		p["mult_shield"] = maxf(float(p["mult_shield"]), tv(k, "x_floor"))
		p["mult_armor"] = maxf(float(p["mult_armor"]), tv(k, "x_floor"))
	for k in keys.get("x_floor_armor", []):
		tanks[k]["mult_armor"] = maxf(float(tanks[k]["mult_armor"]), tv(k, "x_floor_armor"))
	for k in keys.get("x_halflife", []):
		tanks[k]["burn"] = float(tanks[k]["burn"]) * (1.0 + tv(k, "x_halflife"))
		var hb: Dictionary = tanks[k]["behaviors"]
		if hb.has("age_bonus"):
			hb["age_speed"] = float(hb.get("age_speed", 0.0)) + tv(k, "x_halflife_age")


func has(tank: int, key: String) -> bool:
	return keys.has(key) and tank in keys[key]


func tv(tank: int, key: String, d := 0.0) -> float:
	var tanks: Array = run.lo["tanks"]
	if tank < 0 or tank >= tanks.size():
		return d
	return float(tanks[tank]["behaviors"].get(key, d))


## The tank that carries a rule (-1: none).
func tk(key: String) -> int:
	return int(keys[key][0]) if keys.has(key) else -1


func _count(id: String, n := 1) -> void:
	counts[id] = int(counts.get(id, 0)) + n


func summary() -> String:
	var out := PackedStringArray()
	for t in fired:
		out.append("u%d:%d" % [int(t), int(fired[t])])
	for k in counts:
		out.append("%s:%d" % [k, int(counts[k])])
	return "|".join(out)


func _word(at: Vector2, text: String, color: Color, size := 20) -> void:
	if not run.sim:
		run._num(at, text, color, size, 0.9, 30.0)


func _prof(tank: int) -> Dictionary:
	return run.lo["tanks"][tank]


func _mults(tank: int) -> Dictionary:
	var p: Dictionary = _prof(tank)
	return {"health": p["mult_health"], "shield": p["mult_shield"], "armor": p["mult_armor"]}


func _shelled(e) -> bool:
	return float(e.pools["shield"]) > 0.0 or float(e.pools["armor"]) > 0.0


## The fuel is on the mutant, or hit it in the last moments (a flashed volley leaves no stacks).
func _touched(e, tank: int, within := 1.5) -> bool:
	return _stacks(e, tank) > 0 or run.clock - float(e.get_meta("lf%d" % tank, -99.0)) <= within


func _stacks(e, tank: int) -> int:
	return e.burns[tank].stack_count if e.burns.has(tank) else 0


func _give(e, tank: int, n: int, dmg_mult := 1.0, react := true) -> void:
	if n <= 0 or e.dead:
		return
	var p: Dictionary = _prof(tank)
	var lc: float = e.local_clock(run.clock)
	BurnStacks.src = BurnStacks.SRC_EXOTIC
	e.add_stacks(tank, float(p["dmg"]) * dmg_mult, n, lc + float(p["burn"]), lc)
	if react:
		run.reactions.landed(e, tank)


func _around(pos: Vector2, reach: float, skip = null) -> Array:
	var out := []
	for o in run.enemies:
		if o.dead or o == skip:
			continue
		if pos.distance_to(o.position + o.hit_offset) <= reach + o.radius:
			out.append(o)
	return out


func _pig() -> Vector2:
	return run.player.position + Vector2(0, -40)


# ======================================================================= the gun
func free_unit(th) -> bool:
	var t: int = th.active
	if has(t, "x_sink") and th.heat >= th.heat_cap * 0.5:
		return true
	return false


func unit_heat(th, h: float) -> float:
	var t: int = th.active
	if has(t, "x_sink") and th.heat >= th.heat_cap * 0.5:
		return -h * tv(t, "x_sink")
	if has(t, "x_redline"):
		h *= 1.0 + tv(t, "x_redline_heat", 0.25)
	if has(t, "x_forge"):
		h *= 1.0 + tv(t, "x_forge_heat", 0.2)
	return h


## The gun is at 100% heat. True: a rule spent the heat (no overheat this frame).
func overheat(th) -> bool:
	var hv := tk("x_rvent")
	if hv >= 0 and _rvent_cd <= 0.0:
		_rvent_cd = tv(hv, "x_rvent_cd", 20.0)
		th.heat = th.heat_cap * 0.3
		var origin: Vector2 = run.player.muzzle_position()
		var aim: float = run.player.aim_radians()
		var half_a := deg_to_rad(float(run.lo["cone"]) * 0.5) * 1.5
		var reach_px: float = float(run.lo["range"])
		for e in run.enemies:
			if e.dead:
				continue
			var to: Vector2 = (e.position + e.hit_offset) - origin
			var dist := to.length()
			if dist > reach_px + e.radius or (dist > e.radius and absf(wrapf(to.angle() - aim, -PI, PI)) > half_a + atan2(e.radius, dist)):
				continue
			_give(e, hv, int(tv(hv, "x_rvent")))
			e.stun = maxf(e.stun, tv(hv, "x_rvent_stun") * (0.5 if e.boss else 1.0))
			e.last_hit = run.clock
		_count("rvent")
		if not run.sim:
			run._banner("ROCKET VENT!", _prof(hv)["color"], 0.6)
		return true
	return false


func bot_ride(_th) -> bool:
	return keys.has("x_rvent") and _rvent_cd <= 0.0


func bot_hot(th) -> bool:
	return has(th.active, "x_redline") or has(th.active, "x_sink") or has(th.active, "x_forge")


func on_dry(th) -> void:
	var t: int = th.active
	if has(t, "x_season") and _season > 0:
		_season = int(_season * tv(t, "x_season_keep", 0.0))
		_count("season_reset")


func frame(delta: float) -> void:
	if run.player == null:
		return
	var th = run.player.thrower
	_rvent_cd = maxf(0.0, _rvent_cd - delta)
	var a: int = th.active
	var firing: bool = th.firing
	var k := tk("x_season")
	if k >= 0 and a == k and float(th.fuel[k]) < 2.0:
		on_dry(th)
	k = tk("x_storm")
	if k >= 0:
		_storm_t += delta
		if _storm_t >= tv(k, "x_storm_s", 4.0):
			var got := _around(run.player.muzzle_position(), tv(k, "x_storm_r", 320.0))
			if not got.is_empty():
				_storm_t = 0.0
				for e in got:
					_give(e, k, int(tv(k, "x_storm")), 1.0, false)
					e.stun = maxf(e.stun, tv(k, "x_storm_stun", 0.5) * (0.5 if e.boss else 1.0))
				_count("storm")
	k = tk("x_autorocket")
	if k >= 0:
		_auto_t += delta
		if _auto_t >= tv(k, "x_autorocket_s", 3.0):
			var inr := _around(run.player.muzzle_position(), float(run.lo["range"]))
			if not inr.is_empty():
				_auto_t = 0.0
				var best = inr[0]
				var bn := -1
				for e in inr:
					var c := _around(e.position + e.hit_offset, tv(k, "x_autorocket_r", 130.0)).size()
					if c > bn:
						bn = c
						best = e
				for o in _around(best.position + best.hit_offset, tv(k, "x_autorocket_r", 130.0)):
					_give(o, k, int(tv(k, "x_autorocket")))
					o.stun = maxf(o.stun, tv(k, "x_autorocket_stun") * (0.5 if o.boss else 1.0))
					o.last_hit = run.clock
				_count("autorocket")
	k = tk("x_gout")
	if k >= 0:
		_gout_t += delta
		if _gout_t >= tv(k, "x_gout_s", 5.0):
			var half_a := deg_to_rad(float(run.lo["cone"]) * 0.5) * 1.5
			var inc := _in_cone(run.player.muzzle_position(), run.player.aim_radians(), half_a, float(run.lo["range"]))
			if not inc.is_empty():
				_gout_t = 0.0
				for e in inc:
					e.set_meta("gout", run.clock + tv(k, "x_gout_len", 2.0))
					e.stun = maxf(e.stun, tv(k, "x_gout_stun") * (0.5 if e.boss else 1.0))
					_give(e, k, int(tv(k, "x_gout_stacks", 4.0)))
				_count("gout")
	k = tk("x_field")
	if k >= 0:
		_field_t += delta
		if _field_t >= tv(k, "x_field_s", 3.0):
			var got2 := _around(_pig(), tv(k, "x_field_r", 160.0))
			if not got2.is_empty():
				_field_t = 0.0
				for e in got2:
					_give(e, k, int(tv(k, "x_field")))
					e.stun = maxf(e.stun, tv(k, "x_field_stun", 0.5) * (0.5 if e.boss else 1.0))
				_count("field", got2.size())
	if _glob_units > 0 and not (firing and has(a, "x_glob")):
		_glob_t += delta
	if _pulse_units > 0 and not (firing and has(a, "x_pulse")):
		_pulse_t = 99.0


# ======================================================================= a volley
func half(tank: int, h: float) -> float:
	var w := tk("x_wide")
	if w >= 0:
		h *= 1.0 + tv(w, "x_wide")
	if has(tank, "x_lance"):
		return h / tv(tank, "x_lance_cone", 3.0)
	if has(tank, "x_pulse"):
		return h * 2.0
	return h


func reach(tank: int, r: float) -> float:
	var w := tk("x_wide")
	if w >= 0:
		r *= 1.0 + tv(w, "x_wide") * 0.5
	if has(tank, "x_lance"):
		return r * (1.0 + tv(tank, "x_lance_range", 0.4))
	return r


## What every stack of this volley is multiplied by.
func volley_mult(tank: int, units: int) -> float:
	var m := 1.0
	var th = run.player.thrower
	if has(tank, "x_redline"):
		var share: float = th.heat / maxf(1.0, th.heat_cap)
		m *= 1.0 + tv(tank, "x_redline") * maxf(0.0, share - 0.5)
	if has(tank, "x_season"):
		m *= 1.0 + minf(tv(tank, "x_season_cap", 0.75), tv(tank, "x_season") * _season)
	if has(tank, "x_station"):
		m *= 1.0 + minf(tv(tank, "x_station_cap", 0.6), tv(tank, "x_station_base") + tv(tank, "x_station") * run.raw_count())
	if has(tank, "x_sink") and th.heat >= th.heat_cap * 0.5:
		m *= 1.0 + tv(tank, "x_sink_bonus")
	if has(tank, "x_forge"):
		m *= 1.0 + tv(tank, "x_forge") * th.heat / maxf(1.0, th.heat_cap)
	if has(tank, "x_kick"):
		_kick_units += units
		if _kick_units >= int(tv(tank, "x_kick_units", 50.0)):
			_kick_units = 0
			_kick_now = true
	return m


## Who this volley lands on. null: the cone, as always. A dictionary (mutant -> damage multiplier): only
## those (empty: nothing lands yet). _units_override then says how many units each takes.
func targets(tank: int, units: int, origin: Vector2, aim: float, half_a: float, reach_px: float):
	_units_override = 0
	_stun_volley = 0.0
	_stun_skip = {}
	if has(tank, "x_glob"):
		_glob_units += units
		_glob_t += units / maxf(1.0, float(run.player.thrower.flow))
		if _glob_t < tv(tank, "x_glob", 0.5):
			return {}
		var cone := _in_cone(origin, aim, half_a, reach_px)
		if cone.is_empty():
			return {}
		var best = null
		var bn := -1
		var r := tv(tank, "x_glob_r", 60.0)
		for e in cone:
			var n := _around(e.position + e.hit_offset, r).size()
			if n > bn:
				bn = n
				best = e
		var out := {}
		for e in _around(best.position + best.hit_offset, r):
			out[e] = tv(tank, "x_glob_mult", 1.5)
		_units_override = _glob_units
		_stun_volley = tv(tank, "x_glob_stun")
		_glob_units = 0
		_glob_t = 0.0
		_count("glob")
		return out
	if has(tank, "x_pulse"):
		_pulse_units += units
		_pulse_t += units / maxf(1.0, float(run.player.thrower.flow))
		var full := tv(tank, "x_pulse_s", 2.0)
		if _pulse_t < full:
			return {}
		var out2 := {}
		for e in _in_cone(origin, aim, half_a, reach_px):
			out2[e] = 1.0 + tv(tank, "x_pulse")
		if out2.is_empty():
			return {}
		_units_override = _pulse_units
		_stun_volley = tv(tank, "x_pulse_stun", 0.5)
		_pulse_units = 0
		_pulse_t = 0.0
		_count("pulse")
		return out2
	if has(tank, "x_arc"):
		var cone2 := _in_cone(origin, aim, half_a, reach_px)
		if cone2.is_empty():
			return {}
		var first = null
		var fd := INF
		for e in cone2:
			var d: float = origin.distance_to(e.position + e.hit_offset) - (400.0 if float(e.pools["shield"]) > 0.0 else 0.0)
			if d < fd:
				fd = d
				first = e
		var out3 := {}
		for e in cone2:
			out3[e] = 1.0 + tv(tank, "x_arc_cone")
		var cur = first
		var m := tv(tank, "x_arc_mult", 1.0)
		for i in int(tv(tank, "x_arc")):
			var nxt = null
			var nd := tv(tank, "x_arc_reach", 150.0)
			var shield_first := false
			for o in run.enemies:
				if o.dead or out3.has(o):
					continue
				var d2: float = cur.position.distance_to(o.position)
				var sh: bool = float(o.pools["shield"]) > 0.0
				if d2 <= tv(tank, "x_arc_reach", 150.0) and ((sh and not shield_first) or (sh == shield_first and d2 < nd)):
					nd = d2
					nxt = o
					shield_first = sh
			if nxt == null:
				break
			m *= tv(tank, "x_arc_fall", 0.8)
			out3[nxt] = m
			cur = nxt
		_stun_volley = tv(tank, "x_arc_stun")
		_stun_skip = {}
		for ce in cone2:
			_stun_skip[ce] = true
		_count("arc", out3.size())
		return out3
	return null


func units_override() -> int:
	return _units_override


func _in_cone(origin: Vector2, aim: float, half_a: float, reach_px: float) -> Array:
	var out := []
	for e in run.enemies:
		if e.dead:
			continue
		var to: Vector2 = (e.position + e.hit_offset) - origin
		var dist := to.length()
		if dist > reach_px + e.radius:
			continue
		if dist > e.radius and absf(wrapf(to.angle() - aim, -PI, PI)) > half_a + atan2(e.radius, dist):
			continue
		out.append(e)
	return out


## One mutant's share of the volley is multiplied by this.
func hit_mult(e, tank: int) -> float:
	var m := 1.0
	if has(tank, "x_batter"):
		var since: float = run.clock - float(e.get_meta("bat_t", run.clock))
		m *= 1.0 + minf(tv(tank, "x_batter_cap", 1.0), tv(tank, "x_batter") * since)
	if has(tank, "x_lance"):
		m *= 1.0 + tv(tank, "x_lance_hit")
	return m


## The stacks landed on e (n of them).
func landed(e, tank: int, n: int, _lc: float, _burn_s: float) -> void:
	e.set_meta("lf%d" % tank, run.clock)
	if has(tank, "x_batter") and not e.has_meta("bat_t"):
		e.set_meta("bat_t", run.clock)
	if has(tank, "x_slip1") and run.clock - float(e.get_meta("slip1", -99.0)) >= tv(tank, "x_slip1_cd", 6.0):
		e.set_meta("slip1", run.clock)
		e.stun = maxf(e.stun, tv(tank, "x_slip1") * (0.4 if e.boss else 1.0))
	if has(tank, "x_sick") and not e.has_meta("sick_t"):
		e.set_meta("sick_t", run.clock)
	if has(tank, "x_dose"):
		e.set_meta("dose", int(e.get_meta("dose", 0)) + n)
	if _stun_volley > 0.0 and not _stun_skip.has(e):
		e.stun = maxf(e.stun, _stun_volley * (0.5 if e.boss else 1.0))


## After a volley of `units` from `tank` landed on `hits`.
func after_volley(tank: int, hits: Array, _units: int) -> void:
	if _kick_now and has(tank, "x_kick"):
		_kick_now = false
		for e in hits:
			_give(e, tank, int(tv(tank, "x_kick")))
			var rest := tv(tank, "x_kick_rest", 0.0)
			if rest > 0.0:
				if run.clock - float(_kick_rest.get(e.get_instance_id(), -99.0)) < rest:
					continue
				_kick_rest[e.get_instance_id()] = run.clock
			e.stun = maxf(e.stun, tv(tank, "x_kick_stun") * (0.5 if e.boss else 1.0))
		_count("kick")


# ======================================================================= a burn tick
## Added to every fuel's multiplier on this mutant this tick.
func enemy_bonus(e, t: float) -> float:
	var m := 0.0
	if float(e.get_meta("ovl", -99.0)) > t:
		m += float(e.get_meta("ovl_b", 1.0))
	var sk2 := tk("x_sick")
	if sk2 >= 0 and e.has_meta("sick_t"):
		m += tv(sk2, "x_sick_dmg") * minf(tv(sk2, "x_sick_cap", 0.5), tv(sk2, "x_sick") * floorf((t - float(e.get_meta("sick_t"))) / tv(sk2, "x_sick_s", 2.0)))
	if e.has_meta("crisp") and bool(e.get_meta("crisp")):
		m += float(e.get_meta("crisp_b", 0.5))
	return m


## Added to one fuel's multiplier on this mutant this tick.
func tick_bonus(e, key: int, _t: float) -> float:
	var m := 0.0
	if has(key, "x_dose"):
		m += minf(tv(key, "x_dose_cap", 1.5), tv(key, "x_dose") * int(e.get_meta("dose", 0)))
	return m


func tick_mults(_e, key: int, mults: Dictionary, _t: float) -> void:
	if has(key, "x_lance"):
		mults["armor"] = float(mults["armor"]) * (1.0 + tv(key, "x_lance", 0.5))
	if has(key, "x_floor"):
		mults["shield"] = maxf(float(mults["shield"]), tv(key, "x_floor"))
		mults["armor"] = maxf(float(mults["armor"]), tv(key, "x_floor"))


## Once a tick for each living mutant, after its burns. Returns a slow (0-1).
func enemy_tick(e, t: float, lc: float) -> float:
	var slow := 0.0
	var k := tk("x_tar")
	if k >= 0:
		var n := _stacks(e, k)
		if n > 0:
			slow = minf(tv(k, "x_tar_cap", 0.5), tv(k, "x_tar") * n)
			e.set_meta("stuck", slow >= tv(k, "x_tar_cap", 0.5) - 0.001)
		else:
			e.set_meta("stuck", false)
	k = tk("x_gout")
	if k >= 0 and float(e.get_meta("gout", -99.0)) > t:
		slow = maxf(slow, tv(k, "x_gout"))
	k = tk("x_sick")
	if k >= 0 and e.has_meta("sick_t"):
		slow = maxf(slow, minf(tv(k, "x_sick_cap", 0.5), tv(k, "x_sick") * floorf((t - float(e.get_meta("sick_t"))) / tv(k, "x_sick_s", 2.0))))
	k = tk("x_stiff")
	if k >= 0 and _touched(e, k, tv(k, "x_stiff_s", 1.5)):
		slow = maxf(slow, tv(k, "x_stiff"))
	k = tk("x_hardglow")
	if k >= 0 and not e.has_meta("hg") and _touched(e, k) and not _shelled(e) and e.health_frac() < 0.5:
		e.set_meta("hg", true)
		e.stun = maxf(e.stun, tv(k, "x_hardglow_stun", 1.5) * (0.5 if e.boss else 1.0))
		if tv(k, "x_hardglow_bonus") > 0.0:
			e.set_meta("ovl", t + tv(k, "x_hardglow_s", 6.0))
			e.set_meta("ovl_b", tv(k, "x_hardglow_bonus"))
		for o in _around(e.position + e.hit_offset, tv(k, "x_hardglow_r", 90.0), e):
			_give(o, k, int(tv(k, "x_hardglow")), 1.0, false)
		_count("hardglow")
	k = tk("x_crisp")
	if k >= 0:
		if _touched(e, k):
			if not e.has_meta("fry_t"):
				e.set_meta("fry_t", t)
			elif t - float(e.get_meta("fry_t")) >= tv(k, "x_crisp", 4.0) and not bool(e.get_meta("crisp", false)):
				e.set_meta("crisp", true)
				e.set_meta("crisp_b", tv(k, "x_crisp_bonus", 0.5))
				_count("crisp")
				_word(e.position + e.hit_offset + Vector2(0, -e.height * 0.4), "CRISPY", Color("ffb347"))
		else:
			if e.has_meta("fry_t"):
				e.remove_meta("fry_t")
			e.set_meta("crisp", false)
		if bool(e.get_meta("crisp", false)) and not e.boss and not _shelled(e) and float(e.pools["health"]) > 0.0 \
				and e.health_frac() < tv(k, "x_crisp_kill", 0.15):
			e.lab_cut("health", 0.0, "exotic")
			_count("crisp_kill")
	k = tk("x_crit")
	if k >= 0 and not e.has_meta("crit") and _stacks(e, k) >= int(tv(k, "x_crit", 100.0)):
		e.set_meta("crit", true)
		var left: float = e.burns[k].remaining_damage(lc) * tv(k, "x_crit_share", 0.5)
		var c: Vector2 = e.position + e.hit_offset
		for o in _around(c, tv(k, "x_crit_r", 120.0), e):
			Enemy.src = "exotic"
			o.apply_burn(left, _mults(k))
			o.last_damage = t
			_give(o, k, int(tv(k, "x_crit_stacks", 20.0)), 1.0, false)
		_count("crit")
		_word(c + Vector2(0, -e.height * 0.4), "CRITICAL", Color("b6ff3a"), 22)
		if not run.sim:
			run.effects.bursts.append({"pos": c, "radius": tv(k, "x_crit_r", 120.0), "t": 0.0, "color": Color("b6ff3a")})
	return slow


## Once a tick, after the mutants.
func tick(_t: float) -> void:
	_sec += Balance.TICK_INTERVAL
	if _sec < 1.0:
		return
	_sec -= 1.0
	var k := tk("x_aura")
	if k >= 0:
		_spread_touch(k, tv(k, "x_aura"), tv(k, "x_aura_touch", 40.0), "aura")


func _spread_touch(k: int, amount: float, touch: float, label: String) -> void:
	var grid: Dictionary = run.effects.chain_grid({})
	var gifts := []
	for e in run.enemies:
		if e.dead:
			continue
		var n := _stacks(e, k)
		if n <= 0:
			continue
		for o in run.effects.chain_pool(grid, e.position):
			if o == e or o.dead or _stacks(o, k) >= n:
				continue
			if e.position.distance_to(o.position) <= e.radius + o.radius + touch:
				gifts.append(o)
	var per := int(maxf(1.0, amount))
	for o in gifts:
		_give(o, k, per, 1.0, false)
	if not gifts.is_empty():
		_count(label, per * gifts.size())


# ======================================================================= events
func on_kill(e, kcounts: Dictionary, center: Vector2) -> void:
	var th = run.player.thrower
	var ks := {}
	for key in kcounts:
		ks[int(key)] = int(kcounts[key])
	for i in run.lo["tanks"].size():
		if not ks.has(i) and run.clock - float(e.get_meta("lf%d" % i, -99.0)) <= 1.5:
			ks[i] = 0
	for key in ks:
		var k := int(key)
		var n := int(ks[key])
		var lc: float = e.local_clock(run.clock)
		if has(k, "x_render"):
			var units: float = tv(k, "x_render") * e.loot_mult * (3.0 if e.elite else 1.0)
			var room: float = float(th.tanks[k]["capacity"]) - float(th.fuel[k])
			th.refill(k, units)
			var over := int(units - maxf(0.0, room)) if tv(k, "x_render_glob") <= 0.0 else int(units * tv(k, "x_render_glob"))
			if over > 0:
				for o in run.effects._nearest(center, int(tv(k, "x_render_n", 1.0)), 400.0, {e: true}):
					_give(o, k, over)
			_count("render")
		if has(k, "x_bomb"):
			var size: float = clampf(float(e.data.get("radius", 20.0)) / 20.0, 0.6, 2.5) * (1.3 if e.elite else 1.0)
			var st := int(round((tv(k, "x_bomb") + n * tv(k, "x_bomb_share", 0.15)) * size))
			run.effects.explode(center, tv(k, "x_bomb_r", 100.0) * (0.7 + 0.3 * size), k, st, _prof(k)["color"])
			_count("bomb")
		if has(k, "x_plague") and e.burns.has(k):
			var near2: Array = run.effects._nearest(e.position, 1, tv(k, "x_plague_reach", 220.0), {e: true})
			if not near2.is_empty():
				var o = near2[0]
				var now: float = o.local_clock(run.clock)
				for lot in e.burns[k].sample(minf(1.0, tv(k, "x_plague")), lc):
					BurnStacks.src = BurnStacks.SRC_EXOTIC
					o.add_stacks(k, float(lot[1]), int(lot[2]), now + float(lot[0]), -1.0, int(lot[3]))
				_count("plague", n)
		if has(k, "x_dirty"):
			var lots: Array = e.burns[k].sample_aged(minf(1.0, tv(k, "x_dirty_share", 0.34)), lc) if e.burns.has(k) else []
			for o in run.effects._nearest(e.position, int(tv(k, "x_dirty")), tv(k, "x_dirty_reach", 160.0), {e: true}):
				var now2: float = o.local_clock(run.clock)
				for lot in lots:
					BurnStacks.src = BurnStacks.SRC_EXOTIC
					o.add_stacks(k, float(lot[1]), int(lot[2]), now2 + float(lot[0]), now2 - float(lot[3]), int(lot[4]))
				_give(o, k, int(tv(k, "x_dirty_stacks")), 1.0, false)
			_count("dirty")
		if has(k, "x_killstun"):
			for o in _around(center, tv(k, "x_killstun_r", 110.0), e):
				o.stun = maxf(o.stun, tv(k, "x_killstun") * (0.5 if o.boss else 1.0))
				_give(o, k, int(tv(k, "x_killstun_stacks", 4.0)), 1.0, false)
			_count("killstun")
		if has(k, "x_season"):
			_season += 1
		if has(k, "x_crisp") and bool(e.get_meta("crisp", false)):
			th.refill(k, tv(k, "x_crisp_fuel") * e.loot_mult)


## A mutant reached the pig. True: the hit does nothing.
func contact(e) -> bool:
	var k := tk("x_tar")
	if k >= 0 and bool(e.get_meta("stuck", false)):
		_slip_flip = not _slip_flip
		if _slip_flip:
			negated += 1
			_count("stuck")
			return true
	return false
