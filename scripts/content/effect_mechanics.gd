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
	# --- Archetype overhaul: Volume, Burst, Range, State, Crowd, Target, and Two-fuel kits ---
	"pour_fuel": {"label": "Pours", "desc": "The longer the trigger is held, the less fuel each unit costs, down to 1 - pour_fuel after pour_s seconds."},
	"pour_s": {"label": "Pour ramp", "desc": "Seconds of held fire to reach the full fuel saving.", "needs": "pour_fuel"},
	"clings": {"label": "Clings", "desc": "A mutant's last stack of this fuel never runs out while it lives."},
	"cling_more": {"label": "Clings deeper", "desc": "A mutant already alight takes this many extra stacks per unit landed.", "needs": "clings"},
	"br_eats_soft": {"label": "Eats plate", "desc": "Any shelled mutant this fuel burns takes this much more damage from every fuel for the rest of its life."},
	"chg": {"label": "Capacitor charge", "desc": "Idle time with mutants on the field charges the gun up to +chg damage at full charge."},
	"chg_fill": {"label": "Charge fill", "desc": "Seconds not firing to reach a full charge.", "needs": "chg"},
	"chg_spend": {"label": "Charge duration", "desc": "Seconds of firing a full charge lasts."},
	"chg_regen": {"label": "Idle charge regen", "desc": "Tanks refill this much faster while you aren't firing."},
	"chg_kill": {"label": "Kill charge", "desc": "Each kill restores this share of a full charge."},
	"cap_gate": {"label": "Capacitor gate", "desc": "Fires only from a full charge, fires until spent, and doubles the charge bonus."},
	"go_up": {"label": "Volatile", "desc": "Beside its stacks, this share of a unit's whole burn also lands at once."},
	"opener": {"label": "First round", "desc": "After opener_s seconds not firing, the next this-many units cost no fuel."},
	"opener_s": {"label": "Opener pause", "desc": "Seconds not firing to re-arm First Round.", "needs": "opener"},
	"front": {"label": "Snap burst", "desc": "Volleys in the first front_s seconds of a burst hit this much harder."},
	"front_s": {"label": "Snap window", "desc": "Seconds at the start of a burst that get the front bonus.", "needs": "front"},
	"flash_x": {"label": "Flash multiplier", "desc": "Damage that lands at once (Flashpoint and Hooch's volatile share) hits this much harder."},
	"fl_flashburn": {"label": "Flashburn", "desc": "After pausing fl_pause_need seconds, your volatile/Flashpoint burst hits this much harder for fl_burst_s seconds."},
	"fl_pause_need": {"label": "Flashburn pause", "desc": "Seconds of pause required to arm Flashburn.", "needs": "fl_flashburn"},
	"fl_burst_s": {"label": "Flashburn window", "desc": "Seconds the Flashburn bonus lasts.", "needs": "fl_flashburn"},
	"frenzy": {"label": "Frenzy flow", "desc": "Each point of kill streak adds this share of extra flow."},
	"frenzy_cap": {"label": "Frenzy cap", "desc": "The most extra flow the kill streak can add."},
	"frenzy_free": {"label": "Free frenzy flow", "desc": "Share of the streak's added flow that costs no fuel.", "needs": "frenzy"},
	"streak_leak": {"label": "Streak leak", "desc": "Share of the kill streak that bleeds away per second."},
	"streak_cool": {"label": "Cool streak", "desc": "At or above this kill streak, firing makes no heat."},
	"streak_x": {"label": "Double tally", "desc": "Kills add this much more to the kill streak (1 = x2)."},
	"fr_rush": {"label": "Bloodlust", "desc": "While your kill streak is at least fr_rush_min, stacks deal this much more damage."},
	"fr_rush_min": {"label": "Bloodlust threshold", "desc": "Kill streak required for Bloodlust.", "needs": "fr_rush"},
	"hot_fuel": {"label": "Stoked feed", "desc": "The hotter the gun, the less fuel a unit costs: this share less at full heat."},
	"drip": {"label": "Drip tray", "desc": "Every this-many stacks landed on your deep target refund drip_fuel units."},
	"drip_fuel": {"label": "Drip refund", "desc": "Fuel refunded each time Drip Tray triggers.", "needs": "drip"},
	"drip_cap": {"label": "Drip ceiling", "desc": "Maximum share of a volley's spent fuel Drip Tray can refund.", "needs": "drip"},
	"dig_in": {"label": "Dig in", "desc": "Staying on your deepest-stacked mutant ramps up to this many extra stacks per unit over dig_in_s seconds."},
	"dig_in_s": {"label": "Dig-in time", "desc": "Seconds on one target to reach full Dig In.", "needs": "dig_in"},
	"grip": {"label": "Dead Man's Grip", "desc": "Once firing, the trigger stays locked until dry or 100% heat, adding this many extra stacks per unit per second held."},
	"grip_cap": {"label": "Grip cap", "desc": "Maximum extra stacks per unit from Dead Man's Grip.", "needs": "grip"},
	"anvil_top": {"label": "Anvil", "desc": "Every 10th unit lands this many extra stacks on the mutant carrying the most."},
	"fixated_own": {"label": "Focused multiplier", "desc": "Fixated multiplies stack damage on its own instead of pooling with additive bonuses.", "needs": "fixated"},
	"fresh_fuel": {"label": "Fresh ground", "desc": "Each unlit mutant you set alight refunds this many fuel units."},
	"heads": {"label": "Head count", "desc": "Each burning elite counts as this many burning mutants."},
	"heads_boss": {"label": "Boss head count", "desc": "A burning boss counts as this many burning mutants.", "needs": "heads"},
	"dead_count": {"label": "The dead count", "desc": "A mutant that dies burning keeps counting as alight for this many seconds."},
	"mist": {"label": "Hanging mist", "desc": "Sprayed fire hangs for mist_s seconds; unlit mutants walking in catch with this many stacks."},
	"mist_s": {"label": "Mist life", "desc": "Seconds the mist hangs in the air.", "needs": "mist"},
	"kindling": {"label": "Kindling", "desc": "A mutant catching fire for the first time takes this many extra stacks."},
	"crowd": {"label": "Crowd-pleaser", "desc": "When your last volley hit at least crowd_n mutants, the next hits this much harder."},
	"crowd_n": {"label": "Crowd size", "desc": "Mutants hit to trigger Crowd-Pleaser.", "needs": "crowd"},
	"elite_fuel": {"label": "Big game", "desc": "A volley that hits an elite or boss refunds this share of its fuel."},
	"trophy": {"label": "Trophy rack", "desc": "Each elite or boss killed this run adds this much damage, up to trophy_cap."},
	"trophy_cap": {"label": "Trophy cap", "desc": "Maximum bonus from Trophy Rack.", "needs": "trophy"},
	"age_oldest": {"label": "Marinade", "desc": "Every stack of an aging fuel on a mutant burns as old as its oldest stack."},
	"ripe": {"label": "Ripe", "desc": "Once a mutant's oldest stack has burned for ripe_s seconds, that fuel hits this much harder."},
	"ripe_s": {"label": "Ripening time", "desc": "Seconds before Ripe switches on.", "needs": "ripe"},
	"pk_fuel": {"label": "Shared fuel", "desc": "Each stack Potluck shares onto another mutant refunds this much fuel."},
	"pk_share": {"label": "Potluck share", "desc": "Each second, every burning mutant copies this share of its unshared stacks onto pk_share_n nearby mutants."},
	"pk_share_r": {"label": "Potluck share reach", "desc": "Reach in pixels for Potluck stack sharing."},
	"pk_share_n": {"label": "Potluck share targets", "desc": "Nearest mutants each burning mutant shares stacks with."},
	"carrier": {"label": "Carrier", "desc": "Volleys also copy this share of their stacks onto the carrier_n nearest mutants within carrier_r px."},
	"carrier_n": {"label": "Carrier targets", "desc": "Nearby mutants hit by Carrier.", "needs": "carrier"},
	"carrier_r": {"label": "Carrier reach", "desc": "Reach in pixels for Carrier.", "needs": "carrier"},
	"weakest": {"label": "Weakest link", "desc": "The mutant in the cone with the least pools left takes this much more damage."},
	"boom_hp": {"label": "Corpse blast", "desc": "A mutant that dies blasts this share of its max pools across boom_r px."},
	"boom_r": {"label": "Blast reach", "desc": "Radius in pixels for Detonator blasts."},
	"boom_half": {"label": "Short fuse", "desc": "When a mutant first falls under half health, it blasts this share of its max pools across boom_r px."},
	"close_fuel": {"label": "In the pocket", "desc": "With a mutant within brawl_r px of the muzzle, volleys refund this share of their fuel."},
	"brawl": {"label": "Toe to toe", "desc": "Each second a mutant stands within brawl_r px adds this much damage (up to brawl_cap); drains twice as fast when clear."},
	"brawl_cap": {"label": "Brawl cap", "desc": "Maximum bonus from Toe to Toe.", "needs": "brawl"},
	"brawl_r": {"label": "Brawl range", "desc": "Distance from the muzzle for Brawler bonuses."},
	"bw_slugger": {"label": "Slugger", "desc": "Volleys on mutants within bw_slugger_r px hit this much harder and stagger non-bosses."},
	"bw_slugger_r": {"label": "Slugger reach", "desc": "Close-range reach for Slugger.", "needs": "bw_slugger"},
	"bw_slugger_stun": {"label": "Slugger stagger", "desc": "Stun seconds applied by Slugger (every 3 s per mutant).", "needs": "bw_slugger"},
	"wd_chill_fuel": {"label": "Cryo tap", "desc": "Volleys hitting chilled, slowed or stunned mutants refund this share of their fuel."},
	"wd_freeze_fuel": {"label": "Freeze siphon", "desc": "Freezing a mutant at max chill refunds this much fuel (every 4 s per mutant)."},
	"wd_chill_mult": {"label": "Deep freeze", "desc": "Frozen or max-chilled mutants take this much more burn damage."},
	"wd_chill_bite": {"label": "Brittle shells", "desc": "Minimum shell multiplier on frozen or max-chilled mutants."},
	"br_can": {"label": "Can Opener", "desc": "Each tank bites both shields and armor at its best shell multiplier (health unchanged)."},
	"br_shell_fuel": {"label": "Shell siphon", "desc": "Volleys hitting a shelled mutant refund this share of their fuel."},
	"br_forge_s": {"label": "Slag feed window", "desc": "Breaking a shell (or taking a boss shell under 50%) grants cheaper fire for this many seconds."},
	"br_forge_max": {"label": "Slag feed max", "desc": "Maximum banked seconds of Slag Feed.", "needs": "br_forge_s"},
	"br_forge_fuel": {"label": "Slag feed refund", "desc": "Share of volley fuel refunded during Slag Feed.", "needs": "br_forge_s"},
	"br_break_fuel": {"label": "Break refill", "desc": "Fuel refunded when a shell breaks (x3 on elites and bosses)."},
	"br_burst": {"label": "Shell burst", "desc": "A broken shell blasts this multiple of its max pool onto the mutant and everything within br_radius px."},
	"br_radius": {"label": "Shell burst reach", "desc": "Radius in pixels of Nutcracker shell bursts.", "needs": "br_burst"},
	"br_chain": {"label": "Crack chain", "desc": "Shells broken by a shell burst also burst in turn."},
	"br_half": {"label": "Half-crack", "desc": "Crossing 50% of a shell pool triggers an immediate half-strength shell burst."},
	"br_shrapnel": {"label": "Shrapnel", "desc": "Breaking a shell hurls this many stacks onto the br_shrapnel_n nearest mutants within br_shrapnel_r px."},
	"br_shrapnel_n": {"label": "Shrapnel targets", "desc": "Mutants hit by Shrapnel.", "needs": "br_shrapnel"},
	"br_shrapnel_r": {"label": "Shrapnel reach", "desc": "Reach in pixels for Shrapnel.", "needs": "br_shrapnel"},
	"br_sunder": {"label": "Sunder", "desc": "Mutants with a shield or armor still up take this much more damage."},
	"rx_pop_fuel": {"label": "Exothermic fuel", "desc": "Each two-fuel reaction pop refunds this much fuel (up to rx_pop_fuel_cap/s)."},
	"rx_pop_fuel_cap": {"label": "Exothermic fuel cap", "desc": "Maximum fuel refunded per second by reaction pops.", "needs": "rx_pop_fuel"},
	"rx_pop_cool": {"label": "Endothermic vent", "desc": "Each two-fuel reaction pop sheds this share of the heat cap (up to rx_pop_cool_cap/s)."},
	"rx_pop_cool_cap": {"label": "Endothermic cap", "desc": "Maximum heat share shed per second by reaction pops.", "needs": "rx_pop_cool"},
	"rx_pop_mult": {"label": "Reaction pop power", "desc": "Two-fuel reaction pops deal this much more damage."},
	"rx_cd": {"label": "Reaction cadence", "desc": "Multiplies the per-mutant wait between two-fuel reactions."},
	"rx_pair_cd": {"label": "Per-pair cooldowns", "desc": "Each ordered fuel pair tracks its own reaction wait on a mutant."},
	"rx_chain": {"label": "Chain reaction", "desc": "Each reaction pop jumps onto this many nearby burning mutants."},
	"rx_chain_r": {"label": "Chain reaction reach", "desc": "Reach in pixels for Chain Reaction.", "needs": "rx_chain"},
	"rx_rebound": {"label": "Lone rebound", "desc": "When Chain Reaction finds no burning neighbours, it rebounds at half power onto the target."},
	"rx_chamber_pop": {"label": "Reaction Chamber", "desc": "For rx_chamber_s seconds after a tank swap, reaction pops hit this much harder."},
	"rx_chamber_cd": {"label": "Chamber cadence", "desc": "Reaction wait multiplier during Reaction Chamber's post-swap window.", "needs": "rx_chamber_pop"},
	"rx_chamber_s": {"label": "Chamber window", "desc": "Seconds after a swap that Reaction Chamber stays open.", "needs": "rx_chamber_pop"},
	"rx_catalytic": {"label": "Catalytic spark", "desc": "Two-fuel reaction pops deal this much more damage."},
	"rx_mix_hit": {"label": "Alchemist", "desc": "Mutants burning with two or more fuels take this much more damage."},
	"rx_gat_cd": {"label": "Rotary reaction beat", "desc": "Minimum seconds between Gatling Drum reactions on one mutant."},
	"cb_fast_swap": {"label": "Quick draw", "desc": "Reduces tank swap time by this share (1.0 = instant swap)."},
	"cb_swap_free": {"label": "Fresh mag", "desc": "For cb_swap_free_s seconds after a swap, volleys refund this share of their fuel."},
	"cb_swap_free_s": {"label": "Fresh mag window", "desc": "Seconds after a swap that Fresh Mag holds.", "needs": "cb_swap_free"},
	"cb_swap_cool": {"label": "Cool handoff", "desc": "Share of volley heat shed during Fresh Mag's post-swap window."},
	"cb_mark_pow": {"label": "Deep mark", "desc": "Two-fuel reaction marks are this much stronger."},
	"cb_mark_dur": {"label": "Long mark", "desc": "Two-fuel reaction marks last this much longer."},
	"cb_primer": {"label": "Heavy primer", "desc": "Marks scale up to this much stronger with the burning fuel's stacks (full at cb_primer_n stacks)."},
	"cb_primer_n": {"label": "Primer stacks", "desc": "Stacks of the burning fuel for full Heavy Primer bonus.", "needs": "cb_primer"},
	"cb_mark_spread": {"label": " Splashed mark", "desc": "Applying a two-fuel mark spreads it at 75% strength across this radius in pixels."},
	"cb_distill": {"label": "Double Distill", "desc": "Firing for cb_prime_need seconds before a swap empowers the next tank by up to this much for cb_distill_s seconds."},
	"cb_prime_need": {"label": "Distill prime", "desc": "Seconds of firing needed to fully charge Double Distill.", "needs": "cb_distill"},
	"cb_distill_s": {"label": "Distill window", "desc": "Seconds after swapping that Double Distill boosts the new tank.", "needs": "cb_distill"},
	"cb_stall": {"label": "Stale barrel", "desc": "Staying on one tank longer than cb_stall_after seconds trims damage by this share.", "needs": "cb_distill"},
	"cb_stall_after": {"label": "Stale threshold", "desc": "Seconds on one tank before Stale Barrel sets in.", "needs": "cb_distill"},
	"cb_follow": {"label": "Follow-through", "desc": "Marked mutants take this much more damage, and off-fuel hits extend the mark."},
	"cb_follow_ext": {"label": "Mark extension", "desc": "Seconds added to an active mark by each off-fuel volley.", "needs": "cb_follow"},
	"cb_primed": {"label": "Primed", "desc": "For cb_primed_s seconds after swapping or pausing 1.5 s, volleys hit this much harder."},
	"cb_primed_s": {"label": "Primed window", "desc": "Seconds the Primed bonus lasts.", "needs": "cb_primed"},
	"gt_heat_share": {"label": "Rotary heat share", "desc": "Heat multiplier on each extra tank fired simultaneously by Gatling Drum."},
	"gt_cost_share": {"label": "Rotary fuel share", "desc": "Fuel cost multiplier on each extra tank fired simultaneously by Gatling Drum."},
	"gt_spin_fuel": {"label": "Rotary spin-up", "desc": "Holding fire cuts fuel cost across all barrels by up to this share over gt_spin_s seconds."},
	"gt_spin_s": {"label": "Spin-up time", "desc": "Seconds of held fire for full rotary spin-up."},
	"gt_barrel_mult": {"label": "Crossfire", "desc": "Each extra fuel burning on a mutant past the first adds this much damage."},
	"gt_spin_mult": {"label": "Full spin", "desc": "Holding Gatling Drum fire ramps up to this much extra damage over gt_spin_s seconds."},
}

## v0.9.70: mechanics that work in a fight and that nothing in the game gives (kept on purpose):
## a part, set, keystone or exotic may be given one again at any time. tests/v0970_test.gd holds the list true.
const UNUSED := [
	"pool_floor", "kill_refill", "hit_vent", "burning_man", "hot_bonus", "leftovers", "leftovers_cd", "swap_mix", "molotov",
	"inactive_regen", "fixated_set", "mix_bonus", "hit_burst",
	"swap_bonus", "primer_units", "unit_cost", "kill_cuts", "battered", "age_speed", "critical_mass",
	"fan_bonus", "flash_bonus", "pierce", "outside_bonus", "simmer", "quick_draw", "swap_flow", "still_hot", "still_hot_share",
	"pent_set", "stack_mult", "idle_regen", "fried",
	"tk_pop", "tk_pair", "tk_cd", "tk_chain", "tk_chain_reach",
	"om_heal", "om_wind", "wh_mats", "wh_hoard", "wh_tail", "lc_meat", "lc_window", "lc_noheat", "lc_encore",
	"pk_pass", "pk_touch", "pk_zero", "pk_zero_reach", "nc_drop", "nc_burst", "nc_radius", "nc_chain",
]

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
@export_range(0.0, 6.0, 0.05) var elite_bonus: float = 0.0
@export_range(0, 200) var critical_mass: int = 0
@export_range(0.0, 5.0, 0.05) var far_bonus: float = 0.0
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
@export_range(0.0, 8.0, 0.05) var heat_damage: float = 0.0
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

@export_group("Archetype kits (0 = off)")
@export_range(0.0, 0.9, 0.05) var pour_fuel: float = 0.0
@export_range(0.2, 10.0, 0.1) var pour_s: float = 4.0
@export_range(0.0, 1.0, 1.0) var clings: float = 0.0
@export_range(0.0, 3.0, 0.1) var cling_more: float = 0.0
@export_range(0.0, 3.0, 0.05) var br_eats_soft: float = 0.0
@export_range(0.0, 6.0, 0.1) var chg: float = 0.0
@export_range(0.2, 10.0, 0.1) var chg_fill: float = 4.0
@export_range(0.0, 12.0, 0.1) var chg_spend: float = 0.0
@export_range(0.0, 4.0, 0.1) var chg_regen: float = 0.0
@export_range(0.0, 1.0, 0.05) var chg_kill: float = 0.0
@export_range(0.0, 2.0, 0.1) var cap_gate: float = 0.0
@export_range(0.0, 2.0, 0.05) var go_up: float = 0.0
@export_range(0.0, 400.0, 5.0) var opener: float = 0.0
@export_range(0.2, 10.0, 0.1) var opener_s: float = 1.0
@export_range(0.0, 3.0, 0.05) var front: float = 0.0
@export_range(0.1, 5.0, 0.1) var front_s: float = 1.0
@export_range(0.0, 3.0, 0.05) var flash_x: float = 0.0
@export_range(0.0, 3.0, 0.05) var fl_flashburn: float = 0.0
@export_range(0.1, 5.0, 0.05) var fl_pause_need: float = 0.9
@export_range(0.1, 5.0, 0.05) var fl_burst_s: float = 1.05
@export_range(0.0, 0.2, 0.005) var frenzy: float = 0.0
@export_range(0.0, 4.0, 0.05) var frenzy_cap: float = 0.0
@export_range(0.0, 1.0, 0.05) var frenzy_free: float = 0.0
@export_range(0.0, 0.5, 0.01) var streak_leak: float = 0.0
@export_range(0.0, 100.0, 1.0) var streak_cool: float = 0.0
@export_range(0.0, 3.0, 0.1) var streak_x: float = 0.0
@export_range(0.0, 2.0, 0.05) var fr_rush: float = 0.0
@export_range(1.0, 50.0, 1.0) var fr_rush_min: float = 10.0
@export_range(0.0, 0.95, 0.05) var hot_fuel: float = 0.0
@export_range(0.0, 1000.0, 10.0) var drip: float = 0.0
@export_range(0.0, 100.0, 1.0) var drip_fuel: float = 1.0
@export_range(0.0, 1.0, 0.05) var drip_cap: float = 0.0
@export_range(0.0, 5.0, 0.05) var dig_in: float = 0.0
@export_range(0.5, 12.0, 0.5) var dig_in_s: float = 3.0
@export_range(0.0, 2.0, 0.05) var grip: float = 0.0
@export_range(0.0, 5.0, 0.05) var grip_cap: float = 1.0
@export_range(0, 60) var anvil_top: int = 0
@export_range(0.0, 1.0, 1.0) var fixated_own: float = 0.0
@export_range(0.0, 200.0, 1.0) var fresh_fuel: float = 0.0
@export_range(0, 20) var heads: int = 0
@export_range(0, 40) var heads_boss: int = 10
@export_range(0.0, 20.0, 0.5) var dead_count: float = 0.0
@export_range(0, 40) var mist: int = 0
@export_range(0.2, 10.0, 0.1) var mist_s: float = 2.0
@export_range(0, 60) var kindling: int = 0
@export_range(0.0, 3.0, 0.05) var crowd: float = 0.0
@export_range(1, 20) var crowd_n: int = 5
@export_range(0.0, 1.0, 0.05) var elite_fuel: float = 0.0
@export_range(0.0, 0.1, 0.0005) var trophy: float = 0.0
@export_range(0.0, 6.0, 0.1) var trophy_cap: float = 2.0
@export_range(0.0, 1.0, 1.0) var age_oldest: float = 0.0
@export_range(0.0, 4.0, 0.05) var ripe: float = 0.0
@export_range(0.5, 15.0, 0.5) var ripe_s: float = 4.0
@export_range(0.0, 5.0, 0.05) var pk_fuel: float = 0.0
@export_range(0.0, 1.0, 0.01) var pk_share: float = 0.0
@export_range(0.0, 400.0, 5.0) var pk_share_r: float = 0.0
@export_range(0.0, 20.0, 1.0) var pk_share_n: float = 0.0
@export_range(0.0, 2.0, 0.05) var carrier: float = 0.0
@export_range(1.0, 12.0, 1.0) var carrier_n: float = 3.0
@export_range(20.0, 300.0, 5.0) var carrier_r: float = 100.0
@export_range(0.0, 5.0, 0.05) var weakest: float = 0.0
@export_range(0.0, 2.0, 0.01) var boom_hp: float = 0.0
@export_range(0.0, 400.0, 5.0) var boom_r: float = 0.0
@export_range(0.0, 2.0, 0.01) var boom_half: float = 0.0
@export_range(0.0, 1.0, 0.05) var close_fuel: float = 0.0
@export_range(0.0, 1.0, 0.01) var brawl: float = 0.0
@export_range(0.0, 5.0, 0.1) var brawl_cap: float = 1.5
@export_range(0.0, 400.0, 10.0) var brawl_r: float = 0.0
@export_range(0.0, 2.0, 0.05) var bw_slugger: float = 0.0
@export_range(50.0, 400.0, 10.0) var bw_slugger_r: float = 220.0
@export_range(0.0, 2.0, 0.05) var bw_slugger_stun: float = 0.25
@export_range(0.0, 1.0, 0.05) var wd_chill_fuel: float = 0.0
@export_range(0.0, 60.0, 1.0) var wd_freeze_fuel: float = 0.0
@export_range(0.0, 3.0, 0.05) var wd_chill_mult: float = 0.0
@export_range(0.0, 3.0, 0.05) var wd_chill_bite: float = 0.0
@export_range(0.0, 3.0, 0.05) var br_can: float = 0.0
@export_range(0.0, 1.0, 0.05) var br_shell_fuel: float = 0.0
@export_range(0.0, 15.0, 0.5) var br_forge_s: float = 0.0
@export_range(0.5, 20.0, 0.5) var br_forge_max: float = 8.0
@export_range(0.0, 1.0, 0.05) var br_forge_fuel: float = 0.65
@export_range(0.0, 100.0, 1.0) var br_break_fuel: float = 0.0
@export_range(0.0, 5.0, 0.1) var br_burst: float = 0.0
@export_range(20.0, 400.0, 5.0) var br_radius: float = 150.0
@export_range(0.0, 1.0, 1.0) var br_chain: float = 0.0
@export_range(0.0, 1.0, 0.05) var br_half: float = 0.0
@export_range(0, 120) var br_shrapnel: int = 0
@export_range(1, 16) var br_shrapnel_n: int = 4
@export_range(50.0, 600.0, 10.0) var br_shrapnel_r: float = 400.0
@export_range(0.0, 3.0, 0.05) var br_sunder: float = 0.0
@export_range(0.0, 60.0, 1.0) var rx_pop_fuel: float = 0.0
@export_range(1.0, 200.0, 1.0) var rx_pop_fuel_cap: float = 50.0
@export_range(0.0, 0.5, 0.01) var rx_pop_cool: float = 0.0
@export_range(0.01, 1.0, 0.01) var rx_pop_cool_cap: float = 0.12
@export_range(0.0, 5.0, 0.05) var rx_pop_mult: float = 0.0
@export_range(0.0, 2.0, 0.05) var rx_cd: float = 0.0
@export_range(0.0, 1.0, 1.0) var rx_pair_cd: float = 0.0
@export_range(0.0, 12.0, 1.0) var rx_chain: float = 0.0
@export_range(40.0, 400.0, 5.0) var rx_chain_r: float = 195.0
@export_range(0.0, 1.0, 1.0) var rx_rebound: float = 0.0
@export_range(0.0, 5.0, 0.05) var rx_chamber_pop: float = 0.0
@export_range(0.1, 2.0, 0.05) var rx_chamber_cd: float = 0.55
@export_range(0.2, 10.0, 0.1) var rx_chamber_s: float = 2.5
@export_range(0.0, 3.0, 0.05) var rx_catalytic: float = 0.0
@export_range(0.0, 3.0, 0.05) var rx_mix_hit: float = 0.0
@export_range(0.0, 5.0, 0.05) var rx_gat_cd: float = 0.0
@export_range(0.0, 1.0, 0.05) var cb_fast_swap: float = 0.0
@export_range(0.0, 1.0, 0.05) var cb_swap_free: float = 0.0
@export_range(0.2, 10.0, 0.1) var cb_swap_free_s: float = 2.0
@export_range(0.0, 1.0, 0.05) var cb_swap_cool: float = 0.0
@export_range(0.0, 4.0, 0.05) var cb_mark_pow: float = 0.0
@export_range(0.0, 3.0, 0.05) var cb_mark_dur: float = 0.0
@export_range(0.0, 3.0, 0.05) var cb_primer: float = 0.0
@export_range(5.0, 200.0, 5.0) var cb_primer_n: float = 50.0
@export_range(0.0, 400.0, 5.0) var cb_mark_spread: float = 0.0
@export_range(0.0, 3.0, 0.05) var cb_distill: float = 0.0
@export_range(0.2, 6.0, 0.1) var cb_prime_need: float = 1.0
@export_range(0.2, 10.0, 0.1) var cb_distill_s: float = 2.8
@export_range(0.0, 0.8, 0.05) var cb_stall: float = 0.2
@export_range(1.0, 15.0, 0.5) var cb_stall_after: float = 5.0
@export_range(0.0, 2.0, 0.05) var cb_follow: float = 0.0
@export_range(0.0, 2.0, 0.05) var cb_follow_ext: float = 0.25
@export_range(0.0, 2.0, 0.05) var cb_primed: float = 0.0
@export_range(0.2, 10.0, 0.1) var cb_primed_s: float = 2.5
@export_range(0.0, 2.0, 0.05) var gt_heat_share: float = 0.0
@export_range(0.0, 2.0, 0.05) var gt_cost_share: float = 0.0
@export_range(0.0, 0.9, 0.05) var gt_spin_fuel: float = 0.0
@export_range(0.0, 10.0, 0.1) var gt_spin_s: float = 0.0
@export_range(0.0, 2.0, 0.05) var gt_barrel_mult: float = 0.0
@export_range(0.0, 2.0, 0.05) var gt_spin_mult: float = 0.0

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
	"fixated": ["fixated_cap"], "fixated_set": ["fixated_cap"], "fixated_own": [], "anvil": [], "anvil_top": [],
	"pent_up": ["pent_cap"], "pent_set": ["pent_cap"],
	"backfire": [], "backfire_secs": [], "cloud_boss": [], "explode_big": [], "chill_bite": [], "pent_boss": [], "marked": [], "overkill": [], "explode_pct": ["explode_pct_radius"], "lock_mult": [], "heat_damage": [], "stack_mult": [],
	"fan_bonus": [], "flash_bonus": [], "flash_close": [], "gatling_mult": [], "streak_per": ["streak_cap"], "pierce": [],
	"mix_bonus": [], "hit_burst": [], "deadeye_pause": [], "chain_bonus": [], "chain_self": [], "idle_regen": [], "dregs": [], "leftovers_cd": [], "slowed_bonus": [], "still_hot_share": [],
	# v0.9.39
	"tk_pop": [], "tk_pair": [], "tk_cd": [], "tk_chain": [], "tk_chain_reach": [], "hp_patch": [], "hp_radius": [], "hp_seconds": [], "hp_slow": [], "hp_join": [], "om_heal": [], "om_cooked": [], "om_cooked_cd": [], "om_boss": [], "om_wind": [], "wh_mats": [], "wh_hoard": [], "wh_tail": [], "lc_meat": [], "lc_window": [], "lc_noheat": [], "lc_encore": [], "pk_pass": [], "pk_touch": [], "pk_zero": [], "pk_zero_reach": [], "nc_drop": [], "nc_burst": [], "nc_radius": [], "nc_chain": [], "fz_chill": [], "fz_cap": [], "fz_freeze": [], "fz_freeze_cd": [], "fz_shatter": [], "fz_radius": [], "fz_kill": [],
	# Archetype kits
	"pour_fuel": ["pour_s"], "clings": [], "cling_more": [], "br_eats_soft": [],
	"chg": ["chg_fill"], "chg_spend": [], "chg_regen": [], "chg_kill": [], "cap_gate": [],
	"go_up": [], "opener": ["opener_s"], "front": ["front_s"], "flash_x": [], "fl_flashburn": ["fl_pause_need", "fl_burst_s"],
	"frenzy": ["frenzy_free"], "frenzy_cap": [], "streak_leak": [], "streak_cool": [], "streak_x": [], "fr_rush": ["fr_rush_min"],
	"hot_fuel": [], "drip": ["drip_fuel", "drip_cap"], "dig_in": ["dig_in_s"], "grip": ["grip_cap"],
	"fresh_fuel": [], "heads": ["heads_boss"], "dead_count": [], "mist": ["mist_s"], "kindling": [], "crowd": ["crowd_n"],
	"elite_fuel": [], "trophy": ["trophy_cap"], "age_oldest": [], "ripe": ["ripe_s"],
	"pk_fuel": [], "pk_share": [], "pk_share_r": [], "pk_share_n": [], "carrier": ["carrier_n", "carrier_r"],
	"weakest": [], "boom_hp": [], "boom_r": [], "boom_half": [],
	"close_fuel": [], "brawl": ["brawl_cap"], "brawl_r": [], "bw_slugger": ["bw_slugger_r", "bw_slugger_stun"],
	"wd_chill_fuel": [], "wd_freeze_fuel": [], "wd_chill_mult": [], "wd_chill_bite": [],
	"br_can": [], "br_shell_fuel": [], "br_forge_s": ["br_forge_max", "br_forge_fuel"], "br_break_fuel": [],
	"br_burst": ["br_radius"], "br_chain": [], "br_half": [], "br_shrapnel": ["br_shrapnel_n", "br_shrapnel_r"], "br_sunder": [],
	"rx_pop_fuel": ["rx_pop_fuel_cap"], "rx_pop_cool": ["rx_pop_cool_cap"], "rx_pop_mult": [], "rx_cd": [], "rx_pair_cd": [],
	"rx_chain": ["rx_chain_r"], "rx_rebound": [], "rx_chamber_pop": ["rx_chamber_cd", "rx_chamber_s"],
	"rx_catalytic": [], "rx_mix_hit": [], "rx_gat_cd": [],
	"cb_fast_swap": [], "cb_swap_free": ["cb_swap_free_s"], "cb_swap_cool": [], "cb_mark_pow": [], "cb_mark_dur": [],
	"cb_primer": ["cb_primer_n"], "cb_mark_spread": [],
	"cb_distill": ["cb_prime_need", "cb_distill_s", "cb_stall", "cb_stall_after"],
	"cb_follow": ["cb_follow_ext"], "cb_primed": ["cb_primed_s"],
	"gt_heat_share": [], "gt_cost_share": [], "gt_spin_fuel": [], "gt_spin_s": [], "gt_barrel_mult": [], "gt_spin_mult": [],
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
		if k.length() > 3 and k[2] == "_" and (RunSetRules.PREFIXES.has(k.substr(0, 2)) or RunArchRules.PREFIXES.has(k.substr(0, 3))):
			parts.append("%s %s" % [label, str(snappedf(v, 0.01))])
			continue
		match k:
			"pour_fuel":
				parts.append("held fire takes up to %d%% less fuel over %s s" % [int(round(v * 100)), str(snappedf(float(m.get("pour_s", 2.5)), 0.1))])
			"clings":
				if float(m.get("cling_more", 0.0)) > 0.0:
					parts.append("last stack never runs out, and mutants already alight take +%d%% stacks" % int(round(float(m["cling_more"]) * 100)))
				else:
					parts.append("last stack never runs out")
			"chg":
				parts.append("charges while idle over %s s up to +%d%% damage (lasts %s s of fire)" % [str(snappedf(float(m.get("chg_fill", 4.0)), 0.1)), int(round(v * 100)), str(snappedf(float(m.get("chg_spend", 3.0)), 0.1))])
			"go_up":
				parts.append("besides its stacks, %d%% of each unit's whole burn lands at once" % int(round(v * 100)))
			"frenzy":
				parts.append("each point of kill streak adds +%s%% free flow (up to +%d%%)" % [str(snappedf(v * 100.0, 0.1)), int(round(float(m.get("frenzy_cap", 1.0)) * 100))])
			"streak_leak":
				parts.append("the streak bleeds %d%% a second" % int(round(v * 100)))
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
