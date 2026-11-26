class_name ScoreFit
## v0.9.86: the score's fit: what the sheet cannot see of a kit (set mechanics, keystones, exotics,
## mutations), as multipliers on its power, and the line from power to the threat it holds.
## WRITTEN BY tools/balance/score0986.py fit, from the lab's flights of finished Showroom builds. Not by hand.
## Every W_ value is a natural log of a power multiplier (0.1 is about +10% power).

const FITTED := "2026-11-25"
const RUNS := 2874
const SLOPE := 0.6500                # log(toughness where the pig dies) = SLOPE x log(power) + ICPT: the game's own line
const ICPT := -0.1200                # (Balance.CREW_HOLD_SLOPE and _ICPT, v0.7.0); the fit is the W_ tables, on top of it
const UNDER := 5.64                   # the Shoggoth is forced home this far under where the pig would die
const SPREAD := 2.22                  # the fit's spread on the Showroom's finished builds, in threat levels (one standard deviation)
const SPREAD_NEW := 3.65              # and on a build the lab has not flown (each build left out in turn)
const W_SET := {"bandolier": [0.0, 0.0, 0.0, 1.6582], "boiler_room": [0.3934, 0.7867, 0.9942, 2.3012], "deep_fryer": [1.315, 2.6299, 3.2267, 4.179], "freezer": [0.9935, 1.987, 2.1914, 2.9432], "glacier": [0.6895, 1.379, 1.4431, 1.9158], "grease": [1.173, 2.3459, 2.4188, 3.5308], "hellmouth": [1.3015, 2.603, 2.8026, 3.5123], "hot_plate": [0.9287, 1.8574, 1.973, 2.7206], "last_call": [0.7055, 1.411, 1.5091, 2.2264], "meltdown": [0.8967, 1.7934, 1.966, 2.6616], "moonshine_run": [0.701, 1.4021, 1.8657, 3.9683], "nutcracker": [0.0016, 0.0032, 0.2214, 1.2198], "oven_mitts": [1.8062, 3.6123, 4.1018, 6.0486], "potluck": [0.8111, 1.6223, 2.0843, 2.6408], "slow_cooker": [0.7776, 1.5552, 1.7513, 2.1402], "tesla": [0.71, 1.42, 1.9288, 2.6058], "test_kitchen": [1.0296, 2.0592, 2.3987, 3.5651], "whole_hog": [1.1889, 2.3778, 2.4532, 2.9168]}                    # set -> [2 pieces, 3, 4, 5]
const W_SET_ANY := [0.8451, 1.6902, 1.9418, 2.9308]
const W_KEY := {"can_opener": 0.3949, "double_distill": 0.279, "feeding_frenzy": 0.7558, "fever_grip": 0.7539, "flashpoint": 1.4029, "gatling_drum": 1.3523, "reaction_chamber": 0.6139}
const W_KEY_ANY := 0.7932
const W_EXO := {"exo_fryer_shroud_1": 1.5035, "exo_hooch_chassis_3": 1.1134, "exo_hooch_nozzle_3": 0.9267, "exo_hooch_pump_2": 0.9558, "exo_hooch_shroud_1": 0.7545, "exo_ion_igniter_3": 0.926, "exo_ion_pump_2": 1.2194, "exo_ion_shroud_1": 1.0028, "exo_lard_chassis_3": 1.0238, "exo_lard_line_3": 0.902, "exo_lard_shroud_1": 1.2033, "exo_napalm_chassis_3": 0.3557, "exo_napalm_filter_2": 3.1593, "exo_napalm_shroud_1": 2.8043, "exo_rad_chassis_3": 1.0078, "exo_rad_nozzle_3": 0.7508, "exo_thermite_chassis_3": 0.8406, "exo_thermite_filter_2": 0.745, "exo_thermite_nozzle_3": 1.856, "exo_thermite_shroud_1": 1.0613}
const W_EXO_ANY := 1.2056
const W_BEH := {"anvil": 0.0101, "backfire": 0.2603, "chill": 0.0, "cull": 0.1067, "deadeye": 0.0019, "dregs": 0.2235, "fixated": 0.806, "marked": 0.426, "opportunist": 0.2892, "overkill": 0.2435, "pent_up": 0.0, "primed": 0.1685, "spread": 0.1806, "steady": 0.0963, "toxic": 0.3696, "volatile": 0.0}
const W_BEH_ANY := 0.1811
## What the lab measured directly, in threat levels: the same finished kit with the thing and without, and the builds
## it was flown on. (The guide shows these. The W_ tables are the score's fitted weights.)
const LAB_BEH := {"anvil": [0.0, 36], "backfire": [0.42, 36], "chill": [0.37, 36], "cull": [0.11, 36], "deadeye": [0.21, 36], "dregs": [0.89, 36], "fixated": [1.58, 36], "marked": [0.64, 36], "opportunist": [0.65, 36], "overkill": [0.74, 36], "pent_up": [0.54, 36], "primed": [0.35, 36], "spread": [0.6, 36], "steady": [0.41, 36], "toxic": [0.5, 36], "volatile": [0.69, 36]}
const LAB_KEY := {"can_opener": [2.31, 5], "double_distill": [2.54, 1], "feeding_frenzy": [2.19, 4], "fever_grip": [1.39, 4], "flashpoint": [2.77, 14], "gatling_drum": [2.27, 6], "reaction_chamber": [-0.0, 2]}
const LAB_EXO := {"exo_fryer_shroud_1": [3.78, 4], "exo_hooch_chassis_3": [1.88, 2], "exo_hooch_nozzle_3": [0.79, 1], "exo_hooch_pump_2": [1.53, 1], "exo_hooch_shroud_1": [1.91, 1], "exo_ion_igniter_3": [1.02, 1], "exo_ion_pump_2": [1.6, 1], "exo_ion_shroud_1": [1.75, 2], "exo_lard_chassis_3": [3.89, 1], "exo_lard_line_3": [5.01, 2], "exo_lard_shroud_1": [1.85, 2], "exo_napalm_chassis_3": [1.17, 3], "exo_napalm_filter_2": [14.24, 1], "exo_napalm_shroud_1": [9.68, 3], "exo_rad_chassis_3": [2.17, 3], "exo_rad_nozzle_3": [0.37, 1], "exo_thermite_chassis_3": [1.17, 2], "exo_thermite_filter_2": [0.83, 1], "exo_thermite_nozzle_3": [3.46, 3], "exo_thermite_shroud_1": [1.27, 1]}
const LAB_SET := {"bandolier": [0.13, -0.03, 6.92], "boiler_room": [0.53, 1.43, 5.04], "deep_fryer": [0.17, 2.16, 2.6], "freezer": [2.91, 3.37, 4.57], "glacier": [1.25, 1.51, 2.59], "grease": [0.71, 0.89, 2.0], "hellmouth": [0.82, 1.26, 3.19], "hot_plate": [-0.09, 0.03, 2.26], "last_call": [0.89, 0.95, 2.92], "meltdown": [0.96, 1.31, 2.13], "moonshine_run": [0.24, 1.96, 6.92], "nutcracker": [0.58, 1.1, 4.79], "oven_mitts": [7.91, 9.48, 12.79], "potluck": [1.44, 2.91, 5.23], "slow_cooker": [0.19, 1.09, 1.64], "tesla": [1.14, 2.77, 3.62], "test_kitchen": [3.13, 4.12, 5.87], "whole_hog": [0.27, 0.23, 0.66]}                    # set -> [3 pieces, 4, 5], over none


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
