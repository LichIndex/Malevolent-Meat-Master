"""v0.9.0: writes the Showroom's 60 ads into scripts/data/build_ads.gd (the const ADS block).

    python3 tools/showroom/make_ads.py <lab results json> [mutations json] [re-lab json]
        # the lab's results/ad_pool_a089.json (copied here) and, v0.9.2, ad_mut_m089.json; v0.9.3,
        # ad_relab_b093.json: the same picks measured again with map bosses in the game (its lab
        # number and gains replace the others; a pick that no longer clears its bar is dropped);
        # v0.9.4, ad_relab_b094.json: again, with fuel reactions and the lifted sets
        # v0.9.7, ad_relab_b097.json: again, with tank mods gone (no "mod" lane; the seven builds
        # with the Shoggoth Bladder keystone on a tank have no keystone)
        # v0.9.9: ad_pool_a099.json ad_mut_m099.json ad_relab_b099.json (the lab's ads099.py), with the
        # affixes in pool_v089.json from aff_pick_f099.json

Each ad: the pool build's parts (tools/showroom/pool_v089.json, from the lab's pool_builds state),
its copy (ad_copy.py), its lab number and its exotic upgrade (the lab's ad_pool report: the threat
held at the home map from 20, mean of 3 seeds, and the best of its 3 strongest gun-slot exotics with
what it added), and the "how it works" lines, written here from the parts.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
import ad_copy  # noqa: E402

ARCH_ORDER = ["Brawler", "Lancer", "Furnace", "Miser", "Juggler"]
MIN_GAIN = 0.1              # an upgrade the lab saw add less than this isn't advertised
MIN_MUT_GAIN = 0.2          # v0.9.2: nor a mutation that added less than this

SET_LINE = {     # v0.9.9: the itemization rework's sets
    "grease": "Grease Fire set: +60% stack damage, burning kills splash 2 stacks nearby, and with 4 pieces they explode for 6 stacks in a wide blast and stacks deal +60% more. One kill lights the next.",
    "deep_fryer": "Deep Fryer set: kills drop more raw meat and +40% stack damage, +150% within 220 px, and with 4 pieces BATTERED: every stack on a close mutant makes it take 8% more (up to +300%).",
    "pit_boss": "Pit Boss set: +70% stack damage within 260 px, every hit you take bursts 2 stacks around you (and +30% stack damage), and with 4 pieces BURNING MAN: with 10 or more mutants close, +30% flow and 30% less damage taken, and +70% stack damage.",
    "tesla": "Tesla Coilworks set: +30% vs shields, breaking a shield stuns for a second, and with 4 pieces ARC: every hit chains to 6 nearby mutants, and chained stacks deal double.",
    "meltdown": "Meltdown set: Rad Syrup ages faster, +20% vs elites and bosses and +20% beyond 300 px, +25% more on elites, and with 4 pieces CRITICAL MASS: a mutant carrying 30+ stacks of one fuel takes +50% from every burn.",
    "steeple": "Steeple Works set: +20% beyond 300 px, +25% more out there, and with 4 pieces DEADEYE: the first unit to hit an elite each second applies 2 stacks, and after a 2 s pause your next unit applies 4.",
    "foundry": "Foundry Rig set: +25% burn duration, FOCUS (stay on one fuel: +5% a second, up to +100%), and with 4 pieces ANVIL: at full focus every 10th unit applies 3 stacks, and +200% stack damage.",
    "hellmouth": "Hellmouth set (rare, drops anywhere): all fuels +220% stack damage, longer burns and +30% more, and with 4 pieces stacks stop expiring while the mutant stays in the cone.",
    "boiler_room": "Boiler Room set: a bigger heat cap and +35% stack damage, then heat is damage (+1.2% for every 1% of heat), and with 4 pieces PRESSURE COOKER: reaching 100% heat starts 3 s without a lockout and +50% flow, then the gun locks out and vents (once every 45 s), and +60% stack damage.",
    "glacier": "Glacier Works set: the gun cools 50% faster, burning mutants slow 30%, and with 4 pieces COLD START: every pause charges your next burst (+60% a second, up to +200%), and +40% stack damage.",
    "thrift_shop": "Thrift Shop set: tanks refill faster while you aren't firing, the last quarter of a tank hits 40% harder, and with 4 pieces LEFTOVERS: an empty tank refills 30% at once (every 30 s), and +100% stack damage.",
    "slow_cooker": "Slow Cooker set: +25% burn duration and idle tanks regen 1.5 units/s, stacks on mutants outside the cone deal +45%, and with 4 pieces SIMMER: every 10th unit applies 2 stacks, outside the cone they deal +25% more, and all fuels deal +57%.",
    "moonshine_run": "Moonshine Run set: tanks +25% capacity and swaps 25% faster, swapping fires +25% flow for 2 s, and with 4 pieces STILL HOT: every other unit also applies a stack of the fuel fired before it, and +30% stack damage.",
    "bandolier": "Bandolier set: an extra tank mount (up to 4), +50% stack damage for 3 s after a swap, and with 4 pieces QUICK DRAW: a swap within a second of the last is instant.",
    "cocktail_hour": "Cocktail Hour set: swaps take half the time, each different fuel you swap to adds +5% (up to +15%), and with 4 pieces MOLOTOV MIX: each swap leaves a pool of the last fuel, and stacks deal +5% for every fuel burning on the mutant.",
}
# Flashpoint lands a stack's whole burn at once, so nothing that lasts does anything with it
SET_LINE_FLASHPOINT = {
    "hellmouth": "Hellmouth set (rare, drops anywhere): all fuels +220% stack damage and +30% more. (Its 4-piece does nothing with Flashpoint; the damage is what the lab wore it for.)",
    "deep_fryer": "Deep Fryer set: kills drop more raw meat and +40% stack damage, +150% within 220 px. (BATTERED counts the stacks on a mutant, so it does nothing with Flashpoint; the close-range damage is what the lab wore it for.)",
    "meltdown": "Meltdown set: Rad Syrup ages faster, +20% vs elites and bosses and +20% beyond 300 px, +25% more on elites. (CRITICAL MASS counts the stacks on a mutant, so it does nothing with Flashpoint; the elite damage is what the lab wore it for.)",
    "slow_cooker": "Slow Cooker set: +25% burn duration and idle tanks regen 1.5 units/s, and with 4 pieces SIMMER: every 10th unit applies 2 stacks and all fuels deal +57%. (Its outside-the-cone bonuses count lingering stacks, so they do nothing with Flashpoint.)",
    "glacier": "Glacier Works set: the gun cools 50% faster, and with 4 pieces COLD START: every pause charges your next burst (+60% a second, up to +200%), and +40% stack damage. (Burning mutants slow 30%, but nothing burns under Flashpoint.)",
}
SET_NAME = {"grease": "Grease Fire", "deep_fryer": "Deep Fryer", "pit_boss": "Pit Boss", "tesla": "Tesla Coilworks",
            "meltdown": "Meltdown", "steeple": "Steeple Works", "foundry": "Foundry Rig", "hellmouth": "Hellmouth",
            "boiler_room": "Boiler Room", "glacier": "Glacier Works", "thrift_shop": "Thrift Shop",
            "slow_cooker": "Slow Cooker", "moonshine_run": "Moonshine Run", "bandolier": "Bandolier",
            "cocktail_hour": "Cocktail Hour"}

KEY_LINE = {
    "gatling_drum": "Gatling Drum keystone: every unit fires from every tank at once, each with its own fuel, and every tank refills like an idle one. Double heat, and each stack lands at 60%.",
    "flashpoint": "Flashpoint keystone: a stack's whole burn lands the instant it hits, at 1.4 times its total, and 2.8 times that on anything close. Nothing lingers, but a longer burn lands more.",
    "fever_grip": "Fever Grip keystone: +25% stack damage for every 5% heat and a 40% bigger heat cap. Keep it warm, but its lockout lasts twice as long.",
    "double_distill": "Double Distill keystone: every stack hits twice as hard, a multiplier over every stat and cap, for 1.25 fuel a unit and a little more heat.",
    "feeding_frenzy": "Feeding Frenzy keystone: every kill adds +10% to all your stacks, an elite counting five, up to +250%. Stop killing for 2 s and it drains.",
    "reaction_chamber": "Reaction Chamber keystone: fuel reactions hit four times as hard. A little more heat, and a plain pump's pressure.",
    "can_opener": "Can Opener keystone: shields, armor and health all take your fuel's best multiplier, and 30% more.",
}

FUEL_FIRST = {
    "fuel_lard": "Rendered Lard runs cool and sticks to flesh",
    "fuel_thermite": "Thermite Slurry eats armor: double damage on plating",
    "fuel_ion": "Ion Gel pops shields: more than double damage on them",
    "fuel_napalm": "Swamp Napalm burns longest of any fuel, and hardest on meat",
    "fuel_hooch": "Rocket Hooch hits hardest of any fuel, on everything, but runs hot and burns short",
    "fuel_rad": "Rad Syrup hits softly at first, but its stacks grow the longer they cling",
    "fuel_fryer": "Fryer Oil's kills drop fried cuts, which sell for more",
}
FUEL_ALSO = {
    "fuel_lard": "Lard for flesh", "fuel_thermite": "Thermite for armor", "fuel_ion": "Ion Gel for shields",
    "fuel_napalm": "Napalm for long burns", "fuel_hooch": "Rocket Hooch for the big ones",
    "fuel_rad": "Rad Syrup for the slow glow", "fuel_fryer": "Fryer Oil for fried cuts",
}
DEST = {"bloat_marsh": "the Bloat Marsh", "drive_in": "the Dead Drive-In", "flesh_farms": "the Flesh Farms",
        "food_court": "the Food Court", "fungal_bog": "the Fungal Bog", "glow_crater": "the Glow Crater",
        "junk_bazaar": "the Junk Bazaar", "neon_strip": "the Neon Strip", "outskirts": "the Smokehouse Outskirts",
        "reactor_row": "Reactor Row", "rust_flats": "the Rust Flats", "scrap_mountain": "Scrap Mountain",
        "sewer_delta": "the Sewer Delta", "smelter_pits": "the Smelter Pits", "static_fields": "the Static Fields",
        "tank_graveyard": "the Tank Graveyard"}

# lane: (what it's called in a sentence, what it does in a few words)
LANE = {
    "bloom": ("Bloom nozzle", "twice the cone, +220% up close"),
    "lance": ("Lance nozzle", "a narrow needle that hits harder past 450 px"),
    "fan": ("Fan nozzle", "a wide cone, +90% on every stack"),
    "gusher": ("Gusher line", "+35% flow"),
    "capillary": ("Capillary line", "fewer, meaner, cooler drops"),
    "spool": ("Spool-Up Coil", "flow climbs to x1.6 as you hold"),
    "flash": ("Flash igniter", "+55% on every stack, shorter burns"),
    "smoulder": ("Smoulder igniter", "burns last 60% longer"),
    "stoker": ("Stoker igniter", "big targets take more the more they carry"),
    "distiller": ("Distiller filter", "stack damage x1.5"),
    "mesh": ("Coarse Mesh", "one unit in five free"),
    "catalyst": ("Catalyst filter", "+35% vs shields and armor"),
    "booster": ("Booster pump", "+50% pressure"),
    "siphon": ("Siphon pump", "refills the tank at full rate while it fires"),
    "accumulator": ("Accumulator pump", "a strong first three seconds"),
    "vent": ("Vent Cowl", "let go above half heat for a burst"),
    "heatsink": ("Heatsink shroud", "sheds heat 60% faster"),
    "insulated": ("Insulated shroud", "holds 60% more heat"),
    "rack": ("a Rack", "+1 tank mount"),
    "carousel": ("a Carousel", "0.1 s swaps that hit 20% harder right after"),
    "saddle": ("a Saddle Tank", "one mount, triple the capacity and regen"),
}


def _and(bits: list[str]) -> str:
    if len(bits) <= 1:
        return "".join(bits)
    return ", ".join(bits[:-1]) + " and " + bits[-1]


def _part(lane: str) -> str:
    name, what = LANE[lane]
    return f"{name} ({what})"


def how(b: dict) -> list[str]:
    key_slot, kid = (b["key"] or ["", ""])
    out = []
    flash = kid == "flashpoint"
    out.append(SET_LINE_FLASHPOINT.get(b["set"], SET_LINE[b["set"]]) if flash else SET_LINE[b["set"]])
    if kid:
        out.append(KEY_LINE[kid])
    else:
        out.append(f"No keystone: the lab wore {SET_NAME[b['set']]} in all seven slots.")
    first, rest = b["fuels"][0], b["fuels"][1:]
    line = FUEL_FIRST[first] + "."
    if rest:
        line += " With it, " + _and([FUEL_ALSO[f] for f in rest]) + "."
    else:
        line += " One fuel, nothing else."
    out.append(line + f" Home: {DEST[b['dest']]}.")
    shape = [_part(b["lanes"][s]) for s in ("nozzle", "line", "igniter") if s != key_slot]
    out.append(_and(shape)[0].upper() + _and(shape)[1:] + ".")
    rig = [_part(b["lanes"][s]) for s in ("pump", "filter", "shroud") if s != key_slot]
    line = _and(rig)[0].upper() + _and(rig)[1:] + "."
    if key_slot != "chassis":
        line += " Tanks: " + _part(b["lanes"]["chassis"]) + "."
    out.append(line)
    return out


def _retire_tank_mods(pool: dict) -> None:
    """v0.9.7: tank mods are gone: no tank-mod lane, and a keystone that sat on a tank is dropped."""
    for b in pool.values():
        b.pop("mod", None)
        if b.get("key") and b["key"][0] == "tankmod":
            b["key"] = None


def _gd(v) -> str:
    return json.dumps(v, ensure_ascii=False)


def best_mutation(gains: dict) -> tuple[str, float]:
    if not gains:
        return "", 0.0
    m = max(sorted(gains), key=lambda k: gains[k])
    return (m, float(gains[m])) if float(gains[m]) >= MIN_MUT_GAIN else ("", 0.0)


def ad_block(bid: str, b: dict, lab: dict, muts: dict, relab: dict) -> str:
    product, tagline, pitch, quip = ad_copy.COPY[bid]
    L = dict(lab[bid])
    up = dict(L.get("upgrade") or {})
    R = relab.get(bid)
    if R:
        L["lab"] = R["lab"]
        if up:
            up["gain"] = R.get("upgrade_gain", -9.0)
    upgrade = "{}"
    if up.get("exotic") and float(up["gain"]) >= MIN_GAIN:
        upgrade = '{"exotic": %s, "gain": %.2f, "quip": %s}' % (_gd(up["exotic"]), float(up["gain"]), _gd(quip))
    lanes = ", ".join(f'"{s}": "{b["lanes"][s]}"' for s in ("line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"))
    t = "\t\t"
    lines = [
        "\t{",
        f'{t}"id": {_gd(bid)}, "product": {_gd(product)}, "arch": {_gd(b["arch"])},',
        f'{t}"tagline": {_gd(tagline)},',
        f'{t}"pitch": {_gd(pitch)},',
        f'{t}"how": [',
    ]
    lines += [f"{t}\t{_gd(h)}," for h in how(b)]
    lines += [
        f"{t}],",
        f'{t}"set": {_gd(b["set"])}, "dest": {_gd(b["dest"])}, "fuels": {_gd(b["fuels"])},',
        f"{t}\"lanes\": {{{lanes}}},",
        f'{t}"key": {_gd(b["key"] or [])}, "aff": {_gd(b["aff"])},',
        f'{t}"lab": {float(L["lab"]):.2f}, "upgrade": {upgrade},',
    ]
    m, g = best_mutation(muts.get(bid, {}))
    if m and R:
        g = float(R.get("mut_gain", -9.0))
        m = m if g >= MIN_MUT_GAIN else ""
    if m:
        lines.append(f'{t}"mut": ["{m}"], "mut_gain": {g:.2f},')
    lines += [
        "\t},",
    ]
    return "\n".join(lines)


def main(lab_path: str, mut_path: str = "", relab_path: str = "") -> None:
    pool = json.loads((HERE / "pool_v089.json").read_text())
    _retire_tank_mods(pool)
    lab = json.loads(Path(lab_path).read_text())
    muts = json.loads(Path(mut_path).read_text()) if mut_path else {}
    relab = json.loads(Path(relab_path).read_text()) if relab_path else {}
    assert set(pool) == set(ad_copy.COPY) == set(lab), (set(pool) ^ set(ad_copy.COPY), set(pool) ^ set(lab))
    labn = {k: float(relab[k]["lab"]) if k in relab else float(lab[k]["lab"]) for k in pool}
    order = sorted(pool, key=lambda k: (ARCH_ORDER.index(pool[k]["arch"]), -labn[k], k))
    block = "const ADS := [\n" + "\n".join(ad_block(k, pool[k], lab, muts, relab) for k in order) + "\n]\n"
    gd = ROOT / "scripts/data/build_ads.gd"
    src = gd.read_text()
    new, n = re.subn(r"const ADS := \[\n.*?\n\]\n", lambda _: block, src, count=1, flags=re.S)
    assert n == 1
    gd.write_text(new)
    ups = block.count('"upgrade": {"exotic"')
    nm = block.count('"mut": [')
    print(f"{len(order)} ads written, {ups} with an upgrade, {nm} with a mutation to seek")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "", sys.argv[3] if len(sys.argv) > 3 else "")
