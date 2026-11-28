class_name Balance
extends RefCounted
## Every tunable number in one place.
## v0.6: the numbers the balance pass tunes are static vars (not consts), so the
## balance lab and the career bot can try new values in memory with
## Balance.apply_rules({"NAME": value}). The game itself never changes them.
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
## v0.9.7: every tank's extra capacity from the tank chassis (the rack), by its tier (0-4), times its
## quality multiplier: what the T1-T4 tank mods gave before they were cut.
const CHASSIS_CAPACITY := [0.0, 0.30, 0.60, 1.00, 1.60, 2.40]     # v0.9.28: T5 (v0.9.32: 2.4, the T5+ column)
const STILL_MAX_LEVEL := 10
const TANK_LEVEL_MAX := 10
const ATTACHMENT_MAX_LEVEL := 5

# ======================================================================= flamethrower / heat
const EXTRA_TANK_FLOW_MALUS := 0.15     # -15% flow for the second mounted tank
## v0.9.9: each tank past the second costs this much flow (a third tank was worth about +2 threat)
static var EXTRA_TANK_FLOW_MALUS_3 := 0.3
const EXTRA_TANK_HEAT := 0.15           # +15% heat per extra tank
const TANK_SWAP_TIME := 0.4
const MAX_MOUNTS := 4                   # v0.4: Rack lanes and the Bandolier set can reach four tanks
const REROLL_COST_GROWTH := 1.3          # v0.4: each attempt at a step on one part costs 30% more...
const REROLL_COST_CAP := 2.0             # ...up to twice the first price (decision 13)
const HEAT_PER_UNIT_SCALE := 0.4        # heat per unit = fuel heat rating x this
## v0.6.10: heat builds on a curve of the gun's flow, not straight with it, and harder, so every
## gun has to ease off the trigger: a typical kit overheats after about 5-8 s of solid fire at any
## tier (v0.6.9: 50 s for the starter, 12-17 s mid-game). Heat per unit is scaled by
## HEAT_GAIN x (HEAT_FLOW_REF / flow)^HEAT_FLOW_EXP, so heat per second grows with flow^(1-EXP).
static var HEAT_GAIN := 2.0
static var HEAT_FLOW_REF := 30.0
static var HEAT_FLOW_EXP := 0.5
const HEAT_COOL_DELAY := 0.5
## v0.9.9 (the hold limit): no gun holds the trigger forever.
##  - Heat cuts stack to at most 70% less heat (the floor is the share left).
##  - Firing heats the gun at least HOLD_MAX_SECONDS' worth of its cap a second, so a hold from cold
##    reaches 100% within HOLD_MAX_SECONDS whatever the build.
##  - At 100% the gun redlines while the trigger is held (half flow, the pig burns; v0.9.25) and locks out
##    when it is let go: no firing for LOCKOUT_SECONDS while it vents to 0.
static var HEAT_CUT_FLOOR := 0.3
## v0.9.21: hard caps on the total multiplier from every source (parts, sets, keystones, tempers, feasts
## and the Emporium), applied last; the flamethrower sheet marks a stat sitting on its cap CAPPED.
## (v0.9.24: static vars, so the lab can try them.)
static var CAP_FLOW_PCT := 1.5              # flow at most +150%
static var CAP_POTENCY_PCT := 3.5           # stack damage at most +350% (v0.9.24: was +200%, which bound on nearly every build)
static var CAP_COND_PCT := 1.0              # each conditional stack line (hot, far, close, elite) at most +100%
static var CAP_BURN_PCT := 2.0              # burn duration at most +200%
static var CAP_CAPACITY_PCT := 3.0          # tank capacity at most +300%
static var CAP_REGEN_PCT := 3.0             # fuel regen at most +300%
static var CAP_COOL_PCT := 1.5              # cooling at most +150%
static var CAP_HEAT_CAP_PCT := 1.0          # heat cap at most +100%
static var CAP_RANGE_MULT := 2.0            # range at most twice the nozzle's own
static var CAP_CONE_DEG := 150.0            # a cone at most 150 degrees (a ring nozzle is its own thing)
static var SWAP_TIME_FLOOR := 0.25          # s
static var CAP_ECON_MULT := 3.0             # meat value, counter price, reputation, drops, Shards, hauls: at most x3 total
static var CAP_FLUX := 10                   # (v0.9.26: Flux is gone; a contract or boss's old Flux count x FLUX_FAVOR is favor now)
## v0.9.26 (the meat, D4): three currencies: Energy Sprinkles, favor and Harry Berries. Blueprint Shards
## fold into favor (set blueprints and targeted picks cost the place's faction's favor; broken-down set
## pieces and tuxedo cats pay it), Mutagen into Chemicals (MUTAGEN_CHEM a Mutagen, everywhere it was earned
## or spent), Flux into favor (FLUX_FAVOR a Flux from contracts and bosses). Old saves convert on load.
const MUTAGEN_CHEM := 10
const FLUX_FAVOR := 20
static var HOLD_MAX_SECONDS := 15.0
static var LOCKOUT_SECONDS := 2.0
## v0.9.25 (the fight): holding the trigger at 100% is a choice: the gun keeps firing at REDLINE_FLOW
## of its flow and the heat burns the pig (1 armor a second, then HP; Afterburner twice as fast, Fever
## Grip straight to HP); the lockout comes when the trigger is let go above 100%.
static var REDLINE_FLOW := 0.5
## v0.9.33: the flare-up, the Brawler sets' crit. Every T5 piece of a FLARE_SETS set you wear adds FLARE_T5
## to the chance (FLARE_LOW a piece below T5: nothing). One roll a volley, when its first target stands
## within FLARE_RANGE of the muzzle: on a flare everything that close takes x FLARE_MULT burn from the
## volley, and the volley's fuel goes back in the tank (FLARE_REFUND, the share). Lab (flare0933): T5 was
## worth +0.32 threat to a Brawler against +0.97 for the other styles; with 6% a piece, +0.89.
## v0.9.34: FORGE UP costs this share of crafting the part fresh at the new tier.
static var FORGE_UP_COST := 0.9
## v0.9.34: close is the front rank (the FRONT_N mutants nearest the muzzle) or anything within the old
## distance; long range starts at FAR_FROM px (it was 300).
static var FRONT_N := 6
static var FAR_FROM := 450.0
## v0.9.34: a set's stat lines x SET_TIER_LINES[tier] (the mean over its four best pieces); from 2 pieces each
## of those four adds SET_PIECE_BONUS[tier] x SET_BONUS_MULT[set] to a plain bonus on every stack.
static var SET_TIER_LINES := [0.0, 0.3, 0.45, 0.65, 0.85, 1.0]
static var SET_PIECE_BONUS := [0.0, 0.03, 0.05, 0.08, 0.11, 0.14]
static var SET_BONUS_MULT := {"hellmouth": 0.0, "grease": 0.0, "deep_fryer": 0.3, "moonshine_run": 0.3, "glacier": 1.2, "meltdown": 1.2,
	"slow_cooker": 1.4, "boiler_room": 1.6, "bandolier": 1.2, "tesla": 2.0,
	# v0.9.39: the sets outside the styles. The lab sized these (SETS_LAB.md): Hot Plate and Nutcracker to
	# break even with a style's own set; Whole Hog and Last Call so that wearing them costs less threat.
	"hot_plate": 1.0, "nutcracker": 0.5, "whole_hog": 1.0, "last_call": 1.0,
	"freezer": 0.0, "potluck": 0.0, "test_kitchen": 0.0, "oven_mitts": 0.0}
## v0.9.34: each set's T5 effect (the flare-up is the Brawlers'). set -> kind; a T5 piece adds the kind's chance.
## One roll a volley while the kind's condition holds; the volley lands x T5FX_MULT and takes the kind's perk:
## far (Long Shot): what stands beyond the long-range line takes it, x1.25 again. hot (Blowoff): at 50% heat or
## more, and the volley makes no heat. low (Second Helping): the tank under half, and the volley is free.
## swap (Fresh Tank): within T5FX_SWAP_WINDOW s of a swap, and the volley is free.
static var T5FX := {"meltdown": "far", "tesla": "far", "boiler_room": "hot", "hellmouth": "hot", "glacier": "low", "slow_cooker": "low",
	"bandolier": "swap", "moonshine_run": "swap",
	# v0.9.42: the sets outside the styles. Each takes a volley's roll like the others, and what it doubles is
	# the mutants its own bonuses are about (see SetDB.flare_text for the words).
	"freezer": "cold", "hot_plate": "sear", "nutcracker": "seam", "potluck": "plate", "test_kitchen": "eureka",
	"oven_mitts": "mitt", "whole_hog": "prime", "last_call": "round"}
## LAB (archetypes): a keystone's part follows its tier like any other part (it is the slot's T4 baseline as shipped). Off: as shipped.
static var KEY_SCALES := false
static var T5FX_CHANCE := 0.06
## LAB (archetypes, the Stacker's kit): Well Done, a five-piece payoff that is always on. lo["t5fx"]["welldone"] is its
## strength (1.0 with five T5 pieces). Every WELL_DONE_STEP stacks on a mutant is a step, and each step multiplies every
## burn on it by 1 + WELL_DONE_MULT x strength, up to WELL_DONE_STEPS steps. Inert until a set's T5FX kind is "welldone"
## (only the lab's overrides say so).
static var WELL_DONE_STEP := 300
static var WELL_DONE_MULT := 0.4
static var WELL_DONE_STEPS := 4
## LAB (archetypes, the Blanket's kit): Whole Hog's five-piece effect. Every mutant alight makes every burn hit WHOLE_HOG_PER
## harder, up to WHOLE_HOG_CAP, times the effect's strength (1.0 with five T5 pieces). Inert until a set's T5FX kind is "wholehog".
static var WHOLE_HOG_PER := 0.05
static var WHOLE_HOG_CAP := 1.0
static var T5FX_KIND_CHANCE := {"far": 0.09, "hot": 0.1667, "low": 0.13, "swap": 0.12,
	"cold": 0.08, "sear": 0.1667, "seam": 0.1667, "plate": 0.06, "eureka": 0.05, "mitt": 0.1667, "prime": 0.09, "round": 0.1667, "frenzy": 0.1667, "frenzy2": 0.1667, "cracked": 0.1667, "temper": 0.1667, "cascade": 0.1667, "finisher": 0.1667, "blastwave": 0.1667}
static var EXPOSED_MULT := 1.5                # LAB (the Breaker's five-piece candidate): damage bonus on a mutant whose shell broke
static var TEMPER_PER := 0.8                  # LAB (the Breaker's White-Hot five-piece): damage added per point of shell-break temper
static var TEMPER_CAP := 4.0                  # ...up to this bonus (x5.0 at 4.0), scaled by five-piece strength
static var TEMPER_LEAK := 0.12                # ...share of temper lost per second without a break
static var PAIR_GRID := 0                     # LAB (Two fuels): 1 switches on the 42-cell ordered pair grid in RunArchRules (0: shipped RunReactions)
static var PAIR_CD := 0.70                    # ...base wait per mutant on a burning fuel's pair (scaled by rx_cd)
static var PAIR_POP_BASE := 0.06              # ...base share of burning fire a pair's pop cashes in
static var PAIR_MARK_DUR := 4.5               # ...base seconds a pair's mark holds (scaled by 1 + cb_mark_dur)
static var REACTOR_RES_PER := 0.10            # LAB (Reactor five-piece, Cascade): damage bonus per reaction resonance stack on a mutant
static var REACTOR_RES_CAP := 0.75            # ...up to this bonus, scaled by five-piece strength
static var REACTOR_RES_S := 6.0               # ...seconds resonance holds after the last pop on that mutant
static var COMBO_FINISH_MULT := 0.55          # LAB (Combo five-piece, Finisher): extra multiplier when another fuel hits a marked mutant
static var BLASTWAVE_MULT := 0.12             # LAB (Detonator five-piece, Blastwave): secondary aftershock share of max pools across boom_r
static var BLASTWAVE_SCORCH := 0.25           # ...and extra damage taken by survivors caught in a blastwave
static var BLASTWAVE_S := 5.0                 # ...seconds scorch holds
static var BLASTWAVE_FUEL := 4.0              # ...fuel refunded per blastwave detonation
static var T5FX_STREAK := 20.0                # LAB (the Frenzy's five-piece): the kill streak it needs
static var T5FX_MULT := 2.0
static var T5FX_SWAP_WINDOW := 2.5
static var T5FX_PLATE_STACKS := 20            # Heaped Plate: a mutant carrying this many stacks
static var T5FX_EUREKA_WINDOW := 3.0          # Eureka: seconds since a reaction went off on the mutant
static var T5FX_ROUND_WINDOW := 15.0           # One More Round: seconds since the threat level rose
static var T5FX_SEAR_FROM := 0.5              # Sear: the share of the flame's reach where its far end starts
## v0.9.42: what each kind is. One roll a volley while `when` holds (hot: 50% heat or more; cool: under 50%;
## low: the tank under half; swap: just swapped; round: the threat level just rose; none: always). A volley
## that takes it hits x mult on the mutants that fit `target` (far, cold, sear, seam, plate, eureka, close,
## elite; none: everything it hits), x elite_mult again on elites and bosses, and takes the perks:
## free (no fuel), noheat, wide and reach (the cone and its reach, multiplied), stun (seconds, on the mutants
## that fit; half on a boss), slow and slow_s (the same, a slow).
static var T5FX_DEF := {
	"far": {"mult": 2.0, "reach": 1.25},
	"hot": {"when": "hot", "mult": 2.0, "stun": 0.3},
	"low": {"mult": 2.0, "free": 1.0},
	"swap": {"mult": 2.0, "noheat": 1.0},
	"cold": {"target": "cold", "mult": 2.0, "stun": 0.02},
	"sear": {"target": "sear", "mult": 2.0, "stun": 0.7},
	"seam": {"target": "seam", "mult": 3.0, "stun": 0.3},
	"plate": {"target": "plate", "mult": 2.0, "noheat": 1.0},
	"eureka": {"target": "eureka", "mult": 2.0, "noheat": 1.0},
	"mitt": {"target": "close", "mult": 2.0, "stun": 0.3},
	"prime": {"target": "elite", "mult": 2.0},
	"round": {"when": "round", "mult": 2.0, "noheat": 1.0},
	"frenzy": {"when": "streak", "mult": 2.0, "noheat": 1.0},      # LAB (archetypes): no shipped set carries it
	"frenzy2": {"when": "streak", "mult": 2.0},                    # LAB: the same without the heat perk
}
const T5FX_NAMES := {"far": "Long Shot", "hot": "Blowoff", "low": "Second Helping", "swap": "Fresh Tank",
	"cold": "Cold Snap", "sear": "Sear", "seam": "Seam", "plate": "Heaped Plate", "eureka": "Eureka", "mitt": "Hot Handle",
	"prime": "Prime Cut", "round": "One More Round", "frenzy": "Feeding Time", "frenzy2": "Feeding Time"}
## v0.9.34: every exotic adds this to its fuel's stacks, outside the cap.
static var EXO_BONUS := 0.0          # v0.9.41: gone: an exotic is its rule (it was +100% to its fuel's stacks)
## v0.9.34: Feeding Frenzy's kill streak holds this long without a kill, then drains this many a second.
## v0.9.88 (Follow-up Survey D2): 6 s, from 2. The keystone was worth a level LESS than the Bloom nozzle it replaces
## (41.3 against 42.3 on its three builds, six seeds); with Bloom's own lines under it and the longer hold: 45.1.
static var STREAK_HOLD := 6.0
static var STREAK_DECAY := 4.0
## v0.9.34: a greater roll: one affix of a salvaged part at GREAT_MULT of its top roll (GREAT_CHANCE of parts
## with an affix; never crafted, never on a keystone or an exotic). T5 salvage: T5_DROP_CHANCE of a crate's
## parts from threat T5_DROP_THREAT.
static var GREAT_MULT := 1.5
static var GREAT_CHANCE := 0.05
static var T5_DROP_CHANCE := 0.10
static var T5_DROP_THREAT := 24
## v0.9.41: a finished build is five set pieces, one keystone and one exotic. A set's T5 effect is
## its five-piece bonus: worn with SET_FIVE pieces, each T5 piece among the five best adds its chance x
## SET_FIVE_SCALE (1.2: five T5 pieces give what six gave). 0 = the old rule (a chance for every T5 piece).
static var SET_FIVE := 5
static var SET_FIVE_SCALE := 1.2
## v0.9.41: every affix on a part counts for this much of its roll (the build-power split: affixes a quarter).
static var AFFIX_SCALE := 0.86
## v0.9.41: how many exotics a build may wear.
static var EXOTIC_MAX := 1
const FLARE_SETS := ["grease", "deep_fryer"]
static var FLARE_T5 := 0.055
static var FLARE_LOW := 0.0
static var FLARE_MULT := 2.0
static var FLARE_RANGE := 220.0
static var FLARE_REFUND := 1.0
## v0.9.9: Flashpoint lands a stack's whole burn at once, at this many times its total.
static var FLASHPOINT_MULT := 1.4           # v0.9.24: was 1.8
## v0.9.9: the conditional stack damage affixes (Searing, Far-Reaching, Headhunting, Point-Blank) add to
## the same sum as Potent and the other stack damage when true (so a set's +200% dilutes them too); when
## false they multiply on top of it (the lab measured that at more than Potent's worth: true ships).
static var COND_AFFIX_POOLED := true
const HEAT_WARN := 0.8                  # 80%: warning + flow penalty
const HEAT_WARN_FLOW := 0.7
const OVERHEAT_ARMOR_INTERVAL := 1.0    # at 100%: 1 temp HP per second while firing
const OVERHEAT_CORE_INTERVAL := 1.5     # no armor left: 1 core HP per 1.5 s

# ======================================================================= armour
const ARMOR_REGEN_DELAY := 2.0

# ======================================================================= run / extraction
const EXTRACTION_TIME := 30.0
## v0.9.25 (the fight): the run's shape
const WARMUP_MEAT := 2.0                # a dial start's first THREAT_INTERVAL: kills pay this much meat
const HOT_WINDOW := 10.0                # the last seconds before the truck: the horn calls a dense wave and kills pay HOT_MEAT
const HOT_MEAT := 3.0
const HOT_WAVE_MULT := 3.0              # the horn's wave, as a multiple of a wave
const MUTATOR_PICK_FROM := 10           # the Map offers a mutator a run from this best threat at the place
const MUTATOR_PICK_BONUS := 0.25        # +25% drops and meat for taking one
const WAVE_WARN := 3.0                  # v0.9.25: the HUD announces the next wave's make-up this many seconds ahead
const THREAT_INTERVAL := 30.0
const SPEED_GROWTH_PER_THREAT := 0.02
const SPEED_GROWTH_CAP := 1.6
# ======================================================================= v0.9.63: THE WAVES
## The whole of how many mutants come, in five settings (they are on the BALANCE menu). Mutants
## come in waves with a lull between: WAVES_PER_MIN waves a minute, each WAVE_START mutants at
## threat 0 and one more every WAVE_GROW_EVERY threat levels up to WAVE_CAP. A fight never has
## more than ALIVE_CAP ordinary mutants alive (a wave waits for room). From there on a run gets
## harder because each mutant is tougher: + TOUGH_PER_THREAT of its pools a threat level for the first
## TOUGH_LEVELS levels, on top of each place's own growth. Mutants that reach the truck wait
## there (they can still be burnt) and bite one at a time: a heart every BITE_EVERY seconds at
## the very most, bosses included.
static var WAVES_PER_MIN := 10.0        # a wave every 6 s
static var WAVE_START := 1              # mutants in a wave at threat 0
static var WAVE_CAP := 4                # the most that arrive together
static var TOUGH_PER_THREAT := 0.18     # each threat level adds this much of a mutant's toughness (see TOUGH_LEVELS)
static var BITE_EVERY := 1.5            # seconds, at least, between hearts lost
static var INCOME_FIT := 1.1            # the lab's correction to loot_weight (measured against v0.9.62 with the test bot)
const WAVE_GROW_EVERY := 2.0            # threat levels for a wave to grow by one mutant
const ALIVE_CAP := 20                   # ordinary mutants alive at once
const TOUGH_LEVELS := 12.0              # TOUGH_PER_THREAT stops adding here (the old crowd stopped growing here too)
const BITE_WINDUP := 0.5                # a mutant stands at the truck this long before its first bite
const HORN_WAVE := 8                    # the horn's wave: twice the cap, all at once
const ELITE_SHARE_MAX := 0.4            # at most this share of a wave's mutants are elites (the rest of their loot rides on the ones that are)
const MAX_ENEMIES := 240                # (a safety stop for summons and splits; waves stop at ALIVE_CAP)
const ROSTER_LEAN_THREAT_SHIFT := 2     # a destination's favoured mutants show up 2 levels early

# ======================================================================= meat
const MEAT_DROP_CHANCE := 0.45
static var MEAT_VALUE_PER_THREAT := 0.45
## v0.9.10: the Mystery Meat Farm (the yard's eighth plot, bought any time) grows MEAT_FARM_CUTS raw cuts
## every MEAT_FARM_MINUTES (both on the BALANCE menu), a random mix of every cut at threat 0's value, offline too.
static var MEAT_FARM_CUTS := 100
static var MEAT_FARM_MINUTES := 5.0
const MEAT_FARM_COST := {"cash": 500}
## v0.9.10 (the economy defaults): every cut is worth a tenth of its WorldDB base (with the counter
## 25 times as fast, so meat pays 2.5 times as much a second while the counter is what holds it back)
static var MEAT_VALUE_BASE := 0.3        # v0.9.13 went back to 1.0 from 0.1; v0.9.14: 0.3 (1.0 with the x25 counter earned 3-4 times v0.7.12's pace)
## v0.9.14: what MEAT_VALUE_BASE was at each ECON_VER (meat in a save is rescaled to today's on load)
const ECON_PRICE := {0: 1.0, 1: 0.1, 2: 1.0, 3: 0.3}
## v0.9.14: favor re-rolls at the Refine tab: FAVOR_REROLL_BASE x (1 + tier) of the parked faction's favor for an
## affix, twice that for the behavior (a T4 affix: 500; a T4 mutation: 1,000).
const FAVOR_REROLL_BASE := 100
const RAW_DECAY_PER_HOUR := 0.10
const RAW_FLOOR := 0.2
const FREEZER_DECAY_MULT := 0.5         # v0.9.27: each of the Pantry's first PANTRY_CHILL_LEVELS halves spoilage (the Freezer folded in)
const PANTRY_CHILL_LEVELS := 5
const SHOGGOTH_MULT := 0.05
const OVERCOOKED_MULT := 0.6
const COOK_TIME := 90.0                 # seconds of survival to finish a full smoker
static var SMOKER_IDLE_RATE := 0.5     # v0.6.6: between runs the smoker smokes at this share of the in-run speed (0 = off, as before)
const SMOKER_BASE := 40
const SMOKER_PER_LEVEL := 40

# ======================================================================= kitchen
const BATCH_PORTIONS := 60
const BREW_TIME := 180.0                # real seconds
const TASTE_CAP := 5
const KITCHEN_DIAL_MAX := 3            # v0.9.27: the dials reach kitchen/2 further, to this (the taste buildings folded in)
const KITCHEN_CAP_LEVELS := 2          # v0.9.27: kitchen levels past its max raise the taste cap, to this many (Flavor Overdrive folded in)
const TASTES := ["spicy", "sweet", "savory"]

# ======================================================================= market
## v0.9.26 (the meat, D1): fit is three bands a player can read. A sauce within FIT_RIGHT_DIST of the
## faction's wanted taste is RIGHT, within FIT_NEAR_DIST is NEAR, else WRONG. Fatigue and fads are gone.
const FIT_RIGHT := 1.4
const FIT_NEAR := 1.0
const FIT_WRONG := 0.7
const FIT_RIGHT_DIST := 1.5
const FIT_NEAR_DIST := 3.5
const FIT_BEST := FIT_RIGHT             # (the old names, for the screens that compare against them)
const FIT_WORST := FIT_WRONG
const FAVORED_CUT_MULT := 1.25
const NEUTRAL_FIT := 0.9                # the neutral Outskirts market
const FATIGUE_PER_CUT := 0.01
const FATIGUE_MAX := 0.3
const FATIGUE_RECOVERY_PER_HOUR := 0.2
const FAD_PERIOD := 4.0 * 3600.0
const FAD_DURATION := 12.0 * 3600.0
const FAD_SHIFT := 2
const SELL_INTERVAL := 0.4              # seconds per cut at counter level 0 (v0.9.10: 25 times as fast; was 10)
const COUNTER_SPEED_PER_LEVEL := 0.5     # (unused since v0.9.16: the counter's levels raise the price)
const COUNTER_PRICE_PER_LEVEL := 0.05    # v0.9.16: +5% on every cut sold, a level (the x25 counter was never the limit: the pots are)
const REP_LEVELS := [20.0, 60.0, 150.0, 400.0]
const REP_PER_GOOD_CUT := 2.0           # x (fit - 1.0), only when fit > 1
## v0.7.7: reputation from fighting. Extracting from a faction's destination earns it REP_PER_KILL
## for every mutant killed there (an ordinary mutant counts its loot weight, 1 / wave_share; an elite
## REP_ELITE_KILLS); a crew trip there earns CREW_REP_SHARE of the same.
static var REP_PER_KILL := 0.03
## v0.9.28 (E2): a kill on a faction's turf costs its rival this share of the reputation it earned
## (the rival keeps its level: it never drops below the level's threshold), and a faction at level 4
## sells its rival's exotic blueprints for RIVAL_EXOTIC_MULT x the favor.
static var RIVAL_REP_SHARE := 0.34
const RIVAL_EXOTIC_MULT := 2.0
const RIVAL_EXOTIC_LEVEL := 4
static var REP_ELITE_KILLS := 3.0
static var CREW_REP_SHARE := 0.5

# ======================================================================= materials / storage
static var MAT_DROP_CHANCE := 0.30
const MAT_DEATH_LOSS_BASE := 0.10
const MAT_DEATH_LOSS_PER_THREAT := 0.05
const MAT_DEATH_LOSS_MAX := 0.75
const MAT_CAP_BASE := 150
const MAT_CAP_PER_SHED := 150
const ING_CAP_BASE := 20
const ING_CAP_PER_PANTRY := 20
const VAT_PER_LEVEL_PER_HOUR := 6.0
# v0.8.2: storage caps apply to everything coming home; the second band of the Shed, Pantry and vats
const MAT_CAP_PER_SHED_BAND := 600
const ING_CAP_PER_PANTRY_BAND := 50
const VAT_PER_BAND_LEVEL := 18.0
static var OVERFLOW_MAT_PRICE := 0.25          # Sprinkles for each unit of material storage turns away
static var OVERFLOW_ING_PRICE := 1.0           # ...and each ingredient
const INGREDIENT_DROP_CHANCE := 0.12

# ======================================================================= loot / elites / sets
## v0.9.89: no part drops (v0.9.88), so the salvage chances are gone. This one is what a part made for a test or
## a dev tool rolls its quality by (GameState.random_salvage and its kin).
static var SALVAGE_QUALITY_PER_THREAT := 0.2
## v0.4: elite Chemicals taper off past this threat, x GEAR_TAPER_PER_LEVEL per level, because kills per minute
## explode at the top end (it tapered salvage crates, set pieces and keystones too, while those dropped).
## Materials, meat and ingredients are not tapered.
static var GEAR_TAPER_FROM := 6.0
static var GEAR_TAPER_PER_LEVEL := 0.88
const SCRAP_MAT_REFUND := 0.5           # scrapping a part returns half its crafting materials (x quality)...
const SCRAP_METAL_BASE := 1             # ...plus Scrap Metal: 1 + 2 per tier. Never Energy Sprinkles.
const SCRAP_METAL_PER_TIER := 2
static var ELITE_CHANCE_BASE := 0.01
static var ELITE_CHANCE_PER_THREAT := 0.002
static var ELITE_POOL_MULT := 3.0
# v0.9.3: map bosses (BossDB). v0.9.18: a boss comes on a beat: at every threat level a run reaches
# that is a multiple of BOSS_EVERY (from BOSS_FROM up), with a warning line BOSS_WARN s before, one
# at a time (a boss still alive at the next beat holds it until it dies). The BALANCE menu's "bosses"
# knob scales the beat (x2 = every BOSS_EVERY / 2 levels; 0 = none). Its pools are BOSS_POOL_MULT
# times an elite's of the map (all pools together), shared out by the map's theme. It drops Flux
# like a contract: 1 + threat / 10 (v0.9.18).
static var BOSS_FROM := 4.0
static var BOSS_EVERY := 5
static var BOSS_WARN := 10.0
static var BOSS_POOL_MULT := 14.0
## v0.9.88 (Balance Survey A1): a boss is the same size whatever mutant it is drawn as: the middle (geometric mean)
## of what the place's mutants would make at that threat, by how often each comes. Before, its pools followed the
## mutant: a boss drawn as a Behemoth started with 21 times a Creeper's, and at an Armor place at threat 25 with
## 157 times; over six seeds the first boss had from 366 thousand to 81 million pools. 0 = that old rule (the lab's
## "before").
static var BOSS_EVEN := 1
## v0.9.88 (A2): a mutator lands at most this many times a run; when every one has, none lands (0 = no limit, the
## old rule: Armored Season's fourth landing made armor at an Armor place 190 times itself by threat 40).
static var MUTATOR_MAX := 3
## v0.9.88 (Follow-up Survey M4): the stacks a mutation lands (Backfire's blast, Toxic's cloud) hit as hard as
## the stacks the gun fires at that moment. They were bare stacks: the tank's own damage with none of the
## kit's bonuses, so on a finished kit one was worth a small part of a fired stack. 0: bare (the lab's "before").
static var LANDED_FULL := 1
## v0.9.88 (Follow-up Survey M5): a kill is a kill. A mutant killed by a Flashpoint volley has no fuel on it,
## so Toxic, Volatile and Overkill did nothing on Flashpoint builds. With this on they take the flash's tank
## for the killer's. 0: as before (the lab's "before").
static var FLASH_KILLS := 1
## v0.9.88 (Recipe Survey A3): Grease Fire's splash (a kill lands stacks nearby) goes off on a flash kill too.
static var FLASH_SPLASH := 1
const BOSS_SPEED_MULT := 0.55
const BOSS_SIZE := 1.9                  # sprite, height and radius
const BOSS_HIT := 1                     # v0.9.63: a boss bites like any mutant: a heart a turn on the one bite clock (it was 3 every 2.5 s)
const BOSS_MATERIALS := 4               # exotic material: 4, +1 every 4 threat levels
# v0.9.4: FUEL REACTIONS (RunReactions). A stack of one fuel landing on a mutant burning with
# another sets off the burning fuel's reaction, when the landing fuel isn't the last one that landed
# there. REACT_CD: the least time between two of the same reaction on one mutant. The numbers below
# are each reaction's strength (the lab tunes them; TUNE_REACTIONS scales them all, 0 = off).
static var REACT_CD := 0.5
static var SPATTER_SHARE := 0.3         # Lard: this share of its stacks jumps to the nearest mutant
static var SPATTER_REACH := 150.0
static var SPATTER_CD := 2.0            # ...at most this often on one mutant (lab: 0.5 let it nearly double Lard)
static var BREACH_SECONDS := 4.0        # Thermite: for this long other fuels ignore their armor weakness...
static var BREACH_MULT := 1.0           # ...hitting armor at least this hard
static var JOLT_STUN := 0.5             # Ion: a stun this long (half on a boss)...
static var JOLT_CD := 3.0               # ...at most this often
static var BURNOFF_TIME := 0.5          # Napalm: its stacks' time left x this...
static var BURNOFF_DMG := 2.4           # ...and their damage x this (1.2x the total, twice as fast)
static var FLASHOVER_MULT := 1.75       # Hooch: everything its stacks had left, x this, at once
static var FALLOUT_SECONDS := 6.0       # Rad: the arriving fuel's stacks age like Rad Syrup's this long
static var HOT_OIL_BONUS := 0.5         # Fryer: other fuels +50% against health...
static var HOT_OIL_SECONDS := 4.0       # ...this long
static var SHOCK_SHARE := 0.2           # Thermite + Ion: this share of the shields and armor left, at once...
static var SHOCK_CD := 4.0              # ...at most this often...
static var SHOCK_CAP := 4.0             # ...and at most this x the Thermite and Ion stacks' damage left there (0 = no cap)
static var INFERNO_SHARE := 0.5         # Napalm + Hooch: a flashover throws this share of the Napalm...
static var INFERNO_TARGETS := 3         # ...onto this many mutants nearby
static var TAR_SLOW := 0.3              # Lard + Napalm: slowed this much...
static var TAR_SECONDS := 3.0           # ...this long, and every burn on it lasts...
static var TAR_EXTEND := 0.5            # ...this much longer
static var ARC_SHARE := 0.5             # Ion + Rad: a jolt carries this share of the Rad stacks...
static var ARC_REACH := 170.0           # ...to the nearest mutant this close
static var MUTANT_POOL_MULT := 0.4             # every mutant pool (v0.3: offsets the nozzle and behavior nerfs so a starter rig reaches threat 5-6 again)
const BEHAVIOR_CHANCE := 0.3            # chance a part rolls a behavior (each behavior's min_quality gates it; built-ins need Mutated+)
const RARE_SET_CHANCE := 0.05           # (a set piece made for a test or a dev tool: from a rare set this often...
const HOME_SET_CHANCE := 0.70           # ...from the place's own set this often, else any common set. Nothing drops one.)
const SHARDS_PER_BREAKDOWN := 10
static var SHARD_TAPER := 0.75                 # v0.8.2: set pieces break down for x(1 - 0.75 x the share of set blueprints you own)
const SET_BLUEPRINT_COST := 30

# (v0.9.11: the destination heat dial is gone)

# ======================================================================= cats
const CAT_INTERVAL := 20.0
const CATNIP_SPEED_PER_LEVEL := 0.25
const CAT_QUEUE_BASE := 10
const CAT_QUEUE_PER_LEVEL := 5
const LURE_WEIGHT := 3.0
const CAT_CASH_BASE := 2.0
const CAT_CASH_PER_BEST_THREAT := 0.5
const CAT_EXO_MIN := 1                  # v0.9.7: an exotic-material reward is 1-3 of a random one (before the threat and the coat's multiplier)
const CAT_EXO_MAX := 3
# v0.9.50: the rewards, from scratch
const FIVE_MACHINE_RATES := [0.5, 0.75, 1.0]     # the machine's high fives per cat that arrives, by level
const CAT_SHARE := 0.03                # a common cat pays this share of what a run brings (Sprinkles sold, materials banked)
const CAT_HAND := 1.5                  # a high five of your own pays this much more than the machine's
const CAT_RARE_PER_THREAT := 1.0 / 30.0   # rare coats: +100% weight every 30 best threat ...
const CAT_RARE_MAX := 3.0              # ... up to this many times
const CAT_BOOST_CAP := 5               # run boosts you can hold
const CAT_BOOST_MEAT := 0.20           # each MEAT boost: this much more value on the next run's raw meat
const CAT_BOOST_PLACE := 2             # v0.9.88: each MATERIAL boost: this many more of the place's material on the next run you bring home
const CAT_GOLD_CHANCE := 1.0 / 40.0    # a cat that arrives is golden this often
const CAT_GOLD_SECONDS := 60.0
const CAT_GOLD_MULT := 10.0
const CAT_SHELF := 3                   # cats the machine sets aside
const FIVE_MACHINE_RATE := 0.5          # v0.9.7: the High-Five Machine's high fives, per cat that arrives

# ======================================================================= v0.7.3: Shoggoth Remote Control
## The Shoggoth can drive the pig through a run (the balance lab's pilot, LabBot). Its fee: it
## eats REMOTE_TAX of the cuts of meat that drop while it's driving.
static var REMOTE_TAX := 0.2
static var REMOTE_AIM_RATE := 720.0     # degrees a second the pig turns at (no snapping)
static var REMOTE_HURT_HP := 5          # it starts the truck at this many HP or fewer
static var REMOTE_BOSS_MARGIN := 14.0   # it judges a boss fight when the pig has the truck's time plus this left (v0.9.64: 16, it was 4: other mutants bite on the same clock before the boss arrives; v0.9.73: 14, with the rate it remembers; lab pilot0973)
## v0.9.73 (the Shoggoth after the balance passes, lab pilot0973): its truck calls.
##  - It remembers how fast this build burns a boss (in the kit's own terms: each pool over the best fuel it has for it)
##    and leaves a boss fight it would need more than REMOTE_BOSS_SAFETY of the pig's remaining time to win.
##  - With no boss on the field it leaves when the pig is REMOTE_CROWD_HEARTS hearts down from full (the crowd is winning).
##  - After a death it leaves REMOTE_DEATH_BACKOFF levels under where it died, for the next REMOTE_DEATH_RUNS runs there with that build (twice as many each time it dies there again).
static var REMOTE_BOSS_SAFETY := 0.6
static var REMOTE_CROWD_HEARTS := 3
static var REMOTE_DEATH_BACKOFF := 1.5
const REMOTE_DEATH_RUNS := 2
const REMOTE_DEATH_RUNS_MAX := 16       # v0.9.79: it doubles each time the pig dies there again, up to this
const REMOTE_MEMORY := 24               # builds it remembers
## v0.9.76: an 8-Ball run starts this many seconds of threat under where the build it wears stops (as the Shoggoth
## remembers it), so a run lasts about that long. It was your best there minus START_THREAT_GAP, whatever you wore:
## a session's runs began at threat 32 to 62, were bitten at 10 s and 274 of 296 were over inside 90 s.
## v0.9.84: at a place where no build has a mark yet, an 8-Ball run starts this far under the lowest threat the
## kit has lasted to anywhere else (it started no deeper than the truck's best there: from 0 at a new place,
## and three such runs in the v0.9.83 logs took 18 to 23 minutes each).
const EB_NEW_PLACE_UNDER := 10
## v0.9.86: IMPROVE AND SWAP and the score. Of two copies of a piece at the same level, the better is the one the
## kit holds this much more threat with; a piece behind in level goes on as it is when the kit holds this much more.
const SWAP_SCORE_SLACK := 0.1
const SCORE_CAL_STEP := 0.34          # v0.9.86: a forced mark moves a place's offset this share of the way to what it says
const SCORE_CAL_MAX := 15.0           # and the offset never passes this many levels
const SCORE_UNDER_FROM := 18.0        # v0.9.86: where the pig dies and where the Shoggoth is forced home part ways from here (bosses come from 20)
const SCORE_UNDER_FULL := 28.0        # and are ScoreFit.UNDER apart from here on (the weakest finished kit dies at 28)
static var EB_HOLD_SECS := 180.0
static var EB_HOLD_DEATH := 1.0         # a death marks the build as stopping this far under where it died
static var REMOTE_AUTO_MARGIN := 2.0    # AUTO starts the truck this many threat levels under what the kit holds

## v0.7.5: the chef cat (Production > Kitchen > CHEF) brews and sauces for this share of
## every meat sale (no fee up front).
static var CHEF_CUT := 0.06
const CHEF_RAW_KEEP_HOURS := 1.0         # v0.9.13: raw meat the chef keeps for the pots (hours of saucing); the rest feeds the Shoggoth
# (v0.9.16: the chef's contracts respect THE HANDS KEEP, GameState.keep_cash; CHEF_CONTRACT_RESERVE is gone)
## v0.7.7: the Magic 8-Ball's countdown in the Smokehouse before it starts a run, and how long it
## leaves the result screen up.
static var EIGHTBALL_DELAY := 8.0
## v0.8.4: the automation goals. GOAL_FAILS runs in a row that didn't move a goal pause it for
## GOAL_PAUSE seconds, or until the kit's power is up GOAL_RESUME_POWER; GOAL_DEATHS deaths in a row
## lower its threat by 1 (start and truck) until the kit's power is up the same way. With START
## THREAT on COMFORTABLE, runs start GOAL_START_UNDER levels under where the Shoggoth starts the truck.
static var GOAL_FAILS := 2
static var GOAL_DEATHS := 2
static var GOAL_PAUSE := 1200.0
static var GOAL_RESUME_POWER := 1.10
static var GOAL_START_UNDER := 5
## v0.8.4: the stash has no cap, but past this many parts the hub's lists slow down: a warning.
static var STASH_WARN := 500
## v0.7.12: the Overseer buys one Production upgrade every OVERSEER_EVERY seconds at most, the
## cheapest first, keeping its reserve (a share of your Energy Sprinkles) untouched.
static var OVERSEER_EVERY := 4.0
## v0.9.98: the High-Five Machine works this many hours of the time you were away, no more (39 hours away paid
## 32,870 high fives and ◆20.3 million; the cats that come after wait in line). The smoker, the stills and the
## crew are not capped.
static var AWAY_FIVE_HOURS := 8.0
const OVERSEER_RESERVES := [0.0, 0.25, 0.5, 0.75]
const KEEP_AMOUNTS := [0, 1000, 5000, 25000, 100000, 500000]      # v0.9.24: THE HANDS KEEP, an amount (v0.8.4: a share)
const KEEP_DEFAULT := 5000
static var EIGHTBALL_RESULT_WAIT := 6.0

# ======================================================================= v0.7.0: the cat crew
## Up to CREW_MAX cats hired off the counter fight on their own, with the parts you give them,
## on timed expeditions that run in real time (offline too).
static var CREW_MAX := 3
static var CREW_HIRE_COSTS := [300, 2000, 8000]   # Energy Sprinkles for the 1st, 2nd and 3rd hire
static var CREW_TRIP_MINUTES := [15, 60, 240, 480]
## Kills a minute at an even fight, and how much of that a longer trip keeps up (they tire).
static var CREW_KILLS_PER_MIN := 12.0
static var CREW_TRIP_PACE := [1.0, 0.85, 0.65, 0.5]
## A cat's kit holds the threat where log(toughness) = SLOPE x log(power) + ICPT. Power is the
## kit's peak DPS x fire time^DUTY x fuel supply^FUEL x fuel mix^MIX x reach^REACH (see
## GameState.kit_power), fitted on the balance lab: the v0.6.10 ladder kits plus each of S1, S3
## and S4m with one slot back to a starter part (29 kits, 0.4 threat levels rms, 1.2 at worst).
static var CREW_HOLD_SLOPE := 0.65
static var CREW_HOLD_ICPT := -0.12
## v0.9.29 (F1): cats wear no parts. A cat holds CREW_HOLD_BASE + CREW_HOLD_PER_LEVEL x the Crew Training
## building's level (WorldDB.UPGRADES "crew"), plus its trait (WorldDB.CREW_TRAITS): level 10 holds 34 (v0.9.88: 3 a level, it was 2 and 24),
## about what a full T4 kit held in the lab.
static var CREW_HOLD_BASE := 4.0
static var CREW_HOLD_PER_LEVEL := 3.0
static var CREW_EXP_DUTY := 1.13         # share of the time it can fire before the heat stops it
static var CREW_EXP_FUEL := 1.87         # fuel a minute (tank capacity + regen) against the flow, at most 1
static var CREW_EXP_MIX := 1.13          # the best fuel against health, shields and armor, against the first tank's
static var CREW_EXP_REACH := 1.49        # range / CREW_REACH_REF
static var CREW_REACH_REF := 500.0
static var CREW_FUEL_WINDOW := 60.0
## Odds of a clean trip: a logistic in (holdable threat - chosen threat), clamped.
static var CREW_ODDS_STEEP := 1.1
static var CREW_ODDS_MIN := 0.03
static var CREW_ODDS_MAX := 0.97
## Kill pace by margin (holdable - chosen): an easy fight goes faster, a hard one slower.
static var CREW_PACE_BASE := 0.75
static var CREW_PACE_PER_MARGIN := 0.125
static var CREW_PACE_MIN := 0.5
static var CREW_PACE_MAX := 1.5
## A trip that goes wrong: the cat limps home early with 20-60% of the haul and rests a while.
## Its parts always come back.
static var CREW_FAIL_HAUL_MIN := 0.2
static var CREW_FAIL_HAUL_MAX := 0.6
static var CREW_REST_FRAC := 0.25
static var CREW_REST_MIN := 600.0

# ======================================================================= arena layout (screen px)
# v0.8.7: the pig fights from the MEAT truck's roof with his tanks in a rack behind him; the whole
# fight moved 60 px right to fit them on screen (the same distances: spawn, target and pig alike)
# v0.9.28 (E1): one rule a theme, in the run
const RULE_PLATE_ARMOR := 1.5          # Plates: an armored mutant's armor x this
const RULE_PLATE_STUN := 1.2           # ...stunned this long when the plate burns off
const RULE_PLATE_SCRAP := 2.0          # ...and drops this much Scrap Metal (x its loot share)
const RULE_RAD_HEAT := 0.08            # Radiation: a popped shield adds this share of the heat cap
const RULE_FLOOD_SPREAD := 14.0        # Flood: a wave's lane is this wide (px either way; 50 elsewhere)
const RULE_FLOOD_EXTRA := 1            # ...and a pack has one mutant more
const RULE_FRONT_INSET := 30.0         # Two fronts: how far in from the field's top and bottom edges
const CAT_COMING := 3                  # v0.9.29 (F2): how many coats the counter shows coming
# v0.9.63: THE FIELD. Every distance in a fight (positions, ranges, speeds, radii) is in field
# units: the fight laid out on a 1280 x 720 field, as it always was. The field is drawn FIELD
# times bigger, so on the native 1920 x 1080 screen it fills the screen: a range of 451 reaches
# 677 px, a mutant walking 46 a second crosses 69 px. Sprites are not enlarged with it (they are
# drawn pixel for pixel). A smaller screen draws the field smaller so all of it still shows; a
# bigger one shows more of it.
const FIELD := 1.5
const NATIVE := Vector2(1920, 1080)
const NATIVE_MOST := Vector2(2560, 1440)   # the biggest screen that shows more field; a bigger one draws the field bigger
const PLAYER_POS := Vector2(210, 540)
const ENEMY_TARGET := Vector2(250, 540)
const SPAWN_X_BASE := 1410.0
## v0.9.56: where mutants appear, just past the right edge of what the fight shows (a wider screen shows
## more field, so they come from further off). The run sets it; everything else leaves it at the base.
static var SPAWN_X := 1410.0
const RUN_IN_SPEED := 700.0             # v0.9.57: px/s a mutant covers the ground between a wide screen's edge and SPAWN_X_BASE at
const ARENA_TOP := 460.0                # v0.9.63: the lanes are the bottom third of the screen (240 field units = 360 px at 1080; it was 400, 300 tall)
const ARENA_BOTTOM := 700.0
const AIM_MIN_DEG := -70.0
const AIM_MAX_DEG := 60.0
const KEYBOARD_AIM_SPEED := 110.0


# ======================================================================= v0.6 progression
## Highest gear tier you can craft or find, by threat: T2 from TIER_UNLOCK[2], and so on.
## Crafting goes by your best threat anywhere; salvage by the threat of the run.
static var TIER_UNLOCK := [0, 0, 6, 12, 16, 22]     # v0.9.28 (E3): T5 at 24, crafted only; v0.9.91 (C1): at 22, where the weaker builds sat for hours
const TOP_DROP_TIER := 4                              # (a part made for a test or a dev tool never rolls past T4: T5 is built)
## Every destination's per-level growth gets this added (one global difficulty slope).
static var GROWTH_BONUS := 0.0
## The difficulty curve: every mutant pool is multiplied, level by level, by the
## factor of the segment that level falls in: [[up to threat, factor per level], ...].
## Factors above 1 make that stretch of levels climb faster than the destination's
## growth alone, below 1 slower. [] = no curve (v0.5).
static var CURVE := [[11, 1.19], [99, 1.1]]
## Lab hook: per-destination growth overrides {"glow_crater": {"health": 1.15}}; the shipped values live in world_db.gd.
static var DEST_GROWTH := {}
## Lab hook (v0.6.4): per-destination salvage affix leans {"rust_flats": {"molten": 5.0}}
## replace that map's affix_lean in world_db.gd ({} for a map = no lean).
static var DEST_AFFIX_LEAN := {}
## Energy Sprinkle price multipliers: crafting parts, stills (levels, tanks,
## attachments, new stills, plot expansions) and Smokehouse upgrades.
## Best quality salvage and set pieces can drop at before the Infested levels (4 = Malevolent, i.e. no cap).
static var PRE_INFESTED_MAX_QUALITY := 3
## v0.9.70: the Workbench's second band. Levels 9 to 14 craft by this table: [Tuned, Mutated, Malevolent] percent
## (level 8, the old top, crafts 60 / 28.5 / 8.5 and 3 Scavenged). The last level is three Malevolent parts in four.
const BENCH_BAND := [[46.0, 40.0, 14.0], [34.0, 44.0, 22.0], [22.0, 46.0, 32.0], [10.0, 46.0, 44.0], [0.0, 42.0, 58.0], [0.0, 25.0, 75.0]]
## Extra quality levels per Infested level for salvage and set pieces (on top of the mutators' own bonus).
static var INFESTED_QUALITY_PER_LEVEL := 2.0
## Boiler Room 4-piece (Pressure Cooker): the window's length, its flow bonus and how often it can open.
static var COOKER_TIME := 3.0
static var COOKER_FLOW := 0.5
static var COOKER_CD := 45.0
## Share of the heat the window vents when it ends (1.0 = the gun goes cold).
static var COOKER_VENT := 1.0
static var GEAR_COST_MULT := 1.0
static var STILL_COST_MULT := 1.0
static var UPGRADE_COST_MULT := 1.0
## Energy Sprinkle price of a quality upgrade at the Workbench, times this.
static var QUALITY_UPGRADE_MULT := 1.0
## v0.6: the last step, Mutated to Malevolent, on its own (the farm's price).
static var MAL_UPGRADE_MULT := 0.4


# ======================================================================= v0.7.7: the BALANCE menu
## The knobs the in-game BALANCE menu sets (the Tuning autoload; saved in user://balance.cfg and
## written to the debug log). 1.0 = as shipped. The five wave settings (v0.9.63), GLUT_MINUTES and
## START_THREAT_GAP are on the menu too.
static var TUNE_TOUGH := 1.0            # every mutant pool
const CRAFT_COST_BASE := {"scrap": 5.0, "bits": 5.0, "chem": 5.0}
static var TUNE_ELITES := 1.0           # elite chance
static var TUNE_BOSSES := 1.0           # v0.9.3: how often bosses come
static var TUNE_BOSS_TOUGH := 1.0       # v0.9.3: boss pools
static var TUNE_REACTIONS := 1.0        # v0.9.4: every fuel reaction's strength (0 = no reactions)
## v0.9.9 (the lab): every reaction at 60% of its v0.9.4 strength (juggling fuels led every style); the
## BALANCE menu's reactions knob scales on top of it
static var REACT_POWER := 0.6
static var TUNE_SPEED := 1.0            # mutant walking speed
static var TUNE_REP := 1.0              # every reputation gain
## v0.9.24 (the parts): what a build's layers are worth. Set bonus stat lines and keystone benefit lines
## are multiplied by these (the lab's knobs; the mechanics behind a set or a keystone aren't).
static var SET_STAT_SCALE := 1.0
static var KEYSTONE_LINE_SCALE := 1.0
static var TUNE_SELL := 1.0             # the counter's speed
static var TUNE_PRICE := 1.0            # what a cut sells for
## Crafting and blueprint prices, per currency (cash = Energy Sprinkles).
static var CRAFT_COST_TUNE := {"cash": 1.0, "scrap": 1.0, "bits": 1.0, "chem": 1.0, "shards": 1.0, "mutagen": 1.0}
## v0.7.7: the market glut. Past GLUT_MINUTES of selling waiting on the counter, the crew sells
## fast enough to clear it in that time, at x (1 / speed-up) ^ GLUT_PRICE_EXP a cut.
static var GLUT_MINUTES := 10.0
static var GLUT_PRICE_EXP := 0.7
## v0.7.7: a destination's START THREAT dial reaches your best threat there minus this.
static var START_THREAT_GAP := 3            # v0.9.25: was 7; the first level of a dial start is a warm-up wave worth WARMUP_MEAT
## v0.7.8: the price of exotic blueprints in favor, times this (the BALANCE menu).
static var EXOTIC_FAVOR_TUNE := 1.0


static func tune_craft_cost(c: Dictionary) -> Dictionary:
	var out := {}
	for k in c:
		var v = c[k]
		var m := float(CRAFT_COST_TUNE.get(k, 1.0)) * float(CRAFT_COST_BASE.get(k, 1.0))
		out[k] = int(round(float(v) * m)) if (v is int or v is float) else v
	return out


## The BALANCE menu's toughness knob.
static func toughness() -> float:
	return TUNE_TOUGH


## v0.9.63: mutants in a wave at a threat.
static func wave_size(threat: float) -> int:
	return clampi(WAVE_START + int(floor(maxf(0.0, threat) / WAVE_GROW_EVERY)), 1, maxi(1, WAVE_CAP))


## Mutants a second the waves send at a threat.
static func wave_rate(threat: float) -> float:
	return maxf(0.5, WAVES_PER_MIN) / 60.0 * float(wave_size(threat))


## Pool multiplier for every mutant at a threat (v0.9.63: TOUGH_PER_THREAT a level).
static func wave_tough(threat: float) -> float:
	return 1.0 + TOUGH_PER_THREAT * clampf(threat, 0.0, TOUGH_LEVELS)


## The yardstick for income: mutants a second the game sent before v0.9.63's waves, counted as
## whole crowds (what each ordinary mutant's drops were measured against). Fixed numbers: it is
## a record of the old game, not a setting.
static func legacy_rate(threat: float) -> float:
	var p := minf(0.55, 0.05 * threat)
	var hi := float(mini(6, 2 + int(floor(threat / 3.0))))
	return ((1.0 - p) + p * (2.0 + hi) * 0.5) / maxf(0.22, 1.7 * pow(0.83, threat))


## What one ordinary mutant's drops and reputation count for: the old crowd's a second over
## today's, times INCOME_FIT (the lab's last correction), so a minute at a threat level pays
## what it did however few mutants come.
static func loot_weight(threat: float) -> float:
	return legacy_rate(threat) / wave_rate(threat) * INCOME_FIT


## Crew trips are worked out, not fought: they keep the numbers they had before v0.9.63 (the
## share of a whole crowd a crew kills: 40% at threat 0 down to 30% from threat 12).
static func crew_share(threat: float) -> float:
	return lerpf(0.8, 0.6, clampf(threat / 12.0, 0.0, 1.0)) * 0.5


static func curve_mult(threat: float) -> float:
	var m := 1.0
	var prev := 0.0
	for seg in CURVE:
		var top := float(seg[0])
		if threat <= prev:
			break
		m *= pow(float(seg[1]), minf(threat, top) - prev)
		prev = top
	return m


## Player-facing lines for the map panel. With a destination's health growth (v0.6.2)
## they give the combined rate, e.g. "THREAT 0-11: EXTRA x1.19 A LEVEL (HEALTH x1.39 IN ALL)";
## the v0.6 lines ("MUTANTS TOUGHEN 19% FASTER") read as if 19% were the whole rate.
static func curve_notes(health_growth := 0.0) -> Array:
	var out := []
	var prev := 0.0
	for seg in CURVE:
		var top := float(seg[0])
		var f := float(seg[1])
		var span := "THREAT %d-%d" % [int(prev), int(top)] if top < 90.0 else "PAST THREAT %d" % int(prev)
		if health_growth > 0.0 and absf(f - 1.0) > 0.001:
			out.append("%s: EXTRA x%.2f A LEVEL (HEALTH x%.2f IN ALL)" % [span, f, f * health_growth])
		elif f > 1.001:
			out.append("%s: MUTANTS TOUGHEN %d%% FASTER PER LEVEL" % [span, int(round((f - 1.0) * 100.0))])
		elif f < 0.999:
			out.append("%s: MUTANTS TOUGHEN %d%% SLOWER PER LEVEL" % [span, int(round((1.0 - f) * 100.0))])
		prev = top
	return out


static func tier_for_threat(threat: float) -> int:
	var t := 1
	for i in range(2, TIER_UNLOCK.size()):
		if threat >= float(TIER_UNLOCK[i]):
			t = i
	return t


## Cash part of a cost times m (materials unchanged).
static func scale_cash(cost: Dictionary, m: float) -> Dictionary:
	if is_equal_approx(m, 1.0) or not cost.has("cash"):
		return cost
	var out := cost.duplicate()
	out["cash"] = int(round(float(cost["cash"]) * m))
	return out


## The lab's override hook: {"GROWTH_BONUS": 0.03, "TIER_UNLOCK": [0, 0, 5, 11, 17], "EndgameDB.INFESTED_FROM": 21}.
static func apply_rules(rules: Dictionary) -> void:
	var bal: GDScript = load("res://scripts/data/balance.gd")
	var eg: GDScript = load("res://scripts/data/endgame_db.gd")
	for k in rules:
		var key := String(k)
		var target: GDScript = bal
		if key.begins_with("EndgameDB."):
			target = eg
			key = key.trim_prefix("EndgameDB.")
		elif key.begins_with("Balance."):
			key = key.trim_prefix("Balance.")
		var v = rules[k]
		var cur = target.get(key)
		if cur == null:              # v0.6.2: a misspelt or constant key used to be ignored silently
			push_warning("apply_rules: %s has no static var %s; ignored" % [target.resource_path.get_file(), key])
			continue
		if cur is int and v is float:
			v = int(v)
		target.set(key, v)


# ======================================================================= v0.8.2: sinks
## Tempering (Refine): Malevolent T4 and T5 parts, +1 to +10. Level n adds TEMPER_GAIN[n-1] to the part's
## primary stat, its lane lines and its affix rolls (a multiplier, x1.155 at +10). The cost of reaching
## level n: TEMPER_CASH x TEMPER_CASH_STEP^(n-1) Sprinkles, TEMPER_MAT x n of the slot's material,
## and TEMPER_MUTAGEN x TEMPER_MUTAGEN_STEP^(n-1) Mutagen.
## v0.9.24: Flux and Shards are out of tempering (the deep dive's C7: a +10 kit needed 105 Flux that careers
## never saw); the Sprinkles and Mutagen climb x1.5 a level instead, so the late game's money has a place to go.
const TEMPER_MAX := 10
const TEMPER_GAIN := [0.02, 0.019, 0.018, 0.017, 0.016, 0.015, 0.014, 0.013, 0.012, 0.011]
static var TEMPER_CASH := 12000
## v0.9.91 (Career Progression Survey D1): tempering is spread along the road. It opens with tier 2 and each tier
## holds two more levels; a level's Sprinkles are its own, by the tier band it belongs to (they were 12,000 x 1.5 a
## level, 1.36 million a part, all of it at the end).
static var TEMPER_TIER_CAP := [0, 0, 4, 6, 8, 10]
static var TEMPER_CASH_TABLE := [300, 400, 600, 800, 2000, 3000, 8000, 12000, 100000, 160000]
## v0.9.91 (D3): what a faction asks in favor for one of its place's material, and for one of its boss's trophies.
static var FAVOR_PLACE := 200
static var FAVOR_TROPHY := 1000
## v0.9.91 (B1's stronger option): the Overseer leaves the Sprinkles of MY BUILD's next step.
static var SAVE_NEXT_STEP := false
## ...when this many runs pay for it (of what a run has brought lately).
static var SAVE_STEP_RUNS := 3.0
## v0.9.91: MY BUILD's exotic (24,000 Sprinkles, and the hands spend nothing while they are saved) is worked for once
## every part of the build is at this tier, or as far as its tier is open. 0: as soon as a run can work for it.
static var EXOTIC_AFTER_TIER := 0
## v0.9.91 (A2): the Showroom opens at threat 6, or after this many runs (it was 12, with every other tab).
static var SHOWROOM_RUNS := 5
## v0.9.93: Harry Berries for the first time a build is ever finished (once a build, across trucks).
static var FINISH_BERRIES := 15
## v0.9.91 (A2): a tier 1 part's Sprinkles, times this.
static var TIER1_CASH_MULT := 0.6
## v0.9.91 (B6): a mutant with neither armor nor a shield dropped Bits every time. This share of the time it drops
## [Scrap, Chemicals] instead (Bits the rest). Under threat 5 almost nothing is armored or shielded: in the first two
## hours a test career took in 10 Chemicals and about 4,900 Bits.
static var PLAIN_DROP := [1.0 / 3.0, 1.0 / 3.0]
static var TEMPER_CASH_STEP := 1.5
static var TEMPER_MAT := 60
static var TEMPER_MUTAGEN := 2
static var TEMPER_MUTAGEN_STEP := 1.5

## Faction contracts: every open faction at reputation 1+ offers one at a time; a new one comes
## CONTRACT_MINUTES after you deliver the last (v0.9.12: 5 minutes, was 4 hours; a BALANCE knob).
## Sizes grow with your best threat T (up to 30).
static var CONTRACT_MINUTES := 5.0
const CONTRACT_CUTS_BASE := 30
const CONTRACT_CUTS_PER_THREAT := 4
const CONTRACT_ING_BASE := 10
const CONTRACT_ING_PER_THREAT := 2
const CONTRACT_CASH := 200.0                   # x T^1.5
const CONTRACT_REP_BASE := 20.0
const CONTRACT_REP_PER_THREAT := 2.0
const CONTRACT_SKIP_FAVOR := 20                # a fresh offer now, for this much of that faction's favor

## Feasts: cuts, two ingredients and Sprinkles, growing with your best threat T.
const FEAST_CUTS_BASE := 20
const FEAST_CUTS_PER_THREAT := 2
const FEAST_ING_BASE := 5
const FEAST_ING_PER_THREAT := 0.5
const FEAST_CASH := 50.0                       # x T^1.5

