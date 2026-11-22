class_name RunLog
extends Node
## v0.7.1: a run's part of the debug log (DebugLog). Added by the RunController when the log
## is on (never in the balance lab). At the start it writes the destination and the whole kit
## (every part, tank and the numbers that come out of them); every SNAPSHOT_EVERY seconds a
## snapshot line (threat, kills, mutants on screen, health and armor, heat, fuel, how much of
## the time the gun was firing, cooling or dry, damage dealt, frame rate); as it happens each
## threat level, mutator, hit taken, overheat, empty tank, salvage drop, elite kill, frame
## hitch and the truck call; and at the end how it went and what was banked.
## v0.7.3: Shoggoth Remote Control hand-overs, its truck calls and what it drove and ate.

static var SNAPSHOT_EVERY := 10.0       # seconds between snapshot lines (tests shorten it)
const HITCH_MS := 120.0               # a frame slower than this, and 3x the recent average, is logged (at most one a second)
## v0.9.84: a frame's length is read off the wall clock. The engine never reports more than about 150 ms for
## a frame (a 900 ms stall read as 149), so every hitch in the logs before this said "125 to 150 ms" however
## long the game really stood still: the v0.9.83 logs held freezes of 34 to 61 seconds that read as 140 ms.
## A frame of FREEZE_MS or longer is logged as a FREEZE, every time.
const FREEZE_MS := 1000.0

var run: RunController
var _t := 0.0                         # seconds of play (not paused)
var _snap_t := 0.0
var _last_level := -1
var _last_mut := 0
var _last_salvage := 0
var _last_state := -1
var _last_bp := ""
var _kill_types := {}
var _elites := 0
var _killed_hp := 0.0                 # health + armor + shields of everything killed
var _hits := 0
var _soaked := 0
var _hit_by := {}
var _heat_hits := 0
var _last_attacker := ""
var _overheat := false
var _overheat_t0 := 0.0
var _overheats := 0
var _overheat_time := 0.0
var _t_fire := 0.0
var _t_dry := 0.0
var _t_cool := 0.0
var _dries := 0
var _swaps := 0
var _peak_alive := 0
var _frames := 0
var _worst_ms := 0.0
var _hitches := 0
var _last_hitch_t := -9.0
var _fps_min := 9999.0
var _avg_ms := 16.7                   # recent frame time (a slow machine's steady pace isn't a hitch)
var _last_usec := 0                   # v0.9.84: the wall clock at the last frame (0: skip the next measure, after a pause)
var _freezes := 0
var _freeze_s := 0.0
# the snapshot window
var _w := {}


func setup(r: RunController) -> void:
	run = r
	name = "RunLog"
	DebugLog.run_log = self
	DebugLog.run_begin()
	_start()
	_reset_window()
	var p := run.player
	p.heat_damaged.connect(_on_heat_hit)
	p.died.connect(_on_died)
	p.thrower.ran_dry.connect(_on_dry)
	p.thrower.swapped.connect(func(_i): _swaps += 1)
	p.thrower.overheating.connect(_on_overheating)


func _exit_tree() -> void:
	if DebugLog.run_log == self:
		DebugLog.run_log = null
		if not run or not run._finished:
			DebugLog.event("RUN", "left the run without finishing it (quit to the menu or closed the game)")
			DebugLog.run_end()


func _reset_window() -> void:
	_w = {"t": 0.0, "fire": 0.0, "kills": 0, "hp": 0.0, "frames": 0, "worst": 0.0}


func _ev(cat: String, msg: String) -> void:
	DebugLog.event(cat, "%s %s" % [_clock(), msg])


func _clock() -> String:
	var s := int(_t)
	return "%02d:%02d" % [s / 60, s % 60]


# ======================================================================= start
func _start() -> void:
	var G := GameState
	var lo: Dictionary = run.lo
	var fq: Array = ["CLASSIC", "LIVE LOW", "LIVE HIGH", "LIVE ULTRA"]
	DebugLog.event("RUN", "===== run %d START: %s (%s)%s%s, fire %s%s =====" % [int(G.stats["runs"]), run.dest["name"], run.dest_id,
		", GAUNTLET" if run.gauntlet else "", (", starting at threat %.1f" % run.threat) if run.threat > 0.0 else "", fq[clampi(Settings.fire_quality, 0, 3)] if RunController.live_fire else "CLASSIC",
		", MAGIC 8-BALL" if G.eightball_on() else ""])
	DebugLog.detail("balance: " + Tuning.text())                 # v0.7.7: the BALANCE menu's numbers for this run
	var f := G.kit_factors(lo)
	var hold := G.hold_for_power(float(f["power"]), run.dest_id)
	DebugLog.detail("kit: peak DPS %s, flow %.1f/s (pressure %.2f), cone %.1f°, range %d, heat cap %d, cooling %.1f/s, armor %d (+%.2f/s), %d tank%s" % [
		UITheme.grouped(int(lo["peak_dps"])), float(lo["flow"]), float(lo.get("pressure", 0.0)), float(lo["cone"]), int(lo["range"]), int(lo["heat_cap"]), float(lo["cool"]),
		int(lo.get("armor_pool", 0)), float(lo.get("armor_regen", 0.0)), lo["tanks"].size(), "" if lo["tanks"].size() == 1 else "s"])
	# v0.9.86: the score (the sheet's factors, and what the lab found the set, keystone, exotic and mutations worth)
	DebugLog.detail("the score: fire time %d%%, fuel %d%%, mix x%.2f, reach x%.2f, set and effects x%.2f -> holds about threat %.1f here (best here %d, best anywhere %d)" % [
		int(round(float(f["duty"]) * 100)), int(round(float(f["fuel"]) * 100)), float(f["mix"]), float(f["reach"]), float(f.get("fx", 1.0)), hold,
		int(G.best_threat_at.get(run.dest_id, 0)), int(G.stats["best_threat"])])
	for slot in ItemDB.SLOTS:
		DebugLog.detail("%-8s %s" % [slot + ":", DebugLog.item(G.find_item(int(G.equipped.get(slot, 0))))])
	for i in lo["tanks"].size():
		var p: Dictionary = lo["tanks"][i]
		DebugLog.detail("tank %d:  %s: %.1f dmg x %.2fs burn (x%.2f health, x%.2f shields, x%.2f armor), heat %.2f/unit, capacity %d, regen %.1f/s%s" % [
			i + 1, p["name"], float(p["dmg"]), float(p["burn"]), float(p["mult_health"]), float(p["mult_shield"]), float(p["mult_armor"]), float(p["heat"]),
			int(p["capacity"]), float(p["regen"]),
			"" if (p["behaviors"] as Dictionary).is_empty() else ", effects " + str((p["behaviors"] as Dictionary).keys())])
	DebugLog.detail("armor: %s" % G.armor_id)
	var sets: Array = lo.get("set_lines", [])
	if not sets.is_empty():
		DebugLog.detail("sets: " + "; ".join(PackedStringArray(sets.map(func(x): return str(x)))))
	if not (lo.get("behaviors", {}) as Dictionary).is_empty():
		DebugLog.detail("gun effects: " + str((lo["behaviors"] as Dictionary).keys()))
	if not run.mutators.is_empty():
		DebugLog.detail("mutators: " + str(run.mutators))
	DebugLog.detail("going in with: %s Sprinkles, %d parts in the stash, smoker %d cuts, loot filter %s, Shoggoth remote %s (truck: %s)" % [UITheme.grouped(int(G.cash)), G.stash.size(),
		run.smoker_total, String(G.filter_for("").get("name", "?")), "ON" if G.remote_on else "off", G.remote_truck_text(run.dest_id)])
	_last_level = run.threat_level
	_last_mut = run.mutators.size()
	_last_state = run.state


## v0.9.84: how long this frame took, by the wall clock (never less than the engine's own figure, which stops
## at about 150 ms). now_usec is passed in so a test can stand in for the clock. (The engine's figure is game
## time: on a sped-up clock, which only the dev tools use, it is brought back to real time first.)
func frame_ms(delta: float, now_usec: int) -> float:
	var ms := delta * 1000.0 / maxf(Engine.time_scale, 0.001)
	if _last_usec > 0:
		ms = maxf(ms, (now_usec - _last_usec) / 1000.0)
	_last_usec = now_usec
	return ms


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_UNPAUSED:
		_last_usec = 0                    # (a pause is not a freeze)


# ======================================================================= every frame
func _process(delta: float) -> void:
	if run == null or run.player == null or run._finished:
		return
	if run.state != RunController.State.RUNNING and run.state != RunController.State.EXTRACTING:
		_poll_state()
		return
	_t += delta
	var th: Flamethrower = run.player.thrower
	if th.firing:
		_t_fire += delta
		_w["fire"] = float(_w["fire"]) + delta
	elif th.dry and th.trigger:
		_t_dry += delta
	elif th.heat > 0.5:
		_t_cool += delta
	if _overheat and not th.overheated():
		_overheat = false
		var d := _t - _overheat_t0
		_overheat_time += d
		_ev("HEAT", "overheat over after %.1fs (hp %d, armor %.1f)" % [d, run.player.hp, run.player.temp_hp])
	_peak_alive = maxi(_peak_alive, run.enemies.size())
	var ms := frame_ms(delta, Time.get_ticks_usec())
	_frames += 1
	_w["frames"] = int(_w["frames"]) + 1
	_w["worst"] = maxf(float(_w["worst"]), ms)
	_worst_ms = maxf(_worst_ms, ms)
	var spike := ms > HITCH_MS and ms > 3.0 * _avg_ms
	_avg_ms = lerpf(_avg_ms, minf(ms, 250.0), 0.05)      # (one long freeze must not hide the hitches after it)
	if spike and _t > 1.0:
		_hitches += 1
		if ms >= FREEZE_MS:
			_freezes += 1
			_freeze_s += ms / 1000.0
			_ev("FREEZE", "the game stood still for %.1f s (usually %.0f ms a frame; %d mutants, fire %s, %d parts in the haul)" % [ms / 1000.0, _avg_ms,
				run.enemies.size(), "live" if RunController.live_fire else "classic", run.salvage.size()])
		elif _t - _last_hitch_t >= 1.0:
			_last_hitch_t = _t
			_ev("HITCH", "%.0f ms frame (usually %.0f ms; %d mutants, fire %s)" % [ms, _avg_ms, run.enemies.size(), "live" if RunController.live_fire else "classic"])
	_w["t"] = float(_w["t"]) + delta
	_poll_state()
	_snap_t += delta
	if _snap_t >= SNAPSHOT_EVERY:
		_snap_t = 0.0
		_snapshot()


func _poll_state() -> void:
	if run.threat_level != _last_level:
		_last_level = run.threat_level
		_ev("THREAT", "threat %d (kills %d, %d mutants up, hp %d, armor %.1f)" % [run.threat_level, run.kills, run.enemies.size(), run.player.hp, run.player.temp_hp])
	if run.mutators.size() != _last_mut:
		for i in range(_last_mut, run.mutators.size()):
			var id: String = run.mutators[i]
			_ev("MUTATOR", "%s (%s)" % [EndgameDB.MUTATORS.get(id, {}).get("name", id), id])
		_last_mut = run.mutators.size()
	if run.salvage.size() != _last_salvage:
		for i in range(_last_salvage, run.salvage.size()):
			var it: Dictionary = run.salvage[i]
			_ev("LOOT", "%s%s" % [DebugLog.item(it), "" if GameState.loot_keeps(it) else " (the loot filter will scrap it)"])
		_last_salvage = run.salvage.size()
	if run.blueprint != _last_bp:
		_last_bp = run.blueprint
		_ev("LOOT", "still blueprint: " + run.blueprint)
	if run.state != _last_state:
		_last_state = run.state
		match run.state:
			RunController.State.EXTRACTING:
				_ev("TRUCK", "truck started at threat %.1f (hp %d, armor %.1f, %d mutants up)" % [run.threat, run.player.hp, run.player.temp_hp, run.enemies.size()])
			RunController.State.EXTRACTED:
				_ev("TRUCK", "extracted")


func _snapshot() -> void:
	var th: Flamethrower = run.player.thrower
	var p := run.player
	var fuel := []
	for i in th.tanks.size():
		fuel.append("%s%d/%d" % ["*" if i == th.active else "", int(th.fuel[i]), int(th.tanks[i]["capacity"])])
	var wt := maxf(0.001, float(_w["t"]))
	var fps := float(_w["frames"]) / wt
	_fps_min = minf(_fps_min, fps)
	_ev("SNAP", "T%.1f kills %d (+%d) up %d hp %d armor %.1f heat %d%% fuel %s | firing %d%% | killed %s hp/s | fps %.0f (worst frame %.0f ms)%s" % [
		run.threat, run.kills, int(_w["kills"]), run.enemies.size(), p.hp, p.temp_hp, int(round(100.0 * th.heat / maxf(1.0, th.heat_cap))),
		" ".join(PackedStringArray(fuel)), int(round(100.0 * float(_w["fire"]) / wt)), UITheme.grouped(int(float(_w["hp"]) / wt)), fps, float(_w["worst"]),
		(" | SHOGGOTH driving, ate %d" % run.remote.eaten) if run.remote and run.remote.on else ""])
	_reset_window()


# ======================================================================= events (RunController calls)
func kill(e: Enemy) -> void:
	_kill_types[e.type_id] = int(_kill_types.get(e.type_id, 0)) + 1
	var hp := 0.0
	for k in e.max_pools:
		hp += float(e.max_pools[k])
	_killed_hp += hp
	_w["kills"] = int(_w["kills"]) + 1
	_w["hp"] = float(_w["hp"]) + hp
	if e.elite:
		_elites += 1
		_ev("ELITE", "killed an elite %s (%s pool)" % [e.type_id, UITheme.grouped(int(hp))])


func contact(e: Enemy, hp_before: int, armor_before: float) -> void:
	_hits += 1
	var who := e.type_id + (" (elite)" if e.elite else "")
	_last_attacker = who
	_hit_by[who] = int(_hit_by.get(who, 0)) + 1
	var p := run.player
	var took_hp := hp_before - p.hp
	if took_hp <= 0 and p.temp_hp < armor_before:
		_soaked += 1
	_ev("HIT", "%s reached you: hp %d -> %d, armor %.1f -> %.1f (%d mutants up, heat %d%%)" % [who, hp_before, p.hp, armor_before, p.temp_hp,
		run.enemies.size(), int(round(100.0 * p.thrower.heat / maxf(1.0, p.thrower.heat_cap)))])


func _on_heat_hit(soaked: bool) -> void:
	_heat_hits += 1
	_last_attacker = "overheating"
	_ev("HEAT", "the gun burns you (%s): hp %d, armor %.1f" % ["armor took it" if soaked else "HP", run.player.hp, run.player.temp_hp])


func _on_overheating(_delta: float) -> void:
	if not _overheat:
		_overheat = true
		_overheat_t0 = _t
		_overheats += 1
		_ev("HEAT", "OVERHEATED firing (%d mutants up, fuel %d)" % [run.enemies.size(), int(run.player.thrower.fuel[run.player.thrower.active])])


func _on_dry() -> void:
	_dries += 1
	var th := run.player.thrower
	_ev("FUEL", "tank %d (%s) ran dry; others %s" % [th.active + 1, th.tanks[th.active]["name"], str(th.fuel.map(func(x): return int(x)))])


## v0.7.3: the Shoggoth took the controls or handed them back.
func remote_toggled(on: bool) -> void:
	var rc := run.remote
	_ev("REMOTE", "Shoggoth Remote Control %s%s" % ["ON: it drives, and eats 1 cut in 5" if on else "OFF: you drive",
		(" (starts the truck %s)" % ("at threat %.1f or when hurt" % rc.truck_at if rc and rc.truck_at > 0.0 else "only when hurt")) if on else ""])


## v0.7.3: the Shoggoth started the truck.
func remote_truck(why: String) -> void:
	_ev("REMOTE", "the Shoggoth starts the truck: " + why)


func _on_died() -> void:
	_ev("DEATH", "killed at threat %.1f by %s (%d mutants up, heat %d%%)" % [run.threat, _last_attacker if _last_attacker != "" else "?",
		run.enemies.size(), int(round(100.0 * run.player.thrower.heat / maxf(1.0, run.player.thrower.heat_cap)))])


# ======================================================================= end
func finish(extracted: bool) -> void:
	var r: Dictionary = GameState.last_run
	var a := maxf(0.001, _t)
	DebugLog.event("RUN", "===== run %d END: %s after %s at threat %d (%.1f), %d kills (%d elites) =====" % [int(GameState.stats["runs"]),
		"EXTRACTED" if extracted else ("DIED" if run.player and not run.player.alive else "ABANDONED"), DebugLog.dur(_t), run.threat_level, run.threat, run.kills, _elites])
	DebugLog.detail("gun: firing %d%%, cooling %d%%, dry with the trigger held %d%%; %d overheats (%.1fs), %d empty tanks, %d swaps; killed %s hp/s" % [
		int(round(100 * _t_fire / a)), int(round(100 * _t_cool / a)), int(round(100 * _t_dry / a)), _overheats, _overheat_time, _dries, _swaps,
		UITheme.grouped(int(_killed_hp / a))])
	DebugLog.detail("hits taken %d (%d soaked by armor) by %s; burned by your own gun %d times" % [_hits, _soaked, _sorted(_hit_by), _heat_hits])
	DebugLog.detail("kills by type: " + _sorted(_kill_types))
	var rc := run.remote
	if rc and rc.t_on > 0.0:
		DebugLog.detail("Shoggoth remote: drove %d%% of the run (%s), ate %d cuts, %s" % [int(round(rc.share() * 100.0)), DebugLog.dur(rc.t_on), rc.eaten,
			("started the truck: " + rc.called) if rc.called != "" else "didn't start the truck"])
	DebugLog.detail("most mutants up at once %d; %d frames (%.0f fps average), slowest %.0f ms, %d hitches%s, lowest %ds average %.0f fps (%s)" % [
		_peak_alive, _frames, _frames / a, _worst_ms, _hitches, ("" if _freezes == 0 else " (%d of them freezes, %.1f s in all)" % [_freezes, _freeze_s]),
		int(SNAPSHOT_EVERY), _fps_min if _fps_min < 9999.0 else _frames / a, Settings.pacing_text()])
	var mats := []
	for m in WorldDB.MAT_ORDER:
		mats.append("%d %s" % [int(floor(float(r.get("mats", {}).get(m, 0.0)))), m])
	var filt: Dictionary = r.get("filtered", {})
	DebugLog.detail("haul: %d raw cuts%s, %s%s, %d ingredients, %d salvage %s%s, %d Chemicals from elites%s, smoker %d of %d cooked" % [int(r.get("raw_count", 0)),
		"" if extracted else " (lost)", ", ".join(PackedStringArray(mats)), "" if float(r.get("lost_share", 0.0)) <= 0.0 else " (-%d%% lost)" % int(float(r["lost_share"]) * 100),
		int(r.get("ingredients_banked", 0)), r.get("salvage", []).size(), str(r.get("salvage_names", [])), "" if int(filt.get("n", 0)) == 0 else ", filter scrapped %d" % int(filt["n"]),
		int(r.get("mutagen", 0)) * Balance.MUTAGEN_CHEM, "" if String(r.get("blueprint", "")) == "" else ", blueprint " + String(r["blueprint"]),
		int(r.get("smoker_cooked", 0)), int(r.get("smoker_total", 0))])
	if int(r.get("over_parts", 0)) > 0:                   # v0.9.84
		DebugLog.detail("over a kill's limit of %d parts: %d more came home as scrap%s" % [Balance.KILL_PARTS_MAX, int(r["over_parts"]),
			(" (%s)" % GameState.gains_text(r.get("over", {}))) if extracted else " (lost)"])
	DebugLog.detail("after banking: %s" % GameState.save_summary())
	if DebugLog.run_log == self:
		DebugLog.run_log = null
	if DebugLog.errors > 0 or DebugLog.warnings > 0:
		DebugLog.detail("errors so far this session: %d errors, %d warnings (search the log for ERROR / SCRIPT / WARNING)" % [DebugLog.errors, DebugLog.warnings])
	DebugLog.run_end()


static func _sorted(d: Dictionary) -> String:
	var keys := d.keys()
	keys.sort_custom(func(x, y): return int(d[x]) > int(d[y]))
	var out := []
	for k in keys:
		out.append("%s %d" % [k, int(d[k])])
	return ", ".join(PackedStringArray(out)) if not out.is_empty() else "nothing"
