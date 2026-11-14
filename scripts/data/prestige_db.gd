class_name PrestigeDB
## v0.9.21: the prestige. A NEW TRUCK sells the truck and starts the Smokehouse over, keeping what the
## survey said (recipes, lane and still blueprints, the journal, the settings, the first five loadouts as
## custom orders, the cats bare) and paying HARRY BERRIES for how deep the career went. Berries are spent
## in the NEEDLESS COMPLEXITY EMPORIUM on two trees of buffs, each line with levels, a rising cost and a
## hard cap, and a few one-offs. Each New Truck is a SPICY LEVEL.
##
## A line: {name, tree, per (the bonus a level), levels, base (cost = max(1, round(base x 1.5^level))),
## fmt (the bonus as text, %s = the whole bonus), desc}. The bonuses are multipliers applied after every
## part, set, keystone and feast, inside the hard caps (Balance.CAP_*), so parts stay the way to get strong.

const LINES := {
	# the flamethrower
	"flow":      {"name": "Flow",            "tree": "gun",  "per": 0.015, "levels": 10, "base": 0.4,  "fmt": "+%s flow",              "desc": "More fuel units a second: more stacks, more heat."},
	"potency":   {"name": "Stack damage",    "tree": "gun",  "per": 0.015, "levels": 10, "base": 0.4,  "fmt": "+%s stack damage",      "desc": "Every burn stack hits harder."},
	"burn":      {"name": "Burn duration",   "tree": "gun",  "per": 0.02, "levels": 10, "base": 0.25, "fmt": "+%s burn duration",     "desc": "Stacks last longer before they expire."},
	"heat":      {"name": "Heat",            "tree": "gun",  "per": 0.015, "levels": 10, "base": 0.25, "fmt": "-%s heat per unit",     "desc": "Cooler firing. Counts inside the 70% heat floor with everything else."},
	"cool":      {"name": "Cooling",         "tree": "gun",  "per": 0.02, "levels": 10, "base": 0.25, "fmt": "+%s cooling",           "desc": "Heat shed a second."},
	"cap":       {"name": "Heat cap",        "tree": "gun",  "per": 0.02, "levels": 10, "base": 0.25, "fmt": "+%s heat cap",          "desc": "The gun holds more heat before it locks out."},
	"capacity":  {"name": "Tank capacity",   "tree": "gun",  "per": 0.03, "levels": 10, "base": 0.25, "fmt": "+%s tank capacity",     "desc": "Every tank is bigger."},
	"regen":     {"name": "Fuel regen",      "tree": "gun",  "per": 0.02, "levels": 10, "base": 0.25, "fmt": "+%s fuel regen",        "desc": "Tanks refill faster."},
	"range":     {"name": "Range",           "tree": "gun",  "per": 0.015, "levels": 10, "base": 0.25, "fmt": "+%s range",             "desc": "The flame reaches further (under the range cap)."},
	"swap":      {"name": "Swap time",       "tree": "gun",  "per": 0.02, "levels": 10, "base": 0.25, "fmt": "-%s swap time",         "desc": "Faster tank swaps (never under 0.25 s)."},
	"start_hp":  {"name": "Hit points",      "tree": "gun",  "per": 1.0,  "levels": 10, "base": 0.25, "fmt": "+%s HP",                "desc": "The pig starts every run with more hit points (10 at the start).", "flat": true},
	# the economy
	"meat":      {"name": "Meat value",      "tree": "eco",  "per": 0.02, "levels": 10, "base": 0.4,  "fmt": "+%s meat value",        "desc": "Every cut is worth more when it drops."},
	"price":     {"name": "Counter price",   "tree": "eco",  "per": 0.01, "levels": 10, "base": 0.25, "fmt": "+%s counter price",     "desc": "Every cut sells for more, on top of the counter's own levels."},
	"rep":       {"name": "Reputation",      "tree": "eco",  "per": 0.03, "levels": 10, "base": 0.25, "fmt": "+%s reputation and favor", "desc": "Reputation and favor come faster from every source."},
	"drops":     {"name": "Material drops",  "tree": "eco",  "per": 0.02, "levels": 10, "base": 0.25, "fmt": "+%s material drops",    "desc": "More materials and exotic materials from runs (storage caps still apply)."},
	"shards":    {"name": "Set favor",       "tree": "eco",  "per": 0.04, "levels": 10, "base": 0.25, "fmt": "+%s set favor",         "desc": "More favor from set pieces broken down and from Siamese and Blue cats (v0.9.26: it was Blueprint Shards)."},
	"pots":      {"name": "Pot speed",       "tree": "eco",  "per": 0.02, "levels": 10, "base": 0.25, "fmt": "+%s pot speed",         "desc": "Sauces brew faster (the farm follows the pots)."},
	"chef":      {"name": "The chef's cut",  "tree": "eco",  "per": 0.005, "levels": 10, "base": 0.25, "fmt": "-%s chef's cut",       "desc": "The chef takes less of every meat sale (6% at the start, 1% at the top)."},
	"crew":      {"name": "Crew hauls",      "tree": "eco",  "per": 0.03, "levels": 10, "base": 0.25, "fmt": "+%s crew hauls",        "desc": "The cats bring more home from every trip."},
	"flux":      {"name": "Contract favor",  "tree": "eco",  "per": 10.0, "levels": 10, "base": 0.4,  "fmt": "+%s favor a contract", "desc": "Contracts and bosses pay this much more favor for every Flux-worth they would have paid (v0.9.26: Flux is favor now).", "flat": true},
	"startcash": {"name": "A fuller wallet", "tree": "eco",  "per": 1000.0, "levels": 10, "base": 0.25, "fmt": "start with ◆%s",      "desc": "A new truck starts with Sprinkles in the till (◆10,000 at the top).", "flat": true},
}

## One-offs: bought once (keep_loadout three times), applied when a new truck starts.
const ONE_OFFS := {
	"farm":       {"name": "The farm comes along",  "cost": 20, "desc": "A new truck starts with the Mystery Meat Farm planted."},
	"eightball":  {"name": "The 8-Ball comes along", "cost": 10, "desc": "A new truck starts with the Magic 8-Ball hired and switched on."},
	"chef_cat":   {"name": "The chef comes along",  "cost": 15, "desc": "A new truck starts with a chef cat in the kitchen."},
	"rust":       {"name": "The Rust Flats are open", "cost": 10, "desc": "A new truck starts with the Rust Flats open."},
	"shed2":      {"name": "A head start in the yard", "cost": 15, "desc": "A new truck's Shed and Pantry start at level 2."},
	"loadout":    {"name": "One more loadout kept", "cost": 20, "desc": "One more saved loadout crosses a new truck as a custom order (6, 7, then 8).", "times": 3},
}

const LOADOUTS_KEPT := 5             # the first five saved loadouts cross as custom orders (plus the one-off)
const BERRIES_FROM := 10             # a map pays from threat 11 up
const UNLOCK_THREAT := 20            # a new truck is offered from best threat 20 (full pay)
## v0.9.29 (F3): the FIRST new truck is offered from FIRST_UNLOCK_THREAT with a smaller purse: below
## UNLOCK_THREAT it pays one Berry per 2 levels past FIRST_BERRIES_FROM at the best map (5 at 15, 7 at 19)
## and nothing from the other maps; from UNLOCK_THREAT on, the full pay as ever.
const FIRST_UNLOCK_THREAT := 15
const FIRST_BERRIES_FROM := 5


static func cost(id: String, level: int) -> int:
	var l: Dictionary = LINES[id]
	return maxi(1, int(round(float(l["base"]) * pow(1.5, level))))


## The whole line's cost, level 0 to the top.
static func line_total(id: String) -> int:
	var n := 0
	for i in int(LINES[id]["levels"]):
		n += cost(id, i)
	return n


static func bonus_text(id: String, level: int) -> String:
	var l: Dictionary = LINES[id]
	var v := float(l["per"]) * level
	var txt := ("%d" % int(round(v))) if bool(l.get("flat", false)) and float(l["per"]) >= 1.0 else (("%.1f" % v).trim_suffix(".0") if bool(l.get("flat", false)) else "%d%%" % int(round(v * 100.0)))
	if id == "startcash":
		txt = UITheme.grouped(int(v))
	return String(l["fmt"]) % txt


static func ids(tree: String) -> Array:
	var out := []
	for id in LINES:
		if String(LINES[id]["tree"]) == tree:
			out.append(id)
	return out


## Every line capped and every one-off bought.
static func shop_total() -> int:
	var n := 0
	for id in LINES:
		n += line_total(id)
	for id in ONE_OFFS:
		n += int(ONE_OFFS[id]["cost"]) * int(ONE_OFFS[id].get("times", 1))
	return n
