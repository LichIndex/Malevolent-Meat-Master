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
## v0.9.43 (the Shoggoth's logic, lab pilot0943, about 2,900 runs):
##  - it keeps the angle it has unless another knot scores 15% better (it changed its mind 7 times a
##    second between knots that scored alike; now 2),
##  - the pig turns to the angle (720 degrees a second) in the lab as in the game, and it holds fire
##    while turning if the flame has nothing in it yet,
##  - in a panic it pushes past the heat warning (and rides the redline) only when this kit's calm cycle
##    would get less fuel out: it measures how fast the gun heats and vents as it plays. A cool kit that
##    vents fast was pinned at 100% heat at half flow, burning its own armor, with a boss at the truck.
## Measured and left alone (no gain): weighting elites and bosses, an earlier heat resume, swapping tanks
## sooner, smaller reloads, banking fuel for a boss, bigger panic bursts, never pushing the heat.
## v0.9.64 (the Shoggoth after the waves rework, lab pilot0964, about 2,600 runs):
##  - it swaps tanks to set fuel reactions off: a tank counts for more by the share of the mutants in reach it
##    would react on (burning with another fuel, last hit by another), at most every 2 s. Plain two-tank kits
##    went from 15 reactions a minute to 43 and held +0.3 threat; the juggler builds +0.3.
## Measured again under the new waves and left alone (no gain): judging a mutant by its turn on the bite clock,
## weighting the next to bite, firing on dying mutants, a shorter panic distance, banking fuel for a boss,
## treating a boss in reach as a panic.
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
var ride_backfire := false          # v0.9.9: with Backfire worn, ride the heat into the lockout (that's what sets it off). v0.9.68: off: riding it cost ten finished builds 3.3 threat levels (mut0968)
var panic_burst := 0.15              # in a panic, fire once the tank holds this share (a 5-unit trickle wastes the regen delay)
var panic_dist := 220.0              # px from the pig's contact point
var candidates := 30
var adaptive_heat := true            # v0.6: heat policy follows the build (see the header)
var redline := true                  # v0.9.25: in a panic, with armor to burn, hold the trigger past 100% (half flow, 1 armor a second)
## v0.9.43 (the Shoggoth's logic): each is a knob so the lab can measure it by itself.
var aim_rate := Balance.REMOTE_AIM_RATE   # degrees a second the pig turns at (0: it snaps). The lab and the Shoggoth turn alike now
var fire_on_aim := true              # fire only when the cone, where it points NOW, holds a mutant worth burning
var stick := 0.15                    # keep the angle it has unless another scores this much better (0.15 = 15%)
var far_w := 1.0                     # LAB (the Hunter's pilot): how much more a mutant beyond Balance.FAR_FROM counts
var age_aware := false               # LAB (the Slow Burn's pilot): "done for" counts what an aging fuel's stacks will grow into
var elite_w := 1.0                   # how much more an elite counts than a plain mutant at the same distance
var boss_w := 1.0                    # ...and a boss
var tank_all := false                # judge a tank by every mutant coming (not the first 30 that spawned)
var doom_frac := 1.0                 # a mutant is done for if its stacks kill it within this share of its walk to the pig
var doomed_w := 0.0                  # with fuel and heat to spare, a mutant that is done for still counts this much (0: never fire on it)
var flush_fuel := 0.6                # ...to spare: the tank this full
var flush_heat := 0.4                # ...and the gun this cool
var smart_heat := true               # in a panic, push past the heat warning only when this kit's calm cycle would get less fuel out
var redline_edge := 0.08             # ...the calm cycle wins unless the redline's half flow beats it by this much
var boss_bank := 0.0                 # with a boss on its way (not yet in reach), hold fire until the tank is this full
var boss_push := false               # a boss in reach is a panic: the heat is pushed and the reload is cut short
var panic_live := false              # only a mutant that isn't already done for (or stunned) is a panic

## v0.9.64 (the Shoggoth after the waves rework): knobs for the bite clock and for fuel reactions.
var pile_aware := false              # a mutant has until its TURN to bite (its walk, then the queue at the truck), not just its walk
var bite_w := 0.0                    # extra urgency for a mutant at the truck, shared out by its place in the queue (the next to bite gets it all)
var react_bonus := 3.0               # a tank is worth this much more per share of the mutants in reach it would set a reaction off on (0: reactions are ignored, as before v0.9.64)
var react_cd := 2.0                  # ...and a swap made for a reaction may follow the last swap this soon (s). Lab pilot0964: 2 s beat 1 s and 0.5 s (a swap is 0.4 s of no fire)
var rotate := 0.0                    # (lab only) swap to the next tank every this many seconds, whatever is out there
## v0.9.73 (lab pilot0973): a panic that lasts (a boss at the truck) with no armor to burn kept the gun between 87% and 97%
## heat, where it flows at 70% and vents in short gasps. After this many seconds of panic it goes back to the calm cycle (0: never).
var panic_calm := 0.0
var _panic_t := 0.0

var run: RunController
var _aim_t := 0.0
var _tank_t := 0.0
var _swap_cd := 0.0
var _cooling := false
var _reloading := false
var _has_target := false
var _doomed_ids := {}                # instance id -> true, refreshed with every aim decision
var _target_deg := 0.0               # v0.9.43: the angle it wants; the pig turns to it at aim_rate
var _target_set := false
var _heat_prev := 0.0
var _rise := 0.0                     # share of the heat bar a second, firing under the warning
var _fall := 0.0                     # ...venting
var calm_flow := -1.0                # the share of full flow the calm cycle gets on this kit (-1: not measured yet)
var _flush := false                  # fuel and heat to spare this frame
var _on_aim := true                  # the cone, where it points now, holds something worth burning
var trace := false                   # print a line a second (dev)
var _trace_t := 0.0
var toggles := 0                     # times it pressed or let go of the trigger
var retargets := 0                   # times it changed its mind about the angle (the lab reads it)
var t_blind := 0.0                   # seconds it fired with nothing worth burning in the cone

## v0.9.73: every boss fight of the run, as it went (the Shoggoth's truck call reads it, and so does the lab):
## {threat, pools (at its full), t_seen (run clock), t_hit (first damage), t_truck (it reached the truck), t_end,
##  won, left (share of its pools left at the end), hearts (the pig's hearts when it came)}
var boss_fights: Array = []
var _bf: Dictionary = {}
var _bf_id := 0
var run_series := false              # (lab only) a sample every half second of the run: t:threat:boss (share of its pools left, -1 none):s to the truck:hp:armor:mutants at the truck
var _bs_t := 0.0
var series: PackedStringArray = []

# stats for the lab's results
var t_firing := 0.0
var t_alive := 0.0
var t_dry := 0.0
var t_cooling := 0.0
var swaps := 0
var peak_enemies := 0
## v0.9.89 (the walls report): the last WALL_SECS seconds of the run, a bucket a second:
## [dt, firing, dry, cooling, mutants alive x dt, at the truck x dt, kills so far, hearts, boss up].
const WALL_SECS := 30
var _wall: Array = []
var _wb := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0, 0.0, 0]


func _init(r: RunController, knobs: Dictionary = {}) -> void:
	run = r
	_auto_archetype()
	for k in knobs:
		if k in self:
			set(k, knobs[k])


func _auto_archetype() -> void:
	if run == null or not (run.lo is Dictionary) or run.lo.is_empty():
		return
	var beh: Dictionary = run.lo.get("behaviors", {})
	var sc: Dictionary = run.lo.get("set_counts", {})
	var gat := float(beh.get("gatling", 0.0)) > 0.0
	if int(sc.get("hellmouth", 0)) >= 3 or float(beh.get("grip", 0.0)) > 0.0:
		stacker = true
		stacker_boss = true
		adaptive_heat = false
		heat_stop = 0.97
		heat_panic_stop = 0.97
		heat_resume = 0.30
	elif int(sc.get("whole_hog", 0)) >= 3 or float(beh.get("mist", 0.0)) > 0.0:
		blanket = true
	if int(sc.get("glacier", 0)) >= 3 or float(beh.get("cap_gate", 0.0)) > 0.0:
		charger = true
	elif int(sc.get("last_call", 0)) >= 3 and float(beh.get("flashpoint", 0.0)) > 0.0:
		flash_pilot = true
	if int(sc.get("meltdown", 0)) >= 3 or float(beh.get("trophy", 0.0)) > 0.0:
		far_w = 2.0
		elite_w = 3.0
	if int(sc.get("slow_cooker", 0)) >= 3 or float(beh.get("age_oldest", 0.0)) > 0.0:
		age_aware = true
	if not gat:
		if int(sc.get("test_kitchen", 0)) >= 3 or float(beh.get("rx_chamber_pop", 0.0)) > 0.0:
			reactor = true
		elif int(sc.get("bandolier", 0)) >= 3 or float(beh.get("cb_distill", 0.0)) > 0.0:
			combo = true


func step(delta: float) -> void:
	var p: Player = run.player
	if p == null or not p.alive or run.state > RunController.State.EXTRACTING:
		if p and p.thrower:
			p.thrower.bot_trigger = 0
		return
	var th: Flamethrower = p.thrower
	t_alive += delta
	_track_boss()
	if run_series and run.clock >= _bs_t:
		_bs_t = run.clock + 0.5
		var bl: bool = run.boss != null and is_instance_valid(run.boss) and not run.boss.dead
		series.append("%.1f:%.2f:%.4f:%.1f:%d:%.1f:%d:%.4f" % [run.clock, run.threat, float(_bf.get("left", -1.0)) if bl else -1.0, boss_eta(run.boss) if bl else -1.0,
			p.hp, p.temp_hp, run._pile.size(), float(_bf.get("eff_left", -1.0)) if bl else -1.0])
	peak_enemies = maxi(peak_enemies, run.enemies.size())
	p._mouse_aim = false
	_aim_t -= delta
	_tank_t -= delta
	_swap_cd -= delta
	_flush = doomed_w > 0.0 and float(th.fuel[th.active]) >= float(th.tanks[th.active]["capacity"]) * flush_fuel and th.heat <= th.heat_cap * flush_heat
	if not _target_set:
		_target_deg = p.aim_deg
		_target_set = true
	if _aim_t <= 0.0:
		_aim_t = retarget
		_choose_aim(p)
	# v0.9.43: the pig turns to the angle it chose (it used to snap in the lab and lag in the game)
	if aim_rate > 0.0:
		p.aim_deg = move_toward(p.aim_deg, _target_deg, aim_rate * delta)
	else:
		p.aim_deg = _target_deg
	_on_aim = true
	if not is_equal_approx(p.aim_deg, _target_deg):
		_on_aim = _cone_holds(p)
	if th.tanks.size() > 1 and _tank_t <= 0.0:
		_tank_t = tank_check
		_choose_tank(th)
	# heat: vent before the warning; push on only in a panic; never overheat
	var panic := _nearest_dist() < panic_dist
	if boss_push and not panic and run.boss != null and is_instance_valid(run.boss) and not run.boss.dead \
			and not _doomed_ids.has(run.boss.get_instance_id()) \
			and (run.boss.position + run.boss.hit_offset).distance_to(p.muzzle_position()) <= float(run.lo["range"]) + run.boss.radius:
		panic = true                 # v0.9.43: a boss in reach is the fight: push the heat as it would for a mutant at the truck
	var stop := heat_stop
	var resume := heat_resume
	var panic_stop := heat_panic_stop
	if adaptive_heat:
		if th.mech("fever") > 0.0:
			stop = 0.93
			resume = 0.7
		elif th.mech("hot_bonus") > 0.0:
			resume = 0.55
		if ride_backfire and th.mech("backfire") > 0.0:
			stop = 1.01                       # Backfire: the lockout at 100% is the blast (not in a panic)
		if th.xr != null:                     # LAB (exotics0940)
			if th.xr.bot_ride(th):
				stop = 1.01
				panic_stop = 1.01
			elif th.xr.bot_hot(th):
				stop = 0.95
				resume = 0.82
		if th.mech("pressure_cooker") > 0.0:
			if th.cooker_open():
				stop = 9.0                    # the window: no overheat damage, +50% flow
				panic_stop = 9.0
			elif th._cooker_cd <= 0.0:
				stop = 1.01                   # let it hit 100% and open the window
				panic_stop = 1.01
	# v0.9.43: what the gun's heat really does on this kit, measured as it plays: how fast it climbs while
	# firing (under the warning) and how fast it falls while venting
	var dh: float = (th.heat - _heat_prev) / maxf(0.0001, delta) / maxf(1.0, th.heat_cap)
	_heat_prev = th.heat
	if th.firing and dh > 0.0 and th.heat < th.heat_cap * Balance.HEAT_WARN:
		_rise = dh if _rise <= 0.0 else lerpf(_rise, dh, 0.05)
	elif not th.firing and dh < 0.0:
		_fall = -dh if _fall <= 0.0 else lerpf(_fall, -dh, 0.05)
	var push := panic                             # push the heat past the warning?
	var may_redline := redline
	if smart_heat and panic and _rise > 0.0 and _fall > 0.0 and stop < 0.99:
		# Past the warning the gun flows at 70%, and at 100% at half (and eats armor). Pushing there only pays
		# when the calm cycle (fire to the warning, vent, fire again) gets less fuel out than that.
		var span := maxf(0.05, stop - resume)
		var fire_s := span / _rise
		var calm: float = fire_s / (fire_s + Balance.HEAT_COOL_DELAY + span / _fall)
		calm_flow = calm
		if calm >= Balance.REDLINE_FLOW - redline_edge:
			push = false
			may_redline = false
	_panic_t = _panic_t + delta if panic else 0.0
	if panic_calm > 0.0 and push and _panic_t > panic_calm and stop < 0.99 and not (may_redline and p.temp_hp >= 1.0):
		push = false
	if may_redline and panic and p.temp_hp >= 1.0 and th.mech("pressure_cooker") <= 0.0:
		stop = 1.01                               # v0.9.25: ride the redline while the armor holds
		panic_stop = 1.01
	if th.heat >= th.heat_cap * (panic_stop if push else stop):
		_cooling = true
	elif th.heat <= th.heat_cap * resume or (push and th.heat < th.heat_cap * panic_stop * 0.9):
		_cooling = false
	# fuel
	var fuel: float = th.fuel[th.active]
	var cap: float = th.tanks[th.active]["capacity"]
	if fuel < 1.0:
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
	if boss_bank > 0.0 and run.boss != null and is_instance_valid(run.boss) and not run.boss.dead and th.tanks.size() == 1 \
			and (run.boss.position + run.boss.hit_offset).distance_to(p.muzzle_position()) > float(run.lo["range"]) + run.boss.radius \
			and fuel < cap * boss_bank and _nearest_dist() > panic_dist * 0.6:
		hold = true                  # v0.9.43: a boss is walking in: fill the tank for it, unless something is at the truck
	var fire := _has_target and not hold and fuel >= 1.0
	if fire_on_aim and not _on_aim:
		fire = false                 # still turning, and nothing in the flame yet: don't burn fuel on the dirt
	if charger and th.mech("chg") > 0.0:       # LAB (archetypes): the Charger's pilot: hold fire until the charge is full, then fire it out
		if th.firing and th.charge > 0.0:
			fire = true
		elif th.charge < 0.999 and _nearest_dist() > panic_dist * charger_panic:
			fire = false
	if flash_pilot:                            # LAB (archetypes): the Flash's pilot: snap bursts inside front_s, pause to re-arm opener
		if th.firing and th._streak_t >= flash_burst_s and _nearest_dist() > panic_dist * 0.55:
			fire = false
		elif not th.firing and th._since_fire < flash_pause_s and _nearest_dist() > panic_dist * 0.55:
			fire = false
	if (1 if fire else 0) != th.bot_trigger and th.bot_trigger >= 0:
		toggles += 1
	th.bot_trigger = 1 if fire else 0
	if trace:
		_trace_t -= delta
		if _trace_t <= 0.0:
			_trace_t = 1.0
			var bz := "-"
			if run.boss != null and is_instance_valid(run.boss) and not run.boss.dead:
				var bo: Enemy = run.boss
				bz = "boss d=%d reach=%d pools=%d%% doomed=%s stacks=%d" % [int((bo.position + bo.hit_offset).distance_to(p.muzzle_position())), int(run.lo["range"]),
					int(100.0 * (float(bo.pools["shield"]) + float(bo.pools["armor"]) + float(bo.pools["health"])) / maxf(1.0, float(bo.max_pools["shield"]) + float(bo.max_pools["armor"]) + float(bo.max_pools["health"]))),
					str(_doomed_ids.has(bo.get_instance_id())), bo.stack_count()]
			print("T %.0f thr %.1f fire=%s tgt=%s cool=%s reload=%s heat=%d%% fuel=%d%% n=%d hp=%d | %s" % [run.clock, run.threat, str(th.firing), str(_has_target), str(_cooling), str(_reloading),
				int(100.0 * th.heat / th.heat_cap), int(100.0 * fuel / maxf(1.0, cap)), run.enemies.size(), p.hp, bz])
	if th.firing:
		t_firing += delta
		if not _on_aim:
			t_blind += delta
	if fuel < 1.0:
		t_dry += delta
	if _cooling:
		t_cooling += delta
	_wb[0] += delta
	_wb[1] += delta if th.firing else 0.0
	_wb[2] += delta if fuel < 1.0 else 0.0
	_wb[3] += delta if _cooling else 0.0
	_wb[4] += run.enemies.size() * delta
	_wb[5] += run._pile.size() * delta
	if float(_wb[0]) >= 1.0:
		_wb[6] = run.kills
		_wb[7] = float(p.hp) + p.temp_hp
		_wb[8] = 1 if run.boss != null and is_instance_valid(run.boss) and not run.boss.dead else 0
		_wall.append(_wb)
		if _wall.size() > WALL_SECS + 1:
			_wall.pop_front()
		_wb = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0, 0.0, 0]


## v0.9.73: keeps boss_fights. A fight ends when the boss dies or goes; the one in progress is the last entry.
func _track_boss() -> void:
	var b = run.boss
	var live: bool = b != null and is_instance_valid(b) and not b.dead
	if not live or b.get_instance_id() != _bf_id:
		if not _bf.is_empty() and float(_bf["t_end"]) < 0.0:
			_bf["t_end"] = run.clock
			_bf["won"] = run.player != null and run.player.alive and run.state <= RunController.State.EXTRACTING
			if bool(_bf["won"]):
				_bf["left"] = 0.0
		_bf = {}
		_bf_id = 0
		if not live:
			return
		_bf_id = b.get_instance_id()
		_bf = {"threat": run.threat, "pools": boss_pools(b), "t_seen": run.clock, "t_hit": -1.0, "t_truck": -1.0, "t_end": -1.0, "won": false, "left": 1.0,
			"hearts": (float(run.player.hp) + run.player.temp_hp) if run.player != null else 0.0, "eff": boss_eff(b), "eff_left": 1.0}
		boss_fights.append(_bf)
	var now := boss_pools(b)
	_bf["pools"] = maxf(float(_bf["pools"]), now)
	_bf["left"] = now / maxf(1.0, float(_bf["pools"]))
	_bf["eff"] = maxf(float(_bf["eff"]), boss_eff(b))
	_bf["eff_left"] = boss_eff(b) / maxf(1.0, float(_bf["eff"]))
	if float(_bf["t_hit"]) < 0.0 and now < float(_bf["pools"]) - 0.5:
		_bf["t_hit"] = run.clock
	if float(_bf["t_truck"]) < 0.0 and b.at_truck:
		_bf["t_truck"] = run.clock


## Seconds until this boss stands at the truck (0: it is there).
static func boss_eta(b: Enemy) -> float:
	if b.at_truck:
		return 0.0
	var spd := maxf(1.0, b.speed * (1.0 - clampf(b.slow, 0.0, 0.8)))
	return b.position.distance_to(b.target) / spd + maxf(0.0, b.stun)


func series_text() -> String:
	return ";".join(series)


static func boss_pools(b: Enemy) -> float:
	return float(b.pools["shield"]) + float(b.pools["armor"]) + float(b.pools["health"])


## v0.9.73: what is left of a boss in this kit's terms: each pool over the best any mounted tank does to it
## (a shield is worth four times as much to a kit with nothing that eats shields).
func boss_eff(b: Enemy) -> float:
	var eff := 0.0
	for pool in Enemy.POOLS:
		var best := Balance.MIN_FUEL_MULT
		for prof in run.lo["tanks"]:
			best = maxf(best, float(prof["mult_" + pool]))
		eff += float(b.pools[pool]) / best
	return eff


## The lab's column: "threat:pools:hit:truck:end:won:left:hearts|..." (times in seconds after the boss came).
func boss_text() -> String:
	var parts := PackedStringArray()
	for f in boss_fights:
		var t0 := float(f["t_seen"])
		var end := float(f["t_end"]) if float(f["t_end"]) >= 0.0 else run.clock
		parts.append("%.1f:%d:%.1f:%.1f:%.1f:%d:%.2f:%.0f:%d" % [float(f["threat"]), int(f["pools"]), (float(f["t_hit"]) - t0) if float(f["t_hit"]) >= 0.0 else -1.0,
			(float(f["t_truck"]) - t0) if float(f["t_truck"]) >= 0.0 else -1.0, end - t0, 1 if bool(f["won"]) else 0, float(f["left"]), float(f["hearts"]), int(f["eff"])])
	return "|".join(parts)


func _urgency(e: Enemy) -> float:
	var d := e.position.distance_to(Balance.ENEMY_TARGET)
	var w := 1.0 + 3.0 * clampf(1.0 - d / 700.0, 0.0, 1.0)
	if d < panic_dist:
		w += 10.0
	if bite_w > 0.0 and e.at_truck:
		w += bite_w / float(1 + maxi(0, run._pile.find(e)))
	if _doomed_ids.has(e.get_instance_id()):
		if doomed_w <= 0.0 or not _flush:
			return 0.0
		w *= doomed_w
	if e.boss:
		w *= boss_w
	elif e.elite:
		w *= elite_w
	return w


## v0.9.43: does the cone, where the gun points now, hold a mutant worth burning?
func _cone_holds(p: Player) -> bool:
	var origin := p.muzzle_position()
	var reach: float = run.lo["range"]
	var half := deg_to_rad(float(run.lo["cone"]) * 0.5)
	var aim := deg_to_rad(p.aim_deg)
	for e in run.enemies:
		if e.dead or (_doomed_ids.has(e.get_instance_id()) and not (_flush and doomed_w > 0.0)):
			continue
		var to := (e.position + e.hit_offset) - origin
		var dist := to.length()
		if dist > reach + e.radius:
			continue
		if dist <= e.radius or absf(wrapf(to.angle() - aim, -PI, PI)) <= half + atan2(e.radius, dist):
			return true
	return false


## True when the stacks already on it will finish it before it reaches the pig.
func _doomed(e: Enemy) -> bool:
	if e.burns.is_empty():
		return false
	var spd := maxf(1.0, e.speed * (1.0 - clampf(e.slow, 0.0, 0.8)))
	var now := e.local_clock(run.clock)
	var until := now + minf((_time_to_bite(e, spd) if pile_aware else e.position.distance_to(e.target) / spd), 30.0) * doom_frac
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
		var pend := b.pending_damage(now, until)
		if age_aware and prof["behaviors"].has("age_bonus"):       # the stacks age on the way in: count them at the age they will average
			pend *= 1.0 + minf(float(prof["behaviors"].get("age_cap", 1.5)), float(prof["behaviors"]["age_bonus"]) * (b.oldest_age(now) + (until - now)) * 0.5)
		share += pend / eff_hp
	return share >= 1.05


## v0.9.64: seconds until this mutant can take a heart: its walk to the truck, its half second there, and
## every turn in front of it on the bite clock (Balance.BITE_EVERY apart).
func _time_to_bite(e: Enemy, spd: float) -> float:
	var walk := 0.0 if e.at_truck else e.position.distance_to(e.target) / spd
	var own := e.bite_wait if e.at_truck else walk + Balance.BITE_WINDUP
	var idx := run._pile.find(e) if e.at_truck else run._pile.size()
	return maxf(own, run._bite_t + float(maxi(0, idx)) * Balance.BITE_EVERY)


## v0.9.64: the share (by urgency) of the mutants in reach that tank `i` would set a reaction off on: ones
## burning with another fuel, whose last stacks were not this tank's fuel.
func _react_share(th: Flamethrower, i: int) -> float:
	var fuel := String(th.tanks[i].get("fuel", ""))
	if fuel == "" or run.reactions == null or not run.reactions.on():
		return 0.0
	var origin := run.player.muzzle_position()
	var reach: float = run.lo["range"]
	var all := 0.0
	var hit := 0.0
	for e in run.enemies:
		if e.dead:
			continue
		if ((e.position + e.hit_offset) - origin).length() > reach + e.radius:
			continue
		var w := maxf(0.05, _urgency(e))
		all += w
		if e.last_fuel == "" or e.last_fuel == fuel:
			continue
		for k in e.burns:
			if (e.burns[k] as BurnStacks).stack_count > 0 and run.reactions.fuel_of(int(k)) != fuel:
				hit += w
				break
	return hit / all if all > 0.0 else 0.0


func _nearest_dist() -> float:
	var best := INF
	for e in run.enemies:
		if e.dead:
			continue
		if panic_live and (_doomed_ids.has(e.get_instance_id()) or e.stun > 0.5):
			continue
		best = minf(best, e.position.distance_to(Balance.ENEMY_TARGET))
	return best


## LAB (archetypes): the Stacker's pilot. It stays on one mutant: the one already carrying the most stacks, or with none
## burning the toughest in reach. It changes target only when that one dies or leaves its reach.
var stacker := false
var stacker_boss := false           # ...and a boss in reach comes first, whatever else is burning
var _stacker_id := 0


var charger := false             # the Charger's pilot
var charger_panic := 0.6         # ...which fires early only when something is this share of the panic distance away
var reactor := false             # the Reactor's pilot: alternate fuels on a beat whenever mutants in reach carry another fuel
var reactor_beat := 0.9
var combo := false               # the Combo's pilot: prime with one fuel, swap, then hold the finisher while marks hold
var combo_prime_s := 1.1
var combo_finish_s := 2.2
var _combo_mode := 0             # 0 = priming on tank 0, 1 = cashing in on tank 1
var _combo_t := 0.0
var flash_pilot := false         # the Flash's pilot: snap bursts inside front_s, pause past opener_s
var flash_burst_s := 0.95
var flash_pause_s := 1.05


func _choose_stacker(p: Player) -> void:
	var origin := p.muzzle_position()
	var reach: float = run.lo["range"]
	var cur: Enemy = null
	var best: Enemy = null
	var best_key := -1.0
	for e in run.enemies:
		if e.dead:
			continue
		var to := (e.position + e.hit_offset) - origin
		if to.length() > reach + e.radius:
			continue
		var deg := rad_to_deg(to.angle())
		if deg < Balance.AIM_MIN_DEG - 1.0 or deg > Balance.AIM_MAX_DEG + 1.0:
			continue
		if e.get_instance_id() == _stacker_id:
			cur = e
		var key := float(e.stack_count()) * 1000000.0 + float(e.pools["health"]) + float(e.pools["shield"]) + float(e.pools["armor"])
		if key > best_key:
			best_key = key
			best = e
	var pick: Enemy = cur if cur != null else best
	if stacker_boss and run.boss != null and is_instance_valid(run.boss) and not run.boss.dead:
		var tb: Vector2 = (run.boss.position + run.boss.hit_offset) - origin
		if tb.length() <= reach + run.boss.radius:
			pick = run.boss
	_has_target = pick != null
	if pick == null:
		return
	if pick.get_instance_id() != _stacker_id:
		retargets += 1
	_stacker_id = pick.get_instance_id()
	_target_deg = clampf(rad_to_deg(((pick.position + pick.hit_offset) - origin).angle()), Balance.AIM_MIN_DEG, Balance.AIM_MAX_DEG)


## LAB (archetypes): the Blanket's pilot. It aims where the most mutants that are not alight stand, and moves on as soon as
## everything in the flame is alight. With nothing unlit in reach it flies as today's pilot does.
var blanket := false


func _choose_blanket(p: Player) -> bool:
	var origin := p.muzzle_position()
	var reach: float = run.lo["range"]
	var half := deg_to_rad(float(run.lo["cone"]) * 0.5)
	var unlit: Array = []             # [angle, dist, radius]
	for e in run.enemies:
		if e.dead or e.stack_count() > 0:
			continue
		var to := (e.position + e.hit_offset) - origin
		var d := to.length()
		if d > reach + e.radius:
			continue
		unlit.append([to.angle(), d, e.radius])
	if unlit.is_empty():
		return false
	var best_n := 0
	var best_a := 0.0
	var best_d := INF
	for c in unlit:
		var a: float = clampf(float(c[0]), deg_to_rad(Balance.AIM_MIN_DEG), deg_to_rad(Balance.AIM_MAX_DEG))
		var n := 0
		for u in unlit:
			if absf(wrapf(float(u[0]) - a, -PI, PI)) <= half + atan2(float(u[2]), maxf(1.0, float(u[1]))):
				n += 1
		if n > best_n or (n == best_n and float(c[1]) < best_d):      # a tie goes to the nearer knot
			best_n = n
			best_a = a
			best_d = float(c[1])
	if best_n <= 0:
		return false
	_has_target = true
	_target_deg = rad_to_deg(best_a)
	return true


func _choose_aim(p: Player) -> void:
	if stacker:
		_choose_stacker(p)
		return
	if blanket and _choose_blanket(p):
		return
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
		info.append([to.angle(), dist, e.radius, _urgency(e) * (far_w if dist >= Balance.FAR_FROM else 1.0), e.elite and (elite_w > 1.0 or boss_w > 1.0)])
	var best_score := -1.0
	var best_angle: float = info[0][0]
	for ci in info.size():
		var c: Array = info[ci]
		if ci >= candidates and not bool(c[4]):          # the nearest, and (v0.9.43) every elite and boss in reach
			continue
		if float(c[1]) > reach + float(c[2]) or float(c[3]) <= 0.0:
			continue
		var a: float = clampf(float(c[0]), deg_to_rad(Balance.AIM_MIN_DEG), deg_to_rad(Balance.AIM_MAX_DEG))
		var score := _aim_score(info, a, reach, half)
		if score > best_score:
			best_score = score
			best_angle = a
	_has_target = best_score > 0.0
	# the cone's apex is the muzzle and it points along the arm, so the arm angle
	# is the angle from the muzzle to the target
	var want := clampf(rad_to_deg(best_angle), Balance.AIM_MIN_DEG, Balance.AIM_MAX_DEG)
	if stick > 0.0 and _has_target and not is_equal_approx(want, _target_deg):
		# v0.9.43: two knots that score alike used to trade places every tenth of a second
		var keep := _aim_score(info, deg_to_rad(_target_deg), reach, half)
		if keep > 0.0 and best_score < keep * (1.0 + stick):
			return
	if not is_equal_approx(want, _target_deg):
		retargets += 1
	_target_deg = want


func _aim_score(info: Array, a: float, reach: float, half: float) -> float:
	var score := 0.0
	for x in info:
		var dist: float = x[1]
		if dist > reach + float(x[2]):
			continue
		var off := absf(wrapf(float(x[0]) - a, -PI, PI))
		if dist <= float(x[2]) or off <= half + atan2(float(x[2]), dist):
			score += float(x[3])
	return score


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
		if n >= candidates and not tank_all:
			break
	return v * float(prof["dmg"]) * float(prof["burn"])


func _choose_tank(th: Flamethrower) -> void:
	if th.swap_t > 0.0 or th.mech("gatling") > 0.0:
		return
	if reactor and th.tanks.size() > 1 and th.mech("gatling") <= 0.0:
		if _swap_cd <= swap_cooldown - reactor_beat and th.firing:
			var best_r := -1
			var best_rs := 0.1
			for i in th.tanks.size():
				if i == th.active or float(th.fuel[i]) < float(th.tanks[i]["capacity"]) * 0.2:
					continue
				var rs0 := _react_share(th, i)
				if rs0 > best_rs:
					best_rs = rs0
					best_r = i
			if best_r >= 0:
				th.swap_to(best_r)
				swaps += 1
				_swap_cd = swap_cooldown
		return
	if combo and th.tanks.size() > 1 and th.mech("gatling") <= 0.0:
		var dt_s: float = swap_cooldown - _swap_cd
		if _combo_mode == 0:
			if th.active != 0 and float(th.fuel[0]) >= float(th.tanks[0]["capacity"]) * 0.2 and dt_s >= 0.6:
				th.swap_to(0)
				swaps += 1
				_swap_cd = swap_cooldown
			elif th.active == 0 and dt_s >= combo_prime_s and _react_share(th, 1) > 0.15 and float(th.fuel[1]) >= float(th.tanks[1]["capacity"]) * 0.25:
				_combo_mode = 1
				th.swap_to(1)
				swaps += 1
				_swap_cd = swap_cooldown
		else:
			if dt_s >= combo_finish_s and float(th.fuel[0]) >= float(th.tanks[0]["capacity"]) * 0.25:
				_combo_mode = 0
				th.swap_to(0)
				swaps += 1
				_swap_cd = swap_cooldown
		return
	if rotate > 0.0 and th.tanks.size() > 1:                # (lab only: a blind rotation, to measure against)
		if _swap_cd <= swap_cooldown - rotate and th.firing:
			var nxt: int = (th.active + 1) % th.tanks.size()
			if float(th.fuel[nxt]) >= float(th.tanks[nxt]["capacity"]) * 0.25:
				th.swap_to(nxt)
				swaps += 1
				_swap_cd = swap_cooldown
		return
	# v0.9.64: a swap that sets reactions off may come sooner than the usual cooldown
	var for_react := react_bonus > 0.0 and _swap_cd <= swap_cooldown - react_cd
	if _swap_cd > 0.0 and not for_react:
		return
	if th.xr != null and th.xr.bot_alternate() and th.tanks.size() > 1:      # LAB (exotics0940): a rule pays for alternating
		var other: int = (th.active + 1) % th.tanks.size()
		if float(th.fuel[other]) >= float(th.tanks[other]["capacity"]) * 0.25:
			th.swap_to(other)
			swaps += 1
			_swap_cd = swap_cooldown
		return
	var cur: float = (_tank_value(th.tanks[th.active]) * (th.xr.bot_value(th.active) if th.xr != null else 1.0)) if float(th.fuel[th.active]) >= 1.0 else 0.0
	var gain := swap_gain * (2.0 if th._focus_rate() > 0.0 else 1.0)    # v0.9.9: Fixated: stay on one fuel unless another is far better
	var best := th.active
	var best_v := cur
	for i in th.tanks.size():
		if i == th.active:
			continue
		var cap: float = th.tanks[i]["capacity"]
		if float(th.fuel[i]) < cap * 0.25:
			continue
		var v: float = _tank_value(th.tanks[i]) * (th.xr.bot_value(i) if th.xr != null else 1.0)
		if react_bonus > 0.0:
			var rs := _react_share(th, i)
			if _swap_cd > 0.0 and rs <= 0.0:
				continue                         # inside the usual cooldown only a reaction earns a swap
			v *= 1.0 + react_bonus * rs
		elif _swap_cd > 0.0:
			continue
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


## The lab's column: over the last WALL_SECS seconds, "seconds:firing:dry:cooling:alive:at truck:kills:hearts lost:boss up"
## (shares of the time, mean counts, and the share of the window a boss was up).
func wall_text() -> String:
	if _wall.size() < 2:
		return ""
	var dt := 0.0
	var acc := [0.0, 0.0, 0.0, 0.0, 0.0]
	var boss := 0.0
	for i in range(1, _wall.size()):
		var b: Array = _wall[i]
		dt += float(b[0])
		for k in 5:
			acc[k] += float(b[k + 1])
		boss += float(b[0]) * int(b[8])
	dt = maxf(0.001, dt)
	return "%.0f:%.2f:%.2f:%.2f:%.1f:%.1f:%d:%.1f:%.2f" % [dt, acc[0] / dt, acc[1] / dt, acc[2] / dt, acc[3] / dt, acc[4] / dt,
		int(_wall[-1][6]) - int(_wall[0][6]), float(_wall[0][7]) - float(_wall[-1][7]), boss / dt]


func summary() -> Dictionary:
	var a := maxf(0.001, t_alive)
	return {"uptime": t_firing / a, "dry": t_dry / a, "cooling": t_cooling / a, "swaps": swaps, "peak_enemies": peak_enemies,
		"retargets": retargets / a, "blind": t_blind / a, "toggles": toggles / a}
