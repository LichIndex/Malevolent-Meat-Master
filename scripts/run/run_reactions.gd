class_name RunReactions
extends RefCounted
## v0.9.4: FUEL REACTIONS (claude/fuel-reactions-spec.md). A stack of fuel B landing on a mutant
## that burns with fuel A sets off A's reaction, when B isn't the last fuel that landed there (so it
## rewards swapping, and holding one fuel never does it). Gun hits and gear effects count (the
## active tank, Gatling Drum, Still Hot, Vent bursts, set pools and blasts, chains); part mutations
## (Spreading, Toxic, Volatile) and the reactions' own products don't.
##
##   Lard      Spatter     part of its stacks jumps to the nearest mutant
##   Thermite  Breach      other fuels ignore their weakness to armor here for a while
##   Ion Gel   Static jolt a short stun (at most every JOLT_CD s)
##   Napalm    Burn-off    its stacks burn hotter by more than they shorten
##   Hooch     Flashover   everything its stacks had left, at once, then they're gone
##   Rad Syrup Fallout     the arriving fuel's stacks age like Rad Syrup's for a while
##   Fryer Oil Hot oil     other fuels hit harder against health for a while
## Combos: Thermite + Ion (Thermal shock: shields and armor break together), Napalm + Hooch (Inferno:
## a flashover throws Napalm onto mutants nearby), Lard + Napalm (Tar: slowed hard, burns last
## longer), Ion + Rad (Isotope arc: a jolt carries the aged Rad stacks to the next mutant).
## A reaction's strength is TUNE_REACTIONS x the burning fuel's reaction power (react_pct: the Catalytic
## affix and anything else that raises it); a combo takes the stronger of its two fuels.
## Each reaction id has a cooldown per mutant (REACT_CD). Every one is counted (`counts`) for the
## lab and the run's summary, and shown in the fire (RunController.reaction_fx).

const NAMES := {
	"spatter": "SPATTER!", "breach": "BREACH!", "jolt": "JOLT!", "burnoff": "BURN-OFF!", "flashover": "FLASHOVER!",
	"fallout": "FALLOUT!", "hot_oil": "HOT OIL!", "shock": "THERMAL SHOCK!", "inferno": "INFERNO!", "tar": "TAR!", "arc": "ISOTOPE ARC!",
}
## v0.9.63: what each one does, in a line (the HUD shows it small under the reaction's name).
const SAYS := {
	"spatter": "ITS FIRE SPLASHES ONTO THE NEAREST MUTANT",
	"breach": "FOR A WHILE EVERY OTHER FUEL HITS ITS ARMOR AT FULL STRENGTH",
	"jolt": "STUNNED",
	"burnoff": "ITS FIRE BURNS OUT FAST, FOR MORE DAMAGE",
	"flashover": "ALL THE FIRE LEFT ON IT LANDS AT ONCE",
	"fallout": "FOR A WHILE NEW FIRE ON IT GROWS WITH AGE",
	"hot_oil": "FOR A WHILE EVERY OTHER FUEL HITS ITS HEALTH HARDER",
	"shock": "ITS SHIELD AND ARMOR BREAK TOGETHER",
	"inferno": "ITS NAPALM IS THROWN ONTO THE MUTANTS NEARBY",
	"tar": "SLOWED, AND FIRE STICKS TO IT LONGER",
	"arc": "ITS AGED RAD FIRE JUMPS TO THE NEAREST MUTANT",
}
const OF_FUEL := {
	"fuel_lard": "spatter", "fuel_thermite": "breach", "fuel_ion": "jolt", "fuel_napalm": "burnoff",
	"fuel_hooch": "flashover", "fuel_rad": "fallout", "fuel_fryer": "hot_oil",
}

var run                              # RunController
var counts := {}                     # reaction id -> times it went off this run
var _busy := false                   # (a reaction's own stacks never set off another)
var _fb := ""                        # v0.9.39 (Test Kitchen): the fuel landing now, its tank, and the reaction's power
var _key := -1
var _pw := 1.0
var _chaining := false


func _init(r) -> void:
	run = r


func on() -> bool:
	return Balance.TUNE_REACTIONS > 0.0


func fuel_of(key: int) -> String:
	var tanks: Array = run.lo["tanks"]
	return String(tanks[key].get("fuel", "")) if key >= 0 and key < tanks.size() else ""


## How strong tank `key`'s reactions are (0 = off).
func power(key: int) -> float:
	var tanks: Array = run.lo["tanks"]
	var r := float(tanks[key].get("react", 1.0)) if key >= 0 and key < tanks.size() else 1.0
	return Balance.TUNE_REACTIONS * Balance.REACT_POWER * r


## Stacks of tank `key` just landed on `e` (from a source that counts).
func landed(e: Enemy, key: int) -> void:
	if Balance.PAIR_GRID > 0 and run.arch_rules != null:
		run.arch_rules.pair_landed(e, key)
		return
	if _busy or e.dead or not on():
		return
	var fb := fuel_of(key)
	if fb == "":
		return
	_fb = fb
	_key = key
	var changed := e.last_fuel != "" and e.last_fuel != fb
	e.last_fuel = fb
	if not changed:
		return
	var lc: float = e.local_clock(run.clock)
	var burning := {}                # fuel -> tank key, for every other fuel burning here
	for k in e.burns:
		var f := fuel_of(int(k))
		if f != "" and f != fb and (e.burns[k] as BurnStacks).stack_count > 0:
			burning[f] = int(k)
	if burning.is_empty():
		return
	_busy = true
	var jolted := false
	var flashed := false
	for fa in burning:
		var ka: int = burning[fa]
		var pw := power(ka)
		_pw = pw
		match String(OF_FUEL.get(fa, "")):
			"spatter":
				if _ready(e, "spatter", Balance.SPATTER_CD):
					_spatter(e, ka, lc, pw)
			"breach":
				if _ready(e, "breach"):
					e.breach_until = run.clock + Balance.BREACH_SECONDS * pw
					_went(e, "breach", ka)
			"jolt":
				if run.clock - float(e.react_t.get("jolt", -99.0)) >= Balance.JOLT_CD * _cd_mult():
					e.react_t["jolt"] = run.clock
					e.stun = maxf(e.stun, Balance.JOLT_STUN * pw * (0.5 if e.boss else 1.0))
					jolted = true
					_went(e, "jolt", ka)
			"burnoff":
				if _ready(e, "burnoff"):
					var dmg := 1.0 + (Balance.BURNOFF_DMG - 1.0) * pw
					(e.burns[ka] as BurnStacks).rescale(lc, Balance.BURNOFF_TIME, dmg)
					_went(e, "burnoff", ka)
			"flashover":
				if _ready(e, "flashover"):
					flashed = true
					_flashover(e, ka, lc, pw)
			"fallout":
				if _ready(e, "fallout"):
					e.fallout[key] = run.clock + Balance.FALLOUT_SECONDS * pw
					_went(e, "fallout", ka)
			"hot_oil":
				if _ready(e, "hot_oil"):
					e.hot_oil_until = run.clock + Balance.HOT_OIL_SECONDS
					e.hot_oil_pow = pw
					_went(e, "hot_oil", ka)
	# the combos: the pair of fuels here, one burning and one landing
	var pair := {fb: true}
	var cpw := {fb: power(key)}          # a combo's strength: the stronger of its two fuels
	for fa in burning:
		pair[fa] = true
		cpw[fa] = power(int(burning[fa]))
	if pair.has("fuel_thermite") and pair.has("fuel_ion") and (fb == "fuel_thermite" or fb == "fuel_ion") \
			and run.clock - float(e.react_t.get("shock", -99.0)) >= Balance.SHOCK_CD:
		e.react_t["shock"] = run.clock
		var spw := maxf(cpw["fuel_thermite"], cpw["fuel_ion"])
		var share := minf(0.9, Balance.SHOCK_SHARE * spw)
		var cut_s: float = e.pools["shield"] * share
		var cut_a: float = e.pools["armor"] * share
		if Balance.SHOCK_CAP > 0.0:          # it breaks no more than the two fuels' burns had left, x SHOCK_CAP
			var left := 0.0
			for k in e.burns:
				var f := fuel_of(int(k))
				if f == "fuel_thermite" or f == "fuel_ion":
					left += (e.burns[k] as BurnStacks).remaining_damage(lc)
			var cap := Balance.SHOCK_CAP * spw * left
			if cut_s + cut_a > cap:
				var k2 := cap / maxf(0.001, cut_s + cut_a)
				cut_s *= k2
				cut_a *= k2
		e.lab_cut("shield", float(e.pools["shield"]) - cut_s, "reaction")
		e.lab_cut("armor", float(e.pools["armor"]) - cut_a, "reaction")
		_went(e, "shock", key)
	if flashed and (fb == "fuel_napalm" or burning.has("fuel_napalm")):
		_inferno(e, lc, maxf(cpw.get("fuel_napalm", 0.0), cpw.get("fuel_hooch", 0.0)))
	if pair.has("fuel_lard") and pair.has("fuel_napalm") and (fb == "fuel_lard" or fb == "fuel_napalm") and _ready(e, "tar"):
		var tpw := maxf(cpw["fuel_lard"], cpw["fuel_napalm"])
		e.tar_until = run.clock + Balance.TAR_SECONDS
		e.tar_pow = tpw
		for k in e.burns:
			(e.burns[k] as BurnStacks).extend(lc, Balance.TAR_EXTEND * tpw)
		_went(e, "tar", key)
	if jolted and burning.has("fuel_rad") or jolted and fb == "fuel_rad":
		_arc(e, lc, maxf(cpw.get("fuel_ion", 0.0), cpw.get("fuel_rad", 0.0)))
	_busy = false


## v0.9.39 (Test Kitchen 3): every reaction's wait, scaled.
func _cd_mult() -> float:
	return run.set_rules.v("tk_cd", 1.0) if run.set_rules and run.set_rules.on("tk_cd") else 1.0


func _ready(e: Enemy, id: String, cd := -1.0) -> bool:
	# v0.9.39 (Test Kitchen 3): the wait is per pair of fuels. Spatter keeps its own wait whatever the set: it copies
	# stacks, and sped up or counted per pair it doubled a pack's stacks every second without end.
	var rk := id + "@" + _fb if run.set_rules and run.set_rules.on("tk_pair") and id != "spatter" else id
	if run.clock - float(e.react_t.get(rk, -99.0)) < (Balance.REACT_CD if cd < 0.0 else cd) * (1.0 if id == "spatter" else _cd_mult()):
		return false
	e.react_t[rk] = run.clock
	return true


func _went(e: Enemy, id: String, key: int) -> void:
	counts[id] = int(counts.get(id, 0)) + 1
	run.reaction_fx(e, id, key)
	if run.set_rules and run.set_rules.on("tk_pop"):
		_pop(e)
	if run.set_rules and run.set_rules.on("tk_chain") and not _chaining and OF_FUEL.values().has(id) and id != "spatter":      # (Spatter already jumps: chained, it doubled every stack in a pack each second and never stopped)
		_chain(e, id, key)


## v0.9.39 (Test Kitchen): a reaction pays out: a share of everything still burning on the mutant
## lands at once (the stacks stay).
func _pop(e: Enemy) -> void:
	var lc: float = e.local_clock(run.clock)
	var share: float = run.set_rules.v("tk_pop")
	for k in e.burns:
		var left: float = (e.burns[k] as BurnStacks).remaining_damage(lc) * share
		if left <= 0.0:
			continue
		var prof: Dictionary = run.lo["tanks"][k]
		Enemy.src = "reaction"
		e.apply_burn(left, {"health": prof["mult_health"], "shield": prof["mult_shield"], "armor": prof["mult_armor"]})
		e.last_damage = run.clock
	counts["pop"] = int(counts.get("pop", 0)) + 1


## v0.9.39 (Test Kitchen 4): CHAIN REACTION: the reaction that just went off on `e` goes off on the nearest
## burning mutants too (once: a chained reaction doesn't chain).
func _chain(e: Enemy, id: String, ka: int) -> void:
	_chaining = true
	var n_left := int(run.set_rules.v("tk_chain"))
	for n in run.effects._nearest(e.position, 12, run.set_rules.v("tk_chain_reach", 150.0), {e: true}):
		if n_left <= 0:
			break
		if n.stack_count() <= 0 or run.clock - float(n.react_t.get("chain", -99.0)) < Balance.REACT_CD:
			continue
		n.react_t["chain"] = run.clock
		var has_a: bool = n.burns.has(ka) and (n.burns[ka] as BurnStacks).stack_count > 0
		var lc: float = n.local_clock(run.clock)
		match id:
			"breach":
				n.breach_until = run.clock + Balance.BREACH_SECONDS * _pw
			"jolt":
				n.stun = maxf(n.stun, Balance.JOLT_STUN * _pw * (0.5 if n.boss else 1.0))
			"burnoff":
				if not has_a:
					continue
				(n.burns[ka] as BurnStacks).rescale(lc, Balance.BURNOFF_TIME, 1.0 + (Balance.BURNOFF_DMG - 1.0) * _pw)
			"flashover":
				if not has_a:
					continue
				_flashover(n, ka, lc, _pw)
			"fallout":
				n.fallout[_key] = run.clock + Balance.FALLOUT_SECONDS * _pw
			"hot_oil":
				n.hot_oil_until = run.clock + Balance.HOT_OIL_SECONDS
				n.hot_oil_pow = _pw
		counts["chain"] = int(counts.get("chain", 0)) + 1
		run.reaction_fx(n, id, ka)
		if run.set_rules.on("tk_pop"):
			_pop(n)
		n_left -= 1
	_chaining = false


func _spatter(e: Enemy, ka: int, lc: float, pw: float) -> void:
	var near: Array = run.effects._nearest(e.position, 1, Balance.SPATTER_REACH, {e: true})
	if near.is_empty():
		return
	var n: Enemy = near[0]
	var now: float = n.local_clock(run.clock)
	# v0.9.70: a stack a reaction or a set has copied is not copied again (FLAG_PASSED). Copies of copies grew
	# without end on kits that react all the time: one mutant carried 273,000 stacks and the fight crawled.
	for lot in (e.burns[ka] as BurnStacks).sample(minf(1.0, Balance.SPATTER_SHARE * pw), lc, BurnStacks.FLAG_PASSED):
		BurnStacks.src = BurnStacks.SRC_REACTION
		n.add_stacks(ka, float(lot[1]), int(lot[2]), now + float(lot[0]), -1.0, int(lot[3]) | BurnStacks.FLAG_PASSED)
	_went(e, "spatter", ka)
	run.reaction_link(e, n, "spatter", ka)


func _flashover(e: Enemy, ka: int, lc: float, pw: float) -> void:
	var b: BurnStacks = e.burns[ka]
	var left := b.remaining_damage(lc)
	b.clear()
	var prof: Dictionary = run.lo["tanks"][ka]
	var mult := 1.0 + (Balance.FLASHOVER_MULT - 1.0) * pw
	if left > 0.0:
		Enemy.src = "reaction"
		Enemy.fuel = String(prof.get("fuel", ""))
		e.apply_burn(left * mult, {"health": prof["mult_health"], "shield": prof["mult_shield"], "armor": prof["mult_armor"]})
		e.last_damage = run.clock
	_went(e, "flashover", ka)


func _inferno(e: Enemy, lc: float, pw: float) -> void:
	var kn := -1
	for k in e.burns:
		if fuel_of(int(k)) == "fuel_napalm" and (e.burns[k] as BurnStacks).stack_count > 0:
			kn = int(k)
	if kn < 0:
		return
	var lots := (e.burns[kn] as BurnStacks).sample(minf(1.0, Balance.INFERNO_SHARE * pw), lc, BurnStacks.FLAG_PASSED)
	for n in run.effects._nearest(e.position, Balance.INFERNO_TARGETS, Balance.SPATTER_REACH, {e: true}):
		var now: float = n.local_clock(run.clock)
		for lot in lots:
			BurnStacks.src = BurnStacks.SRC_REACTION
			n.add_stacks(kn, float(lot[1]), int(lot[2]), now + float(lot[0]), -1.0, int(lot[3]) | BurnStacks.FLAG_PASSED)
		run.reaction_link(e, n, "inferno", kn)
	_went(e, "inferno", kn)


func _arc(e: Enemy, lc: float, pw: float) -> void:
	var kr := -1
	for k in e.burns:
		if fuel_of(int(k)) == "fuel_rad" and (e.burns[k] as BurnStacks).stack_count > 0:
			kr = int(k)
	if kr < 0:
		return
	var near: Array = run.effects._nearest(e.position, 1, Balance.ARC_REACH, {e: true})
	if near.is_empty():
		return
	var n: Enemy = near[0]
	var now: float = n.local_clock(run.clock)
	for lot in (e.burns[kr] as BurnStacks).sample_aged(minf(1.0, Balance.ARC_SHARE * pw), lc):
		if (int(lot[4]) & BurnStacks.FLAG_PASSED) != 0:
			continue
		BurnStacks.src = BurnStacks.SRC_REACTION
		n.add_stacks(kr, float(lot[1]), int(lot[2]), now + float(lot[0]), now - float(lot[3]), int(lot[4]) | BurnStacks.FLAG_PASSED)
	_went(e, "arc", kr)
	run.reaction_link(e, n, "arc", kr)
