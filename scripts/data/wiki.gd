class_name Wiki
extends RefCounted
## v0.7.4: the game's guide, written from the live game data so it always matches the build:
## every number below comes from Balance, the content files and the data tables, and the
## prose around them reads those numbers too. Two outputs:
##   - the in-game GUIDE (GuidePanel: F1, the Smokehouse's GUIDE button, the Esc menu), one page
##     at a time, through to_bbcode();
##   - WIKI.md for the public download repo (markdown(); `godot --headless --path . --
##     --write-wiki=<file>` writes it, and the release workflow publishes it with every build).
## Pages are a small Markdown subset (### and #### headings, "- " and "  - " bullets, "1. "
## steps, **bold**, `code`, | tables |) so both outputs come from the same text.
## The game font has no dashes or curly quotes: plain ASCII, ·, •, ×, ▲, ▼ and → only.

const SITE := "https://github.com/LichIndex/MMM-Malevolent-Meat-Master"


## [{id, title, md}] in reading order.
static func pages() -> Array:
	Content.ensure_loaded()
	return [
		{"id": "start", "title": "Start here", "md": _start()},
		{"id": "runs", "title": "Runs, threat and drops", "md": _runs()},
		{"id": "gun", "title": "The flamethrower", "md": _gun()},
		{"id": "parts", "title": "Parts and lanes", "md": _parts()},
		{"id": "sets", "title": "Sets", "md": _sets()},
		{"id": "exotics", "title": "Exotic parts", "md": _exotics()},
		{"id": "fuels", "title": "Fuels and stills", "md": _fuels()},
		{"id": "reactions", "title": "Fuel reactions", "md": _reactions()},
		{"id": "mutants", "title": "Mutants", "md": _mutants()},
		{"id": "places", "title": "Destinations and factions", "md": _places()},
		{"id": "meat", "title": "Meat, sauce and selling", "md": _meat()},
		{"id": "smokehouse", "title": "The Smokehouse", "md": _smokehouse()},
		{"id": "cats", "title": "Cats and the crew", "md": _cats()},
		{"id": "automation", "title": "Automation: the 8-Ball and the hands", "md": _automation()},
		{"id": "endgame", "title": "Endgame", "md": _endgame()},
		{"id": "prestige", "title": "A New Truck (the prestige)", "md": _prestige()},
		{"id": "showroom", "title": "The Showroom (tested builds)", "md": _showroom()},
		{"id": "help", "title": "Saves, settings and logs", "md": _help()},
	]


static func page(id: String) -> Dictionary:
	for p in pages():
		if p["id"] == id:
			return p
	return {}


## The whole wiki as one Markdown file (the download repo's WIKI.md).
static func markdown() -> String:
	var ps := pages()
	var L := PackedStringArray()
	L.append("# Malevolent Meat Master %s: the wiki" % _version())
	L.append("")
	L.append("Everything in the game, from the game's own data (written by the build you can download, so the numbers match it). The same pages are in the game: press **F1**, or **GUIDE** in the Smokehouse or the Esc menu. [Download the game](%s#readme)." % SITE)
	L.append("")
	for p in ps:
		L.append("- [%s](#%s)" % [p["title"], _anchor(p["title"])])
	for p in ps:
		L.append("")
		L.append("## " + String(p["title"]))
		L.append("")
		L.append(String(p["md"]).strip_edges())
	L.append("")
	return _squeeze("\n".join(L))


## At most one blank line in a row.
static func _squeeze(s: String) -> String:
	while s.contains("\n\n\n"):
		s = s.replace("\n\n\n", "\n\n")
	return s


static func write(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(markdown())
	f.close()
	return true


static func _anchor(title: String) -> String:
	var out := ""
	for c in title.to_lower():
		if c == " ":
			out += "-"
		elif (c >= "a" and c <= "z") or (c >= "0" and c <= "9") or c == "-":
			out += c
	return out


static func _version() -> String:
	var n := String(ProjectSettings.get_setting("application/config/name", ""))
	var i := n.rfind(" v")
	return n.substr(i + 1) if i >= 0 else ""


# ======================================================================= BBCode (the in-game GUIDE)
const H3 := "ffb43b"
const H4 := "ffd27a"
const EM := "ffc95a"
const DIM := "a8977c"
const TH_BG := "3a2c22"
const ROW_BG := "241b15"
const ROW_BG2 := "1c1511"


static func to_bbcode(md: String) -> String:
	var out := PackedStringArray()
	var lines := _squeeze(md.strip_edges()).split("\n")
	var i := 0
	var num := RegEx.create_from_string("^(\\d+)\\. (.*)$")
	while i < lines.size():
		var line: String = lines[i]
		if line.begins_with("|"):
			var rows := []
			while i < lines.size() and String(lines[i]).begins_with("|"):
				rows.append(lines[i])
				i += 1
			out.append(_bb_table(rows))
			continue
		i += 1
		var m := num.search(line)
		if line.begins_with("#### "):
			out.append("[font_size=19][color=#%s]%s[/color][/font_size]" % [H4, _bb_inline(line.substr(5))])
		elif line.begins_with("### "):
			out.append("[font_size=24][color=#%s]%s[/color][/font_size]" % [H3, _bb_inline(line.substr(4))])
		elif line.begins_with("## "):
			out.append("[font_size=28][color=#%s]%s[/color][/font_size]" % [H3, _bb_inline(line.substr(3))])
		elif line.begins_with("  - "):
			out.append("[indent][indent]· %s[/indent][/indent]" % _bb_inline(line.substr(4)))
		elif line.begins_with("- "):
			out.append("[indent]• %s[/indent]" % _bb_inline(line.substr(2)))
		elif m:
			out.append("[indent]%s. %s[/indent]" % [m.get_string(1), _bb_inline(m.get_string(2))])
		else:
			out.append(_bb_inline(line))
	return "\n".join(out)


static func _bb_cells(row: String) -> Array:
	var s := row.strip_edges()
	if s.begins_with("|"):
		s = s.substr(1)
	if s.ends_with("|"):
		s = s.left(s.length() - 1)
	var cells := []
	for c in s.split("|"):
		cells.append(String(c).strip_edges())
	return cells


static func _bb_table(rows: Array) -> String:
	var head := _bb_cells(rows[0])
	var t := "[table=%d]" % head.size()
	for c in head:
		t += "[cell bg=#%s padding=6,3,6,3][color=#%s]%s[/color][/cell]" % [TH_BG, H4, _bb_inline(c)]
	var n := 0
	for r in range(1, rows.size()):
		var cells := _bb_cells(rows[r])
		if cells.all(func(c): return String(c).replace("-", "").replace(":", "") == ""):
			continue
		n += 1
		for k in head.size():
			var c: String = cells[k] if k < cells.size() else ""
			t += "[cell bg=#%s padding=6,3,6,3]%s[/cell]" % [ROW_BG if n % 2 == 1 else ROW_BG2, _bb_inline(c.replace("<br>", "\n"))]
	return t + "[/table]"


## Inline Markdown to BBCode: escape brackets first, then **bold** and `code`.
static func _bb_inline(s: String) -> String:
	s = _plain(s)
	s = s.replace("[", "\u0001").replace("]", "\u0002")
	s = s.replace("\u0001", "[lb]").replace("\u0002", "[rb]")
	var b := RegEx.create_from_string("\\*\\*(.+?)\\*\\*")
	s = b.sub(s, "[color=#%s]$1[/color]" % EM, true)
	var c := RegEx.create_from_string("`([^`]+)`")
	s = c.sub(s, "[color=#%s]$1[/color]" % DIM, true)
	var link := RegEx.create_from_string("\\[lb\\]([^\\[]+?)\\[rb\\]\\(([^)]+)\\)")
	s = link.sub(s, "$1", true)
	return s


## Characters the game font doesn't have.
static func _plain(s: String) -> String:
	return s.replace("–", "-").replace("—", "-").replace("’", "'").replace("‘", "'").replace("“", "\"").replace("”", "\"") \
		.replace("…", "...").replace("±", "+/-").replace("≈", "~").replace("≥", ">=").replace("≤", "<=")


# ======================================================================= small helpers
static func _n(v: float) -> String:
	if is_equal_approx(v, round(v)):
		return str(int(round(v)))
	var s := "%.2f" % v
	while s.ends_with("0"):
		s = s.left(s.length() - 1)
	return s


static func _p(v: float, signed := true) -> String:
	var n := int(round(v * 100.0))
	return ("%+d%%" % n) if signed else ("%d%%" % n)


static func _pp(v: float) -> String:
	## a small percentage with up to two decimals (0.15%)
	return _n(v * 100.0) + "%"


static func _x(v: float) -> String:
	return "×" + _n(v)


static func _money(v: float) -> String:
	return "◆" + UITheme.grouped(int(round(v)))


static func _mat(id: String) -> String:
	if id == "cash":
		return "Energy Sprinkles"
	if id == "shards":
		return "favor (Blueprint Shards before v0.9.26)"
	if id == "mutagen":
		return "Chemicals (Mutagen before v0.9.26)"
	if ExoticDB.MATERIALS.has(id):
		return String(ExoticDB.MATERIALS[id]["name"])
	return String(WorldDB.MATERIALS.get(id, {}).get("name", id))


static func _cost(c: Dictionary) -> String:
	var parts := []
	if c.has("cash"):
		parts.append(_money(float(c["cash"])))
	for k in c:
		if k != "cash":
			parts.append("%s %s" % [UITheme.grouped(int(c[k])), _mat(k)])
	return " + ".join(PackedStringArray(parts))


static func _table(head: Array, rows: Array) -> String:
	var L := PackedStringArray()
	L.append("")              # a table right after a list line would join the list on GitHub
	L.append("| " + " | ".join(PackedStringArray(head.map(func(h): return str(h)))) + " |")
	L.append("|" + "---|".repeat(head.size()))
	for r in rows:
		L.append("| " + " | ".join(PackedStringArray((r as Array).map(func(c): return str(c).replace("|", "/")))) + " |")
	return "\n".join(L)


static func _dest(id: String) -> String:
	return String(WorldDB.DESTINATIONS.get(id, {}).get("name", id))


static func _fuel(id: String) -> String:
	return String(FuelDB.FUELS.get(id, {}).get("name", id))


static func _slot(id: String) -> String:
	return String(ItemDB.SLOT_NAMES.get(id, id))


static func _q(i: int) -> String:
	return String(ItemDB.QUALITIES[clampi(i, 0, ItemDB.QUALITIES.size() - 1)]["name"])


static func _stat_value(stat: String, v: float) -> String:
	var sd: Dictionary = ItemDB.STATS.get(stat, {})
	if sd.is_empty():
		return _n(v)
	if bool(sd["pct"]):
		return _p(v)
	return ("%+d" % int(round(v))) if is_equal_approx(v, round(v)) else ("%+.1f" % v)


static func _line_text(l: Dictionary) -> String:
	var sd: Dictionary = ItemDB.STATS.get(l["stat"], {})
	var txt := _stat_value(l["stat"], float(l["amount"])) + " " + String(sd.get("label", l["stat"])).to_lower()
	if float(l.get("step", 0.0)) != 0.0:
		txt += " (%s a tier)" % _stat_value(l["stat"], float(l["step"]))
	return txt


static func _main_stat(p: Dictionary) -> String:
	match String(p["slot"]):
		"line": return "%s flow/s" % _n(float(p["flow"]))
		"nozzle": return "%d° cone, %d range" % [int(p["cone"]), int(p["range"])]
		"chassis":
			var cap := float(Balance.CHASSIS_CAPACITY[clampi(int(p.get("tier", 0)), 0, 5)])
			return "%d tank mount%s%s" % [int(p["mounts"]), "" if int(p["mounts"]) == 1 else "s", (", %s capacity" % _p(cap)) if cap > 0.0 else ""]
		"pump": return "%s flow" % _p(float(p["pressure"]))
		"igniter": return "%s burn duration" % _p(float(p["burn_pct"]))
		"filter": return "%s stack damage" % _p(float(p["potency_pct"]))
		"shroud": return "%d heat cap, cools %d/s" % [int(p["heat_cap"]), int(p["cool"])]
	return ""


static func _sets_at(dest: String) -> Array:
	var out := []
	for sid in SetDB.SETS:
		if String(SetDB.SETS[sid]["dest"]) == dest:
			out.append(String(SetDB.SETS[sid]["name"]))
	return out


## v0.9.88: a set's pieces are built from its home's elite material (they dropped there before).
static func _set_where(sid: String) -> String:
	var home := RecipeDB.set_home(sid)
	if home == "":
		return "built at the Workbench"
	return "built with %s, from the %s" % [RecipeDB.mat_name(RecipeDB.place_id(home)), _dest(home)]


static func _taste(t: Array) -> String:
	return "%d / %d / %d" % [int(t[0]), int(t[1]), int(t[2])]


# ======================================================================= pages
static func _start() -> String:
	var L := PackedStringArray()
	L.append("You're a pig with a flamethrower. You fight mutants for their meat, get out alive, turn the meat into sauced, smoked barbecue and sell it from your food truck. The money and materials you bring home build a better flamethrower, so you can go deeper, where the meat is worth more.")
	L.append("")
	L.append("### The loop")
	L.append("1. **Fight.** Pick a destination on the **Map** tab and press **FIGHT**. Hold the left mouse button to burn: every drop of fuel that lands sets a burn on the mutant, and the burns pile up. The threat climbs a level every %d s, and so does what they drop." % int(Balance.THREAT_INTERVAL))
	L.append("2. **Get out.** Press **E** to start the truck. Its engine takes %d s to catch; survive until then and everything comes home. Die and the run's meat is lost, with part of its materials." % int(Balance.EXTRACTION_TIME))
	L.append("3. **Sauce.** In **Production > Kitchen**, brew a sauce from a recipe and ingredients and put it on your raw meat. Raw meat spoils over real time; sauced meat doesn't.")
	L.append("4. **Smoke.** The smoker on the truck smokes sauced meat: a full load in %d s of a run, and at half that speed between runs, even with the game closed." % int(Balance.COOK_TIME))
	L.append("5. **Sell.** The truck's counter sells cooked meat in real time (also while you fight or the game is closed) to whoever's turf it's parked on. A sauce that suits their taste pays more. This is where **Energy Sprinkles** (◆, the money) come from.")
	L.append("6. **Build.** Fuel stills, better parts at the Workbench, sets, yard upgrades. Then push deeper.")
	L.append("")
	L.append("### Controls")
	L.append(_table(["Action", "Key"], [
		["Aim", "Mouse (or W/S, arrow keys)"],
		["Burn (hold)", "Left mouse or Space"],
		["Next tank / pick a tank", "Q or the mouse wheel / 1 to 4"],
		["Start the truck", "E"],
		["Shoggoth Remote Control (it plays for you)", "R"],
		["Flamethrower sheet", "Tab or C"],
		["This guide", "F1"],
		["Pause / menu", "Esc or P"],
		["Fullscreen", "F11 or Alt+Enter"]]))
	L.append("")
	L.append("### What you collect")
	L.append(_table(["Resource", "Where it comes from", "What it's for"], [
		["Energy Sprinkles (◆)", "Selling smoked meat; Persian and Tabby cats", "Nearly everything"],
		["Scrap Metal", "Mutants with armor; scrapping parts; the Salvage Yard", "Chassis, pumps, shrouds, the truck"],
		["Mutant Bits", "Mutants with neither armor nor a shield (they drop Bits, Scrap or Chemicals at even odds); the Salvage Yard", "Fuel lines, nozzles, the kitchen"],
		["Chemicals", "Mutants with shields; the Salvage Yard", "Igniters, filters, stills"],
		["Sauce ingredients", "Mutants (%s a kill), cats, faction shops" % _p(Balance.INGREDIENT_DROP_CHANCE, false), "Sauces"],
		["Favor (a faction's)", "Fighting on its turf; its contracts; its map's boss; breaking down its set's pieces; Siamese and Blue cats", "Its exotic blueprints, its set's blueprints, affix and behavior re-rolls while parked there"],
		["Harry Berries", "Selling the truck (a New Truck); the first time each build is finished", "The Needless Complexity Emporium"]]))
	L.append("")
	L.append("**Three currencies** (v0.9.26): Energy Sprinkles, favor and Harry Berries. Blueprint Shards, Mutagen and Flux are gone: what paid Shards (set blueprints, the third re-roll rung) costs favor with the place's or the set's faction, and what paid them (set pieces broken down, cats) pays that favor; Mutagen is **Chemicals** (%d a Mutagen: elites past threat 15 drop them, scrapping Mutated and Malevolent parts gives them, behaviors and tempers cost them); a contract's or a boss's Flux is **favor** (%d a Flux). An old save's Shards, Mutagen and Flux turn into favor and Chemicals as it loads." % [Balance.MUTAGEN_CHEM, Balance.FLUX_FAVOR])
	L.append("")
	L.append("### A first hour")
	L.append("- **The tabs open in order with what you've done** (v0.9.20): LOADOUT and MAP from the start; **CRAFT** at your first run that gets out (v0.9.89: it waited for a salvaged part, and since v0.9.88 nothing drops one, so a new game's CRAFT tab stayed shut until run 12 or threat 8); **PRODUCTION** at your first raw meat; **REFINE** at best threat %d, where tier 2 opens, or at your first Mutated part; **CREW** at your first hire; the **SHOWROOM** at threat 6 or after %d runs (v0.9.91: it was 12 with every other tab, which is 25 minutes in which no build could be ordered); **8-BALL** when you hire the Magic 8-Ball (the Map tab's line). A line beside the tabs says what opens the next, with the note below it in its tooltip. A tab once open stays open, a link into a tab opens it, and a game with 12 runs or best threat 8 has them all (an older save loses nothing)." % [int(Balance.TIER_UNLOCK[2]), int(Balance.SHOWROOM_RUNS)])
	L.append("- Fight at the **Smokehouse Outskirts**, start the truck while you're still comfortable, and bring the meat home. A short run that gets out beats a long one that doesn't.")
	L.append("- Brew **Basic Rub** or **Backyard Glaze** with whatever ingredients you have, sauce the meat, and let the smoker and counter turn it into ◆.")
	L.append("- Build better parts in the **Craft** tab, from ◆ and what the mutants drop, and buy **armor** in the Loadout tab. Scrap a part you have outgrown: half of what went into it comes back.")
	L.append("- Reach threat %d anywhere to open the **Rust Flats**; threat %d opens tier 2 parts." % [int(WorldDB.DESTINATIONS["rust_flats"]["unlock"]["threat"]), int(Balance.TIER_UNLOCK[2])])
	L.append("- Watch the heat bar. At 100% you have a choice (v0.9.25): hold on and the gun **redlines**, firing at half flow while the heat burns the pig (1 armor a second, then HP), or let go and it locks out for 2 s while it vents. A hold from cold lasts about 15 s.")
	return "\n".join(L)


static func _runs() -> String:
	var L := PackedStringArray()
	L.append("### Threat")
	L.append("- The threat rises one level every **%d s**. Each destination grows mutants' health, armor and shields by its own rate a level (see Destinations), and on top of that every pool toughens %s a level up to threat %d and %s a level after it." % [
		int(Balance.THREAT_INTERVAL), _x(float(Balance.CURVE[0][1])), int(Balance.CURVE[0][0]), _x(float(Balance.CURVE[1][1]))])
	L.append("- **The waves** (v0.9.63). Mutants come in waves with a lull between: %d waves a minute, %d mutant%s a wave at threat 0 and one more every %d threat levels, up to %d arriving together. Never more than %d ordinary mutants are alive at once (a wave waits for room). They walk %s faster a level (up to %s)." % [
		int(Balance.WAVES_PER_MIN), Balance.WAVE_START, "" if Balance.WAVE_START == 1 else "s", int(Balance.WAVE_GROW_EVERY), Balance.WAVE_CAP, Balance.ALIVE_CAP,
		_p(Balance.SPEED_GROWTH_PER_THREAT, false), _x(Balance.SPEED_GROWTH_CAP)])
	L.append("- **Fewer, tougher mutants.** A run gets harder because each mutant is tougher, not because more come: every pool gains %s of itself a threat level for the first %d levels (×%s by threat %d), on top of the growth above. The horn's wave is the one big crowd: %d at once." % [
		_p(Balance.TOUGH_PER_THREAT, false), int(Balance.TOUGH_LEVELS), _n(snappedf(Balance.wave_tough(Balance.TOUGH_LEVELS), 0.01)), int(Balance.TOUGH_LEVELS), Balance.HORN_WAVE])
	L.append("- **Bites.** A mutant that reaches the truck stands there (it can still be burnt) and waits its turn: mutants bite one at a time, a heart each, never sooner than **%s s** after the last one. An ordinary mutant is spent by its bite; a boss stays and takes its turn again. A mutant stands %s s at the truck before its first bite." % [
		_n(Balance.BITE_EVERY), _n(Balance.BITE_WINDUP)])
	L.append("- Meat is worth **%s of its base value per threat level**, so staying longer pays, until it doesn't." % _p(Balance.MEAT_VALUE_PER_THREAT))
	L.append("- Your best threat anywhere opens part tiers: T2 at %d, T3 at %d, T4 at %d, and T5 (crafted only; v0.9.28) at %d." % [int(Balance.TIER_UNLOCK[2]), int(Balance.TIER_UNLOCK[3]), int(Balance.TIER_UNLOCK[4]), int(Balance.TIER_UNLOCK[5])])
	L.append("")
	L.append(_materials())
	L.append("")
	L.append("### What mutants drop")
	L.append(_table(["Drop", "Chance a kill", "Notes"], [
		["Raw meat", "%s (elites always, 2 cuts)" % _p(Balance.MEAT_DROP_CHANCE, false), "Each mutant has its own cut. Worth its base × (1 + %s × threat level)." % _n(Balance.MEAT_VALUE_PER_THREAT)],
		["Materials", "%s for each kind it carries, × the destination's bias (elites always, ×3)" % _p(Balance.MAT_DROP_CHANCE, false),
			"Armor → Scrap Metal, shields → Chemicals, health only → Mutant Bits. 1 each, +1 every 6 threat levels."],
		["Sauce ingredients", "%s (elites twice that)" % _p(Balance.INGREDIENT_DROP_CHANCE, false), "From the destination's own mix."],
		["Its kind's material", "1 kill in %s" % ", ".join(PackedStringArray(RecipeDB.MUTANT_ORDER.map(func(t): return "%d (%s)" % [int(RecipeDB.DROP_ONE_IN[t]), String(RecipeDB.MUTANT[t])]))), "v0.9.88: no part drops. See Materials and recipes above."],
		["The place's material", "Elites: %s a threat level of the run" % _n(RecipeDB.PLACE_PER_LEVEL), "The next elite you kill carries it, so a run's count does not hang on luck."],
		["The boss's trophy, Black Ichor", "Every boss its trophy; Black Ichor 1 boss in %d (in %d from threat %d, always from %d)" % [int(RecipeDB.ICHOR_ONE_IN[0][1]), int(RecipeDB.ICHOR_ONE_IN[1][1]), int(RecipeDB.ICHOR_ONE_IN[1][0]), int(RecipeDB.ICHOR_ONE_IN[2][0])], "Both are named on the feed, with a sound."],
		["Elite Chemicals", "Elites past threat 15: %s (%d a drop)" % [_p(EndgameDB.MUTAGEN_ELITE_CHANCE, false), Balance.MUTAGEN_CHEM], ""],
		["Still blueprint", "Reach the threat shown on the Map at that destination, then get out", "A new fuel (see Fuels)."]]))
	L.append("")
	L.append("- Since mutants come fewer and tougher, each ordinary one's chances above count for the crowd it stands in for, so a minute at a threat level pays what it did before v0.9.63's waves (×%s at threat 0, ×%s at threat 6, ×%s from threat 12). At most %s of a wave are elites; past that each elite carries the loot of the ones that could not come." % [
		_n(snappedf(Balance.loot_weight(0.0), 0.1)), _n(snappedf(Balance.loot_weight(6.0), 0.1)), _n(snappedf(Balance.loot_weight(12.0), 0.1)), _p(Balance.ELITE_SHARE_MAX, false)])
	L.append("- **No part drops** (v0.9.88): every part is built (Starting out > Materials and recipes). Meat, Scrap, Bits, Chemicals, ingredients and exotic materials drop as they did.")
	L.append("")
	L.append("### Elites")
	L.append("- %s chance a spawn, +%s a threat level. They have %s the pools and an ELITE tag." % [_pp(Balance.ELITE_CHANCE_BASE), _pp(Balance.ELITE_CHANCE_PER_THREAT), _x(Balance.ELITE_POOL_MULT)])
	L.append("- **Waves are announced** (v0.9.25): %d s before a wave comes, the right edge of the screen says what is in it (shielded in blue, armored in orange, flesh in pink) and, when another tank you carry does more to it, which to swap to. The swap is the read: a fuel on the wrong pool is **x0.25** (Lard, Napalm and Fryer Oil on shields or armor, Thermite on shields, Ion Gel on armor; they were x0.4 to x0.6), Lard is x1.2 against flesh (was x1), and Hooch and Rad Syrup are the generalists." % int(Balance.WAVE_WARN))
	L.append("- They always drop 2 cuts and triple materials, and the place's material on a credit of %s a threat level (v0.9.88; they dropped a part before)." % _n(RecipeDB.PLACE_PER_LEVEL))
	L.append("")
	L.append("### Start threat")
	L.append("- On the Map, **START THREAT** lets a run begin at a higher threat, skipping the easy opening waves (and their drops). It reaches up to your best threat at that destination minus %d (v0.9.25: was 7), and a dial start opens with a **warm-up wave**: for its first %d s every kill pays %s meat. The smoker still needs %d s of survival from the start." % [int(Balance.START_THREAT_GAP), int(Balance.THREAT_INTERVAL), _x(Balance.WARMUP_MEAT), int(Balance.COOK_TIME)])
	L.append("- **A mutator a run** (v0.9.25): from best threat %d at a place, the Map offers one mutator of your choice for the run (Armored Season, Elite Pack, Heat Wave, Static Front or Swarm; see Infested runs) for **+%d%% drops and meat**. It stays picked until you change it; the Infested rule past %d adds its own on top." % [int(Balance.MUTATOR_PICK_FROM), int(round(Balance.MUTATOR_PICK_BONUS * 100.0)), EndgameDB.INFESTED_FROM])
	L.append("")
	L.append("### Getting out, and dying")
	L.append("- **E** starts the truck under you. Its engine takes %d s to catch; the fight (and the threat) goes on until it does, then it drives you home. Survive and everything comes home." % int(Balance.EXTRACTION_TIME))
	L.append("- **The horn** (v0.9.25): %d s before the truck comes it sounds, calling a dense wave (%s a wave's worth), and until the truck arrives every kill pays **%s meat**: the last seconds of a run are all in. Press **E again** before the horn for a **quiet exit**: no horn, no wave, plain meat. The Shoggoth's runs are loud, except a truck it starts for a hurt pig, which goes quietly." % [int(Balance.HOT_WINDOW), _x(Balance.HOT_WAVE_MULT), _x(Balance.HOT_MEAT)])
	L.append("- The result screen sums the run up: the meat, the materials by name, and under them **how far they bring MY BUILD** (v0.9.89): a line for each material its recipes ask for that the run brought, as BARON'S RIVET +9 (21 OF 98), and how many pieces can be built or raised now. **Enter**, **Space** or **E** goes back to the Smokehouse.")
	L.append("- **If you die** (or abandon the run): the raw meat, fried cuts and any blueprint are lost, and you lose %s + %s per threat level (up to %s) of the run's materials (the named ones too), ingredients and elite Chemicals. The smoker's load comes out overcooked (worth %s)." % [
		_p(Balance.MAT_DEATH_LOSS_BASE, false), _p(Balance.MAT_DEATH_LOSS_PER_THREAT, false), _p(Balance.MAT_DEATH_LOSS_MAX, false), _x(Balance.OVERCOOKED_MULT)])
	L.append("")
	L.append("### Health and armor")
	L.append("- The pig has **%d HP**. A mutant that reaches you does %d damage and is gone." % [Balance.PLAYER_MAX_HP, Balance.CONTACT_DAMAGE])
	L.append("- **Armor** (Loadout tab) is a pool of extra hit points that takes hits first and refills at its own rate once you've gone %d s without a hit." % int(Balance.ARMOR_REGEN_DELAY))
	var arm := []
	for id in ItemDB.ARMORS:
		var a: Dictionary = ItemDB.ARMORS[id]
		arm.append([a["name"], _n(float(a["pool"])), "%s/s" % _n(float(a["regen"])), _money(float(a["cost"])) if int(a["cost"]) > 0 else "-", a["desc"]])
	L.append(_table(["Armor", "Pool", "Refill", "Cost", ""], arm))
	L.append("")
	L.append("### Shoggoth Remote Control")
	L.append("- Press **R** (or the Shoggoth button under the top-left panel of a run) and the Shoggoth drives: it aims, burns, vents before the heat warning, swaps tanks and starts the truck. Press R again to take over. It's the same pilot that tests every build.")
	L.append("- **Its fee:** it eats 1 cut of meat in %d of what drops while it drives. Nothing else." % int(round(1.0 / Balance.REMOTE_TAX)))
	L.append("- **v0.9.73, its truck calls gone over** (lab pilot0973, about 4,400 runs: every kit flown with no truck and the truck calls replayed over those runs, then flown for real on other seeds). AUTO used to start the truck a couple of levels under what the sheet said the kit holds, and the sheet is ten levels low for a finished build: a T5 build that holds threat 32 was taken home at 18 with 7% of the meat it could have had. Now: **It remembers how fast each build burns a boss** (in the build's own terms: each pool over the best fuel it carries for it) and leaves a boss fight it would need more than 60% of the pig's remaining time to win; a boss's pools differ two hundredfold from one boss to the next and most are barely dented when the choice has to be made, so the fight in front of it says little. **It leaves when the crowd has the pig 3 hearts down** with no boss about (your number): on the one bite clock a full pig lasts about as long as the truck takes, so 5 HP left is too late. **AUTO stays while it is winning**: it has no threat of its own once the build has beaten a boss. A build it knows nothing of keeps the sheet's estimate until it beats a boss (a run that starts deep stays past its first boss to find out). **After a death** it leaves 1.5 levels under where it died, there, with that build, for two runs. On seeds the rules were not tuned on, the old calls brought home 4,800 of meat value a run and the new ones 29,500 with a build it has never driven and 31,300 once it knows the build; it got home from 99 and 97 runs in 100 (it was 100: it left long before anything could go wrong). **v0.9.90: it remembers by build**, which is its fuels, its sets (two pieces on or more) and its keystone. Another set piece, a tier, a mutation or the exotic is the same build, and a build with its keystone newly on starts from what the Shoggoth knew of it without. It was the exact kit: each new piece made a build it knew nothing of, and in a test career one new part sent the truck back to leaving at threat 4, where the next 84 runs killed no boss.")
	L.append("- **v0.9.43, its logic gone over** (2,900 lab runs of the same builds with one habit changed at a time). It no longer twitches between two knots of mutants that score alike (it changed its mind 7 times a second; now 2). In a panic it pushes the gun past the heat warning only when your kit gets more fuel out that way: a cool, fast-venting gun used to sit pinned at 100%% heat at half flow, burning its own armor, with a boss at the truck. **It starts the truck for a boss it can't stop:** it watches how fast the boss is going down, and if the boss will outlast the pig it leaves while the truck (%d s) can still make it, quietly. And hurt means hurt: a hurt setting at or above the pig's full health no longer starts the truck in the first second." % int(Balance.EXTRACTION_TIME))
	L.append("- **v0.9.64, gone over again after the waves rework** (about 2,600 lab runs). **It plays fuel reactions now**: with two or more tanks it swaps to the tank that would set a reaction off on the mutants in reach (ones burning with another fuel), at most every %s s. It used to swap only when a tank ran dry or another was half again better, so a plain two-tank kit saw 15 reactions a minute; now 43, and it holds about 0.3 threat more. **It leaves for a lost boss fight sooner** (%d s of slack, it was 4): mutants at the truck bite on the same clock before the boss gets there, and the old slack got only 39 of 48 test runs home; the new one got all 48, with a third more meat a minute. Its other habits were measured under the new waves and left as they were." % [_n(2.0), int(Balance.REMOTE_BOSS_MARGIN)])
	L.append("- On the 8-BALL tab (RUNS): **ON/OFF** (your runs start with it driving; the 8-Ball's always do) and **when it starts the truck**: AUTO (%d threat levels under what your kit should hold there), only when hurt, or at a threat you pick. **v0.9.63: four more conditions, each switched on or off** (there, and on the TRUCK CALL button beside the Shoggoth's in a fight); any one that is on starts the truck: the pig is hurt at all; a number of HP or fewer remain (- and + set it; %d as shipped); a number of armor hearts or fewer remain; a boss it cannot stop in time." % [int(Balance.REMOTE_AUTO_MARGIN), Balance.REMOTE_HURT_HP])
	L.append("")
	L.append("### The Magic 8-Ball")
	L.append("- It runs the pig for you, one Shoggoth run after another, working a list of goals: see **Automation: the 8-Ball and the hands**. Its settings live on the 8-BALL tab; the Map tab has one line saying what it does next. **B** switches it on and off anywhere.")
	return "\n".join(L)


## v0.8.4: the AUTOMATION tab: the goal lists and every hand.
static func _automation() -> String:
	var L := PackedStringArray()
	L.append("Every automation setting is on the **8-BALL** tab. Hands are still hired where they live: the **Magic 8-Ball** on the 8-BALL tab (or the Map's 8-Ball line), the **chef cat** in Production > Kitchen > CHEF, the **Overseer** by clicking its eye over the yard. **High fives** are yours, or the **High-Five Machine**'s at the cat counter (v0.9.7).")
	L.append("")
	L.append("### The Magic 8-Ball")
	L.append("- Hire it (no fee) and switch it on with its switch or **B** anywhere. %d s after you're back in the Smokehouse (with no menu open) it starts a run, with the Shoggoth driving (its truck setting applies; the Shoggoth's fee too). The result screen goes back by itself after %d s and it goes again. B in a run switches it for the runs after this one." % [int(Balance.EIGHTBALL_DELAY), int(Balance.EIGHTBALL_RESULT_WAIT)])
	L.append("- **The wait and the stops** (v0.9.38, RUNS). The wait before a run is 3, 8, 15 or 30 s. It also waits while you type (a custom order's name, a loadout's), have a drop-down list open, or hold a mouse button down (v0.9.94: mid-click, or dragging a slider or a scroll bar); **HOLD 8-BALL** (top of the screen) holds it until you resume, and while it counts down **FIGHT is GO NOW**. A run you start yourself (8-Ball off, held, or FIGHT with the Gauntlet armed) is **your run**: you drive unless SHOGGOTH REMOTE CONTROL is on, and the result screen waits for you. It can **stop itself**: STOP AFTER THE NEXT RUN, or after 5, 10, 25 or 50 runs (v0.9.89: the stash limit and its stop went with dropped parts). When it stops, pauses a goal or finishes one there is a meow, and the message stays on the FIGHT button until you click it.")
	L.append("- **Your hands come first** (v0.9.94). The hands change something every few seconds (a cat is high-fived, the counter sells, the Overseer buys), and an open panel is drawn again when they do. That waits while a mouse button is down on it (a panel drawn again between press and release lost the click), while a list or a tooltip is open, and for %s s after your last key in one of its fields; a field you were typing in comes back with its text and the cursor. A panel your own click changes is drawn again at once. At the cat counter, when the buttons move or change under the pointer (the golden visitor's button comes or goes, the Cinder cat's three offers take HIGH FIVE!'s place, the machine takes the cat on the counter), a click on an offer or on HIRE in the next half second is not counted. DELETE's SURE? on a saved loadout holds for that loadout only. Since v0.9.95 the 8-Ball tab and the Showroom are built off screen first and put in only if they show something else: a tab asked to draw again with nothing new to show keeps its very buttons. And a stash list of 150 parts or more holds rows only for the parts in view." % String.num(PanelKit.TYPING_HOLD, 1))
	L.append("- **While you were away** (v0.9.38): the 8-BALL tab shows what the hands did since you last clicked or pressed a key in the Smokehouse: runs and deaths, materials won and parts built, Energy Sprinkles in and out, what the Overseer bought, goals finished and what is waiting on you. GOT IT clears it. It isn't saved.")
	L.append("- It works **its list of goals**: with one goal it can work, that one; with two or more, **round in turn, a goal a run** (v0.9.24; top first before), so one goal that is waiting doesn't hold the list. A goal that can't move now (waiting on a fee, a full Shed, an offer) is skipped and says why. Each goal shows what it does next, a progress bar and its **budget**. Six kinds of goal to add (v0.9.24): a build, a reputation level, a map, a best threat, one of every exotic, Sprinkles; the rest (favor, a still, materials, one exotic, a blueprint, contracts) are steps the planner takes on the way.")
	L.append("")
	L.append("### Two lists")
	L.append("- **The 8-Ball's list**: its runs work it. **Every cat has its own list** (v0.9.11): that cat's trips work it, with **CREW FARMS TOO** on (CREW), and (v0.9.29) every build order is yours. **<>** on a goal hands it to the next list (the 8-Ball's, then each cat's). A build, a best-threat goal or a still goal can't go on a cat's list: cats wear no parts, and trips don't raise your best threat or bring still blueprints.")
	L.append("- **Goals:** reputation with a faction (or **every open faction** to a level: the one furthest behind first), favor, opening a map (or every map), **a new fuel's still** (v0.9.6), Scrap, Bits or Chemicals, **exotic materials** (a stockpile of one: v0.9.6), an exotic part, an exotic blueprint, faction contracts (one faction or all, so many or keep going), a best threat (one place or anywhere), Energy Sprinkles, and builds (orders from the Showroom).")
	L.append("- **A best-threat goal's target** shows on the Map's START THREAT dial as **▲ GOAL n** while it's pushing there, and the Map's destination panel says where the 8-Ball's next run and each cat's next trip go (v0.9.18).")
	L.append("- **How a goal plans:** reputation and favor are fought for on the faction's turf, and a locked turf is opened first (back along the chain of factions, or by pushing your best threat, or by buying the truck engine). Materials: the open map that yields most of them (with the Shed full, the hands build it up first; past the biggest Shed, a full Shed is as done as it gets). Exotic materials: the material's home map (it drops there from threat %d, where your kit holds it, more a drop the deeper the run starts, and the map's boss drops a pile), opening the map first if it's shut. A new fuel's still: its blueprint (reach its threat at its map and get out: the run pushes there and starts the truck at it), then the still (opening two plots first if the yard is full; Sprinkles farmed first if they're short). Favor with a set's faction is also paid for **spare set pieces** broken down (a copy of a piece you have as good or better that nobody wears, no order or loadout wants and isn't locked). An exotic part: the reputation and favor for its blueprint, the blueprint, its material at its home (as above), then the craft (farming Sprinkles first if they're short). Contracts: the cut where its mutant is common (with the chef saucing for that faction), the ingredient where it's found, then the delivery. Sprinkles: meat from the deepest place the kit holds. What the hands can do without a run (buy the truck engine or a blueprint, craft the exotic, deliver a contract) they do between runs." % ExoticDB.DROP_FROM)
	L.append("- **Budgets** (BUDGET on each goal, going round): until it's done (the default), %s runs (trips for the crew), %s minutes of runs, or for a build **until every part it wears is at your top tier**. A goal whose budget is spent leaves the list." % [", ".join(PackedStringArray(GameState.BUDGETS.filter(func(b): return b[0] == "runs").map(func(b): return str(b[1])))), ", ".join(PackedStringArray(GameState.BUDGETS.filter(func(b): return b[0] == "minutes").map(func(b): return str(b[1]))))])
	L.append("- **An order's still or exotic is a goal of its own** (v0.9.23): the build's still blueprint is fetched by a run pushed to its threat, its exotic's reputation, favor and material count as the order's progress (an order used to pause after two runs that brought no part while that was being earned), and the hands build the still and buy and craft the exotic. With nothing left to farm and CRAFT off, the order says how many parts the 8-Ball could craft or re-forge for it (a set piece rolls a random lane, so a build's set and its lanes often need a re-forge to agree).")
	L.append("- **Saving up** (v0.9.23): a step that needs Energy Sprinkles (a still plot, a still, a bigger Shed, an exotic's craft) sets a target that holds still (the cost plus what THE HANDS KEEP of it), and while it's the 8-Ball's step the Overseer, the chef and the 8-Ball's own crafting spend nothing below it.")
	L.append("- **Held materials** (v0.9.38): the Scrap, Bits and Chemicals such a step costs are held too: the Overseer leaves them. With the 8-Ball off (and no crew farming) nothing is held: the reserve used to stick at the last price until a restart. After a death the turn passes to the next goal (the count of deaths is kept). A reputation goal for every faction stays with the faction nearest the level until it's there, then the next (it went to the furthest behind: a new map at start threat 0 every run). The log keeps 200 lines, filters by hand, and folds the Overseer's purchases into a line a minute.")
	L.append("- **When things go badly:** %d runs in a row that don't move a goal **pause** it for %d minutes (or until your kit's power is up %s), and the next goal takes over. %d deaths in a row **lower its threat by 1** (where the run starts and where the Shoggoth starts the truck) until the kit's power is up the same way; when it can't go lower the goal pauses. %d crew trips in a row that go wrong pause a crew goal. II pauses a goal by hand; GO brings a paused one back now." % [Balance.GOAL_FAILS, int(Balance.GOAL_PAUSE / 60.0), _p(Balance.GOAL_RESUME_POWER - 1.0, false), Balance.GOAL_DEATHS, Balance.GOAL_FAILS])
	L.append("- **When a list is empty** (or every goal waits), v0.9.18: one idle for both, **HELP** or **STOP**. HELP: the 8-Ball flies for the first unmet build on the crew's list and a cat works the 8-Ball's goal; with nothing to help, either fights where reputation is **lowest**. STOP (STAY HOME for the cats) does nothing. Reputation, favor and exotic blueprints are goals you add (an older save's EXOTIC BLUEPRINTS idle becomes the **one of every exotic** goal). With no goal, %d deaths in a row lower the 8-Ball's threat too, and when it can't go lower it switches off." % Balance.GOAL_DEATHS)
	L.append("- **One of every exotic** (v0.9.18): a goal that works through every exotic part you don't own one of, start to finish. It picks the **nearest to crafted** (fewest stages left: reputation, favor, blueprint, exotic material, other materials, Sprinkles), with exotics for the **fuels you and the crew have loaded** before the rest, and runs that one as an exotic goal (farm the reputation and favor, buy the blueprint, farm the material, craft it), then the next. It ends when one of each is in the stash, on you or on a cat.")
	L.append("- **THE HANDS** row (v0.9.18, top of 8-BALL): every hand's hire and switch in one place: the 8-Ball (hire, on / off), the chef (hire), the Overseer (hire, on / off), the High-Five Machine (once built at the cat counter; its stops are set there) and HIRE A CAT (the next in the counter's line). The Map line, the Kitchen's CHEF panel, the eye and the counter still work as shortcuts.")
	L.append("")
	L.append("### Runs")
	L.append("- **Where its runs start** (v0.9.76): where the build you wear lasts. The Shoggoth remembers, build by build and place by place, the threat it was last forced home at (the pig died, was hurt, or met a boss it could not stop), and the next run starts three minutes of threat under that, so a run lasts about that long. A build it has not flown there starts three minutes under what the score says the kit holds (v0.9.86; before, at the sheet's own figure, which read low enough to be its own margin), or three minutes under the mark of the build it flew there last, whichever is lower (v0.9.77). Never past the map's START THREAT dial, your best there minus %d (which is where every run started before, whatever you wore). An instruction's own start stands: a number, COMFORT, or HIGH (the dial's top, whatever you wear). A best-threat goal starts the truck at its target, or at what the kit holds there if that's lower (AUTO stops %d under what the kit holds); when the kit holds no more than your best, the goal waits for more power." % [int(Balance.START_THREAT_GAP), int(Balance.REMOTE_AUTO_MARGIN)])
	L.append("- **MY BUILD** (v0.9.81): one build on the 8-Ball's list is yours, marked **MINE** on its goal (or MY BUILD in the Showroom). The first build you order is marked for you. The 8-Ball's runs go for it, the hands raise and dress you by it, and EQUIP BEST on the Loadout tab puts it on. The other builds on the list **wait their turn** (v0.9.89): when MY BUILD is finished (every piece in, and nothing left for the hands to raise, roll or buy) the 8-Ball's runs go for the next build down the list and the hands build its pieces; when that one is whole it leaves the list and the one below takes its place. Until MY BUILD is finished no runs go for them. (The mark was WEAR. The five-way EQUIP BEST picker, EQUIP BEST AFTER EACH RUN and the saved loadout kept for every order are gone.)")
	L.append("- **The hands and your kit** (v0.9.81; one switch, on the Loadout tab and here): **OFF**, nothing automatic touches what you wear. **IMPROVE IN PLACE**, before and after its runs the 8-Ball raises the parts you wear, the weakest first, a step at a time, with what is over THE HANDS KEEP: a tier, the half-step, a quality, an affix's roll, temper; with MY BUILD marked also a re-forge to the lane the build names, a reroll toward an affix it asks for and the behaviors it seeks. It never changes which part is in a slot. **IMPROVE AND SWAP**, that, and it puts on MY BUILD's pieces: a better copy of a piece you wear, a piece of the build where you wear none, the build's part where yours is off its lane. A piece of the build is never traded for a different part. A new truck starts on IMPROVE AND SWAP; a save from before starts OFF. **v0.9.90: with a build marked MINE, IMPROVE AND SWAP works only on what is the build's.** A part the build is going to replace (the starter kit, a plain part where the slot's piece is owned) gets no quality, lane or affix work, and a set piece, keystone or exotic of another build is left as it is. A plain part holding a slot until its piece is built (a stand-in) gets its tier and its quality and nothing else. IMPROVE IN PLACE, which never changes a part, still raises any plain part you wear.")
	L.append("- **UNDO** (v0.9.81): the hands' last change to the kit is one line (THE 8-BALL: ...), and UNDO THE 8-BALL on the Loadout tab puts the kit back as it was and gives back what it cost.")
	L.append("- **BRING TO TOP** (v0.9.81): on a part in Refine, and BRING KIT TO TOP on the Loadout tab, with the cost shown first. Top is your Workbench's top tier, Malevolent, the half-step and temper +%d. It does what you can pay for." % Balance.TEMPER_MAX)
	L.append("- **The Showroom counts what you have finished** (v0.9.92): its list is headed FINISHED N OF %d. A build you have finished, on this truck or any before it, carries a star in the list and a stamp on its ad with the best threat and the run. Finished is five set pieces, the keystone and the exotic worn, every part at tier 5, Malevolent and +10. The count crosses a New Truck with the journal." % BuildAds.ADS.size())
	L.append("- **When every piece is in** (v0.9.81): MY BUILD's runs farm where meat pays, for the Sprinkles and materials raising it takes. (It farmed better rolls at the build's home; a roll is bought now.) The run line names the next step and what it costs (v0.9.84: the weakest part you wear, and what is done to it next). When nothing more can be raised and the kit has all the build asks, the 8-Ball says **MY BUILD IS FINISHED** once; MY BUILD stays on the list. If the kit still lacks something the hands cannot buy, the line says what. **v0.9.90, finished:** five set pieces, the keystone and the exotic, every part at its top tier, Malevolent and +%d, with as many of the build's fuels loaded as its chassis has tanks (a Saddle Tank build needs only its first: 26 of the 36 Showroom builds could never be finished). The Smokehouse shows a card with the hours since it became MY BUILD and your best threat, the journal keeps a milestone, and the kit is saved as a loadout. Then the 8-Ball works the next build on the list; with none, it flies the finished build for depth at the place where your best threat is highest. While a piece is still to be built the line names it: NEXT, BUILD ... and what it costs." % Balance.TEMPER_MAX)
	L.append("- **A piece goes on only if it is as good** (v0.9.84). IMPROVE AND SWAP puts a piece of MY BUILD on over a part you wear only when the piece is at least as far along (tier, the half-step, quality, temper), or when the hands can pay to raise it to match: then they raise it first and put it on after. A piece they cannot bring level stays in the stash. Marking a build that would change your kit shows which parts would go on and asks again before it does. The hands change nothing while a run is on. **MY BUILD: NONE** is a choice and is kept when the game is started again. Exotics are raised like any other part.")
	L.append("- **Rolls are bought, for every build** (v0.9.84): no run goes looking for better rolls. MY BUILD's are raised where you wear them. For any other build on the list the hands buy what it asks of its own parts in the stash before a run: its lane, your top tier, the half-step and the quality if it asks for them, an affix it must have (a reroll), a must's roll. The part furthest behind first, a few steps a go, never under THE HANDS KEEP.")
	L.append("- **One copy of each piece** (v0.9.84): the 8-Ball keeps its lock on the best copy of each piece a build on the list names, and on nothing else. A worse copy it had locked is let go when a better one is built: unlocked and left in the stash (v0.9.89; while parts dropped it was scrapped). The parts of a build that leaves the list are let go and left where they are.")
	L.append("- **A place no build has flown** (v0.9.84): the 8-Ball's run starts %d under the lowest threat your kit has lasted to anywhere else. (It started at 0: the START THREAT dial has no room at a place you have never been.) The first run there sets the mark the next ones go by." % Balance.EB_NEW_PLACE_UNDER)
	L.append("- **Armor first** (v0.9.77): before a run the 8-Ball buys the next armor up from the best you own, as soon as you have its price, and puts on the best armor you own. THE HANDS KEEP does not hold armor back (v0.9.79: it is 5,000 on a new truck, which kept a pig bare for hours), nor does a list step that is saving up. **v0.9.90: the first two armors, then MY BUILD's first tier.** While tier 1 set pieces or plain parts of MY BUILD wait on Sprinkles alone (their materials and blueprint are in hand), or the still for its fuel does, they are paid for first, out of THE HANDS KEEP too; the third and fourth armor, the reserve and the Overseer come after. The Scrap, Bits and Chemicals those parts and that still ask are held too: the Overseer spends none of them and the hands buy no quality with them. (In eight test careers no kit had changed at hour 2, and the first boss died between hour 3.3 and hour 5.8.) A step at a time: %s." % ", ".join(PackedStringArray(ItemDB.ARMORS.keys().filter(func(a): return int(ItemDB.ARMORS[a]["cost"]) > 0).map(func(a): return "%s %d" % [ItemDB.ARMORS[a]["name"], int(ItemDB.ARMORS[a]["cost"])]))))
	L.append("- **A build's slots** (v0.9.90): a Showroom build is five set pieces, a keystone and an exotic, one slot each. The hands keep the exotic's slot free of set pieces and build the exotic on the build's own lane for that slot; a plain part of that lane holds the slot until the exotic is built, and another holds the keystone's slot until the keystone is. (The hands used to put a set piece in the exotic's slot: seven test careers of eight built the exotic and never wore it.) A set piece an old save has in the exotic's slot stays on until the piece for the free slot is built and raised.")
	L.append("- **Only what a run can reach** (v0.9.90): the 8-Ball does not fly for a boss's trophy or Black Ichor while the Shoggoth's truck leaves before the first boss (threat %d), nor for a still blueprint's threat the kit does not hold. It flies for the next thing a run can bring, or for Sprinkles, and its line ends WAITING ON and what it has put off. With your own hands on the gun, with the truck on ONLY WHEN HURT, or once the Shoggoth has beaten a boss with the build, a boss's drops are in reach." % BossDB.next_beat(0))
	L.append("- **Favor buys materials** (v0.9.91): a faction sells its place's material for %d favor and its boss's trophy for %s, on the Map's place panel, once you have beaten that boss. Before a run the hands buy what MY BUILD's bill is short of, and keep the favor its blueprints still ask." % [Balance.FAVOR_PLACE, UITheme.grouped(Balance.FAVOR_TROPHY)])
	L.append("- **Tiers 4 and 5 ask real amounts** (v0.9.91): a set piece's step to tier 4 asks %d trophy and %d of its home's material (none and 6 before), to tier 5 %d and %d (3 and 9). An exotic asks %d trophies and %d of the material of its faction's turf, beside its Sprinkles. Tier 5 opens at threat %d (it was 24). When every piece is in and the next tier is not open, the hands' line says TIER 5 OPENS AT THREAT %d and your best." % [int(RecipeDB.SET_STEP[4][0]), int(RecipeDB.SET_STEP[4][1]), int(RecipeDB.SET_STEP[5][0]), int(RecipeDB.SET_STEP[5][1]), int(RecipeDB.EXOTIC[0]), int(RecipeDB.EXOTIC[1]), int(Balance.TIER_UNLOCK[5]), int(Balance.TIER_UNLOCK[5])])
	L.append("- **The Shed, when a step asks more than it holds** (v0.9.91): a tier 4 step asks 400 of a common and a tier 5 step 900. When a step of MY BUILD asks more than the Shed holds, the hands build the Shed up before a run and the Overseer leaves its Sprinkles.")
	L.append("- **What a plain mutant drops** (v0.9.91): a mutant drops by its pools: armor drops Scrap, a shield drops Chemicals. One with neither dropped Bits every time; it now drops Bits, Scrap or Chemicals at even odds. Under threat 5 almost nothing is armored or shielded, so a new truck took in Bits and little else.")
	L.append("- **A boss the kit does not beat** (v0.9.90): a run flown for a boss's drop that kills no boss is a dry run. After %d in a row at a place the step waits for a better kit: one the score says holds %.1f threat levels more than the most the kit held where it failed. The 8-Ball's line says WAITING ON A KIT THAT HOLDS and the number. A theme's trophies and Black Ichor drop at several places: they are hunted where the kit can reach, and nowhere it holds less than where it failed. A boss killed at a place clears that place. After the pig dies somewhere, the threat the truck leaves at there rises as the kit's score does, so an early death is not a wall for good." % [GameState.DRY_RUNS, GameState.DRY_HOLD])
	L.append("- **The set's pieces first** (v0.9.90): what a build's set pieces that are not built yet wait on comes before anything scarcer: the favor a piece's blueprint asks (flown for at the faction's turf), then their home's material. The keystone's trophies come after.")
	L.append("- **A map an order needs** (v0.9.80): when a step of an order drops at a map that is not open, opening it is the order's next job (the reputation, best threat or truck engine it takes), after any still or exotic the build lacks. It farmed \"better rolls\" before. v0.9.90: every such map is tried, in the plan's order, not the first alone. The truck engine's Sprinkles and materials are farmed and held, and with a build to work for it is paid out of THE HANDS KEEP like the first tier. A push past your best threat that the sheet doubts is flown until %d in a row have not passed it." % GameState.DRY_RUNS)
	L.append("- **Two orders, one set** (v0.9.80): a set piece that another order on the list wants on the lane it has now is not re-forged.")
	L.append("- **After a death** the Shoggoth leaves %s levels under where the pig died, there and with that build: for %d runs, and for twice as many each time it dies there again (v0.9.79; up to %d), until an ordinary run comes home from as deep." % [str(Balance.REMOTE_DEATH_BACKOFF), Balance.REMOTE_DEATH_RUNS, Balance.REMOTE_DEATH_RUNS_MAX])
	L.append("- **The Shoggoth's settings** (your runs and the 8-Ball's): see Shoggoth Remote Control.")
	L.append("- **THE WEEKLY GAUNTLET** (off at first): its first run each week is this week's Gauntlet, once you can enter it. A Gauntlet death doesn't count against it.")
	L.append("")
	L.append("### Builds")
	L.append("- **Orders.** Press **ORDER IT** on a Showroom ad and the 8-Ball works for that build (it's hired for free if it wasn't). A run goes for the first thing the build lacks that a run can get: a missing fuel's still blueprint (where it is found), then the named materials its recipes still ask for, the scarcest first and each where it drops (the set's home for its pieces, the places of the keystone's theme for the keystone), then the exotic's faction favor (at that faction's turf) and material (where it drops). The hands build each piece the moment its materials are in. With everything a run can bring in, what is left is bought, and the runs go where the meat pays.")
	L.append("- **Custom orders** (v0.8.8). **+ CUSTOM ORDER** on the Showroom tab starts a build of your own from the kit you wear; **CUSTOMIZE** on an ad starts one from that ad. Pick its set (or none) and how many pieces of it, 2 to 5 (v0.9.72: the list stopped at 4), keystone (or none), a lane for every slot, up to %d affixes, up to %d fuels (the first is the signature) and one exotic for any gun slot (its home map is its set's, or where you fight when it has none; v0.9.15), then **ORDER IT**: the 8-Ball farms, crafts and puts it on like any ad. **DELETE** throws it away with its orders. **ORDER THIS BUILD** on a saved loadout (Loadout tab) starts one from that loadout's parts and fuels (v0.9.18). Every list shows what each choice does, and the long ones filter as you type (v0.9.7); **WHAT YOUR PICKS DO** sums up the keystone, the set bonuses, the exotic and the mutations." % [GameState.CUSTOM_MAX_AFFIXES, GameState.CUSTOM_MAX_FUELS])
	L.append("- **What an order asks of a part** (v0.9.47). In the custom builder each of a build's affixes is **NICE TO HAVE** (it breaks ties, as before) or **A MUST**: a slot only counts as filled by a part that has every MUST. MUST ROLL asks for any roll, the top half or the top quarter of the affix's range; QUALITY asks for a floor of Tuned, Mutated or Malevolent; + PARTS asks for the half-step; TEMPER TO has the 8-Ball temper the build's parts up to a level; and any slot can have **its own MUSTs** in place of the build's. What a slot asks for is bought: the hands reroll for a MUST affix and raise its roll on the build's own parts (v0.9.84; no run goes looking for a roll). A part that has what its slot asks ranks above a better quality without it, below a higher tier. An ad from the Showroom asks for nothing until you CUSTOMIZE it.")
	L.append("- **The 8-Ball's instructions** (v0.9.48). Besides goals it plans by itself, the list takes two you direct: **FARM A MAP** (runs there until you take it off, or for a number of runs) and **A KEYSTONE** by name (it flies for what the recipe lacks, the scarcest first, and builds it). A PART HUNT went in v0.9.89: nothing drops a part to hunt. Every instruction on the 8-Ball's list has its own **START** (PLAN, HIGH, COMFORT or a threat), **TRUCK** call (SAME as the Shoggoth's, AUTO, WHEN HURT or a threat), and **KIT** (a saved loadout worn for its runs; what you wore goes back on after), a **weight** (turns in a row when the list goes IN TURN) and an **ONLY WHEN** condition (Sprinkles or the stash under or over an amount, kit power a quarter above today's, or the instruction above it finished). RUNS sets the order of work (IN TURN or TOP FIRST), more stops (after so many minutes, when any instruction finishes), the numbers for runs that go wrong (runs before a pause, minutes paused, deaths before the threat drops and how far), shows **the next five runs**, and saves the whole list as a **program** you can load back or copy and paste as text. **MAKE IT THE STANDING INSTRUCTION** in the add form sets what the 8-Ball does when the list is empty or every instruction waits.")
	L.append("- **The 8-BALL tab** (v0.9.51; it was AUTOMATION) has two pages (v0.9.89: LOOT FILTERS went with the loot filter). **INSTRUCTIONS**: the lists and the hands. **ORDERS**: every build on order with its settings, what it still lacks, and the switches for what the 8-Ball builds for them. On an instruction, **KIT: AUTO** wears the strongest kit you own and loads the fuels that do most to what grows fastest on the map (armor, shields or health), and **FEAST** cooks a feast before each of its runs when you have what it takes. **ONLY WHEN** also takes a material under or over an amount.")
	L.append("- **The crew's one list** (v0.9.51). The cats share one list of goals. A goal says **ANY CAT WORKS IT**, or is **pinned** to one cat (press it to go round the crew): a pinned goal is worked by that cat only. Letting a cat go unpins what was its.")
	L.append("- **An order for one part** (v0.9.47). ORDER A BETTER ONE OF THESE on a stash part orders that one slot: its lane at your top tier, with the affixes it has as wants. The hands build and raise that one part, and it is met by one part.")
	L.append("- **STOPS WHEN MET or KEEPS IMPROVING** (v0.9.47, on the order's goal). A met order leaves the list, or stays and the hands keep raising its parts. **LIMIT** is the order's budget in Sprinkles for the 8-Ball's crafting (none, 10,000, 50,000, 250,000 or 1,000,000); used up, the order only farms. The Workshop has a switch for each kind of work: craft set pieces, buy blueprints, craft lane parts, re-forge lanes, roll behaviors, craft the exotic, temper to the order's level.")
	L.append("- **CRAFT WHAT I CAN** (v0.9.7), on an ad and on an order card in 8-BALL: one click crafts everything the build still lacks that you can make and afford now (set pieces and their blueprints, lane parts at your top tier, re-forges onto its lanes, the exotic upgrade, the mutations it seeks). It spends freely and locks what it makes.")
	L.append("- **Mix and match sets** (v0.9.2). A custom build picks how many pieces of its set to wear (2 to 5: each turns on one more bonus) and can add a **second set** with its own count, say 4 Grease Fire + 2 Glacier Works, or 2 + 2. Both counts together fit in the slots the keystone leaves (when they don't, the second set's count gives way first). The 8-Ball farms, crafts, re-forges and puts on pieces of both, never taking a slot from one set for the other.")
	L.append("- **Behaviors to seek** (v0.9.2 as mutations; v0.9.24: one layer, one word). An order can seek up to %d behaviors (v0.9.18: one a slot) (%s). One part of the build with each is all a kit uses (they don't stack). Every part has one behavior slot: Mutated and Malevolent parts roll one 30%% of the time, and Refine > **BEHAVIOR** rolls or changes one on any part for Chemicals (v0.9.54: on an exotic too). The order's plan adds a step for each, PUT IT ON swaps in a part of the build that carries one, an order isn't done until they're worn, and the 8-Ball rolls a part of the build one roll at a time until it has the one sought (v0.9.55: the keystone and the exotic first, since they are never traded up). Every ad seeks the behavior that helped its build most in the lab." % [GameState.CUSTOM_MAX_MUTATIONS, ", ".join(PackedStringArray(ItemDB.BEHAVIORS.keys().map(func(b): return String(ItemDB.BEHAVIORS[b]["label"]))))])
	L.append("- **Order loadouts** (v0.8.8). Every order keeps a saved loadout (v0.9.29: every order is yours), **ORDER: <NAME>** on the Loadout tab: the best kit you own for it right now (what the 8-Ball would put on), kept up to date as parts are built, raised or scrapped. You can rename it. When the order is matched its loadout stays, as an ordinary one; cancel the order and its loadout goes too, unless you renamed it. Delete it while the order is on and that order keeps none. Like every saved loadout, its parts are never scrapped.")
	L.append("- **The order list**: every build you order is yours and goes on the 8-Ball's list (cats wear no parts since v0.9.29). X on the goal takes it off and removes its saved loadout, as CANCEL ORDER in the Showroom does.")
	L.append("- **Its parts and your kit.** What the hands build for a build on the list is **locked** (the best copy of each piece). The 8-Ball dresses you for **one build only: MY BUILD** (above); with none marked it **never touches your kit**. A build that is not MY BUILD is **done when you own its whole kit**: it leaves the list and its parts stay in the stash.")
	L.append("")
	L.append("### Workshop")
	L.append("- **Building for its builds** (v0.9.89: always; CRAFT FOR THE ORDERS was a switch, off at first). Before and after each 8-Ball run the hands build what **the build that run is for** still lacks and can pay for (on a run for another kind of goal: MY BUILD, or the next build once it is finished): set pieces up to the count the build asks for (buying a piece's blueprint with the set's faction's favor first), a lane part for every slot, the keystone, the next tier of a part it owns (a tier a go), the exotic (its blueprint with favor, then the craft) and the mutations it names. What they make is locked. At most %d things a go. On the ORDERS page a switch turns each kind of work off, and SPRINKLES LIMIT caps what the builds may spend." % GameState.EIGHTBALL_CRAFTS_PER_GO)
	L.append("- **TEMPER WORN PARTS** (off at first): before each 8-Ball run it tempers the parts you wear, of any quality, the least tempered first, as far as each part's tier holds (v0.9.91).")
	L.append("- **The stash** has no limit, but past %d parts the Smokehouse's lists slow down: you're warned when it goes over." % Balance.STASH_WARN)
	L.append("")
	L.append("### One reserve")
	L.append("- **THE HANDS KEEP** ◆0, ◆1,000, ◆5,000 (the default), ◆25,000, ◆100,000 or ◆500,000 of your Energy Sprinkles (v0.9.24: an amount; it was a share of your cash, which made every hand's budget a fraction of a moving number): the 8-Ball (crafting, blueprints, the truck engine, tempering), the Overseer and the chef's contracts (v0.9.16) never spend into it. A step that saves up for a cost saves the cost plus this.")
	L.append("- **Time away and the High-Five Machine** (v0.9.98). The Smokehouse keeps working while the game is closed. The High-Five Machine works the first %d hours of it and no more; cats that come after wait in line for you. The smoker, the stills and the crew are not capped. **A truck's first run waits for a build**: with no run flown on a truck and no build of yours, the 8-Ball's countdown does not start (the button reads 8-BALL WAITS FOR A BUILD); choosing a build starts it, and pressing the button sends it at once." % int(Balance.AWAY_FIVE_HOURS))
	L.append("- **The hands spend before the Overseer** (v0.9.97). A run's meat is paid for when it is banked. The Overseer buys every four seconds down to THE HANDS KEEP, and used to get to that money first: the 8-Ball's hands, at work every five seconds, found nothing over the floor and flew another run for Sprinkles. When a run is banked the hands take their turn first (MY BUILD's next step, if what is over the floor pays for it), then the Overseer starts its four seconds. THE HANDS KEEP is a floor both of them leave alone, not money set aside for the hands: a step dearer than one run brings over the floor still waits until the Overseer has nothing left it wants.")
	L.append("- **The Overseer and the stills** (v0.9.97). While MY BUILD is not finished the Overseer spends only on the stills of the fuels it burns (levels, tanks, attachments, and building one); the other fuels' stills wait, and it goes back to all of them when the build is finished or when no build is yours. It fits a Drip Feeder into a still's empty **fuel regen** slots itself (the first two slots) and raises it. The two **tuning** slots are yours to choose; it raises what you fitted there and never fits one.")
	L.append("")
	L.append("### The crew, the kitchen and the yard")
	L.append("- **CREW FARMS TOO** (CREW): the 8-Ball sends every idle, rested cat out by itself: each goes where its own list says, at the highest threat they're safe at, for the trip length you pick (15 minutes to 8 hours). Cats are only sent while the game runs.")
	L.append("- **KITCHEN:** the chef cat's status (a contract goal points it at that faction), and the feast cooked before every run, picked in the Kitchen's FEASTS panel (v0.9.17).")
	L.append("- **YARD:** the Overseer's switch, what it may buy and what it buys next (see Cats and the crew).")
	L.append("- **LOG:** what the hands did lately, newest first.")
	return "\n".join(L)


static func _gun() -> String:
	var L := PackedStringArray()
	L.append("### How fire hurts")
	L.append("- Every unit of fuel that lands adds a **burn stack** to the mutant. A stack deals the fuel's damage every %s s until it runs out: %d s × the fuel's burn × your burn-duration bonuses. Stacks never cap, so keep the flame on a crowd and they pile up." % [_n(Balance.TICK_INTERVAL), int(Balance.BASE_BURN_DURATION)])
	L.append("- Damage eats **shields first, then armor, then health**. Each fuel has its own multiplier against each (see Fuels): a fuel weak against armor barely scratches a Platehide until something else strips it.")
	L.append("- **Peak DPS** (the Loadout and Tab sheets show it) = flow × burn duration × stack damage / %s s: what the gun does once every unit is landing." % _n(Balance.TICK_INTERVAL))
	L.append("")
	L.append("### The seven slots")
	var rows := []
	var what := {"line": "Flow: fuel units a second (more stacks, more heat)", "nozzle": "Cone width and range", "chassis": "Tank mounts (how many fuels you carry) and every tank's capacity",
		"pump": "Pressure: more flow", "igniter": "Burn duration", "filter": "Stack damage", "shroud": "Heat cap and cooling"}
	for slot in ItemDB.SLOTS:
		var cells := [_slot(slot), what[slot]]
		for t in range(1, 6):
			var b := ItemDB.TIERS.baseline(slot, t)
			b["slot"] = slot
			cells.append(_main_stat(b))
		rows.append(cells)
	L.append(_table(["Slot", "What it does", "T1", "T2", "T3", "T4", "T5"], rows))
	L.append("")
	L.append("These are the tier baselines (Scavenged quality, ×1, before the lane). Quality multiplies the main stat (Junk %s up to Malevolent %s), and the lane reshapes it (see Parts)." % [_x(float(ItemDB.QUALITIES[0]["mult"])), _x(float(ItemDB.QUALITIES[4]["mult"]))])
	L.append("")
	L.append("### Heat")
	L.append("- Firing heats the gun; the shroud sets how much heat it holds and how fast it cools. Cooling starts %s s after you let go." % _n(Balance.HEAT_COOL_DELAY))
	L.append("- At **%s** the gun hisses and flow drops to %s. At **100%%** it **locks out** (v0.9.9): no firing for %s s while it vents to 0. It doesn't hurt the pig any more. Fever Grip doubles the lockout." % [_p(Balance.HEAT_WARN, false), _x(Balance.HEAT_WARN_FLOW), _n(Balance.LOCKOUT_SECONDS)])
	L.append("- **Nobody holds the trigger forever** (v0.9.9). Firing heats the gun at least 1/%d of its heat cap a second, so a hold from cold reaches 100%% within %d s whatever the build. Heat cuts (affixes, sets, exotics, a cold fuel) stack to at most %s less heat. The Loadout and the flamethrower sheet (Tab) show how long your gun holds fire." % [int(Balance.HOLD_MAX_SECONDS), int(Balance.HOLD_MAX_SECONDS), _p(1.0 - Balance.HEAT_CUT_FLOOR, false)])
	L.append("- **Hard caps** (v0.9.21). Every multiplier has a ceiling for the total from every source (parts, sets, keystones, tempers, feasts and the Emporium): flow +%d%%, stack damage +%d%%, each conditional stack line (hot, far, close, elites) +%d%%, burn duration +%d%%, tank capacity +%d%%, fuel regen +%d%%, cooling +%d%%, heat cap +%d%%, range %sx the nozzle's own, a cone %d degrees (a ring nozzle is its own thing), swap time never under %s s, and the economy's multipliers (meat value, counter price, reputation, drops, hauls) x%d, with the favor from one contract or boss counted to at most %d steps of 20. A stat sitting on its cap says **CAPPED** on the flamethrower sheet and the Loadout tab: more of it from any source does nothing, like the heat floor." % [
		int(Balance.CAP_FLOW_PCT * 100), int(Balance.CAP_POTENCY_PCT * 100), int(Balance.CAP_COND_PCT * 100), int(Balance.CAP_BURN_PCT * 100), int(Balance.CAP_CAPACITY_PCT * 100), int(Balance.CAP_REGEN_PCT * 100),
		int(Balance.CAP_COOL_PCT * 100), int(Balance.CAP_HEAT_CAP_PCT * 100), _n(Balance.CAP_RANGE_MULT), int(Balance.CAP_CONE_DEG), _n(Balance.SWAP_TIME_FLOOR), int(Balance.CAP_ECON_MULT), Balance.CAP_FLUX])
	L.append("- Heat a unit = the fuel's heat × %s × (1 + %s for each tank past the first) × your heat modifiers × %s × (%d / flow)^%s. So heat a second grows with the square root of flow: a typical kit overheats after 5 to 8 s of solid fire at any tier." % [
		_n(Balance.HEAT_PER_UNIT_SCALE), _p(Balance.EXTRA_TANK_HEAT, false), _n(Balance.HEAT_GAIN), int(Balance.HEAT_FLOW_REF), _n(Balance.HEAT_FLOW_EXP)])
	L.append("")
	L.append("### Fuel and tanks")
	L.append("- Each mounted tank holds one fuel. A tank holds %d units, +%s per tank level of its still, then the chassis (T1 %s up to T4 %s and T5 %s, × its quality and temper; v0.9.7, in place of the old tank mods) and bonuses." % [
		int(Balance.STILL_TANK_BASE), _p(Balance.STILL_TANK_PER_LEVEL, false), _p(float(Balance.CHASSIS_CAPACITY[1])), _p(float(Balance.CHASSIS_CAPACITY[4])), _p(float(Balance.CHASSIS_CAPACITY[5]))])
	L.append("- It refills at %s units/s, +%s per still level. The tank you're firing from only refills %s s after you stop; the others always refill." % [_n(Balance.STILL_REGEN_BASE), _n(Balance.STILL_REGEN_PER_LEVEL), _n(Balance.FUEL_REGEN_DELAY)])
	L.append("- **Mounts:** the chassis sets them (T1 1, T2 and T3 2, T4 and T5 3); the Rack lane and the Bandolier set add one, up to %d. Each tank past the first costs %s flow (less on a better chassis) and %s heat. Swapping takes %s s." % [
		Balance.MAX_MOUNTS, _p(Balance.EXTRA_TANK_FLOW_MALUS, false), _p(Balance.EXTRA_TANK_HEAT, false), _n(Balance.TANK_SWAP_TIME)])
	L.append("- Carry fuels that cover each other: one for health, one for shields and armor, and swap as the wave changes.")
	L.append("")
	L.append("### Stats parts and sets can raise")
	var st := []
	var names := {"regen_flat": "Fuel regen (units/s)", "regen_pct": "Fuel regen (%)"}
	for k in ItemDB.STATS:
		var s: Dictionary = ItemDB.STATS[k]
		st.append([names.get(k, s["label"]), s["desc"], "one fuel or all" if bool(s["per_fuel"]) else "all fuels only"])
	L.append(_table(["Stat", "What it does", "Applies to"], st))
	return "\n".join(L)


const BUILDS := {
	"Brawler": "Lets them come close: wide cones, big bursts, damage up close.",
	"Lancer": "A needle at long range: picks apart big, shielded and armored targets.",
	"Furnace": "Runs hot on purpose: holds heat and gets stronger near the top of the bar.",
	"Miser": "Makes fuel last: long burns, refills, cheap fire, one big tank.",
	"Juggler": "Many tanks and fast swaps: the right fuel for every mutant.",
}


static func _parts() -> String:
	var L := PackedStringArray()
	L.append("### Tiers")
	L.append("- Parts come in **T0** (the starter parts) to **T5**. Their names are coloured by tier: T1 white, T2 green, T3 purple, T4 gold, T5 gold-red; set pieces teal. Pips show the tier too.")
	L.append("- You can craft (and find) a tier once your best threat reaches it: T2 at %d, T3 at %d, T4 at %d." % [int(Balance.TIER_UNLOCK[2]), int(Balance.TIER_UNLOCK[3]), int(Balance.TIER_UNLOCK[4])])
	L.append("- **T5** (v0.9.28). A fifth tier opens at best threat %d. v0.9.32 made it a full tier step (the lab: +1.0 threat over T4, as T3 to T4 is +0.8): a T5 line flows %s a second to a T4's %s; a T5 shroud holds %s heat to a T4's %s; pump, igniter and filter add +55%%, +60%% and +52%%, and a T5 chassis carries ×2.4 tank capacity. It is **built**, as every part is: a lane part or a set piece raised from T4 (Refine > BUILD THE NEXT TIER) for the tier's ◆ (%s for a fuel line) and %d of its slot's common material, with the named materials its step asks for (Starting out > Materials and recipes). Keystones and exotics stay T4. From best threat %d the 8-Ball builds orders at T5: it crafts their lane parts and set pieces at T5 (within THE HANDS KEEP), an order and a TOP TIER budget are done at T5, and the Showroom prints each ad's T5 lab number." % [
		int(Balance.TIER_UNLOCK[5]), _n(ItemDB.TIERS.baseline("line", 5)["flow"]), _n(ItemDB.TIERS.baseline("line", 4)["flow"]), _n(ItemDB.TIERS.baseline("shroud", 5)["heat_cap"]), _n(ItemDB.TIERS.baseline("shroud", 4)["heat_cap"]), UITheme.grouped(int(ItemDB.TIERS.baseline("line", 5)["cost"])), ItemDB.TIER_MATERIAL_COST[5], int(Balance.TIER_UNLOCK[5])])
	L.append("- **A five-piece bonus for every set** (v0.9.41; v0.9.42: all eighteen sets, each sized by the lab to about two threat levels). Wear five pieces of a set and each T5 piece among the five adds a chance; one roll a volley while the effect's condition holds; a volley that takes it hits harder on the mutants the effect is about, and takes its perk. Pieces below T5 add nothing. The run's HUD and the flamethrower's status show your chance.")
	L.append("  - **%s** (the Brawler sets), %s%% a piece: a volley landing on something close (the six nearest mutants, or within %d px) hits x%s and costs no fuel." % ["Flare-up", _n(Balance.FLARE_T5 * Balance.SET_FIVE_SCALE * 100.0), roundi(Balance.FLARE_RANGE), _n(Balance.FLARE_MULT)])
	var fx_sets := {}
	for fsid in Balance.T5FX:
		var fk := String(Balance.T5FX[fsid])
		if not fx_sets.has(fk):
			fx_sets[fk] = PackedStringArray()
		if SetDB.SETS.has(fsid):
			fx_sets[fk].append(String(SetDB.SETS[fsid]["name"]))
	for fk in fx_sets:
		var ft := SetDB.fx_text(String(fk)).trim_prefix("Five pieces: ")
		var dot := ft.find(". ")
		L.append("  - **%s** (%s): %s" % [ft.substr(0, dot), ", ".join(fx_sets[fk]), ft.substr(dot + 2)])
	L.append("- **Close and long range** (v0.9.34). **Close** is the six mutants nearest the muzzle, or anything within the old distance (220 px; Bloom's 280). **Long range** starts at %d px (it was 300, which four fifths of your fuel met). After a run the summary says what share of your fuel met each: close, long range, on elites, fired hot; the flamethrower's status keeps the last run's." % roundi(Balance.FAR_FROM))
	L.append("- **Greater rolls** (v0.9.34). One affix on a part can be a **greater roll**: it sits at x%s of its top roll, marked on the card. v0.9.88: Refine sets one for %d %s (a dropped part carried one, while parts dropped); a part holds one, and setting another moves it. Optimize can't reach it, and rerolling that affix loses it. Never on a keystone or an exotic." % [_n(Balance.GREAT_MULT), RecipeDB.GREATER, RecipeDB.RARE_NAME])
	L.append("- **BUILD THE NEXT TIER** (v0.9.88, Refine; it was FORGE UP). A lane part or a set piece goes up one tier and keeps everything done to it: affixes, mutation, the half-step, Temper and its boss's mark. It costs that step of the recipe (Materials and recipes, in Starting out). **A greater roll** is set into one affix with %d Black Ichor (Refine); no drop carries one any more." % RecipeDB.GREATER)
	L.append("- **Sets and affixes, re-weighed** (v0.9.34). Potent, Pressurized, Recycling, Sticky and Catalytic roll half what they did (parts you own were halved to match); Bulging, Cooled and Searing kept their size. A set's stat lines now scale with its pieces' tier, and from 2 pieces each of your four best adds a plain bonus to every stack by its tier (each set's card gives its numbers). A set piece can be **re-forged to any lane**: the bonus counts the piece, the lane is yours. Every exotic adds +%d%% to its own fuel's stacks, outside the cap. In the lab a T5 build's affixes, keystone and set are now each worth two to three threat levels (they were 3.1, 1.6 and 1.0)." % roundi(Balance.EXO_BONUS * 100.0))
	L.append("- **The half-step** (v0.9.24). A part's power is its tier, and a tier has two rungs: T3 and **T3+**, the \"+\" worth half the step to the next tier on the main stat and the lane's benefit lines (×%s on a fuel line, less where a tier's step is smaller; a \"+\" after the pips, and in the name). The Workbench rolls it by its level (25%% at level 0, 85%% at 8); Refine's **FORGE TO T+** adds it to a part for a craft and a half. A T3+ sits between T3 and T4; a plain T4 always beats it." % _x(ItemDB.half_step("line", 3)))
	L.append("")
	L.append("### Qualities")
	var qs := []
	for i in ItemDB.QUALITIES.size():
		var q: Dictionary = ItemDB.QUALITIES[i]
		var a: Array = q["affixes"]
		qs.append([q["name"], _x(float(q["mult"])), str(a[0]) if a[0] == a[1] else "%d to %d" % [a[0], a[1]], _x(float(q["power"]))])
	L.append(_table(["Quality", "Main stat", "Affixes", "Affix strength"], qs))
	L.append("")
	L.append("v0.9.24: **rarity is the affix count**, nothing else. A Scavenged part has no affix, a Tuned one, a Mutated two, a Malevolent three, and a rarer part's affixes roll stronger; the main stat is the tier's (Junk is retired: an old Junk part loads as Scavenged, and an old Mutated or Malevolent part keeps its edge as the half-step). Refine's UPGRADE adds an affix (the next rarity).")
	L.append("")
	L.append("Every part has one **behavior** slot: a Mutated or Malevolent part rolls one %s of the time, and Refine > BEHAVIOR rolls or changes one on any part for Chemicals (v0.9.24: one layer; they were mutations too)." % _p(Balance.BEHAVIOR_CHANCE, false))
	L.append("")
	L.append("### Lanes")
	L.append("Every slot has three **lanes**: three ways to build that part, each with a benefit (▲) and a drawback (▼). A lane exists at every tier. **Every lane can be built from the first day** (v0.9.88; a lane was learned by scrapping a dropped part of it), and a part can be **re-forged** into another lane of its slot.")
	for slot in ItemDB.SLOTS:
		L.append("")
		L.append("#### " + _slot(slot))
		var rows := []
		for lane in ItemDB.lanes_for_slot(slot):
			var a: Dictionary = ItemDB.ARCHETYPES[lane]
			rows.append([a["name"], a.get("plays_like", ""), "▲ " + String(a["benefit"]), "▼ " + String(a["drawback"]), ", ".join(PackedStringArray(a["feeds"]))])
		L.append(_table(["Lane", "Plays like", "Benefit", "Drawback", "Builds"], rows))
	L.append("")
	L.append("### Builds")
	L.append("Lanes, sets and keystones lean toward five ways to play. None is required; mix what works.")
	var brows := []
	for b in BUILDS:
		var lanes := []
		for lane in ItemDB.ARCHETYPES:
			if b in ItemDB.ARCHETYPES[lane]["feeds"]:
				lanes.append(String(ItemDB.ARCHETYPES[lane]["name"]))
		var sets := []
		for sid in SetDB.SETS:
			if String(SetDB.SETS[sid].get("build", "")) == b:
				sets.append(String(SetDB.SETS[sid]["name"]))
		brows.append([b, BUILDS[b], ", ".join(PackedStringArray(lanes)), ", ".join(PackedStringArray(sets))])
	L.append(_table(["Build", "Style", "Lanes", "Sets"], brows))
	L.append("")
	L.append("### Affixes")
	L.append("Numeric rolls on a part: **eight affixes** (v0.9.24; fourteen before: the six that aimed at one pool or one condition folded into Potent and Searing, and every range grew ×1.5, so three affixes are a visible share of a part). The values are for Tuned rarity; multiply by the part's affix strength (Malevolent %s)." % _x(float(ItemDB.QUALITIES[4]["power"])))
	var af := []
	for id in ItemDB.AFFIXES:
		var ad: Dictionary = ItemDB.AFFIXES[id]
		af.append([ad["label"], ItemDB.STATS[ad["stat"]]["label"], _fuel(ad["fuel"]) if ad.has("fuel") else "All fuels",
			"%s to %s" % [_stat_value(ad["stat"], float(ad["min"])), _stat_value(ad["stat"], float(ad["max"]))], _q(int(ad["min_quality"]))])
	L.append(_table(["Affix", "Raises", "Fuel", "Roll", "From quality"], af))
	L.append("")
	L.append("### Behaviors")
	var bh := []
	for id in ItemDB.BEHAVIORS:
		var bd: Dictionary = ItemDB.BEHAVIORS[id]
		bh.append([bd["label"], bd["desc"], _q(int(bd["min_quality"]))])
	L.append(_table(["Behavior", "What it does", "From quality"], bh))
	L.append("")
	L.append("### Keystones")
	L.append("T4 parts that break one rule, at a cost. **They are built** (v0.9.88; they only dropped before): %d trophies of the keystone's theme (any mix of that theme's four bosses), %d of that theme's place materials (any mix), %d of the slot's mutant material and %d Black Ichor. The 8-Ball builds a build's keystone the moment the materials are in." % [int(RecipeDB.KEYSTONE[0]), int(RecipeDB.KEYSTONE[1]), int(RecipeDB.KEYSTONE[2]), int(RecipeDB.KEYSTONE[3])])
	var ks := []
	for kid in ItemDB.KEYSTONES:
		var k: Dictionary = ItemDB.KEYSTONES[kid]
		ks.append([k["name"], _slot(k["slot"]), k["rule"], k["cost_text"], ", ".join(PackedStringArray(k.get("feeds", []))), String(RecipeDB.KEY_THEME.get(kid, "balanced")).capitalize()])
	L.append(_table(["Keystone", "Slot", "Rule", "Cost", "Builds", "Its theme"], ks))
	L.append("- **v0.9.34 (the itemization build):** every keystone was run on every build. Three had stayed worth less than a plain lane part whatever their numbers (Afterburner, Blood Line, Backdraft Ring) and were **replaced**, slot for slot, by keystones that scale off things nothing else did: **Feeding Frenzy** (a kill streak), **Reaction Chamber** (fuel reactions) and **Can Opener** (every pool takes your fuel's best multiplier). One you owned became its replacement. Gatling Drum's stacks land at %d%%, Flashpoint lands x%s and x%s more on anything close, Fever Grip gives +25%% a 5%% of heat (was 7%%); Double Distill (x%s on every stack) is as it was. With those the lab's forty builds split across six keystones, the largest on about a third (it was half)." % [roundi(float(ItemDB.KEYSTONES["gatling_drum"]["mechanics"].get("gatling_mult", 1.0)) * 100.0), str(Balance.FLASHPOINT_MULT), str(1.0 + float(ItemDB.KEYSTONES["flashpoint"]["mechanics"].get("flash_close", 0.0))), str(ItemDB.KEYSTONES["double_distill"]["mechanics"]["stack_mult"])])
	L.append("")
	L.append("### Malevolent parts")
	L.append("The top quality. The Workbench can roll it once your best threat is past %d; until then a craft tops out at %s. Or upgrade a part's quality at the Workbench (the last step, Mutated to Malevolent, costs %s)." % [EndgameDB.INFESTED_FROM, _q(Balance.PRE_INFESTED_MAX_QUALITY), _x(Balance.MAL_UPGRADE_MULT)])
	return "\n".join(L)


static func _sets() -> String:
	var L := PackedStringArray()
	L.append("- **Eight sets outside the styles** (v0.9.39), eighteen sets in all. Hot Plate, Nutcracker, Walk-In Freezer, Potluck, Test Kitchen, Oven Mitts, Whole Hog and Last Call belong to no style and have no T5 effect: any build can wear them, each does one thing no other set does, and two of them (Whole Hog, Last Call) add no damage at all. They are listed after the style sets below. A build has six set slots beside its keystone, so a second set is paid for in pieces of the first: in the lab, giving up 2, 3 or 4 of a finished T5 build's own six pieces cost it about 0.7, 1.8 or 2.7 threat levels, and the six that deal damage were sized to give about that back on the builds they suit. Whole Hog and Last Call give back less, and pay in what comes home.")
	L.append("- **Three of them need something burning** (v0.9.39): Oven Mitts' Cooked, Potluck and Test Kitchen count stacks on a mutant or fuel reactions, so they do nothing under the Flashpoint igniter, which lands a stack's whole burn at once. Hot Plate, Nutcracker and the Freezer work with it (Nutcracker best of all).")
	L.append("- **Ten sets for the five styles** (v0.9.24; fifteen from v0.6.10: Pit Boss, Steeple Works, Foundry Rig, Thrift Shop and Cocktail Hour are retired, each into the other set of its style, which took its best line; their pieces, blueprints and ads in an old save become the survivor's, and their homes are the survivors' second homes). Every set has a piece for each of the seven slots. Wearing **2, 3 and 4 pieces** turns on its three bonuses and **5** its five-piece effect, and every bonus works on **every fuel** (since v0.7.8). A piece is a normal part of its tier and slot with affixes of its own, and **its lane is fixed** (v0.9.24; it rolled a random lane before, which left a build's set and its lanes at odds): the Showroom's builds wear their set pieces on the lanes the pieces are.")
	L.append("- **The 4-piece mechanics carry the set** (v0.9.24). The lab found a set worth about 0.6 threat levels and its stat lines no lever at all (doubling them moved a build 0.1), so the mechanics were raised instead: Grease Fire's kills explode for 6 stacks in a 120 px blast, Battered is +8% a stack up to +300% (and +150% close), Arc chains to 6 and chained stacks hit double, Critical Mass needs 30 stacks, Cold Start charges +60% a second to +200% and its chill is 30%, Still Hot is every other unit, and a Bandolier swap is +50% for 3 s. Mind that **Flashpoint** lands a stack's whole burn at once, so anything that counts the stacks *on* a mutant (Battered, Critical Mass, Hellmouth's endless burn, stacks outside the cone) does nothing with it; the Showroom says so on the ads it applies to.")
	L.append("- **Where they come from** (v0.9.88): a set's pieces are **built**, never found. A piece's blueprint is bought with its faction's favor; the piece is built at T1 from its home's elite material and raised a tier at a time (Starting out > Materials and recipes).")
	L.append("- **Blueprints:** breaking a piece down (Loadout > Stash) gives %d + 2 × its quality favor with the set's faction (Blueprint Shards before v0.9.26), times (1 - %s × the share of set blueprints you own; v0.8.2), so ×%s once you own them all. A set's blueprint costs %d favor with its faction (Workbench > SETS), then you build its pieces. Faction reputation gives some blueprints too. Hellmouth's come only that way, with the Glow Cult's top reputation: buying them needs a Hellmouth piece in the stash, and nothing drops one now (an old save that holds a piece can still buy them)." % [Balance.SHARDS_PER_BREAKDOWN, _n(Balance.SHARD_TAPER), _n(snappedf(1.0 - Balance.SHARD_TAPER, 0.01)), Balance.SET_BLUEPRINT_COST])
	for b in BUILDS:
		for sid in SetDB.SETS:
			var sd: Dictionary = SetDB.SETS[sid]
			if String(sd.get("build", "")) != b:
				continue
			L.append("")
			L.append("### %s%s" % [sd["name"], " (rare)" if bool(sd["rare"]) else ""])
			var where := _set_where(String(sid))
			L.append("%s build · %s · %s" % [b, _fuel(sd["fuel"]) if String(sd["fuel"]) != "" else "all fuels", where])
			for tier in [2, 3, 4]:
				L.append("- **%d pieces:** %s" % [tier, sd["bonus"][tier]["text"]])
			if SetDB.flare_text(sid) != "":
				L.append("- **Five pieces:** %s" % SetDB.flare_text(sid).trim_prefix("Five pieces: "))
			if SetDB.piece_text(sid) != "":
				L.append("- **Every piece:** %s" % SetDB.piece_text(sid))
	# v0.9.39: the sets outside the styles
	for sid in SetDB.SETS:
		var sd2: Dictionary = SetDB.SETS[sid]
		if BUILDS.has(String(sd2.get("build", ""))):
			continue
		L.append("")
		L.append("### %s" % sd2["name"])
		L.append("Any build · all fuels · %s" % _set_where(String(sid)))
		for tier in [2, 3, 4]:
			L.append("- **%d pieces:** %s" % [tier, sd2["bonus"][tier]["text"]])
		if SetDB.flare_text(sid) != "":           # v0.9.42: each has a five-piece bonus
			L.append("- **Five pieces:** %s" % SetDB.flare_text(sid).trim_prefix("Five pieces: "))
		if SetDB.piece_text(sid) != "":
			L.append("- **Every piece:** %s" % SetDB.piece_text(sid))
	return "\n".join(L)


## v0.7.8: exotic parts, from ExoticDB.
static func _exotics() -> String:
	var L := PackedStringArray()
	L.append("One exotic part for every fuel in every slot (%d in all). **A build wears one exotic** (v0.9.41), and it is the build's second big choice beside its keystone. Each has **a rule of its own, built on its fuel's character** (v0.9.41: the old ones shared one effect a slot): Napalm's spread and stick, Thermite's work on armor, Ion Gel's on shields, Hooch's blasts, Rad Syrup's slow build, Fryer Oil's cooking, Lard's grease. An exotic adds no flat damage: it is its rule. The rule works on its fuel in whichever tank holds it. Putting a second exotic on sends the first back to the stash. **v0.9.42, the balance pass:** the lab measured every exotic on four finished builds of its fuel and three seeds, reworked the weak ones and trimmed the strong, until all 49 add about two threat levels (each within one of the others). What that means in play: most runs end at a boss, so the rules that count are the ones that reach the boss; a build that fires its exotic's fuel a third of the time (the three-fuel Juggler builds) gets about a third of it." % ExoticDB.all_ids().size())
	L.append("")
	L.append("### Getting one")
	L.append("- **Blueprint:** bought from the faction that deals in the fuel (CRAFT tab > EXOTICS) with **favor**. Every reputation point you earn also earns a point of favor; spending favor never lowers your reputation level. Every blueprint needs reputation level %d and costs %d favor." % [int(ExoticDB.RANK_LEVEL[3]), int(ExoticDB.RANK_FAVOR[3])])
	L.append("- **Crafting:** Energy Sprinkles, the slot's T4 material and the fuel's **exotic material** (v0.9.24: no Blueprint Shards any more, and half the material: Shards are the scrap economy's currency, an exotic is a faction's gift, and tying them stalled both). It's a T5 part (v0.9.41; T4 before), built on whichever of the slot's lanes you choose when you craft it, and rolls quality, affixes and a behavior like a set piece. It costs %s, %d exotic material, the slot's T4 material, and (v0.9.91) %d trophies and %d of the place material of its faction's turf. Exotics can be refined, but not re-forged into another lane, and SCRAP SHOWN leaves them alone; scrapping one gives back half its exotic material." % [_money(float(ExoticDB.RANK_CASH[3])), int(ExoticDB.RANK_MAT[3]), int(RecipeDB.EXOTIC[0]), int(RecipeDB.EXOTIC[1])])
	L.append("- **Exotic materials** drop only at their destination, from threat %d: %s a kill (an ordinary mutant counts its drop weight), %s from elites; one each, +1 for every 5 threat levels past %d. Crew trips bring them home too." % [
		ExoticDB.DROP_FROM, _pp(ExoticDB.DROP_CHANCE), _p(ExoticDB.ELITE_CHANCE, false), ExoticDB.DROP_FROM])
	L.append("")
	var mrows := []
	for m in ExoticDB.MAT_ORDER:
		var md: Dictionary = ExoticDB.MATERIALS[m]
		mrows.append([md["name"], _fuel(md["fuel"]), _dest(md["dest"]), WorldDB.FACTIONS[ExoticDB.FACTION_OF[md["fuel"]]]["name"]])
	L.append(_table(["Material", "Fuel", "Drops at", "Blueprints from"], mrows))
	L.append("")
	for fid in FuelDB.ORDER:
		if not ExoticDB.FACTION_OF.has(fid):
			continue
		L.append("")
		L.append("### %s" % _fuel(fid))
		L.append("Blueprints from the %s; crafted with %s (%s)." % [WorldDB.FACTIONS[ExoticDB.FACTION_OF[fid]]["name"], ExoticDB.MATERIALS[ExoticDB.material_of(fid)]["name"], _dest(ExoticDB.MATERIALS[ExoticDB.material_of(fid)]["dest"])])
		var rows := []
		for id in ExoticDB.for_fuel(fid):
			var ex := ExoticDB.get_exotic(id)
			rows.append([_slot(ex["slot"]), ex["name"], ex["bonus"]["text"]])
		L.append(_table(["Slot", "Part", "Effect"], rows))
	return "\n".join(L)


static func _fuels() -> String:
	var L := PackedStringArray()
	L.append("Each fuel comes from its own **still** in the Production yard. Rendered Lard's still is there from the start; the others need a **blueprint**: reach the threat shown at that destination, then get out alive.")
	L.append("")
	var rows := []
	for fid in FuelDB.ORDER:
		var fd: Dictionary = FuelDB.FUELS[fid]
		var bp: Dictionary = fd.get("blueprint", {})
		var where := "from the start" if bp.is_empty() else "%s, threat %d" % [_dest(bp["dest"]), int(bp["threat"])]
		rows.append([fd["name"], fd["still"], where, _n(float(fd["dmg"])), "%s / %s / %s" % [_x(float(fd["mult_health"])), _x(float(fd["mult_shield"])), _x(float(fd["mult_armor"]))],
			_x(float(fd["burn"])), _x(float(fd["heat"])), _fuel_rule(fd), fd.get("desc", "")])
	L.append(_table(["Fuel", "Still", "Blueprint", "Damage", "vs health / shields / armor", "Burn", "Heat", "Rule", ""], rows))
	L.append("")
	L.append("Damage is per stack per tick; burn multiplies the %d s a stack lasts; heat multiplies the heat each unit makes." % int(Balance.BASE_BURN_DURATION))
	L.append("")
	L.append("### Stills")
	L.append("- The yard has %d still plots, one for each fuel; %d are open at the start and the yard expansions open the rest (the eighth plot is the Mystery Meat Farm, below):" % [WorldDB.PLOT_COUNT, WorldDB.OPEN_PLOTS_AT_START])
	var ex := []
	for i in WorldDB.EXPANSIONS.size():
		var e: Dictionary = WorldDB.EXPANSIONS[i]
		var pl: Array = e["plots"]
		ex.append(["Expansion %d" % (i + 1), ("plots %d and %d" % [int(pl[0]) + 1, int(pl[1]) + 1]) if pl.size() > 1 else "plot %d" % (int(pl[0]) + 1), _cost(e["cost"])])
	L.append(_table(["", "Opens", "Cost"], ex))
	L.append("- **Still level** (up to %d): +%s fuel regen a second each. **Tank level** (up to %d): +%s tank capacity each. Both cost ◆ (rising each level) and materials." % [
		Balance.STILL_MAX_LEVEL, _n(Balance.STILL_REGEN_PER_LEVEL), Balance.TANK_LEVEL_MAX, _p(Balance.STILL_TANK_PER_LEVEL, false)])
	L.append("- **Attachments:** each still has 4 sub-slots (2 regen, 2 tuning) that open at still levels 1 to 4. An attachment only affects that still's fuel, levels up to %d, and swapping one resets that slot to level 1." % Balance.ATTACHMENT_MAX_LEVEL)
	var at := []
	for id in FuelDB.ATTACHMENTS:
		var a: Dictionary = FuelDB.ATTACHMENTS[id]
		at.append([a["name"], a["kind"], a["desc"]])
	L.append(_table(["Attachment", "Sub-slot", "Effect"], at))
	return "\n".join(L)


## v0.9.4: fuel reactions (RunReactions), with the numbers as they stand.
static func _reactions() -> String:
	var B := Balance
	var L := PackedStringArray()
	L.append("Swap fuels and they **react**. When stacks of one fuel land on a mutant that's still burning with another, the burning fuel's reaction goes off. A word pops on the mutant and the fire shows it (on LIVE HIGH and ULTRA).")
	L.append("")
	L.append("- **It takes a swap.** The fuel that lands has to be a different one from the last fuel that landed on that mutant. Holding one fuel never reacts.")
	L.append("- **What counts as landing:** the gun's stream and your gear's effects (Gatling Drum, Still Hot, Vent bursts, set pools and blasts, chains). Part mutations (Spreading, Toxic, Volatile, Chilling, Backfire, Overkill) don't, and neither does a reaction's own fire.")
	L.append("- **How often:** each reaction goes off at most once every %s s on one mutant (some wait longer: see the table)." % _n(B.REACT_CD))
	L.append("- **Flashpoint** burns a stack out the instant it lands, so nothing is left burning to react with.")
	L.append("")
	L.append("### The seven reactions (the burning fuel's)")
	L.append(_table(["Burning fuel", "Reaction", "What it does"], [
		["Rendered Lard", "Spatter", "Copies of %s of its stacks splash onto the nearest mutant within %d px (the burning one keeps its own). At most every %s s on one mutant." % [_p(B.SPATTER_SHARE, false), int(B.SPATTER_REACH), _n(B.SPATTER_CD)]],
		["Thermite Slurry", "Breach", "For %s s, every other fuel hits armor at %s, however weak it usually is against armor." % [_n(B.BREACH_SECONDS), "full strength" if B.BREACH_MULT <= 1.0 else _x(B.BREACH_MULT) + " or better"]],
		["Ion Gel", "Static jolt", "A %s s stun (half on a boss), at most every %s s." % [_n(B.JOLT_STUN), _n(B.JOLT_CD)]],
		["Swamp Napalm", "Burn-off", "Its stacks burn out %s as fast for %s the damage a tick: %s in all, much sooner. A stack burns off once." % [_x(1.0 / B.BURNOFF_TIME), _x(B.BURNOFF_DMG), _x(B.BURNOFF_DMG * B.BURNOFF_TIME)]],
		["Rocket Hooch", "Flashover", "Everything its stacks had left lands at once, %s, and they're gone." % _x(B.FLASHOVER_MULT)],
		["Rad Syrup", "Fallout", "For %s s the arriving fuel's stacks grow with age, like Rad Syrup's." % _n(B.FALLOUT_SECONDS)],
		["Fryer Oil", "Hot oil", "For %s s every other fuel hits health %s." % [_n(B.HOT_OIL_SECONDS), _p(B.HOT_OIL_BONUS)]],
	]))
	L.append("")
	L.append("### Combos (two fuels together)")
	L.append(_table(["Fuels", "Combo", "What it does"], [
		["Thermite + Ion Gel", "Thermal shock", "Shields and armor break together: %s of what's left of each, but no more than %s the damage the Thermite and Ion burns have left on that mutant. At most every %s s." % [_p(B.SHOCK_SHARE, false), _x(B.SHOCK_CAP), _n(B.SHOCK_CD)]],
		["Swamp Napalm + Rocket Hooch", "Inferno", "A flashover on a mutant burning with Napalm throws %s of its Napalm onto up to %d mutants nearby." % [_p(B.INFERNO_SHARE, false), B.INFERNO_TARGETS]],
		["Rendered Lard + Swamp Napalm", "Tar", "Slowed %s for %s s, and every burn on it lasts %s s longer (once a stack)." % [_p(B.TAR_SLOW, false), _n(B.TAR_SECONDS), _n(B.TAR_EXTEND)]],
		["Ion Gel + Rad Syrup", "Isotope arc", "A jolt carries %s of the aged Rad stacks to the nearest mutant within %d px." % [_p(B.ARC_SHARE, false), int(B.ARC_REACH)]],
	]))
	L.append("")
	L.append("### Reaction power")
	var cat: Dictionary = ItemDB.AFFIXES.get("catalytic", {})
	if not cat.is_empty():
		L.append("- The **Catalytic** affix rolls %s to %s **reaction power** on a part (more on better parts). A reaction is as strong as the burning fuel's reaction power; a combo takes the stronger of its two fuels." % [_p(float(cat["min"])), _p(float(cat["max"]))])
	L.append("- The BALANCE menu's **Fuel reactions** knob scales every reaction (0 turns them off).")
	L.append("")
	L.append("### Telling fuels apart")
	L.append("- On LIVE HIGH and ULTRA each fuel's flame has its own look: Lard's black smoke, Thermite's white-hot core, Ion Gel's arcs, Napalm's bog-gas bubbles, Hooch's afterburner jet with shock diamonds, Rad Syrup's sinking flame and fallout motes, Fryer Oil's popping oil. Where two fuels meet the colours blend, and a bright seam flickers on a mutant that's about to react.")
	L.append("- The flamethrower wears its fuels too (Settings: **FUEL STYLES**). Each tank wears its own fuel's look; the gun, the hose and the rack wear the loaded tank's, and change when you swap.")
	return "\n".join(L)


## A fuel's own rule in words (aging, fried cuts; anything else from the mechanics table).
static func _fuel_rule(fd: Dictionary) -> String:
	var m: Dictionary = fd.get("mechanics", {}).duplicate()
	var bits := []
	if m.has("age_bonus"):
		bits.append("each stack deals %s more for every second it has burned (up to %s)" % [_p(float(m["age_bonus"])), _p(float(m.get("age_cap", 0.0)))])
		m.erase("age_bonus")
		m.erase("age_cap")
	if m.has("fried"):
		bits.append("its kills drop cuts already fried: they skip the smoker and sell for %s" % _p(float(m["fried"])))
		m.erase("fried")
	var rest := EffectMechanics.describe(m)
	if rest != "":
		bits.append(rest)
	return "; ".join(PackedStringArray(bits)) if not bits.is_empty() else "-"


static func _mutants() -> String:
	var L := PackedStringArray()
	L.append("Pools below are at threat 0; they grow with the destination's rates and the difficulty curve every level. Elites have %s." % _x(Balance.ELITE_POOL_MULT))
	L.append("")
	L.append("**The mutants recast (v0.9.45).** Every mutant and boss is one of forty-three new creatures, kept at the art's own pixel size and walking in eight frames. A type is a different creature on each kind of map (Balanced, Armor, Shield, Health), and most slots have a second look that two spawns in five wear. The five types are named after the new cast: Drudge (was Shambler), Creeper (Skitter), Leaker (Glowbag), Platehide (Scrapper) and Behemoth (Tumor Hulk). Looks and names only: a type's health, speed, drops and size on screen are what they were.")
	L.append("")
	var who := []
	for id in EnemyDB.TYPES:
		var row := [EnemyDB.TYPES[id]["name"]]
		for th in ["balanced", "armor", "shield", "health"]:
			var names := []
			for a in EnemyDB.looks_of(id, th):
				var nm := EnemyDB.creature_name(a, id)
				if not names.has(nm):
					names.append(nm)
			row.append(" / ".join(PackedStringArray(names)))
		who.append(row)
	L.append(_table(["Type", "Balanced maps", "Armor maps", "Shield maps", "Health maps"], who))
	L.append("")
	var rows := []
	for id in EnemyDB.TYPES:
		var t: Dictionary = EnemyDB.TYPES[id]
		var k := Balance.MUTANT_POOL_MULT
		var mats := []
		for m in EnemyDB.material_of(id):
			mats.append(_mat(m))
		var common := []
		for d in WorldDB.DEST_ORDER:
			if float(WorldDB.DESTINATIONS[d]["roster"].get(id, 1.0)) > 1.0:
				common.append(_dest(d))
		rows.append([t["name"], _n(round(float(t["health"]) * k)), _n(round(float(t["shield"]) * k)) if float(t["shield"]) > 0.0 else "-",
			_n(round(float(t["armor"]) * k)) if float(t["armor"]) > 0.0 else "-", int(t["speed"]), "threat %d" % int(t["min_threat"]),
			WorldDB.CUTS[t["cut"]]["name"], ", ".join(PackedStringArray(mats)), ", ".join(PackedStringArray(common)) if not common.is_empty() else "-"])
	L.append(_table(["Mutant", "Health", "Shields", "Armor", "Speed", "Shows up from", "Meat", "Drops", "Common at"], rows))
	L.append("")
	L.append("- A destination's favourite mutants show up %d threat levels early and more often." % Balance.ROSTER_LEAN_THREAT_SHIFT)
	L.append("- Shields and armor come off before health, so fuels and parts that break shells (vs shields, vs armor) matter more as those pools grow.")
	L.append("")
	L.append("### Map bosses")
	L.append("v0.9.3. A run brings the map's boss: one of its mutants grown huge (%sx the size, %d%% of the speed), with %s times an elite's pools, shared out by the map's theme. v0.9.88: the elite it is sized from is the middle of that place's mutants, whichever one it is drawn as (it was the one drawn: a boss drawn as a Behemoth was 21 times one drawn as a Creeper before growth, and over six seeds the first boss had from 366 thousand to 81 million pools). v0.9.18: bosses come on a beat: at every threat level a run reaches that is a multiple of %d (from threat %d up), with a warning line %s s before, one at a time (a boss still alive at the next beat holds it until it dies; the BALANCE menu's bosses knob scales the beat, 0 turns them off). It counts as an elite. At the truck it doesn't vanish like a mutant: it stays and takes its turn on the bite clock again and again (**%d** heart every %s s at the most; v0.9.63) until it dies. It pays **favor** with the map's faction like a contract: (1 + threat / 10) x 20 (v0.9.26; it was Flux), beside its trophy and Black Ichor." % [
		_n(Balance.BOSS_SIZE), int(Balance.BOSS_SPEED_MULT * 100.0), _n(Balance.BOSS_POOL_MULT), Balance.BOSS_EVERY, int(Balance.BOSS_FROM), _n(Balance.BOSS_WARN), Balance.BOSS_HIT, _n(Balance.BITE_EVERY)])
	L.append("")
	L.append("- **How they look** (v0.9.40). Every mutant is a different creature on each map theme: mutated flesh wearing the junk that lies around that kind of place. Each theme has its own boss body (The Furnace on Balanced maps, The Stack on Armor, The Twin Dynamo on Shield, The Skullsquid on Health; The Stack and The Skullsquid have a second body that every other one of their maps wears), and each map's boss wears its own piece on its head. An elite carries a radiation sign over its bars; a boss carries a burning skull. Its size to hit is as before.")
	L.append("- **Its pools follow the map's theme.** Health maps: %d%% health. Armor maps: %d%% armor. Shield maps: %d%% shields. Balanced maps: a third each. Bring the fuel that answers the theme." % [
		int(BossDB.THEME_POOLS["health"]["health"] * 100.0), int(BossDB.THEME_POOLS["armor"]["armor"] * 100.0), int(BossDB.THEME_POOLS["shield"]["shield"] * 100.0)])
	L.append("- **Its hoard:** %d of the map's exotic material, +1 every 4 threat levels (at a place with none of its own, one of its theme-mates'), from any threat, its **trophy** (v0.9.88; a keystone half the time, before) and now and then **Black Ichor**, on top of an elite's drops." % Balance.BOSS_MATERIALS)
	L.append("- The BALANCE menu's **Boss chance** (0 turns them off) and **Boss toughness** change both.")
	var brows := []
	for d in WorldDB.DEST_ORDER:
		var mats := BossDB.materials(d).map(func(m): return String(ExoticDB.MATERIALS[m]["name"]))
		brows.append([_dest(d), BossDB.boss_name(d), String(BossDB.BOSSES[d]["line"]), String(WorldDB.THEMES[BossDB.theme_of(d)]["name"]), ", ".join(PackedStringArray(mats))])
	L.append(_table(["Place", "Boss", "", "Theme", "Drops"], brows))
	return "\n".join(L)


static func _places() -> String:
	var L := PackedStringArray()
	L.append("### Destinations")
	var themes := []
	for th in WorldDB.THEME_ORDER:
		var names := []
		for d in WorldDB.DEST_ORDER:
			if String(WorldDB.DESTINATIONS[d].get("theme", "")) == th:
				names.append(String(WorldDB.DESTINATIONS[d]["name"]))
		themes.append("**%s** (%s): %s. Its rule in the run, **%s**: %s" % [WorldDB.THEMES[th]["name"], String(WorldDB.THEMES[th]["desc"]).trim_suffix("."), ", ".join(PackedStringArray(names)), WorldDB.THEMES[th]["rule_name"], WorldDB.THEMES[th]["rule_desc"]])
	L.append("Sixteen places in four themes, four places each (since v0.8.0). A theme's places grow their mutants at the same rates (the same difficulty), with a different mix of mutants each; every place but the Outskirts is the turf of its own faction, and the new ones open one after another with the reputation of the place before. Each set has one home, each still blueprint and each exotic material drops at one place.")
	L.append("")
	for t in themes:
		L.append("- " + t)
	L.append("")
	L.append("**Map rules** (v0.9.28). Every theme fights a little differently; the Map tab names a place's rule and the HUD shows it for the run's first seconds. Plates: an armored mutant's armor is ×%s; when it burns off the mutant is stunned %s s and drops %s Scrap Metal (× its loot share). Radiation: a popped shield adds %s of the heat cap to the gun. Flood: each wave takes one of three lanes (%d px either way, where a wave spreads 50 elsewhere) and a pack has %d mutant more. Two fronts: a pack splits between the top and bottom of the field (%d px in from the edges); a lone mutant takes the edges in turn." % [
		_x(Balance.RULE_PLATE_ARMOR), _n(Balance.RULE_PLATE_STUN), _n(Balance.RULE_PLATE_SCRAP), _p(Balance.RULE_RAD_HEAT, false), int(Balance.RULE_FLOOD_SPREAD), Balance.RULE_FLOOD_EXTRA, int(Balance.RULE_FRONT_INSET)])
	for d in WorldDB.DEST_ORDER:
		var dd: Dictionary = WorldDB.DESTINATIONS[d]
		L.append("")
		L.append("#### " + String(dd["name"]))
		L.append(String(dd["desc"]))
		var u: Dictionary = dd["unlock"]
		var how := "open from the start"
		if u.has("threat"):
			how = "opens at best threat %d" % int(u["threat"])
		elif u.has("engine"):
			how = "needs the truck's engine at level %d" % int(u["engine"])
		elif u.has("rep"):
			how = "needs %s reputation %d" % [WorldDB.FACTIONS[u["rep"][0]]["name"], int(u["rep"][1])]
		var fac: String = dd["faction"]
		L.append("- **Unlock:** %s. **Market:** %s." % [how, (WorldDB.FACTIONS[fac]["name"] + " turf") if fac != "" else "neutral (a flat %s for any sauce, no reputation)" % _x(Balance.NEUTRAL_FIT)])
		var g: Dictionary = dd["growth"]
		var thn := String(WorldDB.THEMES.get(String(dd.get("theme", "")), {}).get("name", ""))
		L.append("- **Theme:** %s. **Growth a level:** health %s, armor %s, shields %s." % [thn, _x(float(g["health"])), _x(float(g["armor"])), _x(float(g["shield"]))])
		var ros := []
		for id in dd["roster"]:
			ros.append(String(EnemyDB.TYPES[id]["name"]))
		var mats := []
		for m in WorldDB.MAT_ORDER:
			if float(dd["mats"].get(m, 1.0)) > 1.0:
				mats.append("%s %s" % [_mat(m), _x(float(dd["mats"][m]))])
		if not ros.is_empty() or not mats.is_empty():
			L.append("- **Common mutants:** %s. **Extra drops:** %s." % [", ".join(PackedStringArray(ros)) if not ros.is_empty() else "a balanced mix", ", ".join(PackedStringArray(mats)) if not mats.is_empty() else "none"])
		var sets := _sets_at(d)
		var bps := []
		for fid in FuelDB.ORDER:
			var bp: Dictionary = FuelDB.FUELS[fid].get("blueprint", {})
			if not bp.is_empty() and String(bp["dest"]) == d:
				bps.append("%s (threat %d)" % [FuelDB.FUELS[fid]["still"], int(bp["threat"])])
		var exo := []
		for xm in ExoticDB.materials_at(d):
			exo.append("%s (threat %d)" % [ExoticDB.MATERIALS[xm]["name"], ExoticDB.DROP_FROM])
		L.append("- **Sets:** %s. **Still blueprints:** %s. **Exotic material:** %s." % [", ".join(PackedStringArray(sets)) if not sets.is_empty() else "none of its own",
			", ".join(PackedStringArray(bps)) if not bps.is_empty() else "none", ", ".join(PackedStringArray(exo)) if not exo.is_empty() else "none"])
	L.append("")
	L.append("### Factions")
	L.append("Each faction owns a destination's market. They like a taste (spicy / sweet / savory, 0 to %d), pay %s for their favourite cut, and reward reputation. Reputation comes only from selling them a sauce that fits better than ×1; it doesn't raise prices, it unlocks things." % [Balance.TASTE_CAP, _x(Balance.FAVORED_CUT_MULT)])
	var rows := []
	for f in WorldDB.FACTION_ORDER:
		var fd: Dictionary = WorldDB.FACTIONS[f]
		var rw := []
		for lvl in [1, 2, 3, 4]:
			rw.append("%d: %s" % [lvl, fd["rewards"][lvl]["text"]])
		var home := ""
		for d in WorldDB.DEST_ORDER:
			if WorldDB.DESTINATIONS[d]["faction"] == f:
				home = _dest(d)
		var rv := WorldDB.rival_of(f)
		rows.append([fd["name"], fd["who"], home, _taste(fd["ideal"]), WorldDB.CUTS[fd["cut"]]["name"], (WorldDB.FACTIONS[rv]["name"] if rv != "" else "none"), "<br>".join(PackedStringArray(rw))])
	L.append(_table(["Faction", "Who", "Turf", "Ideal taste", "Favourite cut", "Rival", "Reputation rewards"], rows))
	L.append("")
	L.append("**Rival factions** (v0.9.28). Factions pair off within a theme (the Reel Cult stands alone): the Bazaar Hagglers and the Mallrat Gangs; the Rust Barons and the Ironsides; the Tin Monks and the Slag Brothers; the Glow Cult and the Reactor Choir; the Neon Saints and the Storm Callers; the Sewer Kings and the Meat Ranchers; the Spore Mothers and the Gluttons' Court. Reputation earned by fighting on a turf (runs and crew trips; not sales or contracts) costs the rival %s of it, though a rival never drops below the threshold of the level it holds, and its favor is untouched. A faction at level %d sells its rival's exotic blueprints at ×%s the favor, paid in its own favor." % [
		_p(Balance.RIVAL_REP_SHARE, false), Balance.RIVAL_EXOTIC_LEVEL, _n(Balance.RIVAL_EXOTIC_MULT)])
	var lv := []
	for v in Balance.REP_LEVELS:
		lv.append(_n(float(v)))
	L.append("")
	L.append("Reputation levels 1 to 4 need %s points. Three things earn it:" % ", ".join(PackedStringArray(lv)))
	L.append("- **Fighting on their turf:** getting out of a run at a faction's destination earns %s for every mutant killed there (an elite counts %s; an ordinary mutant counts for the ones it stands in for, see Runs). A threat-16 run brings home about %d." % [
		_n(Balance.REP_PER_KILL), _n(Balance.REP_ELITE_KILLS), int(round(2800.0 * Balance.REP_PER_KILL))])
	L.append("- **The crew:** a cat's trip there earns %s of the same." % _p(Balance.CREW_REP_SHARE, false))
	L.append("- **Selling there:** a cut sold earns %s × (fit - 1) points when the fit is over ×1." % _n(Balance.REP_PER_GOOD_CUT))
	L.append("- Every point also earns a point of **favor** with that faction, to spend on exotic blueprints (see Exotic parts) and on re-rolls at the Refine tab (v0.9.14, with the truck parked on its turf) without losing reputation.")
	return "\n".join(L)


static func _meat() -> String:
	var L := PackedStringArray()
	L.append("### Cuts")
	var cuts := []
	for c in WorldDB.CUTS:
		var who := ""
		for id in EnemyDB.TYPES:
			if EnemyDB.TYPES[id]["cut"] == c:
				who = EnemyDB.TYPES[id]["name"]
		var fans := []
		for f in WorldDB.FACTION_ORDER:
			if WorldDB.FACTIONS[f]["cut"] == c:
				fans.append(String(WorldDB.FACTIONS[f]["name"]))
		cuts.append([WorldDB.CUTS[c]["name"], who, "◆" + _n(float(WorldDB.CUTS[c]["base"]) * Balance.MEAT_VALUE_BASE), ", ".join(PackedStringArray(fans)) if not fans.is_empty() else "-"])
	L.append(_table(["Cut", "From", "Base value", "Favourite of"], cuts))
	L.append("")
	L.append("- A cut's value is its base × (1 + %s × the threat level it dropped at)." % _n(Balance.MEAT_VALUE_PER_THREAT))
	L.append("- **Raw meat spoils:** it loses %s of its value an hour, down to %s. Each of the Pantry's first %d levels halves that. Sauce it to stop the clock." % [_p(Balance.RAW_DECAY_PER_HOUR, false), _p(Balance.RAW_FLOOR, false), Balance.PANTRY_CHILL_LEVELS])
	L.append("- The **Shoggoth Hatch** takes every raw cut at %s of its value: a dump for leftovers, not a business." % _x(Balance.SHOGGOTH_MULT))
	L.append("- **The Mystery Meat Farm** (v0.9.10, the yard's eighth plot): bought any time for %s, it grows **up to %d raw cuts every %d minutes**, a random mix of every cut worth what a threat-0 drop is, while you fight and while the game is closed. The BALANCE menu sets both numbers (MEAT FARM). v0.9.18: a harvest is never more than the pots can sauce in that time (one pot at kitchen 0: about %d cuts), so the farm follows the kitchen instead of piling raw meat for the Shoggoth." % [_cost(Balance.MEAT_FARM_COST), Balance.MEAT_FARM_CUTS, int(Balance.MEAT_FARM_MINUTES), int(floor(float(Balance.BATCH_PORTIONS) * Balance.MEAT_FARM_MINUTES * 60.0 / Balance.BREW_TIME))])
	L.append("")
	L.append("### The chef cat")
	L.append("- **Production > Kitchen > CHEF** hires a chef cat to run the kitchen. No fee up front: it takes **%s of every meat sale** for as long as it works there, and you can let it go any time." % _p(Balance.CHEF_CUT, false))
	L.append("- Whenever a pot is free and there's more raw meat than sauce on the way, it brews the best sauce it can from the recipes and ingredients you have, with the taste dials set as close as your dial upgrades reach, for the faction the truck is parked with (the one sell-to, v0.9.18). It sauces raw meat as sauces finish, the best-fitting sauce and the most valuable cuts first.")
	L.append("- **CHEF MODE** (v0.9.18, one switch): **MARKET** (brew what the turf pays most for; the contracts are yours) or **CONTRACTS FIRST** (every open contract first, then the market: what COOK AND DELIVER CONTRACTS did). Ingredient care and the surplus to the Shoggoth are always on; the parking keeps its own switch. The CHEF panel is three notes instead of five.")
	L.append("- It works on real time like the rest of the kitchen: while you fight and while the game is closed. You can still brew by hand.")
	L.append("- **PARKS THE TRUCK** (v0.9.11, on at first): the chef picks where the truck sells (parking it: the one sell-to). A reputation or favor goal's faction comes first (sales earn reputation); otherwise the open faction that pays the most for what's cooked and coming, after taste fit, its favourite cut and fatigue. It moves for 10% more, at most once a minute, and brews for whoever the truck sells to, with the fatigue on a taste counted, so it rotates tastes.")
	L.append("- **Ingredient care** (v0.9.11): it never brews with rare ingredients, or with what an open contract or your every-run feast needs, and it says once when it has nothing left it may use.")
	L.append("- **The surplus to the Shoggoth** (v0.9.11; always on since v0.9.18): raw meat past what the pots can sauce in an hour (v0.9.13; before, before it reached its spoilage floor, about 8 hours' worth) goes to the Shoggoth Hatch, the least valuable first.")
	L.append("- **CONTRACTS FIRST** (v0.9.10 as COOK AND DELIVER CONTRACTS; the chef's other mode since v0.9.18): for every faction's open contract it brews a sauce that meets the contract's taste, sauces that faction's cut with it, keeps those cuts out of the smoker and the contract's ingredient out of its other brews, and delivers the contract (paying its fee) as soon as everything is there, as long as the fee leaves what THE HANDS KEEP (v0.9.13; v0.9.16: the one reserve; v0.9.24: an amount, %s today). A faction at the top reputation level is left to you (v0.9.14). The cuts have to come from somewhere: runs, the crew or the Mystery Meat Farm." % UITheme.money(GameState.keep_cash))
	L.append("")
	L.append("### Sauce")
	L.append("- **Brew** (Production > Kitchen): pick a recipe, fill its ingredient slots (one of each slotted ingredient per batch) and set the taste dials. A batch makes **%d portions** and takes %d minutes (faster with Kitchen levels, which also add pots). One portion sauces one cut." % [Balance.BATCH_PORTIONS, int(Balance.BREW_TIME / 60.0)])
	L.append("- A sauce's taste = the recipe's base + its ingredients, then the dials (v0.9.27: every 2 Sauce Kitchen levels let you nudge each taste by 1 more, to %d). Each taste caps at %d (the Kitchen's levels 9 and 10 raise it, to %d)." % [Balance.KITCHEN_DIAL_MAX, Balance.TASTE_CAP, Balance.TASTE_CAP + Balance.KITCHEN_CAP_LEVELS])
	var rec := []
	for r in WorldDB.RECIPES:
		var rd: Dictionary = WorldDB.RECIPES[r]
		var src := "from the start" if bool(rd.get("starter", false)) else ""
		for f in WorldDB.FACTION_ORDER:
			for lvl in WorldDB.FACTIONS[f]["rewards"]:
				if String(WorldDB.FACTIONS[f]["rewards"][lvl].get("recipe", "")) == r:
					src = "%s reputation %d" % [WorldDB.FACTIONS[f]["name"], int(lvl)]
		rec.append([rd["name"], _taste(rd["base"]), int(rd["slots"]), _x(float(rd["value"])), src])
	L.append(_table(["Recipe", "Base taste (spicy / sweet / savory)", "Ingredient slots", "Value", "Where"], rec))
	L.append("")
	var ing := []
	for i in WorldDB.INGREDIENTS:
		var idd: Dictionary = WorldDB.INGREDIENTS[i]
		var src := "mutants and cats"
		if bool(idd.get("rare", false)):
			var sellers := []
			for f in WorldDB.FACTION_ORDER:
				for lvl in WorldDB.FACTIONS[f]["rewards"]:
					if String(WorldDB.FACTIONS[f]["rewards"][lvl].get("rare", "")) == i:
						sellers.append("%s (reputation %d)" % [WorldDB.FACTIONS[f]["name"], int(lvl)])
			src = "sold for %s by %s; Sphynx, Siamese and Blue cats" % [_money(float(idd["price"])), ", ".join(PackedStringArray(sellers))]
		ing.append([idd["name"], _taste(idd["taste"]), src])
	L.append(_table(["Ingredient", "Adds (spicy / sweet / savory)", "Where"], ing))
	L.append("")
	L.append("### Smoking")
	L.append("- The smoker holds %d cuts, +%d per Smoker level. In a run it cooks (time survived / %d s) of its load; if you die, the load comes out overcooked (%s)." % [Balance.SMOKER_BASE, Balance.SMOKER_PER_LEVEL, int(Balance.COOK_TIME), _x(Balance.OVERCOOKED_MULT)])
	L.append("- Between runs (and with the game closed) it smokes at %s that speed, a batch at a time, loading itself from your sauced meat (the cuts worth most to the faction you sell to first: v0.9.18, one sell-to, the faction whose turf the truck is parked on; the MEAT panel's **SELL TO** buttons park it, and the smoker's own target picker is gone)." % _p(Balance.SMOKER_IDLE_RATE, false))
	L.append("- **What the smoker gets through** (v0.9.85): one load a run, however long the run lasts (the load is done after %d s), and one load every %d s between runs. The pots sauce far more than that once runs go deep, so sauced meat piles up; it keeps (only raw meat spoils), and the smoker always takes the cuts worth most first. Sauced cuts of the same meat share one lot now: a long career's pile had come apart into thousands of small lots, and every load of the smoker sorted them all." % [int(Balance.COOK_TIME), int(Balance.COOK_TIME / Balance.SMOKER_IDLE_RATE)])
	L.append("- **The chef waits for the smoker** (v0.9.88): while more sauced meat is waiting than the smoker gets through in an hour parked (%s cuts at your smoker's level), the chef neither sauces nor brews, and says WAITING FOR THE SMOKER. Raw meat past the chef's own keep still goes down the hatch." % UITheme.grouped(GameState.smoker_hour()))
	L.append("")
	L.append("### Faction contracts (v0.8.2)")
	L.append("- Every faction whose turf is open and whose reputation with you is level 1 or more posts one order at a time (Kitchen, **DEALS**): its favourite cut, sauced or smoked (not overcooked) with its strongest taste at its ideal minus one or more, some of one common ingredient, and a fee. Sizes grow with your best threat T (up to 30): %d + %d × T cuts, %d + %d × T of the ingredient (no more than your Pantry holds), ◆%d × T^1.5." % [
		Balance.CONTRACT_CUTS_BASE, Balance.CONTRACT_CUTS_PER_THREAT, Balance.CONTRACT_ING_BASE, Balance.CONTRACT_ING_PER_THREAT, int(Balance.CONTRACT_CASH)])
	L.append("- **DELIVER** pays (1 + T/10) × %d **favor** (v0.9.26; it was Flux) and %d + %d × T reputation (and with it favor). The next order comes %d minutes later (the BALANCE menu's MARKET group sets it). **NEW ORDER NOW** swaps the order for another for %d of that faction's favor." % [
		Balance.FLUX_FAVOR, int(Balance.CONTRACT_REP_BASE), int(Balance.CONTRACT_REP_PER_THREAT), int(Balance.CONTRACT_MINUTES), Balance.CONTRACT_SKIP_FAVOR])
	L.append("")
	L.append("### Feasts (v0.8.2)")
	var frows := []
	for fid in WorldDB.FEAST_ORDER:
		var fe: Dictionary = WorldDB.FEASTS[fid]
		frows.append([fe["name"], WorldDB.CUTS[fe["cut"]]["name"], " + ".join(PackedStringArray((fe["ings"] as Array).map(func(i): return String(WorldDB.INGREDIENTS[i]["name"])))), fe["text"]])
	L.append(_table(["Feast", "Cut", "Ingredients", "For the next run"], frows))
	L.append("")
	L.append("- Cooked in the Kitchen (**FEAST**) from %d + %d × T cuts of its kind (raw, sauced or smoked), %d + T/2 of each ingredient and ◆%d × T^1.5 (T: your best threat, up to 30). The next run eats it (not the Gauntlet). **EVERY RUN** (on the feast, in the Kitchen; v0.9.17) cooks the one you pick before each run, yours and the 8-Ball's, whenever you have what it takes; not while a goal on the 8-Ball's list is saving Sprinkles, and not when it costs more than the last run's meat sold for (v0.9.84: on a young truck it ate more than a run earned)." % [
		Balance.FEAST_CUTS_BASE, Balance.FEAST_CUTS_PER_THREAT, Balance.FEAST_ING_BASE, int(Balance.FEAST_CASH)])
	L.append("")
	L.append("### Selling")
	L.append("- Park the truck on a destination (Map tab, or SELL TO in the Kitchen's MEAT panel) to sell to its faction: the one sell-to (v0.9.18), which the smoker and the chef read too. **Smoked meat sells the moment it is smoked** (v0.9.26): a run's load sells as the truck gets home and the result says what it made; the between-runs smoker's loads sell as each finishes. The counter's speed, the drip and the glut are gone; each Serving Counter level adds +%s to every cut's price." % _pp(Balance.COUNTER_PRICE_PER_LEVEL))
	L.append("- **Price of a cut** = its value × the sauce's value × **fit** × favourite cut (%s) × the Serving Counter's levels." % _x(Balance.FAVORED_CUT_MULT))
	L.append("- **Fit is three bands** (v0.9.26): a sauce within %.1f taste points of what the faction wants (straight-line across spicy, sweet and savory) is **RIGHT** (%s), within %.1f **NEAR** (%s), else **WRONG** (%s). The Map's faction panel shows what each wants and which band your sauces land in; the Kitchen says it as you set the dials. The neutral Outskirts market pays %s whatever the sauce. No fads, no fatigue: a faction wants what it wants, and selling it the same thing all day pays the same." % [Balance.FIT_RIGHT_DIST, _x(Balance.FIT_RIGHT), Balance.FIT_NEAR_DIST, _x(Balance.FIT_NEAR), _x(Balance.FIT_WRONG), _x(Balance.NEUTRAL_FIT)])
	return "\n".join(L)


static func _smokehouse() -> String:
	var L := PackedStringArray()
	L.append("The hub between runs. Tabs: **Loadout**, **Craft**, **Refine**, **Production**, **Map**, **Crew**; the cat counter is always on the right. **HIDE MAP** in Production folds the yard picture into a short list of the buildings and widens the panel.")
	L.append("")
	L.append("### Loadout")
	L.append("- The seven part slots, the fuel in each tank, and armor. The preview pig rebuilds as you swap.")
	L.append(_score())
	L.append("- **Loadouts:** save the gun under a name and put it back on later; copy or import a build code to share one; **ORDER THIS BUILD** makes a custom order from one (v0.9.18). Every 8-Ball order for you keeps one of its own, **ORDER: <NAME>**, kept up to date with the best you own for it (v0.8.8; orders for a cat keep none since v0.9.12).")
	L.append("- **Stash:** filter by worn, unworn, locked, unlocked, exotics, keystones, tier or quality (one or a range), slot or lane, one more test from a list (a behavior, an affix, a set, tempered, in a saved loadout, an order wants it, beats what you wear, a spare) and words typed into FIND (v0.9.55); the list sorts by slot, strongest, newest, most tempered or most affixes. **Lock** a part to protect it (**Space** locks or unlocks the selected part, here and in the Refine tab). **Scrap** a part (or **SCRAP SHOWN** for everything the filters show: the one bulk scrap since v0.9.17) for half of what went into it; a set piece is broken down for its faction's favor instead. Parts you wear, locked parts and parts in a saved loadout are never scrapped. SCRAP SHOWN takes keystones the list shows too (v0.9.12; lock one to keep it), but not exotics. **LOCK SHOWN** and **UNLOCK SHOWN** (v0.9.84), under SCRAP SHOWN, put your lock on everything the filters show or take it off, each with its count; a lock an order holds is left alone both ways.")
	L.append("- **Scrapping** returns %s of the part's crafting materials (by quality) plus %d + %d per tier Scrap Metal, gives back half of the named materials that went into it (v0.9.88, every step to its tier) and gives Chemicals for Mutated (%d) and Malevolent (%d) parts." % [
		_p(Balance.SCRAP_MAT_REFUND, false), Balance.SCRAP_METAL_BASE, Balance.SCRAP_METAL_PER_TIER, int(EndgameDB.MUTAGEN_SCRAP[3]), int(EndgameDB.MUTAGEN_SCRAP[4])])
	L.append("- **EQUIP BEST** (top left of the Loadout tab): with the Magic 8-Ball holding an order, the best you have for that ad (its keystone, its lanes highest tier first, 4 of its set's pieces, its exotic upgrade and its fuels); otherwise the parts that give the kit the most **power** (the estimate the crew and the Shoggoth use), keeping a keystone you wear and any set bonus you've reached, leaving your fuels alone. A Showroom ad's **EQUIP BEST: THIS BUILD** is the same button for that ad. (Cats wear no parts since v0.9.29, so the Crew tab has none.)")
	L.append("- **A blocked change says why** (v0.9.7): a fuel with no still, a mount the chassis doesn't have (v0.9.29: cats wear no parts, so none of a cat's). A red message names it.")
	L.append("- **The stash list's filters** (v0.9.55). Above the list: what it shows, TIER (to T5, or a range), slot or SET PIECES, lane, **QUALITY**, and **MORE**, one more test from a list: a behavior (any, none, an empty slot, or one by name), an affix by name, a top-quarter roll, an affix for a loaded fuel, a set, a + part, tempered or not, in a saved loadout or in none, wanted by an order, better than what you wear, a spare. The **FIND box** takes any words on a part (name, slot, lane, T5, quality, affix, behavior, set). **SORT** orders the list by slot, strongest, newest, most tempered or most affixes. The corner says how many parts are shown, CLEAR goes back to all of them, and SCRAP SHOWN scraps what the filters leave.")
	L.append("- **The loot filter is gone** (v0.9.89). Nothing drops a part since v0.9.88, so there was nothing left for it to filter. With it went its rules and ready-made filters, the 8-BALL tab's LOOT FILTERS page, the stash's condition search and saved views (they were built with the filter's rule editor), the coloured marks, FAILS LOOT FILTER, NO ORDER WANTS and FOUND, NOT CRAFTED among the stash's filters, the stash limit and its stops, SCRAP WHAT NO ORDER WANTS, the targeted-loot pick and A PART HUNT. An old save's filters, saved searches and marks are dropped as it loads, with a note; every part stays.")
	L.append("")
	L.append("### Craft and Refine (the Workbench)")
	L.append("- **CRAFT tab, PARTS:** pick a slot and a tier, then a lane. A part costs ◆ plus its slot's material (%s for T1 to T5), and from T3 the slot's mutant material (v0.9.88: Materials and recipes, in Starting out). Workbench levels raise the odds of a better quality." % ", ".join(PackedStringArray([str(ItemDB.TIER_MATERIAL_COST[1]), str(ItemDB.TIER_MATERIAL_COST[2]), str(ItemDB.TIER_MATERIAL_COST[3]), str(ItemDB.TIER_MATERIAL_COST[4]), str(ItemDB.TIER_MATERIAL_COST[5])])))
	L.append("- **CRAFT tab, SET BLUEPRINTS:** buy set blueprints with the set's faction's favor and craft the pieces (they roll a lane at your best tier). **BENCH:** Workbench upgrades, quality odds and the lane blueprints you know.")
	L.append("- **REFINE tab:** filter the parts on the left (worn, unworn, on the crew, locked, in a loadout, with a behavior, below Malevolent; slot, lane, tier, quality, or an affix the part carries), pick one, and refine it on the right. **REFINE THIS PART** in the Loadout tab opens it there. **Favor re-rolls** (v0.9.14): next to REROLL and MUTATE, the same roll for the favor of the faction whose turf the truck is parked on: %d × (1 + tier) favor for an affix (a T4 one: %d), twice that for the behavior; flat, with no escalation." % [Balance.FAVOR_REROLL_BASE, Balance.FAVOR_REROLL_BASE * 5])
	L.append("  - **Quality up** one step at a time (◆ and materials; Mutated to Malevolent costs %s)." % _x(Balance.MAL_UPGRADE_MULT))
	L.append("  - **Reroll** one affix (◆; the second affix you touch on a part adds materials, the third favor with the parked faction). Each try on the same affix costs %s more, up to %s." % [_p(Balance.REROLL_COST_GROWTH - 1.0, false), _x(Balance.REROLL_COST_CAP)])
	L.append("  - **Optimize** an affix: +10% of its range toward the top, paid in the slot's material.")
	L.append("  - **Mutate**: pick the mutation you want from the list (v0.9.88; it was a roll), or add one at Mutated quality and up, for %d of that mutation's mutant material and Chemicals: %d (T1 and T2), %d (T3), %d (T4)." % [RecipeDB.MUTATION, Balance.MUTAGEN_CHEM, 2 * Balance.MUTAGEN_CHEM, 4 * Balance.MUTAGEN_CHEM])
	L.append("  - (v0.9.26: it was Mutagen: 1, 2 and 4.")
	L.append("  - **Re-forge** a part into another lane of its slot that you know, keeping its tier, quality, affixes and behavior, for twice the tier's material and a quarter of the part's price.")
	var tg := 0.0
	for g in Balance.TEMPER_GAIN:
		tg += float(g)
	var tcosts := []
	var tsum := 0
	for c in Balance.TEMPER_CASH_TABLE:
		tcosts.append(UITheme.grouped(int(c)))
		tsum += int(c)
	L.append("  - **Temper** (v0.8.2) a part, +1 to +%d: each level lifts its primary stat, its lane's benefit lines and its affix rolls (+%s for the first level, a little less each level after, ×%s at +%d). v0.9.91: tempering is spread over the tiers. A tier 2 part holds +%d, tier 3 +%d, tier 4 +%d, tier 5 +%d (a keystone goes by the top tier you can build, an exotic is tier 5), at any quality. It was Malevolent tier 4 and 5 parts only. A level's Sprinkles, +1 to +%d: ◆%s. That is ◆%s a part; it was ◆1,359,961, at ◆12,000 × 1.5 a level. Each level also costs %d × n of the slot's material and %d × %s^(n-1) × 10 Chemicals, as before. A tempered part shows +n after its name. The hands temper a part before its next tier step when the temper costs less Sprinkles, and before they work its rolls." % [
		Balance.TEMPER_MAX, _p(float(Balance.TEMPER_GAIN[0]), false), _n(snappedf(1.0 + tg, 0.001)), Balance.TEMPER_MAX,
		int(Balance.TEMPER_TIER_CAP[2]), int(Balance.TEMPER_TIER_CAP[3]), int(Balance.TEMPER_TIER_CAP[4]), int(Balance.TEMPER_TIER_CAP[5]),
		Balance.TEMPER_MAX, ", ".join(PackedStringArray(tcosts)), UITheme.grouped(tsum),
		Balance.TEMPER_MAT, Balance.TEMPER_MUTAGEN, _n(Balance.TEMPER_MUTAGEN_STEP)])
	L.append("")
	L.append("### The yard and the shack")
	var rows := []
	for id in WorldDB.UPGRADES:
		var u: Dictionary = WorldDB.UPGRADES[id]
		rows.append([u["name"], String(u["where"]).capitalize(), u["desc"], ("%d (%d with the second band)" % [int(u["max"]), WorldDB.upgrade_top(id)]) if u.has("band") else str(int(u["max"])), _cost(WorldDB.cost_at(u["cost"], 0))])
	L.append(_table(["Upgrade", "Where", "What it does", "Max level", "First level"], rows))
	L.append("")
	L.append("Prices in ◆ rise with each level; materials rise a step each level.")
	L.append("")
	L.append("- **The second band** (v0.8.2; v0.9.27: six levels, was ten, and no Shards). The Kitchen, Pantry, Storage Shed, the Salvage Yard, the Catnip Plant, the Smoker, the Serving Counter and the Bigger Counter go %d levels past their old top at steep prices: level max+k costs the last old level's ◆ × %s × %s^(k-1), plus %d × k of each of the building's materials. Each level does what the building's levels always did (the Shed adds %d storage a level there, the Pantry %d, the Salvage Yard %d of each material an hour; the Kitchen's levels 9 and 10 raise the taste ceiling). The Overseer buys them too." % [
		WorldDB.BAND_LEVELS, _n(WorldDB.BAND_CASH_MULT), _n(WorldDB.BAND_CASH_STEP), WorldDB.BAND_MAT_PER_LEVEL, Balance.MAT_CAP_PER_SHED_BAND, Balance.ING_CAP_PER_PANTRY_BAND, int(Balance.VAT_PER_BAND_LEVEL)])
	L.append("- **Folded buildings** (v0.9.27). The Freezer is the Pantry's first %d levels (each halves how fast raw meat spoils); the Spice Rack, Sugar Press, Stock Pot and Flavor Overdrive are the Sauce Kitchen's levels; the Scrap Sifter, Rendering Vat and Sludge Drip are one Salvage Yard that makes all three materials. An older save gets the Sprinkles it spent on them back, and its vats' highest level as the Yard's." % Balance.PANTRY_CHILL_LEVELS)
	L.append("- **Storage** (v0.8.2: for everything). Each material holds %d, +%d per Storage Shed level, and each ingredient %d, +%d per Pantry level. Runs, crew trips, scrapping, cats and vats all stop at these: what doesn't fit is **sold** for %s Sprinkles a unit of material and %s an ingredient (the result screen says STORAGE FULL). What you already hold past a cap is kept." % [
		Balance.MAT_CAP_BASE, Balance.MAT_CAP_PER_SHED, Balance.ING_CAP_BASE, Balance.ING_CAP_PER_PANTRY, _n(Balance.OVERFLOW_MAT_PRICE), _n(Balance.OVERFLOW_ING_PRICE)])
	L.append("")
	L.append("### While you're away")
	L.append("Brewing, the vats, spoilage, fatigue, cats, the smoker, sales and crew trips all run on real time and catch up when you come back.")
	return "\n".join(L)


static func _cats() -> String:
	var L := PackedStringArray()
	L.append("### The cat counter")
	L.append("- Stray cats line up at the counter, one every %d s (%s faster per Catnip Plant level). Up to %d wait in line, +%d per Bigger Counter level." % [int(Balance.CAT_INTERVAL), _p(Balance.CATNIP_SPEED_PER_LEVEL, false), Balance.CAT_QUEUE_BASE, Balance.CAT_QUEUE_PER_LEVEL])
	L.append("- **Coming next** (v0.9.29). The counter shows the next %d coats on their way, rolled ahead, so a Blue or a Cinder cat coming up is something to wait for (RARE!). Switching lures re-rolls them." % Balance.CAT_COMING)
	L.append("- **High five** the cat at the front for what it brings, or **hire** it for your crew.")
	L.append("- **High-Five Machine** (%s for the first level, three levels, at the counter): high-fives the cat at the front by itself, offline too: at half the rate cats arrive, three quarters at level 2, as fast as they come at level 3. Its high fives pay the plain amount; yours pay %d%% more. Coats you pick are **set aside on its shelf** (%d; v0.9.50), where a click sends one to the front of the line to high-five or hire; it stops only when the shelf is full. There is no off switch." % [_cost(Balance.scale_cash(WorldDB.cost_at(WorldDB.UPGRADES["five_machine"]["cost"], 0), Balance.UPGRADE_COST_MULT)), int(round((Balance.CAT_HAND - 1.0) * 100.0)), Balance.CAT_SHELF])
	L.append("- **What a high five pays** (v0.9.50, from scratch). Every coat has a small table and pays one line of it. A common cat pays about %d%% of what a run brings: Sprinkles against what your runs' meat sells for, materials against what your runs bank (a moving average of your runs, at its highest so far, so it keeps pace with you and never drops). Ingredients, favor and exotic material grow with your best threat. Material over the Shed's cap is sold, as everywhere." % int(round(Balance.CAT_SHARE * 100.0)))
	for c in WorldDB.CATS:
		L.append("  - **%s** (%s%s): %s." % [WorldDB.CATS[c]["name"], _p(float(WorldDB.CATS[c]["weight"]) / 113.0, false), ", rare" if WorldDB.CATS[c].get("rare", false) else "", GameState.cat_reward_name(c).to_lower()])
	L.append("- **Rare coats** grow likelier with your best threat: twice as likely at threat 30, three times at 60. **No cat brings a part** (v0.9.88): the common coats can bring their own mutant material, the Siamese, Blue and Crimson cats the material of **the place set on the Map**, the Spirit cat that place's trophy. **Boosts** are for your next run that gets out, up to %d: MEAT is +%d%% value on that run's raw meat, MATERIAL is %d more of that run's place's material. The **Cinder cat** offers three: %d of the trophy of the place set on the Map, a pile of exotic material, or one Black Ichor. Now and then a **golden cat** stops at the counter for a minute, worth %d high fives; the machine leaves it for you." % [Balance.CAT_BOOST_CAP, int(round(Balance.CAT_BOOST_MEAT * 100.0)), Balance.CAT_BOOST_PLACE, WorldDB.CAT_CHOICE_TROPHIES, int(Balance.CAT_GOLD_MULT)])
	var total := 0.0
	for c in WorldDB.CATS:
		total += float(WorldDB.CATS[c]["weight"])
	var rows := []
	for c in WorldDB.CATS:
		var cd: Dictionary = WorldDB.CATS[c]
		rows.append([cd["name"], GameState.cat_reward_name(c).to_lower(), _p(float(cd["weight"]) / total, false), WorldDB.CREW_PERKS[c]["text"]])
	L.append(_table(["Cat", "High five brings", "How often", "Knack on the crew"], rows))
	L.append("")
	L.append("**Lures** (bought once, one active at a time) make one coat show up %s as often; a coat's lure is sold once you have high-fived that coat (v0.9.50):" % _x(Balance.LURE_WEIGHT))
	for id in WorldDB.LURES:
		var lu: Dictionary = WorldDB.LURES[id]
		L.append("- **%s** (%s): %s" % [lu["name"], _cost(lu["cost"]), lu["desc"]])
	L.append("")
	L.append("### The crew")
	var hc := []
	for c in Balance.CREW_HIRE_COSTS:
		hc.append(_money(float(c)))
	L.append("- Hire up to **%d cats** off the counter: %s for the first, second and third. Its coat is its knack (table above)." % [Balance.CREW_MAX, ", ".join(PackedStringArray(hc))])
	L.append("- **Cats wear no parts** (v0.9.29). A cat's strength on its trips is three things: the **Crew Training** building at the cat counter (every cat holds threat %s + %s a level, to %s at level %d; the Overseer's cat counter group buys it), its coat's knack, and a **trait** it rolls when hired, shown on its card and the Crew tab:" % [
		_n(Balance.CREW_HOLD_BASE), _n(Balance.CREW_HOLD_PER_LEVEL), _n(Balance.CREW_HOLD_BASE + Balance.CREW_HOLD_PER_LEVEL * int(WorldDB.UPGRADES["crew"]["max"])), int(WorldDB.UPGRADES["crew"]["max"])])
	for t in WorldDB.TRAIT_ORDER:
		L.append("  - **%s**: %s." % [WorldDB.CREW_TRAITS[t]["name"], WorldDB.CREW_TRAITS[t]["text"]])
	L.append("  Builds are yours alone: an order is never for a cat, and parts an older save's cats wore are back in the stash.")
	var mins := []
	for m in Balance.CREW_TRIP_MINUTES:
		mins.append(("%d minutes" % int(m)) if int(m) < 60 else ("%d hour%s" % [int(m) / 60, "" if int(m) == 60 else "s"]))
	L.append("- **Expeditions:** send a cat to an open destination at a threat up to your best, for %s. It fights on its own (also with the game closed) and brings home meat, Scrap, Bits, Chemicals, ingredients and elite Chemicals as a run would, and **named materials by the hour** (v0.9.88; no parts): each hour out %s of the place's material and %s mutant materials of the kinds that live there, twice that from threat %d. No trophies and no Black Ichor: a cat fights no boss (a hired Cinder cat is the exception for trophies). Longer trips bring more meat, but less a minute." % [", ".join(PackedStringArray(mins)), _n(RecipeDB.CAT_PLACE_HOUR), _n(RecipeDB.CAT_MUTANT_HOUR), int(RecipeDB.DEPTH[0][0])])
	L.append("- The planner shows the threat the cat should hold there, the **odds** of a clean trip (%s to %s) and the expected haul. A trip that goes wrong brings home %s to %s of the haul, and the cat rests for a while (%s of the trip, at least %d minutes)." % [
		_p(Balance.CREW_ODDS_MIN, false), _p(Balance.CREW_ODDS_MAX, false), _p(Balance.CREW_FAIL_HAUL_MIN, false), _p(Balance.CREW_FAIL_HAUL_MAX, false), _p(Balance.CREW_REST_FRAC, false), int(Balance.CREW_REST_MIN / 60.0)])
	L.append("- **RECALL** brings a cat home early with a quarter of the haul.")
	L.append("- The **chef cat** is a separate hire, in Production > Kitchen > CHEF (see Meat, sauce and selling).")
	L.append("")
	L.append("### The Overseer")
	L.append("- A big floating eye over the Production yard (or THE OVERSEER at the top of the folded list). Click it to wake it (no fee) and it **buys Production upgrades for you**: from its groups in the order you set on 8-BALL > YARD (v0.9.38), the cheapest thing first within a group, at most one every %d s, never touching the share of your Energy Sprinkles the hands keep back (8-BALL tab)." % int(Balance.OVERSEER_EVERY))
	L.append("- You pick what it may buy (8-BALL > YARD): **stills** (building a still for a blueprint you own, still and tank levels, levels of attachments you've fitted, yard expansions; never a new attachment), **the shack**, **the yard**, **the garage** and **the cat counter** (v0.9.27: the kitchen dials folded into the kitchen). Its panel shows what it buys next (or saves up for), and what it has bought and spent.")
	L.append("- It works while the game runs, runs included (quietly; it's in the debug log), not while the game is closed. Switch it off or close its eye any time.")
	return "\n".join(L)


static func _endgame() -> String:
	var L := PackedStringArray()
	L.append("### Infested runs")
	L.append("Past threat **%d** a run turns Infested:" % EndgameDB.INFESTED_FROM)
	L.append("- from threat %d every named material drops in twos, from %d in threes (v0.9.88; while parts dropped, their quality rose here);" % [int(RecipeDB.DEPTH[0][0]), int(RecipeDB.DEPTH[1][0])])
	L.append("- every level adds a **mutator** (below), and each one raises elite Chemicals. A run that starts past threat %d gets one for every level it skipped. There are five, so the same mutator lands again, **three times at the most** (v0.9.88: when every one has landed three times, at threat %d, no more land; before there was no limit, and Armored Season's fourth landing made armor at an Armor place 190 times itself by threat 40). Elite Pack adds each time (3 times, then 5, 7: v0.9.84, it multiplied before), the others multiply (two Heat Waves: the gun cools at 49%% of its speed; two Swarms: 2.25 times the mutants at 49%% of the health);" % [EndgameDB.INFESTED_FROM, EndgameDB.INFESTED_FROM + EndgameDB.MUTATORS.size() * Balance.MUTATOR_MAX])
	L.append("- elites past threat 15 drop Chemicals, more with every mutator.")
	var rows := []
	for mid in EndgameDB.MUTATORS:
		var m: Dictionary = EndgameDB.MUTATORS[mid]
		rows.append([m["name"], m["desc"]])
	L.append(_table(["Mutator", "What it does"], rows))
	L.append("")
	L.append("### The weekly Gauntlet")
	L.append("- Opens at best threat %d. Each week has one destination and %d mutators, the same for everyone. Arm it with WEEKLY GAUNTLET on the Map and your next run is the Gauntlet: it starts at threat %d with those mutators." % [EndgameDB.GAUNTLET_START_THREAT, EndgameDB.GAUNTLET_MUTATORS, EndgameDB.GAUNTLET_START_THREAT])
	L.append("- The board keeps your best Gauntlet runs of the week (deepest threat, then longest time), by main fuel, with each run's build code to copy.")
	L.append("")
	L.append("### Chemicals from elites, favor from sets")
	L.append("- **Elite Chemicals** (v0.9.26; Mutagen before): elites past threat 15 (%s) drop %d Chemicals, scrapping a Mutated part gives %d and a Malevolent %d (Veined cats bring Chemicals too). Behaviors and tempers cost Chemicals." % [_p(EndgameDB.MUTAGEN_ELITE_CHANCE, false), Balance.MUTAGEN_CHEM, int(EndgameDB.MUTAGEN_SCRAP[3]) * Balance.MUTAGEN_CHEM, int(EndgameDB.MUTAGEN_SCRAP[4]) * Balance.MUTAGEN_CHEM])
	L.append("- **Set favor** (v0.9.26; Blueprint Shards before): breaking down a set piece pays favor with the set's faction (its home map's), Siamese and Blue cats pay the parked faction. Set blueprints cost %d favor with the set's faction." % Balance.SET_BLUEPRINT_COST)
	L.append("")
	L.append("### Where to push")
	L.append("- Compare destinations by their growth: the Rust Flats piles on armor, the Glow Crater shields, the Sewer Delta health. Bring fuels and parts that answer the pool that grows fastest there.")
	L.append("- The Shoggoth's AUTO truck setting uses an estimate of what your kit holds at a destination: a good guide to how deep to go.")
	return "\n".join(L)


## v0.7.9: the SHOWROOM tab's ads (BuildAds). v0.9.0: the lab's sixty-build pool, ten in stock at a time.
static func _showroom() -> String:
	var L := PackedStringArray()
	L.append("The Smokehouse's **SHOWROOM** tab sells flamethrowers. The ads are jokes; the builds are real: the balance lab's %d finished builds, two for every set, all tested under the same balance (v0.9.41: rebuilt from scratch as five set pieces, a keystone and an exotic). It stocks %d at a time, %d of each style, with **new stock after every run**: it shows every ad of a style before it shows one again, so a new game and five runs show all of them; an ad on order stays listed until the order is done, and the guide below has them all. In the game each ad also checks its parts list against your stash, links to the set blueprints and the fuel's exotics, and has **ORDER NOW!**: the Magic 8-Ball's plan for the build, what you wear of it, **ORDER IT** (the 8-Ball then works for it: it flies for the materials the build lacks and builds its pieces; with an order already in hand, **ADD TO THE LIST**), **MY BUILD** (marks it as the one build that is yours), **EQUIP BEST: THIS BUILD** (puts on the best you have for it) and **CRAFT WHAT I CAN** (builds what you can pay for now). **CUSTOMIZE** (v0.8.8) starts a custom order from the ad, and **+ CUSTOM ORDER** one from the kit you wear: your own build, ordered like an ad." % [BuildAds.ADS.size(), GameState.SHOWROOM_PER_ARCH * BuildAds.ARCH_ORDER.size(), GameState.SHOWROOM_PER_ARCH])
	L.append("")
	L.append("**Reading an ad** (v0.9.41: rebuilt from scratch). A finished build is **%d pieces of one set, one keystone and one exotic**: a lane for every slot (the set pieces sit on the build's lanes), a keystone (the Miser builds borrow one), the exotic in the slot the ad names, its fuels (the first is the signature) and three affixes worth hunting on every part. **Lab** is the threat a robot pig held at the build's home map, starting at threat %d, with every part Malevolent and near-perfect rolls (2 seeds), at T4 and at T5. **The exotic** line says what the build's exotic does and what the lab measured it adding, against the same build with a plain part in that slot." % [BuildAds.SET_NEEDS, BuildAds.LAB_START])
	L.append("")
	var rows := []
	for ad in BuildAds.ADS:
		var fuels := []
		for f in ad["fuels"]:
			fuels.append(_fuel(f))
		rows.append([ad["product"], ad["arch"], BuildAds.set_label(ad), ", ".join(PackedStringArray(fuels)), _dest(ad["dest"]), "%.1f" % float(ad["lab"]), "%.1f" % float(ad.get("lab5", ad["lab"]))])
	L.append(_table(["Build", "Style", "Set", "Fuels", "Home", "Lab T4", "Lab T5"], rows))
	for ad in BuildAds.ADS:
		L.append("")
		L.append("### %s" % ad["product"])
		L.append("**%s** (%s, %s). \"%s\" %s" % [ad["arch"], BuildAds.ARCH_BLURB[ad["arch"]], BuildAds.set_label(ad), ad["tagline"], ad["pitch"]])
		L.append("")
		for h in ad["how"]:
			L.append("- " + String(h))
		L.append("")
		var prow := []
		for slot in ItemDB.SLOTS:
			var sp := BuildAds.slot_part(ad, slot)
			var what: String = String(sp["name"]) + (" (keystone)" if sp["kind"] == "keystone" else "")
			prow.append([_slot(slot), what])
		L.append(_table(["Slot", "Part"], prow))
		var fuels := []
		for f in ad["fuels"]:
			fuels.append(_fuel(f))
		L.append("")
		L.append("**Set:** %d %s pieces. **Fuels:** %s. **Affixes:** %s. **Home:** %s. **Lab:** threat %.1f at T4, %.1f at T5." % [BuildAds.set_need(ad, String(ad["set"])), BuildAds.set_label(ad),
			", ".join(PackedStringArray(fuels)), ", ".join(PackedStringArray(BuildAds.affix_names(ad))), _dest(ad["dest"]), float(ad["lab"]), float(ad.get("lab5", ad["lab"]))])
		var up := BuildAds.upgrade(ad)
		if not up.is_empty():
			L.append("")
			L.append("**The exotic:** %s (%s, in the %s slot%s). %s. Lab: %+.1f threat." % [up["name"], BuildAds.upgrade_kind(up), String(ItemDB.SLOT_NAMES[up["slot"]]).to_lower(),
				("; the fuel becomes " + String(up["transform"])) if up["transform"] != "" else "", up["text"], float(up["gain"])])
		for m in BuildAds.mutations(ad):                 # v0.9.2
			L.append("")
			L.append("**Behavior to seek:** %s (%s), on any part of the build. Lab: %+.1f threat." % [BuildAds.mutation_name(m), String(ItemDB.BEHAVIORS[m].get("desc", "")).to_lower(), float(ad.get("mut_gain", 0.0))])
	L.append("")
	L.append(BuildAds.FINE_PRINT % ["T4 (and T5 for the T5 column)", BuildAds.LAB_START])
	return "\n".join(L)


static func _tuning_names() -> String:
	var out := PackedStringArray()
	for k in Tuning.KNOBS:
		out.append(String(k[1]).to_lower())
	return ", ".join(out)


static func _limits_text() -> String:
	var out := PackedStringArray()
	for n in Settings.FPS_LIMITS:
		if int(n) > 0:
			out.append(str(n))
	return ", ".join(out)


## v0.9.21: the prestige.
## v0.9.86: the score.
static func _score() -> String:
	var L := PackedStringArray()
	L.append("- **The score** (v0.9.86). A kit **holds threat N**: one number for the whole kit, at the place picked on the Map. The Loadout tab shows it under the kit's numbers, with where the Shoggoth was last forced home with that build there once it has flown it. A part in a list shows **+0.4** or **-1.2**: what wearing it in place of the part in its slot would do to that number. (Before, the list showed a share of the sheet's power, +12%, and the sheet called a kit that reaches threat 45 good for 21.6.)")
	L.append("  - **What it is.** The sheet's power (peak DPS, the share of the time it can fire, fuel, the fuel mix, reach) times what the sheet cannot see: a set's mechanics, the keystone, the exotic, the mutations. Each of those counts for what the lab found it worth on finished Showroom builds (five set pieces, the keystone and the exotic at T5, Malevolent, the half-step, temper +%d): %s flights, fitted %s. It is an estimate: the fit's spread is about %s threat levels on the Showroom's finished builds and about %s on a build the lab has not flown (one standard deviation). A mutation's, a keystone's and an exotic's worths are read inside a build: the same kit with it and without. A set's worth also carries the strength of the builds it was flown on (a build is its set), so it tells a Showroom build's level better than it tells what one more piece adds." % [
		Balance.TEMPER_MAX, UITheme.grouped(ScoreFit.RUNS), ScoreFit.FITTED, _n(ScoreFit.SPREAD), _n(ScoreFit.SPREAD_NEW)])
	L.append("  - **The scale.** The line from power to threat is the one the game has had since v0.7.0, so a kit with no set, keystone, exotic or mutation reads as it always did (a starter gun: about 6). Deep, the number is where the Shoggoth is forced home, not where the pig would die: the two part ways from threat %d and are %s levels apart from %d on (the lab's finished kits, flown both ways)." % [int(Balance.SCORE_UNDER_FROM), _n(ScoreFit.UNDER), int(Balance.SCORE_UNDER_FULL)])
	L.append("  - **Your truck moves it.** The lab's pig has no legacy hit points and no feast, and it flew each build at its set's home. Every time the Shoggoth is forced home, the place's figure moves a third of the way to what that mark says (all the way the first time, never more than %d levels), and a place with no mark of its own takes the others' middle. So the number settles on what your builds do on your truck; a part's +0.4 does not change with it." % int(Balance.SCORE_CAL_MAX))
	L.append("  - **What goes by it:** the numbers on the list's rows; EQUIP BEST when no build is marked MINE; the stash list's MY KIT IS STRONGER WITH IT; IMPROVE AND SWAP (of two copies of a piece at the same level, the better is the one the kit holds more with; and a piece behind in level goes on as it is when the kit holds more with it, a set's next bonus say); the truck's AUTO call; and where the 8-Ball starts a build the Shoggoth has not flown (three minutes of threat under the number). MOST POWER and BEST FOR THE PLACE are gone (the picker went in v0.9.81).")
	L.append("  - **What it does not know:** how you play. The lab's pilot fires in short bursts and never overheats, so anything that pays for running hot or bleeding reads low. A mutation's worth is its average over thirty-six builds, not its worth on yours, and one that measured under nothing counts as nothing (two flights a build is not enough to call a mutation harmful). Anvil was flown alone, without the Fixated it needs. Where the pig dies moves in steps: bosses come every five levels and most kits die at one.")
	L.append("")
	L.append("  What the lab measured, in threat levels: the same finished kit flown with the thing and without it, averaged over the Showroom builds that carry it (the number in brackets). Bosses come every five levels, so one build's figure moves in steps; the averages are steadier. The score's own weights are fitted to all the flights together and differ from these.")
	L.append("")
	var rows := []
	var lv := func(v) -> String: return ("%+.1f" % float(v)).replace("+0.0", "0.0").replace("-0.0", "0.0")
	var beh: Array = ScoreFit.LAB_BEH.keys()
	beh.sort_custom(func(a, b): return float(ScoreFit.LAB_BEH[a][0]) > float(ScoreFit.LAB_BEH[b][0]))
	rows.append(["Mutations (one worn alone, every build)", ", ".join(PackedStringArray(beh.map(func(b): return "%s %s" % [String(ItemDB.BEHAVIORS.get(b, {}).get("label", b)), lv.call(ScoreFit.LAB_BEH[b][0])])))])
	var keys: Array = ScoreFit.LAB_KEY.keys()
	keys.sort_custom(func(a, b): return float(ScoreFit.LAB_KEY[a][0]) > float(ScoreFit.LAB_KEY[b][0]))
	rows.append(["Keystones", ", ".join(PackedStringArray(keys.map(func(k): return "%s %s (%d)" % [BuildAds.keystone_name(String(k)), lv.call(ScoreFit.LAB_KEY[k][0]), int(ScoreFit.LAB_KEY[k][1])])))])
	var sets: Array = ScoreFit.LAB_SET.keys()
	sets.sort_custom(func(a, b): return float(ScoreFit.LAB_SET[a][2]) > float(ScoreFit.LAB_SET[b][2]))
	rows.append(["Sets: three pieces, four, five, over none (two builds each)", ", ".join(PackedStringArray(sets.map(func(k): return "%s %s / %s / %s" % [BuildAds.set_title(String(k)), lv.call(ScoreFit.LAB_SET[k][0]), lv.call(ScoreFit.LAB_SET[k][1]), lv.call(ScoreFit.LAB_SET[k][2])])))])
	var exos: Array = ScoreFit.LAB_EXO.keys()
	exos.sort_custom(func(a, b): return float(ScoreFit.LAB_EXO[a][0]) > float(ScoreFit.LAB_EXO[b][0]))
	rows.append(["Exotics (the ones on Showroom builds)", ", ".join(PackedStringArray(exos.map(func(k): return "%s %s (%d)" % [String(ExoticDB.get_exotic(String(k)).get("name", k)), lv.call(ScoreFit.LAB_EXO[k][0]), int(ScoreFit.LAB_EXO[k][1])])))])
	L.append(_table(["What", "Worth"], rows))
	L.append("")
	return "\n".join(L)


static func _prestige() -> String:
	var L := PackedStringArray()
	L.append("v0.9.21. A **New Truck** sells the truck and starts the Smokehouse over, keeping what you've learned and paying **Harry Berries** for how deep this truck went. Berries buy lasting buffs in the **Needless Complexity Emporium**. Each New Truck is a **Spicy Level**.")
	L.append("")
	L.append("### Selling the truck")
	L.append("- **Esc > NEW TRUCK**, offered from best threat %d (and not during a run). The sheet lists exactly what goes and what stays, with counts, and the Berries it pays; you type SELL to confirm. There's no undo (the slot's backup is the save before)." % PrestigeDB.UNLOCK_THREAT)
	L.append("- **The first truck comes early** (v0.9.29). Your first new truck is offered from best threat %d, with a smaller purse while you're below %d: 1 Berry per 2 levels past %d at your best map (%d at 15, %d at 19) and nothing from the other maps, so the first reset is a decision an hour or two in and the Emporium's first lines get tried. From best threat %d the first truck pays the full price like any other." % [
		PrestigeDB.FIRST_UNLOCK_THREAT, PrestigeDB.UNLOCK_THREAT, PrestigeDB.FIRST_BERRIES_FROM, (15 - PrestigeDB.FIRST_BERRIES_FROM) / 2, (19 - PrestigeDB.FIRST_BERRIES_FROM) / 2, PrestigeDB.UNLOCK_THREAT])
	L.append("- **It pays** 1 Berry a threat level past %d at your best map, 1 per 2 levels past %d at every other map, and this week's Gauntlet score's levels past 20. A 26 / 18 / 14 career pays 22. The same career pays the same every time: the Emporium's rising prices are the brake." % [PrestigeDB.BERRIES_FROM, PrestigeDB.BERRIES_FROM])
	L.append("- **A finished build pays too** (v0.9.93): the first time you ever finish a build (see MY BUILD: every piece worn, tier 5, Malevolent, +10) it pays **%d Harry Berries**, there and then, once a build across every truck. The card that says MY BUILD IS FINISHED names them. Finishing it again on a later truck pays nothing; a different build pays again. Berries from a finish before your first New Truck open the Emporium early." % Balance.FINISH_BERRIES)
	L.append("- **What stays:** your recipes, the lane blueprints you've learned, your still blueprints (the stills themselves are rebuilt), the first %d saved loadouts **as custom orders** (their lanes, set, keystone, affixes, behaviors and fuels; no parts cross: a new truck starts from an empty stash), your custom orders, the cats (their names and coats), every setting (THE HANDS KEEP, the idle modes, the Shoggoth's truck setting, the every-run feast, the High-Five Machine's coats; the 8-Ball's settings come back when it's hired again), the journal, the milestones, the Gauntlet board and the tabs you had open." % PrestigeDB.LOADOUTS_KEPT)
	L.append("- **What goes:** every part, Sprinkles, favor, reputation, best threat and map unlocks, set and exotic blueprints, the buildings and plots, the stills, the meat, the goal lists, and the 8-Ball, the chef and the Overseer (hired again, free).")
	L.append("")
	L.append("### The Needless Complexity Emporium")
	L.append("- On the Esc menu, and on the Smokehouse's top bar once you hold a Berry (from a truck sold, or a build finished). Two trees, each line with %d levels, a cost that climbs x1.5 a level (the first level of most lines is 1 Berry) and a **hard cap** shared with every other source (above). Every line is a multiplier on top of your parts, sets, keystones and feasts; the flamethrower sheet shows the lines you own as a HARRY BERRIES line. The whole Emporium is %d Berries." % [10, PrestigeDB.shop_total()])
	var gun := []
	for id in PrestigeDB.ids("gun"):
		gun.append("%s (%s)" % [PrestigeDB.LINES[id]["name"], PrestigeDB.bonus_text(id, int(PrestigeDB.LINES[id]["levels"]))])
	var eco := []
	for id in PrestigeDB.ids("eco"):
		eco.append("%s (%s)" % [PrestigeDB.LINES[id]["name"], PrestigeDB.bonus_text(id, int(PrestigeDB.LINES[id]["levels"]))])
	L.append("- **The flamethrower**, at the top of each line: " + "; ".join(PackedStringArray(gun)) + ".")
	L.append("- **The economy**, at the top of each line: " + "; ".join(PackedStringArray(eco)) + ".")
	var ones := []
	for id in PrestigeDB.ONE_OFFS:
		ones.append("%s (%d Berries%s)" % [PrestigeDB.ONE_OFFS[id]["name"], int(PrestigeDB.ONE_OFFS[id]["cost"]), (", %d times" % int(PrestigeDB.ONE_OFFS[id]["times"])) if int(PrestigeDB.ONE_OFFS[id].get("times", 1)) > 1 else ""])
	L.append("- **One-offs**, applied when a new truck starts: " + "; ".join(PackedStringArray(ones)) + ".")
	L.append("- **RESPEC**, free once a Spicy Level: every line back to 0 and the Berries back in hand (the one-offs stay).")
	L.append("")
	L.append("### The Cinder cat")
	L.append("- v0.9.88: at the counter it offers %d of the trophy of the place set on the Map, a pile of exotic material, or one Black Ichor (v0.9.21: it brought keystones you didn't own yet). Hired, its trips bring the place's trophy, about one every four hours out." % WorldDB.CAT_CHOICE_TROPHIES)
	return "\n".join(L)


## v0.9.88: the loot overhaul in one section, drawn from RecipeDB so it never drifts from the game.
static func _materials() -> String:
	var L := PackedStringArray()
	L.append("### Materials and recipes (v0.9.88)")
	L.append("**Parts are built, materials are hunted.** No part drops any more, from anything: not from mutants, elites or bosses, not from a cat's trip, not from a stray at the counter. A run brings home **named materials**, and the Workbench builds every part from them. The loot filter, ONLY UPGRADES, the drop queue, the stash cap, a place's featured slot and its pick went with dropped parts (v0.9.89: out of the menus and the rules).")
	L.append("")
	var rows := []
	for t in RecipeDB.MUTANT_ORDER:
		rows.append([String(RecipeDB.MUTANT[t]), "%ss, anywhere: 1 kill in %d" % [String(EnemyDB.TYPES[t]["name"]), int(RecipeDB.DROP_ONE_IN[t])]])
	rows.append(["A place's material (16, below)", "That place's elites: %s a threat level of the run, carried by the next elite you kill" % _n(RecipeDB.PLACE_PER_LEVEL)])
	rows.append(["A boss's trophy (16, below)", "That place's boss, every time. Bosses come every %d threat levels from threat %d" % [Balance.BOSS_EVERY, int(Balance.BOSS_FROM) + 1]])
	rows.append([RecipeDB.RARE_NAME, "Any boss: 1 in %d, 1 in %d from threat %d, always from threat %d" % [int(RecipeDB.ICHOR_ONE_IN[0][1]), int(RecipeDB.ICHOR_ONE_IN[1][1]), int(RecipeDB.ICHOR_ONE_IN[1][0]), int(RecipeDB.ICHOR_ONE_IN[2][0])]])
	L.append(_table(["Material", "Drops from"], rows))
	L.append("")
	L.append("- **Depth gives more of a drop, never a better one:** from threat %d every named material drops in twos, from threat %d in threes." % [int(RecipeDB.DEPTH[0][0]), int(RecipeDB.DEPTH[1][0])])
	L.append("- **They are banked like exotic materials:** a death loses the same share, and what multiplies your drops multiplies them. There is no cap on what the truck holds. The result screen lists them (MATERIALS); the feed names only trophies and Black Ichor.")
	var prow := []
	for d in WorldDB.DEST_ORDER:
		prow.append([_dest(d), String(WorldDB.DESTINATIONS[d].get("theme", "balanced")).capitalize(), String(RecipeDB.PLACE[d]), String(RecipeDB.TROPHY[d])])
	L.append("")
	L.append(_table(["Place", "Theme", "Its elites' material", "Its boss's trophy"], prow))
	L.append("")
	L.append("**What things ask for** (on top of the Energy Sprinkles and the Scrap, Bits or Chemicals they cost before):")
	var srow := []
	for slot in ItemDB.SLOTS:
		srow.append(String(ItemDB.SLOT_NAMES[slot]) + ": " + String(RecipeDB.MUTANT[RecipeDB.SLOT_MUTANT[slot]]))
	L.append("- **A lane part** is built at T1 and raised a tier at a time (**BUILD T2 FROM THIS PART** and so on, in Refine): the old part is used up and its affixes, mutation, Temper and mark carry over. T1 and T2 ask for nothing named; the step to T3 asks %d of the slot's mutant material, to T4 %d, to T5 %d. By slot: %s." % [
		int(RecipeDB.LANE_STEP[3]), int(RecipeDB.LANE_STEP[4]), int(RecipeDB.LANE_STEP[5]), "; ".join(PackedStringArray(srow))])
	var steps := PackedStringArray()
	for t in [1, 2, 3, 4, 5]:
		var row: Array = RecipeDB.SET_STEP[t]
		var bits := PackedStringArray()
		if int(row[0]) > 0:
			bits.append("%d of its boss's trophy" % int(row[0]))
		if int(row[1]) > 0:
			bits.append("%d of the home's material" % int(row[1]))
		if int(row[2]) > 0:
			bits.append("%d of the slot's mutant material" % int(row[2]))
		steps.append("T%d: %s" % [t, ", ".join(bits)])
	L.append("- **A set piece** is built at T1 too, from its set's home (favor still buys the blueprint), and raised the same way. Each step asks: %s." % "; ".join(steps))
	L.append("- **A keystone** is built: %d trophies and %d place materials of its theme (any mix), %d of its slot's mutant material and %d %s." % [int(RecipeDB.KEYSTONE[0]), int(RecipeDB.KEYSTONE[1]), int(RecipeDB.KEYSTONE[2]), int(RecipeDB.KEYSTONE[3]), RecipeDB.RARE_NAME])
	L.append("- **An exotic part**: the blueprint for favor, then the fuel's exotic material, %d boss trophies and %d of the place material of its faction's turf (v0.9.91)." % [int(RecipeDB.EXOTIC[0]), int(RecipeDB.EXOTIC[1])])
	L.append("- **A mutation** is chosen from the list (it was a roll) and asks %d of its mutant material beside the Chemicals: %s." % [RecipeDB.MUTATION,
		"; ".join(PackedStringArray(RecipeDB.MUTANT_ORDER.map(func(t): return "%s for %s" % [String(RecipeDB.MUTANT[t]), ", ".join(PackedStringArray(RecipeDB.MUTATION_MUTANT.keys().filter(func(b): return RecipeDB.MUTATION_MUTANT[b] == t).map(func(b): return String(ItemDB.BEHAVIORS[b]["label"]) if ItemDB.BEHAVIORS.has(b) else String(b))))])))])
	L.append("- **A boss's mark** (Refine, one a lane part or set piece): %d of that boss's trophy, %d of its place's material and %d of the slot's mutant material. It adds +%d%% to the whole kit against that boss's theme's pool (Armor, Shield or Health), or +%d%% against all three for a Balanced place's boss. Marks on different parts add up." % [
		int(RecipeDB.MARK[0]), int(RecipeDB.MARK[1]), int(RecipeDB.MARK[2]), int(round(float(RecipeDB.MARK_POOL["armor"]) * 100.0)), int(round(float(RecipeDB.MARK_POOL["balanced"]) * 100.0))])
	L.append("- **A greater roll** is set into one affix of a part for %d %s (Refine)." % [RecipeDB.GREATER, RecipeDB.RARE_NAME])
	L.append("- **Scrapping** a part gives back half of the named materials that went into it, every step to its tier.")
	L.append("- **Every lane can be built from the first day.**")
	L.append("")
	L.append("- **A build's bill of materials.** A Showroom ad or a build on the 8-Ball's list knows what it still lacks and where each thing drops. Its plan lists the materials, the scarcest first, and the 8-Ball flies where the first one drops; when the materials are in, the hands build the piece (before and after every run, or CRAFT WHAT I CAN).")
	L.append("- **Where to look** (v0.9.89). **The line under the FIGHT button** says where the 8-Ball flies next and what for, as RUST FLATS · 12 BARON'S RIVET FOR THE OVEN MITTS FUEL LINE (with the 8-Ball off: where it would fly). **The Map** puts a green number on every place where something MY BUILD still lacks drops (a place's own material and trophy, and a theme's mix at every place of the theme; a mutant's material drops anywhere, so it marks none), with the list in the pin's tooltip; a place's panel shows what it drops, what you hold of it and what your builds need from there. **CRAFT > MATERIALS** lists every material: how many the truck holds, where it drops, and which builds on the list ask for it (ONLY WHAT MY BUILDS LACK shortens it). **CRAFT > KEYSTONES** lists every keystone with its recipe, what you hold toward it, and BUILD. **The result screen** says how far a run's materials bring MY BUILD.")
	L.append("- **A keystone by name:** the 8-Ball's **A KEYSTONE** instruction (8-BALL > INSTRUCTIONS) flies for what that keystone's recipe lacks, the scarcest first, and builds it when the materials are in. Or build one by hand on CRAFT > KEYSTONES.")
	L.append("- **The cats bring materials too:** a trip brings the place's material and its mutants' by the hour (The crew), and a stray's gift can be a material (The cat counter).")
	return "\n".join(L)


static func _help() -> String:
	var L := PackedStringArray()
	L.append("### Saves")
	L.append("- **%d save slots.** The main menu's **SAVE SLOTS** shows what each holds (runs, best threat, Energy Sprinkles, time played, cats, parts, when it was saved) and has **PLAY**, **NEW GAME**, **IMPORT** and **DELETE** for each. Starting over or deleting a slot that holds a game asks first; deleting takes its backup and career journal too. The game opens on the slot you played last, and the Esc menu names it. Settings and the BALANCE menu are shared by every slot." % GameState.SLOT_COUNT)
	L.append("- **A bigger window shows more** (v0.9.56). The game no longer grows with its window: maximize it and the Smokehouse's lists and panels get taller and wider, and the fight shows more of the field (v0.9.57: mutants run in from its edge at " + str(int(Balance.RUN_IN_SPEED)) + " px/s and walk from where a 1280 screen's field starts, so a wide window does not slow a fight down). **UI SIZE** in Settings (50% to 200%) is how big everything is drawn; things never get so big that the game's 1280 x 720 screen no longer fits the window.")
	L.append("- Every version keeps its own saves, so updating never breaks your game. **IMPORT** brings the newest older version's save into a slot (that save itself isn't changed); the main menu also offers it while the slot in use has no progress.")
	L.append("- The game saves after every change, keeping the save before as a backup. Settings has the volume, the **MUSIC** level (v0.9.18: the ambient score, two long loops: the wastes in the Smokehouse and the menu, the burn in a run, cross-fading between them; 0 turns it off), the window size, fullscreen, fire effects, an FPS counter, VSync and a frame limit.")
	L.append("- **The small HUD** (v0.9.22): **[H]** in a run folds the stat window to icons and bars (the hearts, the shields, each tank's fuel icon and bar with the active one bright, the heat bar) and back to the full panel with its numbers and words; the choice is remembered.")
	L.append("- **The damage meter** (v0.9.71): under the materials readout in a run. One bar a damage channel, the biggest on top, the top five and the rest as OTHER; each channel keeps its colour. A bar is that channel's share of the whole fight; the number beside it and the figure at the top are damage a second over the last 5 s. The thin white line in a bar is that channel's share of what bosses took. **[N]** flips between all damage and what bosses took, **[V]** between channels and fuels, **[M]** hides it and shows it, and the game remembers. The result screen shows two meters, the whole run and what bosses took, with the total and the run's average damage a second; the career log keeps each run's meter.")
	L.append("- **Sounds and the score** (v0.9.18): starting the truck is an engine start (the key, the starter labouring, two coughs, the catch, the idle), and the score is synthesized from the game's own generator (tools/audio/make_audio.py), so it can be regenerated. The chef cat in the truck's serving window bobs, turns and pads back and forth behind the counter during a run.")
	L.append("")
	L.append("### The BALANCE menu")
	L.append("- In the Esc menu and on the main menu: a slider for each of these, to try the game tuned your way: %s." % _tuning_names())
	L.append("- **LOCK** a number (or press **Space** over it) so a stray drag can't move it (RESET and RESET ALL leave it alone). Changes apply at once (mutant changes from the next wave), are saved with this version, and are written to the debug log at the start of every session, whenever they change, and with every run.")
	L.append("")
	L.append("### Frame rate")
	L.append("- **VSYNC** on (the default) draws one frame per screen refresh, so on a 60 Hz screen the FPS counter sits at 60 however much room the machine has to spare. Turn it off to see what each fire setting really costs (the picture may tear while it's off).")
	L.append("- **FRAME LIMIT** caps the frames a second (%s); **NONE** with VSync off runs flat out. A limit keeps the graphics card cooler and quieter." % _limits_text())
	L.append("- The FPS counter is green near the limit, yellow below it and red when slow. A graphics driver set to force VSync on keeps the game at the refresh rate whatever the setting says.")
	L.append("")
	L.append("### Fire effects")
	L.append("Every setting fires the same flamethrower: damage comes from the cone and the burn rules, never from how the fire is drawn.")
	L.append("- **LIVE ULTRA** (the default): the fire simulation plus burning fuel (the jet sprays fuel that catches as it flies, so it rolls and billows), fire light on the ground, the pig and the mutants, heat haze, embers and sparks, scorch marks and glowing coals where things burned, and puddles that keep burning with flames on them. v0.9.15 gave it a torch root, a deeper tonal range and smoke lit by the fire; v0.9.19 (the flame build) a **drawn flame core** (a tapered torch along the aim for the first third of the range, licking at its edges and blending into the simulation's billow, so the jet leaves the gun as one flame instead of a thin fed line), **soot** (burnt-out heat with no vapour left reads darker orange, so the body of the flame has structure that moves with the flow), **smoke puffs** (pixel-art puffs with edges, rising off burning mutants, pools, blasts and the end of the jet, over a thinner wash), an **impact splash** where the cone first touches a mutant (a flash on the body and a spray of sparks back toward the gun) with a brighter, pulsing glow on a mutant carrying 20 or more stacks, and a **rim light** on mutants within 150 px of the jet, a burning pool or a burning mutant, on the side facing the fire. v0.9.22: a wide cone (30 degrees and up) burns as **one continuous fan** instead of 2 to 5 tongues on fixed lanes: the whole sector is fed at once, blown straight out from the muzzle, with the fuel rolling across the arc as drifting sheets and thinning toward the edges, and the drawn core opens to the cone; the tongues read as prongs.")
	L.append("- **LIVE HIGH**: the fire simulation (the flame splashes off mutants, bends as you sweep, rains burning fuel). **LIVE LOW**: the same, chunkier and lighter on the graphics chip. **CLASSIC**: the old particle flame.")
	L.append("- On LIVE HIGH and ULTRA the flame's fine detail rides the flow (v0.9.82): the wisps and veins travel with the fire, stretch along the jet and curl with the billows, and the billows are shaded as rolls of flame (the side facing the gun burns a band hotter).")
	L.append("- More of the same study (v0.9.83). On LIVE HIGH and ULTRA the heat is carried more sharply, so the flame keeps its fine shapes further out. On LIVE ULTRA the fire's light reaches about 240 pixels across the ground and the mutants block it (one standing at the edge of the fire throws a shadow behind it), and the embers ride the fire's own air: they follow the jet and its swirls.")
	L.append("- **Radiance cascades** (v0.9.87, LIVE ULTRA). The fire's light is worked out a new way. Light is kept in four cascades: the lowest has a probe every 4 pixels with 4 directions and looks 6 pixels out; each one above has a quarter of the probes, four times the directions and looks four times further, and hands what it sees down. So near light is sharp, far light is smooth, and the cost does not depend on how much is burning. The light now reaches about %d pixels (it stopped at 240), is worked out every 4 pixels (it was 8), has no grain to smooth away, and a mutant's shadow is soft-edged and reaches as far as the light does. A mutant itself is lit like the ground it stands on. The two far cascades are worked out every other frame, and none of them while nothing is burning." % int(FireSim.rc_reach()))
	L.append("- **FULL AIR GRID / HALF AIR GRID** (v0.9.83, in the settings beside the fire effects): HALF works the fire's air out on half the grid, a quarter of the work for the heaviest part of the simulation. It is lighter on the graphics chip, but a wide flame fills less of its cone and thin jets are coarser, so FULL is the default. LIVE HIGH and ULTRA only.")
	L.append("- If the game can't keep up (under 48 frames a second while firing, or under 80% of a lower frame limit) it steps down by itself (ULTRA to HIGH, HIGH to LOW), says so, and remembers it.")
	L.append("")
	L.append("### Logs (for bug reports)")
	L.append("- With **Settings > DEBUG LOG** on (the default), each session writes a text file to a **logs** folder next to the game: your kit, every run in detail, hub actions, the crew and any errors. **OPEN LOG FOLDER** opens it.")
	L.append("- The result screen's **COPY RUN LOG** copies just that run, ready to paste.")
	L.append("- **Settings > DUMP CAREER** writes your whole career (every run, milestones, how the kit changed, hour by hour) to one file in the same folder.")
	L.append("- The Windows download is a debug build so the log catches every error; it can run a little slower than a release build would.")
	L.append("")
	L.append("### This guide")
	L.append("- It's in the game (**F1**) and on the download page as **WIKI.md** (%s/blob/HEAD/WIKI.md), and both are written from the game's data by each build, so they always match the version you have." % SITE)
	return "\n".join(L)
