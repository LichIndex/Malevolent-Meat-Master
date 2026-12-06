class_name Flamethrower
extends Node2D
## The weapon, sitting at the muzzle. Several tanks may be mounted; one fires
## at a time and the pig swaps between them. Every unit spent is reported via
## `units_fired`; the Run applies one burn stack per unit to every mutant in
## the cone. Heat builds while firing and escalates into damage at the cap.

signal units_fired(units: int, tank: int)
signal ran_dry
signal swapped(tank: int)
signal overheating(delta: float)     # emitted every frame the gun sits at max heat while firing
signal vented(heat_spent: float, radius: float)
signal locked(seconds: float)
signal burst(stacks: int, radius: float)

var tanks: Array = []                # profiles from GameState.compute_loadout()
var fuel: Array = []                 # current fuel per tank
var active := 0
var flow := 8.0
var cone_deg := 24.0
var range_px := 500.0
const FX := Balance.FIELD
var heat := 0.0
var heat_cap := 100.0
var cool := 25.0
var enabled := true
var trigger := false
var firing := false
var dry := false
var swap_t := 0.0
var xr = null                        # RunExoticRules
var bot_trigger := -1                # balance lab bots: 0 or 1 overrides the fire button

var _acc := 0.0
var _since_fire := 99.0
var crowd := 0                       # mutants within close range (set by the Run each tick)
var _spool_t := 0.0                  # seconds of held fire (Spool-Up Coil)
var _store := 0.0                    # stored pressure, seconds (Accumulator)
var _last_swap := -99.0
var _clock := 0.0
var _units_total := 0                # every unit fired
var _cooker_t := 0.0                 # Pressure Cooker window left
var _cooker_cd := 0.0
var _venting := 0.0
var _vent_cd := 0.0
var _fuel_units := {}                # fuel id -> units fired this run
var field_live := false              # mutants on the field (set by the Run each tick): Pent-Up / Capacitor charge only then
var _lock := 0.0                     # lockout left (s): no firing while the gun vents to 0
var _lock_total := 0.0
var _lock_heat := 0.0
var _streak_t := 0.0                 # this hold: seconds, heat from units, heat added to meet the floor
var _streak_heat := 0.0
var _streak_extra := 0.0
var _focus := 0.0                    # Fixated: the bonus so far, and the fuel it is on
var _focus_fuel := ""
var _pent := 0.0                     # Pent-Up: the charge
var charge := 0.0                    # 0 to 1 (Capacitor)
var _opener_left := 0
var _lastcall_str := 0.0             # 0..1 strength of Last Call's five-piece bonus
var _steady := false                 # Steady Aim: the next unit after a 2 s pause applies more stacks
var locks := 0                       # lockouts this run (the lab reads it)
var _rng := RandomNumberGenerator.new()
var _fire_t := 0.0
var _flames: CPUParticles2D
var _smoke: CPUParticles2D
var _pilot: AnimatedSprite2D
var _glow: Sprite2D


func setup(lo: Dictionary) -> void:
	tanks = lo["tanks"]
	fuel = []
	for t in tanks:
		fuel.append(float(t["capacity"]))
	_rng.seed = 12345 if RunController.sim else int(Time.get_ticks_usec())
	flow = lo["flow"]
	cone_deg = lo["cone"]
	range_px = lo["range"]
	heat_cap = lo["heat_cap"]
	cool = lo["cool"]
	_lastcall_str = minf(1.0, float(lo.get("t5fx", {}).get("lastcall", 0.0)))


func profile() -> Dictionary:
	return tanks[active]


func warm() -> bool:
	return heat >= heat_cap * Balance.HEAT_WARN


func overheated() -> bool:
	return heat >= heat_cap - 0.001


## A mechanic's value on the active tank (lanes and global sets ride on every tank).
func mech(key: String, default := 0.0) -> float:
	if tanks.is_empty():
		return default
	return float(profile()["behaviors"].get(key, default))


## Overheating can't hurt the pig while a Pressure Cooker window is open.
func cooker_open() -> bool:
	return _cooker_t > 0.0


## Firing on past 100% heat (half flow, the pig burning).
func redline() -> bool:
	return firing and overheated() and not cooker_open()


## The gun is locked out (it hit 100% heat) and venting.
func locked_out() -> bool:
	return _lock > 0.0


func lock_left() -> float:
	return _lock


## Fixated's bonus right now (the fuel it's on), and Pent-Up's charge.
func focus() -> float:
	return _focus


func focus_fuel() -> String:
	return _focus_fuel


func pent() -> float:
	return _pent


func _focus_rate() -> float:
	return mech("fixated")


func _pent_rate() -> float:
	return mech("pent_up")


## Extra stack damage the gun adds to every unit of a tank right now:
## running hot, fever, Fixated, Pent-Up and Dregs. 0 = none (+0%).
func unit_bonus(tank: int) -> float:
	if tank < 0 or tank >= tanks.size():
		return 0.0
	var b: Dictionary = tanks[tank]["behaviors"]
	var bonus := 0.0
	var share := heat / maxf(1.0, heat_cap)
	if share >= 0.5:
		bonus += float(tanks[tank].get("hot_pct", 0.0))
	bonus += (float(b.get("fever", 0.0)) + float(b.get("heat_damage", 0.0))) * share
	if _focus > 0.0 and String(tanks[tank].get("fuel", "")) == _focus_fuel and float(b.get("fixated_own", 0.0)) <= 0.0:
		bonus += _focus
	bonus += _pent
	var dregs := float(b.get("dregs", 0.0))
	if dregs > 0.0 and tank < fuel.size() and fuel[tank] <= float(tanks[tank]["capacity"]) * 0.25:
		bonus += dregs
	return bonus


var frenzy_streak := 0.0             # the run's kill streak, set by the run every frame
func frenzy_bonus() -> float:
	var per := mech("frenzy")
	return minf(mech("frenzy_cap", 1.0), per * frenzy_streak) if per > 0.0 else 0.0


func _frenzy_cost() -> float:
	var fb := frenzy_bonus()
	return (1.0 + fb * (1.0 - clampf(mech("frenzy_free"), 0.0, 1.0))) / (1.0 + fb) if fb > 0.0 else 1.0


func _hot_cost() -> float:
	var hf := mech("hot_fuel")
	return maxf(0.05, 1.0 - hf * clampf(heat / maxf(1.0, heat_cap), 0.0, 1.0)) if hf > 0.0 else 1.0


func _pour_cost() -> float:
	var c := 1.0
	var pf := mech("pour_fuel")
	if pf > 0.0:
		c *= maxf(0.1, 1.0 - pf * clampf(_streak_t / maxf(0.1, mech("pour_s", 4.0)), 0.0, 1.0))
	var sf := mech("gt_spin_fuel")
	if sf > 0.0:
		c *= maxf(0.1, 1.0 - sf * clampf(_streak_t / maxf(0.2, mech("gt_spin_s", 2.5)), 0.0, 1.0))
	return c


## Burst multipliers: Charger's charge, Flash's burst front, and Last Call's bottom-of-tank payoff.
func burst_mult(tank: int) -> float:
	if tank < 0 or tank >= tanks.size():
		return 1.0
	var b: Dictionary = tanks[tank]["behaviors"]
	var m := 1.0
	var pw := float(b.get("chg", 0.0))
	if pw > 0.0:
		m *= 1.0 + pw * (1.0 + float(b.get("cap_gate", 0.0))) * charge
	var fr := float(b.get("front", 0.0))
	if fr > 0.0 and _streak_t <= float(b.get("front_s", 1.0)):
		m *= 1.0 + fr
	var lcl := maxf(float(b.get("lastcall", 0.0)), Balance.LASTCALL_MULT * _lastcall_str)
	if lcl > 0.0 and fuel[tank] <= float(tanks[tank]["capacity"]) * float(b.get("lastcall_frac", Balance.LASTCALL_FRAC)):
		m *= 1.0 + lcl
	return m


func focus_mult(tank: int) -> float:
	if tank < 0 or tank >= tanks.size() or float(tanks[tank]["behaviors"].get("fixated_own", 0.0)) <= 0.0:
		return 1.0
	return 1.0 + _focus if _focus > 0.0 and String(tanks[tank].get("fuel", "")) == _focus_fuel else 1.0


## Seconds the trigger has been held this burst (Dead Man's Grip counts them).
func held_seconds() -> float:
	return _streak_t if firing else 0.0


func _ready() -> void:
	z_index = 5
	if RunController.sim:
		return
	if RunController.live_fire:
		_pilot = Art.make_sprite("fx_pilot", "flicker")
		_pilot.scale *= 0.8
		add_child(_pilot)
		return
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	_glow = Art.make_static("fx_glow")
	_glow.material = add
	_glow.position = Vector2(range_px * FX * 0.35, 0)
	_glow.scale = Vector2(range_px * FX / 40.0, maxf(2.5, range_px * FX * tan(deg_to_rad(cone_deg * 0.5)) / 18.0))
	_glow.modulate = Color(1.0, 0.5, 0.15, 0.0)
	add_child(_glow)

	_smoke = CPUParticles2D.new()
	_smoke.texture = Art.texture("fx_smoke")
	_smoke.amount = 40
	_smoke.lifetime = 1.3
	_smoke.local_coords = false
	_smoke.emitting = false
	_smoke.direction = Vector2.RIGHT
	_smoke.spread = cone_deg * 0.5
	_smoke.initial_velocity_min = range_px * FX * 0.35
	_smoke.initial_velocity_max = range_px * FX * 0.6
	_smoke.damping_min = range_px * FX * 0.2
	_smoke.damping_max = range_px * FX * 0.3
	_smoke.gravity = Vector2(0, -50)
	_smoke.scale_amount_min = 3.0
	_smoke.scale_amount_max = 5.5
	_smoke.angle_min = -180.0
	_smoke.angle_max = 180.0
	var sg := Gradient.new()
	sg.set_color(0, Color(0.25, 0.2, 0.2, 0.0))
	sg.set_color(1, Color(0.15, 0.12, 0.12, 0.0))
	sg.add_point(0.25, Color(0.3, 0.25, 0.24, 0.35))
	_smoke.color_ramp = sg
	add_child(_smoke)

	_flames = CPUParticles2D.new()
	_flames.texture = Art.texture("fx_flame")
	_flames.material = add
	_flames.amount = 280
	_flames.lifetime = 0.5
	_flames.local_coords = false
	_flames.emitting = false
	_flames.direction = Vector2.RIGHT
	_flames.spread = cone_deg * 0.5
	_flames.gravity = Vector2(0, -70)
	_flames.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_flames.emission_sphere_radius = 4.0
	var v := range_px * FX / _flames.lifetime
	_flames.initial_velocity_min = v * 0.72
	_flames.initial_velocity_max = v * 1.0
	_flames.angle_min = -180.0
	_flames.angle_max = 180.0
	_flames.scale_amount_min = 2.2
	_flames.scale_amount_max = 3.8
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.35))
	curve.add_point(Vector2(0.35, 1.0))
	curve.add_point(Vector2(1.0, 1.7))
	_flames.scale_amount_curve = curve
	add_child(_flames)
	_apply_fuel_look()

	_pilot = Art.make_sprite("fx_pilot", "flicker")
	_pilot.scale *= 0.8
	add_child(_pilot)


func _apply_fuel_look() -> void:
	if tanks.is_empty() or _flames == null:
		return
	var prof: Dictionary = profile()
	var tint: Color = prof["color"]
	var fid := String(prof.get("fuel", ""))
	var fdef: Dictionary = FuelDB.FUELS.get(fid, {})
	var fire: Dictionary = fdef.get("fire", {})
	var pal: Array = fire.get("palette", [])
	var g := Gradient.new()
	if pal.size() >= 4:
		var c_hot := Color(str(pal[pal.size() - 1]))
		c_hot.a = 0.45
		g.set_color(0, c_hot)
		g.set_color(1, Color(str(pal[0])) * Color(1, 1, 1, 0))
		for idx in range(1, pal.size() - 1):
			var pos := 1.0 - float(idx) / float(pal.size() - 1)
			var pc := Color(str(pal[idx]))
			pc.a = lerpf(0.42, 0.24, pos)
			g.add_point(clampf(pos, 0.05, 0.95), pc)
	else:
		g.set_color(0, Color(1.0, 0.98, 0.85, 0.45))
		g.set_color(1, tint.darkened(0.7) * Color(1, 1, 1, 0))
		g.add_point(0.12, Color(1.0, 0.85, 0.35, 0.42).lerp(tint, 0.35))
		g.add_point(0.35, Color(1.0, 0.55, 0.12, 0.36).lerp(tint, 0.55))
		g.add_point(0.65, Color(0.9, 0.25, 0.08, 0.25).lerp(tint, 0.3))
	_flames.color_ramp = g
	var buoy := float(fire.get("buoy", 350.0))
	var spd_k := clampf(float(fire.get("speed", 1250.0)) / 1250.0, 0.65, 1.65)
	_flames.lifetime = clampf(0.5 / spd_k, 0.28, 0.78)
	var v := range_px * FX / _flames.lifetime
	_flames.initial_velocity_min = v * 0.72
	_flames.initial_velocity_max = v * 1.02
	_flames.gravity = Vector2(0, -buoy * 0.22)
	_flames.spread = cone_deg * 0.5 * clampf(float(fire.get("cone", 20.0)) / 22.0, 0.55, 1.25)
	if _smoke:
		var sm: Array = fire.get("smoke", [0.3, 0.27, 0.26, 0.35])
		var sg := Gradient.new()
		var sc := Color(float(sm[0]), float(sm[1]), float(sm[2]), 0.0)
		sg.set_color(0, sc)
		sg.set_color(1, sc.darkened(0.35))
		sg.add_point(0.25, Color(float(sm[0]), float(sm[1]), float(sm[2]), float(sm[3]) * 0.55))
		_smoke.color_ramp = sg
	_glow.modulate = Color(tint.r, tint.g * 0.85, tint.b * 0.75, _glow.modulate.a)


func swap_to(i: int) -> void:
	if i == active or i < 0 or i >= tanks.size():
		return
	active = i
	swap_t = float(tanks[i].get("swap_time", Balance.TANK_SWAP_TIME))
	_last_swap = _clock
	_acc = 0.0
	_spool_t = 0.0
	if String(tanks[i]["fuel"]) != _focus_fuel:
		_focus = 0.0
		_focus_fuel = String(tanks[i]["fuel"])
	_apply_fuel_look()
	swapped.emit(i)


func _process(delta: float) -> void:
	if enabled and bot_trigger < 0 and tanks.size() > 1:
		if Input.is_action_just_pressed("swap_next"):
			swap_to((active + 1) % tanks.size())
		elif Input.is_action_just_pressed("swap_prev"):
			swap_to((active - 1 + tanks.size()) % tanks.size())
		for k in mini(Balance.MAX_MOUNTS, tanks.size()):
			if Input.is_action_just_pressed("tank_%d" % (k + 1)):
				swap_to(k)
	swap_t = maxf(0.0, swap_t - delta)
	_vent_cd = maxf(0.0, _vent_cd - delta)
	_backfire_cd = maxf(0.0, _backfire_cd - delta)
	_clock += delta
	_cooker_cd = maxf(0.0, _cooker_cd - delta)
	trigger = enabled and (Input.is_action_pressed("fire") if bot_trigger < 0 else bot_trigger == 1)
	if _lock > 0.0:
		_lock -= delta
		heat = maxf(0.0, heat - _lock_heat / maxf(0.05, _lock_total) * delta)
		if _lock <= 0.0:
			_lock = 0.0
			heat = 0.0
	if _lock > 0.0:
		trigger = false
	if mech("grip") > 0.0 and firing and _lock <= 0.0 and enabled:
		trigger = not overheated()
	if mech("cap_gate") > 0.0 and enabled and _lock <= 0.0:
		if not firing and charge < 0.999:
			trigger = false
		elif firing and charge > 0.0:
			trigger = true
	var prof: Dictionary = profile() if not tanks.is_empty() else {}
	var gatling := mech("gatling") > 0.0
	var gt_sec_need := 1.0
	if gatling:
		var gt_c0 := mech("gt_cost_share", 1.0) if mech("gt_cost_share") > 0.0 else 1.0
		var gt_s0 := 1.0 - mech("gt_spin_fuel") * clampf(_streak_t / maxf(0.2, mech("gt_spin_s", 2.5)), 0.0, 1.0) if mech("gt_spin_fuel") > 0.0 else 1.0
		gt_sec_need = maxf(0.0001, gt_c0 * gt_s0)
	var has_fuel: bool = not tanks.is_empty() and (fuel[active] >= 1.0 or (gatling and _any_fuel(gt_sec_need)))
	if trigger and swap_t <= 0.0 and has_fuel:
		if not firing and not RunController.sim:
			Sfx.play("flame_start", -6.0)
		if not firing:
			_streak_t = 0.0
			_streak_heat = 0.0
			_streak_extra = 0.0
			if gatling:
				gt_sec_need = maxf(0.0001, mech("gt_cost_share", 1.0) if mech("gt_cost_share") > 0.0 else 1.0)
			if mech("opener") > 0.0 and _since_fire >= mech("opener_s", 1.0):
				_opener_left = int(mech("opener"))
			_steady = mech("deadeye_pause") > 0.0 and _since_fire >= 2.0
		firing = true
		dry = false
		_since_fire = 0.0
		_spool_t += delta
		var eff_flow := flow * _flow_mult()
		_acc += eff_flow * delta
		var units := 0
		var own := 0
		var extra_stacks := 0
		while _acc >= 1.0:
			if fuel[active] >= 1.0:
				if _opener_left > 0:
					_opener_left -= 1
				elif not _unit_is_free():
					fuel[active] -= _pour_cost() * _frenzy_cost() * _hot_cost()
				own += 1
			elif not gatling or not _any_fuel(gt_sec_need):
				break
			_acc -= 1.0
			units += 1
			_units_total += 1
		if units > 0 and _steady:
			extra_stacks += int(mech("deadeye_pause")) - 1
			_steady = false
		var unit_heat := own * float(prof["heat"])
		if xr != null:
			unit_heat = xr.unit_heat(self, unit_heat)
		var skip_heat := unit_heat < 0.0
		if unit_heat > 0.0 and mech("streak_cool") > 0.0 and frenzy_streak >= mech("streak_cool"):
			unit_heat = 0.0
			skip_heat = true
		_streak_t += delta
		_streak_heat += maxf(0.0, unit_heat)
		var floor_add := 0.0 if skip_heat else maxf(0.0, _streak_t * heat_cap / Balance.HOLD_MAX_SECONDS - _streak_heat - _streak_extra)
		_streak_extra += floor_add
		heat = clampf(heat + unit_heat + floor_add, 0.0, heat_cap)
		var fr := _focus_rate()
		if fr > 0.0:
			var fid := String(prof.get("fuel", ""))
			if fid != _focus_fuel:
				_focus = 0.0
				_focus_fuel = fid
			_focus = minf(mech("fixated_cap", 0.6), _focus + fr * delta)
		if units > 0:
			if gatling:
				var gt_c := mech("gt_cost_share", 1.0) if mech("gt_cost_share") > 0.0 else 1.0
				var gt_h := mech("gt_heat_share", 1.0) if mech("gt_heat_share") > 0.0 else 1.0
				var gt_spin := 1.0 - mech("gt_spin_fuel") * clampf(_streak_t / maxf(0.2, mech("gt_spin_s", 2.5)), 0.0, 1.0) if mech("gt_spin_fuel") > 0.0 else 1.0
				var unit_cost := maxf(0.0001, gt_c * gt_spin)
				for i in tanks.size():
					if i == active:
						continue
					var sec_u := mini(units, int(floor(fuel[i] / unit_cost)))
					if sec_u > 0:
						fuel[i] = maxf(0.0, fuel[i] - sec_u * unit_cost)
						heat = minf(heat_cap, heat + sec_u * float(tanks[i]["heat"]) * gt_h)
						_count_units(i, sec_u)
						units_fired.emit(sec_u, i)
			if own > 0:
				_count_units(active, own)
				units_fired.emit(own + extra_stacks, active)
			if _pent > 0.0:
				_pent = maxf(0.0, _pent - mech("pent_cap", 1.0) / 30.0 * units / (maxf(1.0, mech("pent_boss", 1.0)) if boss_about else 1.0))
		if charge > 0.0:
			charge = maxf(0.0, charge - delta / maxf(0.2, mech("chg_spend", 3.0)))
		_check_cooker()
		if xr != null and overheated() and not cooker_open():
			xr.overheat(self)
		if overheated() and not cooker_open():
			overheating.emit(delta)
	else:
		if trigger and not tanks.is_empty() and fuel[active] < 1.0 and not dry and swap_t <= 0.0:
			dry = true
			if not RunController.sim:
				Sfx.play("sputter", 0.0)
			ran_dry.emit()
		if not trigger:
			dry = false
		if firing and not trigger:
			if overheated() and not cooker_open():
				_start_lock()
			else:
				_try_vent()
		elif firing and overheated() and not cooker_open():
			_start_lock()
		firing = false
		_acc = 0.0
		_spool_t = 0.0
		_since_fire += delta
		if _focus > 0.0:
			_focus = maxf(0.0, _focus - 0.02 * delta)
		var pr := _pent_rate()
		if pr > 0.0 and field_live and swap_t <= 0.0:
			_pent = minf(mech("pent_cap", 1.0), _pent + pr * delta)
		if mech("chg") > 0.0 and field_live and swap_t <= 0.0:
			charge = minf(1.0, charge + delta / maxf(0.2, mech("chg_fill", 4.0)))
		_store = minf(mech("accum_seconds", 2.0), _store + delta) if mech("accum_bonus") > 0.0 else 0.0
		var delay := mech("cool_delay", Balance.HEAT_COOL_DELAY)
		if _venting > 0.0:
			_venting -= delta
			heat = maxf(0.0, heat - heat_cap * 2.0 * delta)
		elif _since_fire >= delay and _lock <= 0.0:
			heat = maxf(0.0, heat - cool * delta)
	if _cooker_t > 0.0:
		_cooker_t -= delta
		if _cooker_t <= 0.0:
			heat = maxf(heat, heat_cap * Balance.COOKER_VENT)
			_start_lock()
	if firing:
		_store = maxf(0.0, _store - delta)
	for i in tanks.size():
		var t: Dictionary = tanks[i]
		var rate := float(t["regen"])
		if not firing:
			rate *= 1.0 + float(t["behaviors"].get("chg_regen", 0.0))
		if i == active and not gatling and (firing or _since_fire < Balance.FUEL_REGEN_DELAY):
			var fr := float(t["behaviors"].get("fire_regen", 0.0))
			if fr <= 0.0:
				continue
			rate *= fr
		fuel[i] = minf(float(t["capacity"]), fuel[i] + rate * delta)

	if _pilot == null:
		return
	Sfx.set_flame(firing)
	_pilot.visible = enabled and not tanks.is_empty() and fuel[active] >= 1.0
	if _flames:
		_flames.emitting = firing
		_smoke.emitting = firing
		_fire_t += delta
		var target_a := 0.55 + 0.1 * sin(_fire_t * 30.0) if firing else 0.0
		_glow.modulate.a = move_toward(_glow.modulate.a, target_a, delta * 4.0)
	queue_redraw()


func units_by_fuel() -> Dictionary:
	return _fuel_units.duplicate()


func _count_units(tank: int, n: int) -> void:
	var fid := String(tanks[tank].get("fuel", ""))
	_fuel_units[fid] = int(_fuel_units.get(fid, 0)) + n


func _any_fuel(cost: float) -> bool:
	for f in fuel:
		if f >= cost:
			return true
	return false


func _unit_is_free() -> bool:
	if xr != null and xr.free_unit(self):
		return true
	var fu := mech("free_unit")
	return fu > 0.0 and _rng.randf() < fu


## Everything that scales flow this frame: heat, spool-up, frenzy, stored pressure and Pressure Cooker.
func _flow_mult() -> float:
	var m := 1.0
	if firing and overheated() and not cooker_open():
		m *= Balance.REDLINE_FLOW
	elif warm():
		m *= Balance.HEAT_WARN_FLOW
	var smax := mech("spool_max")
	if smax > 0.0:
		var smin := mech("spool_min", 0.6)
		m *= lerpf(smin, smax, clampf(_spool_t / maxf(0.1, mech("spool_seconds", 3.0)), 0.0, 1.0))
	m *= 1.0 + frenzy_bonus()
	if _store > 0.0:
		m *= 1.0 + mech("accum_bonus")
	if cooker_open():
		m *= 1.0 + Balance.COOKER_FLOW
	return m


func _start_lock() -> void:
	if _lock > 0.0 or heat <= 0.0:
		return
	_lock_total = Balance.LOCKOUT_SECONDS * maxf(1.0, mech("lock_mult", 1.0))
	_lock = _lock_total
	_lock_heat = heat
	locks += 1
	firing = false
	_acc = 0.0
	locked.emit(_lock_total)
	if not RunController.sim:
		Sfx.play("sputter", 0.0)


func _check_cooker() -> void:
	if mech("pressure_cooker") > 0.0 and _cooker_cd <= 0.0 and overheated():
		_cooker_t = Balance.COOKER_TIME
		_cooker_cd = Balance.COOKER_CD


const BACKFIRE_HEAT := 0.7
const BACKFIRE_CD := 3.0
var _backfire_cd := 0.0
var boss_about := false
func _try_backfire() -> void:
	var bf := int(round(mech("backfire_secs") * flow))
	if bf > 0 and _backfire_cd <= 0.0 and heat >= heat_cap * BACKFIRE_HEAT:
		_backfire_cd = BACKFIRE_CD
		burst.emit(bf, 200.0)


## Vent Cowl: letting go above the threshold dumps the heat as a burst around the pig.
func _try_vent() -> void:
	_try_backfire()
	var r := mech("vent_radius")
	if r <= 0.0:
		return
	if heat >= heat_cap * mech("vent_threshold", 0.5) and _vent_cd <= 0.0:
		vented.emit(heat, r)
		_venting = 0.5
		_vent_cd = mech("vent_cd", 0.0)


func refill(tank: int, units: float) -> void:
	if tank >= 0 and tank < tanks.size():
		fuel[tank] = minf(float(tanks[tank]["capacity"]), fuel[tank] + units)


func stop() -> void:
	enabled = false
	firing = false
	if _flames:
		_flames.emitting = false
		_smoke.emitting = false
	if _pilot:
		Sfx.set_flame(false)


func _draw() -> void:
	if not enabled or tanks.is_empty():
		return
	var half := deg_to_rad(cone_deg * 0.5)
	var reach := range_px * FX
	var tint: Color = profile()["color"]
	var fill_a := (0.03 if RunController.live_fire else 0.10) if firing else 0.035
	var fill := Color(tint.r, tint.g * 0.7, tint.b * 0.4, fill_a)
	var edge := Color(tint.r, tint.g, tint.b * 0.7, 0.45 if firing else 0.22)
	if cone_deg >= 359.0:
		draw_circle(Vector2.ZERO, reach, fill)
		draw_arc(Vector2.ZERO, reach, 0.0, TAU, 48, edge, 2.0)
		return
	var pts := PackedVector2Array([Vector2.ZERO])
	var steps := 18
	for i in steps + 1:
		var a := -half + (2.0 * half) * i / steps
		pts.append(Vector2.from_angle(a) * reach)
	draw_colored_polygon(pts, fill)
	draw_dashed_line(Vector2.ZERO, Vector2.from_angle(-half) * reach, edge, 2.0, 8.0)
	draw_dashed_line(Vector2.ZERO, Vector2.from_angle(half) * reach, edge, 2.0, 8.0)
	draw_arc(Vector2.ZERO, reach, -half, half, steps, edge, 2.0)
