class_name ReactionVisualDB
extends RefCounted
## Composable 7 Marks x 7 Fluid Pop Engines + 42 Bespoke Pair Twists for FireSim 2.0 (Stage 3).
## Purely visual metadata: combat math & cooldowns live in RunArchRules.

const CROWD_THROTTLE_WINDOW := 0.35
const CROWD_THROTTLE_SCALE := 0.45

## Layer 1: The 7 Persistent Mutant Marks (keyed by burning fuel `fa`).
## `kind` (1..7) drives `sprite_rim.gdshader` outer 1-2px silhouette patterns + peripheral FX + HP-bar pip.
const MARKS := {
	"fuel_lard": {
		"kind": 1, "name": "GREASE COAT", "pip": "GRS",
		"color": Color("ffb238"), "accent": Color("ffe39e"),
	},
	"fuel_napalm": {
		"kind": 2, "name": "TARRED", "pip": "TAR",
		"color": Color("8ce62e"), "accent": Color("2a3b12"),
	},
	"fuel_thermite": {
		"kind": 3, "name": "SLAGGED", "pip": "SLG",
		"color": Color("ff7b29"), "accent": Color("fff6d6"),
	},
	"fuel_ion": {
		"kind": 4, "name": "MAGNETIZED", "pip": "MAG",
		"color": Color("4ce8ff"), "accent": Color("d6fbff"),
	},
	"fuel_hooch": {
		"kind": 5, "name": "FUMING", "pip": "FUM",
		"color": Color("5c9eff"), "accent": Color("b8dcff"),
	},
	"fuel_rad": {
		"kind": 6, "name": "IRRADIATED", "pip": "RAD",
		"color": Color("9cff2e"), "accent": Color("e5ff99"),
	},
	"fuel_fryer": {
		"kind": 7, "name": "BASTED", "pip": "BST",
		"color": Color("ffd84d"), "accent": Color("fffbe0"),
	},
}

## Layer 2: The 7 Fluid-Coupled Pop Engines (keyed by landing trigger fuel `fb`).
## `imp_kind` maps to `fire_impulse.gdshader` (0=radial, 1=cone, 2=column, 3=pinch, 4=slump, 5=vortex).
const POP_ENGINES := {
	"fuel_lard": {
		"engine": 1, "name": "Spatter", "imp_kind": 0, "imp_vel": 1.10, "imp_heat": 0.95,
		"radius": 30.0, "scar_wet": 0.85, "scar_coal": 0.72, "rx_kind": 1,
	},
	"fuel_napalm": {
		"engine": 2, "name": "Gel Eruption", "imp_kind": 2, "imp_vel": 1.20, "imp_heat": 1.15,
		"radius": 52.0, "scar_wet": 0.95, "scar_coal": 0.88, "rx_kind": 3,
	},
	"fuel_thermite": {
		"engine": 3, "name": "Slag Blast", "imp_kind": 2, "imp_vel": 1.35, "imp_heat": 1.30,
		"radius": 42.0, "scar_wet": 0.35, "scar_coal": 1.00, "rx_kind": 7,
	},
	"fuel_ion": {
		"engine": 4, "name": "Arc Jolt", "imp_kind": 3, "imp_vel": 1.25, "imp_heat": 1.05,
		"radius": 44.0, "scar_wet": 0.20, "scar_coal": 0.82, "rx_kind": 2,
	},
	"fuel_hooch": {
		"engine": 5, "name": "Flashover", "imp_kind": 0, "imp_vel": 1.45, "imp_heat": -0.62,
		"radius": 64.0, "scar_wet": 0.18, "scar_coal": 0.78, "rx_kind": 4,
	},
	"fuel_rad": {
		"engine": 6, "name": "Fallout Pulse", "imp_kind": 4, "imp_vel": 1.15, "imp_heat": 1.00,
		"radius": 44.0, "scar_wet": 0.88, "scar_coal": 0.92, "rx_kind": 5,
	},
	"fuel_fryer": {
		"engine": 7, "name": "Boil-Over", "imp_kind": 0, "imp_vel": 1.25, "imp_heat": 1.15,
		"radius": 46.0, "scar_wet": 0.82, "scar_coal": 0.84, "rx_kind": 9,
	},
}

## Layer 3: All 42 Bespoke Ordered Pair Twists (keyed by `pair_id` from `RunArchRules.PAIRS_42`).
## `rx_kind` 1..14 selects Crunch-Ink shader geometry in `fire_render.gdshader`:
##   1=spatter_ring, 2=lightning_fork, 3=flame_column, 4=flashover_nova, 5=geiger_ripples,
##   6=tar_tendrils, 7=slag_pillar, 8=x_shatter_cross, 9=boiling_clusters, 10=firestorm_vortex,
##   11=shaped_charge_cone, 12=weld_lock_bar, 13=steam_quench_plume, 14=flambe_sheet
const PAIR_TWISTS := {
	# --- LARD BURNING (Grease Coat) ---
	"tar":              {"fa": "fuel_lard", "fb": "fuel_napalm",   "twist": "tar_bind",       "rx_kind": 6,  "imp_kind": 5, "r_mult": 1.05, "link": "glob"},
	"sear":             {"fa": "fuel_lard", "fb": "fuel_thermite", "twist": "anvil_sear",     "rx_kind": 7,  "imp_kind": 2, "r_mult": 1.10, "link": "spark"},
	"live_wire":        {"fa": "fuel_lard", "fb": "fuel_ion",      "twist": "ground_arc",     "rx_kind": 2,  "imp_kind": 3, "r_mult": 1.18, "link": "ground_bolt"},
	"chip_pan":         {"fa": "fuel_lard", "fb": "fuel_hooch",    "twist": "kitchen_plume",  "rx_kind": 14, "imp_kind": 2, "r_mult": 1.22, "link": "flare"},
	"marrow":           {"fa": "fuel_lard", "fb": "fuel_rad",      "twist": "age_surge",      "rx_kind": 5,  "imp_kind": 4, "r_mult": 1.08, "link": "mote"},
	"double_dip":       {"fa": "fuel_lard", "fb": "fuel_fryer",    "twist": "twin_boil",      "rx_kind": 9,  "imp_kind": 0, "r_mult": 1.12, "link": "oil"},

	# --- NAPALM BURNING (Tarred) ---
	"grease_trap":      {"fa": "fuel_napalm", "fb": "fuel_lard",     "twist": "tri_spatter",    "rx_kind": 1,  "imp_kind": 0, "r_mult": 1.10, "link": "spatter"},
	"weld":             {"fa": "fuel_napalm", "fb": "fuel_thermite", "twist": "weld_seam",      "rx_kind": 12, "imp_kind": 3, "r_mult": 1.08, "link": "spark"},
	"ball_lightning":   {"fa": "fuel_napalm", "fb": "fuel_ion",      "twist": "plasma_orb",     "rx_kind": 2,  "imp_kind": 5, "r_mult": 1.20, "link": "orb_bolt"},
	"inferno":          {"fa": "fuel_napalm", "fb": "fuel_hooch",    "twist": "firestorm",      "rx_kind": 10, "imp_kind": 5, "r_mult": 1.25, "link": "inferno"},
	"hot_smoke":        {"fa": "fuel_napalm", "fb": "fuel_rad",      "twist": "rad_smoke",      "rx_kind": 5,  "imp_kind": 2, "r_mult": 1.14, "link": "rad_glob"},
	"boil_over":        {"fa": "fuel_napalm", "fb": "fuel_fryer",    "twist": "napalm_boil",    "rx_kind": 9,  "imp_kind": 2, "r_mult": 1.18, "link": "napalm_oil"},

	# --- THERMITE BURNING (Slagged) ---
	"basting":          {"fa": "fuel_thermite", "fb": "fuel_lard",   "twist": "molten_baste",   "rx_kind": 1,  "imp_kind": 0, "r_mult": 1.05, "link": "spatter"},
	"slag_coat":        {"fa": "fuel_thermite", "fb": "fuel_napalm", "twist": "slag_mantle",    "rx_kind": 3,  "imp_kind": 2, "r_mult": 1.12, "link": "glob"},
	"thermal_shock":    {"fa": "fuel_thermite", "fb": "fuel_ion",    "twist": "x_shatter",      "rx_kind": 8,  "imp_kind": 3, "r_mult": 1.24, "link": "bolt"},
	"breaching_charge": {"fa": "fuel_thermite", "fb": "fuel_hooch",  "twist": "shaped_charge",  "rx_kind": 11, "imp_kind": 1, "r_mult": 1.30, "link": "lance"},
	"hot_core":         {"fa": "fuel_thermite", "fb": "fuel_rad",    "twist": "reactor_core",   "rx_kind": 5,  "imp_kind": 3, "r_mult": 1.15, "link": "mote"},
	"quench":           {"fa": "fuel_thermite", "fb": "fuel_fryer",  "twist": "steam_quench",   "rx_kind": 13, "imp_kind": 2, "r_mult": 1.16, "link": "oil"},

	# --- ION GEL BURNING (Magnetized) ---
	"short_fat":        {"fa": "fuel_ion", "fb": "fuel_lard",     "twist": "spark_globs",    "rx_kind": 1,  "imp_kind": 0, "r_mult": 1.08, "link": "spark_glob"},
	"plasma_gel":       {"fa": "fuel_ion", "fb": "fuel_napalm",   "twist": "plasma_dome",    "rx_kind": 10, "imp_kind": 0, "r_mult": 1.28, "link": "bolt"},
	"arc_weld":         {"fa": "fuel_ion", "fb": "fuel_thermite", "twist": "twin_weld",      "rx_kind": 12, "imp_kind": 3, "r_mult": 1.22, "link": "bolt"},
	"vapour_arc":       {"fa": "fuel_ion", "fb": "fuel_hooch",    "twist": "stun_nova",      "rx_kind": 4,  "imp_kind": 0, "r_mult": 1.28, "link": "bolt"},
	"isotope_arc":      {"fa": "fuel_ion", "fb": "fuel_rad",      "twist": "isotope_bolt",   "rx_kind": 2,  "imp_kind": 3, "r_mult": 1.18, "link": "arc"},
	"arc_fry":          {"fa": "fuel_ion", "fb": "fuel_fryer",    "twist": "electro_fry",    "rx_kind": 9,  "imp_kind": 0, "r_mult": 1.20, "link": "spark_oil"},

	# --- HOOCH BURNING (Fuming) ---
	"grease_fire":      {"fa": "fuel_hooch", "fb": "fuel_lard",     "twist": "blue_spatter",   "rx_kind": 1,  "imp_kind": 0, "r_mult": 1.14, "link": "blue_glob"},
	"sterno":           {"fa": "fuel_hooch", "fb": "fuel_napalm",   "twist": "sterno_column",  "rx_kind": 3,  "imp_kind": 2, "r_mult": 1.16, "link": "flare"},
	"blowtorch":        {"fa": "fuel_hooch", "fb": "fuel_thermite", "twist": "cutting_lance",  "rx_kind": 11, "imp_kind": 1, "r_mult": 1.26, "link": "lance"},
	"arc_flash":        {"fa": "fuel_hooch", "fb": "fuel_ion",      "twist": "uv_arc_flash",   "rx_kind": 2,  "imp_kind": 0, "r_mult": 1.20, "link": "bolt"},
	"spiked":           {"fa": "fuel_hooch", "fb": "fuel_rad",      "twist": "geiger_spike",   "rx_kind": 5,  "imp_kind": 4, "r_mult": 1.16, "link": "mote"},
	"flash_fry":        {"fa": "fuel_hooch", "fb": "fuel_fryer",    "twist": "wok_hei",        "rx_kind": 14, "imp_kind": 2, "r_mult": 1.24, "link": "oil"},

	# --- RAD SYRUP BURNING (Irradiated) ---
	"tallow_shield":    {"fa": "fuel_rad", "fb": "fuel_lard",     "twist": "tallow_coat",      "rx_kind": 1,  "imp_kind": 0, "r_mult": 1.08, "link": "spatter"},
	"fallout_gel":      {"fa": "fuel_rad", "fb": "fuel_napalm",   "twist": "fallout_eruption", "rx_kind": 6,  "imp_kind": 4, "r_mult": 1.18, "link": "rad_glob"},
	"meltdown_core":    {"fa": "fuel_rad", "fb": "fuel_thermite", "twist": "demon_core",       "rx_kind": 8,  "imp_kind": 3, "r_mult": 1.26, "link": "spark"},
	"ionized":          {"fa": "fuel_rad", "fb": "fuel_ion",      "twist": "geiger_bolt",      "rx_kind": 2,  "imp_kind": 3, "r_mult": 1.16, "link": "arc"},
	"dirty_flash":      {"fa": "fuel_rad", "fb": "fuel_hooch",    "twist": "dirty_bomb",       "rx_kind": 10, "imp_kind": 0, "r_mult": 1.28, "link": "rad_glob"},
	"baked_in":         {"fa": "fuel_rad", "fb": "fuel_fryer",    "twist": "rad_baste",        "rx_kind": 9,  "imp_kind": 4, "r_mult": 1.15, "link": "oil"},

	# --- FRYER OIL BURNING (Basted) ---
	"deep_baste":       {"fa": "fuel_fryer", "fb": "fuel_lard",     "twist": "heavy_baste",   "rx_kind": 1,  "imp_kind": 0, "r_mult": 1.12, "link": "spatter"},
	"glaze":            {"fa": "fuel_fryer", "fb": "fuel_napalm",   "twist": "caramel_glaze", "rx_kind": 3,  "imp_kind": 2, "r_mult": 1.14, "link": "glob"},
	"temper_oil":       {"fa": "fuel_fryer", "fb": "fuel_thermite", "twist": "oil_temper",    "rx_kind": 13, "imp_kind": 2, "r_mult": 1.18, "link": "spark"},
	"spitting_oil":     {"fa": "fuel_fryer", "fb": "fuel_ion",      "twist": "spit_volley",   "rx_kind": 9,  "imp_kind": 0, "r_mult": 1.18, "link": "spark_oil"},
	"flambe":           {"fa": "fuel_fryer", "fb": "fuel_hooch",    "twist": "flambe_sheet",  "rx_kind": 14, "imp_kind": 0, "r_mult": 1.26, "link": "flambe"},
	"rancid_glow":      {"fa": "fuel_fryer", "fb": "fuel_rad",      "twist": "rancid_boil",   "rx_kind": 5,  "imp_kind": 4, "r_mult": 1.14, "link": "mote"},
}


static func mark_info(fuel_id: String) -> Dictionary:
	return MARKS.get(fuel_id, {})


static func pop_info(fuel_id: String) -> Dictionary:
	return POP_ENGINES.get(fuel_id, POP_ENGINES["fuel_napalm"])


static func pair_spec(pair_id: String, fa := "", fb := "", fallback_fx := "") -> Dictionary:
	var tw: Dictionary = PAIR_TWISTS.get(pair_id, {})
	var use_fa := String(tw.get("fa", fa))
	var use_fb := String(tw.get("fb", fb))
	if use_fb == "":
		for f_cand in RunReactions.OF_FUEL:
			if String(RunReactions.OF_FUEL[f_cand]) == fallback_fx:
				use_fb = String(f_cand)
				break
	if use_fb == "":
		use_fb = "fuel_napalm"
	var pe: Dictionary = pop_info(use_fb)
	var mk: Dictionary = mark_info(use_fa)
	var col_a: Color = mk.get("color", FuelDB.color_of(use_fa) if use_fa != "" else Color.WHITE)
	var col_b: Color = MARKS.get(use_fb, {}).get("color", FuelDB.color_of(use_fb))
	var r_mult := float(tw.get("r_mult", 1.0))
	return {
		"pair_id": pair_id,
		"fa": use_fa,
		"fb": use_fb,
		"mark_kind": int(mk.get("kind", 0)),
		"pop_engine": int(pe.get("engine", 2)),
		"twist": String(tw.get("twist", fallback_fx)),
		"rx_kind": int(tw.get("rx_kind", pe.get("rx_kind", 3))),
		"imp_kind": int(tw.get("imp_kind", pe.get("imp_kind", 0))),
		"imp_vel": float(pe.get("imp_vel", 1.15)) * r_mult,
		"imp_heat": float(pe.get("imp_heat", 1.0)),
		"radius": float(pe.get("radius", 42.0)) * r_mult,
		"scar_wet": float(pe.get("scar_wet", 0.5)),
		"scar_coal": float(pe.get("scar_coal", 0.85)),
		"col_a": col_a,
		"col_b": col_b,
		"link": String(tw.get("link", fallback_fx if fallback_fx != "" else "arc")),
	}
