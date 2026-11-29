class_name RunEffects
extends Node2D
## Lingering areas (toxic clouds, slag pools) and instant bursts that put
## burn stacks on mutants. Behaviours and set transformations call into this.

var run: RunController
var areas: Array = []                # {pos, radius, key, stacks, until, born, color}
var bursts: Array = []               # {pos, radius, t, color} purely visual


func _ready() -> void:
	z_index = 4


## A patch of ground that keeps putting stacks on mutants standing in it.
## v0.9.4: `reacts`: its stacks can set off fuel reactions (gear like Molotov pools: yes; a dying
## mutant's clouds: no).
func add_area(pos: Vector2, radius: float, key: int, stacks_per_tick: int, duration: float, color: Color, reacts := false, mut := false) -> void:
	areas.append({"pos": pos, "radius": radius, "key": key, "stacks": stacks_per_tick,
				  "until": run.clock + duration, "born": run.clock, "color": color, "reacts": reacts, "mut": mut})
	if areas.size() > 40:
		areas.pop_front()


## v0.9.70: Toxic's second cloud, on the boss. One at a time: a new one replaces the last.
func boss_area(boss: Enemy, radius: float, key: int, stacks_per_tick: int, duration: float, color: Color) -> void:
	for i in range(areas.size() - 1, -1, -1):
		if bool(areas[i].get("boss", false)):
			areas.remove_at(i)
	areas.append({"pos": boss.position, "radius": radius, "key": key, "stacks": stacks_per_tick,
				  "until": run.clock + duration, "born": run.clock, "color": color, "reacts": false, "boss": true, "mut": true})


## Instant: put `stacks` of a tank's fuel on every mutant within radius.
func explode(pos: Vector2, radius: float, key: int, stacks: int, color: Color) -> void:
	var prof: Dictionary = run.lo["tanks"][key]
	for e in run.enemies:
		if e.dead:
			continue
		if (e.position + e.hit_offset).distance_to(pos) <= radius + e.radius:
			BurnStacks.src = BurnStacks.SRC_GEAR
			e.add_stacks(key, prof["dmg"], stacks, e.local_clock(run.clock) + prof["burn"])
	bursts.append({"pos": pos, "radius": radius, "t": 0.0, "color": color})


## v0.9.9 (Volatile): raw damage that lands at once on every mutant within the radius, with one
## tank's multipliers. A mutant the blast kills doesn't explode in turn.
## v0.9.70: `big`: an elite or boss in the blast also takes that share of its own full health (Volatile's clause).
func blast(pos: Vector2, radius: float, key: int, raw: float, color: Color, big := 0.0) -> void:
	var prof: Dictionary = run.lo["tanks"][key]
	var mults := {"health": prof["mult_health"], "shield": prof["mult_shield"], "armor": prof["mult_armor"]}
	for e in run.enemies:
		if e.dead:
			continue
		if (e.position + e.hit_offset).distance_to(pos) <= radius + e.radius:
			var alive := not e.is_dead()
			Enemy.src = "blast"
			Enemy.fuel = String(prof.get("fuel", ""))
			e.apply_burn(raw + (float(e.max_pools["health"]) * big if big > 0.0 and e.elite else 0.0), mults)
			e.last_damage = run.clock
			if alive and e.is_dead():
				e.blast_killed = true          # no chain reactions: a mutant a blast kills doesn't explode
	bursts.append({"pos": pos, "radius": radius, "t": 0.0, "color": color})


## Copy part of a dying mutant's stacks to its nearest neighbours. Copied
## stacks keep the burn time they had left on the dying mutant.
func spread(from: Enemy, counts: Dictionary, share: float, targets: int, reach: float) -> void:
	var near := _nearest(from.position, targets, reach, {from: true})
	# v0.9.69: with a boss on the field one of the jumps always lands on it, however far (it takes the place of
	# the furthest neighbour). The crowd's burn used to stay in the crowd, and the boss is what ends a run.
	var big = run.boss
	if big != null and is_instance_valid(big) and not big.dead and big != from and not near.has(big):
		if near.size() >= targets and not near.is_empty():
			near.pop_back()
		near.append(big)
	if near.is_empty():
		return
	var from_now: float = from.local_clock(run.clock)
	var lots := {}
	for key in counts:
		if from.burns.has(key):
			lots[key] = (from.burns[key] as BurnStacks).sample(share, from_now)
	for e in near:
		var now: float = e.local_clock(run.clock)
		for key in lots:
			for lot in lots[key]:
				BurnStacks.src = BurnStacks.SRC_SPREAD
				e.add_stacks(key, float(lot[1]), int(lot[2]), now + float(lot[0]))
		bursts.append({"pos": e.position + e.hit_offset, "radius": 24.0, "t": 0.0, "color": Color(1, 0.6, 0.2)})


const CHAIN_REACH := 120.0


func chain(hits: Array, key: int, units: int, links: int) -> void:
	if links <= 0 or hits.is_empty():
		return
	var prof: Dictionary = run.lo["tanks"][key]
	var cdmg := float(prof["dmg"]) * (1.0 + float(prof["behaviors"].get("chain_bonus", 0.0)))   # v0.9.9: Tesla's ARC
	var taken := {}                  # v0.6: a set, not an array, so big crowds stay fast
	for e in hits:
		taken[e] = true
	# v0.6.2: bucket the live mutants into reach-sized cells once per call, so each
	# hit only scans its 3x3 neighbourhood (it scanned every mutant for every hit:
	# about 8 ms a firing frame with 160 hits in a 240-mutant crowd).
	var grid := chain_grid(taken)
	# v0.9.67 (Tesla's ARC): a link with no mutant to jump to arcs back onto the one that was hit
	var self_share := float(prof["behaviors"].get("chain_self", 0.0))
	if grid.is_empty() and self_share <= 0.0:
		return
	for e in hits:
		var pool := chain_pool(grid, e.position)
		var found: Array = [] if pool.is_empty() else _nearest(e.position, links, CHAIN_REACH, taken, pool)
		if self_share > 0.0 and found.size() < links and not e.dead:
			var back := float(units * (links - found.size())) * self_share
			var n_back := int(floor(back)) + (1 if run.rng.randf() < back - floor(back) else 0)
			if n_back > 0 and prof["behaviors"].has("flashpoint"):
				# a Flashpoint gun's arc lands at once, like its volleys (stacks would not: nothing of its lingers)
				Enemy.src = "flash"
				e.apply_burn(cdmg * n_back * maxf(1.0, floorf(float(prof["burn"]) / Balance.TICK_INTERVAL)) * Balance.FLASHPOINT_MULT,
					{"health": prof["mult_health"], "shield": prof["mult_shield"], "armor": prof["mult_armor"]})
				e.last_damage = run.clock
			elif n_back > 0:
				BurnStacks.src = BurnStacks.SRC_GEAR
				e.add_stacks(key, cdmg, n_back, e.local_clock(run.clock) + prof["burn"])
		for n in found:
			BurnStacks.src = BurnStacks.SRC_GEAR
			n.add_stacks(key, cdmg, units, n.local_clock(run.clock) + prof["burn"])
			if run.reactions:
				run.reactions.landed(n, key)          # v0.9.4: a chain is gear: it can set off a reaction
			taken[n] = true
			bursts.append({"pos": n.position + n.hit_offset, "radius": 14.0, "t": 0.0, "color": prof["color"], "from": e.position + e.hit_offset})


## Live mutants not in `exclude`, bucketed into CHAIN_REACH-sized cells.
func chain_grid(exclude: Dictionary) -> Dictionary:
	var grid := {}
	for e in run.enemies:
		if e.dead or exclude.has(e):
			continue
		var c := _cell(e.position)
		if grid.has(c):
			grid[c].append(e)
		else:
			grid[c] = [e]
	return grid


## Every mutant in the 3x3 cells around `pos`: all that can be within CHAIN_REACH.
func chain_pool(grid: Dictionary, pos: Vector2) -> Array:
	var c0 := _cell(pos)
	var pool := []
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			var cell = grid.get(c0 + Vector2i(dx, dy))
			if cell != null:
				pool.append_array(cell)
	return pool


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / CHAIN_REACH), floori(p.y / CHAIN_REACH))


## The `count` closest live mutants within `reach`, skipping the ones in `exclude` (a set).
## `among` limits the search to a candidate list (default: every mutant in the run).
func _nearest(pos: Vector2, count: int, reach: float, exclude: Dictionary, among = null) -> Array:
	if count <= 0:                   # v0.6.2: best[-1] on an empty list used to error
		return []
	var best := []                   # [distance², enemy], closest first, at most `count`
	var r2 := reach * reach
	for e in (run.enemies if among == null else among):
		if e.dead or exclude.has(e):
			continue
		var d: float = e.position.distance_squared_to(pos)
		if d > r2:
			continue
		if best.size() == count and d >= float(best[-1][0]):
			continue
		var i := best.size()
		while i > 0 and float(best[i - 1][0]) > d:
			i -= 1
		best.insert(i, [d, e])
		if best.size() > count:
			best.pop_back()
	var out := []
	for b in best:
		out.append(b[1])
	return out


## Called on every global DoT tick.
func tick() -> void:
	var keep := []
	for a in areas:
		if run.clock > float(a["until"]):
			continue
		keep.append(a)
		var prof: Dictionary = run.lo["tanks"][a["key"]]
		for e in run.enemies:
			if e.dead:
				continue
			if e.position.distance_to(a["pos"]) <= float(a["radius"]) + e.radius * 0.5:
				BurnStacks.src = BurnStacks.SRC_GEAR
				e.add_stacks(a["key"], run.landed_dmg(int(a["key"])) if bool(a.get("mut", false)) else prof["dmg"], a["stacks"], e.local_clock(run.clock) + prof["burn"])
				if bool(a.get("reacts", false)) and run.reactions:
					run.reactions.landed(e, int(a["key"]))
	areas = keep


func _process(delta: float) -> void:
	if RunController.sim:
		bursts.clear()
		return
	var keep := []
	for b in bursts:
		b["t"] = float(b["t"]) + delta
		if float(b["t"]) < 0.35:
			keep.append(b)
	bursts = keep
	if not areas.is_empty() or not bursts.is_empty():
		queue_redraw()


func _draw() -> void:
	# When FireSim 2.0 is active, its 3:1 road-plane Ground Sim renders Hot Plate patches and areas
	# beneath mutants with material textures and crisp 1-cell pulsed hazard rims; keep vector fallback for CLASSIC.
	if run.fire_sim == null:
		if run.set_rules and not run.set_rules.patches.is_empty():       # v0.9.39: Hot Plate's patches, in their fuel's colour
			var pr: float = run.set_rules.v("hp_radius", 80.0)
			var life: float = maxf(0.01, run.set_rules.v("hp_seconds", 4.0))
			for p in run.set_rules.patches:
				var pk := clampf((float(p["until"]) - run.clock) / life, 0.0, 1.0)
				var pc: Color = run.lo["tanks"][int(p["key"])]["color"] if int(p["key"]) < run.lo["tanks"].size() else Color(1, 0.6, 0.2)
				draw_circle(p["pos"], pr, Color(pc.r, pc.g, pc.b, 0.10 + 0.12 * pk))
				draw_arc(p["pos"], pr, 0.0, TAU, 32, Color(pc.r, pc.g, pc.b, 0.25 + 0.35 * pk), 2.0)
		for a in areas:
			var life := float(a["until"]) - float(a["born"])
			var k := clampf((float(a["until"]) - run.clock) / maxf(0.01, life), 0.0, 1.0)
			var c: Color = a["color"]
			draw_circle(a["pos"], a["radius"], Color(c.r, c.g, c.b, 0.16 * k))
			draw_arc(a["pos"], a["radius"], 0.0, TAU, 28, Color(c.r, c.g, c.b, 0.45 * k), 2.0)
	for b in bursts:
		var k := float(b["t"]) / 0.35
		var c: Color = b["color"]
		if b.has("from"):
			draw_line(b["from"], b["pos"], Color(c.r, c.g, c.b, 0.9 * (1.0 - k)), 2.0)
		draw_arc(b["pos"], float(b["radius"]) * (0.4 + k), 0.0, TAU, 24, Color(c.r, c.g, c.b, 0.8 * (1.0 - k)), 3.0)
