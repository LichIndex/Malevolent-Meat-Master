class_name ScoreFit
## v0.9.86: the score's fit: what the sheet cannot see of a kit (set mechanics, keystones, exotics,
## mutations), as multipliers on its power, and the line from power to the threat it holds.
## WRITTEN BY tools/balance/refit_v0102.py, from the lab's flights of finished Showroom builds. Not by hand.
## Every W_ value is a natural log of a power multiplier (0.1 is about +10% power).

const FITTED := "2026-11-28"
const RUNS := 2302
const SLOPE := 0.6500                # log(toughness where the pig dies) = SLOPE x log(power) + ICPT: the game's own line
const ICPT := -0.1200                # (Balance.CREW_HOLD_SLOPE and _ICPT, v0.7.0); the fit is the W_ tables, on top of it
const UNDER := 6.07                   # the Shoggoth is forced home this far under where the pig would die
const SPREAD := 2.14                  # the fit's spread on the Showroom's finished builds, in threat levels (one standard deviation)
const SPREAD_NEW := 3.57              # and on a build the lab has not flown (each build left out in turn)
const W_SET := {"bandolier": [1.5626, 3.1253, 3.4815, 3.9372], "boiler_room": [1.6243, 3.2487, 3.7045, 4.0094], "deep_fryer": [1.8577, 3.7154, 3.9597, 3.9837], "freezer": [2.3551, 4.7103, 4.9109, 5.6369], "glacier": [1.9865, 3.9729, 4.1556, 4.7973], "grease": [1.8254, 3.6509, 3.8099, 4.6879], "hellmouth": [2.0507, 4.1014, 4.3846, 5.1023], "hot_plate": [1.1836, 2.3673, 2.6125, 3.0578], "last_call": [2.0343, 4.0687, 4.4619, 5.3481], "meltdown": [2.044, 4.0881, 4.6809, 5.1048], "moonshine_run": [1.8708, 3.7416, 3.8717, 5.0094], "nutcracker": [1.3249, 2.6498, 3.1464, 3.1752], "oven_mitts": [1.5883, 3.1765, 5.1478, 6.6647], "potluck": [1.7609, 3.5218, 3.8069, 4.751], "slow_cooker": [1.4246, 2.8492, 3.9129, 3.9129], "tesla": [1.3757, 2.7514, 3.2421, 4.3277], "test_kitchen": [2.3136, 4.6273, 4.9925, 6.2911], "whole_hog": [1.8897, 3.7795, 3.9026, 5.1121]}                    # set -> [2 pieces, 3, 4, 5]
const W_SET_ANY := [1.7818, 3.5637, 4.0103, 4.7067]
const W_KEY := {"can_opener": 0.5414, "capacitor": 0.217, "carrier": 0.0975, "cryo_tap": 0.4559, "dead_mans_grip": 0.3926, "double_distill": 0.2359, "feeding_frenzy": 0.595, "fever_grip": 0.6142, "flashpoint": 0.0, "gatling_drum": 0.7157, "marinade": 0.0, "mist": 0.0, "point_blank": 0.0, "reaction_chamber": 0.2994, "short_fuse": 0.8777, "trophy_rack": 0.5554}
const W_KEY_ANY := 0.3270
const W_EXO := {"exo_fryer_filter_2": 0.5839, "exo_fryer_line_3": 1.118, "exo_fryer_nozzle_3": 0.0, "exo_fryer_pump_2": 0.9546, "exo_fryer_shroud_1": 0.1992, "exo_hooch_filter_2": 0.3354, "exo_hooch_igniter_3": 0.1688, "exo_hooch_line_3": 0.0, "exo_hooch_nozzle_3": 0.784, "exo_hooch_pump_2": 0.3694, "exo_ion_chassis_3": 0.6186, "exo_ion_filter_2": 1.0148, "exo_ion_igniter_3": 0.3929, "exo_ion_nozzle_3": 0.8487, "exo_ion_pump_2": 0.5354, "exo_lard_chassis_3": 1.4711, "exo_lard_filter_2": 0.3465, "exo_lard_igniter_3": 0.626, "exo_lard_pump_2": 0.3137, "exo_lard_shroud_1": 0.1074, "exo_napalm_chassis_3": 0.0052, "exo_napalm_filter_2": 0.4886, "exo_napalm_nozzle_3": 0.7733, "exo_napalm_pump_2": 0.6733, "exo_rad_chassis_3": 0.8619, "exo_rad_igniter_3": 0.6289, "exo_rad_line_3": 1.1569, "exo_rad_pump_2": 0.393, "exo_rad_shroud_1": 0.7586, "exo_thermite_chassis_3": 0.5272, "exo_thermite_filter_2": 0.7929, "exo_thermite_line_3": 0.8374, "exo_thermite_nozzle_3": 0.0, "exo_thermite_pump_2": 0.1529, "exo_thermite_shroud_1": 0.5833}
const W_EXO_ANY := 0.5416
const W_BEH := {"aftershock": 0.0, "alchemist": 0.2103, "anvil": 0.0118, "backfire": 0.1466, "bloodlust": 0.2574, "catalytic_spark": 0.0, "chill": 0.0381, "close_quarters": 0.1045, "crowd_pleaser": 0.6041, "cull": 0.0451, "deadeye": 0.0, "dregs": 0.3473, "fixated": 0.3767, "flashburn": 0.0, "follow_through": 0.1457, "head_start": 0.1282, "kindling": 0.0, "marked": 0.0872, "opportunist": 0.214, "outbreak": 0.0133, "overkill": 0.1672, "pent_up": 0.0, "primed": 0.3124, "shrapnel": 0.1541, "slugger": 0.0367, "spread": 0.3301, "steady": 0.0299, "sunder": 0.4584, "toxic": 0.0, "volatile": 0.6997}
const W_BEH_ANY := 0.1403
## What the lab measured directly, in threat levels: the same finished kit with the thing and without, and the builds
## it was flown on. (The guide shows these. The W_ tables are the score's fitted weights.)
const LAB_BEH := {"aftershock": [-0.06, 36], "alchemist": [0.79, 36], "anvil": [0.5, 36], "backfire": [0.79, 36], "bloodlust": [1.14, 36], "catalytic_spark": [0.56, 36], "chill": [1.06, 36], "close_quarters": [0.79, 36], "crowd_pleaser": [1.51, 36], "cull": [0.41, 36], "deadeye": [0.37, 36], "dregs": [0.31, 36], "fixated": [1.51, 36], "flashburn": [0.18, 36], "follow_through": [0.46, 36], "head_start": [0.49, 36], "kindling": [0.18, 36], "marked": [0.86, 36], "opportunist": [0.51, 36], "outbreak": [0.55, 36], "overkill": [0.49, 36], "pent_up": [0.63, 36], "primed": [1.08, 36], "shrapnel": [0.31, 36], "slugger": [0.89, 36], "spread": [0.82, 36], "steady": [0.19, 36], "sunder": [1.18, 36], "toxic": [0.19, 36], "volatile": [0.86, 36]}
const LAB_KEY := {"can_opener": [3.33, 4], "capacitor": [1.96, 1], "carrier": [2.13, 2], "cryo_tap": [4.07, 2], "dead_mans_grip": [1.32, 2], "double_distill": [1.09, 3], "feeding_frenzy": [1.98, 2], "fever_grip": [0.91, 4], "flashpoint": [-0.26, 2], "gatling_drum": [0.48, 2], "marinade": [0.51, 2], "mist": [-0.26, 2], "point_blank": [0.58, 2], "reaction_chamber": [0.58, 2], "short_fuse": [0.09, 2], "trophy_rack": [3.42, 2]}
const LAB_EXO := {"exo_fryer_filter_2": [1.73, 1], "exo_fryer_line_3": [1.87, 1], "exo_fryer_nozzle_3": [1.3, 1], "exo_fryer_pump_2": [1.74, 1], "exo_fryer_shroud_1": [1.24, 1], "exo_hooch_filter_2": [-0.08, 1], "exo_hooch_igniter_3": [-0.18, 1], "exo_hooch_line_3": [0.43, 1], "exo_hooch_nozzle_3": [0.76, 1], "exo_hooch_pump_2": [1.52, 1], "exo_ion_chassis_3": [0.87, 1], "exo_ion_filter_2": [2.84, 1], "exo_ion_igniter_3": [0.3, 1], "exo_ion_nozzle_3": [1.02, 1], "exo_ion_pump_2": [4.5, 1], "exo_lard_chassis_3": [9.74, 1], "exo_lard_filter_2": [0.67, 1], "exo_lard_igniter_3": [-0.39, 1], "exo_lard_pump_2": [0.87, 1], "exo_lard_shroud_1": [1.25, 1], "exo_napalm_chassis_3": [0.79, 2], "exo_napalm_filter_2": [-0.51, 1], "exo_napalm_nozzle_3": [1.88, 1], "exo_napalm_pump_2": [2.11, 1], "exo_rad_chassis_3": [5.19, 1], "exo_rad_igniter_3": [0.07, 1], "exo_rad_line_3": [-0.56, 1], "exo_rad_pump_2": [3.8, 1], "exo_rad_shroud_1": [-0.25, 1], "exo_thermite_chassis_3": [0.44, 1], "exo_thermite_filter_2": [0.99, 1], "exo_thermite_line_3": [-0.01, 1], "exo_thermite_nozzle_3": [2.06, 1], "exo_thermite_pump_2": [-0.13, 1], "exo_thermite_shroud_1": [1.92, 1]}
const LAB_SET := {"bandolier": [2.51, 3.26, 6.11], "boiler_room": [2.03, 3.22, 5.12], "deep_fryer": [1.81, 2.05, 2.66], "freezer": [6.85, 6.89, 9.66], "glacier": [3.57, 3.53, 6.99], "grease": [0.69, 0.55, 1.42], "hellmouth": [1.12, 1.53, 4.68], "hot_plate": [0.15, 0.4, 2.98], "last_call": [2.41, 3.32, 5.06], "meltdown": [1.65, 3.44, 4.92], "moonshine_run": [3.96, 3.69, 5.6], "nutcracker": [0.17, 1.54, 2.96], "oven_mitts": [2.3, 10.31, 14.67], "potluck": [3.71, 4.14, 5.32], "slow_cooker": [2.35, 6.29, 7.12], "tesla": [0.18, 1.52, 5.87], "test_kitchen": [1.33, 2.12, 3.1], "whole_hog": [-0.15, -0.46, 5.53]}                    # set -> [3 pieces, 4, 5], over none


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
	var kids: Array = lo.get("keystones", [])
	if not kids.is_empty():
		for k in kids:
			if String(k) != "":
				w += float(W_KEY.get(String(k), W_KEY_ANY))
	else:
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
