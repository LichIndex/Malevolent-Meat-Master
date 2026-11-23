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
	# --- v0.4: archetype lanes ---
	"spool_max": {"label": "Spool-up", "desc": "Flow climbs from spool_min to this multiplier over spool_seconds of held fire; resets when you let go or swap."},
	"spool_min": {"label": "Spool-up start", "desc": "Flow multiplier when you start firing.", "needs": "spool_max"},
	"spool_seconds": {"label": "Spool-up time", "desc": "Seconds of held fire to reach full spool.", "needs": "spool_max"},
	"accum_bonus": {"label": "Stored pressure", "desc": "Extra flow (1 = +100%) stored while idle and spent in the first seconds of a burst."},
	"accum_seconds": {"label": "Stored pressure time", "desc": "How long a full store lasts once you fire.", "needs": "accum_bonus"},
	"fire_regen": {"label": "Regen while firing", "desc": "The active tank refills while firing, at this share of its idle regen."},
	"free_unit": {"label": "Free units", "desc": "Chance (0-1) that a fired unit costs no fuel."},
	"swap_bonus": {"label": "Swap rush", "desc": "Extra stack damage for a moment after a tank swap."},
	"swap_bonus_seconds": {"label": "Swap rush time", "desc": "Seconds the swap rush lasts.", "needs": "swap_bonus"},
	"primer_units": {"label": "Primer", "desc": "The first this-many units from a full tank deal primer_bonus extra stack damage."},
	"primer_bonus": {"label": "Primer bonus", "desc": "Extra stack damage of primed units.", "needs": "primer_units"},
	"stoker": {"label": "Stoker", "desc": "Each stack on a mutant past its 10th adds this much to all its stacks."},
	"stoker_cap": {"label": "Stoker cap", "desc": "The most the stoker bonus can reach.", "needs": "stoker"},
	"vent_radius": {"label": "Heat vent", "desc": "Letting go above vent_threshold heat vents it, burning everything within this radius (1 stack per 10 heat)."},
	"vent_threshold": {"label": "Vent threshold", "desc": "Share of the heat cap needed to vent.", "needs": "vent_radius"},
	"near_pct": {"label": "Close-range bonus", "desc": "Extra stack damage on mutants within near_range of the muzzle."},
	"near_range": {"label": "Close range", "desc": "Distance in pixels that counts as close.", "needs": "near_pct"},
	"cool_delay": {"label": "Cooling delay", "desc": "Seconds after you stop firing before cooling starts (default 0.5)."},
	"pool_floor": {"label": "All-rounder", "desc": "The tank's fuel deals at least this multiplier against health, shields and armor."},
	# --- v0.4: keystones ---
	"gatling": {"label": "Gatling Drum", "desc": "Every unit fires from all mounted tanks at once, draining them together; every tank refills like an idle one."},
	"flashpoint": {"label": "Flashpoint", "desc": "A stack's whole burn damage lands the instant it is applied; nothing lingers."},
	"fever": {"label": "Fever", "desc": "Extra stack damage per point of heat share (0.5 = +1% per 2% heat)."},
	"kill_refill": {"label": "Kill refill", "desc": "Units refilled for every kill this fuel makes."},
	"unit_cost": {"label": "Unit cost", "desc": "Fuel spent per unit fired (default 1)."},
	# --- v0.4: set bonuses ---
	"kill_cuts": {"label": "Extra cuts", "desc": "Kills by this fuel drop this much more raw meat (0.25 = +25%)."},
	"battered": {"label": "Battered", "desc": "Mutants within battered_range take this much more per stack on them, up to battered_cap."},
	"battered_cap": {"label": "Battered cap", "desc": "The most the battered bonus can reach.", "needs": "battered"},
	"battered_range": {"label": "Battered range", "desc": "Distance from the muzzle where battered works.", "needs": "battered"},
	"hit_vent": {"label": "Hit vent", "desc": "Each hit the pig takes vents this much heat as a burst around the pig."},
	"burning_man": {"label": "Burning Man", "desc": "With this many mutants close by, flow +30% and the pig takes 30% less damage."},
	"age_speed": {"label": "Faster aging", "desc": "Aging fuels (Rad Syrup) age this much faster."},
	"elite_bonus": {"label": "Elite bonus", "desc": "Elites take this much more from this fuel."},
	"critical_mass": {"label": "Critical Mass", "desc": "A mutant carrying this many of this fuel's stacks takes +50% from every burn."},
	"far_bonus": {"label": "Long-range bonus", "desc": "Extra stack damage on mutants beyond the long-range line (450 pixels)."},
	# v0.9.34
	"fan_bonus": {"label": "Fan bonus", "desc": "A plain bonus on every stack, outside the stack damage cap (1 = +100%)."},
	"flash_bonus": {"label": "Flash bonus", "desc": "A plain bonus on every stack, outside the stack damage cap (1 = +100%)."},
	"flash_close": {"label": "Flashpoint, close", "desc": "Flashpoint lands this much harder again on anything close (1.8 = x2.8)."},
	"gatling_mult": {"label": "Gatling stacks", "desc": "Every stack a Gatling Drum lays lands at this size."},
	"streak_per": {"label": "Kill streak", "desc": "Every kill adds this to all your stacks (an elite counts five); the streak drains after 2 s without a kill."},
	"streak_cap": {"label": "Kill streak cap", "desc": "The most a kill streak adds.", "needs": "streak_per"},
	"pierce": {"label": "Can Opener", "desc": "Every pool (shield, armor, health) takes the fuel's best multiplier, times this."},
	"deadeye": {"label": "Deadeye", "desc": "The first unit to hit an elite each second applies this many stacks."},
	"hot_bonus": {"label": "Running hot", "desc": "Extra stack damage while above 50% heat."},
	"pressure_cooker": {"label": "Pressure Cooker", "desc": "Reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents to 0 (once per 45 s)."},
	"leftovers": {"label": "Leftovers", "desc": "An empty tank of this fuel refills this share at once (once every 20 s)."},
	"outside_bonus": {"label": "Slow cooking", "desc": "Stacks on mutants outside the cone deal this much more."},
	"simmer": {"label": "Simmer", "desc": "Every 10th unit applies 2 stacks."},
	"swap_mix": {"label": "Cocktail", "desc": "Swapping to a different fuel gives this much extra stack damage for 4 s, once per distinct fuel (up to 3)."},
	"molotov": {"label": "Molotov Mix", "desc": "Each swap leaves a 120 px pool of the last fuel, burning 1 stack per tick for 2 s."},
	"quick_draw": {"label": "Quick Draw", "desc": "A swap within 1 s of the last costs no swap time and refunds 10 units to the tank you left."},
	"swap_flow": {"label": "Swap surge", "desc": "Swapping to this fuel fires this much extra flow for 2 s."},
	"still_hot": {"label": "Still Hot", "desc": "Units of this fuel also apply a stack of the fuel fired before it."},
	"inactive_regen": {"label": "Rack regen", "desc": "Inactive tanks refill this much faster."},
	# --- v0.9.9: itemization ---
	"fixated": {"label": "Fixated", "desc": "Each second you fire the same fuel adds this much stack damage (up to fixated_cap); a swap to another fuel resets it, and it drains 2% a second while you aren't firing."},
	"fixated_cap": {"label": "Fixated cap", "desc": "The most Fixated can reach.", "needs": "fixated"},
	"fixated_set": {"label": "One-fuel focus", "desc": "Fixated without the behavior, at this much a second; with the behavior too, it builds 50% faster."},
	"anvil": {"label": "Anvil", "desc": "At full focus, every 10th unit applies this many stacks."},
	"pent_up": {"label": "Pent-Up", "desc": "Each second you aren't firing (with mutants about) charges this much stack damage, up to pent_cap, spent over your next 30 units."},
	"pent_cap": {"label": "Pent-Up cap", "desc": "The most the charge can hold.", "needs": "pent_up"},
	"pent_set": {"label": "Cold start", "desc": "Pent-Up without the behavior, at this much a second; with the behavior too, it charges twice as fast."},
	"cloud_boss": {"label": "Cloud on the boss", "desc": "With a boss on the field a kill's cloud also forms on the boss (1: yes).", "needs": "cloud_stacks"},
	"explode_big": {"label": "Blast on the big ones", "desc": "An elite or boss in the blast also takes this share of its own full health.", "needs": "explode_pct"},
	"chill_bite": {"label": "Chilled bite", "desc": "A chilled elite or boss bites this much slower.", "needs": "chill"},
	"pent_boss": {"label": "Pent-Up on a boss", "desc": "With a boss on the field the charge lasts this many times as long.", "needs": "pent_up"},
	"backfire": {"label": "Backfire", "desc": "Letting go of the trigger at 70% heat or hotter blasts this many stacks onto every mutant in the flame's cone (once every 3 s)."},
	"backfire_secs": {"label": "Backfire (by the gun's flow)", "desc": "Letting go of the trigger at 70% heat or hotter blasts what the gun fires in this many seconds onto every mutant in the flame's cone (once every 3 s)."},
	"marked": {"label": "Marked", "desc": "Hitting an elite marks it: a marked mutant takes this much more from every stack for 5 s."},
	"overkill": {"label": "Overkill", "desc": "Damage past a kill carries to the nearest burning mutant (this share of it)."},
	"explode_pct": {"label": "Volatile blast", "desc": "Burning kills explode for this share of the mutant's max health on every mutant nearby. A mutant the blast kills doesn't explode in turn."},
	"explode_pct_radius": {"label": "Volatile blast size", "desc": "Blast radius in pixels.", "needs": "explode_pct"},
	"lock_mult": {"label": "Long lockout", "desc": "The lockout at 100% heat lasts this many times as long."},
	# --- v0.9.24: the keystone redesigns ---
	"stack_mult": {"label": "Stack multiplier", "desc": "Every stack's damage is multiplied by this, after every stat and cap."},
	"heat_damage": {"label": "Heat is damage", "desc": "Extra stack damage per point of heat share (0.5 = +1% per 2% heat)."},
	"mix_bonus": {"label": "Molotov mix", "desc": "Stacks deal this much more for every distinct fuel burning on the mutant (up to 4)."},
	"hit_burst": {"label": "Hit burst", "desc": "Each hit the pig takes bursts this many stacks onto mutants within 120 px."},
	"deadeye_pause": {"label": "Steady aim", "desc": "After 2 s not firing, your next unit applies this many stacks."},
	"chain_bonus": {"label": "Arc damage", "desc": "Stacks a chain carries deal this much more."},
	"chain_self": {"label": "Arc back", "desc": "A link of a chain that finds no mutant to jump to lands this share of its stacks on the mutant that was hit."},
	"idle_regen": {"label": "Idle regen", "desc": "Every tank refills this many more units a second while you aren't firing."},
	"dregs": {"label": "Dregs", "desc": "The last 25% of a tank deals this much more stack damage."},
	"leftovers_cd": {"label": "Leftovers wait", "desc": "Seconds between Leftovers refills (default 20).", "needs": "leftovers"},
	"slowed_bonus": {"label": "Slowed bonus", "desc": "Stacks deal this much more on slowed mutants."},
	"still_hot_share": {"label": "Still Hot share", "desc": "The share of units that also apply the fuel fired before (0 = all of them).", "needs": "still_hot"},
	# --- v0.4: fuels ---
	"age_bonus": {"label": "Aging", "desc": "Each stack deals this much more for every second it has burned (Rad Syrup)."},
	"age_cap": {"label": "Aging cap", "desc": "The most aging can add.", "needs": "age_bonus"},
	"fried": {"label": "Fried cuts", "desc": "Kills by this fuel drop cuts already fried: they skip the smoker and sell for this much more."},
	# --- v0.9.39: the sets outside the styles (scripts/run/run_set_rules.gd) ---
	"tk_pop": {"label": "Reaction payout", "desc": "Test Kitchen: a fuel reaction lands this share of everything still burning on the mutant at once (0-1)."},
	"tk_pair": {"label": "Reactions per pair", "desc": "Test Kitchen: each pair of fuels has its own reaction wait (never Spatter). 1 = on."},
	"tk_cd": {"label": "Reaction wait", "desc": "Test Kitchen: every reaction's wait times this (0.5 = half as long; never Spatter)."},
	"tk_chain": {"label": "Chain Reaction", "desc": "Test Kitchen: a reaction also goes off on this many of the nearest burning mutants (never Spatter)."},
	"tk_chain_reach": {"label": "Chain Reaction reach", "desc": "How far Chain Reaction looks, in pixels."},
	"hp_patch": {"label": "Hot Plate patch", "desc": "Hot Plate: the far end of the flame leaves a patch that adds this many stacks a burn tick (four a second) to mutants on it."},
	"hp_radius": {"label": "Patch size", "desc": "Patch radius in pixels."},
	"hp_seconds": {"label": "Patch life", "desc": "Seconds a patch burns after it was last fed."},
	"hp_slow": {"label": "Patch slow", "desc": "Mutants on a patch move this much slower (0-1)."},
	"hp_join": {"label": "Firebreak", "desc": "Hot Plate: patches that touch last as long as any one of them is fed. 1 = on."},
	"om_heal": {"label": "Heal a threat level", "desc": "Oven Mitts: health the pig gets back each time the threat level rises."},
	"om_cooked": {"label": "Cooked", "desc": "Oven Mitts: a mutant carrying at least this many stacks does no damage when it reaches the pig."},
	"om_cooked_cd": {"label": "Cooked, at most every", "desc": "Oven Mitts: seconds between two mutants cancelled by Cooked (0: no limit)."},
	"om_boss": {"label": "Cooked boss", "desc": "Oven Mitts: a boss carrying the Cooked stacks misses this share of its turns to bite (0.5: every other one)."},
	"om_wind": {"label": "Second Wind", "desc": "Oven Mitts: once a run a killing hit leaves the pig at this much health with full armor, and lights everything near the truck."},
	"wh_mats": {"label": "Every kill's materials", "desc": "Whole Hog: every kill drops its materials. 1 = on."},
	"wh_hoard": {"label": "Second hoard", "desc": "Whole Hog: an elite or a boss drops its hoard twice (not its meat). 1 = on."},
	"wh_tail": {"label": "Nose to Tail", "desc": "Whole Hog: a run that gets out brings one more of the place's trophy for every boss killed (v0.9.89; a crate, while parts dropped). 1 = on."},
	"lc_meat": {"label": "Horn window meat", "desc": "Last Call: what a kill in the horn's window pays, as a multiple (3 without the set)."},
	"lc_window": {"label": "Horn window", "desc": "Last Call: seconds before the truck that the horn sounds (10 without the set)."},
	"lc_noheat": {"label": "Cold engine", "desc": "Last Call: the gun makes no heat while the engine is catching. 1 = on."},
	"lc_encore": {"label": "Encore", "desc": "Last Call: when the truck arrives the horn sounds once more, for another 30 s. 1 = on."},
	"pk_pass": {"label": "Potluck pass", "desc": "Potluck: stacks a burning mutant passes each second to every mutant touching it."},
	"pk_touch": {"label": "Potluck reach", "desc": "How far apart two mutants can be and still touch, in pixels beyond their bodies."},
	"pk_zero": {"label": "Patient Zero", "desc": "Potluck: the mutant carrying the most stacks shares this share of them each second with everything near it (0-1). A shared stack isn't shared again."},
	"pk_zero_reach": {"label": "Patient Zero reach", "desc": "How far Patient Zero shares, in pixels."},
	"nc_drop": {"label": "Shell materials", "desc": "Nutcracker: a broken shield drops Chemicals and broken armor drops Scrap. 1 = on."},
	"nc_burst": {"label": "Shell burst", "desc": "Nutcracker: a shell that breaks takes this share of itself off the same shell of mutants nearby."},
	"nc_radius": {"label": "Shell burst size", "desc": "Shell burst radius in pixels."},
	"nc_chain": {"label": "Crack", "desc": "Nutcracker: a shell a burst breaks bursts too. 1 = on."},
	"fz_chill": {"label": "Freezer chill", "desc": "Walk-In Freezer: a burning mutant slows by this much more each second (0-1), up to the cap."},
	"fz_cap": {"label": "Freezer cap", "desc": "The most the Freezer slows a mutant (0-1)."},
	"fz_freeze": {"label": "Freeze", "desc": "Walk-In Freezer: at the cap a mutant freezes for this many seconds (a boss half)."},
	"fz_freeze_cd": {"label": "Freeze wait", "desc": "Seconds before the same mutant can freeze again."},
	"fz_shatter": {"label": "Shatter", "desc": "Walk-In Freezer: a frozen mutant that dies bursts for this share of its health onto mutants nearby (0-1)."},
	"fz_radius": {"label": "Shatter size", "desc": "Shatter radius in pixels."},
	"fz_kill": {"label": "Shatter break", "desc": "A frozen mutant under this share of its health breaks at once (0-1; never a boss)."},
}

## v0.9.70: mechanics that work in a fight and that nothing in the game gives (kept on purpose, survey four0970):
## a part, set, keystone or exotic may be given one again at any time. tests/v0970_test.gd holds the list true.
const UNUSED := ["pool_floor", "kill_refill", "hit_vent", "burning_man", "hot_bonus", "leftovers", "leftovers_cd", "swap_mix", "molotov",
	"inactive_regen", "fixated_set", "mix_bonus", "hit_burst"]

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
@export_range(0, 40) var cloud_stacks: int = 0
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

@export_group("Lane mechanics (0 = off)")
@export_range(0.0, 3.0, 0.05) var spool_max: float = 0.0
@export_range(0.0, 2.0, 0.05) var spool_min: float = 0.6
@export_range(0.5, 10.0, 0.5) var spool_seconds: float = 3.0
@export_range(0.0, 3.0, 0.05) var accum_bonus: float = 0.0
@export_range(0.5, 6.0, 0.5) var accum_seconds: float = 2.0
@export_range(0.0, 1.0, 0.05) var fire_regen: float = 0.0
@export_range(0.0, 0.9, 0.01) var free_unit: float = 0.0
@export_range(0.0, 2.0, 0.05) var swap_bonus: float = 0.0
@export_range(0.25, 6.0, 0.25) var swap_bonus_seconds: float = 1.0
@export_range(0, 200) var primer_units: int = 0
@export_range(0.0, 3.0, 0.05) var primer_bonus: float = 0.6
@export_range(0.0, 0.1, 0.005) var stoker: float = 0.0
@export_range(0.0, 3.0, 0.05) var stoker_cap: float = 0.6
@export_range(0.0, 300.0, 5.0) var vent_radius: float = 0.0
@export_range(0.0, 1.0, 0.05) var vent_threshold: float = 0.5
@export_range(0.0, 3.0, 0.05) var near_pct: float = 0.0
@export_range(0.0, 400.0, 10.0) var near_range: float = 220.0
@export_range(0.0, 5.0, 0.1) var cool_delay: float = 0.0
@export_range(0.0, 2.0, 0.05) var pool_floor: float = 0.0

@export_group("Keystone mechanics (0 = off)")
@export var gatling: bool = false
@export var flashpoint: bool = false
@export_range(0.0, 6.0, 0.05) var fever: float = 0.0
@export_range(0.0, 20.0, 0.5) var kill_refill: float = 0.0
@export_range(0.0, 5.0, 0.5) var unit_cost: float = 0.0

@export_group("Set mechanics (0 = off)")
@export_range(0.0, 2.0, 0.05) var kill_cuts: float = 0.0
@export_range(0.0, 0.1, 0.005) var battered: float = 0.0
@export_range(0.0, 2.0, 0.05) var battered_cap: float = 0.4
@export_range(0.0, 400.0, 10.0) var battered_range: float = 220.0
@export_range(0.0, 100.0, 5.0) var hit_vent: float = 0.0
@export_range(0, 50) var burning_man: int = 0
@export_range(0.0, 2.0, 0.05) var age_speed: float = 0.0
@export_range(0.0, 2.0, 0.05) var elite_bonus: float = 0.0
@export_range(0, 200) var critical_mass: int = 0
@export_range(0.0, 2.0, 0.05) var far_bonus: float = 0.0
@export_range(0, 50) var deadeye: int = 0
@export_range(0.0, 2.0, 0.05) var hot_bonus: float = 0.0
@export var pressure_cooker: bool = false
@export_range(0.0, 1.0, 0.05) var leftovers: float = 0.0
@export_range(0.0, 2.0, 0.05) var outside_bonus: float = 0.0
@export var simmer: bool = false
@export_range(0.0, 1.0, 0.05) var swap_mix: float = 0.0
@export var molotov: bool = false
@export var quick_draw: bool = false
@export_range(0.0, 2.0, 0.05) var swap_flow: float = 0.0
@export var still_hot: bool = false
@export_range(0.0, 3.0, 0.05) var inactive_regen: float = 0.0

@export_group("v0.9.9 mechanics (0 = off)")
@export_range(0.0, 0.2, 0.005) var fixated: float = 0.0
@export_range(0.0, 3.0, 0.05) var fixated_cap: float = 0.6
@export_range(0.0, 0.2, 0.005) var fixated_set: float = 0.0
@export_range(0, 40) var anvil: int = 0
@export_range(0.0, 2.0, 0.05) var pent_up: float = 0.0
@export_range(0.0, 6.0, 0.05) var pent_cap: float = 1.0
@export_range(0.0, 1.0, 0.05) var pent_set: float = 0.0
@export_range(0, 60) var backfire: int = 0
@export_range(0.0, 10.0, 0.1) var backfire_secs: float = 0.0
@export_range(0.0, 1.0, 1.0) var cloud_boss: float = 0.0
@export_range(0.0, 0.1, 0.001) var explode_big: float = 0.0
@export_range(0.0, 0.8, 0.05) var chill_bite: float = 0.0
@export_range(0.0, 10.0, 0.5) var pent_boss: float = 0.0
@export_range(0.0, 2.0, 0.05) var marked: float = 0.0
@export_range(0.0, 10.0, 0.05) var overkill: float = 0.0
@export_range(0.0, 1.0, 0.01) var explode_pct: float = 0.0
@export_range(20.0, 250.0, 5.0) var explode_pct_radius: float = 80.0
@export_range(0.0, 4.0, 0.25) var lock_mult: float = 0.0
@export_range(0.0, 4.0, 0.05) var stack_mult: float = 0.0
@export_range(0.0, 2.0, 0.05) var heat_damage: float = 0.0
@export_range(0.0, 1.0, 0.05) var mix_bonus: float = 0.0
@export_range(0, 10) var hit_burst: int = 0
@export_range(0, 40) var deadeye_pause: int = 0
@export_range(0.0, 2.0, 0.05) var chain_bonus: float = 0.0
@export_range(0.0, 2.0, 0.01) var chain_self: float = 0.0
@export_range(0.0, 10.0, 0.5) var idle_regen: float = 0.0
@export_range(0.0, 2.0, 0.05) var dregs: float = 0.0
@export_range(0.0, 120.0, 5.0) var leftovers_cd: float = 0.0
@export_range(0.0, 2.0, 0.05) var slowed_bonus: float = 0.0
@export_range(0.0, 1.0, 0.05) var still_hot_share: float = 0.0
## v0.9.34
@export_range(0.0, 3.0, 0.05) var fan_bonus: float = 0.0
@export_range(0.0, 3.0, 0.05) var flash_bonus: float = 0.0
@export_range(0.0, 4.0, 0.05) var flash_close: float = 0.0
@export_range(0.0, 1.0, 0.05) var gatling_mult: float = 0.0
@export_range(0.0, 1.0, 0.01) var streak_per: float = 0.0
@export_range(0.0, 5.0, 0.1) var streak_cap: float = 1.5
@export_range(0.0, 3.0, 0.05) var pierce: float = 0.0

@export_group("Fuel mechanics (0 = off)")
@export_range(0.0, 1.0, 0.01) var age_bonus: float = 0.0
@export_range(0.0, 5.0, 0.1) var age_cap: float = 1.5
@export_range(0.0, 2.0, 0.05) var fried: float = 0.0

@export_group("Set rules, v0.9.39 (0 = off)")
@export_range(0.0, 1.0, 0.01) var tk_pop: float = 0.0
@export_range(0.0, 1.0, 0.01) var tk_pair: float = 0.0
@export_range(0.0, 1.0, 0.01) var tk_cd: float = 0.0
@export_range(0.0, 12.0, 0.01) var tk_chain: float = 0.0
@export_range(0.0, 400.0, 0.01) var tk_chain_reach: float = 0.0
@export_range(0.0, 200.0, 0.01) var hp_patch: float = 0.0
@export_range(0.0, 300.0, 0.01) var hp_radius: float = 0.0
@export_range(0.0, 30.0, 0.01) var hp_seconds: float = 0.0
@export_range(0.0, 1.0, 0.01) var hp_slow: float = 0.0
@export_range(0.0, 1.0, 0.01) var hp_join: float = 0.0
@export_range(0.0, 10.0, 0.01) var om_heal: float = 0.0
@export_range(0.0, 1000.0, 0.01) var om_cooked: float = 0.0
@export_range(0.0, 60.0, 0.1) var om_cooked_cd: float = 0.0
@export_range(0.0, 1.0, 0.05) var om_boss: float = 0.0
@export_range(0.0, 10.0, 0.01) var om_wind: float = 0.0
@export_range(0.0, 1.0, 0.01) var wh_mats: float = 0.0
@export_range(0.0, 1.0, 0.01) var wh_hoard: float = 0.0
@export_range(0.0, 1.0, 0.01) var wh_tail: float = 0.0
@export_range(0.0, 20.0, 0.01) var lc_meat: float = 0.0
@export_range(0.0, 30.0, 0.01) var lc_window: float = 0.0
@export_range(0.0, 1.0, 0.01) var lc_noheat: float = 0.0
@export_range(0.0, 1.0, 0.01) var lc_encore: float = 0.0
@export_range(0.0, 100.0, 0.01) var pk_pass: float = 0.0
@export_range(0.0, 200.0, 0.01) var pk_touch: float = 0.0
@export_range(0.0, 1.0, 0.01) var pk_zero: float = 0.0
@export_range(0.0, 400.0, 0.01) var pk_zero_reach: float = 0.0
@export_range(0.0, 1.0, 0.01) var nc_drop: float = 0.0
@export_range(0.0, 5.0, 0.01) var nc_burst: float = 0.0
@export_range(0.0, 400.0, 0.01) var nc_radius: float = 0.0
@export_range(0.0, 1.0, 0.01) var nc_chain: float = 0.0
@export_range(0.0, 1.0, 0.01) var fz_chill: float = 0.0
@export_range(0.0, 1.0, 0.01) var fz_cap: float = 0.0
@export_range(0.0, 10.0, 0.01) var fz_freeze: float = 0.0
@export_range(0.0, 60.0, 0.01) var fz_freeze_cd: float = 0.0
@export_range(0.0, 1.0, 0.01) var fz_shatter: float = 0.0
@export_range(0.0, 400.0, 0.01) var fz_radius: float = 0.0
@export_range(0.0, 1.0, 0.01) var fz_kill: float = 0.0

## v0.4 mechanics that are on when their value is non-zero, with the keys that ride along.
const SIMPLE := {
	"spool_max": ["spool_min", "spool_seconds"], "accum_bonus": ["accum_seconds"], "fire_regen": [], "free_unit": [],
	"swap_bonus": ["swap_bonus_seconds"], "primer_units": ["primer_bonus"], "stoker": ["stoker_cap"],
	"vent_radius": ["vent_threshold"], "near_pct": ["near_range"], "cool_delay": [], "pool_floor": [],
	"gatling": [], "flashpoint": [], "fever": [], "kill_refill": [], "unit_cost": [],
	"kill_cuts": [], "battered": ["battered_cap", "battered_range"], "hit_vent": [], "burning_man": [], "age_speed": [],
	"elite_bonus": [], "critical_mass": [], "far_bonus": [], "deadeye": [], "hot_bonus": [], "pressure_cooker": [],
	"leftovers": [], "outside_bonus": [], "simmer": [], "swap_mix": [], "molotov": [], "quick_draw": [], "swap_flow": [],
	"still_hot": [], "inactive_regen": [], "age_bonus": ["age_cap"], "fried": [],
	"fixated": ["fixated_cap"], "fixated_set": ["fixated_cap"], "anvil": [], "pent_up": ["pent_cap"], "pent_set": ["pent_cap"],
	"backfire": [], "backfire_secs": [], "cloud_boss": [], "explode_big": [], "chill_bite": [], "pent_boss": [], "marked": [], "overkill": [], "explode_pct": ["explode_pct_radius"], "lock_mult": [], "heat_damage": [], "stack_mult": [], 
	"fan_bonus": [], "flash_bonus": [], "flash_close": [], "gatling_mult": [], "streak_per": ["streak_cap"], "pierce": [],
	"mix_bonus": [], "hit_burst": [], "deadeye_pause": [], "chain_bonus": [], "chain_self": [], "idle_regen": [], "dregs": [], "leftovers_cd": [], "slowed_bonus": [], "still_hot_share": [],
	# v0.9.39
	"tk_pop": [], "tk_pair": [], "tk_cd": [], "tk_chain": [], "tk_chain_reach": [], "hp_patch": [], "hp_radius": [], "hp_seconds": [], "hp_slow": [], "hp_join": [], "om_heal": [], "om_cooked": [], "om_cooked_cd": [], "om_boss": [], "om_wind": [], "wh_mats": [], "wh_hoard": [], "wh_tail": [], "lc_meat": [], "lc_window": [], "lc_noheat": [], "lc_encore": [], "pk_pass": [], "pk_touch": [], "pk_zero": [], "pk_zero_reach": [], "nc_drop": [], "nc_burst": [], "nc_radius": [], "nc_chain": [], "fz_chill": [], "fz_cap": [], "fz_freeze": [], "fz_freeze_cd": [], "fz_shatter": [], "fz_radius": [], "fz_kill": [],
}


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
	for k in SIMPLE:
		var v := float(get(k))
		if v != 0.0:
			m[k] = v
			for extra in SIMPLE[k]:
				m[extra] = float(get(extra))
	return m


## Merges mechanics so the strongest value of each one wins.
## Mechanics where a smaller number is stronger (a threshold): merge_max keeps the lowest one set.
const LOWER_IS_STRONGER := ["critical_mass"]


static func merge_max(into: Dictionary, from: Dictionary) -> void:
	for k in from:
		var have := float(into.get(k, 0.0))
		var v := float(from[k])
		if k in LOWER_IS_STRONGER and have > 0.0 and v > 0.0:
			into[k] = minf(have, v)        # v0.7.8: Critical Mass 100 (an exotic) beats 120 (the Meltdown set)
		else:
			into[k] = maxf(have, v)


## Plain-English summary, e.g. "Spread 2 (50%), Chill 25%".
static func describe(m: Dictionary) -> String:
	var parts := PackedStringArray()
	for k in MECHANICS:
		if not m.has(k) or MECHANICS[k].has("needs"):
			continue
		var v := float(m[k])
		var label: String = MECHANICS[k]["label"]
		if k.length() > 3 and k[2] == "_" and RunSetRules.PREFIXES.has(k.substr(0, 2)):      # v0.9.39: the set rules read as plain numbers
			parts.append("%s %s" % [label, str(snappedf(v, 0.01))])
			continue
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
			"endless_burn", "gatling", "flashpoint", "pressure_cooker", "simmer", "molotov", "quick_draw", "still_hot":
				parts.append(label)
			"spool_max":
				parts.append("%s x%s to x%s over %s s" % [label, str(snappedf(float(m.get("spool_min", 0.6)), 0.01)), str(snappedf(v, 0.01)), str(snappedf(float(m.get("spool_seconds", 3.0)), 0.1))])
			"free_unit", "fire_regen", "swap_bonus", "near_pct", "far_bonus", "hot_bonus", "outside_bonus", "elite_bonus", "kill_cuts", "age_speed", "swap_mix", "swap_flow", "inactive_regen", "leftovers", "fried", "fan_bonus", "flash_bonus", "streak_per", "accum_bonus", "marked", "overkill", "explode_pct", "mix_bonus", "chain_bonus", "dregs", "pent_up", "pent_set", "slowed_bonus":
				parts.append("%s %d%%" % [label, int(round(v * 100))])
			"primer_units", "critical_mass", "deadeye", "burning_man":
				parts.append("%s %d" % [label, int(v)])
			"stoker", "battered", "age_bonus", "fixated", "fixated_set":
				parts.append("%s +%s%%" % [label, str(snappedf(v * 100.0, 0.1))])
			"unit_cost", "pool_floor", "lock_mult", "stack_mult", "gatling_mult", "pierce":
				parts.append("%s x%s" % [label, str(snappedf(v, 0.01))])
			"vent_radius", "hit_vent", "kill_refill", "cool_delay", "fever", "heat_damage", "idle_regen", "leftovers_cd":
				parts.append("%s %s" % [label, str(snappedf(v, 0.01))])
			_:
				parts.append("%s %d" % [label, int(v)])
	return ", ".join(parts)
