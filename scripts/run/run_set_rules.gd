class_name RunSetRules
extends RefCounted
## v0.9.39: the rules of the eight sets that sit outside the five styles. Each reads its numbers from the
## loadout's all-fuel mechanics (`run.lo["behaviors"]`, where a set's bonuses land) under a two-letter prefix:
##
##   tk_ Test Kitchen     a fuel reaction pays out; from 3 pieces its waits are per fuel pair; at 4 it chains
##   hp_ Hot Plate        the far end of the flame leaves a burning patch
##   om_ Oven Mitts       a heal each threat level; cooked mutants do no damage; Second Wind
##   wh_ Whole Hog        every kill's materials; a second hoard; a crate for every boss
##   lc_ Last Call        a longer, richer horn window; no heat while the engine catches; Encore
##   pk_ Potluck          burning mutants pass stacks to those they touch; Patient Zero
##   nc_ Nutcracker       a broken shell drops its material and bursts onto the same shell nearby
##   fz_ Walk-In Freezer  burning mutants slow, freeze and shatter
##
## Nothing here runs unless a key is present, so a kit without these sets plays exactly as before.
## The numbers were set in the lab (SETS_LAB.md).

const PREFIXES := ["tk", "hp", "om", "wh", "lc", "pk", "nc", "fz"]
const COLD := Color("9fe8ff")
const SHELL := Color("ffd27a")

var run                               # RunController
var m := {}                           # the rules present
var any := false
var counts := {}                      # what went off this run (tests and the lab read it)
var patches: Array = []               # Hot Plate: {pos, key, until}
var encored := false                  # Last Call: the second horn has sounded
var negated := 0
var _cooked_next := 0.0             # v0.9.67: the clock time Cooked may cancel a mutant again
var _boss_miss := 0.0                      # hits on the pig that did nothing (Oven Mitts)
var _pass_acc := 0.0                  # Potluck: seconds toward the next pass
var _wind_used := false               # Oven Mitts: Second Wind is once a run
var _zero_word_t := -99.0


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


# ----------------------------------------------------------------------- per frame
func frame(_delta: float) -> void:
	if any and run.player != null:
		run.player.thrower.no_heat = on("lc_noheat") and run.state == run.State.EXTRACTING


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


## The Freezer: a frozen mutant low on health breaks (never a boss). Called before the tick collects the dying.
func execute(e, _t: float) -> void:
	if not on("fz_kill") or e.boss or e.pools["health"] <= 0.0 or e.pools["shield"] > 0.0 or e.pools["armor"] > 0.0:
		return
	if _frozen(e) and e.health_frac() < v("fz_kill"):
		e.lab_cut("health", 0.0, "set")
		_count("fz_kill")


## Once a burn tick, after the mutants: patches burn, Potluck passes.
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
	if on("pk_pass") or on("pk_zero") or on("pk_share"):
		_pass_acc += 0.25
		if _pass_acc >= 1.0:
			_pass_acc -= 1.0
			_potluck()


## Potluck, once a second: every burning mutant passes stacks of the fuel it carries most to each mutant
## touching it; with Patient Zero the mutant carrying the most stacks shares a part of them with everything
## near it. A shared stack is marked and never shared again (unmarked, a pack's stacks grew without end).
func _potluck() -> void:
	var tanks: Array = run.lo["tanks"]
	var live := []
	for e in run.enemies:
		if not e.dead:
			live.append(e)
	if live.size() < 2:
		return
	var grid: Dictionary = run.effects.chain_grid({})
	var gifts := []                       # [to, key]: collected first, so a pass isn't passed on the same second
	var top = null
	var top_n := 0
	for e in live:
		var n: int = e.stack_count()
		if n <= 0:
			continue
		if n > top_n:
			top_n = n
			top = e
		if not on("pk_pass"):
			continue
		var key := -1
		var most := 0
		for k in e.burns:
			if e.burns[k].stack_count > most:
				most = e.burns[k].stack_count
				key = int(k)
		if key < 0 or key >= tanks.size():
			continue
		for o in run.effects.chain_pool(grid, e.position):
			if o == e or o.dead:
				continue
			if e.position.distance_to(o.position) <= e.radius + o.radius + v("pk_touch", 10.0):
				gifts.append([o, key])
	var per := int(maxf(1.0, v("pk_pass", 1.0)))
	for g in gifts:
		var o = g[0]
		var k: int = g[1]
		var lc: float = o.local_clock(run.clock)
		BurnStacks.src = BurnStacks.SRC_SET
		o.add_stacks(k, float(tanks[k]["dmg"]), per, lc + float(tanks[k]["burn"]), lc)
		_count("pass", per)
	# LAB (archetypes, the Spreader): "pk_share": every burning mutant shares that part of its unshared stacks a second with the pk_share_n
	# nearest within pk_share_r px. "pk_fuel": fuel back for every stack that moves.
	if on("pk_share"):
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
	if on("pk_zero") and top != null and top_n >= 8:
		var from_now: float = top.local_clock(run.clock)
		var shared := false
		for k in top.burns:
			var lots: Array = top.burns[k].sample(minf(1.0, v("pk_zero")), from_now, BurnStacks.FLAG_PASSED)
			if lots.is_empty():
				continue
			for o in run.effects._nearest(top.position, 12, v("pk_zero_reach", 150.0), {top: true}):
				var now: float = o.local_clock(run.clock)
				for lot in lots:
					BurnStacks.src = BurnStacks.SRC_SET
					o.add_stacks(int(k), float(lot[1]), int(lot[2]), now + float(lot[0]), -1.0, int(lot[3]) | BurnStacks.FLAG_PASSED)
					_count("zero", int(lot[2]))
					shared = true
		if shared and run.clock - _zero_word_t >= 2.0:
			_zero_word_t = run.clock
			_word(top.position + top.hit_offset + Vector2(0, -top.height * 0.45), "PATIENT ZERO", Color("b8f060"))


# ----------------------------------------------------------------------- events
## A mutant died: the Freezer shatters a frozen one onto its neighbours.
func on_kill(e, center: Vector2) -> void:
	if on("fz_shatter") and _frozen(e) and not e.burns.is_empty():
		var k0: int = e.burns.keys()[0]
		run.effects.blast(center, v("fz_radius", 100.0), k0, float(e.max_pools["health"]) * v("fz_shatter"), COLD)
		_count("shatter")
		_word(center + Vector2(0, -e.height * 0.3), "SHATTER", COLD, 22)


## Oven Mitts: the pig heals as the threat rises.
func level_up() -> void:
	if on("om_heal") and run.player != null and run.player.alive:
		var cap: int = Balance.PLAYER_MAX_HP + int(run.lo.get("bonus_hp", 0))
		if run.player.hp < cap:
			run.player.hp = mini(cap, run.player.hp + int(v("om_heal")))
			_count("heal")
			_word(run.player.position + Vector2(0, -150), "+%d HP" % int(v("om_heal")), Color("7dff9a"))


## Oven Mitts: SECOND WIND: the first time the pig would die in a run it doesn't.
func death_save() -> bool:
	if not on("om_wind") or _wind_used:
		return false
	_wind_used = true
	run.player.hp = int(v("om_wind"))
	run.player.temp_hp = run.player.temp_max
	run._on_burst(int(v("om_wind_stacks", 12.0)), 190.0)
	_count("wind")
	run._banner("SECOND WIND", Color("ffd27a"), 2.0)
	return true


## A mutant reached the pig. True: it arrived cooked, and the hit does nothing (Oven Mitts).
func contact(e) -> bool:
	# v0.9.67: at most one every om_cooked_cd seconds (with waves of four nearly every mutant arrives cooked)
	if on("om_cooked") and e.stack_count() >= int(v("om_cooked")) and run.clock >= _cooked_next:
		_cooked_next = run.clock + v("om_cooked_cd")
		negated += 1
		_count("cooked")
		_word(run.player.position + Vector2(40, -150), "COOKED", Color("ffb347"), 18)
		return true
	return false


## v0.9.67 (Oven Mitts): a boss carrying the Cooked stacks misses a share of its turns to bite (om_boss: 0.5 is
## every other one). True when this turn is a miss.
func boss_misses(e) -> bool:
	if not on("om_boss") or not on("om_cooked") or e.stack_count() < int(v("om_cooked")):
		return false
	_boss_miss += v("om_boss")
	if _boss_miss < 0.999:               # (0.6 five times is a hair under 3)
		return false
	_boss_miss -= 1.0
	negated += 1
	_count("cooked_boss")
	_word(run.player.position + Vector2(40, -150), "COOKED", Color("ffb347"), 18)
	return true


## A shell broke on a mutant (pool: "shield" or "armor"). Nutcracker: it drops its material, and bursts onto
## the same shell of mutants nearby; with the 4-piece a shell a burst breaks bursts too.
func shell_broke(e, pool: String, depth := 0) -> void:
	if on("nc_drop"):
		_shell_drop(e, pool)
	if not on("nc_burst"):
		return
	var cut := float(e.max_pools[pool]) * v("nc_burst")
	var c: Vector2 = e.position + e.hit_offset
	var reach := v("nc_radius", 120.0)
	var broke := []
	for o in run.enemies:
		if o.dead or o == e or float(o.pools[pool]) <= 0.0:
			continue
		if c.distance_to(o.position + o.hit_offset) > reach + o.radius:
			continue
		o.lab_cut(pool, maxf(0.0, float(o.pools[pool]) - cut), "set")
		o.last_damage = run.clock
		if float(o.pools[pool]) <= 0.0:
			broke.append(o)
	_count("nc_burst")
	if not run.sim:
		run.effects.bursts.append({"pos": c, "radius": reach, "t": 0.0, "color": SHELL})
		if depth == 0:
			_word(c + Vector2(0, -e.height * 0.4), "CRACK", SHELL)
	for o in broke:
		if on("nc_chain") and depth < 6:
			shell_broke(o, pool, depth + 1)
		elif on("nc_drop"):
			_shell_drop(o, pool)


func _shell_drop(e, pool: String) -> void:
	run.mats["chem" if pool == "shield" else "scrap"] += (1.0 + floorf(run.threat_level / 6.0)) * (3.0 if e.elite else 1.0) * e.loot_mult
	_count("nc_drop")


## Last Call: what a kill in the horn's window pays, and how long before the truck the horn sounds.
func hot_meat(base: float) -> float:
	return v("lc_meat") if on("lc_meat") else base


func hot_window(base: float) -> float:
	return v("lc_window") if on("lc_window") else base


## Last Call: the truck is here. True: the horn sounds again instead (once a run).
func encore() -> bool:
	if on("lc_encore") and not encored and run.horned:
		encored = true
		_count("encore")
		run._banner("ENCORE", Color("ff7a3d"), 2.0)
		return true
	return false
