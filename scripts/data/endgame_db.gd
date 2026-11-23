class_name EndgameDB
extends RefCounted
## Endgame tables: mutators (content files in res://content/mutators/, loaded
## by the Content autoload), Infested-run rules, targeted loot and the Gauntlet.

##   MUTATORS[id] = {name, desc, weight, growth {health, armor, shield}, count_mult, health_mult,
##                   elite_mult, shield_regen_delay, cool_mult, quality_bonus, mutagen_mult}
static var MUTATORS: Dictionary = {}

## Infested runs start above this threat: one mutator per level above it.
static var INFESTED_FROM := 21
## Mutagen: from elites past threat 15, and from scrapping Mutated (1) / Malevolent (5) parts.
const MUTAGEN_ELITE_CHANCE := 0.12
const MUTAGEN_SCRAP := [0, 0, 0, 1, 5]
## Gauntlet: one seed, one destination and three mutators per week.
const GAUNTLET_MUTATORS := 3
const GAUNTLET_START_THREAT := 20
