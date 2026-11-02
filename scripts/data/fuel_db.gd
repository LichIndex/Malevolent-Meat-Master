class_name FuelDB
extends RefCounted
## Fuels, the stills that unlock them, and still attachments.
## A fuel exists once its still is built. Still blueprints are found at
## destinations (blueprint.dest at blueprint.threat). The still issues the
## fuel's signature tank and sets its in-run regen.

## dmg = base damage per stack per tick. mult_* = FINAL multipliers per pool.
## burn = multiplier on stack duration. heat = heat rating per unit fired.
static var FUELS: Dictionary = {     # a static var so the balance lab can try new numbers in memory
	"fuel_lard": {
		"name": "Rendered Lard", "dmg": 1.0, "mult_health": 1.0, "mult_shield": 0.5, "mult_armor": 0.5,
		"burn": 1.0, "heat": 0.6, "color": "e8c070",
		"still": "Rendering Kettle", "tank": "Greasy Oil Can", "art_still": "still_lard", "art_tank": "tank_lard",
		"blueprint": {}, "build_cost": {},
		"desc": "Rendered from... best not to ask. Sticks to flesh, slides off metal."},
	"fuel_napalm": {
		"name": "Swamp Napalm", "dmg": 0.85, "mult_health": 1.35, "mult_shield": 0.4, "mult_armor": 0.5,
		"burn": 1.6, "heat": 0.8, "color": "9cbf4a",
		"still": "Bog-Gas Fermenter", "tank": "Swamp Bladder Jug", "art_still": "still_napalm", "art_tank": "tank_napalm",
		"blueprint": {"dest": "sewer_delta", "threat": 4}, "build_cost": {"cash": 600, "chem": 15, "bits": 10},
		"desc": "Gelled bog-gas. Burns forever, mostly on meat."},
	"fuel_thermite": {
		"name": "Thermite Slurry", "dmg": 1.1, "mult_health": 0.7, "mult_shield": 0.6, "mult_armor": 2.0,
		"burn": 0.8, "heat": 1.2, "color": "ff7a3a",
		"still": "Crucible Furnace", "tank": "Crucible Canister", "art_still": "still_thermite", "art_tank": "tank_thermite",
		"blueprint": {"dest": "rust_flats", "threat": 4}, "build_cost": {"cash": 900, "chem": 20, "scrap": 25},
		"desc": "Eats through scrap plating like it owes money."},
	"fuel_ion": {
		"name": "Ion Gel", "dmg": 1.0, "mult_health": 0.7, "mult_shield": 2.2, "mult_armor": 0.6,
		"burn": 0.9, "heat": 1.0, "color": "4fe0ff",
		"still": "Capacitor Stack", "tank": "Glowing Battery Cell", "art_still": "still_ion", "art_tank": "tank_ion",
		"blueprint": {"dest": "glow_crater", "threat": 4}, "build_cost": {"cash": 900, "chem": 35},
		"desc": "Crackling blue goop. Pops rad-shields like soap bubbles."},
	"fuel_hooch": {
		"name": "Rocket Hooch", "dmg": 1.7, "mult_health": 1.1, "mult_shield": 1.1, "mult_armor": 1.1,
		"burn": 0.6, "heat": 1.5, "color": "f6f0d0",
		"still": "Copper Moonshine Still", "tank": "Finned Moonshine Jug", "art_still": "still_hooch", "art_tank": "tank_hooch",
		"blueprint": {"dest": "outskirts", "threat": 8}, "build_cost": {"cash": 3500, "chem": 60, "scrap": 40, "bits": 40},
		"desc": "Triple-distilled. Do not drink. Okay, maybe a sip."},
}

const ORDER := ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch"]

## Still plot sub-slots: 0-1 regen, 2-3 tuning. Slot i opens at still level i + 1.
const SUBSLOT_KINDS := ["regen", "regen", "tuning", "tuning"]

const ATTACHMENTS := {
	"drip_feeder":   {"kind": "regen",  "name": "Drip Feeder",    "per_level": 1.0,  "stat": "regen_flat",
					  "desc": "+1.0 fuel regen/s per level", "cost": {"cash": [150, 1.7], "chem": 4}},
	"potency_mixer": {"kind": "tuning", "name": "Potency Mixer",  "per_level": 0.08, "stat": "potency_pct",
					  "desc": "+8% stack damage per level", "cost": {"cash": [250, 1.8], "chem": 6}},
	"thickener":     {"kind": "tuning", "name": "Gel Thickener",  "per_level": 0.10, "stat": "burn_pct",
					  "desc": "+10% burn duration per level", "cost": {"cash": [250, 1.8], "bits": 6}},
	"breaker":       {"kind": "tuning", "name": "Breaker Catalyst", "per_level": 0.10, "stat": "breaker_pct",
					  "desc": "+10% vs shields and armor per level", "cost": {"cash": [300, 1.8], "scrap": 6}},
	"cool_runner":   {"kind": "tuning", "name": "Cool Runner",    "per_level": -0.08, "stat": "heat_pct",
					  "desc": "-8% heat per level", "cost": {"cash": [250, 1.8], "scrap": 4, "chem": 2}},
}

## Upgrade costs for a still's level and its tank's level.
const STILL_LEVEL_COST := {"cash": [150, 1.8], "chem": 5}
const TANK_LEVEL_COST := {"cash": [120, 1.75], "scrap": 5}


static func color_of(fuel_id: String) -> Color:
	return Color(FUELS.get(fuel_id, FUELS["fuel_lard"])["color"])
