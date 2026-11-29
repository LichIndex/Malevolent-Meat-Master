class_name Fit
extends RefCounted
## v0.9.56: a bigger screen shows more. Every tab was laid out by hand for 1000 x 601; this gives each
## of its panes the same place on a bigger tab without making anything in them bigger: lists get taller
## and wider. A pane marked fixed (Fit.fix: a picture with things placed on it, such as the yard or the
## map) keeps its size, and the panes beside or under it take the room.
##   Fit.apply(tab, base, now) maps every direct child Control of `tab` from its rect at `base` size.

const BASE_TAB := Vector2(1000, 601)


static func fix(c: Control) -> void:
	c.set_meta("fit_fixed", true)


static func _fixed(c: Control) -> bool:
	return c.has_meta("fit_fixed") and c.visible


static func _rect(c: Control) -> Rect2:
	if not c.has_meta("fit_rect"):
		c.set_meta("fit_rect", Rect2(c.position, c.size))
	return c.get_meta("fit_rect")


## Where a coordinate of the base layout lands: the fixed stretches keep their length, the rest of the
## axis shares the room that is left.
static func _map(v: float, fixed: Array, base_len: float, now_len: float) -> float:
	var spans := []
	for f in fixed:                                   # merge the fixed stretches
		spans.append([maxf(0.0, float(f[0])), minf(base_len, float(f[1]))])
	spans.sort_custom(func(a, b): return a[0] < b[0])
	var merged := []
	for s in spans:
		if s[1] <= s[0]:
			continue
		if not merged.is_empty() and s[0] <= merged[-1][1]:
			merged[-1][1] = maxf(merged[-1][1], s[1])
		else:
			merged.append(s)
	var fixed_len := 0.0
	for s in merged:
		fixed_len += s[1] - s[0]
	var flex := base_len - fixed_len
	var k := (now_len - fixed_len) / flex if flex > 0.5 else 1.0
	var fixed_before := 0.0
	for s in merged:
		fixed_before += clampf(v, s[0], s[1]) - s[0]
	return fixed_before + (v - fixed_before) * k


static func apply(tab: Control, base: Vector2, now: Vector2) -> void:
	now = Vector2(maxf(now.x, base.x), maxf(now.y, base.y))
	tab.set_meta("fit_base", base)
	tab.set_meta("fit_now", now)
	var kids := []
	for c in tab.get_children():
		if c is Control and not (c as Control).top_level:
			var r := _rect(c)
			if r.size.x > 0.5 or r.size.y > 0.5 or _fixed(c):
				kids.append(c)
	var fixed_x := []
	for c in kids:
		if _fixed(c):
			var r := _rect(c)
			fixed_x.append([r.position.x, r.end.x])
	for c in kids:
		var r := _rect(c)
		var fixed_y := []                             # the fixed panes in this pane's own column
		for o in kids:
			if o != c and _fixed(o):
				var q := _rect(o)
				if q.position.x < r.end.x - 0.5 and q.end.x > r.position.x + 0.5:
					fixed_y.append([q.position.y, q.end.y])
		if _fixed(c):
			fixed_y.append([r.position.y, r.end.y])
		var x0 := _map(r.position.x, fixed_x, base.x, now.x)
		var y0 := _map(r.position.y, fixed_y, base.y, now.y)
		var x1 := _map(r.end.x, fixed_x, base.x, now.x)
		var y1 := _map(r.end.y, fixed_y, base.y, now.y)
		(c as Control).position = Vector2(round(x0), round(y0))
		(c as Control).size = r.size if _fixed(c) else Vector2(round(x1 - x0), round(y1 - y0))


## Again, after a tab adds a pane of its own.
static func again(tab: Control) -> void:
	if tab.has_meta("fit_now"):
		apply(tab, tab.get_meta("fit_base"), tab.get_meta("fit_now"))


## A panel of a full-screen overlay, laid out for 1280 x 720: kept in the middle of a bigger screen
## (grow = false), or grown with it, keeping its margins (grow = true: a long list shows more).
static func overlay(panel: Control, grow := false) -> void:
	if not is_instance_valid(panel):
		return
	var base := Rect2(panel.position, panel.size)
	var wr: WeakRef = weakref(panel)          # (not the panel itself: a signal calling a lambda that holds a freed node is an error)
	var place := func(_s = null):
		var p := wr.get_ref() as Control
		if p == null or not is_instance_valid(p) or not p.is_inside_tree():
			return
		var extra := Settings.screen_size() - Vector2(Settings.BASE)
		if grow:
			if not (base.size + extra).is_equal_approx(p.size):
				p.size = base.size + extra
		else:
			p.position = (base.position + extra * 0.5).round()      # (its size is left alone: a panel sized again squeezes wrapped text)
	if panel.is_inside_tree() and not Settings.screen_resized.is_connected(place):
		Settings.screen_resized.connect(place)
	panel.tree_exiting.connect(func():
		if Settings.screen_resized.is_connected(place):
			Settings.screen_resized.disconnect(place))
	panel.tree_entered.connect(func():
		if not Settings.screen_resized.is_connected(place):
			Settings.screen_resized.connect(place)
		place.call())
	if panel.is_inside_tree():
		place.call()
