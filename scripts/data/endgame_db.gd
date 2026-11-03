class_name EndgameDB
extends RefCounted
## Endgame tables: mutators (content files in res://content/mutators/, loaded
## by the Content autoload), Infested-run rules, targeted loot and the Gauntlet.

##   MUTATORS[id] = {name, desc, weight, growth {health, armor, shield}, count_mult, health_mult,
##                   elite_mult, shield_regen_delay, cool_mult, quality_bonus, mutagen_mult}
static var MUTATORS: Dictionary = {}

## Infested runs start above this threat: drops are T4 only, one mutator per level above it.
static var INFESTED_FROM := 21
## Featured (targeted) slot drops this many times as often.
const TARGET_WEIGHT := 4.0
## Shards to pick the featured slot yourself for the rest of the day.
const TARGET_PICK_SHARDS := 60
## Keystone chance per salvage crate in an Infested run (tuned for about one an hour).
const KEYSTONE_CHANCE_INFESTED := 0.004
## Keystone chance per crate from threat 15 until the Infested levels.
const KEYSTONE_CHANCE := 0.0015
## Mutagen: from elites past threat 15, and from scrapping Mutated (1) / Malevolent (5) parts.
const MUTAGEN_ELITE_CHANCE := 0.12
const MUTAGEN_SCRAP := [0, 0, 0, 1, 5]
## Gauntlet: one seed, one destination and three mutators per week.
const GAUNTLET_MUTATORS := 3
const GAUNTLET_START_THREAT := 20
