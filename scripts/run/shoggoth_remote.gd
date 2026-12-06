class_name ShoggothRemote
extends Node
## v0.7.3: Shoggoth Remote Control. The Shoggoth drives the pig through a run: it aims where
## the flame covers the most urgent mutants, fires only at mutants that aren't already done
## for, vents before the heat warning, picks the tank that does most to what's coming and
## swaps when one runs dry (the balance lab's pilot, LabBot, the same rules every build is
## measured with). It starts the truck when the pig is hurt (v0.9.63: four conditions you switch on and off), at the threat you chose
## (AUTO: a couple of levels under what the kit holds there), or (v0.9.43) for a boss it is not going
## to kill before the boss kills the pig, while the truck can still make it.
##
## Its fee: it eats Balance.REMOTE_TAX (20%) of the cuts of meat that drop while it drives,
## exactly one cut in five, counted as they drop. R (or the HUD button) hands the controls
## back and forth at any time; the hub's Map tab sets whether runs start with it on.

signal toggled(on: bool)

var run: RunController
var bot: LabBot
var crew_cfg: Dictionary = {}
var on := false
var t_on := 0.0                      # seconds it drove
var t_total := 0.0                   # seconds of the run (not counting pauses)
var eaten := 0                       # cuts it ate
var truck_at := -1.0                 # the threat it starts the truck at (0 = only when hurt)
var called := ""                     # why it started the truck ("" = it didn't)
var called_threat := 0.0             # v0.9.76: and the threat it did so at
var called_at := 0.0                 # and how long it had been driving
var _tax_acc := 0.0
# v0.9.43: the boss watch. A boss at the truck takes Balance.BOSS_HIT every BITE_EVERY s (v0.9.63: the one bite clock) and the truck takes
# EXTRACTION_TIME to come, so a call made when the pig is already hurt is too late. It measures how fast the boss
# is going down and starts the truck while there is still time to leave.
var _boss_id := 0
var _boss_hp := 0.0                  # the boss's pools at the last sample
var _boss_rate := 0.0                # pools a second it is losing (smoothed)
var _boss_t := 0.0
# v0.9.73: what it has learned. The fights the pilot kept (bot.boss_fights) go into GameState's memory as they end.
var _learned := 0                    # fights already filed
var _closed := false                 # the run's end is filed
var _cold := false                   # truck_at is the sheet's estimate, for want of knowing the build (it goes when a boss does)
const COLD_PAST_BOSS := 4.0          # ...and on a run that starts deep, not before this far past its first boss


func setup(r: RunController, start_on: bool) -> void:
	run = r
	name = "ShoggothRemote"
	process_priority = -10           # before the pig and the gun, so they act on its choices this frame
	bot = LabBot.new(run)
	bot.aim_rate = Balance.REMOTE_AIM_RATE
	set_truck()
	if start_on:
		set_on(true)


## The threat it starts the truck at, from the settings as they stand.
func set_truck() -> void:
	if not crew_cfg.is_empty():
		var mode := String(crew_cfg.get("truck_mode", "hurt"))
		if mode == "hurt":
			truck_at = 0.0
			_cold = false
		elif mode == "threat":
			truck_at = maxf(1.0, float(crew_cfg.get("truck_at", 10.0)))
			_cold = false
		else:
			truck_at = GameState.remote_auto_trigger_for_lo(run.lo, run.dest_id)
			_cold = GameState.remote_auto_cold_for_lo(run.lo, run.dest_id) and truck_at > 0.0
	else:
		truck_at = GameState.run_truck_at(run.dest_id)       # v0.8.4: AUTO, less an 8-Ball goal's threat cut
		# v0.9.73: AUTO on a build it knows nothing of is the sheet's estimate, and only until the build beats a boss
		_cold = GameState.remote_auto_cold() and truck_at > 0.0 and is_equal_approx(truck_at, GameState.remote_auto_trigger(run.dest_id))
	var started := float(run.start_threat) if not crew_cfg.is_empty() else maxf(float(run.start_threat), RunController.sim_start_threat if RunController.sim else 0.0)
	if truck_at > 0.0 and started > 0.0:
		truck_at = maxf(truck_at, started + 2.0)      # v0.7.7: never the moment a START THREAT run begins
		if _cold:
			var first := float(BossDB.next_beat(int(floor(started))))
			if first > 0.0:
				truck_at = maxf(truck_at, first + COLD_PAST_BOSS)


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
	var rate := float(crew_cfg.get("remote_tax", Balance.REMOTE_TAX)) if not crew_cfg.is_empty() else Balance.REMOTE_TAX
	var keep := 0
	for i in qty:
		_tax_acc += rate
		if _tax_acc >= 1.0 - 1e-6:
			_tax_acc -= 1.0
			eaten += 1
		else:
			keep += 1
	return keep


func _process(delta: float) -> void:
	if run == null or run.player == null:
		return
	if not run.player.alive or run.state > RunController.State.EXTRACTING:
		_close()
	if not run.player.alive:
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
	_learn()
	if _cold and known_rate() > 0.0:                 # it has beaten a boss with this build: it stays while it is winning
		_cold = false
		truck_at = 0.0
	if run.state == RunController.State.RUNNING:
		var why := ""
		var hw := hurt_why()                          # v0.9.63: the call conditions that are switched on
		if hw != "":
			why = hw
		elif bool(GameState.remote_call.get("boss", true)) and boss_lost():      # v0.9.43: a boss it can't kill before the boss kills the pig
			why = "a boss it can't stop"
		elif truck_at > 0.0 and run.threat >= truck_at:
			why = "threat %.1f reached" % run.threat
		if why != "":
			called = why
			called_threat = run.threat
			called_at = t_on
			if run.run_log:
				run.run_log.remote_truck(why)
			run.start_extraction()
			if hw != "" or why == "a boss it can't stop":
				run.quiet_exit()                       # v0.9.25: a hurt call goes quietly (no horn wave for a pig on its last legs)
			run._banner("THE SHOGGOTH STARTS THE TRUCK!" + (" QUIETLY." if run.extract_quiet else ""), Color("8fe06a"), 2.0)


## v0.9.63: why the pig's state starts the truck now ("" = it doesn't): the first of the call
## conditions switched on (GameState.remote_call) that holds. Hurt means hurt (v0.9.43): a number at
## or above what the pig started with does nothing until it has lost something.
func hurt_why() -> String:
	var p := run.player
	var c: Dictionary = GameState.remote_call
	var hp_lost := p.hp < p.hp_max
	var armor_lost := p.temp_max >= 1.0 and p.temp_hp < p.temp_max - 0.01
	var hearts := int(floor(p.temp_hp + 0.001))
	if bool(c.get("any", false)) and (hp_lost or armor_lost):
		return "hurt (%d HP, %d armor)" % [p.hp, hearts]
	if bool(c.get("hp", false)) and hp_lost and p.hp <= int(c.get("hp_at", 5)):
		return "hurt (%d HP)" % p.hp
	if bool(c.get("armor", false)) and armor_lost and hearts <= int(c.get("armor_at", 0)):
		return "armor down (%d left)" % hearts
	# v0.9.73: with no boss on the field, a pig this many hearts down from full is losing to the crowd. On the one
	# bite clock a full pig lasts about as long as the truck takes, so 5 HP left is too late (lab pilot0973).
	if bool(c.get("crowd", false)) and not _boss_live():
		var down := (float(p.hp_max) + p.temp_max) - (float(p.hp) + p.temp_hp)
		if down >= float(int(c.get("crowd_at", Balance.REMOTE_CROWD_HEARTS))) - 0.001:
			return "losing to the crowd (%d hearts down)" % int(floor(down + 0.001))
	return ""


func _boss_live() -> bool:
	var b = run.boss
	return b != null and is_instance_valid(b) and not b.dead


func hurt() -> bool:
	return hurt_why() != ""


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


## v0.9.73: the boss this kit burns a second, in the kit's own terms (LabBot.boss_eff): as the last boss it beat
## in this run went, or else as it remembers this build doing. 0: it has nothing to go on.
func known_rate() -> float:
	for i in range(bot.boss_fights.size() - 1, -1, -1):
		var f: Dictionary = bot.boss_fights[i]
		if bool(f["won"]):
			var r := fight_rate(f)
			if r > 0.0:
				return r
	return GameState.shog_rate(run.lo)


## A finished (or cut-off) fight's rate: what it burned off the boss, over the time from its first damage. 0: too short to say.
static func fight_rate(f: Dictionary, now := -1.0) -> float:
	if float(f["t_hit"]) < 0.0:
		return 0.0
	var end := float(f["t_end"]) if float(f["t_end"]) >= 0.0 else now
	var dur := end - float(f["t_hit"])
	if dur < 3.0:
		return 0.0
	return float(f["eff"]) * (1.0 - (0.0 if bool(f["won"]) else float(f["eff_left"]))) / dur


## Files the fights that have ended since the last look.
func _learn() -> void:
	while _learned < bot.boss_fights.size() and float(bot.boss_fights[_learned]["t_end"]) >= 0.0:
		var f: Dictionary = bot.boss_fights[_learned]
		_learned += 1
		var r := fight_rate(f)
		if r > 0.0 and (bool(f["won"]) or float(f["t_end"]) - float(f["t_hit"]) >= 10.0):
			GameState.shog_learn(run.lo, r, bool(f["won"]))


## The run is over: the fight it was in (if any) is filed, and a death or a trip home is remembered.
func _close() -> void:
	if _closed:
		return
	_closed = true
	if t_on <= 0.0:
		return
	_learn()
	if _learned < bot.boss_fights.size():            # the boss was still up
		var f: Dictionary = bot.boss_fights[_learned]
		_learned = bot.boss_fights.size()
		var r := fight_rate(f, run.clock)
		if r > 0.0 and run.clock - float(f["t_hit"]) >= 10.0:
			GameState.shog_learn(run.lo, r, false)
	if not on:
		return
	if not run.player.alive:
		GameState.shog_died(run.lo, run.dest_id, run.threat)
		GameState.shog_held(run.lo, run.dest_id, run.threat, true, true, t_on)
	elif run.state == RunController.State.EXTRACTED:
		GameState.shog_home(run.lo, run.dest_id, run.threat)
		# v0.9.76: a truck it called for the pig's sake says where the build stops; one called at a threat only that it lasts that far
		GameState.shog_held(run.lo, run.dest_id, called_threat if called_threat > 0.0 else run.threat, called != "" and not called.begins_with("threat"), false,
				INF if called.begins_with("a boss") else called_at)       # (a boss it met on the way in says nothing of how it holds the crowd)


## True when the boss will outlast the pig and now is the last moment the truck can still make it. The pig has
## about as long to live as the truck takes (plus the margin); then, v0.9.73:
##  - if it knows how fast this kit burns a boss (known_rate), the boss is lost when what is left of it would take
##    more than REMOTE_BOSS_SAFETY of the pig's time. The first seconds of a fight say little: most bosses are
##    barely dented when the choice has to be made, and a boss's pools differ two hundredfold from one to the next;
##  - if it knows nothing yet, as before: the boss is being burned and, at the rate it is going down, outlasts the pig.
func boss_lost() -> bool:
	var b = run.boss
	if b == null or not is_instance_valid(b) or b.dead:
		return false
	var p := run.player
	var blows := ceilf(float(p.hp) + p.temp_hp)
	var pig_time := boss_eta() + blows * Balance.BITE_EVERY
	if pig_time > GameState.extraction_time() + Balance.REMOTE_BOSS_MARGIN:
		return false
	var rate := known_rate()
	if rate > 0.0:
		return bot.boss_eff(b) / rate > pig_time * Balance.REMOTE_BOSS_SAFETY
	if _boss_rate <= 0.0:
		return false
	return _boss_pools(b) / _boss_rate > pig_time
