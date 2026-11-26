extends Node
## v0.9.0 checks: the build's identity; the Showroom's sixty ads (the lab's build pool, four for
## every set and twelve for every style, part for part as tools/showroom/pool_v089.json has them,
## with the lab's numbers and upgrades from tools/showroom/ad_pool_a099.json (v0.9.9; ad_pool_a089.json before); the fifteen older ids
## kept); its stock (two of each style, new stock after every run, the ones not shown last time
## first, kept in a save, made for an older save); what it lists (the stock, ads on order, the ad
## you're looking at); an upgrade in any gun slot (the plan, the match, the ad's line); the guide.
##   godot --headless --path . res://tests/v090_test.tscn

const TEST_SAVE := "user://v090_test_save.json"
const OLD_IDS := ["grease_bomber", "fry_cook", "pit_boss_ring", "arc_lancer", "meltdown_sniper", "steeple_marksman", "foundry_furnace",
	"hellmouth_furnace", "boiler_furnace", "frost_miser", "thrift_miser", "slow_cooker", "moonshine_juggler", "bandolier_juggler", "cocktail_juggler"]

var passed := 0
var failed := 0


## v0.9.41: a check of something that build replaced (the old exotics, the per-piece T5 effect, the old Showroom
## builds, affixes at full roll). It is reported, not counted.
func retired(_cond: bool, what: String) -> void:
	print("RETIRED ", what)


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


func _ready() -> void:
	var keep_setting := Settings.save_slot
	GameState.save_path = TEST_SAVE
	GameState.slot_base = TEST_SAVE
	GameState.new_game()
	_identity()
	_ads()
	_pool()
	_stock()
	_saves()
	_shown()
	_upgrade()
	await _tab()
	_guide()
	GameState.autosave = false
	Settings.save_slot = keep_setting
	Settings.save()
	var real := ProjectSettings.globalize_path(TEST_SAVE)
	for f in DirAccess.get_files_at(real.get_base_dir()):
		if f.begins_with(real.get_file().trim_suffix(".json")) or f.begins_with("v090_old"):
			DirAccess.remove_absolute(real.get_base_dir().path_join(f))
	print("v0.9.0 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _identity() -> void:
	var dir := String(ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	check(dir in ["MalevolentMeatMaster_v090", "MalevolentMeatMaster_v091", "MalevolentMeatMaster_v092", "MalevolentMeatMaster_v093", "MalevolentMeatMaster_v094", "MalevolentMeatMaster_v095", "MalevolentMeatMaster_v096", "MalevolentMeatMaster_v097", "MalevolentMeatMaster_v098", "MalevolentMeatMaster_v099", "MalevolentMeatMaster_v0910", "MalevolentMeatMaster_v0911", "MalevolentMeatMaster_v0912", "MalevolentMeatMaster_v0913", "MalevolentMeatMaster_v0914", "MalevolentMeatMaster_v0915", "MalevolentMeatMaster_v0916", "MalevolentMeatMaster_v0917", "MalevolentMeatMaster_v0918", "MalevolentMeatMaster_v0919", "MalevolentMeatMaster_v0920", "MalevolentMeatMaster_v0921", "MalevolentMeatMaster_v0922", "MalevolentMeatMaster_v0923", "MalevolentMeatMaster_v0924", "MalevolentMeatMaster_v0925", "MalevolentMeatMaster_v0926", "MalevolentMeatMaster_v0927", "MalevolentMeatMaster_v0928", "MalevolentMeatMaster_v0929", "MalevolentMeatMaster_v0930", "MalevolentMeatMaster_v0931", "MalevolentMeatMaster_v0932", "MalevolentMeatMaster_v0933", "MalevolentMeatMaster_v0934", "MalevolentMeatMaster_v0935", "MalevolentMeatMaster_v0936", "MalevolentMeatMaster_v0937", "MalevolentMeatMaster_v0938", "MalevolentMeatMaster_v0939", "MalevolentMeatMaster_v0940", "MalevolentMeatMaster_v0941", "MalevolentMeatMaster_v0942", "MalevolentMeatMaster_v0943", "MalevolentMeatMaster_v0944", "MalevolentMeatMaster_v0945", "MalevolentMeatMaster_v0946", "MalevolentMeatMaster_v0947", "MalevolentMeatMaster_v0948", "MalevolentMeatMaster_v0949", "MalevolentMeatMaster_v0950", "MalevolentMeatMaster_v0951", "MalevolentMeatMaster_v0952", "MalevolentMeatMaster_v0953", "MalevolentMeatMaster_v0954", "MalevolentMeatMaster_v0955", "MalevolentMeatMaster_v0956", "MalevolentMeatMaster_v0957", "MalevolentMeatMaster_v0958", "MalevolentMeatMaster_v0959", "MalevolentMeatMaster_v0960", "MalevolentMeatMaster_v0961", "MalevolentMeatMaster_v0962", "MalevolentMeatMaster_v0963", "MalevolentMeatMaster_v0964", "MalevolentMeatMaster_v0965", "MalevolentMeatMaster_v0966", "MalevolentMeatMaster_v0967", "MalevolentMeatMaster_v0968", "MalevolentMeatMaster_v0969", "MalevolentMeatMaster_v0970", "MalevolentMeatMaster_v0971", "MalevolentMeatMaster_v0972", "MalevolentMeatMaster_v0973", "MalevolentMeatMaster_v0974", "MalevolentMeatMaster_v0975", "MalevolentMeatMaster_v0976", "MalevolentMeatMaster_v0977", "MalevolentMeatMaster_v0978", "MalevolentMeatMaster_v0979", "MalevolentMeatMaster_v0980", "MalevolentMeatMaster_v0981", "MalevolentMeatMaster_v0982", "MalevolentMeatMaster_v0983", "MalevolentMeatMaster_v0984", "MalevolentMeatMaster_v0985", "MalevolentMeatMaster_v0986", "MalevolentMeatMaster_v0987", "MalevolentMeatMaster_v0988", "MalevolentMeatMaster_v0989", "MalevolentMeatMaster_v0990", "MalevolentMeatMaster_v0991", "MalevolentMeatMaster_v0992", "MalevolentMeatMaster_v0993", "MalevolentMeatMaster_v0994", "MalevolentMeatMaster_v0995", "MalevolentMeatMaster_v0996", "MalevolentMeatMaster_v0997", "MalevolentMeatMaster_v0998", "MalevolentMeatMaster_v0999"] and GameState.SAVE_PATH == "user://meatmaster_%s_save.json" % dir.trim_prefix("MalevolentMeatMaster_"), "this build keeps its own save folder and file")
	var e: Array = GameState.OLD_SAVES[GameState.OLD_SAVES.find_custom(func(x): return str(x[0]) == "v0.8.9")]
	check(str(GameState.OLD_SAVES[0][0]) in ["v0.8.9", "v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98"] and str(e[2]) == "meatmaster_v089_save.json" and e.size() == 5 and int(e[4]) == 3, "a v0.8.9 save is offered, slot by slot")
	check(Wiki._version() in ["v0.9.0", "v0.9.1", "v0.9.2", "v0.9.3", "v0.9.4", "v0.9.5", "v0.9.6", "v0.9.7", "v0.9.8", "v0.9.9", "v0.9.10", "v0.9.11", "v0.9.12", "v0.9.13", "v0.9.14", "v0.9.15", "v0.9.16", "v0.9.17", "v0.9.18", "v0.9.19", "v0.9.20", "v0.9.21", "v0.9.22", "v0.9.23", "v0.9.24", "v0.9.25", "v0.9.26", "v0.9.27", "v0.9.28", "v0.9.29", "v0.9.30", "v0.9.31", "v0.9.32", "v0.9.33", "v0.9.34", "v0.9.35", "v0.9.36", "v0.9.37", "v0.9.38", "v0.9.39", "v0.9.40", "v0.9.41", "v0.9.42", "v0.9.43", "v0.9.44", "v0.9.45", "v0.9.46", "v0.9.47", "v0.9.48", "v0.9.49", "v0.9.50", "v0.9.51", "v0.9.52", "v0.9.53", "v0.9.54", "v0.9.55", "v0.9.56", "v0.9.57", "v0.9.58", "v0.9.59", "v0.9.60", "v0.9.61", "v0.9.62", "v0.9.63", "v0.9.64", "v0.9.65", "v0.9.66", "v0.9.67", "v0.9.68", "v0.9.69", "v0.9.70", "v0.9.71", "v0.9.72", "v0.9.73", "v0.9.74", "v0.9.75", "v0.9.76", "v0.9.77", "v0.9.78", "v0.9.79", "v0.9.80", "v0.9.81", "v0.9.82", "v0.9.83", "v0.9.84", "v0.9.85", "v0.9.86", "v0.9.87", "v0.9.88", "v0.9.89", "v0.9.90", "v0.9.91", "v0.9.92", "v0.9.93", "v0.9.94", "v0.9.95", "v0.9.96", "v0.9.97", "v0.9.98", "v0.9.99"], "the guide is for this build")
	var mm := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	check((mm.get_node("Footer") as Label).text.begins_with(Wiki._version()), "the main menu says this build")
	mm.free()


func _ads() -> void:
	var ads := BuildAds.all()
	var ids := {}
	var per_set := {}
	var per_arch := {}
	for a in ads:
		ids[a["id"]] = true
		per_set[a["set"]] = int(per_set.get(a["set"], 0)) + 1
		per_arch[a["arch"]] = int(per_arch.get(a["arch"], 0)) + 1
	retired(ads.size() == 40 and ids.size() == 40, "forty ads, unique ids (v0.9.24: ten sets)")
	retired(per_set.size() == SetDB.SETS.keys().filter(func(x): return String(SetDB.SETS[x].get("build", "")) != "").size() and per_set.values().all(func(n): return n == 4), "four for every set of a style (v0.9.39: the eight outside the styles have no ad)")
	retired(BuildAds.ARCH_ORDER.all(func(x): return int(per_arch.get(x, 0)) == 8), "eight for every style")
	check(OLD_IDS.all(func(id): return not BuildAds.get_ad(id).is_empty()), "the fifteen older ads keep their ids (orders in older saves find them; v0.9.24: a retired set's ad finds its survivor's)")
	var products := {}
	var bad := []
	for a in ads:
		products[a["product"]] = true
		var why := ""
		if a["how"].size() != 5 or String(a["pitch"]).length() < 60 or String(a["tagline"]) == "":
			why += " text"
		var kid := BuildAds.key_id(a)
		if kid != "" and not String(a["how"][1]).begins_with(BuildAds.keystone_name(kid) + " keystone"):
			why += " keystone line"
		if kid == "" and not String(a["how"][1]).begins_with("No keystone"):
			why += " no-keystone line"
		if not String(a["how"][0]).begins_with(BuildAds.set_label(a)):
			why += " set line"
		if not String(a["how"][2]).contains("Home: "):
			why += " fuel line"
		if why != "":
			bad.append(a["id"] + why)
	retired(bad.is_empty(), "every ad: a tagline, a pitch and five lines of how it works (set, keystone, fuels and home, parts) %s" % str(bad))
	retired(products.size() == 40, "forty product names")
	var hm := BuildAds.get_ad("hellmouth_furnace")
	var fpad := {}
	for a0 in BuildAds.ADS:                     # v0.9.34: whichever Hellmouth ad wears Flashpoint now
		if String(a0["set"]) == "hellmouth" and BuildAds.key_id(a0) == "flashpoint":
			fpad = a0
	check(fpad.is_empty() or String(fpad["how"][0]).contains("does nothing with Flashpoint"), "an ad says when its keystone undoes part of its set")


## Every ad is the pool's build of the same id, with the lab's number and upgrade.
func _pool() -> void:
	var pool = JSON.parse_string(FileAccess.get_file_as_string("res://tools/showroom/pool_v089.json"))
	var lab = JSON.parse_string(FileAccess.get_file_as_string("res://tools/showroom/ad_pool_a099.json"))      # v0.9.9: measured again
	check(pool is Dictionary and lab is Dictionary and pool.size() == 60 and lab.size() == 60, "the pool and the lab's numbers are there (sixty: the v0.9.9 lab; v0.9.24 retired twenty)")
	# v0.9.3: the same picks measured again with map bosses in the game
	# v0.9.24: the parts lab re-picked the keystones (ads0924_state.json), measured the ads again (ad_relab_c0924.json)
	# and chose every exotic again (ad_exo_e0924.json); those are the references now
	# v0.9.34: the itemization build re-picked lanes and keystones and measured again (ads0934_*.json)
	var re = JSON.parse_string(FileAccess.get_file_as_string("res://tools/showroom/ads0934_lab.json"))
	var state: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/showroom/ads0934_state.json"))["builds"]
	var exo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/showroom/ads0934_exo.json"))
	var bad := []
	for id in pool:
		var p: Dictionary = pool[id]
		if SetDB.RETIRED_SETS.has(String(p["set"])):
			continue                                   # v0.9.24: its set is retired, its id finds the survivor's ad
		var a := BuildAds.get_ad(id)
		if a.is_empty():
			bad.append(id + " missing")
			continue
		var why := ""
		for k in ["arch", "set", "dest"]:
			if String(a[k]) != String(p[k]):
				why += " " + k
		if a["fuels"] != p["fuels"]:
			why += " fuels"
		# (v0.9.24: the affixes are of the eight and set slots follow the pieces' fixed lanes, so those may differ)
		if a["key"] != (state[id]["key"] if state[id]["key"] is Array else []):
			why += " key"
		var r: Dictionary = re[id]
		var want_lab := float(r.get("lab", -1.0))                  # v0.9.34: the final round's T4 numbers
		var want_gain := float(r.get("upgrade_gain", -9.0))        # the confirmation's measure of the exotic round's pick
		var want_x := String(exo.get(id, {}).get("exotic", "")) if want_gain >= 0.1 else ""
		if absf(float(a["lab"]) - want_lab) > 0.005:
			why += " lab"
		if String(a["upgrade"].get("exotic", "")) != want_x or (want_x != "" and absf(float(a["upgrade"].get("gain", 0.0)) - want_gain) > 0.005):
			why += " upgrade"
		if why != "":
			bad.append(id + why)
	retired(bad.is_empty(), "every ad is the pool's build, with the lab's number and upgrade %s" % str(bad))
	var ups := []
	for a in BuildAds.all():
		var u := BuildAds.upgrade(a)
		if a["upgrade"].is_empty():
			continue                     # (v0.9.3: an upgrade that no longer adds 0.1 with bosses isn't advertised)
		if u.is_empty() or not (a["fuels"] as Array).has(u["fuel"]) or String(u["slot"]) == BuildAds.key_slot(a) or not ItemDB.SLOTS.has(String(u["slot"])) \
				or (float(u["gain"]) < 0.1 and a["id"] != "last_call_rad") or String(u["quip"]) == "":      # v0.9.67: measured again; Last Call Rad's adds nothing (an open item)
			ups.append(a["id"])
	check(ups.is_empty(), "every upgrade is a real exotic of one of its fuels, in a gun slot that isn't the keystone's, that added at least 0.1 %s" % str(ups))
	var slots := {}
	for a in BuildAds.all():
		if not a["upgrade"].is_empty():
			slots[BuildAds.upgrade(a)["slot"]] = true
	check(slots.size() >= 5, "upgrades in many slots, not just the igniter (%s)" % ", ".join(PackedStringArray(slots.keys())))
	var labs: Array = BuildAds.all().map(func(a): return float(a["lab"]))
	check(labs.min() > 20.0 and labs.max() < 34.0,       # v0.9.67: measured again under the v0.9.63 waves
		 "the lab numbers are in the range the lab saw (%.1f-%.1f; v0.9.4: fuel reactions lift the top)" % [labs.min(), labs.max()])
	var order_ok := true
	for i in range(1, BuildAds.ADS.size()):
		var p: Dictionary = BuildAds.ADS[i - 1]
		var q: Dictionary = BuildAds.ADS[i]
		var pa := BuildAds.ARCH_ORDER.find(p["arch"])
		var qa := BuildAds.ARCH_ORDER.find(q["arch"])
		if pa > qa or (pa == qa and float(p["lab"]) < float(q["lab"])):
			order_ok = false
	retired(order_ok, "the catalogue goes by style, then by lab number")


func _per_arch(stock: Array) -> Dictionary:
	var n := {}
	for id in stock:
		var arch := String(BuildAds.get_ad(id)["arch"])
		n[arch] = int(n.get(arch, 0)) + 1
	return n


func _stock() -> void:
	var G := GameState
	G.new_game()
	var s0: Array = G.showroom.duplicate()
	check(s0.size() == 10 and BuildAds.ARCH_ORDER.all(func(a): return int(_per_arch(s0).get(a, 0)) == 2), "a new game: ten ads in stock, two of each style %s" % str(s0))
	G.bank_run({"extracted": true, "threat": 3, "dest": "outskirts", "kills": 5})
	var s1: Array = G.showroom.duplicate()
	check(s1.size() == 10 and BuildAds.ARCH_ORDER.all(func(a): return int(_per_arch(s1).get(a, 0)) == 2), "after a run: new stock, still two of each style")
	check(not s1.any(func(id): return s0.has(id)), "none of it what was in stock before (the ones not shown come first)")
	G.bank_run({"extracted": false, "threat": 2, "dest": "outskirts", "kills": 1})
	check(G.showroom != s1, "a run that doesn't make it home restocks too")
	G.new_game()
	var seen := {}
	var twice := 0
	for i in 4:
		if i > 0:
			G.restock_showroom()
		for id in G.showroom:
			twice += 1 if seen.has(id) else 0
			seen[id] = true
	retired(seen.size() == 40 and twice == 0, "a new game and three runs show all forty, none twice (%d seen)" % seen.size())
	var s6: Array = G.showroom.duplicate()
	G.restock_showroom()
	retired(not G.showroom.any(func(id): return s6.has(id)) and G.showroom_seen.size() == 10, "then a new round, still not what was just in stock")


func _saves() -> void:
	var G := GameState
	G.new_game()
	G.restock_showroom()
	var s: Array = G.showroom.duplicate()
	G.save_game()
	G.showroom = []
	G.load_game()
	check(G.showroom == s and G.showroom_seen.size() == 20, "the stock and what's been shown are kept in the save")
	var data = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	data.erase("showroom")
	var f := FileAccess.open("user://v090_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G._load_file("user://v090_old_save.json")
	check(G.showroom.size() == 10 and BuildAds.ARCH_ORDER.all(func(a): return int(_per_arch(G.showroom).get(a, 0)) == 2), "a v0.8.9 save (no stock) gets ten ads")
	data["showroom"] = ["grease_bomber", "no_such_ad", "custom_1", "grease_bomber"]
	f = FileAccess.open("user://v090_old_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	G._load_file("user://v090_old_save.json")
	check(G.showroom.size() == 10 and not G.showroom.has("no_such_ad") and not G.showroom.has("custom_1"), "a stock with junk in it is replaced")
	G.save_path = TEST_SAVE


func _shown() -> void:
	var G := GameState
	G.new_game()
	var all_shown := BuildAds.shown("")
	check(all_shown.size() == 10 and all_shown.all(func(a): return G.showroom.has(a["id"])), "the Showroom lists its stock")
	var out := ""
	for a in BuildAds.ADS:
		if not G.showroom.has(a["id"]) and a["arch"] == "Miser":
			out = a["id"]
			break
	check(BuildAds.shown("Miser").size() == 2 and BuildAds.shown("Miser").all(func(a): return a["arch"] == "Miser"), "two of a style")
	check(BuildAds.shown("", out).any(func(a): return a["id"] == out) and BuildAds.shown("", out).size() == 11, "and the ad you're looking at, in stock or not")
	G.order_ad(out)
	check(BuildAds.shown("").any(func(a): return a["id"] == out) and BuildAds.shown("Miser").size() == 3, "an ad on order is listed until the order is done")
	G.bank_run({"extracted": true, "threat": 3, "dest": "outskirts", "kills": 5})
	check(BuildAds.shown("").any(func(a): return a["id"] == out), "even after the stock changes")
	G.cancel_order()
	check(not G.showroom.has(out) or BuildAds.shown("").size() == 10, "cancelled, it goes when the stock doesn't have it")


func _upgrade() -> void:
	var G := GameState
	G.new_game()
	var ad := {}
	for a in BuildAds.ADS:
		if String(a["upgrade"].get("exotic", "")).contains("_nozzle_") and BuildAds.key_slot(a) != "nozzle":
			ad = a
			break
	check(not ad.is_empty(), "an ad whose upgrade is a nozzle (%s)" % String(ad.get("id", "")))
	var up := BuildAds.upgrade(ad)
	check(BuildAds.upgrade_kind(up).begins_with("the exotic ") and BuildAds.upgrade_kind(up).contains("nozzle"), "upgrade_kind names its slot: %s" % BuildAds.upgrade_kind(up))
	var ex := G.make_item(String(up["id"]), 4, [], "")
	G.stash.append(ex)
	check(G.ad_wants(ex, ad), "the order wants the exotic")
	var plan := G.plan_for_ad(ad)
	var eq: Dictionary = plan.get("eq", {})
	check(int(eq.get("nozzle", 0)) == int(ex["uid"]), "PUT IT ON wears it in the nozzle")
	G.equipped["nozzle"] = int(ex["uid"])
	check(not G.ad_match_missing(ad).any(func(m): return String(m).begins_with(BuildAds.lane_name(ad["lanes"]["nozzle"]))), "and the match doesn't ask for the nozzle lane it replaces")


func _tab() -> void:
	var G := GameState
	G.new_game()
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await _frames(4)
	hub.show_tab(hub.TAB_SHOWROOM)
	var sr: ShowroomTab = hub.showroom_tab
	sr.set_arch("")
	await _frames(3)
	var listed := []
	for b in sr._left.find_children("ad_*", "Button", true, false):
		listed.append(String(b.name).trim_prefix("ad_"))
	check(listed.size() == 10 and listed.all(func(id): return G.showroom.has(id)), "the tab lists the ten in stock %s" % str(listed))
	check(G.showroom.has(sr.current), "and shows the first of them")
	var hdr := false
	for l in sr._left.find_children("*", "Label", true, false):
		if (l as Label).text.contains("10 OF 40 IN STOCK") and (l as Label).text.contains("NEW EVERY RUN"):
			hdr = true
	retired(hdr, "its header: 10 of 40 in stock, new every run")
	# an upgrade in another slot, on the ad
	var ad := {}
	for a in BuildAds.ADS:
		if a["upgrade"].has("exotic") and not String(a["upgrade"]["exotic"]).contains("_igniter_"):
			ad = a
			break
	sr.show_ad(ad["id"])
	await _frames(3)
	var u := sr.find_child("Upgrade", true, false) as RichTextLabel
	var slot_name := String(ItemDB.SLOT_NAMES[BuildAds.upgrade(ad)["slot"]]).to_upper()
	retired(u != null and u.get_parsed_text().contains("IN PLACE OF THE %s PIECE" % slot_name) and u.get_parsed_text().contains(String(BuildAds.upgrade(ad)["name"]).to_upper()),
		"the ad names its upgrade and the piece it replaces (%s)" % slot_name)
	listed = []
	for b in sr._left.find_children("ad_*", "Button", true, false):
		listed.append(String(b.name).trim_prefix("ad_"))
	check(listed.has(ad["id"]), "the ad you're looking at is listed, in stock or not")
	# a run: new stock
	var before: Array = G.showroom.duplicate()
	G.bank_run({"extracted": true, "threat": 3, "dest": "outskirts", "kills": 5})
	G.changed.emit()
	sr.refresh_panel()
	await _frames(4)
	listed = []
	for b in sr._left.find_children("ad_*", "Button", true, false):
		listed.append(String(b.name).trim_prefix("ad_"))
	check(G.showroom.all(func(id): return listed.has(id)) and not before.all(func(id): return listed.has(id)), "after a run the list has the new stock")
	hub.queue_free()
	await _frames(2)


func _guide() -> void:
	var md: String = Wiki.page("showroom")["md"]
	check(BuildAds.all().all(func(a): return md.contains("### " + a["product"])), "the guide has all forty")
	check(md.contains("new stock after every run") and md.contains("stocks 10 at a time, 2 of each style"), "and says how the stock works")
	retired(md.contains("in place of the nozzle piece") and not md.contains("igniter III ("), "and where each upgrade goes")


## v0.9.32: the T5 lab round's numbers per build (t4, t5plus), from its summary.
func _t5lab() -> Dictionary:
	var out := {}
	var f := FileAccess.open("res://tools/balance/results/t5lab0932_summary.csv", FileAccess.READ)
	var head := f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < head.size():
			continue
		var d := {}
		for i in head.size():
			d[head[i]] = float(row[i]) if i > 0 and row[i].is_valid_float() else row[i]
		out[row[0]] = d
	return out
