class_name RunArchRules
extends RefCounted
## Rules for the Breaker (`br_*`), Reactor (`rx_*`), and Combo (`cb_*`) families, open-piece mechanics
## (`st_*`, `sp_*`, `fl_*`, `dt_*`, `wd_*`, `gt_*`, `fr_*`, `bw_*`), and the 42-cell ordered two-fuel pair grid.

const PREFIXES := ["br_", "rx_", "cb_", "st_", "sp_", "fl_", "dt_", "wd_", "gt_", "fr_", "bw_"]
const SHELL_COL := Color("ffd27a")

## The 42 ordered two-fuel pairs: `"burning_fuel>landing_fuel"` -> `{id, name, fx}`.
## The burning fuel (`fa`) decides the kind of Mark; the landing fuel (`fb`) decides the kind of Pop;
## each ordered pair has its own name and mechanical twist.
const PAIRS_42 := {
	# Lard burning (Mark: Grease Coat — slows and soaks burns deeper)
	"fuel_lard>fuel_napalm":   {"id": "tar",              "name": "TAR!",              "fx": "tar",       "says": "GREASE COAT · GEL ERUPTION AND EXTENDED BURNS"},
	"fuel_lard>fuel_thermite": {"id": "sear",             "name": "SEAR!",             "fx": "breach",    "says": "GREASE COAT · HEAVY SLAG BLAST AND ARMOR SHAVE"},
	"fuel_lard>fuel_ion":      {"id": "live_wire",        "name": "LIVE WIRE!",        "fx": "jolt",      "says": "GREASE COAT · CHAINS JOLTS ACROSS GREASED MUTANTS"},
	"fuel_lard>fuel_hooch":    {"id": "chip_pan",         "name": "CHIP-PAN!",         "fx": "flashover", "says": "GREASE COAT · WIDE BOILING OIL FLASHOVER"},
	"fuel_lard>fuel_rad":      {"id": "marrow",           "name": "MARROW!",           "fx": "fallout",   "says": "GREASE COAT · AGES ALL BURNS AND PULSES FALLOUT"},
	"fuel_lard>fuel_fryer":    {"id": "double_dip",       "name": "DOUBLE DIP!",       "fx": "hot_oil",   "says": "GREASE COAT · BOIL-OVER STACKS EXTRA FRYER OIL"},
	# Napalm burning (Mark: Tarred — holds/extends burns and sticks heat)
	"fuel_napalm>fuel_lard":     {"id": "grease_trap",    "name": "GREASE TRAP!",      "fx": "spatter",   "says": "TARRED MARK · SPATTERS BURNS TO THREE MUTANTS"},
	"fuel_napalm>fuel_thermite": {"id": "weld",           "name": "WELD!",             "fx": "breach",    "says": "TARRED MARK · SLAG BLAST SHREDS ARMOR"},
	"fuel_napalm>fuel_ion":      {"id": "ball_lightning", "name": "BALL LIGHTNING!",   "fx": "jolt",      "says": "TARRED MARK · HEAVY SHIELD JOLT ACROSS THE PACK"},
	"fuel_napalm>fuel_hooch":    {"id": "inferno",        "name": "INFERNO!",          "fx": "inferno",   "says": "TARRED MARK · FLASHOVER FLINGS NAPALM NEARBY"},
	"fuel_napalm>fuel_rad":      {"id": "hot_smoke",      "name": "HOT SMOKE!",        "fx": "fallout",   "says": "TARRED MARK · FALLOUT PULSE THROWS AGED RAD STACKS"},
	"fuel_napalm>fuel_fryer":    {"id": "boil_over",      "name": "BOIL-OVER!",        "fx": "hot_oil",   "says": "TARRED MARK · SPLASHES NAPALM AND STAGGERS NEARBY"},
	# Thermite burning (Mark: Slagged — opens armor and softens plates)
	"fuel_thermite>fuel_lard":   {"id": "basting",          "name": "BASTING!",          "fx": "spatter",   "says": "SLAGGED MARK · SPATTERS BURNS TO NEAREST MUTANT"},
	"fuel_thermite>fuel_napalm": {"id": "slag_coat",        "name": "SLAG COAT!",        "fx": "burnoff",   "says": "SLAGGED MARK · ARMOR-BITING GEL ERUPTION"},
	"fuel_thermite>fuel_ion":    {"id": "thermal_shock",    "name": "THERMAL SHOCK!",    "fx": "shock",     "says": "SLAGGED MARK · CRACKS SHIELD AND ARMOR TOGETHER"},
	"fuel_thermite>fuel_hooch":  {"id": "breaching_charge", "name": "BREACHING CHARGE!", "fx": "flashover", "says": "SLAGGED MARK · WIDE BLAST AND HEAVY ARMOR SHRED"},
	"fuel_thermite>fuel_rad":    {"id": "hot_core",         "name": "HOT CORE!",         "fx": "fallout",   "says": "SLAGGED MARK · AGES ALL BURNS AND PULSES FALLOUT"},
	"fuel_thermite>fuel_fryer":  {"id": "quench",           "name": "QUENCH!",           "fx": "hot_oil",   "says": "SLAGGED MARK · SCALDING OIL POP AND SPLASH"},
	# Ion Gel burning (Mark: Magnetized — opens shields and amplifies burn)
	"fuel_ion>fuel_lard":     {"id": "short_fat",   "name": "SHORT-FAT!",   "fx": "spatter",   "says": "MAGNETIZED MARK · SPATTERS AND JOLTS TWO MUTANTS"},
	"fuel_ion>fuel_napalm":   {"id": "plasma_gel",  "name": "PLASMA GEL!",  "fx": "burnoff",   "says": "MAGNETIZED MARK · WIDE PLASMA GEL ERUPTION"},
	"fuel_ion>fuel_thermite": {"id": "arc_weld",    "name": "ARC WELD!",    "fx": "shock",     "says": "MAGNETIZED MARK · DEEP SHIELD AND ARMOR SHAVE"},
	"fuel_ion>fuel_hooch":    {"id": "vapour_arc",  "name": "VAPOUR ARC!",  "fx": "flashover", "says": "MAGNETIZED MARK · WIDE STUNNING FLASHOVER"},
	"fuel_ion>fuel_rad":      {"id": "isotope_arc", "name": "ISOTOPE ARC!", "fx": "arc",       "says": "MAGNETIZED MARK · ARCS AGED RAD FIRE NEARBY"},
	"fuel_ion>fuel_fryer":    {"id": "arc_fry",     "name": "ARC FRY!",     "fx": "hot_oil",   "says": "MAGNETIZED MARK · WIDE STAGGERING OIL BOIL-OVER"},
	# Hooch burning (Mark: Fuming — volatile fumes amplify incoming fire)
	"fuel_hooch>fuel_lard":     {"id": "grease_fire", "name": "GREASE FIRE!", "fx": "spatter",   "says": "FUMING MARK · SPATTERS BURNS TO THREE MUTANTS"},
	"fuel_hooch>fuel_napalm":   {"id": "sterno",      "name": "STERNO!",      "fx": "burnoff",   "says": "FUMING MARK · HOTTER GEL ERUPTION AND LONGER BURNS"},
	"fuel_hooch>fuel_thermite": {"id": "blowtorch",   "name": "BLOWTORCH!",   "fx": "breach",    "says": "FUMING MARK · HEAVY SLAG BLAST ON SHIELD AND ARMOR"},
	"fuel_hooch>fuel_ion":      {"id": "arc_flash",   "name": "ARC FLASH!",   "fx": "jolt",      "says": "FUMING MARK · JOLTS AND ARCS ACROSS NEARBY MUTANTS"},
	"fuel_hooch>fuel_rad":      {"id": "spiked",      "name": "SPIKED!",      "fx": "fallout",   "says": "FUMING MARK · SURGES STACK AGE AND PULSES FALLOUT"},
	"fuel_hooch>fuel_fryer":    {"id": "flash_fry",   "name": "FLASH-FRY!",   "fx": "hot_oil",   "says": "FUMING MARK · HEAVY SCALDING BOIL-OVER AND STAGGER"},
	# Rad Syrup burning (Mark: Irradiated — reactive per Rad stack, lends aging)
	"fuel_rad>fuel_lard":     {"id": "tallow_shield", "name": "TALLOW SHIELD!", "fx": "spatter",   "says": "IRRADIATED MARK · LONG MARK AND TWO-TARGET SPATTER"},
	"fuel_rad>fuel_napalm":   {"id": "fallout_gel",   "name": "FALLOUT GEL!",   "fx": "burnoff",   "says": "IRRADIATED MARK · GEL ERUPTION AGES EVERY BURN"},
	"fuel_rad>fuel_thermite": {"id": "meltdown_core", "name": "MELTDOWN CORE!", "fx": "breach",    "says": "IRRADIATED MARK · AGED BURNS FUEL SLAG BLAST"},
	"fuel_rad>fuel_ion":      {"id": "ionized",       "name": "IONIZED!",       "fx": "jolt",      "says": "IRRADIATED MARK · STUNNING JOLT AND NEIGHBOUR ARC"},
	"fuel_rad>fuel_hooch":    {"id": "dirty_flash",   "name": "DIRTY FLASH!",   "fx": "flashover", "says": "IRRADIATED MARK · AGED BURNS DETONATE HARDER"},
	"fuel_rad>fuel_fryer":    {"id": "baked_in",      "name": "BAKED IN!",      "fx": "hot_oil",   "says": "IRRADIATED MARK · SURGES STACK AGE AND SPLASHES OIL"},
	# Fryer Oil burning (Mark: Basted — deep meat bite and oil sear)
	"fuel_fryer>fuel_lard":     {"id": "deep_baste",   "name": "DEEP BASTE!",   "fx": "spatter",   "says": "BASTED MARK · HEAVY SPATTER TO TWO MUTANTS"},
	"fuel_fryer>fuel_napalm":   {"id": "glaze",        "name": "GLAZE!",        "fx": "burnoff",   "says": "BASTED MARK · LONG MARK AND HOTTER GEL ERUPTION"},
	"fuel_fryer>fuel_thermite": {"id": "temper_oil",   "name": "TEMPER OIL!",   "fx": "breach",    "says": "BASTED MARK · HEAVY ARMOR-BITING SLAG BLAST"},
	"fuel_fryer>fuel_ion":      {"id": "spitting_oil", "name": "SPITTING OIL!", "fx": "jolt",      "says": "BASTED MARK · JOLTS AND STUNS NEARBY MUTANTS"},
	"fuel_fryer>fuel_hooch":    {"id": "flambe",       "name": "FLAMBE!",       "fx": "flashover", "says": "BASTED MARK · FULL FLASHOVER ON OIL-SOAKED MUTANTS"},
	"fuel_fryer>fuel_rad":      {"id": "rancid_glow",  "name": "RANCID GLOW!",  "fx": "fallout",   "says": "BASTED MARK · SURGES STACK AGE AND PULSES FALLOUT"},
}

var run                               # RunController
var any := false
var m := {}                           # global / merged mechanic -> float
var keys := {}                        # mechanic -> [tank indexes carrying it]
var temper_str := 0.0                 # 0..1 strength of the "temper" (White-Hot) five-piece payoff
var cascade_str := 0.0                # 0..1 strength of Reactor's "cascade" five-piece payoff
var finisher_str := 0.0               # 0..1 strength of Combo's "finisher" five-piece payoff
var blastwave_str := 0.0              # 0..1 strength of Detonator's "blastwave" five-piece payoff
var temper := 0.0                     # decaying shell-break temper points
var temper_t := 0.0
var forge_until := -99.0              # Nutcracker 2 (Slag Feed): cheaper fire window after breaking a shell
var exo_temper_until := -99.0         # Tempered exotic (seconds of boosted fire after breaking a shell)
var counts := {}                      # lab / test telemetry
var _base_swaps: Array = []

# Two-fuel & open-piece runtime state
var _pair_busy := false
var _pair_chaining := false
var _pop_fuel_sec := -1
var _pop_fuel_given := 0.0
var _pop_cool_given := 0.0
var _bw_fuel_sec := -1
var _bw_fuel_given := 0.0
var _fl_burst_until := -99.0
var _fl_snap_t := -99.0
var _dt_fb_acc := 0
var _seen_swap := -99.0
var _prime_s := 0.0                   # seconds spent firing the current tank before a swap
var _hold_s := 0.0                    # continuous seconds on one tank without swapping
var _active_seen := 0
var _last_volley_t := -99.0
var _distill_until := -99.0           # Combo keystone (Double Distill rewritten): finisher window after swap
var _distill_pow := 0.0               # 0..1 charge transferred on swap
var _distill_tank := -1
var _swap_free_until := -99.0         # Bandolier 2: cheaper fire window after swap
var _primed_until := -99.0            # Combo lend behavior (Primed): post-swap / post-pause window
var _chaser_left := 0                 # Hooch pair exotic: free boosted Hooch units after swap


func _init(r) -> void:
	run = r
	for tk in run.lo.get("tanks", []):
		_base_swaps.append(float(tk.get("swap_time", Balance.TANK_SWAP_TIME)))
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
	temper_str = minf(1.0, float(t5.get("temper", 0.0)))
	cascade_str = minf(1.0, float(t5.get("cascade", 0.0)))
	finisher_str = minf(1.0, float(t5.get("finisher", 0.0)))
	blastwave_str = minf(1.0, float(t5.get("blastwave", 0.0)))
	any = (not m.is_empty()) or temper_str > 0.0 or cascade_str > 0.0 or finisher_str > 0.0 or blastwave_str > 0.0 or tanks.size() >= 2
	for i in tanks.size():
		if i < _base_swaps.size():
			tanks[i]["swap_time"] = _base_swaps[i]
	if not any:
		return
	# br_can (Can Opener for Breaker): each tank with br_can bites both shells at its best shell bite x br_can; health stays untouched.
	for i in keys.get("br_can", []):
		var p: Dictionary = tanks[i]
		var best_shell := maxf(float(p["mult_shield"]), float(p["mult_armor"])) * tv(i, "br_can", 1.0)
		p["mult_shield"] = maxf(float(p["mult_shield"]), best_shell)
		p["mult_armor"] = maxf(float(p["mult_armor"]), best_shell)
	if on("cb_fast_swap"):
		var scale := clampf(1.0 - v("cb_fast_swap"), 0.0, 1.0)
		for i in tanks.size():
			tanks[i]["swap_time"] = float(tanks[i]["swap_time"]) * scale
	for i in keys.get("rx_parallel", []):
		var pv := tv(i, "rx_parallel")
		for j in tanks.size():
			if j != i:
				tanks[j]["mult_shield"] = maxf(float(tanks[j]["mult_shield"]), pv)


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


func tk_of(key: String) -> int:
	return int(keys[key][0]) if keys.has(key) else -1


func tv(tank: int, key: String, d := 0.0) -> float:
	var tanks: Array = run.lo["tanks"]
	if tank < 0 or tank >= tanks.size():
		return d
	return float(tanks[tank]["behaviors"].get(key, d))


func fuel_of(tank: int) -> String:
	var tanks: Array = run.lo["tanks"]
	return String(tanks[tank].get("fuel", "")) if tank >= 0 and tank < tanks.size() else ""


func _count(id: String, n := 1) -> void:
	counts[id] = int(counts.get(id, 0)) + n


func _shelled(e: Enemy) -> bool:
	return float(e.pools["shield"]) > 0.0 or float(e.pools["armor"]) > 0.0


func _had_any_shell(e: Enemy) -> bool:
	return float(e.max_pools["shield"]) > 0.0 or float(e.max_pools["armor"]) > 0.0


func _burning_fuels_count(e: Enemy, extra_tank := -1) -> int:
	var seen := {}
	if extra_tank >= 0:
		var ef := fuel_of(extra_tank)
		if ef != "":
			seen[ef] = true
	for k in e.burns:
		if (e.burns[k] as BurnStacks).stack_count > 0:
			var f := fuel_of(int(k))
			if f != "":
				seen[f] = true
	return seen.size()


func _fuel_stacks(e: Enemy, fid: String) -> int:
	var n := 0
	for k in e.burns:
		if fuel_of(int(k)) == fid:
			n += (e.burns[k] as BurnStacks).stack_count
	return n


func _sync_swap_state() -> void:
	if run.player == null or run.player.thrower == null:
		return
	var th = run.player.thrower
	if _active_seen < 0:
		_active_seen = th.active
		_seen_swap = th._last_swap
		return
	if th._last_swap != _seen_swap or th.active != _active_seen:
		var primed := _prime_s
		_seen_swap = th._last_swap
		_active_seen = th.active
		_prime_s = 0.0
		_hold_s = 0.0
		if on("cb_distill"):
			var charge := clampf(primed / maxf(0.2, v("cb_prime_need", 1.4)), 0.0, 1.0)
			if charge > 0.05:
				_distill_pow = charge
				_distill_until = run.clock + v("cb_distill_s", 3.0)
				_distill_tank = th.active
				_count("distill_swap")
		if on("cb_swap_free_s"):
			_swap_free_until = run.clock + v("cb_swap_free_s")
		if on("cb_primed"):
			_primed_until = run.clock + v("cb_primed_s", 2.5)
		var ch_tk := tk_of("rx_chaser")
		if ch_tk >= 0 and th.active == ch_tk and primed >= tv(ch_tk, "rx_chaser_min_s", 1.0):
			_chaser_left = int(tv(ch_tk, "rx_chaser_units", 50.0))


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


func _mark_eats(e: Enemy, tank: int) -> void:
	if has_tank(tank, "br_eats_soft") and _had_any_shell(e):
		e.set_meta("br_eaten_soft", maxf(float(e.get_meta("br_eaten_soft", 0.0)), tv(tank, "br_eats_soft")))


func _pair_mark_mult(e: Enemy, tank: int) -> float:
	var mult := 1.0
	if cascade_str > 0.0 and float(e.get_meta("pair_res_until", -99.0)) >= run.clock:
		var res := int(e.get_meta("pair_res", 0))
		if res > 0:
			mult *= 1.0 + minf(Balance.REACTOR_RES_CAP, Balance.REACTOR_RES_PER * float(res)) * cascade_str
	if float(e.get_meta("pair_mark_until", -99.0)) >= run.clock:
		var mfa := String(e.get_meta("pair_mark_fa", ""))
		var mpid := String(e.get_meta("pair_mark_id", ""))
		var mpw := float(e.get_meta("pair_mark_pow", 1.0))
		var cur_f := fuel_of(tank)
		var mb := 0.15
		match mfa:
			"fuel_lard":
				mb = 0.15
			"fuel_napalm":
				mb = 0.15
			"fuel_thermite":
				mb = 0.12
			"fuel_ion":
				mb = 0.18 + (0.10 if mpid == "plasma_gel" else 0.0)
			"fuel_hooch":
				mb = 0.22 + (0.08 if mpid in ["grease_fire", "spiked"] else 0.0)
			"fuel_rad":
				var rstk := _fuel_stacks(e, "fuel_rad")
				mb = 0.15 + minf(0.55, 0.006 * float(rstk))
				if mpid == "ionized" and cur_f == "fuel_ion":
					mb += minf(0.35, 0.006 * float(rstk))
			"fuel_fryer":
				mb = 0.12 + (0.15 if mpid == "rancid_glow" and cur_f == "fuel_rad" else 0.0)
		mult *= 1.0 + mb * mpw
		if on("cb_follow"):
			mult *= 1.0 + v("cb_follow")
		if finisher_str > 0.0 and cur_f != "" and cur_f != mfa:
			mult *= 1.0 + Balance.COMBO_FINISH_MULT * finisher_str
		var nv := tk_of("rx_never_mult")
		if nv >= 0 and mfa == "fuel_napalm":
			mult *= 1.0 + tv(nv, "rx_never_mult")
	if on("rx_mix_hit") and _burning_fuels_count(e, tank) >= 2:
		mult *= 1.0 + v("rx_mix_hit")
	if on("cb_distill"):
		if run.clock <= _distill_until and tank == _distill_tank:
			mult *= 1.0 + v("cb_distill") * _distill_pow
		elif run.lo["tanks"].size() > 1 and _hold_s > v("cb_stall_after", 4.0) and v("cb_stall") > 0.0:
			mult *= maxf(0.2, 1.0 - v("cb_stall"))
	if on("cb_primed") and run.clock <= _primed_until:
		mult *= 1.0 + v("cb_primed")
	return mult


func _is_contagion_host(e: Enemy, t: float) -> bool:
	if float(e.get_meta("sp_ctg_until", -99.0)) >= t:
		return true
	var lc: float = e.local_clock(t)
	for k in e.burns:
		if (e.burns[k] as BurnStacks).has_flag(lc, BurnStacks.FLAG_PASSED):
			return true
	return false


func _warden_fz_cap() -> float:
	return run.set_rules.v("fz_cap", 0.4) if run.set_rules != null and run.set_rules.on("fz_chill") else 0.4


func _common_mult(e: Enemy, tank := -1) -> float:
	var mult := _temper_mult()
	var now_t: float = float(run.clock)
	if on("br_exo_temper") and now_t <= exo_temper_until:
		mult *= 1.0 + v("br_exo_temper")
	if float(e.get_meta("br_ovl_until", -99.0)) >= now_t:
		mult *= 1.0 + float(e.get_meta("br_ovl_mult", 0.0))
	if float(e.get_meta("dt_scorch_until", -99.0)) >= now_t:
		mult *= 1.0 + float(e.get_meta("dt_scorch_mult", 0.0))
	if on("sp_contagion") and _is_contagion_host(e, now_t):
		mult *= 1.0 + v("sp_contagion")
	if on("wd_chill_mult") and (float(e.get_meta("fz", 0.0)) >= _warden_fz_cap() - 0.01 or (e.stun > 0.0 and float(e.get_meta("fz", 0.0)) > 0.05)):
		mult *= 1.0 + v("wd_chill_mult")
	if on("gt_barrel_mult"):
		var nbf := _burning_fuels_count(e, tank)
		if nbf >= 2:
			mult *= 1.0 + v("gt_barrel_mult") * float(nbf - 1)
	if on("gt_spin_mult") and run.player != null and run.player.thrower != null and run.player.thrower.mech("gatling") > 0.0 and run.player.thrower.firing:
		mult *= 1.0 + v("gt_spin_mult") * clampf(run.player.thrower.held_seconds() / maxf(0.2, v("gt_spin_s", 3.0)), 0.0, 1.0)
	if on("br_sunder") and _shelled(e):
		mult *= 1.0 + v("br_sunder")
	if on("fr_rush") and run.player != null and run.player.thrower != null and run.player.thrower.frenzy_streak >= v("fr_rush_min", 10.0):
		mult *= 1.0 + v("fr_rush")
	if e.has_meta("br_eaten_soft"):
		mult *= 1.0 + float(e.get_meta("br_eaten_soft"))
	mult *= _pair_mark_mult(e, tank)
	return mult


# ======================================================================= per volley
func hit_mult(e: Enemy, tank: int) -> float:
	_sync_swap_state()
	var now_t: float = float(run.clock)
	if on("cb_primed") and now_t - _last_volley_t >= 1.5:
		_primed_until = maxf(_primed_until, now_t + v("cb_primed_s", 2.5))
	if on("fl_flashburn") and now_t - _last_volley_t >= v("fl_pause_need", 0.9):
		_fl_burst_until = maxf(_fl_burst_until, now_t + v("fl_burst_s", 1.05))
		if _fl_snap_t != now_t:
			_fl_snap_t = now_t
			_count("fl_snap")
	_mark_eats(e, tank)
	var mult := _common_mult(e, tank)
	if has_tank(tank, "rx_chaser") and _chaser_left > 0:
		mult *= 1.0 + tv(tank, "rx_chaser")
	if on("fl_flashburn") and now_t <= _fl_burst_until and tank >= 0 and tank < run.lo["tanks"].size():
		var fb_d: Dictionary = run.lo["tanks"][tank]["behaviors"]
		if float(fb_d.get("flashpoint", 0.0)) > 0.0 or float(fb_d.get("go_up", 0.0)) > 0.0:
			mult *= 1.0 + v("fl_flashburn")
	if on("bw_slugger") and run.player != null:
		var d_bw: float = run.player.muzzle_position().distance_to(e.position + e.hit_offset)
		if d_bw <= v("bw_slugger_r", 220.0) + e.radius:
			mult *= 1.0 + v("bw_slugger")
			if not e.boss and now_t - float(e.get_meta("bw_slug_t", -99.0)) >= 3.0:
				e.set_meta("bw_slug_t", now_t)
				e.stun = maxf(e.stun, v("bw_slugger_stun", 0.25))
	return mult


func after_volley(tank: int, hits: Array, units: int) -> void:
	_sync_swap_state()
	if run.player != null and run.player.thrower != null:
		var th = run.player.thrower
		var dt_est := float(units) / maxf(1.0, float(th.flow) * th._flow_mult())
		if tank == th.active:
			_prime_s += dt_est
			_hold_s += dt_est
		_last_volley_t = float(run.clock)
		if has_tank(tank, "rx_chaser") and _chaser_left > 0:
			var used := mini(_chaser_left, units)
			_chaser_left -= used
			th.refill(tank, float(used))
			_count("rx_chaser", used)
	if hits.is_empty():
		return
	if has_tank(tank, "dt_fb_units"):
		_dt_fb_acc += units
		var fb_every := maxi(10, int(tv(tank, "dt_fb_units", 60.0)))
		if _dt_fb_acc >= fb_every:
			_dt_fb_acc %= fb_every
			var prof_fb: Dictionary = run.lo["tanks"][tank]
			var ticks_fb := maxf(1.0, floorf(float(prof_fb["burn"]) / Balance.TICK_INTERVAL))
			_hurl_fireball(tank, float(prof_fb["dmg"]) * ticks_fb * tv(tank, "dt_fb_direct", 30.0), int(tv(tank, "dt_fireball_stacks", 20.0)), null)
	var touched_shell := false
	var touched_chill := false
	var touched_deep_lard := false
	var follow_ext := v("cb_follow_ext", 0.25) if on("cb_follow") else 0.0
	var cur_f := fuel_of(tank)
	for e in hits:
		if e.dead:
			continue
		_mark_eats(e, tank)
		if _shelled(e) or e.shield_event or e.armor_event:
			touched_shell = true
		if on("wd_chill_fuel") and (float(e.get_meta("fz", 0.0)) >= v("wd_chill_min", 0.15) or e.slow >= 0.20 or e.stun > 0.0):
			touched_chill = true
		if has_tank(tank, "st_gush_fuel") and _fuel_stacks(e, "fuel_lard") >= int(tv(tank, "st_gush_min", 100.0)):
			touched_deep_lard = true
		if has_tank(tank, "st_gush_every") and e.burns.has(tank):
			var g_step := maxi(10, int(tv(tank, "st_gush_every", 250.0)))
			var cur_st: int = (e.burns[tank] as BurnStacks).stack_count
			var done_st := int(e.get_meta("st_gush_done", 0))
			if cur_st < done_st * g_step:
				done_st = cur_st / g_step
			var fires := 0
			while cur_st >= (done_st + 1) * g_step and fires < 2:
				done_st += 1
				fires += 1
				_fire_gusher(e, tank)
			e.set_meta("st_gush_done", done_st)
		if follow_ext > 0.0 and float(e.get_meta("pair_mark_until", -99.0)) >= float(run.clock):
			var mfa := String(e.get_meta("pair_mark_fa", ""))
			if cur_f != "" and cur_f != mfa:
				var cap_u: float = float(run.clock) + Balance.PAIR_MARK_DUR * (1.0 + v("cb_mark_dur")) * 2.0
				e.set_meta("pair_mark_until", minf(cap_u, float(e.get_meta("pair_mark_until")) + follow_ext))
	if run.player != null:
		var refund := 0.0
		if touched_shell and on("br_shell_fuel"):
			refund = maxf(refund, v("br_shell_fuel"))
		if touched_chill and on("wd_chill_fuel"):
			refund = maxf(refund, v("wd_chill_fuel"))
		if touched_deep_lard and has_tank(tank, "st_gush_fuel"):
			refund = maxf(refund, tv(tank, "st_gush_fuel"))
		if on("br_forge_fuel") and run.clock <= forge_until:
			refund = maxf(refund, v("br_forge_fuel"))
		if on("cb_swap_free") and run.clock <= _swap_free_until:
			refund = maxf(refund, v("cb_swap_free"))
			if on("cb_swap_cool"):
				var thc = run.player.thrower
				thc.heat = maxf(0.0, thc.heat - float(run.lo["tanks"][tank]["heat"]) * float(units) * v("cb_swap_cool"))
		refund = minf(0.8, refund)
		if refund > 0.0:
			run.player.thrower.refill(tank, units * refund)
			_count("shell_fuel")


# ======================================================================= per burn tick
func tick_enemy_mult(e: Enemy, key: int, _t: float) -> float:
	_sync_swap_state()
	_mark_eats(e, key)
	return _common_mult(e, key)


func tick_mults(e: Enemy, key: int, mults: Dictionary, t: float) -> void:
	_mark_eats(e, key)
	if on("sp_contagion_bite") and _is_contagion_host(e, t):
		mults["shield"] = maxf(float(mults["shield"]), v("sp_contagion_bite"))
		mults["armor"] = maxf(float(mults["armor"]), v("sp_contagion_bite"))
	if on("wd_chill_bite") and (float(e.get_meta("fz", 0.0)) >= _warden_fz_cap() - 0.01 or (e.stun > 0.0 and float(e.get_meta("fz", 0.0)) > 0.05)):
		mults["shield"] = maxf(float(mults["shield"]), v("wd_chill_bite"))
		mults["armor"] = maxf(float(mults["armor"]), v("wd_chill_bite"))
	if float(e.get_meta("pair_mark_until", -99.0)) >= t:
		var mfa := String(e.get_meta("pair_mark_fa", ""))
		var mpid := String(e.get_meta("pair_mark_id", ""))
		var mpw := float(e.get_meta("pair_mark_pow", 1.0))
		var mka := int(e.get_meta("pair_mark_ka", -1))
		var cur_f := fuel_of(key)
		match mfa:
			"fuel_thermite":
				var floor_a := 1.25 if mpid in ["basting", "hot_core"] else 1.0
				mults["armor"] = maxf(float(mults["armor"]), floor_a) * (1.0 + 0.25 * mpw)
				mults["shield"] = float(mults["shield"]) * (1.0 + 0.15 * mpw)
				if mpid == "quench":
					mults["armor"] = float(mults["armor"]) * (1.0 + 0.20 * mpw)
					mults["health"] = float(mults["health"]) * (1.0 + 0.20 * mpw)
			"fuel_ion":
				mults["shield"] = maxf(float(mults["shield"]), 1.0) * (1.0 + 0.25 * mpw)
			"fuel_fryer":
				var h_boost := 0.35 + (0.20 if mpid in ["deep_baste", "glaze"] else 0.0)
				mults["health"] = float(mults["health"]) * (1.0 + h_boost * mpw)
				if mpid == "temper_oil":
					mults["armor"] = maxf(float(mults["armor"]), 1.0)
		var td := tk_of("rx_tender")
		if td >= 0 and (mfa == "fuel_fryer" or String(e.get_meta("pair_mark_fb", "")) == "fuel_fryer"):
			var tb := 1.0 + tv(td, "rx_tender")
			mults["shield"] = maxf(float(mults["shield"]), 1.0) * tb
			mults["armor"] = maxf(float(mults["armor"]), 1.0) * tb
		if finisher_str > 0.0 and cur_f != "" and cur_f != mfa and mka >= 0 and mka < run.lo["tanks"].size():
			var pm: Dictionary = run.lo["tanks"][mka]
			for p in ["shield", "armor", "health"]:
				var share_floor := float(pm["mult_" + String(p)]) * minf(1.0, finisher_str)
				mults[p] = maxf(float(mults[p]), share_floor)


func enemy_tick(e: Enemy, t: float) -> void:
	if on("wd_freeze_fuel") and e.stun > 0.0 and float(e.get_meta("fz", 0.0)) >= _warden_fz_cap() - 0.01 and t - float(e.get_meta("wd_frz_t", -99.0)) >= 4.0:
		e.set_meta("wd_frz_t", t)
		if run.player != null and run.player.thrower != null:
			run.player.thrower.refill(run.player.thrower.active, v("wd_freeze_fuel"))
			_count("wd_freeze_fuel")
	if on("sp_contagion_hop") and _is_contagion_host(e, t) and t - float(e.get_meta("sp_hop_t", -99.0)) >= 1.0:
		e.set_meta("sp_hop_t", t)
		var lc_sp: float = e.local_clock(t)
		var hop_sh := minf(1.0, v("sp_contagion_hop"))
		var hop_r := v("sp_contagion_r", 160.0)
		var hop_n := int(v("sp_contagion_n", 4.0))
		var moved_sp := 0
		for k_sp in e.burns:
			var lots_sp: Array = (e.burns[k_sp] as BurnStacks).sample(hop_sh, lc_sp, BurnStacks.FLAG_CONTAGION)
			if lots_sp.is_empty():
				continue
			for o_sp in run.effects._nearest(e.position, hop_n, hop_r, {e: true}):
				var onow_sp: float = o_sp.local_clock(t)
				o_sp.set_meta("sp_ctg_until", t + 3.0)
				for lot_sp in lots_sp:
					BurnStacks.src = BurnStacks.SRC_EXOTIC
					o_sp.add_stacks(int(k_sp), float(lot_sp[1]), int(lot_sp[2]), onow_sp + float(lot_sp[0]), -1.0, int(lot_sp[3]) | BurnStacks.FLAG_PASSED | BurnStacks.FLAG_CONTAGION)
					moved_sp += int(lot_sp[2])
		if moved_sp > 0:
			_count("contagion_hop", moved_sp)
			if run.set_rules != null and run.set_rules.v("pk_fuel") > 0.0 and run.player != null:
				run.player.thrower.refill(run.player.thrower.active, float(moved_sp) * run.set_rules.v("pk_fuel"))
	if blastwave_str > 0.0 and run.player != null and run.player.thrower != null and run.player.thrower.mech("boom_half") > 0.0:
		if not e.has_meta("dt_bw_half") and float(e.pools["health"]) <= float(e.max_pools["health"]) * 0.5:
			e.set_meta("dt_bw_half", true)
			_trigger_blastwave(e, e.position + e.hit_offset, 0.5)
	if float(e.get_meta("pair_mark_until", -99.0)) >= t:
		var mfa := String(e.get_meta("pair_mark_fa", ""))
		var mpid := String(e.get_meta("pair_mark_id", ""))
		var mpw := float(e.get_meta("pair_mark_pow", 1.0))
		var lc := e.local_clock(t)
		var min_exp := lc + Balance.TICK_INTERVAL * 2.0
		if mfa == "fuel_lard" or mpid in ["tar", "grease_trap"]:
			var base_sl := 0.30 if mpid in ["tar", "grease_trap"] else 0.22
			if tk_of("rx_slick_fuel") >= 0 and mfa == "fuel_lard":
				base_sl += 0.12
			e.slow = maxf(e.slow, minf(0.50, base_sl * minf(1.6, mpw)))
		if mpid == "marrow" and _fuel_stacks(e, "fuel_lard") > 0:
			for k in e.burns:
				if fuel_of(int(k)) == "fuel_rad":
					(e.burns[k] as BurnStacks).hold_floor(lc, min_exp)
		if mpid == "weld" and _fuel_stacks(e, "fuel_napalm") > 0:
			for k in e.burns:
				if fuel_of(int(k)) == "fuel_thermite":
					(e.burns[k] as BurnStacks).hold_floor(lc, min_exp)
		if mpid == "hot_core":
			for k in e.burns:
				if fuel_of(int(k)) == "fuel_rad":
					(e.burns[k] as BurnStacks).age_all(Balance.TICK_INTERVAL * 0.5)
		if tk_of("rx_never_hold") >= 0 and mfa == "fuel_napalm":
			for k in e.burns:
				(e.burns[k] as BurnStacks).hold_floor(lc, min_exp)
		var ra := tk_of("rx_rad_age")
		if ra >= 0 and mfa == "fuel_rad":
			for k in e.burns:
				(e.burns[k] as BurnStacks).age_all(Balance.TICK_INTERVAL * tv(ra, "rx_rad_age"))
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


# ======================================================================= the 42-cell two-fuel pair grid
func pair_landed(e: Enemy, kb: int) -> void:
	if _pair_busy or e.dead or Balance.TUNE_REACTIONS <= 0.0:
		return
	var fb := fuel_of(kb)
	if fb == "":
		return
	_sync_swap_state()
	var changed := e.last_fuel != "" and e.last_fuel != fb
	e.last_fuel = fb
	if not changed:
		return
	var burning := {}
	for k in e.burns:
		var ik := int(k)
		var f := fuel_of(ik)
		if f != "" and f != fb and (e.burns[k] as BurnStacks).stack_count > 0:
			burning[f] = ik
	if burning.is_empty():
		return
	_pair_busy = true
	var lc := e.local_clock(run.clock)
	var cd_scale := v("rx_cd", 1.0) if on("rx_cd") else 1.0
	if on("rx_chamber_cd") and run.player != null and run.player.thrower != null:
		var th0 = run.player.thrower
		if th0._clock - th0._last_swap <= v("rx_chamber_s", 2.5):
			cd_scale *= v("rx_chamber_cd", 0.5)
	var is_gat: bool = run.player != null and run.player.thrower != null and run.player.thrower.mech("gatling") > 0.0
	for fa_var in burning:
		var fa := String(fa_var)
		var ka: int = int(burning[fa])
		var pk := fa + ">" + fb
		if not PAIRS_42.has(pk):
			continue
		var info: Dictionary = PAIRS_42[pk]
		var pid := String(info["id"])
		var fx_kind := String(info["fx"])
		var cd_key := "pair_gat" if is_gat else (pid if on("rx_pair_cd") else ("pfa_" + fa))
		var wait := Balance.PAIR_CD * cd_scale
		if is_gat:
			wait = maxf(wait, v("rx_gat_cd", 0.8))
		if fb == "fuel_lard":
			wait = maxf(wait, 0.5)
		if run.clock - float(e.react_t.get(cd_key, -99.0)) < wait:
			continue
		e.react_t[cd_key] = run.clock
		e.react_t[pid] = run.clock
		var pop_pow := _calc_pop_pow(e, ka, kb)
		var mark_pow := _calc_mark_pow(e, ka, kb)
		_apply_pair_mark(e, fa, fb, ka, kb, pid, mark_pow, lc, true)
		_apply_pair_pop(e, fa, fb, ka, kb, pid, fx_kind, pop_pow, lc)
		_on_pair_went(e, fa, fb, ka, kb, pid, fx_kind, pop_pow, mark_pow)
	_pair_busy = false


func _calc_pop_pow(_e: Enemy, ka: int, kb: int) -> float:
	var tanks: Array = run.lo["tanks"]
	var ra := float(tanks[ka].get("react", 1.0)) if ka >= 0 and ka < tanks.size() else 1.0
	var rb := float(tanks[kb].get("react", 1.0)) if kb >= 0 and kb < tanks.size() else 1.0
	var pw := Balance.TUNE_REACTIONS * maxf(ra, rb)
	pw *= 1.0 + v("rx_pop_mult")
	if on("rx_catalytic"):
		pw *= 1.0 + v("rx_catalytic")
	if on("rx_chamber_pop") and run.player != null and run.player.thrower != null:
		var th = run.player.thrower
		if th._clock - th._last_swap <= v("rx_chamber_s", 2.5):
			pw *= 1.0 + v("rx_chamber_pop")
	var fp := maxf(tv(ka, "rx_fuel_pair"), tv(kb, "rx_fuel_pair"))
	if fp > 0.0:
		pw *= 1.0 + fp
	return pw


func _calc_mark_pow(e: Enemy, ka: int, kb: int) -> float:
	var pw := Balance.TUNE_REACTIONS * (1.0 + v("cb_mark_pow"))
	if on("cb_primer") and e.burns.has(ka):
		var st_a: int = (e.burns[ka] as BurnStacks).stack_count
		var p_frac := clampf(float(st_a) / maxf(1.0, v("cb_primer_n", 50.0)), 0.0, 1.0)
		pw *= 1.0 + v("cb_primer") * p_frac
	var fp := maxf(tv(ka, "rx_fuel_pair"), tv(kb, "rx_fuel_pair"))
	if fp > 0.0:
		pw *= 1.0 + fp
	return pw


func _apply_pair_mark(e: Enemy, fa: String, fb: String, ka: int, kb: int, pid: String, mark_pow: float, lc: float, allow_spread: bool) -> void:
	var dur := Balance.PAIR_MARK_DUR * (1.0 + v("cb_mark_dur"))
	if fa in ["fuel_napalm", "fuel_rad"] or pid in ["slag_coat", "tallow_shield", "fallout_gel", "glaze"]:
		dur += 1.5
	var old_until := float(e.get_meta("pair_mark_until", -99.0))
	var old_pow := float(e.get_meta("pair_mark_pow", 0.0))
	if old_until > run.clock + 1.0 and old_pow > mark_pow * 1.25:
		e.set_meta("pair_mark_until", maxf(old_until, run.clock + dur))
	else:
		e.set_meta("pair_mark_fa", fa)
		e.set_meta("pair_mark_fb", fb)
		e.set_meta("pair_mark_id", pid)
		e.set_meta("pair_mark_ka", ka)
		e.set_meta("pair_mark_pow", mark_pow)
		e.set_meta("pair_mark_dur", dur)
		e.set_meta("pair_mark_until", run.clock + dur)
	if not run.sim:
		e.sync_mark_clock(run.clock)
		e._update_visuals(0.0)
	if fa == "fuel_napalm" or pid in ["tar", "sterno"]:
		var ext_s := (1.2 if pid == "sterno" else 0.75) * minf(2.5, mark_pow)
		for k in e.burns:
			(e.burns[k] as BurnStacks).extend(lc, ext_s)
	if fa == "fuel_rad" and kb >= 0:
		e.fallout[kb] = run.clock + dur
	_count("mark")
	if allow_spread and on("cb_mark_spread"):
		var sr := v("cb_mark_spread")
		var sm := v("cb_mark_spread_mult", 0.75)
		var c: Vector2 = e.position + e.hit_offset
		for o in run.enemies:
			if o.dead or o == e or o.is_dead():
				continue
			if c.distance_to(o.position + o.hit_offset) <= sr + o.radius:
				_apply_pair_mark(o, fa, fb, ka, kb, pid, mark_pow * sm, o.local_clock(run.clock), false)
				run.reaction_link(e, o, "spatter", ka, pid, fa)


func _pair_fire_ref(e: Enemy, ka: int, kb: int, lc: float, pid: String) -> float:
	var left := 0.0
	if e.burns.has(ka):
		var ba: BurnStacks = e.burns[ka]
		left = ba.remaining_damage(lc)
		if (fuel_of(ka) == "fuel_rad" or pid in ["dirty_flash", "meltdown_core", "isotope_arc"]) and ba.damage_sum > 0.0:
			var ab: Dictionary = run.lo["tanks"][ka]["behaviors"]
			var ar := float(ab.get("age_bonus", 0.12))
			var ac := float(ab.get("age_cap", 0.8))
			left *= ba.aged_damage(lc, ar, ac) / maxf(0.0001, ba.damage_sum)
	if kb >= 0 and kb < run.lo["tanks"].size():
		var pb: Dictionary = run.lo["tanks"][kb]
		var floor_fire := float(pb["dmg"]) * maxf(4.0, float(pb["burn"]) / Balance.TICK_INTERVAL) * 4.0
		left = maxf(left, floor_fire)
	return left


func _deal_pop_dmg(target: Enemy, raw: float, kb: int, mult_override := {}) -> void:
	if raw <= 0.0 or target.dead or kb < 0 or kb >= run.lo["tanks"].size():
		return
	var pb: Dictionary = run.lo["tanks"][kb]
	var mults := {"health": float(pb["mult_health"]), "shield": float(pb["mult_shield"]), "armor": float(pb["mult_armor"])}
	for k in mult_override:
		mults[k] = maxf(float(mults[k]), float(mult_override[k]))
	var td := tk_of("rx_tender")
	if td >= 0 and (fuel_of(kb) == "fuel_fryer" or (float(target.get_meta("pair_mark_until", -99.0)) >= run.clock and (String(target.get_meta("pair_mark_fa", "")) == "fuel_fryer" or String(target.get_meta("pair_mark_fb", "")) == "fuel_fryer"))):
		var tb := 1.0 + tv(td, "rx_tender")
		mults["shield"] = maxf(float(mults["shield"]), tb)
		mults["armor"] = maxf(float(mults["armor"]), tb)
	Enemy.src = "reaction"
	Enemy.fuel = String(pb.get("fuel", ""))
	target.apply_burn(raw, mults)
	target.last_damage = run.clock


func _apply_pair_pop(e: Enemy, _fa: String, fb: String, ka: int, kb: int, pid: String, _fx_kind: String, pop_pow: float, lc: float) -> void:
	var ref := _pair_fire_ref(e, ka, kb, lc, pid)
	var base_pop := ref * Balance.PAIR_POP_BASE * pop_pow
	var c: Vector2 = e.position + e.hit_offset
	match fb:
		"fuel_lard":
			# Pop: Spatter — splash damage + copies un-passed burning stacks to nearest neighbours
			_deal_pop_dmg(e, base_pop * 0.75, kb)
			var n_tgt := 3 if pid in ["grease_trap", "grease_fire"] else (2 if pid in ["short_fat", "tallow_shield", "deep_baste"] else 1)
			var share := minf(0.45, (0.24 if pid == "deep_baste" else 0.16) * pop_pow)
			if e.burns.has(ka):
				var lots: Array = (e.burns[ka] as BurnStacks).sample(share, lc, BurnStacks.FLAG_PASSED)
				for o in run.effects._nearest(e.position, n_tgt, Balance.SPATTER_REACH, {e: true}):
					var onow: float = o.local_clock(run.clock)
					for lot in lots:
						BurnStacks.src = BurnStacks.SRC_REACTION
						o.add_stacks(ka, float(lot[1]), int(lot[2]), onow + float(lot[0]), -1.0, int(lot[3]) | BurnStacks.FLAG_PASSED)
					if pid == "short_fat":
						o.stun = maxf(o.stun, 0.25 * (0.5 if o.boss else 1.0))
					run.reaction_link(e, o, "spatter", kb, pid, _fa)
		"fuel_napalm":
			# Pop: Flare — wide gel eruption on e and nearby mutants
			var r_nap := 150.0 if pid == "plasma_gel" else 110.0
			var m_nap := 1.25 if pid in ["sterno", "glaze"] else 1.0
			var ov_nap := {"armor": 2.0} if pid == "slag_coat" else {}
			_deal_pop_dmg(e, base_pop * m_nap, kb, ov_nap)
			for o in run.enemies:
				if not o.dead and o != e and c.distance_to(o.position + o.hit_offset) <= r_nap + o.radius:
					_deal_pop_dmg(o, base_pop * 0.65 * m_nap, kb, ov_nap)
			if pid == "fallout_gel":
				for k in e.burns:
					(e.burns[k] as BurnStacks).age_all(1.0)
		"fuel_thermite":
			# Pop: Slag Blast — armor-biting pop + capped armor/shield shave
			var m_th := 1.25 if pid in ["sear", "blowtorch", "temper_oil"] else 1.0
			_deal_pop_dmg(e, base_pop * 1.15 * m_th, kb, {"armor": 2.0, "shield": 1.2})
			for o in run.enemies:
				if not o.dead and o != e and c.distance_to(o.position + o.hit_offset) <= 100.0 + o.radius:
					_deal_pop_dmg(o, base_pop * 0.6 * m_th, kb, {"armor": 2.0})
			var shred_sh := minf(0.45, (0.12 if pid == "arc_weld" else 0.06) * pop_pow)
			var cap_cut := ref * 3.0 * pop_pow
			var cut_a := minf(cap_cut, float(e.pools["armor"]) * shred_sh)
			if cut_a > 0.0:
				e.lab_cut("armor", float(e.pools["armor"]) - cut_a, "reaction")
			if pid in ["arc_weld", "blowtorch"]:
				var cut_s := minf(cap_cut, float(e.pools["shield"]) * shred_sh)
				if cut_s > 0.0:
					e.lab_cut("shield", float(e.pools["shield"]) - cut_s, "reaction")
		"fuel_ion":
			# Pop: Arc Jolt — stun + shield-first pop + arc to neighbour
			var ov_ion := {"shield": 2.5 if pid == "ball_lightning" else 2.0}
			_deal_pop_dmg(e, base_pop * 1.05, kb, ov_ion)
			if run.clock - float(e.react_t.get("pair_jolt_s", -99.0)) >= Balance.JOLT_CD:
				e.react_t["pair_jolt_s"] = run.clock
				e.stun = maxf(e.stun, minf(1.2, 0.45 * minf(2.0, pop_pow)) * (0.5 if e.boss else 1.0))
			if pid == "thermal_shock":
				var sh_ts := minf(0.25, 0.08 * pop_pow)
				var cap_ts := ref * 2.0 * pop_pow
				var cs := minf(cap_ts, float(e.pools["shield"]) * sh_ts)
				var ca := minf(cap_ts, float(e.pools["armor"]) * sh_ts)
				if cs > 0.0:
					e.lab_cut("shield", float(e.pools["shield"]) - cs, "reaction")
				if ca > 0.0:
					e.lab_cut("armor", float(e.pools["armor"]) - ca, "reaction")
			elif pid in ["live_wire", "arc_flash", "ball_lightning", "spitting_oil"]:
				var r_ion := 170.0 if pid == "live_wire" else 130.0
				for o in run.enemies:
					if o.dead or o == e or c.distance_to(o.position + o.hit_offset) > r_ion + o.radius:
						continue
					if pid == "live_wire" and _fuel_stacks(o, "fuel_lard") <= 0 and float(o.get_meta("pair_mark_until", -99.0)) < run.clock:
						continue
					_deal_pop_dmg(o, base_pop * 0.7, kb, ov_ion)
					run.reaction_link(e, o, "arc", kb, pid, _fa)
					if run.clock - float(o.react_t.get("pair_jolt_s", -99.0)) >= Balance.JOLT_CD:
						o.react_t["pair_jolt_s"] = run.clock
						o.stun = maxf(o.stun, 0.35 * (0.5 if o.boss else 1.0))
			else:
				for o2 in run.effects._nearest(e.position, 1, 170.0, {e: true}):
					_deal_pop_dmg(o2, base_pop * 0.6, kb, ov_ion)
					run.reaction_link(e, o2, "arc", kb, pid, _fa)
		"fuel_hooch":
			# Pop: Flashover — explosive AoE detonation around e
			var r_ho := 150.0 if pid in ["chip_pan", "vapour_arc", "breaching_charge"] else 125.0
			var m_ho := 1.35 if pid in ["chip_pan", "dirty_flash"] else 1.2
			_deal_pop_dmg(e, base_pop * m_ho, kb)
			for o in run.enemies:
				if o.dead or o == e or c.distance_to(o.position + o.hit_offset) > r_ho + o.radius:
					continue
				var n_mult := 1.0 if (pid == "flambe" and _fuel_stacks(o, "fuel_fryer") > 0) else 0.75
				_deal_pop_dmg(o, base_pop * m_ho * n_mult, kb)
				if pid in ["vapour_arc", "flambe"]:
					run.reaction_link(e, o, "arc" if pid == "vapour_arc" else "flambe", kb, pid, _fa)
				if pid == "vapour_arc" and run.clock - float(o.react_t.get("pair_jolt_s", -99.0)) >= Balance.JOLT_CD:
					o.react_t["pair_jolt_s"] = run.clock
					o.stun = maxf(o.stun, 0.35 * (0.5 if o.boss else 1.0))
			if pid == "breaching_charge":
				var cut_bc := minf(ref * 2.5 * pop_pow, float(e.pools["armor"]) * minf(0.25, 0.09 * pop_pow))
				if cut_bc > 0.0:
					e.lab_cut("armor", float(e.pools["armor"]) - cut_bc, "reaction")
			if pid == "inferno" and e.burns.has(ka):
				var lots_i: Array = (e.burns[ka] as BurnStacks).sample(minf(0.45, 0.20 * pop_pow), lc, BurnStacks.FLAG_PASSED)
				for o_i in run.effects._nearest(e.position, 3, Balance.SPATTER_REACH, {e: true}):
					var inow: float = o_i.local_clock(run.clock)
					for lot_i in lots_i:
						BurnStacks.src = BurnStacks.SRC_REACTION
						o_i.add_stacks(ka, float(lot_i[1]), int(lot_i[2]), inow + float(lot_i[0]), -1.0, int(lot_i[3]) | BurnStacks.FLAG_PASSED)
					run.reaction_link(e, o_i, "inferno", kb, pid, _fa)
		"fuel_rad":
			# Pop: Fallout Pulse — jumps stack age forward + radioactive pulse
			var age_jump := (3.0 if pid == "spiked" else (2.5 if pid == "rancid_glow" else 1.5)) * minf(2.5, pop_pow)
			for k in e.burns:
				(e.burns[k] as BurnStacks).age_all(age_jump)
			_deal_pop_dmg(e, base_pop, kb)
			for o in run.enemies:
				if not o.dead and o != e and c.distance_to(o.position + o.hit_offset) <= 115.0 + o.radius:
					_deal_pop_dmg(o, base_pop * 0.6, kb)
			if pid in ["hot_smoke", "isotope_arc"] and kb >= 0 and kb < run.lo["tanks"].size():
				var pb_r: Dictionary = run.lo["tanks"][kb]
				var st_r := maxi(2, int(round(3.0 * pop_pow)))
				for o_r in run.effects._nearest(e.position, 2 if pid == "hot_smoke" else 1, 170.0, {e: true}):
					var rnow: float = o_r.local_clock(run.clock)
					BurnStacks.src = BurnStacks.SRC_REACTION
					o_r.add_stacks(kb, float(pb_r["dmg"]), st_r, rnow + float(pb_r["burn"]), rnow - 2.0, BurnStacks.FLAG_PASSED)
					run.reaction_link(e, o_r, "arc" if pid == "isotope_arc" else "spatter", kb, pid, _fa)
		"fuel_fryer":
			# Pop: Boil-Over — hot oil pop + splashes stacks & stagger around e
			var m_fr := 1.25 if pid == "flash_fry" else 1.05
			_deal_pop_dmg(e, base_pop * m_fr, kb, {"health": float(run.lo["tanks"][kb]["mult_health"]) * 1.35})
			if pid == "baked_in":
				for k in e.burns:
					(e.burns[k] as BurnStacks).age_all(4.0)
			if pid == "double_dip" and kb >= 0 and kb < run.lo["tanks"].size():
				var pb_dd: Dictionary = run.lo["tanks"][kb]
				var bonus_st := clampi(int(round(float(_fuel_stacks(e, "fuel_lard")) * 0.25)), 2, 25)
				BurnStacks.src = BurnStacks.SRC_REACTION
				e.add_stacks(kb, float(pb_dd["dmg"]), bonus_st, lc + float(pb_dd["burn"]), lc, BurnStacks.FLAG_PASSED)
			var splash_tk := ka if pid == "boil_over" else kb
			if splash_tk >= 0 and splash_tk < run.lo["tanks"].size():
				var ps: Dictionary = run.lo["tanks"][splash_tk]
				var st_f := clampi(int(round(3.0 * pop_pow)), 1, 20)
				var r_fr := 130.0 if pid in ["boil_over", "flash_fry", "arc_fry"] else 110.0
				var linked_fr := 0
				for o_f in run.enemies:
					if o_f.dead or o_f == e or c.distance_to(o_f.position + o_f.hit_offset) > r_fr + o_f.radius:
						continue
					var fnow: float = o_f.local_clock(run.clock)
					BurnStacks.src = BurnStacks.SRC_REACTION
					o_f.add_stacks(splash_tk, float(ps["dmg"]), st_f, fnow + float(ps["burn"]), fnow, BurnStacks.FLAG_PASSED)
					if linked_fr < 4:
						run.reaction_link(e, o_f, "oil", kb, pid, _fa)
						linked_fr += 1
					if pid in ["boil_over", "flash_fry", "arc_fry"] and run.clock - float(o_f.react_t.get("pair_jolt_s", -99.0)) >= Balance.JOLT_CD:
						o_f.react_t["pair_jolt_s"] = run.clock
						o_f.stun = maxf(o_f.stun, 0.25 * (0.5 if o_f.boss else 1.0))
	var sm := tk_of("rx_smelt_shred")
	if sm >= 0 and (_fa == "fuel_thermite" or fb == "fuel_thermite"):
		var sh_sm := tv(sm, "rx_smelt_shred") * (0.35 if e.boss else 1.0)
		if float(e.pools["armor"]) > 0.0:
			var ca2 := minf(ref * 3.0 * pop_pow, float(e.pools["armor"]) * sh_sm)
			e.lab_cut("armor", float(e.pools["armor"]) - ca2, "reaction")


func _on_pair_went(e: Enemy, fa: String, fb: String, ka: int, kb: int, pid: String, fx_kind: String, pop_pow: float, _mark_pow: float) -> void:
	if run.reactions != null:
		run.reactions.counts[pid] = int(run.reactions.counts.get(pid, 0)) + 1
	_count(pid)
	_count("pop")
	if cascade_str > 0.0:
		var cur_res := int(e.get_meta("pair_res", 0)) if float(e.get_meta("pair_res_until", -99.0)) >= run.clock else 0
		e.set_meta("pair_res", mini(12, cur_res + 1))
		e.set_meta("pair_res_until", run.clock + Balance.REACTOR_RES_S)
	var info: Dictionary = PAIRS_42.get(fa + ">" + fb, {})
	run.reaction_fx(e, fx_kind, kb, pid, String(info.get("name", pid.to_upper() + "!")), String(info.get("says", "")), fa, ka)
	if not _pair_chaining:
		_give_pop_sustain(fa, fb)
		if on("rx_chain"):
			_chain_pair_pop(e, fa, fb, ka, kb, pid, fx_kind, pop_pow)


func _give_pop_sustain(fa: String, fb: String) -> void:
	if run.player == null or run.player.thrower == null:
		return
	var th = run.player.thrower
	var sec := int(floorf(run.clock))
	if sec != _pop_fuel_sec:
		_pop_fuel_sec = sec
		_pop_fuel_given = 0.0
		_pop_cool_given = 0.0
	var give := v("rx_pop_fuel")
	if tk_of("rx_slick_fuel") >= 0 and (fa == "fuel_lard" or fb == "fuel_lard"):
		give += tv(tk_of("rx_slick_fuel"), "rx_slick_fuel")
	if tk_of("rx_smelt_fuel") >= 0 and (fa == "fuel_thermite" or fb == "fuel_thermite"):
		give += tv(tk_of("rx_smelt_fuel"), "rx_smelt_fuel")
	var cap_s := v("rx_pop_fuel_cap", 80.0)
	if give > 0.0 and _pop_fuel_given < cap_s:
		var amt := minf(give, cap_s - _pop_fuel_given)
		_pop_fuel_given += amt
		if th.mech("gatling") > 0.0:
			var share := amt / maxf(1.0, float(th.tanks.size()))
			for i in th.tanks.size():
				th.refill(i, share)
		else:
			th.refill(th.active, amt)
		_count("rx_pop_fuel")
	if on("rx_pop_cool"):
		var cool_cap := v("rx_pop_cool_cap", 0.15)
		if _pop_cool_given < cool_cap:
			var c_amt := minf(v("rx_pop_cool"), cool_cap - _pop_cool_given)
			_pop_cool_given += c_amt
			th.heat = maxf(0.0, th.heat - th.heat_cap * c_amt)


func _chain_pair_pop(e: Enemy, fa: String, fb: String, ka: int, kb: int, pid: String, fx_kind: String, pop_pow: float) -> void:
	_pair_chaining = true
	var n_left := int(v("rx_chain"))
	var reach := v("rx_chain_r", 180.0)
	var mult := v("rx_chain_mult", 0.75)
	var hit_any := 0
	for n in run.effects._nearest(e.position, 12, reach, {e: true}):
		if n_left <= 0:
			break
		if n.dead or n.is_dead() or n.stack_count() <= 0:
			continue
		if run.clock - float(n.react_t.get("rx_chain_t", -99.0)) < Balance.PAIR_CD * 0.5:
			continue
		n.react_t["rx_chain_t"] = run.clock
		var nlc: float = n.local_clock(run.clock)
		_apply_pair_pop(n, fa, fb, ka, kb, pid, fx_kind, pop_pow * mult, nlc)
		if cascade_str > 0.0:
			var nr := int(n.get_meta("pair_res", 0)) if float(n.get_meta("pair_res_until", -99.0)) >= run.clock else 0
			n.set_meta("pair_res", mini(12, nr + 1))
			n.set_meta("pair_res_until", run.clock + Balance.REACTOR_RES_S)
		var cinfo: Dictionary = PAIRS_42.get(fa + ">" + fb, {})
		run.reaction_link(e, n, "arc", kb, pid, fa)
		run.reaction_fx(n, fx_kind, kb, pid, String(cinfo.get("name", pid.to_upper() + "!")), String(cinfo.get("says", "")), fa, ka)
		_count("rx_chain")
		hit_any += 1
		n_left -= 1
	if hit_any == 0 and (cascade_str > 0.0 or on("rx_rebound")) and not e.dead and not e.is_dead():
		_apply_pair_pop(e, fa, fb, ka, kb, pid, fx_kind, pop_pow * 0.5, e.local_clock(run.clock))
		_count("rx_rebound")
	_pair_chaining = false


# ======================================================================= shell events & kills
func rule_events(e: Enemy) -> void:
	if e.shield_event:
		shell_broke(e, "shield", 0)
	if e.armor_event:
		shell_broke(e, "armor", 0)


func before_kill(e: Enemy) -> void:
	# If a mutant's shell broke on the same tick that killed it, flush all shell/map rule events before it leaves `enemies`.
	run._rule_events(e)


func shell_broke(e: Enemy, pool: String, depth := 0) -> void:
	e.set_meta("br_cracked", true)
	if temper_str > 0.0:
		add_temper(3.0 if e.elite else 1.0)
	if on("br_forge_s"):
		forge_until = minf(run.clock + v("br_forge_max", 8.0), maxf(forge_until, run.clock) + v("br_forge_s"))
	if on("br_exo_temper_s"):
		exo_temper_until = run.clock + v("br_exo_temper_s")
	if depth == 0:
		if on("br_break_fuel") and run.player != null:
			var th = run.player.thrower
			th.refill(th.active, v("br_break_fuel") * (3.0 if e.elite else 1.0))
			_count("break_fuel")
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


func _fire_gusher(e: Enemy, tank: int) -> void:
	if not e.burns.has(tank):
		return
	var bs: BurnStacks = e.burns[tank]
	var lc: float = e.local_clock(float(run.clock))
	var scale_cap := minf(1.0, 1200.0 / maxf(1.0, float(bs.stack_count)))
	var raw: float = bs.remaining_damage(lc) * scale_cap * tv(tank, "st_gush_mult", 0.45)
	if raw <= 0.0:
		return
	var r := tv(tank, "st_gush_r", 180.0)
	var fname := fuel_of(tank)
	var unit_m := {"health": 1.0, "shield": 1.0, "armor": 1.0}
	var c: Vector2 = e.position + e.hit_offset
	for o in run.enemies:
		if o.dead or o.is_dead():
			continue
		if o == e or c.distance_to(o.position + o.hit_offset) <= r + o.radius:
			Enemy.src = "exotic"
			Enemy.fuel = fname
			o.apply_burn(raw, unit_m)
			o.last_damage = run.clock
	_count("gusher")


func _trigger_blastwave(e: Enemy, center: Vector2, scale_sh: float) -> void:
	var w: float = float(e.max_pools["health"]) + float(e.max_pools["shield"]) + float(e.max_pools["armor"])
	var raw: float = w * Balance.BLASTWAVE_MULT * scale_sh * blastwave_str
	var reach := 180.0
	if run.player != null and run.player.thrower != null:
		reach = maxf(150.0, run.player.thrower.mech("boom_r", 180.0))
	var tk: int = int(run.player.thrower.active) if run.player != null and run.player.thrower != null else 0
	var fname := fuel_of(tk)
	var unit_m := {"health": 1.0, "shield": 1.0, "armor": 1.0}
	var scorch_m: float = Balance.BLASTWAVE_SCORCH * blastwave_str
	var scorch_u: float = float(run.clock) + Balance.BLASTWAVE_S
	for o in run.enemies:
		if o.dead or o == e or o.is_dead():
			continue
		if center.distance_to(o.position + o.hit_offset) <= reach + o.radius:
			if raw > 0.0:
				Enemy.src = "set"
				Enemy.fuel = fname
				o.apply_burn(raw, unit_m)
				o.last_damage = run.clock
			o.set_meta("dt_scorch_until", scorch_u)
			o.set_meta("dt_scorch_mult", maxf(float(o.get_meta("dt_scorch_mult", 0.0)), scorch_m))
	if run.player != null and run.player.thrower != null and Balance.BLASTWAVE_FUEL > 0.0:
		var sec := int(floorf(float(run.clock)))
		if sec != _bw_fuel_sec:
			_bw_fuel_sec = sec
			_bw_fuel_given = 0.0
		var give: float = Balance.BLASTWAVE_FUEL * blastwave_str * scale_sh
		if _bw_fuel_given < 60.0:
			var amt := minf(give, 60.0 - _bw_fuel_given)
			_bw_fuel_given += amt
			run.player.thrower.refill(tk, amt)
	_count("blastwave")


func _hurl_fireball(tank: int, raw: float, stacks: int, skip_e) -> void:
	if raw <= 0.0 and stacks <= 0:
		return
	if run.player == null or tank < 0 or tank >= run.lo["tanks"].size():
		return
	var origin: Vector2 = run.player.muzzle_position()
	var seek_r := tv(tank, "dt_fireball_seek", 720.0)
	var best: Enemy = null
	var best_sc := -1.0
	for o in run.enemies:
		if o.dead or o == skip_e or o.is_dead():
			continue
		if origin.distance_to(o.position + o.hit_offset) > seek_r + o.radius:
			continue
		var sc: float = (1e9 if o.boss else (1e7 if o.elite else 0.0)) + float(o.pools["health"]) + float(o.pools["shield"]) + float(o.pools["armor"])
		if sc > best_sc:
			best_sc = sc
			best = o
	if best == null:
		return
	var c: Vector2 = best.position + best.hit_offset
	var r := tv(tank, "dt_fireball_r", 180.0)
	var prof: Dictionary = run.lo["tanks"][tank]
	var fname := String(prof.get("fuel", ""))
	var unit_m := {"health": 1.0, "shield": 1.0, "armor": 1.0}
	for o2 in run.enemies:
		if o2.dead or o2 == skip_e or o2.is_dead():
			continue
		if o2 == best or c.distance_to(o2.position + o2.hit_offset) <= r + o2.radius:
			if raw > 0.0:
				Enemy.src = "exotic"
				Enemy.fuel = fname
				o2.apply_burn(raw, unit_m)
				o2.last_damage = run.clock
			if stacks > 0 and not o2.is_dead():
				var lc2: float = o2.local_clock(float(run.clock))
				BurnStacks.src = BurnStacks.SRC_EXOTIC
				o2.add_stacks(tank, float(prof["dmg"]), stacks, lc2 + float(prof["burn"]), lc2)
	_count("dt_fireball")


func on_kill(e: Enemy, _counts: Dictionary, center: Vector2) -> void:
	if blastwave_str > 0.0:
		_trigger_blastwave(e, center, 1.0)
	var fb_tk := tk_of("dt_fireball")
	if fb_tk >= 0:
		var dead_w: float = float(e.max_pools["health"]) + float(e.max_pools["shield"]) + float(e.max_pools["armor"])
		_hurl_fireball(fb_tk, dead_w * tv(fb_tk, "dt_fireball"), int(tv(fb_tk, "dt_fireball_stacks", 20.0)), e)
