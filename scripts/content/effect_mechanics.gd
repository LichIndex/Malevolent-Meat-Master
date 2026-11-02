@tool
class_name EffectMechanics
extends Resource
## The building blocks that behavior effects and set bonuses are made of.
## Every mechanic is off at 0. When several sources give the same mechanic
## to one fuel (a part plus a set, say), the strongest value wins; they don't
## add up. See CONTENT_GUIDE.md.
## NOTE: field defaults are part of the file format. Godot leaves values equal
## to the default out of .tres files, so changing a default below changes every
## content file that relied on it. Add new fields freely; don't change defaults.

## key -> label, what it does, and the key it depends on (if any).
## The docs, the content catalog and the validator all read this table.
const MECHANICS := {
	"spread_targets": {"label": "Spread", "desc": "When a burning mutant dies, its burn jumps to this many nearby mutants."},
	"spread_share": {"label": "Spread share", "desc": "Share of the dead mutant's stacks each spread target receives (0-1).", "needs": "spread_targets"},
	"chill": {"label": "Chill", "desc": "Burning mutants move this much slower (0-1, so 0.25 = 25% slower)."},
	"shatter": {"label": "Shatter", "desc": "Burning mutants below this share of their health die instantly (0-1)."},
	"stun_on_shield_break": {"label": "Shield-break stun", "desc": "Seconds of stun when this fuel breaks a mutant's shield."},
	"chain": {"label": "Chain", "desc": "Every hit also coats this many nearby mutants."},
	"cloud_stacks": {"label": "Death cloud", "desc": "Kills leave a burning area that adds this many stacks per tick to mutants inside."},
	"cloud_seconds": {"label": "Cloud duration", "desc": "How long the death cloud lasts, in seconds.", "needs": "cloud_stacks"},
	"cloud_radius": {"label": "Cloud size", "desc": "Death cloud radius in pixels (a mutant is about 60 px wide).", "needs": "cloud_stacks"},
	"explode_stacks": {"label": "Explosion", "desc": "Burning kills explode, putting this many stacks on every mutant nearby."},
	"explode_radius": {"label": "Explosion size", "desc": "Explosion radius in pixels.", "needs": "explode_stacks"},
	"endless_burn": {"label": "Endless burn", "desc": "Stacks stop expiring while the mutant stays in the cone. Applies to every fuel once any tank has it."},
}

@export_group("Mechanics (0 = off)")
## When a burning mutant dies, its burn jumps to this many nearby mutants.
@export_range(0, 8) var spread_targets: int = 0
## Share of the dead mutant's stacks each spread target receives.
@export_range(0.0, 1.0, 0.05) var spread_share: float = 0.5
## Burning mutants move this much slower (0.25 = 25% slower).
@export_range(0.0, 0.9, 0.05) var chill: float = 0.0
## Burning mutants below this share of their health die instantly.
@export_range(0.0, 0.5, 0.01) var shatter: float = 0.0
## Seconds of stun when this fuel breaks a mutant's shield.
@export_range(0.0, 5.0, 0.1) var stun_on_shield_break: float = 0.0
## Every hit also coats this many nearby mutants.
@export_range(0, 6) var chain: int = 0
## Kills leave a burning area that adds this many stacks per tick to mutants inside.
@export_range(0, 10) var cloud_stacks: int = 0
## How long the death cloud lasts, in seconds.
@export_range(0.25, 10.0, 0.25) var cloud_seconds: float = 3.0
## Death cloud radius in pixels (a mutant is about 60 px wide).
@export_range(20.0, 200.0, 5.0) var cloud_radius: float = 70.0
## Burning kills explode, putting this many stacks on every mutant nearby.
@export_range(0, 30) var explode_stacks: int = 0
## Explosion radius in pixels.
@export_range(20.0, 250.0, 5.0) var explode_radius: float = 80.0
## Stacks stop expiring while the mutant stays in the cone (every fuel).
@export var endless_burn: bool = false


## Only the mechanics that are switched on, as {key: number}.
func mechanics() -> Dictionary:
	var m := {}
	if spread_targets > 0:
		m["spread_targets"] = spread_targets
		m["spread_share"] = spread_share
	if chill > 0.0:
		m["chill"] = chill
	if shatter > 0.0:
		m["shatter"] = shatter
	if stun_on_shield_break > 0.0:
		m["stun_on_shield_break"] = stun_on_shield_break
	if chain > 0:
		m["chain"] = chain
	if cloud_stacks > 0:
		m["cloud_stacks"] = cloud_stacks
		m["cloud_seconds"] = cloud_seconds
		m["cloud_radius"] = cloud_radius
	if explode_stacks > 0:
		m["explode_stacks"] = explode_stacks
		m["explode_radius"] = explode_radius
	if endless_burn:
		m["endless_burn"] = 1.0
	return m


## Merges mechanics so the strongest value of each one wins.
static func merge_max(into: Dictionary, from: Dictionary) -> void:
	for k in from:
		into[k] = maxf(float(into.get(k, 0.0)), float(from[k]))


## Plain-English summary, e.g. "Spread 2 (50%), Chill 25%".
static func describe(m: Dictionary) -> String:
	var parts := PackedStringArray()
	for k in MECHANICS:
		if not m.has(k) or MECHANICS[k].has("needs"):
			continue
		var v := float(m[k])
		var label: String = MECHANICS[k]["label"]
		match k:
			"spread_targets":
				parts.append("%s to %d (%d%% of stacks)" % [label, int(v), int(round(float(m.get("spread_share", 0.5)) * 100))])
			"chill", "shatter":
				parts.append("%s %d%%" % [label, int(round(v * 100))])
			"stun_on_shield_break":
				parts.append("%s %.1f s" % [label, v])
			"cloud_stacks":
				parts.append("%s %d/tick for %s s (r %d)" % [label, int(v), str(snappedf(float(m.get("cloud_seconds", 3.0)), 0.01)), int(m.get("cloud_radius", 70.0))])
			"explode_stacks":
				parts.append("%s %d %s (r %d)" % [label, int(v), "stack" if int(v) == 1 else "stacks", int(m.get("explode_radius", 80.0))])
			"endless_burn":
				parts.append(label)
			_:
				parts.append("%s %d" % [label, int(v)])
	return ", ".join(parts)
