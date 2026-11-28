class_name RunSetRules
extends RefCounted
## Set mechanics for Hot Plate (`hp_`), Oven Mitts (`om_`), Potluck (`pk_`), and Walk-In Freezer (`fz_`).
## Reads active numbers from `run.lo["behaviors"]`; nothing here runs unless a matching key is present.

const PREFIXES := ["hp", "om", "pk", "fz"]
const COLD := Color("9fe8ff")

var run                               # RunController
var m := {}                           # the rules present
var any := false
var counts := {}                      # what went off this run (tests and the lab read it)
var patches: Array = []               # Hot Plate: {pos, key, until}
var negated := 0
var _cooked_next := 0.0               # the clock time Cooked may cancel a mutant again
var _boss_miss := 0.0                 # boss turns cancelled by Oven Mitts
var _pass_acc := 0.0                  # Potluck: seconds toward the next pass


func _init(r) -> void:
	run = r
	var beh: Dictionary = run.lo.get("behaviors", {})
	for k in beh:
		var ks := String(k)
		if ks.length() > 3 and ks[2] == "_" and ks.substr(0, 2) in PREFIXES:
			m[ks] = float(beh[k])
	any = not m.is_empty()


func v(key: String, d := 0.0) -> float:
	return float(m.get(key, d))


func on(key: String) -> bool:
	return float(m.get(key, 0.0)) > 0.0


func _count(id: String, n := 1) -> void:
	counts[id] = int(counts.get(id, 0)) + n


func summary() -> String:
	var out := PackedStringArray()
	for k in counts:
		out.append("%s:%d" % [k, int(counts[k])])
	return "|".join(out)


func _word(at: Vector2, text: String, color: Color, size := 20) -> void:
	if not run.sim:
		run._num(at, text, color, size, 0.9, 30.0)


# ----------------------------------------------------------------------- per volley
## Hot Plate: every volley feeds the patch at the far end of the flame.
func after_volley(tank: int, origin: Vector2, aim: float, reach: float) -> void:
	if on("hp_patch"):
		_feed_patch(origin + Vector2.from_angle(aim) * reach * 0.85, tank)


func _feed_patch(pos: Vector2, key: int) -> void:
	var life := v("hp_seconds", 4.0)
	var r := v("hp_radius", 80.0)
	var best := -1
	var bd := r * 0.7
	for i in patches.size():
		var d: float = (patches[i]["pos"] as Vector2).distance_to(pos)
		if int(patches[i]["key"]) == key and d < bd:
			bd = d
			best = i
	if best >= 0:
		patches[best]["until"] = run.clock + life
	else:
		patches.append({"pos": pos, "key": key, "until": run.clock + life})
		best = patches.size() - 1
		_count("patch")
		if patches.size() > 24:
			patches.pop_front()
			best -= 1
	if on("hp_join"):                    # Firebreak: fed anywhere, every patch touching it (and theirs) lasts as long
		var live := {best: true}
		var grew := true
		while grew:
			grew = false
			for i in patches.size():
				if live.has(i):
					continue
				for j in live.keys():
					if (patches[i]["pos"] as Vector2).distance_to(patches[j]["pos"]) <= r * 2.0:
						live[i] = true
						grew = true
						break
		for i in live:
			patches[i]["until"] = run.clock + life


# ----------------------------------------------------------------------- per burn tick
## Slow on one mutant this tick: a Hot Plate patch underfoot, the Freezer's chill (and its freeze).
func slow_of(e, t: float) -> float:
	var s := 0.0
	if on("hp_slow"):
		for p in patches:
			if t <= float(p["until"]) and e.position.distance_to(p["pos"]) <= v("hp_radius", 80.0) + e.radius * 0.5:
				s = v("hp_slow")
				break
	if on("fz_chill"):
		var burning: bool = e.stack_count() > 0 or t - e.last_damage < 0.5
		var cap := v("fz_cap", 0.4)
		var c := float(e.get_meta("fz", 0.0))
		c = minf(cap, c + v("fz_chill") * 0.25) if burning else maxf(0.0, c - 0.05)
		e.set_meta("fz", c)
		s = maxf(s, c)
		if on("fz_freeze") and c >= cap - 0.001 and t - float(e.get_meta("fz_t", -99.0)) >= v("fz_freeze_cd", 6.0):
			e.set_meta("fz_t", t)
			e.stun = maxf(e.stun, v("fz_freeze") * (0.5 if e.boss else 1.0))
			_count("freeze")
			_word(e.position + e.hit_offset + Vector2(0, -e.height * 0.4), "FROZEN", COLD)
	return s


func _frozen(e) -> bool:
	return e.stun > 0.0 and float(e.get_meta("fz", 0.0)) >= v("fz_cap", 0.4) - 0.001


## Walk-In Freezer: a frozen mutant low on health breaks (never a boss). Called before the tick collects the dying.
func execute(e, _t: float) -> void:
	if not on("fz_kill") or e.boss or e.pools["health"] <= 0.0 or e.pools["shield"] > 0.0 or e.pools["armor"] > 0.0:
		return
	if _frozen(e) and e.health_frac() < v("fz_kill"):
		e.lab_cut("health", 0.0, "set")
		_count("fz_kill")


## Once a burn tick, after the mutants: patches burn, Potluck shares.
func tick(t: float) -> void:
	if not any:
		return
	var tanks: Array = run.lo["tanks"]
	if not patches.is_empty():
		var keep := []
		var r := v("hp_radius", 80.0)
		var n := int(v("hp_patch", 1.0))
		for p in patches:
			if t > float(p["until"]):
				continue
			keep.append(p)
			if int(p["key"]) >= tanks.size():
				continue
			var prof: Dictionary = tanks[int(p["key"])]
			for e in run.enemies:
				if e.dead or e.position.distance_to(p["pos"]) > r + e.radius * 0.5:
					continue
				var lc: float = e.local_clock(run.clock)
				BurnStacks.src = BurnStacks.SRC_SET
				e.add_stacks(int(p["key"]), float(prof["dmg"]), n, lc + float(prof["burn"]), lc)
				run.reactions.landed(e, int(p["key"]))
				_count("patch_stacks", n)
		patches = keep
	if on("pk_share"):
		_pass_acc += 0.25
		if _pass_acc >= 1.0:
			_pass_acc -= 1.0
			_potluck()


## Potluck, once a second: every burning mutant shares a slice of its unshared stacks with the pk_share_n
## nearest mutants within pk_share_r px; shared stacks are marked FLAG_PASSED so they don't copy again.
func _potluck() -> void:
	var live := []
	for e in run.enemies:
		if not e.dead:
			live.append(e)
	if live.size() < 2:
		return
	var moved := 0
	var hot_mult := 1.0 + maxf(v("pk_hot"), Balance.HOTPASS_MULT * minf(1.0, float(run.lo.get("t5fx", {}).get("hotpass", 0.0))))
	for e in live:
		if e.stack_count() < 4:
			continue
		var e_now: float = e.local_clock(run.clock)
		for k in e.burns:
			var lots2: Array = e.burns[k].sample(minf(1.0, v("pk_share")), e_now, BurnStacks.FLAG_PASSED)
			if lots2.is_empty():
				continue
			for o in run.effects._nearest(e.position, int(v("pk_share_n", 4.0)), v("pk_share_r", 100.0), {e: true}):
				var o_now: float = o.local_clock(run.clock)
				for lot in lots2:
					BurnStacks.src = BurnStacks.SRC_SET
					o.add_stacks(int(k), float(lot[1]) * hot_mult, int(lot[2]), o_now + float(lot[0]), -1.0, int(lot[3]) | BurnStacks.FLAG_PASSED)
					moved += int(lot[2])
	_count("share", moved)
	if moved > 0 and v("pk_fuel") > 0.0 and run.player != null:
		run.player.thrower.refill(run.player.thrower.active, moved * v("pk_fuel"))


# ----------------------------------------------------------------------- events
## A mutant died: Walk-In Freezer shatters a frozen one onto its neighbours.
func on_kill(e, center: Vector2) -> void:
	if on("fz_shatter") and _frozen(e) and not e.burns.is_empty():
		var k0: int = e.burns.keys()[0]
		run.effects.blast(center, v("fz_radius", 100.0), k0, float(e.max_pools["health"]) * v("fz_shatter"), COLD)
		_count("shatter")
		_word(center + Vector2(0, -e.height * 0.3), "SHATTER", COLD, 22)


## A mutant reached the pig. True: it arrived cooked, and the hit does nothing (Oven Mitts).
func contact(e) -> bool:
	if on("om_cooked") and e.stack_count() >= int(v("om_cooked")) and run.clock >= _cooked_next:
		_cooked_next = run.clock + v("om_cooked_cd")
		negated += 1
		_count("cooked")
		_word(run.player.position + Vector2(40, -150), "COOKED", Color("ffb347"), 18)
		return true
	return false


## Oven Mitts: a boss carrying the Cooked stacks misses a share of its turns to bite.
func boss_misses(e) -> bool:
	if not on("om_boss") or not on("om_cooked") or e.stack_count() < int(v("om_cooked")):
		return false
	_boss_miss += v("om_boss")
	if _boss_miss < 0.999:
		return false
	_boss_miss -= 1.0
	negated += 1
	_count("cooked_boss")
	_word(run.player.position + Vector2(40, -150), "COOKED", Color("ffb347"), 18)
	return true
