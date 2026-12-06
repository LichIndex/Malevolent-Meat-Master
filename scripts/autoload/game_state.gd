extends Node
## Persistent state for v0.4: currencies, stash and loadout, the production
## facility, the meat pipeline, factions, the truck and the cat counter.
## Real-time systems (brewing, vats, spoilage, sales, cats) advance in
## advance_time(), which also catches up offline time on load.

signal changed                       # structural change: rebuild UI
signal ticked                        # idle tick: refresh numbers/timers
signal kitchen_changed               # v0.8.3: pots, sauces, the counter, the smoker or the cats on it changed
signal wallet_changed                # v0.8.3: only amounts changed (Sprinkles, materials): refresh numbers and prices
signal notify(text: String, color: Color)
signal cat_fived(res: Dictionary)          # v0.9.7: the High-Five Machine high-fived a cat

const SAVE_PATH := "user://meatmaster_v0121_save.json"
## v0.7.10: three save slots. Slot 1 is SAVE_PATH; slots 2 and 3 add "_2" and "_3" before ".json"
## (slot_path). The slot last played is remembered in Settings (save_slot).
const SLOT_COUNT := 3
const SAVE_VERSION := 3            # 3 = v0.4 (loadouts, lanes, Library); 2 = v0.3, still loads

var save_path: String = SAVE_PATH
var slot := 1                        # v0.7.10: the save slot in use
var slot_base: String = SAVE_PATH    # slot 1's file; tests point it elsewhere
var slot_live := true                # false once the slot in use is deleted: nothing is saved until a new game, a load or an import
## v0.6: the career bot turns this off; every change otherwise writes the save file.
var autosave := true
var time_offset := 0.0               # tests fast-forward time with this

# ---- currencies
var cash: int = 0                     # Energy Sprinkles, the money currency (named "cash" in code)
var mats := {"scrap": 0.0, "bits": 0.0, "chem": 0.0}
var shards: int = 0                   # Blueprint Shards, the set currency
var ingredients := {}                # id -> int

# ---- items + loadout
var stash: Array = []
var equipped := {}                   # slot -> uid
var tanks: Array = []                # mounts: [{"fuel": id}] (v0.9.7: tank mods are gone)
var armor_id: String = ItemDB.STARTER_ARMOR
var owned_armors: Array = [ItemDB.STARTER_ARMOR]
var next_uid: int = 1

# ---- facility
var plots: Array = []                # [{"open", "fuel", "level", "tank_level", "attach": [4 x {id,lvl} | null]}]
var expansions: int = 0
var upgrades := {}                   # WorldDB.UPGRADES id -> level
var still_blueprints: Array = ["fuel_lard"]
var set_blueprints: Array = []       # set piece ids
var recipes: Array = []
var lures_owned: Array = []
var active_lure: String = ""

# ---- meat pipeline
var raw_meat: Array = []             # {cut, qty, value, fresh}
var sauced_meat: Array = []          # + taste, value_mult, recipe
var smoker: Array = []               # sauced lots loaded for the next run
var smoker_cook: float = 0.0          # v0.6.6: how far the loaded batch has smoked between runs (0-1)
var smoker_hold := false             # v0.6.6: UNLOAD SMOKER pauses it between runs until you load it (or fight)
## v0.6.7: what salvage comes home as a part when you extract; the rest is scrapped on the
## way home. See loot_keeps(). Off by default.
var _smoked_cuts := 0                # v0.6.6: cuts the hub smoker finished this advance_time (one toast for them all)
var cooked_meat: Array = []          # + over (overcooked)
var sauces: Array = []               # ready batches {recipe, taste, portions, value_mult}
var pots: Array = []                 # brewing {recipe, taste, portions, value_mult, end}
var meat_farm := {}                  # v0.9.10: the Mystery Meat Farm ({} = not built): {"acc", "grown", "since"}

# ---- truck + world
var parked: String = "outskirts"
var destination: String = "outskirts"
# v0.8.0: one entry per faction in WorldDB.FACTIONS (filled by _reset_state)
var rep := {}
var fatigue := {}
var rep_rewards_claimed := {}
var sell_acc := 0.0
var sales_today := 0.0               # cash from truck sales since last hub visit (for the hub banner)

# ---- cats
var cat_queue: Array = []
var cat_acc := 0.0
var five_acc := 0.0                  # v0.9.7: the High-Five Machine's progress to its next high five
var five_on := true                  # (v0.9.29: always on once built; the coats it stops at are its only setting)
var cat_coming: Array = []
var _crew_kits_folded := 0           # v0.9.29: cats whose kit an older save carried (their parts stay in the stash)           # v0.9.29 (F2): the next CAT_COMING coats to arrive, rolled ahead so a rare one is something to wait for
var cat_shelf: Array = []            # v0.9.50: cats the machine set aside for you (coats)
var cats_met := {}                   # coat -> high fives so far (a coat's lure is sold once you have met it)
var run_boosts := {"meat": 0, "salvage": 0}      # boosts cats brought for the next run
var haul_avg := {}                   # what a run brings lately: "sold" Sprinkles and each material (a moving average)
var haul_best := {}                  # the highest those averages have been: what the cats' amounts scale with
var cat_gold := {}                   # a golden visitor: {coat, until}; gone when the time is up
var five_keep: Array = []            # v0.9.8: coats it stops at (it waits while one is at the front)
var _five_told := ""                 # (the coat it last said it stopped for, so it says so once)

# ---- v0.4: builds, perfecting and the endgame
var mutagen: int = 0                 # rarest crafting resource (elites past threat 15, scrapping Mutated/Malevolent parts)
var lane_blueprints: Array = []      # archetype lane ids you can craft (decision 4)
var loadouts: Array = []             # [{name, note, parts {slot: uid}, armor, tanks [{fuel, mod}]}], no cap
var board: Array = []                # local Gauntlet board: [{week, threat, time, fuel, code, date}]
var gauntlet_armed := false          # the next run is this week's Gauntlet
var _dest_before_gauntlet := ""      # v0.6.2: where you were headed before arming it

# ---- progress
var stats := {}
var best_threat_at := {}
var last_tick: float = 0.0
var in_run := false
var last_run: Dictionary = {}

var rng := RandomNumberGenerator.new()
## v0.6.2: what went wrong reading the save at start-up ("" when it loaded fine).
var load_problem := ""
## v0.6.2: the save was written mid-run (the game closed during a fight).
var run_cut_off := false
var _tick_timer := 0.0
var _save_timer := 0.0
## v0.6.6: cuts the smoker finished while the game was closed (the hub says so once).
var smoked_away := 0

# v0.7.0: the cat crew (up to Balance.CREW_MAX hired cats, see "the cat crew" below)
var crew: Array = []                 # [{id, name, coat, equipped {slot: uid}, tanks [{fuel, mod}], trip, rest_until, trips, kills, report}]
var next_crew_id: int = 1
var _crew_back := 0                  # cats that came home this advance_time

# v0.7.3: Shoggoth Remote Control (see scripts/run/shoggoth_remote.gd)
var remote_on := false               # start runs with the Shoggoth driving
## v0.9.63: when the Shoggoth starts the truck besides the threat: any one of these that is on. "any": the
## pig lost any HP or armor heart; "hp": HP at or under hp_at; "armor": armor hearts at or under armor_at;
## "boss": a boss it will not stop before the boss stops the pig (see ShoggothRemote.boss_lost).
var remote_call := {"any": false, "hp": true, "hp_at": 5, "armor": false, "armor_at": 0, "boss": true, "crowd": true, "crowd_at": 3}
const REMOTE_CALL_RANGE := {"hp_at": [1, 30], "armor_at": [0, 10], "crowd_at": [1, 20]}
## v0.9.73: what the Shoggoth has learned about each build it drove (kit_signature -> {"c": the boss it burns a second, in the
## kit's own terms, over the sheet's peak damage, "n": fights, "died": {map: [threat, runs left]}, "at": a counter for the oldest})
var shog_mem := {}
var _shog_at := 0
## v0.9.86, the score: how far this truck's builds have run from the lab's figure, by place: {place: [levels, runs]}.
## The lab's pig has no legacy hit points and no feast, and flew each build at its set's home; the Shoggoth's own
## marks say what those are worth on this truck (shog_held), a third of the way each time.
var score_cal := {}
var remote_hurt: int:                 # v0.9.38's one HP number: now remote_call's hp_at (kept under its old name)
	get:
		return int(remote_call["hp_at"])
	set(v):
		remote_call["hp_at"] = int(v)
## v0.9.63: what EQUIP BEST puts on (the picker beside the button on the Loadout tab; the 8-BALL tab shows
## the same one): "order" the 8-Ball's current order, or the most power when there is none (as it always
## was); "power" the most power; "place" the most power and the fuels for the place about to be fought;
## "build:<ad id>" a Showroom build; "loadout:<name>" a saved loadout.
var equip_mode := "order"
## v0.9.81: what the hands may do to the kit you wear. "off": nothing automatic touches it. "place": the 8-Ball
## raises the parts you wear and never changes which part is in a slot. "swap": that, and it puts on MY BUILD's
## pieces and a better copy of a piece you wear. A new truck starts on "swap"; a save from before starts "off".
var kit_hands := "swap"
const KIT_HANDS := ["off", "place", "swap"]
const KIT_HANDS_NAMES := {"off": "OFF", "place": "IMPROVE IN PLACE", "swap": "IMPROVE AND SWAP"}
const IMPROVE_PER_GO := 16               # steps a go (before and after an 8-Ball run)
var kit_undo := {}                       # the hands' last change to the kit, for UNDO (not saved)
var _batch := 0                          # > 0: _commit waits (one save for many steps)
var _batch_dirty := false
var remote_truck := -1.0             # when it starts the truck: -1 AUTO, 0 only when hurt, N at threat N

# v0.7.5: the chef cat (Production > Kitchen > CHEF): brews and sauces for a cut of meat sales
var chef := {}                       # {} = none; {name, coat, since, paid, brews, sauced}
var _chef_acc := 0.0                 # its share of sales not paid out yet (fractions of a Sprinkle)
var _ing_reserve := {}               # v0.9.10: ingredients the chef keeps for contracts while it brews
var _sale_acc := 0.0                 # v0.9.10: sales not banked yet (fractions of a Sprinkle: a cut can sell for under one)

# v0.7.7: the Magic 8-Ball (Map tab): when on, it schedules Shoggoth-driven runs at the turf of the
# faction with the lowest reputation, one after another
var eightball := {}                  # {} = not hired; {on, since, runs, orders, ...}
# v0.7.7: a destination's START THREAT dial (up to your best there minus Balance.START_THREAT_GAP)
var start_dial := {}                 # dest -> threat
var run_mutator := ""                # v0.9.25: the mutator the Map offers a run (from best threat MUTATOR_PICK_FROM at the place); "" = none
var glut := 1.0                      # v0.7.7: how much faster than normal the counter is selling (1 = no glut)
# v0.7.8: exotic parts (ExoticDB): favor to buy their blueprints (earned with reputation, spent
# without losing levels), the blueprints you own, and the exotic materials they're crafted from
var favor := {}                      # faction -> points
var exotic_blueprints: Array = []    # exotic ids
var exo_mats := {}                   # exotic material id -> count
var named := {}                      # v0.9.88: named material id -> count (RecipeDB: mutant, place, trophy, Black Ichor)
# v0.7.12: the Overseer, a big floating eye over the yard that buys Production upgrades
var overseer := {}                   # {} = none; {on, since, reserve, cats {cat: bool}, bought, spent, last}
## v0.9.21: the prestige: {level (Spicy Levels), berries (Harry Berries in hand), spent, shop {line: level},
## oneoffs {id: count}, respec (a free respec left this level), trucks [{runs, best, berries, when}]}
var legacy := {}
var _overseer_t := 0.0
var _crew_send_t := 0.0
# v0.8.0: the economy ledger: every resource earned and spent since the ledger began, by source and
# by sink, plus what storage caps turned away. {res: {"in": {tag: n}, "out": {tag: n}, "capped": n}}.
# res is cash, a material, shards, mutagen, favor, an exotic material or an ingredient id.
# The career log's ECONOMY section and the economy sims read it.
var ledger := {}
# v0.8.2: sinks. Flux (from faction contracts) for tempering past +5; each open faction's contract;
# the feast cooked for the next run and the one cooked before every run; storage overflow sold.
var flux := 0
var contracts := {}                  # faction -> {"n": delivered, "offer": {} or an offer, "next": time the next offer appears}
var feast := ""                      # cooked for the next run ("" = none)
var feast_auto := ""                 # cooked before every run when you have what it takes ("" = off)
var keep_cash := 5000                # v0.9.24: THE HANDS KEEP, a Sprinkle amount every hand (8-Ball, Overseer, chef) leaves alone (it was a share, 25%, from v0.8.4)
var auto_log := []                   # v0.8.4: the hands' recent doings [{t, who, text}]
var run_feast := ""                  # what this run eats (prepare_run moves feast here; bank_run clears it)
var _overflow_acc := 0.0             # fractions of a Sprinkle from overflow sales
var _overflow_run := 0               # Sprinkles from overflow since the last run was banked (the result screen)
var _owner := -1                     # v0.8.2: whose kit the order functions look at (-1 none, 0 the pig, else a crew id)
var exo_taken_off: Array = []       # v0.9.41: exotics the one-exotic rule took off the gun since the load began (not saved)
var load_notes: Array = []          # v0.9.7: things to tell you once the Smokehouse opens (not saved)
var _pre_overhaul := false          # v0.9.88: the save being loaded is from before the loot overhaul
var _had_filters := false           # v0.9.89: it held loot filter rules (dropped on load)
var _pig_kit := {}                   # the pig's equipped parts while a cat's kit is swapped in (_for_owner)
var crew_sim = null                  # v0.12.0: CrewSim instance for off-screen headless Shoggoth runs
var _offline_crew_loops := {}        # cat_id (str) -> true when cat was looping/running before quit


func _ready() -> void:
	Content.ensure_loaded()            # effects and sets must exist before the save is read
	rng.randomize()
	var cs_script := load("res://scripts/run/crew_sim.gd") as GDScript
	if cs_script != null:
		crew_sim = cs_script.new()
		crew_sim.name = "CrewSim"
		add_child(crew_sim)
		crew_sim.run_completed.connect(_on_crew_sim_completed)
	slot = clampi(Settings.save_slot, 1, SLOT_COUNT)
	save_path = slot_path(slot)
	for a in OS.get_cmdline_user_args():   # balance lab and test runs: "-- save=user://x.json" keeps the real save untouched
		if a.begins_with("save="):
			save_path = a.substr(5)
		if a.begins_with("--dump-career="):   # v0.7.2: a career log for any save, then quit
			_dump_career_and_quit(a.substr(14))
			return
		if a.begins_with("--write-wiki="):    # v0.7.4: the guide as WIKI.md (the release workflow publishes it)
			_write_wiki_and_quit(a.substr(13))
			return
	notify.connect(DebugLog.note)       # v0.7.1: every toast goes into the debug log too
	_open_slot_file()
	_start_session()


## Load the slot's file, or start a new game in it if there's none (or it can't be read).
func _open_slot_file() -> void:
	slot_live = true
	if not load_game():
		new_game()
	else:
		_note("SAVE", "loaded %s: %s" % [ProjectSettings.globalize_path(save_path), save_summary()])


## What happens once a save is in place: the time away, milestones and the journal's session line.
func _start_session() -> void:
	if load_problem != "":
		_note("SAVE", "problem: " + load_problem)
	var away := now() - last_tick
	advance_time()
	if not in_run and not wear_order().is_empty():
		hands_dress()
		_my_build_done_check()
	smoked_away = _smoked_cuts
	if away > 60.0:
		_note("AWAY", "%s since the last session" % DebugLog.dur(away))
		DebugLog.econ("AWAY")
	_check_milestones(true)
	journal("SESSION", "%s started (%s away)" % [DebugLog._version(), DebugLog.dur(maxf(0.0, away))], {"v": DebugLog._version(), "away": int(maxf(0.0, away))})
	journal("ECON", "", econ_data())


## v0.7.4: --write-wiki=<file>: writes the guide as Markdown (Wiki.markdown()) without touching
## any save, and quits (code 1 if the file couldn't be written).
func _write_wiki_and_quit(path: String) -> void:
	autosave = false
	set_process(false)
	_reset_state()                      # (the main menu opens for a frame before the quit; give it an empty game, never saved)
	var ok := Wiki.write(path)
	if ok:
		print("wiki: " + path)
	else:
		printerr("write-wiki: couldn't write " + path)
	get_tree().quit.call_deferred(0 if ok else 1)


## v0.7.2: --dump-career=<save .json> [--out=<folder>]: loads that save without writing anything
## (its journal is read from beside it), writes its career log and quits.
func _dump_career_and_quit(path: String) -> void:
	autosave = false
	set_process(false)
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	save_path = path
	var ok := _load_file(path)
	if not ok:
		printerr("dump-career: couldn't read the save " + path)
		get_tree().quit.call_deferred(1)
		return
	_check_milestones(true)                 # (a save from before v0.7.2: what it had already done)
	var written := CareerLog.dump(out, ProjectSettings.globalize_path(path))
	print("career log: " + written)
	get_tree().quit.call_deferred(0 if written != "" else 1)


func _process(delta: float) -> void:
	_bg += 1                               # v0.8.6: changes from here are the hands' work, not a click
	_hands_work(delta)
	_bg -= 1


func _hands_work(delta: float) -> void:
	stats["play_time"] = float(stats.get("play_time", 0.0)) + delta
	_journal_econ_t += delta
	if _journal_econ_t >= JOURNAL_ECON_EVERY:
		_journal_econ_t = 0.0
		journal("ECON", "", econ_data())
	_tick_timer += delta
	if _tick_timer >= 1.0:
		_tick_timer = 0.0
		advance_time()
	if (saving_for > 0 or not hold_mats.is_empty()) and (eightball.is_empty() or not (eightball_on() or bool(eightball.get("crew_farm", false)))):
		hands_floor_reset()                # v0.9.38
	# v0.9.97: the 8-Ball's hands before the Overseer. A run's meat is paid for when it is banked, and the Overseer,
	# buying every four seconds, spent that down to THE HANDS KEEP a second later; the hands, at work every five,
	# came after it and found nothing over the floor (a playtest: 50 runs and ◆1.4 million through the Overseer
	# while a ◆3,200 tier step for MY BUILD waited two hours). Banking makes the hands' turn due and the Overseer's
	# four seconds start again (_bank_run), and here the hands are asked first.
	if not eightball.is_empty() and (eightball_on() or bool(eightball.get("crew_farm", false))) and not in_run:
		_goals_t += delta                  # v0.8.4: buy, craft and deliver for the goals now and then
		if _goals_t >= 5.0:
			_goals_t = 0.0
			goals_tick()
	if overseer_on():                      # v0.7.12: the Overseer (runs too: what it buys counts from the next run)
		_overseer_t += delta
		if _overseer_t >= Balance.OVERSEER_EVERY:
			_overseer_t = 0.0
			overseer_buy()
	if not eightball.is_empty() and bool(eightball.get("crew_farm", false)):   # v0.8.1: the 8-Ball sends idle cats
		_crew_send_t += delta
		if _crew_send_t >= 5.0:
			_crew_send_t = 0.0
			crew_autosend()
	_tick_crew_loops()
	_tick_order_loadouts(delta)              # v0.8.8: every order's loadout kept up to date
	_save_timer += delta
	if _save_timer >= 30.0:
		_save_timer = 0.0
		save_game()


func now() -> float:
	return Time.get_unix_time_from_system() + time_offset


# ======================================================================= new / save / load
func _default_stats() -> Dictionary:
	return {"runs": 0, "extractions": 0, "deaths": 0, "best_threat": 0, "best_time": 0.0,
			"kills": 0, "sales_cash": 0, "cuts_sold": 0, "cats": 0, "best_haul": 0,
			"cat_cash": 0, "shoggoth_cash": 0,
			"play_time": 0.0, "milestones": {}, "finished": {}, "build_since": {},     # v0.7.2: seconds of play; first-time events (see _check_milestones)
			"tabs_open": {}}                        # v0.9.20: the Smokehouse tabs that have opened (see tab_open)


func new_game() -> void:
	slot_live = true
	load_notes = []                      # v0.9.89: another save's notes (read when the game started) are not this game's
	_ft_key = ""                         # v0.9.90
	finished_cards = []
	_reset_state()
	_journal_reset()
	save_game()
	_note("SAVE", "new game")
	_emit_changed()


func _reset_state() -> void:
	if crew_sim != null:
		crew_sim.clear_all()
	_offline_crew_loops = {}
	hands_floor_reset()                  # v0.9.38: nothing saved for, held or said carries into another game
	eb_notice = ""
	away = {}
	away_last = {}
	_run_goal = {}
	_eb_run = false
	cash = 0
	mats = {"scrap": 0.0, "bits": 0.0, "chem": 0.0}
	shards = 0
	ingredients = {}
	stash = []
	equipped = {}
	next_uid = 1
	for base in ItemDB.STARTER_PARTS:
		var it := make_item(base, 1, [])
		stash.append(it)
		equipped[ItemDB.part_def(base)["slot"]] = it["uid"]
	tanks = [{"fuel": "fuel_lard"}]
	armor_id = ItemDB.STARTER_ARMOR
	owned_armors = [ItemDB.STARTER_ARMOR]
	plots = []
	for i in WorldDB.PLOT_COUNT:
		plots.append({"open": i < WorldDB.OPEN_PLOTS_AT_START, "fuel": "", "level": 0, "tank_level": 0,
					  "attach": [null, null, null, null]})
	plots[0]["fuel"] = "fuel_lard"
	plots[0]["level"] = 1
	meat_farm = {}
	expansions = 0
	upgrades = {}
	for id in WorldDB.UPGRADES:
		upgrades[id] = 0
	still_blueprints = ["fuel_lard"]
	set_blueprints = []
	recipes = []
	for id in WorldDB.RECIPES:
		if WorldDB.RECIPES[id].get("starter", false):
			recipes.append(id)
	lures_owned = []
	active_lure = ""
	raw_meat = []
	sauced_meat = []
	smoker = []
	smoker_cook = 0.0
	smoker_hold = false
	cooked_meat = []
	sauces = []
	pots = []
	parked = "outskirts"
	destination = "outskirts"
	rep = {}
	fatigue = {}
	rep_rewards_claimed = {}
	for f in WorldDB.FACTIONS:
		rep[f] = 0.0
		fatigue[f] = [0.0, 0.0, 0.0]
		rep_rewards_claimed[f] = 0
	sell_acc = 0.0
	sales_today = 0.0
	cat_queue = []
	cat_coming = []
	_fill_coming()
	cat_acc = 0.0
	five_acc = 0.0
	five_on = true
	five_keep = []
	cat_shelf = []
	cats_met = {}
	run_boosts = {"meat": 0, "salvage": 0}
	haul_avg = {}
	haul_best = {}
	cat_gold = {}
	_five_told = ""
	stats = _default_stats()
	best_threat_at = {}
	last_tick = now()
	in_run = false
	last_run = {}
	mutagen = 0
	lane_blueprints = _starter_lanes()
	loadouts = []
	custom_ads = []                      # v0.8.8
	next_custom = 1
	showroom = []                        # v0.9.0
	showroom_seen = []
	restock_showroom()
	board = []
	gauntlet_armed = false
	_dest_before_gauntlet = ""
	crew = []
	next_crew_id = 1
	remote_on = false
	remote_truck = -1.0
	equip_mode = "order"
	kit_hands = "swap"
	kit_undo = {}
	remote_call = {"any": false, "hp": true, "hp_at": Balance.REMOTE_HURT_HP, "armor": false, "armor_at": 0, "boss": true, "crowd": true, "crowd_at": Balance.REMOTE_CROWD_HEARTS}
	shog_mem = {}
	score_cal = {}
	_shog_at = 0
	chef = {}
	_chef_acc = 0.0
	_sale_acc = 0.0
	eightball = {}
	start_dial = {}
	run_mutator = ""
	glut = 1.0
	favor = {}
	for f in WorldDB.FACTIONS:
		favor[f] = 0.0
	exotic_blueprints = []
	exo_mats = {}
	for m in ExoticDB.MAT_ORDER:
		exo_mats[m] = 0
	named = {}
	overseer = {}
	legacy = {}                          # v0.9.21 (a new truck restores it after this)
	ledger = {}
	flux = 0
	contracts = {}
	feast = ""
	feast_auto = ""
	last_run_earned = -1
	keep_cash = Balance.KEEP_DEFAULT
	auto_log = []
	run_feast = ""
	_overflow_acc = 0.0
	_overflow_run = 0
	_kit_before = {}
	_uid_at.clear()
	_score_cache = {"rev": -1, "dest": "", "base": 0.0, "by": {}}
	_eb_dest_cache = {"rev": -1, "ms": -100000, "dest": ""}
	_memo_kept.clear()
	_memo_kept_sig = 0
	finished_cards = []
	_rev += 1
	# a starter pinch of ingredients so the kitchen is usable on day one
	ingredients = {"rad_pepper": 3, "bone_marrow": 3, "glow_honey": 3, "rust_salt": 2}
	sauces = [{"recipe": "basic_rub", "taste": [2.0, 0.0, 2.0], "portions": Balance.BATCH_PORTIONS, "value_mult": 1.0}]


func save_game() -> void:
	if not autosave or not slot_live:
		return
	var data := {
		"version": SAVE_VERSION, "audio": {"volume": Settings.volume, "music": Settings.music},      # v0.9.35: the volumes travel with the save
		"cash": cash, "mats": mats, "shards": shards, "ingredients": ingredients,
		"stash": stash, "equipped": equipped, "tanks": tanks, "armor_id": armor_id, "owned_armors": owned_armors,
		"next_uid": next_uid, "plots": plots, "expansions": expansions, "upgrades": upgrades,
		"still_blueprints": still_blueprints, "set_blueprints": set_blueprints, "recipes": recipes,
		"lures_owned": lures_owned, "active_lure": active_lure,
		"raw_meat": raw_meat, "sauced_meat": sauced_meat, "smoker": smoker, "cooked_meat": cooked_meat,
		"sauces": sauces, "pots": pots,
		"smoker_cook": smoker_cook, "smoker_hold": smoker_hold,
		"parked": parked, "destination": destination, "rep": rep, "fatigue": fatigue,
		"rep_rewards_claimed": rep_rewards_claimed, "sell_acc": sell_acc, "sales_today": sales_today,
		"cat_queue": cat_queue, "cat_coming": cat_coming, "cat_acc": cat_acc, "five_acc": five_acc, "five_on": five_on, "five_keep": five_keep, "cat_shelf": cat_shelf, "cats_met": cats_met, "run_boosts": run_boosts, "haul_avg": haul_avg, "haul_best": haul_best, "stats": stats, "best_threat_at": best_threat_at,
		"last_tick": last_tick, "in_run": in_run,
		"mutagen": mutagen, "lane_blueprints": lane_blueprints, "loadouts": loadouts,
		"custom_ads": custom_ads, "next_custom": next_custom, "showroom": showroom, "showroom_seen": showroom_seen,
		"board": board,
		"crew": crew, "next_crew_id": next_crew_id, "crew_loops": _active_crew_loops(),
		"remote_on": remote_on, "remote_truck": remote_truck, "remote_hurt": remote_hurt, "remote_call": remote_call, "shog_mem": shog_mem, "score_cal": score_cal, "equip_mode": equip_mode,
		"chef": chef, "chef_acc": _chef_acc, "sale_acc": _sale_acc,
		"eightball": eightball, "kit_hands": kit_hands, "start_dial": start_dial, "run_mutator": run_mutator,
		"favor": favor, "exotic_blueprints": exotic_blueprints, "exo_mats": exo_mats, "named": named, "affix_ver": AFFIX_VER, "econ_ver": ECON_VER, "meat_farm": meat_farm,
		"overseer": overseer, "ledger": ledger,
		"flux": flux, "contracts": contracts, "feast": feast, "feast_auto": feast_auto, "last_run_earned": last_run_earned,
		"keep_cash": keep_cash, "auto_log": auto_log,
		"legacy": legacy,                                                               # v0.9.21
	}
	# v0.6.2: write a temp file, then swap it in, keeping the previous save as .bak.
	# A crash or power cut mid-write used to leave a cut-off save that the next
	# start-up replaced with a new game.
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		_note("SAVE", "couldn't write %s (error %d)" % [ProjectSettings.globalize_path(tmp), FileAccess.get_open_error()])
		return
	f.store_string(JSON.stringify(data))
	f.close()
	var real := ProjectSettings.globalize_path(save_path)
	if FileAccess.file_exists(save_path):
		DirAccess.rename_absolute(real, real + ".bak")
	if DirAccess.rename_absolute(real + ".tmp", real) != OK:
		DirAccess.copy_absolute(real + ".tmp", real)


func load_game() -> bool:
	load_problem = ""
	if _load_file(save_path):
		if run_cut_off:
			save_game()              # write the abandoned run's penalty down once
		return true
	var bak := save_path + ".bak"
	if not FileAccess.file_exists(save_path) and not FileAccess.file_exists(bak):
		return false                 # first launch: nothing to read
	# v0.6.2: an unreadable save (cut off, hand-edited, from a newer build) is set
	# aside instead of being overwritten by a new game, and the backup is tried.
	var kept := _set_aside(save_path)
	if _load_file(bak):
		load_problem = "THE SAVE COULDN'T BE READ, SO THE ONE BEFORE IT WAS LOADED"
		if kept != "":
			load_problem += " (THE UNREADABLE FILE IS KEPT AS %s)" % kept.get_file().to_upper()
		save_game()
		return true
	_set_aside(bak)
	load_problem = "THE SAVE COULDN'T BE READ, SO A NEW GAME STARTED"
	if kept != "":
		load_problem += " (THE OLD FILE IS KEPT AS %s)" % kept.get_file().to_upper()
	return false


func _load_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var j := JSON.new()                 # (JSON.parse_string would print an engine error for a cut-off file)
	if j.parse(f.get_as_text()) != OK:
		return false
	var d = j.data
	if typeof(d) != TYPE_DICTIONARY or int(d.get("version", 0)) < 2 or int(d.get("version", 0)) > SAVE_VERSION:
		return false
	return _load_data(d)


## Rename an unreadable save so nothing overwrites it; returns the new path ("" if none).
func _set_aside(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var real := ProjectSettings.globalize_path(path)
	var to := "%s.unreadable_%d" % [real, int(Time.get_unix_time_from_system())]
	return to if DirAccess.rename_absolute(real, to) == OK else ""


## Saves from earlier versions, newest first: label, user folder, file, save version.
## Each version keeps its own user folder, so playing one never touches another.
const OLD_SAVES := [
	["v0.12.0", "MalevolentMeatMaster_v0120", "meatmaster_v0120_save.json", 3, 3],
	["v0.11.1", "MalevolentMeatMaster_v0111", "meatmaster_v0111_save.json", 3, 3],
	["v0.11.0", "MalevolentMeatMaster_v0110", "meatmaster_v0110_save.json", 3, 3],
	["v0.10.2", "MalevolentMeatMaster_v0102", "meatmaster_v0102_save.json", 3, 3],
	["v0.10.1", "MalevolentMeatMaster_v0101", "meatmaster_v0101_save.json", 3, 3],
	["v0.10.0", "MalevolentMeatMaster_v0100", "meatmaster_v0100_save.json", 3, 3],
	["v0.9.99", "MalevolentMeatMaster_v0999", "meatmaster_v0999_save.json", 3, 3],
	["v0.9.98", "MalevolentMeatMaster_v0998", "meatmaster_v0998_save.json", 3, 3],
	["v0.9.97", "MalevolentMeatMaster_v0997", "meatmaster_v0997_save.json", 3, 3],
	["v0.9.96", "MalevolentMeatMaster_v0996", "meatmaster_v0996_save.json", 3, 3],
	["v0.9.95", "MalevolentMeatMaster_v0995", "meatmaster_v0995_save.json", 3, 3],
	["v0.9.94", "MalevolentMeatMaster_v0994", "meatmaster_v0994_save.json", 3, 3],
	["v0.9.93", "MalevolentMeatMaster_v0993", "meatmaster_v0993_save.json", 3, 3],
	["v0.9.92", "MalevolentMeatMaster_v0992", "meatmaster_v0992_save.json", 3, 3],
	["v0.9.91", "MalevolentMeatMaster_v0991", "meatmaster_v0991_save.json", 3, 3],
	["v0.9.90", "MalevolentMeatMaster_v0990", "meatmaster_v0990_save.json", 3, 3],
	["v0.9.89", "MalevolentMeatMaster_v0989", "meatmaster_v0989_save.json", 3, 3],
	["v0.9.88", "MalevolentMeatMaster_v0988", "meatmaster_v0988_save.json", 3, 3],
	["v0.9.87", "MalevolentMeatMaster_v0987", "meatmaster_v0987_save.json", 3, 3],
	["v0.9.86", "MalevolentMeatMaster_v0986", "meatmaster_v0986_save.json", 3, 3],
	["v0.9.85", "MalevolentMeatMaster_v0985", "meatmaster_v0985_save.json", 3, 3],
	["v0.9.84", "MalevolentMeatMaster_v0984", "meatmaster_v0984_save.json", 3, 3],
	["v0.9.83", "MalevolentMeatMaster_v0983", "meatmaster_v0983_save.json", 3, 3],
	["v0.9.82", "MalevolentMeatMaster_v0982", "meatmaster_v0982_save.json", 3, 3],
	["v0.9.81", "MalevolentMeatMaster_v0981", "meatmaster_v0981_save.json", 3, 3],
	["v0.9.80", "MalevolentMeatMaster_v0980", "meatmaster_v0980_save.json", 3, 3],
	["v0.9.79", "MalevolentMeatMaster_v0979", "meatmaster_v0979_save.json", 3, 3],
	["v0.9.78", "MalevolentMeatMaster_v0978", "meatmaster_v0978_save.json", 3, 3],
	["v0.9.77", "MalevolentMeatMaster_v0977", "meatmaster_v0977_save.json", 3, 3],
	["v0.9.76", "MalevolentMeatMaster_v0976", "meatmaster_v0976_save.json", 3, 3],
	["v0.9.75", "MalevolentMeatMaster_v0975", "meatmaster_v0975_save.json", 3, 3],
	["v0.9.74", "MalevolentMeatMaster_v0974", "meatmaster_v0974_save.json", 3, 3],
	["v0.9.73", "MalevolentMeatMaster_v0973", "meatmaster_v0973_save.json", 3, 3],
	["v0.9.72", "MalevolentMeatMaster_v0972", "meatmaster_v0972_save.json", 3, 3],
	["v0.9.71", "MalevolentMeatMaster_v0971", "meatmaster_v0971_save.json", 3, 3],
	["v0.9.70", "MalevolentMeatMaster_v0970", "meatmaster_v0970_save.json", 3, 3],
	["v0.9.69", "MalevolentMeatMaster_v0969", "meatmaster_v0969_save.json", 3, 3],
	["v0.9.68", "MalevolentMeatMaster_v0968", "meatmaster_v0968_save.json", 3, 3],
	["v0.9.67", "MalevolentMeatMaster_v0967", "meatmaster_v0967_save.json", 3, 3],
	["v0.9.66", "MalevolentMeatMaster_v0966", "meatmaster_v0966_save.json", 3, 3],
	["v0.9.65", "MalevolentMeatMaster_v0965", "meatmaster_v0965_save.json", 3, 3],
	["v0.9.64", "MalevolentMeatMaster_v0964", "meatmaster_v0964_save.json", 3, 3],
	["v0.9.63", "MalevolentMeatMaster_v0963", "meatmaster_v0963_save.json", 3, 3],
	["v0.9.62", "MalevolentMeatMaster_v0962", "meatmaster_v0962_save.json", 3, 3],
	["v0.9.61", "MalevolentMeatMaster_v0961", "meatmaster_v0961_save.json", 3, 3],
	["v0.9.60", "MalevolentMeatMaster_v0960", "meatmaster_v0960_save.json", 3, 3],
	["v0.9.59", "MalevolentMeatMaster_v0959", "meatmaster_v0959_save.json", 3, 3],
	["v0.9.58", "MalevolentMeatMaster_v0958", "meatmaster_v0958_save.json", 3, 3],
	["v0.9.57", "MalevolentMeatMaster_v0957", "meatmaster_v0957_save.json", 3, 3],
	["v0.9.56", "MalevolentMeatMaster_v0956", "meatmaster_v0956_save.json", 3, 3],
	["v0.9.55", "MalevolentMeatMaster_v0955", "meatmaster_v0955_save.json", 3, 3],
	["v0.9.54", "MalevolentMeatMaster_v0954", "meatmaster_v0954_save.json", 3, 3],
	["v0.9.53", "MalevolentMeatMaster_v0953", "meatmaster_v0953_save.json", 3, 3],
	["v0.9.52", "MalevolentMeatMaster_v0952", "meatmaster_v0952_save.json", 3, 3],
	["v0.9.51", "MalevolentMeatMaster_v0951", "meatmaster_v0951_save.json", 3, 3],
	["v0.9.50", "MalevolentMeatMaster_v0950", "meatmaster_v0950_save.json", 3, 3],
	["v0.9.49", "MalevolentMeatMaster_v0949", "meatmaster_v0949_save.json", 3, 3],
	["v0.9.48", "MalevolentMeatMaster_v0948", "meatmaster_v0948_save.json", 3, 3],
	["v0.9.47", "MalevolentMeatMaster_v0947", "meatmaster_v0947_save.json", 3, 3],
	["v0.9.46", "MalevolentMeatMaster_v0946", "meatmaster_v0946_save.json", 3, 3],
	["v0.9.45", "MalevolentMeatMaster_v0945", "meatmaster_v0945_save.json", 3, 3],
	["v0.9.44", "MalevolentMeatMaster_v0944", "meatmaster_v0944_save.json", 3, 3],
	["v0.9.43", "MalevolentMeatMaster_v0943", "meatmaster_v0943_save.json", 3, 3],
	["v0.9.42", "MalevolentMeatMaster_v0942", "meatmaster_v0942_save.json", 3, 3],
	["v0.9.41", "MalevolentMeatMaster_v0941", "meatmaster_v0941_save.json", 3, 3],
	["v0.9.40", "MalevolentMeatMaster_v0940", "meatmaster_v0940_save.json", 3, 3],
	["v0.9.39", "MalevolentMeatMaster_v0939", "meatmaster_v0939_save.json", 3, 3],
	["v0.9.38", "MalevolentMeatMaster_v0938", "meatmaster_v0938_save.json", 3, 3],
	["v0.9.37", "MalevolentMeatMaster_v0937", "meatmaster_v0937_save.json", 3, 3],
	["v0.9.36", "MalevolentMeatMaster_v0936", "meatmaster_v0936_save.json", 3, 3],
	["v0.9.35", "MalevolentMeatMaster_v0935", "meatmaster_v0935_save.json", 3, 3],
	["v0.9.34", "MalevolentMeatMaster_v0934", "meatmaster_v0934_save.json", 3, 3],
	["v0.9.33", "MalevolentMeatMaster_v0933", "meatmaster_v0933_save.json", 3, 3],
	["v0.9.32", "MalevolentMeatMaster_v0932", "meatmaster_v0932_save.json", 3, 3],
	["v0.9.31", "MalevolentMeatMaster_v0931", "meatmaster_v0931_save.json", 3, 3],
	["v0.9.30", "MalevolentMeatMaster_v0930", "meatmaster_v0930_save.json", 3, 3],
	["v0.9.29", "MalevolentMeatMaster_v0929", "meatmaster_v0929_save.json", 3, 3],
	["v0.9.28", "MalevolentMeatMaster_v0928", "meatmaster_v0928_save.json", 3, 3],
	["v0.9.27", "MalevolentMeatMaster_v0927", "meatmaster_v0927_save.json", 3, 3],
	["v0.9.26", "MalevolentMeatMaster_v0926", "meatmaster_v0926_save.json", 3, 3],
	["v0.9.25", "MalevolentMeatMaster_v0925", "meatmaster_v0925_save.json", 3, 3],
	["v0.9.24", "MalevolentMeatMaster_v0924", "meatmaster_v0924_save.json", 3, 3],
	["v0.9.23", "MalevolentMeatMaster_v0923", "meatmaster_v0923_save.json", 3, 3],
	["v0.9.22", "MalevolentMeatMaster_v0922", "meatmaster_v0922_save.json", 3, 3],
	["v0.9.21", "MalevolentMeatMaster_v0921", "meatmaster_v0921_save.json", 3, 3],
	["v0.9.20", "MalevolentMeatMaster_v0920", "meatmaster_v0920_save.json", 3, 3],
	["v0.9.19", "MalevolentMeatMaster_v0919", "meatmaster_v0919_save.json", 3, 3],
	["v0.9.18", "MalevolentMeatMaster_v0918", "meatmaster_v0918_save.json", 3, 3],
	["v0.9.17", "MalevolentMeatMaster_v0917", "meatmaster_v0917_save.json", 3, 3],
	["v0.9.16", "MalevolentMeatMaster_v0916", "meatmaster_v0916_save.json", 3, 3],
	["v0.9.15", "MalevolentMeatMaster_v0915", "meatmaster_v0915_save.json", 3, 3],
	["v0.9.14", "MalevolentMeatMaster_v0914", "meatmaster_v0914_save.json", 3, 3],
	["v0.9.13", "MalevolentMeatMaster_v0913", "meatmaster_v0913_save.json", 3, 3],
	["v0.9.12", "MalevolentMeatMaster_v0912", "meatmaster_v0912_save.json", 3, 3],
	["v0.9.11", "MalevolentMeatMaster_v0911", "meatmaster_v0911_save.json", 3, 3],
	["v0.9.10", "MalevolentMeatMaster_v0910", "meatmaster_v0910_save.json", 3, 3],
	["v0.9.9", "MalevolentMeatMaster_v099", "meatmaster_v099_save.json", 3, 3],
	["v0.9.8", "MalevolentMeatMaster_v098", "meatmaster_v098_save.json", 3, 3],
	["v0.9.7", "MalevolentMeatMaster_v097", "meatmaster_v097_save.json", 3, 3],
	["v0.9.6", "MalevolentMeatMaster_v096", "meatmaster_v096_save.json", 3, 3],
	["v0.9.5", "MalevolentMeatMaster_v095", "meatmaster_v095_save.json", 3, 3],
	["v0.9.4", "MalevolentMeatMaster_v094", "meatmaster_v094_save.json", 3, 3],
	["v0.9.3", "MalevolentMeatMaster_v093", "meatmaster_v093_save.json", 3, 3],
	["v0.9.2", "MalevolentMeatMaster_v092", "meatmaster_v092_save.json", 3, 3],
	["v0.9.1", "MalevolentMeatMaster_v091", "meatmaster_v091_save.json", 3, 3],
	["v0.9.0", "MalevolentMeatMaster_v090", "meatmaster_v090_save.json", 3, 3],
	["v0.8.9", "MalevolentMeatMaster_v089", "meatmaster_v089_save.json", 3, 3],
	["v0.8.8", "MalevolentMeatMaster_v088", "meatmaster_v088_save.json", 3, 3],
	["v0.8.7", "MalevolentMeatMaster_v087", "meatmaster_v087_save.json", 3, 3],
	["v0.8.6", "MalevolentMeatMaster_v086", "meatmaster_v086_save.json", 3, 3],
	["v0.8.5", "MalevolentMeatMaster_v085", "meatmaster_v085_save.json", 3, 3],
	["v0.8.4", "MalevolentMeatMaster_v084", "meatmaster_v084_save.json", 3, 3],
	["v0.8.3", "MalevolentMeatMaster_v083", "meatmaster_v083_save.json", 3, 3],
	["v0.8.2", "MalevolentMeatMaster_v082", "meatmaster_v082_save.json", 3, 3],
	["v0.8.1", "MalevolentMeatMaster_v081", "meatmaster_v081_save.json", 3, 3],
	["v0.8.0", "MalevolentMeatMaster_v080", "meatmaster_v080_save.json", 3, 3],
	["v0.7.12", "MalevolentMeatMaster_v0712", "meatmaster_v0712_save.json", 3, 3],
	["v0.7.11", "MalevolentMeatMaster_v0711", "meatmaster_v0711_save.json", 3, 3],
	["v0.7.10", "MalevolentMeatMaster_v0710", "meatmaster_v0710_save.json", 3, 3],     # (three slots: slot n imports into slot n)
	["v0.7.9", "MalevolentMeatMaster_v079", "meatmaster_v079_save.json", 3],
	["v0.7.8", "MalevolentMeatMaster_v078", "meatmaster_v078_save.json", 3],
	["v0.7.7", "MalevolentMeatMaster_v077", "meatmaster_v077_save.json", 3],
	["v0.7.6", "MalevolentMeatMaster_v076", "meatmaster_v076_save.json", 3],
	["v0.7.5", "MalevolentMeatMaster_v075", "meatmaster_v075_save.json", 3],
	["v0.7.4", "MalevolentMeatMaster_v074", "meatmaster_v074_save.json", 3],
	["v0.7.3", "MalevolentMeatMaster_v073", "meatmaster_v073_save.json", 3],
	["v0.7.2", "MalevolentMeatMaster_v072", "meatmaster_v072_save.json", 3],
	["v0.7.1", "MalevolentMeatMaster_v071", "meatmaster_v071_save.json", 3],
	["v0.7.0", "MalevolentMeatMaster_v070", "meatmaster_v070_save.json", 3],
	["v0.6.10", "MalevolentMeatMaster_v0610", "meatmaster_v0610_save.json", 3],
	["v0.6.9", "MalevolentMeatMaster_v069", "meatmaster_v069_save.json", 3],
	["v0.6.8", "MalevolentMeatMaster_v068", "meatmaster_v068_save.json", 3],
	["v0.6.7", "MalevolentMeatMaster_v067", "meatmaster_v067_save.json", 3],
	["v0.6.6", "MalevolentMeatMaster_v066", "meatmaster_v066_save.json", 3],
	["v0.6.5", "MalevolentMeatMaster_v065", "meatmaster_v065_save.json", 3],
	["v0.6.4", "MalevolentMeatMaster_v064", "meatmaster_v064_save.json", 3],
	["v0.6.3", "MalevolentMeatMaster_v063", "meatmaster_v063_save.json", 3],
	["v0.6.2", "MalevolentMeatMaster_v062", "meatmaster_v062_save.json", 3],
	["v0.6.1", "MalevolentMeatMaster_v061", "meatmaster_v061_save.json", 3],
	["v0.6", "MalevolentMeatMaster_v06", "meatmaster_v06_save.json", 3],
	["v0.5", "MalevolentMeatMaster_v05", "meatmaster_v05_save.json", 3],
	["v0.4", "MalevolentMeatMaster_v04", "meatmaster_v04_save.json", 3],
	["v0.3", "MalevolentMeatMaster_v03", "meatmaster_v03_save.json", 2],
]


## v0.7.10: an entry may carry a 5th number, its build's slot count; slot n of such a build adds
## "_n" before ".json". A build with one save offers it to every slot.
func _old_save_path(entry: Array, n := 1) -> String:
	var file := str(entry[2])
	if n > 1 and entry.size() > 4 and n <= int(entry[4]):
		file = file.trim_suffix(".json") + "_%d.json" % n
	return OS.get_user_data_dir().get_base_dir().path_join(str(entry[1])).path_join(file)


## Whether an earlier build's save file holds real progress (so booting an intermediate build for a few
## seconds without playing does not shadow an earlier career when importing).
func _old_save_has_progress(path: String) -> bool:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = j.data
	if int(d.get("version", 3)) < 3:
		return true
	var st: Dictionary = d.get("stats", {}) if d.get("stats", {}) is Dictionary else {}
	var leg: Dictionary = d.get("legacy", {}) if d.get("legacy", {}) is Dictionary else {}
	return (int(st.get("runs", 0)) > 0 or int(d.get("cash", 0)) > 0
		or int(leg.get("level", 0)) > 0 or int(leg.get("berries", 0)) > 0
		or (d.get("crew", []) as Array).size() > 0 or (d.get("stash", []) as Array).size() > 7
		or not (d.get("eightball", {}) as Dictionary).is_empty())


## The newest earlier save on this computer for slot n: {label, path, version}, or {} if none.
func older_save(n := -1) -> Dictionary:
	if n < 1:
		n = slot
	for e in OLD_SAVES:
		var p := _old_save_path(e, n)
		if FileAccess.file_exists(p) and _old_save_has_progress(p):
			return {"label": e[0], "path": p, "version": e[3]}
	return {}


func has_older_save() -> bool:
	return not older_save().is_empty()


## Bring the newest earlier save over (it is only read, never changed).
## A v0.4 save loads as it is; a v0.3 save's parts turn into their nearest lane part.
func import_older() -> bool:
	var o := older_save()
	if o.is_empty():
		return false
	return _import_from(str(o["path"]), int(o["version"]))


# ======================================================================= v0.7.10: save slots
## Slot n's file (1 is slot_base, the others add "_n" before ".json").
func slot_path(n: int) -> String:
	if n <= 1:
		return slot_base
	return slot_base.trim_suffix(".json") + "_%d.json" % n


## What slot n holds, without loading it: {slot, exists, current, runs, best_threat, cash,
## play_time, crew, parts, saved (unix time)}, or {slot, exists: false}. "problem" if it can't be read.
## The slot in use reports what's in memory.
func slot_info(n: int) -> Dictionary:
	var p := slot_path(n)
	var out := {"slot": n, "exists": false, "current": n == slot and save_path == p}
	if n == slot and save_path == p and slot_live:
		out.merge({"exists": true, "runs": int(stats["runs"]), "best_threat": int(stats["best_threat"]), "cash": cash, "spicy": spicy_level(),
			"play_time": float(stats.get("play_time", 0.0)), "crew": crew.size(), "parts": stash.size(), "saved": now()}, true)
		return out
	var src := p if FileAccess.file_exists(p) else (p + ".bak" if FileAccess.file_exists(p + ".bak") else "")
	if src == "":
		return out
	out["exists"] = true
	out["saved"] = FileAccess.get_modified_time(src)
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(src)) != OK or typeof(j.data) != TYPE_DICTIONARY:
		out["problem"] = "CAN'T BE READ"
		return out
	var d: Dictionary = j.data
	var st: Dictionary = d.get("stats", {}) if typeof(d.get("stats", {})) == TYPE_DICTIONARY else {}
	out.merge({"runs": int(st.get("runs", 0)), "best_threat": int(st.get("best_threat", 0)), "cash": int(d.get("cash", 0)),
		"play_time": float(st.get("play_time", 0.0)), "crew": (d.get("crew", []) as Array).size() if d.get("crew", []) is Array else 0,
		"parts": (d.get("stash", []) as Array).size() if d.get("stash", []) is Array else 0,
		"spicy": int((d.get("legacy", {}) as Dictionary).get("level", 0)) if d.get("legacy", {}) is Dictionary else 0}, true)
	return out


## Switch to slot n: the slot in use is saved first, then n is loaded (a new game if it's empty),
## with its time away counted. Remembered for the next start.
func use_slot(n: int) -> void:
	n = clampi(n, 1, SLOT_COUNT)
	if n == slot and save_path == slot_path(n) and slot_live:
		return
	_leave_slot(n)
	_open_slot_file()
	_start_session()
	_emit_changed()


## A new game in slot n (whatever it held is replaced).
func new_game_in(n: int) -> void:
	n = clampi(n, 1, SLOT_COUNT)
	_leave_slot(n)
	new_game()
	_start_session()


## The newest earlier build's save into slot n (replacing what it held). False if there's none
## or it can't be read; then the slot keeps what it had.
func import_older_into(n: int) -> bool:
	n = clampi(n, 1, SLOT_COUNT)
	var o := older_save(n)
	if o.is_empty():
		return false
	_leave_slot(n)
	slot_live = true
	if _import_from(str(o["path"]), int(o["version"])):
		_start_session()
		return true
	if not load_game():
		_reset_state()
		slot_live = false
	_emit_changed()
	return false


## Delete slot n's save, its backup and its career journal. Deleting the slot in use leaves an
## empty game that isn't saved until a new game, a load or an import.
func delete_slot(n: int) -> void:
	n = clampi(n, 1, SLOT_COUNT)
	var p := slot_path(n)
	DebugLog.event("SAVE", "deleted slot %d (%s)" % [n, ProjectSettings.globalize_path(p)])
	if n == slot and save_path == p:
		slot_live = false
		_reset_state()
	for f in [p, p + ".bak", p + ".tmp", journal_path(p)]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	_emit_changed()


func _leave_slot(n: int) -> void:
	save_game()
	slot = n
	save_path = slot_path(n)
	load_problem = ""
	run_cut_off = false
	_save_timer = 0.0
	_tick_timer = 0.0
	Settings.save_slot = n
	if autosave:
		Settings.save()


## Where a v0.3 save would be (its own user folder, next to this version's).
func v03_save_path() -> String:
	# v0.6.2 fix: was OLD_SAVES[1], which stopped being v0.3 once newer builds joined the list
	for e in OLD_SAVES:
		if str(e[0]) == "v0.3":
			return _old_save_path(e)
	return ""


func has_v03_save() -> bool:
	return FileAccess.file_exists(v03_save_path())


func import_v03() -> bool:
	if not has_v03_save():
		return false
	return _import_from(v03_save_path(), 2)


func _import_from(path: String, version: int) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var j := JSON.new()
	if j.parse(f.get_as_text()) != OK or typeof(j.data) != TYPE_DICTIONARY or int(j.data.get("version", 0)) != version:
		return false
	_reset_state()
	if not _load_data(j.data):
		_reset_state()
		_note("SAVE", "import failed: " + path)
		return false
	_import_audio(path, j.data)
	save_game()
	_journal_reset()
	if FileAccess.file_exists(path + ".career.jsonl"):     # v0.7.2: a journal comes along with its save
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path + ".career.jsonl"), ProjectSettings.globalize_path(journal_path()))
	_note("SAVE", "imported %s (save version %d): %s" % [path, version, save_summary()])
	_check_milestones(true)
	_emit_changed()
	return true


## v0.9.35: a save brought in from another build brings its volumes: the ones written in it, or (a save from
## before v0.9.35) the ones in that build's settings file beside it. Every build has its own folder, so
## without this each new build started at the default volume.
func _import_audio(path: String, d: Dictionary) -> void:
	var vol := -1.0
	var mus := -1.0
	var a = d.get("audio", null)
	if a is Dictionary:
		vol = float(a.get("volume", -1.0))
		mus = float(a.get("music", -1.0))
	else:
		var cf := ConfigFile.new()
		if cf.load(path.get_base_dir().path_join("settings.cfg")) == OK:
			vol = float(cf.get_value("audio", "volume", -1.0))
			mus = float(cf.get_value("audio", "music", -1.0))
	if vol < 0.0 and mus < 0.0:
		return
	if vol >= 0.0:
		Settings.volume = clampf(vol, 0.0, 1.0)
	if mus >= 0.0:
		Settings.music = clampf(mus, 0.0, 1.0)
	Settings.apply()
	Settings.save()
	Settings.changed.emit()
	_note("SAVE", "volumes from the imported save: master %d%%, music %d%%" % [roundi(Settings.volume * 100.0), roundi(Settings.music * 100.0)])


## Overlay a parsed save onto a fresh state. v0.3 saves (version 2) load too:
## their retired parts turn into the nearest v0.4 lane part (decision 10).
func _load_data(d: Dictionary) -> bool:
	_reset_state()                   # defaults first, then overlay what was saved
	load_notes = []                  # (v0.9.10: from the start, so every step of the load can add one)
	exo_taken_off = []
	cash = int(d.get("cash", 0))
	for m in mats:
		mats[m] = float(d.get("mats", {}).get(m, 0.0))
	shards = int(d.get("shards", 0))
	ingredients = _int_dict(d.get("ingredients", {}), WorldDB.INGREDIENTS)
	next_uid = int(d.get("next_uid", 1))
	_load_affix_ver = int(d.get("affix_ver", 1))
	_exo_converted = {}
	stash = []
	for raw in d.get("stash", []):
		var it := _sanitize_item(raw)
		if not it.is_empty():
			stash.append(it)
			next_uid = maxi(next_uid, int(it["uid"]) + 1)
	var eq: Dictionary = d.get("equipped", {})
	for slot in ItemDB.SLOTS:
		if eq.has(slot):
			equipped[slot] = int(eq[slot])
	tanks = []
	for t in d.get("tanks", []):
		tanks.append({"fuel": str(t.get("fuel", ""))})
	armor_id = str(d.get("armor_id", ItemDB.STARTER_ARMOR))
	owned_armors = _valid_list(d.get("owned_armors", []), ItemDB.ARMORS, [ItemDB.STARTER_ARMOR])
	if not owned_armors.has(armor_id):
		armor_id = ItemDB.STARTER_ARMOR
	var sp: Array = (d.get("plots", []) as Array).duplicate(true)
	var farm_plot := false
	if sp.size() > WorldDB.PLOT_COUNT:            # v0.9.10: the 8th plot is the Mystery Meat Farm now
		for k in range(WorldDB.PLOT_COUNT, sp.size()):
			if not (sp[k] is Dictionary):
				continue
			farm_plot = farm_plot or bool(sp[k].get("open", false))
			if str(sp[k].get("fuel", "")) == "":
				continue
			for j in WorldDB.PLOT_COUNT:           # its still moves to an empty plot (one is always free: 7 fuels)
				if sp[j] is Dictionary and bool(sp[j].get("open", false)) and str(sp[j].get("fuel", "")) == "":
					sp[j] = sp[k]
					sp[k] = {}
					break
	for i in mini(sp.size(), plots.size()):
		var p: Dictionary = sp[i]
		var attach := [null, null, null, null]
		var sa: Array = p.get("attach", [])
		for j in mini(4, sa.size()):
			if sa[j] is Dictionary and FuelDB.ATTACHMENTS.has(sa[j].get("id", "")):
				attach[j] = {"id": sa[j]["id"], "lvl": int(sa[j].get("lvl", 1))}
		var fuel := str(p.get("fuel", ""))
		plots[i] = {"open": bool(p.get("open", false)), "fuel": fuel if FuelDB.FUELS.has(fuel) else "",
					"level": int(p.get("level", 0)), "tank_level": int(p.get("tank_level", 0)), "attach": attach}
	expansions = int(d.get("expansions", 0))
	meat_farm = _sanitize_farm(d.get("meat_farm", {}))
	if farm_plot and meat_farm.is_empty():        # (a save that had opened the 8th plot gets the farm in its place)
		meat_farm = {"acc": 0.0, "grown": 0, "since": now()}
		load_notes.append("The yard's 8th plot is the Mystery Meat Farm now, and yours is built: it grows %d raw cuts every %s." % [Balance.MEAT_FARM_CUTS, UITheme.time_text(meat_farm_interval())])
	var up: Dictionary = d.get("upgrades", {})
	for k in upgrades:
		upgrades[k] = int(up.get(k, 0))
	still_blueprints = _valid_list(d.get("still_blueprints", []), FuelDB.FUELS, ["fuel_lard"])
	var sb_raw := []
	for pid in (d.get("set_blueprints", []) if d.get("set_blueprints", []) is Array else []):
		var np := SetDB.retired_piece(str(pid))         # v0.9.24: a retired set's blueprint is its survivor's
		sb_raw.append(np if np != "" else str(pid))
	set_blueprints = _valid_list(sb_raw, SetDB.PIECES, [])
	recipes = _valid_list(d.get("recipes", []), WorldDB.RECIPES, recipes)
	# v0.9.50: a lure a coat; the three old ones were for the Persian, the Tabby and (GLOWING FISH) the Sphynx
	var old_lures := {"lure_odd": "lure_hairless"}
	lures_owned = _valid_list((d.get("lures_owned", []) if d.get("lures_owned", []) is Array else []).map(func(x): return old_lures.get(str(x), str(x))), WorldDB.LURES, [])
	active_lure = str(old_lures.get(str(d.get("active_lure", "")), str(d.get("active_lure", ""))))
	raw_meat = _lots(d.get("raw_meat", []))
	sauced_meat = _lots(d.get("sauced_meat", []))
	smoker = _lots(d.get("smoker", []))
	cooked_meat = _lots(d.get("cooked_meat", []))
	var ev := int(d.get("econ_ver", 0))        # v0.9.14: meat saved at another price is worth what new meat is
	if ev != ECON_VER:
		var was := float(Balance.ECON_PRICE.get(ev, 1.0))
		for lots in [raw_meat, sauced_meat, smoker, cooked_meat]:
			for l in lots:
				l["value"] = snappedf(float(l["value"]) * Balance.MEAT_VALUE_BASE / was, 0.001)
	sauced_meat = _sauced_merged(sauced_meat)    # v0.9.85: a save's thousands of small lots, as the few they are
	sauces = []
	for s in d.get("sauces", []):
		sauces.append({"recipe": str(s.get("recipe", "basic_rub")), "taste": _taste(s.get("taste", [0, 0, 0])),
					   "portions": int(s.get("portions", 0)), "value_mult": float(s.get("value_mult", 1.0))})
	pots = []
	for s in d.get("pots", []):
		pots.append({"recipe": str(s.get("recipe", "basic_rub")), "taste": _taste(s.get("taste", [0, 0, 0])),
					 "portions": int(s.get("portions", 0)), "value_mult": float(s.get("value_mult", 1.0)),
					 "end": float(s.get("end", 0.0))})
	smoker_cook = clampf(float(d.get("smoker_cook", 0.0)), 0.0, 1.0) if not smoker.is_empty() else 0.0
	smoker_hold = bool(d.get("smoker_hold", false))
	# v0.9.89: the loot filter is gone. A save's filter rules, saved stash searches and coloured marks are dropped,
	# and the load's note says so once (the keys are not written again).
	_had_filters = d.has("loot_rules") or d.has("loot_filter")
	parked = str(d.get("parked", "outskirts"))
	destination = str(d.get("destination", "outskirts"))
	if not WorldDB.DESTINATIONS.has(parked):
		parked = "outskirts"
	if not WorldDB.DESTINATIONS.has(destination):
		destination = "outskirts"
	# (v0.9.11: an older save's heat dials are ignored: the dial is gone)
	for fac in rep:
		rep[fac] = float(d.get("rep", {}).get(fac, 0.0))
		var fa: Array = d.get("fatigue", {}).get(fac, [0, 0, 0])
		fatigue[fac] = [float(fa[0]), float(fa[1]), float(fa[2])]
		rep_rewards_claimed[fac] = int(d.get("rep_rewards_claimed", {}).get(fac, 0))
		# v0.6.10: sets grew a piece for every slot; a reputation reward that gave a set's
		# blueprints gives the new pieces' too
		for lvl in WorldDB.FACTIONS[fac]["rewards"]:
			var rw: Dictionary = WorldDB.FACTIONS[fac]["rewards"][lvl]
			if int(lvl) <= int(rep_rewards_claimed[fac]) and SetDB.SETS.has(rw.get("set_blueprint", "")):
				for piece in SetDB.SETS[rw["set_blueprint"]]["pieces"]:
					if not set_blueprints.has(piece):
						set_blueprints.append(piece)
	sell_acc = float(d.get("sell_acc", 0.0))
	sales_today = float(d.get("sales_today", 0.0))
	cat_queue = []
	for c in d.get("cat_queue", []):
		if WorldDB.CATS.has(c):
			cat_queue.append(c)
	cat_coming = []
	for c in (d.get("cat_coming", []) if d.get("cat_coming", []) is Array else []):
		if WorldDB.CATS.has(c) and cat_coming.size() < Balance.CAT_COMING:
			cat_coming.append(c)
	_fill_coming()
	cat_acc = float(d.get("cat_acc", 0.0))
	five_acc = clampf(float(d.get("five_acc", 0.0)), 0.0, 1.0)
	five_on = bool(d.get("five_on", true))
	cat_shelf = []
	for c in (d.get("cat_shelf", []) if d.get("cat_shelf", []) is Array else []):
		if WorldDB.CATS.has(str(c)) and cat_shelf.size() < Balance.CAT_SHELF:
			cat_shelf.append(str(c))
	cats_met = {}
	var met = d.get("cats_met", {})
	for c in WorldDB.CATS:
		if met is Dictionary and int(met.get(c, 0)) > 0:
			cats_met[c] = int(met[c])
	if cats_met.is_empty() and int((d.get("stats", {}) as Dictionary).get("cats", 0)) > 0:      # an older save: you have met the ten old coats
		for c in WorldDB.CATS:
			if not c in ["red", "cyclops"]:
				cats_met[c] = 1
	run_boosts = {"meat": 0, "salvage": 0}
	var rb = d.get("run_boosts", {})
	if rb is Dictionary:
		for k in run_boosts:
			run_boosts[k] = clampi(int(rb.get(k, 0)), 0, Balance.CAT_BOOST_CAP)
	haul_avg = {}
	haul_best = {}
	for pair in [[haul_avg, d.get("haul_avg", {})], [haul_best, d.get("haul_best", {})]]:
		if pair[1] is Dictionary:
			for k in pair[1]:
				if str(k) == "sold" or WorldDB.MATERIALS.has(str(k)):
					pair[0][str(k)] = maxf(0.0, float(pair[1][k]))
	cat_gold = {}
	five_keep = []
	for c in d.get("five_keep", []):
		if WorldDB.CATS.has(String(c)) and not five_keep.has(String(c)):
			five_keep.append(String(c))
	_five_told = ""
	var st: Dictionary = d.get("stats", {})
	for k in stats:
		if st.has(k):
			stats[k] = st[k]
	best_threat_at = {}
	for k in d.get("best_threat_at", {}):
		best_threat_at[k] = int(d["best_threat_at"][k])
	last_tick = float(d.get("last_tick", now()))
	in_run = false                   # a run in progress when the game closed counts as abandoned
	run_cut_off = bool(d.get("in_run", false))
	if run_cut_off:                  # v0.6.2: it said so but skipped the penalty (a free escape from a bad run)
		stats["deaths"] = int(stats["deaths"]) + 1
		_overcook_smoker()
	mutagen = int(d.get("mutagen", 0))
	lane_blueprints = _valid_list(d.get("lane_blueprints", []), ItemDB.ARCHETYPES, _starter_lanes())
	for l in _starter_lanes():
		if not lane_blueprints.has(l):
			lane_blueprints.append(l)
	if int(d.get("version", 0)) < 3:             # a v0.3 save: you know the lanes your converted parts belong to
		for it in stash:
			var ln := item_lane(it)
			if ln != "" and not lane_blueprints.has(ln):
				lane_blueprints.append(ln)
	# v0.9.7: the Library (recorded affix rolls for Recalibrate) is gone; old saves' "library" is ignored
	loadouts = []
	for l in d.get("loadouts", []):
		if l is Dictionary:
			loadouts.append(_clean_loadout(l))
	_drop_cat_order_loadouts()               # v0.9.12: orders for a cat keep no loadout
	custom_ads = []                      # v0.8.8: before the orders, which look their builds up
	next_custom = maxi(1, int(d.get("next_custom", 1)))
	for c in (d.get("custom_ads", []) if d.get("custom_ads", []) is Array else []):
		if c is Dictionary:
			var ca := _sanitize_custom_ad(c)
			if not ca.is_empty() and _custom_index(String(ca["id"])) < 0:
				custom_ads.append(ca)
				next_custom = maxi(next_custom, int(String(ca["id"]).trim_prefix("custom_")) + 1)
	showroom = []                        # v0.9.0: the Showroom's stock (an older save gets new stock)
	showroom_seen = []
	for key in ["showroom", "showroom_seen"]:
		var into: Array = showroom if key == "showroom" else showroom_seen
		for sid in (d.get(key, []) if d.get(key, []) is Array else []):
			if not BuildAds.get_ad(String(sid)).is_empty() and not String(sid).begins_with("custom_") and not String(sid).begins_with("cat_kit_") and not into.has(String(sid)):
				into.append(String(sid))
	if not _stock_ok():
		restock_showroom()
	board = []
	for b in d.get("board", []):
		if b is Dictionary:
			board.append(b)
	if not dest_unlocked(destination):   # v0.6.2: an armed Gauntlet isn't saved; don't wake up somewhere locked
		destination = "outskirts"
	_repair_loadout()
	if crew_sim != null:
		crew_sim.clear_all()
	next_crew_id = maxi(1, int(d.get("next_crew_id", 1)))
	crew = _sanitize_crew(d.get("crew", []))
	_offline_crew_loops = {}
	var cl_raw = d.get("crew_loops", {})
	if cl_raw is Dictionary:
		for k in cl_raw:
			if bool(cl_raw[k]):
				_offline_crew_loops[str(int(str(k)))] = true
	if _crew_kits_folded > 0:
		_crew_kits_folded = 0
	remote_on = bool(d.get("remote_on", false))
	remote_truck = clampf(float(d.get("remote_truck", -1.0)), -1.0, 99.0)
	remote_hurt = int(d.get("remote_hurt", Balance.REMOTE_HURT_HP)) if REMOTE_HURTS.has(int(d.get("remote_hurt", Balance.REMOTE_HURT_HP))) else Balance.REMOTE_HURT_HP
	equip_mode = str(d.get("equip_mode", "order"))
	kit_hands = str(d.get("kit_hands", "")) if KIT_HANDS.has(str(d.get("kit_hands", ""))) else "off"      # v0.9.81: a save from before: OFF
	# v0.9.63: the four call conditions (an older save had only the HP number)
	remote_call = {"any": false, "hp": true, "hp_at": int(remote_call["hp_at"]), "armor": false, "armor_at": 0, "boss": true, "crowd": true, "crowd_at": Balance.REMOTE_CROWD_HEARTS}
	shog_mem = {}                        # v0.9.73
	_shog_at = 0
	score_cal = {}
	var sc0 = d.get("score_cal", {})
	if sc0 is Dictionary:
		for k in sc0:
			if WorldDB.DESTINATIONS.has(String(k)) and sc0[k] is Array and (sc0[k] as Array).size() >= 2:
				score_cal[String(k)] = [clampf(float(sc0[k][0]), -Balance.SCORE_CAL_MAX, Balance.SCORE_CAL_MAX), int(sc0[k][1])]
	var sm0 = d.get("shog_mem", {})
	if sm0 is Dictionary:
		for k in sm0:
			var e0 = sm0[k]
			if not (e0 is Dictionary):
				continue
			var died := {}
			var d0 = e0.get("died", {})
			if d0 is Dictionary:
				for dk in d0:
					var dv = d0[dk]
					if dv is Array and dv.size() >= 2:
						died[str(dk)] = [float(dv[0]), int(dv[1]), int(dv[2]) if dv.size() >= 3 else 0,      # v0.9.79: + deaths in a row there
							maxf(0.0, float(dv[3])) if dv.size() >= 4 else 0.0]                                  # v0.9.90: + what the kit held there by the score
			var hold := {}                       # v0.9.76
			var h0 = e0.get("hold", {})          # (a v0.9.73 save has none)
			if h0 is Dictionary:
				for hk in h0:
					hold[str(hk)] = maxf(0.0, float(h0[hk]))
			shog_mem[str(k)] = {"c": maxf(0.0, float(e0.get("c", 0.0))), "n": int(e0.get("n", 0)), "died": died, "hold": hold, "at": int(e0.get("at", 0))}
			_shog_at = maxi(_shog_at, int(e0.get("at", 0)))
		_shog_migrate()                      # v0.9.90: by build
	_ft_key = ""
	var rc0 = d.get("remote_call", {})
	if rc0 is Dictionary:
		for k in remote_call:
			if rc0.has(k):
				remote_call[k] = clampi(int(rc0[k]), int(REMOTE_CALL_RANGE[k][0]), int(REMOTE_CALL_RANGE[k][1])) if REMOTE_CALL_RANGE.has(k) else bool(rc0[k])
	chef = _sanitize_chef(d.get("chef", {}))
	_chef_acc = clampf(float(d.get("chef_acc", 0.0)), 0.0, 1.0)
	_sale_acc = clampf(float(d.get("sale_acc", 0.0)), 0.0, 1.0)
	eightball = {}
	var eb = d.get("eightball", {})
	if eb is Dictionary and not (eb as Dictionary).is_empty():
		eightball = {"on": false, "since": float(eb.get("since", 0.0)), "runs": maxi(0, int(eb.get("runs", 0))),
			"orders": [],
			"auto_equip": bool(eb.get("auto_equip", false)), "matched": maxi(0, int(eb.get("matched", 0))),
			# v0.8.1: crew farming and crafting for the order (v0.8.2: the orders themselves come from _orders_from)
			"crew_farm": bool(eb.get("crew_farm", false)),
			"crew_minutes": int(eb.get("crew_minutes", 60)) if Balance.CREW_TRIP_MINUTES.has(int(eb.get("crew_minutes", 60))) else 60,
			"crew_sent": maxi(0, int(eb.get("crew_sent", 0))),
			"crafted": maxi(0, int(eb.get("crafted", 0))),
			# v0.8.4: the automation settings
			"start_mode": String(eb.get("start_mode", "comfort")) if START_MODES.has(String(eb.get("start_mode", ""))) else "comfort",
			"idle": _idle_from_save(String(eb.get("idle", "help"))),             # v0.9.18: one idle (help / stop)
			"crew_idle": _idle_from_save(String(eb.get("crew_idle", "help"))),
			"gauntlet": bool(eb.get("gauntlet", false)), "gauntlet_week": int(eb.get("gauntlet_week", -1)),
			"temper": bool(eb.get("temper", false)), "tempered": maxi(0, int(eb.get("tempered", 0))),
			"craft_kinds": (eb.get("craft_kinds", {}) as Dictionary).duplicate() if eb.get("craft_kinds", {}) is Dictionary else {},
			"rr": maxi(0, int(eb.get("rr", 0))),                                       # v0.9.24: whose turn
			# v0.9.38: the build you wear, the wait before a run, the stop conditions
			"wear": String(eb.get("wear", "")),
			# v0.9.84: wear_set: MY BUILD has been settled under v0.9.81's rules (a save from before takes its WEAR
			# build, or its first, once); wear_none: you chose NONE, so nothing marks a build for you
			"wear_set": bool(eb.get("wear_set", d.has("kit_hands"))), "wear_none": bool(eb.get("wear_none", false)),
			"done_told": String(eb.get("done_told", "")),
			"delay": int(eb.get("delay", 8)) if EB_DELAYS.has(int(eb.get("delay", 8))) else 8,
			"runs_left": maxi(0, int(eb.get("runs_left", 0))), "stop_after": bool(eb.get("stop_after", false))}
		# v0.9.48: the order of work, the new stops, the numbers, the standing instruction, programs
		eightball["mode"] = "top" if String(eb.get("mode", "turn")) == "top" else "turn"
		# v0.9.90: the places where runs for a boss's drop have killed no boss: {place: {n, hold}}
		for dry_key in ["dry", "dry_push"]:
			var dry_in = eb.get(dry_key, {})
			if dry_in is Dictionary:
				var dry_out := {}
				for dk in dry_in:
					if WorldDB.DESTINATIONS.has(String(dk)) and dry_in[dk] is Dictionary:
						dry_out[String(dk)] = {"n": maxi(0, int(dry_in[dk].get("n", 0))), "hold": float(dry_in[dk].get("hold", 0.0))}
				eightball[dry_key] = dry_out
		eightball["stop_mins"] = clampi(int(eb.get("stop_mins", 0)), 0, 600)
		eightball["stop_goal"] = bool(eb.get("stop_goal", false))
		for k in EB_NUMS:
			if eb.has(k):
				eightball[k] = int(eb[k])
		eightball["fallback"] = _sanitize_goal(eb["fallback"]) if eb.get("fallback", {}) is Dictionary and not (eb.get("fallback", {}) as Dictionary).is_empty() else {}
		eightball["programs"] = []
		for pr in (eb.get("programs", []) if eb.get("programs", []) is Array else []):
			if pr is Dictionary and str(pr.get("name", "")) != "" and pr.get("goals", []) is Array and (eightball["programs"] as Array).size() < 12:
				(eightball["programs"] as Array).append({"name": str(pr["name"]).substr(0, 24), "mode": str(pr.get("mode", "turn")), "goals": (pr["goals"] as Array).duplicate(true),
					"fallback": (pr.get("fallback", {}) as Dictionary).duplicate(true) if pr.get("fallback", {}) is Dictionary else {}})
		for k in ["fb_adj", "fb_deaths"]:
			if int(eb.get(k, 0)) > 0:
				eightball[k] = int(eb[k])
		if eb.has("fb_adj_power"):
			eightball["fb_adj_power"] = float(eb["fb_adj_power"])
		if String(eb.get("idle", "")) == "exo_bp" or String(eb.get("crew_idle", "")) == "exo_bp":
			eightball["idle_exo_all"] = true      # v0.9.18: an old EXOTIC BLUEPRINTS idle becomes the one-of-every-exotic goal (added once the lists are in)
	overseer = _sanitize_overseer(d.get("overseer", {}))
	legacy = _sanitize_legacy(d.get("legacy", {}))                   # v0.9.21
	# v0.9.24: THE HANDS KEEP is an amount (a save from before it, whatever its share, starts at the default)
	keep_cash = int(d.get("keep_cash", Balance.KEEP_DEFAULT)) if Balance.KEEP_AMOUNTS.has(int(d.get("keep_cash", -1))) else Balance.KEEP_DEFAULT
	auto_log = []
	var al = d.get("auto_log", [])
	if al is Array:
		for x in al.slice(-AUTO_LOG_MAX):
			if x is Dictionary:
				auto_log.append({"t": float(x.get("t", 0.0)), "who": String(x.get("who", "")), "text": String(x.get("text", ""))})
	run_mutator = String(d.get("run_mutator", ""))
	if not EndgameDB.MUTATORS.has(run_mutator):
		run_mutator = ""
	start_dial = {}
	var sd = d.get("start_dial", {})
	if sd is Dictionary:
		for k in sd:
			if WorldDB.DESTINATIONS.has(k):
				start_dial[k] = maxi(0, int(sd[k]))
	# v0.7.8: favor starts at the reputation you already had (so nothing earned is lost)
	favor = {}
	var fv = d.get("favor", null)
	for f in WorldDB.FACTIONS:
		favor[f] = maxf(0.0, float(fv.get(f, 0.0))) if fv is Dictionary else float(rep.get(f, 0.0))
	exotic_blueprints = []
	for x in d.get("exotic_blueprints", []):
		var xid := ExoticDB.current_id(str(x))           # v0.9.9: a retired rank's blueprint is its exotic's
		if xid != "" and not exotic_blueprints.has(xid):
			exotic_blueprints.append(xid)
	exo_mats = {}
	var em = d.get("exo_mats", {})
	for m in ExoticDB.MAT_ORDER:
		exo_mats[m] = maxi(0, int(em.get(m, 0))) if em is Dictionary else 0
	named = {}                                           # v0.9.88: the named materials
	var nm = d.get("named", {})
	if nm is Dictionary:
		for m in nm:
			if RecipeDB.has(str(m)) and int(nm[m]) > 0:
				named[str(m)] = int(nm[m])
	_pre_overhaul = not d.has("named")                   # a save from before the loot overhaul
	if _pre_overhaul:
		load_notes.append("No part drops any more (v0.9.88). Runs bring named materials (from each kind of mutant, from elites, from bosses) and the Workbench builds every part from them, a tier at a time. Your parts all stay, every lane can be built, and a part you scrap pays half its recipe in the new materials. The 8-Ball builds for its builds. The guide has the recipes: Starting out > Materials and recipes.")
	# v0.9.89 (Next Steps Survey A2): the loot filter is gone, and a save's filter rules, saved stash searches,
	# coloured marks, part hunts and an order's locks on loot went with it: one line says so, once
	if _had_filters:
		load_notes.append("The loot filter is gone (v0.9.89): nothing drops a part, so there is nothing to filter. This save's filter rules, saved stash searches and coloured marks were dropped; every part stays, and SCRAP SHOWN, LOCK SHOWN and UNLOCK SHOWN are where they were.")
	ledger = _sanitize_ledger(d.get("ledger", {}))
	# v0.8.2: contracts, Flux, feasts; one order list with recipients (older 8-Balls are converted)
	flux = maxi(0, int(d.get("flux", 0)))
	contracts = _sanitize_contracts(d.get("contracts", {}))
	feast = String(d.get("feast", "")) if WorldDB.FEASTS.has(String(d.get("feast", ""))) else ""
	feast_auto = String(d.get("feast_auto", "")) if WorldDB.FEASTS.has(String(d.get("feast_auto", ""))) else ""
	last_run_earned = int(d.get("last_run_earned", -1))
	if not eightball.is_empty():
		_orders_from(eb)
	if int(d.get("affix_ver", 1)) < 2:
		_migrate_affixes_v078()
	if int(d.get("affix_ver", 1)) < 3:
		_migrate_affixes_v089()
	_retire_tank_mods(d)
	_merge_exotics_v099()
	_fold_buildings(up)                                 # v0.9.27: the Freezer, taste buildings and vats into the Pantry, Kitchen and Salvage Yard
	var folded := _fold_currencies()                    # v0.9.26: Shards, Mutagen and Flux into favor and Chemicals
	if not folded.is_empty():
		var bits := []
		if int(folded.get("favor", 0)) > 0:
			bits.append("%d favor%s" % [int(folded["favor"]), (" with %s" % WorldDB.FACTIONS[folded["favor_fac"]]["name"]) if String(folded.get("favor_fac", "")) != "" else ""])
		if int(folded.get("chem", 0)) > 0:
			bits.append("%d Chemicals" % int(folded["chem"]))
		_note("LOAD", "currencies folded: " + ", ".join(PackedStringArray(bits)))
		load_notes.append("Three currencies now: your Blueprint Shards, Mutagen and Flux became %s" % " and ".join(PackedStringArray(bits)))
	for it in stash:                          # v0.9.41: an exotic is a T5 part now
		if is_exotic(it) and int(it.get("tier", 0)) < ExoticDB.EXO_TIER:
			it["tier"] = ExoticDB.EXO_TIER
	_one_exotic()                             # v0.9.41: one exotic at a time
	var exo_off := exo_taken_off.duplicate()
	if not exo_off.is_empty():
		load_notes.append("A build wears one exotic now (v0.9.41). You kept one on the gun; back in the stash: %s. Every exotic has a new rule of its own: read them again." % ", ".join(PackedStringArray(exo_off)))
	return true


## v0.9.7: tank mods are gone. An older save's tank mods (the lane parts, the Shoggoth Bladder and
## the tank-mod exotics) are scrapped as it loads: each pays what scrapping it would have, a tank-mod
## exotic also pays back its whole crafting cost, and a tank-mod exotic blueprint pays back its favor.
## Their capacity now comes from the tank chassis (Balance.CHASSIS_CAPACITY).
func _retire_tank_mods(d: Dictionary) -> void:
	var n := 0
	var got := {}                            # resource -> amount paid back
	for raw in d.get("stash", []):
		if not (raw is Dictionary):
			continue
		var base := String(raw.get("base", ""))
		var tier := retired_tank_mod_tier(base)
		if tier < 0:
			continue
		n += 1
		var q := clampi(int(raw.get("quality", 1)), 0, 4)
		var mg := int(EndgameDB.MUTAGEN_SCRAP[q])
		var qm := float(ItemDB.QUALITIES[q]["mult"])
		var sc := Balance.SCRAP_METAL_BASE + Balance.SCRAP_METAL_PER_TIER * tier \
			+ maxi(1, int(round(float(ItemDB.TIER_MATERIAL_COST[tier]) * Balance.SCRAP_MAT_REFUND * qm)))
		mutagen += mg
		add_mat("scrap", float(sc), false, "tank mods retired")
		got["mutagen"] = int(got.get("mutagen", 0)) + mg
		got["scrap"] = int(got.get("scrap", 0)) + sc
		var x := _retired_exotic(base)
		if not x.is_empty():
			var r := int(x["rank"])
			var cash_back := int(ExoticDB.OLD_RANK_CASH[r])
			cash += cash_back
			shards += int(ExoticDB.OLD_RANK_SHARDS[r])
			exo_mats[x["material"]] = int(exo_mats.get(x["material"], 0)) + int(ExoticDB.OLD_RANK_MAT[r])
			got["cash"] = int(got.get("cash", 0)) + cash_back
			got["shards"] = int(got.get("shards", 0)) + int(ExoticDB.OLD_RANK_SHARDS[r])
			got[x["material"]] = int(got.get(x["material"], 0)) + int(ExoticDB.OLD_RANK_MAT[r])
	var bps := 0
	for xid in d.get("exotic_blueprints", []):
		var x := _retired_exotic(String(xid))
		if x.is_empty():
			continue
		bps += 1
		var fv := int(round(float(ExoticDB.OLD_RANK_FAVOR[int(x["rank"])]) * Balance.EXOTIC_FAVOR_TUNE))
		favor[x["faction"]] = float(favor.get(x["faction"], 0.0)) + fv
		got["favor"] = int(got.get("favor", 0)) + fv
	if n == 0 and bps == 0:
		return
	var bits := []
	if int(got.get("cash", 0)) > 0:
		bits.append(UITheme.money(int(got["cash"])))
	for k in ["scrap", "mutagen", "shards", "favor"]:
		if int(got.get(k, 0)) > 0:
			bits.append("%d %s" % [int(got[k]), {"scrap": "Scrap Metal", "mutagen": "Mutagen", "shards": "Blueprint Shards", "favor": "favor"}[k]])
	for m in ExoticDB.MAT_ORDER:
		if int(got.get(m, 0)) > 0:
			bits.append("%d %s" % [int(got[m]), ExoticDB.MATERIALS[m]["name"]])
	load_notes.append("Tank mods are gone: %d scrapped%s for %s. Your tank chassis now gives the extra capacity." % [n,
		(" and %d exotic blueprint%s refunded" % [bps, "" if bps == 1 else "s"]) if bps > 0 else "", ", ".join(PackedStringArray(bits))])
	_note("SAVE", load_notes[-1])


## v0.9.7: a retired tank mod's tier (0 the starter jug, 4 the Shoggoth Bladder and the exotics), or -1
## when the id isn't one.
static func retired_tank_mod_tier(base: String) -> int:
	if base == "key_shoggoth_bladder" or base.contains("_tankmod_") and base.begins_with("exo_"):
		return 4
	if not base.begins_with("tankmod_"):
		return -1
	var old := {"tankmod_jug": 0, "tankmod_scuba": 1, "tankmod_heater": 2, "tankmod_barrel": 3, "tankmod_tanker": 4}
	if old.has(base):
		return int(old[base])
	var t := base.get_slice("_t", base.get_slice_count("_t") - 1)
	return clampi(int(t), 1, 4) if t.is_valid_int() else 1


## A retired tank-mod exotic's rank, faction and material ({} when the id isn't one).
static func _retired_exotic(id: String) -> Dictionary:
	if not (id.begins_with("exo_") and id.contains("_tankmod_")):
		return {}
	var short := id.trim_prefix("exo_").get_slice("_tankmod_", 0)
	var r := clampi(int(id.get_slice("_tankmod_", 1)), 1, 3)
	for fid in ExoticDB.FUEL_WORDS:
		if String(ExoticDB.FUEL_WORDS[fid][0]) != short:
			continue
		for m in ExoticDB.MATERIALS:
			if String(ExoticDB.MATERIALS[m]["fuel"]) == fid:
				return {"rank": r, "faction": ExoticDB.FACTION_OF[fid], "material": m}
	return {}


func _int_dict(src: Dictionary, table: Dictionary) -> Dictionary:
	var out := {}
	for k in src:
		if table.has(k):
			out[k] = int(src[k])
	return out


func _valid_list(src: Array, table: Dictionary, fallback: Array) -> Array:
	var out := fallback.duplicate()
	for id in src:
		if table.has(id) and not out.has(id):
			out.append(id)
	return out


func _taste(a) -> Array:
	if a is Array and a.size() >= 3:
		return [float(a[0]), float(a[1]), float(a[2])]
	return [0.0, 0.0, 0.0]


func _lots(src: Array) -> Array:
	var out := []
	for l in src:
		if not (l is Dictionary) or not WorldDB.CUTS.has(l.get("cut", "")):
			continue
		var lot := {"cut": l["cut"], "qty": int(l.get("qty", 0)), "value": float(l.get("value", 1.0)),
					"fresh": float(l.get("fresh", 1.0))}
		if l.has("taste"):
			lot["taste"] = _taste(l["taste"])
			lot["value_mult"] = float(l.get("value_mult", 1.0))
			lot["recipe"] = str(l.get("recipe", ""))
		if l.get("over", false):
			lot["over"] = true
		if l.get("farm", false):           # v0.9.10: the Mystery Meat Farm's growing lot
			lot["farm"] = true
		if lot["qty"] > 0:
			out.append(lot)
	return out


func _sanitize_item(raw) -> Dictionary:
	if not (raw is Dictionary):
		return {}
	var base := str(raw.get("base", ""))
	if ItemDB.RETIRED.has(base):                  # v0.3 parts become the nearest v0.4 lane part (decision 10)
		base = ItemDB.RETIRED[base]
	var was_exo := ""
	if base.begins_with("exo_") and ItemDB.part_def(base).is_empty() and ExoticDB.current_id(base) != "":
		was_exo = base                            # v0.9.9: a retired exotic rank becomes its fuel and slot's exotic
		base = ExoticDB.current_id(base)
	if ItemDB.part_def(base).is_empty() and SetDB.retired_piece(base) != "":
		base = SetDB.retired_piece(base)         # v0.9.24: a retired set's piece becomes its survivor's
	if ItemDB.part_def(base).is_empty():
		return {}
	var affixes := []
	var raw_aff: Array = raw.get("affixes", []) if raw.get("affixes", []) is Array else []
	if _load_affix_ver < 4:
		raw_aff = _affixes_v099(raw_aff)
	if _load_affix_ver < 5:
		raw_aff = _affixes_v0924(raw_aff)
	if _load_affix_ver == 5:                # (an older save's rolls were just re-ranged into today's by the steps above)
		raw_aff = _affixes_v0934(raw_aff)
	for a in raw_aff:
		if ItemDB.AFFIXES.has(a.get("id", "")):
			affixes.append({"id": a["id"], "value": float(a["value"])})
	var beh := str(raw.get("behavior", ""))
	var uid_val := int(raw.get("uid", 0))
	if uid_val <= 0:
		uid_val = next_uid
		next_uid += 1
	var it := {"uid": uid_val, "base": base, "quality": clampi(int(raw.get("quality", 1)), 1, 4),
			"affixes": affixes, "behavior": beh if ItemDB.BEHAVIORS.has(beh) else "",
			"found": bool(raw.get("found", false))}
	# v0.9.24: the half-step; a save from before it gives its Mutated and Malevolent parts the "+" (their
	# old x1.3 / x1.5 main stat is gone, this keeps the kit it wore from dropping a tier's worth)
	if bool(raw.get("plus", false)) or (_load_affix_ver < 5 and int(raw.get("quality", 1)) >= 3):
		it["plus"] = true
	var p := ItemDB.part_def(base)
	if p.has("set"):                       # set pieces carry the tier they rolled (v0.9.24: the lane is the piece's own)
		it["tier"] = clampi(int(raw.get("tier", p.get("tier", 1))), 1, TierTable.TOP)
	elif p.has("keystone") and int(raw.get("tier", p.get("tier", 4))) > int(p.get("tier", 4)):   # v0.12.0: forged T5 keystones keep their tier
		it["tier"] = clampi(int(raw["tier"]), 4, TierTable.TOP)
	# v0.6.2 fix: JSON turns ints into floats, and Array.find/has are type-strict, so a
	# loaded part's touched affixes (ints) were never found and every save/load pushed
	# each rerolled affix one rung up the cost ladder. Restore the types here.
	if raw.get("rerolls") is Dictionary:
		var rr := {}
		for key in raw["rerolls"]:
			rr[str(key)] = int(raw["rerolls"][key])
		it["rerolls"] = rr
	if raw.get("touched") is Array:
		var tt := []
		for i in raw["touched"]:
			if not tt.has(int(i)):
				tt.append(int(i))
		it["touched"] = tt
	var lk = raw.get("locked", false)        # v0.6.7: the player's lock (a v0.4 placeholder key until now)
	if lk is bool and lk:
		it["locked"] = true
		if raw.get("eb_lock", false) is bool and bool(raw.get("eb_lock", false)):
			it["eb_lock"] = true             # v0.8.3: locked by the 8-Ball for an order (it lets go when obsolete)
	if p.has("set"):                        # v0.9.34: a set piece re-forged to another lane
		var fl := str(raw.get("free_lane", ""))
		if ItemDB.ARCHETYPES.has(fl) and ItemDB.ARCHETYPES[fl]["slot"] == p["slot"]:
			it["free_lane"] = fl
	var gr := str(raw.get("great", ""))      # v0.9.34: its greater roll
	if gr != "" and affixes.any(func(a): return a["id"] == gr) and not p.has("keystone") and not p.has("exotic"):
		it["great"] = gr
	# (v0.9.89: a filter rule's coloured mark is not kept: the loot filter is gone)
	if RecipeDB.TROPHY.has(str(raw.get("bmark", ""))) and not p.has("keystone") and not p.has("exotic"):      # v0.9.88: a boss's mark
		it["bmark"] = str(raw["bmark"])
	var tp := clampi(int(raw.get("temper", 0)), 0, Balance.TEMPER_ANVIL_MAX)   # v0.8.2: tempering (+11..+15 with Master Anvil)
	if tp > 0:
		it["temper"] = tp
	if p.has("exotic"):                    # v0.9.9: an exotic keeps the lane it was built on
		var xl := str(raw.get("lane", ""))
		if ItemDB.ARCHETYPES.has(xl) and ItemDB.ARCHETYPES[xl]["slot"] == p["slot"]:
			it["lane"] = xl
		it["tier"] = 4
		if was_exo != "":
			if not it.has("lane") and ItemDB.lanes_for_slot(p["slot"]).size() >= ExoticDB.id_rank(was_exo):
				it["lane"] = ItemDB.lanes_for_slot(p["slot"])[ExoticDB.id_rank(was_exo) - 1]
			_exo_converted[int(it["uid"])] = ExoticDB.id_rank(was_exo)
	return it


## v0.9.9: the affix merges on an older save's part. Boggy and the old Recycling (a flat regen) become
## the new Recycling (a regen share); the old Cooled (less heat) and Smooth (more cooling) become the new
## Cooled (both). Each value keeps its place in the new range (roughly: the top of the old range is the
## top of the new one). A second copy on one part becomes Potent at the same place.
func _affixes_v099(raw_aff: Array) -> Array:
	var out := []
	var seen := {}
	for a in raw_aff:
		if not (a is Dictionary):
			continue
		var id := String(a.get("id", ""))
		var v := float(a.get("value", 0.0))
		var rel := -1.0                      # the value as a share of its old range's top (for a duplicate)
		match id:
			"boggy":
				id = "recycling"
				rel = v / 0.2
				v *= 1.25
			"recycling":
				rel = v / 1.6
				v *= 0.15625
			"cooled":
				rel = absf(v) / 0.15
				v = absf(v) * (0.1 / 0.15)
			"smooth":
				id = "cooled"
				rel = v / 0.15
				v *= 0.1 / 0.15
			"catalytic":                      # the v0.9.9 lab: +15% to +35% became +5% to +12%
				v *= 0.34
		if seen.has(id) and rel >= 0.0:
			id = "potent"
			v = 0.15 * rel
		if seen.has(id):
			continue
		seen[id] = true
		out.append({"id": id, "value": snappedf(v, 0.001)})
	return out


## v0.9.24: eight affixes. The six that went (Greasy, Molten, Ionized: damage against one pool; Point-Blank,
## Far-Reaching, Headhunting: damage under a condition) become Potent and Searing, and every survivor's
## range grew x1.5; each value keeps its place in its range. A second copy on one part is dropped.
const _AFFIX_V0924_OLD := {"greasy": [0.05, 0.12], "molten": [0.1, 0.25], "ionized": [0.2, 0.45], "point_blank": [0.1, 0.25],
	"far_reaching": [0.1, 0.25], "headhunting": [0.1, 0.25], "potent": [0.06, 0.15], "pressurized": [0.05, 0.12], "sticky": [0.08, 0.2],
	"recycling": [0.1, 0.25], "cooled": [0.04, 0.1], "bulging": [0.08, 0.2], "catalytic": [0.05, 0.12], "searing": [0.1, 0.25]}
const _AFFIX_V0924_TO := {"greasy": "potent", "molten": "potent", "ionized": "potent", "point_blank": "searing", "far_reaching": "searing", "headhunting": "searing"}


## v0.9.34: Potent, Pressurized, Recycling, Sticky and Catalytic roll half what they did; an old part's values follow.
const HALVED_V0934 := ["potent", "pressurized", "recycling", "sticky", "catalytic"]


func _affixes_v0934(raw_aff: Array) -> Array:
	var out := []
	for a in raw_aff:
		if not (a is Dictionary):
			continue
		var b: Dictionary = a.duplicate()
		if HALVED_V0934.has(String(b.get("id", ""))):
			b["value"] = snappedf(float(b.get("value", 0.0)) * 0.5, 0.001)
		out.append(b)
	return out


func _affixes_v0924(raw_aff: Array) -> Array:
	var out := []
	var seen := {}
	for a in raw_aff:
		if not (a is Dictionary):
			continue
		var id := String(a.get("id", ""))
		var v := float(a.get("value", 0.0))
		if not _AFFIX_V0924_OLD.has(id):
			continue
		var old: Array = _AFFIX_V0924_OLD[id]
		var rel := clampf((absf(v) - float(old[0])) / maxf(0.001, float(old[1]) - float(old[0])), 0.0, 1.5)   # (a rarity's power can sit past the top)
		id = String(_AFFIX_V0924_TO.get(id, id))
		if seen.has(id) or not ItemDB.AFFIXES.has(id):
			continue
		seen[id] = true
		var ad: Dictionary = ItemDB.AFFIXES[id]
		out.append({"id": id, "value": snappedf(lerpf(float(ad["min"]), float(ad["max"]), rel), 0.001)})
	return out


## v0.9.9: exotics that more than one old rank turned into: the one you wear (or the best) stays, and
## each extra converted copy is scrapped for half the exotic material its old rank cost.
func _merge_exotics_v099() -> void:
	if _exo_converted.is_empty():
		return
	var by_id := {}
	for it in stash:
		var xid := item_exotic(it)
		if xid != "":
			if not by_id.has(xid):
				by_id[xid] = []
			by_id[xid].append(it)
	var gone := 0
	var back := {}
	for xid in by_id:
		var group: Array = by_id[xid]
		if group.size() < 2:
			continue
		group.sort_custom(func(a, b):
			var ea := is_equipped(int(a["uid"]))
			var eb_ := is_equipped(int(b["uid"]))
			if ea != eb_:
				return ea
			return int(a["quality"]) > int(b["quality"]))
		for i in range(1, group.size()):
			var it: Dictionary = group[i]
			if not _exo_converted.has(int(it["uid"])) or is_equipped(int(it["uid"])):
				continue
			var mat: String = ExoticDB.get_exotic(xid)["material"]
			var n := int(floor(float(ExoticDB.OLD_RANK_MAT[int(_exo_converted[int(it["uid"])])]) * 0.5))
			exo_mats[mat] = int(exo_mats.get(mat, 0)) + n
			back[mat] = int(back.get(mat, 0)) + n
			stash.erase(it)
			gone += 1
	var n_conv := _exo_converted.size()
	var bits := []
	for m in back:
		bits.append("%d %s" % [int(back[m]), ExoticDB.MATERIALS[m]["name"]])
	load_notes.append("Exotics are one per fuel and slot now: %d of yours became the new one%s." % [n_conv,
		(", and %d extra cop%s scrapped for %s" % [gone, "y was" if gone == 1 else "ies were", ", ".join(PackedStringArray(bits))]) if gone > 0 else ""])
	_note("SAVE", load_notes[-1])
	_exo_converted = {}


## A random lane id for a slot ("" if the slot has none).
func random_lane(slot: String) -> String:
	var lanes := ItemDB.lanes_for_slot(slot)
	if lanes.is_empty():
		return ""
	return lanes[rng.randi_range(0, lanes.size() - 1)]


func _repair_loadout() -> void:
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if it.is_empty() or ItemDB.part_def(it["base"])["slot"] != slot:
			var base := ""
			for b in ItemDB.STARTER_PARTS:
				if ItemDB.part_def(b)["slot"] == slot:
					base = b
			var fresh := make_item(base, 1, [])
			stash.append(fresh)
			equipped[slot] = fresh["uid"]
	_fix_tanks()


## v0.9.41: a build wears Balance.EXOTIC_MAX exotics (one). The one in `keep` stays (else the igniter's, else
## the first by slot); the others come off the gun and stay in the stash. Returns the names taken off.
var _on_paper := false               # v0.9.74: equipped is a kit being priced, not the gun
func _one_exotic(keep := "") -> Array:
	var worn := []
	for slot in ItemDB.SLOTS:
		if is_exotic(find_item(int(equipped.get(slot, 0)))):
			worn.append(slot)
	if worn.size() <= Balance.EXOTIC_MAX:
		return []
	if not worn.has(keep):
		keep = "igniter" if worn.has("igniter") else String(worn[0])
	var off := []
	for slot in worn:
		if slot != keep:
			off.append(item_name(find_item(int(equipped[slot]))))
			equipped.erase(slot)
	if _on_paper:                                # v0.9.74: a kit the planner is only pricing (_power_with): no note, nothing recorded
		return off
	exo_taken_off.append_array(off)
	if not off.is_empty():
		notify.emit("One exotic at a time: %s went back to the stash." % ", ".join(PackedStringArray(off)), Color(ItemDB.EXOTIC_COLOR))
	return off


func _fix_tanks() -> void:
	_one_exotic()
	var mounts := mount_count()
	var seen := []
	var fixed := []
	for t in tanks:
		if fixed.size() >= mounts:
			break
		var fuel: String = t.get("fuel", "")
		if fuel != "" and (not fuel_built(fuel) or seen.has(fuel)):
			fuel = ""
		if fuel != "":
			seen.append(fuel)
		fixed.append({"fuel": fuel})
	while fixed.size() < mounts:
		fixed.append({"fuel": ""})
	if fixed[0]["fuel"] == "":
		for fid in FuelDB.ORDER:
			if fuel_built(fid) and not seen.has(fid):
				fixed[0]["fuel"] = fid
				break
	tanks = fixed


# ======================================================================= v0.9.26: three currencies
## Mutagen earned becomes Chemicals (MUTAGEN_CHEM each, under the Shed's cap).
func _gain_mutagen(n: int, src: String) -> void:
	if n > 0:
		add_mat("chem", float(n * Balance.MUTAGEN_CHEM), true, src)


## Blueprint Shards earned become favor with a faction: the one given, else the parked one, else the
## lowest-reputation one. Returns the faction paid.
func _gain_shards(n: int, src: String, fac: String) -> String:
	if fac == "" or not WorldDB.FACTIONS.has(fac):
		fac = _fallback_faction()
	if fac == "" or n <= 0:
		return fac
	favor[fac] = float(favor.get(fac, 0.0)) + float(n)
	book("favor", float(n), src)
	return fac


## Flux earned becomes favor (FLUX_FAVOR a Flux, plus the Emporium's line) with a faction. Returns the favor.
func _gain_flux(n: int, src: String, fac: String) -> int:
	if n <= 0:
		return 0
	var fv := n * Balance.FLUX_FAVOR + int(shop_bonus("flux")) * n
	if fac == "" or not WorldDB.FACTIONS.has(fac):
		fac = _fallback_faction()
	if fac == "":
		return 0
	favor[fac] = float(favor.get(fac, 0.0)) + float(fv)
	book("favor", float(fv), src)
	return fv


## An old save's Shards, Mutagen and Flux become favor, Chemicals and favor on load.
func _fold_currencies() -> Dictionary:
	var got := {}
	if shards > 0:
		var sf := _gain_shards(shards, "shards folded (v0.9.26)", "")
		got["favor"] = int(got.get("favor", 0)) + shards
		got["favor_fac"] = sf
		shards = 0
	if mutagen > 0:
		got["chem"] = mutagen * Balance.MUTAGEN_CHEM
		_gain_mutagen(mutagen, "mutagen folded (v0.9.26)")
		mutagen = 0
	if flux > 0:
		var fv := _gain_flux(flux, "flux folded (v0.9.26)", "")
		got["favor"] = int(got.get("favor", 0)) + fv
		flux = 0
	var gl := goals()
	for i in range(gl.size() - 1, -1, -1):
		if String(gl[i].get("kind", "")) == "shards":
			gl.remove_at(i)
	return got


## v0.9.27: the buildings that folded away (WorldDB.RETIRED_UPGRADES). The three vats' levels become
## the Salvage Yard's (the highest of them, at most its top); every Sprinkle spent on a retired building
## comes back (its materials don't). Levels past a building's new top (the second band is six levels now)
## come back as their Sprinkles too. Notes go to load_notes.
func _fold_buildings(up: Dictionary) -> void:
	var refund := 0
	var folded := []
	var yard_lvl := 0
	for id in WorldDB.RETIRED_UPGRADES:
		var lvl := int(up.get(id, 0))
		if lvl <= 0:
			continue
		var r: Dictionary = WorldDB.RETIRED_UPGRADES[id]
		if String(r.get("into", "")) == "yard":
			yard_lvl = maxi(yard_lvl, lvl)
		var mx := int(r["max"])
		for l in lvl:
			var c: Dictionary
			if l < mx:
				c = WorldDB.cost_at(r["cost"], l)
			else:
				var k := l - mx + 1
				var last: Dictionary = WorldDB.cost_at(r["cost"], mx - 1)
				c = {"cash": int(round(float(last.get("cash", 0)) * WorldDB.BAND_CASH_MULT * pow(WorldDB.BAND_CASH_STEP, k - 1)))}
			refund += int(Balance.scale_cash(c, Balance.UPGRADE_COST_MULT).get("cash", 0))
		folded.append("%s %d" % [r["name"], lvl])
	if yard_lvl > 0 and int(upgrades["yard"]) == 0:
		upgrades["yard"] = mini(yard_lvl, upgrade_max("yard"))
	var trimmed := []
	for id in upgrades:
		var top := upgrade_max(id)
		var lvl := int(upgrades[id])
		if lvl > top:
			for l in range(top, lvl):
				refund += int(Balance.scale_cash(WorldDB.band_cost(id, l), Balance.UPGRADE_COST_MULT).get("cash", 0))
			upgrades[id] = top
			trimmed.append("%s to %d" % [WorldDB.UPGRADES[id]["name"], top])
	if refund > 0:
		cash += refund
		book("cash", float(refund), "buildings folded (v0.9.27)")
	if not folded.is_empty():
		load_notes.append("Buildings folded (v0.9.27): %s. The Freezer is the Pantry's first levels now, the taste dials and Flavor Overdrive are the Sauce Kitchen's levels, and the three vats are one Salvage Yard%s. %s you spent on them came back." % [
			", ".join(folded), (" (yours is level %d)" % int(upgrades["yard"])) if int(upgrades["yard"]) > 0 else "", UITheme.money(refund)])
	if not trimmed.is_empty():
		load_notes.append("The second band of building levels is six levels now (was ten): %s. The levels past that came back as Sprinkles." % ", ".join(trimmed))


# ======================================================================= costs
func can_afford(cost: Dictionary) -> bool:
	for k in cost:
		if k == "cash":
			if cash < int(cost[k]):
				return false
		elif k == "shards":
			if shards < int(cost[k]):
				return false
		elif k == "mutagen":
			if mutagen < int(cost[k]):
				return false
		elif k == "flux":
			if flux < int(cost[k]):
				return false
		elif k == "favor":                   # v0.9.26: favor with the faction in "favor_fac" (the parked one when none)
			var ff := String(cost.get("favor_fac", favor_reroll_faction()))
			if ff == "" or float(favor.get(ff, 0.0)) < float(cost[k]):
				return false
		elif k == "favor_fac":
			pass
		elif mats.has(k):
			if mats[k] < float(cost[k]) - 0.0001:
				return false
		elif ExoticDB.MATERIALS.has(k):
			if int(exo_mats.get(k, 0)) < int(cost[k]):
				return false
		elif RecipeDB.has(k) or RecipeDB.is_pool(k):       # v0.9.88: a named material, or any mix of a theme's
			if named_count(k) < int(cost[k]):
				return false
	return true


## Pays `cost` if you can afford all of it. `why` names the sink in the ledger (v0.8.0).
func pay(cost: Dictionary, why := "other") -> bool:
	if not can_afford(cost):
		return false
	for k in cost:
		if k == "cash":
			cash -= int(cost[k])
			book("cash", -int(cost[k]), why)
		elif k == "shards":
			shards -= int(cost[k])
			book("shards", -int(cost[k]), why)
		elif k == "mutagen":
			mutagen -= int(cost[k])
			book("mutagen", -int(cost[k]), why)
		elif k == "flux":
			flux -= int(cost[k])
			book("flux", -int(cost[k]), why)
		elif k == "favor":
			var ff := String(cost.get("favor_fac", favor_reroll_faction()))
			favor[ff] = maxf(0.0, float(favor.get(ff, 0.0)) - float(cost[k]))
			book("favor", -float(cost[k]), why)
		elif k == "favor_fac":
			pass
		elif mats.has(k):
			book(k, -minf(mats[k], float(cost[k])), why)
			mats[k] = maxf(0.0, mats[k] - float(cost[k]))
		elif ExoticDB.MATERIALS.has(k):
			book(k, -mini(int(exo_mats.get(k, 0)), int(cost[k])), why)
			exo_mats[k] = maxi(0, int(exo_mats.get(k, 0)) - int(cost[k]))
		elif RecipeDB.has(k):
			_take_named(k, int(cost[k]), why)
		elif RecipeDB.is_pool(k):                          # any mix: from whichever of the theme's you hold most of
			var left := int(cost[k])
			while left > 0:
				var best := ""
				for pid in RecipeDB.pool_ids(k):
					if int(named.get(pid, 0)) > int(named.get(best, 0)):
						best = pid
				if best == "":
					break
				_take_named(best, 1, why)
				left -= 1
	return true


# ======================================================================= v0.9.88: named materials
## How many of a named material the truck holds; for "tro@<theme>" / "plc@<theme>", of that theme's together.
func named_count(id: String) -> int:
	if RecipeDB.is_pool(id):
		var n := 0
		for pid in RecipeDB.pool_ids(id):
			n += int(named.get(pid, 0))
		return n
	return int(named.get(id, 0))


func add_named(id: String, n: int, src := "other") -> void:
	if RecipeDB.has(id) and n > 0:
		named[id] = int(named.get(id, 0)) + n
		book(id, n, src)


func _take_named(id: String, n: int, why: String) -> void:
	var had := int(named.get(id, 0))
	var take := mini(had, n)
	if take <= 0:
		return
	book(id, -take, why)
	if had - take > 0:
		named[id] = had - take
	else:
		named.erase(id)


## For the tests and the lab: this many of every named material.
func grant_named(n: int) -> void:
	for id in RecipeDB.all_ids():
		named[id] = int(named.get(id, 0)) + n


## What a cost still lacks of the named materials: {id: how many short}.
func named_short(cost: Dictionary) -> Dictionary:
	var out := {}
	for k in cost:
		if RecipeDB.has(k) or RecipeDB.is_pool(k):
			var short := int(cost[k]) - named_count(k)
			if short > 0:
				out[k] = short
	return out


## v0.8.0: the ledger. A positive amount is earned from `tag`, a negative one spent on it.
func book(res: String, amount: float, tag: String) -> void:
	if amount == 0.0 or res == "":
		return
	var r: Dictionary = ledger.get(res, {})
	if r.is_empty():
		r = {"in": {}, "out": {}, "capped": 0.0}
		ledger[res] = r
	var side: Dictionary = r["in"] if amount > 0.0 else r["out"]
	side[tag] = float(side.get(tag, 0.0)) + absf(amount)


## v0.8.0: what a storage cap turned away (materials from cats and vats, ingredients).
func book_capped(res: String, amount: float) -> void:
	if amount <= 0.0:
		return
	if not ledger.has(res):
		ledger[res] = {"in": {}, "out": {}, "capped": 0.0}
	ledger[res]["capped"] = float(ledger[res].get("capped", 0.0)) + amount


## Totals for one resource: {earned, spent, capped, in {tag: n}, out {tag: n}}.
func ledger_totals(res: String) -> Dictionary:
	var r: Dictionary = ledger.get(res, {"in": {}, "out": {}, "capped": 0.0})
	var e := 0.0
	var s := 0.0
	for t in r["in"]:
		e += float(r["in"][t])
	for t in r["out"]:
		s += float(r["out"][t])
	return {"earned": e, "spent": s, "capped": float(r.get("capped", 0.0)), "in": r["in"], "out": r["out"]}


func _sanitize_ledger(v) -> Dictionary:
	var out := {}
	if not (v is Dictionary):
		return out
	for res in v:
		var r = v[res]
		if not (r is Dictionary):
			continue
		var clean := {"in": {}, "out": {}, "capped": maxf(0.0, float(r.get("capped", 0.0)))}
		for side in ["in", "out"]:
			var sd = r.get(side, {})
			if sd is Dictionary:
				for t in sd:
					var n := float(sd[t])
					if n > 0.0:
						clean[side][str(t)] = n
		out[str(res)] = clean
	return out


## v0.8.2: the Storage Shed's second band adds MAT_CAP_PER_SHED_BAND; v0.12.0 adds a third deep vault band.
func mat_cap() -> int:
	var lvl := int(upgrades.get("shed", 0))
	var m := int(WorldDB.UPGRADES["shed"]["max"])
	var b2 := m + WorldDB.BAND_LEVELS
	return Balance.MAT_CAP_BASE + Balance.MAT_CAP_PER_SHED * mini(lvl, m) \
		+ Balance.MAT_CAP_PER_SHED_BAND * clampi(lvl - m, 0, WorldDB.BAND_LEVELS) \
		+ Balance.MAT_CAP_PER_SHED_DEEP * maxi(0, lvl - b2)


## v0.12.0: Salvage Broker — converts excess Energy Sprinkles into Scrap Metal, Mutant Bits, or Chemicals up to mat_cap().
func broker_space(mat: String) -> int:
	if not mats.has(mat):
		return 0
	return maxi(0, int(floor(float(mat_cap()) - float(mats[mat]))))


func broker_price(qty: int) -> int:
	return maxi(0, qty) * Balance.BROKER_PRICE


func can_buy_broker(mat: String, qty := 1, floor_cash := 0) -> bool:
	var take := mini(maxi(1, qty), broker_space(mat))
	return take > 0 and cash - broker_price(take) >= floor_cash


func buy_broker_mat(mat: String, qty: int, floor_cash := 0) -> int:
	if not mats.has(mat) or qty <= 0:
		return 0
	var space := broker_space(mat)
	var max_afford := maxi(0, (cash - floor_cash) / Balance.BROKER_PRICE)
	var take := mini(qty, mini(space, max_afford))
	if take <= 0:
		return 0
	var price := broker_price(take)
	cash -= price
	book("cash", -price, "salvage broker")
	mats[mat] = float(mats[mat]) + float(take)
	book(mat, float(take), "salvage broker")
	_note("BUY", "salvage broker: +%d %s for ◆%d" % [take, mat, price])
	_commit()
	return take


func eb_broker_on() -> bool:
	return not eightball.is_empty() and bool(eightball.get("broker", true))


func set_eb_broker(on: bool) -> void:
	if eightball.is_empty():
		return
	eightball["broker"] = on
	_note("EIGHTBALL", "salvage broker %s" % ("on" if on else "off"))
	_commit()


## Missing common materials in `cost` that the Salvage Broker could fill within `mat_cap()` and above `floor_cash + 25000`.
func _eb_broker_plan(cost: Dictionary, floor_cash: int) -> Dictionary:
	if not eb_broker_on():
		return {}
	# Every non-common currency in `cost` must already be affordable
	for k in cost:
		if k in ["cash", "scrap", "bits", "chem", "favor_fac"]:
			continue
		if k == "shards" and shards < int(cost["shards"]):
			return {}
		elif k == "favor":
			var ff := String(cost.get("favor_fac", ""))
			if ff == "" or float(favor.get(ff, 0.0)) < float(cost["favor"]):
				return {}
		elif ExoticDB.MATERIALS.has(k) and int(exo_mats.get(k, 0)) < int(cost[k]):
			return {}
		elif (RecipeDB.has(k) or RecipeDB.is_pool(k)) and named_count(k) < int(cost[k]):
			return {}
	var buy := {}
	var extra_cash := 0
	for m in ["scrap", "bits", "chem"]:
		if not cost.has(m):
			continue
		var need := int(ceil(float(cost[m])))
		if need > mat_cap():
			return {}
		var short := maxi(0, int(ceil(float(cost[m]) - float(mats.get(m, 0.0)))))
		if short > 0:
			if short > broker_space(m):
				return {}
			buy[m] = short
			extra_cash += broker_price(short)
	if buy.is_empty():
		return {}
	var total_cash := int(cost.get("cash", 0)) + extra_cash
	if cash - total_cash < floor_cash + 25000:
		return {}
	return buy


func _eb_ensure_broker(cost: Dictionary, floor_cash: int) -> bool:
	if can_afford(cost):
		return true
	var buy := _eb_broker_plan(cost, floor_cash)
	if buy.is_empty():
		return false
	_batch += 1
	for m in buy:
		buy_broker_mat(String(m), int(buy[m]), floor_cash)
	_batch_end()
	return can_afford(cost)


func ing_cap() -> int:
	var lvl := int(upgrades["pantry"])
	var m := int(WorldDB.UPGRADES["pantry"]["max"])
	return Balance.ING_CAP_BASE + Balance.ING_CAP_PER_PANTRY * mini(lvl, m) + Balance.ING_CAP_PER_PANTRY_BAND * maxi(0, lvl - m)


## v0.8.2: what storage turns away is sold for a pittance (OVERFLOW_*_PRICE Sprinkles a unit).
## Everything that brings materials or ingredients home respects the caps now: runs, crew trips,
## scrapping, cats and vats. What you already hold past a cap stays yours.
func add_mat(m: String, amount: float, respect_cap: bool, src := "other") -> void:
	var before: float = mats[m]
	if respect_cap:
		if mats[m] < mat_cap():
			mats[m] = minf(float(mat_cap()), mats[m] + amount)
	else:
		mats[m] += amount
	book(m, mats[m] - before, src)
	var over: float = amount - (mats[m] - before)
	book_capped(m, over)
	if over > 0.0:
		_sell_overflow(over * Balance.OVERFLOW_MAT_PRICE)


func add_ingredient(id: String, n: int, respect_cap: bool, src := "other") -> void:
	var have: int = ingredients.get(id, 0)
	if respect_cap:
		ingredients[id] = mini(ing_cap(), have + n) if have < ing_cap() else have
	else:
		ingredients[id] = have + n
	book(id, int(ingredients[id]) - have, src)
	var over: int = n - (int(ingredients[id]) - have)
	book_capped(id, over)
	if over > 0:
		_sell_overflow(over * Balance.OVERFLOW_ING_PRICE)


func _sell_overflow(v: float) -> void:
	_overflow_acc += v
	var whole := int(floor(_overflow_acc))
	if whole <= 0:
		return
	_overflow_acc -= whole
	cash += whole
	_overflow_run += whole
	book("cash", whole, "storage overflow")


# ======================================================================= items
func make_item(base: String, quality: int, affixes: Array, behavior := "", found := false) -> Dictionary:
	if ItemDB.RETIRED.has(base):                  # old ids (tests, the lab) make their v0.4 part
		base = ItemDB.RETIRED[base]
	var it := {"uid": next_uid, "base": base, "quality": quality, "affixes": affixes,
			   "behavior": behavior, "found": found}
	next_uid += 1
	return it


func find_item(uid: int) -> Dictionary:
	if uid <= 0:
		return {}
	# v0.9.84: where each part sat when it was last looked up. The answer is checked against the stash every
	# time (so a part that moved, or went, is looked for the old way: one walk through the stash), and the
	# planner asked this 250 times a build with 1,000 parts to walk.
	var at := int(_uid_at.get(uid, -1))
	if at >= 0 and at < stash.size() and stash[at]["uid"] == uid:
		return stash[at]
	if _uid_at.size() > stash.size() * 4 + 64:
		_uid_at.clear()
	for i in stash.size():
		if stash[i]["uid"] == uid:
			_uid_at[uid] = i
			return stash[i]
	return {}


var _uid_at := {}


func item_slot(it: Dictionary) -> String:
	return ItemDB.part_def(it.get("base", "")).get("slot", "")


## The archetype lane an item belongs to: a lane part's own lane, or the lane a set piece rolled.
func item_lane(it: Dictionary) -> String:
	if it.is_empty():
		return ""
	var p := ItemDB.part_def(it.get("base", ""))
	if p.has("set"):
		if String(it.get("free_lane", "")) != "":      # v0.9.34: a set piece re-forged to another lane
			return String(it["free_lane"])
		return String(p.get("lane", ""))         # v0.9.24: a set piece's lane is fixed in its definition (an old save's rolled lane is ignored)
	var l: String = it.get("lane", "")
	if l != "":
		return l
	return String(p.get("lane", ""))


## Tier 0-5: a set piece remembers the tier it dropped at; other parts take their base's tier.
func item_tier(it: Dictionary) -> int:
	if it.has("tier"):
		return clampi(int(it["tier"]), 0, TierTable.TOP)
	return int(ItemDB.part_def(it.get("base", "")).get("tier", 0))


## The lane (or keystone) entry that shapes an item: {primary_mult, lines, mechanics, ...}, or {}.
func item_archetype(it: Dictionary) -> Dictionary:
	if it.is_empty():
		return {}
	var kid: String = ItemDB.part_def(it.get("base", "")).get("keystone", "")
	if kid != "" and ItemDB.KEYSTONES.has(kid):
		return ItemDB.KEYSTONES[kid]
	var l := item_lane(it)
	return ItemDB.ARCHETYPES.get(l, {})


## A lane stat line's value on this item: amount + step per tier above T1, benefits scaled by quality.
func lane_amount(l: Dictionary, it: Dictionary) -> float:
	var amt := float(l["amount"]) + float(l.get("step", 0.0)) * maxf(0.0, float(item_tier(it) - 1))
	if bool(l.get("benefit", false)):
		amt *= qmult(it) * temper_mult(it)           # v0.8.2: tempering lifts benefits, not drawbacks
		if ItemDB.part_def(it.get("base", "")).has("keystone"):
			amt *= Balance.KEYSTONE_LINE_SCALE       # v0.9.24: the lab's knob on what a keystone is worth
	return amt


## The item's base numbers: its part entry, or for a tier-scaling set piece the
## tier table's baseline at the item's tier with the piece's name and look.
func part_stats(it: Dictionary) -> Dictionary:
	if it.is_empty():
		return {}
	var p := ItemDB.part_def(it.get("base", ""))
	if p.has("exotic") and String(it.get("lane", "")) != "" and String(it["lane"]) != String(p.get("lane", "")):
		# v0.9.9: an exotic built on the lane chosen at crafting: that lane's T4 numbers, the exotic's name
		var lp := ItemDB.part_def(ItemDB.lane_part(String(it["lane"]), 4))
		if not lp.is_empty() and lp.get("slot", "") == p.get("slot", ""):
			var d: Dictionary = lp.duplicate(true)
			for k in ["name", "exotic", "fuel", "cost", "desc", "tier"]:
				if p.has(k):
					d[k] = p[k]
			return d
	if not bool(p.get("scales", false)) or ItemDB.TIERS == null:
		return p
	var t := maxi(1, item_tier(it))
	var d: Dictionary = p.duplicate()
	d.merge(ItemDB.TIERS.baseline(p["slot"], t), true)
	return d


func item_set(it: Dictionary) -> String:
	return ItemDB.part_def(it.get("base", "")).get("set", "")


## v0.7.8: the exotic id of an exotic part ("" otherwise).
func item_exotic(it: Dictionary) -> String:
	return String(ItemDB.part_def(it.get("base", "")).get("exotic", ""))


func is_exotic(it: Dictionary) -> bool:
	return item_exotic(it) != ""


func is_equipped(uid: int) -> bool:
	return equipped.values().has(uid)


## v0.9.70: the weight of each quality when the Workbench crafts at `level` (its level, plus 1 for set pieces and
## exotics). Up to its old top the weights follow the qualities' own slopes; past it, Balance.BENCH_BAND.
func craft_weights(level: float) -> Array:
	var top := int(WorldDB.UPGRADES["workbench"]["max"])
	var out := []
	if level <= float(top) + 0.001:
		for q in ItemDB.QUALITIES:
			out.append(maxf(0.0, q["weight"] + q["shift"] * level))
		return out
	var row: Array = Balance.BENCH_BAND[clampi(int(level) - top - 1, 0, Balance.BENCH_BAND.size() - 1)]
	return [0.0, 0.0, float(row[0]), float(row[1]), float(row[2])]


func roll_craft_quality(bonus := 0.0) -> int:
	var weights := craft_weights(float(upgrades["workbench"]) + bonus)
	var total := 0.0
	for w in weights:
		total += float(w)
	var r := rng.randf() * total
	for i in weights.size():
		r -= float(weights[i])
		if r <= 0.0:
			return maxi(1, i)
	return weights.size() - 1


func roll_quality(level: float) -> int:
	var weights := []
	var total := 0.0
	for q in ItemDB.QUALITIES:
		var w := maxf(0.0, q["weight"] + q["shift"] * level)
		weights.append(w)
		total += w
	var r := rng.randf() * total
	for i in weights.size():
		r -= weights[i]
		if r <= 0.0:
			return maxi(1, i)                # (v0.9.24: Junk is retired)
	return weights.size() - 1


func calibration_floor() -> float:
	return clampf(float(upgrades.get("calibration", 0)) * Balance.CALIBRATION_FLOOR_PER_LEVEL, 0.0, 0.5)


func optimize_step_frac() -> float:
	return 0.10 + float(upgrades.get("calibration", 0)) * Balance.CALIBRATION_OPT_PER_LEVEL


## lean (v0.6.4): affix -> weight multiplier, the salvage lean of the map a part was found on.
func roll_affixes(quality: int, lean: Dictionary = {}) -> Array:
	var qd: Dictionary = ItemDB.QUALITIES[quality]
	var span: Array = qd["affixes"]
	var n := rng.randi_range(span[0], span[1])
	var pool := {}
	for id in ItemDB.AFFIXES:
		var ad: Dictionary = ItemDB.AFFIXES[id]
		if int(ad["min_quality"]) <= quality and float(ad["weight"]) > 0.0:
			pool[id] = float(ad["weight"]) * float(lean.get(id, 1.0))
	var out := []
	var fl := calibration_floor()
	for i in n:
		var id := _weighted_pick(pool)
		if id == "":
			break
		pool.erase(id)                 # no duplicate affixes on one part
		var t := lerpf(fl, 1.0, rng.randf())
		var v: float = lerpf(ItemDB.affix_worst(id), ItemDB.affix_best(id), t) * float(qd["power"])
		out.append({"id": id, "value": snappedf(v, 0.01)})
	return out


func roll_behavior(quality: int, bonus := 0.0) -> String:
	if rng.randf() >= Balance.BEHAVIOR_CHANCE + bonus:
		return ""
	var pool := {}
	for id in ItemDB.BEHAVIORS:
		var bd: Dictionary = ItemDB.BEHAVIORS[id]
		if int(bd["min_quality"]) <= quality and float(bd["weight"]) > 0.0:
			pool[id] = float(bd["weight"])
	return _weighted_pick(pool)


## Picks a key from {key: weight}; "" when empty.
func _weighted_pick(weights: Dictionary) -> String:
	var total := 0.0
	for k in weights:
		total += float(weights[k])
	if total <= 0.0:
		return ""
	var r := rng.randf() * total
	for k in weights:
		r -= float(weights[k])
		if r <= 0.0:
			return k
	return weights.keys()[-1]


## threat: the run's threat for salvage (the half-step rolls by it); -1 for a crafted part (the Workbench).
func roll_part(base: String, bonus_level: float = 0.0, max_quality := 4, lean: Dictionary = {}, threat := -1.0, crafted := false) -> Dictionary:
	# (v0.9.70: a part the Workbench crafts rolls by its own table; salvage and drops by the old slopes)
	var q := mini(roll_craft_quality(bonus_level) if crafted else roll_quality(float(upgrades["workbench"]) + bonus_level), max_quality)
	var it := make_item(base, q, roll_affixes(q, lean), roll_behavior(q))
	if _roll_plus(item_tier(it), threat):
		it["plus"] = true
	return it


## v0.6.4: how a destination's salvage leans (affix -> weight multiplier; {} = none).
## Rust Flats leans Molten: the map's armor grows fastest, and Thermite builds lean on
## Molten to burn through it, which a climbing kit rarely had (BALANCE_REPORT 0b).
func affix_lean(dest: String) -> Dictionary:
	if Balance.DEST_AFFIX_LEAN.has(dest):
		return Balance.DEST_AFFIX_LEAN[dest]
	if not WorldDB.DESTINATIONS.has(dest):
		return {}
	return WorldDB.DESTINATIONS[dest].get("affix_lean", {})


## v0.6: extra salvage quality levels deep in the Infested levels.
func infested_quality(threat: float) -> float:
	return maxf(0.0, threat - float(EndgameDB.INFESTED_FROM)) * Balance.INFESTED_QUALITY_PER_LEVEL


## v0.9.69: the best quality the Workbench can craft: Malevolent only once you have been past the Infested line
## yourself (your best threat), the same line salvage has always had. Crafting had no gate, so a high Workbench
## rolled Malevolent parts long before any could drop.
func craft_max_quality() -> int:
	return salvage_max_quality(float(stats.get("best_threat", 0)))


## v0.6: the best quality salvage can roll at a threat. Malevolent drops only
## come from Infested runs; before that salvage tops out at PRE_INFESTED_MAX_QUALITY.
## The gate is the run's decimal threat ("past threat 21", as the map says), and
## elite salvage rolls at threat + 2, so elites' Malevolent drops start past 19
## (v0.6.2 review: kept on purpose, the v0.6 farm timing is tuned with it).
func salvage_max_quality(threat: float) -> int:
	return 4 if threat > EndgameDB.INFESTED_FROM else Balance.PRE_INFESTED_MAX_QUALITY


## Tier range salvage can roll at a threat: early on anything up to the cap,
## once T3 unlocks the top two tiers, and in Infested runs T4 only
## (unlock threats: Balance.TIER_UNLOCK).
func salvage_tiers(threat: float) -> Vector2i:
	var max_tier := mini(Balance.TOP_DROP_TIER, Balance.tier_for_threat(threat))     # v0.9.28: T5 never drops
	if threat > EndgameDB.INFESTED_FROM:
		return Vector2i(4, 4)
	if max_tier >= 3:
		return Vector2i(maxi(1, max_tier - 1), max_tier)
	return Vector2i(0 if max_tier < 2 else 1, max_tier)


func random_salvage(threat: float, quality_bonus := 0.0, dest := "") -> Dictionary:
	var tiers := salvage_tiers(threat)
	if threat >= float(Balance.T5_DROP_THREAT) and rng.randf() < Balance.T5_DROP_CHANCE:
		tiers = Vector2i(TierTable.TOP, TierTable.TOP)      # v0.9.34: T5 salvage
	var w := {}
	for id in ItemDB.PARTS:
		var p: Dictionary = ItemDB.PARTS[id]
		var t := int(p["tier"])
		if p.has("keystone") or t < tiers.x or t > tiers.y:
			continue
		w[id] = 1.0
	var base := _weighted_pick(w)
	if base == "":
		base = "line_hose"
	var it := roll_part(base, threat * Balance.SALVAGE_QUALITY_PER_THREAT + quality_bonus + infested_quality(threat), salvage_max_quality(threat),
		affix_lean(dest), threat)
	it["found"] = true
	_maybe_great(it)
	return it


func random_set_piece(dest: String, threat: float, quality_bonus := 0.0) -> Dictionary:
	# 5% a rare set, 70% one of this destination's sets, otherwise any common set
	var r := rng.randf()
	var choices := []
	if r < Balance.RARE_SET_CHANCE:
		choices = SetDB.rare_sets()
	elif r < Balance.RARE_SET_CHANCE + Balance.HOME_SET_CHANCE:
		choices = SetDB.sets_at(dest)
	if choices.is_empty():
		choices = SetDB.common_sets()
	if choices.is_empty():
		choices = SetDB.SETS.keys()
	if choices.is_empty():
		return {}
	var set_id: String = choices[rng.randi_range(0, choices.size() - 1)]
	var pieces: Array = SetDB.SETS[set_id]["pieces"]
	var base: String = pieces[rng.randi_range(0, pieces.size() - 1)]
	var q := mini(roll_quality(float(upgrades["workbench"]) + threat * Balance.SALVAGE_QUALITY_PER_THREAT + 2.0 + quality_bonus + infested_quality(threat)),
		salvage_max_quality(threat))
	var it := make_item(base, q, roll_affixes(q, affix_lean(dest)), roll_behavior(q, 0.1), true)
	_shape_set_piece(it, TierTable.TOP if threat >= float(Balance.T5_DROP_THREAT) and rng.randf() < Balance.T5_DROP_CHANCE else salvage_tiers(threat).y)
	if _roll_plus(item_tier(it), threat):
		it["plus"] = true
	_maybe_great(it)
	return it


## Set pieces remember their tier. (v0.9.24: a piece's lane is fixed in its definition; it rolled a
## random lane of its slot from v0.6.10 to v0.9.23.)
func _shape_set_piece(it: Dictionary, tier: int) -> void:
	var p := ItemDB.part_def(it["base"])
	if not p.has("set"):
		return
	it["tier"] = clampi(tier, 1, TierTable.TOP)


## The Sprinkles and the slot's common material a part of this tier costs (what a craft was before v0.9.88).
func _tier_cost(base: String) -> Dictionary:
	var c := {"cash": int(round(float(ItemDB.part_def(base).get("cost", 0)) * Balance.GEAR_COST_MULT * (Balance.TIER1_CASH_MULT if int(ItemDB.part_def(base).get("tier", 0)) == 1 else 1.0)))}
	c.merge(ItemDB.material_cost(base))
	return Balance.tune_craft_cost(c)


static func _add_cost(sum: Dictionary, c: Dictionary) -> void:
	for k in c:
		if k == "favor_fac":
			sum[k] = c[k]
		else:
			sum[k] = (float(sum.get(k, 0.0)) + float(c[k])) if (c[k] is float or sum.get(k, 0) is float) else (int(sum.get(k, 0)) + int(c[k]))


## v0.9.88, the loot overhaul: one step to `tier` of a lane part in this lane (`set_id`: of a piece of that set).
## It asks what a part of that tier always cost (Sprinkles and the slot's common) and the step's named
## materials: the slot's mutant material from T3, and for a set piece its home's material and, at T5, its
## home's boss's trophy (RecipeDB).
func step_cost(lane: String, tier: int, set_id := "") -> Dictionary:
	var base := ItemDB.lane_part(lane, tier)
	if not ItemDB.PARTS.has(base):
		return {}
	var c := _tier_cost(base)
	var slot := String(ItemDB.part_def(base).get("slot", ""))
	_add_cost(c, RecipeDB.set_step(set_id, slot, tier) if set_id != "" else RecipeDB.lane_step(slot, tier))
	return c


## Every step from `from` + 1 to `tier`: what building it fresh costs (from 0), or raising it from a tier.
func build_cost(lane: String, tier: int, set_id := "", from := 0) -> Dictionary:
	var out := {}
	for t in range(from + 1, tier + 1):
		_add_cost(out, step_cost(lane, t, set_id))
	return out


## What it costs to build this part: a lane part at its tier (every step from T1), a set piece at T1, a keystone.
func craft_cost(base: String) -> Dictionary:
	var p := ItemDB.part_def(base)
	if p.has("keystone"):
		return keystone_cost(String(p["keystone"]))
	if p.has("set"):
		return build_cost(String(p.get("lane", "")), 1, String(p["set"]))
	var lane := String(p.get("lane", ""))
	if lane == "" or int(p.get("tier", 0)) < 1:
		return _tier_cost(base)                  # a starter part (T0)
	return build_cost(lane, int(p["tier"]))


## The named materials that went into a part as it stands (every step to its tier; a keystone's whole recipe,
## a theme's mix shared round its four places). Scrapping gives half of them back.
func recipe_named(it: Dictionary) -> Dictionary:
	var out := {}
	if it.is_empty() or is_exotic(it):
		return out
	var p := ItemDB.part_def(it.get("base", ""))
	if p.has("keystone"):
		var kc := keystone_cost(String(p["keystone"]))
		if item_tier(it) >= 5:
			_add_cost(kc, RecipeDB.keystone_step(String(p["keystone"]), item_slot(it), 5))
		for k in kc:
			if RecipeDB.is_pool(k):
				var ids: Array = RecipeDB.pool_ids(k)
				for i in int(kc[k]):
					var pid: String = ids[i % ids.size()]
					out[pid] = int(out.get(pid, 0)) + 1
			elif RecipeDB.has(k):
				out[k] = int(out.get(k, 0)) + int(kc[k])
		return out
	var slot := item_slot(it)
	var sid := item_set(it)
	for t in range(1, item_tier(it) + 1):
		var c: Dictionary = RecipeDB.set_step(sid, slot, t) if sid != "" else RecipeDB.lane_step(slot, t)
		for k in c:
			out[k] = int(out.get(k, 0)) + int(c[k])
	return out


# ----------------------------------------------------------------------- v0.9.88: keystones are built
func keystone_cost(key_id: String) -> Dictionary:
	if not ItemDB.KEYSTONES.has(key_id):
		return {}
	return RecipeDB.keystone_cost(key_id, String(ItemDB.KEYSTONES[key_id]["slot"]))


func can_craft_keystone(key_id: String) -> bool:
	return ItemDB.KEYSTONES.has(key_id) and float(ItemDB.KEYSTONES[key_id].get("weight", 1.0)) > 0.0 and can_afford(keystone_cost(key_id))


## Builds a keystone. It rolls its quality and affixes as a crafted part does.
func craft_keystone(key_id: String) -> Dictionary:
	if not ItemDB.KEYSTONES.has(key_id) or not pay(keystone_cost(key_id), "crafting keystones"):
		return {}
	var it := roll_part("key_" + key_id, 0.0, craft_max_quality(), {}, -1.0, true)
	stash.append(it)
	_note("CRAFT", "keystone %s for %s" % [DebugLog.item(it), cost_text(keystone_cost(key_id))])
	_check_milestones()
	_commit()
	return it


# ----------------------------------------------------------------------- v0.9.88: a boss's mark
## A mark goes on a lane part or a set piece, one a part (a new one replaces the old). It is the item's "bmark"
## (the boss's place); "mark" is a loot-filter rule's tag.
func can_boss_mark(it: Dictionary, dest := "") -> bool:
	if it.is_empty() or is_exotic(it) or ItemDB.part_def(it.get("base", "")).has("keystone") or item_tier(it) < 1:
		return false
	return dest == "" or (RecipeDB.TROPHY.has(dest) and String(it.get("bmark", "")) != dest)


func boss_mark_cost(it: Dictionary, dest: String) -> Dictionary:
	return RecipeDB.mark_cost(dest, item_slot(it))


func set_boss_mark(uid: int, dest: String) -> bool:
	var it := find_item(uid)
	if not can_boss_mark(it, dest) or part_out(uid) or not pay(boss_mark_cost(it, dest), "boss marks"):
		return false
	it["bmark"] = dest
	_fix_tanks()
	_note("REFINE", "marked with %s's -> %s" % [BossDB.boss_name(dest), DebugLog.item(it)])
	_commit()
	return true


## The marks a kit counts: {boss's place: true} over the worn lane parts and set pieces (the same boss's once).
func worn_marks() -> Dictionary:
	var out := {}
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if not it.is_empty() and String(it.get("bmark", "")) != "" and can_boss_mark(it):
			out[String(it["bmark"])] = true
	return out


# ----------------------------------------------------------------------- v0.9.88: a greater roll is set, not found
func greater_cost() -> Dictionary:
	return RecipeDB.greater_cost()


func can_set_greater(it: Dictionary, index: int) -> bool:
	var p := ItemDB.part_def(it.get("base", ""))
	return not it.is_empty() and index >= 0 and index < it.get("affixes", []).size() and not p.has("keystone") and not p.has("exotic") and not is_great(it, index)


## Black Ichor sets a greater roll into one affix of a part: it goes to GREAT_MULT of its top roll. A part holds
## one; setting another moves it (the old affix falls back to its top roll).
func set_greater(uid: int, index: int) -> bool:
	var it := find_item(uid)
	if not can_set_greater(it, index) or part_out(uid) or not pay(greater_cost(), "greater rolls"):
		return false
	var old := String(it.get("great", ""))
	it.erase("great")
	for i in it["affixes"].size():
		if String(it["affixes"][i]["id"]) == old:
			it["affixes"][i]["value"] = snappedf(minf(float(it["affixes"][i]["value"]), affix_cap(it, i)), 0.001)
	it["great"] = String(it["affixes"][index]["id"])
	it["affixes"][index]["value"] = snappedf(affix_cap(it, index), 0.001)
	_fix_tanks()
	_note("REFINE", "greater roll set -> " + DebugLog.item(it))
	_commit()
	return true


## v0.7.7: a set blueprint's price. v0.9.26: favor with the set's home faction (Shards are gone); the
## BALANCE menu's Shards slider still scales it.
func set_blueprint_cost(piece := "") -> Dictionary:
	var c := Balance.tune_craft_cost({"shards": Balance.SET_BLUEPRINT_COST})
	var out := {"favor": int(c["shards"])}
	var fac := set_faction(item_set({"base": piece}) if piece != "" else "")
	if fac != "":
		out["favor_fac"] = fac
	return out


## v0.9.26: the faction a set belongs to: the faction of its home map (Hellmouth, which drops anywhere,
## is the parked faction's business).
func set_faction(sid: String) -> String:
	if sid == "" or not SetDB.SETS.has(sid):
		return ""
	var fac := Market.faction_of_dest(String(SetDB.SETS[sid].get("dest", "")))
	return fac if fac != "" else _fallback_faction()      # a set from the neutral Outskirts


## v0.9.26: the faction that stands in where a place has none (the Outskirts): the parked one, else the
## lowest-reputation open one, else the first a career meets.
func _fallback_faction() -> String:
	var fac := favor_reroll_faction()
	if fac == "":
		fac = Market.faction_of_dest(_lowest_rep_dest())
	if fac == "":
		for d in WorldDB.DEST_ORDER:
			if Market.faction_of_dest(d) != "":
				return Market.faction_of_dest(d)
	return fac


func craft(base: String) -> Dictionary:
	if not pay(craft_cost(base), "crafting"):
		return {}
	var it := roll_part(base, 0.0, craft_max_quality(), {}, -1.0, true)
	stash.append(it)
	_note("CRAFT", "%s for %s" % [DebugLog.item(it), cost_text(craft_cost(base))])
	_check_milestones()
	_commit()
	return it


## v0.9.88: a set piece is built at T1 and raised a tier at a time (BUILD NEXT TIER); `tier` builds it straight
## to that tier for every step's cost. (It came out at the bench's best tier for one price.)
func set_piece_cost(piece: String, tier := 1) -> Dictionary:
	var p := ItemDB.part_def(piece)
	return build_cost(String(p.get("lane", "")), clampi(tier, 1, TierTable.TOP), String(p.get("set", "")))


func craft_set_piece(piece: String, tier := 1) -> Dictionary:
	tier = clampi(tier, 1, maxi(1, max_craft_tier()))
	if not set_blueprints.has(piece) or not pay(set_piece_cost(piece, tier), "crafting set pieces"):
		return {}
	var q := mini(roll_craft_quality(1.0), craft_max_quality())
	var it := make_item(piece, q, roll_affixes(q), roll_behavior(q))
	_shape_set_piece(it, tier)
	if _roll_plus(item_tier(it)):
		it["plus"] = true
	stash.append(it)
	_note("CRAFT", "set piece %s" % DebugLog.item(it))
	_check_milestones()
	_commit()
	return it


func buy_set_blueprint(piece: String) -> bool:
	if set_blueprints.has(piece) or not pay(set_blueprint_cost(piece), "set blueprints"):
		return false
	set_blueprints.append(piece)
	_note("BUY", "set blueprint " + piece)
	_commit()
	return true


## What scrapping a part gives back: materials only, never Energy Sprinkles
## (salvage is a source of parts, the meat business is the source of money).
## Half the part's crafting materials (scaled by quality) plus some Scrap Metal.
func scrap_value(it: Dictionary) -> Dictionary:
	var out := {}
	var q := qmult(it)
	var mc := ItemDB.material_cost(it["base"])
	for m in mc:
		out[m] = int(out.get(m, 0)) + maxi(1, int(round(float(mc[m]) * Balance.SCRAP_MAT_REFUND * q)))
	var tier := int(ItemDB.part_def(it["base"]).get("tier", 0))
	out["scrap"] = int(out.get("scrap", 0)) + Balance.SCRAP_METAL_BASE + Balance.SCRAP_METAL_PER_TIER * tier
	return out


func scrap_text(it: Dictionary) -> String:
	var v := scrap_value(it)
	var parts := []
	for m in WorldDB.MAT_ORDER:
		if v.has(m):
			parts.append("%d %s" % [int(v[m]), String(WorldDB.MATERIALS[m]["name"]).to_upper()])
	return " + ".join(PackedStringArray(parts))


func shard_value(it: Dictionary) -> int:
	return maxi(1, int(round(float(Balance.SHARDS_PER_BREAKDOWN + 2 * int(it["quality"])) * shard_taper())))


## v0.8.2: breaking set pieces down pays fewer shards the more set blueprints you own: x1 with none,
## x(1 - SHARD_TAPER) with every one.
func shard_taper() -> float:
	var total := SetDB.PIECES.size()
	if total <= 0:
		return 1.0
	var owned := 0
	for p in set_blueprints:
		if SetDB.PIECES.has(p):
			owned += 1
	return clampf(1.0 - Balance.SHARD_TAPER * float(owned) / float(total), 1.0 - Balance.SHARD_TAPER, 1.0)


## Scraps (or, for a set piece, breaks down) one part. Returns the shards for a set piece,
## else the materials gained; 0 when the part can't go (equipped, in a saved loadout, locked).
func scrap(uid: int) -> int:
	var it := find_item(uid)
	if it.is_empty() or not can_scrap(it):
		return 0
	_crew_clear_uid(uid)
	stash.erase(it)
	var got := _scrap_gains(it)
	_note("SCRAP", "%s -> %s" % [DebugLog.item(it), gains_text(got)])
	_commit()
	return int(got["shards"]) if item_set(it) != "" else int(got["mat_total"])


## v0.12.0: Manual single-item scrap is allowed even if a cat shares `uid` (clearing the cat's slot);
## player-equipped, saved-loadout, and locked items stay protected, and bulk scrap also protects cat-worn items.
func can_scrap(it: Dictionary) -> bool:
	if it.is_empty():
		return false
	var uid := int(it["uid"])
	return not is_equipped(uid) and not in_loadout(uid) and not is_locked(it)


func crew_wears(uid: int) -> bool:
	if uid <= 0:
		return false
	for e in crew:
		if (e.get("equipped", {}) as Dictionary).values().has(uid):
			return true
	return false


func crew_wearers(uid: int) -> Array:
	var out := []
	if uid <= 0:
		return out
	for e in crew:
		if (e.get("equipped", {}) as Dictionary).values().has(uid):
			out.append(String(e.get("name", "Cat")))
	return out


func _crew_clear_uid(uid: int) -> void:
	for e in crew:
		var eq: Dictionary = e.get("equipped", {})
		var changed_cat := false
		for slot in eq.keys():
			if int(eq[slot]) == uid:
				eq.erase(slot)
				changed_cat = true
		if changed_cat:
			_fix_crew_tanks(e)


## v0.6.7: mass scrap leaves keystones alone too (scrap those one at a time). This is the rule for
## what scraps by itself (the loot filter, SCRAP JUNK, the 8-Ball): it never takes a keystone.
## v0.9.38: a part that beats what you wear in its slot, on the lane you wear: a higher tier, or the same
## tier and a better quality. SCRAP WHAT NO ORDER WANTS spares these.
func beats_worn(it: Dictionary) -> bool:
	var worn := find_item(int(equipped.get(item_slot(it), 0)))
	if worn.is_empty():
		return true
	if item_lane(it) != item_lane(worn) or _is_keystone(worn) or is_exotic(worn):
		return false
	return item_tier(it) > item_tier(worn) or (item_tier(it) == item_tier(worn) and int(it.get("quality", 0)) > int(worn.get("quality", 0)))


func mass_scrap_ok(it: Dictionary) -> bool:
	return can_scrap(it) and not crew_wears(int(it.get("uid", 0))) and not ItemDB.part_def(it.get("base", "")).has("keystone") and not is_exotic(it)


## v0.9.12: SCRAP SHOWN (the Loadout tab, two presses, the list in front of you) also takes keystones, while sparing cat-worn gear.
func shown_scrap_ok(it: Dictionary) -> bool:
	return can_scrap(it) and not crew_wears(int(it.get("uid", 0))) and not is_exotic(it)


## The part's scrap payout, applied: Mutagen, its lane blueprint, then shards for a
## set piece or materials for anything else. The part must already be out of the stash.
## times (v0.9.84): the part stands for that many like it (a sample of what was over a kill's limit of parts).
func _scrap_gains(it: Dictionary, src := "scrapping", times := 1.0) -> Dictionary:
	var out := {"n": 1, "mats": {}, "mat_total": 0, "shards": 0, "mutagen": 0}
	var mg := int(round(int(EndgameDB.MUTAGEN_SCRAP[clampi(int(it["quality"]), 0, 4)]) * times))
	if mg > 0:
		_gain_mutagen(mg, src)             # v0.9.26: Chemicals now
	out["mutagen"] = mg
	var lane := item_lane(it)
	if lane != "" and not lane_blueprints.has(lane):
		lane_blueprints.append(lane)
		notify.emit("Lane blueprint learned: " + String(ItemDB.ARCHETYPES[lane]["name"]), UITheme.GOOD)
	# v0.9.88: half of the named materials that went into it (every step to its tier)
	var rn := recipe_named(it)
	if not rn.is_empty():
		var nb := {}
		for k in rn:
			var back_n := int(floor(float(rn[k]) * 0.5 * times))
			if back_n > 0:
				add_named(k, back_n, src)
				nb[k] = back_n
		if not nb.is_empty():
			out["named"] = nb
	if item_set(it) != "":
		var s := int(round(shard_value(it) * econ_mult("shards") * times))      # v0.9.21: the Emporium
		_gain_shards(s, src, set_faction(item_set(it)))                  # v0.9.26: favor with the set's faction
		out["shards"] = s
		return out
	if is_exotic(it):
		# v0.7.8: half its exotic material back
		var ex := ExoticDB.get_exotic(item_exotic(it))
		var back := int(floor(float(ExoticDB.RANK_MAT[int(ex["rank"])]) * 0.5))
		exo_mats[ex["material"]] = int(exo_mats.get(ex["material"], 0)) + back
		book(ex["material"], back, src)
		out["exo"] = {ex["material"]: back}
	var v := scrap_value(it)
	for m in v:
		var amt := int(round(float(v[m]) * times))
		add_mat(m, float(amt), true, src)            # v0.8.2: storage caps apply (the overflow is sold)
		out["mats"][m] = amt
		out["mat_total"] = int(out["mat_total"]) + amt
	return out


static func _add_gains(sum: Dictionary, got: Dictionary) -> void:
	for k in ["n", "mat_total", "shards", "mutagen"]:
		sum[k] = int(sum.get(k, 0)) + int(got.get(k, 0))
	var sm: Dictionary = sum.get("mats", {})
	for m in got.get("mats", {}):
		sm[m] = int(sm.get(m, 0)) + int(got["mats"][m])
	sum["mats"] = sm
	if got.has("named"):                              # v0.9.88
		var sn: Dictionary = sum.get("named", {})
		for m in got["named"]:
			sn[m] = int(sn.get(m, 0)) + int(got["named"][m])
		sum["named"] = sn


## v0.6.7: scraps every listed part that mass_scrap_ok allows, with one save at the end
## (v0.9.12: keystones too when `keystones` is set: SCRAP SHOWN's shown_scrap_ok).
## Returns the totals: n, mats {}, mat_total, shards, mutagen, skipped.
func scrap_many(uids: Array, keystones := false) -> Dictionary:
	var sum := {"n": 0, "mats": {}, "mat_total": 0, "shards": 0, "mutagen": 0, "skipped": 0}
	for uid in uids:
		var it := find_item(int(uid))
		if not (shown_scrap_ok(it) if keystones else mass_scrap_ok(it)):
			sum["skipped"] = int(sum["skipped"]) + 1
			continue
		stash.erase(it)
		_add_gains(sum, _scrap_gains(it))
	if int(sum["n"]) > 0:
		_note("SCRAP", "%d parts -> %s (%d skipped)" % [int(sum["n"]), gains_text(sum), int(sum["skipped"])])
		_commit()
	return sum


## "12 SCRAP METAL + 4 MUTANT BITS, 6 SHARDS, 1 MUTAGEN" for scrap totals ("NOTHING" if empty).
func gains_text(sum: Dictionary) -> String:
	var parts := []
	var mp := []
	for m in WorldDB.MAT_ORDER:
		if int(sum.get("mats", {}).get(m, 0)) > 0:
			mp.append("%d %s" % [int(sum["mats"][m]), String(WorldDB.MATERIALS[m]["name"]).to_upper()])
	if not mp.is_empty():
		parts.append(" + ".join(PackedStringArray(mp)))
	if int(sum.get("shards", 0)) > 0:
		parts.append("%d FAVOR" % int(sum["shards"]))
	if int(sum.get("mutagen", 0)) > 0:
		parts.append("%d CHEM" % (int(sum["mutagen"]) * Balance.MUTAGEN_CHEM))
	var nm: Dictionary = sum.get("named", {})        # v0.9.88
	if not nm.is_empty():
		parts.append(cost_text(nm))
	return ", ".join(PackedStringArray(parts)) if not parts.is_empty() else "NOTHING"


# ----------------------------------------------------------------------- v0.6.7: locks
func is_locked(it: Dictionary) -> bool:
	return bool(it.get("locked", false))


## A locked part can't be scrapped, broken down or mass-scrapped (it can still be worn,
## refined and re-forged).
## v0.9.84: LOCK SHOWN and UNLOCK SHOWN (the Loadout tab): your own lock on every part of a list, in one go.
## A lock an order holds (the 8-Ball's) is left alone both ways. Returns how many changed.
func set_locked_many(uids: Array, on: bool) -> int:
	var n := 0
	for uid in uids:
		var it := find_item(int(uid))
		if it.is_empty() or bool(it.get("eb_lock", false)) or is_locked(it) == on:
			continue
		if on:
			it["locked"] = true
		else:
			it.erase("locked")
		n += 1
	if n > 0:
		_note("LOCK", "%s %d part%s shown" % ["locked" if on else "unlocked", n, "" if n == 1 else "s"])
		_commit()
	return n


func set_locked(uid: int, on: bool) -> void:
	var it := find_item(uid)
	if it.is_empty():
		return
	if on:
		it["locked"] = true
	else:
		it.erase("locked")
	it.erase("eb_lock")                      # v0.8.3: your lock (or unlock) is yours, not the 8-Ball's
	_note("LOCK", ("locked " if on else "unlocked ") + DebugLog.item(find_item(uid)))
	_commit()


# ----------------------------------------------------------------------- tests on a part (PartTests asks these)
# (v0.9.89: the loot filter that lived here is gone: its rules, its sources, the stash's saved searches, the last
# haul's replay.)
## Whether a part beats what you wear in its slot (tier, then quality).
func is_upgrade(it: Dictionary) -> bool:
	var slot := item_slot(it)
	var cur := find_item(int(equipped.get(slot, 0)))
	if cur.is_empty():
		return true
	if item_tier(it) != item_tier(cur):
		return item_tier(it) > item_tier(cur)
	return int(it.get("quality", 0)) > int(cur.get("quality", 0))


func _owned_copies(it: Dictionary) -> int:
	var n := 0
	for o in stash:
		if str(o["base"]) == str(it.get("base", "")) and int(o["uid"]) != int(it.get("uid", -1)):
			n += 1
	return n


func kit_stronger_with(it: Dictionary) -> bool:
	if it.is_empty() or not ItemDB.SLOTS.has(item_slot(it)):
		return false
	var mine := not find_item(int(it.get("uid", 0))).is_empty()
	if not mine:
		stash.append(it)
	_score_cache["by"].erase(int(it["uid"]))
	var sc := part_score(it)
	if not mine:
		stash.erase(it)
		_score_cache["by"].erase(int(it["uid"]))
	return sc > 0.02                             # (v0.9.86: threat levels the kit holds; it was a share of the sheet's power)


# (v0.9.7: the whole-part reroll had no button since the per-affix reroll came in; it's gone)


func upgrade_quality_cost(it: Dictionary) -> Dictionary:
	var q := int(it["quality"]) + 1
	var mult := Balance.QUALITY_UPGRADE_MULT * (Balance.MAL_UPGRADE_MULT if q >= 4 else 1.0)
	var c := {"cash": int(round((float(ItemDB.part_def(it["base"]).get("cost", 0)) * q + 50 * q) * mult))}
	var mc := ItemDB.material_cost(it["base"])
	for k in mc:
		c[k] = int(mc[k]) * (q + 1) + 2 * q
	return c


## v0.9.24: forging the half-step onto a part (Refine): a tier craft and a half, in Sprinkles and the
## slot's material. Not an exotic (its own rank), not a part that has it.
func _keystone_ref_base(it: Dictionary, tier: int) -> String:
	var lanes := ItemDB.lanes_for_slot(item_slot(it))
	return ItemDB.lane_part(String(lanes[0]), clampi(tier, 1, TierTable.TOP)) if not lanes.is_empty() else String(it.get("base", ""))


func plus_cost(it: Dictionary) -> Dictionary:
	var ref_base := _keystone_ref_base(it, item_tier(it)) if _is_keystone(it) else String(it.get("base", ""))
	var c := _tier_cost(ref_base)
	var out := {}
	for k in c:
		out[k] = int(ceil(float(c[k]) * 1.5))
	return out


func can_forge_plus(it: Dictionary) -> bool:
	return not it.is_empty() and not item_plus(it) and item_tier(it) >= 1 and not is_exotic(it)


func forge_plus(uid: int) -> bool:
	var it := find_item(uid)
	if not can_forge_plus(it) or part_out(uid) or not pay(plus_cost(it), "refine: half-step"):
		return false
	it["plus"] = true
	_fix_tanks()
	_note("REFINE", "forged the half-step -> " + DebugLog.item(it))
	_commit()
	return true


## v0.9.34: FORGE UP (Refine): a part goes up one tier and keeps everything done to it (affixes, behavior,
## the half-step, Temper). A lane part or a set piece, up to your top craft tier; keystones and exotics
## stay T4. It costs FORGE_UP_COST of crafting the same lane at the new tier.
## v0.9.88: this is BUILD NEXT TIER (the Workbench): the old part goes into the new one, and the cost is that
## tier's step (step_cost). Refine no longer raises a tier.
func forge_up_cost(it: Dictionary) -> Dictionary:
	if _is_keystone(it):
		var tier := item_tier(it) + 1
		var c := _tier_cost(_keystone_ref_base(it, tier))
		_add_cost(c, RecipeDB.keystone_step(String(ItemDB.part_def(it["base"]).get("keystone", "")), item_slot(it), tier))
		return c
	return step_cost(item_lane(it), item_tier(it) + 1, item_set(it))


func can_forge_up(it: Dictionary) -> bool:
	if it.is_empty() or is_exotic(it):
		return false
	var tier := item_tier(it)
	if _is_keystone(it):
		return tier >= 1 and tier < TierTable.TOP and tier + 1 <= max_craft_tier()
	return tier >= 1 and tier < TierTable.TOP and tier + 1 <= max_craft_tier() and ItemDB.PARTS.has(ItemDB.lane_part(item_lane(it), tier + 1))


func forge_up(uid: int) -> bool:
	var it := find_item(uid)
	if not can_forge_up(it) or part_out(uid) or not pay(forge_up_cost(it), "refine: forge up"):
		return false
	var tier := item_tier(it) + 1
	if ItemDB.part_def(it["base"]).has("set") or _is_keystone(it):
		it["tier"] = tier
	else:
		it["base"] = ItemDB.lane_part(item_lane(it), tier)
		it.erase("tier")
	_fix_tanks()
	var wearer := crew_of(uid)
	if not wearer.is_empty():
		_fix_crew_tanks(wearer)
	_note("REFINE", "forged up to T%d -> %s" % [tier, DebugLog.item(it)])
	_commit()
	return true


## v0.9.70: why Refine cannot lift this part a quality ("" if it can): the step up to Malevolent has the line
## crafting and salvage have. A part that is Malevolent already stays so.
func quality_up_block(it: Dictionary) -> String:
	if not it.is_empty() and int(it.get("quality", 0)) + 1 > craft_max_quality():
		return "%s once your best threat is past %d" % [String(ItemDB.QUALITIES[int(it["quality"]) + 1]["name"]), EndgameDB.INFESTED_FROM]
	return ""


func upgrade_quality(uid: int) -> bool:
	var it := find_item(uid)
	if it.is_empty() or part_out(uid) or int(it["quality"]) >= 4 or quality_up_block(it) != "" or not pay(upgrade_quality_cost(it), "refine: quality up"):
		return false
	it["quality"] = int(it["quality"]) + 1
	var want: int = ItemDB.QUALITIES[it["quality"]]["affixes"][0]
	if not it.has("affixes"):
		it["affixes"] = []
	while (it["affixes"] as Array).size() < want:
		# v0.6.2 fix: was roll_affixes(4)[0], a Malevolent-strength roll at any quality
		# that could also repeat an affix the part already had
		var have := []
		for a in it["affixes"]:
			have.append(a["id"])
		var extra := _roll_one_affix(int(it["quality"]), have)
		if extra.is_empty():
			break
		it["affixes"].append(extra)
	if String(it.get("behavior", "")) == "":
		it["behavior"] = roll_behavior(int(it["quality"]))
	_note("REFINE", "quality up -> " + DebugLog.item(it))
	_commit()
	return true


## v0.9.7: a change to the kit that can't happen says why, in a red toast (and the debug log).
func blocked(why: String) -> void:
	_note("BLOCKED", why)
	notify.emit(why, UITheme.BAD)


func equip(uid: int) -> void:
	var it := find_item(uid)
	var slot := item_slot(it)
	if it.is_empty():
		blocked("Can't equip: that part is gone (scrapped, or sold off with a loadout).")
		return
	if not ItemDB.SLOTS.has(slot):
		blocked("Can't equip the %s: it doesn't go on the gun." % item_name(it))
		return
	if not _take_from_crew(uid):              # v0.7.0: out on an expedition with a cat
		return
	equipped[slot] = uid
	if is_exotic(it):                         # v0.9.41: one exotic at a time: the one just put on stays
		_one_exotic(slot)
	_fix_tanks()
	_note("EQUIP", "%s: %s" % [slot, DebugLog.item(it)])
	_commit()


func mount_count() -> int:
	return mount_count_for(equipped)


func mount_count_for(eq_map: Dictionary) -> int:
	var ch := find_item(int(eq_map.get("chassis", 0)))
	if ch.is_empty():
		return 1
	var n := int(part_stats(ch).get("mounts", 1))
	var arch := item_archetype(ch)
	if int(arch.get("mounts_set", 0)) > 0:
		return int(arch["mounts_set"])
	var extra := 0.0
	for l in arch.get("lines", []):
		if l["stat"] == "mounts_flat":
			extra += float(l["amount"])
	var counts := {}
	for slot in ItemDB.SLOTS:
		var sid := item_set(find_item(int(eq_map.get(slot, 0))))
		if sid != "":
			counts[sid] = int(counts.get(sid, 0)) + 1
	for sid in counts:
		if not SetDB.SETS.has(sid):
			continue
		for tier in [2, 3, 4]:
			if int(counts[sid]) >= tier:
				extra += float(SetDB.SETS[sid]["bonus"][tier]["stats"].get("mounts_flat", 0.0))
	return clampi(n + int(round(extra)), 1, Balance.MAX_MOUNTS)


func set_tank_fuel(mount: int, fuel: String) -> void:
	if mount < 0 or mount >= tanks.size():
		blocked("Can't load tank %d: your chassis has %d mount%s." % [mount + 1, tanks.size(), "" if tanks.size() == 1 else "s"])
		return
	if fuel != "" and not fuel_built(fuel):
		blocked("Can't load %s: build its still first (PRODUCTION)." % FuelDB.FUELS.get(fuel, {}).get("name", fuel))
		return
	for i in tanks.size():
		if i != mount and tanks[i]["fuel"] == fuel and fuel != "":
			tanks[i]["fuel"] = tanks[mount]["fuel"]      # swap mounts
	tanks[mount]["fuel"] = fuel
	_fix_tanks()
	_note("EQUIP", "tank %d fuel: %s" % [mount + 1, fuel if fuel != "" else "(empty)"])
	_commit()


func buy_or_select_armor(id: String) -> bool:
	if not owned_armors.has(id):
		if not pay({"cash": int(ItemDB.ARMORS[id]["cost"])}, "armor"):
			return false
		owned_armors.append(id)
	armor_id = id
	_note("EQUIP", "armor " + id)
	_commit()
	return true


# ======================================================================= v0.4: lanes and crafting
## v0.9.88 (Recipe Survey D5): every lane of every slot is known from the start, in old saves too (a lane was
## learned by scrapping a dropped part of it, and no part drops now).
func _starter_lanes() -> Array:
	var out := []
	for slot in ItemDB.SLOTS:
		for lane in ItemDB.lanes_for_slot(slot):
			out.append(lane)
	return out


## The highest tier you can craft: it follows your best threat like salvage does (v0.9.28: and one
## past it, T5 at best threat TIER_UNLOCK[5], which salvage never rolls).
func max_craft_tier() -> int:
	return Balance.tier_for_threat(float(stats.get("best_threat", 0)))


func can_craft_lane(lane: String, tier: int) -> bool:
	return lane_blueprints.has(lane) and tier <= max_craft_tier() and ItemDB.PARTS.has(ItemDB.lane_part(lane, tier))


func craft_lane(lane: String, tier: int) -> Dictionary:
	if not can_craft_lane(lane, tier):
		return {}
	return craft(ItemDB.lane_part(lane, tier))


## Re-forging (decision 5): the same part in another lane of its slot, keeping
## its tier, quality, affixes and behavior, for twice the tier's material cost.
func reforge_cost(it: Dictionary) -> Dictionary:
	var slot := item_slot(it)
	var amount := int(ItemDB.TIER_MATERIAL_COST[clampi(item_tier(it), 0, TierTable.TOP)]) * 2
	return {ItemDB.SLOT_MATERIAL.get(slot, "scrap"): amount, "cash": int(float(part_stats(it).get("cost", 100)) * 0.25)}


func can_reforge(it: Dictionary, lane: String) -> bool:
	if it.is_empty() or ItemDB.part_def(it["base"]).has("keystone") or is_exotic(it):
		return false
	var a: Dictionary = ItemDB.ARCHETYPES.get(lane, {})
	return not a.is_empty() and a["slot"] == item_slot(it) and lane != item_lane(it) and lane_blueprints.has(lane) and item_tier(it) >= 1


func reforge(uid: int, lane: String) -> bool:
	var it := find_item(uid)
	if not can_reforge(it, lane) or part_out(uid) or not pay(reforge_cost(it), "refine: re-forge"):
		return false
	if ItemDB.part_def(it["base"]).has("set"):
		it["free_lane"] = lane                  # v0.9.34: the bonus counts the piece; the lane is yours
	else:
		it["base"] = ItemDB.lane_part(lane, item_tier(it))
	_fix_tanks()
	var wearer := crew_of(uid)                 # v0.7.0: a re-forged chassis can change a cat's mounts too
	if not wearer.is_empty():
		_fix_crew_tanks(wearer)
	_note("REFINE", "reforge to %s -> %s" % [lane, DebugLog.item(it)])
	_commit()
	return true


# ======================================================================= v0.4: the reroll ladder (v0.9.7: the Library is gone)
## Rising prices, capped (decision 13): +30% per attempt at a step on one part, up to 200% of the first.
func _escalation(it: Dictionary, key: String) -> float:
	var n := int(it.get("rerolls", {}).get(key, 0))
	return minf(Balance.REROLL_COST_CAP, pow(Balance.REROLL_COST_GROWTH, n))


func _bump(it: Dictionary, key: String) -> void:
	if not it.has("rerolls"):
		it["rerolls"] = {}
	it["rerolls"][key] = int(it["rerolls"].get(key, 0)) + 1


## Which rung an affix sits on: the first affix you ever reroll on a part is
## rung 0 (Sprinkles only), the second rung 1 (+ materials), the third rung 2 (+ Shards).
func affix_rung(it: Dictionary, index: int) -> int:
	var touched: Array = it.get("touched", [])
	var at := touched.find(index)
	return at if at >= 0 else touched.size()


func _scaled(cost: Dictionary, mult: float) -> Dictionary:
	var out := {}
	for k in cost:
		out[k] = int(ceil(float(cost[k]) * mult))
	return out


func reroll_affix_cost(it: Dictionary, index: int) -> Dictionary:
	var part_cost := float(part_stats(it).get("cost", 100))
	var tm := int(ItemDB.TIER_MATERIAL_COST[clampi(item_tier(it), 0, TierTable.TOP)])
	var mat: String = ItemDB.SLOT_MATERIAL.get(item_slot(it), "scrap")
	var rung := affix_rung(it, index)
	var c := {"cash": int(maxf(20.0, part_cost * 0.5))}
	if rung >= 1:
		c[mat] = maxi(5, tm * 10)
	if rung >= 2:
		c["favor"] = maxi(3, tm * 3)         # v0.9.26: favor with the parked faction (it was Shards)
	return _scaled(c, _escalation(it, "r%d" % index))


func _mark_touched(it: Dictionary, index: int) -> void:
	if not it.has("touched"):
		it["touched"] = []
	if not it["touched"].has(index):
		it["touched"].append(index)


## Reroll one affix (decision 12): the others stay.
func reroll_affix(uid: int, index: int) -> bool:
	var it := find_item(uid)
	if it.is_empty() or part_out(uid) or index < 0 or index >= it["affixes"].size():
		return false
	var cost := reroll_affix_cost(it, index)
	if not pay(cost, "refine: reroll affix"):
		return false
	_apply_affix_reroll(it, index)
	_bump(it, "r%d" % index)
	_note("REFINE", "reroll affix %d -> %s" % [index, DebugLog.item(it)])
	_commit()
	return true


func _apply_affix_reroll(it: Dictionary, index: int) -> void:
	var keep := []
	for i in it["affixes"].size():
		if i != index:
			keep.append(it["affixes"][i]["id"])
	var fresh := _roll_one_affix(int(it["quality"]), keep)
	if not fresh.is_empty():
		if is_great(it, index):
			it.erase("great")                   # v0.9.34: a greater roll doesn't survive a reroll
		it["affixes"][index] = fresh
	_mark_touched(it, index)


# ----------------------------------------------------------------------- v0.9.14: favor re-rolls
## The faction whose favor pays for a re-roll: the one whose turf the truck is parked on ("" if none).
func favor_reroll_faction() -> String:
	return Market.faction_of_dest(parked)


## FAVOR_REROLL_BASE x (1 + tier) favor for an affix, twice that for the behavior. Flat: no escalation.
func favor_reroll_cost(it: Dictionary, behavior := false) -> Dictionary:
	var n := Balance.FAVOR_REROLL_BASE * (1 + clampi(item_tier(it), 0, TierTable.TOP)) * (2 if behavior else 1)
	return {"favor": n}


func can_favor_reroll(it: Dictionary, behavior := false) -> bool:
	var f := favor_reroll_faction()
	return f != "" and not it.is_empty() and float(favor.get(f, 0.0)) >= float(favor_reroll_cost(it, behavior)["favor"]) and (can_mutate(it) if behavior else not it.get("affixes", []).is_empty())


func _pay_favor(f: String, n: int, why: String) -> bool:
	if f == "" or float(favor.get(f, 0.0)) < float(n):
		return false
	favor[f] = float(favor[f]) - float(n)
	book("favor", -float(n), why)
	return true


func favor_reroll_affix(uid: int, index: int) -> bool:
	var it := find_item(uid)
	if it.is_empty() or part_out(uid) or index < 0 or index >= it["affixes"].size() or not can_favor_reroll(it):
		return false
	var f := favor_reroll_faction()
	if not _pay_favor(f, int(favor_reroll_cost(it)["favor"]), "favor re-rolls"):
		return false
	_apply_affix_reroll(it, index)
	_note("REFINE", "favor reroll affix %d (%s) -> %s" % [index, f, DebugLog.item(it)])
	_commit()
	return true


## v0.9.88: favor pays in place of the Chemicals; the mutation chosen still asks for its mutant material.
func favor_mutate(uid: int, behavior := "") -> bool:
	var it := find_item(uid)
	if it.is_empty() or part_out(uid) or not can_favor_reroll(it, true):
		return false
	if behavior == "":
		var pool := {}
		for id in mutations_for(it):
			if can_afford(RecipeDB.mutation_cost(id)):
				pool[id] = float(ItemDB.BEHAVIORS[id]["weight"])
		behavior = _weighted_pick(pool)
	if not mutations_for(it).has(behavior) or not can_afford(RecipeDB.mutation_cost(behavior)):
		return false
	var f := favor_reroll_faction()
	if not _pay_favor(f, int(favor_reroll_cost(it, true)["favor"]), "favor re-rolls"):
		return false
	pay(RecipeDB.mutation_cost(behavior), "refine: mutate")
	it["behavior"] = behavior
	_note("REFINE", "favor mutate (%s) -> %s" % [f, DebugLog.item(it)])
	_commit()
	return true


func _roll_one_affix(quality: int, exclude: Array) -> Dictionary:
	var qd: Dictionary = ItemDB.QUALITIES[clampi(quality, 0, 4)]
	var pool := {}
	for id in ItemDB.AFFIXES:
		var ad: Dictionary = ItemDB.AFFIXES[id]
		if int(ad["min_quality"]) <= quality and float(ad["weight"]) > 0.0 and not exclude.has(id):
			pool[id] = float(ad["weight"])
	var id := _weighted_pick(pool)
	if id == "":
		return {}
	var t := lerpf(calibration_floor(), 1.0, rng.randf())
	return {"id": id, "value": snappedf(lerpf(ItemDB.affix_worst(id), ItemDB.affix_best(id), t) * float(qd["power"]), 0.01)}


## The top of an affix's range on a part of this quality (the strong end times the quality's power).
func affix_cap_for(affix_id: String, quality: int) -> float:
	return ItemDB.affix_best(affix_id) * float(ItemDB.QUALITIES[clampi(quality, 0, 4)]["power"])


func affix_cap(it: Dictionary, index: int) -> float:
	var id := String(it["affixes"][index]["id"])
	return affix_cap_for(id, int(it["quality"])) * (Balance.GREAT_MULT if String(it.get("great", "")) == id else 1.0)


## v0.9.34: a greater roll. One affix of a salvaged part sits at GREAT_MULT of its top roll. It only drops:
## nothing at the Workbench makes one, and rerolling that affix loses it.
func is_great(it: Dictionary, index: int) -> bool:
	return index >= 0 and index < it.get("affixes", []).size() and String(it.get("great", "")) == String(it["affixes"][index]["id"])


func _maybe_great(it: Dictionary) -> void:
	var p := ItemDB.part_def(it.get("base", ""))
	if it.get("affixes", []).is_empty() or p.has("keystone") or p.has("exotic") or rng.randf() >= Balance.GREAT_CHANCE:
		return
	var i := rng.randi_range(0, it["affixes"].size() - 1)
	it["great"] = String(it["affixes"][i]["id"])
	it["affixes"][i]["value"] = snappedf(affix_cap(it, i), 0.001)


## Optimize: raise an affix by 10% of its range toward the top, paid in the slot's material.
func optimize_cost(it: Dictionary, index: int) -> Dictionary:
	var tm := int(ItemDB.TIER_MATERIAL_COST[clampi(item_tier(it), 0, TierTable.TOP)])
	var mat: String = ItemDB.SLOT_MATERIAL.get(item_slot(it), "scrap")
	return _scaled({mat: maxi(3, tm * 5)}, _escalation(it, "o%d" % index))


func can_optimize(it: Dictionary, index: int) -> bool:
	if it.is_empty() or index < 0 or index >= it["affixes"].size():
		return false
	var cap := affix_cap(it, index)
	var v := float(it["affixes"][index]["value"])
	return (cap >= 0.0 and v < cap - 0.0001) or (cap < 0.0 and v > cap + 0.0001)


func optimize(uid: int, index: int) -> bool:
	var it := find_item(uid)
	if not can_optimize(it, index) or part_out(uid) or not pay(optimize_cost(it, index), "refine: optimize"):
		return false
	var a: Dictionary = it["affixes"][index]
	var power := float(ItemDB.QUALITIES[clampi(int(it["quality"]), 0, 4)]["power"])
	var step := (ItemDB.affix_best(a["id"]) - ItemDB.affix_worst(a["id"])) * power * optimize_step_frac()
	var cap := affix_cap(it, index)
	var v := float(a["value"]) + step
	var past := v >= cap - 0.0005 if step >= 0.0 else v <= cap + 0.0005
	a["value"] = cap if past else snappedf(v, 0.001)
	_bump(it, "o%d" % index)
	_note("REFINE", "optimize affix %d -> %s" % [index, DebugLog.item(it)])
	_commit()
	return true


## Mutate: reroll the behavior (or add one at Mutated quality and up), paid with Mutagen.
## v0.9.88: you choose the mutation, and it asks for its mutant material (RecipeDB.MUTATION of it) besides.
func mutate_cost(it: Dictionary, behavior := "") -> Dictionary:
	var c := reroll_affix_cost(it, 99)
	c.erase("favor")
	var t := item_tier(it)
	c["chem"] = float(c.get("chem", 0.0)) + float((1 if t <= 2 else (2 if t == 3 else 4)) * Balance.MUTAGEN_CHEM)     # v0.9.26: Chemicals, not Mutagen
	c = _scaled(c, _escalation(it, "m"))
	if behavior != "":
		_add_cost(c, RecipeDB.mutation_cost(behavior))
	return c


## The mutations a part can take: every one but the one it has.
func mutations_for(it: Dictionary) -> Array:
	var out := []
	if not can_mutate(it):
		return out
	for id in ItemDB.BEHAVIORS:
		if float(ItemDB.BEHAVIORS[id]["weight"]) > 0.0 and id != String(it.get("behavior", "")):
			out.append(id)
	return out


## v0.9.24: one behavior layer. Any part (T1 up) has one behavior slot, empty on drop unless a Mutated or
## Malevolent part rolled one; MUTATE fills or changes it for Chemicals.
## v0.9.54: exotics too. A crafted exotic could already roll a behavior, and a worn one's counted, but
## Refine refused to add or change it.
func can_mutate(it: Dictionary) -> bool:
	return not it.is_empty() and item_tier(it) >= 1 and not ItemDB.BEHAVIORS.is_empty()


## v0.9.88: `behavior` is the mutation chosen. With none named (an old caller), it is drawn as before from the
## ones whose material the truck can pay for.
func mutate(uid: int, behavior := "") -> bool:
	var it := find_item(uid)
	if not can_mutate(it) or part_out(uid):
		return false
	if behavior == "":
		var pool := {}
		for id in mutations_for(it):
			if can_afford(mutate_cost(it, id)):
				pool[id] = float(ItemDB.BEHAVIORS[id]["weight"])
		behavior = _weighted_pick(pool)
	if not mutations_for(it).has(behavior) or not pay(mutate_cost(it, behavior), "refine: mutate"):
		return false
	it["behavior"] = behavior
	_bump(it, "m")
	_note("REFINE", "mutate -> " + DebugLog.item(it))
	_commit()
	return true


func _apply_mutation(it: Dictionary) -> void:
	var pool := {}
	for id in ItemDB.BEHAVIORS:
		var bd: Dictionary = ItemDB.BEHAVIORS[id]
		if float(bd["weight"]) > 0.0 and id != it.get("behavior", ""):     # (v0.9.24: every behavior, whatever the rarity)
			pool[id] = float(bd["weight"])
	var b := _weighted_pick(pool)
	if b != "":
		it["behavior"] = b


# ======================================================================= v0.4: keystones, targeted loot
## Share of the usual gear drops still rolled at this threat (1.0 up to GEAR_TAPER_FROM).
func gear_taper(threat: float) -> float:
	return pow(Balance.GEAR_TAPER_PER_LEVEL, maxf(0.0, threat - Balance.GEAR_TAPER_FROM))


## v0.9.21: the keystones you own (in the stash, worn or on a cat), by keystone id.
func owned_keystones() -> Dictionary:
	var out := {}
	for it in stash:
		var kid := String(ItemDB.part_def(String(it.get("base", ""))).get("keystone", ""))
		if kid != "":
			out[kid] = true
	return out


## v0.9.21: unowned = true picks only among keystones you don't own yet ({} when you own them all).
func random_keystone(threat_level: int, unowned := false) -> Dictionary:
	var w := {}
	var have := owned_keystones() if unowned else {}
	for id in ItemDB.KEYSTONES:
		var k: Dictionary = ItemDB.KEYSTONES[id]
		if int(k["min_threat"]) <= threat_level and float(k["weight"]) > 0.0 and not have.has(id):
			w[id] = float(k["weight"])
	var id := _weighted_pick(w)
	if id == "":
		return {}
	# v0.6.2 fix: keystones (from threat 15) obey the Malevolent cap like other salvage
	var it := roll_part("key_" + id, threat_level * Balance.SALVAGE_QUALITY_PER_THREAT + 2.0, salvage_max_quality(threat_level))
	it["found"] = true
	return it


func day_index() -> int:
	return int((Time.get_unix_time_from_system() + time_offset) / 86400.0)


func week_index() -> int:
	return int((Time.get_unix_time_from_system() + time_offset) / 604800.0)


# ======================================================================= v0.4: loadouts and build codes
func _clean_loadout(l: Dictionary) -> Dictionary:
	var parts := {}
	var raw_parts: Dictionary = l.get("parts", {})
	for slot in ItemDB.SLOTS:
		if raw_parts.has(slot):
			parts[slot] = int(raw_parts[slot])
	var tk := []
	for t in l.get("tanks", []):
		if t is Dictionary:
			tk.append({"fuel": str(t.get("fuel", ""))})
	var out := {"name": str(l.get("name", "Loadout")), "note": str(l.get("note", "")), "parts": parts,
			"armor": str(l.get("armor", ItemDB.STARTER_ARMOR)), "tanks": tk}
	var lo = l.get("order", null)                # v0.8.8: an order's loadout
	if lo is Dictionary and String(lo.get("ad", "")) != "":
		out["order"] = {"ad": String(lo["ad"]), "for": int(lo.get("for", 0))}
	return out


func _snapshot(name: String, note := "") -> Dictionary:
	var tk := []
	for t in tanks:
		tk.append({"fuel": t["fuel"]})
	return {"name": name, "note": note, "parts": equipped.duplicate(), "armor": armor_id, "tanks": tk}


## Save the gun as it is now as a new named loadout. No cap on how many.
func save_loadout(name: String, note := "") -> int:
	var nm := name.strip_edges() if name.strip_edges() != "" else "Loadout %d" % (loadouts.size() + 1)
	loadouts.append(_snapshot(nm, note))
	_note("LOADOUT", "saved \"%s\"" % name)
	_commit()
	return loadouts.size() - 1


func overwrite_loadout(i: int) -> void:
	if i >= 0 and i < loadouts.size():
		loadouts[i] = _snapshot(loadouts[i]["name"], loadouts[i]["note"])
		_commit()


func rename_loadout(i: int, name: String) -> void:
	if i >= 0 and i < loadouts.size() and name.strip_edges() != "":
		loadouts[i]["name"] = name.strip_edges()
		_commit()


func set_loadout_note(i: int, note: String) -> void:
	if i >= 0 and i < loadouts.size():
		loadouts[i]["note"] = note
		_commit()


func duplicate_loadout(i: int) -> int:
	if i < 0 or i >= loadouts.size():
		return -1
	var c: Dictionary = loadouts[i].duplicate(true)
	c["name"] = String(c["name"]) + " (copy)"
	loadouts.insert(i + 1, c)
	_commit()
	return i + 1


func move_loadout(i: int, step: int) -> int:
	var j := i + step
	if i < 0 or i >= loadouts.size() or j < 0 or j >= loadouts.size():
		return i
	var tmp = loadouts[i]
	loadouts[i] = loadouts[j]
	loadouts[j] = tmp
	_commit()
	return j


func delete_loadout(i: int) -> void:
	if i >= 0 and i < loadouts.size():
		var lo = loadouts[i].get("order", null)
		if lo is Dictionary:                     # v0.8.8: the order keeps no loadout from now on
			for o in orders():
				if String(o["ad"]) == String(lo["ad"]) and int(o["for"]) == int(lo["for"]):
					o["loadout_off"] = true
		loadouts.remove_at(i)
		_note("LOADOUT", "deleted #%d" % i)
		_commit()


## Slots whose saved part no longer exists (scrapped or never owned).
func loadout_missing(i: int) -> Array:
	var out := []
	if i < 0 or i >= loadouts.size():
		return out
	for slot in loadouts[i]["parts"]:
		if find_item(int(loadouts[i]["parts"][slot])).is_empty():
			out.append(slot)
	return out


## Put a saved loadout on the gun. Missing parts keep whatever is equipped now.
func apply_loadout(i: int) -> Array:
	if i < 0 or i >= loadouts.size():
		return []
	var l: Dictionary = loadouts[i]
	var missing := []
	for slot in l["parts"]:
		var uid := int(l["parts"][slot])
		# v0.7.0: a part out on an expedition stays with the cat (a cat at home hands it over)
		if find_item(uid).is_empty() or not _take_from_crew(uid):
			missing.append(slot)
		else:
			equipped[slot] = uid
	if owned_armors.has(l["armor"]):
		armor_id = l["armor"]
	var tk := []
	for t in l["tanks"]:
		tk.append({"fuel": t["fuel"]})
	tanks = tk
	_fix_tanks()
	_note("LOADOUT", "applied #%d, missing %s" % [i, str(missing)])
	_commit()
	return missing


func in_loadout(uid: int) -> bool:
	for l in loadouts:
		for slot in l["parts"]:
			if int(l["parts"][slot]) == uid:
				return true
	return false


## "Lancer, Thermite + Ion": the build its lanes lean toward, and its fuels.
func loadout_tag(l: Dictionary) -> String:
	var votes := {}
	for slot in l.get("parts", {}):
		var it := find_item(int(l["parts"][slot]))
		var arch := item_archetype(it)
		for b in arch.get("feeds", []):
			votes[b] = int(votes.get(b, 0)) + 1
		var sid := item_set(it)
		if sid != "" and String(SetDB.SETS.get(sid, {}).get("build", "")) != "":
			var sb: String = SetDB.SETS[sid]["build"]
			votes[sb] = int(votes.get(sb, 0)) + 2
	var best := ""
	for b in votes:
		if best == "" or int(votes[b]) > int(votes[best]):
			best = b
	var fuels := []
	for t in l.get("tanks", []):
		if FuelDB.FUELS.has(t["fuel"]):
			fuels.append(String(FuelDB.FUELS[t["fuel"]]["name"]).split(" ")[-1])
	return "%s%s" % [best if best != "" else "Mixed", (", " + " + ".join(fuels)) if not fuels.is_empty() else ""]


func _item_code(it: Dictionary) -> Array:
	if it.is_empty():
		return []
	var aff := []
	for a in it.get("affixes", []):
		aff.append([a["id"], float(a["value"])])
	return [it["base"], item_lane(it), item_tier(it), int(it["quality"]), aff, String(it.get("behavior", ""))]


## A loadout (or the gun as it is) as a short text code players can share.
func build_code(l: Dictionary = {}) -> String:
	var src := l if not l.is_empty() else _snapshot("")
	var parts := {}
	for slot in src["parts"]:
		parts[slot] = _item_code(find_item(int(src["parts"][slot])))
	var tk := []
	for t in src["tanks"]:
		tk.append([t["fuel"], []])                          # (v0.9.7: no tank mods; the empty slot keeps old codes readable)
	var data := {"v": 4, "p": parts, "t": tk, "a": src["armor"]}
	return "MMM4:" + Marshalls.utf8_to_base64(JSON.stringify(data))


func parse_code(code: String) -> Dictionary:
	var c := code.strip_edges()
	if not c.begins_with("MMM4:"):
		return {}
	var b64 := c.substr(5)
	var re := RegEx.create_from_string("^[A-Za-z0-9+/]+={0,2}$")
	if b64.length() % 4 != 0 or re.search(b64) == null:      # pasted junk: no engine errors, just no code
		return {}
	var j := JSON.new()
	if j.parse(Marshalls.base64_to_utf8(b64)) != OK:
		return {}
	var d = j.data
	if typeof(d) != TYPE_DICTIONARY or int(d.get("v", 0)) != 4 or typeof(d.get("p")) != TYPE_DICTIONARY:
		return {}
	return d


## A build code as a wishlist: per slot, what it asks for and the best part you own that matches.
func wishlist(code: String) -> Array:
	var d := parse_code(code)
	var out := []
	if d.is_empty():
		return out
	for slot in ItemDB.SLOTS:
		var raw = d["p"].get(slot, [])
		if typeof(raw) != TYPE_ARRAY or raw.size() < 6 or typeof(raw[4]) != TYPE_ARRAY:
			continue
		var want: Array = raw
		var p := ItemDB.part_def(String(want[0]))
		var lane := String(want[1])
		var tier := int(want[2])
		var best := {}
		for it in stash:
			if item_slot(it) != slot or item_lane(it) != lane:
				continue
			if item_tier(it) >= tier and (best.is_empty() or int(it["quality"]) > int(best["quality"])):
				best = it
		var want_name: String = p.get("name", want[0])
		if lane != "" and ItemDB.ARCHETYPES.has(lane):
			want_name = "%s (%s T%d)" % [want_name, ItemDB.ARCHETYPES[lane]["name"], tier]
		out.append({"slot": slot, "want": want_name, "quality": int(want[3]), "affixes": want[4], "have": best})
	return out


## Import a build code as a new loadout from the best matching parts you own.
func import_code(code: String, name := "") -> int:
	var rows := wishlist(code)
	if rows.is_empty():
		return -1
	var l := _snapshot(name if name != "" else "Imported build")
	for r in rows:
		if not r["have"].is_empty():
			l["parts"][r["slot"]] = int(r["have"]["uid"])
	var d := parse_code(code)
	var tk := []
	for t in d.get("t", []):
		if typeof(t) == TYPE_ARRAY and not t.is_empty():
			tk.append({"fuel": String(t[0]) if fuel_built(String(t[0])) else ""})
	if not tk.is_empty():
		l["tanks"] = tk
	l["note"] = "Imported. Missing: " + ", ".join(rows.filter(func(r): return r["have"].is_empty()).map(func(r): return r["want"]))
	loadouts.append(l)
	_note("LOADOUT", "imported a build code: " + code.left(80))
	_commit()
	return loadouts.size() - 1


# ======================================================================= v0.4: the weekly Gauntlet
## This week's seed, destination and three mutators: the same for every player.
func gauntlet_week() -> Dictionary:
	var wk := week_index()
	var g := RandomNumberGenerator.new()
	g.seed = absi(hash("meatmaster-gauntlet-%d" % wk))
	var dests := WorldDB.DESTINATIONS.keys()
	dests.sort()
	var dest: String = dests[g.randi_range(0, dests.size() - 1)]
	var ids := EndgameDB.MUTATORS.keys()
	ids.sort()
	var muts := []
	while muts.size() < mini(EndgameDB.GAUNTLET_MUTATORS, ids.size()):
		var id: String = ids[g.randi_range(0, ids.size() - 1)]
		if not muts.has(id):
			muts.append(id)
	return {"week": wk, "seed": g.randi(), "dest": dest, "mutators": muts}


func can_run_gauntlet() -> bool:
	return int(stats.get("best_threat", 0)) >= EndgameDB.GAUNTLET_START_THREAT


func arm_gauntlet(on: bool) -> void:
	var was := gauntlet_armed
	gauntlet_armed = on and can_run_gauntlet()
	if gauntlet_armed:
		if not was:
			_dest_before_gauntlet = destination
		destination = gauntlet_week()["dest"]
	elif was:
		_leave_gauntlet()
	_note("GAUNTLET", "armed" if on else "disarmed")
	_commit()


## v0.6.2 fix: disarming (or finishing) the Gauntlet left you headed for its
## destination even when you hadn't unlocked it; go back to where you were.
func _leave_gauntlet() -> void:
	var back := _dest_before_gauntlet
	_dest_before_gauntlet = ""
	if back != "" and WorldDB.DESTINATIONS.has(back) and dest_unlocked(back):
		destination = back
	elif not dest_unlocked(destination):
		destination = "outskirts"


## Board rows for a week (and optionally one fuel), best first: deepest threat, then longest survival.
func board_rows(week: int, fuel := "") -> Array:
	var rows := board.filter(func(b): return int(b.get("week", -1)) == week and (fuel == "" or String(b.get("fuel", "")) == fuel))
	rows.sort_custom(func(a, b): return int(a["threat"]) > int(b["threat"]) if int(a["threat"]) != int(b["threat"]) else float(a["time"]) > float(b["time"]))
	return rows


func _submit_gauntlet(result: Dictionary) -> void:
	var units: Dictionary = result.get("fuel_units", {})
	var main := ""
	for f in units:
		if main == "" or int(units[f]) > int(units[main]):
			main = f
	board.append({"week": week_index(), "threat": int(result.get("threat", 0)), "time": float(result.get("time", 0.0)),
		"fuel": main, "code": String(result.get("loadout_code", "")), "date": Time.get_date_string_from_system(),
		"extracted": bool(result.get("extracted", false))})
	if board.size() > 500:
		board = board.slice(board.size() - 500)


# ======================================================================= text helpers
## v0.6.10: heat per unit scales with the gun's flow on a curve (Balance.HEAT_*), so a slow
## starter gun heats up too and a fast endgame gun doesn't melt in a second.
## v0.9.9: how long a tank holds the trigger from cold before the lockout: up to 80% heat at its flow,
## then the rest at the warning's flow (or Afterburner's), each at least the hold floor's rate.
static func hold_seconds(lo: Dictionary, tank := 0) -> float:
	var tanks: Array = lo.get("tanks", [])
	if tanks.is_empty():
		return Balance.HOLD_MAX_SECONDS
	var p: Dictionary = tanks[clampi(tank, 0, tanks.size() - 1)]
	var cap := float(lo["heat_cap"])
	var floor_rate := cap / Balance.HOLD_MAX_SECONDS
	var h := float(lo["flow"]) * float(p["heat"])
	var r1 := maxf(h, floor_rate)
	var r2 := maxf(h * Balance.HEAT_WARN_FLOW, floor_rate)
	return minf(Balance.HOLD_MAX_SECONDS, cap * Balance.HEAT_WARN / r1 + cap * (1.0 - Balance.HEAT_WARN) / r2)


## "9 S", or "6-15 S" when the tanks differ.
static func hold_text(lo: Dictionary) -> String:
	var lo_s := 999.0
	var hi_s := 0.0
	for i in lo.get("tanks", []).size():
		var t := hold_seconds(lo, i)
		lo_s = minf(lo_s, t)
		hi_s = maxf(hi_s, t)
	if hi_s <= 0.0:
		return "%d S" % int(Balance.HOLD_MAX_SECONDS)
	if hi_s - lo_s < 0.5:
		return "ABOUT %d S" % int(round(hi_s))
	return "%d-%d S" % [int(round(lo_s)), int(round(hi_s))]


## v0.9.9: the share of a fuel's heat that is left after its cuts: at least Balance.HEAT_CUT_FLOOR
## (heat cuts stack to at most 70% less), and never more than the uncut heat times any rise.
## v0.9.21: a total over its cap comes back at the cap, and the stat's name goes on the list.
static func _capped(v: float, cap: float, stat: String, into: Array) -> float:
	if v > cap:
		if not into.has(stat):
			into.append(stat)
		return cap
	return v


static func heat_factor(pct_sum: float, transform_mult := 1.0) -> float:
	var f := maxf(0.0, pct_sum) * transform_mult
	return maxf(Balance.HEAT_CUT_FLOOR, f) if f < 1.0 else f


static func heat_curve(flow: float) -> float:
	return Balance.HEAT_GAIN * pow(Balance.HEAT_FLOW_REF / maxf(1.0, flow), Balance.HEAT_FLOW_EXP)


func item_name(it: Dictionary) -> String:
	if it.is_empty():
		return "(none)"
	var t := temper_level(it)                     # v0.8.2: "Malevolent Firehose +3"
	return "%s %s%s" % [ItemDB.QUALITIES[it["quality"]]["name"], ItemDB.part_def(it["base"])["name"], (" +%d" % t) if t > 0 else ""]


## v0.6.8: the part's own name, without the quality word (list rows show quality on a second line).
func item_short_name(it: Dictionary) -> String:
	if it.is_empty():
		return "(none)"
	var t := temper_level(it)
	return String(ItemDB.part_def(it["base"])["name"]) + ((" +%d" % t) if t > 0 else "")


## v0.6.8: the colour a part's name is drawn in: teal for a set piece, else its tier's colour.
func item_color(it: Dictionary) -> Color:
	if it.is_empty():
		return UITheme.TEXT_DIM
	if is_exotic(it):
		return Color(ItemDB.EXOTIC_COLOR)
	if item_set(it) != "":
		return Color(ItemDB.SET_PIECE_COLOR)
	return ItemDB.tier_color(item_tier(it))


## v0.9.24: the half-step. A "+" part is ItemDB.PLUS_MULT over its tier; rarity no longer scales the
## main stat (it names how many affixes a part has).
func qmult(it: Dictionary) -> float:
	return ItemDB.half_step(item_slot(it), item_tier(it)) if bool(it.get("plus", false)) else 1.0


func item_plus(it: Dictionary) -> bool:
	return bool(it.get("plus", false))


## "T3" or "T3+" (T0 for a starter part).
func tier_text(it: Dictionary) -> String:
	return "T%d%s" % [item_tier(it), "+" if item_plus(it) else ""]


## Whether a part rolls the half-step: salvage by the run's threat (from PLUS_FROM levels past the tier's
## unlock, certain three levels later), crafting by the Workbench (25% at level 0, 85% at 8). T0 never.
func _roll_plus(tier: int, threat := -1.0) -> bool:
	if tier <= 0:
		return false
	var chance: float
	if threat >= 0.0:
		var from := float(Balance.TIER_UNLOCK[clampi(tier, 1, Balance.TIER_UNLOCK.size() - 1)] + ItemDB.PLUS_FROM)
		chance = clampf((threat - from) / 3.0, 0.0, 1.0)
	else:
		chance = clampf(0.25 + 0.075 * float(upgrades.get("workbench", 0)), 0.0, 1.0)
	return rng.randf() < chance


func item_primary(it: Dictionary) -> float:
	var p := part_stats(it)
	var slot: String = p["slot"]
	var stat: String = ItemDB.SLOT_STAT.get(slot, "")
	if stat == "mounts":
		return float(p["mounts"])
	return float(p.get(stat, 0.0)) * qmult(it) * temper_mult(it)


## The primary stat as it works on the gun: quality, then the lane's multiplier.
func item_primary_lane(it: Dictionary) -> float:
	return item_primary(it) * float(item_archetype(it).get("primary_mult", 1.0))


func item_primary_text(it: Dictionary) -> String:
	var p := part_stats(it)
	var arch := item_archetype(it)
	var v := item_primary_lane(it)
	match p["slot"]:
		"line": return "Flow %.1f units/s" % v
		"nozzle":
			var cone := float(p["cone"])
			var reach := v
			for l in arch.get("lines", []):
				if l["stat"] == "cone_pct":
					cone *= 1.0 + lane_amount(l, it)
				elif l["stat"] == "range_pct":
					reach *= 1.0 + lane_amount(l, it)
			var t := "Cone %d°  Range %d" % [int(clampf(cone, 4.0, 120.0)), int(reach)]
			if float(p.get("near_pct", 0.0)) > 0.0:
				t += ", +%d%% stack damage within %d" % [int(round(float(p["near_pct"]) * 100)), int(p.get("near_range", 0.0))]
			if float(p.get("heat_pct", 0.0)) < 0.0:
				t += ", %d%% heat" % int(round(float(p["heat_pct"]) * 100))
			return t
		"chassis":
			var m := int(arch.get("mounts_set", 0)) if int(arch.get("mounts_set", 0)) > 0 else int(p["mounts"])
			for l in arch.get("lines", []):
				if l["stat"] == "mounts_flat":
					m += int(l["amount"])
			m = mini(m, Balance.MAX_MOUNTS)
			return "%d tank mount%s, extra-tank penalty x%.2f" % [m, "" if m == 1 else "s", 2.0 - qmult(it)]
		"pump": return "Pressure +%d%% flow" % int(round(v * 100)) if v > 0.0001 else "No pressure (the lane's rule instead)"
		"igniter": return "+%d%% burn duration" % int(round(v * 100)) if v > 0.0001 else "No burn bonus (the lane's rule instead)"
		"filter": return "+%d%% stack damage" % int(round(v * 100)) if v > 0.0001 else "No stack damage bonus (the lane's rule instead)"
		"shroud":
			var cool := float(p["cool"])
			for l in arch.get("lines", []):
				if l["stat"] == "cool_pct":
					cool *= 1.0 + lane_amount(l, it)
			return "Heat capacity %d, cools %d/s" % [int(v), int(cool)]
	return ""


## Card lines for an item's lane or keystone, as BBCode: the lane and tier,
## then each stat line at this item's tier and quality (benefits green,
## drawbacks red), then the rule text.
func item_lane_lines(it: Dictionary) -> Array:
	var out := []
	var arch := item_archetype(it)
	if arch.is_empty():
		return out
	var is_key := ItemDB.part_def(it.get("base", "")).has("keystone")
	if is_exotic(it):
		var ex := ExoticDB.get_exotic(item_exotic(it))
		out.append("[color=#%s]EXOTIC%s · %s · %s[/color]" % [ItemDB.EXOTIC_COLOR, "", String(FuelDB.FUELS[ex["fuel"]]["name"]).to_upper(),
			String(ex["bonus"]["text"]).to_upper()])
	if is_key:
		out.append("[color=#ff5a2a]KEYSTONE: %s · %s[/color]" % [String(arch.get("name", "")).to_upper(), tier_text(it)])
		out.append("[color=#ffb43b]▲ %s[/color]" % String(arch.get("rule", "")).to_upper())
		if String(arch.get("cost_text", "")) != "":
			out.append("[color=#ff6a4a]▼ %s[/color]" % String(arch["cost_text"]).to_upper())
	else:
		out.append("[color=#ffd27a]%s LANE · %s[/color]" % [String(arch.get("name", "")).to_upper(), tier_text(it)])
	if not is_key:
		if String(arch.get("benefit", "")) != "":
			out.append("[color=#6fd06a]▲ %s[/color]" % String(arch["benefit"]).to_upper())
		if String(arch.get("drawback", "")) != "":
			out.append("[color=#ff6a4a]▼ %s[/color]" % String(arch["drawback"]).to_upper())
	var nums := []
	for l in arch.get("lines", []):
		var sd: Dictionary = ItemDB.STATS.get(l["stat"], {})
		if sd.is_empty():
			continue
		var amt := lane_amount(l, it)
		var txt: String = (sd["fmt"] % (int(round(amt * 100.0)) if sd["pct"] else (int(amt) if l["stat"] == "mounts_flat" else amt))).replace("+-", "-")
		nums.append("[color=#%s]%s[/color]" % ["6fd06a" if bool(l.get("benefit", false)) else "ff6a4a", txt.to_upper()])
	if not nums.is_empty():
		out.append("[color=#a8977c]THIS ONE:[/color] " + ", ".join(PackedStringArray(nums)))
	return out


func affix_text(a: Dictionary) -> String:
	var ad: Dictionary = ItemDB.AFFIXES[a["id"]]
	return ItemDB.affix_fmt(ad, float(a["value"]) * Balance.AFFIX_SCALE)


func cost_text(cost: Dictionary) -> String:
	var parts := []
	if cost.has("cash"):
		parts.append(UITheme.money(cost["cash"]))
	if cost.has("shards"):
		parts.append("%d FAVOR" % int(cost["shards"]))
	for m in WorldDB.MAT_ORDER:
		if cost.has(m) and int(cost[m]) > 0:
			parts.append("%d %s" % [int(cost[m]), m.to_upper()])
	if cost.has("mutagen"):
		parts.append("%d MUTAGEN" % int(cost["mutagen"]))
	for m in ExoticDB.MAT_ORDER:
		if cost.has(m) and int(cost[m]) > 0:
			parts.append("%d %s" % [int(cost[m]), String(ExoticDB.MATERIALS[m]["name"]).to_upper()])
	if cost.has("favor"):
		var ff := String(cost.get("favor_fac", ""))
		parts.append("%d FAVOR%s" % [int(cost["favor"]), (" (%s)" % String(WorldDB.FACTIONS[ff]["name"]).to_upper()) if ff != "" and WorldDB.FACTIONS.has(ff) else ""])
	if cost.has("flux"):
		parts.append("%d FLUX" % int(cost["flux"]))
	for k in cost:                                   # v0.9.88: named materials, the rarest first
		if k == RecipeDB.RARE and int(cost[k]) > 0:
			parts.append("%d %s" % [int(cost[k]), RecipeDB.RARE_NAME.to_upper()])
	for fam in ["tro", "plc", "mut"]:
		for k in cost:
			if String(k).begins_with(fam) and (RecipeDB.has(k) or RecipeDB.is_pool(k)) and int(cost[k]) > 0:
				parts.append("%d %s" % [int(cost[k]), RecipeDB.mat_name(k).to_upper()])
	return " + ".join(PackedStringArray(parts))


# ======================================================================= fuels / stills / facility
func fuel_built(fuel: String) -> bool:
	for p in plots:
		if p["fuel"] == fuel:
			return true
	return false


func plot_of_fuel(fuel: String) -> Dictionary:
	for p in plots:
		if p["fuel"] == fuel:
			return p
	return {}


func built_fuels() -> Array:
	var out := []
	for fid in FuelDB.ORDER:
		if fuel_built(fid):
			out.append(fid)
	return out


func expansion_cost() -> Dictionary:
	if expansions >= WorldDB.EXPANSIONS.size():
		return {}
	return Balance.scale_cash(WorldDB.EXPANSIONS[expansions]["cost"], Balance.STILL_COST_MULT)


func expand() -> bool:
	var c := expansion_cost()
	if c.is_empty() or not pay(c, "stills: expansion"):
		return false
	for i in WorldDB.EXPANSIONS[expansions]["plots"]:
		plots[i]["open"] = true
	expansions += 1
	notify.emit("Yard expanded: 2 new still plots", UITheme.GOOD)
	_note("BUILD", "expansion %d" % expansions)
	_commit()
	return true


func build_still_cost(fuel: String) -> Dictionary:
	return Balance.scale_cash(WorldDB.cost_at(FuelDB.FUELS[fuel]["build_cost"], 0), Balance.STILL_COST_MULT)


func build_still(plot_i: int, fuel: String) -> bool:
	var p: Dictionary = plots[plot_i]
	if not p["open"] or p["fuel"] != "" or fuel_built(fuel) or not still_blueprints.has(fuel):
		return false
	if not pay(build_still_cost(fuel), "stills: build"):
		return false
	p["fuel"] = fuel
	p["level"] = 1
	p["tank_level"] = 0
	p["attach"] = [null, null, null, null]
	notify.emit("%s built: %s unlocked" % [FuelDB.FUELS[fuel]["still"], FuelDB.FUELS[fuel]["name"]], UITheme.GOOD)
	_fix_tanks()
	_note("BUILD", "still %d: %s" % [plot_i, fuel])
	_commit()
	return true


func still_upgrade_cost(plot_i: int) -> Dictionary:
	var lvl := int(plots[plot_i]["level"])
	if lvl >= Balance.STILL_OVERCLOCK_FROM:
		var k := lvl - Balance.STILL_OVERCLOCK_FROM + 1
		return Balance.scale_cash({"cash": int(round(90000.0 * pow(1.65, k - 1))), "chem": 120 + 60 * k, "scrap": 60 * k}, Balance.STILL_COST_MULT)
	return Balance.scale_cash(WorldDB.cost_at(FuelDB.STILL_LEVEL_COST, lvl - 1), Balance.STILL_COST_MULT)


func upgrade_still(plot_i: int) -> bool:
	var p: Dictionary = plots[plot_i]
	if p["fuel"] == "" or int(p["level"]) >= Balance.STILL_MAX_LEVEL or not pay(still_upgrade_cost(plot_i), "stills: level"):
		return false
	p["level"] = int(p["level"]) + 1
	_note("BUILD", "still %d level %d" % [plot_i, int(plots[plot_i]["level"])])
	_commit()
	return true


func tank_upgrade_cost(plot_i: int) -> Dictionary:
	var tlvl := int(plots[plot_i]["tank_level"])
	if tlvl >= Balance.STILL_OVERCLOCK_FROM:
		var k := tlvl - Balance.STILL_OVERCLOCK_FROM + 1
		return Balance.scale_cash({"cash": int(round(75000.0 * pow(1.65, k - 1))), "scrap": 120 + 60 * k, "bits": 40 * k}, Balance.STILL_COST_MULT)
	return Balance.scale_cash(WorldDB.cost_at(FuelDB.TANK_LEVEL_COST, tlvl), Balance.STILL_COST_MULT)


func upgrade_tank(plot_i: int) -> bool:
	var p: Dictionary = plots[plot_i]
	if p["fuel"] == "" or int(p["tank_level"]) >= Balance.TANK_LEVEL_MAX or not pay(tank_upgrade_cost(plot_i), "stills: tank level"):
		return false
	p["tank_level"] = int(p["tank_level"]) + 1
	_note("BUILD", "still %d tank level %d" % [plot_i, int(plots[plot_i].get("tank_level", 0))])
	_commit()
	return true


func subslot_open(plot_i: int, sub: int) -> bool:
	return int(plots[plot_i]["level"]) >= sub + 1


func attachment_cost(att_id: String, level: int) -> Dictionary:
	return Balance.scale_cash(WorldDB.cost_at(FuelDB.ATTACHMENTS[att_id]["cost"], level), Balance.STILL_COST_MULT)


func set_attachment(plot_i: int, sub: int, att_id: String) -> bool:
	var p: Dictionary = plots[plot_i]
	if p["fuel"] == "" or not subslot_open(plot_i, sub):
		return false
	var att: Dictionary = FuelDB.ATTACHMENTS[att_id]
	if att["kind"] != FuelDB.SUBSLOT_KINDS[sub]:
		return false
	if not pay(attachment_cost(att_id, 0), "stills: attachments"):
		return false
	p["attach"][sub] = {"id": att_id, "lvl": 1}
	_note("BUILD", "still %d slot %d attachment %s" % [plot_i, sub, att_id])
	_commit()
	return true


func upgrade_attachment(plot_i: int, sub: int) -> bool:
	var a = plots[plot_i]["attach"][sub]
	if a == null or int(a["lvl"]) >= Balance.ATTACHMENT_MAX_LEVEL:
		return false
	if not pay(attachment_cost(a["id"], int(a["lvl"])), "stills: attachments"):
		return false
	a["lvl"] = int(a["lvl"]) + 1
	_note("BUILD", "still %d slot %d attachment up" % [plot_i, sub])
	_commit()
	return true


func upgrade_cost(id: String) -> Dictionary:
	var u: Dictionary = WorldDB.UPGRADES[id]
	var lvl := int(upgrades.get(id, 0))
	var b2 := int(u["max"]) + (WorldDB.BAND_LEVELS if u.has("band") else 0)
	if lvl >= b2 and int(u.get("deep", 0)) > 0:
		return Balance.scale_cash(WorldDB.deep_cost(id, lvl), Balance.UPGRADE_COST_MULT)
	if lvl >= int(u["max"]) and u.has("band"):
		return Balance.scale_cash(WorldDB.band_cost(id, lvl), Balance.UPGRADE_COST_MULT)
	return Balance.scale_cash(WorldDB.cost_at(u["cost"], lvl), Balance.UPGRADE_COST_MULT)


## v0.8.2: the top level, the second band included (Smoker, Counter, Kitchen, Shed, Pantry, the vats,
## Catnip and the Bigger Counter go ten levels past their old max at steep prices).
func upgrade_max(id: String) -> int:
	return WorldDB.upgrade_top(id)


func upgrade_maxed(id: String) -> bool:
	return int(upgrades[id]) >= upgrade_max(id)


## The Salvage Yard's output an hour of each material at a level (v0.8.2: its second band adds
## VAT_PER_BAND_LEVEL a level; v0.9.27: one yard for all three materials, where three vats were).
static func vat_rate(lvl: int) -> float:
	var m := int(WorldDB.UPGRADES["yard"]["max"])
	return Balance.VAT_PER_LEVEL_PER_HOUR * mini(lvl, m) + Balance.VAT_PER_BAND_LEVEL * maxi(0, lvl - m)


func buy_upgrade(id: String) -> bool:
	if upgrade_maxed(id) or not pay(upgrade_cost(id), "building: " + id):
		return false
	upgrades[id] = int(upgrades[id]) + 1
	_note("BUILD", "%s -> level %d" % [id, int(upgrades.get(id, 0))])
	_commit()
	return true


func buy_lure(id: String) -> bool:
	if not WorldDB.LURES.has(id) or (not lures_owned.has(id) and not lure_unlocked(id)):
		return false
	if lures_owned.has(id):
		active_lure = id if active_lure != id else ""
		_reroll_coming()                                   # v0.9.29: a lure changes who's coming
		_commit()
		return true
	if not pay(WorldDB.LURES[id]["cost"], "lures"):
		return false
	lures_owned.append(id)
	active_lure = id
	_reroll_coming()
	_commit()
	return true


## v0.9.29 (F2): the next CAT_COMING cats, rolled ahead. The counter shows them; a lure re-rolls them.
func _fill_coming() -> void:
	while cat_coming.size() < Balance.CAT_COMING:
		cat_coming.append(random_coat())


func _reroll_coming() -> void:
	cat_coming = []
	_fill_coming()


## The coat of the next cat to arrive (the first of cat_coming).
func next_coat() -> String:
	_fill_coming()
	return String(cat_coming[0])


# ======================================================================= loadout -> combat numbers
func _blank_mods() -> Dictionary:
	var m := {}
	for k in ItemDB.STATS:
		m[k] = 0.0
	return m


func compute_loadout() -> Dictionary:
	return compute_loadout_for(equipped, tanks, armor_id)


func compute_loadout_for(eq_map: Dictionary, tanks_arr: Array, arm_id: String) -> Dictionary:
	var g := _blank_mods()
	var fm := {}
	var fbeh := {}
	for fid in FuelDB.FUELS:
		fm[fid] = _blank_mods()
		fbeh[fid] = {}
	var beh := {}                     # mechanics every fuel gets (part behaviors, all-fuel sets)
	var behavior_ids := []
	var worn_key := ""
	var worn_keys: Array = []
	var worn_exo := ""
	var set_counts := {}
	var t5fx := {}                    # kind -> chance
	var set_tiers := {}               # set -> its worn pieces' tiers
	var set_line_factor := {}
	var parts := {}
	var lanes_on := {}                # slot -> [archetype or keystone entry, item]
	var marks_on := {}                # v0.9.88: the bosses whose marks are worn
	for slot in ItemDB.SLOTS:
		var it := find_item(int(eq_map.get(slot, 0)))
		parts[slot] = it
		if it.is_empty():
			continue
		var tm := temper_mult(it)
		for a in it.get("affixes", []):
			var ad: Dictionary = ItemDB.AFFIXES[a["id"]]
			var target: Dictionary = fm[ad["fuel"]] if ad.has("fuel") else g
			target[ad["stat"]] += float(a["value"]) * tm * Balance.AFFIX_SCALE
		var bid: String = it.get("behavior", "")
		if bid != "" and ItemDB.BEHAVIORS.has(bid):
			EffectMechanics.merge_max(beh, ItemDB.BEHAVIORS[bid]["mechanics"])
			behavior_ids.append(bid)
		var pdef := ItemDB.part_def(it.get("base", ""))      # v0.9.86: the score counts the keystone and the exotic worn
		if pdef.has("keystone"):
			worn_key = String(pdef["keystone"])
			worn_keys.append(worn_key)
		elif pdef.has("exotic"):
			worn_exo = String(it.get("base", ""))
		else:
			# v0.9.88: a boss's mark: the kit hits harder against its theme's pool (the same boss's counts once)
			var mk := String(it.get("bmark", ""))
			if mk != "" and not marks_on.has(mk) and RecipeDB.TROPHY.has(mk):
				marks_on[mk] = true
				var mb: Dictionary = RecipeDB.mark_bonus(mk)
				for pool in mb:
					g["mult_%s_pct" % pool] += float(mb[pool])
		var sid := item_set(it)
		if sid != "":
			set_counts[sid] = int(set_counts.get(sid, 0)) + 1
			if not set_tiers.has(sid):
				set_tiers[sid] = []
			set_tiers[sid].append(item_tier(it))
			if Balance.SET_FIVE <= 0:                               # (before the five-piece bonus: a chance for every T5 piece)
				if Balance.T5FX.has(sid) and item_tier(it) >= 5:
					t5fx[Balance.T5FX[sid]] = float(t5fx.get(Balance.T5FX[sid], 0.0)) + float(Balance.T5FX_KIND_CHANCE.get(Balance.T5FX[sid], Balance.T5FX_CHANCE))
		var arch := item_archetype(it)
		if not arch.is_empty():
			lanes_on[slot] = [arch, it]
	# set bonuses
	var set_lines := []
	var transforms := {}
	for sid in set_counts:
		if not SetDB.SETS.has(sid):
			continue
		var sd: Dictionary = SetDB.SETS[sid]
		var n: int = set_counts[sid]
		var fuel: String = sd["fuel"]
		var tl: Array = set_tiers.get(sid, [])
		tl.sort()
		tl.reverse()
		var top4: Array = tl.slice(0, 4)
		if not Balance.SET_TIER_LINES.is_empty() and not top4.is_empty():
			var f := 0.0
			for tv in top4:
				f += float(Balance.SET_TIER_LINES[clampi(int(tv), 0, Balance.SET_TIER_LINES.size() - 1)])
			set_line_factor[sid] = f / top4.size()
		# LAB (structure0940): the five-piece bonus. A set's T5 effect belongs to wearing five of its pieces;
		# each T5 piece among the five best adds a fifth of it (five T5 pieces: what six gave before).
		if Balance.SET_FIVE > 0 and n >= Balance.SET_FIVE:
			for tv5 in tl.slice(0, Balance.SET_FIVE):
				if Balance.T5FX.has(sid) and int(tv5) >= 5:
					t5fx[Balance.T5FX[sid]] = float(t5fx.get(Balance.T5FX[sid], 0.0)) + float(Balance.T5FX_KIND_CHANCE.get(Balance.T5FX[sid], Balance.T5FX_CHANCE)) * Balance.SET_FIVE_SCALE
		for tier in [2, 3, 4]:
			if n < tier:
				continue
			var b: Dictionary = sd["bonus"][tier]
			set_lines.append("%s (%d): %s" % [sd["name"], tier, b["text"]])
			var stat_target: Dictionary = g if fuel == "" else fm[fuel]
			for k in b["stats"]:
				var tgt: Dictionary = stat_target if bool(ItemDB.STATS.get(k, {}).get("per_fuel", true)) else g
				var sv := float(b["stats"][k])
				if k != "mounts_flat":
					sv *= Balance.SET_STAT_SCALE * set_line_factor.get(sid, 1.0)
				tgt[k] = float(tgt.get(k, 0.0)) + sv
			EffectMechanics.merge_max(beh if fuel == "" else fbeh[fuel], b["mechanics"])
			if b.has("transform"):
				transforms[fuel if fuel != "" else "all"] = b["transform"]
	# exotic parts reshape their fuel wherever it's loaded
	var exo_items := []
	for slot in parts:
		if is_exotic(parts[slot]) and exo_items.size() < Balance.EXOTIC_MAX:
			exo_items.append(parts[slot])
	var exotic_lines := []
	for xi in exo_items:
		var ex := ExoticDB.get_exotic(item_exotic(xi))
		if ex.is_empty():
			continue
		var xf: String = ex["fuel"]
		var xb: Dictionary = ex["bonus"]
		exotic_lines.append("%s: %s" % [ex["name"], xb["text"]])
		for k in xb["stats"]:
			var tgt: Dictionary = fm[xf] if bool(ItemDB.STATS.get(k, {}).get("per_fuel", true)) else g
			tgt[k] = float(tgt.get(k, 0.0)) + float(xb["stats"][k])
		EffectMechanics.merge_max(fbeh[xf], xb["mechanics"])
		if xb.has("transform"):
			transforms[xf] = xb["transform"]
	# archetype lanes and keystones: stat lines go to every fuel, mechanics to every tank
	var pmult := {}
	var lane_lines := []
	for slot in lanes_on:
		var arch: Dictionary = lanes_on[slot][0]
		var li: Dictionary = lanes_on[slot][1]
		pmult[slot] = float(arch.get("primary_mult", 1.0))
		for l in arch["lines"]:
			var amt := lane_amount(l, li)
			g[l["stat"]] = float(g.get(l["stat"], 0.0)) + amt
		EffectMechanics.merge_max(beh, arch["mechanics"])
		lane_lines.append(arch.get("name", ""))
	# v0.9.21: the Needless Complexity Emporium's lines, on top of everything (then the caps below)
	var capped := []
	if not legacy.is_empty():
		g["flow_pct"] += shop_bonus("flow")
		g["potency_pct"] += shop_bonus("potency")
		g["burn_pct"] += shop_bonus("burn")
		g["heat_pct"] -= shop_bonus("heat")
		g["cool_pct"] += shop_bonus("cool")
		g["heat_cap_pct"] += shop_bonus("cap")
		g["capacity_pct"] += shop_bonus("capacity")
		g["regen_pct"] += shop_bonus("regen")
		g["range_pct"] += shop_bonus("range")
		g["swap_pct"] -= shop_bonus("swap")
	# v0.9.21: hard caps on the all-fuel totals (the per-fuel sums are capped where they're summed, below)
	for pair in [["flow_pct", Balance.CAP_FLOW_PCT], ["potency_pct", Balance.CAP_POTENCY_PCT], ["burn_pct", Balance.CAP_BURN_PCT],
			["capacity_pct", Balance.CAP_CAPACITY_PCT], ["regen_pct", Balance.CAP_REGEN_PCT], ["heat_cap_pct", Balance.CAP_HEAT_CAP_PCT],
			["hot_pct", Balance.CAP_COND_PCT], ["far_pct", Balance.CAP_COND_PCT], ["elite_pct", Balance.CAP_COND_PCT], ["close_pct", Balance.CAP_COND_PCT]]:
		if float(g.get(pair[0], 0.0)) > float(pair[1]):
			g[pair[0]] = float(pair[1])
			capped.append(pair[0])
	if g["cool_pct"] + g["cooled_pct"] > Balance.CAP_COOL_PCT:
		g["cool_pct"] = Balance.CAP_COOL_PCT - g["cooled_pct"]
		capped.append("cool_pct")
	# parts
	var line: Dictionary = parts["line"]
	var nozzle: Dictionary = parts["nozzle"]
	var chassis: Dictionary = parts["chassis"]
	var s := {}
	var line_flow := item_primary(line) * float(pmult.get("line", 1.0)) if not line.is_empty() else 8.0
	var pressure := item_primary(parts["pump"]) * float(pmult.get("pump", 1.0)) if not parts["pump"].is_empty() else 0.0
	g["burn_pct"] += item_primary(parts["igniter"]) * float(pmult.get("igniter", 1.0)) if not parts["igniter"].is_empty() else 0.0
	g["potency_pct"] += item_primary(parts["filter"]) * float(pmult.get("filter", 1.0)) if not parts["filter"].is_empty() else 0.0
	var shroud: Dictionary = parts["shroud"]
	s["heat_cap"] = maxf(20.0, (item_primary(shroud) * float(pmult.get("shroud", 1.0)) if not shroud.is_empty() else 100.0) * (1.0 + g["heat_cap_pct"]))
	s["cool"] = maxf(1.0, (float(part_stats(shroud).get("cool", 25.0)) if not shroud.is_empty() else 25.0) * (1.0 + g["cool_pct"] + g["cooled_pct"]))
	var nd: Dictionary = part_stats(nozzle) if not nozzle.is_empty() else ItemDB.PARTS["nozzle_bell"]
	s["cone"] = clampf(float(nd["cone"]) * (1.0 + g["cone_pct"]), 4.0, Balance.CAP_CONE_DEG)
	if float(nd["cone"]) * (1.0 + g["cone_pct"]) > Balance.CAP_CONE_DEG:
		capped.append("cone_pct")
	var range_base := (item_primary(nozzle) * float(pmult.get("nozzle", 1.0)) if not nozzle.is_empty() else float(nd["range"]))
	s["range"] = maxf(80.0, range_base * minf(1.0 + g["range_pct"], Balance.CAP_RANGE_MULT))
	if 1.0 + g["range_pct"] > Balance.CAP_RANGE_MULT:
		capped.append("range_pct")
	# close-range bonus (Bloom lane, Pit Boss / Deep Fryer sets): the strongest source wins, per tank
	s["near_pct"] = maxf(float(nd.get("near_pct", 0.0)), float(beh.get("near_pct", 0.0)))
	s["near_range"] = maxf(float(nd.get("near_range", 0.0)), float(beh.get("near_range", 0.0)) if beh.has("near_pct") else 0.0)
	g["heat_pct"] += float(nd.get("heat_pct", 0.0))
	s["lanes"] = lane_lines
	s["parts"] = parts
	# tanks
	var mounted := []
	for t in tanks_arr:
		if t is Dictionary and String(t.get("fuel", "")) != "" and fuel_built(String(t["fuel"])):
			mounted.append(t)
	if mounted.is_empty():
		mounted = [{"fuel": "fuel_lard"}]
	var extra := mounted.size() - 1
	var chassis_q := qmult(chassis) if not chassis.is_empty() else 1.0
	var malus := clampf((Balance.EXTRA_TANK_FLOW_MALUS * mini(extra, 1) + Balance.EXTRA_TANK_FLOW_MALUS_3 * maxi(0, extra - 1)) * (2.0 - chassis_q), 0.0, 0.9)
	s["tank_malus"] = malus
	s["flow"] = maxf(1.0, line_flow * (1.0 + g["flow_pct"]) * (1.0 + pressure) * (1.0 - malus))
	s["base_flow"] = line_flow
	s["pressure"] = pressure
	# v0.9.7: the tank chassis (the rack) makes every tank bigger by its tier (tank mods are gone)
	var rack_cap := float(Balance.CHASSIS_CAPACITY[clampi(item_tier(chassis), 0, 5)]) * qmult(chassis) * temper_mult(chassis) if not chassis.is_empty() else 0.0
	s["rack_capacity"] = rack_cap
	var profiles := []
	var endless := false
	for t in mounted:
		var fid: String = t["fuel"]
		var fd: Dictionary = FuelDB.FUELS[fid]
		var f: Dictionary = fm[fid].duplicate()
		var plot := plot_of_fuel(fid)
		for a in plot.get("attach", []):
			if a == null:
				continue
			var ad: Dictionary = FuelDB.ATTACHMENTS[a["id"]]
			f[ad["stat"]] += float(ad["per_level"]) * int(a["lvl"])
		for k in f:            # make sure every stat a lane or set can touch exists for this tank
			if not g.has(k):
				g[k] = 0.0
		var trf: Dictionary = transforms.get(fid, {})
		var tr_all: Dictionary = transforms.get("all", {})
		var pb := beh.duplicate()
		EffectMechanics.merge_max(pb, fbeh[fid])
		EffectMechanics.merge_max(pb, fd.get("mechanics", {}))       # the fuel's own rule (such as aging)
		if pb.has("endless_burn"):
			endless = true
		var heat_mult := float(trf.get("heat_mult", 1.0)) * float(tr_all.get("heat_mult", 1.0))
		var still_level := int(plot.get("level", 1))
		if still_level > Balance.STILL_OVERCLOCK_FROM:
			var oc := float(still_level - Balance.STILL_OVERCLOCK_FROM)
			f["potency_pct"] = float(f.get("potency_pct", 0.0)) + oc * Balance.STILL_OVERCLOCK_POTENCY
			f["react_pct"] = float(f.get("react_pct", 0.0)) + oc * Balance.STILL_OVERCLOCK_REACT
		var cond_share := 1.0 / maxf(0.1, 1.0 + g["potency_pct"] + f["potency_pct"]) if Balance.COND_AFFIX_POOLED else 1.0
		var prof := {
			"fuel": fid,
			"name": trf.get("name", fd["name"]) if trf.get("name", "") != "" else fd["name"],
			"color": Color(trf.get("color", fd["color"])) if trf.get("color", "") != "" else Color(fd["color"]),
			"capacity": Balance.STILL_TANK_BASE * (1.0 + Balance.STILL_TANK_PER_LEVEL * int(plot.get("tank_level", 0)))
						* (1.0 + _capped(g["capacity_pct"] + f["capacity_pct"] + rack_cap, Balance.CAP_CAPACITY_PCT, "capacity_pct", capped)),
			"regen": maxf(0.0, (Balance.STILL_REGEN_BASE + Balance.STILL_REGEN_PER_LEVEL * (still_level - 1) + g["regen_flat"] + f["regen_flat"])
					* (1.0 + _capped(g["regen_pct"] + f["regen_pct"], Balance.CAP_REGEN_PCT, "regen_pct", capped))),
			"swap_time": maxf(Balance.SWAP_TIME_FLOOR, Balance.TANK_SWAP_TIME * maxf(0.05, 1.0 + g["swap_pct"] + f["swap_pct"])),
			"dmg": float(fd["dmg"]) * (1.0 + _capped(g["potency_pct"] + f["potency_pct"], Balance.CAP_POTENCY_PCT, "potency_pct", capped)),
			"burn": Balance.BASE_BURN_DURATION * float(fd["burn"]) * (1.0 + _capped(g["burn_pct"] + f["burn_pct"], Balance.CAP_BURN_PCT, "burn_pct", capped)),
			"mult_health": float(fd["mult_health"]) * maxf(0.0, 1.0 + g["mult_health_pct"] + f["mult_health_pct"]),
			"mult_shield": float(fd["mult_shield"]) * (1.0 + g["mult_shield_pct"] + f["mult_shield_pct"] + g["breaker_pct"] + f["breaker_pct"]),
			"mult_armor": float(fd["mult_armor"]) * (1.0 + g["mult_armor_pct"] + f["mult_armor_pct"] + g["breaker_pct"] + f["breaker_pct"]),
			"heat": float(fd["heat"]) * Balance.HEAT_PER_UNIT_SCALE * (1.0 + Balance.EXTRA_TANK_HEAT * extra)
					* heat_factor(1.0 + g["heat_pct"] + f["heat_pct"] - g["cooled_pct"], heat_mult) * heat_curve(s["flow"]),
			"hot_pct": _capped(g["hot_pct"] + f["hot_pct"], Balance.CAP_COND_PCT, "hot_pct", capped) * cond_share,
			"far_pct": _capped(g["far_pct"] + f["far_pct"], Balance.CAP_COND_PCT, "far_pct", capped) * cond_share,
			"elite_pct": _capped(g["elite_pct"] + f["elite_pct"], Balance.CAP_COND_PCT, "elite_pct", capped) * cond_share,
			"close_pct": _capped(g["close_pct"] + f["close_pct"], Balance.CAP_COND_PCT, "close_pct", capped) * cond_share,
			"behaviors": pb,
			"react": maxf(0.0, 1.0 + g["react_pct"] + f["react_pct"]),
			"transformed": not trf.is_empty() and trf.get("name", "") != "",
		}
		profiles.append(prof)
	s["tanks"] = profiles
	s["capped"] = capped
	s["bonus_hp"] = (int(round(shop_bonus("start_hp"))) if not legacy.is_empty() else 0) + int(upgrades.get("vitality", 0)) * Balance.VITALITY_HP_PER_LEVEL
	var valid_arm := arm_id if ItemDB.ARMORS.has(arm_id) else ItemDB.STARTER_ARMOR
	var armor: Dictionary = ItemDB.ARMORS[valid_arm]
	var plating := float(upgrades.get("plating", 0))
	s["armor_pool"] = minf(float(armor["pool"]), Balance.ARMOR_POOL_CAP) + plating * Balance.PLATING_POOL_PER_LEVEL
	s["armor_regen"] = minf(float(armor["regen"]), Balance.ARMOR_REGEN_CAP) + plating * Balance.PLATING_REGEN_PER_LEVEL
	s["set_counts"] = set_counts
	s["t5fx"] = t5fx
	s["set_lines"] = set_lines
	s["exotic_lines"] = exotic_lines
	s["behaviors"] = beh
	s["behavior_ids"] = behavior_ids
	s["keystone"] = worn_key
	s["keystones"] = worn_keys
	s["exotic"] = worn_exo
	s["hellmouth"] = endless
	var p0: Dictionary = profiles[0]
	s["peak_dps"] = s["flow"] * p0["burn"] * p0["dmg"] / Balance.TICK_INTERVAL
	return s


func extraction_time() -> float:
	return Balance.EXTRACTION_TIME * maxf(0.5, 1.0 - float(upgrades.get("winch", 0)) * Balance.WINCH_CUT_PER_LEVEL)


# ======================================================================= destinations
func dest_unlocked(id: String) -> bool:
	if id == "rust_flats" and one_off("rust") > 0:    # v0.9.21: the Emporium's one-off
		return true
	var u: Dictionary = WorldDB.DESTINATIONS[id]["unlock"]
	if u.has("threat") and int(stats["best_threat"]) < int(u["threat"]):
		return false
	if u.has("engine") and int(upgrades["engine"]) < int(u["engine"]):
		return false
	if u.has("rep"):
		var r: Array = u["rep"]
		if Market.rep_level(r[0]) < int(r[1]):
			return false
	return true


## v0.8.0: a faction you can sell to: one of its places is open (fifteen factions, most of them locked early).
func faction_open(fac: String) -> bool:
	for d in WorldDB.DEST_ORDER:
		if String(WorldDB.DESTINATIONS[d]["faction"]) == fac and dest_unlocked(d):
			return true
	return false


## v0.8.0: the factions you can sell to, in map order.
func open_factions() -> Array:
	return WorldDB.FACTION_ORDER.filter(func(f): return faction_open(f))


func unlock_text(id: String) -> String:
	var u: Dictionary = WorldDB.DESTINATIONS[id]["unlock"]
	if u.has("threat"):
		return "Reach threat %d anywhere" % int(u["threat"])
	if u.has("engine"):
		return "Truck engine level %d" % int(u["engine"])
	if u.has("rep"):
		return "%s reputation level %d" % [WorldDB.FACTIONS[u["rep"][0]]["name"], int(u["rep"][1])]
	return ""


## v0.9.11: the heat dial is gone (it got in the way of farming): every run plays as at the old dial 0.
## Kept for older callers (the lab, older tests): always 0, and setting it does nothing.
func dial(_dest: String) -> int:
	return 0


func set_dial(_dest: String, _v: int) -> void:
	pass


## v0.7.7: the highest START THREAT open at a destination: your best there minus the gap.
func start_dial_max(dest: String) -> int:
	return maxi(0, int(best_threat_at.get(dest, 0)) - int(Balance.START_THREAT_GAP))


## The threat a run here starts at (the dial, kept within what's open).
func start_threat(dest: String) -> int:
	return clampi(int(start_dial.get(dest, 0)), 0, start_dial_max(dest))


## v0.9.25: the Map offers a mutator a run once your best at the place reaches MUTATOR_PICK_FROM.
func mutator_offered(dest: String) -> bool:
	return int(best_threat_at.get(dest, 0)) >= Balance.MUTATOR_PICK_FROM


func set_run_mutator(id: String) -> void:
	run_mutator = id if EndgameDB.MUTATORS.has(id) else ""
	_note("MAP", "run mutator %s" % (run_mutator if run_mutator != "" else "none"))
	_commit()


func set_start_dial(dest: String, v: int) -> void:
	start_dial[dest] = clampi(v, 0, start_dial_max(dest))
	_note("MAP", "%s start threat %d" % [dest, int(start_dial[dest])])
	_commit()


func growth(dest: String, pool: String) -> float:
	var g := float(WorldDB.DESTINATIONS[dest]["growth"][pool])
	if Balance.DEST_GROWTH.has(dest) and Balance.DEST_GROWTH[dest].has(pool):
		g = float(Balance.DEST_GROWTH[dest][pool])
	return g + Balance.GROWTH_BONUS


func park(dest: String) -> void:
	if dest_unlocked(dest):
		parked = dest
		_note("MAP", "truck parked: " + dest)
		_commit()


func choose_destination(dest: String) -> void:
	if dest_unlocked(dest):
		destination = dest
		_note("MAP", "destination: " + dest)
		_commit()


# ======================================================================= meat + kitchen
func raw_count() -> int:
	return _count(raw_meat)


func sauced_count() -> int:
	return _count(sauced_meat)


func cooked_count() -> int:
	return _count(cooked_meat)


func smoker_count() -> int:
	return _count(smoker)


func _count(lots: Array) -> int:
	var n := 0
	for l in lots:
		n += int(l["qty"])
	return n


## v0.9.27: the Sauce Kitchen's levels 9 and 10 (its second band) raise the taste ceiling, as Flavor Overdrive did.
func taste_cap() -> int:
	return Balance.TASTE_CAP + clampi(int(upgrades["kitchen"]) - int(WorldDB.UPGRADES["kitchen"]["max"]), 0, Balance.KITCHEN_CAP_LEVELS)


## v0.9.27: every taste dial reaches 1 further for every 2 Sauce Kitchen levels, to 3 (the three taste buildings folded).
func dial_range(_taste_i: int) -> int:
	return clampi(floori(int(upgrades["kitchen"]) / 2.0), 0, Balance.KITCHEN_DIAL_MAX)


## v0.9.27: how much slower raw meat spoils for the Pantry (each of its first PANTRY_CHILL_LEVELS halves it).
func spoil_mult() -> float:
	return pow(Balance.FREEZER_DECAY_MULT, mini(int(upgrades["pantry"]), Balance.PANTRY_CHILL_LEVELS))


func pot_count() -> int:
	return 1 + floori(int(upgrades["kitchen"]) / 2.0)


func brew_time() -> float:
	return Balance.BREW_TIME / ((1.0 + 0.15 * int(upgrades["kitchen"])) * (1.0 + shop_bonus("pots")))   # v0.9.21: the Emporium


func recipe_taste(recipe: String, slot_ingredients: Array, dial_offsets: Array) -> Array:
	var base: Array = WorldDB.RECIPES[recipe]["base"]
	var t := [float(base[0]), float(base[1]), float(base[2])]
	for ing in slot_ingredients:
		if ing == "" or not WorldDB.INGREDIENTS.has(ing):
			continue
		var it: Array = WorldDB.INGREDIENTS[ing]["taste"]
		for i in 3:
			t[i] += float(it[i])
	var cap := float(taste_cap())
	for i in 3:
		var r := dial_range(i)
		var off := clampi(int(dial_offsets[i]) if i < dial_offsets.size() else 0, -r, r)
		t[i] = clampf(t[i] + off, 0.0, cap)
	return t


func can_brew(recipe: String, slot_ingredients: Array) -> bool:
	if pots.size() >= pot_count() or not recipes.has(recipe):
		return false
	var need := {}
	for ing in slot_ingredients:
		if ing != "":
			need[ing] = int(need.get(ing, 0)) + 1
	for ing in need:
		if int(ingredients.get(ing, 0)) < int(need[ing]):
			return false
	return true


func brew(recipe: String, slot_ingredients: Array, dial_offsets: Array) -> bool:
	if not _brew_at(recipe, slot_ingredients, dial_offsets, now()):
		return false
	_note("KITCHEN", "brew %s %s" % [recipe, str(slot_ingredients)])
	_commit()
	return true


## A brew starting at time `at` (the chef brews during offline catch-up too).
func _brew_at(recipe: String, slot_ingredients: Array, dial_offsets: Array, at: float) -> bool:
	if not can_brew(recipe, slot_ingredients):
		return false
	for ing in slot_ingredients:
		if ing != "":
			ingredients[ing] = int(ingredients[ing]) - 1
			book(ing, -1, "brewing")
	pots.append({"recipe": recipe, "taste": recipe_taste(recipe, slot_ingredients, dial_offsets),
				 "portions": Balance.BATCH_PORTIONS, "value_mult": float(WorldDB.RECIPES[recipe].get("value", 1.0)),
				 "end": at + brew_time()})
	return true


## Applies a ready sauce to raw meat, most valuable cuts first. Locks freshness.
## v0.9.85: what makes two sauced lots the same meat: the cut, what a cut of it is worth, and the sauce.
## (Their freshness may differ: a merged lot takes the cuts' average, which keeps what the lot sells for.)
func _sauced_key(l: Dictionary) -> String:
	return "%s|%.4f|%s|%.4f|%s|%s" % [String(l["cut"]), float(l["value"]), str(l.get("recipe", "")), float(l.get("value_mult", 1.0)), str(l.get("taste", [])),
		"o" if bool(l.get("over", false)) else ""]


## Sauced cuts go onto the lot of the same meat if there is one. Every batch of sauce used to make a lot of
## its own (60 cuts): a long career's pile was 260,000 cuts in 5,000 lots, and each time the smoker was
## loaded all of them were sorted, with the price worked out afresh for every comparison: 0.6 s a load, and
## 19 s of catching up after two hours away.
func _sauced_add(lot: Dictionary) -> void:
	var n := int(lot.get("qty", 0))
	if n <= 0:
		return
	for l in sauced_meat:
		if _sauced_same(l, lot):
			var have := int(l["qty"])
			l["fresh"] = (float(l.get("fresh", 1.0)) * have + float(lot.get("fresh", 1.0)) * n) / float(have + n)
			l["qty"] = have + n
			return
	sauced_meat.append(lot)


func _sauced_same(a: Dictionary, b: Dictionary) -> bool:
	return a["cut"] == b["cut"] and absf(float(a["value"]) - float(b["value"])) < 0.00005 and str(a.get("recipe", "")) == str(b.get("recipe", "")) \
		and absf(float(a.get("value_mult", 1.0)) - float(b.get("value_mult", 1.0))) < 0.00005 and a.get("taste", []) == b.get("taste", []) \
		and bool(a.get("over", false)) == bool(b.get("over", false))


func _sauced_merged(lots: Array) -> Array:
	var by := {}
	var out := []
	for l in lots:
		var n := int(l.get("qty", 0))
		if n <= 0:
			continue
		var key := _sauced_key(l)
		if by.has(key):
			var m: Dictionary = by[key]
			var have := int(m["qty"])
			m["fresh"] = (float(m.get("fresh", 1.0)) * have + float(l.get("fresh", 1.0)) * n) / float(have + n)
			m["qty"] = have + n
		else:
			by[key] = l
			out.append(l)
	return out


func apply_sauce(sauce_i: int) -> int:
	if sauce_i < 0 or sauce_i >= sauces.size():
		return 0
	var used := _apply_sauce(sauce_i)
	_note("KITCHEN", "sauced %d cuts" % used)
	_commit()
	return used


## (v0.9.10: skip the cuts in `hold`; with `only`, sauce just that cut, at most `most` of it.)
func _apply_sauce(sauce_i: int, hold := {}, only := "", most := -1) -> int:
	if sauce_i < 0 or sauce_i >= sauces.size():
		return 0
	var sauce: Dictionary = sauces[sauce_i]
	raw_meat.sort_custom(func(a, b): return float(a["value"]) * float(a["fresh"]) > float(b["value"]) * float(b["fresh"]))
	var used := 0
	var i := 0
	while sauce["portions"] > 0 and i < raw_meat.size() and (most < 0 or used < most):
		var lot: Dictionary = raw_meat[i]
		if hold.has(String(lot["cut"])) or (only != "" and String(lot["cut"]) != only):
			i += 1
			continue
		var n := mini(int(lot["qty"]), int(sauce["portions"]))
		if most >= 0:
			n = mini(n, most - used)
		_sauced_add({"cut": lot["cut"], "qty": n, "value": lot["value"], "fresh": lot["fresh"],
							"taste": sauce["taste"].duplicate(), "value_mult": sauce["value_mult"], "recipe": sauce["recipe"]})
		lot["qty"] = int(lot["qty"]) - n
		sauce["portions"] = int(sauce["portions"]) - n
		used += n
		if lot["qty"] <= 0:
			raw_meat.remove_at(i)
	if int(sauce["portions"]) <= 0:
		sauces.remove_at(sauce_i)
	return used


func shoggoth_value() -> int:
	var v := 0.0
	for l in raw_meat:
		v += float(l["value"]) * Balance.SHOGGOTH_MULT * int(l["qty"])
	return int(round(v))


func feed_shoggoth() -> int:
	var v := shoggoth_value()
	cash += v
	book("cash", v, "shoggoth")
	stats["shoggoth_cash"] = int(stats.get("shoggoth_cash", 0)) + v
	raw_meat.clear()
	_note("KITCHEN", "fed the shoggoth for %d" % v)
	_commit()
	return v


# ======================================================================= v0.7.8: exotic parts
const ECON_VER := 3                  # v0.9.10: cuts worth a tenth; v0.9.13: 1; v0.9.14: 0.3 (meat in an older save is rescaled on load)
const AFFIX_VER := 6                 # v0.9.34: five affixes' ranges halved (values halved on load)
# was 5:                 # v0.9.24: eight affixes, the half-step; v0.7.8: the five fuel-locked affixes became all-fuel; v0.8.9: three re-ranged (rescaled on load); v0.9.9: two merges
var _load_affix_ver := AFFIX_VER       # the save being loaded's affix version (sanitizing its parts)
var _exo_converted := {}               # v0.9.9: uid -> the old rank of an exotic converted as the save loaded
## v0.8.9 (the balance pass): the old [min, max] of the affixes whose range changed (Greasy down, Molten
## and Ionized up). A rolled value keeps its place in the range: a top roll stays a top roll.
const _AFFIX_V089 := {"greasy": [0.08, 0.2], "molten": [0.08, 0.2], "ionized": [0.08, 0.2]}


func _migrate_affixes_v089() -> void:
	for it in stash:
		var pw := float(ItemDB.QUALITIES[clampi(int(it.get("quality", 0)), 0, ItemDB.QUALITIES.size() - 1)]["power"])
		for a in it.get("affixes", []):
			var id := String(a.get("id", ""))
			if _AFFIX_V089.has(id) and ItemDB.AFFIXES.has(id) and pw > 0.0:
				a["value"] = snappedf(_affix_rerange(id, float(a["value"]) / pw) * pw, 0.001)


## A value of the old range at the same place in the new one.
func _affix_rerange(id: String, v: float) -> float:
	var o: Array = _AFFIX_V089[id]
	var t := clampf((v - float(o[0])) / (float(o[1]) - float(o[0])), 0.0, 1.0)
	return lerpf(float(ItemDB.AFFIXES[id]["min"]), float(ItemDB.AFFIXES[id]["max"]), t)


## v0.9.28 (E2): who sells you an exotic's blueprint: its own faction at the rank's level, else (at
## RIVAL_EXOTIC_MULT x the favor) its rival at level RIVAL_EXOTIC_LEVEL. "" when nobody does.
func exotic_seller(id: String) -> String:
	var ex := ExoticDB.get_exotic(id)
	if ex.is_empty():
		return ""
	var fac := String(ex["faction"])
	if Market.rep_level(fac) >= int(ExoticDB.RANK_LEVEL[int(ex["rank"])]):
		return fac
	var rv := WorldDB.rival_of(fac)
	if rv != "" and Market.rep_level(rv) >= Balance.RIVAL_EXOTIC_LEVEL:
		return rv
	return ""


# ----------------------------------------------------------------------- v0.9.91 (D3): favor buys named materials
## A faction sells its own place's material ("plc_<place>") and its boss's trophy ("tro_<place>") for favor: a
## second way to fill a short bill, and somewhere for favor to go (a career ended holding 95,000 to 206,000).
func favor_named_price(id: String) -> int:
	if id.begins_with("plc_"):
		return Balance.FAVOR_PLACE
	if id.begins_with("tro_"):
		return Balance.FAVOR_TROPHY
	return 0


func favor_named_faction(id: String) -> String:
	return Market.faction_of_dest(id.substr(4)) if favor_named_price(id) > 0 else ""


## Why it cannot be bought ("" when it can): a trophy is sold only once its boss has been beaten.
func favor_named_block(id: String) -> String:
	var price := favor_named_price(id)
	var dest := id.substr(4)
	var fac := favor_named_faction(id)
	if price <= 0 or fac == "" or not RecipeDB.has(id):
		return "NOT SOLD"
	if not dest_unlocked(dest):
		return "NOT ON YOUR MAP YET"
	if id.begins_with("tro_") and int(best_threat_at.get(dest, 0)) <= BossDB.next_beat(0):
		return "BEAT ITS BOSS ONCE FIRST"
	if float(favor.get(fac, 0.0)) < float(price):
		return "NEEDS %d FAVOR" % price
	return ""


## Buys up to n of it; returns how many it bought.
func buy_named(id: String, n := 1) -> int:
	var got := 0
	var fac := favor_named_faction(id)
	for i in n:
		if favor_named_block(id) != "" or not _pay_favor(fac, favor_named_price(id), "named materials"):
			break
		got += 1
	if got > 0:
		add_named(id, got, "favor")
		changed.emit()
	return got


## The favor MY BUILD still has to pay a faction for blueprints (its set pieces', its exotic's): the hands keep it.
func favor_kept(fac: String, ad: Dictionary) -> int:
	var keep := 0
	if ad.is_empty() or fac == "":
		return keep
	var xid := String(BuildAds.upgrade(ad).get("id", ""))
	if xid != "" and not exotic_blueprints.has(xid) and not stash.any(func(it): return String(it.get("base", "")) == xid):
		var seller := exotic_seller(xid) if exotic_seller(xid) != "" else String(ExoticDB.get_exotic(xid).get("faction", ""))
		if seller == fac:
			keep += maxi(exotic_favor_cost(xid), int(round(float(ExoticDB.RANK_FAVOR[int(ExoticDB.get_exotic(xid).get("rank", 1))]) * Balance.EXOTIC_FAVOR_TUNE)))
	for w in BuildAds.set_wants(ad):
		var sid := String(w[0])
		if not SetDB.SETS.has(sid) or set_faction(sid) != fac:
			continue
		for piece in SetDB.SETS[sid]["pieces"]:
			if not set_blueprints.has(piece):
				keep += int(set_blueprint_cost(piece)["favor"])
	return keep


## The hands fill what MY BUILD's bill is short of with favor, before a run (it keeps the favor its blueprints
## still ask). A theme's mix ("5 Shield trophies") is bought where the most favor is spare. Returns what it bought.
func eightball_favor_buy() -> Array:
	var out := []
	var ad := my_build()
	if ad.is_empty() or eightball.is_empty() or kit_hands == "off":
		return out
	for n in ad_needs(ad):
		var short := int(n["short"])
		var ids: Array = RecipeDB.pool_ids(String(n["id"])) if RecipeDB.is_pool(String(n["id"])) else [String(n["id"])]
		var got := 0
		while short > 0:
			var best := ""
			var spare_best := 0.0
			for id in ids:
				var fac := favor_named_faction(String(id))
				if fac == "" or favor_named_block(String(id)) != "":
					continue
				var spare := float(favor.get(fac, 0.0)) - float(favor_kept(fac, ad)) - float(favor_named_price(String(id)))
				if spare >= 0.0 and (best == "" or spare > spare_best):
					best = String(id)
					spare_best = spare
			if best == "" or buy_named(best, 1) <= 0:
				break
			short -= 1
			got += 1
		if got > 0:
			out.append("%d %s" % [got, String(n["name"])])
	if not out.is_empty():
		_note("EIGHTBALL", "bought with favor for %s: %s" % [String(ad.get("product", "MY BUILD")), ", ".join(PackedStringArray(out))])
	return out


## The rep level an exotic's blueprint needs, and whether you have it (or its rival's level 4).
func exotic_open(id: String) -> bool:
	return exotic_seller(id) != ""


## The favor an exotic's blueprint costs: doubled when its rival sells it.
func exotic_favor_cost(id: String) -> int:
	var ex := ExoticDB.get_exotic(id)
	if ex.is_empty():
		return 0
	var base := float(ExoticDB.RANK_FAVOR[int(ex["rank"])]) * Balance.EXOTIC_FAVOR_TUNE
	var seller := exotic_seller(id)
	if seller != "" and seller != String(ex["faction"]):
		base *= Balance.RIVAL_EXOTIC_MULT
	return int(round(base))


func can_buy_exotic_blueprint(id: String) -> bool:
	var ex := ExoticDB.get_exotic(id)
	var seller := exotic_seller(id)
	return not ex.is_empty() and not exotic_blueprints.has(id) and seller != "" \
		and float(favor.get(seller, 0.0)) >= float(exotic_favor_cost(id)) - 0.0001


func buy_exotic_blueprint(id: String) -> bool:
	if not can_buy_exotic_blueprint(id):
		return false
	var ex := ExoticDB.get_exotic(id)
	var seller := exotic_seller(id)
	var cost := exotic_favor_cost(id)
	favor[seller] = float(favor[seller]) - float(cost)
	book("favor", -float(cost), "exotic blueprints")
	exotic_blueprints.append(id)
	_note("BUY", "exotic blueprint %s (%s) for %d %s favor%s" % [id, ex["name"], cost, seller, "" if seller == String(ex["faction"]) else " (its rival's price)"])
	_commit()
	return true


## Crafting an exotic: Sprinkles, the slot's T4 material, Shards and the fuel's exotic material.
func exotic_cost(id: String) -> Dictionary:
	var ex := ExoticDB.get_exotic(id)
	if ex.is_empty():
		return {}
	var r := int(ex["rank"])
	var c := {"cash": int(round(float(ExoticDB.RANK_CASH[r]) * Balance.GEAR_COST_MULT)), ex["material"]: int(ExoticDB.RANK_MAT[r])}
	if int(ExoticDB.RANK_SHARDS[r]) > 0:          # (v0.9.24: none; the lab's knob stays)
		c["shards"] = int(ExoticDB.RANK_SHARDS[r])
	c[ItemDB.SLOT_MATERIAL.get(ex["slot"], "scrap")] = int(ItemDB.TIER_MATERIAL_COST[4])
	var turf := faction_dest(String(ex.get("faction", "")))      # v0.9.91 (D2): trophies and place materials of its faction's turf
	if turf != "":
		if int(RecipeDB.EXOTIC[0]) > 0:
			c[RecipeDB.trophy_id(turf)] = int(RecipeDB.EXOTIC[0])
		if int(RecipeDB.EXOTIC[1]) > 0:
			c[RecipeDB.place_id(turf)] = int(RecipeDB.EXOTIC[1])
	return Balance.tune_craft_cost(c)


## v0.9.9: you choose the lane an exotic is built on ("" = its usual one).
func craft_exotic(id: String, lane := "") -> Dictionary:
	var ex := ExoticDB.get_exotic(id)
	if ex.is_empty() or not exotic_blueprints.has(id) or not pay(exotic_cost(id), "exotic crafting"):
		return {}
	var q := mini(roll_craft_quality(1.0), craft_max_quality())
	var it := make_item(id, q, roll_affixes(q), roll_behavior(q))
	it["lane"] = lane if ItemDB.ARCHETYPES.has(lane) and ItemDB.ARCHETYPES[lane]["slot"] == ex["slot"] else ex["lane"]
	it["tier"] = ExoticDB.EXO_TIER        # v0.9.41: T5 (it was T4)
	stash.append(it)
	_note("CRAFT", "exotic %s" % DebugLog.item(it))
	_check_milestones()
	_commit()
	return it


func add_exo_mat(m: String, n: int, src := "other") -> void:
	if ExoticDB.MATERIALS.has(m) and n > 0:
		exo_mats[m] = int(exo_mats.get(m, 0)) + n
		book(m, n, src)


## v0.7.8: the five fuel-locked affixes now work on every fuel with new ranges; rolls already on
## parts (and in the Library) are rescaled to the same place in the new range.
const _AFFIX_V078 := {"greasy": 0.8, "molten": 0.4444, "ionized": 0.4444, "boggy": 0.4444, "smooth": -0.375}


func _migrate_affixes_v078() -> void:
	var items: Array = stash.duplicate()
	for it in items:
		for a in it.get("affixes", []):
			if _AFFIX_V078.has(a["id"]):
				a["value"] = snappedf(float(a["value"]) * float(_AFFIX_V078[a["id"]]), 0.01)


# ======================================================================= v0.7.7: the Magic 8-Ball
## Hire it (no fee) and switch it on: from the Smokehouse it picks the destination of the faction
## with the lowest reputation, starts a run with the Shoggoth driving after a short countdown,
## leaves the result screen by itself and goes again. A death switches it off.
func hire_eightball() -> bool:
	if not eightball.is_empty():
		return false
	eightball = {"on": false, "since": now(), "runs": 0, "orders": [], "auto_equip": false, "matched": 0,
		"crew_farm": false, "crew_minutes": 60, "crew_sent": 0, "crafted": 0,
		"cat_goals": {}, "start_mode": "comfort", "idle": "help", "crew_idle": "help",
		"gauntlet": false, "gauntlet_week": -1, "temper": false, "tempered": 0, "rr": 0,
		"wear": "", "wear_set": true, "wear_none": false, "done_told": "",
		"delay": 8, "runs_left": 0, "stop_after": false}
	for k in _eb_prefs:                               # v0.9.21: the settings from the truck before
		eightball[k] = _eb_prefs[k]
	_eb_prefs = {}
	_note("EIGHTBALL", "hired the Magic 8-Ball")
	notify.emit("The Magic 8-Ball is on the shelf: switch it on to schedule Shoggoth runs", UITheme.ACCENT)
	_commit()
	return true


func let_eightball_go() -> void:
	if eightball.is_empty():
		return
	_note("EIGHTBALL", "put the Magic 8-Ball away (it scheduled %d runs)" % int(eightball.get("runs", 0)))
	# v0.9.38: the parts it locked are unlocked, and its orders' saved loadouts go as CANCEL ORDER's do
	for o in orders():
		_order_loadout_left(o, false)
	for it in stash:
		if bool(it.get("eb_lock", false)):
			it.erase("locked")
			it.erase("eb_lock")
	eightball = {}
	hands_floor_reset()
	_commit()


func eightball_on() -> bool:
	return not eightball.is_empty() and bool(eightball.get("on", false))


func set_eightball(on: bool) -> void:
	if eightball.is_empty() or bool(eightball.get("on", false)) == on:
		return
	eightball["on"] = on
	if on:
		eightball["on_since"] = now()            # v0.9.48: for STOP AFTER SO MANY MINUTES
		_eb_finished = 0
	_note("EIGHTBALL", ("on: next run at %s" % eightball_dest()) if on else "off")
	_commit()


## The unlocked destination of the faction with the lowest reputation (ties: the first on the
## map). Without a faction's turf open, where you're fighting now.
## v0.7.11: with a Showroom ad on order, where the ad's plan says to farm next (ad_next_step).
func eightball_dest() -> String:
	memo_begin()                                 # v0.8.6: each goal planned once
	var out := _eightball_dest()
	memo_end()
	return out


func _eightball_dest() -> String:
	if eightball.is_empty():
		return _lowest_rep_dest()
	var lp := list_plan("eb")                 # v0.8.4: the top goal it can work, else WHEN THE LIST IS EMPTY
	if lp["plan"].has("dest"):
		return String(lp["plan"]["dest"])
	if not lp["goal"].is_empty():
		var ip := idle_plan("eb")
		if ip.has("dest"):
			return String(ip["dest"])
	return destination


## Why it picked that place, for the panel and the countdown.
func eightball_reason() -> String:
	memo_begin()                                 # v0.8.6: each goal planned once
	var out := _eightball_reason()
	memo_end()
	return out


func _eightball_reason() -> String:
	if eightball.is_empty():
		return _lowest_rep_reason()
	var lp := list_plan("eb")                 # v0.8.4
	var g: Dictionary = lp["goal"]
	var p: Dictionary = lp["plan"]
	if not g.is_empty():
		return "%s: %s" % [goal_label(g), String(p.get("why", ""))]
	if p.is_empty():
		return "nothing to do: its list is empty (or waiting) and WHEN THE LIST IS EMPTY says stop"
	return ("every goal is waiting (see the list), so " if not goals().is_empty() else "") + String(p.get("why", ""))


## v0.8.4: where it goes next and why, from one look at its list (for the panels): {dest, reason, goal}.
func eightball_next() -> Dictionary:
	memo_begin()                                 # v0.8.6: each goal planned once
	var out := _eightball_next()
	memo_end()
	return out


func _eightball_next() -> Dictionary:
	if eightball.is_empty():
		return {"dest": _lowest_rep_dest(), "reason": _lowest_rep_reason(), "goal": {}}
	var lp := list_plan("eb")
	var g: Dictionary = lp["goal"]
	var p: Dictionary = lp["plan"]
	var d := String(p.get("dest", ""))
	if d == "" and not g.is_empty():
		var ip := idle_plan("eb")
		d = String(ip.get("dest", ""))
	var why := ""
	if not g.is_empty():
		why = "%s: %s" % [goal_label(g), String(p.get("why", ""))]
	elif p.is_empty():
		why = "nothing to do: its list is empty (or waiting) and WHEN THE LIST IS EMPTY says stop"
	else:
		why = ("every goal is waiting (see the list), so " if not goals().is_empty() else "") + String(p.get("why", ""))
	return {"dest": d if d != "" else destination, "reason": why, "goal": g, "plan": p}


func _lowest_rep_reason() -> String:
	var d := _lowest_rep_dest()
	var fac := Market.faction_of_dest(d)
	if fac == "":
		return "no faction turf open yet: fighting at %s" % WorldDB.DESTINATIONS[d]["name"]
	return "%s has the lowest reputation (%d, level %d)" % [WorldDB.FACTIONS[fac]["name"], int(float(rep.get(fac, 0.0))), Market.rep_level(fac)]


func _lowest_rep_dest() -> String:
	var best := ""
	var best_rep := INF
	for d in WorldDB.DEST_ORDER:
		var fac := Market.faction_of_dest(d)
		if fac == "" or not dest_unlocked(d):
			continue
		var r := float(rep.get(fac, 0.0))
		if r < best_rep:
			best_rep = r
			best = d
	return best if best != "" else destination


## Called when the 8-Ball starts a run: picks the place (v0.7.11: and, with an ad on order, buys
## that place's targeted-loot pick for the slot the build needs, if picks are on).
## v0.8.4: returns "" when there's nothing to do (WHEN THE LIST IS EMPTY: STOP): it switches off.
func eightball_start() -> String:
	memo_begin()                              # v0.9.84: each build's plan is worked out once between changes
	var d := _eightball_start()
	memo_end()
	return d


func _eightball_start() -> String:
	if _eb_stops(false):                      # v0.9.38: the stash limit
		return ""
	eightball_armor()                         # v0.9.77: armor before anything else is bought (v0.9.90: the first two)
	eightball_still()                         # v0.9.90 (B1): the still for MY BUILD's fuel, with its first tier
	eightball_favor_buy()                     # v0.9.91 (D3): what MY BUILD's bill is short of, where favor can buy it
	eightball_shed()                          # v0.9.91: the Shed, when a step of MY BUILD asks more than it holds
	goals_tick()                              # v0.8.4: buy, craft and deliver what's ready first
	auto_temper()
	_eb_run = true
	_run_goal = {}
	_run_leaf = {}
	_eb_start = -1
	_eb_hold = false
	_eb_truck = -1.0
	_eb_adj = 0
	if _eightball_gauntlet():                 # v0.8.4: this week's Gauntlet first, when that's on
		eightball["runs"] = int(eightball.get("runs", 0)) + 1
		return String(gauntlet_week()["dest"])
	var lp := list_plan("eb")
	var g: Dictionary = lp["goal"]
	var p: Dictionary = lp["plan"]
	if not p.has("dest"):
		if not g.is_empty():
			g = {}
			p = idle_plan("eb")
		if not p.has("dest"):
			_eb_run = false
			set_eightball(false)
			_eb_tell("The Magic 8-Ball has nothing to do (WHEN THE LIST IS EMPTY: STOP), so it switched off", UITheme.ACCENT)
			return ""
	var d := String(p["dest"])
	if d != destination:
		choose_destination(d)
	eightball["runs"] = int(eightball.get("runs", 0)) + 1
	_work_all_build_orders()
	eightball_armor()
	# v0.8.4: the goal this run works, what it stands at now, and where the run starts
	_run_goal = g
	_run_boss = d if RecipeDB.family(String(p.get("mat", ""))) in ["trophy", "rare"] else ""       # v0.9.90: a run for a boss's drop
	if not g.is_empty():
		_run_leaf = p.get("leaf", g)
		_run_snap = _goal_metric(_run_leaf)
		_eb_adj = goal_adj(g)
	else:
		_eb_adj = _fallback_adj()
	_eb_start = _goal_start(p, d, _eb_adj)
	_eb_hold = true
	_eb_truck = _goal_truck(p, d)
	_apply_goal_set(g, d)                         # v0.9.48: the instruction's own start, truck call, loadout, filter and feast
	# v0.9.74: the career's run number, as the RUN lines have it (it was the 8-Ball's own count).
	# v0.9.75: that comment sat inside the line and swallowed two of its five arguments: an error on every 8-Ball run.
	# v0.9.84: the reason is the plan this run follows (it asked the whole list again for the note: a third of the wait)
	var why_run := ("%s: %s" % [goal_label(g), String(p.get("why", ""))]) if not g.is_empty() \
		else ("every goal is waiting (see the list), so " if not goals().is_empty() else "") + String(p.get("why", ""))
	_note("EIGHTBALL", "run %d at %s: %s%s" % [int(stats.get("runs", 0)) + 1, d, why_run,
		(" (starts at threat %d%s)" % [run_start_threat(d), (": " + run_start_held(d)) if run_start_held(d) != "" else ""]) if run_start_threat(d) > 0 else ""])
	return d


# ----------------------------------------------------------------------- v0.7.11: the 8-Ball takes an order
## v0.9.38: the one build the 8-Ball dresses you for: the build marked WEAR on its list. No mark: it never
## touches your kit (parts for the orders are locked and kept in each order's saved loadout). (An older
## save with EQUIP BEST on keeps dressing you for the first build until you set or clear a mark.)
func wear_order() -> Dictionary:
	if eightball.is_empty():
		return {}
	var id := String(eightball.get("wear", ""))
	if id != "":
		for o in goals():
			if goal_kind(o) == "gear" and int(o.get("for", 0)) == 0 and String(o.get("ad", "")) == id:
				return o
		return {}
	return {}                                         # (v0.9.81: EQUIP BEST AFTER EACH RUN is gone: an old save's first build is marked on load)


func is_wear_order(o: Dictionary) -> bool:
	var w := wear_order()
	return not w.is_empty() and String(w.get("ad", "")) == String(o.get("ad", "")) and int(o.get("for", 0)) == 0


## Mark a build as the one you wear (or clear the mark, with ""). Marking puts its best kit on now.
func set_wear(ad_id: String) -> void:
	if eightball.is_empty():
		return
	eightball["wear"] = ad_id
	_mark_build_since(ad_id)                         # v0.9.90
	eightball["wear_none"] = ad_id == ""             # v0.9.84: NONE is a choice, and it is kept
	eightball["wear_set"] = true
	eightball["done_told"] = ""
	eightball["auto_equip"] = false
	if ad_id != "":                                  # v0.9.63: the one setting: EQUIP BEST follows the mark
		equip_mode = "build:" + ad_id
	elif equip_mode.begins_with("build:"):
		equip_mode = "order"
	_note("EIGHTBALL", ("MY BUILD: %s" % String(BuildAds.get_ad(ad_id).get("product", ad_id))) if ad_id != "" else "MY BUILD: none")
	hands_dress()                                     # v0.9.81: only when the hands may swap (it put the kit on at once, whatever)
	_commit()


## Whether you wear the order's best kit right now.
func order_worn(o: Dictionary) -> bool:
	var ad := BuildAds.get_ad(String(o.get("ad", "")))
	if ad.is_empty():
		return true
	var eq: Dictionary = plan_for_ad(ad)["eq"]
	for slot in ItemDB.SLOTS:
		if int(eq.get(slot, 0)) != int(equipped.get(slot, 0)):
			return false
	return true



# ======================================================================= v0.9.81: one build, improved in place
## MY BUILD: the one build on the 8-Ball's list that is yours ({} with none marked). The mark was WEAR.
func my_build() -> Dictionary:
	var w := wear_order()
	return BuildAds.get_ad(String(w.get("ad", ""))) if not w.is_empty() else {}


func set_kit_hands(id: String) -> void:
	if not KIT_HANDS.has(id) or id == kit_hands:
		return
	kit_hands = id
	_note("EQUIP", "the hands and the kit: " + String(KIT_HANDS_NAMES[id]))
	_commit()


## An old save: the build marked WEAR is MY BUILD; with none, the first build on the list. The switch starts OFF
## (nothing changes until you turn it on). EQUIP BEST AFTER EACH RUN is gone.
func _my_build_from_save() -> void:
	if eightball.is_empty():
		return
	eightball["auto_equip"] = false
	var id := String(eightball.get("wear", ""))
	# v0.9.84: only a save from before v0.9.81 is given a build (its WEAR build, or the first on the list).
	# This ran on every load, so MY BUILD: NONE lasted until the game was next started: in the v0.9.83 logs the
	# hands then put another build over a finished kit, in the middle of a run.
	var was_set := bool(eightball.get("wear_set", false))
	var first := ""
	var found := false
	for o in eightball.get("orders", []):
		if o is Dictionary and goal_kind(o) == "gear" and int(o.get("for", 0)) == 0:
			if first == "":
				first = String(o.get("ad", ""))
			if id != "" and String(o.get("ad", "")) == id:
				found = true
	if id == "" and not was_set:
		id = first
		found = id != ""
	elif id == "" and first != "":
		eightball["wear_none"] = true            # (builds on the list and none marked: that was your NONE)
	eightball["wear"] = id if found else ""
	eightball["wear_set"] = true


## How far along a part is, for "the weakest first": tier, the half-step, quality, temper.
func part_level(it: Dictionary) -> int:
	return item_tier(it) * 100 + (50 if item_plus(it) else 0) + int(it.get("quality", 0)) * 10 + temper_level(it)


## The next thing to do to a part, {kind, cost, ...} ({} when there is nothing). In order: its lane (the one
## MY BUILD names for the slot), a tier, the half-step, a quality, an affix MY BUILD asks for (a reroll), an affix's
## roll (optimize), temper. top_only: tier, half-step, quality and temper (BRING TO TOP). skip_reroll: uids that
## have had their reroll this go.
func raise_step(it: Dictionary, ad: Dictionary = {}, top_only := false, skip_reroll: Dictionary = {}) -> Dictionary:
	if it.is_empty():
		return {}
	var slot := item_slot(it)
	var special := _is_keystone(it) or is_exotic(it)
	if not top_only and not ad.is_empty() and not special and slot != BuildAds.key_slot(ad) and (ad.get("lanes", {}) as Dictionary).has(slot):
		var want := String(ad["lanes"][slot])
		if want != item_lane(it) and can_reforge(it, want) and not _shared_item_conflicts(it, ad, _owner, "lane", want):
			return {"kind": "lane", "lane": want, "cost": reforge_cost(it)}
	# v0.9.91 (D1): tempering is spread along the road. A temper its tier allows comes before the tier step when it
	# costs less Sprinkles than that step, and before the rolls when no tier step is open (it came last of all: a
	# test career with the new caps still bought its first temper at hour 8.5, after its last tier).
	var can_t := not top_only and can_temper(it)
	if can_forge_up(it):
		if can_t and int(temper_cost(it).get("cash", 0)) < int(forge_up_cost(it).get("cash", 0)):
			return {"kind": "temper", "cost": temper_cost(it)}
		return {"kind": "tier", "cost": forge_up_cost(it)}
	if can_forge_plus(it):
		return {"kind": "half", "cost": plus_cost(it)}
	# v0.9.84: an exotic's quality is raised like any other part's (it was left out: a Jelly Sieve sat at
	# Scavenged for nine hours beside six parts at Malevolent +10)
	if int(it.get("quality", 0)) < 4 and quality_up_block(it) == "":
		return {"kind": "qual", "cost": upgrade_quality_cost(it)}
	if can_t:
		return {"kind": "temper", "cost": temper_cost(it)}
	if not top_only:
		var affs: Array = it.get("affixes", [])
		# (a keystone and an exotic are asked for no affixes, so they are never rerolled; their rolls are still raised)
		if not special and not ad.is_empty() and not skip_reroll.has(int(it.get("uid", 0))):
			var targets: Array = ad_musts(ad, slot)
			var match_n := affs.filter(func(a): return targets.has(String(a.get("id", "")))).size()
			if match_n < mini(affs.size(), targets.size()):
				for i in affs.size():
					var cur_aid := String(affs[i].get("id", ""))
					if not targets.has(cur_aid) and not is_great(it, i) and not _shared_item_conflicts(it, ad, _owner, "reroll", cur_aid):
						return {"kind": "reroll", "i": i, "cost": reroll_affix_cost(it, i)}
		for i in affs.size():
			if can_optimize(it, i):
				return {"kind": "opt", "i": i, "cost": optimize_cost(it, i)}
	if can_temper(it):
		return {"kind": "temper", "cost": temper_cost(it)}
	return {}


## v0.9.90 (B2, E4): the next thing the hands do to a worn part for MY BUILD ({} when nothing). With a build named
## they work only on what is the build's: a part it is going to replace gets no quality, lane or affix work (in
## four test careers of eight all seven starter parts were still worn at hour 4, five with quality bought), and a
## set piece, keystone or exotic of another build is left as it is (a second build re-forged the first one's
## pieces to its own lanes). A stand-in gets its tier and its quality only. With no build named, any worn part.
func build_raise_step(it: Dictionary, ad: Dictionary, skip_reroll: Dictionary = {}) -> Dictionary:
	if ad.is_empty():
		return raise_step(it, ad, false, skip_reroll)
	var role := build_role(it, ad)
	if role == "":
		# IMPROVE IN PLACE never changes which part is in a slot, so a plain part you wear is not one the build
		# replaces: it is raised, and re-forged to the build's lane, as before
		if kit_hands == "place" and item_set(it) == "" and not _is_keystone(it) and not is_exotic(it):
			return raise_step(it, ad, false, skip_reroll)
		return {}
	if role == "piece":
		return raise_step(it, ad, false, skip_reroll)
	var st := raise_step(it, ad, true)          # a stand-in: tier and quality (top_only skips the lane and the rolls)
	return st if not st.is_empty() and String(st["kind"]) in STANDIN_STEPS else {}


func _raise_do(it: Dictionary, st: Dictionary) -> String:
	var uid := int(it["uid"])
	match String(st["kind"]):
		"lane":
			return ("%s to the %s lane" % [item_name(it), BuildAds.lane_name(String(st["lane"]))]) if reforge(uid, String(st["lane"])) else ""
		"tier":
			return ("%s to T%d" % [item_name(it), item_tier(it)]) if forge_up(uid) else ""
		"half":
			return ("%s: the half-step" % item_name(it)) if forge_plus(uid) else ""
		"qual":
			return ("%s to %s" % [item_short_name(it), String(ItemDB.QUALITIES[int(it["quality"])]["name"])]) if upgrade_quality(uid) else ""      # (v0.9.97: it read "Mutated X to Mutated")
		"reroll":
			return ("%s: an affix rerolled" % item_name(it)) if reroll_affix(uid, int(st["i"])) else ""
		"opt":
			return ("%s: a roll raised" % item_name(it)) if optimize(uid, int(st["i"])) else ""
		"temper":
			return item_name(it) if temper(uid) else ""      # (v0.9.97: the name carries the level: it read "X +1 +1")
	return ""


## The same step on a copy that is not in the stash, to total what BRING TO TOP will cost.
func _raise_sim(it: Dictionary, st: Dictionary) -> void:
	match String(st["kind"]):
		"tier":
			var tier := item_tier(it) + 1
			if ItemDB.part_def(it["base"]).has("set") or _is_keystone(it):
				it["tier"] = tier
			else:
				it["base"] = ItemDB.lane_part(item_lane(it), tier)
				it.erase("tier")
		"half":
			it["plus"] = true
		"qual":
			it["quality"] = int(it["quality"]) + 1
		"temper":
			it["temper"] = temper_level(it) + 1


static func _cost_add(total: Dictionary, c: Dictionary) -> void:
	for k in c:
		if c[k] is String:
			total[k] = c[k]
		else:
			total[k] = float(total.get(k, 0)) + float(c[k])


## BRING TO TOP for one part: {steps, cost, what: ["T5", "MALEVOLENT", "THE HALF-STEP", "+10"]}. Top is your
## Workbench's top tier, Malevolent (once your best threat allows), the half-step, and temper +10.
func top_plan(it: Dictionary) -> Dictionary:
	var out := {"steps": 0, "cost": {}, "what": []}
	if it.is_empty():
		return out
	var c: Dictionary = it.duplicate(true)
	for n in 40:
		var st := raise_step(c, {}, true)
		if st.is_empty():
			break
		_cost_add(out["cost"], st["cost"])
		_raise_sim(c, st)
		out["steps"] = int(out["steps"]) + 1
	if int(out["steps"]) > 0:
		if item_tier(c) != item_tier(it):
			out["what"].append("T%d" % item_tier(c))
		if int(c["quality"]) != int(it["quality"]):
			out["what"].append(String(ItemDB.QUALITIES[int(c["quality"])]["name"]).to_upper())
		if item_plus(c) and not item_plus(it):
			out["what"].append("THE HALF-STEP")
		if temper_level(c) != temper_level(it):
			out["what"].append("+%d" % temper_level(c))
	for k in out["cost"]:
		if not (out["cost"][k] is String):
			out["cost"][k] = int(round(float(out["cost"][k])))
	return out


## Do it: every step you can pay for, in order (a click is yours: THE HANDS KEEP does not hold it back).
## {done: [...], left: steps it could not pay for}.
func bring_to_top(uid: int) -> Dictionary:
	var it := find_item(uid)
	var done := []
	_batch += 1
	for n in 40:
		var st := raise_step(it, {}, true)
		if st.is_empty() or part_out(uid) or not can_afford(st["cost"]):
			break
		var did := _raise_do(it, st)
		if did == "":
			break
		done.append(did)
	_batch_end()
	return {"done": done, "left": int(top_plan(it)["steps"])}


## BRING THE KIT TO TOP: what it would cost for every part you wear.
func kit_top_plan() -> Dictionary:
	var out := {"steps": 0, "cost": {}}
	for slot in ItemDB.SLOTS:
		var p := top_plan(find_item(int(equipped.get(slot, 0))))
		out["steps"] = int(out["steps"]) + int(p["steps"])
		_cost_add(out["cost"], p["cost"])
	for k in out["cost"]:
		if not (out["cost"][k] is String):
			out["cost"][k] = int(round(float(out["cost"][k])))
	return out


## The weakest part first, a step at a time, until nothing more can be paid for.
func bring_kit_to_top() -> Dictionary:
	var done := []
	_batch += 1
	for n in 300:
		var best := {}
		var best_st := {}
		for slot in ItemDB.SLOTS:
			var it := find_item(int(equipped.get(slot, 0)))
			if it.is_empty() or part_out(int(it["uid"])):
				continue
			var st := raise_step(it, {}, true)
			if st.is_empty() or not can_afford(st["cost"]):
				continue
			if best.is_empty() or part_level(it) < part_level(best):
				best = it
				best_st = st
		if best.is_empty():
			break
		var did := _raise_do(best, best_st)
		if did == "":
			break
		done.append(did)
	_batch_end()
	if not done.is_empty():
		_note("EQUIP", "bring the kit to top: %d steps" % done.size())
	return {"done": done, "left": int(kit_top_plan()["steps"])}


func _batch_end() -> void:
	_batch = maxi(0, _batch - 1)
	if _batch == 0 and _batch_dirty:
		_batch_dirty = false
		_commit()


## UNDO for the hands' last change to the kit: what was worn, each worn part as it was, and what was spent.
func _undo_begin() -> Dictionary:
	var items := {}
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if not it.is_empty():
			items[int(it["uid"])] = it.duplicate(true)
	return {"eq": equipped.duplicate(), "tanks": tanks.duplicate(true), "items": items, "cash": cash, "mats": mats.duplicate(), "favor": favor.duplicate(true), "named": named.duplicate()}


func _undo_end(u: Dictionary, what: Array) -> void:
	if what.is_empty():
		return
	var spent := {"cash": int(u["cash"]) - cash, "mats": {}, "favor": {}, "named": {}}
	for k in u["mats"]:
		if float(u["mats"][k]) - float(mats.get(k, 0)) > 0.0:
			spent["mats"][k] = float(u["mats"][k]) - float(mats.get(k, 0))
	for k in u["favor"]:
		if float(u["favor"][k]) - float(favor.get(k, 0.0)) > 0.0:
			spent["favor"][k] = float(u["favor"][k]) - float(favor.get(k, 0.0))
	for k in u.get("named", {}):
		if int(u["named"][k]) - int(named.get(k, 0)) > 0:
			spent["named"][k] = int(u["named"][k]) - int(named.get(k, 0))
	var shown: Array = what.slice(0, 3)
	var text := "THE 8-BALL: %s%s" % ["; ".join(PackedStringArray(shown)), (" and %d more" % (what.size() - 3)) if what.size() > 3 else ""]
	kit_undo = {"text": text, "eq": u["eq"], "tanks": u["tanks"], "items": u["items"], "spent": spent, "n": what.size()}
	notify.emit(text + " (UNDO on the Loadout tab)", UITheme.ACCENT)


func kit_undo_text() -> String:
	return String(kit_undo.get("text", ""))


## Put the kit back as it was before the hands' last change, and give back what it cost. A part that has gone
## since (scrapped, sent out) is left out.
func kit_undo_apply() -> bool:
	if kit_undo.is_empty():
		return false
	var items: Dictionary = kit_undo["items"]
	for i in stash.size():
		var uid := int(stash[i]["uid"])
		if items.has(uid) and not part_out(uid):
			var locked := is_locked(stash[i])
			stash[i] = (items[uid] as Dictionary).duplicate(true)
			if locked and not is_locked(stash[i]):
				stash[i]["locked"] = true
	var eq: Dictionary = kit_undo["eq"]
	for slot in ItemDB.SLOTS:
		var uid := int(eq.get(slot, 0))
		if uid == 0 or not find_item(uid).is_empty():
			equipped[slot] = uid
	tanks = (kit_undo["tanks"] as Array).duplicate(true)
	var spent: Dictionary = kit_undo["spent"]
	if int(spent["cash"]) > 0:
		cash += int(spent["cash"])
		book("cash", int(spent["cash"]), "undo")
	for k in spent["mats"]:
		mats[k] = float(mats.get(k, 0)) + float(spent["mats"][k])
		book(k, float(spent["mats"][k]), "undo")
	for k in spent["favor"]:
		favor[k] = float(favor.get(k, 0.0)) + float(spent["favor"][k])
		book("favor", float(spent["favor"][k]), "undo")
	for k in spent.get("named", {}):
		add_named(String(k), int(spent["named"][k]), "undo")
	_fix_tanks()
	_note("EQUIP", "undo: " + String(kit_undo["text"]))
	kit_undo = {}
	_commit()
	return true


## IMPROVE IN PLACE: the 8-Ball raises the parts you wear, the weakest first, a step at a time, with what is over
## the hands' floor (THE HANDS KEEP, a list step's savings, armor). It never changes which part is in a slot.
## With a build marked MY BUILD it also re-forges a worn part to the lane the build names, rerolls toward the
## affixes it asks for and rolls the behaviors it seeks. Returns what it did.
func improve_kit(cap := IMPROVE_PER_GO) -> Array:
	var done := []
	if kit_hands == "off" or not eightball_on() or in_run:
		return done
	var ad := my_build()
	var floor_cash := hands_floor()
	var u := _undo_begin()
	var rerolled := {}
	_batch += 1
	for n in cap:
		var best := {}
		var best_st := {}
		for slot in ItemDB.SLOTS:
			var it := find_item(int(equipped.get(slot, 0)))
			if it.is_empty() or part_out(int(it["uid"])):
				continue
			var st := build_raise_step(it, ad, rerolled)
			if st.is_empty() or first_tier_holds(st["cost"]):
				continue
			if not _eb_affords(st["cost"], floor_cash) and _eb_broker_plan(st["cost"], floor_cash).is_empty():
				continue
			if best.is_empty() or part_level(it) < part_level(best):
				best = it
				best_st = st
		if best.is_empty():
			break
		if not _eb_ensure_broker(best_st["cost"], floor_cash):
			break
		if String(best_st["kind"]) == "reroll":
			rerolled[int(best["uid"])] = true
		var did := _raise_do(best, best_st)
		if did == "":
			break
		done.append(did)
	if not ad.is_empty() and done.size() < cap:           # the behaviors MY BUILD seeks (one roll a go, as an order's)
		_eightball_craft_pass(ad, floor_cash, done, done.size() + 1, ["mutate"])
	_batch_end()
	if not done.is_empty():
		eightball["improved"] = int(eightball.get("improved", 0)) + done.size()
		_note("EIGHTBALL", "improved in place: %s" % ", ".join(PackedStringArray(done)))
		_undo_end(u, done)
	return done


## Whether two parts are the same piece: the same keystone, exotic or set piece, or lane parts on one lane.
func same_piece(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty():
		return false
	var da := ItemDB.part_def(String(a["base"]))
	var db := ItemDB.part_def(String(b["base"]))
	if da.has("keystone") or db.has("keystone"):
		return String(da.get("keystone", "")) == String(db.get("keystone", "-"))
	if is_exotic(a) or is_exotic(b) or da.has("set") or db.has("set"):
		return String(a["base"]) == String(b["base"])
	return item_lane(a) == item_lane(b)


## Tier, the half-step, quality, temper, then the affixes' rolls: a copy of a piece that beats the one worn.
func _copy_better(a: Dictionary, b: Dictionary) -> bool:
	var la := part_level(a)
	var lb := part_level(b)
	if la != lb:
		return la > lb
	var ra := 0.0
	var rb := 0.0
	for x in a.get("affixes", []):
		ra += PartTests.roll_pct(x, int(a.get("quality", 1)))
	for x in b.get("affixes", []):
		rb += PartTests.roll_pct(x, int(b.get("quality", 1)))
	return ra > rb + 0.5


# ======================================================================= v0.9.90: a build's slots
## Career Progression Survey (C2, B2, B3, E4). A Showroom build is five set pieces, a keystone and an exotic, one slot
## each. The hands used to put a set piece in the exotic's slot (seven test careers of eight built the exotic and
## never wore it) and bought quality on parts the build was going to replace.

## How many of a build's fuels its chassis carries: the tanks of the lane it names for the chassis, at your top tier
## (a Saddle Tank has one whatever is on it). Its fuels past that are not asked for (E1).
func build_tanks(ad: Dictionary) -> int:
	var lane := String((ad.get("lanes", {}) as Dictionary).get("chassis", ""))
	var arch: Dictionary = ItemDB.ARCHETYPES.get(lane, {})
	if arch.is_empty():
		return maxi(1, tanks.size())
	if int(arch.get("mounts_set", 0)) > 0:
		return int(arch["mounts_set"])
	var probe := {"uid": -1, "base": ItemDB.lane_part(lane, maxi(1, order_tier())), "quality": 1, "affixes": [], "lane": lane}
	return maxi(1, int(part_stats(probe).get("mounts", 1)))


## The slot a build's exotic goes in ("" for a build with none, or when that is the keystone's slot).
func build_xslot(ad: Dictionary) -> String:
	if ad.is_empty():
		return ""
	var up := BuildAds.upgrade(ad)
	var xs := String(up.get("slot", "")) if not up.is_empty() else ""
	return xs if xs != "" and xs != BuildAds.key_slot(ad) and xs in ItemDB.SLOTS else ""


## Whether every slot outside the keystone's and the exotic's holds a set piece in the finished build (an ad's five
## pieces do; a custom build that asks for fewer leaves plain parts as its own).
func build_sets_fill(ad: Dictionary) -> bool:
	var need := 0
	for w in BuildAds.set_wants(ad):
		need += int(w[1])
	var free := ItemDB.SLOTS.size() - (1 if BuildAds.key_slot(ad) != "" else 0) - (1 if build_xslot(ad) != "" else 0)
	return need > 0 and need >= free


## Whether you own the piece the finished build has in that slot: its keystone, its exotic, or (where its sets fill
## every other slot) a piece of its set for the slot.
func build_slot_piece_owned(ad: Dictionary, slot: String) -> bool:
	if ad.is_empty():
		return false
	# One walk of the stash for a build and a state of it: the plan asks slot by slot and part by part, and with
	# 1,000 parts a walk each made the hands' plan eight times slower (130 ms a build).
	var key := "%d|%d|%d" % [_rev, stash.size(), _owner]
	if key != _bspo_key:
		_bspo_key = key
		_bspo_val = {}
	var ak := "%s|%d" % [String(ad.get("id", "")), ad.hash()]
	if not _bspo_val.has(ak):
		_bspo_val[ak] = _build_slots_owned(ad)
	return bool((_bspo_val[ak] as Dictionary).get(slot, false))


var _bspo_key := ""
var _bspo_val := {}
func _build_slots_owned(ad: Dictionary) -> Dictionary:
	var out := {}
	var kslot := BuildAds.key_slot(ad)
	var kid := BuildAds.key_id(ad)
	var xslot := build_xslot(ad)
	var xid := String(BuildAds.upgrade(ad).get("id", ""))
	var fill := build_sets_fill(ad)
	for it in stash:
		if not available_to_owner(it):
			continue
		var base := String(it.get("base", ""))
		if kslot != "" and String(ItemDB.part_def(base).get("keystone", "")) == kid:
			out[kslot] = true
		elif xslot != "" and base == xid:
			var want_xl := String((ad.get("lanes", {}) as Dictionary).get(xslot, ""))
			if want_xl == "" or item_lane(it) == want_xl or not _shared_item_conflicts(it, ad, _owner, "lane", want_xl):
				out[xslot] = true
		elif fill:
			var sid := item_set(it)
			if sid != "" and BuildAds.set_need(ad, sid) > 0 and compatible_set_piece_for_ad(it, ad):
				var s := item_slot(it)
				if s != kslot and s != xslot:
					out[s] = true
	return out


## What a part is to a build: "piece" (its keystone, its exotic, a piece of its set outside the keystone's and the
## exotic's slot, or a plain part on its lane where no piece is meant to go), "standin" (a plain part on the build's
## lane holding a slot until that slot's piece is built), or "" (not the build's: the hands do no work on it).
func build_role(it: Dictionary, ad: Dictionary) -> String:
	if it.is_empty() or ad.is_empty():
		return ""
	var slot := item_slot(it)
	var d := ItemDB.part_def(String(it["base"]))
	if d.has("keystone"):
		return "piece" if String(d["keystone"]) == BuildAds.key_id(ad) else ""
	if is_exotic(it):
		return "piece" if String(it["base"]) == String(BuildAds.upgrade(ad).get("id", "")) else ""
	var sid := item_set(it)
	if sid != "":
		if BuildAds.set_need(ad, sid) > 0 and slot != BuildAds.key_slot(ad) and slot != build_xslot(ad):
			return "piece"
		if int(ad.get("cat_kit", 0)) > 0 and not BuildAds.has_set(ad) and slot != BuildAds.key_slot(ad) and slot != build_xslot(ad) \
				and item_lane(it) == String((ad.get("lanes", {}) as Dictionary).get(slot, "")):
			return "piece"
		return ""
	if String(ad.get("only", "")) != "":
		return "piece" if slot == String(ad["only"]) else ""
	if item_tier(it) < 1 or item_lane(it) != String((ad.get("lanes", {}) as Dictionary).get(slot, "")):
		return ""
	if slot == BuildAds.key_slot(ad) or slot == build_xslot(ad) or build_sets_fill(ad):
		return "" if build_slot_piece_owned(ad, slot) else "standin"
	return "piece"


## The steps the hands take on a stand-in: its tier and its quality, so the kit stays level. Its half-step, its
## rolls and its temper are kept for the piece that takes its place.
const STANDIN_STEPS := ["tier", "qual"]


## A part that makes the build what it is: its keystone, its exotic, a piece of a set it wants.
func _build_piece(it: Dictionary, ad: Dictionary) -> bool:
	if it.is_empty() or ad.is_empty():
		return false
	var d := ItemDB.part_def(String(it["base"]))
	if d.has("keystone"):
		return String(d["keystone"]) == BuildAds.key_id(ad)
	if is_exotic(it):
		return String(it["base"]) == String(BuildAds.upgrade(ad).get("id", ""))
	return BuildAds.set_need(ad, item_set(it)) > 0


## IMPROVE AND SWAP: MY BUILD's kit as the hands may put it on. A slot changes only for a better copy of the
## same piece, for a piece of the build (its keystone, its exotic, a set piece) where you wear none, or where
## what you wear is not on the build's lane. A part of the build is never traded for a different part.
## {eq, tanks, before, after}.
## v0.9.84: a piece goes on over a worn part only when it is at least as good (tier, the half-step, quality,
## temper: part_level), or the hands can pay to raise it to match there and then ("raise": [[uid, level], ...],
## done by hands_dress before the swap). It was put on whatever its level: in the v0.9.81 logs a T1 Scavenged
## set piece replaced a T4 Mutated line and the kit's peak DPS fell from 1,613 to 450 for the rest of the night.
func plan_my_swap(ad: Dictionary, may_raise := true) -> Dictionary:
	var plan := plan_for_ad(ad)
	var eq := equipped.duplicate()
	var want: Dictionary = plan["eq"]
	var raise := []
	var spend := {}
	var floor_cash := hands_floor()
	for slot in ItemDB.SLOTS:
		var cur := find_item(int(equipped.get(slot, 0)))
		var pick := find_item(int(want.get(slot, 0)))
		if pick.is_empty() or (not cur.is_empty() and int(pick["uid"]) == int(cur["uid"])):
			continue
		var ok := cur.is_empty()
		var want_lane := String((ad.get("lanes", {}) as Dictionary).get(slot, ""))
		var want_muts := BuildAds.mutations(ad)
		var cur_wrong_spec := not cur.is_empty() and ((not _is_keystone(cur) and not is_exotic(cur) and want_lane != "" and item_lane(cur) != want_lane and item_lane(pick) == want_lane) \
			or (want_muts.has(String(pick.get("behavior", ""))) and not want_muts.has(String(cur.get("behavior", "")))))
		if not ok and same_piece(pick, cur) and not cur_wrong_spec:
			# v0.9.86: copies at the same level (tier, the half-step, quality, temper) are told apart by the score:
			# the one the kit holds more with (its rolls and its mutation count for what they do). When the score
			# cannot tell them apart, the rolls; when the levels differ, the higher level, as before. (The score
			# does not overrule a tier: on a kit short of fuel it reads a bigger line as worse.)
			if part_level(pick) == part_level(cur):
				var gain := part_score(pick)
				ok = gain > Balance.SWAP_SCORE_SLACK or (gain > -Balance.SWAP_SCORE_SLACK and _copy_better(pick, cur))
			else:
				ok = _copy_better(pick, cur)
		elif not ok:
			var fits := _build_piece(cur, ad) or (not _is_keystone(cur) and not is_exotic(cur) and item_lane(cur) == want_lane)
			ok = cur_wrong_spec or not fits or (_build_piece(pick, ad) and not _build_piece(cur, ad))
			# v0.9.86: a piece behind in level still goes on as it is when the kit holds more with it by the score
			# (a set piece that brings the set's next bonus, say); else it is raised to match, as before.
			# v0.11.1: keystones (T4, no half-step: max 450) and exotics (T5, no half-step: max 550) cannot reach a
			# T5 Prime stand-in's 600, so a piece raised as far as its own ceiling allows (raise_step empty) also matches.
			if ok and part_level(pick) < part_level(cur) and not raise_step(pick, {}, true).is_empty() and part_score(pick) <= Balance.SWAP_SCORE_SLACK:
				ok = false
				if may_raise:
					var mp := match_plan(pick, part_level(cur))
					var all := spend.duplicate(true)
					_cost_add(all, mp["cost"])
					if bool(mp["reaches"]) and _eb_affords(all, floor_cash):
						spend = all
						raise.append([int(pick["uid"]), int(mp["top_level"])])
						ok = true
		if ok:
			eq[slot] = int(pick["uid"])
	return {"eq": eq, "tanks": plan["tanks"], "before": plan["before"], "after": _power_with(eq, plan["tanks"]), "raise": raise}


## What raising a part to a level takes (tier, the half-step, quality, temper): {reaches, steps, cost, top_level}.
func match_plan(it: Dictionary, level: int) -> Dictionary:
	var out := {"reaches": false, "steps": 0, "cost": {}, "top_level": 0}
	if it.is_empty():
		return out
	var c: Dictionary = it.duplicate(true)
	for n in 40:
		if part_level(c) >= level:
			break
		var st := raise_step(c, {}, true)
		if st.is_empty():
			break
		_cost_add(out["cost"], st["cost"])
		_raise_sim(c, st)
		out["steps"] = int(out["steps"]) + 1
	out["top_level"] = part_level(c)
	out["reaches"] = part_level(c) >= level or raise_step(c, {}, true).is_empty()
	return out


const RAISE_NAMES := {"lane": "its lane", "tier": "a tier", "half": "the half-step", "qual": "a quality", "reroll": "an affix the build asks for",
	"opt": "an affix's roll", "temper": "a temper"}


## Where MY BUILD stands once every piece is on: {done, next, lacks, why}. next: the weakest worn part that can
## still be raised, what the step is and what it costs; lacks: what the worn kit is still short of for the
## build that the hands cannot buy; done: neither. why: the 8-Ball's run line.
func my_build_status() -> Dictionary:
	var out := {"done": false, "next": "", "lacks": [], "why": ""}
	var ad := my_build()
	if ad.is_empty():
		return out
	var floor_cash := hands_floor()
	# v0.9.90: a piece still to build comes first, and the line says so (it said "every piece is in" with none built,
	# whenever no run could bring anything)
	var cplan := eightball_craft_plan(ad)
	for b in cplan:
		var bk := String(b.get("kind", ""))
		if not bk in ["set", "lane", "key", "exotic"]:
			continue
		var bcost := {}
		var bfloor := floor_cash
		match bk:
			"set":
				bcost = craft_cost(String(b["id"]))
				if not set_blueprints.has(String(b["id"])):
					bcost = bcost.duplicate()
					_cost_add(bcost, set_blueprint_cost(String(b["id"])))
				bfloor = first_tier_floor(floor_cash)
			"lane":
				bcost = craft_cost(ItemDB.lane_part(String(b["id"]), 1))
				bfloor = first_tier_floor(floor_cash)
			"key":
				bcost = keystone_cost(String(b["id"]))
			"exotic":
				bcost = exotic_cost(String(b["id"]))
		out["next"] = "%s (%s)" % [String(b.get("label", "a piece")).to_lower(), cost_text(bcost)]
		out["why"] = "next, build %s%s" % [out["next"], "" if _eb_affords(bcost, bfloor) else "; farming for it"]
		return out
	var best := {}
	var best_st := {}
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if it.is_empty():
			continue
		var st := build_raise_step(it, ad)
		if st.is_empty():
			continue
		if best.is_empty() or part_level(it) < part_level(best):
			best = it
			best_st = st
	if not best.is_empty():
		out["next"] = "%s, %s (%s)" % [item_name(best), String(RAISE_NAMES.get(String(best_st["kind"]), "a step")), cost_text(best_st["cost"])]
		out["why"] = "every piece is in: next, %s%s" % [out["next"], "" if _eb_affords(best_st["cost"], floor_cash) else "; farming for it"]
		return out
	var rolling := []                    # behaviors the build names that the hands are still rolling for (one roll a go)
	for b in cplan:
		if String(b.get("kind", "")) == "mutate":
			rolling.append(String(b.get("label", "a behavior")).to_lower())
	if not rolling.is_empty():
		out["next"] = rolling[0]
		out["why"] = "every piece is in: rolling for %s" % String(rolling[0])
		return out
	var wants := ad_match_missing(ad)
	out["lacks"] = wants
	# v0.9.91: finished is at the top tier. With tempering held by tier a kit can have nothing left to raise at tier 4
	# before tier 5 opens; that is a wait, not a finish.
	if wants.is_empty() and max_craft_tier() >= TierTable.TOP:
		out["done"] = true
		out["why"] = "MY BUILD is finished: the 8-Ball flies it for depth"
	elif max_craft_tier() < TierTable.TOP:
		# v0.9.91 (C1): the line says what the next tier waits on
		var nt := max_craft_tier() + 1
		out["why"] = "every piece is in, as far as tier %d goes: tier %d opens at threat %d (best %d)" % [nt - 1, nt, int(Balance.TIER_UNLOCK[nt]), int(stats.get("best_threat", 0))]
	else:
		out["why"] = "every piece is in and nothing more can be raised; it still lacks %s" % ", ".join(PackedStringArray(wants.slice(0, 3)))
	return out


## v0.9.89 (Next Steps Survey C2): MY BUILD is finished: every piece is in and the hands have nothing left to raise,
## roll or buy for it. With the hands off a matched build leaves the list by itself, so this is never true then.
func my_build_finished() -> bool:
	var w := wear_order()
	if w.is_empty() or kit_hands == "off":
		return false
	memo_begin()
	var key := "mbfin|%s|%d|%d|%d" % [String(w.get("ad", "")), stash.size(), _rev, named.hash()]
	if not _memo.has(key):
		_memo[key] = int(order_next_step(w).get("step", -1)) < 0 and bool(my_build_status()["done"])
	var out := bool(_memo[key])
	memo_end()
	return out


## v0.9.89 (C2): the build the 8-Ball's runs work once MY BUILD is finished: the first build down its list that is
## yours and is not MY BUILD ({} with none, or while MY BUILD is not finished). The builds below it wait their turn.
func next_build() -> Dictionary:
	if not my_build_finished():
		return {}
	for o in goals():
		if goal_kind(o) == "gear" and int(o.get("for", 0)) == 0 and not is_wear_order(o) and not goal_paused(o):
			return o
	return {}


## v0.9.84: MY BUILD finished is said once on the FIGHT button (and again if it comes unfinished and is finished anew).
func _my_build_done_check() -> void:
	var ad := my_build()
	if ad.is_empty() or kit_hands == "off":
		return
	var w := wear_order()
	if w.is_empty() or int(order_next_step(w).get("step", -1)) >= 0:
		eightball["done_told"] = ""
		return
	var stt := my_build_status()
	if bool(stt["done"]):
		if String(eightball.get("done_told", "")) != String(ad["id"]):
			eightball["done_told"] = String(ad["id"])
			_note("EIGHTBALL", "MY BUILD is finished: %s" % String(ad["product"]))
			var nxt := next_build()                  # v0.9.89 (C2)
			var nxt_name := String(BuildAds.get_ad(String(nxt.get("ad", ""))).get("product", "the next build")) if not nxt.is_empty() else ""
			if not nxt.is_empty():
				_eb_tell("MY BUILD IS FINISHED: %s. THE 8-BALL WORKS %s NEXT." % [String(ad["product"]).to_upper(), nxt_name.to_upper()], UITheme.GOOD)
			else:
				_eb_tell("MY BUILD IS FINISHED: %s. THE 8-BALL FLIES IT FOR DEPTH." % String(ad["product"]).to_upper(), UITheme.GOOD)
			_build_finished(ad, nxt_name)            # v0.9.90 (E2, E4): the card, the milestone, the loadout
	else:
		eightball["done_told"] = ""


# ----------------------------------------------------------------------- v0.9.90: a finished build
## Career Progression Survey E2 and E4. The first time a build is finished on this truck: a card (FINISHED, the
## hours it took since it became MY BUILD, the best threat), a milestone the journal keeps, and the kit saved as a
## loadout. Nothing marked it before. stats["finished"]: {ad id: {pt, hours, best, runs}} for this truck;
## the milestone "finished_<ad id>" is kept across trucks with the rest.
## v0.9.92 (E3): the builds ever finished, on any truck (the milestones cross a New Truck): for the Showroom's count
## and stamp. {} when it never was; else the milestone ({best, runs, pt, ...}).
func build_finished_ever(id: String) -> Dictionary:
	var ms: Dictionary = stats.get("milestones", {}) if stats.get("milestones", {}) is Dictionary else {}
	var m = ms.get("finished_" + id, {})
	return m if m is Dictionary else {}


func builds_finished() -> int:
	var n := 0
	for ad in BuildAds.ADS:
		if not build_finished_ever(String(ad["id"])).is_empty():
			n += 1
	return n


var finished_cards := []                 # cards the Smokehouse has yet to show: [{product, hours, best, runs, next}]

func _build_finished(ad: Dictionary, next_name: String) -> void:
	var id := String(ad.get("id", ""))
	var fin: Dictionary = stats.get("finished", {}) if stats.get("finished", {}) is Dictionary else {}
	if id == "" or fin.has(id):
		return
	var pt := float(stats.get("play_time", 0.0))
	var since_all: Dictionary = stats.get("build_since", {}) if stats.get("build_since", {}) is Dictionary else {}
	var hours := maxf(0.0, pt - float(since_all.get(id, 0.0))) / 3600.0
	var best := int(stats.get("best_threat", 0))
	fin[id] = {"pt": int(pt), "hours": snappedf(hours, 0.1), "best": best, "runs": int(stats.get("runs", 0))}
	stats["finished"] = fin
	var ms: Dictionary = stats.get("milestones", {})
	var key := "finished_" + id
	var paid := 0
	if not ms.has(key):
		ms[key] = {"t": int(now()), "pt": int(pt), "runs": int(stats.get("runs", 0)), "pre": false, "name": "%s finished" % String(ad["product"]), "best": best}
		stats["milestones"] = ms
		# v0.9.93: the first time a build is ever finished pays Harry Berries, once a build (the milestone outlives the truck)
		paid = Balance.FINISH_BERRIES
		if paid > 0:
			if legacy.is_empty():
				legacy = _sanitize_legacy({"level": 0})
			legacy["berries"] = berries() + paid
			_note("PRESTIGE", "%d berries for finishing %s the first time" % [paid, String(ad["product"])], {"id": key})
	_note("MILESTONE", "%s finished (%s after it became MY BUILD, best threat %d, run %d)" % [String(ad["product"]), DebugLog.dur(hours * 3600.0), best, int(stats.get("runs", 0))], {"id": key})
	finished_cards.append({"product": String(ad["product"]), "hours": snappedf(hours, 0.1), "best": best, "runs": int(stats.get("runs", 0)), "next": next_name, "berries": paid})
	# the kit, kept: the order's own loadout holds it while the order is on the list; else a loadout of its own
	var w := wear_order()
	if w.is_empty() or order_loadout_index(w) < 0:
		var nm := "%s (finished)" % String(ad["product"])
		if not loadouts.any(func(l): return String(l.get("name", "")) == nm):
			loadouts.append(_snapshot(nm, "Saved when the build was finished"))
			_note("LOADOUT", "saved \"%s\"" % nm)
	changed.emit()


## v0.9.90: when a build became MY BUILD, in seconds of play (the first time: a build taken up again keeps its start).
func _mark_build_since(ad_id: String) -> void:
	if ad_id == "":
		return
	var since_all: Dictionary = stats.get("build_since", {}) if stats.get("build_since", {}) is Dictionary else {}
	if not since_all.has(ad_id):
		since_all[ad_id] = float(stats.get("play_time", 0.0))
		stats["build_since"] = since_all


## The names of the parts the hands would put on if this build were MY BUILD now (for the ask before marking).
func my_build_would_change(ad_id: String) -> Array:
	var ad := BuildAds.get_ad(ad_id)
	if ad.is_empty() or kit_hands != "swap" or eightball.is_empty():
		return []
	var plan := plan_my_swap(ad)
	var out := []
	for slot in ItemDB.SLOTS:
		if int(plan["eq"].get(slot, 0)) != int(equipped.get(slot, 0)):
			var it := find_item(int(plan["eq"].get(slot, 0)))
			if not it.is_empty():
				out.append(item_name(it))
	return out


## The hands put MY BUILD's pieces on (only on IMPROVE AND SWAP, and only with a build marked). Returns the names.
func hands_dress() -> Array:
	# v0.9.84: never while a run is on (a cat sent out mid-run called this, and the kit changed under the fight)
	if kit_hands != "swap" or eightball.is_empty() or in_run:
		return []
	var ad := my_build()
	if ad.is_empty():
		return []
	var u := _undo_begin()
	_batch += 1
	# v0.9.84: a piece that is behind the part it would replace is raised to match first; what could not be
	# raised all the way stays in the stash (the plan is drawn again, without raising)
	var raised := []
	for r in plan_my_swap(ad)["raise"]:
		var it := find_item(int(r[0]))
		if not it.is_empty():
			u["items"][int(r[0])] = it.duplicate(true)       # (UNDO puts a raised piece back as it was, too)
		for n in 40:
			if it.is_empty() or part_level(it) >= int(r[1]):
				break
			var st := raise_step(it, {}, true)
			if st.is_empty() or not _eb_affords(st["cost"], hands_floor()):
				break
			var did := _raise_do(it, st)
			if did == "":
				break
			raised.append(did)
			it = find_item(int(r[0]))
	var on := _apply_plan(plan_my_swap(ad, false), "my build (%s)" % String(ad["product"]))
	_batch_end()
	if not raised.is_empty():
		_note("EIGHTBALL", "raised to match before putting on: %s" % ", ".join(PackedStringArray(raised)))
	if not on.is_empty() or not raised.is_empty():
		_undo_end(u, raised + on.map(func(n): return "%s put on" % String(n)))
	return on


var _dressing_crew := false
var _working_orders := false


## Raises worn parts in place for a Crew cat's active 8-Ball build order (weakest first, respecting reserve and shared-item conflicts).
func improve_cat_kit(cid: int, ad: Dictionary, cap := IMPROVE_PER_GO) -> Array:
	var e := find_crew(cid)
	if e.is_empty() or ad.is_empty() or eightball.is_empty() or in_run:
		return []
	var floor_cash := hands_floor()
	var done = _owner_call(cid, func():
		var steps := []
		var rerolled := {}
		_batch += 1
		for n in cap:
			var best := {}
			var best_st := {}
			for slot in ItemDB.SLOTS:
				var it := find_item(int(equipped.get(slot, 0)))
				if it.is_empty() or part_out(int(it["uid"])):
					continue
				var st := build_raise_step(it, ad, rerolled)
				if st.is_empty() or first_tier_holds(st["cost"]):
					continue
				if not _eb_affords(st["cost"], floor_cash) and _eb_broker_plan(st["cost"], floor_cash).is_empty():
					continue
				if best.is_empty() or part_level(it) < part_level(best):
					best = it
					best_st = st
			if best.is_empty():
				break
			if not _eb_ensure_broker(best_st["cost"], floor_cash):
				break
			if String(best_st["kind"]) == "reroll":
				rerolled[int(best["uid"])] = true
			var did := _raise_do(best, best_st)
			if did == "":
				break
			steps.append(did)
		if steps.size() < cap:
			_eightball_craft_pass(ad, floor_cash, steps, steps.size() + 1, ["mutate"])
		_batch_end()
		return steps)
	var out: Array = done if done is Array else []
	if not out.is_empty():
		eightball["improved"] = int(eightball.get("improved", 0)) + out.size()
		_note("EIGHTBALL", "improved %s's kit: %s" % [String(e["name"]), ", ".join(PackedStringArray(out))])
	return out


## Anti-downgrade auto-equip for a Crew cat's active 8-Ball build: raises newly crafted pieces to match worn stand-ins before swapping,
## preserving the cat's chosen Armor and applying cleanly on its next run without interrupting an active off-screen sim.
func hands_dress_crew(cid: int, ad: Dictionary = {}) -> Array:
	var e := find_crew(cid)
	if e.is_empty() or eightball.is_empty() or in_run:
		return []
	if ad.is_empty():
		ad = crew_target_ad(cid)
	if ad.is_empty():
		return []
	_dressing_crew = true
	var res = _owner_call(cid, func():
		_batch += 1
		var raised := []
		for r in plan_my_swap(ad)["raise"]:
			var it := find_item(int(r[0]))
			for n in 40:
				if it.is_empty() or part_level(it) >= int(r[1]):
					break
				var st := raise_step(it, {}, true)
				if st.is_empty() or not _eb_affords(st["cost"], hands_floor()) or not _eb_ensure_broker(st["cost"], hands_floor()):
					break
				var did := _raise_do(it, st)
				if did == "":
					break
				raised.append(did)
				it = find_item(int(r[0]))
		var on := _apply_plan(plan_my_swap(ad, false), "%s's build (%s)" % [String(e["name"]), String(ad.get("product", ad.get("id", "")))])
		_batch_end()
		if not raised.is_empty():
			_note("EIGHTBALL", "raised to match before putting on %s: %s" % [String(e["name"]), ", ".join(PackedStringArray(raised))])
		return on)
	_dressing_crew = false
	_fix_crew_tanks(e)
	return res if res is Array else []


## Status of a cat's active 8-Ball build order ({done, next, lacks, why}), evaluated on that cat's worn kit.
func cat_build_status(cid: int) -> Dictionary:
	var e := find_crew(cid)
	var o := crew_order_for(cid)
	if e.is_empty() or o.is_empty():
		return {"done": false, "next": "", "lacks": [], "why": ""}
	var ad := BuildAds.get_ad(String(o.get("ad", "")))
	if ad.is_empty():
		return {"done": false, "next": "", "lacks": [], "why": ""}
	var res = _owner_call(cid, func():
		var out := {"done": false, "next": "", "lacks": [], "why": ""}
		var floor_cash := hands_floor()
		var cplan := eightball_craft_plan(ad)
		for b in cplan:
			var bk := String(b.get("kind", ""))
			if not bk in ["set", "lane", "key", "exotic"]:
				continue
			var bcost := {}
			var bfloor := floor_cash
			match bk:
				"set":
					bcost = craft_cost(String(b["id"]))
					if not set_blueprints.has(String(b["id"])):
						bcost = bcost.duplicate()
						_cost_add(bcost, set_blueprint_cost(String(b["id"])))
					bfloor = first_tier_floor(floor_cash)
				"lane":
					bcost = craft_cost(ItemDB.lane_part(String(b["id"]), 1))
					bfloor = first_tier_floor(floor_cash)
				"key":
					bcost = keystone_cost(String(b["id"]))
				"exotic":
					bcost = exotic_cost(String(b["id"]))
			out["next"] = "%s (%s)" % [String(b.get("label", "a piece")).to_lower(), cost_text(bcost)]
			out["why"] = "next for %s, build %s%s" % [String(e["name"]), out["next"], "" if _eb_affords(bcost, bfloor) else "; farming for it"]
			return out
		if bool(o.get("keep", false)):
			var best := {}
			var best_st := {}
			for slot in ItemDB.SLOTS:
				var it := find_item(int(equipped.get(slot, 0)))
				if it.is_empty():
					continue
				var st := build_raise_step(it, ad)
				if st.is_empty():
					continue
				if best.is_empty() or part_level(it) < part_level(best):
					best = it
					best_st = st
			if not best.is_empty():
				out["next"] = "%s, %s (%s)" % [item_name(best), String(RAISE_NAMES.get(String(best_st["kind"]), "a step")), cost_text(best_st["cost"])]
				out["why"] = "every piece is in for %s: next, %s%s" % [String(e["name"]), out["next"], "" if _eb_affords(best_st["cost"], floor_cash) else "; farming for it"]
				return out
		else:
			for slot in ItemDB.SLOTS:
				var lit := find_item(int(equipped.get(slot, 0)))
				if lit.is_empty():
					continue
				var lst := _build_step(lit, ad, slot)
				if not lst.is_empty():
					out["next"] = "%s, %s (%s)" % [item_name(lit), String(RAISE_NAMES.get(String(lst["kind"]), "a step")), cost_text(lst["cost"])]
					out["why"] = "raising %s's build to top tier: %s" % [String(e["name"]), out["next"]]
					return out
		for b in cplan:
			if String(b.get("kind", "")) == "mutate":
				out["next"] = String(b.get("label", "a behavior")).to_lower()
				out["why"] = "every piece is in for %s: rolling for %s" % [String(e["name"]), out["next"]]
				return out
		var wants := ad_match_missing(ad)
		out["lacks"] = wants
		if wants.is_empty() and (not bool(o.get("keep", false)) or max_craft_tier() >= TierTable.TOP):
			out["done"] = true
			out["why"] = "%s's build is finished" % String(e["name"])
		elif max_craft_tier() < TierTable.TOP:
			var nt := max_craft_tier() + 1
			out["why"] = "%s's kit is at tier %d: tier %d opens at threat %d (best %d)" % [String(e["name"]), nt - 1, nt, int(Balance.TIER_UNLOCK[nt]), int(stats.get("best_threat", 0))]
		else:
			out["why"] = "still lacks for %s: %s" % [String(e["name"]), ", ".join(PackedStringArray(wants.slice(0, 3)))]
		return out)
	return res if res is Dictionary else {"done": false, "next": "", "lacks": [], "why": ""}


func cat_build_finished(cid: int) -> bool:
	var o := crew_order_for(cid)
	if o.is_empty():
		return false
	memo_begin()
	var key := "cbfin|%d|%s|%d|%d|%d|%d" % [cid, String(o.get("ad", "")), int(bool(o.get("keep", false))), stash.size(), _rev, named.hash()]
	if not _memo.has(key):
		_memo[key] = int(order_next_step(o).get("step", -1)) < 0 and bool(cat_build_status(cid)["done"])
	var out := bool(_memo[key])
	memo_end()
	return out


## Executes crafting, raising, tempering, and anti-downgrade dressing across all unpaused builds in ▲/▼ list order.
func _work_all_build_orders() -> Dictionary:
	var summary := {"crafted": [], "on": []}
	if _working_orders or eightball.is_empty() or in_run:
		return summary
	_working_orders = true
	var saw_wear := false
	for g in goals().duplicate():
		if goal_kind(g) != "gear" or goal_paused(g):
			continue
		var fid := int(g.get("for", 0))
		var ad := BuildAds.get_ad(String(g.get("ad", "")))
		if ad.is_empty():
			continue
		if fid <= 0:
			var made0 = _owner_call(0, func(): return eightball_craft(ad))
			if made0 is Array:
				summary["crafted"].append_array(made0)
			_owner_call(0, func(): return temper_for_order(ad))
			if is_wear_order(g):
				saw_wear = true
				improve_kit()
				summary["on"].append_array(hands_dress())
				_my_build_done_check()
			else:
				buy_for_build(ad)
		else:
			if find_crew(fid).is_empty():
				continue
			var madec = _owner_call(fid, func(): return eightball_craft(ad))
			if madec is Array:
				summary["crafted"].append_array(madec)
			_owner_call(fid, func(): return temper_for_order(ad))
			hands_dress_crew(fid, ad)
			if bool(g.get("keep", false)):
				improve_cat_kit(fid, ad)
			else:
				_owner_call(fid, func(): return buy_for_build(ad))
			hands_dress_crew(fid, ad)
	if not saw_wear and eightball_on():
		improve_kit()
		if not wear_order().is_empty():
			summary["on"].append_array(hands_dress())
			_my_build_done_check()
	_working_orders = false
	return summary


# ----------------------------------------------------------------------- v0.9.38: the wait, the stops, the notice
const EB_DELAYS := [3, 8, 15, 30]
const EB_RUNS := [0, 5, 10, 25, 50]


func eightball_delay() -> float:
	return float(int(eightball.get("delay", 8))) if EB_DELAYS.has(int(eightball.get("delay", 8))) else Balance.EIGHTBALL_DELAY


func set_eightball_opt(key: String, value) -> void:
	if eightball.is_empty() or not key in ["delay", "runs_left", "stop_after", "mode", "stop_mins", "stop_goal", "fail_runs", "fail_pause_min", "death_runs", "death_drop"]:
		return
	eightball[key] = value
	_note("EIGHTBALL", "%s: %s" % [key, str(value)])
	_commit()


## What the 8-Ball last stopped or paused for, kept on the FIGHT button until you click it.
var eb_notice := ""
signal eb_told(text: String)


func _eb_tell(text: String, color: Color) -> void:
	eb_notice = text
	notify.emit(text, color)
	eb_told.emit(text)


func clear_eb_notice() -> void:
	eb_notice = ""
	changed.emit()


## The stop conditions, after a run of the 8-Ball's (and the stash limit before one). True: it stopped.
func _eb_stops(after_run: bool) -> bool:
	if eightball.is_empty() or not eightball_on():
		return false
	if after_run and bool(eightball.get("stop_after", false)):
		eightball["stop_after"] = false
		set_eightball(false)
		_eb_tell("The Magic 8-Ball stopped after that run, as asked.", UITheme.ACCENT)
		return true
	if after_run and int(eightball.get("runs_left", 0)) > 0:
		eightball["runs_left"] = int(eightball["runs_left"]) - 1
		if int(eightball["runs_left"]) <= 0:
			set_eightball(false)
			_eb_tell("The Magic 8-Ball finished the runs you set and stopped.", UITheme.ACCENT)
			return true
	# v0.9.48: after so many minutes, when an instruction finished, when something notable came home
	if after_run and int(eightball.get("stop_mins", 0)) > 0 and now() - float(eightball.get("on_since", now())) >= float(eightball["stop_mins"]) * 60.0:
		set_eightball(false)
		_eb_tell("The Magic 8-Ball ran for the %d minutes you set and stopped." % int(eightball["stop_mins"]), UITheme.ACCENT)
		return true
	return false


## v0.9.38: what the hands did since you last touched the Smokehouse (not saved). `away` counts now;
## `away_last` is the stretch that ended at your last click or key, shown on the AUTOMATION tab.
var away := {}
var away_last := {}


func away_touch() -> void:
	if int(away.get("runs", 0)) > 0:
		away["until"] = now()
		away["cash1"] = cash
		away_last = away
	if away.is_empty() or int(away.get("runs", 0)) > 0 or int(away.get("bought", 0)) > 0:
		away = {"since": now(), "cash0": cash}
	else:
		away["since"] = now()
		away["cash0"] = cash


func _away_run(result: Dictionary) -> void:
	if away.is_empty():
		away = {"since": now(), "cash0": cash}
	away["runs"] = int(away.get("runs", 0)) + 1
	if not bool(result.get("extracted", false)):
		away["deaths"] = int(away.get("deaths", 0)) + 1
	var nb: Dictionary = result.get("named_banked", {})      # v0.9.89: materials won (it counted parts kept and scrapped on the way home)
	for k in nb:
		away["named"] = int(away.get("named", 0)) + int(nb[k])
	var ord = result.get("order", {})
	if ord is Dictionary:
		away["crafted"] = int(away.get("crafted", 0)) + (ord.get("crafted", []) as Array).size()


func set_eightball_auto_equip(on: bool) -> void:
	if eightball.is_empty():
		return
	eightball["auto_equip"] = on
	_note("EIGHTBALL", "equip best after each run %s" % ("on" if on else "off"))
	_commit()


## The top tier salvage can roll for you now (your best threat; v0.9.28: T5 is crafted only, so 4 at most).
func top_tier() -> int:
	return mini(Balance.TOP_DROP_TIER, Balance.tier_for_threat(float(stats.get("best_threat", 0))))


## v0.9.32: the tier an order is built at: your top craft tier (T5 from best threat 24, crafted only).
## The hands craft at it, and an order (and a TOP TIER budget) is done when its parts reach it.
func order_tier() -> int:
	return max_craft_tier()


## The ad's plan, in order: [{kind, text, dest, done, farm}]. farm: a run can get it (dest set);
## otherwise it's something to do in the Smokehouse (build a still, craft).
# ======================================================================= v0.9.88: a build's bill of materials
## The named materials a build still has to pay for, to bring every part of it to the order's tier: the steps
## its set pieces and lane parts have left (from the tier of the best one owned), its keystone if it has none,
## the mutations it seeks that no part of it has. {id: [how many, what it is for]}; pool ids ("tro@armor") too.
## The exotic's own material is the exotic goal's, as before.
func ad_bill(ad: Dictionary) -> Dictionary:
	# one answer for a build inside a memo scope (the plan, the needs and the Map each ask; with six builds and
	# 1,000 parts the hands' work before a run went from 470 ms to 750). Any real change (_rev) works it out again.
	if ad.is_empty():
		return {}
	memo_begin()
	var key := "bill|%s|%d|%d|%d|%d" % [String(ad.get("id", "")), ad.hash(), _owner, stash.size(), _rev]
	if not _memo.has(key):
		_memo[key] = _ad_bill(ad)
	var out: Dictionary = (_memo[key] as Dictionary).duplicate(true)
	memo_end()
	return out


func _ad_bill(ad: Dictionary) -> Dictionary:
	var out := {}
	if ad.is_empty():
		return out
	var top := order_tier()
	var ck := BuildAds.check(ad)
	var kslot := BuildAds.key_slot(ad)
	var up := BuildAds.upgrade(ad)
	var xslot := String(up.get("slot", "")) if not up.is_empty() else ""
	var first_now := [false]             # v0.9.90: the step being added is a set piece's first (the piece is not built)
	var add := func(cost: Dictionary, what: String) -> void:
		for k in cost:
			if RecipeDB.has(k) or RecipeDB.is_pool(k):
				if not out.has(k):
					out[k] = [0, what, {}, 0]
				out[k][0] = int(out[k][0]) + int(cost[k])
				out[k][2][what] = true               # (every thing it is for: the Map says "and 4 more")
				if first_now[0]:
					out[k][3] = int(out[k][3]) + int(cost[k])       # v0.9.90: how many of it the set pieces not built yet ask
	# the keystone
	if kslot != "":
		for l in ck["lines"]:
			if l["kind"] == "keystone":
				if not bool(l["have"]):
					add.call(keystone_cost(String(l["id"])), "the %s keystone" % String(l["name"]))
				if top >= 5:
					var best_kt := 4 if not bool(l["have"]) else 0
					for kit_it in stash:
						if String(ItemDB.part_def(kit_it.get("base", "")).get("keystone", "")) == String(l["id"]) and available_to_owner(kit_it):
							best_kt = maxi(best_kt, item_tier(kit_it))
					if best_kt < 5:
						add.call(RecipeDB.keystone_step(String(l["id"]), kslot, 5), "the %s keystone T5" % String(l["name"]))
	# the set's pieces: the slots the keystone and the exotic leave, as many as the build wears
	var set_slot := {}                   # slot -> set id
	for st in ck["sets"]:
		var sid := String(st["id"])
		if not SetDB.SETS.has(sid):
			continue
		var n := 0
		for piece in SetDB.SETS[sid]["pieces"]:
			var slot := String(ItemDB.part_def(piece).get("slot", ""))
			if n >= int(st["need"]) or slot == kslot or slot == xslot or set_slot.has(slot):
				continue
			set_slot[slot] = sid
			n += 1
	var own_set := {}                    # slot -> the best tier of a piece of the build's set there
	for it in stash:
		var isid := item_set(it)
		var islot := item_slot(it)
		if isid != "" and String(set_slot.get(islot, "")) == isid and compatible_set_piece_for_ad(it, ad):
			own_set[islot] = maxi(int(own_set.get(islot, 0)), item_tier(it))
	for slot in ItemDB.SLOTS:
		if slot == kslot or slot == xslot:
			continue
		if set_slot.has(slot):
			var sid2 := String(set_slot[slot])
			for t in range(int(own_set.get(slot, 0)) + 1, top + 1):
				first_now[0] = t == 1
				add.call(RecipeDB.set_step(sid2, slot, t), "the %s %s" % [BuildAds.set_title(sid2), String(ItemDB.SLOT_NAMES[slot]).to_lower()])
				first_now[0] = false
		else:
			for l in ck["lines"]:
				if l["kind"] == "lane" and String(l["slot"]) == slot:
					for t in range(int(l["tier"]) + 1, top + 1):
						add.call(RecipeDB.lane_step(slot, t), "the %s %s" % [String(l["name"]), String(ItemDB.SLOT_NAMES[slot]).to_lower()])
	# the mutations it seeks
	for m in ck["muts"]:
		if not bool(m["have"]):
			add.call(RecipeDB.mutation_cost(String(m["id"])), String(m["name"]))
	# v0.9.91 (D2): the exotic's trophies and place materials, until it is owned
	if not up.is_empty() and not stash.any(func(it): return String(it.get("base", "")) == String(up["id"]) and available_to_owner(it)):
		add.call(exotic_cost(String(up["id"])), String(up["name"]))
	return out


## How fast a kind of material comes, for telling which is scarcest: per five threat levels.
const NEED_RATE := {"trophy": 1.0, "place": 3.0, "mutant": 1.8, "rare": 0.25}


## What a build still lacks, the scarcest first: [{id, name, need, have, short, places, for, runs}].
## `have` is what the truck holds toward it (a theme's mix counts what the single needs leave over); `runs` is
## the shortfall over how fast that kind comes; `places` where it drops (a mutant's: where its kind is favoured).
func ad_needs(ad: Dictionary) -> Array:
	if ad.is_empty():
		return []
	memo_begin()
	var key := "needs|%s|%d|%d|%d|%d|%d" % [String(ad.get("id", "")), ad.hash(), _owner, stash.size(), _rev, named.hash()]
	if not _memo.has(key):
		_memo[key] = _ad_needs(ad)
	var out: Array = (_memo[key] as Array).duplicate(true)
	memo_end()
	return out


func _ad_needs(ad: Dictionary, all := false) -> Array:
	var bill := ad_bill(ad)
	var left := named.duplicate()
	var out := []
	# single materials first, then a theme's mix from what they leave
	for pass_i in 2:
		for k in bill:
			if RecipeDB.is_pool(k) != (pass_i == 1):
				continue
			var need := int(bill[k][0])
			var have := 0
			if pass_i == 0:
				have = mini(need, int(left.get(k, 0)))
				left[k] = int(left.get(k, 0)) - have
			else:
				for pid in RecipeDB.pool_ids(k):
					var take := mini(need - have, int(left.get(pid, 0)))
					left[pid] = int(left.get(pid, 0)) - take
					have += take
			if need - have <= 0 and not all:
				continue
			var fam := RecipeDB.family(k)
			# v0.9.90: what the set pieces not built yet wait on comes before anything scarcer. A test career hunted its
			# keystone's trophies for 7.5 hours with four set pieces one Crater Glass each from being built.
			var first_short := clampi(int(bill[k][3]) - have, 0, need - have) if (bill[k] as Array).size() > 3 else 0
			out.append({"id": k, "name": RecipeDB.mat_name(k), "need": need, "have": have, "short": need - have, "places": RecipeDB.places(k), "first": first_short,
				"for": String(bill[k][1]) + ((" and %d more" % ((bill[k][2] as Dictionary).size() - 1)) if (bill[k][2] as Dictionary).size() > 1 else ""),
				"runs": float(need - have) / float(NEED_RATE.get(fam, 1.0))})
	out.sort_custom(func(a, b):
		if (int(a["first"]) > 0) != (int(b["first"]) > 0):
			return int(a["first"]) > 0
		return float(a["runs"]) > float(b["runs"]))
	return out


## What one cost still lacks of the named materials, the scarcest first: [{id, name, need, have, short, places}]
## (as ad_needs, for a single recipe: a keystone built by hand).
func cost_needs(cost: Dictionary) -> Array:
	var out := []
	for k in cost:
		if not (RecipeDB.has(k) or RecipeDB.is_pool(k)):
			continue
		var need := int(cost[k])
		var have := mini(need, named_count(k))
		if need - have <= 0:
			continue
		out.append({"id": k, "name": RecipeDB.mat_name(k), "need": need, "have": have, "short": need - have, "places": RecipeDB.places(k),
			"runs": float(need - have) / float(NEED_RATE.get(RecipeDB.family(k), 1.0))})
	out.sort_custom(func(a, b): return float(a["runs"]) > float(b["runs"]))
	return out


## v0.9.89 (Next Steps Survey B2): how far a run's materials bring MY BUILD. For each material its bill asks
## for that the run banked some of: [{id, name, got, have, need}], the scarcest first. `banked`: {id: count}.
func my_build_haul(banked: Dictionary) -> Array:
	var ad := my_build()
	if ad.is_empty() or banked.is_empty():
		return []
	var out := []
	for n in _ad_needs(ad, true):
		var got := 0
		if RecipeDB.is_pool(String(n["id"])):
			for pid in RecipeDB.pool_ids(String(n["id"])):
				got += int(banked.get(pid, 0))
		else:
			got = int(banked.get(String(n["id"]), 0))
		if got > 0:
			out.append({"id": n["id"], "name": n["name"], "got": got, "have": int(n["have"]), "need": int(n["need"])})
	return out


## How many things the hands could build for MY BUILD right now with what the truck holds: a set piece, a lane part,
## the keystone, or the next tier of a part it owns.
func my_build_ready() -> int:
	var ad := my_build()
	if ad.is_empty():
		return 0
	return eightball_craft_plan(ad).filter(func(st): return String(st.get("kind", "")) in ["set", "lane", "key", "raise"]).size()


## v0.9.89 (Next Steps Survey B3): where what MY BUILD still lacks drops, for the Map's pins:
## {dest: {"count": the shortfall summed, "needs": [{id, name, short, for}]}}. A place's own material and trophy,
## and a theme's mix at every place of the theme. A mutant's material drops anywhere, so it marks no place
## (`mutants`: list it where its kind is favoured). {} with no MY BUILD or nothing lacking.
func my_build_places(mutants := false) -> Dictionary:
	var out := {}
	var ad := my_build()
	if ad.is_empty():
		return out
	for n in ad_needs(ad):
		if not mutants and RecipeDB.family(String(n["id"])) == "mutant":
			continue
		for d in n["places"]:
			if not out.has(d):
				out[d] = {"count": 0, "needs": []}
			out[d]["count"] = int(out[d]["count"]) + int(n["short"])
			(out[d]["needs"] as Array).append({"id": n["id"], "name": n["name"], "short": int(n["short"]), "for": n["for"]})
	return out


## v0.9.89 (Next Steps Survey B5): which builds on the 8-Ball's list ask for a material, for the Craft tab's
## MATERIALS page: {material: [{build, mine, need, have, short, for}]}. The key is a named material, a theme's mix
## ("tro@armor") or an exotic material; `have` is what the truck holds toward that build's need.
func material_demand() -> Dictionary:
	var out := {}
	for g in goals():
		if goal_kind(g) != "gear":
			continue
		var fid := int(g.get("for", 0))
		var ad := BuildAds.get_ad(String(g.get("ad", "")))
		if ad.is_empty():
			continue
		var product := String(ad.get("product", ad.get("id", "")))
		if fid > 0:
			product += " (%s)" % order_for_name(fid).capitalize()
		var mine := is_wear_order(g)
		var needs_arr = _owner_call(fid, func(): return _ad_needs(ad, true))
		for n in (needs_arr if needs_arr is Array else []):
			var k := String(n["id"])
			if not out.has(k):
				out[k] = []
			(out[k] as Array).append({"build": product, "mine": mine, "need": int(n["need"]), "have": int(n["have"]), "short": int(n["short"]), "for": String(n["for"])})
		var up := BuildAds.upgrade(ad)
		var xid := String(up.get("id", "")) if not up.is_empty() else ""
		var ex := ExoticDB.get_exotic(xid) if xid != "" else {}
		if not ex.is_empty():
			if not stash.any(func(it): return String(it.get("base", "")) == xid):
				var mat := String(ex["material"])
				var need := int(exotic_cost(xid).get(mat, 0))
				if need > 0:
					var have := mini(need, int(exo_mats.get(mat, 0)))
					if not out.has(mat):
						out[mat] = []
					(out[mat] as Array).append({"build": product, "mine": mine, "need": need, "have": have, "short": need - have, "for": String(up.get("name", ex.get("name", "its exotic")))})
	return out


## Where to go for a material a build lacks: an open place it drops at, the build's home first.
func need_dest(need: Dictionary, home: String) -> String:
	var places: Array = need.get("places", [])
	# v0.9.90: a boss's drop is hunted where the kit beats the boss, when there is such a place among them
	var boss := RecipeDB.family(String(need.get("id", ""))) in ["trophy", "rare"]
	if places.has(home) and dest_unlocked(home) and not (boss and boss_out_of_reach(home)):
		return home
	var dry := ""
	for d in places:
		if dest_unlocked(String(d)):
			if boss and boss_out_of_reach(String(d)):
				if dry == "":
					dry = String(d)
				continue
			return String(d)
	if dry != "":
		return dry
	if places.is_empty() or RecipeDB.family(String(need.get("id", ""))) == "mutant":
		var anywhere := home if dest_unlocked(home) else destination      # (it drops anywhere; a mutant's only drops more where its kind is favoured)
		if boss and boss_out_of_reach(anywhere):
			var best := -1
			for d in WorldDB.DEST_ORDER:
				if dest_unlocked(String(d)) and not boss_out_of_reach(String(d)) and int(best_threat_at.get(d, 0)) > best:
					best = int(best_threat_at.get(d, 0))
					anywhere = String(d)
		return anywhere
	return ""                                # (it drops only where the truck cannot go yet)


## Every named material every build on the 8-Ball's list lacks, by place: {dest: [{id, name, short, for, build}]}.
## A material that drops anywhere is listed under "" .
func needs_by_place() -> Dictionary:
	var out := {}
	var seen := {}
	for g in goal_list("eb"):
		if goal_kind(g) != "gear":
			continue
		var fid := int(g.get("for", 0))
		var ad := BuildAds.get_ad(String(g.get("ad", "")))
		if ad.is_empty():
			continue
		var needs_arr = _owner_call(fid, func(): return ad_needs(ad))
		var build_lbl := String(ad.get("product", ad.get("id", "")))
		if fid > 0:
			build_lbl += " (%s)" % order_for_name(fid).capitalize()
		for n in (needs_arr if needs_arr is Array else []):
			var key := "%s|%d|%s" % [String(ad.get("id", "")), fid, String(n["id"])]
			if seen.has(key):
				continue
			seen[key] = true
			var places: Array = n["places"] if not (n["places"] as Array).is_empty() else [""]
			for d in places:
				if not out.has(d):
					out[d] = []
				out[d].append({"id": n["id"], "name": n["name"], "short": n["short"], "for": n["for"], "build": build_lbl})
	return out

func ad_plan(ad: Dictionary) -> Array:
	var out := []
	var home: String = ad["dest"]
	if String(ad.get("only", "")) != "":                     # v0.9.47: an order for one part: its lane at the tier, then the rolls
		var os := String(ad["only"])
		var ol := String(ad["lanes"][os])
		var otop := order_tier()
		var have := stash.any(func(it): return item_slot(it) == os and item_lane(it) == ol and item_tier(it) >= otop and not _is_keystone(it) and not is_exotic(it))
		out.append({"kind": "lanes", "text": "%s %s AT T%d" % [BuildAds.lane_name(ol).to_upper(), String(ItemDB.SLOT_NAMES[os]).to_upper(), otop],
			"dest": home, "done": have, "farm": true, "missing": [] if have else [BuildAds.lane_name(ol)]})
		if ad_has_wants(ad):
			out.append(_wants_step(ad, home))
		return out
	# fuels: the still blueprint (farmed where it drops), then the still (Production)
	# v0.9.90 (E1): as many of them as its chassis has tanks (a one-tank build's second fuel was a step of its plan,
	# and its still blueprint a run's errand)
	var carry := build_tanks(ad)
	for fi in (ad["fuels"] as Array).size():
		if fi >= carry:
			break
		var f: String = ad["fuels"][fi]
		var fname := BuildAds.fuel_name(f)
		if fuel_built(f):
			out.append({"kind": "fuel", "text": "%s STILL" % fname, "dest": "", "done": true, "farm": false})
		elif not still_blueprints.has(f):
			var bp: Dictionary = FuelDB.FUELS[f].get("blueprint", {})
			var bd := String(bp.get("dest", ""))
			out.append({"kind": "fuel", "text": "%s STILL BLUEPRINT: REACH THREAT %d AT %s" % [fname, int(bp.get("threat", 0)), BuildAds.dest_name(bd)],
				"dest": bd, "done": false, "farm": bd != "", "fuel": f})
		else:
			out.append({"kind": "fuel", "text": "BUILD A %s STILL (PRODUCTION)" % fname, "dest": "", "done": false, "farm": false, "fuel": f})
	# v0.9.88: the named materials it still lacks, the scarcest first: these are what a run is for
	for nd in ad_needs(ad):
		var ndest := need_dest(nd, home)
		var where := BuildAds.dest_name(ndest) if ndest != "" else RecipeDB.source(String(nd["id"]))
		out.append({"kind": "material", "text": "%d %s FOR %s (%s)" % [int(nd["short"]), String(nd["name"]).to_upper(), String(nd["for"]).to_upper(), where.to_upper()],
			"dest": ndest if ndest != "" else String((nd["places"] as Array)[0] if not (nd["places"] as Array).is_empty() else home), "done": false, "farm": true,
			"mat": String(nd["id"]), "short": int(nd["short"]), "for": String(nd["for"])})
	# the set (v0.8.8: a custom build may have none; v0.9.2: or two). v0.9.88: its pieces are built, not found.
	var ck := BuildAds.check(ad)
	for st in ck["sets"]:
		var sd := RecipeDB.set_home(String(st["id"]))
		if sd == "":
			sd = home
		out.append({"kind": "set", "text": "%d OF %d %s PIECES (BUILT WITH %s, FROM %s)" % [int(st["have"]), int(st["need"]), String(st["name"]).to_upper(),
			RecipeDB.mat_name(RecipeDB.place_id(sd)).to_upper(), BuildAds.dest_name(sd).to_upper()],
			"dest": sd, "done": int(st["have"]) >= int(st["need"]), "farm": false})
	# lanes at the order's tier (v0.9.32: T5 from best threat 24; T5 is crafted, never dropped)
	var top := order_tier()
	var missing := []
	var lanes := 0
	for l in ck["lines"]:
		if l["kind"] == "lane":
			lanes += 1
			if int(l["tier"]) < top:
				missing.append("%s %s" % [l["name"], ItemDB.SLOT_NAMES[l["slot"]]])
	out.append({"kind": "lanes", "text": "PARTS AT T%d: %d OF %d (BUILT AT THE WORKBENCH)" % [top, lanes - missing.size(), lanes],
		"dest": home, "done": missing.is_empty(), "farm": false, "missing": missing})
	if ad_has_wants(ad):                                     # v0.9.47: the rolls the order asks for
		out.append(_wants_step(ad, home))
	# the keystone
	if BuildAds.key_slot(ad) != "":
		var kid := BuildAds.key_id(ad)
		var have := false
		for l in ck["lines"]:
			if l["kind"] == "keystone":
				have = bool(l["have"])
		out.append({"kind": "keystone", "text": "%s KEYSTONE (BUILT: %s)" % [BuildAds.keystone_name(kid), cost_text(keystone_cost(kid))],
			"dest": home, "done": have, "farm": false})
	# the exotic upgrade
	var up := BuildAds.upgrade(ad)
	if not up.is_empty():
		var xid: String = up["id"]
		var owned := stash.any(func(it): return String(it.get("base", "")) == xid)
		var ex := ExoticDB.get_exotic(xid)
		var fac: String = ex["faction"]
		var turf := faction_dest(fac)
		var mat: String = ex["material"]
		var need_mat := int(exotic_cost(xid).get(mat, 0))
		if owned:
			out.append({"kind": "exotic", "text": "%s (EXOTIC)" % up["name"], "dest": "", "done": true, "farm": false})
		elif not exotic_blueprints.has(xid) and not can_buy_exotic_blueprint(xid):
			out.append({"kind": "exotic", "text": "%s BLUEPRINT: %s LEVEL %d AND %d FAVOR (HAVE LEVEL %d, %d)" % [up["name"], WorldDB.FACTIONS[fac]["name"],
				int(ExoticDB.RANK_LEVEL[int(ex["rank"])]), exotic_favor_cost(xid), Market.rep_level(fac), int(float(favor.get(fac, 0.0)))],
				"dest": turf, "done": false, "farm": turf != "", "exo": xid})
		elif int(exo_mats.get(mat, 0)) < need_mat:
			var md := String(ExoticDB.MATERIALS[mat]["dest"])
			out.append({"kind": "exotic", "text": "%s FOR %s: %d OF %d (FROM THREAT %d AT %s)" % [ExoticDB.MATERIALS[mat]["name"], up["name"], int(exo_mats.get(mat, 0)), need_mat,
				ExoticDB.DROP_FROM, BuildAds.dest_name(md)], "dest": md, "done": false, "farm": true, "exo": xid})
		else:
			out.append({"kind": "exotic", "text": "%s: %s (CRAFT > EXOTICS)" % [up["name"], "BUY THE BLUEPRINT AND CRAFT IT" if not exotic_blueprints.has(xid) else "CRAFT IT"],
				"dest": "", "done": false, "farm": false, "exo": xid})
	# the mutations it seeks. v0.9.88: a mutation is chosen and paid for with its mutant material (the materials are
	# listed above, where a run can get them); v0.9.89: so this step is the hands' to do, not a run's
	for m in ck["muts"]:
		out.append({"kind": "mutation", "text": "%s ON A PART OF THE BUILD (REFINE > MUTATE: %s)" % [String(m["name"]).to_upper(), cost_text(RecipeDB.mutation_cost(String(m["id"])))],
			"dest": home, "done": bool(m["have"]), "farm": false})
	return out


## The step the 8-Ball works on: the first one not done that a run can get at an open
## destination. {dest, why, step (index or -1), locked: [names skipped]}. With nothing left to farm
## it farms the build's home for better rolls.
func ad_next_step(ad: Dictionary) -> Dictionary:
	var plan := ad_plan(ad)
	var locked := []
	var locked_ids := []
	var waits := []                          # v0.9.90 (B5): what no run of this kit can reach yet, in words
	for i in plan.size():
		var st: Dictionary = plan[i]
		if st["done"] or not st["farm"]:
			continue
		var d := String(st["dest"])
		if not WorldDB.DESTINATIONS.has(d):
			continue
		if not dest_unlocked(d):
			if not locked.has(BuildAds.dest_name(d)):
				locked.append(BuildAds.dest_name(d))
				locked_ids.append(d)
			continue
		var wait := step_out_of_reach(st)
		if wait != "":
			if not waits.has(wait):
				waits.append(wait)
			continue
		# v0.9.88: a scarcer material waits at a place that is not open: opening it is the order's job first
		var open_first := {"kind": "unlock", "dest": String(locked_ids[0])} if not locked_ids.is_empty() else {}
		return {"dest": d, "why": String(st["text"]).to_lower() + _waits_text(waits), "step": i, "locked": locked, "sub": _step_sub_goal(st), "open": open_first, "waits": waits,
			"mat": String(st.get("mat", "")), "opens": _unlock_goals(locked_ids)}
	var home: String = ad["dest"] if dest_unlocked(ad["dest"]) else destination
	# v0.9.84: with nothing left to farm, what is left is bought (it said "better rolls at <the build's home>")
	var why := "everything it can farm is in: what it still asks for is bought"
	if not locked.is_empty():
		why = "%s isn't open yet; everything else it can farm is in" % " or ".join(PackedStringArray(locked))
	# v0.9.23: with nothing left to farm, a still to build or an exotic to craft is the hands' job
	var sub := {}
	for st in plan:
		if not bool(st["done"]) and String(st["kind"]) in ["fuel", "exotic"]:
			sub = _step_sub_goal(st)
			break
	# v0.9.80: a step's place is not open: opening it is the order's next job. It was skipped for "better rolls"
	# (436 runs of a session, for want of one reputation level).
	var open := {"kind": "unlock", "dest": String(locked_ids[0])} if not locked_ids.is_empty() else {}
	return {"dest": home, "why": why, "step": -1, "locked": locked, "sub": sub, "open": open, "waits": waits, "opens": _unlock_goals(locked_ids)}


## v0.9.90 (B1): the truck engine that opens a place is paid like MY BUILD's first tier while there is a build to
## work for: out of THE HANDS KEEP, once the first two armors are bought. The first engine is 500 Sprinkles; saving
## it over the reserve's 5,000 took two test careers an hour and a half of the first hours' runs.
func _engine_floor() -> int:
	if my_build().is_empty() or kit_hands == "off" or eightball.is_empty():
		return _eb_floor()
	return first_tier_floor(_eb_floor())


## The set pieces in the stash that are this owner's to use: {base: true}. One walk of the stash for a state of it
## (a plan asks for every piece of every build on the list: with 1,000 parts that was 90 ms of a run's start).
var _osb_key := ""
var _osb_val := {}
func _owned_set_bases() -> Dictionary:
	var key := "%d|%d|%d" % [_rev, stash.size(), _owner]
	if key != _osb_key:
		_osb_key = key
		_osb_val = {}
		for it in stash:
			if item_set(it) != "" and available_to_owner(it):
				_osb_val[String(it.get("base", ""))] = true
	return _osb_val


## v0.9.90: the favor a set piece's blueprint asks is the order's job, before anything else it flies for. The
## 8-Ball flew for named materials only; favor came with them when the set's home was where it hunted. A test
## career had its home's material in hand after four runs there and favor for one blueprint: its other four
## pieces waited while it hunted the keystone's trophies elsewhere. {} when no piece waits on favor.
func _set_favor_goal(ad: Dictionary) -> Dictionary:
	if ad.is_empty():
		return {}
	var xslot := build_xslot(ad)
	var kslot := BuildAds.key_slot(ad)
	var owned := _owned_set_bases()
	for w in BuildAds.set_wants(ad):
		var sid := String(w[0])
		if not SetDB.SETS.has(sid):
			continue
		var fac := set_faction(sid)
		if fac == "" or faction_dest(fac) == "":
			continue
		var have := 0
		var missing := []
		for piece in SetDB.SETS[sid]["pieces"]:
			var slot := String(ItemDB.part_def(piece).get("slot", ""))
			if slot == kslot or slot == xslot:
				continue
			if set_blueprints.has(piece) or owned.has(String(piece)):
				have += 1
			else:
				missing.append(String(piece))
		if have >= int(w[1]) or missing.is_empty():
			continue
		var cost := int(set_blueprint_cost(String(missing[0])).get("favor", 0))
		if cost > 0 and float(favor.get(fac, 0.0)) < float(cost):
			return {"kind": "favor", "fac": fac, "amount": cost}
	return {}


## v0.9.91: whether MY BUILD's exotic waits for its parts' tiers (Balance.EXOTIC_AFTER_TIER): a worn part of the
## build (a set piece or a stand-in) is under that tier and could be forged up.
func exotic_waits_for_tiers() -> bool:
	var want := mini(int(Balance.EXOTIC_AFTER_TIER), max_craft_tier())
	if want <= 1 or kit_hands == "off":
		return false
	var ad := my_build()
	if ad.is_empty():
		return false
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if it.is_empty() or _is_keystone(it) or is_exotic(it) or build_role(it, ad) == "":
			continue
		if item_tier(it) < want and can_forge_up(it):
			return true
	return false


## v0.9.90: every place a build's steps wait at that is not open, as goals, in the plan's order. Only the first
## was the order's job. A test career's fuel waited behind the truck engine (20 Scrap it did not have) and its
## set's home behind best threat 6, which a run could reach: for five and a half hours it flew for neither.
func _unlock_goals(ids: Array) -> Array:
	var out := []
	for d in ids:
		out.append({"kind": "unlock", "dest": String(d)})
	return out


# ----------------------------------------------------------------------- v0.9.90: only what a run can reach
## Career Progression Survey B5. Of the 1,027 runs eight test careers flew before their first boss kill, 639 were
## flown for trophies or Black Ichor while the truck left before the boss, and 151 for a still blueprint's threat
## the kit could not hold (107 of them to "reach threat 12 at the Flesh Farms", ending at 3.7 on average).

## Whether the Shoggoth's truck stays to meet the first boss there with the kit as it is: with the Remote off (your
## own hands), with the truck on ONLY WHEN HURT, at a threat from the first boss up, or on AUTO once it stays while
## it is winning (a build it has beaten a boss with) or its careful threat is the boss's or more.
func truck_meets_boss(dest: String) -> bool:
	var first := BossDB.next_beat(0)
	if first <= 0:
		return false
	if not remote_on:
		return true
	if remote_truck == 0.0:
		return true
	if remote_truck > 0.0:
		return remote_truck >= float(first)
	var t := remote_auto_trigger(dest)
	return t <= 0.0 or t >= float(first)


## Why no run of this kit can do a plan's step yet ("" when one can): a material only a boss drops while the truck
## leaves before the first boss, or a still blueprint's threat the kit does not hold.
func step_out_of_reach(st: Dictionary) -> String:
	var d := String(st.get("dest", ""))
	match String(st.get("kind", "")):
		"material":
			var fam := RecipeDB.family(String(st.get("mat", "")))
			if fam in ["trophy", "rare"] and not truck_meets_boss(d):
				return "the first boss (the truck leaves before it)"
			if fam in ["trophy", "rare"] and boss_out_of_reach(d):
				return "a kit that holds %.1f at %s, to beat its boss (it holds %.1f)" % [boss_wait_hold(d), BuildAds.dest_name(d), _dry_hold(d)]
		"fuel":
			var f := String(st.get("fuel", ""))
			if f != "" and not still_blueprints.has(f) and remote_on and remote_truck < 0.0:
				var bp: Dictionary = FuelDB.FUELS[f].get("blueprint", {})
				var bt := int(bp.get("threat", 0))
				var hold := int(floor(hold_for_power(kit_power(compute_loadout()), d, true)))
				if bt > 0 and hold < bt:
					return "a kit that holds threat %d at %s, for the %s still blueprint (it holds about %d)" % [bt, BuildAds.dest_name(d), BuildAds.fuel_name(f), hold]
	return ""


## v0.9.90 (B5, the other half): the truck stays for the boss and the kit cannot kill it. An order's step never
## pauses on luck, so a test career flew 110 runs over 7.5 hours for "5 armor trophies" at the Rust Flats and killed
## no boss there. A run flown for a boss's drop (a trophy, Black Ichor) that kills no boss is a dry run. After
## DRY_RUNS in a row at a place the step waits for a better kit: one the score says holds DRY_HOLD threat levels
## more there than the kit of the last dry run. Then it gets one run each time the kit has grown that much. A boss
## killed there clears it.
const DRY_RUNS := 3
const DRY_HOLD := 1.5
var _run_boss := ""                      # the place, when this run is flown for a boss's drop
var _dh_key := ""
var _dh_val := {}


## The threat the worn kit holds at a place by the score, worked out once for a state of the stash.
func _dry_hold(dest: String) -> float:
	var key := "%d|%d|%d" % [_rev, stash.size(), equipped.hash()]
	if key != _dh_key:
		_dh_key = key
		_dh_val = {}
	if not _dh_val.has(dest):
		_dh_val[dest] = holds_for(compute_loadout(), dest)
	return float(_dh_val[dest])


func boss_out_of_reach(dest: String) -> bool:
	if eightball.is_empty() or dest == "":
		return false
	var need := boss_wait_hold(dest)
	return need > 0.0 and _dry_hold(dest) < need


## The threat the kit has to hold at a place for a boss's drop there to get a run (0 when nothing waits): DRY_HOLD
## over the most it held at any place where DRY_RUNS runs in a row killed no boss. A kit that could not beat a boss
## where it holds 5.6 is not sent to try three more where it holds 5.2: a theme's trophies and Black Ichor drop at
## several places, and a test career flew three dry runs at each of eight, an hour and a half of them.
func boss_wait_hold(_dest := "") -> float:
	var need := 0.0
	if eightball.is_empty():
		return need
	var dry: Dictionary = eightball.get("dry", {})
	for p in dry:
		if int((dry[p] as Dictionary).get("n", 0)) >= DRY_RUNS:
			need = maxf(need, float(dry[p].get("hold", 0.0)) + DRY_HOLD)
	return need


func _boss_run_done(dest: String, killed: bool, key := "dry") -> void:
	if eightball.is_empty() or dest == "":
		return
	var dry: Dictionary = eightball.get(key, {})
	if killed:
		dry.erase(dest)
	else:
		dry[dest] = {"n": int((dry.get(dest, {}) as Dictionary).get("n", 0)) + 1, "hold": _dry_hold(dest)}
	eightball[key] = dry


## The same for a push past your best threat (a threat goal's run) that did not pass it: {place: {n, hold}}.
func push_out_of_reach(dest: String) -> bool:
	if eightball.is_empty() or dest == "":
		return false
	var e: Dictionary = (eightball.get("dry_push", {}) as Dictionary).get(dest, {})
	return int(e.get("n", 0)) >= DRY_RUNS and _dry_hold(dest) < float(e.get("hold", 0.0)) + DRY_HOLD


func push_wait_hold(dest: String) -> float:
	var e: Dictionary = (eightball.get("dry_push", {}) as Dictionary).get(dest, {}) if not eightball.is_empty() else {}
	return float(e.get("hold", 0.0)) + DRY_HOLD if int(e.get("n", 0)) >= DRY_RUNS else 0.0


## v0.9.90 (E2): a finished MY BUILD with no build below it is flown where it has gone deepest, to go deeper: the
## place with your best threat (the nearest on a tie). {} with no map open.
func _depth_plan() -> Dictionary:
	var best_d := ""
	var best := -1
	for d in WorldDB.DEST_ORDER:
		if dest_unlocked(d) and int(best_threat_at.get(d, 0)) > best:
			best = int(best_threat_at.get(d, 0))
			best_d = String(d)
	if best_d == "":
		return {}
	return {"dest": best_d, "why": "MY BUILD is finished: flying it for depth at %s (best threat %d there)" % [BuildAds.dest_name(best_d), best], "start": "push"}


## What the 8-Ball's line adds about steps it has put off ("" with none).
func _waits_text(waits: Array) -> String:
	return "" if waits.is_empty() else "; waiting on %s" % " and ".join(PackedStringArray(waits.slice(0, 2)))


## v0.9.23: the goal behind an order's step: a still for a fuel step, the exotic for an exotic step;
## {} for a part step (farmed as gear).
func _step_sub_goal(st: Dictionary) -> Dictionary:
	if String(st["kind"]) == "fuel" and st.has("fuel"):
		return {"kind": "still", "fuel": String(st["fuel"])}
	if String(st["kind"]) == "exotic" and st.has("exo"):
		return {"kind": "exo", "exo": String(st["exo"]), "count": 1}
	return {}


## A faction's turf (its destination).
func faction_dest(fac: String) -> String:
	for d in WorldDB.DEST_ORDER:
		if Market.faction_of_dest(d) == fac:
			return d
	return ""


## v0.9.38: the factions whose favor a goal on any list still has to pay: a build's exotic or set
## blueprints not bought yet, an exotic goal's blueprint, a favor step. The 8-Ball buys no pick there.
func favor_wanted() -> Dictionary:
	var out := {}
	for which in goal_lists():
		for g in goal_list(which):
			if goal_paused(g):
				continue
			match goal_kind(g):
				"gear":
					var ad := BuildAds.get_ad(String(g.get("ad", "")))
					if ad.is_empty():
						continue
					var xid := String(BuildAds.upgrade(ad).get("id", ""))
					if xid != "" and not exotic_blueprints.has(xid) and not stash.any(func(it): return String(it.get("base", "")) == xid):
						out[exotic_seller(xid) if exotic_seller(xid) != "" else String(ExoticDB.get_exotic(xid).get("faction", ""))] = true
					for w in BuildAds.set_wants(ad):
						var sid := String(w[0])
						if not SetDB.SETS.has(sid):
							continue
						var own := {}
						for it in stash:
							if item_set(it) == sid:
								own[String(it.get("base", ""))] = true
						if own.size() >= int(w[1]):
							continue
						for piece in SetDB.SETS[sid]["pieces"]:
							if not own.has(piece) and not set_blueprints.has(piece) and set_faction(sid) != "":
								out[set_faction(sid)] = true
								break
				"exo":
					var eid := String(g.get("id", g.get("exotic", "")))
					if eid != "" and not exotic_blueprints.has(eid):
						out[exotic_seller(eid) if exotic_seller(eid) != "" else String(ExoticDB.get_exotic(eid).get("faction", ""))] = true
				"favor":
					out[String(g.get("fac", ""))] = true
	out.erase("")
	return out


# ----------------------------------------------------------------------- v0.7.12: equip best
## Parts you could put on a slot: yours, not on a cat (at home or away).
func _wearable(slot: String) -> Array:
	if _memo_depth > 0:
		var key := "wr|%s|%d|%d" % [slot, _owner, stash.size()]
		if not _memo.has(key):
			_memo[key] = _wearable_now(slot)
		return (_memo[key] as Array).duplicate()
	return _wearable_now(slot)


func _wearable_now(slot: String) -> Array:
	var out := []
	for it in stash:
		if item_slot(it) != slot:
			continue
		if _owner > 0:
			if available_to_owner(it) and not part_out(int(it["uid"])):    # v0.8.2: a cat's order
				out.append(it)
		elif crew_of(int(it["uid"])).is_empty():
			out.append(it)
	return out


func _is_keystone(it: Dictionary) -> bool:
	return not it.is_empty() and ItemDB.part_def(String(it.get("base", ""))).has("keystone")


## The kit's power with these parts and tanks worn (nothing is changed).
func _power_with(eq: Dictionary, tk: Array) -> float:
	var se := equipped
	var st := tanks
	equipped = eq
	tanks = tk.duplicate(true)
	_on_paper = true                             # v0.9.74: it told you "One exotic at a time: ... went back to the stash" about a kit nobody wore
	_fix_tanks()
	_on_paper = false
	var p := kit_power(compute_loadout())
	equipped = se
	tanks = st
	return p


## v0.9.86, the score: the threat the kit you wear holds at a place (the one picked on the Map by default).
## One number for the whole kit: the sheet's power and what the sheet cannot see (ScoreFit), put on the scale
## the Shoggoth's marks are on.
func kit_holds(dest := "") -> float:
	return holds_for(compute_loadout(), dest)


func holds_for(lo: Dictionary, dest := "") -> float:
	return hold_for_power(kit_power(lo), dest if dest != "" else destination, true)


## The kit's score with these parts and tanks worn (nothing is changed).
func _holds_with(eq: Dictionary, tk: Array) -> float:
	return hold_for_power(_power_with(eq, tk), destination, true)


## What wearing this part instead of the one in its slot does to the threat the kit holds: +0.4 is four tenths
## of a threat level more. 0 for the worn part and for anything that isn't a gun part. Worked out once per part
## per change. (v0.9.24 to v0.9.85: a share of the sheet's power, +12%, which could not see a set, a keystone, an
## exotic or a mutation.)
var _score_cache := {"rev": -1, "dest": "", "owner": -1, "eq": 0, "base": 0.0, "by": {}}


func part_score(it: Dictionary) -> float:
	if it.is_empty():
		return 0.0
	var slot := item_slot(it)
	if not ItemDB.SLOTS.has(slot):
		return 0.0
	var uid := int(it["uid"])
	if int(equipped.get(slot, 0)) == uid:
		return 0.0
	var eq_h := equipped.hash()
	if int(_score_cache["rev"]) != _rev or String(_score_cache["dest"]) != destination or int(_score_cache.get("owner", -1)) != _owner or int(_score_cache.get("eq", 0)) != eq_h:
		_score_cache = {"rev": _rev, "dest": destination, "owner": _owner, "eq": eq_h, "base": kit_holds(), "by": {}}
	var by: Dictionary = _score_cache["by"]
	if by.has(uid):
		return float(by[uid])
	var eq := equipped.duplicate()
	eq[slot] = uid
	var sc := _holds_with(eq, tanks) - float(_score_cache["base"])
	by[uid] = sc
	return sc


## "+0.4" / "-1.2" / "" (the worn part, or no change you would see).
func part_score_text(it: Dictionary) -> String:
	var sc := part_score(it)
	if absf(sc) < 0.05:
		return ""
	return "%+.1f" % sc


## The header's line for the kit: what it should hold at the place picked, and what the Shoggoth has seen it do.
func kit_holds_text(dest := "") -> String:
	var d := dest if dest != "" else destination
	var lo := compute_loadout()
	var flown := shog_hold(lo, d)
	return "%.1f%s" % [holds_for(lo, d), (" (flown here: lasted to %.1f)" % flown) if flown >= 0.0 else " (not flown here yet)"]


## Each set's count worn (slots only).
func _set_counts(eq: Dictionary) -> Dictionary:
	var c := {}
	for slot in ItemDB.SLOTS:
		var sid := item_set(find_item(int(eq.get(slot, 0))))
		if sid != "":
			c[sid] = int(c.get(sid, 0)) + 1
	return c


static func _set_step(n: int) -> int:
	return 5 if n >= 5 else (4 if n >= 4 else (3 if n >= 3 else (2 if n >= 2 else 0)))          # v0.9.72: the five-piece bonus counts (it stopped at 4)


## EQUIP BEST with no order: the parts that give the kit the most power
## (kit_power, the number the crew and the Shoggoth judge kits by), slot by slot, a few passes.
## It keeps a worn keystone, never drops a set below the bonus it has reached (power can't see
## set mechanics), leaves fuels alone and never takes a part from a cat. {eq, tanks, before, after}.
func plan_best_power() -> Dictionary:
	var eq := equipped.duplicate()
	var tk: Array = tanks.duplicate(true)
	var before := _power_with(eq, tk)
	var best := before
	var floor_steps := {}
	var sc := _set_counts(eq)
	for sid in sc:
		floor_steps[sid] = _set_step(int(sc[sid]))
	for pass_i in 3:
		var moved := false
		for slot in ItemDB.SLOTS:
			if _is_keystone(find_item(int(eq.get(slot, 0)))):
				continue
			var keep := int(eq.get(slot, 0))
			var pick := keep
			for it in _wearable(slot):
				var uid := int(it["uid"])
				if uid == keep or _is_keystone(it):
					continue
				eq[slot] = uid
				var ok := true
				var c2 := _set_counts(eq)
				for sid in floor_steps:
					if _set_step(int(c2.get(sid, 0))) < int(floor_steps[sid]):
						ok = false
				if ok:
					var pw := _power_with(eq, tk)
					if pw > best * 1.0005:
						best = pw
						pick = uid
				eq[slot] = keep
			if pick != keep:
				eq[slot] = pick
				moved = true
		if not moved:
			break
	return {"eq": eq, "tanks": tk, "before": before, "after": best}


## Rank a part for an ad's slot: on the ad's lane first, then tier, then a piece of the ad's set,
## then quality, then a mutation it seeks (v0.9.2), then how many of the ad's affixes it has.
func _ad_rank(it: Dictionary, ad: Dictionary, lane: String) -> int:
	var aff := 0
	var seeks: Array = ad["aff"]
	for a in it.get("affixes", []):
		if seeks.has(String(a.get("id", ""))):
			aff += 1
	var beh := String(it.get("behavior", ""))
	var mut := 5 if beh != "" and (ad.get("mut", []) as Array).has(beh) else 0
	# v0.9.47: a part that has what the order asks of its slot (MUST affixes at the roll asked, the quality
	# floor, a + part) ranks above quality; each MUST it has counts on the way there
	# (v0.9.84: part_meets' own sum, with the MUSTs looked through once: this is asked of every part in the stash)
	var slot := item_slot(it)
	var lack := _musts_lacking(it, ad, slot)
	var meets := it.is_empty() or _is_keystone(it) or is_exotic(it) \
		or (int(it.get("quality", 0)) >= int(ad.get("qmin", 0)) and (not bool(ad.get("plus", false)) or bool(it.get("plus", false))) and lack.is_empty())
	var wants := (50 if meets else 0) + 9 * (ad_musts(ad, slot).size() - lack.size())
	return (100000 if item_lane(it) == lane else 0) + item_tier(it) * 1000 + (100 if BuildAds.set_need(ad, item_set(it)) > 0 else 0) \
		+ wants + int(it.get("quality", 0)) * 10 + mut + aff


## EQUIP BEST for an ad: its keystone, then for every other slot the best part on the ad's lane
## (tier, then a set piece, then quality and the ad's affixes; power breaks ties), enough of its
## set's pieces swapped in to reach the count it wants, 5 for an ad (the cheapest swaps first), its exotic upgrade on the
## igniter if you own it (unless that would break the set) and its fuels in the tanks. Never takes
## a part from a cat. {eq, tanks, before, after}.
func plan_for_ad(ad: Dictionary) -> Dictionary:
	# the kit once for every candidate part, and one 8-Ball run asked for the same plan a dozen times: with
	# 1,000 parts in the stash and six builds on the list the hands took 1.5 s before every run.
	if ad.is_empty():
		return _plan_for_ad(ad)
	memo_begin()                                 # (its own scope when nobody opened one: the stash is walked once a slot)
	var key := "pfa|%s|%d|%d|%d|%d|%d" % [String(ad.get("id", "")), ad.hash(), equipped.hash(), tanks.hash(), _owner, stash.size()]
	if not _memo.has(key):
		_memo[key] = _plan_for_ad(ad)
	var out: Dictionary = (_memo[key] as Dictionary).duplicate(true)
	memo_end()
	return out


func _plan_for_ad(ad: Dictionary) -> Dictionary:
	var eq := equipped.duplicate()
	var tk: Array = tanks.duplicate(true)
	var before := _power_with(eq, tk)
	var kslot := BuildAds.key_slot(ad)
	var kid := BuildAds.key_id(ad)
	var only := String(ad.get("only", ""))                    # v0.9.47: an order for one part
	for slot in ItemDB.SLOTS:
		if only != "" and slot != only:
			continue
		var lane := String(ad["lanes"][slot])
		var cands := _wearable(slot)
		if slot == kslot:
			var keys := cands.filter(func(it): return String(ItemDB.part_def(it["base"]).get("keystone", "")) == kid)
			if not keys.is_empty():
				keys.sort_custom(func(a, b): return part_level(a) > part_level(b))
				eq[slot] = int(keys[0]["uid"])
				continue
		cands = cands.filter(func(it): return not _is_keystone(it) and not String(it["base"]).begins_with("exo_"))
		if cands.is_empty():
			continue
		# v0.9.84: each part ranked once (it was twice), only the parts on the build's lane when there are any
		# (a part on the lane always outranks one off it), and the kit's power worked out only to split a tie
		var on_lane := cands.filter(func(it): return item_lane(it) == lane)
		if not on_lane.is_empty():
			cands = on_lane
		var top_r := -1
		var tops := []
		for it in cands:
			var r := _ad_rank(it, ad, lane)
			if r > top_r:
				top_r = r
				tops = [it]
			elif r == top_r:
				tops.append(it)
		if tops.size() == 1:
			eq[slot] = int(tops[0]["uid"])
			continue
		var best_it: Dictionary = {}
		var best_p := -1.0
		for it in tops:
			var keep := int(eq.get(slot, 0))
			eq[slot] = int(it["uid"])
			var pw := _power_with(eq, tk)
			eq[slot] = keep
			if pw > best_p:
				best_p = pw
				best_it = it
		eq[slot] = int(best_it["uid"])
	if only != "":
		return {"eq": eq, "tanks": tk, "before": before, "after": _power_with(eq, tk)}
	# the set: swap pieces in (cheapest first) until the count it wants is worn (v0.9.2: each set it wants, in
	# order, never taking a slot from a piece of another set it wants)
	for sw_set in BuildAds.set_wants(ad):
		_plan_set_swaps(ad, eq, kslot, String(sw_set[0]), int(sw_set[1]))
	# the exotic upgrade in its slot (any gun slot: v0.8.8 a custom build's, v0.9.0 an ad's too)
	var up := BuildAds.upgrade(ad)
	var xslot := String(up.get("slot", ""))
	if not up.is_empty() and kslot != xslot and xslot in ItemDB.SLOTS:
		var exs := _wearable(xslot).filter(func(it): return String(it["base"]) == String(up["id"]))
		if not exs.is_empty():
			var cur_ig := find_item(int(eq.get(xslot, 0)))
			var cs := item_set(cur_ig)
			if BuildAds.set_need(ad, cs) == 0 or int(_set_counts(eq).get(cs, 0)) > BuildAds.set_need(ad, cs):
				exs.sort_custom(func(a, b): return part_level(a) > part_level(b))
				eq[xslot] = int(exs[0]["uid"])
	_plan_mutations(ad, eq, kslot, xslot)
	return _plan_tanks(ad, eq, tk, kslot, before)


## v0.9.2: swap pieces of one set the ad wants into the planned kit (cheapest first) until `need`
## are worn. Slots holding the keystone are left alone, and so are pieces of another set the ad
## wants, unless that set has more on than it needs.
func _plan_set_swaps(ad: Dictionary, eq: Dictionary, kslot: String, sid: String, need: int) -> void:
	var counts := _set_counts(eq)
	var have := int(counts.get(sid, 0))
	if have < need:
		var swaps := []
		var xslot := build_xslot(ad)
		for slot in ItemDB.SLOTS:
			if slot == kslot and _is_keystone(find_item(int(eq.get(slot, 0)))):
				continue
			var cur_set := item_set(find_item(int(eq.get(slot, 0))))
			if cur_set == sid or BuildAds.set_need(ad, cur_set) > 0 and int(counts.get(cur_set, 0)) <= BuildAds.set_need(ad, cur_set):
				continue
			var lane := String(ad["lanes"][slot])
			var pieces := _wearable(slot).filter(func(it): return item_set(it) == sid)
			if pieces.is_empty():
				continue
			var best_piece: Dictionary = pieces[0]     # (v0.9.84: one pass; it sorted them all for the first)
			var best_r := _ad_rank(best_piece, ad, lane)
			for i in range(1, pieces.size()):
				var r := _ad_rank(pieces[i], ad, lane)
				if r > best_r:
					best_r = r
					best_piece = pieces[i]
			var cur := find_item(int(eq.get(slot, 0)))
			var cost := (_ad_rank(cur, ad, lane) if not cur.is_empty() else 0) - best_r
			if slot == xslot:
				cost += 100000000                # v0.9.90 (C2): the exotic's slot last, only when the count cannot be reached without it
			swaps.append({"slot": slot, "uid": int(best_piece["uid"]), "cost": cost})
		swaps.sort_custom(func(a, b): return int(a["cost"]) < int(b["cost"]))
		if have + swaps.size() >= 2:
			for sw in swaps:
				if have >= need:
					break
				var was := item_set(find_item(int(eq.get(sw["slot"], 0))))
				if BuildAds.set_need(ad, was) > 0:
					if int(counts.get(was, 0)) <= BuildAds.set_need(ad, was):
						continue                     # (another set's surplus ran out)
					counts[was] = int(counts[was]) - 1
				eq[sw["slot"]] = sw["uid"]
				have += 1


## v0.9.2: a mutation the ad seeks that no planned part has: swap in a part that has it, on the same
## footing (the same set's piece for a set piece, else on the ad's lane, at most a tier lower), in a
## slot that isn't the keystone's or the exotic's and doesn't hold another mutation it seeks.
func _plan_mutations(ad: Dictionary, eq: Dictionary, kslot: String, xslot: String) -> void:
	var muts := BuildAds.mutations(ad)
	if muts.is_empty():
		return
	var worn := {}
	for slot in ItemDB.SLOTS:
		worn[String(find_item(int(eq.get(slot, 0))).get("behavior", ""))] = true
	for m in muts:
		if worn.has(m):
			continue
		var pick := {}
		var pick_slot := ""
		var pick_r := -1
		for slot in ItemDB.SLOTS:
			var cur := find_item(int(eq.get(slot, 0)))
			if slot == kslot and _is_keystone(cur) or slot == xslot and String(cur.get("base", "")).begins_with("exo_"):
				continue
			if muts.has(String(cur.get("behavior", ""))):
				continue
			var lane := String(ad["lanes"].get(slot, ""))
			var cset := item_set(cur)
			for it in _wearable(slot):
				if String(it.get("behavior", "")) != m or _is_keystone(it) or String(it["base"]).begins_with("exo_"):
					continue
				var ok := item_set(it) == cset if BuildAds.set_need(ad, cset) > 0 else (item_lane(it) == lane and item_tier(it) >= item_tier(cur) - 1)
				var r := _ad_rank(it, ad, lane)
				if ok and r > pick_r:
					pick = it
					pick_slot = slot
					pick_r = r
		if not pick.is_empty():
			eq[pick_slot] = int(pick["uid"])
			worn[m] = true


## plan_for_ad's tanks: the ad's fuels first.
func _plan_tanks(ad: Dictionary, eq: Dictionary, tk: Array, kslot: String, before: float) -> Dictionary:
	var probe := equipped
	equipped = eq
	var mounts := mount_count()
	equipped = probe
	while tk.size() < mounts:
		tk.append({"fuel": ""})
	var want_fuels: Array = (ad["fuels"] as Array).filter(func(f): return fuel_built(f))
	var others := []
	for t in tk:
		if String(t["fuel"]) != "" and not want_fuels.has(String(t["fuel"])):
			others.append(String(t["fuel"]))
	var fuels := want_fuels + others
	for i in mounts:
		tk[i]["fuel"] = String(fuels[i]) if i < fuels.size() else ""
	return {"eq": eq, "tanks": tk.slice(0, maxi(1, mounts)), "before": before, "after": _power_with(eq, tk)}


## Put a plan on. only_uids: put on only the parts in that list (the rest stay as they are).
## Returns the names of what went on.
func _apply_plan(plan: Dictionary, why: String, only_uids: Array = []) -> Array:
	var on := []
	var eq: Dictionary = plan["eq"]
	for slot in ItemDB.SLOTS:
		var uid := int(eq.get(slot, 0))
		if uid == 0 or uid == int(equipped.get(slot, 0)):
			continue
		if not only_uids.is_empty() and not only_uids.has(uid):
			continue
		equipped[slot] = uid
		on.append(item_name(find_item(uid)))
	if only_uids.is_empty():
		var tk: Array = plan["tanks"]
		var before_tanks := JSON.stringify(tanks)
		tanks = tk.duplicate(true)
		_fix_tanks()
		if JSON.stringify(tanks) != before_tanks:
			on.append("tanks")
	else:
		_fix_tanks()
	if not on.is_empty():
		_note("EQUIP", "%s: %s" % [why, ", ".join(PackedStringArray(on))])
		_commit()
	return on


## The Loadout tab's EQUIP BEST: for the 8-Ball's order if there is one, else by power.
## v0.9.17: the one EQUIP BEST. for_id 0 is you, else a cat; `ad` is the build to dress for (an order's,
## or none: the most power for you, the best free parts for a cat). Every button that dressed somebody
## (EQUIP BEST, PUT IT ON, WEAR ITS ORDER, BEST FREE PARTS) calls this.
func equip_best(for_id := 0, ad: Dictionary = {}) -> Dictionary:
	if for_id > 0:
		var e := find_crew(for_id)
		if e.is_empty():
			return {"on": [], "ad": "", "held": ""}
		if ad.is_empty():
			ad = crew_target_ad(for_id)
		if not ad.is_empty():
			var before_p := kit_power(crew_loadout(e))
			_dressing_crew = true
			var on_c = _owner_call(for_id, func():
				var pl := plan_for_ad(ad)
				return _apply_plan(pl, "equip best for %s (%s)" % [String(e["name"]), String(ad["product"])]))
			_dressing_crew = false
			e["build_ad"] = String(ad["id"])
			e["kit_label"] = String(ad.get("product", ad["id"]))
			_fix_crew_tanks(e)
			_commit()
			return {"on": on_c if on_c is Array else [], "before": before_p, "after": kit_power(crew_loadout(e)), "ad": ad.get("product", ""), "held": ""}
		var before_f := kit_power(crew_loadout(e))
		crew_fill(for_id)
		return {"on": ["best parts"], "before": before_f, "after": kit_power(crew_loadout(e)), "ad": "", "held": ""}
	# v0.9.81: with no build named it is MY BUILD (the picker of v0.9.63 is gone); with none marked, the most power
	if ad.is_empty():
		ad = my_build()
	var plan := plan_for_ad(ad) if not ad.is_empty() else plan_best_power()
	var on := _apply_plan(plan, "equip best" + (" for " + String(ad["product"]) if not ad.is_empty() else ""))
	return {"on": on, "before": float(plan["before"]), "after": kit_power(compute_loadout()), "ad": ad.get("product", ""),
		"held": held_warning(ad, 0)}


## (v0.9.86: the EQUIP BEST picker's rules are gone: MOST POWER and BEST FOR THE PLACE went with the score, the
## picker itself in v0.9.81. EQUIP BEST puts on MY BUILD, or with none marked the kit that holds the most.)


## v0.7.12: whether a part belongs in an ad's box: its keystone, its exotic upgrade, a piece of its
## set, or a part on its lane for that slot. worth: and at a tier worth
## keeping (one below your top or better).
func ad_wants(it: Dictionary, ad: Dictionary, worth := true) -> bool:
	if it.is_empty() or ad.is_empty():
		return false
	# v0.8.6: the part's facts read from its def once (the planner asks this of every part, often)
	var base := String(it.get("base", ""))
	var pd := ItemDB.part_def(base)
	var only := String(ad.get("only", ""))                    # v0.9.47: an order for one part wants that slot's lane and no more
	if only != "":
		if String(pd.get("slot", "")) != only or pd.has("keystone") or base.begins_with("exo_"):
			return false
		var ol := String(it.get("lane", ""))
		if pd.has("set"):
			ol = item_lane(it)
		if (ol if ol != "" else String(pd.get("lane", ""))) != String(ad["lanes"].get(only, "")):
			return false
		var ot := clampi(int(it["tier"]), 0, TierTable.TOP) if it.has("tier") else int(pd.get("tier", 0))
		return not worth or ot >= maxi(1, order_tier() - 1)
	if pd.has("keystone"):
		return String(pd["keystone"]) == BuildAds.key_id(ad)
	if base.begins_with("exo_"):
		return String(ad.get("upgrade", {}).get("exotic", "")) == base
	var t_ok := true
	if worth:
		var tier := clampi(int(it["tier"]), 0, TierTable.TOP) if it.has("tier") else int(pd.get("tier", 0))
		t_ok = tier >= maxi(1, order_tier() - 1)
	if BuildAds.set_need(ad, String(pd.get("set", ""))) > 0:      # v0.9.2: a piece of any set it wants
		return t_ok
	if not t_ok:
		return false
	var slot := String(pd.get("slot", ""))
	var lane := String(ad["lanes"].get(slot, ""))
	if lane == "":
		return false
	var il := String(it.get("lane", ""))
	return (il if il != "" else String(pd.get("lane", ""))) == lane


## Whether the pig wears the ad: its keystone, every other slot on the ad's lane at your top tier,
## the pieces of its set it wants (5 for an ad) and its fuels loaded.
func ad_matched(ad: Dictionary) -> bool:
	return ad_match_missing(ad).is_empty()


## What the worn kit still lacks for the ad (short labels).
func ad_match_missing(ad: Dictionary) -> Array:
	var miss := []
	var top := order_tier()
	var kslot := BuildAds.key_slot(ad)
	var only := String(ad.get("only", ""))
	if only != "":                                           # v0.9.47: an order for one part
		var oit := find_item(int(equipped.get(only, 0)))
		if item_lane(oit) != String(ad["lanes"][only]) or item_tier(oit) < top or _is_keystone(oit) or is_exotic(oit):
			miss.append("%s T%d" % [BuildAds.lane_name(ad["lanes"][only]), top])
		else:
			miss.append_array(_wants_missing(oit, ad, only))
		return miss
	var xslot := build_xslot(ad)
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if slot == kslot:
			if String(ItemDB.part_def(String(it.get("base", ""))).get("keystone", "")) != BuildAds.key_id(ad):
				miss.append(BuildAds.keystone_name(BuildAds.key_id(ad)))
			elif item_tier(it) < top:
				miss.append("%s T%d" % [BuildAds.keystone_name(BuildAds.key_id(ad)), top])
			continue
		if String(it.get("base", "")) == String(ad.get("upgrade", {}).get("exotic", "")):
			continue                       # (the exotic upgrade, in whichever slot it goes)
		# v0.9.90 (E1): a build with an exotic is not finished without it (it was an extra: Last Call was called
		# finished with its exotic in the stash)
		if slot == xslot:
			miss.append(String(BuildAds.upgrade(ad).get("name", "its exotic")))
			continue
		if item_lane(it) != String(ad["lanes"][slot]) or item_tier(it) < top:
			miss.append("%s T%d" % [BuildAds.lane_name(ad["lanes"][slot]), top])
		else:
			miss.append_array(_wants_missing(it, ad, slot))     # v0.9.47: what the order asks of the slot
	for w in BuildAds.set_wants(ad):                    # v0.9.2: each set it wants
		if int(_set_counts(equipped).get(String(w[0]), 0)) < int(w[1]):
			miss.append("%d %s pieces" % [int(w[1]), BuildAds.set_title(String(w[0]))])
	var worn_b := {}                                     # v0.9.2: the mutations it seeks, anywhere in the kit
	for slot in ItemDB.SLOTS:
		worn_b[String(find_item(int(equipped.get(slot, 0))).get("behavior", ""))] = true
	for m in BuildAds.mutations(ad):
		if not worn_b.has(m):
			miss.append("%s behavior" % BuildAds.mutation_name(m))
	# v0.9.90 (E1): as many of its fuels as the chassis has tanks. 26 of the 36 Showroom builds sit on the one-tank
	# Saddle chassis and name two fuels: they "still lacked" the second for ever, so none was ever finished.
	var loaded := tanks.map(func(t): return String(t["fuel"]))
	var fuels: Array = ad["fuels"]
	for i in mini(fuels.size(), mini(maxi(1, tanks.size()), build_tanks(ad))):
		if not loaded.has(fuels[i]):
			miss.append(BuildAds.fuel_name(fuels[i]))
	return miss


## After a run home: lock the new loot the order wants, put it on where it's the best for the ad
## (and, with EQUIP BEST AFTER EACH RUN on, re-equip the whole kit until the ad is matched), and
## when the ad is matched move on to the next in the queue. Returns {locked, on, matched, next}.
func _order_after_run(fresh: Array) -> Dictionary:
	var o: Dictionary = _run_goal if (_eb_run and goal_kind(_run_goal) == "gear" and _index_same(goals(), _run_goal) >= 0) else eightball_order()
	var ad := BuildAds.get_ad(String(o.get("ad", ""))) if not o.is_empty() else {}
	if ad.is_empty() and orders().is_empty():
		improve_kit()
		hands_dress()
		return {}
	var fid := int(o.get("for", 0))
	var out := {"locked": 0, "on": [], "matched": false, "next": "", "crafted": [], "for": order_for_name(fid)}
	for it in fresh:
		if any_order_wants(it):                         # v0.8.2: loot for any order is locked
			if not is_locked(it):
				_eb_lock(it)
				out["locked"] = int(out["locked"]) + 1
	var wk := _work_all_build_orders()
	out["crafted"] = wk["crafted"]
	out["on"] = wk["on"]
	if int(out["locked"]) > 0:
		_note("LOCK", "%d new part(s) for the orders" % int(out["locked"]))
	var done := _check_orders()
	if not done.is_empty():
		out["matched"] = orders().is_empty() or eightball_order() != o
		out["next"] = String(eightball_ad().get("product", ""))
		if out["next"] != "" and int(eightball_order().get("for", 0)) > 0:
			out["next"] += " for " + order_for_name(int(eightball_order()["for"])).capitalize()
		notify.emit(("%s matched! Next order: %s" % [", ".join(PackedStringArray(done)), out["next"]]) if out["next"] != ""
			else "%s matched! The 8-Ball's orders are done" % ", ".join(PackedStringArray(done)), UITheme.GOOD)
	release_order_locks()                               # v0.8.3: obsolete parts it locked go back
	return out


func _eightball_defaults() -> void:
	for k in [["orders", []], ["auto_equip", false], ["matched", 0], ["crew_farm", false],
			["crew_minutes", 60], ["crew_sent", 0], ["crafted", 0],
			["cat_goals", {}], ["start_mode", "comfort"], ["idle", "help"], ["crew_idle", "help"], ["gauntlet", false],
			["gauntlet_week", -1], ["temper", false], ["tempered", 0],
			["wear", ""], ["wear_set", true], ["wear_none", false], ["done_told", ""],
			["delay", 8], ["runs_left", 0], ["stop_after", false]]:
		if not eightball.has(k[0]):
			eightball[k[0]] = k[1]


# ----------------------------------------------------------------------- v0.8.1: the crew's orders
func set_crew_farm(on: bool) -> void:
	if eightball.is_empty():
		hire_eightball()
	_eightball_defaults()
	eightball["crew_farm"] = on
	_note("EIGHTBALL", "crew farming %s" % ("on" if on else "off"))
	if on:
		crew_autosend()
	_commit()


func set_crew_minutes(m: int) -> void:
	if eightball.is_empty() or not Balance.CREW_TRIP_MINUTES.has(m):
		return
	eightball["crew_minutes"] = m
	_commit()


## Where the 8-Ball sends the cats: the crew's list's plan (v0.8.4), else WHEN THE CREW'S LIST IS
## EMPTY ("" = stay home).
func crew_dest() -> String:
	return String(crew_plan().get("dest", ""))


## v0.8.4: what a cat works now: {"dest", "why", "start", ...} plus "goal" (its goal, or {}).
## v0.9.11: each cat from its own list (cat_id -1: the first cat's, for the panels).
func crew_plan(cat_id := -1) -> Dictionary:
	memo_begin()                                 # v0.8.6: each goal planned once
	var out := _crew_plan(cat_id)
	memo_end()
	return out


func _crew_plan(cat_id := -1) -> Dictionary:
	if eightball.is_empty():
		return {}
	if cat_id > 0:
		var co := crew_order_for(cat_id)
		if not co.is_empty() and not goal_paused(co):
			var cp_own := goal_plan(co, 0, true)
			if cp_own.has("dest"):
				cp_own["goal"] = co
				return cp_own
	var which := ("cat:%d" % cat_id) if cat_id >= 0 else "crew"
	var lp := list_plan(which)
	var p: Dictionary = (lp["plan"] as Dictionary).duplicate()
	if not p.has("dest") and not lp["goal"].is_empty():
		p = idle_plan(which).duplicate()
		lp["goal"] = {}
	p["goal"] = lp["goal"]
	return p


## With crew farming on: every idle, rested cat launches a live off-screen Shoggoth run toward its goal.
func crew_autosend() -> Array:
	var sent := []
	if eightball.is_empty() or not bool(eightball.get("crew_farm", false)):
		return sent
	if not crew.any(func(e): return not crew_away(e) and crew_rest_left(e) <= 0.0):
		return sent
	if not orders().is_empty():
		_check_orders()
	var where := []
	for e in crew:
		if crew_away(e) or crew_rest_left(e) > 0.0:
			continue
		var cid := int(e["id"])
		var cp := crew_plan(cid)
		var dest := String(cp.get("dest", ""))
		if not WorldDB.DESTINATIONS.has(dest) or not dest_unlocked(dest):
			dest = String(e.get("dest", destination))
		if not WorldDB.DESTINATIONS.has(dest) or not dest_unlocked(dest):
			continue
		var cg: Dictionary = cp.get("goal", {})
		if (e.get("equipped", {}) as Dictionary).is_empty():
			crew_copy_player(cid)
		e["dest"] = dest
		var lo := crew_loadout(e)
		var hold := hold_for_power(kit_power(lo), dest, true)
		if String(cp.get("start", "")) == "drop" and hold < float(ExoticDB.DROP_FROM):
			continue
		if crew_start_run(cid):
			sent.append(String(e["name"]))
			where.append("%s to %s (%s)" % [String(e["name"]), dest, goal_label(cg) if not cg.is_empty() else String(cp.get("why", "Shoggoth run"))])
			eightball["crew_sent"] = int(eightball.get("crew_sent", 0)) + 1
	if not sent.is_empty():
		_note("EIGHTBALL", "sent crew on live Shoggoth runs: %s" % "; ".join(PackedStringArray(where)))
	return sent


# ----------------------------------------------------------------------- v0.8.1: crafting for the order
## With CRAFT FOR THE ORDER on, before each 8-Ball run and after it, the 8-Ball crafts what the
## order still lacks, as far as your money allows without going under its reserve (a share of
## your Sprinkles it keeps, 0-75%) and your shards and materials allow:
##   1. set pieces up to the count it wants, 5 for an ad (buying a piece's blueprint with shards when you don't have it),
##      for the slots the build doesn't fill from its set yet; then it re-forges the set's pieces
##      that rolled another lane into the build's lane for their slot (lanes you know);
##   2. a lane part at your top tier for every slot below it, when you know
##      the lane's blueprint;
##   3. the exotic upgrade: its blueprint with favor, then the craft.
## At most EIGHTBALL_CRAFTS_PER_GO things a go. Returns the names of what it made.
const EIGHTBALL_CRAFTS_PER_GO := 6


func set_eightball_craft_reserve(n: int) -> void:
	set_keep_cash(n)                         # v0.8.4: one reserve for every hand


func _eb_affords(cost: Dictionary, floor_cash: int) -> bool:
	if can_afford(cost) and cash - int(cost.get("cash", 0)) >= floor_cash:
		return true
	return not _eb_broker_plan(cost, floor_cash).is_empty()


## What the 8-Ball would craft for the ad now, in order: [{kind, id, label}] (no money check).
## v0.9.90: one answer for a build inside a memo scope, as its bill has: the hands' line, the first tier's bill and
## the plan each ask, and with 1,000 parts each asking was 25 ms.
func eightball_craft_plan(ad: Dictionary) -> Array:
	if ad.is_empty():
		return _eightball_craft_plan(ad)
	memo_begin()
	var key := "ecp|%s|%d|%d|%d|%d" % [String(ad.get("id", "")), ad.hash(), _owner, stash.size(), _rev]
	if not _memo.has(key):
		_memo[key] = _eightball_craft_plan(ad)
	var out: Array = (_memo[key] as Array).duplicate(true)
	memo_end()
	return out


func _eightball_craft_plan(ad: Dictionary) -> Array:
	var out := []
	if ad.is_empty():
		return out
	var top := order_tier()
	var ck := BuildAds.check(ad)
	# 1. set pieces (v0.9.2: of each set it wants; a slot the first set's pieces take isn't
	# offered to the second)
	var kslot := BuildAds.key_slot(ad)
	var xslot := build_xslot(ad)             # v0.9.90 (C2): the exotic's slot is kept free of set pieces
	var taken := {}
	for st in ck["sets"]:
		var sid := String(st["id"])
		var have := 0
		var owned_slots := {}
		for it in stash:
			if item_set(it) == sid and compatible_set_piece_for_ad(it, ad):
				owned_slots[item_slot(it)] = true
		for sl in owned_slots:
			taken[sl] = true
			if sl != kslot and sl != xslot:      # (a piece in the keystone's or the exotic's slot is not one of the five)
				have += 1
		if not SetDB.SETS.has(sid) or have >= int(st["need"]):
			continue
		# v0.9.24: a piece's lane is fixed, so the pieces whose lane is the build's for their slot come first
		var ordered: Array = (SetDB.SETS[sid]["pieces"] as Array).duplicate()
		ordered.sort_custom(func(a, b):
			var sa := String(ItemDB.part_def(a).get("slot", ""))
			var sb := String(ItemDB.part_def(b).get("slot", ""))
			var ma := String(ItemDB.part_def(a).get("lane", "")) == String(ad["lanes"].get(sa, ""))
			var mb := String(ItemDB.part_def(b).get("lane", "")) == String(ad["lanes"].get(sb, ""))
			return ma and not mb)
		for piece in ordered:
			if have >= int(st["need"]):
				break
			var slot := String(ItemDB.part_def(piece).get("slot", ""))
			if owned_slots.has(slot) or slot == kslot or slot == xslot or taken.has(slot):
				continue
			out.append({"kind": "set", "id": piece, "label": "%s (%s)" % [ItemDB.part_def(piece).get("name", piece), String(st["name"])]})
			taken[slot] = true
			have += 1
	# 1a. v0.9.88: the build's set pieces and lane parts you own below the order's tier are RAISED a tier at a time
	# (BUILD NEXT TIER: the part goes into the new one). They were crafted again at the top (v0.9.32), when a
	# craft came out at the top tier for one price.
	var raise_seen := {}
	for it in stash:
		if not available_to_owner(it) or part_out(int(it["uid"])) or not can_forge_up(it) or item_tier(it) >= top:
			continue
		var rslot := item_slot(it)
		var rsid := item_set(it)
		var wanted := false
		if _is_keystone(it):
			wanted = rslot == kslot and String(ItemDB.part_def(it.get("base", "")).get("keystone", "")) == BuildAds.key_id(ad)
		elif rsid != "":
			wanted = BuildAds.set_need(ad, rsid) > 0 and rslot != kslot and compatible_set_piece_for_ad(it, ad)
		else:
			wanted = String(ad["lanes"].get(rslot, "")) == item_lane(it) and ad_wants(it, ad, false)
		# v0.9.90 (B2): not a part the build is going to replace (a plain part where the slot's piece is owned, a set
		# piece in the exotic's slot). Six plain parts were raised to tier 5 beside the five set pieces that wore their slots.
		if not wanted or build_role(it, ad) == "":
			continue
		# the best copy for its slot only: one part a slot is raised
		var key := "%s:%s" % [rslot, ("key:" + String(it.get("base", ""))) if _is_keystone(it) else (rsid if rsid != "" else item_lane(it))]
		if not raise_seen.has(key) or part_level(it) > part_level(raise_seen[key]):
			raise_seen[key] = it
	# 1b. the sets' pieces on the wrong lane, re-forged into the build's lane for their slot
	# v0.9.84: only a piece that would be the best copy on that lane for its slot. Every copy that dropped was
	# re-forged: in the v0.9.81 logs a Tuned T4 Meltdown Housing went to the lane beside a Malevolent +10 T5 one.
	var kslot2 := BuildAds.key_slot(ad)
	var on_lane := {}                    # slot -> the best level already on the build's lane
	var off_lane := {}                   # slot -> the best piece that is not
	for it in stash:
		if BuildAds.set_need(ad, item_set(it)) == 0 or not available_to_owner(it):
			continue
		var slot2 := item_slot(it)
		if slot2 == kslot2 or slot2 == xslot or not ad["lanes"].has(slot2):
			continue
		var want := String(ad["lanes"][slot2])
		if item_lane(it) == want:
			on_lane[slot2] = maxi(int(on_lane.get(slot2, -1)), part_level(it))
		elif not part_out(int(it["uid"])) and can_reforge(it, want) and not _other_order_keeps(it, ad) and not _shared_item_conflicts(it, ad, _owner, "lane", want):
			if not off_lane.has(slot2) or part_level(it) > part_level(off_lane[slot2]):
				off_lane[slot2] = it
	for slot2 in off_lane:
		var it: Dictionary = off_lane[slot2]
		if part_level(it) > int(on_lane.get(slot2, -1)):
			out.append({"kind": "reforge", "id": int(it["uid"]), "lane": String(ad["lanes"][slot2]), "label": "%s INTO %s" % [item_name(it), BuildAds.lane_name(String(ad["lanes"][slot2]))]})
	# 2. lane parts the build has none of (v0.9.88: built at T1; one it has is raised above, not built again)
	for l in ck["lines"]:
		if l["kind"] != "lane" or int(l["tier"]) >= 1:
			continue
		var lane := String(l["id"])
		# v0.9.90: not where the slot's own piece is owned (a set piece waiting to be re-forged, the exotic)
		if not can_craft_lane(lane, 1) or build_slot_piece_owned(ad, String(l["slot"])):
			continue
		out.append({"kind": "lane", "id": lane, "slot": String(l["slot"]), "label": "%s T1" % BuildAds.lane_name(lane)})
	# 2b. v0.9.90 (B3): a plain part of the build's lane holds the keystone's slot until the keystone is built. The
	# slot kept its starter part, and the keystone asks for boss kills.
	if kslot != "" and String(ad.get("only", "")) == "" and not build_slot_piece_owned(ad, kslot):
		var klane := String((ad.get("lanes", {}) as Dictionary).get(kslot, ""))
		if klane != "" and can_craft_lane(klane, 1) and not stash.any(func(it): return item_slot(it) == kslot and item_lane(it) == klane and item_tier(it) >= 1 \
				and not _is_keystone(it) and not is_exotic(it) and available_to_owner(it)):
			out.append({"kind": "lane", "id": klane, "slot": kslot, "label": "%s T1 (UNTIL THE KEYSTONE)" % BuildAds.lane_name(klane)})
	# 2a. v0.9.88: the keystone, built (it only dropped)
	if kslot != "":
		for l in ck["lines"]:
			if l["kind"] == "keystone" and not bool(l["have"]):
				out.append({"kind": "key", "id": String(l["id"]), "label": "%s KEYSTONE" % String(l["name"]).to_upper()})
	# 3. the exotic upgrade
	var up := BuildAds.upgrade(ad)
	if not up.is_empty():
		var xid := String(up["id"])
		if not stash.any(func(it): return String(it.get("base", "")) == xid and available_to_owner(it)) and (exotic_blueprints.has(xid) or can_buy_exotic_blueprint(xid)):
			# v0.9.90 (C2): built on the build's lane for its slot (it was the exotic's own lane: a Carousel chassis on a Saddle build)
			out.append({"kind": "exotic", "id": xid, "lane": String((ad.get("lanes", {}) as Dictionary).get(build_xslot(ad), "")), "label": String(up["name"])})
	# 4. v0.9.2: a mutation it seeks that no part of the build has: MUTATE a worn part of the build
	# (Mutated or Malevolent, not one carrying another it seeks, and never overwriting a shared item another build needs)
	var muts := BuildAds.mutations(ad)
	var used_uids := {}
	var plan_eq: Dictionary = plan_for_ad(ad)["eq"] if not (ck["muts"] as Array).is_empty() else equipped
	var worn_muts := {}
	for s_m in ItemDB.SLOTS:
		var w_it := find_item(int(plan_eq.get(s_m, 0)))
		if not w_it.is_empty() and String(w_it.get("behavior", "")) != "":
			worn_muts[String(w_it["behavior"])] = true
	for m in ck["muts"]:
		var want_beh := String(m["id"])
		if worn_muts.has(want_beh):
			continue
		var best := {}
		var blocked_by_share := false
		for slot in ItemDB.SLOTS:
			var it := find_item(int(plan_eq.get(slot, 0)))
			var fixed := _is_keystone(it) or is_exotic(it)
			if it.is_empty() or used_uids.has(int(it["uid"])) or muts.has(String(it.get("behavior", ""))) or not (fixed or ad_wants(it, ad, false)):
				continue
			if _shared_item_conflicts(it, ad, _owner, "mutate", want_beh):
				blocked_by_share = true
				continue
			if not can_mutate(it):
				continue
			var best_fixed := not best.is_empty() and (_is_keystone(best) or is_exotic(best))
			if best.is_empty() or (fixed and not best_fixed) or (fixed == best_fixed and _ad_rank(it, ad, String(ad["lanes"].get(slot, ""))) > _ad_rank(best, ad, String(ad["lanes"].get(item_slot(best), "")))):
				best = it
		if not best.is_empty():
			used_uids[int(best["uid"])] = true
			out.append({"kind": "mutate", "id": int(best["uid"]), "beh": want_beh, "label": "%s, GIVEN %s" % [item_name(best), String(m["name"]).to_upper()]})
		elif blocked_by_share:
			for fslot in ItemDB.SLOTS:
				if fslot == kslot or fslot == xslot:
					continue
				var cur_it := find_item(int(plan_eq.get(fslot, 0)))
				if cur_it.is_empty() or not _shared_item_conflicts(cur_it, ad, _owner, "mutate", want_beh):
					continue
				var fork_copy := {}
				for cit in stash:
					if item_slot(cit) != fslot or int(cit["uid"]) == int(cur_it["uid"]) or _is_keystone(cit) or is_exotic(cit):
						continue
					if used_uids.has(int(cit["uid"])) or muts.has(String(cit.get("behavior", ""))):
						continue
					var want_set := item_set(cur_it)
					var ok_piece := (item_set(cit) == want_set) if BuildAds.set_need(ad, want_set) > 0 else (item_set(cit) == "" and item_lane(cit) == String((ad.get("lanes", {}) as Dictionary).get(fslot, "")))
					if not ok_piece or _shared_item_conflicts(cit, ad, _owner, "mutate", want_beh):
						continue
					if fork_copy.is_empty() or part_level(cit) > part_level(fork_copy):
						fork_copy = cit
				if not fork_copy.is_empty():
					var f_uid := int(fork_copy["uid"])
					used_uids[f_uid] = true
					var want_flane := String((ad.get("lanes", {}) as Dictionary).get(fslot, ""))
					if want_flane != "" and item_lane(fork_copy) != want_flane and can_reforge(fork_copy, want_flane):
						out.append({"kind": "reforge", "id": f_uid, "lane": want_flane, "label": "%s INTO %s" % [item_name(fork_copy), BuildAds.lane_name(want_flane)]})
					if item_tier(fork_copy) < top and can_forge_up(fork_copy):
						out.append({"kind": "raise", "id": f_uid, "label": "%s TO T%d" % [item_name(fork_copy), item_tier(fork_copy) + 1]})
					if can_mutate(fork_copy):
						out.append({"kind": "mutate", "id": f_uid, "beh": want_beh, "label": "%s, GIVEN %s" % [item_name(fork_copy), String(m["name"]).to_upper()]})
					elif int(fork_copy.get("quality", 1)) < 3 and quality_up_block(fork_copy) == "":
						out.append({"kind": "qual_for_mut", "id": f_uid, "label": "%s TO MUTATED (FOR %s)" % [item_name(fork_copy), String(m["name"]).to_upper()]})
					break
				var fsid := item_set(cur_it)
				if fsid != "" and BuildAds.set_need(ad, fsid) > 0 and SetDB.SETS.has(fsid):
					for fpiece in SetDB.SETS[fsid]["pieces"]:
						if String(ItemDB.part_def(fpiece).get("slot", "")) == fslot:
							out.append({"kind": "set", "id": fpiece, "label": "%s (SEPARATE COPY FOR %s)" % [ItemDB.part_def(fpiece).get("name", fpiece), String(m["name"]).to_upper()]})
							break
				else:
					var flane := String((ad.get("lanes", {}) as Dictionary).get(fslot, ""))
					if flane != "" and can_craft_lane(flane, 1):
						out.append({"kind": "lane", "id": flane, "slot": fslot, "label": "%s T1 (SEPARATE COPY FOR %s)" % [BuildAds.lane_name(flane), String(m["name"]).to_upper()]})
				break
	# 5. v0.9.88: last, what it has is raised a tier (building what is missing comes first)
	for key in raise_seen:
		var rit: Dictionary = raise_seen[key]
		out.append({"kind": "raise", "id": int(rit["uid"]), "label": "%s TO T%d" % [item_name(rit), item_tier(rit) + 1]})
	return out


func eightball_craft(ad: Dictionary) -> Array:
	var made := []
	if ad.is_empty() or eightball.is_empty():
		return made
	var floor_cash := hands_floor()          # (v0.9.23: a cash step's savings stay)
	for pass_i in 2:                                     # (a second pass re-forges set pieces made in the first)
		var before := made.size()
		_eightball_craft_pass(ad, floor_cash, made, EIGHTBALL_CRAFTS_PER_GO)
		if made.size() == before or made.size() >= EIGHTBALL_CRAFTS_PER_GO:
			break
	if not made.is_empty():
		_ft_key = ""                         # v0.9.90: the first tier's bill is worked out again
		eightball["crafted"] = int(eightball.get("crafted", 0)) + made.size()
		_note("EIGHTBALL", "crafted for %s: %s" % [ad["product"], ", ".join(PackedStringArray(made))])
	return made


## v0.9.7: CRAFT WHAT I CAN (a Showroom ad or an order): everything the build still lacks that's
## craftable and affordable right now, for whoever it's for (you, or a cat), with no reserve held
## back and no cap (a click is yours to spend). The same steps the 8-Ball's CRAFT FOR THE ORDERS takes.
func craft_for_ad(ad: Dictionary, for_id := 0) -> Array:
	if ad.is_empty():
		return []
	var made = _owner_call(for_id, func():
		var out := []
		for pass_i in 4:                                 # (later passes re-forge pieces made in earlier ones)
			var before := out.size()
			_eightball_craft_pass(ad, 0, out, 99)
			if out.size() == before:
				break
		return out)
	if made is Array and not (made as Array).is_empty():
		_note("CRAFT", "craft what I can for %s: %s" % [ad.get("product", ad.get("id", "")), ", ".join(PackedStringArray(made))])
		_commit()
	return made if made is Array else []


## v0.9.7: how many steps CRAFT WHAT I CAN would take for an ad now (craftable, not checked for cost).
func craft_for_ad_steps(ad: Dictionary, for_id := 0) -> int:
	var n = _owner_call(for_id, func(): return eightball_craft_plan(ad).size())
	return int(n) if n != null else 0


func _eightball_craft_pass(ad: Dictionary, floor_cash: int, made: Array, cap := EIGHTBALL_CRAFTS_PER_GO, only: Array = []) -> void:
	var done_reforge := {}
	var goal := order_goal(String(ad.get("id", "")), _owner)         # v0.9.47: the order's budget, and a switch a kind of work
	var cplan := eightball_craft_plan(ad)
	# v0.9.90: a slot whose keystone or exotic this same go is about to build gets no stand-in first
	var soon := {}
	for step in cplan:
		if String(step["kind"]) == "key" and _eb_affords(keystone_cost(String(step["id"])), floor_cash):
			soon[BuildAds.key_slot(ad)] = true
		elif String(step["kind"]) == "exotic" and (exotic_blueprints.has(String(step["id"])) or can_buy_exotic_blueprint(String(step["id"]))) \
				and _eb_affords(exotic_cost(String(step["id"])), floor_cash):
			soon[build_xslot(ad)] = true
	for step in cplan:
		if made.size() >= cap:
			break
		var skind := String(step["kind"])
		var ckind := "mutate" if skind == "qual_for_mut" else skind
		if not craft_kind_on(ckind) or (not only.is_empty() and not only.has(skind) and not only.has(ckind)):
			continue
		if _order_budget_left(ad) == 0:
			break
		var cash0 := cash
		var it := {}
		match String(step["kind"]):
			"reforge":
				var rit := find_item(int(step["id"]))
				if done_reforge.has(int(step["id"])) or rit.is_empty() or not _eb_affords(reforge_cost(rit), floor_cash) or not _eb_ensure_broker(reforge_cost(rit), floor_cash):
					continue
				if reforge(int(step["id"]), String(step["lane"])):
					done_reforge[int(step["id"])] = true
					if not is_locked(rit):
						_eb_lock(rit)
					made.append("%s re-forged" % item_name(rit))
				if not goal.is_empty() and cash0 > cash:
					goal["cash_spent"] = int(goal.get("cash_spent", 0)) + int(cash0 - cash)
				continue
			"set":
				var piece := String(step["id"])
				var set_floor := first_tier_floor(floor_cash)      # v0.9.90 (B1): the build's first tier comes before the reserve
				if not set_blueprints.has(piece):
					if not craft_kind_on("bp") or not _eb_affords(set_blueprint_cost(piece), set_floor) or not buy_set_blueprint(piece):
						continue
				if _eb_affords(craft_cost(piece), set_floor) and _eb_ensure_broker(craft_cost(piece), set_floor):
					it = craft_set_piece(piece)
			"lane":
				var base := ItemDB.lane_part(String(step["id"]), 1)
				# v0.9.90: not where a set piece built a moment ago holds the slot (both were built in one go)
				if String(step.get("slot", "")) != "" and (build_slot_piece_owned(ad, String(step["slot"])) or soon.has(String(step["slot"]))):
					continue
				var lfloor := first_tier_floor(floor_cash)
				if _eb_affords(craft_cost(base), lfloor) and _eb_ensure_broker(craft_cost(base), lfloor):
					it = craft_lane(String(step["id"]), 1)
			"raise":                                     # v0.9.88: BUILD NEXT TIER, a tier a go
				var up_it := find_item(int(step["id"]))
				if up_it.is_empty() or not can_forge_up(up_it) or not _eb_affords(forge_up_cost(up_it), floor_cash) or not _eb_ensure_broker(forge_up_cost(up_it), floor_cash) or not forge_up(int(step["id"])):
					continue
				if not is_locked(up_it):
					_eb_lock(up_it)
				made.append("%s raised to T%d" % [item_name(up_it), item_tier(up_it)])
				if not goal.is_empty() and cash0 > cash:
					goal["cash_spent"] = int(goal.get("cash_spent", 0)) + int(cash0 - cash)
				continue
			"key":
				if _eb_affords(keystone_cost(String(step["id"])), floor_cash) and _eb_ensure_broker(keystone_cost(String(step["id"])), floor_cash):
					it = craft_keystone(String(step["id"]))
			"exotic":
				var xid := String(step["id"])
				if not exotic_blueprints.has(xid) and craft_kind_on("bp"):
					buy_exotic_blueprint(xid)
				if exotic_blueprints.has(xid) and _eb_affords(exotic_cost(xid), floor_cash) and _eb_ensure_broker(exotic_cost(xid), floor_cash):
					it = craft_exotic(xid, String(step.get("lane", "")))
			"qual_for_mut":
				var qit := find_item(int(step["id"]))
				if qit.is_empty() or int(qit.get("quality", 1)) >= 3 or quality_up_block(qit) != "":
					continue
				var q_did := false
				while int(qit.get("quality", 1)) < 3 and quality_up_block(qit) == "" and _eb_affords(upgrade_quality_cost(qit), floor_cash) and _eb_ensure_broker(upgrade_quality_cost(qit), floor_cash):
					if not upgrade_quality(int(step["id"])):
						break
					q_did = true
				if q_did:
					if not is_locked(qit):
						_eb_lock(qit)
					made.append("%s raised to %s" % [item_short_name(qit), String(ItemDB.QUALITIES[int(qit["quality"])]["name"])])
					if not goal.is_empty() and cash0 > cash:
						goal["cash_spent"] = int(goal.get("cash_spent", 0)) + int(cash0 - cash)
				continue
			"mutate":                                    # v0.9.88: the mutation it seeks, named (it was a reroll that might miss)
				var mit := find_item(int(step["id"]))
				var want_b := String(step.get("beh", ""))
				if mit.is_empty() or not _eb_affords(mutate_cost(mit, want_b), floor_cash) or not _eb_ensure_broker(mutate_cost(mit, want_b), floor_cash) or not mutate(int(step["id"]), want_b):
					continue
				if not is_locked(mit):
					_eb_lock(mit)
				made.append("%s given a behavior (%s)" % [item_name(mit), BuildAds.mutation_name(String(mit.get("behavior", "")))])
				if not goal.is_empty() and cash0 > cash:
					goal["cash_spent"] = int(goal.get("cash_spent", 0)) + int(cash0 - cash)
				continue
		if not it.is_empty():
			_eb_lock(it)
			made.append(item_name(it))
		if not goal.is_empty() and cash0 > cash:
			goal["cash_spent"] = int(goal.get("cash_spent", 0)) + int(cash0 - cash)


# ======================================================================= v0.7.12: the Overseer
## A big floating eye over the yard. Hired (free) on the Production tab and switched on, it buys
## Production upgrades by itself: the cheapest one you can afford first, at most one every
## Balance.OVERSEER_EVERY seconds, never spending into its reserve (a share of your Energy
## Sprinkles you keep). What it may buy is split in groups you switch on and off:
##   stills  - building a still for a blueprint you own, still levels, tank levels, attachment
##             levels and yard expansions (it never picks a new attachment: that's your choice)
##   shack / yard / garage / kitchen / cats - the upgrades that live there (WorldDB.UPGRADES "where")
## It works while the game runs (not while it's closed).
const OVERSEER_CATS := ["stills", "shack", "yard", "garage", "cats"]     # v0.9.27: the kitchen dials folded into the kitchen
const OVERSEER_CAT_NAMES := {"stills": "Stills, overclocks and yard plots", "shack": "The shack (workbench, master anvil, calibration, kitchen, pantry)",
	"yard": "The yard (shed, salvage yard, catnip)", "garage": "The garage (smoker, engine, counter, plating, vitality, winch)",
	"cats": "The cat counter & crew training"}


func hire_overseer() -> bool:
	if not overseer.is_empty():
		return false
	var cats := {}
	for c in OVERSEER_CATS:
		cats[c] = true     # v0.9.27: every group on (the kitchen dials, once off by default, folded into the kitchen)
	overseer = {"on": true, "since": now(), "cats": cats, "bought": 0, "spent": 0, "last": ""}
	_note("OVERSEER", "hired the Overseer")
	notify.emit("The Overseer opens its eye: it buys Production upgrades, cheapest first, leaving %s of your Sprinkles (THE HANDS KEEP, 8-BALL tab)" % UITheme.money(keep_cash), UITheme.ACCENT)
	_commit()
	return true


func dismiss_overseer() -> void:
	if overseer.is_empty():
		return
	_note("OVERSEER", "dismissed the Overseer (it bought %d upgrades for %d Sprinkles)" % [int(overseer.get("bought", 0)), int(overseer.get("spent", 0))])
	overseer = {}
	_commit()


func overseer_on() -> bool:
	return not overseer.is_empty() and bool(overseer.get("on", false))


func set_overseer(on: bool) -> void:
	if overseer.is_empty():
		return
	overseer["on"] = on
	_note("OVERSEER", "on" if on else "off")
	_commit()


func set_overseer_cat(cat: String, on: bool) -> void:
	if overseer.is_empty() or not OVERSEER_CATS.has(cat):
		return
	overseer["cats"][cat] = on
	_note("OVERSEER", "%s %s" % [cat, "on" if on else "off"])
	_commit()


func set_overseer_reserve(n: int) -> void:
	set_keep_cash(n)                         # v0.8.4: one reserve for every hand


## Everything the Overseer could buy now in its groups (affordable or not):
## [{cat, label, cost, act: Callable}], cheapest first.
func overseer_options() -> Array:
	var out := []
	var cats: Dictionary = overseer.get("cats", {})
	if bool(cats.get("stills", false)):
		var empty := -1
		for i in plots.size():
			var p: Dictionary = plots[i]
			if not p["open"]:
				continue
			if p["fuel"] == "":
				if empty < 0:
					empty = i
				continue
			var nm := String(FuelDB.FUELS[p["fuel"]]["still"])
			if not overseer_wants_fuel(String(p["fuel"])):       # v0.9.97: a fuel MY BUILD does not burn waits
				continue
			if int(p["level"]) < Balance.STILL_MAX_LEVEL:
				out.append({"cat": "stills", "label": "%s level %d" % [nm, int(p["level"]) + 1], "cost": still_upgrade_cost(i), "act": upgrade_still.bind(i)})
			if int(p["tank_level"]) < Balance.TANK_LEVEL_MAX:
				out.append({"cat": "stills", "label": "%s tank level %d" % [nm, int(p["tank_level"]) + 1], "cost": tank_upgrade_cost(i), "act": upgrade_tank.bind(i)})
			for sub in 4:
				var a = p["attach"][sub]
				if a != null and int(a["lvl"]) < Balance.ATTACHMENT_MAX_LEVEL:
					out.append({"cat": "stills", "label": "%s %s level %d" % [nm, FuelDB.ATTACHMENTS[a["id"]]["name"], int(a["lvl"]) + 1],
						"cost": attachment_cost(a["id"], int(a["lvl"])), "act": upgrade_attachment.bind(i, sub)})
				# v0.9.97: it fits an empty fuel regen slot itself (there is one thing to fit there). A tuning slot
				# is yours to choose; it raises what you fitted.
				elif a == null and FuelDB.SUBSLOT_KINDS[sub] == "regen" and subslot_open(i, sub):
					out.append({"cat": "stills", "label": "%s %s (regen slot %d)" % [nm, FuelDB.ATTACHMENTS[OVERSEER_REGEN]["name"], sub + 1],
						"cost": attachment_cost(OVERSEER_REGEN, 0), "act": set_attachment.bind(i, sub, OVERSEER_REGEN)})
		if empty >= 0:
			for fid in FuelDB.ORDER:
				if still_blueprints.has(fid) and not fuel_built(fid) and overseer_wants_fuel(fid):
					out.append({"cat": "stills", "label": "build the %s" % FuelDB.FUELS[fid]["still"], "cost": build_still_cost(fid), "act": build_still.bind(empty, fid)})
		var ex := expansion_cost()
		if not ex.is_empty():
			out.append({"cat": "stills", "label": "yard expansion %d" % (expansions + 1), "cost": ex, "act": expand})
	for id in WorldDB.UPGRADES:
		var where := String(WorldDB.UPGRADES[id]["where"])
		if not bool(cats.get(where, false)) or upgrade_maxed(id):
			continue
		if id == "crew" and crew.is_empty():         # v0.9.31: no training until there's a cat to train
			continue
		out.append({"cat": where, "label": "%s level %d" % [WorldDB.UPGRADES[id]["name"], int(upgrades[id]) + 1], "cost": upgrade_cost(id), "act": buy_upgrade.bind(id)})
	# v0.9.38: its groups in the order you set (YARD), the cheapest first within a group
	var ord := overseer_order()
	out.sort_custom(func(a, b):
		var ia := ord.find(String(a["cat"]))
		var ib := ord.find(String(b["cat"]))
		if ia != ib:
			return ia < ib
		return int(a["cost"].get("cash", 0)) < int(b["cost"].get("cash", 0)))
	return out


const OVERSEER_REGEN := "drip_feeder"       # v0.9.97: what the Overseer fits in a still's fuel regen slots


## v0.9.97: does the Overseer spend on this fuel's still? While MY BUILD is not finished, only on the fuels it
## burns (a playtest: ◆146,000 on the stills and tanks of three fuels the build never loaded, while the build
## waited for Sprinkles). With no build of yours, or once it is finished, on every fuel as before.
func overseer_wants_fuel(fuel: String) -> bool:
	var ad := my_build()
	if ad.is_empty() or _owner > 0:
		return true
	var fuels: Array = ad.get("fuels", [])
	if fuels.is_empty() or fuels.has(fuel) or my_build_finished():
		return true
	for g in goals():
		if goal_kind(g) == "gear" and int(g.get("for", 0)) > 0 and not goal_paused(g):
			var cad := BuildAds.get_ad(String(g.get("ad", "")))
			if (cad.get("fuels", []) as Array).has(fuel):
				return true
	return false


## v0.9.38: the order the Overseer works its groups in (every group, the saved order first).
func overseer_order() -> Array:
	var out := []
	for c in overseer.get("order", []):
		if OVERSEER_CATS.has(c) and not out.has(c):
			out.append(c)
	for c in OVERSEER_CATS:
		if not out.has(c):
			out.append(c)
	return out


func move_overseer_cat(cat: String, dir: int) -> void:
	if overseer.is_empty():
		return
	var ord := overseer_order()
	var i := ord.find(cat)
	var j := i + dir
	if i < 0 or j < 0 or j >= ord.size():
		return
	ord[i] = ord[j]
	ord[j] = cat
	overseer["order"] = ord
	_commit()


## Whether the Overseer would pay this now (its reserve kept).
func overseer_affords(cost: Dictionary) -> bool:
	if not can_afford(cost):
		return false
	for m in hold_mats:                    # v0.9.38: materials the 8-Ball's next step is waiting on stay
		if cost.has(m) and float(mats.get(m, 0.0)) - float(cost[m]) < float(hold_mats[m]):
			return false
	if first_tier_holds(cost):             # v0.9.90 (B1): and what MY BUILD's first tier waits on
		return false
	return cash - int(cost.get("cash", 0)) >= hands_floor() + next_step_cash()     # v0.8.4: the shared reserve (v0.9.23: and what the 8-Ball saves for; v0.9.91: and MY BUILD's next step)


## The next thing it will buy ({} if nothing it can afford).
func overseer_next() -> Dictionary:
	for o in overseer_options():
		if overseer_affords(o["cost"]):
			return o
	return {}


## Buy one thing (called every Balance.OVERSEER_EVERY seconds while it's on). Returns its label.
func overseer_buy() -> String:
	if not overseer_on():
		return ""
	var o := overseer_next()
	if o.is_empty():
		return ""
	var spend := int(o["cost"].get("cash", 0))
	if not bool((o["act"] as Callable).call()):
		return ""
	overseer["bought"] = int(overseer.get("bought", 0)) + 1
	overseer["spent"] = int(overseer.get("spent", 0)) + spend
	overseer["last"] = String(o["label"])
	DebugLog.event("OVERSEER", "bought %s for %s" % [o["label"], cost_text(o["cost"])])
	journal("OVERSEER", "bought %s for %s" % [o["label"], cost_text(o["cost"])])
	_auto_log_buy(String(o["label"]), spend)       # v0.9.38: its purchases fold into one line a minute
	away["bought"] = int(away.get("bought", 0)) + 1
	away["bought_cash"] = int(away.get("bought_cash", 0)) + spend
	if not in_run:                          # (no toasts mid-fight; it's in the log)
		notify.emit("The Overseer bought %s" % o["label"], UITheme.ACCENT)
	return String(o["label"])


func _sanitize_overseer(o) -> Dictionary:
	if not (o is Dictionary) or (o as Dictionary).is_empty():
		return {}
	var cats := {}
	var raw_c = o.get("cats", {})
	for c in OVERSEER_CATS:
		cats[c] = bool(raw_c.get(c, c != "kitchen")) if raw_c is Dictionary else c != "kitchen"
	return {"on": bool(o.get("on", true)), "since": float(o.get("since", 0.0)),
		"cats": cats, "bought": maxi(0, int(o.get("bought", 0))), "spent": maxi(0, int(o.get("spent", 0))), "last": String(o.get("last", "")),
		"order": (o.get("order", []) as Array).filter(func(c): return OVERSEER_CATS.has(c)) if o.get("order", []) is Array else []}


# ======================================================================= v0.7.5: the chef cat
## A chef cat runs the kitchen: whenever a pot is free and there's more raw meat than sauce
## coming, it brews the best sauce it can (chef_best_brew) for whoever buys your meat
## (target_faction), and it sauces raw meat as sauces finish, best fit first. It works on real
## time like the rest of the kitchen (offline and during runs too). No fee up front: it takes
## Balance.CHEF_CUT of every meat sale (_sell_one).
func hire_chef() -> Dictionary:
	if not chef.is_empty():
		return chef
	var used := crew.map(func(e): return String(e.get("name", "")))
	var names: Array = WorldDB.CREW_NAMES.filter(func(n): return not used.has(n))
	var nm: String = names[rng.randi_range(0, names.size() - 1)] if not names.is_empty() else "Gristle"
	var coats := WorldDB.CATS.keys()
	chef = {"name": nm, "coat": String(coats[rng.randi_range(0, coats.size() - 1)]), "since": now(), "paid": 0, "brews": 0, "sauced": 0}
	_note("CHEF", "hired Chef %s (takes %d%% of meat sales)" % [nm, int(round(Balance.CHEF_CUT * 100.0))])
	notify.emit("Chef %s is in the kitchen: brewing and saucing for %d%% of meat sales" % [nm, int(round(Balance.CHEF_CUT * 100.0))], UITheme.GOOD)
	_chef_work(now())
	_commit()
	return chef


func let_chef_go() -> void:
	if chef.is_empty():
		return
	_note("CHEF", "let Chef %s go (brewed %d, sauced %d cuts, paid %d)" % [chef["name"], int(chef.get("brews", 0)), int(chef.get("sauced", 0)), int(chef.get("paid", 0))])
	chef = {}
	_chef_acc = 0.0
	_commit()


func _sanitize_chef(c) -> Dictionary:
	if not (c is Dictionary) or String((c as Dictionary).get("name", "")) == "":
		return {}
	var d: Dictionary = c
	var coat := String(d.get("coat", "long"))
	return {"name": String(d["name"]), "coat": coat if WorldDB.CATS.has(coat) else "long", "since": float(d.get("since", 0.0)),
		"paid": maxi(0, int(d.get("paid", 0))), "brews": maxi(0, int(d.get("brews", 0))), "sauced": maxi(0, int(d.get("sauced", 0))),
		"contracts": bool(d.get("contracts", false)), "contracts_done": maxi(0, int(d.get("contracts_done", 0))),     # v0.9.10
		"parks": bool(d.get("parks", true)), "overflow": bool(d.get("overflow", true)), "moves": maxi(0, int(d.get("moves", 0))),     # v0.9.11
		"fed": maxi(0, int(d.get("fed", 0)))}


## Portions of sauce on hand or brewing.
func sauce_coming() -> int:
	var n := pots.size() * Balance.BATCH_PORTIONS
	for sc in sauces:
		n += int(sc["portions"])
	return n


## What the chef is up to, for the kitchen panel.
func chef_status() -> String:
	if chef.is_empty():
		return ""
	if chef_pile_full():
		return "WAITING FOR THE SMOKER (AN HOUR'S MEAT IS SAUCED)"
	if raw_count() > 0 and not sauces.is_empty():
		return "SAUCING"
	if raw_count() <= sauce_coming():
		return "WAITING FOR RAW MEAT" if pots.is_empty() else "BREWING"
	if pots.size() >= pot_count():
		return "BREWING (ALL POTS BUSY)"
	return "BREWING"


# ======================================================================= v0.9.10: the Mystery Meat Farm
## The yard's eighth plot: bought any time (Balance.MEAT_FARM_COST), it grows Balance.MEAT_FARM_CUTS raw
## cuts every Balance.MEAT_FARM_MINUTES, a random mix of every cut, worth what a threat-0 drop is (the
## BALANCE menu sets both numbers). It works on real time, offline too. Its cuts are raw: sauce them.
func meat_farm_built() -> bool:
	return not meat_farm.is_empty()


func meat_farm_interval() -> float:
	return maxf(60.0, Balance.MEAT_FARM_MINUTES * 60.0)


func meat_farm_cost() -> Dictionary:
	return Balance.MEAT_FARM_COST.duplicate()


func buy_meat_farm() -> bool:
	if meat_farm_built() or not pay(meat_farm_cost(), "the mystery meat farm"):
		return false
	meat_farm = {"acc": 0.0, "grown": 0, "since": now()}
	_note("PRODUCTION", "built the Mystery Meat Farm")
	notify.emit("The Mystery Meat Farm is planted: %d raw cuts every %s" % [Balance.MEAT_FARM_CUTS, UITheme.time_text(meat_farm_interval())], UITheme.GOOD)
	_commit()
	return true


## Seconds until the next harvest (INF when it isn't built or grows nothing).
func meat_farm_next() -> float:
	if not meat_farm_built() or Balance.MEAT_FARM_CUTS <= 0:
		return INF
	return maxf(0.0, meat_farm_interval() - float(meat_farm.get("acc", 0.0)))


func _sanitize_farm(f) -> Dictionary:
	if not (f is Dictionary) or (f as Dictionary).is_empty():
		return {}
	var d: Dictionary = f
	return {"acc": clampf(float(d.get("acc", 0.0)), 0.0, 3600.0), "grown": maxi(0, int(d.get("grown", 0))), "since": float(d.get("since", 0.0))}


## v0.9.18 (B6): a harvest is the knob's cuts, or what the pots can sauce in a farm interval if that's
## less, so the farm never outruns the kitchen (until kitchen 2 it did, and the pile went to the Shoggoth).
func meat_farm_cuts() -> int:
	var pots_per_interval := float(pot_count() * Balance.BATCH_PORTIONS) * meat_farm_interval() / maxf(1.0, brew_time())
	return mini(Balance.MEAT_FARM_CUTS, maxi(1, int(floor(pots_per_interval))))


func _farm_tick(dt: float) -> void:
	if not meat_farm_built() or Balance.MEAT_FARM_CUTS <= 0:
		return
	meat_farm["acc"] = float(meat_farm.get("acc", 0.0)) + dt
	var guard := 0
	while float(meat_farm["acc"]) >= meat_farm_interval() and guard < 1000:
		guard += 1
		meat_farm["acc"] = float(meat_farm["acc"]) - meat_farm_interval()
		_farm_harvest(meat_farm_cuts())


## One harvest: n cuts, each a random cut, added to the raw meat (one lot per cut).
func _farm_harvest(n: int) -> void:
	var cuts: Array = WorldDB.CUTS.keys()
	var by := {}
	for i in n:
		var c: String = cuts[rng.randi_range(0, cuts.size() - 1)]
		by[c] = int(by.get(c, 0)) + 1
	for c in by:
		var value := snappedf(float(WorldDB.CUTS[c]["base"]) * Balance.MEAT_VALUE_BASE, 0.001)
		var merged := false
		for l in raw_meat:                     # (one growing lot per cut: fresh is the cuts' average)
			if bool(l.get("farm", false)) and String(l["cut"]) == c:
				var q := int(l["qty"])
				l["fresh"] = (float(l["fresh"]) * q + float(by[c])) / float(q + int(by[c]))
				l["qty"] = q + int(by[c])
				merged = true
				break
		if not merged:
			raw_meat.append({"cut": c, "qty": int(by[c]), "value": value, "fresh": 1.0, "farm": true})
	meat_farm["grown"] = int(meat_farm.get("grown", 0)) + n
	book("cuts", n, "the mystery meat farm")


## The chef's rounds at time t. (v0.9.10: with COOK AND DELIVER CONTRACTS on, the contracts come first,
## and the cuts and ingredients they need are kept for them.)
func _chef_work(t: float) -> void:
	if chef.is_empty():
		return
	var hold_cuts := {}
	_ing_reserve = _chef_ing_reserve()            # v0.9.11: rare ingredients, a contract's and the feast's are kept
	if chef_parks():
		_chef_park(t)
	if chef_contracts_on():
		hold_cuts = _chef_contracts(t)
	# v0.9.11: it brews for whoever the truck sells to (its own parking spot), unless it doesn't park
	var fac := Market.faction_of_dest(parked) if chef_parks() else target_faction()
	# v0.9.88 (Balance Survey C2): with more sauced meat waiting than the smoker gets through in an hour, the chef
	# neither sauces nor brews. The pots made about six times what the smoker could smoke, so the pile only grew
	# (263,000 cuts on a long career). Raw meat past its own keep still goes down the hatch, as before.
	var full := chef_pile_full()
	if full and not bool(chef.get("pile_told", false)):
		chef["pile_told"] = true
		journal("CHEF", "stopped saucing: %d sauced cuts are waiting and the smoker gets through %d an hour" % [sauced_count(), smoker_hour()])
	elif not full and chef.has("pile_told"):
		chef.erase("pile_told")
		journal("CHEF", "saucing again: the pile is under an hour's smoking")
	var guard := 0
	while not full and _raw_free(hold_cuts) > 0 and not sauces.is_empty() and guard < 50:
		guard += 1
		var best := 0
		var best_v := -1.0
		for i in sauces.size():
			var v := Market.fit(sauces[i]["taste"], fac, t) * float(sauces[i].get("value_mult", 1.0))
			if v > best_v:
				best_v = v
				best = i
		var n := _apply_sauce(best, hold_cuts)
		chef["sauced"] = int(chef.get("sauced", 0)) + n
		if n <= 0:
			break
	guard = 0
	while not full and pots.size() < pot_count() and _raw_free(hold_cuts) > sauce_coming() and guard < 8:
		guard += 1
		var b := chef_best_brew(fac, t)
		if b.is_empty() or not _brew_at(b["recipe"], b["ings"], b["dials"], t):
			break
		var glazed := _try_chef_glaze()
		chef["brews"] = int(chef.get("brews", 0)) + 1
		if not _catching_up:
			journal("CHEF", "brewed %s %s for %s (x%.2f%s)" % [b["recipe"], str(b["ings"]), fac if fac != "" else "neutral", float(b["fit"]), ", gourmet glaze" if glazed else ""])
		else:
			_away_brews += 1
	# v0.9.11: it says once when it has nothing left to brew with (ingredients it may use)
	var any_ing := false
	for id in WorldDB.INGREDIENTS:
		if int(ingredients.get(id, 0)) - int(_ing_reserve.get(id, 0)) > 0:
			any_ing = true
			break
	if not any_ing and not bool(chef.get("out_told", false)):
		chef["out_told"] = true
		notify.emit("Chef %s is out of ingredients it may use: its sauces are bare recipes until you bring more" % String(chef["name"]), UITheme.BAD)
		journal("CHEF", "out of ingredients")
	elif any_ing:
		chef.erase("out_told")
	if chef_overflow():
		_chef_feed_surplus(hold_cuts)
	_ing_reserve = {}


# ----------------------------------------------------------------------- v0.9.11: a more careful chef
func chef_parks() -> bool:
	return not chef.is_empty() and bool(chef.get("parks", true))


func chef_glaze_on() -> bool:
	return not chef.is_empty() and bool(chef.get("glaze", true))


func set_chef_glaze(on: bool) -> void:
	if chef.is_empty():
		return
	chef["glaze"] = on
	_note("CHEF", "gourmet glaze %s" % ("on" if on else "off"))
	_commit()


func chef_glaze_fee() -> int:
	return clampi(int(round(250.0 + 120.0 * float(stats.get("best_threat", 0)))), 250, 6000)


## v0.12.0: Gourmet Spice Glaze — when common spices sit >50% of pantry cap and Sprinkles sit above hands_floor() + 5000,
## infuses 2 surplus common spices + Sprinkles glaze fee into the newest pot for x1.20 batch sale value.
func _try_chef_glaze() -> bool:
	if not chef_glaze_on() or pots.is_empty():
		return false
	var fee := chef_glaze_fee()
	if cash - fee < hands_floor() + 5000:
		return false
	var thresh := maxi(10, ing_cap() / 2)
	var picks := []
	for u in 2:
		var best_id := ""
		var best_free := thresh
		for id in WorldDB.COMMON_INGREDIENTS:
			var used := picks.count(id)
			var free_n := int(ingredients.get(id, 0)) - int(_ing_reserve.get(id, 0)) - used
			if free_n > best_free:
				best_free = free_n
				best_id = id
		if best_id == "":
			return false
		picks.append(best_id)
	cash -= fee
	book("cash", -fee, "gourmet glaze")
	for id in picks:
		ingredients[id] = int(ingredients[id]) - 1
		book(id, -1, "gourmet glaze")
	var pot: Dictionary = pots[pots.size() - 1]
	pot["value_mult"] = float(pot.get("value_mult", 1.0)) * Balance.CHEF_GLAZE_MULT
	pot["glazed"] = true
	chef["glazed"] = int(chef.get("glazed", 0)) + 1
	chef["glaze_spent"] = int(chef.get("glaze_spent", 0)) + fee
	return true


## v0.9.88: the cuts the smoker gets through in an hour parked (a load every smoker_idle_time() seconds), and
## whether more than that is sauced and waiting: the chef stops saucing and brewing while it is.
func smoker_hour() -> int:
	return int(float(smoker_capacity()) * 3600.0 / maxf(1.0, smoker_idle_time()))


func chef_pile_full() -> bool:
	return not chef.is_empty() and sauced_count() > smoker_hour()


## v0.9.18: the surplus always goes to the Shoggoth (its switch is gone, with the chef's other small ones).
func chef_overflow() -> bool:
	return not chef.is_empty()


func set_chef_parks(on: bool) -> void:
	if chef.is_empty():
		return
	chef["parks"] = on
	chef.erase("park_at")
	_note("CHEF", "parks the truck %s" % ("on" if on else "off"))
	if on:
		_chef_park(now())
	_commit()


## Ingredients the chef never brews with: every rare one (they're yours), what open contracts need, and
## what the feast cooked before every run needs.
func _chef_ing_reserve() -> Dictionary:
	var r := {}
	for id in WorldDB.INGREDIENTS:
		if bool(WorldDB.INGREDIENTS[id].get("rare", false)):
			r[id] = int(ingredients.get(id, 0))
	for fo in _chef_offers():
		var o: Dictionary = fo[1]
		r[o["ing"]] = int(r.get(o["ing"], 0)) + int(o["ing_n"])
	if feast_auto != "":
		var fc: Dictionary = feast_cost(feast_auto)["ings"]
		for ing in fc:
			r[ing] = int(r.get(ing, 0)) + int(fc[ing])
	return r


## Where the chef parks the truck: a reputation or favor goal's faction first (sales earn reputation),
## otherwise the faction that pays the most for what's cooked and coming (it moves for 10% more).
## Looks at most once a minute.
func chef_park_pick(t: float) -> String:
	for which in goal_lists():
		for g in goal_list(which):
			var k := goal_kind(g)
			if (k != "rep" and k != "favor") or goal_paused(g) or bool(g.get("hold", false)) or goal_done(g):
				continue
			var f := String(g.get("fac", ""))
			if f == "" and k == "rep":
				var below := _factions_below(int(g.get("level", 1)))
				f = String(below[0]) if not below.is_empty() else ""
			var d := faction_dest(f) if f != "" else ""
			if d != "" and dest_unlocked(d):
				return d
	# v0.9.75: priced by kind, not lot by lot. A pantry of 2,500 lots took 125 ms here, once a minute: a dropped
	# frame a minute in every run. Lots of one cut, taste and doneness price alike but for value, freshness and size.
	var kinds := {}
	for l in cooked_meat + smoker + sauced_meat:
		if not l.has("taste"):
			continue
		var key := "%s|%s|%s" % [l["cut"], l["taste"], l.get("over", false)]
		var w := float(l["value"]) * float(l.get("fresh", 1.0)) * float(l.get("value_mult", 1.0)) * int(l["qty"])
		if kinds.has(key):
			kinds[key]["value"] = float(kinds[key]["value"]) + w
		else:
			kinds[key] = {"cut": l["cut"], "taste": l["taste"], "over": l.get("over", false), "value": w, "fresh": 1.0, "value_mult": 1.0, "qty": 1}
	var lots: Array = kinds.values()
	if lots.is_empty() and (cooked_meat + smoker + sauced_meat).is_empty():
		return parked
	var best := parked
	var here := _park_value(parked, lots, t)
	var best_v := here
	for d in WorldDB.DEST_ORDER:
		if not dest_unlocked(d) or d == parked:
			continue
		var f := Market.faction_of_dest(d)
		if f != "" and faction_dest(f) != d:
			continue                               # (one place a faction)
		var v := _park_value(d, lots, t)
		if v > best_v:
			best_v = v
			best = d
	return best if best_v > here * 1.1 else parked


func _park_value(dest: String, lots: Array, t: float) -> float:
	var f := Market.faction_of_dest(dest)
	var v := 0.0
	for l in lots:
		if l.has("taste"):
			v += Market.unit_price(l, f, t) * int(l["qty"])
	return v


func _chef_park(t: float) -> void:
	if t - float(chef.get("park_at", -INF)) < 60.0:
		return
	chef["park_at"] = t
	var d := chef_park_pick(t)
	if d != "" and d != parked and dest_unlocked(d):
		parked = d
		chef["moves"] = int(chef.get("moves", 0)) + 1
		_note("CHEF", "parked the truck at %s" % d)


## Raw meat past what the pots can sauce in an hour goes to the Shoggoth Hatch (the least valuable
## first), so it isn't left to rot. (v0.9.11 kept everything the pots could reach before the spoilage
## floor, about 8 hours' worth: the careers held 17,000 cuts losing 10% an hour.)
func chef_raw_keep() -> int:
	var per_hour := float(pot_count() * Balance.BATCH_PORTIONS) * 3600.0 / maxf(1.0, brew_time())
	return int(per_hour * Balance.CHEF_RAW_KEEP_HOURS) + sauce_coming()


func _chef_feed_surplus(hold_cuts: Dictionary) -> void:
	var excess := _raw_free(hold_cuts) - chef_raw_keep()
	if excess <= 0:
		return
	raw_meat.sort_custom(func(a, b): return float(a["value"]) * float(a["fresh"]) < float(b["value"]) * float(b["fresh"]))
	var paid := 0.0
	var fed := 0
	var i := 0
	while excess > 0 and i < raw_meat.size():
		var l: Dictionary = raw_meat[i]
		if hold_cuts.has(String(l["cut"])):
			i += 1
			continue
		var n := mini(excess, int(l["qty"]))
		paid += float(l["value"]) * Balance.SHOGGOTH_MULT * n
		l["qty"] = int(l["qty"]) - n
		excess -= n
		fed += n
		if int(l["qty"]) <= 0:
			raw_meat.remove_at(i)
		else:
			i += 1
	_sale_acc += paid
	var got := int(floor(_sale_acc))
	_sale_acc -= got
	cash += got
	book("cash", got, "the shoggoth hatch")
	book("cuts", -fed, "the shoggoth hatch")
	chef["fed"] = int(chef.get("fed", 0)) + fed
	journal("CHEF", "fed %d surplus raw cuts to the Shoggoth" % fed)


# ----------------------------------------------------------------------- v0.9.10: the chef's contracts
func chef_contracts_on() -> bool:
	return not chef.is_empty() and bool(chef.get("contracts", false))


## v0.9.18: the chef's one mode switch: MARKET (brew what the turf pays most for) or CONTRACTS FIRST
## (the contracts, then the market). Ingredient care and the overflow are always on.
func chef_mode() -> String:
	return "contracts" if chef_contracts_on() else "market"


func set_chef_contracts(on: bool) -> void:
	if chef.is_empty():
		return
	chef["contracts"] = on
	_note("CHEF", "chef mode %s" % chef_mode())
	if on:
		_chef_work(now())
	_commit()


## Raw meat the chef may sauce for the market: all but the cuts an open contract is waiting for.
func _raw_free(hold_cuts: Dictionary) -> int:
	var n := 0
	for l in raw_meat:
		if not hold_cuts.has(String(l["cut"])):
			n += int(l["qty"])
	return n


func _sauce_fits_contract(taste: Array, o: Dictionary) -> bool:
	return float(taste[int(o["taste"])]) >= float(o["level"]) - 0.001


## Every faction's open offer the chef can work: [[fac, offer], ...].
## v0.9.14: a faction at the top reputation level is left to you (its fee buys nothing you still need
## there), v0.9.15: unless you're short of Flux for the next temper on the kit you wear (the contracts
## are where Flux comes from; without them the careers' Flux dried up at 4 to 18).
func _chef_offers() -> Array:
	var out := []
	var short := chef_flux_short()
	for f in WorldDB.FACTION_ORDER:
		if Market.rep_level(f) >= Balance.REP_LEVELS.size() and not short:
			continue
		var o := contract_offer(f)
		if not o.is_empty():
			out.append([f, o])
	return out


## The chef's contract rounds: deliver what's ready, sauce each contract's cut with a sauce that meets
## its taste (brewing one when none is on hand or on the way), and keep the contract's ingredient for it.
## v0.9.15: the Flux the next temper of every worn part needs, against what you have.
func chef_flux_want() -> int:
	var want := 0
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if can_temper(it):
			want += int(temper_cost(it).get("flux", 0))
	return want


func chef_flux_short() -> bool:
	return chef_flux_want() > flux


## v0.9.13: the chef pays a contract's fee only when it leaves the hands' reserve (v0.9.16: THE HANDS KEEP,
## the one reserve the 8-Ball and the Overseer use; it had its own 20% before).
func _chef_can_pay(o: Dictionary) -> bool:
	return cash - int(o.get("cash", 0)) >= hands_floor()      # (v0.9.23: and what the 8-Ball saves for)


## Returns the cuts still waiting on a contract's sauce (the chef doesn't sauce those for the market).
func _chef_contracts(t: float) -> Dictionary:
	var hold := {}
	for fo in _chef_offers():
		var f: String = fo[0]
		var o: Dictionary = fo[1]
		if contract_missing(f).is_empty():
			if _chef_can_pay(o) and deliver_contract(f):
				chef["contracts_done"] = int(chef.get("contracts_done", 0)) + 1
				journal("CHEF", "delivered the %s contract" % f)
			continue
		var need := int(o["cuts"]) - contract_cuts_have(o)
		if need <= 0:
			continue
		var raw := 0
		for l in raw_meat:
			if String(l["cut"]) == String(o["cut"]):
				raw += int(l["qty"])
		if raw <= 0:
			continue
		# a sauce on hand that meets the taste
		var guard := 0
		while need > 0 and guard < 20:
			guard += 1
			var si := -1
			for i in sauces.size():
				if _sauce_fits_contract(sauces[i]["taste"], o):
					si = i
					break
			if si < 0:
				break
			var n := _apply_sauce(si, {}, String(o["cut"]), need)
			if n <= 0:
				break
			need -= n
			chef["sauced"] = int(chef.get("sauced", 0)) + n
		if need <= 0:
			if contract_missing(f).is_empty() and _chef_can_pay(o) and deliver_contract(f):
				chef["contracts_done"] = int(chef.get("contracts_done", 0)) + 1
				journal("CHEF", "delivered the %s contract" % f)
			continue
		var still_raw := false
		for l in raw_meat:
			if String(l["cut"]) == String(o["cut"]):
				still_raw = true
				break
		if not still_raw:
			continue
		hold[String(o["cut"])] = true
		# one on the way?
		var coming := false
		for p in pots:
			if _sauce_fits_contract(p["taste"], o):
				coming = true
				break
		if coming or pots.size() >= pot_count():
			continue
		var b := chef_contract_brew(o, f, t)
		if not b.is_empty() and _brew_at(b["recipe"], b["ings"], b["dials"], t):
			chef["brews"] = int(chef.get("brews", 0)) + 1
			if not _catching_up:
				journal("CHEF", "brewed %s %s for the %s contract" % [b["recipe"], str(b["ings"]), f])
			else:
				_away_brews += 1
	return hold


## The best sauce for a contract: like chef_best_brew for its faction, but only mixes whose taste reaches
## the contract's level (its taste dial pushed up as far as needed). {} if no mix gets there.
func chef_contract_brew(o: Dictionary, fac: String, t: float = -1.0) -> Dictionary:
	if t < 0.0:
		t = now()
	var ti := int(o["taste"])
	var lvl := float(o["level"])
	var ideal: Array = Market.ideal(fac, t)
	var have := []
	for id in WorldDB.INGREDIENTS:
		if int(ingredients.get(id, 0)) - int(_ing_reserve.get(id, 0)) > 0:
			have.append(id)
	var best := {}
	var best_score := -INF
	for r in recipes:
		if not WorldDB.RECIPES.has(r):
			continue
		var rd: Dictionary = WorldDB.RECIPES[r]
		for combo in _ing_combos(have, int(rd["slots"])):
			var dials := [0, 0, 0]
			for i in 3:
				var v := float(rd["base"][i])
				for ing in combo:
					if ing != "":
						v += float(WorldDB.INGREDIENTS[ing]["taste"][i])
				var reach := dial_range(i)
				var want := int(round(float(ideal[i]) - v))
				if i == ti:
					want = maxi(want, int(ceil(lvl - v - 0.001)))
				dials[i] = clampi(want, -reach, reach)
			var taste := recipe_taste(r, combo, dials)
			if float(taste[ti]) < lvl - 0.001:
				continue
			var fit := Market.fit(taste, fac, t)
			var n_used := 0
			for ing in combo:
				if ing != "":
					n_used += 1
			var score := fit * float(rd.get("value", 1.0)) - 0.002 * n_used
			if score > best_score:
				best_score = score
				best = {"recipe": r, "ings": combo, "dials": dials, "taste": taste, "fit": fit}
	return best


## The best sauce that can be brewed now for a faction: every recipe you know, every mix of
## the ingredients you have (empty slots allowed), the taste dials set as close to what the
## faction wants as your dial upgrades reach. Score = fit x the recipe's value; ties go to the
## mix that uses fewer (and fewer rare) ingredients. {recipe, ings, dials, taste, fit} or {}.
func chef_best_brew(fac: String = "", t: float = -1.0) -> Dictionary:
	if t < 0.0:
		t = now()
	var ideal: Array = Market.ideal(fac, t) if fac != "" else []
	var have := []
	for id in WorldDB.INGREDIENTS:
		if int(ingredients.get(id, 0)) - int(_ing_reserve.get(id, 0)) > 0:      # (v0.9.10: a contract's ingredient kept for it)
			have.append(id)
	var best := {}
	var best_score := -INF
	for r in recipes:
		if not WorldDB.RECIPES.has(r):
			continue
		var rd: Dictionary = WorldDB.RECIPES[r]
		for combo in _ing_combos(have, int(rd["slots"])):
			var dials := [0, 0, 0]
			if not ideal.is_empty():
				for i in 3:
					var v := float(rd["base"][i])
					for ing in combo:
						if ing != "":
							v += float(WorldDB.INGREDIENTS[ing]["taste"][i])
					var reach := dial_range(i)
					dials[i] = clampi(int(round(float(ideal[i]) - v)), -reach, reach)
			var taste := recipe_taste(r, combo, dials)
			var fit := Market.fit(taste, fac, t)
			var n_used := 0
			var n_rare := 0
			for ing in combo:
				if ing != "":
					n_used += 1
					if bool(WorldDB.INGREDIENTS[ing].get("rare", false)):
						n_rare += 1
			# v0.9.11: what it will sell for: the faction's fatigue with that taste counts (so it rotates)
			var score := fit * float(rd.get("value", 1.0)) * (Market.fatigue_mult(taste, fac) if fac != "" else 1.0) - 0.002 * n_used - 0.01 * n_rare
			if score > best_score:
				best_score = score
				best = {"recipe": r, "ings": combo, "dials": dials, "taste": taste, "fit": fit}
	return best


## Every mix of `slots` ingredients from what you have ("" = empty slot), never more of one
## than you hold, each mix once.
func _ing_combos(have: Array, slots: int) -> Array:
	var out := []
	_ing_combo_rec([""] + have, slots, 0, [], out)
	return out


func _ing_combo_rec(opts: Array, left: int, start: int, cur: Array, out: Array) -> void:
	if left == 0:
		out.append(cur.duplicate())
		return
	for i in range(start, opts.size()):
		var id: String = opts[i]
		if id != "" and cur.count(id) >= int(ingredients.get(id, 0)) - int(_ing_reserve.get(id, 0)):
			continue
		cur.append(id)
		_ing_combo_rec(opts, left - 1, i, cur, out)
		cur.pop_back()


func smoker_capacity() -> int:
	return Balance.SMOKER_BASE + Balance.SMOKER_PER_LEVEL * int(upgrades["smoker"])


## v0.9.18: one sell-to. The truck sells to, and the smoker loads for, the faction whose turf it is
## parked on (the smoker's own target picker is gone; the Kitchen's faction buttons park the truck).
func target_faction() -> String:
	return Market.faction_of_dest(parked)


## Moves sauced meat into the smoker, the cuts worth most to the target faction first.
## (v0.6.6: a batch that has already smoked a while is settled first, so cuts loaded on top
## start from raw instead of sharing its head start. Loading by hand also ends a pause.)
func load_smoker() -> int:
	smoker_hold = false
	var moved := _fill_smoker()
	_note("KITCHEN", "smoker loaded %d" % moved)
	_commit()
	return moved


func _fill_smoker() -> int:
	if smoker_cook > 0.0:
		settle_smoker()
	var fac := target_faction()
	var t := now()
	var held := _contract_hold()                 # v0.9.10: the chef keeps a contract's cuts for it
	# v0.9.85: each lot priced once, then sorted (the price was worked out twice for every comparison); and a
	# pile that has come apart into many lots is put together first
	if sauced_meat.size() > 200:
		var whole := _sauced_merged(sauced_meat)
		sauced_meat.clear()
		sauced_meat.append_array(whole)
	var priced := []
	for l in sauced_meat:
		priced.append([Market.unit_price(l, fac, t), l])
	priced.sort_custom(func(a, b): return float(a[0]) > float(b[0]))
	sauced_meat.clear()
	for pl in priced:
		sauced_meat.append(pl[1])
	var room := smoker_capacity() - smoker_count()
	var moved := 0
	while room > 0 and not sauced_meat.is_empty():
		var lot: Dictionary = sauced_meat[0]
		var n := mini(room, int(lot["qty"]))
		var part := lot.duplicate(true)
		part["qty"] = n
		smoker.append(part)
		lot["qty"] = int(lot["qty"]) - n
		if lot["qty"] <= 0:
			sauced_meat.remove_at(0)
		room -= n
		moved += n
	for h in held:
		_sauced_add(h)
	return moved


## v0.9.10: with COOK AND DELIVER CONTRACTS on, the sauced cuts each open contract counts (up to its size)
## stay out of the smoker (and so off the counter) until the chef delivers it. Takes them out of
## sauced_meat and returns them (the caller puts them back).
func _contract_hold() -> Array:
	var held := []
	if not chef_contracts_on():
		return held
	for fo in _chef_offers():
		var o: Dictionary = fo[1]
		var left := int(o["cuts"])
		var keep := []
		for l in sauced_meat:
			if left > 0 and _contract_fits(l, o):
				var h := mini(left, int(l["qty"]))
				var part: Dictionary = l.duplicate(true)
				part["qty"] = h
				held.append(part)
				left -= h
				l["qty"] = int(l["qty"]) - h
			if int(l["qty"]) > 0:
				keep.append(l)
		sauced_meat.clear()
		sauced_meat.append_array(keep)
	return held


## v0.6.6: the smoker keeps going between runs, at Balance.SMOKER_IDLE_RATE of the in-run
## speed (half). A batch smokes as one: cook_frac of every cut, as in a run.
func smoker_idle_time() -> float:
	return Balance.COOK_TIME / Balance.SMOKER_IDLE_RATE if Balance.SMOKER_IDLE_RATE > 0.0 else INF


## Seconds until the loaded batch is done between runs (INF when nothing is smoking).
func smoker_time_left() -> float:
	if smoker.is_empty() or Balance.SMOKER_IDLE_RATE <= 0.0:
		return INF
	return (1.0 - smoker_cook) * smoker_idle_time()


## Whether the smoker is cooking between runs right now (loaded, not paused, not mid-run).
func smoker_smoking() -> bool:
	return not in_run and not smoker.is_empty() and Balance.SMOKER_IDLE_RATE > 0.0


## Takes what has already smoked out of the smoker and onto the counter: smoker_cook of the
## batch, rounded down over the whole batch (best cuts first), not lot by lot. The rest stays
## in, unsmoked, and the batch starts again from 0. Returns the cuts moved.
func settle_smoker() -> int:
	var frac := clampf(smoker_cook, 0.0, 1.0)
	smoker_cook = 0.0
	var done_left := int(floor(smoker_count() * frac + 0.0001))
	var moved := 0
	var keep := []
	for l in smoker:
		var n := mini(done_left, int(l["qty"]))
		if n > 0:
			var c: Dictionary = l.duplicate(true)
			c["qty"] = n
			cooked_meat.append(c)
			done_left -= n
			moved += n
		if int(l["qty"]) - n > 0:
			var rest: Dictionary = l.duplicate(true)
			rest["qty"] = int(l["qty"]) - n
			keep.append(rest)
	smoker = keep
	return moved


# ----------------------------------------------------------------------- v0.9.21: a new truck (the prestige)
## See PrestigeDB. legacy = {level, berries, spent, shop {line: level}, oneoffs {id: n}, respec, trucks [...]}.
func _sanitize_legacy(raw) -> Dictionary:
	if not (raw is Dictionary) or (raw as Dictionary).is_empty():
		return {}
	var d: Dictionary = raw
	var shop := {}
	for k in (d.get("shop", {}) if d.get("shop", {}) is Dictionary else {}):
		if PrestigeDB.LINES.has(String(k)):
			shop[String(k)] = clampi(int(d["shop"][k]), 0, int(PrestigeDB.LINES[String(k)]["levels"]))
	var ones := {}
	for k in (d.get("oneoffs", {}) if d.get("oneoffs", {}) is Dictionary else {}):
		if PrestigeDB.ONE_OFFS.has(String(k)):
			ones[String(k)] = clampi(int(d["oneoffs"][k]), 0, int(PrestigeDB.ONE_OFFS[String(k)].get("times", 1)))
	var trucks := []
	for t in (d.get("trucks", []) if d.get("trucks", []) is Array else []):
		if t is Dictionary:
			trucks.append({"runs": int(t.get("runs", 0)), "best": int(t.get("best", 0)), "berries": int(t.get("berries", 0)), "when": float(t.get("when", 0.0)), "time": float(t.get("time", 0.0))})
	return {"level": maxi(0, int(d.get("level", 0))), "berries": maxi(0, int(d.get("berries", 0))), "spent": maxi(0, int(d.get("spent", 0))),
		"shop": shop, "oneoffs": ones, "respec": bool(d.get("respec", false)), "trucks": trucks}


func spicy_level() -> int:
	return int(legacy.get("level", 0))


func berries() -> int:
	return int(legacy.get("berries", 0))


## The Emporium's level on a line (0 = none).
func shop_level(id: String) -> int:
	return int((legacy.get("shop", {}) as Dictionary).get(id, 0)) if not legacy.is_empty() else 0


## A line's whole bonus (per level x levels): +0.06 flow, +3 HP, +◆15,000...
func shop_bonus(id: String) -> float:
	return float(PrestigeDB.LINES[id]["per"]) * shop_level(id)


func one_off(id: String) -> int:
	return int((legacy.get("oneoffs", {}) as Dictionary).get(id, 0)) if not legacy.is_empty() else 0


## v0.9.21: the Emporium's multiplier on an economy line (1 + its bonus), under the economy cap with the
## other sources the caller passes (their product).
func econ_mult(id: String, others := 1.0) -> float:
	return clampf(others * (1.0 + shop_bonus(id)), 0.0, Balance.CAP_ECON_MULT) / maxf(0.0001, others)


## v0.9.29 (F3): whether this would be the first new truck, and whether it is the early, smaller offer
## (the first truck, below UNLOCK_THREAT).
func first_truck() -> bool:
	return legacy.is_empty() or (legacy.get("trucks", []) as Array).is_empty()


func early_truck() -> bool:
	return first_truck() and int(stats.get("best_threat", 0)) < PrestigeDB.UNLOCK_THREAT


## The threat a new truck is offered from: FIRST_UNLOCK_THREAT for the first, UNLOCK_THREAT after.
func new_truck_threat() -> int:
	return PrestigeDB.FIRST_UNLOCK_THREAT if first_truck() else PrestigeDB.UNLOCK_THREAT


## The Harry Berries a new truck would pay now: 1 a threat level past 10 at your best map, 1 per 2 levels
## past 10 at every other map, and this week's Gauntlet score past 20. v0.9.29: the first truck sold
## below threat 20 pays 1 per 2 levels past 5 at the best map and nothing from the others.
func berries_now() -> Dictionary:
	var best_d := ""
	var best := 0
	for d in best_threat_at:
		if int(best_threat_at[d]) > best:
			best = int(best_threat_at[d])
			best_d = String(d)
	var early := early_truck()
	var from_best := (maxi(0, best - PrestigeDB.FIRST_BERRIES_FROM) / 2) if early else maxi(0, best - PrestigeDB.BERRIES_FROM)
	var from_others := 0
	if not early:
		for d in best_threat_at:
			if String(d) != best_d:
				from_others += maxi(0, int(best_threat_at[d]) - PrestigeDB.BERRIES_FROM) / 2
	var wk := week_index()
	var gscore := 0
	for b in board:                                    # this week's best Gauntlet threat
		if int(b.get("week", -1)) == wk:
			gscore = maxi(gscore, int(b.get("threat", 0)))
	var from_gauntlet := maxi(0, gscore - 20)
	return {"total": from_best + from_others + from_gauntlet, "best": from_best, "best_dest": best_d, "others": from_others, "gauntlet": from_gauntlet, "unlocked": best >= new_truck_threat(), "early": early}


func can_new_truck() -> bool:
	return int(stats.get("best_threat", 0)) >= new_truck_threat() and not in_run


## What a new truck keeps and what goes, with counts, for the sheet.
func new_truck_sheet() -> Dictionary:
	var kept_l := loadouts.slice(0, loadouts_kept())
	return {
		"goes": [["parts", stash.size()], ["sprinkles", cash], ["materials", int(_sum_values(mats))],
			["set blueprints", set_blueprints.size()], ["exotic blueprints", exotic_blueprints.size()], ["favor", int(_sum_values(favor))],
			["buildings and plots", plots.size()], ["cuts of meat", raw_count() + sauced_count() + cooked_count() + smoker_count()]],
		"stays": [["recipes", recipes.size()], ["lane blueprints", lane_blueprints.size()], ["still blueprints", still_blueprints.size()],
			["loadouts, as custom orders", kept_l.size()], ["custom orders", custom_ads.size()], ["cats (bare)", crew.size()],
			["settings", 1], ["the journal and the Gauntlet board", 1]],
		"berries": berries_now(),
	}


func loadouts_kept() -> int:
	return PrestigeDB.LOADOUTS_KEPT + one_off("loadout")


## Sell the truck. Pays the berries, keeps the keeps, starts the Smokehouse over (one Spicy Level up),
## and applies the one-offs. False if it isn't offered yet.
func new_truck() -> bool:
	if not can_new_truck():
		return false
	var pay: Dictionary = berries_now()
	var lg := legacy.duplicate(true) if not legacy.is_empty() else _sanitize_legacy({"level": 0})
	lg["level"] = int(lg.get("level", 0)) + 1
	lg["berries"] = int(lg.get("berries", 0)) + int(pay["total"])
	lg["respec"] = true
	var trucks: Array = lg.get("trucks", [])
	trucks.append({"runs": int(stats.get("runs", 0)), "best": int(stats.get("best_threat", 0)), "berries": int(pay["total"]), "when": now(), "time": float(stats.get("play_time", 0.0))})
	lg["trucks"] = trucks
	# the keeps
	var k_recipes := recipes.duplicate(true)
	var k_lanes := lane_blueprints.duplicate(true)
	var k_stills := still_blueprints.duplicate(true)
	var k_customs := custom_ads.duplicate(true)
	var k_next_custom := next_custom
	var k_orders := []                                 # the first loadouts, as custom builds
	for i in mini(loadouts_kept(), loadouts.size()):
		var l: Dictionary = loadouts[i]
		var d := _kit_as_ad(l.get("parts", {}), l.get("tanks", []))
		d["product"] = "%s (ORDER)" % String(l["name"]).to_upper()
		k_orders.append(d)
	var k_cats := []
	for e in crew:
		k_cats.append({"id": int(e["id"]), "name": String(e["name"]), "coat": String(e["coat"]), "trait": String(e.get("trait", "")), "trips": int(e.get("trips", 0)), "kills": int(e.get("kills", 0))})
	var k_next_crew := next_crew_id
	var k_reserve := keep_cash
	var k_feast := feast_auto
	var k_five := [five_on, five_keep.duplicate()]
	var k_remote := [remote_on, remote_truck]
	var k_stats := stats.duplicate(true)
	var k_board := board.duplicate(true)
	var k_eb_prefs := {}
	for key in ["idle", "crew_idle", "crew_farm", "crew_minutes", "start_mode", "auto_equip", "gauntlet", "temper", "delay"]:
		if eightball.has(key):
			k_eb_prefs[key] = eightball[key]
	_note("PRESTIGE", "a new truck: Spicy Level %d, +%d Harry Berries (best %d, %d runs)" % [int(lg["level"]), int(pay["total"]), int(stats.get("best_threat", 0)), int(stats.get("runs", 0))])
	if crew_sim != null:
		crew_sim.clear_all()
	new_game()
	legacy = lg
	recipes = k_recipes
	lane_blueprints = k_lanes
	still_blueprints = k_stills
	custom_ads = k_customs
	next_custom = k_next_custom
	for d in k_orders:
		_add_custom_ad(d, String(d["product"]))
	crew = []
	for c in k_cats:
		var tr_id := String(c.get("trait", ""))
		crew.append({"id": int(c["id"]), "name": String(c["name"]), "coat": String(c["coat"]), "trait": tr_id if tr_id != "" else roll_trait(),
			"equipped": {}, "tanks": [], "armor": ItemDB.STARTER_ARMOR, "dest": "outskirts",
			"start_mode": "auto", "start_threat": 0, "truck_mode": "hurt", "truck_at": 10, "loop": false,
			"trip": {}, "rest_until": 0.0, "trips": int(c["trips"]), "kills": int(c["kills"]), "report": {}, "telemetry": {}, "history": []})
	next_crew_id = k_next_crew
	keep_cash = k_reserve
	feast_auto = k_feast
	five_on = bool(k_five[0])
	five_keep = k_five[1]
	remote_on = bool(k_remote[0])
	remote_truck = float(k_remote[1])
	# the journal and the board stay as history; the new truck's own counters start at 0
	stats["milestones"] = k_stats.get("milestones", {})
	stats["trucks_runs"] = int(k_stats.get("trucks_runs", 0)) + int(k_stats.get("runs", 0))
	stats["tabs_open"] = {}                                 # (every tab is open: a new truck isn't a first hour)
	for t in TAB_ORDER:
		stats["tabs_open"][t] = true
	board = k_board
	_eb_prefs = k_eb_prefs
	# the one-offs
	cash += int(shop_bonus("startcash"))
	if one_off("farm") > 0:
		meat_farm = {"acc": 0.0, "grown": 0, "since": now()}
	if one_off("shed2") > 0:
		upgrades["shed"] = maxi(int(upgrades.get("shed", 0)), 2)
		upgrades["pantry"] = maxi(int(upgrades.get("pantry", 0)), 2)
	if one_off("chef_cat") > 0:
		hire_chef()
	if one_off("eightball") > 0:
		hire_eightball()
		set_eightball(true)
	for c in crew:
		if not eightball.is_empty():
			cat_goals(int(c["id"]))
	notify.emit("A new truck. Spicy Level %d: %d Harry Berries in hand (%d in all). The Needless Complexity Emporium is on the top bar." % [spicy_level(), berries(), int(legacy["berries"]) + int(legacy.get("spent", 0))], UITheme.ACCENT)
	_commit()
	return true


## v0.9.21: the 8-Ball's settings from the truck before, put back when it's hired again.
var _eb_prefs := {}


## Buy a level on a line (or a one-off). False when it can't (no berries, at the cap).
func buy_shop(id: String) -> bool:
	if legacy.is_empty():
		return false
	if PrestigeDB.LINES.has(id):
		var lvl := shop_level(id)
		if lvl >= int(PrestigeDB.LINES[id]["levels"]):
			return false
		var c := PrestigeDB.cost(id, lvl)
		if berries() < c:
			return false
		legacy["berries"] = berries() - c
		legacy["spent"] = int(legacy.get("spent", 0)) + c
		if not legacy.get("shop", null) is Dictionary:
			legacy["shop"] = {}
		legacy["shop"][id] = lvl + 1
		_note("PRESTIGE", "bought %s level %d for %d berries" % [id, lvl + 1, c])
		_commit()
		return true
	if PrestigeDB.ONE_OFFS.has(id):
		var have := one_off(id)
		if have >= int(PrestigeDB.ONE_OFFS[id].get("times", 1)):
			return false
		var c2 := int(PrestigeDB.ONE_OFFS[id]["cost"])
		if berries() < c2:
			return false
		legacy["berries"] = berries() - c2
		legacy["spent"] = int(legacy.get("spent", 0)) + c2
		if not legacy.get("oneoffs", null) is Dictionary:
			legacy["oneoffs"] = {}
		legacy["oneoffs"][id] = have + 1
		_note("PRESTIGE", "bought %s for %d berries" % [id, c2])
		_commit()
		return true
	return false


## The free respec, once a Spicy Level: every line back to 0 and the berries back (the one-offs stay).
func respec_shop() -> bool:
	if legacy.is_empty() or not bool(legacy.get("respec", false)):
		return false
	var back := 0
	for id in legacy.get("shop", {}):
		for i in int(legacy["shop"][id]):
			back += PrestigeDB.cost(String(id), i)
	legacy["shop"] = {}
	legacy["berries"] = berries() + back
	legacy["spent"] = maxi(0, int(legacy.get("spent", 0)) - back)
	legacy["respec"] = false
	_note("PRESTIGE", "respec: %d berries back" % back)
	_commit()
	return true


# ----------------------------------------------------------------------- v0.9.20: the first hour
## The Smokehouse's tabs open in order with what you've done (the audit's B15): LOADOUT and MAP from the
## start; CRAFT at your first run that gets out; PRODUCTION at your first raw meat; REFINE at your first Mutated
## part or at the threat that opens T2; CREW at your first hire; SHOWROOM at threat 6; AUTOMATION at the 8-Ball.
## A tab once open stays open (stats.tabs_open), a link that opens a tab opens it for good, and a game with 12 runs
## or best threat 8 has them all (an older save loses nothing).
## v0.9.89: CRAFT waited for a salvaged part, and since v0.9.88 nothing drops one: a new game's CRAFT tab stayed
## shut until run 12 or threat 8, with every part to be built there. REFINE waited for a Mutated part only.
const TAB_ORDER := ["loadout", "craft", "refine", "production", "kitchen", "map", "cats", "crew", "showroom", "automation"]
var TAB_HINTS := {                 # [the line beside the tabs, the longer note in its tooltip]
	"craft": ["NEXT: CRAFT, AT YOUR FIRST RUN THAT GETS OUT. FIGHT, START THE TRUCK, GET HOME.", "Fight at the Smokehouse Outskirts, start the truck while you're comfortable and bring the meat and materials home. A short run that gets out beats a long one that doesn't. CRAFT opens when a run gets out: every part is built there, from Sprinkles and what the mutants drop."],
	"production": ["NEXT: STILLS & KITCHEN, AT YOUR FIRST RAW MEAT. BRING MEAT HOME.", "STILLS and KITCHEN open when you bring raw meat home. Upgrade your fuel stills on STILLS, and brew sauces, smoke meat, and hire a Chef on KITCHEN."],
	"kitchen": ["NEXT: KITCHEN, AT YOUR FIRST RAW MEAT. BRING MEAT HOME.", "KITCHEN opens when you bring raw meat home: brew sauces, sauce and smoke cuts, cook Feasts, and deliver Faction Contracts."],
	"refine": ["NEXT: REFINE, AT THREAT %d OR YOUR FIRST MUTATED (PURPLE) PART." % int(Balance.TIER_UNLOCK[2]), "REFINE opens at best threat %d, where tier 2 opens (a part is raised a tier there), or with your first Mutated part (the purple quality; a better Workbench builds them). Refining raises a part's tier and quality, rerolls affixes and gives parts behaviors." % int(Balance.TIER_UNLOCK[2])],
	"crew": ["NEXT: CREW, AT YOUR FIRST HIRE (CATS TAB).", "CREW opens with your first hire: cats queue at the counter on the CATS tab; high-five them for rewards, and HIRE up to 6 cats onto the crew to run live off-screen Shoggoth builds."],
	"showroom": ["NEXT: THE SHOWROOM, AT THREAT 6. PUSH A RUN DEEPER.", "The SHOWROOM opens at threat 6: tested flamethrower builds you can order. Reach threat 3 anywhere to open the Rust Flats. Watch the heat bar: at 100% the gun locks out for 2 s while it vents; a hold from cold lasts about 15 s."],
	"automation": ["NEXT: 8-BALL, WITH THE 8-BALL (HIRE IT ON THE MAP).", "8-BALL opens when you hire the Magic 8-Ball (the Map tab's line, free): it runs the pig for you, one Shoggoth run after another, working a list of goals, and sends the crew."],
}


func tab_open(tab: String) -> bool:
	if not TAB_ORDER.has(tab):
		return true
	var seen: Dictionary = stats.get("tabs_open", {})
	if bool(seen.get(tab, false)):
		return true
	var open := false
	match tab:
		"loadout", "map", "cats":
			open = true
		"craft":
			open = int(stats.get("extractions", 0)) > 0
		"production", "kitchen":
			open = raw_count() > 0 or sauced_count() > 0 or cooked_count() > 0 or int(stats.get("cuts_sold", 0)) > 0
		"refine":
			open = stash.any(func(it): return int(it.get("quality", 0)) >= 3) or int(stats.get("best_threat", 0)) >= int(Balance.TIER_UNLOCK[2])
		"crew":
			open = not crew.is_empty() or not chef.is_empty()
		"showroom":
			open = int(stats.get("best_threat", 0)) >= 6
		"automation":
			open = not eightball.is_empty()
	if int(stats.get("runs", 0)) >= 12 or int(stats.get("best_threat", 0)) >= 8:
		open = true
	if tab == "showroom" and int(stats.get("runs", 0)) >= Balance.SHOWROOM_RUNS:      # v0.9.91 (A2): the Showroom sooner
		open = true
	if open:
		open_tab(tab)
	return open


## Opens a tab for good (a link into it, or its condition met).
func open_tab(tab: String) -> void:
	if not stats.get("tabs_open", null) is Dictionary:
		stats["tabs_open"] = {}
	if not bool(stats["tabs_open"].get(tab, false)):
		stats["tabs_open"][tab] = true
		_note("HUB", "the %s tab opens" % tab.to_upper())


## The next tab still to open, in order ("" when they're all open).
func next_tab_to_open() -> String:
	for t in TAB_ORDER:
		if not tab_open(t):
			return t
	return ""


## v0.9.18 (B8): the threat a best-threat goal on the 8-Ball's list is pushing dest to (0 = none pushing there).
func threat_goal_target(dest: String) -> int:
	if eightball.is_empty():
		return 0
	for g in goals():
		if goal_kind(g) != "threat" or goal_paused(g) or goal_done(g):
			continue
		var d := String(g.get("dest", ""))
		if d == "":
			d = _deepest_dest()
		if d == dest:
			return int(g["threat"])
	return 0


## v0.9.18: sell to a faction = park on its turf (the one place the sell-to is set).
func sell_to(fac: String) -> bool:
	var d := faction_dest(fac)
	if d == "" or not dest_unlocked(d):
		return false
	park(d)
	return true


## v0.6.6: what has smoked so far goes onto the counter, the rest back with the sauced meat,
## and the smoker stays off between runs until you load it again (a run still loads it).
func unload_smoker() -> void:
	settle_smoker()
	for l in smoker:
		_sauced_add(l)
	smoker.clear()
	smoker_cook = 0.0
	smoker_hold = true
	_note("KITCHEN", "smoker unloaded")
	_commit()


# ======================================================================= runs
func prepare_run() -> void:
	# v0.6.6: what smoked in the hub is safe on the counter; the run smokes a fresh, full batch
	settle_smoker()
	smoker_hold = false
	_feast_for_run()                 # v0.8.2: the feast (cooked first if one is picked for every run)
	_fill_smoker()
	_keep_run += 1
	in_run = true
	_order_keep()                    # v0.9.84: the keep list for this run, worked out now and not at the first drop
	stats["runs"] = int(stats["runs"]) + 1
	_note("RUN", "prepared run %d: smoker loaded with %d cuts, %d raw / %d sauced / %d on the counter" % [int(stats["runs"]), smoker_count(), raw_count(), sauced_count(), cooked_count()])
	save_game()


func current_dest_data() -> Dictionary:
	return WorldDB.DESTINATIONS[destination]


## v0.6 fix: the easiest one first. Fuels load in file order, so Sewer Delta used to offer
## Fryer Oil (threat 12) before Swamp Napalm (threat 4) and held Napalm back until you
## had extracted from threat 12 there.
func blueprint_for_dest(dest: String) -> Dictionary:
	var best := {}
	for fid in FuelDB.FUELS:
		var bp: Dictionary = FuelDB.FUELS[fid]["blueprint"]
		if bp.get("dest", "") == dest and not still_blueprints.has(fid):
			if best.is_empty() or int(bp["threat"]) < int(best["threat"]):
				best = {"fuel": fid, "threat": int(bp["threat"])}
	return best


## result: extracted, threat, time, kills, dest, raw {cut: [qty, value]}, mats {}, ingredients {},
## salvage [items], blueprint (fuel id), cook_frac
func bank_run(result: Dictionary) -> void:
	memo_begin()                                 # v0.9.84: one scope for the whole way home (a change still empties it)
	_bank_run(result)
	memo_end()
	_goals_t = 5.0                               # v0.9.97: the haul is in: the hands' turn first, then the Overseer's
	_overseer_t = 0.0


func _bank_run(result: Dictionary) -> void:
	in_run = false
	restock_showroom()                   # v0.9.0: new stock in the Showroom after every run
	var extracted: bool = result.get("extracted", false)
	var threat := int(result.get("threat", 0))
	var dest: String = result.get("dest", destination)
	stats["kills"] = int(stats["kills"]) + int(result.get("kills", 0))
	var best_before := int(stats["best_threat"])
	stats["best_threat"] = maxi(int(stats["best_threat"]), threat)
	if best_before < new_truck_threat() and int(stats["best_threat"]) >= new_truck_threat():       # v0.9.29 (F3)
		notify.emit("A NEW TRUCK is offered (Esc > NEW TRUCK): sell this one for Harry Berries and start the Smokehouse over, keeping what you've learned%s." % (" (a smaller purse before best threat %d)" % PrestigeDB.UNLOCK_THREAT if early_truck() else ""), UITheme.ACCENT)
	best_threat_at[dest] = maxi(int(best_threat_at.get(dest, 0)), threat)
	stats["best_time"] = maxf(float(stats["best_time"]), float(result.get("time", 0.0)))
	var mat_gain: Dictionary = result.get("mats", {})
	var ing_gain: Dictionary = result.get("ingredients", {})
	var lost_share := 0.0
	if extracted:
		stats["extractions"] = int(stats["extractions"]) + 1
		# v0.7.7: the faction whose turf this was hears of every kill (the turf's reputation)
		var turf := Market.faction_of_dest(dest)
		var weight := float(result.get("rep_weight", float(result.get("kills", 0))))
		if turf != "" and weight > 0.0:
			var pts := weight * Balance.REP_PER_KILL * (1.0 + feast_buff("rep"))     # v0.8.2: a feast
			_add_rep(turf, pts)
			result["rep_gain"] = pts
			result["rep_fac"] = turf
			var lost := _rival_loss(turf, pts)                                      # v0.9.28: its rival hears of it too
			if lost > 0.0:
				result["rival_loss"] = lost
				result["rival_fac"] = WorldDB.rival_of(turf)
		var raw: Dictionary = result.get("raw", {})
		var meat_m := econ_mult("meat")                                # v0.9.21: the Emporium's meat value
		# v0.9.50: the cats' boosts are spent on this run
		if not bool(result.get("gauntlet", false)) and run_boosts_text() != "":
			result["boosts"] = run_boosts_text()
			meat_m *= 1.0 + Balance.CAT_BOOST_MEAT * int(run_boosts["meat"])
			if int(run_boosts["salvage"]) > 0:              # v0.9.88: a MATERIAL boost: more of the place's material
				var nb: Dictionary = result.get("named", {})
				var pid := RecipeDB.place_id(dest)
				nb[pid] = int(nb.get(pid, 0)) + int(run_boosts["salvage"]) * Balance.CAT_BOOST_PLACE
				result["named"] = nb
			run_boosts = {"meat": 0, "salvage": 0}
		for key in raw:
			var e: Array = raw[key]
			raw_meat.append({"cut": key.split("@")[0], "qty": int(e[0]), "value": snappedf(float(e[1]) * meat_m, 0.001), "fresh": 1.0})
			if int(e[0]) > 0:
				book("cuts", int(e[0]), "runs")
		result["order"] = _order_after_run([])
		_gain_mutagen(int(result.get("mutagen", 0)), "runs")
		var bp: String = result.get("blueprint", "")
		if bp != "" and not still_blueprints.has(bp):
			still_blueprints.append(bp)
		var frac := clampf(float(result.get("cook_frac", 0.0)), 0.0, 1.0)
		var leftover := []
		var cooked_n := 0
		for l in smoker:
			var done := int(floor(int(l["qty"]) * frac + 0.0001))
			cooked_n += done
			if done > 0:
				var c: Dictionary = l.duplicate(true)
				c["qty"] = done
				cooked_meat.append(c)
			if int(l["qty"]) - done > 0:
				var rest: Dictionary = l.duplicate(true)
				rest["qty"] = int(l["qty"]) - done
				leftover.append(rest)
		smoker.clear()
		smoker_cook = 0.0
		for lo_lot in leftover:
			_sauced_add(lo_lot)                       # (v0.9.85: back onto the lots they came from)
		result["smoker_cooked"] = cooked_n      # v0.6.2: what was really cooked (rounded per batch), for the result screen
	else:
		stats["deaths"] = int(stats["deaths"]) + 1
		lost_share = minf(Balance.MAT_DEATH_LOSS_MAX, Balance.MAT_DEATH_LOSS_BASE + Balance.MAT_DEATH_LOSS_PER_THREAT * threat)
		_overcook_smoker()
		# v0.8.4: an 8-Ball run's death counts against its goal (_goal_after_run): two in a row lower
		# that goal's threat by 1, rather than stopping the 8-Ball
	var drop_m := econ_mult("drops")                                  # v0.9.21: the Emporium's drops
	for m in mat_gain:
		add_mat(m, floor(float(mat_gain[m]) * (1.0 - lost_share) * drop_m), true, "runs")     # v0.8.2: storage caps apply
	var ing_n := 0
	for ing in ing_gain:
		var n := int(floor(int(ing_gain[ing]) * (1.0 - lost_share)))
		if n > 0:
			add_ingredient(ing, n, true, "runs")
			ing_n += n
	result["ingredients_banked"] = ing_n         # v0.6.2: the screen rounded the total, the bank each kind
	var exo_gain: Dictionary = result.get("exo_mats", {})       # v0.7.8: exotic materials
	var exo_banked := {}
	for xm in exo_gain:
		var xn := int(floor(int(exo_gain[xm]) * (1.0 - lost_share) * drop_m))
		if xn > 0:
			add_exo_mat(xm, xn, "runs")
			exo_banked[xm] = xn
	result["exo_banked"] = exo_banked
	var named_gain: Dictionary = result.get("named", {})        # v0.9.88: named materials, banked like the exotic ones
	var named_banked := {}
	for nm_id in named_gain:
		var nn := int(floor(int(named_gain[nm_id]) * (1.0 - lost_share) * drop_m))
		if nn > 0:
			add_named(str(nm_id), nn, "runs")
			named_banked[str(nm_id)] = nn
	result["named_banked"] = named_banked
	var fx := int(floor(mini(Balance.CAP_FLUX * int(result.get("bosses", 1)), int(result.get("flux", 0))) * (1.0 - lost_share)))     # v0.9.18: a boss's Flux; v0.9.21: the Emporium's, under the cap
	if fx > 0:
		_gain_flux(fx, "bosses", Market.faction_of_dest(dest))               # v0.9.26: favor with the map's faction
	result["flux_banked"] = fx
	if not extracted:
		_gain_mutagen(int(floor(int(result.get("mutagen", 0)) * (1.0 - lost_share))), "runs")
	if bool(result.get("gauntlet", false)):
		_submit_gauntlet(result)
		gauntlet_armed = false
		_leave_gauntlet()
	result["lost_share"] = lost_share
	result["sold"] = sell_all(now())             # v0.9.26: the run's smoked meat sells now; the result says what it made
	last_run_earned = int(result["sold"])        # v0.9.84: what the feast for every run is weighed against
	_haul_seen(result)                           # v0.9.50: what a run brings, for the cats' amounts
	result["overflow"] = _overflow_run           # v0.8.2: Sprinkles from what storage turned away
	_overflow_run = 0
	if run_feast != "":
		result["feast"] = String(WorldDB.FEASTS[run_feast]["name"])
	run_feast = ""
	_eb_finished = 0
	_goal_after_run(result)                  # v0.8.4: did the run move its goal?
	goals_tick()
	if _eb_finished > 0 and bool(eightball.get("stop_goal", false)) and eightball_on():      # v0.9.48
		set_eightball(false)
		_eb_tell("The Magic 8-Ball stopped: an instruction finished.", UITheme.ACCENT)
	last_run = result
	_journal_run(result)
	_check_milestones()
	_commit()


func _overcook_smoker() -> void:
	for l in smoker:
		var c: Dictionary = l.duplicate(true)
		c["over"] = true
		cooked_meat.append(c)
	smoker.clear()
	smoker_cook = 0.0


# ======================================================================= sales + reputation
func sell_interval() -> float:
	return Balance.SELL_INTERVAL / maxf(0.01, Balance.TUNE_SELL)      # v0.9.16: the counter's levels raise the price, not the speed


## v0.9.16: what a Serving Counter level does now: +COUNTER_PRICE_PER_LEVEL on every cut sold.
func counter_price_mult() -> float:
	var own := 1.0 + Balance.COUNTER_PRICE_PER_LEVEL * int(upgrades.get("counter", 0))
	return own * econ_mult("price", own)                                  # v0.9.21: the Emporium, under the x3 cap


## v0.9.21: the chef's share of a sale: Balance.CHEF_CUT less the Emporium's line (never under 1%).
func chef_cut() -> float:
	return maxf(0.01, Balance.CHEF_CUT - shop_bonus("chef"))


## v0.9.26: what the smoker's load would sell for to a faction right now (the kitchen's line).
func smoker_value(fac: String, t: float) -> float:
	var v := 0.0
	for l in smoker:
		v += Market.unit_price(l, fac, t) * int(l["qty"])
	return v


## v0.9.26: the glut is gone with the counter's speed (nothing waits); 1.0 for the screens that asked.
func glut_factor() -> float:
	return 1.0


## v0.9.26: what the counter does now.
func market_text() -> String:
	return "SMOKED MEAT SELLS THE MOMENT IT IS SMOKED, AT THE PRICE THE PARKED FACTION PAYS (v0.9.26)"


## The price multiplier at a glut factor: (1 / factor) ^ GLUT_PRICE_EXP.
func glut_price(factor: float) -> float:
	return pow(1.0 / maxf(1.0, factor), Balance.GLUT_PRICE_EXP)


## v0.9.26 (the meat, D3): smoked meat sells the moment it is smoked. The counter's speed is gone (the
## drip was a pacing device from before the chef and the smoker-between-runs; it hid a run's payoff);
## price, fit, the favourite cut and the parked faction stay. Returns the Sprinkles the sale made.
func sell_all(t: float) -> int:
	var before := cash
	var guard := 0
	while not cooked_meat.is_empty() and guard < 500000:
		guard += 1
		_sell_one(t, 1.0)
	sell_acc = 0.0
	glut = 1.0
	return cash - before


## (kept for the tick and the offline catch-up: everything smoked sells at once now)
func _sell_for(_dt: float, t: float) -> void:
	if not cooked_meat.is_empty():
		sell_all(t)


func _sell_one(t: float, mult := 1.0) -> float:
	if cooked_meat.is_empty():
		return 0.0
	var fac := Market.faction_of_dest(parked)
	var lot: Dictionary = cooked_meat[0]
	var price := Market.unit_price(lot, fac, t) * mult
	_sale_acc += price                         # v0.9.10: kept exact (a cut can sell for under a Sprinkle)
	var got := int(floor(_sale_acc))
	_sale_acc -= got
	cash += got
	book("cash", got, "meat sales")
	stats["sales_cash"] = int(stats["sales_cash"]) + got
	if not chef.is_empty():
		# v0.7.5: the chef's cut, kept exact over many sales
		_chef_acc += price * chef_cut()
		var pay := int(floor(_chef_acc))
		if pay > 0:
			_chef_acc -= pay
			cash -= pay
			book("cash", -pay, "the chef's cut")
			chef["paid"] = int(chef.get("paid", 0)) + pay
			stats["chef_paid"] = int(stats.get("chef_paid", 0)) + pay
	stats["cuts_sold"] = int(stats["cuts_sold"]) + 1
	book("cuts", -1, "meat sales")
	sales_today += price
	if fac != "":
		var taste: Array = lot.get("taste", [0, 0, 0])
		var fit := Market.fit(taste, fac, t)
		if fit > 1.0 and not lot.get("over", false):
			_add_rep(fac, (fit - 1.0) * Balance.REP_PER_GOOD_CUT)
	lot["qty"] = int(lot["qty"]) - 1
	if lot["qty"] <= 0:
		cooked_meat.remove_at(0)
	return price


func _add_rep(fac: String, pts: float) -> void:
	pts *= Balance.TUNE_REP                  # v0.7.7: the BALANCE menu
	pts *= econ_mult("rep")                  # v0.9.21: the Emporium
	var before := Market.rep_level(fac)
	rep[fac] = float(rep[fac]) + pts
	favor[fac] = float(favor.get(fac, 0.0)) + pts      # v0.7.8: favor to spend on exotic blueprints
	book("favor", pts, fac)
	var after := Market.rep_level(fac)
	for lvl in range(before + 1, after + 1):
		_grant_rep_reward(fac, lvl)


## v0.9.28 (E2): kills on `fac`'s turf cost its rival RIVAL_REP_SHARE of the points (after the tuning
## `_add_rep` applies), never below the rival's current level's threshold. Favor is untouched.
## Returns what was lost.
func _rival_loss(fac: String, pts: float) -> float:
	var rv := WorldDB.rival_of(fac)
	if rv == "" or pts <= 0.0:
		return 0.0
	var loss := pts * Balance.TUNE_REP * econ_mult("rep") * Balance.RIVAL_REP_SHARE
	var lvl := Market.rep_level(rv)
	var floor_pts := float(Balance.REP_LEVELS[lvl - 1]) if lvl > 0 else 0.0
	var cur := float(rep.get(rv, 0.0))
	var after := maxf(floor_pts, cur - loss)
	rep[rv] = after
	return cur - after


func _grant_rep_reward(fac: String, lvl: int) -> void:
	if int(rep_rewards_claimed[fac]) >= lvl:
		return
	rep_rewards_claimed[fac] = lvl
	var r: Dictionary = WorldDB.FACTIONS[fac]["rewards"].get(lvl, {})
	if r.has("recipe") and not recipes.has(r["recipe"]):
		recipes.append(r["recipe"])
	if r.has("set_blueprint") and SetDB.SETS.has(r["set_blueprint"]):
		for piece in SetDB.SETS[r["set_blueprint"]]["pieces"]:
			if not set_blueprints.has(piece):
				set_blueprints.append(piece)
	notify.emit("%s reputation %d: %s" % [WorldDB.FACTIONS[fac]["name"], lvl, r.get("text", "")], UITheme.ACCENT)


func rare_available(ing: String) -> String:
	for fac in WorldDB.FACTIONS:
		for lvl in WorldDB.FACTIONS[fac]["rewards"]:
			var r: Dictionary = WorldDB.FACTIONS[fac]["rewards"][lvl]
			if r.get("rare", "") == ing and Market.rep_level(fac) >= int(lvl):
				return fac
	return ""


func buy_rare(ing: String) -> bool:
	if rare_available(ing) == "" or not pay({"cash": int(WorldDB.INGREDIENTS[ing]["price"])}, "rare ingredients"):
		return false
	add_ingredient(ing, 1, false, "bought")
	_note("BUY", "rare ingredient " + ing)
	_commit()
	return true


# ======================================================================= cats
func cat_queue_cap() -> int:
	return Balance.CAT_QUEUE_BASE + Balance.CAT_QUEUE_PER_LEVEL * int(upgrades["cat_queue"])


## v0.9.7: whether the High-Five Machine is built and switched on.
func five_machine_running() -> bool:
	return int(upgrades.get("five_machine", 0)) >= 1 and five_on


## v0.9.50: the machine's high fives per cat that arrives, at its level.
func five_machine_rate() -> float:
	return float(Balance.FIVE_MACHINE_RATES[clampi(int(upgrades.get("five_machine", 0)) - 1, 0, Balance.FIVE_MACHINE_RATES.size() - 1)])


## v0.12.0: High-Five Machine can be paused/resumed at any time (saved in `five_on`).
func set_five_machine(on: bool) -> void:
	if five_on == on:
		return
	five_on = on
	_note("CAT", "High-Five Machine %s" % ("resumed" if on else "paused"))
	save_game()
	kitchen_changed.emit()


## v0.9.8: the coat at the front of the line that the machine stops at ("" when it doesn't).
func five_kept() -> String:
	if cat_queue.is_empty():
		return ""
	var c := String(cat_queue[0])
	return c if five_keep.has(c) and cat_shelf.size() >= Balance.CAT_SHELF else ""      # v0.9.50: it only stops when the shelf is full


## Keep (or stop keeping) a coat: the machine sets it aside on the shelf and waits when the shelf is full.
func set_five_keep(coat: String, keep: bool) -> void:
	if not WorldDB.CATS.has(coat):
		return
	if keep and not five_keep.has(coat):
		five_keep.append(coat)
	elif not keep:
		five_keep.erase(coat)
	_note("CAT", "High-Five Machine %s %s" % ["keeps" if keep else "doesn't keep", coat])
	save_game()
	kitchen_changed.emit()


## Seconds to the machine's next high five (0 when it's off).
func five_machine_next() -> float:
	if not five_machine_running():
		return 0.0
	return maxf(0.0, (1.0 - five_acc) * cat_interval() / five_machine_rate())


func cat_interval() -> float:
	return Balance.CAT_INTERVAL / (1.0 + Balance.CATNIP_SPEED_PER_LEVEL * int(upgrades["catnip"]))


func random_coat() -> String:
	var lure_coat := ""
	if active_lure != "" and WorldDB.LURES.has(active_lure):
		lure_coat = WorldDB.LURES[active_lure]["coat"]
	var total := 0.0
	var w := {}
	var rare := cat_rare_mult()
	for c in WorldDB.CATS:
		var cw: float = WorldDB.CATS[c]["weight"]
		if bool(WorldDB.CATS[c].get("rare", false)):
			cw *= rare                           # v0.9.50: rare coats grow likelier as you go deeper
		if c == lure_coat:
			cw *= Balance.LURE_WEIGHT
		w[c] = cw
		total += cw
	var r := rng.randf() * total
	for c in w:
		r -= w[c]
		if r <= 0.0:
			return c
	return "short"


## v0.9.50: how much likelier the rare coats are at your best threat.
func cat_rare_mult() -> float:
	return minf(Balance.CAT_RARE_MAX, 1.0 + float(stats.get("best_threat", 0)) * Balance.CAT_RARE_PER_THREAT)


func lure_unlocked(id: String) -> bool:
	return WorldDB.LURES.has(id) and int(cats_met.get(String(WorldDB.LURES[id]["coat"]), 0)) > 0


static func _pay_name(pay: Array) -> String:
	var o: Dictionary = pay[2]
	match String(pay[0]):
		"cash": return "SPRINKLES"
		"mat": return String(WorldDB.MATERIALS[o.get("mat", "scrap")]["name"]).to_upper()
		"ingredient": return "INGREDIENTS"
		"rare_ingredient": return "RARE INGREDIENTS"
		"favor": return "FAVOR"
		"shards": return "FAVOR"
		"exomat": return "EXOTIC MATERIAL"
		"part": return "A PART"
		"mutant": return RecipeDB.mat_name(RecipeDB.mutant_id(String(o.get("type", "skitter")))).to_upper()
		"place": return "A PLACE'S MATERIAL"
		"trophy": return "A TROPHY"
		"ichor": return "BLACK ICHOR"
		"boost": return "MEAT BOOST" if String(o.get("boost", "")) == "meat" else "MATERIAL BOOST"
		"choice": return "PICK OF THREE"
	return "?"


## What a coat can bring, for its label: "SCRAP METAL OR SPRINKLES".
static func cat_reward_name(coat: String) -> String:
	var names := []
	for pay in WorldDB.CATS.get(coat, {}).get("pays", []):
		var n := _pay_name(pay)
		if not names.has(n):
			names.append(n)
	return " / ".join(PackedStringArray(names)) if not names.is_empty() else "?"


static func _pay_color(pay: Array) -> Color:
	match String(pay[0]):
		"cash": return UITheme.CASH
		"mat": return Color(WorldDB.MATERIALS[(pay[2] as Dictionary).get("mat", "scrap")]["color"])
		"rare_ingredient": return Color("ffd060")
		"favor", "shards": return UITheme.ACCENT
		"exomat": return Color("ffb347")
		"part": return Color("9fd0ff")
		"mutant": return RecipeDB.color(RecipeDB.mutant_id(String((pay[2] as Dictionary).get("type", "skitter"))))
		"place": return Color("9fd0ff")
		"trophy", "ichor": return Color("ffd060")
		"boost": return UITheme.GOOD
		"choice": return Color("ff5a2a")
	return Color("e08aa5")


static func cat_reward_color(coat: String) -> Color:
	var pays: Array = WorldDB.CATS.get(coat, {}).get("pays", [])
	return _pay_color(pays[0]) if not pays.is_empty() else Color("e08aa5")


## What a run brings: a moving average of the Sprinkles its meat sold for and of each material it banked,
## and the highest that average has been. The cats' amounts are a share of the highest (so they keep pace
## with you and never drop).
func _haul_seen(result: Dictionary) -> void:
	if not bool(result.get("extracted", false)) or bool(result.get("gauntlet", false)):
		return
	var seen := {"sold": float(result.get("sold", 0))}
	var mg: Dictionary = result.get("mats", {})
	for m in WorldDB.MATERIALS:
		seen[m] = float(mg.get(m, 0.0))
	for k in seen:
		haul_avg[k] = float(seen[k]) if not haul_avg.has(k) else lerpf(float(haul_avg[k]), float(seen[k]), 0.3)
		haul_best[k] = maxf(float(haul_best.get(k, 0.0)), float(haul_avg[k]))


## One common cat's worth of a thing ("sold" for Sprinkles, or a material), before the hand's bonus.
func cat_unit(key: String) -> float:
	var t := float(stats["best_threat"])
	var floor_amt := (Balance.CAT_CASH_BASE + Balance.CAT_CASH_PER_BEST_THREAT * t) if key == "sold" else (1.5 + t / 10.0)
	return maxf(floor_amt, Balance.CAT_SHARE * float(haul_best.get(key, 0.0)))


func _cat_count(base: float, per_threat: float, mult: float) -> int:
	return maxi(1, int(round((base + float(stats["best_threat"]) / per_threat) * mult)))


## A boost for the next run (false when you hold CAT_BOOST_CAP already).
func add_run_boost(kind: String) -> bool:
	if not run_boosts.has(kind) or int(run_boosts["meat"]) + int(run_boosts["salvage"]) >= Balance.CAT_BOOST_CAP:
		return false
	run_boosts[kind] = int(run_boosts[kind]) + 1
	return true


func run_boosts_text() -> String:
	var bits := []
	if int(run_boosts["meat"]) > 0:
		bits.append("+%d%% meat value" % int(round(int(run_boosts["meat"]) * Balance.CAT_BOOST_MEAT * 100.0)))
	if int(run_boosts["salvage"]) > 0:
		bits.append("+%d of the place's material" % (int(run_boosts["salvage"]) * Balance.CAT_BOOST_PLACE))
	return ", ".join(PackedStringArray(bits))


## v0.9.88: the place a stray's gift is about: the one set on the Map.
func cat_place() -> String:
	return destination if WorldDB.DESTINATIONS.has(destination) else String(WorldDB.DEST_ORDER[0])


## A stray's named materials: `id`, about `base` + best threat / `per_threat` of them, times the coat's and
## the hand's multipliers. Returns the reward's fields.
func _cat_named(id: String, base: float, per_threat: float, x: float) -> Dictionary:
	var n := _cat_count(base, per_threat, x)
	add_named(id, n, "cats")
	return {"kind": "named", "id": id, "amount": n, "text": "+%d %s" % [n, RecipeDB.mat_name(id)]}


## Pay one entry of a coat's table. mult: the hand's bonus, a golden cat's ten, both.
func _cat_pay(pay: Array, mult: float, pick := "") -> Dictionary:
	var o: Dictionary = pay[2]
	var x := float(o.get("x", 1.0)) * mult
	match String(pay[0]):
		"cash":
			var amt := maxi(1, int(round(cat_unit("sold") * x * rng.randf_range(0.8, 1.25))))
			cash += amt
			book("cash", amt, "cats")
			stats["cat_cash"] = int(stats.get("cat_cash", 0)) + amt
			return {"kind": "cash", "amount": amt, "text": "+" + UITheme.money(amt)}
		"mat":
			var m: String = o.get("mat", "scrap")
			var n := maxi(1, int(round(cat_unit(m) * x * rng.randf_range(0.8, 1.25))))
			add_mat(m, n, true, "cats")              # (over the cap it is sold for Sprinkles, as everywhere)
			return {"kind": "mat", "id": m, "amount": n, "text": "+%d %s" % [n, WorldDB.MATERIALS[m]["name"]]}
		"ingredient":
			var ing: String = WorldDB.COMMON_INGREDIENTS[rng.randi_range(0, WorldDB.COMMON_INGREDIENTS.size() - 1)]
			var n := _cat_count(1.0, 15.0, x)
			add_ingredient(ing, n, true, "cats")
			return {"kind": "ingredient", "id": ing, "amount": n, "text": "+%d %s" % [n, WorldDB.INGREDIENTS[ing]["name"]]}
		"rare_ingredient":
			var rares := WorldDB.INGREDIENTS.keys().filter(func(k): return WorldDB.INGREDIENTS[k].get("rare", false))
			var ri: String = rares[rng.randi_range(0, rares.size() - 1)]
			var n := _cat_count(1.0, 30.0, x)
			add_ingredient(ri, n, true, "cats")
			return {"kind": "ingredient", "id": ri, "amount": n, "text": "+%d %s" % [n, WorldDB.INGREDIENTS[ri]["name"]]}
		"favor", "shards":                       # (v0.9.56: Blueprint Shards went in v0.9.26; a reward that still says them pays favor)
			var sn := int(round(_cat_count(2.0, 5.0, x) * econ_mult("shards")))
			var sf := _gain_shards(sn, "cats", "")
			return {"kind": "shards", "amount": sn, "text": "+%d favor with %s" % [sn, WorldDB.FACTIONS[sf]["name"] if sf != "" else "nobody"]}
		"exomat":
			var xm: String = ExoticDB.MAT_ORDER[rng.randi_range(0, ExoticDB.MAT_ORDER.size() - 1)]
			var xn := maxi(1, int(round((rng.randi_range(Balance.CAT_EXO_MIN, Balance.CAT_EXO_MAX) + float(stats["best_threat"]) / 15.0) * x)))
			add_exo_mat(xm, xn, "cats")
			return {"kind": "exomat", "id": xm, "amount": xn, "text": "+%d %s" % [xn, ExoticDB.MATERIALS[xm]["name"]]}
		"part":                                  # (v0.9.88: no coat pays one; a table that still says so pays the place's material)
			return _cat_named(RecipeDB.place_id(cat_place()), 1.0, 30.0, x)
		"mutant":
			return _cat_named(RecipeDB.mutant_id(String(o.get("type", "skitter"))), 2.0, 10.0, x)
		"place":
			return _cat_named(RecipeDB.place_id(cat_place()), 1.0, 30.0, x)
		"trophy":
			return _cat_named(RecipeDB.trophy_id(cat_place()), 1.0, 60.0, x)
		"ichor":
			add_named(RecipeDB.RARE, 1, "cats")
			return {"kind": "named", "id": RecipeDB.RARE, "amount": 1, "text": "+1 %s" % RecipeDB.mat_name(RecipeDB.RARE)}
		"boost":
			var b := String(o.get("boost", "meat"))
			var got := 0
			for i in maxi(1, int(round(mult / Balance.CAT_HAND)) if mult >= Balance.CAT_GOLD_MULT else 1):
				if add_run_boost(b):
					got += 1
			if got == 0:                             # full: Sprinkles instead
				var r := _cat_pay(["cash", 1, {"x": 2.0}], mult)
				r["text"] = String(r["text"]) + " (boosts are full)"
				return r
			return {"kind": "boost", "id": b, "amount": got, "text": ("NEXT RUN: +%d%% meat value" % int(round(Balance.CAT_BOOST_MEAT * 100.0 * got))) if b == "meat" else "NEXT RUN: +%d of the place's material" % (got * Balance.CAT_BOOST_PLACE)}
		"choice":
			if not pick in WorldDB.CAT_CHOICES:
				pick = "trophies"
			match pick:
				"trophies":                          # v0.9.88: five of the trophy of the place set on the Map
					var tid := RecipeDB.trophy_id(cat_place())
					var tn := WorldDB.CAT_CHOICE_TROPHIES * maxi(1, int(round(mult / Balance.CAT_GOLD_MULT / Balance.CAT_HAND)) if mult >= Balance.CAT_GOLD_MULT else 1)
					add_named(tid, tn, "cats")
					if not _catching_up:
						notify.emit("A Cinder cat brought %d %s." % [tn, RecipeDB.mat_name(tid)], Color("ff5a2a"))
					return {"kind": "named", "id": tid, "amount": tn, "text": "+%d %s" % [tn, RecipeDB.mat_name(tid)]}
				"ichor":
					add_named(RecipeDB.RARE, 1, "cats")
					if not _catching_up:
						notify.emit("A Cinder cat brought a %s." % RecipeDB.RARE_NAME, Color("ff5a2a"))
					return {"kind": "named", "id": RecipeDB.RARE, "amount": 1, "text": "+1 %s" % RecipeDB.mat_name(RecipeDB.RARE)}
				_:
					var xm: String = ExoticDB.MAT_ORDER[rng.randi_range(0, ExoticDB.MAT_ORDER.size() - 1)]
					var xn := maxi(6, int(round((6.0 + float(stats["best_threat"]) / 3.0) * mult)))
					add_exo_mat(xm, xn, "cats")
					return {"kind": "exomat", "id": xm, "amount": xn, "text": "+%d %s" % [xn, ExoticDB.MATERIALS[xm]["name"]]}
	return {}


func _cat_roll(coat: String, pick: String) -> Array:
	var pays: Array = WorldDB.CATS[coat]["pays"]
	for pay in pays:                                 # (a test, or the Cinder cat's buttons, names the entry)
		if pick != "" and (String(pay[0]) == pick or String((pay[2] as Dictionary).get("mat", "")) == pick or String((pay[2] as Dictionary).get("boost", "")) == pick):
			return pay
	var total := 0.0
	for pay in pays:
		total += float(pay[1])
	var r := rng.randf() * total
	for pay in pays:
		r -= float(pay[1])
		if r <= 0.0:
			return pay
	return pays[0]


## Pops the front cat; returns {coat, kind, amount, id, text}. A high five of your own pays CAT_HAND
## times the machine's. pick: an entry of the coat's table by kind (the Cinder cat's choice; tests).
func high_five(pick := "", machine := false) -> Dictionary:
	if cat_queue.is_empty():
		return {}
	var coat: String = cat_queue.pop_front()
	if not WorldDB.CATS.has(coat):
		coat = "short"
	var res := _cat_reward(coat, pick, 1.0 if machine else Balance.CAT_HAND)
	return res


func _cat_reward(coat: String, pick: String, mult: float) -> Dictionary:
	stats["cats"] = int(stats["cats"]) + 1
	cats_met[coat] = int(cats_met.get(coat, 0)) + 1
	var res := {"coat": coat}
	res.merge(_cat_pay(_cat_roll(coat, pick if pick in WorldDB.CAT_CHOICES or pick == "" else pick), mult, pick))
	# v0.9.97: while the time away is caught up the high fives are counted, not each written to the log and the
	# journal and signalled to the panels (39 hours away were 32,870 of them, and 2 minutes 18 seconds of a
	# window standing still)
	if _catching_up:
		_away_fives += 1
		return res
	_note("CAT", "high five %s: %s" % [coat, res.get("text", "")])
	if String(res.get("kind", "")) in ["part", "keystone"]:
		_commit()
	kitchen_changed.emit()             # v0.8.3: the cat queue and amounts, not the whole hub
	wallet_changed.emit()
	return res


## v0.9.50: the golden visitor. It is worth CAT_GOLD_MULT high fives and leaves when its time is up.
func gold_left() -> float:
	if cat_gold.is_empty():
		return 0.0
	return maxf(0.0, float(cat_gold["until"]) - now())


func high_five_gold() -> Dictionary:
	if gold_left() <= 0.0:
		cat_gold = {}
		return {}
	var coat := String(cat_gold["coat"])
	cat_gold = {}
	var res := _cat_reward(coat, "", Balance.CAT_GOLD_MULT * Balance.CAT_HAND)
	res["gold"] = true
	return res


## A cat off the shelf goes to the front of the line, for you to high-five or hire.
func shelf_take(i: int) -> void:
	if i < 0 or i >= cat_shelf.size():
		return
	cat_queue.insert(0, cat_shelf[i])
	cat_shelf.remove_at(i)
	kitchen_changed.emit()
	_commit()


# ======================================================================= v0.12.0: 6-cat off-screen Shoggoth crew
## Up to Balance.CREW_MAX (6) cats hired off the counter run real off-screen headless Shoggoth runs.
## Player and all 6 cats share stash items, fuels, and armors freely with zero item locking,
## recording 1:1 combat telemetry for build testing AND banking real run loot/meat.

func find_crew(id: int) -> Dictionary:
	for e in crew:
		if int(e["id"]) == id:
			return e
	return {}


## v0.12.0: Items are shared across You and all 6 Crew cats — never exclusively locked by a cat.
func crew_of(_uid: int) -> Dictionary:
	return {}


func crew_running(id: int) -> bool:
	return crew_sim != null and crew_sim.is_running(id)


func crew_live(id: int) -> Dictionary:
	return crew_sim.live_status(id) if crew_sim != null else {"running": false}


func crew_away(e: Dictionary) -> bool:
	return crew_running(int(e.get("id", -1))) or not e.get("trip", {}).is_empty()


func crew_rest_left(e: Dictionary) -> float:
	if crew_away(e):
		return 0.0
	return maxf(0.0, float(e.get("rest_until", 0.0)) - now())


func crew_status(e: Dictionary) -> String:
	if crew_away(e):
		return "away"
	return "resting" if crew_rest_left(e) > 0.0 else "home"


func part_out(_uid: int) -> bool:
	return false


func _take_from_crew(_uid: int) -> bool:
	return true


func _crew_away_why(e: Dictionary) -> String:
	return "%s is mid-run (RECALL brings it home now)." % e.get("name", "Cat")


func ad_parts_held(_ad: Dictionary, _for_id := 0) -> Array:
	return []


func held_warning(_ad: Dictionary, _for_id := 0) -> String:
	return ""


func _crew_drop(e: Dictionary, uid: int) -> void:
	for slot in e["equipped"].keys():
		if int(e["equipped"][slot]) == uid:
			e["equipped"].erase(slot)
	_fix_crew_tanks(e)


func _active_crew_loops() -> Dictionary:
	var out := {}
	for e in crew:
		var cid := int(e["id"])
		if bool(e.get("loop", false)) or crew_running(cid):
			out[str(cid)] = true
	return out


# ----------------------------------------------------------------------- hiring
func crew_hire_cost() -> Dictionary:
	if crew.size() >= Balance.CREW_MAX:
		return {}
	return {"cash": int(Balance.CREW_HIRE_COSTS[clampi(crew.size(), 0, Balance.CREW_HIRE_COSTS.size() - 1)])}


func can_hire() -> bool:
	return crew.size() < Balance.CREW_MAX and not cat_queue.is_empty() and can_afford(crew_hire_cost())


func _crew_name() -> String:
	var taken := []
	for e in crew:
		taken.append(e["name"])
	var free := []
	for n in WorldDB.CREW_NAMES:
		if not taken.has(n):
			free.append(n)
	if free.is_empty():
		return "Cat %d" % next_crew_id
	return free[rng.randi_range(0, free.size() - 1)]


func hire_cat() -> Dictionary:
	if cat_queue.is_empty() or crew.size() >= Balance.CREW_MAX or not pay(crew_hire_cost(), "crew hire"):
		return {}
	var coat: String = cat_queue.pop_front()
	if not WorldDB.CATS.has(coat):
		coat = "short"
	var cid := next_crew_id
	next_crew_id += 1
	var e := {
		"id": cid,
		"name": _crew_name(),
		"coat": coat,
		"trait": roll_trait(),
		"equipped": equipped.duplicate(),
		"tanks": tanks.duplicate(true),
		"armor": armor_id,
		"dest": destination if dest_unlocked(destination) else "outskirts",
		"dest_mode": "fixed",
		"build_ad": "",
		"kit_spec": {},
		"start_mode": "auto",
		"start_threat": 0,
		"truck_mode": "hurt",
		"truck_at": 10,
		"loop": false,
		"trip": {},
		"rest_until": 0.0,
		"trips": 0,
		"kills": 0,
		"report": {},
		"telemetry": {},
		"history": [],
	}
	_fix_crew_tanks(e)
	crew.append(e)
	notify.emit("%s the %s joins the crew (%s: %s)" % [e["name"], String(WorldDB.CATS[coat]["name"]).to_lower(), WorldDB.CREW_TRAITS[e["trait"]]["name"], String(WorldDB.CREW_TRAITS[e["trait"]]["text"]).to_lower()], UITheme.GOOD)
	var price_idx := clampi(crew.size() - 1, 0, Balance.CREW_HIRE_COSTS.size() - 1)
	_note("CREW", "hired %s (%s, id %d) for %s; crew %d" % [e["name"], coat, cid, str(Balance.CREW_HIRE_COSTS[price_idx]), crew.size()])
	_check_milestones()
	_commit()
	return e


func dismiss_crew(id: int) -> bool:
	var e := find_crew(id)
	if e.is_empty():
		return false
	if crew_running(id):
		crew_stop_run(id, false)
	elif crew_away(e):
		blocked("Can't let %s go while it's out on a run." % e["name"])
		return false
	crew.erase(e)
	if not eightball.is_empty():
		eightball["orders"] = goals().filter(func(o): return goal_kind(o) != "gear" or int(o["for"]) != id)
		for g in cat_goals(0):
			if int(g.get("pin", 0)) == id:
				g.erase("pin")
	_note("CREW", "let %s go" % e["name"])
	_commit()
	return true


func _sanitize_crew(raw) -> Array:
	var out := []
	if not raw is Array:
		return out
	for r in raw:
		if not r is Dictionary or out.size() >= Balance.CREW_MAX:
			continue
		var coat := str(r.get("coat", "short"))
		if not WorldDB.CATS.has(coat):
			coat = "short"
		var eq_clean := {}
		var raw_eq = r.get("equipped", {})
		if raw_eq is Dictionary:
			for slot in ItemDB.SLOTS:
				var uid := int(raw_eq.get(slot, 0))
				if uid > 0 and not find_item(uid).is_empty() and item_slot(find_item(uid)) == slot:
					eq_clean[slot] = uid
		var raw_tanks := []
		if r.get("tanks", []) is Array:
			for t in r["tanks"]:
				if t is Dictionary:
					raw_tanks.append({"fuel": str(t.get("fuel", ""))})
		var arm := str(r.get("armor", armor_id))
		if not owned_armors.has(arm):
			arm = armor_id if owned_armors.has(armor_id) else ItemDB.STARTER_ARMOR
		var dest := str(r.get("dest", destination))
		if not WorldDB.DESTINATIONS.has(dest) or not dest_unlocked(dest):
			dest = destination if dest_unlocked(destination) else "outskirts"
		var sm := str(r.get("start_mode", "auto"))
		if not sm in ["auto", "zero", "dial"]:
			sm = "auto"
		var tm := str(r.get("truck_mode", "hurt"))
		if not tm in ["hurt", "auto", "threat"]:
			tm = "hurt"
		var dmode := str(r.get("dest_mode", "fixed"))
		if not dmode in ["fixed", "eb"]:
			dmode = "fixed"
		var e := {
			"id": int(r.get("id", next_crew_id)),
			"name": str(r.get("name", "Cat")).left(24),
			"coat": coat,
			"equipped": eq_clean,
			"tanks": raw_tanks,
			"armor": arm,
			"dest": dest,
			"dest_mode": dmode,
			"build_ad": str(r.get("build_ad", "")).left(48),
			"kit_spec": {},
			"kit_label": str(r.get("kit_label", "")).left(40),
			"start_mode": sm,
			"start_threat": maxi(0, int(r.get("start_threat", 0))),
			"truck_mode": tm,
			"truck_at": clampi(int(r.get("truck_at", 10)), 1, 99),
			"loop": false,                    # v0.12.0: auto-loop pauses on save load just like the 8-Ball
			"trip": {},
			"rest_until": float(r.get("rest_until", 0.0)),
			"trips": int(r.get("trips", 0)),
			"kills": int(r.get("kills", 0)),
			"report": r.get("report", {}) if r.get("report", {}) is Dictionary else {},
			"telemetry": r.get("telemetry", {}) if r.get("telemetry", {}) is Dictionary else {},
			"history": (r.get("history", []) as Array).slice(0, 6) if r.get("history", []) is Array else [],
		}
		if int(e["id"]) <= 0 or out.any(func(x): return int(x["id"]) == int(e["id"])):
			e["id"] = next_crew_id
		next_crew_id = maxi(next_crew_id, int(e["id"]) + 1)
		var trait_id := str(r.get("trait", ""))
		if not WorldDB.CREW_TRAITS.has(trait_id):
			trait_id = roll_trait()
		e["trait"] = trait_id
		var tr = r.get("trip", {})
		if tr is Dictionary and not tr.is_empty() and WorldDB.DESTINATIONS.has(str(tr.get("dest", ""))):
			e["trip"] = {"dest": str(tr["dest"]), "threat": int(tr.get("threat", 0)), "minutes": int(tr.get("minutes", 15)),
						 "start": float(tr.get("start", 0.0)), "end": float(tr.get("end", 0.0)), "hold": float(tr.get("hold", 0.0)),
						 "odds": clampf(float(tr.get("odds", 0.5)), 0.0, 1.0), "kills": maxi(0, int(tr.get("kills", 0))),
						 "seed": int(tr.get("seed", 0))}
		_fix_crew_tanks(e)
		var raw_spec = r.get("kit_spec", {})
		if raw_spec is Dictionary and not (raw_spec as Dictionary).is_empty():
			var dspec: Dictionary = (raw_spec as Dictionary).duplicate(true)
			dspec["id"] = cat_kit_ad_id(int(e["id"]))
			var clean_spec := _sanitize_custom_ad(dspec)
			if not clean_spec.is_empty():
				clean_spec["cat_kit"] = int(e["id"])
				e["kit_spec"] = clean_spec
		if (e["kit_spec"] as Dictionary).is_empty() and String(e.get("build_ad", "")) == cat_kit_ad_id(int(e["id"])):
			e["kit_spec"] = _build_cat_kit_spec(e)
		out.append(e)
	return out


# ----------------------------------------------------------------------- a cat's shared kit
func _with_kit(e: Dictionary, cb: Callable) -> Variant:
	var keep := [equipped, tanks, armor_id]
	equipped = e.get("equipped", {})
	tanks = e.get("tanks", [])
	armor_id = str(e.get("armor", armor_id))
	if not ItemDB.ARMORS.has(armor_id):
		armor_id = ItemDB.STARTER_ARMOR
	var out = cb.call()
	e["equipped"] = equipped
	e["tanks"] = tanks
	equipped = keep[0]
	tanks = keep[1]
	armor_id = keep[2]
	return out


func _fix_crew_tanks(e: Dictionary) -> void:
	var eq: Dictionary = e.get("equipped", {})
	var exos := 0
	for slot in ItemDB.SLOTS:
		var uid := int(eq.get(slot, 0))
		if uid <= 0:
			eq.erase(slot)
			continue
		var it := find_item(uid)
		if it.is_empty() or item_slot(it) != slot:
			eq.erase(slot)
			continue
		if is_exotic(it):
			exos += 1
			if exos > Balance.EXOTIC_MAX:
				eq.erase(slot)
	e["equipped"] = eq
	var t_in: Array = e.get("tanks", [])
	if eq.is_empty() and t_in.is_empty():
		e["tanks"] = []
		return
	var mounts := mount_count_for(eq)
	var seen := []
	var fixed := []
	for t in t_in:
		if fixed.size() >= mounts:
			break
		var fuel := String((t as Dictionary).get("fuel", "")) if t is Dictionary else ""
		if fuel != "" and (not fuel_built(fuel) or seen.has(fuel)):
			fuel = ""
		if fuel != "":
			seen.append(fuel)
		fixed.append({"fuel": fuel})
	while fixed.size() < mounts:
		fixed.append({"fuel": ""})
	if fixed[0]["fuel"] == "":
		for fid in FuelDB.ORDER:
			if fuel_built(fid) and not seen.has(fid):
				fixed[0]["fuel"] = fid
				break
	e["tanks"] = fixed
	var arm := str(e.get("armor", armor_id))
	if not owned_armors.has(arm):
		arm = armor_id if owned_armors.has(armor_id) else ItemDB.STARTER_ARMOR
	e["armor"] = arm


func crew_loadout(e: Dictionary) -> Dictionary:
	var eq: Dictionary = e.get("equipped", {})
	var tk: Array = e.get("tanks", [])
	var arm := str(e.get("armor", armor_id))
	if eq.is_empty() and tk.is_empty():
		return compute_loadout_for(equipped, tanks, armor_id)
	return compute_loadout_for(eq, tk, arm)


func crew_mounts(e: Dictionary) -> int:
	return mount_count_for(e.get("equipped", {}))


## v0.12.0: All stash parts in `slot` (shared freely across You and all 6 cats!), best first.
func crew_free_parts(slot: String) -> Array:
	var out := []
	for it in stash:
		if slot != "" and item_slot(it) != slot:
			continue
		out.append(it)
	out.sort_custom(_part_better)
	return out


func _part_better(a: Dictionary, b: Dictionary) -> bool:
	var la := part_level(a)
	var lb := part_level(b)
	if la != lb:
		return la > lb
	return item_primary_lane(a) > item_primary_lane(b)


func crew_assign(id: int, uid: int) -> bool:
	var e := find_crew(id)
	var it := find_item(uid)
	if e.is_empty() or it.is_empty():
		return false
	var slot := item_slot(it)
	if is_exotic(it):
		for s in ItemDB.SLOTS:
			if s != slot and is_exotic(find_item(int(e["equipped"].get(s, 0)))):
				e["equipped"].erase(s)
	e["equipped"][slot] = uid
	_fix_crew_tanks(e)
	_sync_crew_kit_tweak(e)
	_note("CREW", "%s equipped %s in %s" % [e["name"], item_name(it), slot])
	_commit()
	return true


func crew_unassign(id: int, slot: String) -> void:
	var e := find_crew(id)
	if e.is_empty():
		return
	e["equipped"].erase(slot)
	_fix_crew_tanks(e)
	_sync_crew_kit_tweak(e)
	_commit()


func crew_set_fuel(id: int, mount: int, fuel: String) -> void:
	var e := find_crew(id)
	if e.is_empty():
		return
	_fix_crew_tanks(e)
	var tk: Array = e["tanks"]
	if tk.is_empty():
		var m := crew_mounts(e)
		for k in m:
			tk.append({"fuel": "fuel_lard" if k == 0 else ""})
	if mount < 0 or mount >= tk.size():
		return
	if fuel != "" and not fuel_built(fuel):
		return
	for i in tk.size():
		if i != mount and String(tk[i]["fuel"]) == fuel and fuel != "":
			tk[i]["fuel"] = tk[mount]["fuel"]
	tk[mount]["fuel"] = fuel
	e["tanks"] = tk
	_fix_crew_tanks(e)
	_sync_crew_kit_tweak(e)
	_commit()


func crew_set_armor(id: int, arm_id: String) -> bool:
	var e := find_crew(id)
	if e.is_empty() or not owned_armors.has(arm_id):
		return false
	e["armor"] = arm_id
	_commit()
	return true


func crew_copy_player(id: int) -> bool:
	var e := find_crew(id)
	if e.is_empty():
		return false
	e["equipped"] = equipped.duplicate()
	e["tanks"] = tanks.duplicate(true)
	e["armor"] = armor_id
	e["kit_label"] = "My Worn Kit"
	_fix_crew_tanks(e)
	_sync_crew_kit_tweak(e, "My Worn Kit")
	_note("CREW", "%s copied player kit" % e["name"])
	_commit()
	return true


func crew_apply_loadout(id: int, lo_idx: int) -> bool:
	var e := find_crew(id)
	if e.is_empty() or lo_idx < 0 or lo_idx >= loadouts.size():
		return false
	var l: Dictionary = loadouts[lo_idx]
	e["equipped"] = (l.get("parts", {}) as Dictionary).duplicate()
	e["tanks"] = (l.get("tanks", []) as Array).duplicate(true)
	var arm := str(l.get("armor", armor_id))
	e["armor"] = arm if owned_armors.has(arm) else armor_id
	var lo_lbl := String(l.get("name", "Loadout %d" % (lo_idx + 1)))
	e["kit_label"] = lo_lbl
	_fix_crew_tanks(e)
	_sync_crew_kit_tweak(e, lo_lbl)
	_note("CREW", "%s loaded %s" % [e["name"], e["kit_label"]])
	_commit()
	return true


func crew_equip_ad(id: int, ad_id: String) -> bool:
	var e := find_crew(id)
	var ad := BuildAds.get_ad(ad_id)
	if e.is_empty() or ad.is_empty():
		return false
	ad_id = String(ad["id"])
	_dressing_crew = true
	var plan: Dictionary = _owner_call(id, func(): return plan_for_ad(ad))
	_dressing_crew = false
	if plan.is_empty():
		return false
	e["equipped"] = (plan.get("eq", {}) as Dictionary).duplicate()
	e["tanks"] = (plan.get("tanks", []) as Array).duplicate(true)
	e["build_ad"] = ad_id
	e["kit_label"] = String(ad.get("product", ad_id))
	_fix_crew_tanks(e)
	var co := crew_order_for(id)
	if not co.is_empty() and String(co.get("ad", "")) != ad_id:
		co["ad"] = ad_id
		_note("EIGHTBALL", "updated %s's 8-Ball build target to %s" % [e["name"], e["kit_label"]])
	_note("CREW", "%s equipped build %s" % [e["name"], e["kit_label"]])
	_commit()
	return true


func crew_fill(id: int) -> int:
	var e := find_crew(id)
	if e.is_empty():
		return 0
	var added := 0
	for slot in ItemDB.SLOTS:
		if int(e["equipped"].get(slot, 0)) > 0 and not find_item(int(e["equipped"][slot])).is_empty():
			continue
		var opts := crew_free_parts(slot)
		for cand in opts:
			if is_exotic(cand) and ItemDB.SLOTS.any(func(s): return is_exotic(find_item(int(e["equipped"].get(s, 0))))):
				continue
			e["equipped"][slot] = int(cand["uid"])
			added += 1
			break
	_fix_crew_tanks(e)
	if added > 0:
		_sync_crew_kit_tweak(e)
		_commit()
	return added


func crew_strip(id: int) -> void:
	var e := find_crew(id)
	if e.is_empty():
		return
	e["equipped"] = {}
	e["tanks"] = []
	e.erase("kit_label")
	_sync_crew_kit_tweak(e)
	_commit()


func cat_kit_ad_id(cid: int) -> String:
	return "cat_kit_%d" % cid


func _build_cat_kit_spec(e: Dictionary) -> Dictionary:
	var cid := int(e.get("id", 0))
	var d := _kit_as_ad(e.get("equipped", {}), e.get("tanks", []))
	d["id"] = cat_kit_ad_id(cid)
	d["product"] = "%s's Worn Kit" % String(e.get("name", "Cat"))
	var cdest := String(e.get("dest", destination))
	if WorldDB.DESTINATIONS.has(cdest):
		d["dest"] = cdest
	var spec := _sanitize_custom_ad(d)
	if not spec.is_empty():
		spec["cat_kit"] = cid
	return spec


func cat_kit_ad(ad_id: String) -> Dictionary:
	if not ad_id.begins_with("cat_kit_"):
		return {}
	var cid := int(ad_id.trim_prefix("cat_kit_"))
	var e := find_crew(cid)
	if e.is_empty():
		return {}
	var spec = e.get("kit_spec", {})
	if not (spec is Dictionary) or (spec as Dictionary).is_empty():
		spec = _build_cat_kit_spec(e)
		e["kit_spec"] = spec
	var out: Dictionary = (spec as Dictionary).duplicate(true)
	out["cat_kit"] = cid
	out["product"] = "%s's Worn Kit" % String(e.get("name", "Cat"))
	return out


## Auto-adapts a cat's tracked 8-Ball build target whenever you manually tweak its kit, detaching from a strict Showroom ad
## into `cat_kit_<cid>` so the 8-Ball never overwrites your manual test edits on the next run.
func _sync_crew_kit_tweak(e: Dictionary, explicit_label := "") -> void:
	if _dressing_crew or e.is_empty():
		return
	var cid := int(e["id"])
	var kid := cat_kit_ad_id(cid)
	e["kit_spec"] = _build_cat_kit_spec(e)
	var prev_ad := String(e.get("build_ad", ""))
	if prev_ad != "" and prev_ad != kid:
		e["build_ad"] = kid
	if explicit_label != "":
		e["kit_label"] = explicit_label
	elif prev_ad != "" and prev_ad != kid:
		e["kit_label"] = "%s's Worn Kit" % String(e.get("name", "Cat"))
	var co := crew_order_for(cid)
	if not co.is_empty() and String(co.get("ad", "")) != kid:
		co["ad"] = kid
		e["build_ad"] = kid
		_note("EIGHTBALL", "%s's kit manually tweaked: 8-Ball adapted to %s's Worn Kit" % [e["name"], e["name"]])


func crew_order_for(cid: int) -> Dictionary:
	if cid <= 0 or eightball.is_empty():
		return {}
	for g in goals():
		if goal_kind(g) == "gear" and int(g.get("for", 0)) == cid:
			return g
	for g in crew_goals():
		if goal_kind(g) == "gear" and int(g.get("for", 0)) == cid:
			return g
	return {}


func crew_eightball_on(cid: int) -> bool:
	var o := crew_order_for(cid)
	return not o.is_empty() and not bool(o.get("hold", false))


func crew_target_ad_id(cid: int) -> String:
	var o := crew_order_for(cid)
	if not o.is_empty():
		return String(o.get("ad", ""))
	var e := find_crew(cid)
	if e.is_empty():
		return ""
	var bid := String(e.get("build_ad", ""))
	return bid if bid != "" and not BuildAds.get_ad(bid).is_empty() else ""


func crew_target_ad(cid: int) -> Dictionary:
	var tid := crew_target_ad_id(cid)
	return BuildAds.get_ad(tid) if tid != "" else {}


func set_crew_eightball(cid: int, on: bool) -> bool:
	var e := find_crew(cid)
	if e.is_empty():
		return false
	if not on:
		var existing := crew_order_for(cid)
		if not existing.is_empty():
			var idx := orders().find(existing)
			if idx >= 0:
				remove_order_at(idx)
		return true
	if (e.get("equipped", {}) as Dictionary).is_empty() and String(e.get("build_ad", "")) == "":
		crew_copy_player(cid)
	var ad_id := String(e.get("build_ad", ""))
	if ad_id == "" or BuildAds.get_ad(ad_id).is_empty():
		e["kit_spec"] = _build_cat_kit_spec(e)
		ad_id = cat_kit_ad_id(cid)
		e["build_ad"] = ad_id
	var ok := order_ad(ad_id, cid, 1)
	var co := crew_order_for(cid)
	if not co.is_empty() and bool(co.get("hold", false)):
		for key in ["hold", "paused_until", "paused_power", "why_paused", "fails", "deaths", "adj", "adj_power"]:
			co.erase(key)
	if ok and not in_run:
		hands_dress_crew(cid)
		_commit()
	return ok


func crew_set_dest_mode(id: int, mode: String) -> void:
	var e := find_crew(id)
	if e.is_empty() or not mode in ["fixed", "eb"]:
		return
	e["dest_mode"] = mode
	_commit()


func crew_resolve_dest(e: Dictionary) -> String:
	var cid := int(e.get("id", 0))
	var dmode := String(e.get("dest_mode", "fixed"))
	var cf := not eightball.is_empty() and bool(eightball.get("crew_farm", false))
	if dmode == "eb" or cf:
		var cp := crew_plan(cid)
		var pdest := String(cp.get("dest", ""))
		if WorldDB.DESTINATIONS.has(pdest) and dest_unlocked(pdest):
			return pdest
		if not eightball.is_empty():
			var eg := active_goal("eb")
			if not eg.is_empty():
				var ep := goal_plan(eg, 0, true)
				var edest := String(ep.get("dest", ""))
				if WorldDB.DESTINATIONS.has(edest) and dest_unlocked(edest):
					return edest
	var cur := String(e.get("dest", destination))
	if WorldDB.DESTINATIONS.has(cur) and dest_unlocked(cur):
		return cur
	return destination if dest_unlocked(destination) else "outskirts"


func crew_set_dest(id: int, dest: String) -> void:
	var e := find_crew(id)
	if e.is_empty():
		return
	if dest == "auto_eb":
		e["dest_mode"] = "eb"
		_commit()
		return
	if not WorldDB.DESTINATIONS.has(dest) or not dest_unlocked(dest):
		return
	e["dest_mode"] = "fixed"
	e["dest"] = dest
	_commit()


func crew_set_start_mode(id: int, mode: String, dial_threat := -1) -> void:
	var e := find_crew(id)
	if e.is_empty() or not mode in ["auto", "zero", "dial"]:
		return
	e["start_mode"] = mode
	if dial_threat >= 0:
		e["start_threat"] = maxi(0, dial_threat)
	_commit()


func crew_set_truck_mode(id: int, mode: String, at_threat := -1) -> void:
	var e := find_crew(id)
	if e.is_empty() or not mode in ["hurt", "auto", "threat"]:
		return
	e["truck_mode"] = mode
	if at_threat > 0:
		e["truck_at"] = clampi(at_threat, 1, 99)
	_commit()


func crew_set_loop(id: int, on: bool) -> void:
	var e := find_crew(id)
	if e.is_empty():
		return
	e["loop"] = on
	if on and not crew_away(e) and crew_rest_left(e) <= 0.0:
		crew_start_run(id)
	else:
		_commit()


func crew_kit_name(e: Dictionary) -> String:
	var lbl := String(e.get("kit_label", ""))
	if lbl != "":
		return lbl
	var lo := crew_loadout(e)
	var sets := []
	for sid in lo.get("set_counts", {}):
		if int(lo["set_counts"][sid]) >= 2 and SetDB.SETS.has(sid):
			sets.append(String(SetDB.SETS[sid]["name"]))
	if not sets.is_empty():
		return " + ".join(PackedStringArray(sets))
	if String(lo.get("keystone", "")) != "" and ItemDB.KEYSTONES.has(String(lo["keystone"])):
		return String(ItemDB.KEYSTONES[String(lo["keystone"])]["name"]) + " Kit"
	var p0: Dictionary = (lo.get("tanks", []) as Array)[0] if not (lo.get("tanks", []) as Array).is_empty() else {}
	return "%s Kit" % String(p0.get("name", "Starter"))


func crew_rest_duration(e: Dictionary) -> float:
	var tr: Dictionary = WorldDB.CREW_TRAITS.get(String(e.get("trait", "")), {})
	var mult := maxf(0.25, 1.0 - float(upgrades.get("crew", 0)) * Balance.CREW_TRAIN_REST_CUT) * float(tr.get("rest_mult", 1.0))
	return maxf(Balance.CREW_REST_FLOOR, Balance.CREW_REST_BASE * mult)


func crew_remote_tax(e: Dictionary) -> float:
	var tr: Dictionary = WorldDB.CREW_TRAITS.get(String(e.get("trait", "")), {})
	var base := maxf(0.03, Balance.REMOTE_TAX - float(upgrades.get("crew", 0)) * Balance.CREW_TRAIN_TAX_CUT)
	return clampf(base * float(tr.get("tax_mult", 1.0)), 0.02, Balance.REMOTE_TAX)


func crew_haul_mult(e: Dictionary, dest_id: String) -> float:
	var tr: Dictionary = WorldDB.CREW_TRAITS.get(String(e.get("trait", "")), {})
	var m := 1.0 + float(upgrades.get("crew", 0)) * Balance.CREW_TRAIN_HAUL_PER_LEVEL + float(tr.get("haul", 0.0))
	if tr.has("theme_haul") and String(WorldDB.DESTINATIONS.get(dest_id, {}).get("theme", "")) == String(tr["theme_haul"]):
		m += float(tr.get("theme_bonus", 0.0))
	return m


func crew_calc_start_threat(e: Dictionary, lo: Dictionary, dest: String) -> int:
	var sm := String(e.get("start_mode", "auto"))
	if sm == "zero":
		return 0
	var dmax := start_dial_max(dest)
	if sm == "dial":
		return clampi(int(e.get("start_threat", 0)), 0, dmax)
	var est := int(floor(hold_for_power(kit_power(lo), dest, true))) - int(Balance.GOAL_START_UNDER)
	return clampi(est, 0, dmax)


## Launches a live off-screen headless Shoggoth run for cat `id` using its shared stash kit.
func crew_start_run(id: int, force_seed := 0) -> bool:
	var e := find_crew(id)
	if e.is_empty() or crew_away(e) or crew_sim == null:
		return false
	if (e.get("equipped", {}) as Dictionary).is_empty():
		crew_copy_player(id)
	_fix_crew_tanks(e)
	var dest := crew_resolve_dest(e)
	if String(e.get("dest_mode", "fixed")) == "eb":
		e["dest"] = dest
	elif not WorldDB.DESTINATIONS.has(dest) or not dest_unlocked(dest):
		dest = destination if dest_unlocked(destination) else "outskirts"
		e["dest"] = dest
	var lo := crew_loadout(e)
	var start_th := crew_calc_start_threat(e, lo, dest)
	var cfg := {
		"cat_id": id,
		"cat_name": String(e["name"]),
		"dest": dest,
		"lo": lo,
		"start_threat": start_th,
		"truck_mode": String(e.get("truck_mode", "hurt")),
		"truck_at": int(e.get("truck_at", 10)),
		"remote_tax": crew_remote_tax(e),
		"seed": force_seed if force_seed != 0 else int(rng.randi()),
		"kit_name": crew_kit_name(e),
		"kit_code": build_code({"parts": e["equipped"], "tanks": e["tanks"], "armor": e["armor"]}),
		"kit_power": kit_power(lo),
	}
	if not crew_sim.start_run(id, cfg):
		return false
	e["rest_until"] = 0.0
	_note("CREW", "%s started off-screen Shoggoth run at %s (start T%d, mode %s, kit %s)" % [e["name"], dest, start_th, cfg["truck_mode"], cfg["kit_name"]])
	_commit()
	return true


func crew_stop_run(id: int, extract_now := true) -> bool:
	var e := find_crew(id)
	if e.is_empty() or not crew_running(id):
		return false
	e["loop"] = false
	var ok: bool = bool(crew_sim.stop_run(id, extract_now))
	_commit()
	return ok


func _tick_crew_loops() -> void:
	for e in crew:
		if not bool(e.get("loop", false)):
			continue
		var cid := int(e["id"])
		if crew_away(e) or crew_rest_left(e) > 0.0:
			continue
		crew_start_run(cid)


func _on_crew_sim_completed(cat_id: int, result: Dictionary, tel: Dictionary) -> void:
	var e := find_crew(cat_id)
	if e.is_empty():
		return
	var rep := _bank_crew_sim_result(e, result)
	tel["cuts"] = int(rep.get("cuts", 0))
	tel["mats"] = (rep.get("mats", {}) as Dictionary).duplicate()
	tel["named"] = (rep.get("named", {}) as Dictionary).duplicate()
	tel["exo"] = (rep.get("exo", {}) as Dictionary).duplicate()
	e["telemetry"] = tel
	var hist: Array = e.get("history", []) if e.get("history", []) is Array else []
	hist.push_front(tel.duplicate(true))
	if hist.size() > 6:
		hist.resize(6)
	e["history"] = hist
	e["trips"] = int(e.get("trips", 0)) + 1
	e["kills"] = int(e.get("kills", 0)) + int(result.get("kills", 0))
	e["rest_until"] = now() + crew_rest_duration(e)
	rep.merge({
		"dest": String(result.get("dest", e.get("dest", "outskirts"))),
		"threat": int(result.get("threat", 0)),
		"threat_f": float(result.get("threat_f", 0.0)),
		"minutes": maxi(1, int(round(float(result.get("time", 60.0)) / 60.0))),
		"ok": bool(result.get("extracted", false)),
		"recalled": String(result.get("remote_called", "")) == "recalled to truck",
		"at": now(),
		"seen": false,
		"toasted": false,
		"peak_dps": float(tel.get("peak_dps", 0.0)),
		"avg_dps": float(tel.get("avg_dps", 0.0)),
		"bosses": int(tel.get("bosses", 0)),
	})
	e["report"] = rep
	_crew_back += 1
	_note("CREW", "%s finished Shoggoth run at %s: T%.1f (%s), peak %.0f DPS, avg %.0f DPS, %d bosses — %s" % [
		e["name"], rep["dest"], float(tel["threat_f"]), "EXTRACTED" if bool(rep["ok"]) else "ROASTED",
		float(tel["peak_dps"]), float(tel["avg_dps"]), int(tel["bosses"]), crew_report_text(rep)])
	if not in_run and eightball_on():
		_work_all_build_orders()
		goals_tick()
	_check_milestones()
	_commit()


## Banks the real loot of an off-screen cat Shoggoth run, applying non-combat coat, trait, and Crew Training perks.
func _bank_crew_sim_result(e: Dictionary, result: Dictionary) -> Dictionary:
	var coat := String(e.get("coat", "short"))
	var trait_id := String(e.get("trait", ""))
	var perk: Dictionary = WorldDB.CREW_PERKS.get(coat, {})
	var trd: Dictionary = WorldDB.CREW_TRAITS.get(trait_id, {})
	var dest := String(result.get("dest", "outskirts"))
	var threat := int(result.get("threat", 0))
	var extracted := bool(result.get("extracted", false))
	var lost_share := 0.0 if extracted else minf(Balance.MAT_DEATH_LOSS_MAX, Balance.MAT_DEATH_LOSS_BASE + Balance.MAT_DEATH_LOSS_PER_THREAT * threat)
	var hmult := crew_haul_mult(e, dest) * econ_mult("crew")
	var rep := {"kills": int(result.get("kills", 0)), "elites": int(result.get("elites", 0)), "cuts": 0, "meat_value": 0.0,
				"mats": {}, "ingredients": 0, "rares": 0, "mutagen": 0, "kept": [], "kept_sets": 0, "keystones": [], "exo": {}, "named": {}}
	if extracted:
		var turf := Market.faction_of_dest(dest)
		var weight := float(result.get("rep_weight", float(result.get("kills", 0))))
		if turf != "" and weight > 0.0:
			var pts := weight * Balance.REP_PER_KILL * Balance.CREW_REP_SHARE
			_add_rep(turf, pts)
			rep["rep_gain"] = pts
			_rival_loss(turf, pts)
		var meat_mult := hmult * (1.0 + float(perk.get("meat", 0.0)) + float(trd.get("meat", 0.0)))
		var raw_d: Dictionary = result.get("raw", {})
		for key in raw_d:
			var pair: Array = raw_d[key]
			var qty := int(round(float(pair[0]) * meat_mult))
			if qty > 0:
				var val := snappedf(float(pair[1]) * econ_mult("meat"), 0.001)
				raw_meat.append({"cut": String(key).split("@")[0], "qty": qty, "value": val, "fresh": 1.0})
				book("cuts", qty, "crew trips")
				rep["cuts"] = int(rep["cuts"]) + qty
				rep["meat_value"] = float(rep["meat_value"]) + qty * val
		var bp := String(result.get("blueprint", ""))
		if bp != "" and not still_blueprints.has(bp):
			still_blueprints.append(bp)
	var perk_mat := String(perk.get("mat", ""))
	var perk_mat_b := 1.0 + float(perk.get("mat_bonus", 0.0))
	var mat_d: Dictionary = result.get("mats", {})
	for m in mat_d:
		var amt := floorf(float(mat_d[m]) * (1.0 - lost_share) * hmult * (perk_mat_b if m == perk_mat else 1.0))
		if amt > 0.0:
			add_mat(String(m), amt, true, "crew trips")
			rep["mats"][String(m)] = int(amt)
	var ing_mult := hmult * (1.0 + float(perk.get("ingredients", 0.0)))
	var ing_d: Dictionary = result.get("ingredients", {})
	for ing in ing_d:
		var n := int(floor(float(ing_d[ing]) * (1.0 - lost_share) * ing_mult))
		if n > 0:
			add_ingredient(String(ing), n, true, "crew trips")
			rep["ingredients"] = int(rep["ingredients"]) + n
			if WorldDB.INGREDIENTS.get(ing, {}).get("rare", false):
				rep["rares"] = int(rep["rares"]) + n
	var mut_n := int(round(float(result.get("mutagen", 0)) * (1.0 - lost_share) * hmult * (1.0 + float(perk.get("mutagen", 0.0)))))
	if mut_n > 0:
		_gain_mutagen(mut_n, "crew trips")
		rep["mutagen"] = mut_n
	var exo_mult := hmult * (1.0 + float(perk.get("exo", 0.0)))
	var exo_d: Dictionary = result.get("exo_mats", {})
	for xm in exo_d:
		var xn := int(floor(float(exo_d[xm]) * (1.0 - lost_share) * exo_mult))
		if xn > 0:
			add_exo_mat(String(xm), xn, "crew trips")
			rep["exo"][String(xm)] = xn
	var named_d: Dictionary = result.get("named", {})
	var named_base := hmult * (1.0 + float(trd.get("named", 0.0)))
	for nid in named_d:
		var s_id := String(nid)
		var extra := 1.0
		if s_id.begins_with("plc_"):
			extra += float(perk.get("place", 0.0))
		elif s_id.begins_with("mut_"):
			extra += float(perk.get("mutants", 0.0))
		elif s_id.begins_with("tro_"):
			extra += float(perk.get("trophy", 0.0))
		var nn := int(floor(float(named_d[nid]) * (1.0 - lost_share) * named_base * extra))
		if nn > 0 and RecipeDB.has(s_id):
			add_named(s_id, nn, "crew trips")
			rep["named"][s_id] = nn
	return rep


## Settles offline runs analytically from each looping cat's real measured Shoggoth telemetry (capped at 8 hours, instant boot).
func _settle_offline_crew_sims(away_secs: float) -> Dictionary:
	var summary := {"runs": 0, "cats": 0, "cuts": 0}
	if _offline_crew_loops.is_empty() or away_secs <= CATCH_UP_FROM:
		_offline_crew_loops = {}
		return summary
	var span := minf(away_secs, 8.0 * 3600.0)
	for e in crew:
		var cid := str(int(e["id"]))
		if not _offline_crew_loops.has(cid):
			continue
		var tel: Dictionary = e.get("telemetry", {})
		var dur := maxf(45.0, float(tel.get("time", 0.0)))
		if tel.is_empty() or int(tel.get("kills", 0)) <= 0:
			continue
		var cycle := dur + crew_rest_duration(e)
		var n_runs := clampi(int(floor(span / cycle)), 0, 120)
		if n_runs <= 0:
			continue
		var dest := String(tel.get("dest", e.get("dest", "outskirts")))
		if not WorldDB.DESTINATIONS.has(dest):
			dest = "outskirts"
		var threat := maxi(1, int(tel.get("threat", 1)))
		var kills_per := maxi(1, int(tel.get("kills", 10)))
		var r := RandomNumberGenerator.new()
		r.seed = hash("%s/%d/%d" % [cid, int(last_tick), n_runs])
		var total_kills := kills_per * n_runs
		var hours := (dur * float(n_runs)) / 3600.0
		var haul := crew_haul(String(e["coat"]), dest, threat, total_kills, r, String(e.get("trait", "")), hours)
		if not bool(tel.get("extracted", true)):
			haul["raw"] = {}
		var rep := _bank_crew_haul(haul, threat)
		e["trips"] = int(e.get("trips", 0)) + n_runs
		e["kills"] = int(e.get("kills", 0)) + total_kills
		summary["runs"] = int(summary["runs"]) + n_runs
		summary["cats"] = int(summary["cats"]) + 1
		summary["cuts"] = int(summary["cuts"]) + int(rep.get("cuts", 0))
		_crew_back += 1
	_offline_crew_loops = {}
	return summary


## Kit fighting strength factors (kept for ScoreFit / 8-Ball / planner).
func kit_factors(lo: Dictionary) -> Dictionary:
	var dps := maxf(0.0, float(lo.get("peak_dps", 0.0)))
	var tk: Array = lo.get("tanks", [])
	if tk.is_empty() or dps <= 0.0:
		return {"power": 0.0, "sheet": 0.0, "fx": 1.0, "dps": 0.0, "duty": 0.0, "fuel": 0.0, "mix": 0.0, "reach": 0.0}
	var flow := maxf(1.0, float(lo["flow"]))
	var p0: Dictionary = tk[0]
	# fire time: seconds of fire to overheat against the seconds to cool back down
	var cap := maxf(1.0, float(lo["heat_cap"]))
	var t_on := cap / maxf(0.001, flow * float(p0["heat"]))
	var t_off := cap / maxf(1.0, float(lo["cool"])) + Balance.HEAT_COOL_DELAY
	var duty := clampf(t_on / (t_on + t_off), 0.05, 1.0)
	# fuel: a minute of every tank's capacity plus its regen, against the flow
	var supply := 0.0
	for p in tk:
		supply += float(p["capacity"]) / Balance.CREW_FUEL_WINDOW + float(p["regen"])
	var fuel := clampf(supply / flow, 0.05, 1.0)
	# fuel mix: the best tank against each of health, shields and armor (a second fuel that
	# melts armor counts), against the first tank's own damage
	var e0 := maxf(0.001, float(p0["dmg"]) * float(p0["burn"]))
	var mix := 0.0
	for pool in ["mult_health", "mult_shield", "mult_armor"]:
		var best := 0.0
		for p in tk:
			# v0.9.25: the wrong pool is x0.25 now; the model (fitted when it was x0.5) reads it as x0.5, since a
			# player swaps off the wrong fuel; the right fuel counts in full
			best = maxf(best, float(p["dmg"]) * float(p["burn"]) * maxf(0.5, float(p[pool])))
		mix += best / e0 / 3.0
	mix = clampf(mix, 0.05, 5.0)
	var reach := clampf(float(lo.get("range", Balance.CREW_REACH_REF)) / Balance.CREW_REACH_REF, 0.2, 3.0)
	var sheet := dps * pow(duty, Balance.CREW_EXP_DUTY) * pow(fuel, Balance.CREW_EXP_FUEL) \
		* pow(mix, Balance.CREW_EXP_MIX) * pow(reach, Balance.CREW_EXP_REACH)
	# v0.9.86 (the score): the sheet's numbers cannot see a set's mechanics, a keystone, an exotic or a mutation.
	# What each is worth was measured in the lab on finished builds (ScoreFit) and counts here as a multiplier,
	# so everything that judges a kit by its power judges the whole kit. "sheet" is the old figure.
	var fx := exp(ScoreFit.fx(lo))
	return {"power": sheet * fx, "sheet": sheet, "fx": fx, "dps": dps, "duty": duty, "fuel": fuel, "mix": mix, "reach": reach}


func kit_power(lo: Dictionary) -> float:
	return float(kit_factors(lo)["power"])


## Mutants' toughness at a threat, in log: the destination's growth (no heat dial: the crew
## fights at the base rate) and the difficulty curve.
func _log_tough(dest: String, threat: float, with_dial := false) -> float:
	var g := 0.0
	for pool in ["health", "armor", "shield"]:
		g += log(maxf(1.0001, growth(dest, pool)))
	return threat * g / 3.0 + log(Balance.curve_mult(threat))


## The threat a kit of this power holds at a destination.
func hold_for_power(power: float, dest: String, with_dial := false) -> float:
	if power <= 0.0 or not WorldDB.DESTINATIONS.has(dest):
		return 0.0
	# v0.7.7: the BALANCE menu's toughness and density count as less power
	power /= Balance.toughness()         # (fitted at toughness 1; v0.9.13: the density doesn't count, the lab measured half density at +0.2 levels)
	# v0.9.86: the line is the one it always was (v0.7.0, on plain kits that stop under threat 20: a starter gun, 6.4).
	# What changed is the power: a set's mechanics, the keystone, the exotic and the mutations count in it now
	# (ScoreFit, fitted on finished kits flown deep), where the sheet alone read a kit that reaches 45 as 21.6.
	var died := _threat_at(ScoreFit.SLOPE * log(power) + ScoreFit.ICPT, dest, with_dial)     # where the lab's pig dies
	if died <= 0.0:
		return 0.0
	# Deep, the Shoggoth is forced home well under that (a boss it cannot stop: ScoreFit.UNDER, measured on finished
	# kits). Bosses start at threat 20, so the gap opens from SCORE_UNDER_FROM to SCORE_UNDER_FULL; under that, nothing.
	var under := ScoreFit.UNDER * clampf((died - Balance.SCORE_UNDER_FROM) / (Balance.SCORE_UNDER_FULL - Balance.SCORE_UNDER_FROM), 0.0, 1.0)
	return maxf(0.0, died - under + score_offset(dest))          # (and this truck's own marks move it)


## The threat at which a place's mutants are this tough (log), 0 to 120.
func _threat_at(target: float, dest: String, with_dial := false) -> float:
	if target <= 0.0:
		return 0.0
	var lo := 0.0
	var hi := 120.0
	if _log_tough(dest, hi, with_dial) <= target:
		return hi
	for i in 40:
		var mid := (lo + hi) * 0.5
		if _log_tough(dest, mid, with_dial) < target:
			lo = mid
		else:
			hi = mid
	return lo


## v0.9.86: what this truck's marks have added to the lab's figure at a place (levels). A place with no mark of its
## own takes the others' middle, each counted for up to three runs.
func score_offset(dest: String) -> float:
	if score_cal.has(dest):
		return float(score_cal[dest][0])
	var sum := 0.0
	var n := 0
	for d in score_cal:
		var k := mini(3, int(score_cal[d][1]))
		sum += float(score_cal[d][0]) * k
		n += k
	return sum / n if n > 0 else 0.0


## A mark the Shoggoth was forced to (the build stops here) against what the lab's figure said: the place's offset
## goes a third of the way to the difference (all the way the first time).
func _score_learn(lo: Dictionary, dest: String, mark: float) -> void:
	if not WorldDB.DESTINATIONS.has(dest) or not lo.has("flow") or not lo.has("heat_cap") or not lo.has("tanks"):
		return                                   # (not a whole loadout: nothing to compare the mark with)
	var lab := hold_for_power(kit_power(lo), dest, true) - score_offset(dest)
	if lab <= 0.0:
		return
	var diff := clampf(mark - lab, -Balance.SCORE_CAL_MAX, Balance.SCORE_CAL_MAX)
	if score_cal.has(dest):
		score_cal[dest] = [lerpf(float(score_cal[dest][0]), diff, Balance.SCORE_CAL_STEP), int(score_cal[dest][1]) + 1]
	else:
		score_cal[dest] = [diff, 1]
	_score_cache["rev"] = -1


## v0.9.29 (F1): a cat's hold is the Crew Training level, its trait and the map (no kit).
func crew_hold(e: Dictionary, dest: String) -> float:
	var hold := Balance.CREW_HOLD_BASE + Balance.CREW_HOLD_PER_LEVEL * int(upgrades.get("crew", 0))
	var tr: Dictionary = WorldDB.CREW_TRAITS.get(String(e.get("trait", "")), {})
	hold += float(tr.get("hold", 0.0))
	if tr.has("hold_theme") and String(WorldDB.DESTINATIONS.get(dest, {}).get("theme", "")) == String(tr["hold_theme"]):
		hold += float(tr.get("hold_bonus", 0.0))
	var kit_h := hold_for_power(kit_power(crew_loadout(e)), dest, true)
	return maxf(0.0, maxf(hold, kit_h))


## A trait's pace on a trip of `minutes` (Sprinter: the short trips; Nightcat: the long ones).
static func trait_pace(trait_id: String, minutes: int) -> float:
	var tr: Dictionary = WorldDB.CREW_TRAITS.get(trait_id, {})
	if minutes <= 60:
		return float(tr.get("pace_short", 1.0))
	return float(tr.get("pace_long", 1.0))


## A random trait for a new cat.
func roll_trait() -> String:
	return String(WorldDB.TRAIT_ORDER[rng.randi_range(0, WorldDB.TRAIT_ORDER.size() - 1)])


## Odds of a clean trip at this threat for a kit that holds `hold`.
func crew_odds(hold: float, threat: float) -> float:
	return clampf(1.0 / (1.0 + exp(-(hold - threat) * Balance.CREW_ODDS_STEEP)), Balance.CREW_ODDS_MIN, Balance.CREW_ODDS_MAX)


## How fast a trip goes: an easy fight (well under what the kit holds) quicker, a hard one slower.
func crew_pace(hold: float, threat: float) -> float:
	return clampf(Balance.CREW_PACE_BASE + Balance.CREW_PACE_PER_MARGIN * (hold - threat), Balance.CREW_PACE_MIN, Balance.CREW_PACE_MAX)


func crew_trip_kills(hold: float, threat: float, minutes: int, trait_id := "") -> int:
	var i: int = Balance.CREW_TRIP_MINUTES.find(minutes)
	var tire := float(Balance.CREW_TRIP_PACE[i]) if i >= 0 and i < Balance.CREW_TRIP_PACE.size() else 1.0
	return int(round(Balance.CREW_KILLS_PER_MIN * minutes * tire * crew_pace(hold, threat) * Balance.crew_share(threat) * trait_pace(trait_id, minutes)))     # v0.9.29: the trait     # v0.7.7: fewer, tougher (v0.9.13: and the density)


## Rough expectations for a trip (for the planner): raw cuts (the named materials: crew_named_rates).
func crew_expect(coat: String, dest: String, threat: int, kills: int, trait_id := "") -> Dictionary:
	var perk: Dictionary = WorldDB.CREW_PERKS.get(coat, {})
	var trd: Dictionary = WorldDB.CREW_TRAITS.get(trait_id, {})
	var tf := float(threat)
	var share := Balance.crew_share(tf)      # v0.7.7: fewer, tougher mutants drop more each (v0.9.13: the density too)
	var elite := minf(0.95, (Balance.ELITE_CHANCE_BASE + Balance.ELITE_CHANCE_PER_THREAT * tf) / share)
	var meat := Balance.MEAT_DROP_CHANCE * (1.0 + float(perk.get("meat", 0.0)) + float(trd.get("meat", 0.0))) / share
	return {"cuts": int(round(kills * ((1.0 - elite) * meat + elite * 2.0)))}


## v0.9.88: the named materials a trip of `hours` brings (RecipeDB.CAT_*_HOUR, the coat's knack, the trait, and
## the depth: twice from threat 30, three times from 40): {place, mutant, trophy} as expected counts.
func crew_named_rates(coat: String, threat: int, hours: float, trait_id := "") -> Dictionary:
	var perk: Dictionary = WorldDB.CREW_PERKS.get(coat, {})
	var trd: Dictionary = WorldDB.CREW_TRAITS.get(trait_id, {})
	var depth := float(RecipeDB.depth_mult(threat))
	var more := float(trd.get("named", 0.0))
	return {"place": hours * RecipeDB.CAT_PLACE_HOUR * (1.0 + float(perk.get("place", 0.0)) + more) * depth,
			"mutant": hours * RecipeDB.CAT_MUTANT_HOUR * (1.0 + float(perk.get("mutants", 0.0)) + more) * depth,
			"trophy": hours * float(perk.get("trophy", 0.0)) * depth}


## The deepest a cat may be sent: as deep as you've been yourself.
func crew_max_threat() -> int:
	return maxi(1, int(stats["best_threat"]))


## A sensible pick: the highest threat with at least 85% odds (0 if none).
func crew_safe_threat(hold: float) -> int:
	var best := 0
	for t in crew_max_threat() + 1:
		if crew_odds(hold, t) >= 0.85:
			best = t
	return best


# ----------------------------------------------------------------------- expeditions
func crew_send(id: int, dest: String, threat: int, minutes: int) -> bool:
	var e := find_crew(id)
	if e.is_empty() or crew_away(e) or crew_rest_left(e) > 0.0:
		return false
	if not WorldDB.DESTINATIONS.has(dest) or not dest_unlocked(dest) or not Balance.CREW_TRIP_MINUTES.has(minutes):
		return false
	threat = clampi(threat, 0, crew_max_threat())
	var hold := crew_hold(e, dest)
	var t := now()
	e["trip"] = {"dest": dest, "threat": threat, "minutes": minutes, "start": t, "end": t + minutes * 60.0,
				 "hold": hold, "odds": crew_odds(hold, threat), "kills": crew_trip_kills(hold, threat, minutes, String(e.get("trait", ""))),
				 "seed": rng.randi()}
	notify.emit("%s heads out to %s (threat %d)" % [e["name"], WorldDB.DESTINATIONS[dest]["name"], threat], UITheme.ACCENT)
	_note("CREW", "%s sent: %s T%d for %dm; holds %.1f, odds %d%%, ~%d kills (%s)" % [e["name"], dest, threat, minutes, hold, int(round(float(e["trip"]["odds"]) * 100)), int(e["trip"]["kills"]), _crew_kit_text(e)])
	_commit()
	return true


## Brings a cat home now with what it has so far (live Shoggoth run or legacy expedition).
func crew_recall(id: int) -> bool:
	var e := find_crew(id)
	if e.is_empty() or not crew_away(e):
		return false
	if crew_running(id):
		return crew_stop_run(id, true)
	_resolve_trip(e, minf(now(), float(e["trip"]["end"])))
	_note("CREW", "%s recalled" % e["name"])
	_commit()
	return true


func crew_trip_left(e: Dictionary) -> float:
	if not crew_away(e):
		return 0.0
	return maxf(0.0, float(e["trip"]["end"]) - now())


func crew_trip_progress(e: Dictionary) -> float:
	if not crew_away(e):
		return 0.0
	var tr: Dictionary = e["trip"]
	return clampf((now() - float(tr["start"])) / maxf(1.0, float(tr["end"]) - float(tr["start"])), 0.0, 1.0)


## The trip ends (at `at`): roll it, bank the haul, write the report. The outcome and the kill
## count come from the trip's own seed, so they're settled when the cat leaves.
func _resolve_trip(e: Dictionary, at: float) -> void:
	var tr: Dictionary = e["trip"]
	var r := RandomNumberGenerator.new()
	r.seed = int(tr.get("seed", 0))
	var span := maxf(1.0, float(tr["end"]) - float(tr["start"]))
	var frac := clampf((at - float(tr["start"])) / span, 0.0, 1.0)
	var ok := r.randf() < float(tr["odds"])
	var share := frac if ok else frac * r.randf_range(Balance.CREW_FAIL_HAUL_MIN, Balance.CREW_FAIL_HAUL_MAX)
	var n := int(round(int(tr["kills"]) * share))
	var haul := crew_haul(String(e["coat"]), String(tr["dest"]), int(tr["threat"]), n, r, String(e.get("trait", "")), float(tr["minutes"]) / 60.0 * share)
	var rep := _bank_crew_haul(haul, int(tr["threat"]))
	# v0.7.7: the faction whose turf the cat fought on hears of it
	var trip_fac := Market.faction_of_dest(String(tr["dest"]))
	if trip_fac != "" and float(haul.get("rep_weight", 0.0)) > 0.0:
		var pts := float(haul["rep_weight"]) * Balance.REP_PER_KILL * Balance.CREW_REP_SHARE
		_add_rep(trip_fac, pts)
		rep["rep_gain"] = pts
		_rival_loss(trip_fac, pts)                                                  # v0.9.28
	_crew_goal_trip(tr, ok, span * frac, int(e.get("id", -1)))        # v0.8.4: the crew goal it went for counts the trip
	e["trip"] = {}
	e["trips"] = int(e.get("trips", 0)) + 1
	e["kills"] = int(e.get("kills", 0)) + n
	if not ok:
		e["rest_until"] = at + maxf(Balance.CREW_REST_MIN, Balance.CREW_REST_FRAC * float(tr["minutes"]) * 60.0)
	rep.merge({"dest": tr["dest"], "threat": int(tr["threat"]), "minutes": int(tr["minutes"]), "ok": ok,
			   "recalled": frac < 0.999, "at": at, "seen": false, "toasted": false})
	e["report"] = rep
	_note("CREW", "%s back from %s T%d (%dm%s): %s, %d of %d planned kills (odds were %d%%): %s" % [e.get("name", "a cat"), tr["dest"], int(tr["threat"]),
		int(tr["minutes"]), ", recalled" if frac < 0.999 else "", "clean" if ok else "WENT WRONG, resting", n, int(tr["kills"]),
		int(round(float(tr["odds"]) * 100)), crew_report_text(rep)], {"dest": tr["dest"], "th": int(tr["threat"]), "min": int(tr["minutes"]), "ok": ok,
		"kills": n, "planned": int(tr["kills"]), "odds": snappedf(float(tr["odds"]), 0.01), "kept": (rep.get("kept", []) as Array).size(), "cuts": int(rep.get("cuts", 0))})
	_check_milestones()


## The loot of `kills` kills at a destination and threat, rolled like a run's drops (no heat
## dial, no mutators), with the cat's coat perk.
## v0.9.88: a cat brings no parts. `hours` out (the share of the trip done) pay named materials: the place's and
## its mutants', and the Cinder cat's trophies (crew_named_rates). No Black Ichor: a cat fights no boss.
func crew_haul(coat: String, dest_id: String, threat: int, kills: int, r: RandomNumberGenerator, trait_id := "", hours := 0.0) -> Dictionary:
	var dest: Dictionary = WorldDB.DESTINATIONS[dest_id]
	var perk: Dictionary = WorldDB.CREW_PERKS.get(coat, {})
	var trd: Dictionary = WorldDB.CREW_TRAITS.get(trait_id, {})        # v0.9.29: the cat's trait
	var tf := float(threat)
	var taper := gear_taper(tf)
	var lm := 1.0 / (Balance.crew_share(tf))      # v0.7.7: fewer, tougher mutants drop more each (v0.9.13: the density too)
	var elite_chance := minf(0.95, (Balance.ELITE_CHANCE_BASE + Balance.ELITE_CHANCE_PER_THREAT * tf) / (Balance.crew_share(tf)))
	var meat_chance := Balance.MEAT_DROP_CHANCE * (1.0 + float(perk.get("meat", 0.0)) + float(trd.get("meat", 0.0))) * lm
	var ing_mult := 1.0 + float(perk.get("ingredients", 0.0))
	var rare_share := float(perk.get("rare_share", 0.0))
	var mut_from := int(perk.get("mutagen_from", 15))
	var mut_mult := 1.0 + float(perk.get("mutagen", 0.0))
	var perk_mat := String(perk.get("mat", ""))
	var mat_bonus := 1.0 + float(perk.get("mat_bonus", 0.0))
	var rares := []
	for k in WorldDB.INGREDIENTS:
		if WorldDB.INGREDIENTS[k].get("rare", false):
			rares.append(k)
	var ing_w: Dictionary = dest["ingredients"]
	var ing_total := 0.0
	for k in ing_w:
		ing_total += float(ing_w[k])
	var exo_mult := 1.0 + float(perk.get("exo", 0.0))                                   # and the Hoarder's
	var out := {"kills": kills, "elites": 0, "raw": {}, "mats": {}, "ingredients": {}, "mutagen": 0, "rep_weight": 0.0, "exo": {}}
	var exo_here := ExoticDB.materials_at(dest_id) if threat >= ExoticDB.DROP_FROM else []
	for i in kills:
		var type := EnemyDB.pick(tf, r, dest["roster"])
		var elite := r.randf() < elite_chance
		if elite:
			out["elites"] = int(out["elites"]) + 1
		out["rep_weight"] = float(out["rep_weight"]) + (Balance.REP_ELITE_KILLS if elite else lm)
		for xm in exo_here:                               # v0.7.8: exotic materials
			if r.randf() < minf(1.0, (ExoticDB.ELITE_CHANCE if elite else ExoticDB.DROP_CHANCE * lm) * exo_mult):
				out["exo"][xm] = int(out["exo"].get(xm, 0)) + 1 + int(floor((threat - ExoticDB.DROP_FROM) / 5.0))
		if elite or r.randf() < meat_chance:
			var cut: String = EnemyDB.TYPES[type]["cut"]
			var q := 2 if elite else 1
			if not elite and meat_chance > 1.0:
				var extra := meat_chance - 1.0
				q += int(floor(extra)) + (1 if r.randf() < extra - floor(extra) else 0)
			out["raw"][cut] = int(out["raw"].get(cut, 0)) + q
		if elite and threat >= mut_from and r.randf() < EndgameDB.MUTAGEN_ELITE_CHANCE * mut_mult * taper:
			out["mutagen"] = int(out["mutagen"]) + 1
		for m in (EnemyDB.drop_of(type, r.randf()) if EnemyDB.plain_split() else EnemyDB.material_of(type)):      # v0.9.91 (B6)
			if elite or r.randf() < Balance.MAT_DROP_CHANCE * float(dest["mats"].get(m, 1.0)) * lm:
				var amount := (1.0 + floorf(tf / 6.0)) * (3.0 if elite else 1.0) * (mat_bonus if m == perk_mat else 1.0)
				out["mats"][m] = float(out["mats"].get(m, 0.0)) + amount
		if r.randf() < Balance.INGREDIENT_DROP_CHANCE * (2.0 if elite else 1.0) * ing_mult * (1.0 if elite else lm):
			var ing := ""
			if rare_share > 0.0 and not rares.is_empty() and r.randf() < rare_share:
				ing = rares[r.randi_range(0, rares.size() - 1)]
			else:
				var x := r.randf() * ing_total
				for k in ing_w:
					x -= float(ing_w[k])
					if x <= 0.0:
						ing = k
						break
				if ing == "":
					ing = ing_w.keys()[-1]
			out["ingredients"][ing] = int(out["ingredients"].get(ing, 0)) + 1
	var named := {}
	if hours > 0.0:
		var rates := crew_named_rates(coat, threat, hours, trait_id)
		var counts := {}
		for k in rates:                              # a fraction is a chance of one more
			var v := float(rates[k])
			counts[k] = int(floor(v)) + (1 if r.randf() < v - floorf(v) else 0)
		if int(counts["place"]) > 0:
			named[RecipeDB.place_id(dest_id)] = int(counts["place"])
		for i in int(counts["mutant"]):
			var mid := RecipeDB.mutant_id(EnemyDB.pick(tf, r, dest["roster"]))
			named[mid] = int(named.get(mid, 0)) + 1
		if int(counts["trophy"]) > 0:
			named[RecipeDB.trophy_id(dest_id)] = int(counts["trophy"])
	out["named"] = named
	return out


## Banks a crew haul. Unlike a run it leaves your stats, best threat and the smoker alone.
## Returns the report's numbers.
func _bank_crew_haul(haul: Dictionary, threat: int) -> Dictionary:
	var rep := {"kills": int(haul["kills"]), "elites": int(haul.get("elites", 0)), "cuts": 0, "meat_value": 0.0,
				"mats": {}, "ingredients": 0, "rares": 0, "mutagen": int(haul.get("mutagen", 0)),
				"kept": [], "kept_sets": 0, "keystones": []}
	var haul_m := econ_mult("crew")                                       # v0.9.21: the Emporium's hauls
	for cut in haul["raw"]:
		var qty := int(round(int(haul["raw"][cut]) * haul_m))
		var value := snappedf(float(WorldDB.CUTS[cut]["base"]) * Balance.MEAT_VALUE_BASE * (1.0 + Balance.MEAT_VALUE_PER_THREAT * threat) * econ_mult("meat"), 0.01)
		raw_meat.append({"cut": cut, "qty": qty, "value": value, "fresh": 1.0})
		if qty > 0:
			book("cuts", qty, "crew trips")
		rep["cuts"] = int(rep["cuts"]) + qty
		rep["meat_value"] = float(rep["meat_value"]) + qty * value
	for m in haul["mats"]:
		var amt := floorf(float(haul["mats"][m]) * haul_m)
		if amt > 0.0:
			add_mat(m, amt, true, "crew trips")                # v0.8.2: storage caps apply (the overflow is sold)
			rep["mats"][m] = int(amt)
	for ing in haul["ingredients"]:
		var n := int(haul["ingredients"][ing])
		add_ingredient(ing, n, true, "crew trips")
		rep["ingredients"] = int(rep["ingredients"]) + n
		if WorldDB.INGREDIENTS[ing].get("rare", false):
			rep["rares"] = int(rep["rares"]) + n
	_gain_mutagen(int(haul.get("mutagen", 0)), "crew trips")                  # v0.9.26: Chemicals
	for xm in haul.get("exo", {}):                               # v0.7.8
		add_exo_mat(xm, int(haul["exo"][xm]), "crew trips")
	rep["exo"] = (haul.get("exo", {}) as Dictionary).duplicate()
	rep["named"] = {}                                            # v0.9.88: named materials
	for nid in haul.get("named", {}):
		var nn := int(haul["named"][nid])
		if nn > 0 and RecipeDB.has(String(nid)):
			add_named(String(nid), nn, "crew trips")
			rep["named"][String(nid)] = nn
	return rep


## One line for a report: "612 kills: 281 cuts, 3 parts kept (1 set piece), 40 Scrap Metal ...".
func crew_report_text(rep: Dictionary) -> String:
	var bits := ["%d kill%s" % [int(rep.get("kills", 0)), "" if int(rep.get("kills", 0)) == 1 else "s"]]
	var loot := []
	if int(rep.get("cuts", 0)) > 0:
		loot.append("%d raw cuts" % int(rep["cuts"]))
	var kept: Array = rep.get("kept", [])
	if not kept.is_empty():
		var t := "%d part%s kept" % [kept.size(), "" if kept.size() == 1 else "s"]
		if int(rep.get("kept_sets", 0)) > 0:
			t += " (%d set piece%s)" % [int(rep["kept_sets"]), "" if int(rep["kept_sets"]) == 1 else "s"]
		loot.append(t)
	if int(rep.get("filtered", 0)) > 0:
		loot.append("%d scrapped by the loot filter" % int(rep["filtered"]))
	for m in WorldDB.MAT_ORDER:
		if int(rep.get("mats", {}).get(m, 0)) > 0:
			loot.append("%d %s" % [int(rep["mats"][m]), WorldDB.MATERIALS[m]["name"]])
	if int(rep.get("ingredients", 0)) > 0:
		var t2 := "%d ingredient%s" % [int(rep["ingredients"]), "" if int(rep["ingredients"]) == 1 else "s"]
		if int(rep.get("rares", 0)) > 0:
			t2 += " (%d rare)" % int(rep["rares"])
		loot.append(t2)
	if int(rep.get("mutagen", 0)) > 0:
		loot.append("%d Mutagen" % int(rep["mutagen"]))
	var named: Dictionary = rep.get("named", {})                 # v0.9.88
	for nid in RecipeDB.all_ids():
		if int(named.get(nid, 0)) > 0:
			loot.append("%d %s" % [int(named[nid]), RecipeDB.mat_name(nid)])
	if loot.is_empty():
		return bits[0]
	return bits[0] + ": " + ", ".join(PackedStringArray(loot))


## A short one for a toast: "582 kills, 279 raw cuts, 24 parts".
func crew_report_brief(rep: Dictionary) -> String:
	var bits := ["%d kills" % int(rep.get("kills", 0))]
	if int(rep.get("cuts", 0)) > 0:
		bits.append("%d raw cuts" % int(rep["cuts"]))
	var kept: Array = rep.get("kept", [])
	if not kept.is_empty():
		bits.append("%d part%s" % [kept.size(), "" if kept.size() == 1 else "s"])
	var named_n := 0                                             # v0.9.88
	for nid in rep.get("named", {}):
		named_n += int(rep["named"][nid])
	if named_n > 0:
		bits.append("%d material%s" % [named_n, "" if named_n == 1 else "s"])
	if int(rep.get("mutagen", 0)) > 0:
		bits.append("%d Mutagen" % int(rep["mutagen"]))
	return ", ".join(PackedStringArray(bits))


## v0.7.1: a cat's kit in one line for the debug log.
## v0.9.29: what makes the cat, for the debug log (cats wear no parts).
func _crew_kit_text(e: Dictionary) -> String:
	var tr := String(e.get("trait", ""))
	return "%s, %straining %d" % [String(e.get("coat", "")), (tr + ", ") if tr != "" else "", int(upgrades.get("crew", 0))]


## v0.7.1: what a save holds, in one line for the debug log.
func save_summary() -> String:
	return "slot %d, %d runs, best threat %d, %s Sprinkles, %d parts, %d still plots, crew %d, %d kills" % [slot, int(stats["runs"]), int(stats["best_threat"]),
		UITheme.grouped(int(cash)), stash.size(), plots.size(), crew.size(), int(stats["kills"])]


## Reports not yet toasted in the Smokehouse (marks them toasted).
func crew_news() -> Array:
	var out := []
	for e in crew:
		var rep: Dictionary = e.get("report", {})
		if not rep.is_empty() and not bool(rep.get("toasted", true)):
			rep["toasted"] = true
			out.append(e)
	return out


func crew_unseen() -> int:
	var n := 0
	for e in crew:
		var rep: Dictionary = e.get("report", {})
		if not rep.is_empty() and not bool(rep.get("seen", true)):
			n += 1
	return n


func crew_mark_seen(id: int) -> void:
	var e := find_crew(id)
	if not e.is_empty() and not e.get("report", {}).is_empty() and not bool(e["report"].get("seen", true)):
		e["report"]["seen"] = true
		save_game()
		_emit_changed()


# ======================================================================= v0.7.3: Shoggoth Remote Control
func set_remote(on: bool) -> void:
	remote_on = on
	_note("REMOTE", "Shoggoth Remote Control %s for runs" % ("ON" if on else "OFF"))
	_commit()


## The truck settings in order: AUTO, only when hurt, then threat 3 up to past your best.
func remote_truck_choices() -> Array:
	var out := [-1.0, 0.0]
	for t in range(3, maxi(10, int(stats.get("best_threat", 0)) + 6)):
		out.append(float(t))
	return out


const REMOTE_HURTS := [3, 5, 10, 20]


func set_remote_hurt(hp: int) -> void:
	if not REMOTE_HURTS.has(hp):
		return
	remote_hurt = hp
	remote_call["hp"] = true
	remote_call["hp_at"] = hp
	_note("REMOTE", "starts the truck at %d HP" % hp)
	_commit()


func cycle_remote_truck(step: int) -> void:
	var ch := remote_truck_choices()
	var i := ch.find(remote_truck)
	if i < 0:
		i = 0
	remote_truck = float(ch[clampi(i + step, 0, ch.size() - 1)])
	_note("REMOTE", "truck: " + remote_truck_text())
	_commit()


## The threat AUTO starts the truck at, for this kit and destination.
func remote_auto_threat(dest: String = "") -> float:
	if dest == "":
		dest = destination
	return remote_auto_threat_for_lo(compute_loadout(), dest)


func remote_auto_threat_for_lo(lo: Dictionary, dest: String) -> float:
	var power := kit_power(lo)
	return maxf(2.0, hold_for_power(power, dest, true) - Balance.REMOTE_AUTO_MARGIN)


func remote_auto_trigger(dest: String = "") -> float:
	if dest == "":
		dest = destination
	return remote_auto_trigger_for_lo(compute_loadout(), dest)


func remote_auto_trigger_for_lo(lo: Dictionary, dest: String) -> float:
	if not (bool(remote_call.get("boss", true)) and bool(remote_call.get("crowd", true))):
		return remote_auto_threat_for_lo(lo, dest)
	var cap := shog_cap(lo, dest)
	if cap > 0.0:
		return cap
	if shog_rate(lo) > 0.0:
		return 0.0
	return remote_auto_threat_for_lo(lo, dest)


func remote_auto_cold() -> bool:
	return remote_auto_cold_for_lo(compute_loadout(), destination)


func remote_auto_cold_for_lo(lo: Dictionary, dest: String) -> bool:
	if not (bool(remote_call.get("boss", true)) and bool(remote_call.get("crowd", true))):
		return false
	return shog_cap(lo, dest) <= 0.0 and shog_rate(lo) <= 0.0


## v0.9.73: what makes a build a build, for the Shoggoth's memory: its fuels, sets (and how many pieces), keystones,
## mutations and exotics. A better roll or tier of the same build is the same build (the sheet's damage covers that).
func kit_signature(lo: Dictionary) -> String:
	# v0.9.90 (Career Progression Survey B4): by build. Its fuels, its sets (two pieces on or more; not how many)
	# and its keystone. It was the exact kit: every new set piece, mutation or exotic made "a build it knows nothing
	# of", and the truck went back to leaving two levels under the sheet's estimate. In a test career one new part
	# did that, and the next 84 runs left before the first boss and killed none.
	var fuels := PackedStringArray()
	for prof in lo.get("tanks", []):
		fuels.append(String(prof.get("fuel", "")).trim_prefix("fuel_"))
	fuels.sort()
	var sets := PackedStringArray()
	for sid in lo.get("set_counts", {}):
		if int(lo["set_counts"][sid]) >= 2:
			sets.append(String(sid))
	sets.sort()
	return "b:%s|%s|%s" % [",".join(fuels), ",".join(sets), String(lo.get("keystone", ""))]


## v0.9.90: what the Shoggoth knows of the same build with less on it, for one it has no memory of yet: the build
## without its keystone, then with no set either ({} when it knows neither).
func _shog_kin(sig: String) -> Dictionary:
	var p := sig.split("|")
	if p.size() < 3:
		return {}
	for k in ["%s|%s|" % [p[0], p[1]], "%s||" % p[0]]:
		if k != sig and shog_mem.has(k):
			return shog_mem[k]
	return {}


## A save's memory from before v0.9.90 (keyed by the exact kit: "fuels|set and count|behaviors") under the build's
## key: its fuels and sets, with no keystone named, so the build with its keystone takes it over. Of two kits of one
## build the one flown last is kept.
func _shog_migrate() -> void:
	var out := {}
	for k in shog_mem:
		var key := String(k)
		if not key.begins_with("b:"):
			var p := key.split("|")
			var sets := PackedStringArray()
			for sc in (String(p[1]) if p.size() > 1 else "").split(",", false):
				sets.append(String(sc).rstrip("0123456789"))
			sets.sort()
			key = "b:%s|%s|" % [String(p[0]), ",".join(sets)]
		if not out.has(key) or int(shog_mem[k].get("at", 0)) > int(out[key].get("at", 0)):
			out[key] = shog_mem[k]
	shog_mem = out


func _shog_entry(lo: Dictionary, make := false) -> Dictionary:
	var sig := kit_signature(lo)
	if shog_mem.has(sig):
		return shog_mem[sig]
	var kin := _shog_kin(sig)
	if not make:
		return kin
	_shog_at += 1
	shog_mem[sig] = (kin.duplicate(true) if not kin.is_empty() else {"c": 0.0, "n": 0, "died": {}, "hold": {}})
	shog_mem[sig]["at"] = _shog_at
	while shog_mem.size() > Balance.REMOTE_MEMORY:           # the oldest goes
		var old := ""
		for k in shog_mem:
			if k != sig and (old == "" or int(shog_mem[k]["at"]) < int(shog_mem[old]["at"])):
				old = k
		shog_mem.erase(old)
	return shog_mem[sig]


## v0.9.73: the boss this build burns a second (in the kit's own terms), as the Shoggoth remembers it. 0: it has no idea yet.
func shog_rate(lo: Dictionary) -> float:
	var e := _shog_entry(lo)
	return float(e.get("c", 0.0)) * maxf(1.0, float(lo.get("peak_dps", 0.0)))


## v0.9.73: a boss fight it drove, for the memory. A fight won moves what it remembers half way to this one; a fight
## lost or left can only raise it (the first seconds of a fight burn slowly, so a cut-off fight reads low).
func shog_learn(lo: Dictionary, rate: float, won: bool) -> void:
	if rate <= 0.0 or float(lo.get("peak_dps", 0.0)) <= 0.0:
		return
	var c := rate / float(lo["peak_dps"])
	var e := _shog_entry(lo, true)
	_shog_at += 1
	e["at"] = _shog_at
	if float(e["c"]) <= 0.0:
		e["c"] = c
	elif won:
		e["c"] = lerpf(float(e["c"]), c, 0.5)
	else:
		e["c"] = maxf(float(e["c"]), c)
	e["n"] = int(e["n"]) + 1


## v0.9.73: the pig died with the Shoggoth driving: for the next runs there with this build it leaves under that threat.
## v0.9.79: for twice as many each time it dies there again (2, 4, 8, up to REMOTE_DEATH_RUNS_MAX), until an
## ordinary run comes home from as deep as it died. It was always 2: a pig that could not live there died, flew two
## careful runs and died again: 14 deaths in 45 runs of a session.
func shog_died(lo: Dictionary, dest: String, threat: float) -> void:
	var e := _shog_entry(lo, true)
	_shog_at += 1
	e["at"] = _shog_at
	var was: Array = e["died"].get(dest, [])
	var streak := (int(was[2]) if was.size() >= 3 else 0) + 1
	var runs := mini(Balance.REMOTE_DEATH_RUNS << mini(streak - 1, 8), Balance.REMOTE_DEATH_RUNS_MAX)
	e["died"][dest] = [minf(threat, float(was[0])) if was.size() >= 2 and int(was[1]) > 0 else threat, runs, streak, _dry_hold(dest)]


## The threat it leaves at after a death there (0: no such memory).
func shog_cap(lo: Dictionary, dest: String) -> float:
	var e := _shog_entry(lo)
	var d: Array = (e.get("died", {}) as Dictionary).get(dest, [])
	if d.size() < 2 or int(d[1]) <= 0:
		return 0.0
	var cap := maxf(2.0, float(d[0]) - Balance.REMOTE_DEATH_BACKOFF)
	# v0.9.90: the careful threat is for the kit that died. It rises by as much as the score says the kit holds more
	# there now. The careful runs are only used up by runs that come home from there, and the 8-Ball does not fly for
	# a boss's drop where the truck leaves before the boss: a test career died at the Rust Flats with tier 1 parts
	# and, with tier 5 on, still waited "on the first boss (the truck leaves before it)" fifteen hours later.
	if d.size() >= 4:
		var now_hold := _dry_hold(dest)           # (the kit worn: the one the next run flies)
		if float(d[3]) <= 0.0:
			d[3] = now_hold                       # (a save from before: counted from here)
		cap += maxf(0.0, now_hold - float(d[3]))
	return cap


## A run with the Shoggoth driving came home from there (at that threat): one of the careful runs is used up. An
## ordinary run home from as deep as it died says the build lives there now: the next death starts from 2 again.
func shog_home(lo: Dictionary, dest: String, threat := 0.0) -> void:
	var e := _shog_entry(lo)
	var d: Array = (e.get("died", {}) as Dictionary).get(dest, [])
	if d.size() >= 2 and int(d[1]) > 0:
		d[1] = int(d[1]) - 1
	elif d.size() >= 3 and threat >= float(d[0]):
		d[2] = 0


## v0.9.76: how deep this build lasts there with the Shoggoth driving, for where the 8-Ball starts its runs. A run
## that was forced home (the pig died, was hurt, or met a boss it could not stop) says where the build stops: a
## lower mark is taken at once, a higher one half way. A run that left of its own accord only says it lasts that far.
## lasted: the seconds the run went before that. One forced home in under a third of EB_HOLD_SECS never held at all:
## its mark goes as far again under.
func shog_held(lo: Dictionary, dest: String, threat: float, forced: bool, died := false, lasted := INF) -> void:
	var e := _shog_entry(lo, true)
	_shog_at += 1
	e["at"] = _shog_at
	if not e.has("hold"):
		e["hold"] = {}
	var mark := threat - (Balance.EB_HOLD_DEATH if died else 0.0)
	if forced and lasted < Balance.EB_HOLD_SECS / 3.0:
		mark -= Balance.EB_HOLD_SECS / Balance.THREAT_INTERVAL
	mark = maxf(0.0, mark)
	var was := float(e["hold"].get(dest, -1.0))
	if was < 0.0:
		if forced:
			e["hold"][dest] = mark
			_score_learn(lo, dest, mark)
		return                                    # (a first run that left on its own says nothing of where the build stops)
	if not forced:
		e["hold"][dest] = maxf(was, mark)
	elif mark < was:
		e["hold"][dest] = mark
	else:
		e["hold"][dest] = lerpf(was, mark, 0.5)
	if forced:
		_score_learn(lo, dest, float(e["hold"][dest]))


## The threat this build lasts to there, as the Shoggoth remembers it (-1: it has not been forced home there yet).
func shog_hold(lo: Dictionary, dest: String) -> float:
	var h: Dictionary = _shog_entry(lo).get("hold", {})
	return float(h[dest]) if h.has(dest) else -1.0


## v0.9.76: where an 8-Ball run starts so that it lasts: Balance.EB_HOLD_SECS of threat under where the build stops.
## A build with no mark there yet starts that far under what the score says the kit holds, and the first run sets the mark.
## v0.9.77: or that far under the mark of the build it flew there last, if that is lower. The sheet runs low for a
## finished build, but not for a young one: a part crafted between runs made a new build, and the next run started
## at the dial's top again (two of a session's deaths).
func eb_hold_start(lo: Dictionary, dest: String) -> int:
	var back := Balance.EB_HOLD_SECS / Balance.THREAT_INTERVAL
	var h := shog_hold(lo, dest)
	if h >= 0.0:
		return maxi(0, int(floor(h - back)))
	# v0.9.86: the score is on the marks' scale now (it read a kit that reaches 45 as 21.6 before, which was its own
	# margin), so a build with no mark starts as far under it as a marked one starts under its mark
	var at := maxi(0, int(floor(hold_for_power(kit_power(lo), dest, true) - back)))
	var last := shog_hold_last(dest)
	return at if last < 0.0 else mini(at, maxi(0, int(floor(last - back))))


## The mark of the build the Shoggoth flew there last (-1: none).
func shog_hold_last(dest: String) -> float:
	var best := -1.0
	var best_at := -1
	for k in shog_mem:
		var o: Dictionary = shog_mem[k]
		if (o.get("hold", {}) as Dictionary).has(dest) and int(o.get("at", 0)) > best_at:
			best_at = int(o["at"])
			best = float(o["hold"][dest])
	return best


## v0.9.63: one of the Shoggoth's call conditions (a switch, or hp_at / armor_at's number).
func set_remote_call(key: String, v) -> void:
	if not remote_call.has(key):
		return
	if REMOTE_CALL_RANGE.has(key):
		remote_call[key] = clampi(int(v), int(REMOTE_CALL_RANGE[key][0]), int(REMOTE_CALL_RANGE[key][1]))
	else:
		remote_call[key] = bool(v)
	_note("REMOTE", "truck call: " + remote_call_text())
	_commit()


## "HURT AT ALL · 5 HP · 1 ARMOR · A LOST BOSS FIGHT", or "NEVER FOR ITS HEALTH".
func remote_call_text() -> String:
	var parts := PackedStringArray()
	if bool(remote_call["any"]):
		parts.append("HURT AT ALL")
	if bool(remote_call["hp"]):
		parts.append("%d HP LEFT" % int(remote_call["hp_at"]))
	if bool(remote_call["armor"]):
		parts.append("%d ARMOR LEFT" % int(remote_call["armor_at"]))
	if bool(remote_call["boss"]):
		parts.append("A LOST BOSS FIGHT")
	if bool(remote_call.get("crowd", false)):
		parts.append("%d HEARTS DOWN TO THE CROWD" % int(remote_call.get("crowd_at", 3)))
	return " · ".join(parts) if not parts.is_empty() else "NEVER FOR ITS HEALTH"


func remote_truck_text(dest: String = "") -> String:
	if remote_truck < 0.0:
		var trig := remote_auto_trigger(dest)       # v0.9.73
		if not (bool(remote_call.get("boss", true)) and bool(remote_call.get("crowd", true))):
			return "AUTO (about threat %d here)" % int(trig)
		if remote_auto_cold():
			return "AUTO (about threat %d here, until this build beats a boss)" % int(trig)
		if trig > 0.0:
			return "AUTO (at threat %d: it died here)" % int(trig)
		return "AUTO (while it is winning)"
	if remote_truck == 0.0:
		return "ONLY WHEN HURT"
	return "AT THREAT %d" % int(remote_truck)


# ======================================================================= v0.7.2: the career journal
## Every save keeps a journal of its career beside it (<save>.career.jsonl: one JSON object a
## line, only ever appended): each session, each run in full, every hub action and crew trip,
## first-time milestones and an economy snapshot every JOURNAL_ECON_EVERY seconds of play.
## Settings > DUMP CAREER LOG (or --dump-career=<save>) turns it, with what the save holds now,
## into a readable log (CareerLog). A save from before v0.7.2 has no journal: the dump then
## shows what the save holds and its milestones as "already done".
const JOURNAL_ECON_EVERY := 600.0
var _journal_econ_t := 0.0


func journal_path(for_save := "") -> String:
	return (for_save if for_save != "" else save_path) + ".career.jsonl"


var journal_force := false           # the career bot's journal=1: keep a journal with saving off


## One journal line (a no-op while saving is off: the balance lab, a dump).
func journal(cat: String, msg: String, data: Dictionary = {}) -> void:
	if (not autosave and not journal_force) or not slot_live:
		return
	var e := {"t": snappedf(now(), 0.01), "pt": int(stats.get("play_time", 0.0)), "r": int(stats.get("runs", 0)), "c": cat}
	if msg != "":
		e["m"] = msg
	if not data.is_empty():
		e["d"] = data
	var p := journal_path()
	var f := FileAccess.open(p, FileAccess.READ_WRITE) if FileAccess.file_exists(p) else FileAccess.open(p, FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(JSON.stringify(e))
	f.close()


func _journal_reset() -> void:
	if autosave:
		_journal_reset_force()


func _journal_reset_force() -> void:
	if FileAccess.file_exists(journal_path()):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(journal_path()))


## A hub action: into the debug log (if it's on) and the career journal.
func _note(cat: String, msg: String, data: Dictionary = {}) -> void:
	DebugLog.event(cat, msg)
	journal(cat, msg, data)
	if cat in ["EIGHTBALL", "OVERSEER", "CHEF"]:      # v0.8.4: the 8-BALL tab's log
		_auto_log(cat, msg)


## The economy in numbers, for the journal.
func econ_data() -> Dictionary:
	var st := []
	for p in plots:
		if bool(p.get("open", false)) and String(p.get("fuel", "")) != "":
			st.append([p["fuel"], int(p.get("level", 0)), int(p.get("tank_level", 0))])
	var up := {}
	for k in upgrades:
		if int(upgrades[k]) > 0:
			up[k] = int(upgrades[k])
	return {"cash": int(cash), "sales": int(stats.get("sales_cash", 0)), "sold": int(stats.get("cuts_sold", 0)),
			"mats": {"scrap": int(mats.get("scrap", 0)), "bits": int(mats.get("bits", 0)), "chem": int(mats.get("chem", 0))},
			"shards": int(shards), "mutagen": int(mutagen), "stash": stash.size(), "raw": raw_count(), "sauced": sauced_count(),
			"smoker": smoker_count(), "counter": cooked_count(), "stills": st, "up": up, "crew": crew.size(),
			"exo": exo_mats.duplicate(), "favor": int(_sum_values(favor)), "ing": int(_sum_values(ingredients)),
			"best": int(stats.get("best_threat", 0)), "runs": int(stats.get("runs", 0)), "kills": int(stats.get("kills", 0))}


static func _sum_values(d: Dictionary) -> float:
	var t := 0.0
	for k in d:
		t += float(d[k])
	return t


## The kit in a few words a slot: "gusher T3 q2" (lane, tier, quality).
func kit_words(eq: Dictionary = {}) -> Dictionary:
	if eq.is_empty():
		eq = equipped
	var out := {}
	for slot in ItemDB.SLOTS:
		var it := find_item(int(eq.get(slot, 0)))
		if it.is_empty():
			out[slot] = "-"
			continue
		var lane := item_lane(it)
		var sid := item_set(it)
		out[slot] = "%s T%d q%d%s" % [lane if lane != "" else String(it["base"]).get_slice("_", 1), item_tier(it), int(it.get("quality", 0)),
			(" set:" + sid) if sid != "" else ""]
	return out


func _journal_run(r: Dictionary) -> void:
	var lo := compute_loadout()
	var kf := kit_factors(lo)
	var dest := String(r.get("dest", destination))
	var tanks_txt := []
	for p in lo["tanks"]:
		tanks_txt.append(String(p["name"]))
	var d := {"n": int(stats["runs"]), "dest": dest, "dial": int(r.get("dial", 0)), "g": bool(r.get("gauntlet", false)),
		"x": bool(r.get("extracted", false)), "ab": not bool(r.get("extracted", false)) and int(r.get("hp_left", 0)) > 0, "th": snappedf(float(r.get("threat_f", r.get("threat", 0))), 0.1), "s": int(r.get("time", 0.0)),
		"kl": int(r.get("kills", 0)), "el": int(r.get("elites", 0)), "hp": int(r.get("hp_left", -1)), "cuts": int(r.get("raw_count", 0)),
		"named": r.get("named_banked", r.get("named", {})), "mats": r.get("mats", {}),      # (v0.9.89: the named materials banked; "salv" and "filt" were the parts kept and scrapped) "mut": int(r.get("mutagen", 0)), "bp": String(r.get("blueprint", "")),
		"muts": r.get("mutators", []), "pk": int(lo["peak_dps"]), "pw": int(kf["power"]), "hold": snappedf(hold_for_power(float(kf["power"]), dest), 0.1),
		"kit": kit_words(), "tanks": tanks_txt, "armor": armor_id, "cash": int(cash), "best": int(stats["best_threat"]), "stash": stash.size(),
		"rc": snappedf(float(r.get("remote_share", 0.0)), 0.01), "eaten": int(r.get("remote_eaten", 0))}
	d["dmg"] = meter_shares(r.get("channels", {}))        # v0.9.71: the run's meter: channel -> percent, and what bosses took
	d["dmg_boss"] = meter_shares(r.get("channels_boss", {}))
	journal("RUN", "", d)


## v0.9.71: a tally as whole percents (channels under 1% left out), for the journal's RUN line.
func meter_shares(tally: Dictionary) -> Dictionary:
	var total := 0.0
	for k in tally:
		total += float(tally[k])
	var out := {}
	if total > 0.0:
		for k in tally:
			var pct := int(round(100.0 * float(tally[k]) / total))
			if pct >= 1:
				out[k] = pct
	return out


## First-time events, each kept once in stats["milestones"] with when it happened (play time,
## run count, date). pre = they were already true when the journal started (an older save).
func _check_milestones(pre := false) -> void:
	var ms: Dictionary = stats.get("milestones", {})
	var hits := []
	if int(stats["runs"]) > 0:
		hits.append(["first_run", "first run"])
	if int(stats["extractions"]) > 0:
		hits.append(["first_extract", "first extraction"])
	for t in [5, 10, 15, 20, EndgameDB.INFESTED_FROM, 25, 30, 35, 40]:
		if int(stats["best_threat"]) >= t:
			hits.append(["threat_%d" % t, "threat %d%s" % [t, " (Infested)" if t == EndgameDB.INFESTED_FROM else ""]])
	var top_tier := 0
	var mal := false
	var setp := false
	var key := false
	for it in stash:
		top_tier = maxi(top_tier, item_tier(it))
		mal = mal or int(it.get("quality", 0)) >= 4
		setp = setp or item_set(it) != ""
		key = key or ItemDB.part_def(it.get("base", "")).has("keystone")
	for t in [2, 3, 4]:
		if top_tier >= t:
			hits.append(["tier_%d" % t, "first T%d part" % t])
	if mal:
		hits.append(["malevolent", "first Malevolent part"])
	if setp:
		hits.append(["set_piece", "first set piece"])
	if key:
		hits.append(["keystone", "first keystone"])
	for d in WorldDB.DEST_ORDER:
		if d != "outskirts" and dest_unlocked(d):
			hits.append(["dest_" + d, "%s opened" % WorldDB.DESTINATIONS[d]["name"]])
	for n in range(1, crew.size() + 1):
		hits.append(["crew_%d" % n, "crew of %d" % n])
	for c in [10000, 100000, 1000000]:
		if int(stats.get("sales_cash", 0)) >= c:
			hits.append(["sales_%d" % c, "%s Sprinkles from sales" % UITheme.grouped(c)])
	var changed_any := false
	for h in hits:
		if ms.has(h[0]):
			continue
		ms[h[0]] = {"t": int(now()), "pt": int(stats.get("play_time", 0.0)), "runs": int(stats["runs"]), "pre": pre, "name": h[1]}
		changed_any = true
		if not pre:
			_note("MILESTONE", "%s (%s of play, run %d)" % [h[1], DebugLog.dur(float(stats.get("play_time", 0.0))), int(stats["runs"])], {"id": h[0]})
	if changed_any:
		stats["milestones"] = ms
		if pre:
			journal("MILESTONE", "already done when the journal started: " + ", ".join(PackedStringArray(hits.filter(func(h): return bool(ms[h[0]]["pre"])).map(func(h): return h[1]))))


# ======================================================================= real time
const CATCH_UP_FROM := 120.0           # v0.9.97: seconds since the last tick from which it is time away being caught up
var _catching_up := false
var _away_fives := 0
var _away_brews := 0
var _away_sauces := 0
var _away_five_left := 0.0             # v0.9.98: seconds of the time away the High-Five Machine may still work


## v0.9.98: a truck's first run waits for a build. The 8-Ball is on from the start of a New Truck and flew a run
## a minute in, before a build was chosen. With no run flown on this truck and no build of yours, its countdown
## does not start; picking a build starts it, and FIGHT still sends it at once.
func eightball_waits_for_build() -> bool:
	return eightball_on() and int(stats.get("runs", 0)) == 0 and my_build().is_empty() and orders().is_empty()


func advance_time() -> void:
	var t := now()
	var dt := t - last_tick
	if dt <= 0.0:
		last_tick = t
		return
	var before := [cash, pots.size(), sauces.size(), cat_queue.size(), cooked_meat.size(), smoker.size()]
	_smoked_cuts = 0
	_crew_back = 0
	var remaining := dt
	var clock := last_tick
	_catching_up = dt > CATCH_UP_FROM
	_away_fives = 0
	_away_brews = 0
	_away_sauces = 0
	_away_five_left = Balance.AWAY_FIVE_HOURS * 3600.0
	var five_capped := _catching_up and five_machine_running() and dt > _away_five_left
	var cat_cash0 := int(stats.get("cat_cash", 0))
	while remaining > 0.0:
		var step := minf(remaining, 300.0)
		clock += step
		_tick_systems(step, clock)
		remaining -= step
	last_tick = t
	if _catching_up:
		var crew_off := _settle_offline_crew_sims(dt)
		_catching_up = false
		if int(crew_off.get("runs", 0)) > 0:
			_note("CREW", "while away: %d off-screen Shoggoth runs across %d cats (+%d raw cuts)" % [int(crew_off["runs"]), int(crew_off["cats"]), int(crew_off["cuts"])])
			notify.emit("Crew: %d off-screen Shoggoth runs completed while you were away (+%s raw cuts)" % [int(crew_off["runs"]), UITheme.grouped(int(crew_off["cuts"]))], UITheme.GOOD)
		if _away_fives > 0:
			var cap_txt := (" (it works the first %d hours you are away)" % int(Balance.AWAY_FIVE_HOURS)) if five_capped else ""
			_note("CAT", "%d high fives by the High-Five Machine while you were away: +%s and materials%s" % [_away_fives, UITheme.money(int(stats.get("cat_cash", 0)) - cat_cash0), cap_txt])
			notify.emit("The High-Five Machine high-fived %s cats while you were away: +%s%s" % [UITheme.grouped(_away_fives), UITheme.money(int(stats.get("cat_cash", 0)) - cat_cash0), cap_txt], UITheme.GOOD)
		if _away_brews > 0 or _away_sauces > 0:
			_note("CHEF", "while away: brewed %d pots, %d finished" % [_away_brews, _away_sauces])
			if _away_sauces > 0:
				notify.emit("Kitchen: %s sauce pots finished while you were away" % UITheme.grouped(_away_sauces), UITheme.GOOD)
	if _smoked_cuts > 0:
		notify.emit("Smoker: %d cuts smoked and onto the counter" % _smoked_cuts, UITheme.GOOD)
	if _crew_back > 0:
		save_game()                  # a haul is banked: write it down now
	ticked.emit()
	var after := [cash, pots.size(), sauces.size(), cat_queue.size(), cooked_meat.size(), smoker.size()]
	# v0.8.3: a crew haul is a real change (parts, kits); the kitchen and the till only move numbers,
	# so they no longer rebuild every tab every second (the counter sells all the time)
	if _crew_back > 0:
		_emit_changed()
	else:
		if before.slice(1) != after.slice(1):
			kitchen_changed.emit()
		if before[0] != after[0]:
			wallet_changed.emit()


## v0.9.74: "Sauce ready" once for the pots that finish together, and for one recipe no more than once in
## SAUCE_NOTE_EVERY seconds (a chef keeps eight pots of one rub going; the rest are counted into the next note).
const SAUCE_NOTE_EVERY := 900.0        # v0.9.84: a quarter of an hour (60 s made 118 notes in a 3 h 20 m session)
var _sauce_noted := {}                 # recipe -> [time of its last note, pots done since]
func _sauce_notes(ready: Dictionary, t: float) -> void:
	if _catching_up:
		for r in ready:
			_away_sauces += int(ready[r])
		return
	for r in ready:
		var e: Array = _sauce_noted.get(r, [-INF, 0])
		e[1] = int(e[1]) + int(ready[r])
		if t - float(e[0]) >= SAUCE_NOTE_EVERY:
			var n := int(e[1])
			notify.emit("Sauce ready: %s%s" % [WorldDB.RECIPES[r]["name"], (" (%d pots)" % n) if n > 1 else ""], UITheme.GOOD)
			e = [t, 0]
		_sauce_noted[r] = e


func _tick_systems(dt: float, t: float) -> void:
	var hours := dt / 3600.0
	# brewing
	var still_brewing := []
	var ready := {}                              # v0.9.74: recipe -> pots done this tick (one note, not one a pot: 2,082 in a session)
	for p in pots:
		if float(p["end"]) <= t:
			sauces.append({"recipe": p["recipe"], "taste": p["taste"], "portions": p["portions"], "value_mult": p["value_mult"]})
			ready[p["recipe"]] = int(ready.get(p["recipe"], 0)) + 1
		else:
			still_brewing.append(p)
	pots = still_brewing
	_sauce_notes(ready, t)
	# v0.7.5: the chef cat sauces what's waiting and keeps the pots going
	if not chef.is_empty():
		_chef_work(t)
	# v0.9.10: the Mystery Meat Farm grows raw cuts
	_farm_tick(dt)
	# the Salvage Yard (v0.9.27: one building for all three materials)
	var ylvl := int(upgrades["yard"])
	if ylvl > 0:
		for m in WorldDB.MAT_ORDER:
			add_mat(m, vat_rate(ylvl) * hours, true, "vats")
	# raw meat spoils (v0.9.27: the Pantry's first levels slow it, as the Freezer did)
	var rate := Balance.RAW_DECAY_PER_HOUR * spoil_mult()
	for l in raw_meat:
		l["fresh"] = maxf(Balance.RAW_FLOOR, float(l["fresh"]) - rate * hours)
	# fatigue recovers
	var keep := pow(1.0 - Balance.FATIGUE_RECOVERY_PER_HOUR, hours)
	for fac in fatigue:
		for i in 3:
			fatigue[fac][i] = float(fatigue[fac][i]) * keep
	# cats queue up
	if cat_queue.size() < cat_queue_cap():
		cat_acc += dt / cat_interval()
		while cat_acc >= 1.0 and cat_queue.size() < cat_queue_cap():
			_fill_coming()
			cat_queue.append(cat_coming.pop_front())           # v0.9.29: the cat that was coming
			_fill_coming()
			cat_acc -= 1.0
			if cat_gold.is_empty() and dt < 5.0 and rng.randf() < Balance.CAT_GOLD_CHANCE:      # v0.9.50: a golden visitor (never while you are away)
				var commons := WorldDB.CATS.keys().filter(func(c): return not bool(WorldDB.CATS[c].get("rare", false)))
				cat_gold = {"coat": commons[rng.randi_range(0, commons.size() - 1)], "until": now() + Balance.CAT_GOLD_SECONDS}
				notify.emit("A golden %s is at the counter for a minute: worth %d high fives." % [String(WorldDB.CATS[cat_gold["coat"]]["name"]).to_lower(), int(Balance.CAT_GOLD_MULT)], Color("ffd060"))
				kitchen_changed.emit()
	else:
		cat_acc = 0.0
	# v0.9.7: the High-Five Machine high-fives the cat on the counter, at half the rate cats arrive
	if not cat_gold.is_empty() and gold_left() <= 0.0:
		cat_gold = {}
		kitchen_changed.emit()
	if five_machine_running():
		var fdt := dt
		if _catching_up:                        # v0.9.98: time away, capped for the machine (Balance.AWAY_FIVE_HOURS)
			fdt = minf(dt, _away_five_left)
			_away_five_left -= fdt
		five_acc += fdt * five_machine_rate() / cat_interval()
		while five_acc >= 1.0 and not cat_queue.is_empty() and five_kept() == "":
			if five_keep.has(String(cat_queue[0])):      # v0.9.50: a coat you keep goes on the shelf, and the line moves on
				cat_shelf.append(cat_queue.pop_front())
				if not _catching_up:
					kitchen_changed.emit()
				continue
			five_acc -= 1.0
			var fr := high_five("", true)
			if not fr.is_empty():
				fr["machine"] = true
				if not _catching_up:
					cat_fived.emit(fr)
		var kept := five_kept()                  # v0.9.8: it stops at a cat you keep, and says so once
		if kept != "" and _five_told != kept:
			_five_told = kept
			var cn := String(WorldDB.CATS[kept]["name"])
			notify.emit("The High-Five Machine stopped: its shelf is full and %s %s is at the front of the line. Hire it or high-five it yourself to start the machine again." % ["an" if "aeiou".contains(cn.left(1).to_lower()) else "a", cn], UITheme.ACCENT)
		elif kept == "":
			_five_told = ""
		if cat_queue.is_empty() or kept != "":
			five_acc = minf(five_acc, 1.0)       # (no banking high fives while the line is empty or it waits)
	# v0.6.6: the smoker keeps smoking between runs, at half speed
	if not in_run:
		_smoke_idle(dt)
	# v0.7.0: legacy timed expeditions (if an old save had one mid-flight)
	for e in crew:
		if not e.get("trip", {}).is_empty() and float(e["trip"]["end"]) <= t:
			_resolve_trip(e, float(e["trip"]["end"]))
			_crew_back += 1
	# the truck's counter keeps selling (the crew minds it while you fight); v0.7.7: a glut sells faster, cheaper
	_sell_for(dt, t)


## v0.6.6: between runs the smoker cooks at SMOKER_IDLE_RATE of the in-run speed. A done
## batch goes onto the counter and the next one loads itself from the sauced meat (the cuts
## worth most to the target faction first), the same as at the start of a run, unless the
## smoker was paused with UNLOAD. Offline catch-up runs through as many batches as fit.
func _smoke_idle(dt: float) -> void:
	if Balance.SMOKER_IDLE_RATE <= 0.0:
		return
	var left := dt
	var guard := 0
	while left > 0.0 and guard < 10000:
		guard += 1
		if smoker.is_empty():
			smoker_cook = 0.0
			if smoker_hold or sauced_meat.is_empty() or _fill_smoker() <= 0:
				return
		var per_s := 1.0 / smoker_idle_time()
		var need := (1.0 - smoker_cook) / per_s
		if left < need:
			smoker_cook = minf(1.0, smoker_cook + left * per_s)
			return
		left -= need
		smoker_cook = 1.0
		_smoked_cuts += settle_smoker()


func _commit() -> void:
	_rev += 1                      # v0.8.6: a real change (cached plans are stale)
	_memo.clear()
	_memo_kept = {}
	_memo_kept_sig = 0
	if _batch > 0:                 # v0.9.81: many steps, one save
		_batch_dirty = true
		return
	if _owner > 0:                 # v0.8.2: a cat's kit is swapped in; save once it's swapped back
		_commit_pending = true
		return
	save_game()
	_emit_changed()


## v0.8.6: every `changed` goes through here, marked as the hands' work or a click (last_change_bg).
func _emit_changed() -> void:
	last_change_bg = _bg > 0
	changed.emit()


# ----------------------------------------------------------------------- v0.8.6: planning memo
## Working out a goal's next step can take milliseconds (a build's plan reads the whole stash, a
## cat's swaps its kit in), and one panel or one tick asks for the same plans again and again.
## Between memo_begin() and memo_end() goal_plan() answers each goal once; any committed change
## clears it. Nothing that changes the game may happen inside a memo scope except through _commit().
var _rev := 0
## v0.8.6: whether the last committed change came from the hands' work (the tick, the Overseer, the
## 8-Ball, the crew) rather than a click. Open tabs rebuild at once for a click and at most every
## PanelKit.BG_GAP seconds for the hands (a busy Smokehouse changes every few seconds).
var last_change_bg := false
var _bg := 0
var _memo := {}
var _memo_depth := 0
var _eb_dest_cache := {"rev": -1, "ms": -100000, "dest": ""}


## BuildAds.stash_summary() for the current owner, kept while a memo is open (the 8-Ball's planning
## and the Automation and Showroom rebuilds check the same stash against many ads).
func ad_summary() -> Dictionary:
	if _memo_depth <= 0:
		return BuildAds.stash_summary()
	var key := "adsum|%d|%d|%d" % [_owner, stash.size(), hash(_avail_block)]
	if not _memo.has(key):
		_memo[key] = BuildAds.stash_summary()
	return _memo[key]


## v0.9.95: memo_begin(true) is a panel's scope: what it worked out is kept for the next panel scope, as long as
## nothing has been committed since (_rev), the wallet and the lists read the same, and it is under MEMO_KEEP_MS
## old. A tab drawn again for the counter's sales, or the next tab opened, plans each build once, not once each.
## The hands' own scopes (memo_begin()) never see what a panel kept.
const MEMO_KEEP_MS := 4000
var _memo_kept := {}
var _memo_kept_sig := 0
var _memo_kept_ms := -100000
var _memo_keep := false


func _memo_sig() -> int:
	return [_rev, cash, mats.hash(), favor.hash(), rep.hash(), stash.size(), equipped.hash(), named.hash(), eightball.hash(), upgrades.hash(),
		int(stats.get("best_threat", 0)), destination, _owner].hash()


func memo_begin(keep := false) -> void:
	if _memo_depth == 0 and keep:
		var sig := _memo_sig()
		var ms := Time.get_ticks_msec()
		if sig == _memo_kept_sig and ms - _memo_kept_ms < MEMO_KEEP_MS:
			_memo = _memo_kept
		else:
			_memo = {}
			_memo_kept_sig = sig
			_memo_kept_ms = ms
		_memo_keep = true
	_memo_depth += 1


func memo_end() -> void:
	_memo_depth = maxi(0, _memo_depth - 1)
	if _memo_depth == 0:
		if _memo_keep:
			_memo_kept = _memo
			_memo = {}
			_memo_keep = false
		else:
			_memo.clear()


## Where the 8-Ball goes next, worked out again only after a real change or every 5 s (the hub's
## FIGHT button asks every second).
func eightball_dest_cached() -> String:
	return String(eightball_next_cached().get("dest", destination))


## v0.9.89: eightball_next(), worked out again only after a real change or every 5 s (the FIGHT button and its line
## ask every second).
func eightball_next_cached() -> Dictionary:
	var ms := Time.get_ticks_msec()
	if int(_eb_dest_cache["rev"]) != _rev or ms - int(_eb_dest_cache["ms"]) > 5000 or not _eb_dest_cache.has("next"):
		_eb_dest_cache = {"rev": _rev, "ms": ms, "next": eightball_next()}
	return _eb_dest_cache["next"]


## v0.9.89 (Next Steps Survey B1): the line under the FIGHT button: where the 8-Ball flies next and what for,
## "RUST FLATS · 12 BARON'S RIVET FOR THE OVEN MITTS LINE". With the 8-Ball off it is what it would fly for.
## "" with no 8-Ball, or with nothing on its list to fly for.
func fight_line() -> String:
	if eightball.is_empty():
		return ""
	var nx := eightball_next_cached()
	var p: Dictionary = nx.get("plan", {})
	var d := String(nx.get("dest", ""))
	if p.is_empty() or not p.has("dest") or not WorldDB.DESTINATIONS.has(d):
		return ""
	var place := String(WorldDB.DESTINATIONS[d]["name"])
	var why := String(p.get("why", ""))
	for cut in [" (%s)", " at %s"]:                   # (the place is named first: not again in the reason)
		why = why.replace(cut % place.to_lower(), "").replace(cut % place.to_upper(), "").replace(cut % place, "")
	if why == "":
		return place.to_upper()
	return "%s · %s" % [place.to_upper(), why.to_upper()]


# ======================================================================= v0.8.2: tempering
## Tempering (Refine tab): +1 to +10 on a Malevolent T4 part (exotics, keystones, set pieces and tank
## mods included). Each level lifts the part's primary stat, its lane's benefit lines and its affix
## rolls by Balance.TEMPER_GAIN (x1.155 at +10). It costs Sprinkles, the slot's material, shards and
## Mutagen, and from +6 Flux from faction contracts. A tempered part keeps its level when re-forged.
func temper_max() -> int:
	return mini(Balance.TEMPER_ANVIL_MAX, Balance.TEMPER_MAX + int(upgrades.get("anvil", 0)))


func temper_level(it: Dictionary) -> int:
	return int(it.get("temper", 0)) if not it.is_empty() else 0


func temper_mult(it: Dictionary) -> float:
	var n := mini(temper_level(it), Balance.TEMPER_GAIN.size())
	var m := 1.0
	for i in n:
		m += float(Balance.TEMPER_GAIN[i])
	return m


## The multiplier one more level would give.
func temper_next_mult(it: Dictionary) -> float:
	var n := temper_level(it)
	return temper_mult(it) + (float(Balance.TEMPER_GAIN[n]) if n < temper_max() and n < Balance.TEMPER_GAIN.size() else 0.0)


func can_temper(it: Dictionary) -> bool:
	return not it.is_empty() and temper_level(it) < temper_cap(it)


## v0.9.91 (D1): how far a part can be tempered where it stands: two levels a tier from tier 2 (+4) to tier 5 (+10).
## v0.12.0: Tier 5 parts (including T5 keystones and exotics) also gain Master Anvil's +11..+15 ceiling.
func temper_cap(it: Dictionary) -> int:
	if it.is_empty():
		return 0
	var own_t := item_tier(it)
	if own_t >= TierTable.TOP:
		return temper_max()
	var tier := maxi(own_t, max_craft_tier()) if _is_keystone(it) else own_t
	return mini(Balance.TEMPER_MAX, int(Balance.TEMPER_TIER_CAP[clampi(tier, 0, Balance.TEMPER_TIER_CAP.size() - 1)]))


## Why a part can't be tempered ("" if it can).
func temper_block(it: Dictionary) -> String:
	if it.is_empty():
		return "NO PART"
	if temper_level(it) >= temper_max():
		if temper_max() < Balance.TEMPER_ANVIL_MAX:
			return "AT +%d (UPGRADE MASTER ANVIL FOR UP TO +%d)" % [temper_max(), Balance.TEMPER_ANVIL_MAX]
		return "FULLY TEMPERED (+%d)" % temper_max()
	if temper_cap(it) <= 0:
		return "TEMPERING OPENS AT TIER 2"
	if temper_level(it) >= temper_cap(it):
		var own_t := item_tier(it)
		if own_t < TierTable.TOP and temper_max() > Balance.TEMPER_MAX and temper_level(it) >= Balance.TEMPER_MAX:
			return "FORGE TO T5 TO TEMPER PAST +10"
		return "TIER %d HOLDS +%d: A TIER MORE HOLDS TWO MORE" % [maxi(own_t, max_craft_tier()) if _is_keystone(it) else own_t, temper_cap(it)]
	return ""


func temper_cost(it: Dictionary) -> Dictionary:
	var n := temper_level(it) + 1
	var mat: String = ItemDB.SLOT_MATERIAL.get(item_slot(it), "scrap")
	return {"cash": int(Balance.TEMPER_CASH_TABLE[clampi(n - 1, 0, Balance.TEMPER_CASH_TABLE.size() - 1)]),
		mat: Balance.TEMPER_MAT * n, "chem": int(round(float(Balance.TEMPER_MUTAGEN) * pow(Balance.TEMPER_MUTAGEN_STEP, n - 1))) * Balance.MUTAGEN_CHEM}     # v0.9.26: Chemicals, not Mutagen


func temper(uid: int) -> bool:
	var it := find_item(uid)
	if not can_temper(it) or part_out(uid) or not pay(temper_cost(it), "tempering"):
		return false
	it["temper"] = temper_level(it) + 1
	_note("REFINE", "temper -> +%d %s" % [int(it["temper"]), DebugLog.item(it)])
	_commit()
	return true


# ======================================================================= v0.8.2: faction contracts
## Every faction whose turf is open and whose reputation is level 1 or more offers one contract at a
## time: so many of its favourite cut, sauced or smoked (not overcooked) with its strongest taste at
## a level or more, some of one common ingredient, and an Energy Sprinkles fee. Delivered, it pays
## Flux (tempering past +5) and reputation (and with it favor). The next offer comes
## Balance.CONTRACT_MINUTES later (v0.9.12: counted from the delivery, so the BALANCE knob applies at
## once); SKIP trades the offer for a new one now, for some of that faction's favor.
func contract_open(fac: String) -> bool:
	return WorldDB.FACTIONS.has(fac) and faction_open(fac) and Market.rep_level(fac) >= 1


func _contract_state(fac: String) -> Dictionary:
	if not contracts.has(fac):
		contracts[fac] = {"n": 0, "offer": {}, "since": 0.0}
	return contracts[fac]


## The size of contracts now: your best threat, 1 to 30.
func _contract_t() -> float:
	return clampf(float(stats.get("best_threat", 0)), 1.0, 30.0)


## A new offer for the faction (seeded by the faction and its contract count, so it doesn't change on reload).
func _make_offer(fac: String) -> Dictionary:
	var st := _contract_state(fac)
	var r := RandomNumberGenerator.new()
	r.seed = hash("%s/%d/%d" % [fac, int(st["n"]), int(st.get("skips", 0))])
	var fd: Dictionary = WorldDB.FACTIONS[fac]
	var ideal: Array = fd["ideal"]
	var ti := 0
	for i in 3:
		if int(ideal[i]) > int(ideal[ti]):
			ti = i
	var need_taste := clampi(mini(int(ideal[ti]), taste_cap()) - 1, 2, 5)
	# the common ingredient that adds most of that taste (ties: random)
	var best_ings := []
	var best_v := -1
	for ing in WorldDB.COMMON_INGREDIENTS:
		var v := int(WorldDB.INGREDIENTS[ing]["taste"][ti])
		if v > best_v:
			best_v = v
			best_ings = [ing]
		elif v == best_v:
			best_ings.append(ing)
	var t := _contract_t()
	var ing: String = best_ings[r.randi_range(0, best_ings.size() - 1)]
	return {"cut": String(fd["cut"]), "cuts": Balance.CONTRACT_CUTS_BASE + int(Balance.CONTRACT_CUTS_PER_THREAT * t),
		"taste": ti, "level": need_taste, "ing": ing,
		"ing_n": mini(ing_cap(), Balance.CONTRACT_ING_BASE + int(Balance.CONTRACT_ING_PER_THREAT * t)),
		"cash": int(round(Balance.CONTRACT_CASH * pow(t, 1.5))),
		"flux": mini(Balance.CAP_FLUX, 1 + int(t / 10.0)), "rep": Balance.CONTRACT_REP_BASE + Balance.CONTRACT_REP_PER_THREAT * t}


## The faction's current offer ({} while the next one is on its way, or if it doesn't deal yet).
func contract_offer(fac: String) -> Dictionary:
	if not contract_open(fac):
		return {}
	var st := _contract_state(fac)
	if (st["offer"] as Dictionary).is_empty() and now() >= _contract_next(st):
		st["offer"] = _make_offer(fac)
	return st["offer"]


## v0.9.12: when the next offer comes: CONTRACT_MINUTES after the last delivery.
func _contract_next(st: Dictionary) -> float:
	return float(st.get("since", 0.0)) + Balance.CONTRACT_MINUTES * 60.0


## Seconds until the next offer (0 when one is waiting).
func contract_wait(fac: String) -> float:
	if not contract_open(fac):
		return 0.0
	var st := _contract_state(fac)
	if not (st["offer"] as Dictionary).is_empty():
		return 0.0
	return maxf(0.0, _contract_next(st) - now())


## Cuts that fill the offer: [lots in sauced_meat, lots in cooked_meat] that are the cut with the taste at its level.
func _contract_fits(lot: Dictionary, o: Dictionary) -> bool:
	if String(lot.get("cut", "")) != String(o["cut"]) or lot.get("over", false) or not lot.has("taste"):
		return false
	return float(lot["taste"][int(o["taste"])]) >= float(o["level"]) - 0.001


func contract_cuts_have(o: Dictionary) -> int:
	var n := 0
	for lots in [sauced_meat, cooked_meat]:
		for l in lots:
			if _contract_fits(l, o):
				n += int(l["qty"])
	return n


## What the offer still lacks, as short labels ([] = ready to deliver).
func contract_missing(fac: String) -> Array:
	var o := contract_offer(fac)
	if o.is_empty():
		return ["NO OFFER"]
	var miss := []
	var have := contract_cuts_have(o)
	if have < int(o["cuts"]):
		miss.append("%d MORE %s (%s %d+)" % [int(o["cuts"]) - have, String(WorldDB.CUTS[o["cut"]]["name"]).to_upper(),
			String(Balance.TASTES[int(o["taste"])]).to_upper(), int(o["level"])])
	if int(ingredients.get(o["ing"], 0)) < int(o["ing_n"]):
		miss.append("%d MORE %s" % [int(o["ing_n"]) - int(ingredients.get(o["ing"], 0)), String(WorldDB.INGREDIENTS[o["ing"]]["name"]).to_upper()])
	if cash < int(o["cash"]):
		miss.append("%s MORE" % UITheme.money(int(o["cash"]) - cash))
	return miss


func deliver_contract(fac: String) -> bool:
	var o := contract_offer(fac)
	if o.is_empty() or not contract_missing(fac).is_empty():
		return false
	if not pay({"cash": int(o["cash"])}, "contracts"):
		return false
	for g in all_goals():                     # v0.8.4: contract goals count deliveries
		if goal_kind(g) == "contract" and (String(g["fac"]) == "" or String(g["fac"]) == fac):
			g["done"] = int(g.get("done", 0)) + 1
	ingredients[o["ing"]] = int(ingredients.get(o["ing"], 0)) - int(o["ing_n"])
	book(String(o["ing"]), -int(o["ing_n"]), "contracts")
	var left := int(o["cuts"])
	for lots in [sauced_meat, cooked_meat]:
		var keep := []
		for l in lots:
			if left > 0 and _contract_fits(l, o):
				var n := mini(left, int(l["qty"]))
				l["qty"] = int(l["qty"]) - n
				left -= n
			if int(l["qty"]) > 0:
				keep.append(l)
		lots.clear()
		lots.append_array(keep)
	book("cuts", -int(o["cuts"]), "contracts")
	var fv := _gain_flux(int(o["flux"]), "contracts", fac)                   # v0.9.26: favor, not Flux
	_add_rep(fac, float(o["rep"]))
	var st := _contract_state(fac)
	st["n"] = int(st["n"]) + 1
	st["offer"] = {}
	st["since"] = now()                         # v0.9.12: the next comes CONTRACT_MINUTES from now
	stats["contracts"] = int(stats.get("contracts", 0)) + 1
	_note("CONTRACT", "%s: delivered %d %s, %d %s and %s for %d favor" % [fac, int(o["cuts"]), o["cut"], int(o["ing_n"]), o["ing"], UITheme.money(int(o["cash"])), fv])
	notify.emit("%s contract delivered: +%d favor" % [WorldDB.FACTIONS[fac]["name"], fv], UITheme.GOOD)
	_commit()
	return true


## A new offer now, for Balance.CONTRACT_SKIP_FAVOR of the faction's favor.
func skip_contract(fac: String) -> bool:
	var o := contract_offer(fac)
	if o.is_empty() or float(favor.get(fac, 0.0)) < Balance.CONTRACT_SKIP_FAVOR:
		return false
	favor[fac] = float(favor[fac]) - Balance.CONTRACT_SKIP_FAVOR
	book("favor", -Balance.CONTRACT_SKIP_FAVOR, "contracts: skip")
	var st := _contract_state(fac)
	st["skips"] = int(st.get("skips", 0)) + 1
	st["offer"] = _make_offer(fac)
	_note("CONTRACT", "%s: skipped for a new offer" % fac)
	_commit()
	return true


## Factions with an offer you could deliver now.
func contracts_ready() -> Array:
	var out := []
	for fac in WorldDB.FACTION_ORDER:
		if not contract_offer(fac).is_empty() and contract_missing(fac).is_empty():
			out.append(fac)
	return out


func _sanitize_contracts(raw) -> Dictionary:
	var out := {}
	if not (raw is Dictionary):
		return out
	for fac in raw:
		if not WorldDB.FACTIONS.has(String(fac)) or not (raw[fac] is Dictionary):
			continue
		var c: Dictionary = raw[fac]
		var o = c.get("offer", {})
		var offer := {}
		if o is Dictionary and WorldDB.CUTS.has(String(o.get("cut", ""))) and WorldDB.INGREDIENTS.has(String(o.get("ing", ""))):
			offer = {"cut": String(o["cut"]), "cuts": maxi(1, int(o.get("cuts", 1))), "taste": clampi(int(o.get("taste", 0)), 0, 2),
				"level": clampi(int(o.get("level", 2)), 0, 9), "ing": String(o["ing"]), "ing_n": maxi(0, int(o.get("ing_n", 0))),
				"cash": maxi(0, int(o.get("cash", 0))), "flux": maxi(0, int(o.get("flux", 1))), "rep": maxf(0.0, float(o.get("rep", 0.0)))}
		# v0.9.12: saved as the last delivery's time; an older save's "next" (4 hours after it) converts
		var since := float(c["since"]) if c.has("since") and c["since"] != null else float(c.get("next", 0.0)) - 4.0 * 3600.0
		out[String(fac)] = {"n": maxi(0, int(c.get("n", 0))), "offer": offer, "since": since, "skips": maxi(0, int(c.get("skips", 0)))}
	return out


# ======================================================================= v0.8.2: feasts
## A feast cooked in the Kitchen before a run (WorldDB.FEASTS): cuts of its kind (raw first, then sauced,
## then from the counter), two common ingredients and Sprinkles, more as your best threat grows. It's
## eaten by the next run (not the Gauntlet). With a feast picked for EVERY RUN, prepare_run cooks it
## first whenever you have what it takes.
func feast_cost(id: String) -> Dictionary:
	var f: Dictionary = WorldDB.FEASTS[id]
	var t := _contract_t()
	var c := {"cash": int(round(Balance.FEAST_CASH * pow(t, 1.5))), "cut": String(f["cut"]),
		"cuts": Balance.FEAST_CUTS_BASE + int(Balance.FEAST_CUTS_PER_THREAT * t), "ings": {}}
	for ing in f["ings"]:
		c["ings"][ing] = Balance.FEAST_ING_BASE + int(Balance.FEAST_ING_PER_THREAT * t)
	return c


func _cut_count(cut: String) -> int:
	var n := 0
	for lots in [raw_meat, sauced_meat, cooked_meat]:
		for l in lots:
			if String(l["cut"]) == cut:
				n += int(l["qty"])
	return n


func feast_missing(id: String) -> Array:
	if not WorldDB.FEASTS.has(id):
		return ["NO SUCH FEAST"]
	var c := feast_cost(id)
	var miss := []
	var have := _cut_count(c["cut"])
	if have < int(c["cuts"]):
		miss.append("%d MORE %s" % [int(c["cuts"]) - have, String(WorldDB.CUTS[c["cut"]]["name"]).to_upper()])
	for ing in c["ings"]:
		if int(ingredients.get(ing, 0)) < int(c["ings"][ing]):
			miss.append("%d MORE %s" % [int(c["ings"][ing]) - int(ingredients.get(ing, 0)), String(WorldDB.INGREDIENTS[ing]["name"]).to_upper()])
	if cash < int(c["cash"]):
		miss.append("%s MORE" % UITheme.money(int(c["cash"]) - cash))
	return miss


func cook_feast(id: String) -> bool:
	if feast != "" or not feast_missing(id).is_empty():
		return false
	var c := feast_cost(id)
	if not pay({"cash": int(c["cash"])}, "feasts"):
		return false
	for ing in c["ings"]:
		ingredients[ing] = int(ingredients.get(ing, 0)) - int(c["ings"][ing])
		book(ing, -int(c["ings"][ing]), "feasts")
	var left := int(c["cuts"])
	for lots in [raw_meat, sauced_meat, cooked_meat]:
		var keep := []
		for l in lots:
			if left > 0 and String(l["cut"]) == String(c["cut"]):
				var n := mini(left, int(l["qty"]))
				l["qty"] = int(l["qty"]) - n
				left -= n
			if int(l["qty"]) > 0:
				keep.append(l)
		lots.clear()
		lots.append_array(keep)
	book("cuts", -int(c["cuts"]), "feasts")
	feast = id
	stats["feasts"] = int(stats.get("feasts", 0)) + 1
	_note("FEAST", "cooked %s" % id)
	_commit()
	return true


func set_feast_auto(id: String) -> void:
	feast_auto = id if WorldDB.FEASTS.has(id) else ""
	_note("FEAST", "every run: %s" % (feast_auto if feast_auto != "" else "off"))
	_commit()


## Called by prepare_run: the auto feast is cooked if it can be, then the feast goes to this run.
func _feast_for_run() -> void:
	run_feast = ""
	if gauntlet_armed:
		return                               # the Gauntlet is the same for everyone
	if feast == "" and feast_auto != "" and feast_missing(feast_auto).is_empty():
		# v0.9.84: the feast for every run is skipped while a goal is saving Sprinkles and whenever it costs more
		# than the last run earned. On a new truck it cost about 3,900 a run when a run brought about 3,700: the
		# bank fell while the 8-Ball said it was saving for a still plot.
		var held := feast_held()
		if held == "":
			cook_feast(feast_auto)
		elif held != _feast_held_told:
			_note("FEAST", "not cooked: %s" % held)
		_feast_held_told = held
	if feast != "":
		run_feast = feast
		feast = ""


var last_run_earned := -1                # v0.9.84: Sprinkles the last run's meat sold for (-1: no run yet)
var _feast_held_told := ""


## v0.9.84: why the feast for every run is not cooked now ("" when it is).
func feast_held() -> String:
	if feast_auto == "" or not WorldDB.FEASTS.has(feast_auto):
		return ""
	var cost := int(feast_cost(feast_auto)["cash"])
	if eightball_on() and saving_for > 0:
		return "a goal is saving Sprinkles (%s)" % UITheme.money(saving_for)
	if last_run_earned >= 0 and cost > last_run_earned:
		return "it costs %s and the last run earned %s" % [UITheme.money(cost), UITheme.money(last_run_earned)]
	return ""


## The run's buff of a kind (0 when this run ate no such feast).
func feast_buff(kind: String) -> float:
	if run_feast == "" or not WorldDB.FEASTS.has(run_feast):
		return 0.0
	var f: Dictionary = WorldDB.FEASTS[run_feast]
	return float(f["amount"]) if String(f["buff"]) == kind else 0.0


## The run applies the feast to its loadout (called by RunController after compute_loadout).
func apply_feast(lo: Dictionary) -> void:
	if run_feast == "":
		return
	var dmg := feast_buff("dmg")
	var cool := feast_buff("cool")
	for p in lo.get("tanks", []):
		p["dmg"] = float(p["dmg"]) * (1.0 + dmg)
		p["heat"] = float(p["heat"]) * (1.0 - cool)
	lo["armor_pool"] = float(lo.get("armor_pool", 0.0)) * (1.0 + feast_buff("armor"))
	lo["feast"] = String(WorldDB.FEASTS[run_feast]["name"])


# ======================================================================= v0.8.2: one order list, for anyone
## The Magic 8-Ball keeps ONE list of orders: {ad, for}, for = 0 for the pig or a crew cat's id. The
## 8-Ball's runs farm the first order (whoever it's for). With CREW FARMS TOO on, the cats farm the
## first order that's for a cat (else the first order), side by side. Crafting for the order,
## targeted-loot picks and auto-equip all work on the order's recipient: parts go onto that cat
## (when it's home) or the pig. An order is done when its recipient wears the whole ad; it leaves
## the list and the next one moves up. Loot any order wants is locked and kept. With SCRAP WHAT NO
## ORDER WANTS on, loot no order wants is scrapped on the way home (keystones and exotics are kept).
## v0.8.4: every order: the gear goals of both lists, the 8-Ball's first.
func orders() -> Array:
	return all_goals().filter(func(g): return goal_kind(g) == "gear")


## v0.8.4: the 8-Ball's goal list, top first (saved under "orders": gear goals are the old orders,
## {ad, for}; every other goal names its "kind").
func goals() -> Array:
	return _list_at("orders")


## v0.8.4: the crew's goals. v0.9.11: every cat has its own list ("cat:<id>"); this is all of them,
## the crew's order (read only: change a cat's list through goal_list()).
func crew_goals() -> Array:
	var out := []
	for id in _cat_list_ids():
		out.append_array(cat_goals(id))
	return out


## v0.9.11: a cat's own goal list (its trips work it). Id 0 holds goals set for the crew before any
## cat is hired; the first cat hired takes them.
## v0.9.51: the crew has ONE list (kept under id 0). A goal on it is any cat's, or pinned to one cat
## (g["pin"] = the cat's id). cat_goals(0) is the list itself; cat_goals(id) is what that cat may work:
## the goals pinned to it and the ones pinned to nobody (a copy of the list; the goals are the same).
func cat_goals(id: int) -> Array:
	if eightball.is_empty():
		return []
	if not eightball.get("cat_goals", null) is Dictionary:
		eightball["cat_goals"] = {}
	var lists: Dictionary = eightball["cat_goals"]
	if not lists.get("0", null) is Array:
		lists["0"] = []
	if id <= 0:
		return lists["0"]
	return (lists["0"] as Array).filter(func(g): return int(g.get("pin", 0)) in [0, id])


func _cat_list_ids() -> Array:
	return [0]


## Pin a crew goal to one cat (0: any cat works it).
func set_goal_pin(g: Dictionary, cat_id: int) -> void:
	if cat_id > 0 and not find_crew(cat_id).is_empty():
		g["pin"] = cat_id
	else:
		g.erase("pin")
	_note("EIGHTBALL", "%s: %s" % [goal_label(g), ("pinned to %s" % String(find_crew(cat_id)["name"])) if g.has("pin") else "any cat"])
	_commit()


## The lists in the order they're worked: the 8-Ball's, then each cat's.
func goal_lists() -> Array:
	var out := ["eb"]
	for id in _cat_list_ids():
		out.append("cat:%d" % id)
	return out


## A list id is a cat's ("cat:<id>"; "crew", the v0.8.4 name, is the first cat's).
static func is_cat_list(which: String) -> bool:
	return which == "crew" or which.begins_with("cat:")


func list_cat(which: String) -> int:
	if which.begins_with("cat:"):
		return int(which.trim_prefix("cat:"))
	if which == "crew":
		return int(_cat_list_ids()[0])
	return -1


func _list_at(key: String) -> Array:
	if eightball.is_empty():
		return []
	if not eightball.get(key, null) is Array:
		eightball[key] = []
	return eightball[key]


## "eb" (the 8-Ball's) or a cat's ("cat:<id>"; "crew" = the first cat's).
func goal_list(which: String) -> Array:
	return cat_goals(list_cat(which)) if is_cat_list(which) else goals()


func all_goals() -> Array:
	return goals() + crew_goals()


## Which list holds this goal ("eb", "cat:<id>" or "").
func list_of(g: Dictionary) -> String:
	if _index_same(goals(), g) >= 0:
		return "eb"
	for id in _cat_list_ids():
		if _index_same(cat_goals(id), g) >= 0:
			return "cat:%d" % id
	return ""


static func goal_kind(g: Dictionary) -> String:
	return String(g.get("kind", "gear"))


func order_list() -> Array:
	return orders().map(func(o): return String(o["ad"]))


func eightball_order() -> Dictionary:
	# v0.9.89 (Next Steps Survey C2): MY BUILD while it is being built, then the next build down the list
	var w := wear_order()
	if not w.is_empty() and not goal_paused(w):
		var nb := next_build()
		return nb if not nb.is_empty() else w
	for o in goals():                        # v0.8.4: its own list's first gear goal that isn't paused
		if goal_kind(o) == "gear" and not goal_paused(o):
			return o
	return {}


func eightball_ad() -> Dictionary:
	return BuildAds.get_ad(String(eightball_order().get("ad", "")))


## Who an order is for, for the UI: "YOU" or the cat's name.
func order_for_name(for_id: int) -> String:
	if for_id <= 0:
		return "YOU"
	var e := find_crew(for_id)
	return String(e["name"]).to_upper() if not e.is_empty() else "A CAT"


## Every recipient an order can have: 0 (you), then the crew's ids.
func order_recipients() -> Array:
	var out := [0]
	for e in crew:
		out.append(int(e["id"]))
	return out


func _first_cat_id() -> int:
	return int(crew[0]["id"]) if not crew.is_empty() else 0


## Hand an ad to the 8-Ball for someone (hiring it, free, if it isn't yet). It doesn't switch it on.
## Cat kit orders live on the main 8-Ball list ("eb") and default to MAX OUT BUILD (keep = true).
func order_ad(id: String, for_id := 0, keep_max := -1) -> bool:
	var ad := BuildAds.get_ad(id)
	if ad.is_empty() or (for_id > 0 and find_crew(for_id).is_empty()):
		return false
	for_id = maxi(0, for_id)
	id = String(ad["id"])                      # (v0.9.24: a retired ad's id is its survivor's)
	if eightball.is_empty():
		hire_eightball()
	_eightball_defaults()
	var want_keep := (keep_max == 1) if keep_max >= 0 else (for_id > 0)
	if for_id > 0:
		var cat_e := find_crew(for_id)
		cat_e["build_ad"] = id
		cat_e["kit_label"] = String(ad.get("product", id))
		var existing := crew_order_for(for_id)
		if not existing.is_empty():
			if String(existing.get("ad", "")) == id:
				if keep_max >= 0:
					if want_keep:
						existing["keep"] = true
					else:
						existing.erase("keep")
				_commit()
				return true
			existing["ad"] = id
			if keep_max >= 0:
				if want_keep:
					existing["keep"] = true
				else:
					existing.erase("keep")
			elif not existing.has("keep"):
				existing["keep"] = true
			_note("EIGHTBALL", "updated %s's order to %s" % [order_for_name(for_id), ad["product"]])
			notify.emit("Updated %s's 8-Ball target: %s" % [order_for_name(for_id).capitalize(), ad["product"]], UITheme.ACCENT)
			_commit()
			return true
	var l := orders()
	for o in l:
		if String(o["ad"]) == id and int(o["for"]) == for_id:
			return true
	var entry := {"ad": id, "for": for_id}
	if want_keep:
		entry["keep"] = true
	goal_list("eb").append(entry)
	l = orders()
	var who := order_for_name(for_id)
	if l.size() == 1:
		_note("EIGHTBALL", "order: %s for %s (%s)" % [ad["product"], who, _owner_call(for_id, func(): return ad_next_step(ad)["why"])])
		notify.emit("The Magic 8-Ball has your order: %s for %s. Switch it on (B) to start farming" % [ad["product"], who.capitalize()], UITheme.ACCENT)
	else:
		_note("EIGHTBALL", "queued: %s for %s (number %d)" % [ad["product"], who, l.size()])
		notify.emit("Queued for the Magic 8-Ball: %s for %s (number %d)" % [ad["product"], who.capitalize(), l.size()], UITheme.ACCENT)
	if for_id == 0 and String(eightball.get("wear", "")) == "" and not bool(eightball.get("wear_none", false)):      # v0.9.81: the first build you order is MY BUILD (v0.9.84: unless you chose NONE)
		eightball["wear"] = id
		_mark_build_since(id)                      # v0.9.90
		_note("EIGHTBALL", "MY BUILD: %s" % String(ad["product"]))
	sync_order_loadouts()
	_commit()
	return true


## The index of an order (the first with that ad, and that recipient when for_id >= 0), or -1.
func order_index(id: String, for_id := -1) -> int:
	var l := orders()
	for i in l.size():
		if String(l[i]["ad"]) == id and (for_id < 0 or int(l[i]["for"]) == for_id):
			return i
	return -1


func remove_order_at(i: int) -> void:
	var l := orders()
	if i < 0 or i >= l.size():
		return
	_note("EIGHTBALL", "order removed: %s for %s" % [l[i]["ad"], order_for_name(int(l[i]["for"]))])
	var lst := goal_list(list_of(l[i]))      # v0.8.4: whichever list holds it
	_order_loadout_left(l[i], false)         # v0.8.8: its loadout goes too, unless you renamed it
	lst.remove_at(_index_same(lst, l[i]))
	release_order_locks()                    # v0.8.3: its parts go back unless another order needs them
	_commit()


func cancel_order() -> void:
	remove_order_at(0)


func unqueue(id: String, for_id := -1) -> void:
	remove_order_at(order_index(id, for_id))


## Move an order up (-1) or down (+1) past the next order in its list; at the top it's the one the
## list farms.
func move_order_at(i: int, step: int) -> void:
	var l := orders()
	if i < 0 or i >= l.size():
		return
	var st := goal_list(list_of(l[i]))       # v0.8.4: swap places with the next order in its list
	var gear := st.filter(func(x): return goal_kind(x) == "gear")
	var k := _index_same(gear, l[i]) + step
	if k < 0 or k >= gear.size():
		return
	var a := _index_same(st, l[i])
	var b := _index_same(st, gear[k])
	st[a] = gear[k]
	st[b] = l[i]
	l = orders()
	_note("EIGHTBALL", "order list: %s" % ", ".join(PackedStringArray(l.map(func(x): return "%s>%s" % [x["ad"], order_for_name(int(x["for"]))]))))
	_commit()


func move_order(id: String, step: int) -> void:
	move_order_at(order_index(id), step)


## Give an order to the next recipient (you, then each cat in turn).
## v0.9.17: the same move as <> on the goal: the order goes to the next list, and is for that list's cat.
func cycle_order_for(i: int) -> void:
	var l := orders()
	if i < 0 or i >= l.size():
		return
	var which := list_of(l[i])
	swap_goal_list(_index_same(goal_list(which), l[i]), which)


## The order the cats farm: the first in the crew's list that isn't paused ({} if none).
func crew_order() -> Dictionary:
	for o in crew_goals():
		if goal_kind(o) == "gear" and not goal_paused(o):
			return o
	return {}


func crew_order_ad() -> Dictionary:
	return BuildAds.get_ad(String(crew_order().get("ad", "")))


## v0.8.4: the gear goal a cat's trips work now ({} when they work something else; v0.9.11: each cat
## its own list, the first cat by default).
func crew_farming_order(cat_id := -1) -> Dictionary:
	if eightball.is_empty():
		return {}
	var lp := list_plan(("cat:%d" % cat_id) if cat_id >= 0 else "crew")
	var g: Dictionary = lp["goal"]
	if g.is_empty() and bool(eightball.get("crew_farm", false)) and String(eightball.get("crew_idle", "help")) == "help":
		g = active_goal("eb")
	return g if not g.is_empty() and goal_kind(g) == "gear" else {}


func crew_farming_ad() -> Dictionary:
	return BuildAds.get_ad(String(crew_farming_order().get("ad", "")))


## v0.8.1 names, kept: an order for the crew is an order for the first cat.
func order_crew(id: String) -> bool:
	return order_ad(id, _first_cat_id())


func crew_order_list() -> Array:
	return orders().filter(func(o): return int(o["for"]) > 0).map(func(o): return String(o["ad"]))


func cancel_crew_order() -> void:
	var o := crew_order()
	if not o.is_empty():
		remove_order_at(orders().find(o))


func unqueue_crew(id: String) -> void:
	for i in orders().size():
		var o: Dictionary = orders()[i]
		if String(o["ad"]) == id and int(o["for"]) > 0:
			remove_order_at(i)
			return


## The first order for this recipient ({} if none).
func order_of(for_id: int) -> Dictionary:
	for o in orders():
		if int(o["for"]) == for_id:
			return o
	return {}


# ======================================================================= v0.9.0: the Showroom's stock
## The Showroom has the lab's 60 builds (BuildAds.ADS) but shows SHOWROOM_PER_ARCH of each style at a
## time: new stock after every run (bank_run). It goes through each style's ads before showing one
## again (showroom_seen), so six runs show all sixty, and never stocks the same ad twice running.
## Ads on order are listed whether in stock or not (BuildAds.shown()).
const SHOWROOM_PER_ARCH := 2
var showroom: Array = []             # the ad ids in stock
var showroom_seen: Array = []        # the ads stocked since each style's round began


func restock_showroom() -> void:
	var last := showroom.duplicate()
	showroom = []
	for arch in BuildAds.ARCH_ORDER:
		var ids: Array = BuildAds.of_arch(arch).map(func(a): return String(a["id"]))
		var groups := [[], [], [], []]   # not seen, not seen but stocked last time, seen, seen and stocked last time
		for id in ids:
			groups[(2 if showroom_seen.has(id) else 0) + (1 if last.has(id) else 0)].append(id)
		var order := []
		for g in groups:
			g.shuffle()
			order.append_array(g)
		var pick := order.slice(0, SHOWROOM_PER_ARCH)
		showroom.append_array(pick)
		for id in pick:
			if not showroom_seen.has(id):
				showroom_seen.append(id)
		if ids.all(func(id): return showroom_seen.has(id)):
			showroom_seen = showroom_seen.filter(func(id): return not ids.has(id))     # a new round


## Whether the stock is what it should be: SHOWROOM_PER_ARCH real ads of each style.
func _stock_ok() -> bool:
	for arch in BuildAds.ARCH_ORDER:
		if showroom.filter(func(id): return String(BuildAds.get_ad(id).get("arch", "")) == arch).size() != SHOWROOM_PER_ARCH:
			return false
	return showroom.size() == SHOWROOM_PER_ARCH * BuildAds.ARCH_ORDER.size()


# ======================================================================= v0.8.8: custom orders
## Builds you compose yourself (Showroom > CUSTOM ORDER), ordered, farmed, crafted for and put on
## exactly like an ad's: BuildAds.get_ad() finds them. Each is an ad with id "custom_<n>",
## "custom": true and no lab number. A custom build may have no set, and its exotic may go in any
## gun slot (an ad's is always its fuel's igniter).
const CUSTOM_MAX_FUELS := 4
const CUSTOM_MAX_AFFIXES := 3
const CUSTOM_MAX_MUTATIONS := 7      # v0.9.2: mutations a build can seek (one of each is all a kit uses); v0.9.18: one a slot
const CUSTOM_NAME_MAX := 32
var custom_ads: Array = []
var next_custom := 1


func custom_ad(id: String) -> Dictionary:
	for a in custom_ads:
		if String(a["id"]) == id:
			return a
	return {}


func _custom_index(id: String) -> int:
	for i in custom_ads.size():
		if String(custom_ads[i]["id"]) == id:
			return i
	return -1


## A new custom build: a copy of an ad (from_id), or the kit you wear now (from_id ""). Its id.
func new_custom_ad(from_id := "") -> String:
	var src := BuildAds.get_ad(from_id) if from_id != "" else {}
	var d := _kit_as_ad() if src.is_empty() else src.duplicate(true)
	return _add_custom_ad(d, ("%s (MINE)" % String(src["product"])) if not src.is_empty() else "MY BUILD %d" % next_custom)


## v0.9.18: a new custom build from a saved loadout (its parts, as far as they still exist, and its
## fuels): ORDER THIS BUILD on the Loadout tab. "" for a bad index.
func new_custom_ad_from_loadout(i: int) -> String:
	if i < 0 or i >= loadouts.size():
		return ""
	var l: Dictionary = loadouts[i]
	var d := _kit_as_ad(l.get("parts", {}), l.get("tanks", []))
	return _add_custom_ad(d, "%s (ORDER)" % String(l["name"]).to_upper())


func _add_custom_ad(d: Dictionary, product: String) -> String:
	var id := "custom_%d" % next_custom
	next_custom += 1
	d["id"] = id
	d["product"] = product
	var ad := _sanitize_custom_ad(d)
	custom_ads.append(ad)
	_note("ORDER", "custom build %s: %s (%s)" % [id, ad["product"], BuildAds.spec_text(ad)])
	_commit()
	return id


## The worn kit as a build: each slot's lane (a keystone or exotic counts on its slot), the set you
## wear most of (2+ pieces), the affixes worn most, the loaded fuels, tank 1's mod lane, this map.
## v0.9.18: or any parts {slot: uid} and tanks (a saved loadout's).
func _kit_as_ad(parts := {}, tks := []) -> Dictionary:
	if parts.is_empty():
		parts = equipped
	if tks.is_empty():
		tks = tanks
	var lanes := {}
	var key := []
	var exo := ""
	var sets := {}
	var affs := {}
	var muts := []
	for slot in ItemDB.SLOTS:
		var it := find_item(int(parts.get(slot, 0)))
		var base := String(it.get("base", ""))
		var kid := String(ItemDB.part_def(base).get("keystone", ""))
		if kid != "":
			key = [slot, kid]
		elif base.begins_with("exo_") and exo == "":
			exo = base
		lanes[slot] = item_lane(it) if not it.is_empty() else ""
		var s := item_set(it)
		if s != "":
			sets[s] = int(sets.get(s, 0)) + 1
		for a in it.get("affixes", []):
			var aid := String(a.get("id", ""))
			affs[aid] = int(affs.get(aid, 0)) + 1
		var bid := String(it.get("behavior", ""))
		if bid != "" and not muts.has(bid) and muts.size() < CUSTOM_MAX_MUTATIONS:
			muts.append(bid)                   # v0.9.2: the mutations you wear
	var best_set := ""
	for s in sets:
		if int(sets[s]) >= 2 and (best_set == "" or int(sets[s]) > int(sets[best_set])):
			best_set = s
	var second := ""                          # v0.9.2: and a second set, when 2 or more of it are worn
	for s in sets:
		if s != best_set and int(sets[s]) >= 2 and (second == "" or int(sets[s]) > int(sets[second])):
			second = s
	var aff_ids := affs.keys()
	aff_ids.sort_custom(func(a, b): return int(affs[a]) > int(affs[b]) or (int(affs[a]) == int(affs[b]) and String(a) < String(b)))
	var fuels := []
	for t in tks:
		if String(t.get("fuel", "")) != "" and not fuels.has(String(t["fuel"])):
			fuels.append(String(t["fuel"]))
	var out := {"set": best_set, "dest": destination, "fuels": fuels, "lanes": lanes, "key": key,
		"aff": aff_ids.slice(0, CUSTOM_MAX_AFFIXES), "upgrade": {"exotic": exo} if exo != "" else {}, "mut": muts}
	if best_set != "":
		out["set_n"] = clampi(int(sets[best_set]), 2, BuildAds.SET_NEEDS)
	if second != "":
		out["set2"] = second
		out["set2_n"] = clampi(int(sets[second]), 2, BuildAds.SET_NEEDS)
	return out


## A custom build made whole: unknown lanes become the slot's first lane, unknown sets none, a
## keystone takes its own slot, the exotic must be a gun part (and not in the keystone's slot), at
## least one fuel (Lard), at most four fuels and three affixes, no repeats. {} for a bad id.
func _sanitize_custom_ad(d: Dictionary) -> Dictionary:
	var id := String(d.get("id", ""))
	if not (id.begins_with("custom_") or id.begins_with("cat_kit_")):
		return {}
	var lanes := {}
	var raw_l: Dictionary = d.get("lanes", {}) if d.get("lanes", {}) is Dictionary else {}
	for slot in ItemDB.SLOTS:
		var ok := ItemDB.lanes_for_slot(slot)
		var l := String(raw_l.get(slot, ""))
		lanes[slot] = l if ok.has(l) else (String(ok[0]) if not ok.is_empty() else "")
	var sid := String(d.get("set", ""))
	if not SetDB.SETS.has(sid):
		sid = ""
	var key := []
	var rk = d.get("key", [])
	if rk is Array and rk.size() == 2 and ItemDB.KEYSTONES.has(String(rk[1])):
		key = [String(ItemDB.KEYSTONES[String(rk[1])]["slot"]), String(rk[1])]
	var aff := []
	for a in (d.get("aff", []) if d.get("aff", []) is Array else []):
		if ItemDB.AFFIXES.has(String(a)) and not aff.has(String(a)) and aff.size() < CUSTOM_MAX_AFFIXES:
			aff.append(String(a))
	var fuels := []
	for f in (d.get("fuels", []) if d.get("fuels", []) is Array else []):
		if FuelDB.FUELS.has(String(f)) and not fuels.has(String(f)) and fuels.size() < CUSTOM_MAX_FUELS:
			fuels.append(String(f))
	if fuels.is_empty():
		fuels = ["fuel_lard"]
	# v0.9.15: a custom build's home map isn't picked any more: its set's map, or where you fight (kept
	# from the save when it has no set, so a plan doesn't jump maps every time you change destination)
	var dest := String(d.get("dest", ""))
	if sid != "" and SetDB.SETS.has(sid) and WorldDB.DESTINATIONS.has(String(SetDB.SETS[sid].get("dest", ""))):
		dest = String(SetDB.SETS[sid]["dest"])
	if not WorldDB.DESTINATIONS.has(dest):
		dest = destination if WorldDB.DESTINATIONS.has(destination) else "outskirts"
	var up := {}
	var ru = d.get("upgrade", {})
	var x := String(ru.get("exotic", "")) if ru is Dictionary else ""
	var ex := ExoticDB.get_exotic(x) if x != "" else {}
	if not ex.is_empty() and String(ex["slot"]) in ItemDB.SLOTS and (key.is_empty() or String(key[0]) != String(ex["slot"])):
		up = {"exotic": x, "gain": 0.0, "quip": ""}
	var name := String(d.get("product", "")).strip_edges().substr(0, CUSTOM_NAME_MAX)
	if name == "":
		name = "MY BUILD"
	# v0.9.2: a second set (mix and match) and how many pieces of each: 2-5 apiece, and no more
	# pieces than the slots the keystone leaves (when there are too many, the second set gives way first)
	var set_n := clampi(int(d.get("set_n", BuildAds.SET_NEEDS)), 2, BuildAds.SET_NEEDS)
	var s2 := String(d.get("set2", ""))
	if not SetDB.SETS.has(s2) or s2 == sid or sid == "":
		s2 = ""
	var s2n := clampi(int(d.get("set2_n", 2)), 2, BuildAds.SET_NEEDS)
	var room := ItemDB.SLOTS.size() - (1 if not key.is_empty() and String(key[0]) in ItemDB.SLOTS else 0)
	if s2 != "":
		while set_n + s2n > room and s2n > 2:
			s2n -= 1
		while set_n + s2n > room and set_n > 2:
			set_n -= 1
	var mut := []
	for m in (d.get("mut", []) if d.get("mut", []) is Array else []):
		if ItemDB.BEHAVIORS.has(String(m)) and not mut.has(String(m)) and mut.size() < CUSTOM_MAX_MUTATIONS:
			mut.append(String(m))
	var out := {"id": id, "custom": true, "product": name, "arch": "Custom", "tagline": "Built to your own spec.", "pitch": "", "how": [],
		"set": sid, "dest": dest, "fuels": fuels, "lanes": lanes, "key": key, "aff": aff, "lab": 0.0, "upgrade": up, "mut": mut}
	if sid != "":
		out["set_n"] = set_n
	if s2 != "":
		out["set2"] = s2
		out["set2_n"] = s2n
	if String(d.get("only", "")) in ItemDB.SLOTS:
		out["only"] = String(d["only"])
		out["set"] = ""
		out["key"] = []
		out["upgrade"] = {}
		out["mut"] = []
		out.erase("set_n")
		out.erase("set2")
		out.erase("set2_n")
		out["tagline"] = "One part, to your spec."
	return out


## Change one thing in a custom build. field: "product", "set" ("" none), "key" (a keystone id, ""
## none), "dest", "exotic" ("" none), "lane:<slot>", "aff:<i>" or "fuel:<i>" ("" takes it
## out; fuel 0 is the signature). A keystone and an exotic in the same slot: the newer one stays.
## v0.9.2: "set_n" and "set2_n" (pieces, 2-5), "set2" (a second set, "" none), "mut:<i>" (a mutation
## to seek, "" takes it out).
func set_custom_field(id: String, field: String, value) -> bool:
	var i := _custom_index(id)
	if i < 0:
		return false
	var d: Dictionary = custom_ads[i].duplicate(true)
	var v := str(value)
	var up_slot := String(ExoticDB.get_exotic(String(d["upgrade"].get("exotic", ""))).get("slot", "")) if not d["upgrade"].is_empty() else ""
	match field:
		"product":
			d["product"] = v
		"set":
			d["set"] = v
		"set_n", "set2_n":                       # v0.9.2: pieces of the first or second set
			d[field] = int(v)
		"set2":                                  # v0.9.2: a second set ("" none)
			d["set2"] = v
		"key":
			d["key"] = [] if v == "" else ["", v]
			if v != "" and ItemDB.KEYSTONES.has(v) and String(ItemDB.KEYSTONES[v]["slot"]) == up_slot:
				d["upgrade"] = {}
		"dest":
			d["dest"] = v
		"roll", "qmin", "temper", "plus":
			return false
		"exotic":
			d["upgrade"] = {} if v == "" else {"exotic": v}
			var es := String(ExoticDB.get_exotic(v).get("slot", ""))
			if v != "" and BuildAds.key_slot(d) == es:
				d["key"] = []
		_:
			var parts := field.split(":")
			if parts.size() != 2:
				return false
			if parts[0] in ["must", "saff"]:
				return false
			elif parts[0] == "lane":
				d["lanes"][parts[1]] = v
			elif parts[0] in ["aff", "fuel", "mut"]:
				var key_f := {"aff": "aff", "fuel": "fuels", "mut": "mut"}[parts[0]] as String
				var arr: Array = (d.get(key_f, []) as Array).duplicate()
				var k := int(parts[1])
				while arr.size() <= k:
					arr.append("")
				arr[k] = v
				arr = arr.filter(func(x): return String(x) != "")
				d[key_f] = arr
			else:
				return false
	custom_ads[i] = _sanitize_custom_ad(d)
	_note("ORDER", "custom build %s: %s = %s" % [id, field, v])
	_commit()
	return true


## Throw a custom build away, and every order for it (their loadouts stay, as plain loadouts).
func delete_custom_ad(id: String) -> void:
	var i := _custom_index(id)
	if i < 0:
		return
	for k in range(orders().size() - 1, -1, -1):
		if String(orders()[k]["ad"]) == id:
			remove_order_at(k)
	custom_ads.remove_at(i)
	_note("ORDER", "custom build %s deleted" % id)
	sync_order_loadouts()
	_commit()


# ----------------------------------------------------------------------- v0.8.8: order loadouts
## Every order for you keeps a saved loadout (v0.9.12: an order for a cat keeps none): the best kit
## you own for it right now (what the 8-Ball would put on), kept up to date as parts come in, are crafted or go. Its "order" names the
## order ({ad, for}); you can rename it. When the order is matched its loadout stays, as an ordinary
## loadout; cancel the order and its loadout goes too (so SCRAP WHAT NO ORDER WANTS can clear its
## parts), unless you renamed it. Delete an order's loadout and that order keeps none.
const ORDER_LOADOUT_NOTE := "Kept up to date by the 8-Ball: the best you own for this order."
const ORDER_LOADOUT_DONE := "The order's kit when it left the 8-Ball's list."


## An order left the list: matched, its loadout stays (a plain one); cancelled, it goes too, unless
## you renamed it (then it's yours).
func _order_loadout_left(o: Dictionary, matched: bool) -> void:
	var i := order_loadout_index(o)
	if i < 0:
		return
	var l: Dictionary = loadouts[i]
	var ad := BuildAds.get_ad(String(o.get("ad", "")))
	if not matched and String(l["name"]) == order_loadout_name(ad, order_for_name(int(o.get("for", 0)))):
		loadouts.remove_at(i)
		_note("LOADOUT", "dropped with its order: %s" % l["name"])
		return
	l.erase("order")
	l["note"] = ORDER_LOADOUT_DONE
const ORDER_LOADOUT_EVERY := 2.0          # seconds between checks (only after a change)
var _ol_rev := -1
var _ol_t := 0.0


func order_loadout_index(o: Dictionary) -> int:
	for i in loadouts.size():
		var lo = loadouts[i].get("order", null)
		if lo is Dictionary and String(lo.get("ad", "")) == String(o.get("ad", "")) and int(lo.get("for", 0)) == int(o.get("for", 0)):
			return i
	return -1


static func order_loadout_name(ad: Dictionary, who: String) -> String:
	return "ORDER: %s%s" % [String(ad.get("product", "")).to_upper(), "" if who == "YOU" else " (%s)" % who]


## Bring every order's loadout up to date (and let go of those whose order is gone). Whether any
## loadout changed. The caller commits.
func sync_order_loadouts() -> bool:
	# v0.9.81: an order keeps no saved loadout any more (MY BUILD is what you wear; the others are a wish list).
	# One an older save made stays, as an ordinary loadout of yours.
	var any := false
	for l in loadouts:
		if l.get("order", null) is Dictionary:
			l.erase("order")
			l["note"] = ORDER_LOADOUT_DONE
			any = true
	return any


## v0.9.12: orders for a cat keep no loadout. An older save's loadouts for them go: one still kept by
## its order, and one a matched order left behind ("ORDER: <BUILD> (<CAT>)"), unless you renamed it
## (then it stays, as an ordinary loadout of yours).
func _drop_cat_order_loadouts() -> void:
	var keep := []
	var dropped := 0
	for l in loadouts:
		var lo = l.get("order", null)
		var nm := String(l.get("name", ""))
		var auto := nm.begins_with("ORDER: ")
		if lo is Dictionary and int(lo.get("for", 0)) > 0:
			if auto:
				dropped += 1
				continue
			l.erase("order")
			l["note"] = ORDER_LOADOUT_DONE
		elif not (lo is Dictionary) and auto and nm.ends_with(")") and String(l.get("note", "")) == ORDER_LOADOUT_DONE:
			dropped += 1
			continue
		keep.append(l)
	if dropped > 0:
		loadouts = keep
		_note("LOADOUT", "dropped %d loadout(s) kept for the crew's orders (orders for a cat keep none)" % dropped)


## What the 8-Ball would put on for the ad, as a loadout's parts and tanks (the current owner's).
## Only parts the build wants go in: a slot with nothing for it is left out (putting the loadout on
## keeps what's worn there), so a stand-in part isn't kept from scrapping by an order's loadout.
func _order_snapshot(ad: Dictionary) -> Dictionary:
	var plan := plan_for_ad(ad)
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := find_item(int(plan["eq"].get(slot, 0)))
		if not it.is_empty() and ad_wants(it, ad, false):
			parts[slot] = int(it["uid"])
	var tk := []
	for t in plan["tanks"]:
		tk.append({"fuel": String(t["fuel"])})
	return {"parts": parts, "tanks": tk}


## The hands' tick: after a change, bring the order loadouts up to date (not in a run).
func _tick_order_loadouts(delta: float) -> void:
	_ol_t += delta
	if _ol_t < ORDER_LOADOUT_EVERY or _ol_rev == _rev or in_run:
		return
	_ol_t = 0.0
	if orders().is_empty() and not loadouts.any(func(l): return l.has("order")):
		_ol_rev = _rev
		return
	if sync_order_loadouts():
		_commit()
	_ol_rev = _rev


# ----------------------------------------------------------------------- whose kit the order functions see
## Runs cb with the recipient's kit as "the" kit: for a cat, its parts and tanks are swapped in
## (_with_kit), _wearable offers it only parts nobody else wears, and BuildAds.check counts only
## what it could wear. Saves wait until the swap is undone. Returns cb's result (null for a cat
## that isn't on the crew any more).
var _commit_pending := false


func _owner_call(for_id: int, cb: Callable) -> Variant:
	var keep := _owner
	var keep_block = _avail_block
	if for_id <= 0:
		_owner = 0
		_avail_block = _blocked_for(0)               # v0.8.6: who wears what, looked up once
		var out0 = cb.call()
		_owner = keep
		_avail_block = keep_block
		return out0
	var e := find_crew(for_id)
	if e.is_empty():
		return null
	var keep_kit := _pig_kit
	_avail_block = _blocked_for(for_id)
	_pig_kit = {"eq": equipped, "tanks": tanks}
	_owner = for_id
	var out = _with_kit(e, cb)
	_owner = keep
	_pig_kit = keep_kit
	_avail_block = keep_block
	if _owner < 1 and _commit_pending:
		_commit_pending = false
		_commit()
	return out


## v0.8.6: the parts someone other than this recipient wears (uid -> true), worked out once per
## _owner_call: for you, what the cats wear; for a cat, what you and the other cats wear. (What the
## recipient itself puts on during the call doesn't change it.)
var _avail_block = null


func _blocked_for(_for_id: int) -> Dictionary:
	return {}


## v0.12.0: Shared gear — You and all 6 Crew cats may wear any stash item simultaneously.
func available_to_owner(it: Dictionary) -> bool:
	return not it.is_empty()


## v0.12.1: Whether a horizontal change (`lane`, `reroll`, `mutate`) on `it` for `(ad, for_id)` conflicts with
## another wearer (You or another Crew cat) whose kit or target build expects `it` as it stands.
## Pure vertical upgrades (Tier, +, Quality, Optimize, Temper) never conflict and are shared freely.
func _shared_item_conflicts(it: Dictionary, ad: Dictionary, for_id: int, kind: String, val: String) -> bool:
	if it.is_empty():
		return false
	var uid := int(it.get("uid", 0))
	if uid <= 0:
		return false
	var slot := item_slot(it)
	var player_eq: Dictionary = _pig_kit.get("eq", equipped) if _owner > 0 and _pig_kit is Dictionary and not (_pig_kit as Dictionary).is_empty() else equipped
	if for_id != 0 and int(player_eq.get(slot, 0)) == uid:
		var mb := my_build()
		match kind:
			"lane":
				var p_lane := String((mb.get("lanes", {}) as Dictionary).get(slot, item_lane(it))) if not mb.is_empty() else item_lane(it)
				if p_lane != val:
					return true
			"mutate":
				var cur_b := String(it.get("behavior", ""))
				if cur_b != "" and cur_b != val and (mb.is_empty() or BuildAds.mutations(mb).has(cur_b)):
					return true
			"reroll":
				if mb.is_empty() or ad_musts(mb, slot).has(val):
					return true
	for e2 in crew:
		var cid2 := int(e2.get("id", 0))
		if cid2 <= 0 or cid2 == for_id:
			continue
		if int((e2.get("equipped", {}) as Dictionary).get(slot, 0)) != uid:
			continue
		var ad2 := crew_target_ad(cid2)
		match kind:
			"lane":
				var c_lane := String((ad2.get("lanes", {}) as Dictionary).get(slot, item_lane(it))) if not ad2.is_empty() else item_lane(it)
				if c_lane != val:
					return true
			"mutate":
				var cur_cb := String(it.get("behavior", ""))
				if cur_cb != "" and cur_cb != val and (ad2.is_empty() or BuildAds.mutations(ad2).has(cur_cb)):
					return true
			"reroll":
				if ad2.is_empty() or ad_musts(ad2, slot).has(val):
					return true
	return false


func compatible_set_piece_for_ad(it: Dictionary, ad: Dictionary) -> bool:
	if not available_to_owner(it):
		return false
	var slot := item_slot(it)
	var want_lane := String((ad.get("lanes", {}) as Dictionary).get(slot, ""))
	if want_lane != "" and item_lane(it) != want_lane and _shared_item_conflicts(it, ad, _owner, "lane", want_lane):
		return false
	return true


## Whether an order the part isn't for wants it (crew_fill leaves it for its recipient).
func reserved_for_other(it: Dictionary, for_id: int) -> bool:
	for o in orders():
		if int(o["for"]) != for_id and ad_wants(it, BuildAds.get_ad(String(o["ad"]))):
			return true
	return false


## Whether any order wants the part (worth: at a tier worth keeping).
func any_order_wants(it: Dictionary, worth := true) -> bool:
	for o in orders():
		if ad_wants(it, BuildAds.get_ad(String(o["ad"])), worth):
			return not order_obsolete(it)          # v0.8.3: a worse copy of a job already covered isn't wanted
	return false


# ----------------------------------------------------------------------- v0.9.47: what an order asks of a part
## The affixes a slot's part has to have for the order: the slot's own list (slot_aff) when it has one,
## or the build's MUSTs.
func ad_musts(ad: Dictionary, _slot: String = "") -> Array:
	return ad.get("aff", [])


func ad_has_wants(_ad: Dictionary) -> bool:
	return false


func _musts_lacking(_it: Dictionary, _ad: Dictionary, _slot: String) -> Array:
	return []


func part_meets(it: Dictionary, _ad: Dictionary, _slot: String) -> bool:
	return not it.is_empty()


func _wants_missing(_it: Dictionary, _ad: Dictionary, _slot: String) -> Array:
	return []


## The plan's step for the rolls: how many slots have a part on the order's lane, at its tier, that
## has what the order asks. They drop at the build's home.
func _wants_step(ad: Dictionary, home: String) -> Dictionary:
	var top := order_tier()
	var only := String(ad.get("only", ""))
	var kslot := BuildAds.key_slot(ad)
	var xslot := String(BuildAds.upgrade(ad).get("slot", "")) if only == "" else ""
	var n := 0
	var met := 0
	for slot in ItemDB.SLOTS:
		if (only != "" and slot != only) or slot == kslot or slot == xslot:
			continue
		n += 1
		var lane := String(ad["lanes"][slot])
		for it in stash:
			if item_slot(it) == slot and item_lane(it) == lane and item_tier(it) >= mini(top, Balance.TOP_DROP_TIER) and not _is_keystone(it) and not is_exotic(it) and part_meets(it, ad, slot):
				met += 1
				break
	# v0.9.81: for MY BUILD, with the hands on the kit, rolls are bought: the hands raise the quality, reroll toward
	# the affixes asked for and optimize the rolls of the parts you wear. No run goes looking for them.
	if hands_buy_rolls(ad):
		return {"kind": "wants", "text": "PARTS WITH THE ROLLS IT ASKS FOR: %d OF %d (THE HANDS RAISE THE PARTS YOU WEAR TO IT)" % [met, n],
			"dest": home, "done": met >= n, "farm": false}
	# v0.9.84: rolls are bought for every build, never farmed (New Kitchen's read "0 of 5" on five visits to the
	# Food Court in the v0.9.83 logs). For a build that is not MY BUILD the hands buy them on the build's own
	# parts in the stash (buy_for_build).
	return {"kind": "wants", "text": "PARTS WITH THE ROLLS IT ASKS FOR: %d OF %d (%s)" % [met, n,
		"THE HANDS BUY THEM ON THE BUILD'S PARTS"],
		"dest": home, "done": met >= n, "farm": false}


## Whether an order's rolls are the hands' to buy: it is MY BUILD and the hands may work on the kit.
func hands_buy_rolls(ad: Dictionary) -> bool:
	return kit_hands != "off" and not ad.is_empty() and String(my_build().get("id", "-")) == String(ad.get("id", ""))


## v0.9.84: the next thing a build asks of one of its parts that the hands can buy ({} when it asks no more of
## it, or nothing can be done): its lane, the order's tier, the half-step if asked, the quality it asks, an affix
## it must have (a reroll), a must's roll (optimize). Temper is temper_for_order's.
func _build_step(it: Dictionary, ad: Dictionary, slot: String, skip_reroll: Dictionary = {}) -> Dictionary:
	if it.is_empty() or ad.is_empty():
		return {}
	var o := order_goal(String(ad.get("id", "")), _owner)
	var max_out := bool(o.get("keep", false))
	var special := _is_keystone(it) or is_exotic(it)
	if not special and slot != BuildAds.key_slot(ad) and (ad.get("lanes", {}) as Dictionary).has(slot):
		var want := String(ad["lanes"][slot])
		if want != item_lane(it) and can_reforge(it, want) and not _shared_item_conflicts(it, ad, _owner, "lane", want):
			return {"kind": "lane", "lane": want, "cost": reforge_cost(it)}
	if item_tier(it) < order_tier() and can_forge_up(it):
		return {"kind": "tier", "cost": forge_up_cost(it)}
	if not max_out:
		return {}
	return raise_step(it, ad, false, skip_reroll)


## v0.9.84: the hands buy what a build asks of its own parts in the stash (the kit it would wear), the part
## furthest behind first, up to cap steps a go and never under THE HANDS KEEP. For the builds that are not MY
## BUILD: MY BUILD's are raised where they are worn (improve_kit). Returns what was done.
func buy_for_build(ad: Dictionary, cap := IMPROVE_PER_GO) -> Array:
	var done := []
	if ad.is_empty() or eightball.is_empty() or in_run or hands_buy_rolls(ad):
		return done
	var floor_cash := hands_floor()
	var rerolled := {}
	_batch += 1
	for n in cap:
		var plan := plan_for_ad(ad)
		var best := {}
		var best_st := {}
		for slot in plan["eq"]:
			var it := find_item(int(plan["eq"][slot]))
			if it.is_empty() or part_out(int(it["uid"])) or not ad_wants(it, ad, false):
				continue
			var st := _build_step(it, ad, String(slot), rerolled)
			if st.is_empty() or not _eb_affords(st["cost"], floor_cash):
				continue
			if best.is_empty() or part_level(it) < part_level(best):
				best = it
				best_st = st
		if best.is_empty():
			break
		if String(best_st["kind"]) == "reroll":
			rerolled[int(best["uid"])] = true
		var did := _raise_do(best, best_st)
		if did == "":
			break
		done.append(did)
	_batch_end()
	if not done.is_empty():
		eightball["improved"] = int(eightball.get("improved", 0)) + done.size()
		_note("EIGHTBALL", "bought for %s: %s" % [String(ad["product"]), ", ".join(PackedStringArray(done))])
	return done


## An order for one part: a better one of a part in the stash. Its lane, with the affixes it has
## as wants (NICE: mark them MUST in the builder). Returns the custom build's id ("" when it can't).
func order_better_part(uid: int) -> String:
	var it := find_item(uid)
	var slot := item_slot(it)
	if it.is_empty() or not ItemDB.SLOTS.has(slot) or _is_keystone(it) or is_exotic(it):
		return ""
	var d := _kit_as_ad()
	d["lanes"][slot] = item_lane(it)
	d["only"] = slot
	d["aff"] = (it.get("affixes", []) as Array).map(func(a): return String(a.get("id", ""))).slice(0, CUSTOM_MAX_AFFIXES)
	d["must"] = []
	var id := _add_custom_ad(d, "A BETTER %s" % String(ItemDB.ARCHETYPES.get(item_lane(it), {}).get("name", ItemDB.SLOT_NAMES[slot])).to_upper())
	if id != "":
		order_ad(id)
	return id


## v0.9.80: whether another order on a list wants this set piece on the lane it has now. Such a piece is not
## re-forged for `ad`: two orders that share a set and differ in a lane sent two nozzles to one lane and back
## inside 70 seconds.
func _other_order_keeps(it: Dictionary, ad: Dictionary) -> bool:
	var slot := item_slot(it)
	var uid := int(it.get("uid", 0))
	var sid := item_set(it)
	var cur_lane := item_lane(it)
	for o in orders():
		var id2 := String(o.get("ad", ""))
		if id2 == String(ad.get("id", "")) and int(o.get("for", 0)) == _owner:
			continue
		var ad2 := BuildAds.get_ad(id2)
		if ad2.is_empty() or BuildAds.set_need(ad2, sid) == 0:
			continue
		if String((ad2.get("lanes", {}) as Dictionary).get(slot, "")) != cur_lane:
			continue
		var ofor := int(o.get("for", 0))
		var player_eq: Dictionary = _pig_kit.get("eq", equipped) if _owner > 0 and _pig_kit is Dictionary and not (_pig_kit as Dictionary).is_empty() else equipped
		var covered_elsewhere := stash.any(func(other):
			var ouid := int(other.get("uid", 0))
			if ouid == uid or item_set(other) != sid or item_slot(other) != slot or item_lane(other) != cur_lane:
				return false
			if part_level(other) >= part_level(it):
				return true
			if ofor <= 0 and int(player_eq.get(slot, 0)) == ouid:
				return true
			return ofor > 0 and int((find_crew(ofor).get("equipped", {}) as Dictionary).get(slot, 0)) == ouid)
		if not covered_elsewhere:
			return true
	return false


## B10: a switch for each kind of work the 8-Ball does for an order (all on at first).
const CRAFT_KINDS := ["set", "bp", "lane", "key", "raise", "reforge", "mutate", "exotic", "temper"]
const CRAFT_KIND_NAMES := {"set": "BUILD SET PIECES", "bp": "BUY BLUEPRINTS", "lane": "BUILD LANE PARTS", "key": "BUILD THE KEYSTONE", "raise": "BUILD THE NEXT TIER", "reforge": "RE-FORGE LANES",
	"mutate": "SET MUTATIONS", "exotic": "BUILD THE EXOTIC", "temper": "TEMPER TO THE ORDER'S LEVEL"}


func craft_kind_on(kind: String) -> bool:
	var ck = eightball.get("craft_kinds", {})
	return not (ck is Dictionary) or bool(ck.get(kind, true))


func set_craft_kind(kind: String, on: bool) -> void:
	if eightball.is_empty() or not CRAFT_KINDS.has(kind):
		return
	var ck: Dictionary = (eightball.get("craft_kinds", {}) as Dictionary).duplicate() if eightball.get("craft_kinds", {}) is Dictionary else {}
	ck[kind] = on
	eightball["craft_kinds"] = ck
	_note("EIGHTBALL", "for the orders, %s: %s" % [String(CRAFT_KIND_NAMES[kind]).to_lower(), "on" if on else "off"])
	_commit()


## B11: an order's budget in Sprinkles (0 = none) and what its crafting has spent of it.
const ORDER_BUDGETS := [0, 10000, 50000, 250000, 1000000]


func order_goal(ad_id: String, for_id := -1) -> Dictionary:
	for o in orders():
		if String(o.get("ad", "")) == ad_id and (for_id < 0 or int(o.get("for", 0)) == for_id):
			return o
	return {}


func set_order_cash_cap(ad_id: String, cap: int, for_id := -1) -> void:
	var o := order_goal(ad_id, for_id)
	if o.is_empty():
		return
	if cap > 0:
		o["cash_cap"] = cap
	else:
		o.erase("cash_cap")
	_commit()


func set_order_keep(ad_id: String, on: bool, for_id := -1) -> void:
	var o := order_goal(ad_id, for_id)
	if o.is_empty():
		return
	if on:
		o["keep"] = true
	else:
		o.erase("keep")
	_note("EIGHTBALL", "order %s: %s" % [ad_id, "keep improving" if on else "stop when met"])
	_commit()


func _order_budget_left(ad: Dictionary) -> int:
	var o := order_goal(String(ad.get("id", "")), _owner)
	if o.is_empty() or int(o.get("cash_cap", 0)) <= 0:
		return -1
	return maxi(0, int(o["cash_cap"]) - int(o.get("cash_spent", 0)))


## The 8-Ball tempers an order's parts (the ones its saved loadout holds, or you wear) up to the level
## the order asks for, the least tempered first, at most four a go.
func temper_for_order(ad: Dictionary) -> Array:
	var out := []
	var want := int(ad.get("temper", 0))
	if want <= 0 or eightball.is_empty() or not craft_kind_on("temper"):
		return out
	var plan := plan_for_ad(ad)
	for n in 4:
		var best := {}
		for slot in plan["eq"]:
			var it := find_item(int(plan["eq"][slot]))
			if not it.is_empty() and ad_wants(it, ad, false) and temper_level(it) < want and can_temper(it) and _eb_affords(temper_cost(it), _eb_floor()) \
					and (best.is_empty() or temper_level(it) < temper_level(best)):
				best = it
		if best.is_empty() or not temper(int(best["uid"])):
			break
		out.append(item_name(best))
	if not out.is_empty():
		_note("EIGHTBALL", "tempered for %s: %s" % [ad["product"], ", ".join(PackedStringArray(out))])
		eightball["tempered"] = int(eightball.get("tempered", 0)) + out.size()
	return out


# ----------------------------------------------------------------------- v0.8.3: obsolete order parts
## Every order wants parts for jobs: a slot's lane, a set piece in a slot, its keystone, its exotic.
## For each job the 8-Ball keeps the best parts you have (one per order that needs the job) and the
## rest are obsolete: worse copies of a job already
## covered. Obsolete parts it locked are let go (and scrapped, with SCRAP WHAT NO ORDER WANTS on).
var _keep_key := ""
var _keep_bulk := 0                      # v0.9.84: a haul is coming home: the list is kept up part by part
var _keep_run := 0                       # the run the list was worked out for
var keep_builds := 0                     # how many times the list has been worked out (for the tests)
var _keep := {}                          # {"uids": {uid: true}, "roles": {role: {"need": n, "ranks": [rank...] best first}}}


func _order_role(it: Dictionary, ad: Dictionary) -> String:
	var base := String(it.get("base", ""))
	var pd := ItemDB.part_def(base)
	if pd.has("keystone"):
		return "key:" + String(pd["keystone"])
	if base.begins_with("exo_"):
		return "exo:" + base
	var slot := item_slot(it)
	if (ad.get("mut", []) as Array).has(String(it.get("behavior", ""))) and String(it.get("behavior", "")) != "":
		return "mut:%s:%s" % [it["behavior"], slot]      # v0.9.2: the best part with a mutation it seeks is kept too
	if BuildAds.set_need(ad, item_set(it)) > 0:
		return "set:%s:%s:%s" % [item_set(it), slot, String(ad["lanes"].get(slot, ""))]
	return "lane:%s:%s" % [slot, String(ad["lanes"].get(slot, ""))]


## Bigger is better: on the ad's lane, tier, quality, temper, then the newer part.
func _order_rank(it: Dictionary, ad: Dictionary) -> int:
	var slot := item_slot(it)
	var lane := String(ad["lanes"].get(slot, ""))
	var on_lane := 1 if item_lane(it) == lane else 0
	# v0.9.38: a set piece ranks by tier before lane (a lane can be re-forged, a tier can't be raised). Lane
	# first, a piece crafted at the top tier ranked below an older copy already on the lane, was let go
	# and scrapped, and was crafted again the next run (six Grease Guns in eight runs of a soak).
	var meets := 1 if part_meets(it, ad, slot) else 0        # v0.9.47: what the order asks of the slot, above quality
	if BuildAds.set_need(ad, item_set(it)) > 0:
		return (((item_tier(it) * 10 + on_lane) * 10 + meets) * 10 + int(it.get("quality", 0))) * 100 + temper_level(it)
	return (((on_lane * 10 + item_tier(it)) * 10 + meets) * 10 + int(it.get("quality", 0))) * 100 + temper_level(it)


func _order_keep() -> Dictionary:
	# stash or the orders change size.
	# v0.9.84: every dropped part made it stale (the key held next_uid, and a drop is a new uid), so with six
	# builds on the list and 1,000 parts in the stash each drop cost 54 ms: an elite's 2,500 parts froze the
	# game for a minute. In a run the stash does not change, so the list is worked out once a run (and again
	# if the stash or the list changes size: a cat home). While a haul comes home it is kept up part by part
	# (_keep_add), not worked out again for every part kept.
	if _keep_bulk > 0 and not _keep.is_empty():
		return _keep
	var key := ("run|%d|%d|%d" % [_keep_run, stash.size(), orders().size()]) if in_run \
			else ("%d|%d|%d|%d" % [Engine.get_process_frames(), stash.size(), next_uid, orders().size()])
	if key == _keep_key:
		return _keep
	keep_builds += 1
	var need := {}
	var owners := {}                     # role -> {ad id: true}: the builds with a part for that job
	var cands := {}                      # role -> {uid: rank}
	for o in orders():
		var ad := BuildAds.get_ad(String(o.get("ad", "")))
		if ad.is_empty():
			continue
		var mine := {}
		for it in stash:
			if not ad_wants(it, ad, false):
				continue
			var r := _order_role(it, ad)
			if not mine.has(r):
				mine[r] = true
				need[r] = int(need.get(r, 0)) + 1
				if not owners.has(r):
					owners[r] = {}
				owners[r][String(ad["id"])] = true
			if not cands.has(r):
				cands[r] = {}
			cands[r][int(it["uid"])] = maxi(int(cands[r].get(int(it["uid"]), 0)), _order_rank(it, ad))
	var uids := {}
	var roles := {}
	for r in cands:
		var ids: Array = cands[r].keys()
		ids.sort_custom(func(a, b): return cands[r][a] > cands[r][b] or (cands[r][a] == cands[r][b] and a > b))
		var n := int(need[r])
		for i in mini(n, ids.size()):
			uids[ids[i]] = true
		roles[r] = {"need": n, "ranks": ids.map(func(u): return cands[r][u]), "ads": owners.get(r, {})}
	var have := {}
	for it in stash:
		have[int(it["uid"])] = true
	_keep = {"uids": uids, "roles": roles, "have": have}
	_keep_key = key
	return _keep


## v0.9.84: a part has just gone into the stash while a haul comes home (_keep_bulk): its jobs' lists take
## it in, so the next part of the haul is judged against it without working the whole list out again.
func _keep_add(it: Dictionary) -> void:
	if _keep.is_empty():
		return
	var uid := int(it.get("uid", 0))
	_keep["have"][uid] = true
	var mine := {}                       # role -> its best rank for any build
	for o in orders():
		var ad := BuildAds.get_ad(String(o.get("ad", "")))
		if ad.is_empty() or not ad_wants(it, ad, false):
			continue
		var r := _order_role(it, ad)
		mine[r] = maxi(int(mine.get(r, 0)), _order_rank(it, ad))
		if not _keep["roles"].has(r):
			_keep["roles"][r] = {"need": 0, "ranks": [], "ads": {}}
		var role: Dictionary = _keep["roles"][r]
		if not role["ads"].has(String(ad["id"])):
			role["ads"][String(ad["id"])] = true
			role["need"] = int(role["need"]) + 1
	for r in mine:
		var ranks: Array = _keep["roles"][r]["ranks"]
		var at := 0
		while at < ranks.size() and int(ranks[at]) >= int(mine[r]):
			at += 1
		ranks.insert(at, int(mine[r]))
		if at < int(_keep["roles"][r]["need"]):
			_keep["uids"][uid] = true


func _keep_bulk_begin() -> void:
	if _keep_bulk == 0:
		_keep_key = ""                   # (from the stash as it stands now)
		_order_keep()
	_keep_bulk += 1


func _keep_bulk_end() -> void:
	_keep_bulk = maxi(0, _keep_bulk - 1)
	if _keep_bulk == 0:
		_keep_key = ""                   # (worked out afresh the next time it is asked)


## Whether a part an order wants is a worse copy of a job the orders already have covered. A part
## you wear (or a cat wears) never is; a new one (not in the stash yet) is judged against what's there.
func order_obsolete(it: Dictionary) -> bool:
	var uid := int(it.get("uid", 0))
	if is_equipped(uid) or crew_wears(uid):
		return false
	var k := _order_keep()
	if not k["have"].has(uid):
		for o in orders():
			var ad := BuildAds.get_ad(String(o.get("ad", "")))
			if ad.is_empty() or not ad_wants(it, ad, false):
				continue
			var role: Dictionary = k["roles"].get(_order_role(it, ad), {})
			var ranks: Array = role.get("ranks", [])
			if ranks.size() < int(role.get("need", 1)) or _order_rank(it, ad) > int(ranks[int(role.get("need", 1)) - 1]):
				return false
		return true
	return not k["uids"].has(uid)


func _eb_lock(it: Dictionary) -> void:
	it["locked"] = true
	it["eb_lock"] = true


## Let go of the 8-Ball's locks on parts no order needs any more (obsolete, or their order is gone).
## Returns the uids.
func release_order_locks() -> Array:
	var freed := []
	for it in stash:
		if not bool(it.get("eb_lock", false)):
			continue
		var uid := int(it["uid"])
		if is_equipped(uid) or crew_wears(uid) or any_order_wants(it, false):
			continue
		it.erase("locked")
		it.erase("eb_lock")
		freed.append(uid)
	if freed.is_empty():
		return freed
	# v0.9.89: nothing is scrapped for you any more (the loot filter decided that): a part let go stays in the
	# stash, unlocked, for SCRAP SHOWN.
	_note("LOCK", "the 8-Ball let go of %d part(s) no order needs any more" % freed.size())
	return freed


## Parts locked before v0.8.3 don't say who locked them. These are the locked ones no order uses now
## (not worn, not on a cat, not in a saved loadout, not keystones or exotics): the 8-Ball tab's
## UNLOCK button frees them after asking.
func old_order_locks() -> Array:
	return stash.filter(func(it):
		var uid := int(it["uid"])
		return is_locked(it) and not bool(it.get("eb_lock", false)) and not is_equipped(uid) and not crew_wears(uid) \
			and not in_loadout(uid) and not ItemDB.part_def(it.get("base", "")).has("keystone") and not is_exotic(it) \
			and not any_order_wants(it, false))


func unlock_old_order_locks() -> int:
	var l := old_order_locks()
	for it in l:
		it.erase("locked")
	if not l.is_empty():
		_note("LOCK", "unlocked %d locked part(s) no order uses" % l.size())
		_commit()
	return l.size()


## Put the order's best on its recipient (a cat only while it's home). Returns what went on.
func equip_order(o: Dictionary, only_uids: Array = []) -> Array:
	var ad := BuildAds.get_ad(String(o.get("ad", "")))
	if ad.is_empty():
		return []
	var fid := int(o["for"])
	if fid > 0:
		var e := find_crew(fid)
		if e.is_empty() or crew_away(e):
			return []
	var why := "the 8-Ball's order (%s for %s)" % [ad["product"], order_for_name(fid).to_lower()]
	var on = _owner_call(fid, func(): return _apply_plan(plan_for_ad(ad), why, only_uids))
	return on if on is Array else []


## v0.9.38: an order is judged on the best kit you own for it (what EQUIP BEST would put on), worn or
## not: the 8-Ball no longer has to dress you to finish one. Reads only; the kit is swapped back.
var _plan_kit_depth := 0


func _on_plan_kit(ad: Dictionary, cb: Callable) -> Variant:
	if _plan_kit_depth > 0 or ad.is_empty():
		return cb.call()
	var plan := plan_for_ad(ad)
	var eq0 := equipped
	var tk0 := tanks
	_plan_kit_depth += 1
	equipped = (plan["eq"] as Dictionary).duplicate()
	tanks = (plan["tanks"] as Array).duplicate(true)
	var out = cb.call()
	equipped = eq0
	tanks = tk0
	_plan_kit_depth -= 1
	return out


## Whether the order's best kit is its whole ad (v0.9.38: owned, not necessarily worn).
func order_matched(o: Dictionary) -> bool:
	var ad := BuildAds.get_ad(String(o.get("ad", "")))
	if ad.is_empty():
		return false
	return bool(_owner_call(int(o["for"]), func(): return _on_plan_kit(ad, func(): return ad_matched(ad))))


## What the order's recipient still lacks for its ad.
func order_missing(o: Dictionary) -> Array:
	var ad := BuildAds.get_ad(String(o.get("ad", "")))
	if ad.is_empty():
		return []
	var m = _owner_call(int(o["for"]), func(): return _on_plan_kit(ad, func(): return ad_match_missing(ad)))
	return m if m is Array else []


## The order's next farming step for its recipient (ad_next_step).
func order_next_step(o: Dictionary) -> Dictionary:
	var ad := BuildAds.get_ad(String(o.get("ad", "")))
	if ad.is_empty():
		return {}
	var st = _owner_call(int(o["for"]), func(): return ad_next_step(ad))
	return st if st is Dictionary else {}


## Orders whose recipient wears the ad (v0.8.4: with a TOP TIER budget, every part at your top tier)
## leave their list. Returns the products done.
func _check_orders() -> Array:
	var done := []
	for which in goal_lists():
		var lst := goal_list(which)
		for o in lst.duplicate():
			if goal_kind(o) == "gear" and goal_done(o):
				done.append("%s for %s" % [BuildAds.get_ad(String(o["ad"]))["product"], order_for_name(int(o["for"])).to_lower()])
				eightball["matched"] = int(eightball.get("matched", 0)) + 1
				_order_loadout_left(o, true)            # v0.8.8: the finished kit stays, as a plain loadout
				lst.remove_at(_index_same(lst, o))
	if not done.is_empty():
		_note("EIGHTBALL", "matched: %s" % ", ".join(PackedStringArray(done)))
	return done


## v0.8.2: older 8-Balls kept the 8-Ball's order and queue and the crew's apart. The 8-Ball's become
## orders for you, the crew's orders for the first cat on the crew (or you, with no cats).
func _orders_from(raw: Dictionary) -> void:
	var l := []
	var seen := {}
	var add := func(id: String, f: int):
		if BuildAds.get_ad(id).is_empty() or (f > 0 and find_crew(f).is_empty()):
			return
		id = String(BuildAds.get_ad(id)["id"])            # (v0.9.24: a retired ad loads as its survivor)
		var k := "%s/%d" % [id, f]
		if seen.has(k):
			return
		seen[k] = true
		l.append({"ad": id, "for": f})
	var ro = raw.get("orders", null)
	var crew_l := []
	var cat_l := {}                               # v0.9.11: each cat's own list
	if ro is Array:
		# v0.8.4: two lists; each goal keeps its pause, failures, threat cut and budget (v0.9.11: and a list
		# for every cat)
		var lists := [[ro, l], [raw.get("crew_goals", []) if raw.get("crew_goals", []) is Array else [], crew_l]]
		var rc = raw.get("cat_goals", {})
		if rc is Dictionary:
			for k in rc:
				var cid := int(k)
				if (cid != 0 and find_crew(cid).is_empty()) or not rc[k] is Array:
					continue
				cat_l[str(cid)] = []
				lists.append([rc[k], cat_l[str(cid)]])
		for pair in lists:
			for o in pair[0]:
				if not o is Dictionary:
					continue
				if goal_kind(o) != "gear":
					var g := _sanitize_goal(o)
					if not g.is_empty() and not (pair[1] != l and not crew_can(goal_kind(g))):
						pair[1].append(g)
					continue
				var before := l.size()
				add.call(String(o.get("ad", "")), int(o.get("for", 0)))
				if l.size() > before:
					var g: Dictionary = l.pop_back()
					_goal_common(o, g)
					pair[1].append(g)
	else:
		add.call(String(raw.get("ad", "")), 0)
		for q in (raw.get("queue", []) if raw.get("queue", []) is Array else []):
			add.call(String(q), 0)
		add.call(String(raw.get("crew_ad", "")), 0)             # v0.9.29: the crew's orders are yours (cats wear no parts)
		for q in (raw.get("crew_queue", []) if raw.get("crew_queue", []) is Array else []):
			add.call(String(q), 0)
	# an older 8-Ball (one list) with CREW FARMS on: the cats' orders become the crew's
	if not raw.has("crew_goals") and not raw.has("cat_goals") and bool(raw.get("crew_farm", false)):
		for g in l.duplicate():
			if goal_kind(g) == "gear" and int(g["for"]) > 0:
				l.erase(g)
				crew_l.append(g)
	eightball["orders"] = l
	# v0.9.11: the one crew list of v0.8.4 to v0.9.10 splits up: a cat's order goes on its own list, and
	# every other goal on every cat's (they all worked it); with no cats yet, list 0 holds them
	var ids := crew.map(func(e): return int(e["id"]))
	for g in crew_l:
		if goal_kind(g) == "gear":
			var f := int(g["for"])
			var k := str(f) if ids.has(f) else (str(ids[0]) if not ids.is_empty() else "0")
			if not cat_l.has(k):
				cat_l[k] = []
			cat_l[k].append(g)
		else:
			for id in (ids if not ids.is_empty() else [0]):
				if not cat_l.has(str(id)):
					cat_l[str(id)] = []
				cat_l[str(id)].append(g.duplicate(true))
	# v0.12.1: cat kit orders live on the main 8-Ball list ("eb") alongside your own orders, keeping their recipient `for`
	for k in cat_l:
		var keep := []
		for g in cat_l[k]:
			if goal_kind(g) == "gear":
				var gfor := int(g.get("for", int(k)))
				if gfor > 0 and find_crew(gfor).is_empty():
					continue
				g["for"] = maxi(0, gfor)
				if not l.any(func(x): return goal_kind(x) == "gear" and String(x["ad"]) == String(g["ad"]) and int(x.get("for", 0)) == int(g["for"])):
					l.append(g)
			else:
				keep.append(g)
		cat_l[k] = keep
	# v0.9.51: one list for the whole crew. A goal from a cat's own list is pinned to that cat; the same
	# goal on several cats' lists is one goal any cat works.
	var crew_one := []
	var one_of := {}
	for k in cat_l:
		for g in cat_l[k]:
			var gk := _goal_key(g)
			if one_of.has(gk):
				if int((one_of[gk] as Dictionary).get("pin", 0)) != (int(k) if not g.has("pin") else int(g["pin"])):
					(one_of[gk] as Dictionary).erase("pin")
				continue
			if int(k) != 0 and not g.has("pin") and crew.size() > 1:
				g["pin"] = int(k)
			if g.has("pin") and find_crew(int(g["pin"])).is_empty():
				g.erase("pin")
			one_of[gk] = g
			crew_one.append(g)
	cat_l = {"0": crew_one}
	eightball.erase("crew_goals")
	eightball["cat_goals"] = cat_l
	for k in ["ad", "queue", "crew_ad", "crew_queue", "crew_done"]:
		eightball.erase(k)
	_my_build_from_save()
	if bool(eightball.get("idle_exo_all", false)):     # v0.9.18: the old EXOTIC BLUEPRINTS idle, as a goal
		eightball.erase("idle_exo_all")
		if _index_same(eightball["orders"], {"kind": "exo_all"}) < 0 and not goal_done({"kind": "exo_all"}):
			eightball["orders"].append(_sanitize_goal({"kind": "exo_all"}))


## Stash parts no order wants that mass scrap may take (not worn, locked, on a cat, in a loadout,
## a keystone or an exotic).
var _unwanted_cache := {"key": "", "out": []}


## Every part someone wears (you or a cat) or a saved loadout holds: uid -> true.
func _held_uids() -> Dictionary:
	var out := {}
	var kits := [{"equipped": equipped, "tanks": tanks}]
	for e in crew:
		kits.append(e)
	for k in kits:
		for v in (k["equipped"] as Dictionary).values():
			out[int(v)] = true
	for l in loadouts:
		for v in (l["parts"] as Dictionary).values():
			out[int(v)] = true
	out.erase(0)
	return out


# ======================================================================= v0.8.4: automation goals
## Two goal lists, each worked top first: the 8-Ball's (its Shoggoth runs) and the crew's (the
## cats' trips, with CREW FARMS on). Gear goals are the orders ({ad, for}); the rest name their kind:
##   rep {fac, level}        a faction's reputation level ("" = every open faction), fought for on its
##                           turf (a locked turf is opened first)
##   favor {fac, amount}     favor (for exotic blueprints), the same way
##   unlock {dest}           open a map ("" = every map): the reputation, threat or truck engine it needs
##   mats {mat, amount}      Scrap, Bits or Chemicals, at the open map that yields most of it
##   exo {exo, count}        an exotic part: the blueprint (reputation and favor), its material (at the
##                           material's home, past the drop threat), then the craft
##   bp {exo}                just an exotic's blueprint
##   contract {fac, count}   faction contracts ("" = every faction that deals; count 0 = keep going):
##                           the cut and the ingredient farmed, the chef sauces for that faction, the
##                           8-Ball delivers
##   threat {threat, dest}   a best threat ("" = anywhere; not for the crew: their trips don't count)
##   cash {amount}           Energy Sprinkles: meat from the deepest place the kit holds
## Each goal has a budget: until it's done (the default), a number of runs (trips for the crew), a
## number of minutes of runs (or trips), or, for gear, until every part it wears is at your top tier.
## The top goal that isn't done, paused or blocked gets the runs. A goal that can't move right now is
## skipped with its reason. Two runs in a row that didn't move a goal pause it for
## Balance.GOAL_PAUSE seconds (or until the kit's power is up Balance.GOAL_RESUME_POWER); two deaths
## in a row lower its threat by 1 (start and truck), until the kit's power is up the same way.
## With nothing to work, the 8-Ball does what WHEN THE LIST IS EMPTY says (the lowest reputation,
## a missing exotic blueprint, or stop), and the crew what its own setting says.
const GOAL_KINDS := ["gear", "rep", "favor", "unlock", "still", "mats", "exomat", "shards", "exo", "exo_all", "bp", "contract", "threat", "cash", "farm", "key"]     # v0.9.48: + farm, key (v0.9.89: A PART HUNT went with part drops; a save's hunt is dropped on load)
const GOAL_KIND_NAMES := {"rep": "Reputation", "favor": "Favor", "unlock": "Open a map", "still": "A new fuel's still", "mats": "Materials",
	"exomat": "Exotic materials", "shards": "Blueprint Shards", "exo": "An exotic part", "exo_all": "One of every exotic",
	"bp": "An exotic blueprint", "contract": "Contracts", "threat": "Best threat", "cash": "Energy Sprinkles",
	"farm": "Farm a map", "key": "A keystone"}
const GOAL_LISTS := ["eb", "crew"]     # (v0.8.4 names; v0.9.11: goal_lists() has the 8-Ball's and each cat's)
const CUT_MUTANT := {"drumettes": "skitter", "shank": "shambler", "belly": "glowbag", "ribs": "scrapper", "brisket": "hulk"}
const START_MODES := ["dial", "comfort", "push"]
## v0.9.18: one idle for the 8-Ball and the crew: HELP EACH OTHER (the 8-Ball farms the crew's unmet
## orders, a cat works the 8-Ball's goal; with nothing to help, the lowest reputation) or STOP / STAY HOME.
## Reputation and blueprints are goals you add. (Old saves: rep / exo_bp / crew / follow all become help.)
const IDLE_MODES := ["help", "stop"]
const CREW_IDLE_MODES := ["help", "stop"]


static func _idle_from_save(v: String) -> String:
	return "stop" if v == "stop" else "help"
## The budgets a goal's BUDGET button goes round: [type, n].
const BUDGETS := [["done", 0], ["runs", 5], ["runs", 10], ["runs", 25], ["minutes", 15], ["minutes", 30], ["minutes", 60], ["minutes", 120], ["top", 0]]
const AUTO_LOG_MAX := 200             # v0.9.38: was 40 (the Overseer's lines pushed the 8-Ball's out)
var _run_goal := {}                      # the goal this 8-Ball run works (and its leaf step)
var _run_leaf := {}
var _run_snap := 0.0                     # what the leaf stood at when the run left
var _eb_start := -1                      # the start threat the 8-Ball picked for this run (-1 = none)
var _eb_hold := false                    # v0.9.76: that start gives way to where the build lasts (not an instruction's own number)
var _eb_truck := -1.0                    # v0.8.6: a threat goal's truck call (-1 = the truck setting)
var _eb_adj := 0                         # threat levels this run is lowered by after deaths
var _eb_run := false                     # this run was started by the 8-Ball
var _stash_warned := false
var _goals_t := 0.0


func _sanitize_goal(raw) -> Dictionary:
	if not raw is Dictionary:
		return {}
	var k := goal_kind(raw)
	if not GOAL_KINDS.has(k):                    # (a kind that is gone: a save's part hunt is dropped)
		return {}
	var g := {"kind": k}
	match k:
		"rep":
			var f := String(raw.get("fac", ""))
			if f != "" and not WorldDB.FACTIONS.has(f):
				return {}
			g["fac"] = f
			g["level"] = clampi(int(raw.get("level", 1)), 1, Balance.REP_LEVELS.size())
		"favor":
			if not WorldDB.FACTIONS.has(String(raw.get("fac", ""))):
				return {}
			g["fac"] = String(raw["fac"])
			g["amount"] = maxi(1, int(raw.get("amount", 100)))
		"unlock":
			var d := String(raw.get("dest", ""))
			if d != "" and not WorldDB.DESTINATIONS.has(d):
				return {}
			g["dest"] = d
		"mats":
			if not WorldDB.MATERIALS.has(String(raw.get("mat", ""))):
				return {}
			g["mat"] = String(raw["mat"])
			g["amount"] = maxi(1, int(raw.get("amount", 1000)))
		"exomat":                                 # v0.9.6: stockpile one exotic material
			if not ExoticDB.MATERIALS.has(String(raw.get("mat", ""))):
				return {}
			g["mat"] = String(raw["mat"])
			g["amount"] = maxi(1, int(raw.get("amount", 50)))
		"shards":                                 # v0.9.6
			g["amount"] = maxi(1, int(raw.get("amount", 100)))
		"still":                                  # v0.9.6: a fuel's still blueprint, then the still
			var f := String(raw.get("fuel", ""))
			if not FuelDB.FUELS.has(f) or (FuelDB.FUELS[f].get("blueprint", {}) as Dictionary).is_empty():
				return {}
			g["fuel"] = f
		"exo", "bp":
			var gx := ExoticDB.current_id(String(raw.get("exo", "")))     # v0.9.9: a retired rank's goal is its exotic's
			if gx == "":
				return {}
			g["exo"] = gx
			if k == "exo":
				g["count"] = clampi(int(raw.get("count", 1)), 1, 9)
		"contract":
			var f := String(raw.get("fac", ""))
			if f != "" and not WorldDB.FACTIONS.has(f):
				return {}
			g["fac"] = f
			g["count"] = maxi(0, int(raw.get("count", 0)))
			g["done"] = maxi(0, int(raw.get("done", 0)))
		"threat":
			var d := String(raw.get("dest", ""))
			if d != "" and not WorldDB.DESTINATIONS.has(d):
				return {}
			g["threat"] = clampi(int(raw.get("threat", 1)), 1, 99)
			g["dest"] = d
		"cash":
			g["amount"] = maxi(1, int(raw.get("amount", 100000)))
		"exo_all":                           # v0.9.18: one of every exotic, start to finish, the nearest first
			pass
		"farm":                              # v0.9.48: fight at a map, as told, until its budget is spent
			if not WorldDB.DESTINATIONS.has(String(raw.get("dest", ""))):
				return {}
			g["dest"] = String(raw["dest"])
			var hd := String(raw.get("dest", ""))
			g["dest"] = hd if WorldDB.DESTINATIONS.has(hd) else ""
		"key":                               # v0.9.48: a named keystone
			if not ItemDB.KEYSTONES.has(String(raw.get("key", ""))):
				return {}
			g["key"] = String(raw["key"])
		_:
			return {}
	_goal_common(raw, g)
	return g


## The fields every goal may carry: its pause, failures, deaths and threat cut, and its budget.
func _goal_common(raw: Dictionary, g: Dictionary) -> void:
	for key in ["paused_until", "paused_power", "adj_power", "spent_secs"]:
		if raw.has(key):
			g[key] = float(raw[key])
	for key in ["fails", "deaths", "adj", "spent_runs"]:
		if raw.has(key) and int(raw[key]) > 0:
			g[key] = int(raw[key])
	if bool(raw.get("hold", false)):
		g["hold"] = true
	if bool(raw.get("loadout_off", false)):      # v0.8.8
		g["loadout_off"] = true
	if int(raw.get("pin", 0)) > 0:               # v0.9.51: a crew goal pinned to one cat
		g["pin"] = int(raw["pin"])
	if bool(raw.get("keep", false)):             # v0.9.47: KEEP IMPROVING (an order that stays on the list when met)
		g["keep"] = true
	# v0.9.48: an instruction's own settings, its weight in the turn, and its "only when" conditions
	var st := _sanitize_goal_set(raw.get("set", {}))
	if not st.is_empty():
		g["set"] = st
	if int(raw.get("weight", 1)) > 1:
		g["weight"] = clampi(int(raw["weight"]), 2, 5)
	var wh := _sanitize_goal_when(raw.get("when", []))
	if not wh.is_empty():
		g["when"] = wh
	for key in ["cash_cap", "cash_spent"]:       # v0.9.47: an order's budget
		if int(raw.get(key, 0)) > 0:
			g[key] = int(raw[key])
	if raw.has("why_paused"):
		g["why_paused"] = String(raw["why_paused"])
	var b := String(raw.get("budget", "done"))
	if b in ["runs", "minutes"] and int(raw.get("budget_n", 0)) > 0:
		g["budget"] = b
		g["budget_n"] = int(raw["budget_n"])
	elif b == "top" and goal_kind(g) == "gear":
		g["budget"] = "top"


## The same job for the same thing (a new target replaces the old one).
func _goal_key(g: Dictionary) -> String:
	match goal_kind(g):
		"gear": return "gear:%s:%d" % [g.get("ad", ""), int(g.get("for", 0))]
		"rep", "favor", "contract": return "%s:%s" % [goal_kind(g), g.get("fac", "")]
		"unlock", "threat": return "%s:%s" % [goal_kind(g), g.get("dest", "")]
		"mats": return "mats:" + String(g.get("mat", ""))
		"exomat": return "exomat:" + String(g.get("mat", ""))
		"shards": return "shards"
		"still": return "still:" + String(g.get("fuel", ""))
		"exo", "bp": return "%s:%s" % [goal_kind(g), g.get("exo", "")]
		"exo_all": return "exo_all"
		"cash": return "cash"
		"farm": return "farm:" + String(g.get("dest", ""))
		"key": return "key:" + String(g.get("key", ""))
	return ""


static func _index_same(list: Array, g) -> int:
	for i in list.size():
		if is_same(list[i], g):
			return i
	return -1


## Whether the crew can work a kind of goal (their trips don't count toward your best threat).
static func crew_can(kind: String) -> bool:
	return not kind in ["threat", "still", "gear", "farm", "key"]          # (v0.9.6: a still blueprint comes from your own run; v0.9.29: cats wear no parts, so no builds)


## Add a goal at the bottom of a list ("eb" or "crew"; hiring the 8-Ball, free, if needed). The same
## job again takes the new target instead. Gear goals come from order_ad().
func add_goal(raw: Dictionary, which := "eb") -> bool:
	if is_cat_list(which) and list_cat(which) > 0:       # v0.9.51: a goal for one cat is on the crew's list, pinned to it
		raw = raw.duplicate()
		raw["pin"] = list_cat(which)
		which = "cat:0"
	var g := _sanitize_goal(raw)
	if g.is_empty() or (is_cat_list(which) and not crew_can(goal_kind(g))):
		return false
	if eightball.is_empty():
		hire_eightball()
	_eightball_defaults()
	var list := goal_list(which)
	for o in list:
		if _goal_key(o) == _goal_key(g):
			for key in ["paused_until", "paused_power", "hold", "why_paused", "fails", "deaths", "adj", "adj_power", "spent_runs", "spent_secs"]:
				o.erase(key)
			for key in g:
				o[key] = g[key]
			_note("EIGHTBALL", "%s goal updated: %s" % [list_name(which), goal_label(o)])
			_commit()
			return true
	list.append(g)
	_note("EIGHTBALL", "%s goal added: %s (number %d)" % [list_name(which), goal_label(g), list.size()])
	notify.emit("%s goal %d: %s" % [list_name(which).capitalize(), list.size(), goal_label(g)], UITheme.ACCENT)
	_commit()
	return true


## v0.9.11: "the 8-Ball's", or the cat's: "Tabby's".
func list_name(which: String) -> String:
	if not is_cat_list(which):
		return "the 8-Ball's"
	var e := find_crew(list_cat(which))
	return ("%s's" % String(e["name"])) if not e.is_empty() else "the crew's"


func remove_goal_at(i: int, which := "eb") -> void:
	var st := goal_list(which)
	if i < 0 or i >= st.size():
		return
	var g: Dictionary = st[i]
	_note("EIGHTBALL", "%s goal removed: %s" % [list_name(which), goal_label(g)])
	st.remove_at(i)
	if goal_kind(g) == "gear":
		_order_loadout_left(g, false)          # v0.9.38: as CANCEL ORDER does (X left it behind, marked as matched)
		if not is_cat_list(which) and int(g.get("for", 0)) == 0 and String(eightball.get("wear", "")) == String(g.get("ad", "")):
			var next_id := ""
			for o in st:
				if goal_kind(o) == "gear" and int(o.get("for", 0)) == 0 and not goal_paused(o):
					next_id = String(o.get("ad", ""))
					break
			eightball["wear"] = next_id
			eightball["done_told"] = ""
			if next_id != "":
				_mark_build_since(next_id)
				equip_mode = "build:" + next_id
				_note("EIGHTBALL", "MY BUILD: %s" % String(BuildAds.get_ad(next_id).get("product", next_id)))
				hands_dress()
			elif equip_mode.begins_with("build:"):
				equip_mode = "order"
		release_order_locks()
	_commit()


## Move a goal up (-1) or down (+1) its list.
func move_goal_at(i: int, step: int, which := "eb") -> void:
	var st := goal_list(which)
	var j := i + step
	if i < 0 or j < 0 or i >= st.size() or j >= st.size():
		return
	var g = st[i]
	st[i] = st[j]
	st[j] = g
	_note("EIGHTBALL", "%s goals: %s" % [list_name(which), ", ".join(PackedStringArray(st.map(func(x): return goal_label(x))))])
	_commit()


## Hand a goal to the next list (at its bottom): the 8-Ball's, then each cat's in turn (v0.9.11), skipping
## the cats for a goal they can't work (a threat goal, a still blueprint).
func swap_goal_list(i: int, which := "eb") -> bool:
	var st := goal_list(which)
	if i < 0 or i >= st.size():
		return false
	var g: Dictionary = st[i]
	var lists := goal_lists()
	if which == "crew":
		which = "cat:%d" % list_cat(which)
	var at := lists.find(which)
	var other := ""
	for k in range(1, lists.size()):
		var cand: String = lists[(at + k) % lists.size()]
		if is_cat_list(cand) and (not crew_can(goal_kind(g)) or (list_cat(cand) > 0 and find_crew(list_cat(cand)).is_empty())):
			continue
		var gk := _goal_key(g)
		if goal_list(cand).any(func(x): return _goal_key(x) == gk):
			continue                              # v0.9.38: that list has this goal already
		other = cand
		break
	if other == "" or other == which:
		return false
	st.remove_at(i)
	for key in ["fails", "deaths", "adj", "adj_power"]:
		g.erase(key)
	if goal_kind(g) == "gear":                 # v0.9.17: a build on a cat's list is that cat's (FOR: and <> were one move)
		_order_loadout_left(g, false)
		g["for"] = list_cat(other) if is_cat_list(other) else 0
	goal_list(other).append(g)
	_note("EIGHTBALL", "goal moved to %s list: %s" % [list_name(other), goal_label(g)])
	_commit()
	return true


## Pause a goal by hand (on), or bring a paused one back (off: a pause after failures ends too, and
## so does a threat cut after deaths).
func hold_goal_at(i: int, on: bool, which := "eb") -> void:
	var st := goal_list(which)
	if i < 0 or i >= st.size():
		return
	var g: Dictionary = st[i]
	if on:
		g["hold"] = true
	else:
		for key in ["hold", "paused_until", "paused_power", "why_paused", "fails", "deaths", "adj", "adj_power"]:
			g.erase(key)
	_note("EIGHTBALL", "goal %s: %s" % ["paused" if on else "resumed", goal_label(g)])
	_commit()


## Give a goal a budget: "done" (until it's done), "runs" n, "minutes" n, or "top" (gear: until every
## part is at your top tier). What it has spent starts again from nothing.
func set_goal_budget(i: int, which: String, budget: String, n := 0) -> void:
	var st := goal_list(which)
	if i < 0 or i >= st.size():
		return
	var g: Dictionary = st[i]
	for key in ["budget", "budget_n", "spent_runs", "spent_secs"]:
		g.erase(key)
	if budget in ["runs", "minutes"] and n > 0:
		g["budget"] = budget
		g["budget_n"] = n
	elif budget == "top" and goal_kind(g) == "gear":
		g["budget"] = "top"
	_note("EIGHTBALL", "goal budget: %s, %s" % [goal_label(g), goal_budget_text(g)])
	_commit()


## The next budget on the BUDGET button (top tier only for gear goals).
func cycle_goal_budget(i: int, which := "eb") -> void:
	var st := goal_list(which)
	if i < 0 or i >= st.size():
		return
	var g: Dictionary = st[i]
	var at := 0
	for k in BUDGETS.size():
		if String(BUDGETS[k][0]) == String(g.get("budget", "done")) and int(BUDGETS[k][1]) == int(g.get("budget_n", 0)):
			at = k
	for step in BUDGETS.size():
		var b: Array = BUDGETS[(at + step + 1) % BUDGETS.size()]
		if String(b[0]) == "top" and goal_kind(g) != "gear":
			continue
		set_goal_budget(i, which, String(b[0]), int(b[1]))
		return


func goal_budget_text(g: Dictionary) -> String:
	match String(g.get("budget", "done")):
		"runs":
			return "%d of %d runs" % [int(g.get("spent_runs", 0)), int(g["budget_n"])]
		"minutes":
			return "%d of %d minutes" % [int(float(g.get("spent_secs", 0.0)) / 60.0), int(g["budget_n"])]
		"top":
			return "until every part is T%d" % order_tier()
	return "until it's done"


## Whether the goal's budget of runs or minutes is used up.
func goal_budget_spent(g: Dictionary) -> bool:
	match String(g.get("budget", "done")):
		"runs":
			return int(g.get("spent_runs", 0)) >= int(g.get("budget_n", 0))
		"minutes":
			return float(g.get("spent_secs", 0.0)) >= float(g.get("budget_n", 0)) * 60.0
	return false


func goal_label(g: Dictionary) -> String:
	match goal_kind(g):
		"farm":
			return "farm %s" % WorldDB.DESTINATIONS[g["dest"]]["name"]
		"key":
			return "the %s keystone" % ItemDB.KEYSTONES[g["key"]]["name"]
		"gear":
			var ad := BuildAds.get_ad(String(g.get("ad", "")))
			return "%s for %s" % [ad.get("product", g.get("ad", "")), order_for_name(int(g.get("for", 0))).capitalize()]
		"rep":
			if String(g["fac"]) == "":
				return "every open faction to reputation level %d" % int(g["level"])
			return "%s to reputation level %d" % [WorldDB.FACTIONS[g["fac"]]["name"], int(g["level"])]
		"favor":
			return "%s favor with %s" % [UITheme.grouped(int(g["amount"])), WorldDB.FACTIONS[g["fac"]]["name"]]
		"unlock":
			return "open every map" if String(g["dest"]) == "" else "open %s" % WorldDB.DESTINATIONS[g["dest"]]["name"]
		"mats":
			return "%s %s" % [UITheme.grouped(int(g["amount"])), WorldDB.MATERIALS[g["mat"]]["name"]]
		"exomat":
			return "%s %s" % [UITheme.grouped(int(g["amount"])), ExoticDB.MATERIALS[g["mat"]]["name"]]
		"shards":
			return "%s Blueprint Shards" % UITheme.grouped(int(g["amount"]))
		"still":
			return "the %s still" % FuelDB.FUELS[g["fuel"]]["name"]
		"exo":
			var ex := ExoticDB.get_exotic(String(g["exo"]))
			return "the %s%s" % [ex.get("name", g["exo"]), (" x%d" % int(g["count"])) if int(g["count"]) > 1 else ""]
		"bp":
			return "the %s blueprint" % ExoticDB.get_exotic(String(g["exo"])).get("name", g["exo"])
		"exo_all":
			return "one of every exotic (%d of %d)" % [_exo_owned_ids().size(), ExoticDB.all_ids().size()]
		"contract":
			var who := "every faction's contracts" if String(g["fac"]) == "" else "%s contracts" % WorldDB.FACTIONS[g["fac"]]["name"]
			return "%s (%s)" % [who, ("%d of %d" % [int(g.get("done", 0)), int(g["count"])]) if int(g["count"]) > 0 else "keep going"]
		"threat":
			return "best threat %d%s" % [int(g["threat"]), "" if String(g["dest"]) == "" else " at %s" % WorldDB.DESTINATIONS[g["dest"]]["name"]]
		"cash":
			return "%s Energy Sprinkles" % UITheme.grouped(int(g["amount"]))
	return "?"


func _exo_owned(xid: String) -> int:
	var n := 0
	for it in stash:
		if String(it.get("base", "")) == xid:
			n += 1
	return n


## v0.9.18: the exotics you own at least one of (in the stash, on you or on a cat: every part is in the stash).
func _exo_owned_ids() -> Array:
	var have := {}
	for it in stash:
		var b := String(it.get("base", ""))
		if b.begins_with("exo_") and not ExoticDB.get_exotic(b).is_empty():
			have[b] = true
	return have.keys()


## v0.9.18: the fuels you and the crew have loaded (an exotic for one of them comes first).
func loaded_fuels() -> Array:
	var out := {}
	for t in tanks:
		if String(t.get("fuel", "")) != "":
			out[String(t["fuel"])] = true
	for e in crew:
		for t in e.get("tanks", []):
			if String(t.get("fuel", "")) != "":
				out[String(t["fuel"])] = true
	return out.keys()


## v0.9.18: how far an exotic is from crafted: the stages left (reputation, favor, blueprint, material,
## other materials, Sprinkles), with the material's missing share added so two at the same stage order.
func exotic_distance(xid: String) -> float:
	var ex := ExoticDB.get_exotic(xid)
	if ex.is_empty():
		return INF
	var fac := String(ex["faction"])
	var d := 0.0
	if not exotic_blueprints.has(xid):
		d += 1.0
		var lvl := int(ExoticDB.RANK_LEVEL[int(ex["rank"])])
		if Market.rep_level(fac) < lvl:
			d += 2.0 + float(lvl - Market.rep_level(fac))
		if float(favor.get(fac, 0.0)) < float(exotic_favor_cost(xid)):
			d += 1.0 + clampf(1.0 - float(favor.get(fac, 0.0)) / float(maxi(1, exotic_favor_cost(xid))), 0.0, 1.0)
	var cost := exotic_cost(xid)
	var mat := String(ex["material"])
	var need := int(cost.get(mat, 0))
	if int(exo_mats.get(mat, 0)) < need:
		d += 1.0 + clampf(1.0 - float(exo_mats.get(mat, 0)) / float(maxi(1, need)), 0.0, 1.0)
	for en in cost_needs(cost):
		d += 1.0 + clampf(float(en["short"]) / float(maxi(1, int(en["need"]))), 0.0, 1.0)
	for m in WorldDB.MAT_ORDER:
		if cost.has(m) and float(mats.get(m, 0.0)) < float(cost[m]):
			d += 0.5
	if cash < int(cost.get("cash", 0)):
		d += 0.5
	if shards < int(cost.get("shards", 0)):
		d += 0.5
	return d


## v0.9.18: the exotic to make next for "one of every exotic": not owned yet; a fuel you or the crew
## has loaded first; then the nearest to crafted ("" when you own them all).
func next_exotic_to_make() -> String:
	var have := _exo_owned_ids()
	var loaded := loaded_fuels()
	var best := ""
	var best_k := [INF, INF]
	for xid in ExoticDB.all_ids():
		if have.has(xid):
			continue
		var ex := ExoticDB.get_exotic(xid)
		var k := [0.0 if loaded.has(String(ex["fuel"])) else 1.0, exotic_distance(xid)]
		if k[0] < best_k[0] or (k[0] == best_k[0] and k[1] < best_k[1]):
			best_k = k
			best = xid
	return best


## Open factions below a reputation level, lowest reputation first.
func _factions_below(level: int) -> Array:
	# v0.9.38: the nearest to the level first, so the goal stays with one faction until it's there
	# (it went to the furthest behind, a new map at start threat 0 every run)
	var out := open_factions().filter(func(f): return Market.rep_level(f) < level)
	out.sort_custom(func(a, b): return float(rep.get(a, 0.0)) > float(rep.get(b, 0.0)))
	return out


func goal_done(g: Dictionary) -> bool:
	match goal_kind(g):
		"farm":                                  # v0.9.48: only its budget ends it
			return false
		"key":
			return _owns_keystone(String(g["key"]))
		"gear":
			if bool(g.get("keep", false)):       # v0.9.47: KEEP IMPROVING never finishes by itself
				return false
			# v0.9.84: MY BUILD stays on the list while the hands work on it: matched, it is raised to the top, and
			# finished, the 8-Ball says so once and farms where it pays best
			if int(g.get("for", 0)) == 0 and kit_hands != "off" and is_wear_order(g):
				return false
			if not order_matched(g):
				return false
			if String(g.get("budget", "")) == "top":
				var ad := BuildAds.get_ad(String(g.get("ad", "")))
				var low = _owner_call(int(g.get("for", 0)), func(): return ad_low_tier(ad))
				return low is Array and (low as Array).is_empty()
			return true
		"rep":
			if String(g["fac"]) == "":
				return not open_factions().is_empty() and _factions_below(int(g["level"])).is_empty()
			return Market.rep_level(String(g["fac"])) >= int(g["level"])
		"favor":
			return float(favor.get(g["fac"], 0.0)) >= float(g["amount"])
		"unlock":
			if String(g["dest"]) == "":
				return WorldDB.DEST_ORDER.all(func(d): return dest_unlocked(d))
			return dest_unlocked(String(g["dest"]))
		"mats":
			# v0.8.6: past the biggest Shed, a full Shed is as far as it goes
			return float(mats.get(g["mat"], 0.0)) >= minf(float(g["amount"]), float(mat_cap()) if upgrade_maxed("shed") else INF)
		"exomat":
			return int(exo_mats.get(g["mat"], 0)) >= int(g["amount"])
		"shards":
			return shards >= int(g["amount"])
		"still":
			return fuel_built(String(g["fuel"]))
		"exo":
			return _exo_owned(String(g["exo"])) >= int(g["count"])
		"bp":
			return exotic_blueprints.has(String(g["exo"]))
		"exo_all":
			return _exo_owned_ids().size() >= ExoticDB.all_ids().size()
		"contract":
			return int(g["count"]) > 0 and int(g.get("done", 0)) >= int(g["count"])
		"threat":
			var best := int(best_threat_at.get(g["dest"], 0)) if String(g["dest"]) != "" else int(stats.get("best_threat", 0))
			return best >= int(g["threat"])
		"cash":
			return cash >= int(g["amount"])
	return false


## The worn parts of an ad's build below your top tier (set pieces and lanes; not the
## keystone or the exotic). "Top tier" budgets wait for this to be empty.
func ad_low_tier(ad: Dictionary) -> Array:
	var out := []
	var top := order_tier()
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if it.is_empty() or String(it.get("base", "")) == String(ad.get("upgrade", {}).get("exotic", "")):
			continue
		if item_tier(it) < top:
			out.append(item_name(it))
	return out


## How far along it is, 0..1, for the goal's bar.
func goal_progress(g: Dictionary) -> float:
	match goal_kind(g):
		"farm":
			return clampf(float(g.get("spent_runs", 0)) / maxf(1.0, float(g.get("budget_n", 0))), 0.0, 1.0) if String(g.get("budget", "")) == "runs" else 0.0
		"key":
			return 1.0 if _owns_keystone(String(g["key"])) else 0.0
		"gear":
			var ck = _owner_call(int(g.get("for", 0)), func(): return BuildAds.check(BuildAds.get_ad(String(g.get("ad", "")))))
			if not (ck is Dictionary):
				return 0.0
			return float(ck.get("have", 0)) / maxf(1.0, float(ck.get("total", 1)))
		"rep":
			var top := float(Balance.REP_LEVELS[int(g["level"]) - 1])
			if String(g["fac"]) == "":
				var facs := open_factions()
				if facs.is_empty():
					return 0.0
				var s := 0.0
				for f in facs:
					s += clampf(float(rep.get(f, 0.0)) / top, 0.0, 1.0)
				return s / float(facs.size())
			return clampf(float(rep.get(g["fac"], 0.0)) / top, 0.0, 1.0)
		"favor":
			return clampf(float(favor.get(g["fac"], 0.0)) / float(g["amount"]), 0.0, 1.0)
		"unlock":
			if String(g["dest"]) == "":
				return float(WorldDB.DEST_ORDER.filter(func(d): return dest_unlocked(d)).size()) / float(WorldDB.DEST_ORDER.size())
			return 1.0 if dest_unlocked(String(g["dest"])) else 0.0
		"mats":
			return clampf(float(mats.get(g["mat"], 0.0)) / maxf(1.0, minf(float(g["amount"]), float(mat_cap()) if upgrade_maxed("shed") else float(g["amount"]))), 0.0, 1.0)
		"exomat":
			return clampf(float(exo_mats.get(g["mat"], 0)) / float(g["amount"]), 0.0, 1.0)
		"shards":
			return clampf(float(shards) / float(g["amount"]), 0.0, 1.0)
		"still":
			return 1.0 if fuel_built(String(g["fuel"])) else (0.5 if still_blueprints.has(String(g["fuel"])) else 0.0)
		"exo":
			return clampf(float(_exo_owned(String(g["exo"]))) / float(g["count"]), 0.0, 1.0)
		"exo_all":
			return clampf(float(_exo_owned_ids().size()) / float(maxi(1, ExoticDB.all_ids().size())), 0.0, 1.0)
		"bp":
			if exotic_blueprints.has(String(g["exo"])):
				return 1.0
			var ex := ExoticDB.get_exotic(String(g["exo"]))
			var need := float(Balance.REP_LEVELS[maxi(0, int(ExoticDB.RANK_LEVEL[int(ex["rank"])]) - 1)])
			return 0.5 * clampf(float(rep.get(ex["faction"], 0.0)) / need, 0.0, 1.0) + 0.5 * clampf(float(favor.get(ex["faction"], 0.0)) / maxf(1.0, float(exotic_favor_cost(String(g["exo"])))), 0.0, 1.0)
		"contract":
			return clampf(float(g.get("done", 0)) / float(g["count"]), 0.0, 1.0) if int(g["count"]) > 0 else 0.0
		"threat":
			var best := int(best_threat_at.get(g["dest"], 0)) if String(g["dest"]) != "" else int(stats.get("best_threat", 0))
			return clampf(float(best) / float(g["threat"]), 0.0, 1.0)
		"cash":
			return clampf(float(cash) / float(g["amount"]), 0.0, 1.0)
	return 0.0


## Paused by hand, or after failed runs (until the pause runs out or the kit gets stronger).
func goal_paused(g: Dictionary) -> bool:
	if bool(g.get("hold", false)):
		return true
	var pu := float(g.get("paused_until", 0.0))
	if pu <= 0.0:
		return false
	if now() >= pu or kit_power(compute_loadout()) >= float(g.get("paused_power", INF)) * Balance.GOAL_RESUME_POWER:
		for key in ["paused_until", "paused_power", "why_paused"]:
			g.erase(key)
		return false
	return true


## The threat levels a goal's runs are lowered by after deaths (back to 0 once the kit is stronger).
func goal_adj(g: Dictionary) -> int:
	var a := int(g.get("adj", 0))
	if a > 0 and kit_power(compute_loadout()) >= float(g.get("adj_power", INF)) * Balance.GOAL_RESUME_POWER:
		g.erase("adj")
		g.erase("adj_power")
		return 0
	return a


## The Sprinkles the hands never spend into: a share of what you have (AUTOMATION > the reserve).
func _eb_floor() -> int:
	return keep_cash                          # (v0.9.24: an amount; it was a share of today's cash)


## v0.9.23: the Sprinkles a cash goal saves up for a cost: enough that paying it leaves THE HANDS KEEP
## (v0.9.24: cost + the amount kept; it was cost / (1 - share)).
func _saving_target(cost_cash: int) -> int:
	return cost_cash + keep_cash


## v0.9.23: what the Overseer, the chef and the 8-Ball's picks leave alone: THE HANDS KEEP, or what the
## 8-Ball's list is saving for (a cash step), whichever is more. Worked out every goals tick.
var saving_for := 0
var hold_mats := {}                      # v0.9.38: materials the 8-Ball's next costed steps need; the Overseer leaves them
var _hold_collect := false
var _hold_acc := {}


## v0.9.38: with the 8-Ball off (and no crew farming) nothing is being saved for: the reserve lets go.
## (It used to stick at the last goal's price until a restart, and the Overseer bought nothing.)
func _saving_cost(cost: Dictionary) -> int:
	_hold_cost(cost)
	return _saving_target(int(cost.get("cash", 0)))


func hands_floor_reset() -> void:
	saving_for = 0
	hold_mats = {}


## A planner step that waits on a cost: its materials are held from the Overseer while it's a list's next step.
func _hold_cost(cost: Dictionary) -> void:
	if not _hold_collect:
		return
	for k in cost:
		if mats.has(k):
			_hold_acc[k] = maxf(float(_hold_acc.get(k, 0.0)), float(cost[k]))


func hands_floor() -> int:
	return maxi(maxi(maxi(_eb_floor(), saving_for), eb_armor_floor()), first_tier_cash())


# ----------------------------------------------------------------------- v0.9.91: MY BUILD's next step is saved for
## Career Progression Survey B1's stronger option, flown after v0.9.90: the Overseer buys every four seconds down to
## THE HANDS KEEP and the hands spend at the hub between runs, so a ◆1,200 tier step waited two hours in a test
## career (tier 2 opened at hour 0.6 and was worn at hour 4.1). The Overseer now leaves the Sprinkles of the step the
## hands take next for MY BUILD (a piece to build, or the weakest worn part's step), when everything else it asks is
## in hand. Worked out at most every NEXT_STEP_EVERY seconds of the game's clock, and never during a run.
const NEXT_STEP_EVERY := 20.0
var _ns_key := ""
var _ns_val := 0
var _ns_at := -1000.0
func next_step_cash() -> int:
	if eightball.is_empty() or not eightball_on() or kit_hands == "off" or _owner > 0:
		_ns_shed = false
		return 0
	var ad := my_build()
	if ad.is_empty():
		_ns_shed = false
		return 0
	var key := "%s|%d" % [String(ad.get("id", "")), stash.size()]
	var t := now()
	if key == _ns_key and (in_run or absf(t - _ns_at) < NEXT_STEP_EVERY):
		return _ns_val
	var val := 0
	var best := {}
	var best_st := {}
	var shed := false
	var cap := float(mat_cap())
	for slot in ItemDB.SLOTS:
		var it := find_item(int(equipped.get(slot, 0)))
		if it.is_empty() or part_out(int(it["uid"])):
			continue
		var st := build_raise_step(it, ad)
		if st.is_empty():
			continue
		var rest: Dictionary = (st["cost"] as Dictionary).duplicate()
		rest.erase("cash")
		for m in mats:
			if float(rest.get(m, 0.0)) > cap:
				shed = true                           # (it asks more of a common than the Shed holds)
		if not can_afford(rest):
			continue
		if best.is_empty() or part_level(it) < part_level(best):
			best = it
			best_st = st
	if not best.is_empty():
		val = int((best_st["cost"] as Dictionary).get("cash", 0))
	# The Smokehouse is what pays for the kit, so the step is only kept for when a few runs pay for it
	# (Balance.SAVE_STEP_RUNS of what a run brings lately). A test career that kept a ◆100,000 temper back while its
	# runs brought ◆20,000 bought four Smokehouse upgrades in seven hours.
	# v0.9.91 ships with the saving off (the Pace Numbers survey, B1): flown, it put tiers on two to four hours
	# sooner and finished the build one to two and a half hours later.
	if not Balance.SAVE_NEXT_STEP or float(val) > float(haul_avg.get("sold", 0.0)) * Balance.SAVE_STEP_RUNS:
		val = 0
	# A step that asks more of a common than the Shed holds can never be paid: the Shed is the next step then, and
	# its Sprinkles are the ones left alone. (A test career's tier 5 steps asked 900 Bits of a Shed that held 600 to
	# 750: two hours, while the Overseer bought 26 other things.)
	_ns_shed = shed and not upgrade_maxed("shed")
	if _ns_shed:
		val = maxi(val, int(upgrade_cost("shed").get("cash", 0)))
	_ns_key = key
	_ns_val = val
	_ns_at = t
	return val


var _ns_shed := false
## The hands build the Shed up before a run when a step of MY BUILD asks more of a common than it holds.
func eightball_shed() -> String:
	next_step_cash()
	if not _ns_shed or upgrade_maxed("shed"):
		return ""
	var c := upgrade_cost("shed")
	if not _eb_affords(c, _eb_floor()) or not buy_upgrade("shed"):
		return ""
	_ns_key = ""
	_note("EIGHTBALL", "built the Shed up to level %d: MY BUILD's next step asks more than it held" % int(upgrades["shed"]))
	return "shed"


# ----------------------------------------------------------------------- v0.9.90: MY BUILD's first tier comes first
## Career Progression Survey B1. The first Sprinkles went to the four armors (3,750), then THE HANDS KEEP filled
## (5,000), then the Overseer bought the cheapest upgrade every four seconds: at hour 2 of eight test careers no kit
## had changed, and at hour 4 the Smokehouse had had 4,800 to 20,000 Sprinkles and the kit 1,560 to 3,770. Now: the
## first two armors, then MY BUILD's first tier (its set pieces and plain parts at tier 1) and the still for its
## fuel, paid for out of the reserve; after that the reserve, the last two armors and the Overseer, as before.
const FIRST_TIER_ARMORS := 2
const FIRST_TIER_EVERY := 20.0

## The Sprinkles MY BUILD's first tier still asks for that only Sprinkles hold up: its tier 1 set pieces and plain
## parts whose materials (and blueprint, or the favor for it) are in hand, and its fuel's still when the blueprint is
## in. 0 with the hands off, with no MY BUILD, or when what is left waits on something a run must bring.
var _ft_key := ""
var _ft_val := 0
var _ft_mats := {}
var _ft_at := -1000.0
func first_tier_cash() -> int:
	if eightball.is_empty() or not eightball_on() or kit_hands == "off" or _owner > 0:
		_ft_mats = {}
		return 0
	var ad := my_build()
	if ad.is_empty():
		_ft_mats = {}
		return 0
	# Worked out again when the hands have built something or the stash changed, and every FIRST_TIER_EVERY seconds
	# of the game's clock at most (the Overseer asks every four seconds, and the plan walks the stash); never
	# during a run, when nothing of it can be built.
	var key := "%s|%d" % [String(ad.get("id", "")), stash.size()]
	var t := now()
	if key == _ft_key and (in_run or absf(t - _ft_at) < FIRST_TIER_EVERY):
		return _ft_val
	var total := 0
	var held := {}                           # the Scrap, Bits and Chemicals of what could be built but for them
	for st in eightball_craft_plan(ad):
		var cost := {}
		match String(st.get("kind", "")):
			"set":
				var piece := String(st["id"])
				if not set_blueprints.has(piece) and not can_afford(set_blueprint_cost(piece)):
					continue
				cost = craft_cost(piece)
			"lane":
				cost = craft_cost(ItemDB.lane_part(String(st["id"]), 1))
			_:
				continue
		var rest: Dictionary = cost.duplicate()
		rest.erase("cash")
		if can_afford(rest):
			total += int(cost.get("cash", 0))
		_ft_hold(held, cost)
	var f := first_tier_still(ad)
	if f != "":
		var sc: Dictionary = build_still_cost(f)
		var srest: Dictionary = sc.duplicate()
		srest.erase("cash")
		if can_afford(srest):
			total += int(sc.get("cash", 0))
		_ft_hold(held, sc)
	_ft_key = key
	_ft_val = total
	_ft_mats = held
	_ft_at = t
	return total


## v0.9.90 (B1): and its Scrap, Bits and Chemicals. A test career's first tier stood at five parts of seven for five
## hours: an igniter and a filter cost 30 Chemicals each, 10 had come in by hour 2 and 191 by hour 4, and the
## Overseer's buildings and the stills took them as they came. What a tier 1 part of MY BUILD or its fuel's still
## asks of the three commons is held: the Overseer spends none of it, and the hands buy no quality with it. A part
## that waits on something else too (a place's material, a blueprint's favor) holds nothing.
func _ft_hold(held: Dictionary, cost: Dictionary) -> void:
	var other: Dictionary = cost.duplicate()
	for k in ["cash", "scrap", "bits", "chem"]:
		other.erase(k)
	if not can_afford(other):
		return
	for k in ["scrap", "bits", "chem"]:
		if cost.has(k):
			held[k] = float(held.get(k, 0.0)) + float(cost[k])


func first_tier_mats() -> Dictionary:
	first_tier_cash()                        # (worked out with the bill, at most every FIRST_TIER_EVERY seconds)
	return _ft_mats


## Whether paying this would take a common the first tier is waiting on.
func first_tier_holds(cost: Dictionary) -> bool:
	var held := first_tier_mats()
	for m in held:
		if cost.has(m) and float(mats.get(m, 0.0)) - float(cost[m]) < float(held[m]):
			return true
	return false


## The floor a first-tier step is paid over: nothing once the first two armors are owned (the price of the next of
## them before that), and never more than the hands' own floor.
func first_tier_floor(floor_cash: int) -> int:
	if armors_bought() >= FIRST_TIER_ARMORS:
		return 0
	var nxt := eb_armor_next()
	return mini(floor_cash, int(ItemDB.ARMORS[nxt]["cost"]) if nxt != "" else 0)


## The fuel of MY BUILD whose still the hands build with its first tier: its first fuel, when you hold the
## blueprint, have not built it and a plot is free ("" otherwise).
func first_tier_still(ad: Dictionary) -> String:
	var fuels: Array = ad.get("fuels", [])
	if fuels.is_empty():
		return ""
	var f := String(fuels[0])
	return f if still_blueprints.has(f) and not fuel_built(f) and _free_plot() >= 0 else ""


## Before an 8-Ball run: the still for MY BUILD's fuel, as soon as its blueprint is in. Returns the fuel built ("").
func eightball_still() -> String:
	if eightball.is_empty() or kit_hands == "off":
		return ""
	var ad := my_build()
	var f := first_tier_still(ad) if not ad.is_empty() else ""
	if f == "" or not _eb_affords(build_still_cost(f), first_tier_floor(hands_floor())) or not build_still(_free_plot(), f):
		return ""
	_ft_key = ""
	_note("EIGHTBALL", "built the %s for MY BUILD" % String(FuelDB.FUELS[f]["still"]))
	return f


## v0.9.77: armor first. The next armor up from the best you own ("" when you own the best): the 8-Ball buys it
## before anything else, a step at a time (each is cheap next to the one after, and each comes sooner).
func eb_armor_next() -> String:
	var have := 0.0
	for a in owned_armors:
		have = maxf(have, float(ItemDB.ARMORS.get(a, {}).get("pool", 0.0)))
	var best := ""
	for a in ItemDB.ARMORS:
		var pool := float(ItemDB.ARMORS[a]["pool"])
		if pool > have and (best == "" or int(ItemDB.ARMORS[a]["cost"]) < int(ItemDB.ARMORS[best]["cost"])):
			best = a
	return best


## What the Overseer, the chef and the 8-Ball's own crafting and picks leave alone while the 8-Ball is on and
## there is armor to buy: its price (0 otherwise). (THE HANDS KEEP is usually more, and then nothing changes.)
func eb_armor_floor() -> int:
	if not eightball_on():
		return 0
	var nxt := eb_armor_next()
	if nxt != "" and _armor_waits():
		return 0
	return int(ItemDB.ARMORS[nxt]["cost"]) if nxt != "" else 0


## v0.9.90 (B1): the armors after the first two wait while MY BUILD's first tier is being bought.
func _armor_waits() -> bool:
	return armors_bought() >= FIRST_TIER_ARMORS and first_tier_cash() > 0


## The armors bought (the one a truck starts with is not one of them).
func armors_bought() -> int:
	return owned_armors.filter(func(a): return String(a) != ItemDB.STARTER_ARMOR).size()


## Before an 8-Ball run: buy every armor step it can pay for (out of THE HANDS KEEP too), and put on the best you own.
## Returns the names of what it bought.
func eightball_armor() -> Array:
	var got := []
	while true:
		var nxt := eb_armor_next()
		# v0.9.79: THE HANDS KEEP does not hold armor back. It is 5,000 on a new truck: with v0.9.77's rule a pig
		# flew 64 runs and 4h25m with no armor, with 3,179 Sprinkles in hand at one point.
		if nxt == "" or _armor_waits() or cash < int(ItemDB.ARMORS[nxt]["cost"]) or not pay({"cash": int(ItemDB.ARMORS[nxt]["cost"])}, "armor"):
			break
		owned_armors.append(nxt)
		got.append(String(ItemDB.ARMORS[nxt]["name"]))
	var best := armor_id
	for a in owned_armors:
		if float(ItemDB.ARMORS.get(a, {}).get("pool", 0.0)) > float(ItemDB.ARMORS.get(best, {}).get("pool", 0.0)):
			best = a
	if best != armor_id:
		armor_id = best
		_note("EQUIP", "armor " + best)
	if not got.is_empty():
		eightball["armor"] = int(eightball.get("armor", 0)) + got.size()
		_note("EIGHTBALL", "bought armor: %s" % ", ".join(PackedStringArray(got)))
		_commit()
	return got


## The highest threat any cat on the crew is safe at there.
func _crew_best_safe(dest: String) -> int:
	var best := 0
	for e in crew:
		best = maxi(best, crew_safe_threat(crew_hold(e, dest)))
	return best


## Where a step leads: {"dest", "why", "leaf", "start"} for a run; {"act", ...} for something the
## hands can buy, craft or deliver now; {"blocked": reason}; {"done": true}. A step that needs
## another first (a locked turf, a blueprint's reputation) leads to that one. For the crew's list
## (crew), steps a trip can't do (pushing your best threat, a material past their threat) are blocked.
func goal_plan(g: Dictionary, depth := 0, for_crew := false) -> Dictionary:
	if depth == 0 and _memo_depth > 0:          # v0.8.6: one answer per goal inside a memo scope
		var key := "%d%s" % [g.hash(), "c" if for_crew else "e"]
		if not _memo.has(key):
			_memo[key] = _goal_plan(g, 0, for_crew)
		return (_memo[key] as Dictionary).duplicate()
	return _goal_plan(g, depth, for_crew)


func _goal_plan(g: Dictionary, depth := 0, for_crew := false) -> Dictionary:
	if depth > 30:                              # (a chain of turfs, each opened by the one before)
		return {"blocked": "too many steps"}
	if goal_done(g):
		return {"done": true}
	if depth == 0:                               # v0.9.48: an instruction waits while its "only when" is false
		var wno := goal_when_blocked(g)
		if wno != "":
			return {"blocked": "only when " + wno}
	match goal_kind(g):
		"farm":
			var fd := String(g["dest"])
			if not dest_unlocked(fd):
				return _then(goal_plan({"kind": "unlock", "dest": fd}, depth + 1, for_crew), "to farm " + String(WorldDB.DESTINATIONS[fd]["name"]))
			return {"dest": fd, "why": "farming it, as told", "leaf": g, "start": "farm"}
		"key":
			# v0.9.88: a keystone is built: the instruction flies for what its recipe lacks, the scarcest first, and the
			# hands build it when the materials are in.
			var kid := String(g["key"])
			var kname := String(ItemDB.KEYSTONES[kid]["name"])
			if can_craft_keystone(kid):
				return {"act": "key_craft", "key": kid, "why": "build the %s keystone" % kname}
			var kneeds := cost_needs(keystone_cost(kid))
			if kneeds.is_empty():
				return {"blocked": "the %s keystone needs %s" % [kname, cost_text(keystone_cost(kid))]}
			for kn in kneeds:
				var kd := need_dest(kn, destination)
				if kd != "":
					return {"dest": kd, "why": "%d %s for the %s keystone" % [int(kn["short"]), String(kn["name"]), kname], "leaf": g, "start": "farm"}
			var locked: Array = kneeds[0]["places"]
			if not locked.is_empty():
				return _then(goal_plan({"kind": "unlock", "dest": String(locked[0])}, depth + 1, for_crew), "for the %s keystone" % kname)
			return {"blocked": "nowhere open drops what the %s keystone needs" % kname}
		"gear":
			# v0.9.81: one build is yours. The other builds on the list are a wish list: their pieces are kept when they
			# drop, and the runs go for MY BUILD.
			# v0.9.89 (Next Steps Survey C2): MY BUILD first; when it is finished, the next build down the list, in order
			if not for_crew and int(g.get("for", 0)) == 0 and not wear_order().is_empty() and not is_wear_order(g):
				var nb := next_build()
				if nb.is_empty() or String(nb.get("ad", "")) != String(g.get("ad", "")):
					if not nb.is_empty():
						return {"blocked": "on the wish list: its turn comes after %s" % String(BuildAds.get_ad(String(nb.get("ad", ""))).get("product", "the build above it"))}
					return {"blocked": "on the wish list: the runs are for MY BUILD until it is finished, then for the builds below it in order"}
			var st := order_next_step(g)
			if st.is_empty():
				return {"blocked": "that build is gone"}
			# v0.9.23: a still or an exotic the build needs is worked as a goal of its own: the still blueprint's
			# run pushed to its threat, reputation and favor counted as progress (the order used to pause after
			# two runs that brought no part), the still built and the exotic bought and crafted by the hands
			# v0.9.80: then a map one of its steps drops at that is not open ("open"): opening it is the order's job too
			var subs: Array = [_owner_call(int(g.get("for", 0)), func(): return _set_favor_goal(BuildAds.get_ad(String(g.get("ad", ""))))), st.get("sub", {})]      # v0.9.90: a set blueprint's favor first
			subs.append_array(st.get("opens", [st.get("open", {})]))        # v0.9.90: every place that is not open, not the first alone
			for sub in subs:
				if not (sub is Dictionary) or (sub as Dictionary).is_empty():
					continue
				if String(sub.get("kind", "")) == "exo" and is_wear_order(g) and exotic_waits_for_tiers():      # v0.9.91: the cheap tiers first
					continue
				var sp := goal_plan(sub, depth + 1, for_crew)
				if sp.has("dest") or sp.has("act"):      # (blocked, e.g. a kit too weak for the blueprint's threat: farm the parts as before)
					return _then(sp, "for %s" % String(BuildAds.get_ad(String(g.get("ad", "")))["product"]))
			var why := String(st["why"])
			# v0.9.81: nothing left to find: raising the build takes Sprinkles and materials, so it farms where meat pays
			# (it farmed "better rolls" at the build's home; a roll is something the hands buy now)
			# v0.9.84: it names what it is raising next, or says the build is finished (it said "Sprinkles and materials
			# to raise it" for 15 runs with 3 million Sprinkles banked and nothing it could raise)
			if int(st.get("step", -1)) < 0 and is_wear_order(g) and kit_hands != "off":
				# v0.12.0: once MY BUILD is 100% maxed (or built when STOP WHEN BUILT is set), yield to ANY other
				# runnable goal on the list instead of hogging turns for endless depth runs!
				var built_enough := not bool(g.get("keep", false)) and order_matched(g) and ad_low_tier(BuildAds.get_ad(String(g.get("ad", "")))).is_empty()
				if depth == 0 and not for_crew and (my_build_finished() or built_enough):
					var nb2 := next_build()
					if not nb2.is_empty():
						var np := goal_plan(nb2, depth + 1, for_crew)
						if np.has("dest") or np.has("act"):
							return {"blocked": "finished: the runs are for %s, the next build on the list" % String(BuildAds.get_ad(String(nb2.get("ad", ""))).get("product", "the next build"))}
					for og in goals():
						if is_same(og, g) or goal_paused(og):
							continue
						var op := goal_plan(og, depth + 1, for_crew)
						if op.has("dest") or op.has("act"):
							return {"blocked": "finished: yielding runs to %s" % goal_label(og)}
					if not bool(g.get("keep", false)) or String(eightball.get("idle", "help")) == "stop":
						return {"blocked": "finished: every piece, roll and temper asked for is complete"}
				if my_build_finished():
					var dp := _depth_plan()
					if dp.has("dest"):
						dp["leaf"] = g
						return dp
				var cp2 := goal_plan({"kind": "cash", "amount": 2000000000}, depth + 1, for_crew)
				if cp2.has("dest"):
					# v0.9.90 (B5): and it says what it has put off until the kit can reach it
					return {"dest": String(cp2["dest"]), "why": String(my_build_status()["why"]) + _waits_text(st.get("waits", [])), "leaf": g, "start": "farm"}
			elif int(st.get("step", -1)) < 0 and int(g.get("for", 0)) > 0:
				var fcid := int(g["for"])
				if cat_build_finished(fcid):
					return {"blocked": "finished: every piece, roll and temper for %s is maxed" % order_for_name(fcid)}
				var cp_cat := goal_plan({"kind": "cash", "amount": 2000000000}, depth + 1, for_crew)
				if cp_cat.has("dest"):
					return {"dest": String(cp_cat["dest"]), "why": String(cat_build_status(fcid)["why"]) + _waits_text(st.get("waits", [])), "leaf": g, "start": "farm"}
			# v0.9.84: any other build with nothing left to farm: what it still asks for is bought, so the run
			# goes where the Sprinkles are (it farmed "better rolls" at the build's home)
			elif int(st.get("step", -1)) < 0 and (st.get("locked", []) as Array).is_empty():
				var cp3 := goal_plan({"kind": "cash", "amount": 2000000000}, depth + 1, for_crew)
				if cp3.has("dest"):
					var lacks: Array = order_missing(g)
					var what := (": " + ", ".join(PackedStringArray(lacks.slice(0, 3)))) if not lacks.is_empty() else ""
					return {"dest": String(cp3["dest"]), "why": "every piece is in: the hands buy what it still asks for%s" % what, "leaf": g, "start": "farm"}
			return {"dest": String(st["dest"]), "why": why, "leaf": g, "start": "farm", "mat": String(st.get("mat", ""))}
		"rep", "favor":
			var fac := String(g["fac"])
			if fac == "":
				var below := _factions_below(int(g["level"]))
				if below.is_empty():
					return {"blocked": "no faction open yet"}
				var first := ""
				for f in below:
					var p := goal_plan({"kind": "rep", "fac": f, "level": int(g["level"])}, depth + 1, for_crew)
					if not p.has("blocked"):
						return p
					if first == "":
						first = String(p["blocked"])
				return {"blocked": first}
			var turf := faction_dest(fac)
			if turf == "":
				return {"blocked": "%s has no turf" % WorldDB.FACTIONS[fac]["name"]}
			if not dest_unlocked(turf):
				return _then(goal_plan({"kind": "unlock", "dest": turf}, depth + 1, for_crew), "to reach %s" % WorldDB.FACTIONS[fac]["name"])
			var why := ""
			if goal_kind(g) == "rep":
				why = "%s reputation %d of %d" % [WorldDB.FACTIONS[fac]["name"], int(float(rep.get(fac, 0.0))), int(Balance.REP_LEVELS[int(g["level"]) - 1])]
			else:
				why = "%s favor %d of %d" % [WorldDB.FACTIONS[fac]["name"], int(float(favor.get(fac, 0.0))), int(g["amount"])]
			return {"dest": turf, "why": why, "leaf": g, "start": "farm"}
		"unlock":
			var d := String(g["dest"])
			if d == "":
				var first := ""
				for m in WorldDB.DEST_ORDER:
					if dest_unlocked(m):
						continue
					var p := goal_plan({"kind": "unlock", "dest": m}, depth + 1, for_crew)
					if not p.has("blocked"):
						return p
					if first == "":
						first = String(p["blocked"])
				return {"blocked": first if first != "" else "every map is open"}
			var name := String(WorldDB.DESTINATIONS[d]["name"])
			var u: Dictionary = WorldDB.DESTINATIONS[d]["unlock"]
			if u.has("rep") and Market.rep_level(String(u["rep"][0])) < int(u["rep"][1]):
				return _then(goal_plan({"kind": "rep", "fac": String(u["rep"][0]), "level": int(u["rep"][1])}, depth + 1, for_crew), "to open " + name)
			if u.has("threat") and int(stats.get("best_threat", 0)) < int(u["threat"]):
				return _then(goal_plan({"kind": "threat", "threat": int(u["threat"]), "dest": ""}, depth + 1, for_crew), "to open " + name)
			if u.has("engine") and int(upgrades["engine"]) < int(u["engine"]):
				var c := upgrade_cost("engine")
				var efloor := _engine_floor()
				if _eb_affords(c, efloor):
					return {"act": "engine", "why": "the truck engine, to open " + name}
				# v0.9.90: what it costs is farmed and held. It waited: the first engine is 500 Sprinkles and 20 Scrap, and the
				# Overseer spent the Scrap as it came.
				if int(c.get("cash", 0)) + efloor > cash:
					_hold_cost(c)
					return _then(goal_plan({"kind": "cash", "amount": int(c.get("cash", 0)) + efloor}, depth + 1, for_crew), "for the truck engine, to open " + name)
				_hold_cost(c)
				for m in ["scrap", "bits", "chem"]:
					if float(c.get(m, 0.0)) > float(mats.get(m, 0.0)):
						var mp := goal_plan({"kind": "mats", "mat": m, "amount": int(ceil(float(c[m])))}, depth + 1, for_crew)
						if mp.has("dest"):
							return _then(mp, "for the truck engine, to open " + name)
				return {"blocked": "the truck engine (%s) to open %s" % [cost_text(c), name]}
			return {"done": true}
		"mats":
			var m := String(g["mat"])
			if float(mats.get(m, 0.0)) >= float(mat_cap()):
				# v0.8.6: a goal past what the Shed holds built the Shed up instead of waiting forever
				if upgrade_maxed("shed"):
					return {"done": true}
				var sc := upgrade_cost("shed")
				if _eb_affords(sc, _eb_floor()):
					return {"act": "shed", "why": "room for %s %s" % [UITheme.grouped(int(g["amount"])), WorldDB.MATERIALS[m]["name"]]}
				if int(sc.get("cash", 0)) + _eb_floor() > cash:        # v0.9.16: farm the Sprinkles for it (it waited for ever before)
					return _then(goal_plan({"kind": "cash", "amount": _saving_cost(sc)}, depth + 1, for_crew), "for a bigger Shed (%s is full at %s)" % [WorldDB.MATERIALS[m]["name"], UITheme.grouped(mat_cap())])
				return {"blocked": "the Shed is full (%s): a bigger Shed costs %s" % [UITheme.grouped(mat_cap()), cost_text(sc)]}
			var best := ""
			var best_x := -1.0
			for d in WorldDB.DEST_ORDER:
				if not dest_unlocked(d):
					continue
				var x := float(WorldDB.DESTINATIONS[d].get("mats", {}).get(m, 1.0))
				if x > best_x:
					best_x = x
					best = d
			if best == "":
				return {"blocked": "no map open"}
			return {"dest": best, "why": "%s %s of %s (x%.1f there)" % [WorldDB.MATERIALS[m]["name"], UITheme.grouped(int(mats.get(m, 0.0))),
				UITheme.grouped(int(g["amount"])), best_x], "leaf": g, "start": "farm"}
		"exo", "bp":
			var xid := String(g["exo"])
			var ex := ExoticDB.get_exotic(xid)
			var fac := String(ex["faction"])
			if not exotic_blueprints.has(xid):
				var lvl := int(ExoticDB.RANK_LEVEL[int(ex["rank"])])
				if Market.rep_level(fac) < lvl:
					return _then(goal_plan({"kind": "rep", "fac": fac, "level": lvl}, depth + 1, for_crew), "for the %s blueprint" % ex["name"])
				if float(favor.get(fac, 0.0)) < float(exotic_favor_cost(xid)):
					return _then(goal_plan({"kind": "favor", "fac": fac, "amount": exotic_favor_cost(xid)}, depth + 1, for_crew), "for the %s blueprint" % ex["name"])
				return {"act": "exo_bp", "exo": xid, "why": "the %s blueprint" % ex["name"]}
			if goal_kind(g) == "bp":
				return {"done": true}
			var mat := String(ex["material"])
			var cost := exotic_cost(xid)
			var need := int(cost.get(mat, 0))
			if int(exo_mats.get(mat, 0)) < need:
				return _exomat_plan(mat, need, "for the %s" % ex["name"], g, depth, for_crew)
			if _eb_affords(cost, _eb_floor()):
				return {"act": "exo_craft", "exo": xid, "why": "craft the %s" % ex["name"]}
			var eneeds := cost_needs(cost)
			if not eneeds.is_empty():
				for en in eneeds:
					var ed := need_dest(en, destination)
					if ed != "":
						return {"dest": ed, "why": "%d %s to craft the %s" % [int(en["short"]), String(en["name"]), ex["name"]], "leaf": g, "start": "farm"}
				var elocked: Array = eneeds[0]["places"]
				if not elocked.is_empty():
					return _then(goal_plan({"kind": "unlock", "dest": String(elocked[0])}, depth + 1, for_crew), "to craft the %s" % ex["name"])
			for m in WorldDB.MAT_ORDER:
				if cost.has(m) and float(mats.get(m, 0.0)) < float(cost[m]):
					return _then(goal_plan({"kind": "mats", "mat": m, "amount": int(cost[m])}, depth + 1, for_crew), "to craft the %s" % ex["name"])
			# v0.9.6: short of Sprinkles (over the reserve): farm them, rather than wait for ever
			var want_cash := int(cost.get("cash", 0)) + _eb_floor()
			if cash < want_cash:
				return _then(goal_plan({"kind": "cash", "amount": _saving_cost(cost)}, depth + 1, for_crew), "to craft the %s" % ex["name"])
			if shards < int(cost.get("shards", 0)):
				# v0.9.23: a shards goal (spares broken down, then elites for set pieces); it was a dead stop before
				return _then(goal_plan({"kind": "shards", "amount": int(cost["shards"])}, depth + 1, for_crew), "to craft the %s" % ex["name"])
			return {"blocked": "crafting the %s takes %s" % [ex["name"], cost_text(cost)]}
		"exomat":
			return _exomat_plan(String(g["mat"]), int(g["amount"]), "", g, depth, for_crew)
		"exo_all":                           # v0.9.18: the nearest missing exotic, as an exo goal
			var nx := next_exotic_to_make()
			if nx == "":
				return {"done": true}
			return _then(goal_plan({"kind": "exo", "exo": nx, "count": 1}, depth + 1, for_crew), "one of every exotic: the %s next (%d of %d)" % [ExoticDB.get_exotic(nx)["name"], _exo_owned_ids().size(), ExoticDB.all_ids().size()])
		"shards":                                 # v0.9.26: Shards are favor now; an old save's goal is dropped on load
			return {"blocked": "Blueprint Shards are gone (v0.9.26): set blueprints cost favor with the set's faction"}
		"still":
			var f := String(g["fuel"])
			var fname := String(FuelDB.FUELS[f]["name"])
			if not still_blueprints.has(f):
				var bp: Dictionary = FuelDB.FUELS[f]["blueprint"]
				var bd := String(bp["dest"])
				var bt := int(bp["threat"])
				if not dest_unlocked(bd):
					return _then(goal_plan({"kind": "unlock", "dest": bd}, depth + 1, for_crew), "for the %s still blueprint" % fname)
				var hold := int(floor(hold_for_power(kit_power(compute_loadout()), bd, true)))
				if remote_truck < 0.0 and hold < bt:
					return {"blocked": "the %s still blueprint needs threat %d at %s; the kit holds about %d there" % [fname, bt, WorldDB.DESTINATIONS[bd]["name"], hold]}
				return {"dest": bd, "why": "the %s still blueprint: reach threat %d at %s and get out" % [fname, bt, WorldDB.DESTINATIONS[bd]["name"]],
					"leaf": g, "start": "push", "truck_at": bt}
			if _free_plot() < 0:
				var ec := expansion_cost()
				if ec.is_empty():
					return {"blocked": "every still plot is taken: knock a still down (Production) to build the %s still" % fname}
				if _eb_affords(ec, _eb_floor()):
					return {"act": "expand", "why": "a still plot for the %s still" % fname}
				_hold_cost(ec)
				if cash < int(ec.get("cash", 0)) + _eb_floor():
					return _then(goal_plan({"kind": "cash", "amount": _saving_cost(ec)}, depth + 1, for_crew), "to open a still plot")
				# v0.9.38: short of its materials, not its Sprinkles (the goal read "done" and never moved)
				for m in WorldDB.MAT_ORDER:
					if ec.has(m) and float(mats.get(m, 0.0)) < float(ec[m]):
						return _then(goal_plan({"kind": "mats", "mat": m, "amount": int(ec[m])}, depth + 1, for_crew), "to open a still plot")
				return {"blocked": "a still plot for the %s still takes %s" % [fname, cost_text(ec)]}
			var sc := build_still_cost(f)
			_hold_cost(sc)
			if _eb_affords(sc, _eb_floor()):
				return {"act": "build_still", "fuel": f, "why": "build the %s still" % fname}
			if cash < int(sc.get("cash", 0)) + _eb_floor():
				return _then(goal_plan({"kind": "cash", "amount": _saving_cost(sc)}, depth + 1, for_crew), "to build the %s still" % fname)
			for m in WorldDB.MAT_ORDER:
				if sc.has(m) and float(mats.get(m, 0.0)) < float(sc[m]):
					return _then(goal_plan({"kind": "mats", "mat": m, "amount": int(sc[m])}, depth + 1, for_crew), "to build the %s still" % fname)
			return {"blocked": "building the %s still takes %s" % [fname, cost_text(sc)]}
		"contract":
			var fac := String(g["fac"])
			if fac != "" and not contract_open(fac):
				return _then(goal_plan({"kind": "rep", "fac": fac, "level": 1}, depth + 1, for_crew), "before %s deal" % WorldDB.FACTIONS[fac]["name"])
			var facs := [fac] if fac != "" else WorldDB.FACTION_ORDER.filter(func(f): return contract_open(f))
			var wait := INF
			var why_blocked := ""
			for f in facs:
				var o := contract_offer(f)
				if o.is_empty():
					wait = minf(wait, contract_wait(f))
					continue
				if contract_missing(f).is_empty():
					return {"act": "deliver", "fac": f, "why": "deliver the %s contract" % WorldDB.FACTIONS[f]["name"]}
				var need := int(o["cuts"]) - contract_cuts_have(o)
				if need > 0:
					var raw_have := 0
					for l in raw_meat:
						if String(l.get("cut", "")) == String(o["cut"]):
							raw_have += int(l["qty"])
					if raw_have < need:
						var mut := String(CUT_MUTANT.get(String(o["cut"]), ""))
						var best := ""
						var best_w := -1.0
						for d in WorldDB.DEST_ORDER:
							if dest_unlocked(d) and float(WorldDB.DESTINATIONS[d].get("roster", {}).get(mut, 1.0)) > best_w:
								best_w = float(WorldDB.DESTINATIONS[d].get("roster", {}).get(mut, 1.0))
								best = d
						return {"dest": best, "why": "%d more %s for %s" % [need - raw_have, WorldDB.CUTS[o["cut"]]["name"], WorldDB.FACTIONS[f]["name"]],
							"leaf": g, "start": "farm", "chef": f}
					if chef.is_empty():
						why_blocked = "%s needs %d sauced %s: hire the chef cat, or sauce them yourself" % [WorldDB.FACTIONS[f]["name"], need, WorldDB.CUTS[o["cut"]]["name"]]
					else:
						why_blocked = "the chef is saucing %s for %s" % [WorldDB.CUTS[o["cut"]]["name"], WorldDB.FACTIONS[f]["name"]]
					if facs.size() == 1:
						return {"blocked": why_blocked, "chef": f}
					continue
				var ing := String(o["ing"])
				if int(ingredients.get(ing, 0)) < int(o["ing_n"]):
					var best := ""
					var best_w := -1.0
					for d in WorldDB.DEST_ORDER:
						if dest_unlocked(d) and float(WorldDB.DESTINATIONS[d].get("ingredients", {}).get(ing, 0)) > best_w:
							best_w = float(WorldDB.DESTINATIONS[d].get("ingredients", {}).get(ing, 0))
							best = d
					return {"dest": best, "why": "%d more %s for %s" % [int(o["ing_n"]) - int(ingredients.get(ing, 0)), WorldDB.INGREDIENTS[ing]["name"],
						WorldDB.FACTIONS[f]["name"]], "leaf": g, "start": "farm"}
				why_blocked = "the %s contract's fee (%s)" % [WorldDB.FACTIONS[f]["name"], UITheme.money(int(o["cash"]))]
			if why_blocked != "":
				return {"blocked": why_blocked}
			if facs.is_empty():
				return _then(goal_plan({"kind": "unlock", "dest": ""}, depth + 1, for_crew), "until a faction deals")
			return {"blocked": ("the next offer comes in %s" % UITheme.time_text(wait)) if wait < INF else "no offer yet"}
		"threat":
			if for_crew:
				return {"blocked": "the crew's trips don't raise your best threat"}
			var d := String(g["dest"])
			if d == "":
				d = _deepest_dest()
			elif not dest_unlocked(d):
				return _then(goal_plan({"kind": "unlock", "dest": d}, depth + 1, for_crew), "first")
			if d == "":
				return {"blocked": "no map open"}
			var best := int(best_threat_at.get(g["dest"], 0)) if String(g["dest"]) != "" else int(stats.get("best_threat", 0))
			# v0.8.6: runs that can't pass your best only pause the goal; say what it needs instead
			var hold := int(floor(hold_for_power(kit_power(compute_loadout()), d, true)))
			# v0.9.90: by what its pushes did, not by the sheet alone. A test career's set was made two maps away, behind
			# best threat 6. The sheet said its tier 1 parts held about 4, its best, so the push was not flown: 96 runs left
			# at threat 3 instead. When the push was flown, the same kit went to 6.5, and to 11.8 at the next place. A push
			# the sheet doubts is flown until DRY_RUNS in a row have not passed your best; then it waits for a better kit.
			if remote_truck < 0.0 and hold <= best and push_out_of_reach(d):
				return {"blocked": "the kit holds about threat %d at %s and %d pushes in a row did not pass %d: it waits for a kit that holds %.1f there" % [hold,
					WorldDB.DESTINATIONS[d]["name"], DRY_RUNS, best, push_wait_hold(d)]}
			return {"dest": d, "why": "best threat %d of %d" % [best, int(g["threat"])], "leaf": g, "start": "push"}
		"cash":
			var d := _deepest_dest()
			if d == "":
				return {"blocked": "no map open"}
			return {"dest": d, "why": "Energy Sprinkles %s of %s (meat from the deepest place the kit holds; the hands spend nothing meanwhile)" % [UITheme.grouped(cash), UITheme.grouped(int(g["amount"]))],
				"leaf": g, "start": "farm"}
	return {"blocked": "unknown goal"}


## v0.9.6: a run for an exotic material: its home map (it drops there from threat ExoticDB.DROP_FROM,
## more a drop the deeper you start, and the map's boss drops a pile), opening the map first if it's
## shut. `why_for` says what it's for ("for the Tallow Feed"; "" for a material goal of its own).
func _exomat_plan(mat: String, need: int, why_for: String, g: Dictionary, depth: int, for_crew: bool) -> Dictionary:
	var mname := String(ExoticDB.MATERIALS[mat]["name"])
	var md := String(ExoticDB.MATERIALS[mat]["dest"])
	if not dest_unlocked(md):
		return _then(goal_plan({"kind": "unlock", "dest": md}, depth + 1, for_crew), "for %s" % mname)
	var hold := float(_crew_best_safe(md)) if for_crew else remote_auto_threat(md) + Balance.REMOTE_AUTO_MARGIN
	if hold < float(ExoticDB.DROP_FROM):
		return {"blocked": "%s drops from threat %d at %s; %s about %d there" % [mname,
			ExoticDB.DROP_FROM, WorldDB.DESTINATIONS[md]["name"], "the crew's kits are safe to" if for_crew else "your kit holds", int(hold)]}
	var have := int(exo_mats.get(mat, 0))
	var why := ("%s %s: %d of %d" % [mname, why_for, have, need]) if why_for != "" else ("%s at %s: %d of %d" % [mname, WorldDB.DESTINATIONS[md]["name"], have, need])
	return {"dest": md, "why": why, "leaf": g, "start": "drop"}


## The open map where the kit holds the highest threat.
func _deepest_dest() -> String:
	var best_h := -1.0
	var out := ""
	var power := kit_power(compute_loadout())
	for m in WorldDB.DEST_ORDER:
		if dest_unlocked(m):
			var h := hold_for_power(power, m, true)
			if h > best_h:
				best_h = h
				out = m
	return out


## A sub-step's plan, with why it's needed added to its reason.
func _then(p: Dictionary, why: String) -> Dictionary:
	if p.has("why"):
		p["why"] = "%s, %s" % [p["why"], why]
	if p.has("blocked"):
		p["blocked"] = "%s, %s" % [p["blocked"], why]
	return p


## The top goal a list can work now ({} = none: it falls back to its WHEN THE LIST IS EMPTY setting).
## v0.9.24 (the deep dive's G1): with two or more goals it can work, the 8-Ball's list goes round
## (round-robin, a goal a run; the turn advances after each run), so an order that's waiting on part luck
## doesn't hold the list and doesn't need pausing. The crew's lists stay top first.
func active_goal(which := "eb") -> Dictionary:
	var able := []
	for g in goal_list(which):
		if goal_paused(g):
			continue
		var p := goal_plan(g, 0, is_cat_list(which))
		if p.has("dest") or (p.has("act") and which == "eb"):
			if which != "eb":
				return g
			able.append(g)
	if able.is_empty():
		return {}
	if String(eightball.get("mode", "turn")) == "top":       # v0.9.48: TOP FIRST
		return able[0]
	# in turn, a goal with a weight taking that many turns in a row
	var turns := []
	for g in able:
		for k in int(g.get("weight", 1)):
			turns.append(g)
	return turns[int(eightball.get("rr", 0)) % turns.size()]


## What the list does with nothing to work: {"dest", "why"} or {} (stop / stay home).
func idle_plan(which := "eb") -> Dictionary:
	var mode := String(eightball.get("crew_idle" if is_cat_list(which) else "idle", "help"))
	if mode == "stop":
		return {}
	if is_cat_list(which):                          # help: the 8-Ball's goal (where a trip can)
		var g := active_goal("eb")
		if not g.is_empty():
			var p := goal_plan(g, 0, true)
			if p.has("dest"):
				p["why"] = "helping the 8-Ball: %s: %s" % [goal_label(g), p["why"]]
				return p
	else:                                            # help: the crew's unmet orders (v0.9.10)
		var co := crew_unmet_order()
		if not co.is_empty():
			var p := goal_plan(co, 0, false)
			p["why"] = "helping the crew: %s: %s" % [goal_label(co), p["why"]]
			return p
	var d := _lowest_rep_dest()
	return {"dest": d, "why": _lowest_rep_reason(), "start": "farm"}


## v0.9.10: the crew's first order (a build for a cat) that isn't met and that a run can farm ({} if none).
func crew_unmet_order() -> Dictionary:
	for g in crew_goals():                        # (v0.9.11: every cat's list, the crew's order)
		if goal_kind(g) != "gear" or goal_paused(g):
			continue
		if goal_plan(g, 0, false).has("dest"):
			return g
	return {}


## What a list is doing: {"goal": g or {}, "plan": p} (plan {} = nothing: stop / stay home).
func list_plan(which := "eb") -> Dictionary:
	memo_begin()                                 # v0.9.84: one scope for the look at the list, whoever asks
	var out := _list_plan(which)
	memo_end()
	return out


func _list_plan(which: String) -> Dictionary:
	var g := active_goal(which)
	if not g.is_empty():
		return {"goal": g, "plan": goal_plan(g, 0, is_cat_list(which))}
	if which == "eb":                            # v0.9.48: the standing instruction before the idle plan
		var fb: Dictionary = eightball.get("fallback", {}) if eightball.get("fallback", {}) is Dictionary else {}
		if not fb.is_empty() and not goal_done(fb) and not goal_paused(fb):
			var fp := goal_plan(fb, 0, false)
			if fp.has("dest"):
				fp["why"] = "nothing else to do: " + String(fp.get("why", ""))
				return {"goal": fb, "plan": fp}
	return {"goal": {}, "plan": idle_plan(which)}


## Why a goal is waiting, or what it's doing, for its card.
func goal_status(g: Dictionary, which := "eb") -> String:
	if bool(g.get("hold", false)):
		return "paused by you"
	if goal_paused(g):
		return "paused %s: %s" % [UITheme.time_text(maxf(0.0, float(g["paused_until"]) - now())), String(g.get("why_paused", "it kept failing"))]
	var p := goal_plan(g, 0, is_cat_list(which))
	if p.get("done", false):
		return "done"
	if p.has("blocked"):
		return "waiting: " + String(p["blocked"])
	if p.has("act"):
		return "next: " + String(p["why"])
	return "%s: %s" % [WorldDB.DESTINATIONS[p["dest"]]["name"], p["why"]]


## Do what the goals can do without a run (buy a blueprint or the truck engine, craft an exotic,
## deliver a contract), drop finished goals and ones whose budget is spent, and point the chef at a
## contract's faction. Called before each 8-Ball run, after it, and every few seconds while the
## 8-Ball or the crew works. Returns what it did.
func goals_tick() -> Array:
	var did := []
	if eightball.is_empty():
		return did
	memo_begin()                                 # v0.8.6
	var chef_for := ""
	var saving := 0
	_hold_acc = {}
	for which in goal_lists():
		for g in goal_list(which):
			if goal_paused(g):
				continue
			_hold_collect = which == "eb"         # v0.9.38: the materials its costed steps wait on
			var p := goal_plan(g, 0, is_cat_list(which))
			_hold_collect = false
			var guard := 0
			while p.has("act") and guard < 6:
				guard += 1
				var r := _goal_act(p)
				if r == "":
					break
				did.append(r)
				p = goal_plan(g, 0, is_cat_list(which))
			if chef_for == "" and p.has("chef"):
				chef_for = String(p["chef"])
			# v0.9.23: the first cash step on the 8-Ball's list is what the hands save for
			if which == "eb" and saving == 0 and p.has("leaf") and goal_kind(p["leaf"]) == "cash":
				saving = int((p["leaf"] as Dictionary).get("amount", 0))
	saving_for = saving
	hold_mats = _hold_acc.duplicate()
	for which in goal_lists():
		var list := goal_list(which)
		for g in list.duplicate():
			var why := ""
			if goal_kind(g) != "gear" and goal_done(g):
				why = "done"
			elif goal_budget_spent(g):
				why = "its budget (%s) is spent" % goal_budget_text(g)
			if why == "":
				continue
			list.remove_at(_index_same(list, g))
			_eb_finished += 1
			did.append("%s: %s" % [why, goal_label(g)])
			_eb_tell("%s goal %s: %s" % [list_name(which).capitalize(), "done" if why == "done" else "finished, " + why, goal_label(g)], UITheme.GOOD)
			away["goals"] = (away.get("goals", []) as Array) + [goal_label(g)]
			if goal_kind(g) == "gear":
				_order_loadout_left(g, false)       # v0.9.38
				release_order_locks()
	if not orders().is_empty():
		var matched := _check_orders()
		for m in matched:
			did.append("matched: " + String(m))
			_eb_tell("Order matched: %s. Its kit is in your loadouts." % String(m), UITheme.GOOD)
			away["goals"] = (away.get("goals", []) as Array) + ["matched: " + String(m)]
	if chef_for != "" and not chef.is_empty() and target_faction() != chef_for and sell_to(chef_for):   # v0.9.18: parks the truck
		did.append("parked the truck at %s: the chef sauces for %s" % [WorldDB.DESTINATIONS[parked]["name"], WorldDB.FACTIONS[chef_for]["name"]])
	_stash_check()
	memo_end()
	for d in did:
		_note("EIGHTBALL", d)
	if not did.is_empty():
		_commit()
	return did


func _goal_act(p: Dictionary) -> String:
	match String(p.get("act", "")):
		"engine":
			if _eb_affords(upgrade_cost("engine"), _engine_floor()) and buy_upgrade("engine"):
				return "bought the truck engine (%s)" % p["why"]
		"shed":                                         # v0.8.6
			if _eb_affords(upgrade_cost("shed"), _eb_floor()) and buy_upgrade("shed"):
				return "built the Shed up (%s)" % p["why"]
		"exo_bp":
			if buy_exotic_blueprint(String(p["exo"])):
				return "bought the %s blueprint" % ExoticDB.get_exotic(String(p["exo"]))["name"]
		"exo_craft":
			if _eb_affords(exotic_cost(String(p["exo"])), _eb_floor()):
				# v0.9.90 (C2): MY BUILD's exotic is built on the build's lane for its slot
				var mb := my_build()
				var xl := String((mb.get("lanes", {}) as Dictionary).get(build_xslot(mb), "")) if not mb.is_empty() and String(BuildAds.upgrade(mb).get("id", "")) == String(p["exo"]) else ""
				var it := craft_exotic(String(p["exo"]), xl)
				if not it.is_empty():
					return "crafted %s" % item_name(it)
		"deliver":
			if deliver_contract(String(p["fac"])):
				return "delivered the %s contract" % WorldDB.FACTIONS[p["fac"]]["name"]
		"break_spares":                                 # v0.9.6
			var got := scrap_many(spare_set_pieces().map(func(it): return int(it["uid"])))
			if int(got["n"]) > 0:
				return "broke down %d spare set piece%s for %d favor" % [int(got["n"]), "" if int(got["n"]) == 1 else "s", int(got["shards"])]
		"expand":
			if _eb_affords(expansion_cost(), _eb_floor()) and expand():
				return "opened two still plots (%s)" % p["why"]
		"key_craft":                                    # v0.9.88: a keystone is built
			if can_craft_keystone(String(p["key"])):
				var kit := craft_keystone(String(p["key"]))
				if not kit.is_empty():
					return "built %s" % item_name(kit)
		"build_still":
			var i := _free_plot()
			if i >= 0 and _eb_affords(build_still_cost(String(p["fuel"])), _eb_floor()) and build_still(i, String(p["fuel"])):
				return "built the %s still" % FuelDB.FUELS[p["fuel"]]["name"]
	return ""


## v0.9.6: the first open, empty still plot (-1 = none).
func _free_plot() -> int:
	for i in plots.size():
		if bool(plots[i]["open"]) and String(plots[i]["fuel"]) == "":
			return i
	return -1


## v0.9.6: set pieces a Blueprint Shards goal may break down: copies of a piece you have a better
## (or as good) copy of, that nobody wears, no loadout or order wants, and that aren't locked.
func spare_set_pieces() -> Array:
	var held := _held_uids()
	var sp := stash.filter(func(it): return item_set(it) != "")
	sp.sort_custom(func(a, b): return item_tier(a) * 10 + int(a.get("quality", 0)) > item_tier(b) * 10 + int(b.get("quality", 0)))
	var kept := {}
	var out := []
	for it in sp:
		var b := String(it.get("base", ""))
		if held.has(int(it["uid"])) or bool(it.get("locked", false)) or any_order_wants(it):
			kept[b] = true
			continue
		if not kept.has(b):
			kept[b] = true                  # the best spare copy stays
			continue
		out.append(it)
	return out


## The number a goal's run should move (the leaf step's).
func _goal_metric(g: Dictionary) -> float:
	match goal_kind(g):
		"farm":
			return float(g.get("spent_runs", 0))
		"key":
			return 1.0 if _owns_keystone(String(g["key"])) else 0.0
		"gear":
			var ad := BuildAds.get_ad(String(g.get("ad", "")))
			var n := 0.0
			for it in stash:
				if ad_wants(it, ad):
					n += 1.0
			return n + 100.0 * float(BuildAds.check(ad).get("have", 0))
		"rep":
			if String(g["fac"]) == "":
				var s := 0.0
				for f in open_factions():
					s += float(rep.get(f, 0.0))
				return s
			return float(rep.get(g["fac"], 0.0))
		"favor":
			return float(favor.get(g["fac"], 0.0))
		"mats":
			return float(mats.get(g["mat"], 0.0))
		"exomat":
			return float(exo_mats.get(g["mat"], 0))
		"shards":                    # (set pieces brought home move it too: the hands break the spares down)
			return float(shards) + 5.0 * float(stash.filter(func(it): return item_set(it) != "").size())
		"still":
			var bpd := String((FuelDB.FUELS[g["fuel"]].get("blueprint", {}) as Dictionary).get("dest", ""))
			return 1000.0 * (int(still_blueprints.has(g["fuel"])) + int(fuel_built(String(g["fuel"])))) + float(best_threat_at.get(bpd, 0))
		"exo", "bp":
			var ex := ExoticDB.get_exotic(String(g["exo"]))
			return float(exo_mats.get(ex.get("material", ""), 0)) + 1000.0 * _exo_owned(String(g["exo"])) + (500.0 if exotic_blueprints.has(g["exo"]) else 0.0) \
				+ float(rep.get(ex.get("faction", ""), 0.0)) + float(favor.get(ex.get("faction", ""), 0.0))
		"exo_all":
			var nx := next_exotic_to_make()
			if nx == "":
				return 100000.0 * float(_exo_owned_ids().size())
			return 100000.0 * float(_exo_owned_ids().size()) + _goal_metric({"kind": "exo", "exo": nx, "count": 1})
		"contract":
			var n := 10000.0 * int(g.get("done", 0)) + float(raw_count())
			for i in ingredients:
				n += float(ingredients[i])
			return n
		"threat":
			return float(best_threat_at.get(g["dest"], 0)) if String(g["dest"]) != "" else float(stats.get("best_threat", 0))
		"cash":
			return float(cash) + 100.0 * float(raw_count())
	return 0.0


## The start threat an 8-Ball run takes: with START THREAT on YOUR DIAL, your dial; otherwise what the
## 8-Ball picked for the run's goal.
func run_start_threat(dest: String) -> int:
	if _eb_start < 0:
		return start_threat(dest)
	var at := clampi(_eb_start, 0, start_dial_max(dest))
	if _eb_hold:
		var np := eb_new_place_start(dest)       # v0.9.84
		if np > at:
			return np
		# v0.9.76: no deeper than where the build it wears lasts (it was your best there minus 3, whatever you wore)
		at = mini(at, maxi(0, eb_hold_start(compute_loadout(), dest) - _eb_adj))
	return at


## v0.9.84: the lowest threat this kit has lasted to at any other place (-1: nowhere). The kit's own marks; a
## kit with none yet (the hands changed a part) goes by the build flown last at each place.
func eb_elsewhere(lo: Dictionary, dest: String) -> float:
	var low := -1.0
	var mine: Dictionary = _shog_entry(lo).get("hold", {})
	for d in mine:
		if String(d) != dest and (low < 0.0 or float(mine[d]) < low):
			low = float(mine[d])
	if low >= 0.0:
		return low
	for d in WorldDB.DESTINATIONS:
		if String(d) == dest:
			continue
		var l := shog_hold_last(String(d))
		if l >= 0.0 and (low < 0.0 or l < low):
			low = l
	return low


## v0.9.84: where an 8-Ball run starts at a place no build has a mark at: EB_NEW_PLACE_UNDER under the lowest
## the kit has lasted to elsewhere (-1: not such a place, or nothing to go by).
func eb_new_place_start(dest: String) -> int:
	if _eb_start < 0 or not _eb_hold or shog_hold_last(dest) >= 0.0:
		return -1
	var lo := compute_loadout()
	if shog_hold(lo, dest) >= 0.0:
		return -1
	var el := eb_elsewhere(lo, dest)
	if el < 0.0:
		return -1
	return maxi(0, int(floor(el)) - Balance.EB_NEW_PLACE_UNDER - _eb_adj)


## v0.9.76: why an 8-Ball run starts under the dial's top ("" when it does not), for the log.
func run_start_held(dest: String) -> String:
	if _eb_start < 0 or not _eb_hold:
		return ""
	if eb_new_place_start(dest) > clampi(_eb_start, 0, start_dial_max(dest)):     # v0.9.84
		return "no build has flown here yet: %d under the lowest this kit has lasted to elsewhere (%d)" % [Balance.EB_NEW_PLACE_UNDER, int(floor(eb_elsewhere(compute_loadout(), dest)))]
	var lo := compute_loadout()
	if eb_hold_start(lo, dest) - _eb_adj >= clampi(_eb_start, 0, start_dial_max(dest)):
		return ""
	var h := shog_hold(lo, dest)
	if h >= 0.0:
		return "this build lasts to about threat %d here" % int(floor(h))
	var last := shog_hold_last(dest)
	if last >= 0.0 and int(floor(last - Balance.EB_HOLD_SECS / Balance.THREAT_INTERVAL)) < int(floor(hold_for_power(kit_power(lo), dest, true))):
		return "a build the Shoggoth has not flown here: the last one lasted to about threat %d" % int(floor(last))
	return "a build the Shoggoth has not flown here: starting under what the score says it holds"


## Where the Shoggoth starts the truck: the truck setting (AUTO: what the kit holds minus 2), lowered
## for an 8-Ball run by its goal's threat cut after deaths.
func run_truck_at(dest: String) -> float:
	var t := remote_truck
	if _eb_run and _eb_truck_set > -2.0:      # v0.9.48: an instruction's own truck call
		t = _eb_truck_set
	if t < 0.0:
		t = remote_auto_trigger(dest)           # v0.9.73: AUTO stays while it is winning (it was the sheet's estimate less a margin)
		if _eb_run and _eb_truck > t:         # v0.8.6: a threat goal pushes past AUTO's margin
			t = _eb_truck
	if _eb_run and _eb_adj > 0 and t > 0.0:
		t = maxf(2.0, t - float(_eb_adj))
	return t


## v0.9.11: every 8-Ball run starts as high as it may ("push"); the old choice is gone.
func start_mode() -> String:
	return "push"


## v0.8.6: a threat goal's run starts the truck at its target, or at what the kit holds there if
## that's lower; AUTO alone stops two under what the kit holds, which a goal past your best may
## never reach. -1 for any other step.
func _goal_truck(p: Dictionary, dest: String) -> float:
	if String(p.get("start", "")) != "push":
		return -1.0
	var target := int(p.get("truck_at", (p.get("leaf", {}) as Dictionary).get("threat", 0)))     # v0.9.6: a still blueprint's threat
	if target <= 0:
		return -1.0
	if bool(remote_call.get("boss", true)) and bool(remote_call.get("crowd", true)):
		return float(target)                  # v0.9.73: the boss call and the crowd call say when it is losing; the sheet's estimate no longer cuts a goal short
	return float(mini(target, int(floor(hold_for_power(kit_power(compute_loadout()), dest, true)))))


## The start threat for an 8-Ball run at dest. v0.9.11: as high as the map's START THREAT dial may go
## (your best there minus Balance.START_THREAT_GAP), whatever the step; 2 deaths in a row lower it (adj).
func _goal_start(_p: Dictionary, dest: String, adj := 0) -> int:
	var top := start_dial_max(dest)
	return clampi(top - adj, 0, top)


## After an 8-Ball run: did its goal move? Two extracted runs in a row that didn't move it pause it;
## two deaths in a row lower its threat by 1. Its budget counts the run.
func _goal_after_run(result: Dictionary) -> void:
	var was_eb := _eb_run
	var started := run_start_threat(String(result.get("dest", destination)))
	_eb_start = -1
	_eb_hold = false
	_eb_truck = -1.0
	_eb_truck_set = -2.0
	_eb_run = false
	_restore_goal_kit()                          # v0.9.48: back into what you wore before an instruction's loadout
	var adj := _eb_adj
	_eb_adj = 0
	if not was_eb:
		return
	_away_run(result)
	_eb_stops(true)
	var abandoned := bool(result.get("abandoned", false)) or (not bool(result.get("extracted", false)) and int(result.get("hp_left", 0)) > 0)
	var died := not bool(result.get("extracted", false)) and not abandoned
	if _run_boss != "" and not abandoned:         # v0.9.90: a run for a boss's drop that killed no boss is a dry run
		_boss_run_done(_run_boss, int(result.get("bosses", 0)) > 0)
		_run_boss = ""
	elif abandoned:
		_run_boss = ""
	if not _run_leaf.is_empty() and goal_kind(_run_leaf) == "threat" and not abandoned:      # v0.9.90: and a push that did not pass your best
		_boss_run_done(String(result.get("dest", destination)), _goal_metric(_run_leaf) > _run_snap + 0.0001, "dry_push")
	if bool(result.get("gauntlet", false)):
		_run_goal = {}
		return
	if _run_goal.is_empty():
		if not abandoned:
			_fallback_after_run(result, died, adj, started)
		return
	var g := _run_goal
	var leaf := _run_leaf
	_run_goal = {}
	_run_leaf = {}
	if _index_same(goals(), g) < 0:
		return                                   # done and gone (or removed)
	if abandoned:
		return
	g["spent_runs"] = int(g.get("spent_runs", 0)) + 1
	g["spent_secs"] = float(g.get("spent_secs", 0.0)) + float(result.get("time", 0.0))
	result["goal"] = goal_label(g)
	if died:
		g["deaths"] = int(g.get("deaths", 0)) + 1
		result["goal_death"] = int(g["deaths"])
		if int(g["deaths"]) >= eb_num("death_runs"):
			g.erase("deaths")
			if _lower_threat(g, adj, started):
				result["goal_lowered"] = int(g["adj"])
			else:
				_pause_goal(g, "the pig died %d runs in a row at the lowest threat" % Balance.GOAL_DEATHS)
				result["goal_paused"] = true
		eightball["rr"] = int(eightball.get("rr", 0)) + 1      # v0.9.38: a death passes the turn too (its count is kept)
		return
	g.erase("deaths")
	eightball["rr"] = int(eightball.get("rr", 0)) + 1          # v0.9.24: the next goal's turn
	var moved := goal_done(g) or _goal_metric(leaf) > _run_snap + 0.0001
	if moved:
		g.erase("fails")
		return
	if goal_kind(leaf) in ["gear", "farm", "key"]:
		return                                   # v0.9.24: an order farming parts never pauses on luck (G1); v0.9.48: nor a farm, a hunt or a keystone
	g["fails"] = int(g.get("fails", 0)) + 1
	result["goal_fail"] = int(g["fails"])
	if int(g["fails"]) >= eb_num("fail_runs"):
		_pause_goal(g, "%d runs in a row didn't move it" % eb_num("fail_runs"))
		result["goal_paused"] = true


# ----------------------------------------------------------------------- v0.9.48: instructions
## What any instruction can carry of its own (g["set"]): start ("" the planner's, "high", "comfort" or
## a threat as text), truck (-2 the global setting, -1 AUTO, 0 only when hurt, or a threat), loadout (a
## saved loadout's name, worn for its runs and taken off after), filter (a loot filter's name), feast.
var _eb_truck_set := -2.0
var _eb_finished := 0                    # instructions finished since the 8-Ball was switched on
var _kit_before := {}                    # what you wore before an instruction's loadout


func _sanitize_goal_set(raw) -> Dictionary:
	var out := {}
	if not (raw is Dictionary):
		return out
	var st := str(raw.get("start", ""))
	if st in ["high", "comfort"] or (st.is_valid_int() and int(st) >= 0 and int(st) <= 99):
		out["start"] = st
	if raw.has("truck") and int(raw["truck"]) >= -1 and int(raw["truck"]) <= 99:
		out["truck"] = int(raw["truck"])
	if str(raw.get("loadout", "")) != "":             # (v0.9.89: an instruction's own loot filter and targeted pick went)
		out["loadout"] = str(raw["loadout"]).substr(0, 40)
	if WorldDB.FEASTS.has(str(raw.get("feast", ""))):          # v0.9.51: a feast and a targeted pick of its own
		out["feast"] = str(raw["feast"])
	return out


func set_goal_setting(g: Dictionary, key: String, value) -> void:
	var st: Dictionary = (g.get("set", {}) as Dictionary).duplicate()
	if str(value) == "" or (key == "truck" and int(value) < -1):
		st.erase(key)
	else:
		st[key] = value
	st = _sanitize_goal_set(st)
	if st.is_empty():
		g.erase("set")
	else:
		g["set"] = st
	_note("EIGHTBALL", "%s: %s = %s" % [goal_label(g), key, str(value)])
	_commit()


func goal_set_text(g: Dictionary) -> String:
	var st: Dictionary = g.get("set", {})
	var bits := []
	if st.has("start"):
		bits.append("start %s" % str(st["start"]))
	if st.has("truck"):
		bits.append("truck %s" % ("auto" if int(st["truck"]) == -1 else ("when hurt" if int(st["truck"]) == 0 else "at %d" % int(st["truck"]))))
	if st.has("loadout"):
		bits.append("loadout %s" % str(st["loadout"]))
	if st.has("feast"):
		bits.append("feast %s" % str(WorldDB.FEASTS[st["feast"]]["name"]))
	if st.has("pick"):
		bits.append("pick %s" % str(ItemDB.SLOT_NAMES.get(st["pick"], st["pick"])))
	if int(g.get("weight", 1)) > 1:
		bits.append("weight %d" % int(g["weight"]))
	return ", ".join(PackedStringArray(bits))


func _loadout_named(name: String) -> int:
	for i in loadouts.size():
		if str(loadouts[i].get("name", "")) == name:
			return i
	return -1


func _apply_goal_set(g: Dictionary, dest: String) -> void:
	_eb_truck_set = -2.0
	var st: Dictionary = g.get("set", {}) if g.get("set", {}) is Dictionary else {}
	if st.is_empty():
		return
	var top := start_dial_max(dest)
	match str(st.get("start", "")):
		"high":
			_eb_hold = false                     # v0.9.76: HIGH is the dial's top, as every run was before: you asked for it
			_eb_start = clampi(top - _eb_adj, 0, top)
		"comfort":
			_eb_hold = false
			_eb_start = clampi(int(floor(hold_for_power(kit_power(compute_loadout()), dest, true) - Balance.EB_HOLD_SECS / Balance.THREAT_INTERVAL)) - _eb_adj, 0, top)
		"":
			pass
		_:
			_eb_hold = false                     # (an instruction's own number stands)
			_eb_start = clampi(int(str(st["start"])) - _eb_adj, 0, top)
	if st.has("truck"):
		_eb_truck_set = float(int(st["truck"]))
		if int(st["truck"]) == -1:
			_eb_truck_set = remote_auto_trigger(dest)
	var li := _loadout_named(str(st.get("loadout", "")))
	if str(st.get("loadout", "")) == AUTO_KIT and wear_order().is_empty():       # v0.9.51: the strongest kit, and the fuels for the map
		_kit_before = {"eq": equipped.duplicate(), "tanks": tanks.duplicate(true)}
		_apply_plan(plan_best_power(), "auto kit for " + goal_label(g))
		auto_fuels(dest)
	elif li >= 0 and wear_order().is_empty():
		_kit_before = {"eq": equipped.duplicate(), "tanks": tanks.duplicate(true)}
		apply_loadout(li)
	# v0.9.51: its feast is cooked when you have what it takes; its pick is bought when you can pay
	var fe := str(st.get("feast", ""))
	if fe != "" and feast == "" and feast_missing(fe).is_empty():
		cook_feast(fe)


## v0.9.51: AUTO in an instruction's KIT: the strongest kit you own, and the fuels that suit the map.
const AUTO_KIT := "AUTO"


## How well a fuel suits a map's theme: its damage times what it does to the layer that grows fastest
## there (all three alike on a Balanced map).
func fuel_fit(fuel: String, dest: String) -> float:
	var f: Dictionary = FuelDB.FUELS.get(fuel, {})
	if f.is_empty():
		return 0.0
	var layer := {"armor": "mult_armor", "shield": "mult_shield", "health": "mult_health"}
	var theme := str(WorldDB.DESTINATIONS.get(dest, {}).get("theme", "balanced"))
	var m := float(f.get(layer[theme], 1.0)) if layer.has(theme) else (float(f.get("mult_armor", 1.0)) + float(f.get("mult_shield", 1.0)) + float(f.get("mult_health", 1.0))) / 3.0
	return float(f.get("dmg", 1.0)) * m


## The fuels you have a still for, best for this map first.
func fuels_for(dest: String) -> Array:
	var have: Array = FuelDB.FUELS.keys().filter(func(f): return fuel_built(f))
	have.sort_custom(func(a, b): return fuel_fit(a, dest) > fuel_fit(b, dest) if not is_equal_approx(fuel_fit(a, dest), fuel_fit(b, dest)) else str(a) < str(b))
	return have


## Load every tank mount with the best fuels for the map.
func auto_fuels(dest: String) -> Array:
	var best := fuels_for(dest)
	var on := []
	for i in tanks.size():
		if i < best.size():
			tanks[i]["fuel"] = best[i]
			on.append(best[i])
	_fix_tanks()
	_note("EQUIP", "auto fuels for %s: %s" % [dest, ", ".join(PackedStringArray(on))])
	return on


func _restore_goal_kit() -> void:
	if _kit_before.is_empty():
		return
	var eq: Dictionary = _kit_before["eq"]
	for slot in eq:
		if not find_item(int(eq[slot])).is_empty() or int(eq[slot]) == 0:
			equipped[slot] = int(eq[slot])
	tanks = (_kit_before["tanks"] as Array).duplicate(true)
	_kit_before = {}
	_commit()


## "Only when": [{k: "cash" | "stash" | "power" | "mat:<id>" | "after", op: ">" | "<", v}]. "after": v is another
## instruction's key (_goal_key); it holds once that instruction is off the list.
func _sanitize_goal_when(raw) -> Array:
	var out := []
	if not (raw is Array):
		return out
	for c in raw:
		if not (c is Dictionary):
			continue
		var k := str(c.get("k", ""))
		if k == "after":
			if str(c.get("v", "")) != "":
				out.append({"k": "after", "v": str(c["v"])})
		elif k in ["cash", "stash", "power"] or (k.begins_with("mat:") and WorldDB.MATERIALS.has(k.substr(4))):
			out.append({"k": k, "op": "<" if str(c.get("op", ">")) == "<" else ">", "v": maxf(0.0, float(c.get("v", 0)))})
	return out.slice(0, 3)


func _when_text(c: Dictionary) -> String:
	var k := str(c["k"])
	if k == "after":
		for g in goals():
			if _goal_key(g) == str(c["v"]):
				return "%s is finished" % goal_label(g)
		return "another instruction is finished"
	var name := "Sprinkles" if k == "cash" else ("the stash" if k == "stash" else ("kit power" if k == "power" else str(WorldDB.MATERIALS[k.substr(4)]["name"])))
	return "%s %s %s" % [name, "under" if str(c["op"]) == "<" else "over", UITheme.grouped(int(c["v"]))]


## "" when the instruction may run, or the first condition that is false, in words.
func goal_when_blocked(g: Dictionary) -> String:
	for c in g.get("when", []):
		var k := str(c["k"])
		if k == "after":
			if goals().any(func(o): return _goal_key(o) == str(c["v"])):
				return _when_text(c)
			continue
		var have := float(cash) if k == "cash" else (float(stash.size()) if k == "stash" else (float(kit_factors(compute_loadout())["sheet"]) if k == "power" else float(mats.get(k.substr(4), 0.0))))
		if (str(c["op"]) == "<" and not have < float(c["v"])) or (str(c["op"]) == ">" and not have > float(c["v"])):
			return _when_text(c)
	return ""


func set_goal_when(g: Dictionary, conds: Array) -> void:
	var wh := _sanitize_goal_when(conds)
	if wh.is_empty():
		g.erase("when")
	else:
		g["when"] = wh
	_commit()


func set_goal_weight(g: Dictionary, w: int) -> void:
	if w > 1:
		g["weight"] = clampi(w, 2, 5)
	else:
		g.erase("weight")
	_commit()


func _owns_keystone(kid: String) -> bool:
	return stash.any(func(it): return str(ItemDB.part_def(str(it.get("base", ""))).get("keystone", "")) == kid)


## The 8-Ball's numbers that were fixed: runs without progress before a pause, minutes paused, deaths
## in a row before the threat drops, and by how much.
const EB_NUMS := {"fail_runs": [2, [2, 3, 5]], "fail_pause_min": [20, [5, 20, 60]], "death_runs": [2, [1, 2, 3]], "death_drop": [1, [1, 2, 3]]}


func eb_num(key: String) -> int:
	var d: Array = EB_NUMS[key]
	var v := int(eightball.get(key, d[0]))
	return v if (d[1] as Array).has(v) else int(d[0])


func set_eb(key: String, value) -> void:
	if eightball.is_empty():
		return
	eightball[key] = value
	_note("EIGHTBALL", "%s: %s" % [key, str(value)])
	_commit()


## C15: a program is the 8-Ball's whole list with its order of work, saved under a name.
func save_program(name: String) -> void:
	name = name.strip_edges().to_upper().substr(0, 24)
	if name == "" or eightball.is_empty():
		return
	var progs: Array = eightball.get("programs", []) if eightball.get("programs", []) is Array else []
	var entry := {"name": name, "mode": str(eightball.get("mode", "turn")), "goals": goals().duplicate(true), "fallback": (eightball.get("fallback", {}) as Dictionary).duplicate(true)}
	for i in progs.size():
		if str(progs[i]["name"]) == name:
			progs[i] = entry
			eightball["programs"] = progs
			_commit()
			return
	if progs.size() < 12:
		progs.append(entry)
	eightball["programs"] = progs
	_note("EIGHTBALL", "program saved: %s (%d instructions)" % [name, goals().size()])
	_commit()


func load_program(name: String) -> bool:
	for pr in (eightball.get("programs", []) if eightball.get("programs", []) is Array else []):
		if str(pr["name"]) != name:
			continue
		for o in orders():                           # the orders leaving the list let go of their loadouts and locks
			_order_loadout_left(o, false)
		var list := goals()
		list.clear()
		for raw in pr.get("goals", []):
			var g: Dictionary = raw.duplicate(true) if goal_kind(raw) == "gear" else _sanitize_goal(raw)
			if not g.is_empty() and (goal_kind(g) != "gear" or not BuildAds.get_ad(str(g.get("ad", ""))).is_empty()):
				for key in ["paused_until", "paused_power", "hold", "why_paused", "fails", "deaths", "adj", "adj_power", "spent_runs", "spent_secs", "cash_spent"]:
					g.erase(key)
				list.append(g)
		eightball["mode"] = "top" if str(pr.get("mode", "turn")) == "top" else "turn"
		var fb = pr.get("fallback", {})
		eightball["fallback"] = _sanitize_goal(fb) if fb is Dictionary and not (fb as Dictionary).is_empty() else {}
		eightball["rr"] = 0
		release_order_locks()
		_note("EIGHTBALL", "program loaded: %s (%d instructions)" % [name, list.size()])
		_commit()
		return true
	return false


func remove_program(name: String) -> void:
	eightball["programs"] = (eightball.get("programs", []) as Array).filter(func(pr): return str(pr["name"]) != name)
	_commit()


## The standing instruction: what the 8-Ball does when the list is empty or every instruction waits.
func set_fallback(raw: Dictionary) -> bool:
	if eightball.is_empty():
		return false
	var g := _sanitize_goal(raw) if not raw.is_empty() else {}
	if not raw.is_empty() and (g.is_empty() or goal_kind(g) == "gear"):
		return false
	eightball["fallback"] = g
	_note("EIGHTBALL", "standing instruction: %s" % (goal_label(g) if not g.is_empty() else "none"))
	_commit()
	return true


## D3: a program as text you can copy and paste ("MMM-PROGRAM:" + base64 JSON). Orders are left out
## (they belong to a Showroom ad).
func program_to_text() -> String:
	var gs := goals().filter(func(g): return goal_kind(g) != "gear").map(func(g): return g.duplicate(true))
	var body := {"mode": str(eightball.get("mode", "turn")), "goals": gs, "fallback": eightball.get("fallback", {})}
	return "MMM-PROGRAM:" + Marshalls.utf8_to_base64(JSON.stringify(body))


func program_from_text(text: String) -> int:
	text = text.strip_edges()
	if eightball.is_empty() or not text.begins_with("MMM-PROGRAM:"):
		return -1
	var body = JSON.parse_string(Marshalls.base64_to_utf8(text.trim_prefix("MMM-PROGRAM:")))
	if not (body is Dictionary) or not (body.get("goals", []) is Array):
		return -1
	var n := 0
	for raw in body["goals"]:
		if raw is Dictionary and goal_kind(raw) != "gear" and add_goal(raw, "eb"):
			n += 1
	if str(body.get("mode", "")) in ["turn", "top"]:
		eightball["mode"] = str(body["mode"])
	if body.get("fallback", {}) is Dictionary and not (body["fallback"] as Dictionary).is_empty():
		set_fallback(body["fallback"])
	_commit()
	return n


## C16: the next `n` runs as the list stands now: [{label, dest, why}]. Nothing is changed.
func eightball_preview(n := 5) -> Array:
	var out := []
	var able := []
	for g in goals():
		if goal_paused(g):
			continue
		var p := goal_plan(g, 0, false)
		if p.has("dest"):
			able.append([g, p])
	if able.is_empty():
		var fb: Dictionary = eightball.get("fallback", {}) if eightball.get("fallback", {}) is Dictionary else {}
		var p: Dictionary = goal_plan(fb, 0, false) if not fb.is_empty() else idle_plan("eb")
		if p.has("dest"):
			out.append({"label": goal_label(fb) if not fb.is_empty() else "nothing on the list", "dest": str(p["dest"]), "why": str(p.get("why", ""))})
		return out
	var turns := []
	for a in able:
		for k in (1 if str(eightball.get("mode", "turn")) == "top" else int(a[0].get("weight", 1))):
			turns.append(a)
	for i in n:
		var a: Array = turns[0] if str(eightball.get("mode", "turn")) == "top" else turns[(int(eightball.get("rr", 0)) + i) % turns.size()]
		out.append({"label": goal_label(a[0]), "dest": str(a[1]["dest"]), "why": str(a[1].get("why", ""))})
	return out


## Lower a goal's threat by one more level (false: it can't go lower: the run started at 0 and the
## truck was already at its lowest, or only comes when the pig is hurt).
func _lower_threat(g: Dictionary, adj: int, started: int) -> bool:
	var truck := remote_truck if remote_truck >= 0.0 else remote_auto_threat(destination)
	if (truck <= 0.0 or truck - float(adj) <= 2.0) and started <= 0:
		return false
	g["adj"] = adj + eb_num("death_drop")
	g["adj_power"] = kit_power(compute_loadout())
	_note("EIGHTBALL", "%s: threat lowered by %d after %d deaths in a row" % [goal_label(g), int(g["adj"]), Balance.GOAL_DEATHS])
	notify.emit("Magic 8-Ball: the pig died %d runs in a row, so %s now runs %d threat lower" % [Balance.GOAL_DEATHS, goal_label(g), int(g["adj"])], UITheme.ACCENT)
	return true


func _pause_goal(g: Dictionary, why: String) -> void:
	g.erase("fails")
	g["paused_until"] = now() + float(eb_num("fail_pause_min")) * 60.0
	g["paused_power"] = kit_power(compute_loadout())
	g["why_paused"] = why
	_note("EIGHTBALL", "goal paused: %s (%s)" % [goal_label(g), why])
	_eb_tell("Magic 8-Ball: %s paused (%s); on to the next goal" % [goal_label(g), why], UITheme.ACCENT)


## Deaths with no goal (WHEN THE LIST IS EMPTY): the same rule on the 8-Ball's own counter; when
## even that can't go lower, it stops.
func _fallback_after_run(result: Dictionary, died: bool, adj: int, started: int) -> void:
	if not died:
		eightball.erase("fb_deaths")
		return
	eightball["fb_deaths"] = int(eightball.get("fb_deaths", 0)) + 1
	if int(eightball["fb_deaths"]) < Balance.GOAL_DEATHS:
		return
	eightball.erase("fb_deaths")
	var fake := {"adj": adj}
	if _lower_threat(fake, adj, started):
		eightball["fb_adj"] = int(fake["adj"])
		eightball["fb_adj_power"] = float(fake["adj_power"])
		result["goal_lowered"] = int(fake["adj"])
	else:
		set_eightball(false)
		result["eightball_stopped"] = true
		_eb_tell("The Magic 8-Ball stopped: the pig kept dying at the lowest threat. Switch it on again with B or on the 8-BALL tab.", UITheme.BAD)


func _fallback_adj() -> int:
	var a := int(eightball.get("fb_adj", 0))
	if a > 0 and kit_power(compute_loadout()) >= float(eightball.get("fb_adj_power", INF)) * Balance.GOAL_RESUME_POWER:
		eightball.erase("fb_adj")
		eightball.erase("fb_adj_power")
		return 0
	return a


## A crew trip for a crew goal came home: its budget counts the trip; two trips in a row that went
## wrong pause the goal.
func _crew_goal_trip(tr: Dictionary, ok: bool, secs: float, cat_id := -1) -> void:
	var key := String(tr.get("goal", ""))
	if key == "" or eightball.is_empty():
		return
	for g in (cat_goals(cat_id) if cat_id >= 0 else crew_goals()):      # (v0.9.11: the cat's own list)
		if _goal_key(g) != key:
			continue
		g["spent_runs"] = int(g.get("spent_runs", 0)) + 1
		g["spent_secs"] = float(g.get("spent_secs", 0.0)) + secs
		if ok:
			g.erase("fails")
		else:
			g["fails"] = int(g.get("fails", 0)) + 1
			if int(g["fails"]) >= Balance.GOAL_FAILS:
				_pause_goal(g, "%d trips in a row went wrong" % Balance.GOAL_FAILS)
		return


# ----------------------------------------------------------------------- settings
func set_eightball_start_mode(mode: String) -> void:
	if eightball.is_empty() or not START_MODES.has(mode):
		return
	eightball["start_mode"] = mode
	_note("EIGHTBALL", "start threat: %s" % mode)
	_commit()


func set_eightball_idle(mode: String) -> void:
	if eightball.is_empty() or not IDLE_MODES.has(mode):
		return
	eightball["idle"] = mode
	_note("EIGHTBALL", "when the list is empty: %s" % mode)
	_commit()


func set_crew_idle(mode: String) -> void:
	if eightball.is_empty() or not CREW_IDLE_MODES.has(mode):
		return
	eightball["crew_idle"] = mode
	_note("EIGHTBALL", "when the crew's list is empty: %s" % mode)
	_commit()


func set_eightball_gauntlet(on: bool) -> void:
	if eightball.is_empty():
		return
	eightball["gauntlet"] = on
	_note("EIGHTBALL", "weekly Gauntlet %s" % ("on" if on else "off"))
	_commit()


func set_eightball_temper(on: bool) -> void:
	if eightball.is_empty():
		return
	eightball["temper"] = on
	_note("EIGHTBALL", "temper worn parts %s" % ("on" if on else "off"))
	_commit()


## One reserve for every hand: the share of your Energy Sprinkles the 8-Ball (crafting, blueprints,
## the truck engine, tempering) and the Overseer never spend into.
func set_keep_cash(n: int) -> void:
	keep_cash = n if Balance.KEEP_AMOUNTS.has(n) else Balance.KEEP_DEFAULT
	_note("EIGHTBALL", "the hands keep %s" % UITheme.money(keep_cash))
	_commit()


## With TEMPER WORN PARTS on: before each 8-Ball run it tempers the parts you wear (the least
## tempered first) while it can pay without going under the reserve. Returns what it tempered.
func auto_temper() -> Array:
	var out := []
	if eightball.is_empty() or not bool(eightball.get("temper", false)):
		return out
	for n in 4:
		var best := {}
		for slot in equipped:
			var it := find_item(int(equipped[slot]))
			if can_temper(it) and _eb_affords(temper_cost(it), _eb_floor()) and (best.is_empty() or temper_level(it) < temper_level(best)):
				best = it
		if best.is_empty() or not temper(int(best["uid"])):
			break
		out.append(item_name(best))
	if not out.is_empty():
		_note("EIGHTBALL", "tempered %s" % ", ".join(PackedStringArray(out)))
		eightball["tempered"] = int(eightball.get("tempered", 0)) + out.size()
	return out


## The weekly Gauntlet: with it on, the 8-Ball's first run each week (once you can enter) is the
## Gauntlet. Returns true when it armed it.
func _eightball_gauntlet() -> bool:
	if not bool(eightball.get("gauntlet", false)) or not can_run_gauntlet() or gauntlet_armed:
		return false
	var wk := int(gauntlet_week()["week"])
	if int(eightball.get("gauntlet_week", -1)) == wk:
		return false
	eightball["gauntlet_week"] = wk
	arm_gauntlet(true)
	_note("EIGHTBALL", "this week's Gauntlet (week %d)" % wk)
	return gauntlet_armed


## A stash past Balance.STASH_WARN parts slows the Smokehouse lists down: say so once each time it
## goes over.
func _stash_check() -> void:
	if stash.size() > Balance.STASH_WARN:
		if not _stash_warned:
			_stash_warned = true
			notify.emit("Your stash holds %d parts. Past %d the Smokehouse gets slower: scrap or sell what you don't need (8-BALL > Workshop can scrap what no order wants)." % [stash.size(), Balance.STASH_WARN], UITheme.BAD)
			_note("STASH", "over %d parts (%d)" % [Balance.STASH_WARN, stash.size()])
	else:
		_stash_warned = false


## The hands' recent doings, newest last: [{t, who, text}].
## v0.9.38: the Overseer's purchases share one line a minute ("bought 9 upgrades for ◆14,200 (latest: ...)").
func _auto_log_buy(label: String, spend: int) -> void:
	var t := now()
	if not auto_log.is_empty():
		var e: Dictionary = auto_log[auto_log.size() - 1]
		if String(e["who"]) == "OVERSEER" and e.has("n") and t - float(e.get("t0", t)) < 60.0:
			e["n"] = int(e["n"]) + 1
			e["sum"] = int(e["sum"]) + spend
			e["t"] = t
			e["text"] = "bought %d upgrades for %s (latest: %s)" % [int(e["n"]), UITheme.money(float(e["sum"])), label]
			return
	auto_log.append({"t": t, "t0": t, "who": "OVERSEER", "n": 1, "sum": spend, "text": "bought %s for %s" % [label, UITheme.money(float(spend))]})
	while auto_log.size() > AUTO_LOG_MAX:
		auto_log.pop_front()


func _auto_log(who: String, text: String) -> void:
	if who == "EIGHTBALL" and _eb_run and not _run_goal.is_empty() and not text.begins_with("["):      # v0.9.48: tagged by instruction
		text = "[%s] %s" % [goal_label(_run_goal), text]
	auto_log.append({"t": now(), "who": who, "text": text})
	while auto_log.size() > AUTO_LOG_MAX:
		auto_log.pop_front()
