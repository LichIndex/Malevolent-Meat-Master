class_name CareerLog
extends RefCounted
## v0.7.2: a whole career as one readable log, from the loaded save and its journal
## (GameState.journal, <save>.career.jsonl). Settings > DUMP CAREER LOG writes it for your save;
##   godot --headless --path . -- --dump-career=<path to a save .json> [--out=<folder>]
## writes it for any save (and its journal, if it sits beside it) without changing either.
##
## Sections: the career in numbers, milestones (with play time, run number and date), every run
## in a table, play hour by hour, the crew's trips, what the save holds now (kit, stash, stills,
## upgrades, blueprints, crew, loot filter), the economy ledger (v0.8.0: every resource earned and
## spent, by source and sink) and the whole journal as a timeline.


## Reads a journal file into entries (oldest first). Bad lines are skipped.
static func read_journal(path: String) -> Array:
	var out := []
	if not FileAccess.file_exists(path):
		return out
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return out
	while not f.eof_reached():
		var line := f.get_line().strip_edges()
		if line == "":
			continue
		var d = JSON.parse_string(line)
		if d is Dictionary and d.has("c"):
			out.append(d)
	return out


## The whole log as text, from GameState as it is now and its journal.
static func build(save_label: String = "") -> String:
	var G := GameState
	var J := read_journal(G.journal_path())
	var L := PackedStringArray()
	var now := Time.get_datetime_string_from_system(false, true)
	L.append("=== Malevolent Meat Master %s · career log · dumped %s ===" % [DebugLog._version(), now])
	L.append("save: %s" % (save_label if save_label != "" else ProjectSettings.globalize_path(G.save_path)))
	if J.is_empty():
		L.append("journal: none. This save has no history yet (it was made before v0.7.2, or nothing has happened since);")
		L.append("         below is what it holds now. Playing on with v0.7.2 or later records the rest.")
	else:
		L.append("journal: %s (%d entries, %s to %s)" % [ProjectSettings.globalize_path(G.journal_path()), J.size(), _date(float(J[0]["t"])), _date(float(J[-1]["t"]))])
	var runs := J.filter(func(e): return e["c"] == "RUN" and e.has("d"))
	var trips := J.filter(func(e): return e["c"] == "CREW" and e.has("d") and (e["d"] as Dictionary).has("planned"))
	var sessions := J.filter(func(e): return e["c"] == "SESSION")
	L.append("")
	_career(L, runs, sessions)
	L.append("")
	_milestones(L)
	L.append("")
	_runs(L, runs)
	L.append("")
	_hours(L, runs, J)
	L.append("")
	_trips(L, trips)
	L.append("")
	_now(L)
	L.append("")
	economy(L)
	L.append("")
	_timeline(L, J)
	return "\n".join(L) + "\n"


## Writes the log next to the game (the debug log's folder). Returns the file's path ("" if it couldn't).
static func dump(out_dir: String = "", save_label: String = "") -> String:
	var text := build(save_label)
	var stamp := Time.get_datetime_string_from_system(false, true).replace(":", "-").replace(" ", "_")
	var name := "career_%s_%s.log" % [stamp, DebugLog._version()]
	var p := DebugLog.write_file(name, text, out_dir)
	if p != "":
		DebugLog.event("CAREER", "career log written: %s (%d lines)" % [p, text.count("\n")])
	return p


# ======================================================================= sections
static func _career(L: PackedStringArray, runs: Array, sessions: Array) -> void:
	var G := GameState
	var s: Dictionary = G.stats
	L.append("CAREER")
	var pt := float(s.get("play_time", 0.0))
	L.append("  play time %s (counted from v0.7.2 on)%s; %d sessions in the journal" % [DebugLog.dur(pt),
		"" if runs.is_empty() else ", %s of it in runs" % DebugLog.dur(runs.reduce(func(a, e): return a + float(e["d"].get("s", 0)), 0.0)), sessions.size()])
	L.append("  runs %d: %d extracted, %d died; %s kills; best threat %d; longest run %s" % [int(s["runs"]), int(s["extractions"]), int(s["deaths"]),
		UITheme.grouped(int(s["kills"])), int(s["best_threat"]), DebugLog.dur(float(s.get("best_time", 0.0)))])
	var bt := []
	for d in WorldDB.DEST_ORDER:
		if G.best_threat_at.has(d):
			bt.append("%s %d" % [WorldDB.DESTINATIONS[d]["name"], int(G.best_threat_at[d])])
	if not bt.is_empty():
		L.append("  best threat by destination: " + ", ".join(PackedStringArray(bt)))
	L.append("  Sprinkles %s now; %s from sales (%s cuts sold), %s from cats (%d high fives), %s from the shoggoth" % [UITheme.grouped(int(G.cash)),
		UITheme.grouped(int(s.get("sales_cash", 0))), UITheme.grouped(int(s.get("cuts_sold", 0))), UITheme.grouped(int(s.get("cat_cash", 0))),
		int(s.get("cats", 0)), UITheme.grouped(int(s.get("shoggoth_cash", 0)))])
	if not runs.is_empty():
		var by_dest := {}
		for e in runs:
			var d: Dictionary = e["d"]
			var k := String(d.get("dest", "?"))
			if not by_dest.has(k):
				by_dest[k] = [0, 0, 0.0]
			by_dest[k][0] += 1
			by_dest[k][1] += 1 if bool(d.get("x", false)) else 0
			by_dest[k][2] = maxf(float(by_dest[k][2]), float(d.get("th", 0.0)))
		var parts := []
		for k in by_dest:
			parts.append("%s %d runs (%d out, best %.1f)" % [k, by_dest[k][0], by_dest[k][1], by_dest[k][2]])
		L.append("  runs in the journal by destination: " + ", ".join(PackedStringArray(parts)))
		# v0.7.3: Shoggoth Remote Control
		var rn := 0
		var rt := 0.0
		var reaten := 0
		for e in runs:
			var d: Dictionary = e["d"]
			if float(d.get("rc", 0.0)) > 0.0:
				rn += 1
				rt += float(d["rc"]) * float(d.get("s", 0.0))
				reaten += int(d.get("eaten", 0))
		if rn > 0:
			L.append("  Shoggoth Remote Control: drove in %d runs (%s at the controls), ate %d cuts" % [rn, DebugLog.dur(rt), reaten])


static func _milestones(L: PackedStringArray) -> void:
	var ms: Dictionary = GameState.stats.get("milestones", {})
	L.append("MILESTONES (play time · run · date)")
	if ms.is_empty():
		L.append("  none yet")
		return
	var keys := ms.keys()
	keys.sort_custom(func(a, b): return [not bool(ms[a].get("pre", false)), int(ms[a].get("pt", 0)), int(ms[a].get("runs", 0))] < [not bool(ms[b].get("pre", false)), int(ms[b].get("pt", 0)), int(ms[b].get("runs", 0))])
	for k in keys:
		var m: Dictionary = ms[k]
		if bool(m.get("pre", false)):
			L.append("  %-34s before the journal (had it at its start)" % String(m.get("name", k)))
		else:
			L.append("  %-34s %8s · run %-4d · %s" % [String(m.get("name", k)), DebugLog.dur(float(m.get("pt", 0))), int(m.get("runs", 0)), _date(float(m.get("t", 0)))])


## v0.9.97: the named materials a run banked (the journal's "named": {id: n}). The column counted parts kept and
## salvaged by the loot filter, which went in v0.9.86.
static func _named_n(d: Dictionary) -> int:
	var n := 0
	var nm = d.get("named", {})
	if nm is Dictionary:
		for k in nm:
			n += int(nm[k])
	return n


static func _runs(L: PackedStringArray, runs: Array) -> void:
	L.append("RUNS (%d in the journal)" % runs.size())
	if runs.is_empty():
		L.append("  none yet")
		return
	L.append("  %-5s %-11s %-7s %-12s %-4s %-10s %-6s %-6s %-6s %-9s %-8s %-5s %-6s %-7s %-10s %-4s" % ["run", "date", "played", "destination", "dial", "result", "threat", "time",
		"kills", "peak DPS", "power", "holds", "named", "cuts", "Sprinkles", "best"])
	for e in runs:
		var d: Dictionary = e["d"]
		var res := "out" if bool(d.get("x", false)) else ("left" if bool(d.get("ab", false)) else "died")      # v0.9.97: a run you walked out of
		if bool(d.get("g", false)):
			res += " G"
		if float(d.get("rc", 0.0)) > 0.0:
			res += " S%d" % int(round(float(d["rc"]) * 100.0))     # v0.7.3: the Shoggoth drove that share
		L.append("  %-5d %-11s %-7s %-12s %-4d %-10s %-6.1f %-6s %-6d %-9s %-8s %-5.1f %-6s %-7d %-10s %-4d" % [int(d.get("n", 0)), _date(float(e["t"])).substr(5, 11),
			DebugLog.dur(float(e.get("pt", 0))), String(d.get("dest", "?")).left(12), int(d.get("dial", 0)), res, float(d.get("th", 0.0)), DebugLog.dur(float(d.get("s", 0))),
			int(d.get("kl", 0)), UITheme.grouped(int(d.get("pk", 0))), UITheme.grouped(int(d.get("pw", 0))), float(d.get("hold", 0.0)),
			str(_named_n(d)), int(d.get("cuts", 0)), UITheme.grouped(int(d.get("cash", 0))), int(d.get("best", 0))])
	L.append("  (named = named materials banked; left = a run walked out of, counted with the deaths; power and holds = the crew model's kit power and the threat it should hold there; G = Gauntlet; S80 = the Shoggoth drove 80% of it)")
	# v0.9.71: each run's meter
	L.append("  damage by run (whole run | on bosses):")
	for e in runs:
		var d: Dictionary = e["d"]
		if (d.get("dmg", {}) as Dictionary).is_empty():
			continue
		L.append("    run %d: %s | %s" % [int(d.get("n", 0)), meter_line(d["dmg"]), meter_line(d.get("dmg_boss", {}))])
	# the kit as it changed: one line each time it differs from the run before
	L.append("  kit changes:")
	var last := {}
	for e in runs:
		var d: Dictionary = e["d"]
		var kit: Dictionary = d.get("kit", {})
		if kit != last:
			var diff := []
			for slot in ItemDB.SLOTS:
				if last.is_empty() or String(kit.get(slot, "")) != String(last.get(slot, "")):
					diff.append("%s=%s" % [slot, kit.get(slot, "-")])
			L.append("    from run %d: %s; tanks %s" % [int(d.get("n", 0)), ", ".join(PackedStringArray(diff)), str(d.get("tanks", []))])
			last = kit


## Play hour by hour: runs, how they went and where the money stood (from runs and the
## economy snapshots).
static func _hours(L: PackedStringArray, runs: Array, J: Array) -> void:
	L.append("BY HOUR OF PLAY")
	if J.is_empty():
		L.append("  no journal")
		return
	var hours := {}
	for e in runs:
		var h := int(float(e.get("pt", 0)) / 3600.0)
		if not hours.has(h):
			hours[h] = {"runs": 0, "out": 0, "best": 0.0, "kills": 0, "kept": 0, "filt": 0, "cash": 0, "sales": -1, "dps": 0}
		var d: Dictionary = e["d"]
		hours[h]["runs"] += 1
		hours[h]["out"] += 1 if bool(d.get("x", false)) else 0
		hours[h]["best"] = maxf(float(hours[h]["best"]), float(d.get("th", 0.0)))
		hours[h]["kills"] += int(d.get("kl", 0))
		hours[h]["kept"] += _named_n(d)
		hours[h]["cash"] = int(d.get("cash", 0))
		hours[h]["dps"] = int(d.get("pk", 0))
	for e in J:
		if e["c"] != "ECON" or not e.has("d"):
			continue
		var h := int(float(e.get("pt", 0)) / 3600.0)
		if hours.has(h):
			hours[h]["sales"] = int(e["d"].get("sales", 0))
	var keys := hours.keys()
	keys.sort()
	L.append("  %-5s %-5s %-9s %-11s %-8s %-11s %-12s %-12s" % ["hour", "runs", "extracted", "best threat", "kills", "named mats", "Sprinkles", "peak DPS"])
	for h in keys:
		var x: Dictionary = hours[h]
		L.append("  %-5d %-5d %-9d %-11.1f %-8d %-11d %-12s %-12s" % [int(h) + 1, int(x["runs"]), int(x["out"]), float(x["best"]), int(x["kills"]), int(x["kept"]),
			UITheme.grouped(int(x["cash"])), UITheme.grouped(int(x["dps"]))])


static func _trips(L: PackedStringArray, trips: Array) -> void:
	L.append("CREW TRIPS (%d in the journal)" % trips.size())
	if trips.is_empty():
		L.append("  none")
		return
	var ok := 0
	var kills := 0
	for e in trips:
		var d: Dictionary = e["d"]
		ok += 1 if bool(d.get("ok", false)) else 0
		kills += int(d.get("kills", 0))
		L.append("  %s  %-12s T%-3d %4dm  %-5s %5d of %5d kills (odds %d%%), %d parts, %d cuts  %s" % [_date(float(e["t"])).substr(5, 11), String(d.get("dest", "?")),
			int(d.get("th", 0)), int(d.get("min", 0)), "clean" if bool(d.get("ok", false)) else "WRONG", int(d.get("kills", 0)), int(d.get("planned", 0)),
			int(round(float(d.get("odds", 0.0)) * 100)), int(d.get("kept", 0)), int(d.get("cuts", 0)), String(e.get("m", "")).get_slice(" back from", 0)])
	L.append("  %d clean of %d, %s kills" % [ok, trips.size(), UITheme.grouped(kills)])


static func _now(L: PackedStringArray) -> void:
	var G := GameState
	L.append("THE SAVE NOW")
	var lo := G.compute_loadout()
	var kf := G.kit_factors(lo)
	L.append("  kit: peak DPS %s, flow %.1f/s, cone %.1f°, range %d, heat cap %d, cooling %.1f/s, %d tank%s; power %s (fire time %d%%, fuel %d%%, mix x%.2f, reach x%.2f, set and effects x%.2f)" % [
		UITheme.grouped(int(lo["peak_dps"])), float(lo["flow"]), float(lo["cone"]), int(lo["range"]), int(lo["heat_cap"]), float(lo["cool"]), lo["tanks"].size(),
		"" if lo["tanks"].size() == 1 else "s", UITheme.grouped(int(kf["power"])), int(round(float(kf["duty"]) * 100)), int(round(float(kf["fuel"]) * 100)), float(kf["mix"]), float(kf["reach"]), float(kf.get("fx", 1.0))])
	var holds := []
	for d in WorldDB.DEST_ORDER:
		if G.dest_unlocked(d):
			holds.append("%s %.1f" % [WorldDB.DESTINATIONS[d]["name"], G.hold_for_power(float(kf["power"]), d)])
	L.append("  holds about: " + ", ".join(PackedStringArray(holds)))
	for slot in ItemDB.SLOTS:
		L.append("    %-8s %s" % [slot + ":", DebugLog.item(G.find_item(int(G.equipped.get(slot, 0))))])
	for i in lo["tanks"].size():
		var p: Dictionary = lo["tanks"][i]
		L.append("    tank %d:  %s (capacity %d, regen %.1f/s)" % [i + 1, p["name"], int(p["capacity"]), float(p["regen"])])
	L.append("    armor:   %s" % G.armor_id)
	# stash
	var by_tier := {}
	var by_q := {}
	var by_slot := {}
	var sets := 0
	var keys := 0
	var locked := 0
	for it in G.stash:
		var t := G.item_tier(it)
		by_tier[t] = int(by_tier.get(t, 0)) + 1
		var q := int(it.get("quality", 0))
		by_q[q] = int(by_q.get(q, 0)) + 1
		var sl := G.item_slot(it)
		by_slot[sl] = int(by_slot.get(sl, 0)) + 1
		sets += 1 if G.item_set(it) != "" else 0
		keys += 1 if ItemDB.part_def(it.get("base", "")).has("keystone") else 0
		locked += 1 if G.is_locked(it) else 0
	var tt := []
	for t in range(0, TierTable.TOP + 1):
		if by_tier.has(t):
			tt.append("T%d %d" % [t, int(by_tier[t])])
	var qq := []
	for q in range(0, 5):
		if by_q.has(q):
			qq.append("%s %d" % [ItemDB.QUALITIES[q]["name"], int(by_q[q])])
	L.append("  stash: %d parts (%s; %s); %d set pieces, %d keystones, %d locked; by slot %s" % [G.stash.size(), ", ".join(PackedStringArray(tt)),
		", ".join(PackedStringArray(qq)), sets, keys, locked, str(by_slot)])
	L.append("  money and stock: %s Sprinkles, scrap %d, bits %d, chem %d; meat raw %d, sauced %d, smoker %d, counter %d" % [
		UITheme.grouped(int(G.cash)), int(G.mats.get("scrap", 0)), int(G.mats.get("bits", 0)), int(G.mats.get("chem", 0)),
		G.raw_count(), G.sauced_count(), G.smoker_count(), G.cooked_count()])
	var st := []
	for i in G.plots.size():
		var p: Dictionary = G.plots[i]
		if bool(p.get("open", false)) and String(p.get("fuel", "")) != "":
			st.append("%s L%d tank L%d" % [FuelDB.FUELS[p["fuel"]]["name"], int(p.get("level", 0)), int(p.get("tank_level", 0))])
	L.append("  stills: " + (", ".join(PackedStringArray(st)) if not st.is_empty() else "none"))
	var up := []
	for k in G.upgrades:
		if int(G.upgrades[k]) > 0:
			up.append("%s %d" % [k, int(G.upgrades[k])])
	L.append("  upgrades: " + ", ".join(PackedStringArray(up)))
	L.append("  blueprints: stills %s; set pieces %d; lanes %d" % [str(G.still_blueprints), G.set_blueprints.size(), G.lane_blueprints.size()])
	for e in G.crew:
		L.append("  crew: %s (%s, %s): %d trips, %d kills; kit %s" % [e["name"], e["coat"], G.crew_status(e), int(e.get("trips", 0)), int(e.get("kills", 0)), G._crew_kit_text(e)])
	L.append("  loadouts saved: %d; destination %s" % [G.loadouts.size(), G.destination])


## v0.8.0: the ledger (GameState.ledger): every resource earned and spent since it began (a save from
## before v0.8.0 starts it at zero, so "now" can be more than earned - spent), where it came from
## and where it went.
static func economy(L: PackedStringArray) -> void:
	var G := GameState
	L.append("ECONOMY (the ledger: earned and spent since v0.8.0, by source and by sink)")
	if G.ledger.is_empty():
		L.append("  nothing booked yet")
		return
	L.append("  %-16s %12s %12s %12s %10s %7s  %s" % ["resource", "earned", "spent", "now", "capped", "spent%", "from / to"])
	var ings := 0.0
	for res in ledger_order():
		if not G.ledger.has(res):
			continue
		var t := G.ledger_totals(res)
		var have := resource_now(res)
		var e := float(t["earned"])
		var sp := float(t["spent"])
		var pct_s := ("%6.0f%%" % minf(999.0, 100.0 * sp / e)) if e > 0.0 else "      -"
		var from_s := ("from " + _shares(t["in"], e)) if e > 0.0 else "from -"
		L.append("  %-16s %12s %12s %12s %10s %s  %s" % [resource_name(res), UITheme.grouped(int(e)), UITheme.grouped(int(sp)),
			UITheme.grouped(int(have)), UITheme.grouped(int(t["capped"])), pct_s, from_s])
		if sp > 0.0:
			L.append("  %-16s %12s %12s %12s %10s %7s  to   %s" % ["", "", "", "", "", "", _shares(t["out"], sp)])


## The ledger's resources in reading order: money, materials, shards, Mutagen, favor, exotic
## materials, then ingredients.
static func ledger_order() -> Array:
	var out := ["cash"] + WorldDB.MAT_ORDER + ["shards", "mutagen", "favor"] + ExoticDB.MAT_ORDER
	for k in WorldDB.INGREDIENTS:
		out.append(k)
	for k in GameState.ledger:
		if not out.has(k):
			out.append(k)
	return out


static func resource_name(res: String) -> String:
	match res:
		"cash":
			return "Sprinkles"
		"shards":
			return "shards"
		"mutagen":
			return "Mutagen"
		"favor":
			return "favor"
		"cuts":
			return "meat cuts"
	if WorldDB.MATERIALS.has(res):
		return String(WorldDB.MATERIALS[res]["name"])
	if ExoticDB.MATERIALS.has(res):
		return String(ExoticDB.MATERIALS[res]["name"])
	if WorldDB.INGREDIENTS.has(res):
		return String(WorldDB.INGREDIENTS[res]["name"])
	if RecipeDB.has(res):
		return RecipeDB.mat_name(res)
	return res


## What the save holds of a ledger resource right now.
static func resource_now(res: String) -> float:
	var G := GameState
	match res:
		"cash":
			return float(G.cash)
		"shards":
			return float(G.shards)
		"mutagen":
			return float(G.mutagen)
		"favor":
			var f := 0.0
			for k in G.favor:
				f += float(G.favor[k])
			return f
		"cuts":
			return float(G.raw_count() + G.sauced_count() + G.smoker_count() + G.cooked_count())
	if G.mats.has(res):
		return float(G.mats[res])
	if ExoticDB.MATERIALS.has(res):
		return float(G.exo_mats.get(res, 0))
	if RecipeDB.has(res):
		return float(G.named_count(res))
	return float(G.ingredients.get(res, 0))


static func _shares(d: Dictionary, total: float) -> String:
	var keys := d.keys()
	keys.sort_custom(func(a, b): return float(d[a]) > float(d[b]))
	var parts := []
	for k in keys.slice(0, 6):
		parts.append("%s %d%%" % [k, int(round(100.0 * float(d[k]) / maxf(1.0, total)))])
	if keys.size() > 6:
		parts.append("+%d more" % (keys.size() - 6))
	return ", ".join(PackedStringArray(parts))


static func _timeline(L: PackedStringArray, J: Array) -> void:
	L.append("TIMELINE (every journal entry)")
	if J.is_empty():
		L.append("  empty")
		return
	for e in J:
		var c := String(e["c"])
		var msg := String(e.get("m", ""))
		if msg == "" and e.has("d"):
			var d: Dictionary = e["d"]
			match c:
				"RUN":
					msg = "run %d at %s: %s at threat %.1f after %s, %d kills, peak DPS %s, %d named materials, %d cuts" % [int(d.get("n", 0)), d.get("dest", "?"),
						"extracted" if bool(d.get("x", false)) else ("walked out" if bool(d.get("ab", false)) else "died"), float(d.get("th", 0.0)), DebugLog.dur(float(d.get("s", 0))), int(d.get("kl", 0)),
						UITheme.grouped(int(d.get("pk", 0))), _named_n(d), int(d.get("cuts", 0))]
				"ECON":
					msg = "Sprinkles %s, sales %s, stash %d, best %d, mats %s, shards %d, mutagen %d, meat %d/%d/%d/%d, stills %s" % [UITheme.grouped(int(d.get("cash", 0))),
						UITheme.grouped(int(d.get("sales", 0))), int(d.get("stash", 0)), int(d.get("best", 0)), str(d.get("mats", {})), int(d.get("shards", 0)),
						int(d.get("mutagen", 0)), int(d.get("raw", 0)), int(d.get("sauced", 0)), int(d.get("smoker", 0)), int(d.get("counter", 0)), str(d.get("stills", []))]
				_:
					msg = JSON.stringify(d)
		L.append("  [%s] %7s  %-9s %s" % [_date(float(e["t"])), DebugLog.dur(float(e.get("pt", 0))), c, msg])


static func _date(unix: float) -> String:
	var local := int(unix) + int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	return Time.get_datetime_string_from_unix_time(local, true)


## v0.9.71: a run's meter as the journal kept it (channel -> percent), biggest first.
static func meter_line(shares: Dictionary) -> String:
	if shares.is_empty():
		return "none"
	var keys := shares.keys()
	keys.sort_custom(func(a, b): return float(shares[a]) > float(shares[b]))
	var parts := []
	for k in keys:
		parts.append("%s %d%%" % [String((DpsMeter.CHANNELS.get(k, [String(k).to_upper()]) as Array)[0]), int(shares[k])])
	return ", ".join(parts)
