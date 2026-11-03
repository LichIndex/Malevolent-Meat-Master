@tool
class_name MutatorDef
extends Resource
## One endgame mutator, saved as res://content/mutators/<id>.tres. Infested
## runs (threat above EndgameDB.INFESTED_FROM, 21) add one mutator per level, and the weekly Gauntlet
## picks three. See CONTENT_GUIDE.md.
## NOTE: field defaults are part of the file format. Don't change defaults.

@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
## Drop weight when Infested runs pick mutators.
@export_range(0.0, 10.0, 0.1) var weight: float = 1.0
@export_group("Mutants")
## Added to the per-level growth of each pool (0.06 turns armor 1.24 into 1.30).
@export_range(-0.5, 0.5, 0.01) var health_growth: float = 0.0
@export_range(-0.5, 0.5, 0.01) var armor_growth: float = 0.0
@export_range(-0.5, 0.5, 0.01) var shield_growth: float = 0.0
## Multiplies how many mutants spawn.
@export_range(0.1, 5.0, 0.05) var count_mult: float = 1.0
## Multiplies every mutant's health pool.
@export_range(0.1, 5.0, 0.05) var health_mult: float = 1.0
## Multiplies the elite chance.
@export_range(0.0, 10.0, 0.1) var elite_mult: float = 1.0
## Shields refill after this many seconds without damage (0 = never).
@export_range(0.0, 20.0, 0.5) var shield_regen_delay: float = 0.0
@export_group("Gun")
## Multiplies the gun's cooling.
@export_range(0.1, 3.0, 0.05) var cool_mult: float = 1.0
@export_group("Rewards")
## Extra salvage quality level per mutator.
@export_range(0.0, 5.0, 0.1) var quality_bonus: float = 0.5
## Extra Mutagen chance multiplier.
@export_range(0.0, 5.0, 0.1) var mutagen_mult: float = 1.2


func to_entry() -> Dictionary:
	return {"name": display_name, "desc": description, "weight": weight,
			"growth": {"health": health_growth, "armor": armor_growth, "shield": shield_growth},
			"count_mult": count_mult, "health_mult": health_mult, "elite_mult": elite_mult,
			"shield_regen_delay": shield_regen_delay, "cool_mult": cool_mult,
			"quality_bonus": quality_bonus, "mutagen_mult": mutagen_mult}
