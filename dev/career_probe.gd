extends Node
## v0.9.90: load a save a career left (career_lab's save=) and say what the hands see: the craft plan and what each
## step costs, the plan, the needs, the next run, the kit and what waits in the stash.
##   godot --headless --path . res://dev/career_probe.tscn -- save=/abs/career.json
func _ready() -> void:
	var G = GameState
	var path := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("save="):
			path = a.substr(5)
	G.save_path = path
	G.slot_base = path
	G.autosave = false
	print("loaded ", G.load_game(), " runs ", G.stats.get("runs", 0), " best ", G.stats.get("best_threat", 0))
	var ad: Dictionary = G.my_build()
	print("MY BUILD ", ad.get("id", ""), " | cash ", G.cash, " keep ", G.keep_cash, " armor floor ", G.eb_armor_floor(), " hands floor ", G.hands_floor(), " mats ", G.mats)
	print("favor ", G.favor, " rep ", G.rep)
	print("named ", G.named, " exo ", G.exo_mats)
	print("set blueprints ", G.set_blueprints, " exotic blueprints ", G.exotic_blueprints, " armors ", G.owned_armors)
	print("status: ", G.my_build_status())
	print("--- the craft plan")
	for st in G.eightball_craft_plan(ad):
		var cost := {}
		match String(st["kind"]):
			"set":
				cost = G.craft_cost(String(st["id"]))
			"lane":
				cost = G.craft_cost(ItemDB.lane_part(String(st["id"]), 1))
			"key":
				cost = G.keystone_cost(String(st["id"]))
			"exotic":
				cost = G.exotic_cost(String(st["id"]))
			"raise":
				cost = G.forge_up_cost(G.find_item(int(st["id"])))
		print("  ", st["kind"], " ", st.get("label", st.get("id", "")), " | cost ", G.cost_text(cost), " | can afford ", G.can_afford(cost), " | above the floor ", G._eb_affords(cost, G.hands_floor()),
			" | blueprint ", G.set_blueprints.has(String(st["id"])) if String(st["kind"]) == "set" else "-")
	print("--- the plan")
	for st in G.ad_plan(ad):
		print("  ", "[x]" if st["done"] else "[ ]", " ", st["kind"], " ", String(st["text"]).to_lower(), " farm ", st["farm"], " dest ", st["dest"])
	print("--- needs")
	for n in G.ad_needs(ad):
		print("  ", n)
	var nx: Dictionary = G.eightball_next()
	print("--- next run: ", nx.get("dest", ""), " | ", (nx.get("plan", {}) as Dictionary).get("why", nx.get("reason", "")))
	var o: Dictionary = G.overseer_next()
	print("overseer next: ", o.get("label", "(nothing)"), " ", G.cost_text(o.get("cost", {})) if not o.is_empty() else "")
	print("--- worn / swap plan")
	var pl: Dictionary = G.plan_for_ad(ad)
	for slot in ItemDB.SLOTS:
		var cur: Dictionary = G.find_item(int(G.equipped.get(slot, 0)))
		var pick: Dictionary = G.find_item(int((pl["eq"] as Dictionary).get(slot, 0)))
		print("  ", slot, ": worn ", G.item_name(cur), " L", G.part_level(cur), " T", G.item_tier(cur), " | plan picks ", G.item_name(pick), " L", G.part_level(pick), " score ", "%.2f" % G.part_score(pick) if not pick.is_empty() else "")
	print("tanks ", G.tanks, " | plan tanks ", pl.get("tanks"))
	for it in G.stash:
		if G.is_exotic(it):
			print("exotic in stash: ", G.item_name(it), " slot ", G.item_slot(it), " lane ", G.item_lane(it), " T", G.item_tier(it), " q", it.get("quality"), " level ", G.part_level(it), " score ", G.part_score(it), " raise ", G.raise_step(it, ad))
	print("missing for the ad: ", G.ad_match_missing(ad))
	get_tree().quit()
