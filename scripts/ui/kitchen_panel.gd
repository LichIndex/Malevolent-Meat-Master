class_name KitchenPanel
extends RefCounted
## Sauce Kitchen detail panel inside the Production tab.
## BREW: recipe + ingredient slots + taste dials, with a live price preview
## per faction. SAUCES: put ready sauce on raw meat. MEAT: raw / sauced /
## smoker / cooked stock and the shoggoth. CHEF (v0.7.5): hire a chef cat that brews and
## sauces for you for a cut of meat sales. UPGRADES: kitchen devices. CONTRACTS (v0.8.2): each
## faction's order for sauced meat, an ingredient and Sprinkles, paid in Flux. FEASTS (v0.8.2):
## a meal for the next run.

const SUBS := ["BREW", "SAUCES", "MEAT", "CONTRACTS", "FEASTS", "CHEF", "UPGRADES"]
## v0.8.2: seven tabs: short labels so none is cut off (the ids above stay as they were)
const SUB_LABELS := {"CONTRACTS": "DEALS", "FEASTS": "FEAST"}
const SUB_TIPS := {"CONTRACTS": "Faction contracts: deliver meat, an ingredient and a fee for favor and reputation", "FEASTS": "Feasts: a meal for the next run", "UPGRADES": "Kitchen upgrades", "SAUCES": "Ready sauces"}
const TASTE_COLORS := [Color("ff6a3a"), Color("ffd060"), Color("c8a070")]

var sub := "BREW"
var recipe := "basic_rub"
var ings := ["", "", ""]
var dials := [0, 0, 0]
var host
var _chef_confirm := false


func build(kit: PanelKit) -> void:
	if not GameState.recipes.has(recipe) and not GameState.recipes.is_empty():
		recipe = GameState.recipes[0]
	match sub:
		"BREW":
			_brew(kit)
		"SAUCES":
			_sauces(kit)
		"MEAT":
			_meat(kit)
		"CONTRACTS":
			_contracts(kit)
		"FEASTS":
			_feasts(kit)
		"CHEF":
			_chef(kit)
		"UPGRADES":
			_upgrades(kit)


func _slot_ings() -> Array:
	var n := int(WorldDB.RECIPES[recipe]["slots"])
	var out := []
	for i in n:
		out.append(ings[i] if i < ings.size() else "")
	return out


static func faction_fit_lines(kit: PanelKit, taste: Array) -> void:
	var now := GameState.now()
	for fac in GameState.open_factions():                 # v0.8.0: the ones whose turf is open
		var f := Market.fit(taste, fac, now)
		var band := Market.band(taste, fac, now)
		var col := UITheme.GOOD if band == "RIGHT" else (UITheme.ACCENT if band == "NEAR" else UITheme.BAD)
		var ideal := Market.ideal(fac, now)
		kit.stat("%s %d/%d/%d" % [WorldDB.FACTIONS[fac]["name"], int(ideal[0]), int(ideal[1]), int(ideal[2])], "%s x%.1f" % [band, f], col)
	kit.stat("Neutral market", "x%.2f" % Balance.NEUTRAL_FIT, UITheme.TEXT_DIM)


# ----------------------------------------------------------------------- brew
func _brew(kit: PanelKit) -> void:
	kit.header("Sauce kitchen", UITheme.ACCENT, "icon_kitchen",
		"pots %d/%d · a batch is %d portions · %s" % [GameState.pots.size(), GameState.pot_count(), Balance.BATCH_PORTIONS, UITheme.time_text(GameState.brew_time())])
	for p in GameState.pots:
		var pot: Dictionary = p
		kit.note("BREWING: %s  (%s)" % [String(WorldDB.RECIPES[pot["recipe"]]["name"]).to_upper(), Market.taste_text(pot["taste"])], UITheme.TEXT)
		var total := GameState.brew_time()
		var bar := kit.bar(0.0, 1.0, UITheme.ACCENT, 12.0)
		var lbl := kit.note("")
		var upd := func():
			var left := maxf(0.0, float(pot["end"]) - GameState.now())
			bar.set_values(clampf(1.0 - left / total, 0.0, 1.0), 1.0)
			lbl.text = "READY IN " + UITheme.time_text(left)
		upd.call()
		host.add_ticker(upd)
	if not GameState.pots.is_empty():
		kit.sep()
	if not GameState.chef.is_empty():
		kit.note("CHEF %s KEEPS THE POTS GOING (CHEF TAB). YOU CAN STILL BREW BY HAND." % String(GameState.chef["name"]).to_upper(), UITheme.GOOD)
	kit.note("RECIPE", UITheme.ACCENT)
	for rid in WorldDB.RECIPES:
		var rd: Dictionary = WorldDB.RECIPES[rid]
		var b: Array = rd["base"]
		var label := "%s  %d/%d/%d  %d SLOTS" % [String(rd["name"]).to_upper(), int(b[0]), int(b[1]), int(b[2]), int(rd["slots"])]
		if float(rd.get("value", 1.0)) > 1.0:
			label += "  x%.1f" % float(rd["value"])
		if GameState.recipes.has(rid):
			kit.list_button(label, "icon_sauce", UITheme.TEXT, _pick_recipe.bind(rid), rid == recipe)
		else:
			kit.note("LOCKED: %s (%s)" % [String(rd["name"]).to_upper(), _recipe_source(rid)])
	kit.sep()
	kit.note("INGREDIENTS (TASTE = SPICY/SWEET/SAVORY)", UITheme.ACCENT)
	var slots := _slot_ings()
	var used := {}
	for ing in slots:
		if ing != "":
			used[ing] = int(used.get(ing, 0)) + 1
	for i in slots.size():
		var row := HBoxContainer.new()
		kit.add_child(row)
		row.add_child(UITheme.icon_rect("icon_ingredient", 28))
		var ob := OptionButton.new()
		ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ob.focus_mode = Control.FOCUS_NONE
		ob.clip_text = true
		ob.add_item("(EMPTY SLOT)")
		ob.set_item_metadata(0, "")
		var sel_index := 0
		for ing in WorldDB.INGREDIENTS:
			var have := int(GameState.ingredients.get(ing, 0))
			if have <= 0 and slots[i] != ing:
				continue
			var d: Dictionary = WorldDB.INGREDIENTS[ing]
			var t: Array = d["taste"]
			ob.add_item("%s x%d  %d/%d/%d" % [String(d["name"]).to_upper(), have, int(t[0]), int(t[1]), int(t[2])])
			ob.set_item_metadata(ob.item_count - 1, ing)
			if slots[i] == ing:
				sel_index = ob.item_count - 1
		ob.select(sel_index)
		ob.item_selected.connect(_pick_ing.bind(i, ob))
		row.add_child(ob)
	for ing in used:
		if int(GameState.ingredients.get(ing, 0)) < int(used[ing]):
			kit.note("NOT ENOUGH %s FOR EVERY SLOT." % String(WorldDB.INGREDIENTS[ing]["name"]).to_upper(), UITheme.BAD)
	# taste dials
	var any_dial := false
	for ti in 3:
		var r := GameState.dial_range(ti)
		if r <= 0:
			continue
		any_dial = true
		var row := HBoxContainer.new()
		kit.add_child(row)
		var nm := UITheme.label("%s DIAL" % String(Balance.TASTES[ti]).to_upper(), UITheme.SIZE_SMALL, TASTE_COLORS[ti])
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(nm)
		var minus := UITheme.button("-")
		minus.custom_minimum_size = Vector2(40, 34)
		minus.disabled = int(dials[ti]) <= -r
		minus.pressed.connect(_dial.bind(ti, -1))
		row.add_child(minus)
		var v := UITheme.label("%+d" % int(dials[ti]), UITheme.SIZE_SMALL, UITheme.TEXT)
		v.custom_minimum_size = Vector2(44, 0)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(v)
		var plus := UITheme.button("+")
		plus.custom_minimum_size = Vector2(40, 34)
		plus.disabled = int(dials[ti]) >= r
		plus.pressed.connect(_dial.bind(ti, 1))
		row.add_child(plus)
	if not any_dial:
		kit.note("A SAUCE KITCHEN AT LEVEL 2 LETS YOU DIAL EACH TASTE UP OR DOWN BY 1 WITHOUT INGREDIENTS (1 MORE EVERY 2 LEVELS, TO %d)." % Balance.KITCHEN_DIAL_MAX)
	# preview
	var taste := GameState.recipe_taste(recipe, slots, dials)
	kit.sep()
	kit.note("RESULT: " + Market.taste_text(taste), UITheme.ACCENT)
	kit.note("TASTES CAP AT %d. WHAT EACH FACTION WANTS RIGHT NOW AND THE PRICE MULTIPLIER YOU'D GET:" % GameState.taste_cap())
	faction_fit_lines(kit, taste)
	var can := GameState.can_brew(recipe, slots)
	kit.action("BREW %d PORTIONS (%s)" % [Balance.BATCH_PORTIONS, UITheme.time_text(GameState.brew_time())], {}, _do_brew, can, "icon_sauce")
	if GameState.pots.size() >= GameState.pot_count():
		kit.note("ALL POTS ARE BUSY. A BIGGER KITCHEN ADDS POTS.", UITheme.BAD)


func _recipe_source(rid: String) -> String:
	for fac in WorldDB.FACTIONS:
		var rewards: Dictionary = WorldDB.FACTIONS[fac]["rewards"]
		for lvl in rewards:
			if rewards[lvl].get("recipe", "") == rid:
				return "%s REP %d" % [String(WorldDB.FACTIONS[fac]["name"]).to_upper(), int(lvl)]
	return "?"


func _pick_recipe(rid: String) -> void:
	recipe = rid
	Sfx.play("ui_click", -10.0)
	host.refresh_panel()


func _pick_ing(index: int, slot: int, ob: OptionButton) -> void:
	while ings.size() <= slot:
		ings.append("")
	ings[slot] = String(ob.get_item_metadata(index))
	host.refresh_panel()


func _dial(ti: int, d: int) -> void:
	var r := GameState.dial_range(ti)
	dials[ti] = clampi(int(dials[ti]) + d, -r, r)
	host.refresh_panel()


func _do_brew() -> void:
	if GameState.brew(recipe, _slot_ings(), dials):
		Sfx.play("craft", -4.0)
		GameState.notify.emit("Brewing %s: ready in %s" % [WorldDB.RECIPES[recipe]["name"], UITheme.time_text(GameState.brew_time())], UITheme.ACCENT)


# ----------------------------------------------------------------------- v0.7.5: the chef cat
func _chef(kit: PanelKit) -> void:
	var G := GameState
	var cut := int(round(GameState.chef_cut() * 100.0))
	if G.chef.is_empty():
		kit.header("Chef cat", UITheme.ACCENT, "icon_cat", "runs the kitchen for %d%% of meat sales" % cut)
		kit.note("A CHEF CAT RUNS THE KITCHEN FOR YOU. WHENEVER A POT IS FREE AND THERE'S MORE RAW MEAT THAN SAUCE ON THE WAY, IT BREWS THE BEST SAUCE IT CAN FROM YOUR RECIPES AND INGREDIENTS FOR WHOEVER BUYS YOUR MEAT. IT SAUCES RAW MEAT AS SAUCES FINISH, BEFORE IT SPOILS. IT WORKS WHILE YOU FIGHT AND WHILE THE GAME IS CLOSED.", UITheme.TEXT)
		kit.note("NO FEE UP FRONT. ITS CUT: %d%% OF EVERY MEAT SALE, FOR AS LONG AS IT WORKS HERE." % cut, UITheme.CASH)
		var b := kit.action("HIRE A CHEF CAT", {}, _hire_chef, true, "icon_cat")
		b.name = "HireChef"
		return
	var c: Dictionary = G.chef
	var art: String = WorldDB.CATS.get(c["coat"], {}).get("art", "icon_cat")
	kit.header("Chef " + String(c["name"]), UITheme.GOOD, art, "%s · takes %d%% of meat sales" % [G.chef_status().to_lower(), cut])
	var fac := Market.faction_of_dest(G.parked) if G.chef_parks() else G.target_faction()
	kit.stat("Cooks for", "the neutral market" if fac == "" else String(WorldDB.FACTIONS[fac]["name"]), UITheme.ACCENT)
	kit.stat("The truck", "parked at %s%s" % [WorldDB.DESTINATIONS[G.parked]["name"], " (the chef's pick)" if G.chef_parks() else ""])
	kit.stat("Sauces brewed", str(int(c.get("brews", 0))))
	kit.stat("Cuts sauced", str(int(c.get("sauced", 0))))
	kit.stat("Its cut so far", UITheme.money(float(c.get("paid", 0))), UITheme.CASH)
	kit.stat("Raw meat / sauce on the way", "%d / %d portions" % [G.raw_count(), G.sauce_coming()])
	var b := G.chef_best_brew(fac)
	if not b.is_empty():
		var names := []
		for ing in b["ings"]:
			if ing != "":
				names.append(String(WorldDB.INGREDIENTS[ing]["name"]))
		kit.note("ITS NEXT BREW: %s%s, TASTE %s, x%.2f FOR %s" % [String(WorldDB.RECIPES[b["recipe"]]["name"]).to_upper(),
			(" WITH " + ", ".join(PackedStringArray(names)).to_upper()) if not names.is_empty() else "", Market.taste_text(b["taste"]), float(b["fit"]),
			"THE NEUTRAL MARKET" if fac == "" else String(WorldDB.FACTIONS[fac]["name"]).to_upper()], UITheme.TEXT)
	kit.note("IT COOKS FOR WHOEVER THE TRUCK SELLS TO (WHERE IT'S PARKED), AND THE FATIGUE WITH A TASTE COUNTS, SO IT ROTATES. IT NEVER USES RARE INGREDIENTS, OR WHAT AN OPEN CONTRACT OR YOUR EVERY-RUN FEAST NEEDS; RAW MEAT PAST WHAT THE POTS CAN SAUCE IN AN HOUR (%s CUTS NOW) GOES TO THE SHOGGOTH HATCH, THE LEAST VALUABLE FIRST (FED SO FAR: %s). BUY MORE RECIPES, INGREDIENTS AND TASTE DIALS AND ITS SAUCES GET BETTER." % [UITheme.grouped(G.chef_raw_keep()), UITheme.grouped(int(c.get("fed", 0)))])
	# v0.9.18: two switches: the mode (MARKET / CONTRACTS FIRST) and the parking
	kit.sep()
	var con := G.chef_contracts_on()
	var cb := kit.action("CHEF MODE: %s" % ("CONTRACTS FIRST" if con else "MARKET"), {}, _toggle_contracts, true, "icon_meat")
	cb.name = "ChefMode"
	if con:
		kit.note("CONTRACTS FIRST: FOR EVERY FACTION'S OPEN CONTRACT IT BREWS A SAUCE THAT MEETS THE TASTE, SAUCES THAT FACTION'S CUT WITH IT, KEEPS THOSE CUTS OUT OF THE SMOKER AND THE CONTRACT'S INGREDIENT OUT OF ITS POTS, AND DELIVERS THE CONTRACT (PAYING ITS FEE) AS SOON AS IT'S ALL THERE, AS LONG AS THE FEE LEAVES WHAT THE HANDS KEEP (%s, 8-BALL). THE REST OF THE MEAT GOES TO THE MARKET. A FACTION AT THE TOP REPUTATION LEVEL IS LEFT TO YOU. DELIVERED SO FAR: %d." % [UITheme.money(G.keep_cash), int(c.get("contracts_done", 0))], UITheme.TEXT)
	else:
		kit.note("MARKET: IT BREWS WHAT THE TURF PAYS MOST FOR AND LEAVES THE CONTRACTS TO YOU. SWITCH TO CONTRACTS FIRST AND IT COOKS AND DELIVERS EVERY OPEN CONTRACT BEFORE THE MARKET (DELIVERED SO FAR: %d)." % int(c.get("contracts_done", 0)), UITheme.TEXT_DIM)
	var pk := G.chef_parks()
	var pb := kit.action("PARKS THE TRUCK: %s" % ("ON" if pk else "OFF"), {}, _toggle_parks, true, "icon_wagon")
	pb.name = "ChefParks"
	kit.note("ON: A REPUTATION OR FAVOR GOAL'S FACTION FIRST (SALES EARN REPUTATION), OTHERWISE WHOEVER PAYS THE MOST FOR WHAT'S COOKED AND COMING. IT MOVES FOR 10%% MORE, AT MOST ONCE A MINUTE. MOVES SO FAR: %d." % int(c.get("moves", 0)), UITheme.TEXT if pk else UITheme.TEXT_DIM)
	var gz := G.chef_glaze_on()
	var gb := kit.action("GOURMET SPICE GLAZE: %s (%s / POT)" % ["ON" if gz else "OFF", UITheme.money(G.chef_glaze_fee())], {}, _toggle_glaze, true, "icon_sauce")
	gb.name = "ChefGlaze"
	kit.note("WHEN TWO COMMON SPICES SIT ABOVE 50%% OF PANTRY CAP AND SPRINKLES ARE ABOVE RESERVE + ◆5,000, THE CHEF INFUSES 2 SURPLUS SPICES + GLAZE FEE INTO NEW POTS FOR x%.2f SALE VALUE. GLAZED SO FAR: %d POTS (%s)." % [
		Balance.CHEF_GLAZE_MULT, int(c.get("glazed", 0)), UITheme.money(int(c.get("glaze_spent", 0)))], UITheme.GOOD if gz else UITheme.TEXT_DIM)
	var lg := kit.action("REALLY LET %s GO?" % String(c["name"]).to_upper() if _chef_confirm else "LET THE CHEF GO", {}, _let_go, true)
	lg.name = "LetChefGo"


func _toggle_glaze() -> void:
	GameState.set_chef_glaze(not GameState.chef_glaze_on())
	Sfx.play("ui_click", -8.0)
	host._rebuild()


func _toggle_parks() -> void:
	GameState.set_chef_parks(not GameState.chef_parks())
	Sfx.play("ui_click", -8.0)
	host._rebuild()


func _toggle_contracts() -> void:
	GameState.set_chef_contracts(not GameState.chef_contracts_on())
	Sfx.play("ui_click", -8.0)
	host._rebuild()


func _hire_chef() -> void:
	GameState.hire_chef()
	Sfx.play("buy", -4.0)


func _let_go() -> void:
	if not _chef_confirm:
		_chef_confirm = true
		host._rebuild()
		return
	_chef_confirm = false
	GameState.let_chef_go()


# ----------------------------------------------------------------------- sauces
func _sauces(kit: PanelKit) -> void:
	kit.header("Ready sauces", UITheme.ACCENT, "icon_sauce", "%d raw cuts waiting · sauce locks freshness" % GameState.raw_count())
	if GameState.sauces.is_empty():
		kit.note("NO SAUCE READY. BREW ONE IN THE BREW TAB.")
	for i in GameState.sauces.size():
		var s: Dictionary = GameState.sauces[i]
		kit.sep()
		kit.note("%s · %d PORTIONS LEFT" % [String(WorldDB.RECIPES[s["recipe"]]["name"]).to_upper(), int(s["portions"])], UITheme.TEXT)
		kit.note(Market.taste_text(s["taste"]), UITheme.ACCENT)
		faction_fit_lines(kit, s["taste"])
		kit.action("SAUCE UP TO %d RAW CUTS" % mini(int(s["portions"]), GameState.raw_count()), {}, _apply.bind(i), GameState.raw_count() > 0, "icon_meat")
	kit.sep()
	kit.note("SAUCED MEAT: %d CUTS. THE SMOKER LOADS ITSELF FROM IT AND SMOKES IT, BETWEEN RUNS AND DURING THEM." % GameState.sauced_count())


func _apply(i: int) -> void:
	var n := GameState.apply_sauce(i)
	if n > 0:
		Sfx.play("craft", -6.0)
		GameState.notify.emit("Sauced %d cuts" % n, UITheme.GOOD)


# ----------------------------------------------------------------------- meat
func _meat(kit: PanelKit) -> void:
	var now := GameState.now()
	var tf := GameState.target_faction()
	kit.header("Meat locker", UITheme.ACCENT, "icon_meat", "raw → sauce → smoker → cooked → counter")
	kit.note("RAW: %d CUTS" % GameState.raw_count(), UITheme.ACCENT)
	ProductionTab.raw_lines(kit)
	if GameState.raw_count() > 0:
		kit.action("FEED SHOGGOTH  +" + UITheme.money(GameState.shoggoth_value()), {}, _shoggoth, true, "icon_meat")
		kit.note("THE SHOGGOTH PAYS x%s FOR UNSAUCED MEAT. SAUCE IT INSTEAD IF YOU CAN." % str(Balance.SHOGGOTH_MULT))
	kit.sep()
	kit.note("SAUCED: %d CUTS" % GameState.sauced_count(), UITheme.ACCENT)
	var groups := {}
	for l in GameState.sauced_meat:
		var key := "%s|%s" % [l["cut"], l["recipe"]]
		if not groups.has(key):
			groups[key] = {"qty": 0, "lot": l}
		groups[key]["qty"] += int(l["qty"])
	for key in groups:
		var g: Dictionary = groups[key]
		var lot: Dictionary = g["lot"]
		kit.stat("%d x %s" % [int(g["qty"]), WorldDB.CUTS[lot["cut"]]["name"]], "~%s EA" % UITheme.money(Market.unit_price(lot, tf, now)))
	kit.sep()
	kit.note("SMOKER: %d / %d" % [GameState.smoker_count(), GameState.smoker_capacity()], UITheme.ACCENT)
	host.smoker_status(kit)
	kit.note("LOADS THE CUTS WORTH MOST TO THE FACTION THE TRUCK IS PARKED WITH. SELL TO:")   # v0.9.18: one sell-to
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 3)
	flow.add_theme_constant_override("v_separation", 3)
	kit.add_child(flow)
	for fac in GameState.open_factions():
		var b := UITheme.button(String(WorldDB.FACTIONS[fac]["name"]).to_upper())
		b.name = "SellTo_" + String(fac)
		b.toggle_mode = true
		b.set_pressed_no_signal(tf == fac)
		b.custom_minimum_size = Vector2(0, 32)
		b.tooltip_text = "Parks the truck at %s: the counter sells there and the smoker loads the cuts %s pay most for." % [WorldDB.DESTINATIONS[GameState.faction_dest(fac)]["name"], WorldDB.FACTIONS[fac]["name"]]
		b.pressed.connect(_target.bind(fac))
		flow.add_child(b)
	kit.action("LOAD SMOKER", {}, _load, GameState.sauced_count() > 0 and GameState.smoker_count() < GameState.smoker_capacity(), "icon_smoker")
	if GameState.smoker_count() > 0:
		kit.action("UNLOAD SMOKER", {}, _unload)
	kit.sep()
	var over := 0
	for l in GameState.cooked_meat:
		if l.get("over", false):
			over += int(l["qty"])
	var pfac := Market.faction_of_dest(GameState.parked)
	kit.note("COOKED: %d CUTS (%d OVERCOOKED)" % [GameState.cooked_count(), over], UITheme.ACCENT)
	kit.note("THE TRUCK SELLS TO %s: %s." % ["THE NEUTRAL MARKET" if pfac == "" else String(WorldDB.FACTIONS[pfac]["name"]).to_upper(), GameState.market_text()], UITheme.TEXT_DIM)
	if not GameState.smoker.is_empty():
		kit.stat("The load smoking sells for about", UITheme.money(int(GameState.smoker_value(pfac, now))), UITheme.CASH)


func _shoggoth() -> void:
	var v := GameState.feed_shoggoth()
	Sfx.play("buy", -4.0)
	GameState.notify.emit("The shoggoth slurps it all down: +" + UITheme.money(v), UITheme.CASH)


func _target(fac: String) -> void:
	GameState.sell_to(fac)


func _load() -> void:
	if GameState.load_smoker() > 0:
		Sfx.play("craft", -8.0)


func _unload() -> void:
	GameState.unload_smoker()


# ----------------------------------------------------------------------- upgrades
func _upgrades(kit: PanelKit) -> void:
	kit.header("Kitchen & Pantry Upgrades", UITheme.ACCENT, "icon_kitchen", "")
	kit.note("THE DIALS REACH %d EITHER WAY (1 MORE EVERY 2 KITCHEN LEVELS, TO %d). TASTES CAP AT %d (KITCHEN LEVELS 9 AND 10 RAISE IT, TO %d)." % [
		GameState.dial_range(0), Balance.KITCHEN_DIAL_MAX, GameState.taste_cap(), Balance.TASTE_CAP + Balance.KITCHEN_CAP_LEVELS], UITheme.TEXT_DIM)
	kit.upgrade_row("kitchen")
	kit.upgrade_row("pantry")
	kit.sep()
	kit.header("Smoker & Serving Counter", UITheme.ACCENT, "icon_smoker", "")
	kit.upgrade_row("smoker")
	kit.upgrade_row("counter")


# ----------------------------------------------------------------------- v0.8.2: contracts
func _contracts(kit: PanelKit) -> void:
	var G := GameState
	kit.header("Faction contracts", UITheme.ACCENT, "icon_meat", "%d delivered · they pay favor and reputation" % int(G.stats.get("contracts", 0)))
	kit.note("EVERY FACTION WHOSE TURF IS OPEN AND WHO KNOWS YOU (REPUTATION 1+) ORDERS FROM YOU: ITS FAVOURITE CUT, SAUCED OR SMOKED (NOT OVERCOOKED) WITH ITS STRONGEST TASTE AT A LEVEL, SOME OF ONE INGREDIENT AND A FEE. IT PAYS FAVOR AND REPUTATION. A NEW ORDER COMES %d MINUTES AFTER THE LAST." % [int(Balance.CONTRACT_MINUTES)], UITheme.TEXT_DIM)
	var any := false
	for fac in WorldDB.FACTION_ORDER:
		if not G.contract_open(fac):
			continue
		any = true
		kit.sep()
		var fd: Dictionary = WorldDB.FACTIONS[fac]
		var o := G.contract_offer(fac)
		var row := HBoxContainer.new()
		row.name = "contract_" + fac
		row.add_theme_constant_override("separation", 6)
		kit.add_child(row)
		row.add_child(UITheme.icon_rect(MapTab._fac_icon(fac), 26))
		var nm := UITheme.label(String(fd["name"]).to_upper(), UITheme.SIZE_SMALL, Color(fd["color"]))
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(nm)
		if o.is_empty():
			kit.note("NEXT ORDER IN %s." % UITheme.time_text(G.contract_wait(fac)).to_upper(), UITheme.TEXT_DIM)
			continue
		var cut := String(WorldDB.CUTS[o["cut"]]["name"]).to_upper()
		var taste := String(Balance.TASTES[int(o["taste"])]).to_upper()
		kit.note("WANTS %d %s (%s %d+), %d %s AND %s. PAYS %d FAVOR AND %d REPUTATION." % [int(o["cuts"]), cut, taste, int(o["level"]),
			int(o["ing_n"]), String(WorldDB.INGREDIENTS[o["ing"]]["name"]).to_upper(), UITheme.money(int(o["cash"])), int(o["flux"]) * Balance.FLUX_FAVOR + int(G.shop_bonus("flux")) * int(o["flux"]), int(o["rep"])], UITheme.TEXT)
		var miss := G.contract_missing(fac)
		kit.note(("YOU HAVE %d OF THE CUTS: READY." % G.contract_cuts_have(o)) if miss.is_empty() else "STILL NEEDS " + ", ".join(PackedStringArray(miss)) + ".",
			UITheme.GOOD if miss.is_empty() else UITheme.TEXT_DIM)
		var b := kit.action("DELIVER", {}, _deliver.bind(fac), miss.is_empty())
		b.name = "Deliver_" + fac
		var sk := kit.action("NEW ORDER NOW", {"favor": Balance.CONTRACT_SKIP_FAVOR}, _skip.bind(fac), float(G.favor.get(fac, 0.0)) >= Balance.CONTRACT_SKIP_FAVOR)
		sk.name = "Skip_" + fac
		sk.tooltip_text = "Swap this order for a new one now, for %d of %s's favor (you have %d)." % [Balance.CONTRACT_SKIP_FAVOR, fd["name"], int(float(G.favor.get(fac, 0.0)))]
	if not any:
		kit.note("NO FACTION DEALS WITH YOU YET: WIN REPUTATION ON ITS TURF (FIGHTING THERE, OR SELLING IT MEAT IT LIKES) TO REACH LEVEL 1.", UITheme.TEXT_DIM)


func _deliver(fac: String) -> void:
	if GameState.deliver_contract(fac):
		Sfx.play("buy", -4.0)


func _skip(fac: String) -> void:
	if GameState.skip_contract(fac):
		Sfx.play("ui_click", -6.0)


# ----------------------------------------------------------------------- v0.8.2: feasts
func _feasts(kit: PanelKit) -> void:
	var G := GameState
	var cur := "NONE" if G.feast == "" else String(WorldDB.FEASTS[G.feast]["name"]).to_upper()
	kit.header("Feasts", UITheme.ACCENT, "icon_kitchen", "for the next run: %s" % cur.to_lower())
	kit.note("A FEAST COOKED FROM CUTS, TWO INGREDIENTS AND SPRINKLES GIVES THE NEXT RUN AN EDGE (NOT THE GAUNTLET). IT TAKES MORE AS YOUR BEST THREAT GROWS. EVERY RUN COOKS IT BEFORE EACH RUN (YOURS AND THE 8-BALL'S) WHENEVER YOU HAVE WHAT IT TAKES, AND IT'S COOKED BEFORE EACH RUN WHENEVER YOU HAVE WHAT IT TAKES (THE 8-BALL'S RUNS TOO).", UITheme.TEXT_DIM)
	for id in WorldDB.FEAST_ORDER:
		var f: Dictionary = WorldDB.FEASTS[id]
		var c := G.feast_cost(id)
		kit.sep()
		kit.note("%s: %s" % [String(f["name"]).to_upper(), String(f["text"]).to_upper()], UITheme.ACCENT)
		var ings := PackedStringArray()
		for ing in c["ings"]:
			ings.append("%d %s" % [int(c["ings"][ing]), String(WorldDB.INGREDIENTS[ing]["name"]).to_upper()])
		kit.note("%d %s (RAW, SAUCED OR SMOKED), %s AND %s." % [int(c["cuts"]), String(WorldDB.CUTS[c["cut"]]["name"]).to_upper(), " AND ".join(ings), UITheme.money(int(c["cash"]))], UITheme.TEXT)
		var miss := G.feast_missing(id)
		if not miss.is_empty():
			kit.note("STILL NEEDS " + ", ".join(PackedStringArray(miss)) + ".", UITheme.TEXT_DIM)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		kit.add_child(row)
		var b := UITheme.button("COOK IT")
		b.name = "Cook_" + id
		b.custom_minimum_size = Vector2(0, 34)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = G.feast != "" or not miss.is_empty()
		b.tooltip_text = "Cook it now for the next run." if G.feast == "" else "A feast is already waiting for the next run."
		b.pressed.connect(_cook.bind(id))
		row.add_child(b)
		# v0.9.17: EVERY RUN is picked here (it was on the AUTOMATION tab, which now only shows it)
		var on: bool = String(G.feast_auto) == id
		var a := UITheme.button("EVERY RUN: ON" if on else "EVERY RUN")
		a.name = "Auto_" + id
		a.custom_minimum_size = Vector2(0, 34)
		a.add_theme_font_size_override("font_size", 14)
		if on:
			a.add_theme_color_override("font_color", UITheme.GOOD)
		a.tooltip_text = "Cooked before every run (yours and the 8-Ball's) whenever you have what it takes. Press again to stop." if not on else "Cooked before every run. Press to stop."
		a.pressed.connect(func(): G.set_feast_auto("" if G.feast_auto == id else id))
		row.add_child(a)


func _cook(id: String) -> void:
	if GameState.cook_feast(id):
		Sfx.play("craft", -4.0)
		GameState.notify.emit("%s is ready for the next run" % WorldDB.FEASTS[id]["name"], UITheme.GOOD)


func _auto(id: String) -> void:
	GameState.set_feast_auto("" if GameState.feast_auto == id else id)
	Sfx.play("ui_click", -8.0)

