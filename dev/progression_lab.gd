extends Node
## Long-play bot. Plays a whole career from a fresh save: runs (visuals off,
## LabBot at the trigger), then a hub turn where it spends money the way a
## sensible player with a favourite build would - stills, crafting, gear,
## upgrades, sauces, cats - then lets hub time pass. One CSV row per run.
##
##   godot --headless --path . --fixed-fps 60 res://dev/progression_lab.tscn -- strategy=ion_tesla seed=3 runs=120 out=/abs/career.csv
##
## Strategies (STRATEGIES below) only differ in taste: preferred fuels, the set
## they chase, archetype lanes they like and where they like to fight. Every decision
## about which numbers are better goes through the same power estimate.
## Never touches the real save (user://career_<pid>.json).

const STRATEGIES := {
	# "lanes": slot -> lanes it likes, best first (v0.4). A slot left out takes any lane it knows.
	# v0.6.4: the four career strategies take every lane of their endgame build (builds.py BUILDS:
	# Grease Bomber, Foundry Furnace, Arc Lancer, Frost Miser) first, then their older tastes.
	# Before, Thermite named three slots and Lard three others, so the careers compared a bot
	# following half a build guide on Rust Flats with one following most of its guide on the Outskirts.
	"lard_grease":      {"fuels": ["fuel_lard", "fuel_hooch"], "set": "grease", "lanes": {"nozzle": ["bloom", "fan"], "line": ["gusher"], "igniter": ["flash", "smoulder"],
		"shroud": ["vent"], "filter": ["distiller"], "chassis": ["rack"], "pump": ["booster"]}, "home": "outskirts", "mounts": 2},
	"thermite_foundry": {"fuels": ["fuel_thermite", "fuel_lard"], "set": "foundry", "lanes": {"nozzle": ["lance", "fan"], "pump": ["booster"], "shroud": ["insulated", "heatsink"],
		"chassis": ["rack"], "line": ["spool"], "igniter": ["smoulder"], "filter": ["distiller"]}, "home": "rust_flats", "mounts": 2},
	"ion_tesla":        {"fuels": ["fuel_ion", "fuel_lard"], "set": "tesla", "lanes": {"nozzle": ["lance", "fan"], "filter": ["distiller", "catalyst"], "igniter": ["stoker", "smoulder"],
		"pump": ["accumulator"], "line": ["capillary"], "chassis": ["rack"], "shroud": ["heatsink"]}, "home": "glow_crater", "mounts": 2},
	"napalm_glacier":   {"fuels": ["fuel_napalm", "fuel_lard"], "set": "glacier", "lanes": {"nozzle": ["fan", "lance"], "igniter": ["smoulder"], "filter": ["mesh", "distiller"],
		"line": ["capillary"], "chassis": ["rack"], "pump": ["siphon"], "shroud": ["heatsink"]}, "home": "sewer_delta", "mounts": 2},
	"hooch_hellmouth":  {"fuels": ["fuel_hooch", "fuel_lard"], "set": "hellmouth", "lanes": {"nozzle": ["bloom", "fan"], "shroud": ["insulated"], "pump": ["booster"]}, "home": "outskirts", "mounts": 2},
	"three_tanks":      {"fuels": ["fuel_thermite", "fuel_ion", "fuel_napalm", "fuel_lard", "fuel_hooch"], "set": "", "lanes": {"chassis": ["rack", "carousel"], "nozzle": ["fan", "lance"]}, "home": "auto", "mounts": 3},
	"min_maxer":        {"fuels": [], "set": "auto", "lanes": {}, "home": "auto", "mounts": 3},
}
const HUB_MINUTES := 4.0             # time spent in the hub between runs
const BREAK_EVERY := 15              # runs per play session
const BREAK_HOURS := 10.0            # offline between sessions
const PUSH_CAP := 30.0               # highest threat the bot pushes to; runs past it only cost lab time
const HOLD_AFTER_DEATH := 2          # v0.6: extractions at the safer target before pushing again

var strat: Dictionary
var _journal_save := ""
var strat_name := "min_maxer"
var runs_total := 120
var run_i := 0
var run: RunController
var bot: LabBot
var out: FileAccess
var push := {}                       # dest -> threat to push to before calling the truck
var _hold := {}                      # dest -> extractions left before pushing again (v0.6)
var _called := false
var _hp_start := 10
var rng := RandomNumberGenerator.new()
var hours := 0.0
var play_hours := 0.0                # v0.6: hours at the controls (runs + hub), without the offline breaks
var _wall := 0
var _run_ms := 0                     # v0.6: wall time split between fighting and the hub turn
var _hub_ms := 0
var _t_mark := 0
var _spent := {}
var _crafted := {}                   # v0.6: base -> workbench level it was last crafted at
var _mounts_now := 1
var _wore := {}                      # v0.6.4: slot -> uid _wear_build last put on (for the log)
var _kits := ""                      # v0.6.4: kits=/abs/prefix writes the worn kit at threat 20 and at the end
var _kit20 := false
var _econ: FileAccess = null         # v0.8.0: econ=/abs/file.jsonl: every resource and the ledger after each run
var _spend_full := false             # v0.8.0: spend=full: also hires and sends the crew, refines the worn kit
                                     # (optimize, mutate) and buys and crafts exotics, like a player with spare money
var _spend_all := false              # v0.9.12 lab: spend=all: spend=full plus every later sink: the chef (contracts,
                                     # parking, overflow on), the Mystery Meat Farm, delivering contracts, tempering
                                     # the worn kit, and a feast before every run


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	if args.has("rules"):                    # v0.6: try balance rules without editing files (Balance.apply_rules)
		var rf := FileAccess.open(args["rules"], FileAccess.READ)
		Balance.apply_rules(JSON.parse_string(rf.get_as_text()))
	_kits = String(args.get("kits", ""))
	strat_name = args.get("strategy", "min_maxer")
	strat = STRATEGIES[strat_name]
	runs_total = int(args.get("runs", "120"))
	var sd := int(args.get("seed", "1"))
	rng.seed = sd
	RunController.sim = true
	GameState.save_path = "user://career_%d.json" % OS.get_process_id()
	GameState.new_game()
	GameState.autosave = false              # v0.6: no save file writes (they were most of the hub turn)
	# v0.7.2: journal=<save path> keeps a career journal and writes the save there at the end,
	# for trying the career log (--dump-career) on a played-out career
	_journal_save = String(args.get("journal", ""))
	if _journal_save != "":
		GameState.save_path = _journal_save
		GameState.journal_force = true
		GameState._journal_reset_force()
	GameState.rng.seed = sd * 7919 + 13
	GameState.time_offset = 0.0
	out = FileAccess.open(args.get("out", "user://career.csv"), FileAccess.WRITE)
	out.store_line("strategy,seed,run,hours,play_h,t4_slots,kit_slots,tier_min,tier_mean,q_mean,mal_slots,mut_slots,sal_n,sal_t4,sal_t4mut,sal_mal,low_slots,dest,dial,end,threat,time,kills,cash,scrap,bits,chem,best_threat,best_here,flow,cone,range,power,fuels,sets,behaviors,quality_avg,tier_avg,stills,upgrades,stash,spent_gear,spent_stills,spent_upgrades,spent_kitchen,sales_cash,cats,shards,set_blueprints,still_blueprints,cat_cash,shoggoth_cash,cuts_sold,run_cuts,cooked_stock,sauced_stock,smoker_cap,counter,kitchen")
	if String(args.get("econ", "")) != "":
		_econ = FileAccess.open(String(args["econ"]), FileAccess.WRITE)
	_spend_all = String(args.get("spend", "")) == "all"
	_spend_full = String(args.get("spend", "")) == "full" or _spend_all
	# v0.9.21 lab: legacy=none|first|full: the Emporium as a player might hold it on a first truck (about 40
	# Berries spent across both trees) or the whole shop, to measure how much faster a career goes
	var lg := String(args.get("legacy", "none"))
	if lg == "first":
		GameState.legacy = GameState._sanitize_legacy({"level": 1, "berries": 0, "spent": 40,
			"shop": {"flow": 4, "potency": 4, "burn": 2, "heat": 2, "meat": 3, "rep": 3, "drops": 2, "startcash": 2}})
		GameState.cash += int(GameState.shop_bonus("startcash"))
	elif lg == "full":
		var shop := {}
		for id in PrestigeDB.LINES:
			shop[id] = int(PrestigeDB.LINES[id]["levels"])
		var ones := {}
		for id in PrestigeDB.ONE_OFFS:
			ones[id] = int(PrestigeDB.ONE_OFFS[id].get("times", 1))
		GameState.legacy = GameState._sanitize_legacy({"level": 5, "berries": 0, "spent": PrestigeDB.shop_total(), "shop": shop, "oneoffs": ones})
		GameState.cash += int(GameState.shop_bonus("startcash"))
		GameState.meat_farm = {"acc": 0.0, "grown": 0, "since": GameState.now()}
		GameState.upgrades["shed"] = 2
		GameState.upgrades["pantry"] = 2
	_wall = Time.get_ticks_msec()
	_hub_turn()
	_start_run()


# ======================================================================= run phase
func _start_run() -> void:
	var dest := _choose_dest()
	GameState.choose_destination(dest)
	GameState.park(dest)
	_set_dial(dest)
	GameState.prepare_run()
	RunController.sim_seed = rng.randi()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	bot = LabBot.new(run)
	_t_mark = Time.get_ticks_msec()
	_called = false
	_hp_start = 10
	if not push.has(dest):
		push[dest] = 5.0


func _process(delta: float) -> void:
	if run == null:
		return
	if not run._finished:
		bot.step(delta)
		if run.state == RunController.State.RUNNING and _should_extract():
			run.start_extraction()
		if run.elapsed > 3000.0:
			run.start_extraction()
		return
	_after_run()


## Call the truck at the push target, or early when it is going badly.
func _should_extract() -> bool:
	var p: Player = run.player
	var target: float = push[run.dest_id]
	if run.threat >= target:
		return true
	if run.threat >= 2.0 and (p.hp <= 7 or (p.temp_max > 0.0 and p.temp_hp < 1.0 and p.hp < 10)):
		return true
	return false


func _after_run() -> void:
	_run_ms += Time.get_ticks_msec() - _t_mark
	var r: Dictionary = GameState.last_run
	var dest: String = r["dest"]
	if r["extracted"]:
		# an untouched pig pushes harder next time; capped at PUSH_CAP (the career is won by then).
		# v0.6: after a death the bot farms two runs at the safer target before pushing again
		# (a death loses the run's salvage and meat, so dying every other run halves a career's pace)
		var step := 2.0 if run.player.hp >= Balance.PLAYER_MAX_HP else 1.0
		if int(_hold.get(dest, 0)) > 0:
			_hold[dest] = int(_hold[dest]) - 1
			step = 0.0
		push[dest] = minf(PUSH_CAP, maxf(float(push[dest]), float(r["threat"])) + step)
	else:
		push[dest] = maxf(3.0, float(r["threat"]) - 2.0)
		_hold[dest] = HOLD_AFTER_DEATH
	run_i += 1
	_pass_time(float(r["time"]) / 3600.0)       # the counter sells while you fight
	play_hours += float(r["time"]) / 3600.0
	_record(r)
	if _kits != "" and not _kit20 and int(GameState.stats["best_threat"]) >= 20:
		_kit20 = true
		_dump_kit(_kits + "_t20.json")
	var old := run
	run = null
	old.queue_free()
	if run_i >= runs_total:
		if _kits != "":
			_dump_kit(_kits + "_end.json")
		out.close()
		if _econ != null:
			_econ.close()
		if _journal_save != "":
			GameState.autosave = true
			GameState.save_game()
			GameState.autosave = false
			print("career save: ", ProjectSettings.globalize_path(_journal_save))
		print("career %s done: %d runs, %.1f game hours (%.1f played), best threat %d, wall %.0fs (runs %.0fs, hub %.0fs)" % [strat_name, run_i, hours,
			play_hours, int(GameState.stats["best_threat"]), (Time.get_ticks_msec() - _wall) / 1000.0, _run_ms / 1000.0, _hub_ms / 1000.0])
		get_tree().quit()
		return
	_pass_time(HUB_MINUTES / 60.0)
	play_hours += HUB_MINUTES / 60.0
	if run_i % BREAK_EVERY == 0:
		_pass_time(BREAK_HOURS)
	var th := Time.get_ticks_msec()
	_hub_turn()
	_hub_ms += Time.get_ticks_msec() - th
	_start_run.call_deferred()


## v0.6.4: the worn kit in the balance lab's job format (dev/balance_lab.gd), so the lab can
## replay a career's own kit on any map (tools/balance/builds.py kits).
func _dump_kit(path: String) -> void:
	var gs := GameState
	var spec := func(it: Dictionary) -> Array:
		var aff := []
		for a in it.get("affixes", []):
			aff.append([String(a["id"]), float(a["value"])])
		var sp := [String(it["base"]), int(it["quality"]), aff, String(it.get("behavior", ""))]
		if gs.item_set(it) != "":
			sp.append({"lane": gs.item_lane(it), "tier": gs.item_tier(it)})
		return sp
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := gs.find_item(int(gs.equipped.get(slot, 0)))
		if not it.is_empty():
			parts[slot] = spec.call(it)
	var tanks := []
	for t in gs.tanks:
		if String(t["fuel"]) == "":
			continue
		tanks.append([String(t["fuel"]), null])
	var stills := {}
	for p in gs.plots:
		if String(p["fuel"]) == "":
			continue
		var att := []
		for a in p["attach"]:
			att.append([String(a["id"]), int(a["lvl"])] if a != null else null)
		stills[String(p["fuel"])] = [int(p["level"]), int(p["tank_level"]), att]
	var kit := {"parts": parts, "tanks": tanks, "stills": stills, "armor": gs.armor_id, "upgrades": gs.upgrades.duplicate(),
		"career": {"strategy": strat_name, "seed": rng.seed, "run": run_i, "play_h": snappedf(play_hours, 0.01),
			"best_threat": int(gs.stats["best_threat"]), "home": String(strat["home"])}}
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(kit, "  "))
	f.close()


func _pass_time(h: float) -> void:
	hours += h
	GameState.time_offset += h * 3600.0
	GameState.advance_time()


func _record(r: Dictionary) -> void:
	var lo := GameState.compute_loadout()
	var fuels := []
	for prof in lo["tanks"]:
		fuels.append(String(prof["fuel"]).trim_prefix("fuel_"))
	var sets := []
	for sid in lo["set_counts"]:
		sets.append("%s:%d" % [sid, int(lo["set_counts"][sid])])
	var qs := 0.0
	var ts := 0.0
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		qs += float(it.get("quality", 1))
		ts += float(ItemDB.part_def(it.get("base", "")).get("tier", 0))
	var stills := []
	for p in GameState.plots:
		if p["fuel"] != "":
			stills.append("%s:%d/%d" % [String(p["fuel"]).trim_prefix("fuel_"), int(p["level"]), int(p["tank_level"])])
	var run_cuts := 0
	var raw_got: Dictionary = r.get("raw", {})
	for k in raw_got:
		run_cuts += int(raw_got[k][0])
	var up := 0
	for k in GameState.upgrades:
		up += int(GameState.upgrades[k])
	var km := kit_metrics()
	var sal: Array = r.get("salvage", [])          # v0.6: what the run found (lost again on a death)
	var s_t4 := 0
	var s_t4m := 0
	var s_mal := 0
	for it in sal:
		var t4 := GameState.item_tier(it) >= 4
		s_t4 += 1 if t4 else 0
		s_t4m += 1 if t4 and int(it["quality"]) >= 3 else 0
		s_mal += 1 if int(it["quality"]) >= 4 else 0
	var row := [strat_name, rng.seed, run_i, "%.2f" % hours, "%.3f" % play_hours, km["t4"], km["slots"], km["tier_min"],
		"%.2f" % km["tier_mean"], "%.2f" % km["q_mean"], km["mal"], km["mut"], sal.size(), s_t4, s_t4m, s_mal, km["low"], r["dest"], GameState.dial(r["dest"]),
		"extracted" if r["extracted"] else "dead", "%.2f" % (float(r["time"]) / Balance.THREAT_INTERVAL), "%.0f" % float(r["time"]),
		r["kills"], GameState.cash, int(GameState.mats["scrap"]), int(GameState.mats["bits"]), int(GameState.mats["chem"]),
		GameState.stats["best_threat"], GameState.best_threat_at.get(r["dest"], 0), "%.1f" % float(lo["flow"]), int(lo["cone"]), int(lo["range"]),
		"%.1f" % power(lo, r["dest"], float(push.get(r["dest"], 5.0))), "|".join(PackedStringArray(fuels)), "|".join(PackedStringArray(sets)),
		"|".join(PackedStringArray(lo["behavior_ids"])), "%.2f" % (qs / 7.0), "%.2f" % (ts / 7.0), " ".join(PackedStringArray(stills)), up,
		GameState.stash.size(), _spent.get("gear", 0), _spent.get("stills", 0), _spent.get("upgrades", 0), _spent.get("kitchen", 0),
		GameState.stats["sales_cash"], GameState.stats["cats"], GameState.shards, GameState.set_blueprints.size(),
		"|".join(PackedStringArray(GameState.still_blueprints.map(func(f): return String(f).trim_prefix("fuel_")))),
		GameState.stats.get("cat_cash", 0), GameState.stats.get("shoggoth_cash", 0), GameState.stats.get("cuts_sold", 0),
		run_cuts, GameState.cooked_count(), GameState.sauced_count(), GameState.smoker_capacity(),
		GameState.upgrades["counter"], GameState.upgrades["kitchen"]]
	out.store_line(",".join(PackedStringArray(row.map(func(v): return str(v)))))
	out.flush()
	if _econ != null:
		_econ_line(r)


## v0.6: the equipped kit by real tier (set pieces keep the tier they dropped at)
## and quality: the seven gun slots plus every mounted tank's mod.
func kit_metrics() -> Dictionary:
	var gs := GameState
	var items := []
	var names := []
	for slot in ItemDB.SLOTS:
		items.append(gs.find_item(int(gs.equipped.get(slot, 0))))
		names.append(slot)
	var low := []
	var t4 := 0
	var tmin := 4
	var tsum := 0.0
	var qsum := 0.0
	var mal := 0
	var mut := 0
	for it in items:
		var tier := gs.item_tier(it) if not it.is_empty() else -1
		var q := int(it.get("quality", 0)) if not it.is_empty() else 0
		if tier >= 4:
			t4 += 1
		else:
			low.append("%s:T%d" % [names[items.find(it)], tier])
		tmin = mini(tmin, tier)
		tsum += float(maxi(tier, 0))
		qsum += float(q)
		if q >= 4:
			mal += 1
		if q >= 3:
			mut += 1
	var n := maxi(1, items.size())
	return {"t4": t4, "slots": items.size(), "tier_min": tmin, "tier_mean": tsum / n, "q_mean": qsum / n, "mal": mal, "mut": mut,
		"low": "|".join(PackedStringArray(low))}


# ======================================================================= power estimate
## Rough damage throughput against a destination's mutants at a threat level.
## It is the bot's eye for "is this gear better", the way a player reads the
## stat panel; the balance lab measures real power separately.
func power(lo: Dictionary, dest: String, threat: float) -> float:
	var mix := _pool_mix(dest, threat)
	var tanks: Array = lo["tanks"]
	if tanks.is_empty():
		return 0.0
	var per_unit := 0.0
	var regen := 0.0
	var cap := 0.0
	for prof in tanks:
		per_unit += float(prof["dmg"]) * float(prof["burn"]) / Balance.TICK_INTERVAL
		regen += float(prof["regen"])
		cap += float(prof["capacity"])
	per_unit /= tanks.size()
	# with several tanks the pig can pick the best fuel for each layer
	var inv := 0.0
	for pool in Enemy.POOLS:
		var best_m := 0.0
		for prof in tanks:
			best_m = maxf(best_m, float(prof["mult_" + pool]))
		inv += float(mix[pool]) / maxf(best_m, Balance.MIN_FUEL_MULT)
	var mult := 1.0 / maxf(inv, 0.001)
	var sustain := minf(float(lo["flow"]), regen * 1.5 + cap / 25.0)
	var reach := pow(float(lo["cone"]) / 30.0, 0.3) * pow(float(lo["range"]) / 450.0, 0.6)
	var extras: float = 1.0 + 0.2 * lo["behavior_ids"].size()
	for prof in tanks:
		if prof["transformed"]:
			extras += 0.3
	if lo["hellmouth"]:
		extras += 0.3
	return per_unit * mult * sustain * reach * extras


func _pool_mix(dest: String, threat: float) -> Dictionary:
	var d: Dictionary = WorldDB.DESTINATIONS[dest]
	var w := EnemyDB.weights_at(threat, d["roster"])
	var tot := {"shield": 0.0, "armor": 0.0, "health": 0.0}
	for id in w:
		for pool in tot:
			tot[pool] += float(w[id]) * float(EnemyDB.TYPES[id][pool]) * pow(GameState.growth(dest, pool), threat)
	var s: float = tot["shield"] + tot["armor"] + tot["health"]
	for pool in tot:
		tot[pool] = tot[pool] / maxf(s, 0.001)
	return tot


func _cur_power(dest := "") -> float:
	var dd := dest if dest != "" else _choose_dest()
	return power(GameState.compute_loadout(), dd, float(push.get(dd, 5.0)))


# ======================================================================= hub turn
func _hub_turn() -> void:
	if _spend_full:
		_hire_crew()
	if _spend_all:
		_spend_later_sinks()
	# cats queue up while the bot is in the hub: high-five them all
	while not GameState.cat_queue.is_empty():
		GameState.high_five()
	if GameState.chef.is_empty():
		_kitchen()                           # (with a chef hired, the chef brews, sauces and feeds the surplus)
	_tidy_stash()
	_equip_best()
	for i in 60:
		if not _buy_one():
			break
	if _spend_full:
		_spend_extra()
	if _spend_all:
		_temper_worn()
		_favor_rerolls()
	if GameState.chef.is_empty():
		_kitchen()
	_equip_best()
	_assign_tanks()
	if _spend_full:
		_send_crew()


# ======================================================================= v0.8.0: spend=full
## A cat waiting at the counter is hired (up to the crew limit) when the bot can pay for it.
func _hire_crew() -> void:
	var gs := GameState
	while gs.crew.size() < Balance.CREW_MAX and not gs.cat_queue.is_empty() and gs.can_afford(gs.crew_hire_cost()):
		if gs.hire_cat().is_empty():
			break


## Idle cats take the best free parts and go out at the highest threat they're safe at: a 60-minute
## trip between runs, an 8-hour one before the bot's offline break.
func _send_crew() -> void:
	var gs := GameState
	var minutes := 480 if (run_i + 1) % BREAK_EVERY == 0 else 60
	for e in gs.crew:
		if gs.crew_away(e) or gs.crew_rest_left(e) > 0.0:
			continue
		gs.crew_fill(int(e["id"]))
		var dest := _choose_dest()
		var th := gs.crew_safe_threat(gs.crew_hold(e, dest))
		if th > 0:
			gs.crew_send(int(e["id"]), dest, th, minutes)


## Refining the worn kit (every affix optimized to its cap, a behavior mutated onto Mutated and
## Malevolent parts that have none) and exotics (the blueprint with favor, then one craft of each
## exotic for a fuel the strategy uses). The power estimate then decides what's worn.
func _spend_extra() -> void:
	var gs := GameState
	for xid in ExoticDB.all_ids():
		var ex := ExoticDB.get_exotic(xid)
		if not _wants_fuel(String(ex["fuel"])):
			continue
		if not gs.exotic_blueprints.has(xid) and gs.can_buy_exotic_blueprint(xid):
			gs.buy_exotic_blueprint(xid)
		if gs.exotic_blueprints.has(xid) and not _has_base(xid) and gs.can_afford(gs.exotic_cost(xid)):
			if not gs.craft_exotic(xid).is_empty():
				_spent["exotics"] = int(_spent.get("exotics", 0)) + int(gs.exotic_cost(xid).get("cash", 0))
	_equip_best()
	var worn := []
	for slot in ItemDB.SLOTS:
		worn.append(int(gs.equipped.get(slot, 0)))
	for uid in worn:
		var it := gs.find_item(uid)
		if it.is_empty():
			continue
		for i in it["affixes"].size():
			var guard := 0
			while guard < 12 and gs.can_optimize(it, i) and gs.can_afford(gs.optimize_cost(it, i)):
				if not gs.optimize(uid, i):
					break
				guard += 1
		if gs.can_mutate(it) and String(it.get("behavior", "")) == "" and gs.can_afford(gs.mutate_cost(it)):
			gs.mutate(uid)


## v0.9.12 lab: the sinks that came after v0.8.0. The chef is free (a cut of sales): hired at once, with
## contracts, parking and the surplus on. The farm is bought when affordable. Every contract that's ready
## is delivered. A feast (the damage one first) is set for EVERY RUN, so prepare_run cooks it when it can.
func _spend_later_sinks() -> void:
	var gs := GameState
	if gs.chef.is_empty():
		gs.hire_chef()
		gs.set_chef_contracts(true)
	if not gs.meat_farm_built() and gs.can_afford(gs.meat_farm_cost()):
		gs.buy_meat_farm()
		_pay_tag("farm", gs.meat_farm_cost())
	for fac in gs.contracts_ready():
		var o := gs.contract_offer(fac)
		if gs.deliver_contract(fac):
			_spent["contracts"] = int(_spent.get("contracts", 0)) + int(o.get("cash", 0))
	if gs.feast_auto == "":
		for fid in WorldDB.FEASTS:
			if String(WorldDB.FEASTS[fid].get("buff", "")) == "dmg":
				gs.set_feast_auto(fid)
				break
		if gs.feast_auto == "":
			gs.set_feast_auto(WorldDB.FEASTS.keys()[0])


## v0.9.15 lab: favor re-rolls. With the truck on a faction's turf and its favor to spare, the bot
## re-rolls the worn part's affix that adds least to its power estimate, up to FAVOR_TRIES a hub turn
## (a player chasing a better roll). Each try is one roll of the dice, so it can end worse off too.
const FAVOR_TRIES := 6


func _favor_rerolls() -> void:
	var gs := GameState
	if gs.favor_reroll_faction() == "":
		return
	var tries := 0
	while tries < FAVOR_TRIES:
		var p0 := _kit_power()
		var worst := {}
		var worst_gain := INF
		for slot in ItemDB.SLOTS:
			var it := gs.find_item(int(gs.equipped.get(slot, 0)))
			if it.is_empty() or (it.get("affixes", []) as Array).is_empty() or not gs.can_favor_reroll(it):
				continue
			for i in it["affixes"].size():
				var saved: Dictionary = (it["affixes"][i] as Dictionary).duplicate(true)
				it["affixes"][i] = {"id": saved["id"], "value": 0.0}
				var without := _kit_power()
				it["affixes"][i] = saved
				var gain := p0 - without
				if gain < worst_gain:
					worst_gain = gain
					worst = {"uid": int(it["uid"]), "i": i}
		if worst.is_empty() or not gs.favor_reroll_affix(int(worst["uid"]), int(worst["i"])):
			return
		tries += 1
		_spent["favor_rerolls"] = int(_spent.get("favor_rerolls", 0)) + 1


## v0.9.12 lab: temper the worn Malevolent T4 parts, a level at a time, while it can be paid for.
func _temper_worn() -> void:
	var gs := GameState
	for slot in ItemDB.SLOTS:
		var uid := int(gs.equipped.get(slot, 0))
		var it := gs.find_item(uid)
		var guard := 0
		while guard < Balance.TEMPER_MAX and not it.is_empty() and gs.can_temper(it) and gs.can_afford(gs.temper_cost(it)):
			var c := gs.temper_cost(it)
			if not gs.temper(uid):
				break
			_spent["temper"] = int(_spent.get("temper", 0)) + int(c.get("cash", 0))
			guard += 1


func _has_base(base: String) -> bool:
	for it in GameState.stash:
		if String(it["base"]) == base:
			return true
	return false


## v0.8.0: what's left to buy in the Smokehouse at today's prices: every building level, every
## still level, tank level and attachment level on the stills you have, and the expansions.
func _sinks_left() -> Dictionary:
	var gs := GameState
	var left := {}
	var add := func(c: Dictionary) -> void:
		for k in c:
			left[k] = float(left.get(k, 0.0)) + float(c[k])
	for id in gs.upgrades:
		var lvl := int(gs.upgrades[id])
		while not gs.upgrade_maxed(id):
			add.call(gs.upgrade_cost(id))
			gs.upgrades[id] = int(gs.upgrades[id]) + 1
		gs.upgrades[id] = lvl
	for i in gs.plots.size():
		var p: Dictionary = gs.plots[i]
		if String(p["fuel"]) == "":
			continue
		var l0 := int(p["level"])
		while int(p["level"]) < Balance.STILL_MAX_LEVEL:
			add.call(gs.still_upgrade_cost(i))
			p["level"] = int(p["level"]) + 1
		p["level"] = l0
		var t0 := int(p["tank_level"])
		while int(p["tank_level"]) < Balance.TANK_LEVEL_MAX:
			add.call(gs.tank_upgrade_cost(i))
			p["tank_level"] = int(p["tank_level"]) + 1
		p["tank_level"] = t0
		for sub in 4:
			var a = p["attach"][sub]
			if a == null:
				continue
			for lv in range(int(a["lvl"]), Balance.ATTACHMENT_MAX_LEVEL):
				add.call(gs.attachment_cost(a["id"], lv))
	var ex := gs.expansion_cost()
	if not ex.is_empty():
		add.call(ex)
	return left


func _econ_line(r: Dictionary) -> void:
	var gs := GameState
	var maxed := 0
	for id in gs.upgrades:
		maxed += 1 if gs.upgrade_maxed(id) else 0
	var d := {"run": run_i, "h": snappedf(hours, 0.001), "ph": snappedf(play_hours, 0.001), "best": int(gs.stats["best_threat"]),
		"dest": r["dest"], "th": snappedf(float(r["time"]) / Balance.THREAT_INTERVAL, 0.01), "x": bool(r["extracted"]),
		"cash": int(gs.cash), "mats": gs.mats.duplicate(), "shards": int(gs.shards), "mutagen": int(gs.mutagen), "flux": int(gs.flux),
		"contracts": int(gs.stats.get("contracts", 0)), "farm": gs.meat_farm_built(), "chef": gs.chef.duplicate(true) if not gs.chef.is_empty() else {},
		"favor": gs.favor.duplicate(), "exo": gs.exo_mats.duplicate(), "ing": gs.ingredients.duplicate(),
		"meat": [gs.raw_count(), gs.sauced_count(), gs.smoker_count(), gs.cooked_count()], "stash": gs.stash.size(),
		"crew": gs.crew.size(), "up": gs.upgrades.duplicate(), "maxed": maxed, "n_up": gs.upgrades.size(),
		"mat_cap": gs.mat_cap(), "ing_cap": gs.ing_cap(), "left": _sinks_left(), "bot": _spent.duplicate(),
		"q": kit_metrics()["q_mean"], "tier": kit_metrics()["tier_mean"], "exotics": gs.exotic_blueprints.size(),
		"ledger": gs.ledger.duplicate(true)}
	_econ.store_line(JSON.stringify(d))
	_econ.flush()


func _pay_tag(kind: String, cost: Dictionary) -> void:
	_spent[kind] = int(_spent.get(kind, 0)) + int(cost.get("cash", 0))


## Every affordable thing worth buying, cheapest per unit of priority first.
## v0.6: crafting is only considered when the crafted part (at the Workbench's
## most likely quality, tier nudge included) would actually be put on; v0.5's bot
## crafted, scrapped and re-crafted T4 parts in a loop.
const POWER_WEIGHT := 30.0
var _p0 := 0.0
var _pdest := ""
var _pthreat := 5.0


func _kit_power() -> float:
	return power(GameState.compute_loadout(), _pdest, _pthreat) * _tier_nudge()


func _gain_prio(g: float) -> float:
	return POWER_WEIGHT * log(g) if g > 1.002 else 0.0


func _gain_plot(i: int, key: String) -> float:
	var p: Dictionary = GameState.plots[i]
	p[key] = int(p[key]) + 1
	var g := _kit_power() / maxf(_p0, 1e-6)
	p[key] = int(p[key]) - 1
	return g


func _gain_attach(i: int, sub: int, aid: String) -> float:
	var p: Dictionary = GameState.plots[i]
	var old = p["attach"][sub]
	p["attach"][sub] = {"id": aid, "lvl": 1} if old == null else {"id": old["id"], "lvl": int(old["lvl"]) + 1}
	var g := _kit_power() / maxf(_p0, 1e-6)
	p["attach"][sub] = old
	return g


func _gain_quality(it: Dictionary) -> float:
	it["quality"] = int(it["quality"]) + 1
	var g := _kit_power() / maxf(_p0, 1e-6)
	it["quality"] = int(it["quality"]) - 1
	return g


## What crafting `base` is worth: the part at the Workbench's most likely quality, put on.
func _gain_craft(base: String) -> float:
	var gs := GameState
	var slot := String(ItemDB.part_def(base)["slot"])
	var lvl := float(gs.upgrades["workbench"])
	var q := 1
	var best_w := -1.0
	for i in ItemDB.QUALITIES.size():
		var w := maxf(0.0, float(ItemDB.QUALITIES[i]["weight"]) + float(ItemDB.QUALITIES[i]["shift"]) * lvl)
		if w > best_w:
			best_w = w
			q = i
	var cur := int(gs.equipped.get(slot, 0))
	# v0.6: a player raises a new tier's part to at least the quality of the one it replaces,
	# so it is judged at that quality (it is worn once it wins; _grow_parts raises it)
	var worn := gs.find_item(cur)
	if not worn.is_empty():
		q = maxi(q, int(worn["quality"]))
	var uid0 := gs.next_uid
	# ...and with affixes like the worn part's (raising quality adds affixes; Refine tunes them),
	# otherwise a bare T4 always loses to a T3 with three affixes and the slot never moves up
	var affs: Array = worn.get("affixes", []).duplicate(true) if not worn.is_empty() else []
	var it := gs.make_item(base, q, affs, "")
	gs.stash.append(it)
	gs.equipped[slot] = it["uid"]
	gs._fix_tanks()
	_assign_tanks()
	var g := _kit_power() / maxf(_p0, 1e-6)
	gs.equipped[slot] = cur
	gs._fix_tanks()
	gs.stash.erase(it)
	gs.next_uid = uid0
	_assign_tanks()
	return g


func _buy_one() -> bool:
	var opts := []                   # [priority, cost, kind, callable]
	var gs := GameState
	_pdest = _choose_dest()
	_pthreat = float(push.get(_pdest, 5.0))
	_p0 = _kit_power()
	# stills for preferred fuels (min_maxer: every fuel)
	for fid in gs.still_blueprints:
		if gs.fuel_built(fid) or not _wants_fuel(fid):
			continue
		var plot := -1
		for i in gs.plots.size():
			if gs.plots[i]["open"] and gs.plots[i]["fuel"] == "":
				plot = i
				break
		if plot >= 0:
			opts.append([10.0, gs.build_still_cost(fid), "stills", gs.build_still.bind(plot, fid)])
		elif not gs.expansion_cost().is_empty():
			opts.append([8.0, gs.expansion_cost(), "stills", gs.expand])
	# still and tank levels, attachments for fuels that are mounted (fixed tastes: the power
	# estimate is too coarse to price fuel economy, see BALANCE_LAB.md)
	var mounted := []
	for t in gs.tanks:
		if t["fuel"] != "":
			mounted.append(t["fuel"])
	for i in gs.plots.size():
		var p: Dictionary = gs.plots[i]
		if p["fuel"] == "":
			continue
		var w := 3.0 if mounted.has(p["fuel"]) else 0.4
		if int(p["level"]) < Balance.STILL_MAX_LEVEL:
			opts.append([w, gs.still_upgrade_cost(i), "stills", gs.upgrade_still.bind(i)])
		if int(p["tank_level"]) < Balance.TANK_LEVEL_MAX:
			opts.append([w, gs.tank_upgrade_cost(i), "stills", gs.upgrade_tank.bind(i)])
		for sub in 4:
			if not gs.subslot_open(i, sub):
				continue
			var a = p["attach"][sub]
			if a == null:
				var aid := _attachment_for(p["fuel"], FuelDB.SUBSLOT_KINDS[sub])
				opts.append([w * 0.9, gs.attachment_cost(aid, 0), "stills", gs.set_attachment.bind(i, sub, aid)])
			elif int(a["lvl"]) < Balance.ATTACHMENT_MAX_LEVEL:
				opts.append([w * 0.7, gs.attachment_cost(a["id"], int(a["lvl"])), "stills", gs.upgrade_attachment.bind(i, sub)])
	# armor
	var armor_order := ["armor_none", "armor_poncho", "armor_hubcap", "armor_tire", "armor_fridge"]
	var ai := armor_order.find(gs.armor_id)
	if ai >= 0 and ai < armor_order.size() - 1:
		var nxt: String = armor_order[ai + 1]
		opts.append([2.5, {"cash": int(ItemDB.ARMORS[nxt]["cost"])}, "gear", gs.buy_or_select_armor.bind(nxt)])
	# crafting: the next tier for each slot, only if it would be put on (no craft-and-scrap loops)
	for slot in ItemDB.SLOTS:
		var base := _next_part(slot)
		if base != "" and _gain_craft(base) > 1.0:
			opts.append([4.0, gs.craft_cost(base), "gear", _craft.bind(base)])
	# set pieces: blueprints with shards, then craft
	var want_set := _target_set()
	if want_set != "":
		for pid in SetDB.SETS[want_set]["pieces"]:
			if not gs.set_blueprints.has(pid):
				if gs.shards >= Balance.SET_BLUEPRINT_COST:
					opts.append([6.0, {"shards": Balance.SET_BLUEPRINT_COST}, "gear", gs.buy_set_blueprint.bind(pid)])
			elif not _owns(pid):
				opts.append([5.0, gs.craft_cost(pid), "gear", _craft_set.bind(pid)])
			elif _best_owned_tier(pid) < gs.max_craft_tier() and int(_crafted.get("%s@%d" % [pid, gs.max_craft_tier()], -1)) < 0:
				# v0.6: re-craft a set piece at the new tier once it opens (set pieces keep the tier they were made at)
				opts.append([4.0, gs.craft_cost(pid), "gear", _craft_set.bind(pid)])
	_grow_parts(want_set, opts)
	# quality upgrades on equipped parts (v0.6: once Infested is open the
	# endgame is the gear, so these come first; before, they wait behind facilities and stills)
	var q_w := 10.0 if _farming() else 1.2
	var upq := []
	for slot in ItemDB.SLOTS:
		upq.append(gs.find_item(int(gs.equipped.get(slot, 0))))
	for it in upq:
		if not it.is_empty() and int(it["quality"]) < 4:
			opts.append([q_w, gs.upgrade_quality_cost(it), "gear", gs.upgrade_quality.bind(int(it["uid"]))])
	# facility upgrades
	var weights := {"smoker": 3.0, "counter": 3.0, "kitchen": 1.5, "workbench": 2.0, "engine": 0.0, "shed": 0.8,
		"vat_scrap": 1.0, "vat_bits": 1.0, "vat_chem": 1.0, "catnip": 0.8, "cat_queue": 0.4, "freezer": 0.6, "pantry": 0.5,
		"taste_spicy": 0.3, "taste_sweet": 0.3, "taste_savory": 0.3, "cap_breaker": 0.05}
	if int(gs.upgrades["engine"]) == 0 and int(gs.stats["best_threat"]) >= 5:
		weights["engine"] = 4.0
	for m in WorldDB.MAT_ORDER:
		if float(gs.mats[m]) >= gs.mat_cap() * 0.85:
			weights["shed"] = 3.0
	for id in weights:
		if float(weights[id]) > 0.0 and not gs.upgrade_maxed(id):
			opts.append([float(weights[id]), gs.upgrade_cost(id), "kitchen" if id.begins_with("taste") or id == "kitchen" or id == "pantry" else "upgrades", gs.buy_upgrade.bind(id)])
	# cheapest per priority among the ones the materials allow
	var best = null
	var best_score := INF
	for o in opts:
		var cost: Dictionary = o[1]
		if float(o[0]) <= 0.0 or not _mats_ok(cost):
			continue
		var score := float(cost.get("cash", 0)) / maxf(0.01, float(o[0]))
		if cost.has("shards"):
			score = 0.0
		if score < best_score:
			best_score = score
			best = o
	if best == null or not gs.can_afford(best[1]):
		return false
	var ok: bool = best[3].call()
	if ok:
		_pay_tag(best[2], best[1])
		_equip_best()
	return ok


func _mats_ok(cost: Dictionary) -> bool:
	for k in cost:
		if k == "cash":
			continue
		if k == "shards":
			if GameState.shards < int(cost[k]):
				return false
		elif float(GameState.mats.get(k, 0.0)) < float(cost[k]):
			return false
	return true


func _wants_fuel(fid: String) -> bool:
	var fl: Array = strat["fuels"]
	return fl.is_empty() or fl.has(fid)


func _attachment_for(fid: String, kind: String) -> String:
	if kind == "regen":
		return "drip_feeder"
	var fd: Dictionary = FuelDB.FUELS[fid]
	if float(fd["mult_shield"]) < 0.7 and float(fd["mult_armor"]) < 0.7 and _home_has_layers():
		return "breaker"
	if float(fd["heat"]) >= 1.2:
		return "cool_runner"
	return "potency_mixer"


func _home_has_layers() -> bool:
	var h: String = strat["home"]
	return h == "rust_flats" or h == "glow_crater"


func _target_set() -> String:
	var s: String = strat["set"]
	if s != "auto":
		return s
	# min_maxer: the set with the most pieces already owned
	var best := ""
	var best_n := 0
	for sid in SetDB.SETS:
		var n := 0
		for pid in SetDB.SETS[sid]["pieces"]:
			if _owns(pid) or GameState.set_blueprints.has(pid):
				n += 1
		if n > best_n:
			best_n = n
			best = sid
	return best


func _owns(base: String) -> bool:
	for it in GameState.stash:
		if it["base"] == base:
			return true
	return false


## The next tier up from what is equipped in this slot, in a lane the bot has
## the blueprint for and the tier its best threat allows (v0.4 Workbench rules),
## preferring the strategy's lanes. T0 starters are never crafted.
func _next_part(slot: String) -> String:
	var gs := GameState
	var cur_tier := gs.item_tier(gs.find_item(int(gs.equipped.get(slot, 0))))
	var top := gs.max_craft_tier()
	if cur_tier >= top:
		return ""
	var liked: Array = strat.get("lanes", {}).get(slot, [])
	var order := liked.duplicate()
	for l in ItemDB.lanes_for_slot(slot):
		if not order.has(l):
			order.append(l)
	for tier in range(top, cur_tier, -1):         # v0.6: the highest open tier first, as a player would
		for lane in order:
			if not gs.can_craft_lane(lane, tier):
				continue
			if slot == "chassis" and int(ItemDB.ARCHETYPES[lane].get("mounts_set", 0)) == 1 and int(strat["mounts"]) > 1:
				continue                             # one-fuel chassis don't suit multi-tank tastes
			var base := ItemDB.lane_part(lane, tier)
			if _owns(base):
				continue
			if int(_crafted.get(base, -1)) == int(gs.upgrades["workbench"]):
				continue                             # v0.6: crafted at this Workbench and not kept: don't loop
			return base
	return ""


func _craft(base: String) -> bool:
	_crafted[base] = int(GameState.upgrades["workbench"])
	return not GameState.craft(base).is_empty()


func _craft_set(pid: String) -> bool:
	_crafted["%s@%d" % [pid, GameState.max_craft_tier()]] = 1
	return not GameState.craft_set_piece(pid).is_empty()


## v0.6 (final bot fix): a part made or found at a higher tier than the one worn in
## its slot sits in the stash while it has the wrong lane or a lower quality, so careers
## kept a T2 or T3 part for hours. Like a player, the bot re-forges a set piece into the
## lane it likes and raises the new part's quality until it wins the slot.
func _grow_parts(want_set: String, opts: Array) -> void:
	var gs := GameState
	for slot in ItemDB.SLOTS:
		var cand := _growth_candidate(slot, want_set)
		if cand.is_empty():
			continue
		var lane := _reforge_lane(slot, cand)
		if gs.item_set(cand) != "" and lane != "" and gs.can_reforge(cand, lane):
			opts.append([4.0, gs.reforge_cost(cand), "gear", gs.reforge.bind(int(cand["uid"]), lane)])
		elif int(cand["quality"]) < 4:
			opts.append([8.0 if _farming() else 3.0, gs.upgrade_quality_cost(cand), "gear", gs.upgrade_quality.bind(int(cand["uid"]))])


## v0.6.1: the lane to re-forge a grown set piece into, or "" if its own lane will do.
## Only lanes the bot knows count (a re-forge needs the lane's blueprint): the strategy's
## liked lanes first, then the worn part's lane, then any known lane; chassis for a
## multi-tank strategy never take a one-tank lane. Before, a T4 set chassis that rolled
## Saddle Tank waited forever for a Rack blueprint the bot didn't have.
func _reforge_lane(slot: String, cand: Dictionary) -> String:
	var gs := GameState
	var multi := slot == "chassis" and int(strat["mounts"]) > 1
	var ok := func(l: String) -> bool:
		return not (multi and int(ItemDB.ARCHETYPES.get(l, {}).get("mounts_set", 0)) == 1)
	var liked: Array = strat.get("lanes", {}).get(slot, [])
	var own := gs.item_lane(cand)
	if liked.has(own) or (liked.is_empty() and ok.call(own)):
		return ""
	var order := liked.duplicate()
	var cur := gs.find_item(int(gs.equipped.get(slot, 0)))
	if not cur.is_empty():
		order.append(gs.item_lane(cur))
	for l in ItemDB.lanes_for_slot(slot):
		order.append(l)
	for l in order:
		if l != own and gs.lane_blueprints.has(l) and ok.call(l):
			return l
	return ""


## v0.6: once the Infested levels are open the endgame is the gear (the farm phase):
## quality upgrades on the kit come before facilities and stills.
func _farming() -> bool:
	return int(GameState.stats["best_threat"]) >= EndgameDB.INFESTED_FROM + 1


## The best stash part above the tier worn in a slot, in a lane the strategy likes (or the worn part's lane), or a target-set piece.
func _growth_candidate(slot: String, want_set: String) -> Dictionary:
	var gs := GameState
	var worn_tier := 99
	var worn_uids := {}
	var worn_lane := ""
	var cur := gs.find_item(int(gs.equipped.get(slot, 0)))
	worn_tier = gs.item_tier(cur)
	worn_uids[int(cur.get("uid", -1))] = true
	worn_lane = gs.item_lane(cur)
	if worn_tier == 99:
		return {}
	var liked: Array = strat.get("lanes", {}).get(slot, [])
	var worn_set := gs.item_set(gs.find_item(int(gs.equipped.get(slot, 0))))
	var cand := {}
	for it in gs.stash:
		if gs.item_slot(it) != slot or worn_uids.has(int(it["uid"])) or gs.item_tier(it) <= worn_tier:
			continue
		var sid := gs.item_set(it)
		if sid != "":
			if sid != want_set:
				continue
		elif worn_set != "" and worn_set == want_set:
			continue                                 # a target-set piece is replaced by a better one, not a lane part
		elif not liked.is_empty() and not liked.has(gs.item_lane(it)) and gs.item_lane(it) != worn_lane:
			continue
		if sid == "" and slot == "chassis" and int(gs.item_archetype(it).get("mounts_set", 0)) == 1 and int(strat["mounts"]) > 1:
			continue                                 # (a one-mount set chassis gets re-forged instead)
		if cand.is_empty() or gs.item_tier(it) > gs.item_tier(cand) or (gs.item_tier(it) == gs.item_tier(cand) and int(it["quality"]) > int(cand["quality"])):
			cand = it
	return cand


func _best_owned_tier(base: String) -> int:
	var t := -1
	for it in GameState.stash:
		if it["base"] == base:
			t = maxi(t, GameState.item_tier(it))
	return t


## Equip the best item per slot by the power estimate; set pieces get a nudge
## toward completing the target set.
func _equip_best() -> void:
	var dest := _choose_dest()
	var threat := float(push.get(dest, 5.0))
	var want_set := _target_set()
	for pass_i in 2:
		for slot in ItemDB.SLOTS:
			var cur := int(GameState.equipped.get(slot, 0))
			_mounts_now = GameState.mount_count()
			var best_uid := cur
			var best_p := power(GameState.compute_loadout(), dest, threat) * _set_nudge(want_set) * _tier_nudge()
			for it in GameState.stash:
				if GameState.item_slot(it) != slot or int(it["uid"]) == cur:
					continue
				if slot == "chassis" and int(GameState.item_archetype(it).get("mounts_set", 0)) == 1 and int(strat["mounts"]) > 1:
					continue                         # v0.6: one-fuel chassis don't suit multi-tank tastes (as in crafting)
				GameState.equipped[slot] = it["uid"]
				GameState._fix_tanks()
				if slot == "chassis" and GameState.mount_count() < mini(2, int(strat["mounts"])) and _mounts_now >= 2:
					GameState.equipped[slot] = cur        # v0.6: never trade the second tank for a set piece
					GameState._fix_tanks()
					continue
				_assign_tanks()
				var p := power(GameState.compute_loadout(), dest, threat) * _set_nudge(want_set) * _tier_nudge()
				if p > best_p * 1.001:
					best_p = p
					best_uid = int(it["uid"])
				GameState.equipped[slot] = cur
				GameState._fix_tanks()
			GameState.equipped[slot] = best_uid
			GameState._fix_tanks()
			_assign_tanks()
	_wear_build(want_set)
	GameState.save_game()


## v0.6.4: the bot wears what its build wants once it has it. The power estimate can't
## see lane mechanics or set bonuses: Foundry careers wore a T3 Fan nozzle and a T3 Vent
## shroud for hours over the T4 Malevolent Lance and Insulated Foundry pieces they had
## grown (_grow_parts), so the T4 kit never completed. After the estimate has picked,
## a stash part replaces the worn one when it is a sure step up for a player following
## the build: at least the worn part's tier and quality, and either a higher tier in the
## same lane or a lane the strategy likes better (or as well, one tier up). Target-set
## pieces stay target-set pieces; a set piece in the wrong lane waits for its re-forge.
func _wear_build(want_set: String) -> void:
	var gs := GameState
	for slot in ItemDB.SLOTS:
		var cur := gs.find_item(int(gs.equipped.get(slot, 0)))
		if cur.is_empty():
			continue
		var liked: Array = strat.get("lanes", {}).get(slot, [])
		var w_tier := gs.item_tier(cur)
		var w_lane := gs.item_lane(cur)
		var w_rank := liked.find(w_lane) if liked.has(w_lane) else 99
		var w_set := gs.item_set(cur) == want_set and want_set != ""
		var best := {}
		var best_key := []
		for it in gs.stash:
			if gs.item_slot(it) != slot or int(it["uid"]) == int(cur["uid"]) or int(it["quality"]) < int(cur["quality"]):
				continue
			var tier := gs.item_tier(it)
			if tier < w_tier:
				continue
			var sid := gs.item_set(it)
			var in_set := sid != "" and sid == want_set
			if (sid != "" and not in_set) or (w_set and not in_set):
				continue
			var lane := gs.item_lane(it)
			var rank := liked.find(lane) if liked.has(lane) else 99
			var step := false
			if lane == w_lane:
				step = tier > w_tier or (in_set and not w_set)
			elif rank < 99:
				step = rank < w_rank or (rank == w_rank and (tier > w_tier or (in_set and not w_set)))
				step = step and (tier > w_tier or rank < w_rank or in_set)
			if not step:
				continue
			if slot == "chassis" and int(gs.item_archetype(it).get("mounts_set", 0)) == 1 and int(strat["mounts"]) > 1:
				continue
			var key := [tier, 1 if in_set else 0, -rank, int(it["quality"])]
			if best.is_empty() or key > best_key:
				best = it
				best_key = key
		if best.is_empty():
			continue
		var before := gs.mount_count()
		gs.equipped[slot] = best["uid"]
		gs._fix_tanks()
		if slot == "chassis" and gs.mount_count() < mini(2, int(strat["mounts"])) and before >= 2:
			gs.equipped[slot] = cur["uid"]           # never trade the second tank away
			gs._fix_tanks()
		elif int(_wore.get(slot, -1)) != int(best["uid"]):
			_wore[slot] = int(best["uid"])
			print("WEAR_BUILD run %d %s: %s T%d q%d -> %s T%d q%d%s" % [run_i, slot, w_lane, w_tier, int(cur["quality"]),
				gs.item_lane(best), gs.item_tier(best), int(best["quality"]), " (set)" if gs.item_set(best) != "" else ""])
		_assign_tanks()


## v0.6: a player chasing the endgame moves up a tier when it is close: a T4 part is
## the base every later upgrade (quality, affixes, Infested farming) builds on.
## Each tier counts 6% on top of the power estimate.
func _tier_nudge() -> float:
	var t := 0
	for slot in ItemDB.SLOTS:
		t += GameState.item_tier(GameState.find_item(int(GameState.equipped.get(slot, 0))))
	return pow(1.06, t)


func _set_nudge(want_set: String) -> float:
	if want_set == "":
		return 1.0
	var n := 0
	for slot in ItemDB.SLOTS:
		if GameState.item_set(GameState.find_item(int(GameState.equipped.get(slot, 0)))) == want_set:
			n += 1
	return 1.0 + 0.04 * n


## Mount fuels by preference (min_maxer: whatever estimates best).
func _assign_tanks() -> void:
	var gs := GameState
	var built := gs.built_fuels()
	var order := []
	if strat["fuels"].is_empty():
		var dest := _choose_dest()
		var scored := []
		for fid in built:
			var fd: Dictionary = FuelDB.FUELS[fid]
			var mix := _pool_mix(dest, float(push.get(dest, 5.0)))
			var inv := 0.0
			for pool in Enemy.POOLS:
				inv += float(mix[pool]) / maxf(float(fd["mult_" + pool]), Balance.MIN_FUEL_MULT)
			scored.append([float(fd["dmg"]) * float(fd["burn"]) / inv, fid])
		scored.sort_custom(func(a, b): return a[0] > b[0])
		for s in scored:
			order.append(s[1])
	else:
		for fid in strat["fuels"]:
			if built.has(fid):
				order.append(fid)
		for fid in built:
			if not order.has(fid):
				order.append(fid)
	for i in gs.tanks.size():
		gs.tanks[i]["fuel"] = order[i] if i < order.size() else ""
	gs._fix_tanks()


## Scrap what will never be used: duplicates and worse items, keeping set pieces of the target set.
func _tidy_stash() -> void:
	var gs := GameState
	var want_set := _target_set()
	var keep := {}
	for slot in ItemDB.SLOTS:
		keep[int(gs.equipped.get(slot, 0))] = true
	for slot in ItemDB.SLOTS:          # v0.6: and the part being grown into each slot
		var c := _growth_candidate(slot, want_set)
		if not c.is_empty():
			keep[int(c["uid"])] = true
	var by_slot := {}
	for it in gs.stash:
		if keep.has(int(it["uid"])):
			continue
		var sid := gs.item_set(it)
		if sid != "" and sid == want_set:
			continue
		var slot := gs.item_slot(it)
		by_slot[slot] = by_slot.get(slot, []) + [it]
	for slot in by_slot:
		var items: Array = by_slot[slot]
		items.sort_custom(func(a, b): return gs.item_primary_lane(a) * (1.0 + 0.1 * a["affixes"].size()) > gs.item_primary_lane(b) * (1.0 + 0.1 * b["affixes"].size()))
		for k in range(1, items.size()):
			gs.scrap(int(items[k]["uid"]))


# ======================================================================= destinations
func _choose_dest() -> String:
	var gs := GameState
	# blueprint hunting for wanted fuels, at reachable destinations
	for fid in FuelDB.ORDER:
		var bp: Dictionary = FuelDB.FUELS[fid]["blueprint"]
		if bp.is_empty() or gs.still_blueprints.has(fid) or not _wants_fuel(fid):
			continue
		if gs.dest_unlocked(bp["dest"]):
			return bp["dest"]
	var home: String = strat["home"]
	if home != "auto" and gs.dest_unlocked(home):
		return home
	if home != "auto":
		# head for the home turf's unlock: Rust Flats rep opens the Sewer Delta
		if home == "sewer_delta" and gs.dest_unlocked("rust_flats"):
			return "rust_flats"
		return "outskirts"
	# auto: the unlocked destination where the power estimate says we go deepest
	var best := "outskirts"
	var best_v := -1.0
	var lo := gs.compute_loadout()
	for d in WorldDB.DEST_ORDER:
		if not gs.dest_unlocked(d):
			continue
		var v := power(lo, d, float(push.get(d, 5.0)))
		if v > best_v:
			best_v = v
			best = d
	return best


## v0.6: the heat dial makes every level harder (+0.03 growth per notch) for more
## drops. A player climbing for depth leaves it at 0; the v0.5 bot turned it up
## from best threat 12, which put a wall at ~21 in every career. DIAL_FROM is the
## best threat (anywhere) from which this bot farms with the dial up.
const DIAL_FROM := 99


func _set_dial(dest: String) -> void:
	var best := int(GameState.best_threat_at.get(dest, 0))
	var d := GameState.dial(dest)
	if int(GameState.stats["best_threat"]) >= DIAL_FROM and best >= 12 + 3 * d and d < 5:      # (v0.9.11: the dial is gone; set_dial does nothing)
		GameState.set_dial(dest, d + 1)
	elif int(GameState.stats["best_threat"]) < DIAL_FROM and d > 0:
		GameState.set_dial(dest, 0)


# ======================================================================= kitchen
func _kitchen() -> void:
	var gs := GameState
	var fac := gs.target_faction()
	# brew while pots are free
	for k in 4:
		if gs.pots.size() >= gs.pot_count():
			break
		var plan := _best_brew(fac)
		if plan.is_empty() or not gs.brew(plan[0], plan[1], [0, 0, 0]):
			break
	# sauce the raw meat
	while not gs.sauces.is_empty() and not gs.raw_meat.is_empty():
		if gs.apply_sauce(0) <= 0:
			break
	# stale raw meat goes to the shoggoth
	var stale := false
	for l in gs.raw_meat:
		if float(l["fresh"]) < 0.55:
			stale = true
	if stale or gs.raw_meat.size() > 40:
		gs.feed_shoggoth()


func _best_brew(fac: String) -> Array:
	var gs := GameState
	var have := []
	for ing in gs.ingredients:
		for n in mini(3, int(gs.ingredients[ing])):
			have.append(ing)
	var best := []
	var best_v := -1.0
	var t := gs.now()
	for rid in gs.recipes:
		var slots := int(WorldDB.RECIPES[rid]["slots"])
		if have.size() < slots:
			continue
		for combo in _combos(have, slots, 0, []):
			if not gs.can_brew(rid, combo):
				continue
			var taste := gs.recipe_taste(rid, combo, [0, 0, 0])
			var v := Market.fit(taste, fac, t) * float(WorldDB.RECIPES[rid].get("value", 1.0))
			if v > best_v:
				best_v = v
				best = [rid, combo]
	return best


func _combos(pool: Array, k: int, start: int, cur: Array) -> Array:
	if cur.size() == k:
		return [cur.duplicate()]
	var out_l := []
	var seen := {}
	for i in range(start, pool.size()):
		if seen.has(pool[i]):
			continue
		seen[pool[i]] = true
		cur.append(pool[i])
		out_l.append_array(_combos(pool, k, i + 1, cur))
		cur.pop_back()
		if out_l.size() > 200:
			break
	return out_l
