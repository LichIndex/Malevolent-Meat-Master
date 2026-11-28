class_name RunArchRules
extends RefCounted
## LAB (archetypes): rules for the Breaker (`br_*`), Reactor (`rx_*`), and Combo (`cb_*`) families.
## Kept out of `run.gd` and completely inert (`any == false`) unless lab overrides place one of these
## keys on the loadout's behaviors, tank behaviors, or five-piece table.

const PREFIXES := ["br_", "rx_", "cb_"]
const SHELL_COL := Color("ffd27a")

var run                               # RunController
var any := false
var m := {}                           # global / merged mechanic -> float
var keys := {}                        # mechanic -> [tank indexes carrying it]
var exposed_str := 0.0                # 0..1 strength of the "cracked" five-piece payoff
var temper_str := 0.0                 # 0..1 strength of the "temper" (White-Hot) five-piece payoff
var temper := 0.0                     # decaying shell-break temper points
var temper_t := 0.0
var forge_until := -99.0              # Nutcracker 2 (Slag Feed): cheaper fire window after breaking a shell
var exo_temper_until := -99.0         # Tempered exotic (seconds of boosted fire after breaking a shell)
var counts := {}                      # lab / test telemetry
var _base_cone := 0.0


func _init(r) -> void:
	run = r
	_base_cone = float(run.lo.get("cone", 24.0))
	refresh()


func refresh() -> void:
	m.clear()
	keys.clear()
	var beh: Dictionary = run.lo.get("behaviors", {})
	for k in beh:
		var ks := String(k)
		if _matches(ks) and float(beh[k]) != 0.0:
			m[ks] = float(beh[k])
	var tanks: Array = run.lo.get("tanks", [])
	for i in tanks.size():
		var tb: Dictionary = tanks[i].get("behaviors", {})
		for k in tb:
			var ks := String(k)
			if _matches(ks) and float(tb[k]) != 0.0:
				m[ks] = maxf(float(m.get(ks, 0.0)), float(tb[k]))
				if not keys.has(ks):
					keys[ks] = []
				keys[ks].append(i)
	var t5: Dictionary = run.lo.get("t5fx", {})
	exposed_str = minf(1.0, float(t5.get("cracked", 0.0)))
	temper_str = minf(1.0, float(t5.get("temper", 0.0)))
	any = (not m.is_empty()) or exposed_str > 0.0 or temper_str > 0.0
	if not any:
		return
	# br_can (Can Opener for Breaker): each tank with br_can bites both shells at its best shell bite x br_can; health stays untouched.
	for i in keys.get("br_can", []):
		var p: Dictionary = tanks[i]
		var best_shell := maxf(float(p["mult_shield"]), float(p["mult_armor"])) * tv(i, "br_can", 1.0)
		p["mult_shield"] = maxf(float(p["mult_shield"]), best_shell)
		p["mult_armor"] = maxf(float(p["mult_armor"]), best_shell)
	if on("br_torch_narrow"):
		run.lo["cone"] = maxf(4.0, _base_cone * (1.0 - clampf(v("br_torch_narrow"), 0.0, 0.85)))


func _matches(ks: String) -> bool:
	for p in PREFIXES:
		if ks.begins_with(p):
			return true
	return false


func v(key: String, d := 0.0) -> float:
	return float(m.get(key, d))


func on(key: String) -> bool:
	return float(m.get(key, 0.0)) > 0.0


func has_tank(tank: int, key: String) -> bool:
	return keys.has(key) and tank in keys[key]


func tv(tank: int, key: String, d := 0.0) -> float:
	var tanks: Array = run.lo["tanks"]
	if tank < 0 or tank >= tanks.size():
		return d
	return float(tanks[tank]["behaviors"].get(key, d))


func _count(id: String, n := 1) -> void:
	counts[id] = int(counts.get(id, 0)) + n


func _shelled(e: Enemy) -> bool:
	return float(e.pools["shield"]) > 0.0 or float(e.pools["armor"]) > 0.0


func _had_any_shell(e: Enemy) -> bool:
	return float(e.max_pools["shield"]) > 0.0 or float(e.max_pools["armor"]) > 0.0


func temper_now() -> float:
	var dt := maxf(0.0, run.clock - temper_t)
	temper_t = run.clock
	if dt > 0.0 and temper > 0.0 and Balance.TEMPER_LEAK > 0.0:
		temper *= exp(-Balance.TEMPER_LEAK * dt)
		if temper < 0.001:
			temper = 0.0
	return temper


func add_temper(pts: float) -> void:
	temper = temper_now() + pts


func _temper_mult() -> float:
	if temper_str <= 0.0:
		return 1.0
	var cur := temper_now()
	if cur <= 0.0:
		return 1.0
	return 1.0 + minf(Balance.TEMPER_CAP, Balance.TEMPER_PER * cur) * temper_str


func _is_exposed(e: Enemy) -> bool:
	if e.has_meta("br_cracked"):
		return true
	for p in ["shield", "armor"]:
		var mp := float(e.max_pools[p])
		if mp > 0.0:
			if float(e.pools[p]) <= 0.0:
				return true
			if e.boss and float(e.pools[p]) <= mp * 0.5:
				return true
	return false


func _mark_eats(e: Enemy, tank: int) -> void:
	if has_tank(tank, "br_eats_soft") and _had_any_shell(e):
		e.set_meta("br_eaten_soft", maxf(float(e.get_meta("br_eaten_soft", 0.0)), tv(tank, "br_eats_soft")))
	if not has_tank(tank, "br_eats"):
		return
	var shells_too := tv(tank, "br_eats_shells") > 0.0
	if float(e.max_pools["armor"]) > 0.0 or (shells_too and float(e.max_pools["shield"]) > 0.0):
		e.set_meta("br_eaten", maxf(float(e.get_meta("br_eaten", 0.0)), tv(tank, "br_eats")))
		if shells_too:
			e.set_meta("br_eaten_shells", true)
		var ea := tv(tank, "br_eats_all")
		if ea > 0.0:
			e.set_meta("br_eaten_all", maxf(float(e.get_meta("br_eaten_all", 0.0)), ea))


func _common_mult(e: Enemy) -> float:
	var mult := _temper_mult()
	if on("br_exo_temper") and run.clock <= exo_temper_until:
		mult *= 1.0 + v("br_exo_temper")
	if float(e.get_meta("br_ovl_until", -99.0)) >= run.clock:
		mult *= 1.0 + float(e.get_meta("br_ovl_mult", 0.0))
	if on("br_sunder") and _shelled(e):
		mult *= 1.0 + v("br_sunder")
	if exposed_str > 0.0 and _is_exposed(e):
		mult *= 1.0 + Balance.EXPOSED_MULT * exposed_str
	if e.has_meta("br_wounded"):
		mult *= 1.0 + float(e.get_meta("br_wounded"))
	if e.has_meta("br_eaten_soft"):
		mult *= 1.0 + float(e.get_meta("br_eaten_soft"))
	if e.has_meta("br_eaten_all") and float(e.pools["armor"]) <= 0.0:
		mult *= 1.0 + float(e.get_meta("br_eaten_all"))
	return mult


# ======================================================================= per volley
func hit_mult(e: Enemy, tank: int) -> float:
	_mark_eats(e, tank)
	return _common_mult(e)


func after_volley(tank: int, hits: Array, units: int) -> void:
	if hits.is_empty():
		return
	var touched_shell := false
	var pry := v("br_pry")
	for e in hits:
		if e.dead:
			continue
		_mark_eats(e, tank)
		if _shelled(e) or e.shield_event or e.armor_event:
			touched_shell = true
		if pry > 0.0 and not e.boss:
			_check_pry(e, pry)
	if run.player != null:
		var refund := 0.0
		if touched_shell and on("br_shell_fuel"):
			refund = maxf(refund, v("br_shell_fuel"))
		if on("br_forge_fuel") and run.clock <= forge_until:
			refund = maxf(refund, v("br_forge_fuel"))
		refund = minf(0.8, refund)
		if refund > 0.0:
			run.player.thrower.refill(tank, units * refund)
			_count("shell_fuel")


# ======================================================================= per burn tick
func tick_enemy_mult(e: Enemy, key: int, _t: float) -> float:
	_mark_eats(e, key)
	return _common_mult(e)


func tick_mults(e: Enemy, key: int, mults: Dictionary, _t: float) -> void:
	_mark_eats(e, key)
	if e.has_meta("br_eaten"):
		var bonus := 1.0 + float(e.get_meta("br_eaten"))
		mults["armor"] = float(mults["armor"]) * bonus
		if bool(e.get_meta("br_eaten_shells", false)):
			mults["shield"] = float(mults["shield"]) * bonus


func enemy_tick(e: Enemy, _t: float) -> void:
	var pry := v("br_pry")
	if pry > 0.0 and not e.boss:
		_check_pry(e, pry)
	if e.boss:
		for p in ["shield", "armor"]:
			var mp0 := float(e.max_pools[p])
			if mp0 <= 0.0 or float(e.pools[p]) > mp0 * 0.5:
				continue
			var bmk: String = "br_boss50_" + String(p)
			if not e.has_meta(bmk):
				e.set_meta(bmk, true)
				if temper_str > 0.0:
					add_temper(3.0)
				if on("br_forge_s"):
					forge_until = minf(run.clock + v("br_forge_max", 8.0), maxf(forge_until, run.clock) + v("br_forge_s"))
				if on("br_exo_temper_s"):
					exo_temper_until = run.clock + v("br_exo_temper_s")
				if on("br_crack_jump"):
					e.cracked = maxf(e.cracked, v("br_crack_jump"))
				if on("br_overload"):
					_apply_overload(e)
				if on("br_wound_key"):
					e.set_meta("br_wounded", v("br_wound_key"))
					_count("wound_boss")
	if on("br_half") and on("br_burst"):
		for p in ["shield", "armor"]:
			var mp := float(e.max_pools[p])
			if mp <= 0.0 or float(e.pools[p]) <= 0.0 or float(e.pools[p]) > mp * 0.5:
				continue
			var mk: String = "br_half_" + String(p)
			if e.has_meta(mk):
				continue
			e.set_meta(mk, true)
			_burst_shell(e, String(p), mp * v("br_burst") * v("br_half"), 0)
			_count("half_crack")


func _check_pry(e: Enemy, pry: float) -> void:
	for p in ["shield", "armor"]:
		var mp := float(e.max_pools[p])
		var cur := float(e.pools[p])
		if mp > 0.0 and cur > 0.0 and cur < mp * pry:
			e.lab_cut(String(p), 0.0, "gear")
			if p == "shield":
				e.shield_event = true
			else:
				e.armor_event = true
			_count("pry")


# ======================================================================= shell events & kills
func rule_events(e: Enemy) -> void:
	if e.shield_event:
		shell_broke(e, "shield", 0)
	if e.armor_event:
		shell_broke(e, "armor", 0)


func before_kill(e: Enemy) -> void:
	# If a mutant's shell broke on the same tick that killed it, fire its shell-break rules before it leaves `enemies`.
	if e.shield_event:
		if run.xr.any:
			run.xr.shell_broke(e, "shield")
		if run.set_rules.any:
			run.set_rules.shell_broke(e, "shield")
		shell_broke(e, "shield", 0)
		e.shield_event = false
	if e.armor_event:
		if run.xr.any:
			run.xr.shell_broke(e, "armor")
		if run.set_rules.any:
			run.set_rules.shell_broke(e, "armor")
		shell_broke(e, "armor", 0)
		e.armor_event = false


func shell_broke(e: Enemy, pool: String, depth := 0) -> void:
	e.set_meta("br_cracked", true)
	if temper_str > 0.0:
		add_temper(3.0 if e.elite else 1.0)
	if on("br_forge_s"):
		forge_until = minf(run.clock + v("br_forge_max", 8.0), maxf(forge_until, run.clock) + v("br_forge_s"))
	if on("br_exo_temper_s"):
		exo_temper_until = run.clock + v("br_exo_temper_s")
	if on("br_wound_key"):
		e.set_meta("br_wounded", maxf(float(e.get_meta("br_wounded", 0.0)), v("br_wound_key")))
	if depth == 0:
		if on("br_break_fuel") and run.player != null:
			var th = run.player.thrower
			th.refill(th.active, v("br_break_fuel") * (3.0 if e.elite else 1.0))
			_count("break_fuel")
		if on("br_cool_break") and run.player != null:
			var th2 = run.player.thrower
			th2.heat = maxf(0.0, th2.heat - th2.heat_cap * v("br_cool_break"))
		if on("br_crack_jump"):
			_crack_jump(e)
		if on("br_overload"):
			_apply_overload(e)
	var nb_key := "br_nb_" + pool
	var skip_burst := depth == 0 and e.has_meta(nb_key)
	if skip_burst:
		e.remove_meta(nb_key)
	elif on("br_burst"):
		_burst_shell(e, pool, float(e.max_pools[pool]) * v("br_burst"), depth)
	# Post-burst effects hit living survivors outside/after the local shell burst
	if depth == 0:
		if on("br_emp"):
			_apply_emp(e, pool)
		if on("br_spray_stacks") and run.player != null:
			var tk0: int = run.player.thrower.active
			var prof0: Dictionary = run.lo["tanks"][tk0]
			var st0 := int(v("br_spray_stacks"))
			var sr0 := v("br_spray_r", 350.0)
			var sm0 := v("br_spray_mult", 1.0)
			var c_sp: Vector2 = e.position + e.hit_offset
			for o in run.enemies:
				if o.dead or o == e or o.is_dead():
					continue
				if c_sp.distance_to(o.position + o.hit_offset) <= sr0 + o.radius:
					var lc0: float = o.local_clock(run.clock)
					BurnStacks.src = BurnStacks.SRC_EXOTIC
					o.add_stacks(tk0, float(prof0["dmg"]) * sm0, st0, lc0 + float(prof0["burn"]), lc0)
			_count("spray_stacks")
		if on("br_shrapnel") and run.player != null:
			var tk: int = run.player.thrower.active
			var prof: Dictionary = run.lo["tanks"][tk]
			var st := int(v("br_shrapnel"))
			var sn := int(v("br_shrapnel_n", 4.0))
			var sr := v("br_shrapnel_r", 400.0)
			for o in run.effects._nearest(e.position, sn, sr, {e: true}):
				if o.is_dead():
					continue
				var lc: float = o.local_clock(run.clock)
				BurnStacks.src = BurnStacks.SRC_GEAR
				o.add_stacks(tk, float(prof["dmg"]), st, lc + float(prof["burn"]), lc)
			_count("shrapnel")


func _apply_overload(e: Enemy) -> void:
	var r := v("br_overload_r", 180.0)
	var stun_s := v("br_overload_stun", 1.5)
	var dur := v("br_overload_s", 6.0)
	var mult := v("br_overload")
	var c: Vector2 = e.position + e.hit_offset
	for o in run.enemies:
		if o.dead or o.is_dead():
			continue
		if o == e or c.distance_to(o.position + o.hit_offset) <= r + o.radius:
			o.stun = maxf(o.stun, stun_s * (0.5 if o.boss else 1.0))
			o.set_meta("br_ovl_until", run.clock + dur)
			o.set_meta("br_ovl_mult", maxf(float(o.get_meta("br_ovl_mult", 0.0)), mult))
	_count("overload")


func _apply_emp(e: Enemy, pool: String) -> void:
	var raw := float(e.max_pools[pool]) * v("br_emp")
	if raw <= 0.0:
		return
	var r := v("br_emp_r", 320.0)
	var stun_s := v("br_emp_stun", 1.5)
	var tk: int = run.player.thrower.active if run.player != null else 0
	var fname := String(run.lo["tanks"][tk].get("fuel", "")) if tk < run.lo["tanks"].size() else ""
	var unit_mults := {"health": 1.0, "shield": 1.0, "armor": 1.0}
	var c: Vector2 = e.position + e.hit_offset
	for o in run.enemies:
		if o.dead or o == e or o.is_dead():
			continue
		if c.distance_to(o.position + o.hit_offset) <= r + o.radius:
			Enemy.src = "exotic"
			Enemy.fuel = fname
			o.apply_burn(raw, unit_mults)
			o.last_damage = run.clock
			o.stun = maxf(o.stun, stun_s * (0.5 if o.boss else 1.0))
	_count("emp")


func _crack_jump(e: Enemy) -> void:
	# Cracked Open (Breaker exotic): stuns within reach and cracks open the mutant and everything around it for good.
	var r := v("br_crack_jump_r", 180.0)
	var stun_s := v("br_crack_jump_stun", 2.0)
	var mult := v("br_crack_jump")
	e.cracked = maxf(e.cracked, mult)
	var c0: Vector2 = e.position + e.hit_offset
	for o0 in run.enemies:
		if not o0.dead and not o0.is_dead() and c0.distance_to(o0.position + o0.hit_offset) <= r + o0.radius:
			o0.stun = maxf(o0.stun, stun_s * (0.5 if o0.boss else 1.0))
			o0.cracked = maxf(o0.cracked, mult)
	_count("crack_jump")


func _burst_shell(e: Enemy, _pool: String, raw: float, depth: int) -> void:
	if raw <= 0.0:
		return
	var c: Vector2 = e.position + e.hit_offset
	var reach := v("br_radius", 150.0)
	var self_mult := v("br_self", 1.0)
	var tk: int = run.player.thrower.active if run.player != null else 0
	var fname := String(run.lo["tanks"][tk].get("fuel", "")) if tk < run.lo["tanks"].size() else ""
	var unit_mults := {"health": 1.0, "shield": 1.0, "armor": 1.0}
	if self_mult > 0.0 and not e.dead and float(e.pools["health"]) > 0.0:
		var pre_s0 := float(e.pools["shield"]) > 0.0
		var pre_a0 := float(e.pools["armor"]) > 0.0
		Enemy.src = "set"
		Enemy.fuel = fname
		e.apply_burn(raw * self_mult, unit_mults)
		e.last_damage = run.clock
		if pre_s0 and float(e.pools["shield"]) <= 0.0:
			e.set_meta("br_nb_shield", true)
		if pre_a0 and float(e.pools["armor"]) <= 0.0:
			e.set_meta("br_nb_armor", true)
	var chain_list := []
	for o in run.enemies:
		if o.dead or o == e:
			continue
		if c.distance_to(o.position + o.hit_offset) > reach + o.radius:
			continue
		var pre_s := float(o.pools["shield"]) > 0.0
		var pre_a := float(o.pools["armor"]) > 0.0
		Enemy.src = "set"
		Enemy.fuel = fname
		o.apply_burn(raw, unit_mults)
		o.last_damage = run.clock
		if pre_s and float(o.pools["shield"]) <= 0.0:
			o.set_meta("br_nb_shield", true)
			if on("br_chain") and depth < 6:
				chain_list.append([o, "shield"])
		if pre_a and float(o.pools["armor"]) <= 0.0:
			o.set_meta("br_nb_armor", true)
			if on("br_chain") and depth < 6:
				chain_list.append([o, "armor"])
	_count("br_burst")
	if not run.sim:
		run.effects.bursts.append({"pos": c, "radius": reach, "t": 0.0, "color": SHELL_COL})
		if depth == 0:
			run._num(c + Vector2(0, -e.height * 0.4), "CRACK", SHELL_COL, 20, 0.9, 30.0)
	for item in chain_list:
		shell_broke(item[0], item[1], depth + 1)


func on_kill(_e: Enemy, _counts: Dictionary, _center: Vector2) -> void:
	pass
