class_name DpsMeter
extends Control
## v0.9.71: the damage meter (survey dps0971). Bars, one a channel (or a fuel), longest on top; a thin white line
## in each bar is that channel's share of what bosses took. Under the loot readout in a fight, and two of them
## side by side on the result screen. It only draws: the numbers come from Enemy.tally and its kin.

const ROWS := 5                      # named bars; the rest is OTHER
const ROW_H := 22.0
const HEAD_H := 30.0
const FOOT_H := 20.0
const PAD := 8.0
## Each channel has its own colour, always the same.
const CHANNELS := {
	"burn:gun": ["GUN STACKS", "e8792b"], "burn:set": ["SET STACKS", "2fb5a0"], "burn:exotic": ["EXOTIC STACKS", "e6c14a"], "burn:reaction": ["REACTION STACKS", "9a6ad8"],
	"burn:gear": ["GEAR STACKS", "8fa3b5"], "burn:spread": ["SPREAD STACKS", "6fd06a"], "burn": ["STACKS", "e8792b"], "flash": ["FLASHPOINT", "f4e8a0"], "blast": ["BLASTS", "d8433a"],
	"reaction": ["REACTIONS", "c44fd0"], "exotic": ["EXOTIC", "d9a93a"], "set": ["SET", "37c9c0"], "gear": ["GEAR", "7d8894"], "overkill": ["OVERKILL", "a05a4a"],
}
const OTHER_COLOR := "5f6a75"

var title := "DAMAGE"
var right := ""                      # the big figure at the top right
var tabs: Array = []                 # e.g. ["ALL", "BOSS"]
var tab := 0
var foot := ""
var names := {}                      # key -> [name, colour html]; channels by default
var _rows: Array = []                # [name, Color, share 0-1, text at the right, boss share 0-1 or -1]


## The bars for a tally: the top ROWS by amount and the rest as OTHER. `mark`: the tally whose shares are drawn
## as the white line (the bosses'), or empty. `rate`: key -> damage a second, shown beside the share.
static func rows_for(tally: Dictionary, look: Dictionary, mark: Dictionary = {}, rate: Dictionary = {}) -> Array:
	var total := 0.0
	for k in tally:
		total += float(tally[k])
	var mtotal := 0.0
	for k in mark:
		mtotal += float(mark[k])
	if total <= 0.0:
		return []
	var keys := tally.keys()
	keys.sort_custom(func(a, b): return float(tally[a]) > float(tally[b]))
	var out := []
	var o_amt := 0.0
	var o_mark := 0.0
	var o_rate := 0.0
	for k in keys:
		if float(tally[k]) / total < 0.005:
			continue
		if out.size() < ROWS:
			var nm: Array = look.get(k, [String(k).to_upper(), OTHER_COLOR])
			out.append([String(nm[0]), Color(String(nm[1])), float(tally[k]) / total, _right(float(tally[k]) / total, float(rate.get(k, -1.0))),
				(float(mark.get(k, 0.0)) / mtotal) if mtotal > 0.0 else -1.0])
		else:
			o_amt += float(tally[k])
			o_mark += float(mark.get(k, 0.0))
			o_rate += maxf(0.0, float(rate.get(k, 0.0)))
	if o_amt / total >= 0.005:
		out.append(["OTHER", Color(OTHER_COLOR), o_amt / total, _right(o_amt / total, o_rate if not rate.is_empty() else -1.0), (o_mark / mtotal) if mtotal > 0.0 else -1.0])
	return out


static func _right(share: float, rate: float) -> String:
	var pct := "%d%%" % int(round(share * 100.0))
	return pct if rate < 0.0 else "%s  %s" % [short(rate), pct]


## 950, 9.1K, 18.6K, 2.1M
static func short(v: float) -> String:
	if v >= 999950.0:
		return "%.1fM" % (v / 1000000.0)
	if v >= 1000.0:
		return "%.1fK" % (v / 1000.0)
	return str(int(round(v)))


func show_tally(tally: Dictionary, mark: Dictionary = {}, rate: Dictionary = {}) -> void:
	_rows = rows_for(tally, CHANNELS if names.is_empty() else names, mark, rate)
	custom_minimum_size = Vector2(maxf(custom_minimum_size.x, 280.0), height_for(_rows.size(), foot != ""))
	queue_redraw()


static func height_for(n: int, with_foot: bool) -> float:
	return PAD * 2.0 + HEAD_H + maxf(1.0, float(n)) * ROW_H + (FOOT_H if with_foot else 0.0)


func row_count() -> int:
	return _rows.size()


func row_names() -> Array:
	return _rows.map(func(r): return r[0])


func _draw() -> void:
	var font := get_theme_default_font()
	var fs := 16
	var w := size.x
	var x0 := PAD
	var bw := w - PAD * 2.0
	draw_string(font, Vector2(x0, PAD + 18.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UITheme.ACCENT)
	var tx := x0 + font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 10.0
	for i in tabs.size():
		var tw := font.get_string_size(String(tabs[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 10.0
		var r := Rect2(tx, PAD + 2.0, tw, 20.0)
		if i == tab:
			draw_rect(r, UITheme.ACCENT)
		else:
			draw_rect(r, Color("5a4630"), false, 1.0)
		draw_string(font, Vector2(tx + 5.0, PAD + 17.0), String(tabs[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("141c26") if i == tab else UITheme.TEXT_DIM)
		tx += tw + 4.0
	if right != "":
		draw_string(font, Vector2(x0, PAD + 20.0), right, HORIZONTAL_ALIGNMENT_RIGHT, bw, 20, Color.WHITE)
	var y := PAD + HEAD_H
	if _rows.is_empty():
		draw_string(font, Vector2(x0, y + 16.0), "NOTHING YET", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UITheme.TEXT_DIM)
	var top := 0.0
	for r in _rows:
		top = maxf(top, float(r[2]))
	for r in _rows:
		draw_rect(Rect2(x0, y, bw, ROW_H - 3.0), Color("0d131b"))
		var c: Color = r[1]
		c.a = 0.9
		draw_rect(Rect2(x0, y, bw * (float(r[2]) / top if top > 0.0 else 0.0), ROW_H - 3.0), c)
		if float(r[4]) >= 0.0:        # the bosses' share, on the same scale
			draw_rect(Rect2(x0, y + ROW_H - 7.0, minf(bw, bw * (float(r[4]) / top if top > 0.0 else 0.0)), 4.0), Color.WHITE)
		draw_string_outline(font, Vector2(x0 + 5.0, y + 15.0), String(r[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color.BLACK)
		draw_string(font, Vector2(x0 + 5.0, y + 15.0), String(r[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
		draw_string_outline(font, Vector2(x0, y + 15.0), String(r[3]), HORIZONTAL_ALIGNMENT_RIGHT, bw - 5.0, 14, 4, Color.BLACK)
		draw_string(font, Vector2(x0, y + 15.0), String(r[3]), HORIZONTAL_ALIGNMENT_RIGHT, bw - 5.0, 14, Color.WHITE)
		y += ROW_H
	if foot != "":
		draw_string(font, Vector2(x0, size.y - PAD - 2.0), foot, HORIZONTAL_ALIGNMENT_LEFT, bw, 12, UITheme.TEXT_DIM)
