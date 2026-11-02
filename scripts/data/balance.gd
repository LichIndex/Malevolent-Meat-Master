class_name Balance
extends RefCounted
## Every tunable number in one place.
## Values marked LOCKED come straight from the design doc. Everything else is
## a provisional answer to an open question in design doc §15 - tune freely.

# ------------------------------------------------------------- LOCKED (design doc)
const PLAYER_MAX_HP := 10            # §8 permanent, never raised
const ARMOR_POOL_CAP := 10.0         # §8 max temporary HP any armor may grant
const ARMOR_REGEN_CAP := 2.0         # §8 max temporary HP regen per second
const CONTACT_DAMAGE := 1            # §7 enemies deal exactly 1 then vanish

# ------------------------------------------------------------- DoT (§5, §15 "DoT timing")
const TICK_INTERVAL := 0.25          # global tick; new stacks first tick on the next one
const BASE_BURN_DURATION := 3.0      # seconds each stack stays alive
const MIN_FUEL_MULT := 0.05          # guards overflow math against zero multipliers
## Damage spills shield -> armor -> health. Raw damage left after a pool breaks
## is re-multiplied by the next pool's fuel modifier.
const POOL_ORDER := ["shield", "armor", "health"]

# ------------------------------------------------------------- fuel economy (§6)
const FUEL_REGEN_BASE := 5.0         # units/s, only while NOT firing
const FUEL_REGEN_DELAY := 0.75       # seconds after releasing the trigger
const STILL_REGEN_PER_LEVEL := 1.5   # Backyard Still upgrade, units/s per level
const TANK_REFILLS_BETWEEN_RUNS := true

# ------------------------------------------------------------- player armour (§8)
const ARMOR_REGEN_DELAY := 2.0       # seconds after a hit before temp HP regenerates

# ------------------------------------------------------------- run / extraction (§10-11)
const EXTRACTION_TIME := 30.0
const MEAT_DROP_CHANCE := 0.45
const MEAT_BASE_VALUE := 4.0         # $ before enemy/threat/upgrade multipliers
const MEAT_VALUE_PER_THREAT := 0.20  # +20% sale value per threat level
const BUTCHER_BONUS_PER_LEVEL := 0.15
const SALVAGE_DROP_CHANCE := 0.010   # chance an enemy drops a part crate
const SALVAGE_CHANCE_PER_THREAT := 0.002
const SALVAGE_QUALITY_PER_THREAT := 0.35   # better crates the deeper you go
const FORFEIT_SALVAGE_ON_DEATH := true     # §10 open question: found gear is at risk too
const SCRAP_REFUND := 0.35           # fraction of craft cost returned when scrapping

# ------------------------------------------------------------- endless scaling (§12)
const THREAT_INTERVAL := 30.0        # seconds per threat level
const DURABILITY_GROWTH := 1.17      # enemy pools x this per threat level (compounding)
const SPEED_GROWTH_PER_THREAT := 0.02
const SPEED_GROWTH_CAP := 1.6
const SPAWN_INTERVAL_START := 1.7
const SPAWN_INTERVAL_DECAY := 0.90   # x per threat level
const SPAWN_INTERVAL_MIN := 0.22
const PACK_CHANCE_PER_THREAT := 0.05
const PACK_CHANCE_MAX := 0.55
const MAX_ENEMIES := 240

# ------------------------------------------------------------- arena layout (screen px, 1280x720)
const PLAYER_POS := Vector2(150, 540)     # feet of the pig
const ENEMY_TARGET := Vector2(190, 540)   # where mutants converge
const CONTACT_DISTANCE := 34.0            # + enemy radius
const SPAWN_X := 1350.0
const ARENA_TOP := 400.0
const ARENA_BOTTOM := 700.0
const AIM_MIN_DEG := -70.0                # up
const AIM_MAX_DEG := 60.0                 # down
const KEYBOARD_AIM_SPEED := 110.0         # deg/s
