class_name RunNewSets
extends RefCounted
## LAB PROTOTYPE (sets0938): the twelve candidate sets' mechanics, read from the loadout's all-fuel
## mechanics (`run.lo["behaviors"]`) under two-letter prefixes. No content files, no visuals: a lab job
## puts these keys on a carrier set's bonuses ("overrides": {"sets": ...}). Nothing here runs unless a
## key is present, so the shipped game plays exactly as before.
##
##   tk_ Test Kitchen   hp_ Hot Plate     om_ Oven Mitts   cv_ Carving Station
##   wh_ Whole Hog      lc_ Last Call     tw_ Trophy Wall  pl_ Pilot Light
##   pk_ Potluck        nc_ Nutcracker    op_ One Pot      fz_ Walk-In Freezer

var run                               # RunController
var m := {}                           # the mechanics present
var any := false
var counts := {}                      # what went off (the lab reads it)
var patches: Array = []               # Hot Plate: {pos, key, until, fed}
var braziers: Array = []              # Pilot Light: {pos, until, acc}
var trophy := 0.0                     # Trophy Wall: the run's earned bonus
var _fb_t := -99.0                    # Oven Mitts: the last flare-back
var _pass_acc := 0.0                  # Potluck: seconds toward the next pass
var _was_firing := false              # Pilot Light
var _linger := 0.0
var _linger_acc := 0.0
var _brazier_t := 0.0
var encored := false                  # Last Call
var negated := 0                      # hits on the pig that did nothing
var in_linger := false


func _init(r) -> void:
	run = r
	var beh: Dictionary = run.lo.get("behaviors", {})
	for k in beh:
		var ks := String(k)
		if ks.length() > 3 and ks[2] == "_" and ks.substr(0, 2) in ["tk", "hp", "om", "cv", "wh", "lc", "tw", "pl", "pk", "nc", "op", "fz"]:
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


# ----------------------------------------------------------------------- per volley
## A plain multiplier on every unit: Trophy Wall's earned bonus.
func unit_mult() -> float:
	return 1.0 + trophy


## After a volley landed (or didn't): Hot Plate's patches from missed fuel, Pilot Light's braziers firing.
func after_volley(units: int, tank: int, hits: Array, base: float, origin: Vector2, aim: float, reach: float) -> void:
	if not any:
		return
	if on("hp_patch") and (hits.is_empty() or on("hp_always")) and not in_linger:      # (hp_always: the far end of the cone burns whatever the volley hit)
		_feed_patch(origin + Vector2.from_angle(aim) * reach * 0.85, tank, units)
	if on("pl_order") and not braziers.is_empty() and not in_linger:
		var prof: Dictionary = run.lo["tanks"][tank]
		for b in braziers:
			b["acc"] = float(b["acc"]) + units * v("pl_order")
			var n := int(floor(float(b["acc"])))
			if n <= 0:
				continue
			b["acc"] = float(b["acc"]) - n
			for e in run.enemies:
				if e.dead or e.position.distance_to(b["pos"]) > v("pl_radius", 90.0) + e.radius:
					continue
				var lc: float = e.local_clock(run.clock)
				e.add_stacks(tank, float(prof["dmg"]), n, lc + float(prof["burn"]), lc)
				run.reactions.landed(e, tank)
				_count("order", n)


func _feed_patch(pos: Vector2, key: int, units: int) -> void:
	var life := v("hp_seconds", 3.0)
	var r := v("hp_radius", 60.0)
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
		_count("patch")
		if patches.size() > 24:
			patches.pop_front()
	if on("hp_join"):                    # Firebreak: fed anywhere, every patch touching it (and theirs) lasts as long
		var live := {best if best >= 0 else patches.size() - 1: true}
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
func frame(delta: float) -> void:
	if not any or run.player == null:
		return
	var th = run.player.thrower
	th.no_heat = on("lc_noheat") and run.state == run.State.EXTRACTING
	if on("pl_linger"):
		if _was_firing and not th.firing:
			_linger = v("pl_linger")
		_was_firing = th.firing
		if th.firing:
			_linger = 0.0
		elif _linger > 0.0 and not run.enemies.is_empty():
			_linger -= delta
			_linger_acc += float(run.lo["flow"]) * v("pl_linger_flow", 0.2) * delta
			var n := int(floor(_linger_acc))
			if n > 0:
				_linger_acc -= n
				in_linger = true
				run._on_units_fired(n, th.active)       # a free volley down the same cone
				in_linger = false
				_count("linger", n)
	if on("pl_brazier"):
		_brazier_t -= delta
		var keep := []
		for b in braziers:
			if run.clock <= float(b["until"]):
				keep.append(b)
		braziers = keep
		if _brazier_t <= 0.0 and not run.enemies.is_empty():
			_brazier_t = v("pl_brazier")
			var at: Vector2 = run.player.muzzle_position() + Vector2.from_angle(run.player.aim_radians()) * float(run.lo["range"]) * 0.6
			braziers.append({"pos": at, "until": run.clock + v("pl_brazier_life", 8.0), "acc": 0.0})
			_count("brazier")


# ----------------------------------------------------------------------- per burn tick
## Extra damage multiplier on one mutant this tick: Carving Station's wounded line.
func tick_mult(e, _t: float) -> float:
	if on("cv_low") and e.pools["shield"] <= 0.0 and e.pools["armor"] <= 0.0 and e.health_frac() < v("cv_low"):
		return v("cv_low_bonus", 1.0)
	return 0.0


## Slow on one mutant this tick: Hot Plate's patches, the Freezer's chill.
func slow_of(e, t: float) -> float:
	var s := 0.0
	if on("hp_slow"):
		for p in patches:
			if t <= float(p["until"]) and e.position.distance_to(p["pos"]) <= v("hp_radius", 60.0) + e.radius * 0.5:
				s = v("hp_slow")
				break
	if on("fz_chill"):
		var burning: bool = e.stack_count() > 0 or t - e.last_damage < 0.5
		var c := float(e.get_meta("fz", 0.0))
		c = minf(v("fz_cap", 0.6), c + v("fz_chill") * 0.25) if burning else maxf(0.0, c - 0.05)
		e.set_meta("fz", c)
		s = maxf(s, c)
		if on("fz_freeze") and c >= v("fz_cap", 0.6) - 0.001 and t - float(e.get_meta("fz_t", -99.0)) >= v("fz_freeze_cd", 6.0):
			e.set_meta("fz_t", t)
			e.stun = maxf(e.stun, v("fz_freeze") * (0.5 if e.boss else 1.0))
			_count("freeze")
	return s


## Kills by rule, before the tick collects the dying: Carve, and the Freezer's shatter.
func execute(e, t: float) -> void:
	if e.pools["health"] <= 0.0 or e.pools["shield"] > 0.0 or e.pools["armor"] > 0.0:
		return
	var burning: bool = e.stack_count() > 0 or t - e.last_damage < 0.5
	if on("cv_carve") and burning and e.health_frac() < (v("cv_carve_boss", 0.04) if e.boss else v("cv_carve")):
		e.pools["health"] = 0.0
		e.set_meta("carved", true)
		_count("carve")
	elif on("fz_shatter") and e.stun > 0.0 and float(e.get_meta("fz", 0.0)) >= v("fz_cap", 0.6) - 0.001 and e.health_frac() < v("fz_kill", 0.15) and not e.boss:
		e.pools["health"] = 0.0
		_count("fz_kill")


## Once a burn tick, after the mutants: patches and braziers burn, Potluck passes.
func tick(t: float) -> void:
	if not any:
		return
	var tanks: Array = run.lo["tanks"]
	if not patches.is_empty():
		var keep := []
		var r := v("hp_radius", 60.0)
		var n := int(v("hp_patch", 1.0))
		for p in patches:
			if t > float(p["until"]):
				continue
			keep.append(p)
			var prof: Dictionary = tanks[int(p["key"])]
			for e in run.enemies:
				if e.dead or e.position.distance_to(p["pos"]) > r + e.radius * 0.5:
					continue
				var lc: float = e.local_clock(run.clock)
				e.add_stacks(int(p["key"]), float(prof["dmg"]), n, lc + float(prof["burn"]), lc)
				run.reactions.landed(e, int(p["key"]))
				_count("patch_stacks", n)
		patches = keep
	if on("pl_brazier") and not braziers.is_empty():
		var key: int = run.player.thrower.active
		var prof2: Dictionary = tanks[key]
		for b in braziers:
			for e in run.enemies:
				if e.dead or e.position.distance_to(b["pos"]) > v("pl_radius", 90.0) + e.radius * 0.5:
					continue
				var lc2: float = e.local_clock(run.clock)
				e.add_stacks(key, float(prof2["dmg"]), 1, lc2 + float(prof2["burn"]), lc2)
				run.reactions.landed(e, key)
				_count("brazier_stacks")
	if on("pk_pass") or on("pk_zero"):
		_pass_acc += 0.25
		if _pass_acc >= 1.0:
			_pass_acc -= 1.0
			_potluck()


func _potluck() -> void:
	var tanks: Array = run.lo["tanks"]
	var live := []
	for e in run.enemies:
		if not e.dead:
			live.append(e)
	if live.size() < 2:
		return
	var grid: Dictionary = run.effects.chain_grid({})
	var gifts := []                       # [to, key, dmg]: collected first, so a pass isn't passed on the same second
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
		if key < 0:
			continue
		for o in run.effects.chain_pool(grid, e.position):
			if o == e or o.dead:
				continue
			if e.position.distance_to(o.position) <= e.radius + o.radius + v("pk_touch", 10.0):
				gifts.append([o, key, float(tanks[key]["dmg"])])
	var per := int(maxf(1.0, v("pk_pass", 1.0)))
	for g in gifts:
		var o = g[0]
		var lc: float = o.local_clock(run.clock)
		o.add_stacks(int(g[1]), float(g[2]), per, lc + float(tanks[int(g[1])]["burn"]), lc)
		if on("pk_react"):
			run.reactions.landed(o, int(g[1]))
		_count("pass", per)
	if on("pk_zero") and top != null and top_n >= 8:
		var from_now: float = top.local_clock(run.clock)
		for k in top.burns:
			var lots: Array = top.burns[k].sample(minf(1.0, v("pk_zero")), from_now, BurnStacks.FLAG_PASSED)      # (a shared stack isn't shared again: it ran away)
			if lots.is_empty():
				continue
			for o in run.effects._nearest(top.position, 12, v("pk_zero_reach", 120.0), {top: true}):
				var now: float = o.local_clock(run.clock)
				for lot in lots:
					o.add_stacks(int(k), float(lot[1]), int(lot[2]), now + float(lot[0]), -1.0, int(lot[3]) | BurnStacks.FLAG_PASSED)
					_count("zero", int(lot[2]))
				if on("pk_react"):
					run.reactions.landed(o, int(k))


# ----------------------------------------------------------------------- events
## A mutant died. Carving Station passes its unspent burn on, Trophy Wall counts it, the Freezer shatters it.
func on_kill(e, center: Vector2) -> void:
	if not any:
		return
	if on("tw_elite") and e.elite and not e.boss:
		trophy = minf(v("tw_cap", 1.0), trophy + v("tw_elite"))
		_count("trophy_elite")
	if on("tw_boss") and e.boss:
		trophy = minf(v("tw_cap", 1.0), trophy + v("tw_boss"))
		_count("trophy_boss")
	if on("tw_feast") and e.boss:               # a boss down: every tank and the armor refilled, some health back
		var th = run.player.thrower
		for i in th.tanks.size():
			th.refill(i, 99999.0)
		run.player.temp_hp = run.player.temp_max
		run.player.hp = mini(Balance.PLAYER_MAX_HP + int(run.lo.get("bonus_hp", 0)), run.player.hp + int(v("tw_feast")))
		_count("feast")
	if on("cv_pass"):
		var lc: float = e.local_clock(run.clock)
		var best = null
		var bd := v("cv_pass_reach", 220.0)
		for o in run.enemies:
			if o.dead or o == e:
				continue
			var hurt: bool = o.pools["health"] < o.max_pools["health"] or o.pools["shield"] < o.max_pools["shield"] or o.pools["armor"] < o.max_pools["armor"]
			if not hurt:
				continue
			var d: float = center.distance_to(o.position + o.hit_offset)
			if d < bd:
				bd = d
				best = o
		if best != null:
			for k in e.burns:
				var left: float = e.burns[k].remaining_damage(lc) * v("cv_pass")
				if left <= 0.0:
					continue
				var prof: Dictionary = run.lo["tanks"][k]
				best.apply_burn(left, {"health": prof["mult_health"], "shield": prof["mult_shield"], "armor": prof["mult_armor"]})
				best.last_damage = run.clock
			_count("pass_burn")
	if on("fz_shatter") and e.stun > 0.0 and float(e.get_meta("fz", 0.0)) >= v("fz_cap", 0.6) - 0.001 and not e.burns.is_empty():
		var k0: int = e.burns.keys()[0]
		run.effects.blast(center, v("fz_radius", 100.0), k0, float(e.max_pools["health"]) * v("fz_shatter"), Color("9fe8ff"))
		_count("shatter")


## Oven Mitts: the pig heals as the threat rises.
func level_up() -> void:
	if on("om_heal") and run.player != null and run.player.alive:
		var cap: int = Balance.PLAYER_MAX_HP + int(run.lo.get("bonus_hp", 0))
		if run.player.hp < cap:
			run.player.hp = mini(cap, run.player.hp + int(v("om_heal")))
			_count("heal")


var _wind_used := false


## Oven Mitts: SECOND WIND: the first time the pig would die in a run it doesn't.
func death_save() -> bool:
	if not on("om_wind") or _wind_used:
		return false
	_wind_used = true
	run.player.hp = int(v("om_wind"))
	run.player.temp_hp = run.player.temp_max
	run._on_burst(int(v("om_wind_stacks", 12.0)), 190.0)
	_count("wind")
	return true


## A mutant reached the pig. True: the hit does nothing (Oven Mitts).
func contact(e) -> bool:
	if not any:
		return false
	if on("om_cooked") and e.stack_count() >= int(v("om_cooked")):
		negated += 1
		_count("cooked")
		return true
	if on("om_flareback") and run.clock - _fb_t >= v("om_fb_cd", 8.0):
		_fb_t = run.clock
		negated += 1
		_count("flareback")
		run._on_burst(int(v("om_flareback")), v("om_fb_radius", 180.0))
		return true
	return false


## A shell broke on a mutant (pool: "shield" or "armor"). Nutcracker.
func shell_broke(e, pool: String, depth := 0) -> void:
	if not any:
		return
	if on("nc_drop"):
		var mat := "chem" if pool == "shield" else "scrap"
		run.mats[mat] += (1.0 + floorf(run.threat_level / 6.0)) * (3.0 if e.elite else 1.0) * e.loot_mult
		_count("nc_drop")
	if on("nc_burst"):
		var cut := float(e.max_pools[pool]) * v("nc_burst")
		var c: Vector2 = e.position + e.hit_offset
		var broke := []
		for o in run.enemies:
			if o.dead or o == e or float(o.pools[pool]) <= 0.0:
				continue
			if c.distance_to(o.position + o.hit_offset) > v("nc_radius", 120.0) + o.radius:
				continue
			o.pools[pool] = maxf(0.0, float(o.pools[pool]) - cut)
			o.last_damage = run.clock
			if float(o.pools[pool]) <= 0.0:
				broke.append(o)
		_count("nc_burst")
		for o in broke:                    # a shell a burst breaks drops its material; with the 4-piece it bursts too
			if on("nc_chain") and depth < 6:
				shell_broke(o, pool, depth + 1)
			elif on("nc_drop"):
				run.mats["chem" if pool == "shield" else "scrap"] += (1.0 + floorf(run.threat_level / 6.0)) * o.loot_mult


## Last Call: the horn window's meat.
func hot_meat(base: float) -> float:
	return v("lc_meat", base) if on("lc_meat") else base


## Last Call: the truck is here. True: the horn sounds again instead (once).
func encore() -> bool:
	if on("lc_encore") and not encored and run.horned:
		encored = true
		_count("encore")
		return true
	return false
