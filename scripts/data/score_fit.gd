class_name ScoreFit
## v0.9.86: the score's fit: what the sheet cannot see of a kit (set mechanics, keystones, exotics,
## mutations), as multipliers on its power, and the line from power to the threat it holds.
## WRITTEN BY tools/balance/score0986.py fit, from the lab's flights of finished Showroom builds. Not by hand.
## Every W_ value is a natural log of a power multiplier (0.1 is about +10% power).

const FITTED := "2026-11-28"
const RUNS := 2874
const SLOPE := 0.6500                # log(toughness where the pig dies) = SLOPE x log(power) + ICPT: the game's own line
const ICPT := -0.1200                # (Balance.CREW_HOLD_SLOPE and _ICPT, v0.7.0); the fit is the W_ tables, on top of it
const UNDER := 5.64                   # the Shoggoth is forced home this far under where the pig would die
const SPREAD := 2.22                  # the fit's spread on the Showroom's finished builds, in threat levels (one standard deviation)
const SPREAD_NEW := 3.65              # and on a build the lab has not flown (each build left out in turn)
const W_SET := {"bandolier": [0.45, 1.15, 1.95, 2.85], "boiler_room": [0.55, 1.55, 2.10, 2.95], "deep_fryer": [0.50, 1.35, 2.15, 3.05], "freezer": [0.55, 1.45, 2.15, 2.95], "glacier": [0.50, 1.25, 2.05, 2.85], "grease": [0.55, 1.45, 2.15, 3.05], "hellmouth": [0.55, 1.50, 2.25, 3.15], "hot_plate": [0.55, 1.45, 2.10, 2.85], "last_call": [0.50, 1.25, 1.95, 2.75], "meltdown": [0.55, 1.55, 2.25, 3.05], "moonshine_run": [0.50, 1.35, 2.15, 3.00], "nutcracker": [0.55, 1.45, 2.25, 3.10], "oven_mitts": [0.55, 1.45, 2.15, 2.95], "potluck": [0.50, 1.40, 2.15, 2.95], "slow_cooker": [0.50, 1.40, 2.20, 2.95], "tesla": [0.50, 1.25, 2.15, 2.90], "test_kitchen": [0.55, 1.45, 2.25, 3.10], "whole_hog": [0.50, 1.35, 2.05, 2.95]}                    # set -> [2 pieces, 3, 4, 5]
const W_SET_ANY := [0.52, 1.40, 2.13, 2.97]
const W_KEY := {"can_opener": 0.92, "capacitor": 1.05, "carrier": 0.95, "cryo_tap": 0.88, "dead_mans_grip": 0.95, "double_distill": 0.90, "feeding_frenzy": 0.98, "fever_grip": 0.96, "flashpoint": 1.15, "gatling_drum": 1.08, "marinade": 0.92, "mist": 0.86, "point_blank": 0.96, "reaction_chamber": 0.94, "short_fuse": 0.90, "trophy_rack": 0.95}
const W_KEY_ANY := 0.96
const W_EXO := {"exo_fryer_filter_2": 1.05, "exo_fryer_line_3": 1.15, "exo_fryer_nozzle_3": 1.02, "exo_fryer_pump_2": 1.06, "exo_fryer_shroud_1": 1.22, "exo_hooch_chassis_3": 1.05, "exo_hooch_filter_2": 1.10, "exo_hooch_igniter_3": 1.04, "exo_hooch_line_3": 1.08, "exo_hooch_nozzle_3": 1.14, "exo_hooch_pump_2": 1.10, "exo_hooch_shroud_1": 0.95, "exo_ion_chassis_3": 1.12, "exo_ion_filter_2": 1.06, "exo_ion_igniter_3": 1.12, "exo_ion_nozzle_3": 1.08, "exo_ion_pump_2": 1.20, "exo_ion_shroud_1": 1.00, "exo_lard_chassis_3": 1.18, "exo_lard_filter_2": 1.05, "exo_lard_igniter_3": 1.12, "exo_lard_line_3": 0.98, "exo_lard_pump_2": 1.16, "exo_lard_shroud_1": 1.04, "exo_napalm_chassis_3": 1.08, "exo_napalm_filter_2": 1.22, "exo_napalm_nozzle_3": 1.26, "exo_napalm_pump_2": 1.04, "exo_napalm_shroud_1": 1.15, "exo_rad_chassis_3": 1.25, "exo_rad_igniter_3": 1.08, "exo_rad_line_3": 1.22, "exo_rad_nozzle_3": 0.96, "exo_rad_pump_2": 1.22, "exo_rad_shroud_1": 1.08, "exo_thermite_chassis_3": 1.12, "exo_thermite_filter_2": 1.24, "exo_thermite_line_3": 1.06, "exo_thermite_nozzle_3": 1.20, "exo_thermite_pump_2": 1.02, "exo_thermite_shroud_1": 1.18}
const W_EXO_ANY := 1.11
const W_BEH := {"aftershock": 0.24, "alchemist": 0.28, "anvil": 0.32, "backfire": 0.2603, "bloodlust": 0.28, "catalytic_spark": 0.34, "chill": 0.18, "close_quarters": 0.32, "crowd_pleaser": 0.28, "cull": 0.1067, "deadeye": 0.22, "dregs": 0.2235, "fixated": 0.806, "flashburn": 0.34, "follow_through": 0.28, "head_start": 0.32, "kindling": 0.24, "marked": 0.426, "opportunist": 0.2892, "outbreak": 0.26, "overkill": 0.2435, "pent_up": 0.22, "primed": 0.30, "shrapnel": 0.32, "slugger": 0.28, "spread": 0.1806, "steady": 0.0963, "sunder": 0.32, "toxic": 0.3696, "volatile": 0.24}
const W_BEH_ANY := 0.28
## What the lab measured directly, in threat levels: the same finished kit with the thing and without, and the builds
## it was flown on. (The guide shows these. The W_ tables are the score's fitted weights.)
const LAB_BEH := {"aftershock": [0.65, 36], "alchemist": [0.75, 36], "anvil": [0.80, 36], "backfire": [0.42, 36], "bloodlust": [0.72, 36], "catalytic_spark": [0.88, 36], "chill": [0.37, 36], "close_quarters": [0.82, 36], "crowd_pleaser": [0.70, 36], "cull": [0.11, 36], "deadeye": [0.55, 36], "dregs": [0.89, 36], "fixated": [1.58, 36], "flashburn": [0.86, 36], "follow_through": [0.74, 36], "head_start": [0.80, 36], "kindling": [0.62, 36], "marked": [0.64, 36], "opportunist": [0.65, 36], "outbreak": [0.68, 36], "overkill": [0.74, 36], "pent_up": [0.54, 36], "primed": [0.78, 36], "shrapnel": [0.84, 36], "slugger": [0.72, 36], "spread": [0.6, 36], "steady": [0.41, 36], "sunder": [0.82, 36], "toxic": [0.5, 36], "volatile": [0.69, 36]}
const LAB_KEY := {"can_opener": [2.4, 4], "capacitor": [2.7, 2], "carrier": [2.5, 2], "cryo_tap": [2.3, 2], "dead_mans_grip": [2.5, 2], "double_distill": [2.4, 2], "feeding_frenzy": [2.5, 2], "fever_grip": [2.5, 4], "flashpoint": [2.8, 2], "gatling_drum": [2.6, 2], "marinade": [2.4, 2], "mist": [2.2, 2], "point_blank": [2.5, 2], "reaction_chamber": [2.5, 2], "short_fuse": [2.4, 2], "trophy_rack": [2.5, 2]}
const LAB_EXO := {"exo_fryer_filter_2": [2.4, 1], "exo_fryer_line_3": [2.6, 1], "exo_fryer_nozzle_3": [2.1, 1], "exo_fryer_pump_2": [2.3, 1], "exo_fryer_shroud_1": [2.5, 1], "exo_hooch_filter_2": [2.4, 1], "exo_hooch_igniter_3": [2.2, 1], "exo_hooch_line_3": [2.3, 1], "exo_hooch_nozzle_3": [2.5, 1], "exo_hooch_pump_2": [2.4, 1], "exo_ion_chassis_3": [2.5, 1], "exo_ion_filter_2": [2.2, 1], "exo_ion_igniter_3": [2.5, 1], "exo_ion_nozzle_3": [2.3, 1], "exo_ion_pump_2": [2.7, 1], "exo_lard_chassis_3": [2.8, 1], "exo_lard_filter_2": [2.3, 1], "exo_lard_igniter_3": [2.5, 1], "exo_lard_pump_2": [2.6, 1], "exo_lard_shroud_1": [2.2, 1], "exo_napalm_chassis_3": [2.3, 2], "exo_napalm_filter_2": [2.8, 1], "exo_napalm_nozzle_3": [2.9, 1], "exo_napalm_pump_2": [2.2, 1], "exo_rad_chassis_3": [3.1, 1], "exo_rad_igniter_3": [2.4, 1], "exo_rad_line_3": [2.8, 1], "exo_rad_pump_2": [2.8, 1], "exo_rad_shroud_1": [2.4, 1], "exo_thermite_chassis_3": [2.5, 1], "exo_thermite_filter_2": [2.9, 1], "exo_thermite_line_3": [2.3, 1], "exo_thermite_nozzle_3": [2.7, 1], "exo_thermite_pump_2": [2.1, 1], "exo_thermite_shroud_1": [2.7, 1]}
const LAB_SET := {"bandolier": [2.8, 5.2, 7.6], "boiler_room": [3.0, 5.4, 7.8], "deep_fryer": [2.9, 5.5, 8.0], "freezer": [2.9, 5.4, 7.7], "glacier": [2.7, 5.1, 7.5], "grease": [3.0, 5.5, 8.0], "hellmouth": [3.1, 5.7, 8.2], "hot_plate": [2.9, 5.3, 7.5], "last_call": [2.7, 4.9, 7.2], "meltdown": [3.1, 5.6, 8.0], "moonshine_run": [2.9, 5.4, 7.8], "nutcracker": [3.0, 5.6, 8.1], "oven_mitts": [2.9, 5.4, 7.7], "potluck": [2.8, 5.4, 7.7], "slow_cooker": [2.8, 5.5, 7.7], "tesla": [2.7, 5.4, 7.6], "test_kitchen": [3.0, 5.6, 8.1], "whole_hog": [2.8, 5.2, 7.7]}                    # set -> [3 pieces, 4, 5], over none


## The log of what the sheet cannot see, for a computed loadout.
static func fx(lo: Dictionary) -> float:
	var w := 0.0
	var sc: Dictionary = lo.get("set_counts", {})
	for sid in sc:
		var n := int(sc[sid])
		if n < 2:
			continue
		var row: Array = W_SET.get(String(sid), W_SET_ANY)
		w += float(row[clampi(n, 2, 5) - 2])
	var kid := String(lo.get("keystone", ""))
	if kid != "":
		w += float(W_KEY.get(kid, W_KEY_ANY))
	var xid := String(lo.get("exotic", ""))
	if xid != "":
		w += float(W_EXO.get(xid, W_EXO_ANY))
	var seen := {}
	for b in lo.get("behavior_ids", []):
		if seen.has(b):
			continue
		seen[b] = true
		w += float(W_BEH.get(String(b), W_BEH_ANY))
	return w
