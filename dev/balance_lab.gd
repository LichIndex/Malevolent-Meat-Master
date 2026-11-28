extends Node
## Balance lab runner. Plays many seeded, visuals-off runs back to back with
## LabBot at the controls and writes one CSV row per run. It never touches
## the real save (each process uses its own user://lab_save_<pid>.json).
##
##   godot --headless --path . --fixed-fps 60 res://dev/balance_lab.tscn -- jobs=/abs/jobs.json out=/abs/results.csv
##   godot --headless --path . res://dev/balance_lab.tscn -- dump=/abs/content.json
##
## Jobs are made by tools/balance/lab.py (see BALANCE_LAB.md). One job:
##   {"id": "...", "seed": 7, "dest": "outskirts", "dial": 0, "cap": 900, "extract_at": 0,
##    "parts": {"line": ["line_gusher_t2", 3, [["sticky", 0.2]], "toxic"], ...},   # base, quality, affixes, behavior
##    "tanks": [["fuel_lard", null], ["fuel_ion", null]],      # (v0.9.7: a tank's 2nd entry, the old tank mod, is ignored)
##    "stills": {"fuel_lard": [6, 5, [["drip_feeder", 3], null, ["potency_mixer", 2], null]]},
##    "armor": "armor_tire"}
## A row is appended as soon as its run ends, and ids already in the CSV are
## skipped, so an interrupted batch picks up where it stopped.
##
## v0.4 job keys: "start_threat": 26 (start there, Infested mutators included),
## "gauntlet": true (this week's Gauntlet), "upgrades": {"workbench": 5},
## and an item spec may carry a 5th entry {"lane": "fan", "tier": 4} for set pieces.
## "overrides" also takes "archetypes": {"gusher": {"primary_mult": 1.3}} and
## "keystones": {"gatling_drum": {"mechanics": {...}}}.
##
## "overrides" tries a content change without editing any file (the tuning loop):
##   {"behaviors": {"volatile": {"explode_stacks": 5}},
##    "affixes": {"recycling": {"min": 0.4, "max": 1.0}},
##    "sets": {"grease": {"4": {"mechanics": {"explode_stacks": 8}, "stats": {"potency_pct": 0.1}}}},
##    "parts": {"nozzle_bloom_t2": {"range": 380.0}}, "fuels": {"fuel_hooch": {"dmg": 1.4}}}
## Values merge into the loaded content for that job only.

const COLUMNS := ["id", "seed", "dest", "dial", "end", "time", "threat", "kills", "raw", "scrap", "bits", "chem",
	"salvage", "uptime", "dry", "cooling", "swaps", "peak_enemies", "flow", "cone", "range", "peak_dps",
	"fuels", "sets", "behaviors", "wall_ms",
	# v0.4: endgame loot and modifiers
	"mutagen", "mutators", "sal_q", "sal_t4", "sal_keys", "sal_sets", "fried", "lanes",
	# v0.9.3: bosses killed; v0.9.4: fuel reactions ("id:n|...")
	"bosses", "reactions",
	# LAB (sets0938): the haul's value, the pig's state and what the candidate sets did
	"meat_value", "exo", "hp", "armor", "contacts", "negated", "elites", "ns", "horned", "retargets", "blind", "bosses_seen", "toggles", "called", "dmg", "dmg_src", "t_fire",
	# LAB (pilot0973): the threat AUTO would start the truck at with this kit here, and what the model says it holds
	"auto_at", "model_hold", "boss_fights", "boss_series", "shog_c",
	# LAB (pilot0976): the threat the run started at, and where the Shoggoth now says the build stops there
	"eb_start", "eb_hold",
	# LAB (score0986): the sheet's factors for the kit (dps|duty|fuel|mix|reach|sheet power), and the mutants' toughness (log)
	# at the threat the run ended at, for the fit of the score
	"kf", "tough",
	# LAB (bal0989, the walls report): the last 30 seconds of the run (LabBot.wall_text)
	"wall",
	# LAB (archetypes): the Stacker's kit: extra stacks landed on the mutant it stayed on, the most stacks one mutant carried, lockouts
	"stk_extra", "stk_peak", "locks", "units", "blk_peak", "blk_avg", "blk_free", "blk_caught",
	"streak_avg", "streak_full", "heat_avg", "heat_fire"]

var jobs: Array = []
var job_i := -1
var job: Dictionary = {}
var run: RunController
var bot: LabBot
var _remote := false
var _eb_started := 0.0
var out: FileAccess
var done_ids := {}
var _wall := 0
var _started := 0
var _ran := 0
var _orig := {}                      # pristine copies of the content tables overrides may touch
var _rules_orig := {}                # v0.6: original values of Balance rules a job changed


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	GameState.save_path = "user://lab_save_%d.json" % OS.get_process_id()
	GameState.autosave = false               # v0.6: lab runs never write a save file
	if args.has("dump"):
		_dump(args["dump"])
		get_tree().quit()
		return
	RunController.sim = true
	_orig = {"behaviors": ItemDB.BEHAVIORS.duplicate(true), "affixes": ItemDB.AFFIXES.duplicate(true),
		"sets": SetDB.SETS.duplicate(true), "parts": ItemDB.PARTS.duplicate(true), "fuels": FuelDB.FUELS.duplicate(true),
		"pieces": SetDB.PIECES.duplicate(true), "archetypes": ItemDB.ARCHETYPES.duplicate(true),
		"keystones": ItemDB.KEYSTONES.duplicate(true)}
	ExoticDB.ensure()
	_orig["exotics"] = ExoticDB.EXOTICS.duplicate(true)      # v0.8.2: exotic reworks can be tried too
	var f := FileAccess.open(args.get("jobs", ""), FileAccess.READ)
	if f == null:
		push_error("balance_lab: cannot read jobs file " + args.get("jobs", ""))
		get_tree().quit(1)
		return
	jobs = JSON.parse_string(f.get_as_text())
	var out_path: String = args.get("out", "user://lab_results.csv")
	if FileAccess.file_exists(out_path):
		var prev := FileAccess.open(out_path, FileAccess.READ)
		prev.get_line()
		while not prev.eof_reached():
			var line := prev.get_line()
			if line != "":
				done_ids[line.split(",")[0]] = true
		prev.close()
		out = FileAccess.open(out_path, FileAccess.READ_WRITE)
		out.seek_end()
	else:
		out = FileAccess.open(out_path, FileAccess.WRITE)
		out.store_line(",".join(PackedStringArray(COLUMNS)))
	_started = Time.get_ticks_msec()
	print("balance_lab: %d jobs, %d already done" % [jobs.size(), done_ids.size()])
	_next_job()


func _next_job() -> void:
	job_i += 1
	while job_i < jobs.size() and done_ids.has(String(jobs[job_i]["id"])):
		job_i += 1
	if job_i >= jobs.size():
		out.close()
		print("balance_lab: finished %d runs in %.1f s" % [_ran, (Time.get_ticks_msec() - _started) / 1000.0])
		get_tree().quit()
		return
	job = jobs[job_i]
	_apply_overrides(job.get("overrides", {}))
	var mem_keep: Dictionary = GameState.shog_mem.duplicate(true)      # LAB (pilot0973): "shog_keep" carries what it learned over the new game below
	var mem_at: int = GameState._shog_at
	_setup_state(job)
	if bool(job.get("shog_keep", false)):
		GameState.shog_mem = mem_keep
		GameState._shog_at = mem_at
	RunController.sim_seed = int(job.get("seed", 1))
	RunController.sim_start_threat = float(job.get("start_threat", 0.0))
	if job.has("eb_best"):                       # LAB (pilot0976): start as the 8-Ball would, with this as the best threat there
		var d0 := String(job.get("dest", GameState.destination))
		GameState.best_threat_at[d0] = int(job["eb_best"])
		var top := GameState.start_dial_max(d0)
		RunController.sim_start_threat = float(top if bool(job.get("eb_old", false)) else mini(top, GameState.eb_hold_start(GameState.compute_loadout(), d0)))
	_eb_started = RunController.sim_start_threat
	Enemy.ledger = {}
	Enemy.src = "burn"
	Enemy.ch_mult = job.get("ch_mult", {})
	Enemy.split = PackedFloat32Array()
	BurnStacks.src = BurnStacks.SRC_GUN
	run = load("res://scenes/run.tscn").instantiate()
	add_child(run)
	bot = LabBot.new(run, job.get("bot", {}))
	# LAB (pilot0964): "remote": fly it as the Shoggoth does in the game, truck calls and all ("remote_call": its
	# conditions, "truck_at": a threat, or leave it out for AUTO). The run's own pilot is the Shoggoth's then.
	_remote = bool(job.get("remote", false))
	GameState.remote_call = {"any": false, "hp": true, "hp_at": Balance.REMOTE_HURT_HP, "armor": false, "armor_at": 0, "boss": true, "crowd": true, "crowd_at": Balance.REMOTE_CROWD_HEARTS}
	if not bool(job.get("shog_keep", false)):    # ("shog_keep": what it learned in the runs before stays, as in a career)
		GameState.shog_mem = {}                  # each run starts with no memory, or with "shog_c" (what it remembers of this build)
	if float(job.get("shog_c", 0.0)) > 0.0:
		GameState.shog_learn(run.lo, float(job["shog_c"]) * float(run.lo["peak_dps"]), true)
	if job.has("shog_died"):
		GameState.shog_died(run.lo, run.dest_id, float(job["shog_died"]))
	if _remote:
		if job.has("remote_call"):
			for k in job["remote_call"]:
				GameState.remote_call[k] = job["remote_call"][k]
		GameState.remote_truck = float(job.get("truck_at", -1.0))
		if run.remote == null:                   # (a lab run has no HUD, so the fight made no remote)
			run.remote = ShoggothRemote.new()
			run.add_child(run.remote)
			run.remote.setup(run, false)
		run.remote.set_truck()
		for k in job.get("bot", {}):
			if k in run.remote.bot:
				run.remote.bot.set(k, job["bot"][k])
		run.remote.set_on(true)
		bot = run.remote.bot
	if job.has("debug"):
		for tk in run.lo["tanks"]:
			print("DEBUG ", tk.get("fuel", ""), " ", tk["behaviors"])
	_wall = Time.get_ticks_msec()


func _process(delta: float) -> void:
	if run == null:
		return
	if not run._finished:
		if not _remote:
			bot.step(delta)
		if job.has("debug2") and Engine.get_process_frames() % 300 == 0:      # LAB (night0970): what is big when a run crawls
			var ent := 0
			var top := 0
			for e in run.enemies:
				for k in e.burns:
					var n: int = e.burns[k]._expiry.size() - e.burns[k]._head
					ent += n
					top = maxi(top, n)
					if n > 20000 and not has_meta("dumped"):
						set_meta("dumped", true)
						var b: BurnStacks = e.burns[k]
						var hist := {}
						for i in range(b._head, b._expiry.size(), 50):
							var hk := "src%d flags%d" % [b._src[i], b._flags[i]]
							hist[hk] = int(hist.get(hk, 0)) + 1
						print("DBG3 fuel=%s boss=%s stacks=%d expiry %.2f..%.2f now=%.2f hist=%s" % [str(run.lo["tanks"][k].get("fuel")), str(e.boss), b.stack_count, b._expiry[b._head], b._expiry[b._expiry.size() - 1], e.local_clock(run.clock), str(hist)])
						var line := ""
						for i in range(b._expiry.size() - 12, b._expiry.size()):
							line += "[%.3f c%d b%.3f] " % [b._expiry[i], b._count[i], b._born[i]]
						print("DBG3 last ", line)
			print("DBG2 t=%.0f wall=%.0fs enemies=%d entries=%d top=%d areas=%d bursts=%d pile=%d" % [run.clock, (Time.get_ticks_msec() - _wall) / 1000.0, run.enemies.size(), ent, top, run.effects.areas.size(), run.effects.bursts.size(), run._pile.size()])
		var cap := float(job.get("cap", 900.0))
		var ex := float(job.get("extract_at", 0.0))
		if ex > 0.0 and run.state == RunController.State.RUNNING and run.elapsed >= ex:
			run.start_extraction()
		if Time.get_ticks_msec() - _wall > 120000 and run.state <= RunController.State.EXTRACTING:      # LAB (sets0938): a run that crawls (a runaway) is cut
			run.abandon()
			_record("stuck")
			return
		if run.elapsed >= cap and run.state <= RunController.State.EXTRACTING:
			run.abandon()
			_record("cap")
		return
	_record("extracted" if run.state == RunController.State.EXTRACTED else "dead")


func _record(end: String) -> void:
	if run == null:
		return
	var s := bot.summary()
	var sets := []
	for sid in run.lo["set_counts"]:
		sets.append("%s:%d" % [sid, int(run.lo["set_counts"][sid])])
	var fuels := []
	for prof in run.lo["tanks"]:
		fuels.append(String(prof["fuel"]).trim_prefix("fuel_"))
	var row := [job["id"], job.get("seed", 1), run.dest_id, run.dial, end, "%.2f" % run.elapsed, "%.3f" % run.threat,
		run.kills, run.raw_count(), int(run.mats["scrap"]), int(run.mats["bits"]), int(run.mats["chem"]), 0,
		"%.3f" % s["uptime"], "%.3f" % s["dry"], "%.3f" % s["cooling"], s["swaps"], s["peak_enemies"],
		"%.2f" % float(run.lo["flow"]), int(run.lo["cone"]), int(run.lo["range"]), int(run.lo["peak_dps"]),
		"|".join(PackedStringArray(fuels)), "|".join(PackedStringArray(sets)),
		"|".join(PackedStringArray(run.lo["behavior_ids"])), Time.get_ticks_msec() - _wall]
	var q := [0, 0, 0, 0, 0]
	var t4 := 0
	var keys := 0
	var sp := 0
	for it in []:                                # (v0.9.86: a run brings home no parts)
		q[clampi(int(it["quality"]), 0, 4)] += 1
		if GameState.item_tier(it) >= 4:
			t4 += 1
		if ItemDB.part_def(it["base"]).has("keystone"):
			keys += 1
		if GameState.item_set(it) != "":
			sp += 1
	var fried := 0
	for k in run.fried:
		fried += int(run.fried[k][0])
	row.append_array([run.mutagen, run.mutators.size(), "|".join(PackedStringArray(q.map(func(v): return str(v)))), t4, keys, sp, fried,
		"|".join(PackedStringArray(run.lo.get("lanes", []))), run.boss_kills,
		"|".join(PackedStringArray(run.reactions.counts.keys().map(func(k): return "%s:%d" % [k, int(run.reactions.counts[k])]))) if run.reactions else ""])
	var mv := 0.0
	for k in run.raw:
		mv += float(run.raw[k][0]) * float(run.raw[k][1])
	for k in run.fried:
		mv += float(run.fried[k][0]) * float(run.fried[k][1])
	var exo_n := 0
	for k in run.exo:
		exo_n += int(run.exo[k])
	row.append_array(["%.1f" % mv, exo_n, run.player.hp if run.player else 0, "%.1f" % (run.player.temp_hp if run.player else 0.0), run.contacts, run.set_rules.negated + run.xr.negated, run.elite_kills, run.set_rules.summary() + ("|" if run.set_rules.summary() != "" and run.xr.summary() != "" else "") + run.xr.summary(), 1 if run.horned or run.set_rules.encored else 0])
	row.append_array(["%.2f" % float(s.get("retargets", 0.0)), "%.3f" % float(s.get("blind", 0.0)), run.bosses_seen, "%.2f" % float(s.get("toggles", 0.0))])
	row.append(String(run.remote.called).replace(",", ";") if run.remote != null else "")
	var dsum := 0.0
	var dparts := PackedStringArray()
	for k in Enemy.ledger:
		if not String(k).contains("/") and not String(k).contains(":") and not String(k).contains("_") and String(k) != "waste":
			dsum += float(Enemy.ledger[k])
		dparts.append("%s=%d" % [k, int(Enemy.ledger[k])])
	row.append_array(["%d" % int(dsum), "|".join(dparts), "%.1f" % bot.t_firing])
	row.append_array(["%.2f" % GameState.remote_auto_threat(run.dest_id), "%.2f" % GameState.hold_for_power(GameState.kit_power(GameState.compute_loadout()), run.dest_id, true)])
	row.append(bot.boss_text())
	row.append(bot.series_text())
	if run.remote != null:
		run.remote._close()
	row.append("%.5f" % float(GameState.shog_mem.get(GameState.kit_signature(run.lo), {}).get("c", 0.0)))
	row.append_array(["%.1f" % _eb_started, "%.2f" % GameState.shog_hold(run.lo, run.dest_id)])
	var kf: Dictionary = GameState.kit_factors(run.lo)
	row.append_array(["|".join(PackedStringArray(["dps", "duty", "fuel", "mix", "reach", "sheet"].map(func(k): return String.num(float(kf[k]), 6)))),
		"%.5f" % GameState._log_tough(run.dest_id, run.threat, true)])
	row.append(bot.wall_text())
	row.append_array([run.stk_extra, run.stk_peak, run.player.thrower.locks if run.player != null and run.player.thrower != null else 0,
		run.player.thrower._units_total if run.player != null and run.player.thrower != null else 0,
		run.blk_peak, "%.2f" % (run.blk_sum / maxf(1.0, float(run.blk_ticks))), int(run.blk_free), run.blk_caught,
		"%.1f" % (run.lab_state[1] / maxf(1.0, run.lab_state[0])), "%.2f" % (run.lab_state[2] / maxf(1.0, run.lab_state[0])),
		"%.2f" % (run.lab_state[3] / maxf(1.0, run.lab_state[0])), "%.2f" % (run.lab_state[5] / maxf(1.0, run.lab_state[4]))])
	out.store_line(",".join(PackedStringArray(row.map(func(v): return str(v)))))
	out.flush()
	_ran += 1
	print("[%d/%d] %s %s t=%.0f threat=%.2f wall=%.1fs" % [job_i + 1, jobs.size(), job["id"], end, run.elapsed, run.threat,
		(Time.get_ticks_msec() - _wall) / 1000.0])
	var old := run
	run = null
	old.queue_free()
	_next_job.call_deferred()


# ======================================================================= state from a job
func _item(spec: Array) -> Dictionary:
	var affixes := []
	for a in spec[2] if spec.size() > 2 and spec[2] != null else []:
		affixes.append({"id": String(a[0]), "value": float(a[1])})
	var beh: String = spec[3] if spec.size() > 3 and spec[3] != null else ""
	var it := GameState.make_item(String(spec[0]), int(spec[1]), affixes, beh)
	if spec.size() > 4 and spec[4] is Dictionary:        # a set piece's lane and tier
		if spec[4].has("lane"):
			it["lane"] = String(spec[4]["lane"])
			if GameState.item_set(it) != "":       # LAB (sets0938): a set piece on the build's lane (v0.9.34: free_lane)
				it["free_lane"] = String(spec[4]["lane"])
		if spec[4].has("tier"):
			it["tier"] = int(spec[4]["tier"])
		if bool(spec[4].get("plus", false)):          # LAB (sets0938): the half-step, as the ads' lab kits wore it
			it["plus"] = true
		if int(spec[4].get("temper", 0)) > 0:         # LAB (score0986): a finished kit is tempered
			it["temper"] = clampi(int(spec[4]["temper"]), 0, Balance.TEMPER_MAX)
	elif GameState.item_set(it) != "":
		GameState._shape_set_piece(it, int(ItemDB.part_def(it["base"]).get("tier", 3)))
	GameState.stash.append(it)
	return it


func _setup_state(j: Dictionary) -> void:
	GameState._reset_state()
	GameState.stash = []
	GameState.equipped = {}
	var parts: Dictionary = j.get("parts", {})
	for slot in ItemDB.SLOTS:
		var spec: Array = parts.get(slot, [])
		if spec.is_empty():
			for b in ItemDB.STARTER_PARTS:
				if ItemDB.part_def(b)["slot"] == slot:
					spec = [b, 1, []]
		var it := _item(spec)
		GameState.equipped[slot] = it["uid"]
	# stills: lard stays on plot 0, the rest fill the next plots
	var stills: Dictionary = j.get("stills", {})
	var fuels_needed := []
	for t in j.get("tanks", [["fuel_lard", null]]):
		fuels_needed.append(String(t[0]))
	for fid in stills:
		if not fuels_needed.has(fid):
			fuels_needed.append(fid)
	var next_plot := 1
	for fid in fuels_needed:
		var pi := 0
		if fid != "fuel_lard":
			pi = next_plot
			next_plot += 1
		var p: Dictionary = GameState.plots[pi]
		p["open"] = true
		p["fuel"] = fid
		var spec: Array = stills.get(fid, [1, 0, []])
		p["level"] = int(spec[0])
		p["tank_level"] = int(spec[1])
		var att := [null, null, null, null]
		var specs: Array = spec[2] if spec.size() > 2 else []
		for k in mini(4, specs.size()):
			if specs[k] != null:
				att[k] = {"id": String(specs[k][0]), "lvl": int(specs[k][1])}
		p["attach"] = att
		if not GameState.still_blueprints.has(fid):
			GameState.still_blueprints.append(fid)
	GameState.tanks = []
	for t in j.get("tanks", [["fuel_lard", null]]):
		GameState.tanks.append({"fuel": String(t[0])})
	GameState._fix_tanks()
	GameState.armor_id = String(j.get("armor", "armor_tire"))
	GameState.destination = String(j.get("dest", "outskirts"))
	# (v0.9.11: the heat dial is gone; a job's "dial" is ignored)
	GameState.smoker = []
	for u in j.get("upgrades", {}):
		if GameState.upgrades.has(u):
			GameState.upgrades[u] = int(j["upgrades"][u])
	GameState.stats["best_threat"] = maxi(int(GameState.stats.get("best_threat", 0)), int(j.get("best_threat", 0)))
	GameState.gauntlet_armed = false
	if bool(j.get("gauntlet", false)):
		GameState.stats["best_threat"] = maxi(int(GameState.stats["best_threat"]), EndgameDB.GAUNTLET_START_THREAT)
		GameState.gauntlet_armed = true


func _apply_overrides(ov: Dictionary) -> void:
	_apply_rules(ov.get("rules", {}))
	ItemDB.BEHAVIORS = _orig["behaviors"].duplicate(true)
	ItemDB.AFFIXES = _orig["affixes"].duplicate(true)
	SetDB.SETS = _orig["sets"].duplicate(true)
	ItemDB.PARTS = _orig["parts"].duplicate(true)
	FuelDB.FUELS = _orig["fuels"].duplicate(true)
	SetDB.PIECES = _orig["pieces"].duplicate(true)
	ItemDB.ARCHETYPES = _orig["archetypes"].duplicate(true)
	ItemDB.KEYSTONES = _orig["keystones"].duplicate(true)
	ExoticDB.EXOTICS = _orig["exotics"].duplicate(true)
	# v0.8.2: "exotics": {"exo_lard_chassis_1": {"text": "...", "stats": {...}, "mechanics": {...}}} replaces
	# those parts of the exotic's bonus outright (a rework drops what it doesn't list again)
	for xid in ov.get("exotics", {}):
		if not ExoticDB.EXOTICS.has(xid):
			continue
		var xb: Dictionary = ExoticDB.EXOTICS[xid]["bonus"]
		for k in ov["exotics"][xid]:
			if k == "_add_stats":                  # adds to the stats it has instead of replacing them
				for sk in ov["exotics"][xid][k]:
					xb["stats"][sk] = float(xb["stats"].get(sk, 0.0)) + float(ov["exotics"][xid][k][sk])
			elif k == "_add_text":
				xb["text"] = String(xb["text"]) + String(ov["exotics"][xid][k])
			else:
				xb[k] = ov["exotics"][xid][k]
	for tbl in ["archetypes", "keystones"]:
		var target: Dictionary = ItemDB.ARCHETYPES if tbl == "archetypes" else ItemDB.KEYSTONES
		for id in ov.get(tbl, {}):
			if not target.has(id):             # v0.9.7: content that's gone (the Shoggoth Bladder, the tank-mod lanes)
				continue
			for k in ov[tbl][id]:
				if k == "_replace":                # LAB: the mechanics below replace what it has (a blank keystone, to weigh its part alone)
					continue
				if k == "mechanics" and target[id].has("mechanics") and not bool(ov[tbl][id].get("_replace", false)):
					for mk in ov[tbl][id]["mechanics"]:
						target[id]["mechanics"][mk] = ov[tbl][id]["mechanics"][mk]
				else:
					target[id][k] = ov[tbl][id][k]
	for pid in ov.get("parts", {}):            # a part or a set piece
		var target: Dictionary = ItemDB.PARTS[pid] if ItemDB.PARTS.has(pid) else SetDB.PIECES[pid]
		for k in ov["parts"][pid]:
			target[k] = ov["parts"][pid][k]
	for fid in ov.get("fuels", {}):
		for k in ov["fuels"][fid]:
			FuelDB.FUELS[fid][k] = ov["fuels"][fid][k]
	for bid in ov.get("behaviors", {}):
		var mech: Dictionary = ItemDB.BEHAVIORS[bid]["mechanics"]
		for k in ov["behaviors"][bid]:
			mech[k] = ov["behaviors"][bid][k]
	for aid in ov.get("affixes", {}):
		for k in ov["affixes"][aid]:
			ItemDB.AFFIXES[aid][k] = ov["affixes"][aid][k]
	for sid in ov.get("sets", {}):
		for tier_s in ov["sets"][sid]:
			var b: Dictionary = SetDB.SETS[sid]["bonus"][int(tier_s)]
			var o: Dictionary = ov["sets"][sid][tier_s]
			if bool(o.get("_replace", false)):          # LAB (sets0938): a carrier set: its own lines go
				b["stats"] = {}
				b["mechanics"] = {}
				b.erase("transform")
			for part_k in ["stats", "mechanics", "transform"]:
				if o.has(part_k):
					if not b.has(part_k):
						b[part_k] = {}
					for k in o[part_k]:
						b[part_k][k] = o[part_k][k]


# ======================================================================= content dump for the job generator
func _dump(path: String) -> void:
	var d := {
		"slots": ItemDB.SLOTS, "parts": ItemDB.PARTS, "set_pieces": SetDB.PIECES, "sets": SetDB.SETS,
		"affixes": ItemDB.AFFIXES, "behaviors": ItemDB.BEHAVIORS, "qualities": ItemDB.QUALITIES,
		"fuels": FuelDB.FUELS, "attachments": FuelDB.ATTACHMENTS, "subslot_kinds": FuelDB.SUBSLOT_KINDS,
		"armors": ItemDB.ARMORS, "destinations": WorldDB.DESTINATIONS, "enemies": EnemyDB.TYPES,
		"balance": {"threat_interval": Balance.THREAT_INTERVAL, "behavior_chance": Balance.BEHAVIOR_CHANCE},
		"archetypes": ItemDB.ARCHETYPES, "keystones": ItemDB.KEYSTONES, "mutators": EndgameDB.MUTATORS,
		"tier_material_cost": ItemDB.TIER_MATERIAL_COST, "slot_material": ItemDB.SLOT_MATERIAL,
	}
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d, "  ", false))
	f.close()
	print("balance_lab: content written to ", path)


## v0.6: "overrides": {"rules": {"GROWTH_BONUS": 0.03, "EndgameDB.INFESTED_FROM": 21}} sets Balance /
## EndgameDB static vars for that job; the next job gets the originals back first.
func _apply_rules(rules: Dictionary) -> void:
	if not _rules_orig.is_empty():
		Balance.apply_rules(_rules_orig)
	_rules_orig = {}
	if rules.is_empty():
		return
	var bal: GDScript = load("res://scripts/data/balance.gd")
	var eg: GDScript = load("res://scripts/data/endgame_db.gd")
	for k in rules:
		var key := String(k)
		var src: GDScript = eg if key.begins_with("EndgameDB.") else bal
		var v = src.get(key.trim_prefix("EndgameDB.").trim_prefix("Balance."))
		_rules_orig[key] = v.duplicate() if v is Array else v
	Balance.apply_rules(rules)
