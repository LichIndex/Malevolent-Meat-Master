class_name RunExoticRules
extends RefCounted
## LAB (exotics0940): the 49 reworked exotics. Each exotic's rule is a mechanic on its fuel's tank
## (`run.lo["tanks"][i]["behaviors"]`) whose key starts with "x_". The run and the gun call in here at
## fixed points (a volley, a landing, a burn tick, a kill, a shell breaking, a hit on the pig, heat).
## Nothing here runs unless a key is present, so a kit with no reworked exotic plays exactly as before.
##
## Lard      x_render x_slide x_grease x_gusher x_bomb x_clar x_slip
## Napalm    x_fresh x_contagion x_ferment x_glob x_plague x_seep x_tar
## Thermite  x_smelt x_lance x_sink x_melt x_meltthru x_wound x_plate
## Ion Gel   x_cap x_arc x_parallel x_pulse x_emp x_ground x_faraday
## Hooch     x_chaser x_fireball x_blow x_redline x_wl x_door x_rvent
## Rad Syrup x_half x_dirty x_lead x_dose x_crit x_hard x_glow
## Fryer Oil x_season x_basket x_station x_crisp x_batter x_tender x_guard

var run                               # RunController
var any := false
var keys := {}                        # mechanic -> [tank indexes that carry it]
var counts := {}                      # what went off this run (the lab reads it)
var negated := 0
var fired := {}                       # tank -> units fired (the lab reads which fuel a build really burns)
var _sec := 0.0                       # the once-a-second rules
# per-rule state
var _grease_acc := 0.0
var _ferment := 0.0
var _glob_units := 0
var _glob_t := 0.0
var _pulse_units := 0
var _pulse_t := 0.0
var _cap := 0.0
var _chaser_t := 0.0
var _chaser_units := 0
var _blow_ready := true
var _melt_cd := 0.0
var _rvent_cd := 0.0
var _faraday_cd := 0.0
var _plates := 0
var _season := 0
var _lead_t := 0.0
var _rad_fire_t := -99.0
var _units_override := 0
var _stun_volley := 0.0
var _stun_skip := {}                  # v0.9.42: mutants the volley's stun passes over
var _slip_flip := false
var _temper_units := 0                # round 3
var _kick_rest := {}                 # LAB: mutant instance id -> when a kick last stunned it
var _kick_t := -99.0
var _kick_units := 0
var _kick_now := false
var _static_t := 0.0
var _thin_acc := 0.0                  # round 5
var _storm_t := 0.0                   # round 6
var _field_t := 0.0
var _rocket_t := 0.0
var _auto_t := 0.0                    # round 7
var _gout_t := 0.0                    # round 8


func _init(r) -> void:
	run = r
	var tanks: Array = run.lo.get("tanks", [])
	for i in tanks.size():
		for k in tanks[i].get("behaviors", {}):
			var ks := String(k)
			if ks.begins_with("x_") and float(tanks[i]["behaviors"][k]) != 0.0:
				if not keys.has(ks):
					keys[ks] = []
				keys[ks].append(i)
	any = not keys.is_empty()
	for k in keys.get("x_floor", []):                        # round 4: a floor is part of the fuel (the tank card and the pilot see it)
		var p: Dictionary = tanks[k]
		p["mult_shield"] = maxf(float(p["mult_shield"]), tv(k, "x_floor"))
		p["mult_armor"] = maxf(float(p["mult_armor"]), tv(k, "x_floor"))
	for k in keys.get("x_floor_armor", []):
		tanks[k]["mult_armor"] = maxf(float(tanks[k]["mult_armor"]), tv(k, "x_floor_armor"))
	for k in keys.get("x_floor_health", []):
		tanks[k]["mult_health"] = maxf(float(tanks[k]["mult_health"]), tv(k, "x_floor_health"))
	for k in keys.get("x_armor_mult", []):
		tanks[k]["mult_armor"] = float(tanks[k]["mult_armor"]) * (1.0 + tv(k, "x_armor_mult"))
	for k in keys.get("x_longburn", []):                     # round 6: Lard keeps the other tank's fuel lit longer
		for i in tanks.size():
			if i != k:
				tanks[i]["burn"] = float(tanks[i]["burn"]) * (1.0 + tv(k, "x_longburn"))
	for k in keys.get("x_halflife", []):                     # v0.9.42: Rad Syrup burns longer and ages faster
		tanks[k]["burn"] = float(tanks[k]["burn"]) * (1.0 + tv(k, "x_halflife"))
		var hb: Dictionary = tanks[k]["behaviors"]
		if hb.has("age_bonus"):
			hb["age_speed"] = float(hb.get("age_speed", 0.0)) + tv(k, "x_halflife_age")
	for k in keys.get("x_parallel", []):                     # v0.9.42: Ion Gel's own bite on armor and meat follows its bite on shields
		var pk := tv(k, "x_parallel_own")
		if pk > 0.0:
			tanks[k]["mult_armor"] = maxf(float(tanks[k]["mult_armor"]), float(tanks[k]["mult_shield"]) * pk)
			tanks[k]["mult_health"] = maxf(float(tanks[k]["mult_health"]), float(tanks[k]["mult_shield"]) * pk)
	for k in keys.get("x_floor_shield", []):
		tanks[k]["mult_shield"] = maxf(float(tanks[k]["mult_shield"]), tv(k, "x_floor_shield"))
	for k in keys.get("x_floor_h", []):
		var p2: Dictionary = tanks[k]
		p2["mult_health"] = maxf(float(p2["mult_health"]), tv(k, "x_floor_h"))
		p2["mult_armor"] = maxf(float(p2["mult_armor"]), tv(k, "x_floor_h"))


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
func flow(th) -> float:
	var t: int = th.active
	var m := 1.0
	if has(t, "x_gusher"):                                   # Lard: the flow ramps while the trigger is held
		m *= 1.0 + tv(t, "x_gusher") * clampf(th._streak_t / maxf(0.1, tv(t, "x_gusher_s", 4.0)), 0.0, 1.0)
	return m


func free_unit(th) -> bool:
	var t: int = th.active
	if has(t, "x_sink") and th.heat >= th.heat_cap * 0.5:    # Thermite: above half heat it burns heat, not fuel
		return true
	if has(t, "x_chaser") and _chaser_units > 0:             # Hooch: the chaser is on the house
		return true
	var tn := tk("x_thin")                                   # round 5: Lard thins the other tank's fuel: part of it is free
	if tn >= 0 and t != tn:
		_thin_acc += tv(tn, "x_thin")
		if _thin_acc >= 1.0:
			_thin_acc -= 1.0
			return true
	return false


func unit_heat(th, h: float) -> float:
	var t: int = th.active
	if has(t, "x_sink") and th.heat >= th.heat_cap * 0.5:
		return -h * tv(t, "x_sink")
	if has(t, "x_redline"):
		h *= 1.0 + tv(t, "x_redline_heat", 0.25)
	if has(t, "x_gusher") and tv(t, "x_gusher_cool") > 0.0:  # round 3: Lard runs too cool to heat the gun
		return 0.0
	if has(t, "x_cold"):                                     # round 5: Ion Gel adds no heat
		return 0.0
	if has(t, "x_forge"):
		h *= 1.0 + tv(t, "x_forge_heat", 0.2)
	if has(t, "x_mitt"):                                     # Fryer Oil runs cooler in the mitt
		h *= tv(t, "x_mitt_heat", 0.5)
	var cl := tk("x_cool")                                   # Lard in a tank keeps the whole gun cooler
	if cl >= 0:
		h *= 1.0 - tv(cl, "x_cool")
	return h


## The gun is at 100% heat. True: a rule spent the heat (no overheat this frame).
func overheat(th) -> bool:
	var t: int = th.active
	if has(t, "x_melt") and _melt_cd <= 0.0:                 # Thermite: Meltdown
		_melt_cd = tv(t, "x_melt_cd", 15.0)
		th.heat = th.heat_cap * 0.4
		for e in _around(_pig(), tv(t, "x_melt_r", 200.0)):
			_give(e, t, int(tv(t, "x_melt")))
			e.last_hit = run.clock
		_count("melt")
		if not run.sim:
			run._banner("MELTDOWN!", _prof(t)["color"], 0.6)
		return true
	var hv := tk("x_rvent")
	if hv >= 0 and _rvent_cd <= 0.0:                         # Hooch (loaded in any tank): Rocket vent
		_rvent_cd = tv(hv, "x_rvent_cd", 20.0)
		th.heat = th.heat_cap * 0.3
		var origin: Vector2 = run.player.muzzle_position()
		var aim: float = run.player.aim_radians()
		var half := deg_to_rad(float(run.lo["cone"]) * 0.5) * 1.5
		var reach: float = float(run.lo["range"])
		for e in run.enemies:
			if e.dead:
				continue
			var to: Vector2 = (e.position + e.hit_offset) - origin
			var dist := to.length()
			if dist > reach + e.radius or (dist > e.radius and absf(wrapf(to.angle() - aim, -PI, PI)) > half + atan2(e.radius, dist)):
				continue
			_give(e, hv, int(tv(hv, "x_rvent")))
			e.stun = maxf(e.stun, tv(hv, "x_rvent_stun") * (0.5 if e.boss else 1.0))
			e.last_hit = run.clock
		_count("rvent")
		if not run.sim:
			run._banner("ROCKET VENT!", _prof(hv)["color"], 0.6)
		return true
	return false


## The lab's pilot: ride the gun to 100% when a rule turns the overheat into a blast.
func bot_ride(th) -> bool:
	return (has(th.active, "x_melt") and _melt_cd <= 0.0) or (keys.has("x_rvent") and _rvent_cd <= 0.0)


func bot_hot(th) -> bool:
	return has(th.active, "x_redline") or has(th.active, "x_sink") or has(th.active, "x_forge") or has(th.active, "x_mitt")


## The lab's pilot: how much more a tank is worth than its multipliers say.
func bot_value(tank: int) -> float:
	if has(tank, "x_shred"):
		return tv(tank, "x_shred_bot", 3.0)
	return 1.0


## The lab's pilot: swap back and forth (a rule pays for alternating).
func bot_alternate() -> bool:
	return keys.has("x_ignite")


func on_dry(th) -> void:
	var t: int = th.active
	if has(t, "x_blow") and _blow_ready:                     # Hooch: Blowback
		_blow_ready = false
		for e in _around(_pig(), tv(t, "x_blow_r", 200.0)):
			_give(e, t, int(tv(t, "x_blow")))
			e.last_hit = run.clock
		_count("blow")
		if not run.sim:
			run._banner("BLOWBACK!", _prof(t)["color"], 0.6)
	if has(t, "x_season") and _season > 0:                   # Fryer Oil: half the seasoning goes with the old oil
		_season = int(_season * tv(t, "x_season_keep", 0.0))
		_count("season_reset")


func frame(delta: float) -> void:
	if run.player == null:
		return
	var th = run.player.thrower
	_melt_cd = maxf(0.0, _melt_cd - delta)
	_rvent_cd = maxf(0.0, _rvent_cd - delta)
	_faraday_cd = maxf(0.0, _faraday_cd - delta)
	var a: int = th.active
	var firing: bool = th.firing
	var k := tk("x_ferment")                                 # Napalm ferments while something else fires
	if k >= 0 and not (firing and a == k):
		_ferment = minf(tv(k, "x_ferment_cap", 1.0), _ferment + tv(k, "x_ferment") * delta)
	k = tk("x_cap")                                          # Ion Gel charges while it isn't firing
	if k >= 0 and not (firing and a == k):
		_cap = minf(tv(k, "x_cap_max", 20.0), _cap + tv(k, "x_cap") * delta)
	k = tk("x_chaser")                                       # Hooch: 2 s on another fuel pours a chaser
	if k >= 0:
		if firing and a != k:
			_chaser_t += delta
			if _chaser_t >= tv(k, "x_chaser_s", 2.0):
				_chaser_units = int(tv(k, "x_chaser_units", 30.0))
		elif firing and a == k and _chaser_units <= 0:
			_chaser_t = 0.0
	k = tk("x_blow")
	if k >= 0 and not _blow_ready and float(th.fuel[k]) >= float(th.tanks[k]["capacity"]) * 0.9:
		_blow_ready = true
	for key in ["x_blow", "x_season"]:
		k = tk(key)
		if k >= 0 and a == k and float(th.fuel[k]) < 2.0:
			on_dry(th)
	k = tk("x_lead")                                         # Rad Syrup ages in the tank
	if k >= 0:
		_lead_t = 0.0 if float(th.fuel[k]) < 1.0 else _lead_t + delta
	k = tk("x_static")                                       # round 3: Ion Gel: a bolt at whatever is nearest the pig
	if k >= 0 and float(th.fuel[k]) >= float(th.tanks[k]["capacity"]) * tv(k, "x_static_fuel", 0.1):
		_static_t += delta
		if _static_t >= tv(k, "x_static_s", 4.0):
			var near: Array = run.effects._nearest(run.player.position, 1, 1200.0, {})
			if not near.is_empty():
				_static_t = 0.0
				_give(near[0], k, int(tv(k, "x_static")))
				near[0].stun = maxf(near[0].stun, tv(k, "x_static_stun", 1.0) * (0.5 if near[0].boss else 1.0))
				for o in run.effects._nearest(near[0].position, int(tv(k, "x_static_arcs", 3.0)), 160.0, {near[0]: true}):
					_give(o, k, int(tv(k, "x_static")))
				_count("static")
	k = tk("x_storm")                                        # round 6: Ion Gel: the line throws a storm on its own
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
	k = tk("x_autorocket")                                   # round 7: Hooch: the line fires a rocket on its own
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
	k = tk("x_gout")                                         # round 8: Lard: the feed coughs grease over the cone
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
	k = tk("x_field")                                        # Ion Gel: a field around the pig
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
		_pulse_t = 99.0                                      # let go: the pulse fires on the next volley check


# ======================================================================= a volley
func half(tank: int, h: float) -> float:
	var w := tk("x_wide")                                    # round 6: Lard greases the nozzle for every fuel
	if w >= 0:
		h *= 1.0 + tv(w, "x_wide")
	if has(tank, "x_lance"):
		return h / tv(tank, "x_lance_cone", 3.0)
	if has(tank, "x_basket"):
		return h * 2.0
	if has(tank, "x_pulse"):
		return h * 2.0
	return h


func reach(tank: int, r: float) -> float:
	var w := tk("x_wide")
	if w >= 0:
		r *= 1.0 + tv(w, "x_wide") * 0.5
	if has(tank, "x_lance"):
		return r * (1.0 + tv(tank, "x_lance_range", 0.4))
	if has(tank, "x_basket"):
		return minf(r, tv(tank, "x_basket_range", 200.0))
	return r


func burn(tank: int, b: float) -> float:
	if has(tank, "x_wl"):
		return b / maxf(1.0, tv(tank, "x_wl"))
	return b


## What every stack of this volley is multiplied by.
func volley_mult(tank: int, units: int) -> float:
	var m := 1.0
	var th = run.player.thrower
	if has(tank, "x_wl"):                                    # the same burn in a third of the time
		m *= maxf(1.0, tv(tank, "x_wl"))
	if has(tank, "x_ferment") and _ferment > 0.0:
		m *= 1.0 + _ferment
		_ferment = maxf(0.0, _ferment - tv(tank, "x_ferment_cap", 1.0) * units / maxf(1.0, tv(tank, "x_ferment_units", 40.0)))
	if has(tank, "x_chaser") and _chaser_units > 0:
		m *= 1.0 + tv(tank, "x_chaser")
		_chaser_units -= units
		_chaser_t = 0.0
		_count("chaser", units)
	if has(tank, "x_redline"):
		var share: float = th.heat / maxf(1.0, th.heat_cap)
		m *= 1.0 + tv(tank, "x_redline") * maxf(0.0, share - 0.5)
	if has(tank, "x_season"):
		m *= 1.0 + minf(tv(tank, "x_season_cap", 0.75), tv(tank, "x_season") * _season)
	if has(tank, "x_station"):
		m *= 1.0 + minf(tv(tank, "x_station_cap", 0.6), tv(tank, "x_station_base") + tv(tank, "x_station") * run.raw_count())
	if has(tank, "x_glow"):
		_rad_fire_t = run.clock
	if has(tank, "x_sink") and th.heat >= th.heat_cap * 0.5:
		m *= 1.0 + tv(tank, "x_sink_bonus")
	if has(tank, "x_forge"):                                 # round 5: the hotter the gun, the harder Thermite hits
		m *= 1.0 + tv(tank, "x_forge") * th.heat / maxf(1.0, th.heat_cap)
	if has(tank, "x_mitt") and th.heat >= th.heat_cap * 0.7:
		m *= 1.0 + tv(tank, "x_mitt")
	if has(tank, "x_overcharge") and float(th.fuel[tank]) >= float(th.tanks[tank]["capacity"]) * 0.5:
		m *= 1.0 + tv(tank, "x_overcharge")                  # Ion Gel from the top half of the tank is overcharged
	if _temper_units > 0:                                    # round 3: Thermite: the gun is tempered by the armor it melted
		m *= 1.0 + tv(tk("x_temper"), "x_temper")
		_temper_units -= units
	if has(tank, "x_kick"):                                  # round 3: Hooch: the tank kicks every so many units
		_kick_units += units
		# LAB (archetypes): "x_kick_floor": at least that many seconds between kicks, so a fast gun cannot keep a crowd stunned (0: as shipped)
		if _kick_units >= int(tv(tank, "x_kick_units", 50.0)) and run.clock - _kick_t >= tv(tank, "x_kick_floor", 0.0):
			_kick_units = 0
			_kick_now = true
			_kick_t = run.clock
	return m


## Who this volley lands on. null: the cone, as always. A dictionary (mutant -> damage multiplier): only
## those (empty: nothing lands yet). _units_override then says how many units each takes.
func targets(tank: int, units: int, origin: Vector2, aim: float, half_a: float, reach_px: float):
	_units_override = 0
	_stun_volley = 0.0
	_stun_skip = {}
	if has(tank, "x_glob"):                                  # Napalm: a glob every half second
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
		_stun_volley = tv(tank, "x_glob_stun")               # v0.9.42: the glob sticks what it lands on
		_glob_units = 0
		_glob_t = 0.0
		_count("glob")
		return out
	if has(tank, "x_pulse"):                                 # Ion Gel: charge, then all at once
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
	if has(tank, "x_arc"):                                   # Ion Gel: it arcs from mutant to mutant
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
		_stun_volley = tv(tank, "x_arc_stun")                # v0.9.42: the arc jolts what it runs through (not the cone)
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
	if has(tank, "x_batter"):                                # v0.9.42: Fryer Oil: the batter builds up the longer it is in the oil
		var since: float = run.clock - float(e.get_meta("bat_t", run.clock))
		m *= 1.0 + minf(tv(tank, "x_batter_cap", 1.0), tv(tank, "x_batter") * since)
	if has(tank, "x_lance"):
		m *= 1.0 + tv(tank, "x_lance_hit")
	if has(tank, "x_wl"):                                    # Hooch: each stack burnt out makes the next one hotter
		var landed := int(e.get_meta("wl", 0))
		var spent: int = maxi(0, landed - _stacks(e, tank))
		m *= 1.0 + minf(tv(tank, "x_wl_cap", 1.5), tv(tank, "x_wl_per", 0.015) * spent)
	return m


## The stacks are about to land. True: a rule put them somewhere else (or holds them).
func land(e, tank: int, dmg: float, n: int, burn_s: float) -> bool:
	if has(tank, "x_slide") and _shelled(e):                 # Lard slides off metal onto bare meat
		var best = null
		var bd := tv(tank, "x_slide_reach", 250.0)
		for o in run.enemies:
			if o.dead or o == e or _shelled(o):
				continue
			var d: float = e.position.distance_to(o.position)
			if d < bd:
				bd = d
				best = o
		if best != null:                                     # (round 2: what slid off lands there too; the shell keeps its own)
			var lc: float = best.local_clock(run.clock)
			BurnStacks.src = BurnStacks.SRC_EXOTIC
			best.add_stacks(tank, dmg * tv(tank, "x_slide"), n, lc + burn_s, lc)
			run.reactions.landed(best, tank)
			_count("slide", n)
	if has(tank, "x_clar") and _shelled(e):                  # Lard soaks in under the shell (round 2: and burns on it too)
		var held: Array = e.get_meta("clar", [0.0, 0])
		if int(held[1]) < int(tv(tank, "x_clar_max", 400.0)):
			e.set_meta("clar", [float(held[0]) + dmg * n, int(held[1]) + n])
			e.set_meta("clar_k", tank)
	return false


## When a landing stack counts as born (Rad Syrup aged in the tank lands already old).
func born(tank: int, lc: float) -> float:
	if has(tank, "x_lead"):
		return lc - minf(tv(tank, "x_lead_max", 8.0), _lead_t * tv(tank, "x_lead", 0.1))
	return lc


## The stacks landed on e (n of them).
func landed(e, tank: int, n: int, lc: float, burn_s: float) -> void:
	e.set_meta("lf%d" % tank, run.clock)
	if has(tank, "x_batter") and not e.has_meta("bat_t"):
		e.set_meta("bat_t", run.clock)
	if has(tank, "x_slip1") and run.clock - float(e.get_meta("slip1", -99.0)) >= tv(tank, "x_slip1_cd", 6.0):
		e.set_meta("slip1", run.clock)                       # round 7: Lard takes its feet away (again every few seconds)
		e.stun = maxf(e.stun, tv(tank, "x_slip1") * (0.4 if e.boss else 1.0))
	if has(tank, "x_sick") and not e.has_meta("sick_t"):
		e.set_meta("sick_t", run.clock)
	if has(tank, "x_fresh") and e.burns.has(tank):           # Napalm never dries
		e.burns[tank].refresh(lc, burn_s)
	var ig := tk("x_ignite")                                 # round 5: Lard takes the next fuel's flame
	if ig >= 0 and tank != ig:
		var ln := _stacks(e, ig)
		if ln > 0:
			e.burns[ig].clear()
			_give(e, tank, int(ln * tv(ig, "x_ignite")), 1.0, false)
			_count("ignite", ln)
	if has(tank, "x_fresh") and tv(tank, "x_fresh_per") > 0.0:
		e.set_meta("fresh", int(e.get_meta("fresh", 0)) + n)
	if has(tank, "x_bowl") and run.clock - float(e.get_meta("bowl", -99.0)) >= tv(tank, "x_bowl_cd", 2.0) and not e.boss:
		e.set_meta("bowl", run.clock)                        # round 3: Lard: it slips and bowls into the ones beside it
		e.position.x += tv(tank, "x_bowl_push", 40.0)
		var share := int(_stacks(e, tank) * tv(tank, "x_bowl_share", 0.3))
		for o in _around(e.position + e.hit_offset, tv(tank, "x_bowl_r", 80.0), e):
			o.stun = maxf(o.stun, tv(tank, "x_bowl") * (0.5 if o.boss else 1.0))
			_give(o, tank, share, 1.0, false)
		e.stun = maxf(e.stun, tv(tank, "x_bowl"))
		_count("bowl")
	if has(tank, "x_wl"):
		e.set_meta("wl", int(e.get_meta("wl", 0)) + n)
	if has(tank, "x_dose"):
		e.set_meta("dose", int(e.get_meta("dose", 0)) + n)
	if has(tank, "x_slip") and run.clock - float(e.get_meta("slip", -99.0)) >= tv(tank, "x_slip_cd", 2.0) and not e.boss:
		e.set_meta("slip", run.clock)
		e.position.x += tv(tank, "x_slip")
		_count("slip")
	if _stun_volley > 0.0 and not _stun_skip.has(e):
		e.stun = maxf(e.stun, _stun_volley * (0.5 if e.boss else 1.0))


## After a volley of `units` from `tank` landed on `hits`.
func after_volley(tank: int, hits: Array, units: int) -> void:
	var g := tk("x_grease")                                  # Lard rides the other tank's fuel
	if g >= 0 and tank != g and not hits.is_empty():
		_grease_acc += units
		var every := maxf(1.0, tv(g, "x_grease"))
		var n := int(_grease_acc / every)
		if n > 0:
			_grease_acc -= n * every
			for e in hits:
				_give(e, g, n)
			_count("grease", n * hits.size())
	g = tk("x_gsplash")                                      # round 3: Lard greases the other tank's fuel: it splashes
	if g >= 0 and tank != g and not hits.is_empty():
		var n3 := int(maxf(1.0, round(units * tv(g, "x_gsplash"))))
		var hit := {}
		for e in hits:
			hit[e] = true
		var grid: Dictionary = run.effects.chain_grid(hit)
		var got := {}
		var r: float = tv(g, "x_gsplash_r", 70.0)
		for e in hits:
			for o in run.effects.chain_pool(grid, e.position):
				if got.has(o) or o.dead:
					continue
				if e.position.distance_to(o.position) <= e.radius + o.radius + r:
					got[o] = true
		for o in got:
			_give(o, tank, n3)
		if not got.is_empty():
			_count("gsplash", got.size())
	if has(tank, "x_sparks") and not hits.is_empty():        # round 6: Thermite on armor throws sparks behind
		var skip := {}
		for e in hits:
			skip[e] = true
		var thrown := 0
		for e in hits:
			if float(e.pools["armor"]) <= 0.0 or thrown >= 6:
				continue
			thrown += 1
			for o in run.effects._nearest(e.position, int(tv(tank, "x_sparks_n", 2.0)), tv(tank, "x_sparks_r", 130.0), skip):
				_give(o, tank, int(maxf(1.0, units * tv(tank, "x_sparks"))))
				skip[o] = true
		if thrown > 0:
			_count("sparks", thrown)
	if has(tank, "x_rocket") and not hits.is_empty():        # Hooch: every few seconds of fire, a rocket at the far end
		_rocket_t += units / maxf(1.0, float(run.player.thrower.flow))
		if _rocket_t >= tv(tank, "x_rocket_s", 3.0):
			_rocket_t = 0.0
			var far = hits[0]
			for e in hits:
				if e.position.x > far.position.x:
					far = e
			for o in _around(far.position + far.hit_offset, tv(tank, "x_rocket_r", 110.0)):
				_give(o, tank, int(tv(tank, "x_rocket")))
				o.last_hit = run.clock
			_count("rocket")
	if _kick_now and has(tank, "x_kick"):
		_kick_now = false
		for e in hits:
			_give(e, tank, int(tv(tank, "x_kick")))
			# LAB (archetypes): "x_kick_rest": a mutant a kick has stunned is not stunned by one again for that many seconds (0: as shipped)
			var rest := tv(tank, "x_kick_rest", 0.0)
			if rest > 0.0:
				if run.clock - float(_kick_rest.get(e.get_instance_id(), -99.0)) < rest:
					continue
				_kick_rest[e.get_instance_id()] = run.clock
			e.stun = maxf(e.stun, tv(tank, "x_kick_stun") * (0.5 if e.boss else 1.0))
		_count("kick")
	if has(tank, "x_cap") and _cap >= 1.0 and not hits.is_empty():      # Ion Gel: the capacitor lets go
		var n2 := int(_cap)
		_cap = 0.0
		var first = hits[0]
		_give(first, tank, n2)
		first.stun = maxf(first.stun, tv(tank, "x_cap_stun") * (0.5 if first.boss else 1.0))
		for o in run.effects._nearest(first.position, int(tv(tank, "x_cap_arcs", 3.0)), 200.0, {first: true}):
			o.stun = maxf(o.stun, tv(tank, "x_cap_stun") * (0.5 if o.boss else 1.0))
			_give(o, tank, n2)
		_count("cap", n2)
		_word(first.position + first.hit_offset + Vector2(0, -first.height * 0.4), "BOLT", Color("b8f8ff"))


# ======================================================================= a burn tick
## Added to every fuel's multiplier on this mutant this tick.
func enemy_bonus(e, t: float) -> float:
	var m := 0.0
	if e.has_meta("wound"):                                  # Thermite: an open wound
		m += float(e.get_meta("wound"))
	if float(e.get_meta("ovl", -99.0)) > t:                  # round 5: Ion Gel: overloaded
		m += float(e.get_meta("ovl_b", 1.0))
	var sb := tk("x_slickall")                               # v0.9.42: Lard: what is slick takes more
	if sb >= 0 and t - e.last_hit <= tv(sb, "x_slickall_s", 1.0):
		m += tv(sb, "x_slickall_bonus")
	var sk2 := tk("x_sick")                                  # v0.9.42: Rad Syrup: the sicker, the softer
	if sk2 >= 0 and e.has_meta("sick_t"):
		m += tv(sk2, "x_sick_dmg") * minf(tv(sk2, "x_sick_cap", 0.5), tv(sk2, "x_sick") * floorf((t - float(e.get_meta("sick_t"))) / tv(sk2, "x_sick_s", 2.0)))
	if e.has_meta("crisp") and bool(e.get_meta("crisp")):    # Fryer Oil: crispy
		m += float(e.get_meta("crisp_b", 0.5))
	return m


## Added to one fuel's multiplier on this mutant this tick.
func tick_bonus(e, key: int, t: float) -> float:
	var m := 0.0
	if has(key, "x_door") and float(e.get_meta("door", -99.0)) > t:
		m += tv(key, "x_door")
	if has(key, "x_dose"):
		m += minf(tv(key, "x_dose_cap", 1.5), tv(key, "x_dose") * int(e.get_meta("dose", 0)))
	if has(key, "x_fresh") and e.has_meta("fresh"):
		m += minf(tv(key, "x_fresh_cap", 2.0), tv(key, "x_fresh_per") * int(e.get_meta("fresh")))
	if has(key, "x_heavy"):
		m += tv(key, "x_heavy")
	if has(key, "x_basket") and t - e.last_hit <= 0.3:
		m += tv(key, "x_basket")
	if has(key, "x_tender") and not _shelled(e):
		m += tv(key, "x_tender_health", 0.3)
	if has(key, "x_seep") and not _shelled(e):               # v0.9.42: Napalm that got through bites deeper
		m += tv(key, "x_seep_health")
	return m


func tick_mults(e, key: int, mults: Dictionary, t: float) -> void:
	if has(key, "x_lance"):
		mults["armor"] = float(mults["armor"]) * (1.0 + tv(key, "x_lance", 0.5))
	if has(key, "x_ground") and float(e.get_meta("ground", -99.0)) > t:      # Ion Gel: grounded
		mults["armor"] = maxf(float(mults["armor"]), float(mults["shield"]))
		mults["health"] = maxf(float(mults["health"]), float(mults["shield"]))
	if has(key, "x_floor"):                                  # round 3: this fuel bites shells at this much or better
		mults["shield"] = maxf(float(mults["shield"]), tv(key, "x_floor"))
		mults["armor"] = maxf(float(mults["armor"]), tv(key, "x_floor"))
	if has(key, "x_floor_h"):
		mults["health"] = maxf(float(mults["health"]), tv(key, "x_floor_h"))
		mults["armor"] = maxf(float(mults["armor"]), tv(key, "x_floor_h"))
	if has(key, "x_basket2") and t - e.last_hit <= 0.3:      # Fryer Oil cooks the shell of what is in the stream
		mults["shield"] = maxf(float(mults["shield"]), tv(key, "x_basket2"))
		mults["armor"] = maxf(float(mults["armor"]), tv(key, "x_basket2"))
	# v0.9.70: Cracked Open: a boss is cracked open as soon as Thermite has its armor under x_crackstun_at of its
	# full weight (its armor breaks late, and by then the fight is nearly over)
	if (e.boss or tv(key, "x_crackstun_all") > 0.0) and e.cracked <= 0.0 and has(key, "x_crackstun_at") and float(e.max_pools["armor"]) > 0.0 \
			and float(e.pools["armor"]) < float(e.max_pools["armor"]) * tv(key, "x_crackstun_at"):
		e.cracked = tv(key, "x_crackstun")
		_count("crackboss_open" if e.boss else "crack_open")
		if e.elite:
			_word(e.position + e.hit_offset + Vector2(0, -40), "CRACKED OPEN", Color("ffd27a"), 22)
	if has(key, "x_crack"):                                  # Hooch cracks a shell that is under half
		for pool in ["shield", "armor"]:
			if float(e.pools[pool]) > 0.0 and float(e.pools[pool]) < float(e.max_pools[pool]) * 0.5:
				mults[pool] = float(mults[pool]) * (1.0 + tv(key, "x_crack"))
	var sk := tk("x_slick")                                  # Lard greases a shell for the other fuels
	if sk >= 0 and key != sk:
		var ls := _stacks(e, sk)
		if ls > 0:
			var b := 1.0 + minf(tv(sk, "x_slick_cap", 1.0), tv(sk, "x_slick") * ls)
			mults["shield"] = float(mults["shield"]) * b
			mults["armor"] = float(mults["armor"]) * b
	var br := tk("x_breach")                                 # Thermite keeps the armor open for the others
	if br >= 0 and key != br and _stacks(e, br) > 0:
		mults["armor"] = maxf(float(mults["armor"]), 1.0) * (1.0 + tv(br, "x_breach"))
	var ph := tk("x_parallel_h")                             # round 7: Lard lends the other fuel its bite on meat
	if ph >= 0 and key != ph:
		mults["health"] = maxf(float(mults["health"]), tv(ph, "x_parallel_h"))
	var p := tk("x_parallel")                                # Ion Gel in a tank lets the other fuel at shields
	if p >= 0 and key != p:
		mults["shield"] = maxf(float(mults["shield"]), tv(p, "x_parallel"))
	var f := tk("x_tender")                                  # Fryer Oil softens a shell for the others
	if f >= 0 and _touched(e, f):                            # (v0.9.42: every fuel, Fryer Oil too)
		mults["shield"] = float(mults["shield"]) * (1.0 + tv(f, "x_tender"))
		mults["armor"] = float(mults["armor"]) * (1.0 + tv(f, "x_tender"))


## Before a fuel's stacks are pruned this tick.
func pre_prune(e, key: int, b: BurnStacks, lc: float) -> void:
	if has(key, "x_hold") and float(e.pools["armor"]) > 0.0 and b.stack_count <= int(tv(key, "x_hold_max", 300.0)):
		b.refresh(lc, float(_prof(key)["burn"]))             # round 5: Thermite doesn't burn out while there is armor to eat
	if has(key, "x_clean"):                                  # round 5: a Hooch stack that burns out takes a bite of the top pool
		var n0: int = b.stack_count
		b.prune(lc)
		var gone: int = n0 - b.stack_count
		if gone > 0 and not e.dead:
			var pool := "shield" if float(e.pools["shield"]) > 0.0 else ("armor" if float(e.pools["armor"]) > 0.0 else "health")
			var bite: float = float(e.pools[pool]) * minf(0.5, tv(key, "x_clean") * gone) * (0.25 if e.boss else 1.0)
			e.lab_cut(pool, maxf(0.0, float(e.pools[pool]) - bite), "exotic")
			e.num_acc += bite
			e.last_damage = run.clock
			if pool != "health" and float(e.pools[pool]) <= 0.0:
				if pool == "shield":
					e.shield_event = true
				else:
					e.armor_event = true
	if has(key, "x_half"):                                   # Rad Syrup: half of what runs out starts again
		var n := b.prune_keep(lc, float(_prof(key)["burn"]), tv(key, "x_half", 0.5))
		if n > 0:
			_count("half", n)
	if has(key, "x_glow") and run.clock - _rad_fire_t > 0.3 and run.clock - _rad_fire_t <= tv(key, "x_glow_s", 4.0):
		b.age_all(Balance.TICK_INTERVAL * (tv(key, "x_glow", 2.0) - 1.0))


## A fuel's tick on one mutant. True: the rule dealt it (the usual shield, armor, health order is skipped).
func direct(e, key: int, raw: float, b: BurnStacks, t: float, base_frac := 1.0) -> bool:
	if has(key, "x_seep") and _shelled(e):                   # Napalm seeps through the shell
		e.lab_cut("health", maxf(0.0, float(e.pools["health"]) - raw * float(_prof(key)["mult_health"]) * tv(key, "x_seep")), "exotic")
		e.num_acc += raw * float(_prof(key)["mult_health"]) * tv(key, "x_seep")
		return true
	if has(key, "x_hard2") and _shelled(e) and b.damage_sum > 0.0:     # round 3: the aged part bites shells harder
		var un: float = raw * clampf(base_frac, 0.0, 1.0)
		var m2: Dictionary = _mults(key)
		e.apply_burn(un, m2)
		m2["shield"] = float(m2["shield"]) * (1.0 + tv(key, "x_hard2"))
		m2["armor"] = float(m2["armor"]) * (1.0 + tv(key, "x_hard2"))
		e.apply_burn(raw - un, m2)
		return true
	if has(key, "x_hard") and _shelled(e) and b.damage_sum > 0.0:      # Rad Syrup: the aged part goes through
		var unaged: float = raw * clampf(base_frac, 0.0, 1.0)      # base_frac: the unaged burn's share of this tick
		var aged: float = raw - unaged
		e.apply_burn(unaged, _mults(key))
		if aged > 0.0:
			e.lab_cut("health", maxf(0.0, float(e.pools["health"]) - aged * float(_prof(key)["mult_health"]) * tv(key, "x_hard")), "exotic")
			e.num_acc += aged
		return true
	return false


## Once a tick for each living mutant, after its burns. Returns a slow (0-1).
func enemy_tick(e, t: float, lc: float) -> float:
	var slow := 0.0
	var k := tk("x_tar")                                     # Napalm: a tar pit
	if k >= 0:
		var n := _stacks(e, k)
		if n > 0:
			slow = minf(tv(k, "x_tar_cap", 0.5), tv(k, "x_tar") * n)
			e.set_meta("stuck", slow >= tv(k, "x_tar_cap", 0.5) - 0.001)
		else:
			e.set_meta("stuck", false)
	k = tk("x_slickall")                                     # round 6: Lard: whatever the gun hits loses its footing
	if k >= 0 and t - e.last_hit <= tv(k, "x_slickall_s", 1.0):
		slow = maxf(slow, tv(k, "x_slickall"))
	k = tk("x_gout")
	if k >= 0 and float(e.get_meta("gout", -99.0)) > t:
		slow = maxf(slow, tv(k, "x_gout"))
	k = tk("x_sick")                                         # round 7: Rad Syrup: the longer since the first dose, the slower
	if k >= 0 and e.has_meta("sick_t"):
		slow = maxf(slow, minf(tv(k, "x_sick_cap", 0.5), tv(k, "x_sick") * floorf((t - float(e.get_meta("sick_t"))) / tv(k, "x_sick_s", 2.0))))
	k = tk("x_stiff")                                        # Fryer Oil: fried stiff
	if k >= 0 and _touched(e, k, tv(k, "x_stiff_s", 1.5)):
		slow = maxf(slow, tv(k, "x_stiff"))
	k = tk("x_hardglow")                                     # Rad Syrup: under half health it glows hard, once
	if k >= 0 and not e.has_meta("hg") and _touched(e, k) and not _shelled(e) and e.health_frac() < 0.5:
		e.set_meta("hg", true)
		e.stun = maxf(e.stun, tv(k, "x_hardglow_stun", 1.5) * (0.5 if e.boss else 1.0))
		if tv(k, "x_hardglow_bonus") > 0.0:                  # v0.9.42: and it takes more from everything for a while
			e.set_meta("ovl", t + tv(k, "x_hardglow_s", 6.0))
			e.set_meta("ovl_b", tv(k, "x_hardglow_bonus"))
		for o in _around(e.position + e.hit_offset, tv(k, "x_hardglow_r", 90.0), e):
			_give(o, k, int(tv(k, "x_hardglow")), 1.0, false)
		_count("hardglow")
	k = tk("x_shred")                                        # round 5: Lard renders the shell down
	if k >= 0 and _stacks(e, k) > 0 and _shelled(e):
		var f: float = tv(k, "x_shred") * (0.25 if e.boss else 1.0)
		for pool in ["shield", "armor"]:
			if float(e.pools[pool]) > 0.0:
				var bite: float = maxf(float(e.pools[pool]) * f, float(e.max_pools[pool]) * f * 0.25)
				e.lab_cut(pool, maxf(0.0, float(e.pools[pool]) - bite), "exotic")
				e.num_acc += bite
				if float(e.pools[pool]) <= 0.0:
					if pool == "shield":
						e.shield_event = true
					else:
						e.armor_event = true
		e.last_damage = t
	if e.has_meta("clar") and not _shelled(e):               # Lard: the held stacks go off
		var held: Array = e.get_meta("clar")
		var ck := int(e.get_meta("clar_k", 0))
		e.remove_meta("clar")
		if int(held[1]) > 0:
			var p: Dictionary = _prof(ck)
			BurnStacks.src = BurnStacks.SRC_EXOTIC
			e.add_stacks(ck, float(held[0]) / float(held[1]) * tv(ck, "x_clar", 1.0), int(held[1]), lc + float(p["burn"]), lc)
			_count("clar", int(held[1]))
	if e.has_meta("mt"):                                     # Thermite: molten armor running over it
		var mt: Array = e.get_meta("mt")
		if t <= float(mt[1]):
			e.lab_cut("health", maxf(0.0, float(e.pools["health"]) - float(mt[0])), "exotic")
			e.num_acc += float(mt[0])
			e.last_damage = t
		else:
			e.remove_meta("mt")
	k = tk("x_crisp")                                        # Fryer Oil: 4 s in the oil and it's crispy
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
	k = tk("x_crit")                                         # Rad Syrup: critical mass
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
func tick(t: float) -> void:
	_sec += Balance.TICK_INTERVAL
	if _sec < 1.0:
		return
	_sec -= 1.0
	for ckey in ["x_contagion", "x_aura"]:                   # Napalm sticks to what touches it; Rad Syrup glows on its neighbours
		var k := tk(ckey)
		if k < 0:
			continue
		_spread_touch(k, tv(k, ckey), tv(k, ckey + "_touch", 40.0), ckey.substr(2))


func _spread_touch(k: int, amount: float, touch: float, label: String) -> void:
	if true:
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
## Cracked Open on one mutant: it is open for good (v0.9.70: Enemy.cracked, a true multiplier on everything it
## takes; it was +200% for 6 s added to the pile of other bonuses), and everything near it is stunned.
func _crack_open(e, k: int, _t: float) -> void:
	e.cracked = maxf(e.cracked, tv(k, "x_crackstun"))
	for o in _around(e.position + e.hit_offset, tv(k, "x_crackstun_r", 110.0)):
		o.stun = maxf(o.stun, tv(k, "x_crackstun_stun", 1.0) * (0.5 if o.boss else 1.0))


func shell_broke(e, pool: String) -> void:
	var t: float = run.clock
	var k := tk("x_door")                                    # Hooch: first through the door
	if k >= 0:
		e.set_meta("door", t + tv(k, "x_door_s", 2.0))
	k = tk("x_doorblast")                                    # round 6: Hooch: the door blows in
	if k >= 0 and _touched(e, k):
		for o in _around(e.position + e.hit_offset, tv(k, "x_doorblast_r", 110.0), e):
			_give(o, k, int(tv(k, "x_doorblast")))
			o.stun = maxf(o.stun, tv(k, "x_doorblast_stun") * (0.5 if o.boss else 1.0))
		_count("doorblast")
	if pool == "armor":
		k = tk("x_crackstun")                                # round 7: Thermite: the armor comes off with a bang
		if k >= 0 and _touched(e, k):
			_crack_open(e, k, t)
			# v0.9.69: the break jumps. The weakest armor within reach of the one that just broke breaks too, and
			# the next from there, x_crackstun_links times for each break Thermite makes. A boss's armor is not
			# broken by a jump: it loses x_crackstun_boss of its full weight and the chain ends there.
			var at = e
			var seen := {e: true}
			for link in int(tv(k, "x_crackstun_links")):
				var next = null
				for o in _around(at.position + at.hit_offset, tv(k, "x_crackstun_r", 110.0), at):
					if seen.has(o) or o.dead or float(o.pools["armor"]) <= 0.0:
						continue
					if next == null or float(o.pools["armor"]) < float(next.pools["armor"]):
						next = o
				if next == null:
					break
				seen[next] = true
				if next.boss:
					next.lab_cut("armor", maxf(0.0, float(next.pools["armor"]) - float(next.max_pools["armor"]) * tv(k, "x_crackstun_boss")), "exotic")
					if tv(k, "x_crackstun_bossopen") > 0.0:      # LAB knob (night0970): a jump onto a boss cracks it open too
						next.cracked = maxf(next.cracked, tv(k, "x_crackstun"))
					_count("crackboss")
					break
				next.lab_cut("armor", 0.0, "exotic")
				_crack_open(next, k, t)
				_count("crackchain")
				# v0.9.70: a spark from the one that broke to the next
				run.effects.bursts.append({"pos": next.position + next.hit_offset, "radius": 18.0, "t": 0.0, "color": Color("ffd27a"), "from": at.position + at.hit_offset})
				at = next
			if at != e:
				_word(at.position + at.hit_offset + Vector2(0, -30), "CRACKED", Color("ffd27a"), 18)
			_count("crackstun")
		for key2 in ["x_spray", "x_temper"]:
			k = tk(key2)
			if k < 0 or not _touched(e, k):
				continue
			if key2 == "x_spray":                            # round 3: the molten armor sprays the armor around it
				var raw2: float = float(e.max_pools["armor"]) * tv(k, "x_spray") / maxf(0.01, float(_prof(k)["mult_armor"]))
				for o in _around(e.position + e.hit_offset, tv(k, "x_spray_r", 130.0), e):
					Enemy.src = "exotic"
					o.apply_burn(raw2, _mults(k))
					o.last_damage = t
				_count("spray")
			else:
				_temper_units = mini(int(tv(k, "x_temper_max", 240.0)), _temper_units + int(tv(k, "x_temper_units", 40.0)))
				_count("temper")
		for key in ["x_smelt", "x_meltthru", "x_wound", "x_plate"]:
			k = tk(key)
			if k < 0 or not _touched(e, k):
				continue
			match key:
				"x_smelt":
					run.player.thrower.refill(k, tv(k, "x_smelt"))
					run.mats["scrap"] += 1.0 * e.loot_mult
					for o in _around(e.position + e.hit_offset, tv(k, "x_smelt_r", 120.0), e):
						_give(o, k, int(tv(k, "x_smelt_splash")))
					_count("smelt")
				"x_meltthru":
					var secs := tv(k, "x_meltthru_s", 3.0)
					var per: float = float(e.max_pools["armor"]) * tv(k, "x_meltthru") / maxf(1.0, secs / Balance.TICK_INTERVAL)
					e.set_meta("mt", [per, t + secs])
					_count("meltthru")
				"x_wound":
					e.set_meta("wound", tv(k, "x_wound"))
					_count("wound")
				"x_plate":
					_plates = mini(int(tv(k, "x_plate_max", 3.0)), _plates + int(tv(k, "x_plate")))
					_count("plate")
	else:
		k = tk("x_emp")                                      # Ion Gel: the popped shield blows
		if k >= 0 and _touched(e, k):
			var c: Vector2 = e.position + e.hit_offset
			var raw: float = float(e.max_pools["shield"]) * tv(k, "x_emp") / maxf(0.01, float(_prof(k)["mult_shield"]))
			for o in _around(c, tv(k, "x_emp_r", 120.0), e):
				Enemy.src = "exotic"
				o.apply_burn(raw, _mults(k))
				o.last_damage = t
			_count("emp")
			if not run.sim:
				run.effects.bursts.append({"pos": c, "radius": tv(k, "x_emp_r", 120.0), "t": 0.0, "color": Color("b8f8ff")})
		k = tk("x_overload")
		if k >= 0 and _touched(e, k):
			e.set_meta("ovl", t + tv(k, "x_overload_s", 4.0))
			e.set_meta("ovl_b", tv(k, "x_overload"))
			e.stun = maxf(e.stun, tv(k, "x_overload_stun", 1.0) * (0.5 if e.boss else 1.0))
			for o in _around(e.position + e.hit_offset, tv(k, "x_overload_r", 0.0), e):
				o.stun = maxf(o.stun, tv(k, "x_overload_stun", 1.0) * (0.5 if o.boss else 1.0))
			_count("overload")
		k = tk("x_ground")
		if k >= 0 and _stacks(e, k) > 0:
			e.set_meta("ground", t + tv(k, "x_ground", 2.0))
			_count("ground")


func on_kill(e, kcounts: Dictionary, center: Vector2) -> void:
	var th = run.player.thrower
	var ks := {}
	for key in kcounts:
		ks[int(key)] = int(kcounts[key])
	for i in run.lo["tanks"].size():                          # a flashed volley leaves no stacks: go by what hit it last
		if not ks.has(i) and run.clock - float(e.get_meta("lf%d" % i, -99.0)) <= 1.5:
			ks[i] = 0
	for key in ks:
		var k := int(key)
		var n := int(ks[key])
		var lc: float = e.local_clock(run.clock)
		if has(k, "x_render"):                               # Lard: rendered down into fuel
			var units: float = tv(k, "x_render") * e.loot_mult * (3.0 if e.elite else 1.0)
			var room: float = float(th.tanks[k]["capacity"]) - float(th.fuel[k])
			th.refill(k, units)
			var over := int(units - maxf(0.0, room)) if tv(k, "x_render_glob") <= 0.0 else int(units * tv(k, "x_render_glob"))
			if over > 0:
				for o in run.effects._nearest(center, int(tv(k, "x_render_n", 1.0)), 400.0, {e: true}):
					_give(o, k, over)
			_count("render")
		if has(k, "x_bomb"):                                 # Lard: Grease Bomb, by weight
			var size: float = clampf(float(e.data.get("radius", 20.0)) / 20.0, 0.6, 2.5) * (1.3 if e.elite else 1.0)
			var st := int(round((tv(k, "x_bomb") + n * tv(k, "x_bomb_share", 0.15)) * size))
			run.effects.explode(center, tv(k, "x_bomb_r", 100.0) * (0.7 + 0.3 * size), k, st, _prof(k)["color"])
			_count("bomb")
		if has(k, "x_plague") and e.burns.has(k):            # Napalm: every stack passes on
			var near2: Array = run.effects._nearest(e.position, 1, tv(k, "x_plague_reach", 220.0), {e: true})
			if not near2.is_empty():
				var o = near2[0]
				var now: float = o.local_clock(run.clock)
				for lot in e.burns[k].sample(minf(1.0, tv(k, "x_plague")), lc):
					BurnStacks.src = BurnStacks.SRC_EXOTIC
					o.add_stacks(k, float(lot[1]), int(lot[2]), now + float(lot[0]), -1.0, int(lot[3]))
				_count("plague", n)
		if has(k, "x_fireball") and e.burns.has(k):          # Hooch: what was left goes up
			var left: float = e.burns[k].remaining_damage(lc) * tv(k, "x_fireball")
			if left > 0.0:
				for o in _around(center, tv(k, "x_fireball_r", 90.0), e):
					Enemy.src = "exotic"
					o.apply_burn(left, _mults(k))
					o.last_damage = run.clock
				_count("fireball")
				if not run.sim:
					run.effects.bursts.append({"pos": center, "radius": tv(k, "x_fireball_r", 90.0), "t": 0.0, "color": _prof(k)["color"]})
		if has(k, "x_dirty"):                                # Rad Syrup: a dirty bomb
			var lots: Array = e.burns[k].sample_aged(minf(1.0, tv(k, "x_dirty_share", 0.34)), lc) if e.burns.has(k) else []
			for o in run.effects._nearest(e.position, int(tv(k, "x_dirty")), tv(k, "x_dirty_reach", 160.0), {e: true}):
				var now2: float = o.local_clock(run.clock)
				for lot in lots:
					BurnStacks.src = BurnStacks.SRC_EXOTIC
					o.add_stacks(k, float(lot[1]), int(lot[2]), now2 + float(lot[0]), now2 - float(lot[3]), int(lot[4]))
				_give(o, k, int(tv(k, "x_dirty_stacks")), 1.0, false)
			_count("dirty")
		if has(k, "x_killstun"):                             # round 8: Hooch: a kill is a flashbang
			for o in _around(center, tv(k, "x_killstun_r", 110.0), e):
				o.stun = maxf(o.stun, tv(k, "x_killstun") * (0.5 if o.boss else 1.0))
				_give(o, k, int(tv(k, "x_killstun_stacks", 4.0)), 1.0, false)
			_count("killstun")
		if has(k, "x_chainfire"):                            # round 6: Hooch: the kill lights the nearest
			for o in run.effects._nearest(e.position, int(tv(k, "x_chainfire_n", 3.0)), tv(k, "x_chainfire_r", 200.0), {e: true}):
				_give(o, k, int(tv(k, "x_chainfire")))
			_count("chainfire")
		if has(k, "x_splash"):                               # round 3: Fryer Oil: a kill spits hot oil
			run.effects.explode(center, tv(k, "x_splash_r", 110.0), k, int(tv(k, "x_splash")), _prof(k)["color"])
			_count("splash")
		if has(k, "x_season"):
			_season += 1
		if has(k, "x_crisp") and bool(e.get_meta("crisp", false)):      # v0.9.42: a crispy one renders fuel back
			th.refill(k, tv(k, "x_crisp_fuel") * e.loot_mult)


## A mutant reached the pig. True: it is thrown back instead (it isn't used up).
func bounce(e) -> bool:
	var k := tk("x_guard")                                   # Fryer Oil: splash guard, once a mutant
	if k >= 0 and _stacks(e, k) > 0 and not e.has_meta("guard") and not e.boss:
		e.set_meta("guard", true)
		e.position.x += tv(k, "x_guard_push", 80.0)
		_give(e, k, int(tv(k, "x_guard")), 1.0, false)
		_count("guard")
		return true
	return false


## A mutant reached the pig. True: the hit does nothing.
func contact(e) -> bool:
	var k := tk("x_tar")
	if k >= 0 and bool(e.get_meta("stuck", false)):          # (v0.9.41 sizing: every other hit from a stuck mutant, not all)
		_slip_flip = not _slip_flip
		if _slip_flip:
			negated += 1
			_count("stuck")
			return true
	if _plates > 0:
		_plates -= 1
		negated += 1
		_count("plate_used")
		return true
	k = tk("x_faraday")
	if k >= 0 and _faraday_cd <= 0.0:
		var th = run.player.thrower
		if float(th.fuel[k]) >= float(th.tanks[k]["capacity"]) * 0.5:
			_faraday_cd = tv(k, "x_faraday", 10.0)
			negated += 1
			_count("faraday")
			return true
	k = tk("x_slip")
	if k >= 0 and _stacks(e, k) > 0:                         # half damage: every other such hit does nothing
		_slip_flip = not _slip_flip
		if _slip_flip:
			negated += 1
			_count("slip_soft")
			return true
	return false
