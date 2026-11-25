extends Node
## v0.9.90: a career from a fresh save, played the way the game is built to be left alone. Real runs (visuals
## off) with the game's own Shoggoth at the controls and calling the truck; between them the game's own hands
## work as they do in play: the Magic 8-Ball picks every run and builds, the Overseer buys the Smokehouse, the
## chef runs the kitchen. The "player" does only what no hand does: hires them, orders a build in the Showroom
## when it opens (the first one is MY BUILD), high-fives the cats, hires a crew, picks a still's attachments,
## and switches the 8-Ball back on when it stops.
##
##   godot --headless --path . --fixed-fps 60 res://dev/career_lab.tscn -- build=oven_mitts_lard seed=1 hours=30 out=/abs/c.csv events=/abs/c.jsonl
##
## Arguments: keep (THE HANDS KEEP in Sprinkles; left out: the game's default), truck (-1 AUTO, 0 only when hurt,
## N at threat N), help (1: the player presses CRAFT WHAT I CAN on MY BUILD before every run), build (an ad's id), next (ads ordered once MY BUILD is finished, comma separated), seed, hours (of
## game time), cats (0: nobody high-fives), crew (0: no cats hired), checkin (seconds the player takes to notice a
## stopped 8-Ball, 600), stopdone (1: end the career an hour after the last build is finished).
## One CSV row a run; one JSON line an event (a milestone, a stop, a pause).
## Never touches the real save (user://careerlab_<pid>.json).

const RESULT_SECS := 6.0             # the result screen, before it leaves by itself
const RUN_CAP := 3600.0              # a run that long is ended (the truck is called)
const BEATS := [3, 5, 6, 8, 10, 12, 15, 18, 20, 21, 24, 25, 28, 30, 33, 35, 38, 40, 45, 50]

var G
var build := "oven_mitts_lard"
var next_ads := []
var hours := 30.0
var cats := true
var crew := true
var checkin := 600.0
var stopdone := true
var seed_n := 1
var rng := RandomNumberGenerator.new()
var out: FileAccess
var ev: FileAccess
var run: RunController
var rem: ShoggothRemote
var _t := 0.0                        # game seconds since the career began
var _hub_left := 2.0
var _runs := 0
var _deaths := 0
var _stops := 0
var _idle := 0
var _plan := {}
var _seen := {}                      # events said once
var _was_paused := {}
var _done_at := -1.0
var _wall0 := 0
var _run_ms := 0
var _mark := 0
var _stopped := false
var _ordered := false
var _keep := -1
var _truck := -1.0
var _help := false
var _helped := 0
var _load := ""                      # load=: the career goes on from this save (a copy; the file is not written)
var _then := ""                      # then=: the build the player orders and makes MY BUILD when the hands have nothing left for the first
var _save := ""                      # save=: the save is written here at the end (and at snap= hours, as <save>.h<N>.json)
var _snaps := []
var _sell := ""                      # sell=first|h8|finish: when the player sells the truck (v0.9.92, the New Truck careers)
var _trucks := 3                     # trucks=: the career ends when this many trucks have met that
var _sold := 0
var _truck_t0 := 0.0
var _truck_runs0 := 0
var _kit_next := 0.0                 # a kit and ledger event every KIT_EVERY game seconds
const KIT_EVERY := 7200.0


func _ready() -> void:
	G = GameState
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	build = String(args.get("build", build))
	# v0.9.91: numbers to try, "tune=t5:22;set4:1,9,18;set5:5,18,27;exo:5,20;tcost:2000,...;tcap:0,0,4,6,8,10;fplace:200;ftrophy:1000;savestep:1;showroom:4;t1:0.5"
	for kv in String(args.get("tune", "")).split(";", false):
		var p := kv.split(":")
		if p.size() < 2:
			continue
		var nums := []
		for x in p[1].split(",", false):
			nums.append(float(x))
		match p[0]:
			"t5": Balance.TIER_UNLOCK[5] = int(nums[0])
			"set4": RecipeDB.SET_STEP[4] = nums.map(func(v): return int(v))
			"set5": RecipeDB.SET_STEP[5] = nums.map(func(v): return int(v))
			"exo": RecipeDB.EXOTIC = nums.map(func(v): return int(v))
			"tcost": Balance.TEMPER_CASH_TABLE = nums.map(func(v): return int(v))
			"tcap": Balance.TEMPER_TIER_CAP = nums.map(func(v): return int(v))
			"fplace": Balance.FAVOR_PLACE = int(nums[0])
			"ftrophy": Balance.FAVOR_TROPHY = int(nums[0])
			"savestep": Balance.SAVE_NEXT_STEP = nums[0] > 0.5
			"showroom": Balance.SHOWROOM_RUNS = int(nums[0])
			"t1": Balance.TIER1_CASH_MULT = nums[0]
			"plain": Balance.PLAIN_DROP = [nums[0], nums[1]]
			"exotier": Balance.EXOTIC_AFTER_TIER = int(nums[0])
			"saveruns": Balance.SAVE_STEP_RUNS = nums[0]
			_: push_error("career_lab: unknown tune %s" % p[0])
	next_ads = Array(String(args.get("next", "")).split(",", false))
	hours = float(args.get("hours", "30"))
	cats = String(args.get("cats", "1")) != "0"
	crew = String(args.get("crew", "1")) != "0"
	checkin = float(args.get("checkin", "600"))
	stopdone = String(args.get("stopdone", "1")) != "0"
	seed_n = int(args.get("seed", "1"))
	_keep = int(args.get("keep", "-1"))
	_truck = float(args.get("truck", "-1"))
	_help = String(args.get("help", "0")) != "0"
	_save = String(args.get("save", ""))
	_load = String(args.get("load", ""))
	_then = String(args.get("then", ""))
	_sell = String(args.get("sell", ""))
	_trucks = int(args.get("trucks", "3"))
	for h in String(args.get("snap", "")).split(",", false):
		_snaps.append(float(h))
	rng.seed = seed_n
	RunController.sim = true
	RunController.sim_start_threat = 0.0
	G.save_path = "user://careerlab_%d.json" % OS.get_process_id()
	G.slot_base = G.save_path
	G.new_game()
	G.autosave = false
	G.rng.seed = seed_n * 7919 + 13
	G.time_offset = 0.0
	if _load != "":                              # a career that goes on: the clock picks up where the save left it
		DirAccess.copy_absolute(_load, ProjectSettings.globalize_path(G.save_path))
		var raw = JSON.parse_string(FileAccess.get_file_as_string(_load))
		if raw is Dictionary:
			G.time_offset = float(raw.get("last_tick", Time.get_unix_time_from_system())) - Time.get_unix_time_from_system()
		G.load_game()
		G.autosave = false
		_ordered = not G.my_build().is_empty()
		build = String(G.my_build().get("id", build))
	out = FileAccess.open(String(args.get("out", "user://careerlab.csv")), FileAccess.WRITE)
	out.store_line("build,seed,run,t,dest,start,threat,end,called,secs,kills,bosses,goal_kind,goal,why,best,best_here,hold,cash,scrap,bits,chem,named,named_kinds,exo_mats,favor,rep,stash,tier_min,tier_mean,q_mean,set_worn,key,exotic,needs,short,steps,status,upgrades,stills,dests,crew,crafted,bought,deaths,stops,meat_earned,named_runs,named_cats,named_crew,capped,armor,helped,klevel,ktemper,named_favor")
	ev = FileAccess.open(String(args.get("events", "user://careerlab.jsonl")), FileAccess.WRITE)
	_wall0 = Time.get_ticks_msec()
	# the hands, from the first minute: the 8-Ball is a line on the Map tab, free
	if _keep >= 0:                               # THE HANDS KEEP, as the player sets it (the default is 5,000)
		G.set_keep_cash(_keep)
	if _load == "":
		G.remote_truck = _truck                  # when the Shoggoth starts the truck: -1 AUTO (the default), 0 only when hurt, N at threat N
		G.set_remote(true)
		G.hire_eightball()
	G.set_eightball(true)
	_event("start", {"build": build, "seed": seed_n, "hands": G.kit_hands, "keep": G.keep_cash})


func _process(delta: float) -> void:
	G.time_offset += delta               # the clock follows the game, not the wall (a career is flown many times faster)
	_t += delta
	if run != null:
		if run._finished:
			_after_run()
		elif run.elapsed - run.start_elapsed > RUN_CAP and run.state == RunController.State.RUNNING:
			run.start_extraction()
		return
	_hub_left -= delta
	if _hub_left <= 0.0:
		_next()


# ======================================================================= the player
## What no hand does. Called once before every run.
func _player() -> void:
	if not G.tab_open("production") and int(G.stats.get("runs", 0)) < 1:
		return
	if G.overseer.is_empty() and G.tab_open("production"):
		G.hire_overseer()
		_event("hired", {"who": "the Overseer"})
	if G.chef.is_empty() and G.tab_open("production"):
		G.hire_chef()
		_event("hired", {"who": "the chef"})
	# the crew, then the cats left at the counter
	if crew:
		while G.can_hire() and G.cash - int(G.crew_hire_cost().get("cash", 0)) >= maxi(G.keep_cash, 5000):
			if G.hire_cat().is_empty():
				break
			_event("hired", {"who": "a cat", "crew": G.crew.size()})
		if not G.crew.is_empty() and not bool(G.eightball.get("crew_farm", false)):
			G.set_crew_farm(true)
	if cats:
		while not G.cat_queue.is_empty():
			if G.high_five().is_empty():
				break
	# a still's free attachment places (the Overseer levels them; it never picks one)
	for i in G.plots.size():
		var p: Dictionary = G.plots[i]
		if String(p.get("fuel", "")) == "":
			continue
		for sub in 4:
			if not G.subslot_open(i, sub) or p["attach"][sub] != null:
				continue
			var aid := _attachment_for(String(p["fuel"]), String(FuelDB.SUBSLOT_KINDS[sub]))
			# (v0.9.90: and nothing the Overseer would not: what MY BUILD's first tier waits on stays)
			if G.can_afford(G.attachment_cost(aid, 0)) and G.overseer_affords(G.attachment_cost(aid, 0)) and G.cash - int(G.attachment_cost(aid, 0).get("cash", 0)) >= maxi(G.keep_cash, 5000):
				G.set_attachment(i, sub, aid)
	# the Showroom: the build, once (the first order is MY BUILD)
	if not _ordered and G.tab_open("showroom"):
		_ordered = true
		G.order_ad(build)
		_event("ordered", {"ad": build, "product": String(BuildAds.get_ad(build).get("product", build)), "my_build": String(G.my_build().get("id", ""))})
		_plan_event()
	# a player who builds by hand: CRAFT WHAT I CAN on MY BUILD (no reserve held back, as the button does)
	if _help and _ordered and not G.my_build().is_empty():
		_helped += (G.craft_for_ad(G.my_build()) as Array).size()
	# the next build, the way a player would: the 8-Ball says nothing more can be raised, so they order another
	# and make it MY BUILD
	if _then != "" and _ordered and not G.my_build().is_empty():
		var why := String(G.my_build_status().get("why", ""))
		if G.my_build_finished() or why.contains("nothing more can be raised"):
			G.order_ad(_then)
			G.set_wear(_then)
			_event("ordered", {"ad": _then, "product": String(BuildAds.get_ad(_then).get("product", _then)), "after": why, "my_build": String(G.my_build().get("id", ""))})
			build = _then
			_then = ""
			_seen = {}
			_plan_event()
	# the builds after it, when MY BUILD is finished
	if _ordered and G.my_build_finished() and not next_ads.is_empty():
		for a in next_ads:
			G.order_ad(String(a))
			_event("ordered", {"ad": String(a), "product": String(BuildAds.get_ad(String(a)).get("product", a)), "after": "MY BUILD finished"})
		next_ads = []


func _attachment_for(fid: String, kind: String) -> String:
	if kind == "regen":
		return "drip_feeder"
	var fd: Dictionary = FuelDB.FUELS[fid]
	if float(fd["heat"]) >= 1.2:
		return "cool_runner"
	return "potency_mixer"


# ======================================================================= a run
func _next() -> void:
	_player()
	_milestones()
	if _t >= _kit_next:
		_kit_next = _t + KIT_EVERY
		_kit_event()
		_ledger_event()
	while not _snaps.is_empty() and _t >= float(_snaps[0]) * 3600.0:
		_write_save("%s.h%d.json" % [_save, int(_snaps[0])])
		_snaps.remove_at(0)
	if _sell != "" and _sell_due():
		if _sell_truck():
			return
	if _t >= hours * 3600.0 or (stopdone and _done_at >= 0.0 and _t - _done_at >= 3600.0):
		_finish()
		return
	if not G.eightball_on():
		if not _stopped:                         # it stopped: the player notices after a while
			_stopped = true
			_stops += 1
			_event("stop", {"notice": G.eb_notice, "status": _goal_lines()})
			_hub_left = checkin
			return
		_stopped = false
		G.clear_eb_notice()
		G.set_eightball(true)
	var nx: Dictionary = G.eightball_next()
	var g: Dictionary = nx.get("goal", {})
	var p: Dictionary = nx.get("plan", {})
	var dest := String(G.eightball_start())
	if dest == "" or not G.eightball_on():
		_idle += 1
		if not G.eightball_on():                 # (it switched itself off: the stop is filed on the next turn)
			_hub_left = 1.0
			return
		_event("nothing", {"notice": G.eb_notice, "status": _goal_lines()})
		G.clear_eb_notice()
		_hub_left = 120.0
		return
	_plan = {"kind": G.goal_kind(g) if not g.is_empty() else "idle", "goal": G.goal_label(g) if not g.is_empty() else "", "why": String(p.get("why", nx.get("reason", "")))}
	G.prepare_run()
	RunController.sim_seed = rng.randi()
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	rem = ShoggothRemote.new()                    # the 8-Ball's runs are Shoggoth runs: it drives, calls the truck, eats its fifth
	run.add_child(rem)
	run.remote = rem
	run.eb_run = true
	rem.setup(run, true)
	_mark = Time.get_ticks_msec()


func _after_run() -> void:
	_run_ms += Time.get_ticks_msec() - _mark
	var r: Dictionary = G.last_run
	_runs += 1
	if not bool(r.get("extracted", false)):
		_deaths += 1
	_record(r)
	var old := run
	run = null
	rem = null
	old.queue_free()
	_hub_left = RESULT_SECS + float(G.eightball_delay())


func _record(r: Dictionary) -> void:
	var dest := String(r.get("dest", ""))
	var k := _kit()
	var ad: Dictionary = G.my_build()
	var needs: Array = G.ad_needs(ad) if not ad.is_empty() else []
	var short := 0
	for n in needs:
		short += int(n["short"])
	var steps: Array = G.eightball_craft_plan(ad) if not ad.is_empty() else []
	var st: Dictionary = G.my_build_status() if not ad.is_empty() else {}
	var named := 0
	for id in G.named:
		named += int(G.named[id])
	var exo := 0
	for id in G.exo_mats:
		exo += int(G.exo_mats[id])
	var favor := 0.0
	for f in G.favor:
		favor += float(G.favor[f])
	var rep := 0.0
	for f in G.rep:
		rep += float(G.rep[f])
	var ups := 0
	for u in G.upgrades:
		ups += int(G.upgrades[u])
	var stills := 0
	for p in G.plots:
		if String(p.get("fuel", "")) != "":
			stills += 1
	var dests := 0
	for d in WorldDB.DEST_ORDER:
		if G.dest_unlocked(d):
			dests += 1
	var row := [build, seed_n, _runs, int(_t), dest, int(r.get("start_threat", 0)), "%.1f" % float(r.get("threat_f", r.get("threat", 0))),
		"out" if bool(r.get("extracted", false)) else "dead", _q(String(r.get("remote_called", ""))), int(float(r.get("time", 0.0))), int(r.get("kills", 0)), int(r.get("bosses", 0)),
		_plan.get("kind", ""), _q(String(_plan.get("goal", ""))), _q(String(_plan.get("why", ""))),
		int(G.stats.get("best_threat", 0)), int(G.best_threat_at.get(dest, 0)), "%.1f" % float(G.shog_hold(G.compute_loadout(), dest)),
		G.cash, int(G.mats["scrap"]), int(G.mats["bits"]), int(G.mats["chem"]), named, G.named.size(), exo, int(favor), int(rep), G.stash.size(),
		k["tmin"], "%.2f" % k["tmean"], "%.2f" % k["qmean"], k["set"], k["key"], k["exotic"], needs.size(), short, steps.size(), _q(String(st.get("why", ""))),
		ups, stills, dests, G.crew.size(), int(G.eightball.get("crafted", 0)), int(G.overseer.get("bought", 0)) if not G.overseer.is_empty() else 0, _deaths, _stops,
		int(G.last_run_earned), _named_from("runs"), _named_from("cats"), _named_from("crew trips"), int(_capped()), G.owned_armors.size(), _helped, _klevel(), _ktemper(), _named_from("favor")]
	out.store_line(",".join(PackedStringArray(row.map(func(x): return str(x)))))
	out.flush()
	if not bool(r.get("extracted", false)):
		_event("death", {"dest": dest, "threat": float(r.get("threat_f", 0.0)), "goal": _plan.get("goal", "")})
	if bool(r.get("goal_paused", false)):
		_event("paused", {"goal": str(r.get("goal", "")), "status": _goal_lines()})


## Named materials won so far from one source (the ledger's tag).
func _named_from(tag: String) -> int:
	var n := 0.0
	for id in RecipeDB.all_ids():
		n += float((G.ledger.get(id, {}) as Dictionary).get("in", {}).get(tag, 0.0))
	return int(n)


## Scrap, Bits and Chemicals the shed's cap turned away so far.
func _capped() -> float:
	var n := 0.0
	for m in ["scrap", "bits", "chem"]:
		n += float((G.ledger.get(m, {}) as Dictionary).get("capped", 0.0))
	return n


func _ledger_event() -> void:
	var d := {}
	for res in ["cash", "scrap", "bits", "chem"]:
		var r: Dictionary = G.ledger.get(res, {})
		d[res] = {"in": r.get("in", {}), "out": r.get("out", {}), "capped": r.get("capped", 0.0)}
	var by := {}
	for id in RecipeDB.all_ids():
		var r2: Dictionary = G.ledger.get(id, {})
		for tag in r2.get("in", {}):
			by[tag] = float(by.get(tag, 0.0)) + float(r2["in"][tag])
	d["named_in"] = by
	d["named_held"] = G.named.duplicate()
	_event("ledger", d)


func _q(s: String) -> String:
	return "\"" + s.replace("\"", "'").replace("\n", " ") + "\""


## The worn kit: tiers, quality, how many pieces of MY BUILD's set, its keystone, its exotic.
func _kit() -> Dictionary:
	var ad: Dictionary = G.my_build()
	var want_set := String(ad.get("set", "")) if not ad.is_empty() else ""
	var tmin := 9
	var tsum := 0.0
	var qsum := 0.0
	var n := 0
	var in_set := 0
	var key := 0
	var exotic := 0
	for slot in ItemDB.SLOTS:
		var it: Dictionary = G.find_item(int(G.equipped.get(slot, 0)))
		if it.is_empty():
			tmin = 0
			continue
		n += 1
		var t: int = G.item_tier(it)
		tmin = mini(tmin, t)
		tsum += t
		qsum += int(it.get("quality", 0))
		if want_set != "" and G.item_set(it) == want_set:
			in_set += 1
		if ItemDB.part_def(String(it.get("base", ""))).has("keystone"):
			key = 1
		if G.is_exotic(it):
			exotic = 1
	return {"tmin": tmin if n > 0 else 0, "tmean": tsum / maxf(1.0, n), "qmean": qsum / maxf(1.0, n), "set": in_set, "key": key, "exotic": exotic}


## MY BUILD's plan as the 8-Ball has it: every step, done or not, and where a run goes for it.
func _plan_event() -> void:
	var ad: Dictionary = G.my_build()
	if ad.is_empty():
		return
	var steps := []
	for st in G.ad_plan(ad):
		steps.append("%s%s %s%s" % ["[x] " if bool(st.get("done", false)) else "[ ] ", String(st.get("kind", "")), String(st.get("text", "")).to_lower(),
			"" if bool(st.get("farm", false)) else " (not a run's job)"])
	_event("plan", {"tier": G.order_tier(), "steps": steps, "bill": G.ad_needs(ad).map(func(n): return "%d %s (%s)" % [int(n["short"]), String(n["name"]), ", ".join(PackedStringArray(n["places"]))])})


func _goal_lines() -> Array:
	var out_l := []
	for g in G.goals():
		out_l.append("%s: %s%s" % [G.goal_label(g), G.goal_status(g, "eb"), " (PAUSED)" if G.goal_paused(g) else ""])
	return out_l


# ======================================================================= events
func _event(kind: String, data: Dictionary) -> void:
	var d := {"t": int(_t), "run": _runs, "ev": kind, "best": int(G.stats.get("best_threat", 0)), "for": build}
	d.merge(data)
	ev.store_line(JSON.stringify(d))
	ev.flush()


func _once(key: String, kind: String, data: Dictionary) -> void:
	if _seen.has(key):
		return
	_seen[key] = true
	_event(kind, data)


func _milestones() -> void:
	for tab in ["craft", "production", "refine", "crew", "showroom"]:
		if G.tab_open(tab):
			_once("tab_" + tab, "tab", {"tab": tab})
	var best := int(G.stats.get("best_threat", 0))
	for b in BEATS:
		if best >= b:
			_once("best_%d" % b, "threat", {"level": b})
	for d in WorldDB.DEST_ORDER:
		if G.dest_unlocked(d):
			_once("dest_" + d, "place", {"dest": d})
	for p in G.plots:
		if String(p.get("fuel", "")) != "":
			_once("still_" + String(p["fuel"]), "still", {"fuel": String(p["fuel"])})
	for fid in G.still_blueprints:
		_once("bp_" + String(fid), "blueprint", {"fuel": String(fid)})
	var k := _kit()
	for t in range(2, 6):
		if int(k["tmin"]) >= t:
			_once("tier_%d" % t, "tier", {"every slot at": t})
	for n in range(1, 6):
		if int(k["set"]) >= n:
			_once("set_%d" % n, "set", {"pieces worn": n})
	if int(k["key"]) == 1:
		_once("key", "keystone", {})
	if int(k["exotic"]) == 1:
		_once("exotic", "exotic", {})
	for g in G.goals():
		var lbl := String(G.goal_label(g))
		var paused := bool(G.goal_paused(g))
		if paused and not bool(_was_paused.get(lbl, false)):
			_event("goal_paused", {"goal": lbl, "status": String(G.goal_status(g, "eb"))})
		_was_paused[lbl] = paused
	if _ordered and not G.my_build().is_empty() and G.my_build_finished():
		if not _seen.has("finished"):
			_seen["finished"] = true
			_event("finished", {"build": String(G.my_build().get("product", ""))})
			_ledger_event()
		if next_ads.is_empty() and G.next_build().is_empty() and _done_at < 0.0:
			_done_at = _t


## The worn parts one by one, the tanks, and what waits in the stash for MY BUILD (its exotic, its keystone).
func _kit_event() -> void:
	var ad: Dictionary = G.my_build()
	var worn := {}
	for slot in ItemDB.SLOTS:
		var it: Dictionary = G.find_item(int(G.equipped.get(slot, 0)))
		worn[slot] = _part_line(it, ad)
	var wait := []
	for it in G.stash:
		if int(G.equipped.get(G.item_slot(it), 0)) == int(it["uid"]):
			continue
		if G.is_exotic(it) or ItemDB.part_def(String(it.get("base", ""))).has("keystone") or G.item_set(it) != "":
			wait.append(_part_line(it, ad) + " score %+.1f" % float(G.part_score(it)))
	var st: Dictionary = G.my_build_status() if not ad.is_empty() else {}
	_event("kit", {"worn": worn, "tanks": G.tanks.map(func(t): return String(t["fuel"])), "waiting": wait, "status": String(st.get("why", "")),
		"lacks": st.get("lacks", []), "hold": float(G.shog_hold(G.compute_loadout(), String(ad.get("dest", "outskirts")) if not ad.is_empty() else "outskirts")),
		"cash": G.cash, "floor": G.hands_floor(), "overseer_next": _overseer_next()})


func _part_line(it: Dictionary, _ad: Dictionary) -> String:
	if it.is_empty():
		return "(empty)"
	var kind := "exotic" if G.is_exotic(it) else ("keystone" if ItemDB.part_def(String(it.get("base", ""))).has("keystone") else ("set " + String(G.item_set(it)) if G.item_set(it) != "" else "part"))
	return "%s [%s, %s lane, T%d%s, q%d, temper %d, level %d]" % [G.item_name(it), kind, String(G.item_lane(it)), int(G.item_tier(it)), "+" if G.item_plus(it) else "",
		int(it.get("quality", 0)), int(G.temper_level(it)), int(G.part_level(it))]


## What the Overseer buys next and for how much ("" when the Smokehouse is bought out).
func _overseer_next() -> String:
	if G.overseer.is_empty():
		return "not hired"
	var o: Dictionary = G.overseer_next()
	return "" if o.is_empty() else "%s (%s)" % [String(o.get("label", "")), G.cost_text(o.get("cost", {}))]


func _write_save(path: String) -> void:
	if _save == "":
		return
	var keep_path: String = G.save_path
	var keep_auto: bool = G.autosave
	G.save_path = path
	G.autosave = true
	G.save_game()
	G.save_path = keep_path
	G.autosave = keep_auto


## v0.9.92: the New Truck careers. first: the moment it is offered. h8: at eight hours on the truck. finish: when MY
## BUILD is finished. The last truck is not sold: the career ends when it meets the same mark.
func _sell_due() -> bool:
	if not G.can_new_truck():
		return false
	match _sell:
		"first":
			return true
		"h8":
			return _t - _truck_t0 >= 8.0 * 3600.0
		"finish":
			return G.my_build_finished()
	return false


func _sell_truck() -> bool:
	var pay: Dictionary = G.berries_now()
	_kit_event()
	_ledger_event()
	_event("truck", {"n": _sold + 1, "hours": (_t - _truck_t0) / 3600.0, "runs": _runs - _truck_runs0, "truck_best": int(G.stats.get("best_threat", 0)), "berries": int(pay["total"]),
		"early": bool(pay.get("early", false)), "held": G.berries(), "finished": G.my_build_finished(), "tier": G.max_craft_tier()})
	_sold += 1
	if _sold >= _trucks:
		_finish()
		return true
	G.new_truck()
	# the Emporium, the way a player in a hurry would: the 8-Ball and the Rust Flats along, then the cheapest line
	var bought := []
	for id in ["eightball", "rust"]:
		if G.buy_shop(id):
			bought.append(id)
	var guard := 0
	while guard < 400:
		guard += 1
		var best := ""
		var bc := 1 << 30
		for id in PrestigeDB.LINES:
			var lvl: int = G.shop_level(String(id))
			if lvl >= int(PrestigeDB.LINES[id]["levels"]):
				continue
			var c: int = PrestigeDB.cost(String(id), lvl)
			if c < bc:
				bc = c
				best = String(id)
		if best == "" or not G.buy_shop(best):
			break
		bought.append(best)
	_event("emporium", {"bought": bought.size(), "left": G.berries(), "level": G.spicy_level()})
	G.set_remote(true)
	G.remote_truck = _truck
	if G.eightball.is_empty():
		G.hire_eightball()
	G.set_eightball(true)
	if _keep >= 0:
		G.set_keep_cash(_keep)
	_seen = {}
	_was_paused = {}
	_ordered = false
	_done_at = -1.0
	_truck_t0 = _t
	_truck_runs0 = _runs
	_hub_left = 2.0
	return true


func _finish() -> void:
	_kit_event()
	_write_save(_save)
	_ledger_event()
	_plan_event()
	_event("end", {"runs": _runs, "deaths": _deaths, "stops": _stops, "idle": _idle, "hours": _t / 3600.0, "status": _goal_lines(),
		"wall_s": (Time.get_ticks_msec() - _wall0) / 1000.0, "runs_wall_s": _run_ms / 1000.0})
	out.close()
	ev.close()
	print("career %s seed %d: %d runs, %.1f game hours, best threat %d, %d deaths, %d stops; wall %.0f s (runs %.0f s)" % [build, seed_n, _runs, _t / 3600.0,
		int(G.stats.get("best_threat", 0)), _deaths, _stops, (Time.get_ticks_msec() - _wall0) / 1000.0, _run_ms / 1000.0])
	for p in [G.save_path, String(G.save_path) + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	get_tree().quit()


## v0.9.91: the worn kit's level (tier, the half-step, quality and temper of every part) and its tempers, summed.
func _klevel() -> int:
	var n := 0
	for slot in G.equipped:
		var it: Dictionary = G.find_item(int(G.equipped[slot]))
		if not it.is_empty():
			n += int(G.part_level(it))
	return n


func _ktemper() -> int:
	var n := 0
	for slot in G.equipped:
		var it: Dictionary = G.find_item(int(G.equipped[slot]))
		if not it.is_empty():
			n += int(G.temper_level(it))
	return n
