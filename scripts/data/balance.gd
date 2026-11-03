class_name Balance
extends RefCounted
## Every tunable number in one place.
## LOCKED values come from the original design doc. The rest implement the
## Lateral Progression Spec (v0.2); values marked "Proposed" in the spec are
## first-pass guesses meant to be tuned.

# ======================================================================= LOCKED (design doc v0.1)
const PLAYER_MAX_HP := 10
const ARMOR_POOL_CAP := 10.0
const ARMOR_REGEN_CAP := 2.0
const CONTACT_DAMAGE := 1

# ======================================================================= DoT
const TICK_INTERVAL := 0.25
const BASE_BURN_DURATION := 3.0
const MIN_FUEL_MULT := 0.05
const POOL_ORDER := ["shield", "armor", "health"]

# ======================================================================= fuel, stills, tanks
const FUEL_REGEN_DELAY := 0.75          # active tank regenerates only after you stop firing
const STILL_REGEN_BASE := 5.0           # units/s at still level 1 (matches v0.1)
const STILL_REGEN_PER_LEVEL := 1.5
const STILL_TANK_BASE := 120.0          # signature tank capacity at tank level 0 (matches v0.1)
const STILL_TANK_PER_LEVEL := 0.25      # +25% capacity per tank level
const STILL_MAX_LEVEL := 10
const TANK_LEVEL_MAX := 10
const ATTACHMENT_MAX_LEVEL := 5

# ======================================================================= flamethrower / heat
const EXTRA_TANK_FLOW_MALUS := 0.15     # -15% flow per mounted tank beyond the first
const EXTRA_TANK_HEAT := 0.15           # +15% heat per extra tank
const TANK_SWAP_TIME := 0.4
const MAX_MOUNTS := 4                   # v0.4: Rack lanes and the Bandolier set can reach four tanks
const REROLL_COST_GROWTH := 1.3          # v0.4: each attempt at a step on one part costs 30% more...
const REROLL_COST_CAP := 2.0             # ...up to twice the first price (decision 13)
const HEAT_PER_UNIT_SCALE := 0.4        # heat per unit = fuel heat rating x this
const HEAT_COOL_DELAY := 0.5
const HEAT_WARN := 0.8                  # 80%: warning + flow penalty
const HEAT_WARN_FLOW := 0.7
const OVERHEAT_ARMOR_INTERVAL := 1.0    # at 100%: 1 temp HP per second while firing
const OVERHEAT_CORE_INTERVAL := 1.5     # no armor left: 1 core HP per 1.5 s

# ======================================================================= armour
const ARMOR_REGEN_DELAY := 2.0

# ======================================================================= run / extraction
const EXTRACTION_TIME := 30.0
const THREAT_INTERVAL := 30.0
const SPEED_GROWTH_PER_THREAT := 0.02
const SPEED_GROWTH_CAP := 1.6
const SPAWN_INTERVAL_START := 1.7
const SPAWN_INTERVAL_DECAY := 0.90
const SPAWN_INTERVAL_MIN := 0.22
const PACK_CHANCE_PER_THREAT := 0.05
const PACK_CHANCE_MAX := 0.55
const MAX_ENEMIES := 240
const ROSTER_LEAN_THREAT_SHIFT := 2     # a destination's favoured mutants show up 2 levels early

# ======================================================================= meat
const MEAT_DROP_CHANCE := 0.45
const MEAT_VALUE_PER_THREAT := 0.45
const RAW_DECAY_PER_HOUR := 0.10
const RAW_FLOOR := 0.2
const FREEZER_DECAY_MULT := 0.5         # each freezer level halves spoilage
const SHOGGOTH_MULT := 0.05
const OVERCOOKED_MULT := 0.6
const COOK_TIME := 90.0                 # seconds of survival to finish a full smoker
const SMOKER_BASE := 40
const SMOKER_PER_LEVEL := 40

# ======================================================================= kitchen
const BATCH_PORTIONS := 60
const BREW_TIME := 180.0                # real seconds
const TASTE_CAP := 5
const TASTES := ["spicy", "sweet", "savory"]

# ======================================================================= market
const FIT_BEST := 1.5
const FIT_WORST := 0.6
const FIT_DIST_SCALE := 6.0             # taste distance that hits FIT_WORST
const FAVORED_CUT_MULT := 1.25
const NEUTRAL_FIT := 0.9                # the neutral Outskirts market
const FATIGUE_PER_CUT := 0.01
const FATIGUE_MAX := 0.3
const FATIGUE_RECOVERY_PER_HOUR := 0.2
const FAD_PERIOD := 4.0 * 3600.0
const FAD_DURATION := 12.0 * 3600.0
const FAD_SHIFT := 2
const SELL_INTERVAL := 10.0             # seconds per cut at counter level 0
const COUNTER_SPEED_PER_LEVEL := 0.5
const REP_LEVELS := [20.0, 60.0, 150.0, 400.0]
const REP_PER_GOOD_CUT := 2.0           # x (fit - 1.0), only when fit > 1

# ======================================================================= materials / storage
const MAT_DROP_CHANCE := 0.30
const MAT_DEATH_LOSS_BASE := 0.10
const MAT_DEATH_LOSS_PER_THREAT := 0.05
const MAT_DEATH_LOSS_MAX := 0.75
const MAT_CAP_BASE := 150
const MAT_CAP_PER_SHED := 150
const ING_CAP_BASE := 20
const ING_CAP_PER_PANTRY := 20
const VAT_PER_LEVEL_PER_HOUR := 6.0
const INGREDIENT_DROP_CHANCE := 0.12

# ======================================================================= loot / elites / sets
const SALVAGE_DROP_CHANCE := 0.010
const SALVAGE_CHANCE_PER_THREAT := 0.001
const SALVAGE_CHANCE_MAX := 0.03
const SALVAGE_QUALITY_PER_THREAT := 0.35
## v0.4: gear drops (salvage crates, set pieces, keystones, elite Mutagen) taper off
## past this threat, x GEAR_TAPER_PER_LEVEL per level, because kills per minute
## explode at the top end. Materials, meat and ingredients are not tapered.
const GEAR_TAPER_FROM := 18.0
const GEAR_TAPER_PER_LEVEL := 0.75
const SET_CRATE_CHANCE := 0.05
const SCRAP_MAT_REFUND := 0.5           # scrapping a part returns half its crafting materials (x quality)...
const SCRAP_METAL_BASE := 1             # ...plus Scrap Metal: 1 + 2 per tier. Never Energy Sprinkles.
const SCRAP_METAL_PER_TIER := 2
const ELITE_CHANCE_BASE := 0.01
const ELITE_CHANCE_PER_THREAT := 0.002
const ELITE_CHANCE_PER_HEAT := 0.01
const ELITE_POOL_MULT := 3.0
const MUTANT_POOL_MULT := 0.4             # every mutant pool (v0.3: offsets the nozzle and behavior nerfs so a starter rig reaches threat 5-6 again)
const ELITE_SET_CHANCE := 0.4
const BEHAVIOR_CHANCE := 0.3            # chance a part rolls a behavior (each behavior's min_quality gates it; built-ins need Mutated+)
const RARE_SET_CHANCE := 0.05           # a set-piece drop comes from a rare set
const HOME_SET_CHANCE := 0.70           # ...from a set that drops at this destination (else any common set)
const SHARDS_PER_BREAKDOWN := 10
const SET_BLUEPRINT_COST := 30

# ======================================================================= destination heat dial
const HEAT_DIAL_MAX := 5
const HEAT_DIAL_GROWTH := 0.03          # added to every growth rate per level
const HEAT_DIAL_DROPS := 0.25           # set/blueprint/crate chance +25% per level
const HEAT_DIAL_MEAT := 0.15
const HEAT_DIAL_MATS := 0.20

# ======================================================================= cats
const CAT_INTERVAL := 20.0
const CATNIP_SPEED_PER_LEVEL := 0.25
const CAT_QUEUE_BASE := 10
const CAT_QUEUE_PER_LEVEL := 5
const LURE_WEIGHT := 3.0
const CAT_CASH_BASE := 2.0
const CAT_CASH_PER_BEST_THREAT := 0.5

# ======================================================================= arena layout (screen px)
const PLAYER_POS := Vector2(150, 540)
const ENEMY_TARGET := Vector2(190, 540)
const SPAWN_X := 1350.0
const ARENA_TOP := 400.0
const ARENA_BOTTOM := 700.0
const AIM_MIN_DEG := -70.0
const AIM_MAX_DEG := 60.0
const KEYBOARD_AIM_SPEED := 110.0
