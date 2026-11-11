class_name LabBot
extends RefCounted
## The balance lab's pilot. Plays a run the way a decent player would, with
## the same rules for every build so builds can be compared fairly:
##  - aims where the flame covers the most urgent mutants (closest to the pig
##    count most),
##  - ignores mutants that are already done for (the stacks on them will kill
##    them before they reach the pig) and fires only when the cone holds at
##    least one mutant that is not - so it taps instead of wasting fuel,
##  - picks the mounted tank that does the most damage to what is coming
##    (shields, armour or meat) and swaps when another tank is clearly better
##    or the active one runs dry,
##  - vents before the 80% heat warning (it costs 30% flow) and resumes at
##    45%; only when a mutant is about to reach the pig does it push on to 97%.
##    It never overheats, except on purpose: v0.6 rides the heat when the build
##    pays for it (Afterburner and Fever Grip keep it in the 80-95% band, a ready
##    Pressure Cooker is allowed to hit 100%, Running Hot stays above 50%, and
##    v0.9.9 Backfire rides into the lockout that sets it off),
##  - with one tank, lets it refill to 40% before firing again unless a
##    mutant is about to reach the pig.
## Call step() every frame from a node that processes before the run.
## Every knob can be overridden per job ("bot": {"heat_stop": 0.95, ...}).

var retarget := 0.1                  # seconds between aim decisions
var tank_check := 0.5                # seconds between tank decisions
var swap_gain := 1.5                 # swap only if another tank is 50% better
var swap_cooldown := 3.0
var heat_stop := 0.79
var heat_panic_stop := 0.97
var heat_resume := 0.45
var reload_frac := 0.40
## v0.9.9: fuel discipline, off by default (the lab measured the old trickle best on average; it can set
## these per build): on an empty tank, swap only to one at least dry_swap_min full, and with every tank
## low, wait until one is multi_reload full.
var dry_swap_min := 0.0
var multi_reload := 0.0
var ride_backfire := true           # v0.9.9: with Backfire worn, ride the heat into the lockout (that's what sets it off)
var panic_burst := 0.15              # in a panic, fire once the tank holds this share (a 5-unit trickle wastes the regen delay)
var panic_dist := 220.0              # px from the pig's contact point
var candidates := 30
var adaptive_heat := true            # v0.6: heat policy follows the build (see the header)
## v0.8.6 (lab only): rotate through the tanks on purpose, as a player would with primer, swap-flow
## and carousel parts: every rotate_every seconds, swap to the fullest other tank if it's at least
## rotate_min full. 0 = off (the default: swap only when another tank is clearly better or dry).
var rotate_every := 0.0
var rotate_min := 0.6
## v0.9.9 lab (hold limit): every build fills a virtual heat bar in hold_budget seconds of fire from cold
## and empties it at its own shroud's rate (cool / heat_cap) after the cool delay; the bot stops and
## resumes on the higher of the real and the virtual bar. 0 = off. A hold reaching 100% locks the gun
## out for hold_lock seconds (it never should: the bot vents first).
var hold_budget := 0.0
var hold_lock := 2.0
var redline := true                  # v0.9.25: in a panic, with armor to burn, hold the trigger past 100% (half flow, 1 armor a second)

var run: RunController
var _aim_t := 0.0
var _tank_t := 0.0
var _swap_cd := 0.0
var _rotate_t := 0.0
var _cooling := false
var _reloading := false
var _has_target := false
var _doomed_ids := {}                # instance id -> true, refreshed with every aim decision

# stats for the lab's results
var t_firing := 0.0
var t_alive := 0.0
var t_dry := 0.0
var t_cooling := 0.0
var swaps := 0
var peak_enemies := 0
var max_hold := 0.0                  # the longest stretch of fire (s), the trigger never let go
var _hold := 0.0
var _vheat := 0.0
var _vlock := 0.0
var _vsince := 0.0


func _init(r: RunController, knobs: Dictionary = {}) -> void:
	run = r
	for k in knobs:
		if k in self:
			set(k, knobs[k])


func step(delta: float) -> void:
	var p: Player = run.player
	if p == null or not p.alive or run.state > RunController.State.EXTRACTING:
		if p and p.thrower:
			p.thrower.bot_trigger = 0
		return
	var th: Flamethrower = p.thrower
	t_alive += delta
	peak_enemies = maxi(peak_enemies, run.enemies.size())
	p._mouse_aim = false
	_aim_t -= delta
	_tank_t -= delta
	_swap_cd -= delta
	if _aim_t <= 0.0:
		_aim_t = retarget
		_choose_aim(p)
	if th.tanks.size() > 1 and _tank_t <= 0.0:
		_tank_t = tank_check
		_choose_tank(th)
	if rotate_every > 0.0 and th.tanks.size() > 1:
		_rotate_t += delta
		if _rotate_t >= rotate_every and th.swap_t <= 0.0:
			var nxt := _fullest_other(th)
			if nxt >= 0 and float(th.fuel[nxt]) >= float(th.tanks[nxt]["capacity"]) * rotate_min:
				th.swap_to(nxt)
				swaps += 1
				_swap_cd = swap_cooldown
				_rotate_t = 0.0
	# heat: vent before the warning; push on only in a panic; never overheat
	var panic := _nearest_dist() < panic_dist
	var stop := heat_stop
	var resume := heat_resume
	var panic_stop := heat_panic_stop
	if adaptive_heat:
		if th.mech("afterburner") > 0.0:
			stop = 0.95
			resume = 0.82
		elif th.mech("fever") > 0.0:
			stop = 0.93
			resume = 0.7
		elif th.mech("hot_bonus") > 0.0:
			resume = 0.55
		if ride_backfire and th.mech("backfire") > 0.0:
			stop = 1.01                       # Backfire: the lockout at 100% is the blast (not in a panic)
		if th.mech("pressure_cooker") > 0.0:
			if th.cooker_open():
				stop = 9.0                    # the window: no overheat damage, +50% flow
				panic_stop = 9.0
			elif th._cooker_cd <= 0.0:
				stop = 1.01                   # let it hit 100% and open the window
				panic_stop = 1.01
	if redline and panic and p.temp_hp >= 1.0 and th.mech("pressure_cooker") <= 0.0:
		stop = 1.01                               # v0.9.25: ride the redline while the armor holds
		panic_stop = 1.01
	var hf: float = th.heat / maxf(1.0, th.heat_cap)
	if hold_budget > 0.0:
		hf = maxf(hf, _vheat)
	if hf >= (panic_stop if panic else stop):
		_cooling = true
	elif hf <= resume or (panic and hf < panic_stop * 0.9):
		_cooling = false
	if _vlock > 0.0:
		_cooling = true
	# fuel
	var fuel: float = th.fuel[th.active]
	var cap: float = th.tanks[th.active]["capacity"]
	var dry := 1.0 if th.mech("fire_regen") <= 0.0 else maxf(1.0, cap * 0.05)      # v0.9.34: a Siphon tank never reads empty; swap off it when it's as good as
	if fuel < dry:
		_reloading = th.tanks.size() == 1
		if th.tanks.size() > 1 and th.swap_t <= 0.0:
			# v0.9.9 (fuel discipline): swap only to a tank worth swapping to (a quarter full); with every
			# tank low, let them refill instead of thrashing between near-empty tanks
			var alt := _fullest_other(th)
			if alt >= 0 and float(th.fuel[alt]) >= maxf(1.0, float(th.tanks[alt]["capacity"]) * dry_swap_min):
				th.swap_to(alt)
				swaps += 1
				_swap_cd = swap_cooldown
			elif multi_reload > 0.0:
				_reloading = true
	elif _reloading and fuel >= cap * (reload_frac if th.tanks.size() == 1 else multi_reload):
		_reloading = false
	elif _reloading and th.tanks.size() > 1 and th.swap_t <= 0.0:
		var alt2 := _fullest_other(th)
		if alt2 >= 0 and float(th.fuel[alt2]) >= float(th.tanks[alt2]["capacity"]) * multi_reload:
			th.swap_to(alt2)
			swaps += 1
			_swap_cd = swap_cooldown
			_reloading = false
	var hold := _cooling or (_reloading and not (panic and fuel >= maxf(5.0, cap * panic_burst)))
	if th.firing and _reloading and panic:
		hold = _cooling              # a panic burst, once started, empties the tank
	var fire := _has_target and not hold and fuel >= 1.0
	# v0.9.24: Blood Line: with the tank dry and nothing worth swapping to, fire on blood while the pig
	# has armor to pay with (a human would; the keystone is worth nothing otherwise)
	if not fire and _has_target and not _cooling and fuel < 1.0 and th.mech("blood_line") > 0.0 \
			and p.temp_hp >= 1.0:
		fire = true
	th.bot_trigger = 1 if fire else 0
	if th.firing:
		t_firing += delta
		_hold += delta
		max_hold = maxf(max_hold, _hold)
	else:
		_hold = 0.0
	if hold_budget > 0.0:
		if _vlock > 0.0:
			_vlock -= delta
			_vheat = maxf(0.0, _vheat - delta / hold_lock)
		elif th.firing:
			_vsince = 0.0
			_vheat += delta / hold_budget
			if _vheat >= 1.0:
				_vheat = 1.0
				_vlock = hold_lock
		else:
			_vsince += delta
			if _vsince >= Balance.HEAT_COOL_DELAY:
				_vheat = maxf(0.0, _vheat - delta * th.cool / maxf(1.0, th.heat_cap))
	if fuel < 1.0:
		t_dry += delta
	if _cooling:
		t_cooling += delta


func _urgency(e: Enemy) -> float:
	var d := e.position.distance_to(Balance.ENEMY_TARGET)
	var w := 1.0 + 3.0 * clampf(1.0 - d / 700.0, 0.0, 1.0)
	if d < panic_dist:
		w += 10.0
	if _doomed_ids.has(e.get_instance_id()):
		return 0.0
	return w


## True when the stacks already on it will finish it before it reaches the pig.
func _doomed(e: Enemy) -> bool:
	if e.burns.is_empty():
		return false
	var spd := maxf(1.0, e.speed * (1.0 - clampf(e.slow, 0.0, 0.8)))
	var now := e.local_clock(run.clock)
	var until := now + minf(e.position.distance_to(e.target) / spd, 30.0)
	var tanks: Array = run.lo["tanks"]
	var share := 0.0
	for key in e.burns:
		var b: BurnStacks = e.burns[key]
		if b.stack_count <= 0:
			continue
		var prof: Dictionary = tanks[key]
		var eff_hp := 0.0
		for pool in Enemy.POOLS:
			eff_hp += float(e.pools[pool]) / maxf(float(prof["mult_" + pool]), Balance.MIN_FUEL_MULT)
		if eff_hp <= 0.0:
			return true
		share += b.pending_damage(now, until) / eff_hp
	return share >= 1.05


func _nearest_dist() -> float:
	var best := INF
	for e in run.enemies:
		if not e.dead:
			best = minf(best, e.position.distance_to(Balance.ENEMY_TARGET))
	return best


func _choose_aim(p: Player) -> void:
	var origin := p.muzzle_position()
	var reach: float = run.lo["range"]
	var half := deg_to_rad(float(run.lo["cone"]) * 0.5)
	var live: Array = []
	for e in run.enemies:
		if not e.dead:
			live.append([e.position.distance_to(Balance.ENEMY_TARGET), e])
	_has_target = false
	if live.is_empty():
		return
	live.sort_custom(func(a, b): return a[0] < b[0])
	var info: Array = []             # [angle, dist, radius, weight]
	_doomed_ids.clear()
	for pair in live:
		var e: Enemy = pair[1]
		var to := (e.position + e.hit_offset) - origin
		var dist := to.length()
		if dist <= reach + e.radius + 60.0 and _doomed(e):
			_doomed_ids[e.get_instance_id()] = true
		info.append([to.angle(), dist, e.radius, _urgency(e)])
	var best_score := -1.0
	var best_angle: float = info[0][0]
	for ci in mini(candidates, info.size()):
		var c: Array = info[ci]
		if float(c[1]) > reach + float(c[2]) or float(c[3]) <= 0.0:
			continue
		var a: float = clampf(float(c[0]), deg_to_rad(Balance.AIM_MIN_DEG), deg_to_rad(Balance.AIM_MAX_DEG))
		var score := 0.0
		for x in info:
			var dist: float = x[1]
			if dist > reach + float(x[2]):
				continue
			var off := absf(wrapf(float(x[0]) - a, -PI, PI))
			if dist <= float(x[2]) or off <= half + atan2(float(x[2]), dist):
				score += float(x[3])
		if score > best_score:
			best_score = score
			best_angle = a
	_has_target = best_score > 0.0
	# the cone's apex is the muzzle and it points along the arm, so the arm angle
	# is the angle from the muzzle to the target
	p.aim_deg = clampf(rad_to_deg(best_angle), Balance.AIM_MIN_DEG, Balance.AIM_MAX_DEG)


## Damage a tank would do to the mutants coming at the pig, by the pool they show.
func _tank_value(prof: Dictionary) -> float:
	var v := 0.0
	var n := 0
	for e in run.enemies:
		if e.dead:
			continue
		var pool := "health"
		if e.pools["shield"] > 0.0:
			pool = "shield"
		elif e.pools["armor"] > 0.0:
			pool = "armor"
		v += _urgency(e) * maxf(float(prof["mult_" + pool]), Balance.MIN_FUEL_MULT)
		n += 1
		if n >= candidates:
			break
	return v * float(prof["dmg"]) * float(prof["burn"])


func _choose_tank(th: Flamethrower) -> void:
	if _swap_cd > 0.0 or th.swap_t > 0.0:
		return
	var cur := _tank_value(th.tanks[th.active]) if float(th.fuel[th.active]) >= 1.0 else 0.0
	var gain := swap_gain * (2.0 if th._focus_rate() > 0.0 else 1.0)    # v0.9.9: Fixated: stay on one fuel unless another is far better
	var best := th.active
	var best_v := cur
	for i in th.tanks.size():
		if i == th.active:
			continue
		var cap: float = th.tanks[i]["capacity"]
		if float(th.fuel[i]) < cap * 0.25:
			continue
		var v := _tank_value(th.tanks[i])
		if v > best_v * gain:
			best_v = v
			best = i
	if best != th.active:
		th.swap_to(best)
		swaps += 1
		_swap_cd = swap_cooldown


func _fullest_other(th: Flamethrower) -> int:
	var best := -1
	var best_f := 1.0
	for i in th.tanks.size():
		if i != th.active and float(th.fuel[i]) > best_f:
			best_f = float(th.fuel[i])
			best = i
	return best


func summary() -> Dictionary:
	var a := maxf(0.001, t_alive)
	return {"uptime": t_firing / a, "dry": t_dry / a, "cooling": t_cooling / a, "swaps": swaps, "peak_enemies": peak_enemies,
		"max_hold": max_hold}
