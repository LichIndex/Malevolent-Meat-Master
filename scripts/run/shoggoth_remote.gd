class_name ShoggothRemote
extends Node
## v0.7.3: Shoggoth Remote Control. The Shoggoth drives the pig through a run: it aims where
## the flame covers the most urgent mutants, fires only at mutants that aren't already done
## for, vents before the heat warning, picks the tank that does most to what's coming and
## swaps when one runs dry (the balance lab's pilot, LabBot, the same rules every build is
## measured with). It starts the truck when the pig is hurt (your setting), at the threat you chose
## (AUTO: a couple of levels under what the kit holds there), or (v0.9.43) for a boss it is not going
## to kill before the boss kills the pig, while the truck can still make it.
##
## Its fee: it eats Balance.REMOTE_TAX (20%) of the cuts of meat that drop while it drives,
## exactly one cut in five, counted as they drop. R (or the HUD button) hands the controls
## back and forth at any time; the hub's Map tab sets whether runs start with it on.

signal toggled(on: bool)

var run: RunController
var bot: LabBot
var on := false
var t_on := 0.0                      # seconds it drove
var t_total := 0.0                   # seconds of the run (not counting pauses)
var eaten := 0                       # cuts it ate
var truck_at := -1.0                 # the threat it starts the truck at (0 = only when hurt)
var called := ""                     # why it started the truck ("" = it didn't)
var _tax_acc := 0.0
# v0.9.43: the boss watch. A boss at the truck takes Balance.BOSS_HIT every BITE_EVERY s (v0.9.63: the one bite clock) and the truck takes
# EXTRACTION_TIME to come, so a call made when the pig is already hurt is too late. It measures how fast the boss
# is going down and starts the truck while there is still time to leave.
var _boss_id := 0
var _boss_hp := 0.0                  # the boss's pools at the last sample
var _boss_rate := 0.0                # pools a second it is losing (smoothed)
var _boss_t := 0.0


func setup(r: RunController, start_on: bool) -> void:
	run = r
	name = "ShoggothRemote"
	process_priority = -10           # before the pig and the gun, so they act on its choices this frame
	bot = LabBot.new(run)
	bot.aim_rate = Balance.REMOTE_AIM_RATE
	truck_at = GameState.run_truck_at(run.dest_id)       # v0.8.4: AUTO, less an 8-Ball goal's threat cut
	if truck_at > 0.0 and run.start_threat > 0:
		truck_at = maxf(truck_at, float(run.start_threat) + 2.0)      # v0.7.7: never the moment a START THREAT run begins
	if start_on:
		set_on(true)


func set_on(v: bool) -> void:
	if v == on or run == null or run.player == null:
		return
	on = v
	var p := run.player
	if on:
		bot._target_deg = p.aim_deg      # it starts from where you were pointing
		bot._target_set = true
	else:
		p.thrower.bot_trigger = -1   # the fire button is yours again
		p._mouse_aim = true
	toggled.emit(on)
	if run.run_log:
		run.run_log.remote_toggled(on)


func toggle() -> void:
	set_on(not on)


## Share of the run it drove so far.
func share() -> float:
	return t_on / t_total if t_total > 0.0 else (1.0 if on else 0.0)


## Meat that drops while it drives: it eats one cut in five. Returns the cuts you keep.
func tax(qty: int) -> int:
	if not on:
		return qty
	var keep := 0
	for i in qty:
		_tax_acc += Balance.REMOTE_TAX
		if _tax_acc >= 1.0 - 1e-6:
			_tax_acc -= 1.0
			eaten += 1
		else:
			keep += 1
	return keep


func _process(delta: float) -> void:
	if run == null or run.player == null or not run.player.alive:
		return
	if run.state != RunController.State.RUNNING and run.state != RunController.State.EXTRACTING:
		if on:
			run.player.thrower.bot_trigger = 0
		return
	t_total += delta
	if not on:
		return
	t_on += delta
	var p := run.player
	# the pilot picks an angle every tenth of a second and turns the pig to it (v0.9.43: the pilot does the
	# turning itself, so it knows where the flame points when it decides to fire)
	bot.step(delta)
	_watch_boss(delta)
	if run.state == RunController.State.RUNNING:
		var why := ""
		if hurt():                                    # v0.9.38: a setting (3, 5, 10 or 20 HP)
			why = "hurt (%d HP)" % p.hp
		elif boss_lost():                             # v0.9.43: a boss it can't kill before the boss kills the pig
			why = "a boss it can't stop"
		elif truck_at > 0.0 and run.threat >= truck_at:
			why = "threat %.1f reached" % run.threat
		if why != "":
			called = why
			if run.run_log:
				run.run_log.remote_truck(why)
			run.start_extraction()
			if hurt() or why == "a boss it can't stop":
				run.quiet_exit()                       # v0.9.25: a hurt call goes quietly (no horn wave for a pig on its last legs)
			run._banner("THE SHOGGOTH STARTS THE TRUCK!" + (" QUIETLY." if run.extract_quiet else ""), Color("8fe06a"), 2.0)


## v0.9.43: hurt means hurt. A setting at or above the pig's full health (10 HP on a pig with 10) used to start
## the truck in the first second of every run; now the pig has to have lost something.
func hurt() -> bool:
	var p := run.player
	return p.hp < p.hp_max and p.hp <= GameState.remote_hurt


func _boss_pools(b: Enemy) -> float:
	return float(b.pools["shield"]) + float(b.pools["armor"]) + float(b.pools["health"])


func _watch_boss(delta: float) -> void:
	var b = run.boss
	if b == null or not is_instance_valid(b) or b.dead:
		_boss_id = 0
		return
	if b.get_instance_id() != _boss_id:
		_boss_id = b.get_instance_id()
		_boss_hp = _boss_pools(b)
		_boss_rate = 0.0
		_boss_t = 0.0
		return
	_boss_t += delta
	if _boss_t >= 1.0:
		var now := _boss_pools(b)
		var lost := maxf(0.0, _boss_hp - now) / _boss_t
		_boss_rate = lost if _boss_rate <= 0.0 else lerpf(_boss_rate, lost, 0.35)
		_boss_hp = now
		_boss_t = 0.0


## Seconds until the boss stands at the truck (0: it is there).
func boss_eta() -> float:
	var b = run.boss
	if b == null or not is_instance_valid(b) or b.dead:
		return INF
	var spd := maxf(1.0, b.speed * (1.0 - clampf(b.slow, 0.0, 0.8)))
	return b.position.distance_to(b.target) / spd + maxf(0.0, b.stun)


## True when the boss will outlast the pig and now is the last moment the truck can still make it: the boss
## is being burned (so its rate means something), it will not die before the pig does, and the pig has about
## as long to live as the truck takes.
func boss_lost() -> bool:
	var b = run.boss
	if b == null or not is_instance_valid(b) or b.dead or _boss_rate <= 0.0:
		return false
	var p := run.player
	var blows := ceilf((float(p.hp) + p.temp_hp) / float(Balance.BOSS_HIT))
	var pig_time := boss_eta() + blows * Balance.BITE_EVERY
	var boss_time := _boss_pools(b) / _boss_rate
	return boss_time > pig_time and pig_time <= Balance.EXTRACTION_TIME + Balance.REMOTE_BOSS_MARGIN
