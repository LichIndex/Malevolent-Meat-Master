extends Node
## v0.8.0 economy check: what it costs to finish everything there is to buy. Starts a game with
## bottomless pockets and everything unlocked (best threat 30, every still blueprint, every
## faction at the top level), then buys it all for real, so GameState's ledger books every cost
## by sink. Prints one JSON object: {sink tag: {resource: amount}} per stage, then quits.
##
##   godot --headless --path . res://dev/sink_audit.tscn -- [out=/abs/file.json] [kits=1]
##
## Stages:
##   smokehouse   every building to its max, every expansion, a still for every fuel at max level,
##                max tank, all four attachments at max (the career bot's attachment picks)
##   kit          one endgame kit: the 7 gun slots and 3 tank mods crafted at T4 (one lane each),
##                raised to Malevolent, every affix optimized to its cap, one mutation each
##   sets         every set blueprint (shards)
##   exotics      every exotic blueprint (favor) and one craft of each
##   crew         three cats hired
## v0.8.2:
##   band         every building's second band (levels past the old max)
##   tempering    the kit's 10 parts tempered to +10
##   contracts    one contract from each of the 15 factions (at the audit's best threat)
##   feasts       one of each feast
## `kits=N` repeats the kit stage N times (one kit per build a collector might keep).

const BIG := 1.0e12


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	var gs := GameState
	gs.save_path = "user://sink_audit.json"
	gs.new_game()
	gs.autosave = false
	_refill()
	gs.stats["best_threat"] = 30
	for d in WorldDB.DEST_ORDER:
		gs.best_threat_at[d] = 30
	gs.still_blueprints = FuelDB.ORDER.duplicate()
	for f in WorldDB.FACTIONS:
		gs.rep[f] = float(Balance.REP_LEVELS[-1]) + 1.0
	var out := {}
	gs.ledger = {}
	_smokehouse()
	out["smokehouse"] = _take()
	for id in gs.upgrades:                 # v0.8.2: the second band
		while gs.buy_upgrade(id):
			pass
	out["band"] = _take()
	var kits := int(args.get("kits", "1"))
	for k in kits:
		_kit()
	out["kit"] = _take()
	if kits > 1:
		out["kit"]["kits"] = kits
	# v0.8.2: temper the last kit's parts to +10
	for it in gs.stash.slice(gs.stash.size() - 10):
		while gs.temper(int(it["uid"])):
			pass
	out["tempering"] = _take()
	for fac in WorldDB.FACTION_ORDER:
		var o := gs.contract_offer(fac)
		if o.is_empty():
			continue
		var taste := [0.0, 0.0, 0.0]
		taste[int(o["taste"])] = float(o["level"])
		gs.sauced_meat.append({"cut": o["cut"], "qty": int(o["cuts"]), "value": 4.0, "fresh": 1.0, "taste": taste, "value_mult": 1.0, "recipe": "basic_rub"})
		gs.ingredients[o["ing"]] = int(gs.ingredients.get(o["ing"], 0)) + int(o["ing_n"])
		gs.deliver_contract(fac)
	out["contracts"] = _take()
	for fid in WorldDB.FEAST_ORDER:
		var c := gs.feast_cost(fid)
		gs.raw_meat.append({"cut": c["cut"], "qty": int(c["cuts"]), "value": 4.0, "fresh": 1.0})
		for ing in c["ings"]:
			gs.ingredients[ing] = int(gs.ingredients.get(ing, 0)) + int(c["ings"][ing])
		gs.feast = ""
		gs.cook_feast(fid)
	gs.feast = ""
	out["feasts"] = _take()
	for sid in SetDB.SETS:
		for pid in SetDB.SETS[sid]["pieces"]:
			if not gs.set_blueprints.has(pid):
				gs.buy_set_blueprint(pid)
	out["sets"] = _take()
	for xid in ExoticDB.all_ids():
		gs.buy_exotic_blueprint(xid)
		gs.craft_exotic(xid)
	out["exotics"] = _take()
	for i in Balance.CREW_MAX:
		if gs.cat_queue.is_empty():
			gs.cat_queue.append("long")
		gs.hire_cat()
	out["crew"] = _take()
	var text := JSON.stringify(out, "  ")
	print(text)
	if String(args.get("out", "")) != "":
		var f := FileAccess.open(String(args["out"]), FileAccess.WRITE)
		f.store_string(text)
		f.close()
	get_tree().quit()


func _refill() -> void:
	var gs := GameState
	gs.cash = int(BIG)
	for m in WorldDB.MAT_ORDER:
		gs.mats[m] = BIG
	gs.shards = int(BIG)
	gs.mutagen = int(BIG)
	for m in ExoticDB.MAT_ORDER:
		gs.exo_mats[m] = int(BIG)
	for f in WorldDB.FACTIONS:
		gs.favor[f] = BIG
	gs.flux = int(BIG)


## The ledger's spending since the last call, {tag: {res: amount}}, and a fresh ledger.
func _take() -> Dictionary:
	var gs := GameState
	var by_tag := {}
	for res in gs.ledger:
		var o: Dictionary = gs.ledger[res]["out"]
		for tag in o:
			if not by_tag.has(tag):
				by_tag[tag] = {}
			by_tag[tag][res] = float(by_tag[tag].get(res, 0.0)) + float(o[tag])
	gs.ledger = {}
	_refill()
	return by_tag


func _smokehouse() -> void:
	var gs := GameState
	for id in gs.upgrades:
		while int(gs.upgrades[id]) < int(WorldDB.UPGRADES[id]["max"]) and gs.buy_upgrade(id):
			pass
	while gs.expand():
		pass
	var fi := 0
	for i in gs.plots.size():
		if not gs.plots[i]["open"] or fi >= FuelDB.ORDER.size():
			continue
		if String(gs.plots[i]["fuel"]) == "":
			while fi < FuelDB.ORDER.size() and gs.fuel_built(FuelDB.ORDER[fi]):
				fi += 1
			if fi >= FuelDB.ORDER.size():
				break
			gs.build_still(i, FuelDB.ORDER[fi])
			fi += 1
	for i in gs.plots.size():
		var p: Dictionary = gs.plots[i]
		if String(p["fuel"]) == "":
			continue
		while gs.upgrade_still(i):
			pass
		while gs.upgrade_tank(i):
			pass
		for sub in 4:
			var kind: String = FuelDB.SUBSLOT_KINDS[sub]
			var aid := "drip_feeder" if kind == "regen" else "potency_mixer"
			if p["attach"][sub] == null:
				gs.set_attachment(i, sub, aid)
			while gs.upgrade_attachment(i, sub):
				pass


func _kit() -> void:
	var gs := GameState
	var slots: Array = ItemDB.SLOTS + ["tankmod", "tankmod", "tankmod"]
	for slot in slots:
		var lanes := ItemDB.lanes_for_slot(slot)
		if lanes.is_empty():
			continue
		var base := ItemDB.lane_part(lanes[0], 4)
		if not ItemDB.PARTS.has(base):
			continue
		var it: Dictionary = gs.craft(base)
		if it.is_empty():
			continue
		var uid := int(it["uid"])
		while int(gs.find_item(uid)["quality"]) < 4:
			if not gs.upgrade_quality(uid):
				break
		var cur := gs.find_item(uid)
		for i in cur["affixes"].size():
			var guard := 0
			while guard < 30 and gs.can_optimize(cur, i):
				if not gs.optimize(uid, i):
					break
				guard += 1
		gs.mutate(uid)
