"""v0.9.34: the rules settled so far in the lab, as job overrides on top of relab0924.RULES.
apply() mutates relab0924.RULES in place (every tool that copies it then carries them)."""
import relab0924 as R


def ln(stat, amount, benefit=True):
    return {"stat": stat, "amount": amount, "step": 0.0, "benefit": benefit}


RULES = {"FAR_FROM": 450.0, "SET_FREE_LANE": True}
ARCH = {   # step 2b: lanes lifted to their slot's best
    "lance": {"primary_mult": 1.2, "lines": [ln("burn_pct", 0.4), ln("cone_pct", -0.6, False)], "mechanics": {"far_bonus": 1.1}},
    "fan": {"lines": [ln("cone_pct", 0.5), ln("heat_pct", 0.1, False)], "mechanics": {"fan_bonus": 0.9}},
    "accumulator": {"primary_mult": 1.0, "mechanics": {"accum_bonus": 1.25, "accum_seconds": 3.0}},
    "siphon": {"primary_mult": 1.2, "lines": [ln("range_pct", 0.1)], "mechanics": {"fire_regen": 1.0}},
    "flash": {"primary_mult": 0.5, "lines": [ln("burn_pct", -0.3, False)], "mechanics": {"flash_bonus": 0.55}},
}


KEYS = {   # step 3: keystones (lab knobs in run.gd: "gatling" scales its stacks, "flashpoint" its size, "flash_close" what it adds up close)
    "gatling_drum": {"mechanics": {"gatling": 0.6}},
    "flashpoint": {"mechanics": {"flashpoint": 0.875, "flash_close": 1.8}},
    "fever_grip": {"mechanics": {"fever": 5.0}},
}
# Long Tom (the Lancer keystone, prototyped on the Fever Grip's slot in keys0934.PROTO["lt25"]): beyond the
# long-range line stacks hit x3.5, nearer x0.6.


# Step 4 (layers0934 variant A4): affix ranges x0.5 except Bulging, Cooled and Searing (applied when a kit is made:
# layers0934.aff), a set's stat lines by its pieces' tier, and a plain per-piece bonus on every stack.
AFF_SCALE = 0.5
AFF_KEEP = ["bulging", "cooled", "searing"]
SET_RULES = {"SET_TIER_LINES": [0.0, 0.3, 0.45, 0.65, 0.85, 1.0], "SET_PIECE_BONUS": [0.0, 0.03, 0.05, 0.08, 0.11, 0.14]}
# Step 3b: three new keystones in place of Afterburner, Blood Line and Backdraft Ring (keys0934.PROTO):
#   Feeding Frenzy (nozzle, "ff10"): +10% on every stack a kill (an elite counts five), up to +250%; the streak
#     drains 4 a second after 2 s without a kill. Cone +80%.
#   Reaction Chamber (pump, "rc6"): +600% reaction power, +20% heat.
#   Can Opener (line, "co13"): every pool takes the fuel's best multiplier, x1.3.


def apply():
    R.RULES.setdefault("rules", {}).update(RULES)
    R.RULES.setdefault("archetypes", {}).update(ARCH)
    R.RULES.setdefault("keystones", {}).update(KEYS)
