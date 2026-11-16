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
## v0.4 mechanics the Run resolves (it owns the mutants and the pig)
signal vented(heat_spent: float, radius: float)    # Vent Cowl / Pit Boss: burn everything near the pig
signal blood_cost(points: int)                     # Blood Line: firing on the pig's blood
signal swap_pool(tank: int)                        # Molotov Mix: the tank you left leaves a pool
## v0.9.9: the hold limit's lockout started (seconds), and a burst of stacks around the pig
## (Backfire on a lockout, the Pit Boss set on a hit)
signal locked(seconds: float)
signal burst(stacks: int, radius: float)

var tanks: Array = []                # profiles from GameState.compute_loadout()
var fuel: Array = []                 # current fuel per tank
var active := 0
var flow := 8.0
var cone_deg := 24.0
var range_px := 500.0
## v0.9.63.1: this node rides the pig's arm, and the pig is drawn 1/FIELD the field's size (pixel for
## pixel), so anything here that shows the range (the cone's outline, the old particle flame, its glow)
## is drawn FIELD times bigger to land where the cone really reaches.
const FX := Balance.FIELD
var heat := 0.0
var heat_cap := 100.0
var cool := 25.0
var enabled := true
var trigger := false
var firing := false
var dry := false
var swap_t := 0.0
var xr = null                        # LAB (exotics0940): the reworked exotics' rules (RunExoticRules)
var no_heat := false                 # v0.9.39: Last Call: no heat while the engine catches
var bot_trigger := -1                # balance lab bots: 0 or 1 overrides the fire button

var _acc := 0.0
var _since_fire := 99.0
# v0.4 lane, keystone and set state
var crowd := 0                       # mutants within close range (set by the Run each tick)
var _spool_t := 0.0                  # seconds of held fire (Spool-Up Coil)
var _store := 0.0                    # stored pressure, seconds (Accumulator)
var _swap_rush := 0.0                # time left on the post-swap bonus (Carousel)
var _swap_surge := 0.0               # time left on the swap flow surge (Moonshine Run)
var _last_swap := -99.0
var _clock := 0.0
var _mix: Array = []                 # [fuel id, time] of recent swaps (Cocktail Hour)
var _primed: Array = []              # units left at the primer bonus, per tank (Primer Cell)
var _leftover_cd: Array = []         # seconds until Leftovers can refill again, per tank
var _blood_acc := 0.0                # units fired on blood since the last point (Blood Line)
var blood_frac := 0.0                 # share of the units just fired that were paid in blood (v0.9.24)
var _units_total := 0                # every unit fired (Simmer)
var _cooker_t := 0.0                 # Pressure Cooker window left
var _cooker_cd := 0.0
var _prev_tank := -1                 # tank fired before the active one (Still Hot)
var _venting := 0.0
var _vent_cd := 0.0                  # v0.8.2: seconds until the Vent Cowl can vent again (its "vent_cd" mechanic; 0 = any time)
var _fuel_units := {}                # fuel id -> units fired this run (the Gauntlet files a run under its main fuel)
# v0.9.9: the hold limit and the new behaviors
var field_live := false              # mutants on the field (set by the Run each tick): Pent-Up charges only then
var _lock := 0.0                     # lockout left (s): no firing while the gun vents to 0
var _lock_total := 0.0
var _lock_heat := 0.0
var _streak_t := 0.0                 # this hold: seconds, heat from units, heat added to meet the floor
var _streak_heat := 0.0
var _streak_extra := 0.0
var _focus := 0.0                    # Fixated: the bonus so far, and the fuel it is on
var _focus_fuel := ""
var _pent := 0.0                     # Pent-Up: the charge
var _steady := false                 # Steeple Works: the next unit after a 2 s pause applies more stacks
var locks := 0                       # lockouts this run (the lab reads it)
var _still_acc := 0.0                # Still Hot: units owed to the fuel fired before
var _rng := RandomNumberGenerator.new()
var _fire_t := 0.0
var _flames: CPUParticles2D
var _smoke: CPUParticles2D
var _pilot: AnimatedSprite2D
var _glow: Sprite2D


func setup(lo: Dictionary) -> void:
	tanks = lo["tanks"]
	fuel = []
	_primed = []
	_leftover_cd = []
	for t in tanks:
		fuel.append(float(t["capacity"]))
		_primed.append(int(t["behaviors"].get("primer_units", 0)))
		_leftover_cd.append(0.0)
	_rng.seed = 12345 if RunController.sim else int(Time.get_ticks_usec())
	flow = lo["flow"]
	cone_deg = lo["cone"]
	range_px = lo["range"]
	heat_cap = lo["heat_cap"]
	cool = lo["cool"]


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


## v0.9.25: firing on past 100% heat (half flow, the pig burning).
func redline() -> bool:
	return firing and overheated() and not cooker_open()


## v0.9.9: the gun is locked out (it hit 100% heat) and venting.
func locked_out() -> bool:
	return _lock > 0.0


func lock_left() -> float:
	return _lock


## v0.9.9: Fixated's bonus right now (the fuel it's on), and Pent-Up's charge.
func focus() -> float:
	return _focus


func focus_fuel() -> String:
	return _focus_fuel


func pent() -> float:
	return _pent


func _focus_rate() -> float:
	var r := mech("fixated")
	var rs := mech("fixated_set")
	return maxf(r, rs) * (1.5 if r > 0.0 and rs > 0.0 else 1.0)


func _pent_rate() -> float:
	var r := mech("pent_up")
	var rs := mech("pent_set")
	return maxf(r, rs) * (2.0 if r > 0.0 and rs > 0.0 else 1.0)


## Extra stack damage the gun adds to every unit of a tank right now: swap rush,
## primer, running hot, fever and cocktail mixes. 0 = none (+0%).
func unit_bonus(tank: int) -> float:
	if tank < 0 or tank >= tanks.size():
		return 0.0
	var b: Dictionary = tanks[tank]["behaviors"]
	var bonus := 0.0
	if _swap_rush > 0.0 and tank == active:
		bonus += float(b.get("swap_bonus", 0.0))
	if tank < _primed.size() and int(_primed[tank]) > 0:
		bonus += float(b.get("primer_bonus", 0.0))
	bonus += float(b.get("fan_bonus", 0.0)) + float(b.get("flash_bonus", 0.0)) + float(b.get("set_bonus", 0.0)) + float(b.get("exo_bonus", 0.0))      # v0.9.34: the Fan's and the Flash's plain bonuses
	var share := heat / maxf(1.0, heat_cap)
	if share >= 0.5:
		bonus += float(b.get("hot_bonus", 0.0)) + float(tanks[tank].get("hot_pct", 0.0))
	bonus += (float(b.get("fever", 0.0)) + float(b.get("heat_damage", 0.0))) * share
	# v0.9.9: Fixated (the fuel it's on), Pent-Up (the charge, on whatever fires next), Thrift Shop's dregs
	if _focus > 0.0 and String(tanks[tank].get("fuel", "")) == _focus_fuel:
		bonus += _focus
	bonus += _pent
	var dregs := float(b.get("dregs", 0.0))
	if dregs > 0.0 and tank < fuel.size() and fuel[tank] <= float(tanks[tank]["capacity"]) * 0.25:
		bonus += dregs
	var mixv := float(b.get("swap_mix", 0.0))
	if mixv > 0.0:
		var seen := {}
		for m in _mix:
			if _clock - float(m[1]) <= 4.0:
				seen[m[0]] = true
		bonus += mixv * mini(3, seen.size())
	return bonus


func _ready() -> void:
	z_index = 5
	if RunController.sim:            # balance lab: no particles, glow or pilot light
		return
	if RunController.live_fire:      # v0.5: the live fire sim (FireSim) draws the flame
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
	var tint: Color = profile()["color"]
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.98, 0.85, 1.0))
	g.set_color(1, tint.darkened(0.7) * Color(1, 1, 1, 0))
	g.add_point(0.12, Color(1.0, 0.85, 0.35, 1.0).lerp(tint, 0.35))
	g.add_point(0.35, Color(1.0, 0.55, 0.12, 0.95).lerp(tint, 0.55))
	g.add_point(0.65, Color(0.9, 0.25, 0.08, 0.75).lerp(tint, 0.3))
	_flames.color_ramp = g
	_glow.modulate = Color(tint.r, tint.g * 0.7, tint.b * 0.5, _glow.modulate.a)


func swap_to(i: int) -> void:
	if i == active or i < 0 or i >= tanks.size():
		return
	var left := active
	var quick := mech("quick_draw") > 0.0 and _clock - _last_swap <= 1.0
	if mech("molotov") > 0.0:
		swap_pool.emit(left)
	# v0.9.9: Quick Draw keeps the free swap but refunds nothing
	_prev_tank = left
	active = i
	swap_t = 0.0 if quick else float(tanks[i].get("swap_time", Balance.TANK_SWAP_TIME))
	_last_swap = _clock
	_acc = 0.0
	_spool_t = 0.0
	_swap_rush = mech("swap_bonus_seconds", 1.0) if mech("swap_bonus") > 0.0 else 0.0
	_swap_surge = 2.0 if mech("swap_flow") > 0.0 else 0.0
	_mix.append([String(tanks[i]["fuel"]), _clock])
	if String(tanks[i]["fuel"]) != _focus_fuel:       # v0.9.9: Fixated starts again on another fuel
		_focus = 0.0
		_focus_fuel = String(tanks[i]["fuel"])
	while _mix.size() > 6:
		_mix.pop_front()
	_apply_fuel_look()
	swapped.emit(i)


func _process(delta: float) -> void:
	if enabled and tanks.size() > 1:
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
	_swap_rush = maxf(0.0, _swap_rush - delta)
	_swap_surge = maxf(0.0, _swap_surge - delta)
	_cooker_cd = maxf(0.0, _cooker_cd - delta)
	trigger = enabled and (Input.is_action_pressed("fire") if bot_trigger < 0 else bot_trigger == 1)
	if _lock > 0.0:                         # v0.9.9: the lockout: the gun vents to 0 and won't fire
		_lock -= delta
		heat = maxf(0.0, heat - _lock_heat / maxf(0.05, _lock_total) * delta)
		if _lock <= 0.0:
			_lock = 0.0
			heat = 0.0
	if _lock > 0.0:
		trigger = false
	var prof: Dictionary = profile() if not tanks.is_empty() else {}
	var cost := maxf(1.0, mech("unit_cost", 1.0))
	var blood := int(mech("blood_line")) > 0
	var gatling := mech("gatling") > 0.0
	var has_fuel: bool = not tanks.is_empty() and (fuel[active] >= cost or blood or (gatling and _any_fuel(cost)))
	if trigger and swap_t <= 0.0 and has_fuel:
		if not firing and not RunController.sim:
			Sfx.play("flame_start", -6.0)
		if not firing:
			_streak_t = 0.0
			_streak_heat = 0.0
			_streak_extra = 0.0
			_steady = mech("deadeye_pause") > 0.0 and _since_fire >= 2.0
		firing = true
		dry = false
		_since_fire = 0.0
		_spool_t += delta
		var eff_flow := flow * _flow_mult()
		_acc += eff_flow * delta
		var units := 0
		var own := 0                 # units the active tank (or the pig's blood) paid for
		var extra_stacks := 0
		var on_blood := 0
		while _acc >= 1.0:
			if fuel[active] >= cost:
				if not _unit_is_free():
					fuel[active] -= cost
				own += 1
			elif blood:
				on_blood += 1
				own += 1
			elif not gatling or not _any_fuel(cost):
				break
			_acc -= 1.0
			units += 1
			_units_total += 1
			if mech("simmer") > 0.0 and _units_total % 10 == 0:
				extra_stacks += 1
			if mech("anvil") > 0.0 and _units_total % 10 == 0 and _focus >= mech("fixated_cap", 0.6) - 0.001:
				extra_stacks += int(mech("anvil")) - 1        # v0.9.9: Foundry Rig's Anvil at full focus
			if active < _primed.size() and int(_primed[active]) > 0:
				_primed[active] = int(_primed[active]) - 1
		if units > 0 and _steady:
			extra_stacks += int(mech("deadeye_pause")) - 1     # v0.9.9: Steeple Works: a steady first shot
			_steady = false
		# v0.9.9 (the hold limit): a hold heats the gun at least heat_cap / HOLD_MAX_SECONDS a second
		var unit_heat := units * float(prof["heat"])
		if mech("afterburner") > 0.0 and heat >= heat_cap * 0.75:
			unit_heat *= 0.5                                   # v0.9.24: Afterburner: hot units make half the heat
		if xr != null:
			unit_heat = xr.unit_heat(self, unit_heat)
		_streak_t += delta
		_streak_heat += maxf(0.0, unit_heat)
		var floor_add := maxf(0.0, _streak_t * heat_cap / Balance.HOLD_MAX_SECONDS - _streak_heat - _streak_extra)
		if unit_heat < 0.0:
			floor_add = 0.0
		_streak_extra += floor_add
		if not no_heat:
			heat = clampf(heat + unit_heat + floor_add, 0.0, heat_cap)
		if mech("afterburner") > 0.0:
			heat = maxf(heat, heat_cap * 0.5)                  # v0.9.24: Afterburner: the gun runs hot; firing never leaves it under 50%
		var fr := _focus_rate()                 # v0.9.9: Fixated builds while one fuel fires
		if fr > 0.0:
			var fid := String(prof.get("fuel", ""))
			if fid != _focus_fuel:
				_focus = 0.0
				_focus_fuel = fid
			_focus = minf(mech("fixated_cap", 0.6), _focus + fr * delta)
		if units > 0:
			if gatling:
				for i in tanks.size():
					if i == active:
						continue
					if fuel[i] >= cost:
						fuel[i] -= cost * units
						fuel[i] = maxf(0.0, fuel[i])
						heat = minf(heat_cap, heat + units * float(tanks[i]["heat"]))
						units_fired.emit(units, i)
			if own > 0:
				_count_units(active, own)
				blood_frac = float(on_blood) / float(own)      # v0.9.24: Blood Line's units hit harder
				units_fired.emit(own + extra_stacks, active)
				blood_frac = 0.0
			if mech("still_hot") > 0.0 and _prev_tank >= 0 and _prev_tank < tanks.size() and _prev_tank != active:
				# v0.9.9: a share of the units (Moonshine Run's: every other unit), all of them by default
				var sh := mech("still_hot_share")
				_still_acc += units * (sh if sh > 0.0 else 1.0)
				var n_still := int(_still_acc)
				_still_acc -= n_still
				if n_still > 0:
					units_fired.emit(n_still, _prev_tank)
			if _pent > 0.0:                    # v0.9.9: Pent-Up: a full charge is spent over 30 units
				_pent = maxf(0.0, _pent - mech("pent_cap", 1.0) / 30.0 * units)
		if on_blood > 0:
			_blood_acc += on_blood
			var per := float(mech("blood_line"))
			if _blood_acc >= per:
				var pts := int(_blood_acc / per)
				_blood_acc -= pts * per
				blood_cost.emit(pts)
		_check_cooker()
		if xr != null and overheated() and not cooker_open():
			xr.overheat(self)
		if overheated() and not cooker_open():
			overheating.emit(delta)                     # v0.9.25: the redline: holding at 100% burns the pig, no lockout
	else:
		if trigger and not tanks.is_empty() and fuel[active] < cost and not dry and swap_t <= 0.0:
			dry = true
			if not RunController.sim:
				Sfx.play("sputter", 0.0)
			ran_dry.emit()
		if not trigger:
			dry = false
		if firing and not trigger:
			if overheated() and not cooker_open():
				_start_lock()                           # v0.9.25: let go above 100%: the lockout
			else:
				_try_vent()
		elif firing and overheated() and not cooker_open():
			_start_lock()                               # (the tank ran dry or a swap took the gun off the redline)
		firing = false
		_acc = 0.0
		_spool_t = 0.0
		_since_fire += delta
		if _focus > 0.0:                        # v0.9.9: Fixated drains 2% a second while you aren't firing
			_focus = maxf(0.0, _focus - 0.02 * delta)
		var pr := _pent_rate()                  # v0.9.9: Pent-Up charges in real pauses, with mutants about
		if pr > 0.0 and field_live and swap_t <= 0.0:
			_pent = minf(mech("pent_cap", 1.0), _pent + pr * delta)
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
			# Pressure Cooker: the window ends with the gun vented to 0 (v0.9.9: as a lockout, so no hold
			# runs on past the window)
			heat = maxf(heat, heat_cap * Balance.COOKER_VENT)
			_start_lock()
	if firing:
		_store = maxf(0.0, _store - delta)
	# regeneration: the active tank only while idle (Siphon: also while firing), inactive tanks always.
	# Gatling Drum: the drum feeds from every tank, so every tank refills like an idle one.
	for i in tanks.size():
		var t: Dictionary = tanks[i]
		var rate := float(t["regen"])
		if not firing:
			rate += float(t["behaviors"].get("idle_regen", 0.0))   # v0.9.9: Thrift Shop: refills while you aren't firing
		if i == active and not gatling and (firing or _since_fire < Balance.FUEL_REGEN_DELAY):
			var fr := float(t["behaviors"].get("fire_regen", 0.0))
			if fr <= 0.0:
				continue
			rate *= fr
		elif i != active:
			rate *= 1.0 + float(t["behaviors"].get("inactive_regen", 0.0))
		var was_full: bool = fuel[i] >= float(t["capacity"]) - 0.001
		fuel[i] = minf(float(t["capacity"]), fuel[i] + rate * delta)
		if not was_full and fuel[i] >= float(t["capacity"]) - 0.001 and i < _primed.size():
			_primed[i] = int(t["behaviors"].get("primer_units", 0))     # a full tank is primed again
	# Leftovers: an empty tank refills part of itself, once every 20 s
	for i in tanks.size():
		_leftover_cd[i] = maxf(0.0, float(_leftover_cd[i]) - delta)
		var lv := float(tanks[i]["behaviors"].get("leftovers", 0.0))
		if lv > 0.0 and fuel[i] < 1.0 and float(_leftover_cd[i]) <= 0.0:
			fuel[i] = float(tanks[i]["capacity"]) * lv
			var lcd := float(tanks[i]["behaviors"].get("leftovers_cd", 0.0))
			_leftover_cd[i] = lcd if lcd > 0.0 else 20.0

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


## Everything that scales flow this frame: heat, spool-up, stored pressure,
## swap surge, Burning Man, Pressure Cooker and Afterburner.
func _flow_mult() -> float:
	var m := 1.0
	var ab := mech("afterburner")
	if firing and overheated() and not cooker_open():
		m *= Balance.REDLINE_FLOW                  # v0.9.25: the redline: half flow while held at 100% (in place of the warm slowdown; Afterburner's climb still counts)
		if ab > 0.0:
			m *= ab
	elif ab > 0.0:                                 # v0.9.24: Afterburner: flow climbs with heat from 50% up, no slowdown
		var share := heat / maxf(1.0, heat_cap)
		if share > 0.5:
			m *= lerpf(1.0, ab, (share - 0.5) / 0.5)
	elif warm():
		m *= Balance.HEAT_WARN_FLOW
	var smax := mech("spool_max")
	if smax > 0.0:
		var smin := mech("spool_min", 0.6)
		m *= lerpf(smin, smax, clampf(_spool_t / maxf(0.1, mech("spool_seconds", 3.0)), 0.0, 1.0))
	if _store > 0.0:
		m *= 1.0 + mech("accum_bonus")
	if _swap_surge > 0.0:
		m *= 1.0 + mech("swap_flow")
	var bm := int(mech("burning_man"))
	if bm > 0 and crowd >= bm:
		m *= 1.3
	if cooker_open():
		m *= 1.0 + Balance.COOKER_FLOW
	if xr != null:
		m *= xr.flow(self)
	return m


## v0.9.9: 100% heat locks the gun out: it vents to 0 over the lockout (longer with Afterburner or
## Fever Grip) and won't fire; Backfire blasts the mutants around the pig as it starts.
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
	# (v0.9.69: Backfire no longer goes off on a lockout; see _try_backfire)
	if not RunController.sim:
		Sfx.play("sputter", 0.0)


func _check_cooker() -> void:
	if mech("pressure_cooker") > 0.0 and _cooker_cd <= 0.0 and overheated():
		_cooker_t = Balance.COOKER_TIME
		_cooker_cd = Balance.COOKER_CD


## v0.9.69: Backfire: letting go of the trigger at BACKFIRE_HEAT or hotter blasts its stacks down the flame, at
## most once every BACKFIRE_CD seconds. (It went off on a lockout, and a lockout costs far more than it paid:
## 3.3 threat levels on ten finished builds, mut0968.)
const BACKFIRE_HEAT := 0.7
const BACKFIRE_CD := 3.0
var _backfire_cd := 0.0
func _try_backfire() -> void:
	var bf := int(mech("backfire"))
	if bf > 0 and _backfire_cd <= 0.0 and heat >= heat_cap * BACKFIRE_HEAT:
		_backfire_cd = BACKFIRE_CD
		burst.emit(bf, 200.0)              # (200 marks Backfire: it lands on every mutant in the cone)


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


## Pit Boss 3-piece: a hit on the pig vents some heat as a burst. (v0.9.9: the set bursts stacks
## instead and leaves the heat alone; hit_vent stays for content that still uses it.)
func hit_vent() -> void:
	var hb := int(mech("hit_burst"))
	if hb > 0:
		burst.emit(hb, 120.0)
	var v := mech("hit_vent")
	if v <= 0.0 or heat < 1.0:
		return
	var spent := minf(heat, v)
	heat -= spent
	vented.emit(spent, 120.0)


## Shoggoth Bladder: kills by a tank's fuel refill it.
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
	var reach := range_px * FX               # v0.9.63.1: the outline is drawn on the pig, who is 1/FIELD the field's size
	var tint: Color = profile()["color"]
	var fill_a := (0.03 if RunController.live_fire else 0.10) if firing else 0.035
	var fill := Color(tint.r, tint.g * 0.7, tint.b * 0.4, fill_a)
	var edge := Color(tint.r, tint.g, tint.b * 0.7, 0.45 if firing else 0.22)
	if cone_deg >= 359.0:                      # Backdraft Ring: a full circle around the pig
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
