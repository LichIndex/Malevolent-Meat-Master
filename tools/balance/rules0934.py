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


def apply():
    R.RULES.setdefault("rules", {}).update(RULES)
    R.RULES.setdefault("archetypes", {}).update(ARCH)
    R.RULES.setdefault("keystones", {}).update(KEYS)
