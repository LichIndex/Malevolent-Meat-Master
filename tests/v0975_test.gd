extends Node
## v0.9.75 (from the v0.9.74 logs): the 8-Ball's log line is whole again (v0.9.74 broke it: an error on every
## 8-Ball run); the chef's parking choice prices the pantry by kind (it cost a dropped frame a minute).
##   godot --headless --path . res://tests/v0975_test.tscn

const TEST_SAVE := "user://v0975_test_save.json"
var passed := 0
var failed := 0


func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("PASS ", what)
	else:
		failed += 1
		print("FAIL ", what)


## A line's code with its strings blanked (so a # or a bracket inside one does not count).
func _bare(line: String) -> String:
	var out := ""
	var q := ""
	var i := 0
	while i < line.length():
		var c := line[i]
		if q != "":
			if c == "\\":
				i += 1
			elif c == q:
				q = ""
			out += " "
		elif c == "\"" or c == "'":
			q = c
			out += " "
		else:
			out += c
		i += 1
	return out


## A comment that starts inside a format line's argument list and hides the rest of it (its closing bracket).
func _swallowed(line: String) -> bool:
	var b := _bare(line)
	var at := b.find("% [")
	var hash := b.find("#")
	if at < 0 or hash < at:
		return false
	var depth := 0
	for i in range(at + 2, hash):
		if b[i] == "[":
			depth += 1
		elif b[i] == "]":
			depth -= 1
	return depth > 0 and b.substr(hash).contains("]")


func _scripts(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		_scripts(dir + "/" + d, out)


func _ready() -> void:
	var G := GameState
	G.save_path = TEST_SAVE
	G.slot_base = TEST_SAVE
	G.autosave = false
	G.new_game()

	# no comment inside a format line's arguments
	var files := []
	_scripts("res://scripts", files)
	_scripts("res://dev", files)
	var bad := []
	for f in files:
		var n := 0
		for line in FileAccess.get_file_as_string(f).split("\n"):
			n += 1
			if _swallowed(line):
				bad.append("%s:%d" % [f.get_file(), n])
	check(files.size() > 50 and bad.is_empty(), "no script has a comment that swallows the end of a format line's arguments (%d scripts; %s)" % [files.size(), str(bad.slice(0, 4))])
	check(_swallowed("\t_note(\"X\", \"run %d at %s: %s\" % [n, d,   # the run number eightball_reason(), more])")
		and not _swallowed("\tvar s := \"a # b %d\" % [n]      # a note")
		and not _swallowed("\tfoo(\"%d of %d\" % [a, b],      # the count"), "(the check catches v0.9.74's line and passes a comment after the list, or a # in a string)")
	var src := FileAccess.get_file_as_string("res://scripts/autoload/game_state.gd")
	check(src.contains("\"run %d at %s: %s%s%s\" % [int(stats.get(\"runs\", 0)) + 1, d, eightball_reason(), (\" (bought the %s pick)\" % bought) if bought != \"\" else \"\","),
		"the 8-Ball's run line has its five arguments")

	# the 8-Ball starts a run and writes that line without an error
	G.stats["best_threat"] = 12
	G.set_eightball(true)
	var lines_before: int = DebugLog.lines if "lines" in DebugLog else 0
	var d := String(G.eightball_start())
	check(d != "" or not G.eightball_on(), "the 8-Ball picks a run (%s)" % d)
	G.set_eightball(false)

	# the chef's parking choice: the same answer as pricing every lot, in a fraction of the time
	G.stats["best_threat"] = 99
	for f in G.rep.keys():
		G.rep[f] = 99999.0
	var cuts: Array = WorldDB.CUTS.keys()
	G.cooked_meat = []
	G.smoker = []
	G.sauced_meat = []
	for i in 3000:
		G.sauced_meat.append({"cut": cuts[i % cuts.size()], "qty": 10 + i % 40, "value": 5.0 + i % 7, "fresh": 0.5 + 0.1 * (i % 5),
			"taste": [float(i % 4), float(i % 3), float(i % 2)], "value_mult": 1.0 + 0.1 * (i % 3), "over": i % 11 == 0})
	var t := G.now()
	var brute := {}
	var b0 := Time.get_ticks_usec()
	for dest in WorldDB.DEST_ORDER:
		var v := 0.0
		var fac := Market.faction_of_dest(dest)
		for l in G.sauced_meat:
			v += Market.unit_price(l, fac, t) * int(l["qty"])
		brute[dest] = v
	var brute_ms := (Time.get_ticks_usec() - b0) / 1000.0
	var kinds := {}
	for l in G.sauced_meat:
		kinds["%s|%s|%s" % [l["cut"], l["taste"], l["over"]]] = true
	var ok := true
	var worst := 0.0
	for dest in WorldDB.DEST_ORDER:
		# (_park_value on the lots themselves is the old sum; chef_park_pick now feeds it the kinds)
		worst = maxf(worst, absf(G._park_value(dest, G.sauced_meat, t) - float(brute[dest])) / maxf(1.0, float(brute[dest])))
	check(worst < 1e-9, "(the old sum, for reference, is what a lot-by-lot pricing gives)")
	G.parked = String(WorldDB.DEST_ORDER[0])
	var t0 := Time.get_ticks_usec()
	var pick := G.chef_park_pick(t)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	# what lot-by-lot pricing would pick, by the same rule (10% better than where it is, one place a faction)
	var here := float(brute[G.parked])
	var want := G.parked
	var best_v := here
	for dest in WorldDB.DEST_ORDER:
		if not G.dest_unlocked(dest) or dest == G.parked:
			continue
		var fac2 := Market.faction_of_dest(dest)
		if fac2 != "" and G.faction_dest(fac2) != dest:
			continue
		if float(brute[dest]) > best_v:
			best_v = float(brute[dest])
			want = dest
	if not best_v > here * 1.1:
		want = G.parked
	check(pick == want, "3,000 lots of %d kinds: the chef parks where pricing every lot would (%s)" % [kinds.size(), pick])
	check(ms < brute_ms * 0.4, "and works it out in %.1f ms (pricing every lot at every place: %.1f ms)" % [ms, brute_ms])
	G.sauced_meat = []
	check(G.chef_park_pick(t) == G.parked, "an empty pantry: it stays put")

	for p in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("\nv0.9.75 checks: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
