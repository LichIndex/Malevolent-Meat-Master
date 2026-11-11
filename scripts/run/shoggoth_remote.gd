class_name ShoggothRemote
extends Node
## v0.7.3: Shoggoth Remote Control. The Shoggoth drives the pig through a run: it aims where
## the flame covers the most urgent mutants, fires only at mutants that aren't already done
## for, vents before the heat warning, picks the tank that does most to what's coming and
## swaps when one runs dry (the balance lab's pilot, LabBot, the same rules every build is
## measured with). It starts the truck when the pig is hurt (Balance.REMOTE_HURT_HP) or
## at the threat you chose (AUTO: a couple of levels under what the kit holds there).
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
var _aim := 0.0
var _target := 0.0


func setup(r: RunController, start_on: bool) -> void:
	run = r
	name = "ShoggothRemote"
	process_priority = -10           # before the pig and the gun, so they act on its choices this frame
	bot = LabBot.new(run)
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
		_aim = p.aim_deg
		_target = p.aim_deg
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
	# the pilot picks an angle every tenth of a second; the pig turns to it smoothly
	var before := p.aim_deg
	bot.step(delta)
	if not is_equal_approx(p.aim_deg, before):
		_target = p.aim_deg
	_aim = move_toward(_aim, _target, Balance.REMOTE_AIM_RATE * delta)
	p.aim_deg = _aim
	if run.state == RunController.State.RUNNING:
		var why := ""
		if p.hp <= GameState.remote_hurt:             # v0.9.38: a setting (3, 5, 10 or 20 HP)
			why = "hurt (%d HP)" % p.hp
		elif truck_at > 0.0 and run.threat >= truck_at:
			why = "threat %.1f reached" % run.threat
		if why != "":
			called = why
			if run.run_log:
				run.run_log.remote_truck(why)
			run.start_extraction()
			if p.hp <= GameState.remote_hurt:
				run.quiet_exit()                       # v0.9.25: a hurt call goes quietly (no horn wave for a pig on its last legs)
			run._banner("THE SHOGGOTH STARTS THE TRUCK!" + (" QUIETLY." if run.extract_quiet else ""), Color("8fe06a"), 2.0)
