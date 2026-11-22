class_name ScoreFit
## v0.9.86: the score's fit: what the sheet cannot see of a kit (set mechanics, keystones, exotics,
## mutations), as multipliers on its power, and the line from power to the threat it holds.
## WRITTEN BY tools/balance/score0986.py fit, from the lab's flights of finished Showroom builds. Not by hand.
## Every W_ value is a natural log of a power multiplier (0.1 is about +10% power).

const FITTED := "2026-11-22"
const RUNS := 1872
const SLOPE := 0.6500                # log(toughness where the pig dies) = SLOPE x log(power) + ICPT: the game's own line
const ICPT := -0.1200                # (Balance.CREW_HOLD_SLOPE and _ICPT, v0.7.0); the fit is the W_ tables, on top of it
const UNDER := 6.42                   # the Shoggoth is forced home this far under where the pig would die
const SPREAD := 2.42                  # the fit's spread on the Showroom's finished builds, in threat levels (one standard deviation)
const SPREAD_NEW := 3.41              # and on a build the lab has not flown (each build left out in turn)
const W_SET := {"bandolier": [0.1829, 0.3658, 0.6138, 0.6138], "boiler_room": [0.3955, 0.7909, 0.9623, 1.4345], "deep_fryer": [1.0749, 2.1497, 2.7136, 4.2334], "freezer": [0.9561, 1.9122, 2.654, 4.6772], "glacier": [0.7261, 1.4522, 1.6722, 1.8233], "grease": [0.7548, 1.5096, 1.6945, 3.3334], "hellmouth": [1.176, 2.352, 2.6273, 3.4643], "hot_plate": [0.7612, 1.5224, 1.7447, 2.3762], "last_call": [0.4091, 0.8181, 1.0341, 1.8605], "meltdown": [0.9027, 1.8053, 2.1498, 2.9438], "moonshine_run": [0.3837, 0.7675, 1.0829, 3.936], "nutcracker": [0.1986, 0.3972, 0.6277, 0.6277], "oven_mitts": [1.0854, 2.1707, 2.9779, 5.2355], "potluck": [0.4391, 0.8782, 1.3606, 1.944], "slow_cooker": [0.8628, 1.7256, 1.9035, 2.8455], "tesla": [0.7102, 1.4203, 1.9974, 2.7658], "test_kitchen": [0.5764, 1.1528, 2.0077, 3.3247], "whole_hog": [0.9276, 1.8552, 2.0111, 3.0663]}                    # set -> [2 pieces, 3, 4, 5]
const W_SET_ANY := [0.6957, 1.3914, 1.7686, 2.7775]
const W_KEY := {"can_opener": 0.272, "double_distill": 0.0327, "feeding_frenzy": 0.5515, "fever_grip": 0.8941, "flashpoint": 1.0209, "gatling_drum": 1.4131, "reaction_chamber": 0.6674}
const W_KEY_ANY := 0.6931
const W_EXO := {"exo_fryer_shroud_1": 1.3999, "exo_hooch_chassis_3": 1.14, "exo_hooch_nozzle_3": 0.9449, "exo_hooch_shroud_1": 0.7695, "exo_ion_igniter_3": 0.8434, "exo_ion_pump_2": 0.9914, "exo_ion_shroud_1": 1.1588, "exo_lard_chassis_3": 0.8979, "exo_lard_line_3": 0.7564, "exo_lard_shroud_1": 1.1324, "exo_napalm_chassis_3": 0.8597, "exo_napalm_filter_2": 1.8098, "exo_napalm_shroud_1": 1.5552, "exo_rad_chassis_3": 0.9155, "exo_rad_nozzle_3": 0.5789, "exo_thermite_chassis_3": 0.723, "exo_thermite_filter_2": 0.9561, "exo_thermite_igniter_3": 0.9736, "exo_thermite_nozzle_3": 1.1138, "exo_thermite_shroud_1": 0.8098}
const W_EXO_ANY := 1.0165
const W_BEH := {"anvil": 0.0481, "backfire": 0.098, "chill": 0.3144, "cull": 0.0, "deadeye": 0.1388, "dregs": 0.0955, "fixated": 0.4161, "marked": 0.2754, "opportunist": 0.2441, "overkill": 0.0, "pent_up": 0.0212, "primed": 0.0, "spread": 0.1881, "steady": 0.0008, "toxic": 0.1781, "volatile": 0.2389}
const W_BEH_ANY := 0.1141
## What the lab measured directly, in threat levels: the same finished kit with the thing and without, and the builds
## it was flown on. (The guide shows these. The W_ tables are the score's fitted weights.)
const LAB_BEH := {"anvil": [0.0, 36], "backfire": [0.14, 36], "chill": [0.59, 36], "cull": [0.21, 36], "deadeye": [0.23, 36], "dregs": [0.31, 36], "fixated": [1.0, 36], "marked": [0.59, 36], "opportunist": [0.15, 36], "overkill": [0.27, 36], "pent_up": [0.06, 36], "primed": [0.09, 36], "spread": [0.65, 36], "steady": [-0.05, 36], "toxic": [0.2, 36], "volatile": [0.06, 36]}
const LAB_KEY := {"can_opener": [1.72, 5], "double_distill": [0.05, 1], "feeding_frenzy": [0.0, 3], "fever_grip": [2.47, 5], "flashpoint": [2.38, 13], "gatling_drum": [4.0, 7], "reaction_chamber": [0.35, 2]}
const LAB_EXO := {"exo_fryer_shroud_1": [6.31, 4], "exo_hooch_chassis_3": [3.22, 2], "exo_hooch_nozzle_3": [0.64, 2], "exo_hooch_shroud_1": [2.1, 1], "exo_ion_igniter_3": [0.91, 1], "exo_ion_pump_2": [1.81, 1], "exo_ion_shroud_1": [3.22, 2], "exo_lard_chassis_3": [0.3, 1], "exo_lard_line_3": [4.9, 2], "exo_lard_shroud_1": [1.89, 2], "exo_napalm_chassis_3": [3.71, 3], "exo_napalm_filter_2": [12.61, 1], "exo_napalm_shroud_1": [5.84, 3], "exo_rad_chassis_3": [1.71, 3], "exo_rad_nozzle_3": [-0.54, 1], "exo_thermite_chassis_3": [0.7, 2], "exo_thermite_filter_2": [0.35, 1], "exo_thermite_igniter_3": [-0.01, 1], "exo_thermite_nozzle_3": [2.47, 2], "exo_thermite_shroud_1": [1.28, 1]}
const LAB_SET := {"bandolier": [0.23, 0.37, 1.52], "boiler_room": [0.06, 0.09, 3.05], "deep_fryer": [1.12, 3.55, 3.36], "freezer": [1.75, 5.04, 5.65], "glacier": [1.77, 2.1, 3.72], "grease": [2.14, 2.1, 7.11], "hellmouth": [2.28, 2.59, 4.5], "hot_plate": [0.07, 0.04, 3.92], "last_call": [0.36, 0.29, 6.07], "meltdown": [0.78, 1.54, 2.37], "moonshine_run": [0.38, 1.21, 10.43], "nutcracker": [0.11, 0.13, 2.77], "oven_mitts": [6.23, 10.05, 10.93], "potluck": [1.66, 3.51, 9.04], "slow_cooker": [0.83, 1.0, 1.21], "tesla": [1.03, 3.27, 4.39], "test_kitchen": [2.25, 6.3, 10.18], "whole_hog": [0.77, 0.26, 1.11]}                    # set -> [3 pieces, 4, 5], over none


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
