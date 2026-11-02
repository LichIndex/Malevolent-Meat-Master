class_name EnemyDB
extends RefCounted
## Wasteland mutants (design doc §7). Pools are at threat 0 and scale with
## Balance.DURABILITY_GROWTH. Damage hits shield, then armor, then health.
##
## radius     body radius in screen px (cone hits + contact)
## speed      px / s
## meat       multiplier on meat sale value
## min_threat first threat level this mutant can appear at
## weight     relative spawn weight once fully phased in

const TYPES := {
	"shambler": {"name": "Shambler", "art": "enemy_shambler",
				 "health": 40.0, "shield": 0.0, "armor": 0.0,
				 "speed": 46.0, "radius": 30.0, "meat": 1.0, "min_threat": 0, "weight": 10.0},
	"skitter":  {"name": "Skitter", "art": "enemy_skitter",
				 "health": 16.0, "shield": 0.0, "armor": 0.0,
				 "speed": 105.0, "radius": 24.0, "meat": 0.6, "min_threat": 1, "weight": 4.0},
	"glowbag":  {"name": "Glowbag", "art": "enemy_glowbag",
				 "health": 30.0, "shield": 45.0, "armor": 0.0,
				 "speed": 40.0, "radius": 34.0, "meat": 1.5, "min_threat": 2, "weight": 3.5},
	"scrapper": {"name": "Scrapper", "art": "enemy_scrapper",
				 "health": 35.0, "shield": 0.0, "armor": 70.0,
				 "speed": 34.0, "radius": 40.0, "meat": 1.7, "min_threat": 3, "weight": 3.0},
	"hulk":     {"name": "Tumor Hulk", "art": "enemy_hulk",
				 "health": 260.0, "shield": 0.0, "armor": 80.0,
				 "speed": 24.0, "radius": 60.0, "meat": 4.5, "min_threat": 6, "weight": 1.2},
}


## Spawn weights at a given (fractional) threat. New types fade in over ~2 levels.
static func weights_at(threat: float) -> Dictionary:
	var w := {}
	for id in TYPES:
		var t: Dictionary = TYPES[id]
		var since := threat - float(t["min_threat"])
		if since < 0.0:
			continue
		var ramp := clampf((since + 0.5) / 2.0, 0.0, 1.0)
		var weight: float = t["weight"] * ramp
		if id == "shambler":
			weight *= maxf(0.45, 1.0 - threat * 0.04)   # basic grunts thin out later
		w[id] = weight
	return w


static func pick(threat: float, rng: RandomNumberGenerator) -> String:
	var w := weights_at(threat)
	var total := 0.0
	for id in w:
		total += w[id]
	var r := rng.randf() * total
	for id in w:
		r -= w[id]
		if r <= 0.0:
			return id
	return "shambler"
