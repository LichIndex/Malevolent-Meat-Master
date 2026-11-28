class_name ScoreFit
## v0.9.86: the score's fit: what the sheet cannot see of a kit (set mechanics, keystones, exotics,
## mutations), as multipliers on its power, and the line from power to the threat it holds.
## WRITTEN BY tools/balance/score0986.py fit, from the lab's flights of finished Showroom builds. Not by hand.
## Every W_ value is a natural log of a power multiplier (0.1 is about +10% power).

const FITTED := "2026-11-22"
const RUNS := 2880
const SLOPE := 0.6500                # log(toughness where the pig dies) = SLOPE x log(power) + ICPT: the game's own line
const ICPT := -0.1200                # (Balance.CREW_HOLD_SLOPE and _ICPT, v0.7.0); the fit is the W_ tables, on top of it
const UNDER := 6.40                   # the Shoggoth is forced home this far under where the pig would die
const SPREAD := 2.84                  # the fit's spread on the Showroom's finished builds, in threat levels (one standard deviation)
const SPREAD_NEW := 3.68              # and on a build the lab has not flown (each build left out in turn)
const W_SET := {"bandolier": [0.0, 0.0, 0.0, 0.1514], "boiler_room": [0.2584, 0.5167, 0.6797, 1.6343], "deep_fryer": [1.2031, 2.4063, 3.2309, 4.2116], "freezer": [0.9396, 1.8793, 2.514, 4.2418], "glacier": [0.6009, 1.2017, 1.3368, 1.7311], "grease": [0.7972, 1.5943, 1.6689, 3.1782], "hellmouth": [1.3327, 2.6655, 3.0045, 3.539], "hot_plate": [0.9532, 1.9064, 1.9721, 2.2639], "last_call": [0.1195, 0.239, 0.5026, 1.5718], "meltdown": [0.8409, 1.6817, 1.9733, 2.6642], "moonshine_run": [0.0691, 0.1383, 0.5267, 3.6826], "nutcracker": [0.0, 0.0, 0.0, 0.4225], "oven_mitts": [1.5248, 3.0496, 4.1411, 5.8439], "potluck": [0.1403, 0.2806, 0.804, 1.6768], "slow_cooker": [0.7472, 1.4943, 1.734, 2.5596], "tesla": [0.5747, 1.1493, 1.7677, 2.5434], "test_kitchen": [0.5254, 1.0507, 1.8385, 3.2381], "whole_hog": [0.8791, 1.7582, 1.8643, 2.7116]}                    # set -> [2 pieces, 3, 4, 5]
const W_SET_ANY := [0.6097, 1.2195, 1.5982, 2.6592]
const W_KEY := {"can_opener": 0.359, "double_distill": 0.0, "feeding_frenzy": 0.0712, "fever_grip": 0.6002, "flashpoint": 1.17, "gatling_drum": 1.4752, "reaction_chamber": 0.6186}
const W_KEY_ANY := 0.5556
const W_EXO := {"exo_fryer_shroud_1": 1.5914, "exo_hooch_chassis_3": 1.3303, "exo_hooch_nozzle_3": 0.7645, "exo_hooch_shroud_1": 0.7941, "exo_ion_igniter_3": 0.874, "exo_ion_pump_2": 1.1776, "exo_ion_shroud_1": 1.0243, "exo_lard_chassis_3": 0.7873, "exo_lard_line_3": 0.8377, "exo_lard_shroud_1": 1.2836, "exo_napalm_chassis_3": 0.8028, "exo_napalm_filter_2": 3.1124, "exo_napalm_shroud_1": 2.0479, "exo_rad_chassis_3": 1.0807, "exo_rad_nozzle_3": 0.2289, "exo_thermite_chassis_3": 0.7251, "exo_thermite_filter_2": 1.0947, "exo_thermite_igniter_3": 1.0433, "exo_thermite_nozzle_3": 1.0864, "exo_thermite_shroud_1": 0.7486}
const W_EXO_ANY := 1.1218
const W_BEH := {"anvil": 0.0531, "backfire": 0.049, "chill": 0.3934, "cull": 0.0, "deadeye": 0.2489, "dregs": 0.0704, "fixated": 0.4906, "marked": 0.2484, "opportunist": 0.3763, "overkill": 0.0, "pent_up": 0.0111, "primed": 0.0, "spread": 0.2009, "steady": 0.0009, "toxic": 0.1736, "volatile": 0.2775}
const W_BEH_ANY := 0.1205
## What the lab measured directly, in threat levels: the same finished kit with the thing and without, and the builds
## it was flown on. (The guide shows these. The W_ tables are the score's fitted weights.)
const LAB_BEH := {"anvil": [0.0, 36], "backfire": [0.14, 36], "chill": [0.59, 36], "cull": [0.21, 36], "deadeye": [0.23, 36], "dregs": [0.31, 36], "fixated": [1.0, 36], "marked": [0.59, 36], "opportunist": [0.15, 36], "overkill": [0.27, 36], "pent_up": [0.06, 36], "primed": [0.09, 36], "spread": [0.65, 36], "steady": [-0.05, 36], "toxic": [0.2, 36], "volatile": [0.06, 36]}
const LAB_KEY := {"can_opener": [2.52, 5], "double_distill": [0.87, 1], "feeding_frenzy": [0.21, 3], "fever_grip": [1.72, 5], "flashpoint": [2.85, 13], "gatling_drum": [3.74, 7], "reaction_chamber": [-0.13, 2]}
const LAB_EXO := {"exo_fryer_shroud_1": [5.6, 4], "exo_hooch_chassis_3": [3.11, 2], "exo_hooch_nozzle_3": [0.45, 2], "exo_hooch_shroud_1": [2.56, 1], "exo_ion_igniter_3": [0.96, 1], "exo_ion_pump_2": [2.52, 1], "exo_ion_shroud_1": [2.94, 2], "exo_lard_chassis_3": [2.43, 1], "exo_lard_line_3": [5.61, 2], "exo_lard_shroud_1": [2.7, 2], "exo_napalm_chassis_3": [3.67, 3], "exo_napalm_filter_2": [16.37, 1], "exo_napalm_shroud_1": [7.13, 3], "exo_rad_chassis_3": [2.77, 3], "exo_rad_nozzle_3": [0.07, 1], "exo_thermite_chassis_3": [1.58, 2], "exo_thermite_filter_2": [1.16, 1], "exo_thermite_igniter_3": [0.63, 1], "exo_thermite_nozzle_3": [2.31, 2], "exo_thermite_shroud_1": [1.84, 1]}
const LAB_SET := {"bandolier": [0.39, 0.47, 4.65], "boiler_room": [0.28, 0.82, 3.67], "deep_fryer": [1.49, 4.51, 4.1], "freezer": [2.13, 4.08, 6.26], "glacier": [1.43, 1.84, 3.81], "grease": [0.98, 1.01, 5.27], "hellmouth": [1.75, 2.57, 4.54], "hot_plate": [1.66, 1.42, 4.18], "last_call": [0.26, 0.79, 5.13], "meltdown": [0.87, 1.51, 2.78], "moonshine_run": [0.11, 1.37, 9.45], "nutcracker": [0.72, 0.71, 3.89], "oven_mitts": [7.61, 11.42, 14.58], "potluck": [1.62, 3.33, 7.75], "slow_cooker": [0.54, 1.55, 2.63], "tesla": [1.22, 3.11, 4.24], "test_kitchen": [2.68, 5.24, 9.76], "whole_hog": [0.42, 0.33, 0.94]}                    # set -> [3 pieces, 4, 5], over none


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
