class_name EnemyDB
extends RefCounted
## Wasteland mutants. Pools are at threat 0; each destination grows health,
## armor and shields at its own rate. Materials come from the pools a mutant
## carries: armor -> Scrap Metal, shield -> Chemicals, health-only -> Mutant Bits.

const TYPES := {
	"shambler": {"name": "Shambler", "art": "enemy_shambler", "cut": "shank",
				 "health": 40.0, "shield": 0.0, "armor": 0.0,
				 "speed": 46.0, "radius": 30.0, "min_threat": 0, "weight": 10.0},
	"skitter":  {"name": "Skitter", "art": "enemy_skitter", "cut": "drumettes",
				 "health": 16.0, "shield": 0.0, "armor": 0.0,
				 "speed": 105.0, "radius": 24.0, "min_threat": 1, "weight": 4.0},
	"glowbag":  {"name": "Glowbag", "art": "enemy_glowbag", "cut": "belly",
				 "health": 30.0, "shield": 45.0, "armor": 0.0,
				 "speed": 40.0, "radius": 34.0, "min_threat": 2, "weight": 3.5},
	"scrapper": {"name": "Scrapper", "art": "enemy_scrapper", "cut": "ribs",
				 "health": 35.0, "shield": 0.0, "armor": 70.0,
				 "speed": 34.0, "radius": 40.0, "min_threat": 3, "weight": 3.0},
	"hulk":     {"name": "Tumor Hulk", "art": "enemy_hulk", "cut": "brisket",
				 "health": 260.0, "shield": 0.0, "armor": 80.0,
				 "speed": 24.0, "radius": 60.0, "min_threat": 6, "weight": 1.2},
}


## Spawn weights at a (fractional) threat, with a destination's roster lean.
static func weights_at(threat: float, lean: Dictionary = {}) -> Dictionary:
	var w := {}
	for id in TYPES:
		var t: Dictionary = TYPES[id]
		var min_t := float(t["min_threat"])
		var lean_mult := float(lean.get(id, 1.0))
		if lean_mult > 1.0:
			min_t = maxf(0.0, min_t - Balance.ROSTER_LEAN_THREAT_SHIFT)
		var since := threat - min_t
		if since < 0.0:
			continue
		var ramp := clampf((since + 0.5) / 2.0, 0.0, 1.0)
		var weight: float = t["weight"] * ramp * lean_mult
		if id == "shambler":
			weight *= maxf(0.45, 1.0 - threat * 0.04)
		w[id] = weight
	return w


static func pick(threat: float, rng: RandomNumberGenerator, lean: Dictionary = {}) -> String:
	var w := weights_at(threat, lean)
	var total := 0.0
	for id in w:
		total += w[id]
	var r := rng.randf() * total
	for id in w:
		r -= w[id]
		if r <= 0.0:
			return id
	return "shambler"


## The type's base art plus every cosmetic variant in the art manifest
## ("<art>_<variant>", e.g. enemy_shambler_hookjaw). Add a variant by adding
## a manifest entry; no code change needed.
static func art_choices(id: String) -> Array:
	var base: String = TYPES[id]["art"]
	var out := [base]
	var sprites: Dictionary = preload("res://data/art_manifest.gd").SPRITES
	for sid in sprites:
		if String(sid).begins_with(base + "_"):
			out.append(sid)
	return out


static func pick_art(id: String, rng: RandomNumberGenerator) -> String:
	var choices := art_choices(id)
	return choices[rng.randi_range(0, choices.size() - 1)]


static func material_of(id: String) -> Array:
	var t: Dictionary = TYPES[id]
	var out := []
	if t["armor"] > 0.0:
		out.append("scrap")
	if t["shield"] > 0.0:
		out.append("chem")
	if out.is_empty() or t["health"] >= 200.0:
		out.append("bits")
	return out
