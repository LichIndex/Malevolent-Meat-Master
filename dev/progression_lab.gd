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
	"lard_grease":      {"fuels": ["fuel_lard"], "set": "grease", "lanes": {"nozzle": ["bloom", "fan"], "line": ["gusher"], "igniter": ["flash", "smoulder"]}, "home": "outskirts", "mounts": 2},
	"thermite_foundry": {"fuels": ["fuel_thermite", "fuel_lard"], "set": "foundry", "lanes": {"nozzle": ["lance", "fan"], "pump": ["booster"], "shroud": ["insulated", "heatsink"]}, "home": "rust_flats", "mounts": 2},
	"ion_tesla":        {"fuels": ["fuel_ion", "fuel_lard"], "set": "tesla", "lanes": {"nozzle": ["lance", "fan"], "filter": ["catalyst", "distiller"], "igniter": ["stoker", "smoulder"]}, "home": "glow_crater", "mounts": 2},
	"napalm_glacier":   {"fuels": ["fuel_napalm", "fuel_lard"], "set": "glacier", "lanes": {"nozzle": ["fan", "lance"], "igniter": ["smoulder"], "filter": ["mesh", "distiller"]}, "home": "sewer_delta", "mounts": 2},
	"hooch_hellmouth":  {"fuels": ["fuel_hooch", "fuel_lard"], "set": "hellmouth", "lanes": {"nozzle": ["bloom", "fan"], "shroud": ["insulated"], "pump": ["booster"]}, "home": "outskirts", "mounts": 2},
	"three_tanks":      {"fuels": ["fuel_thermite", "fuel_ion", "fuel_napalm", "fuel_lard", "fuel_hooch"], "set": "", "lanes": {"chassis": ["rack", "carousel"], "nozzle": ["fan", "lance"]}, "home": "auto", "mounts": 3},
	"min_maxer":        {"fuels": [], "set": "auto", "lanes": {}, "home": "auto", "mounts": 3},
}
const HUB_MINUTES := 4.0             # time spent in the hub between runs
const BREAK_EVERY := 15              # runs per play session
const BREAK_HOURS := 10.0            # offline between sessions
const PUSH_CAP := 30.0               # highest threat the bot pushes to; runs past it only cost lab time

var strat: Dictionary
var strat_name := "min_maxer"
var runs_total := 120
var run_i := 0
var run: RunController
var bot: LabBot
var out: FileAccess
var push := {}                       # dest -> threat to push to before calling the truck
var _called := false
var _hp_start := 10
var rng := RandomNumberGenerator.new()
var hours := 0.0
var _wall := 0
var _spent := {}


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	strat_name = args.get("strategy", "min_maxer")
	strat = STRATEGIES[strat_name]
	runs_total = int(args.get("runs", "120"))
	var sd := int(args.get("seed", "1"))
	rng.seed = sd
	RunController.sim = true
	GameState.save_path = "user://career_%d.json" % OS.get_process_id()
	GameState.new_game()
	GameState.rng.seed = sd * 7919 + 13
	GameState.time_offset = 0.0
	out = FileAccess.open(args.get("out", "user://career.csv"), FileAccess.WRITE)
	out.store_line("strategy,seed,run,hours,dest,dial,end,threat,time,kills,cash,scrap,bits,chem,best_threat,best_here,flow,cone,range,power,fuels,sets,behaviors,quality_avg,tier_avg,stills,upgrades,stash,spent_gear,spent_stills,spent_upgrades,spent_kitchen,sales_cash,cats,shards,set_blueprints,still_blueprints,cat_cash,shoggoth_cash,cuts_sold,run_cuts,cooked_stock,sauced_stock,smoker_cap,counter,kitchen")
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
	var r: Dictionary = GameState.last_run
	var dest: String = r["dest"]
	if r["extracted"]:
		# an untouched pig pushes harder next time; capped at PUSH_CAP (the career is won by then)
		var step := 2.0 if run.player.hp >= Balance.PLAYER_MAX_HP else 1.0
		push[dest] = minf(PUSH_CAP, maxf(float(push[dest]), float(r["threat"])) + step)
	else:
		push[dest] = maxf(3.0, float(r["threat"]) - 2.0)
	run_i += 1
	_pass_time(float(r["time"]) / 3600.0)       # the counter sells while you fight
	_record(r)
	var old := run
	run = null
	old.queue_free()
	if run_i >= runs_total:
		out.close()
		print("career %s done: %d runs, %.1f game hours, best threat %d, wall %.0fs" % [strat_name, run_i, hours,
			int(GameState.stats["best_threat"]), (Time.get_ticks_msec() - _wall) / 1000.0])
		get_tree().quit()
		return
	_pass_time(HUB_MINUTES / 60.0)
	if run_i % BREAK_EVERY == 0:
		_pass_time(BREAK_HOURS)
	_hub_turn()
	_start_run.call_deferred()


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
	var row := [strat_name, rng.seed, run_i, "%.2f" % hours, r["dest"], GameState.dial(r["dest"]),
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
			tot[pool] += float(w[id]) * float(EnemyDB.TYPES[id][pool]) * pow(float(d["growth"][pool]) + Balance.HEAT_DIAL_GROWTH * GameState.dial(dest), threat)
	var s: float = tot["shield"] + tot["armor"] + tot["health"]
	for pool in tot:
		tot[pool] = tot[pool] / maxf(s, 0.001)
	return tot


func _cur_power(dest := "") -> float:
	var dd := dest if dest != "" else _choose_dest()
	return power(GameState.compute_loadout(), dd, float(push.get(dd, 5.0)))


# ======================================================================= hub turn
func _hub_turn() -> void:
	# cats queue up while the bot is in the hub: high-five them all
	while not GameState.cat_queue.is_empty():
		GameState.high_five()
	_kitchen()
	_tidy_stash()
	_equip_best()
	for i in 60:
		if not _buy_one():
			break
	_kitchen()
	_equip_best()
	_assign_tanks()


func _pay_tag(kind: String, cost: Dictionary) -> void:
	_spent[kind] = int(_spent.get(kind, 0)) + int(cost.get("cash", 0))


## Every affordable thing worth buying, cheapest per unit of priority first.
func _buy_one() -> bool:
	var opts := []                   # [priority, cost, kind, callable]
	var gs := GameState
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
	# still and tank levels, attachments for fuels that are mounted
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
	# crafting: the next tier for each slot
	for slot in ItemDB.SLOTS:
		var base := _next_part(slot)
		if base != "":
			opts.append([4.0, gs.craft_cost(base), "gear", _craft.bind(base)])
	var mod := _next_part("tankmod")
	if mod != "":
		opts.append([2.0, gs.craft_cost(mod), "gear", _craft.bind(mod)])
	# set pieces: blueprints with shards, then craft
	var want_set := _target_set()
	if want_set != "":
		for pid in SetDB.SETS[want_set]["pieces"]:
			if not gs.set_blueprints.has(pid):
				if gs.shards >= Balance.SET_BLUEPRINT_COST:
					opts.append([6.0, {"shards": Balance.SET_BLUEPRINT_COST}, "gear", gs.buy_set_blueprint.bind(pid)])
			elif not _owns(pid):
				opts.append([5.0, gs.craft_cost(pid), "gear", _craft_set.bind(pid)])
	# quality upgrades on equipped parts
	for slot in ItemDB.SLOTS:
		var it := gs.find_item(int(gs.equipped.get(slot, 0)))
		if not it.is_empty() and int(it["quality"]) < 4:
			opts.append([1.2, gs.upgrade_quality_cost(it), "gear", gs.upgrade_quality.bind(int(it["uid"]))])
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
		if not _mats_ok(cost):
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
	var cur_tier := -1
	if slot == "tankmod":
		for t in gs.tanks:
			var mi := gs.find_item(int(t["mod"]))
			cur_tier = maxi(cur_tier, gs.item_tier(mi) if not mi.is_empty() else -1)
	else:
		cur_tier = gs.item_tier(gs.find_item(int(gs.equipped.get(slot, 0))))
	var top := gs.max_craft_tier()
	if cur_tier >= top:
		return ""
	var liked: Array = strat.get("lanes", {}).get(slot, [])
	var order := liked.duplicate()
	for l in ItemDB.lanes_for_slot(slot):
		if not order.has(l):
			order.append(l)
	for tier in range(cur_tier + 1, top + 1):
		for lane in order:
			if not gs.can_craft_lane(lane, tier):
				continue
			if slot == "chassis" and int(ItemDB.ARCHETYPES[lane].get("mounts_set", 0)) == 1 and int(strat["mounts"]) > 1:
				continue                             # one-fuel chassis don't suit multi-tank tastes
			var base := ItemDB.lane_part(lane, tier)
			if not _owns(base):
				return base
	return ""


func _craft(base: String) -> bool:
	return not GameState.craft(base).is_empty()


func _craft_set(pid: String) -> bool:
	return not GameState.craft_set_piece(pid).is_empty()


## Equip the best item per slot by the power estimate; set pieces get a nudge
## toward completing the target set.
func _equip_best() -> void:
	var dest := _choose_dest()
	var threat := float(push.get(dest, 5.0))
	var want_set := _target_set()
	for pass_i in 2:
		for slot in ItemDB.SLOTS:
			var cur := int(GameState.equipped.get(slot, 0))
			var best_uid := cur
			var best_p := power(GameState.compute_loadout(), dest, threat) * _set_nudge(want_set)
			for it in GameState.stash:
				if GameState.item_slot(it) != slot or int(it["uid"]) == cur:
					continue
				GameState.equipped[slot] = it["uid"]
				GameState._fix_tanks()
				_assign_tanks()
				var p := power(GameState.compute_loadout(), dest, threat) * _set_nudge(want_set)
				if p > best_p * 1.001:
					best_p = p
					best_uid = int(it["uid"])
				GameState.equipped[slot] = cur
				GameState._fix_tanks()
			GameState.equipped[slot] = best_uid
			GameState._fix_tanks()
			_assign_tanks()
	GameState.save_game()


func _set_nudge(want_set: String) -> float:
	if want_set == "":
		return 1.0
	var n := 0
	for slot in ItemDB.SLOTS:
		if GameState.item_set(GameState.find_item(int(GameState.equipped.get(slot, 0)))) == want_set:
			n += 1
	return 1.0 + 0.04 * n


## Mount fuels by preference (min_maxer: whatever estimates best) and the biggest tank mods.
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
	var mods := []
	for it in gs.stash:
		if gs.item_slot(it) == "tankmod":
			mods.append(it)
	mods.sort_custom(func(a, b): return gs.item_primary_lane(a) > gs.item_primary_lane(b))
	for i in gs.tanks.size():
		gs.tanks[i]["fuel"] = order[i] if i < order.size() else ""
		gs.tanks[i]["mod"] = int(mods[i]["uid"]) if i < mods.size() else 0
	gs._fix_tanks()


## Scrap what will never be used: duplicates and worse items, keeping set pieces of the target set.
func _tidy_stash() -> void:
	var gs := GameState
	var want_set := _target_set()
	var keep := {}
	for slot in ItemDB.SLOTS:
		keep[int(gs.equipped.get(slot, 0))] = true
	for t in gs.tanks:
		keep[int(t["mod"])] = true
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
		var spare := 2 if slot == "tankmod" else 1
		for k in range(spare, items.size()):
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


func _set_dial(dest: String) -> void:
	# turn the heat up once the push target outruns the destination's best by a margin
	var best := int(GameState.best_threat_at.get(dest, 0))
	var d := GameState.dial(dest)
	if best >= 12 + 3 * d and d < Balance.HEAT_DIAL_MAX:
		GameState.set_dial(dest, d + 1)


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
