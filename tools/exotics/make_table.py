"""v0.9.41: write scripts/data/exotic_table.gd (every exotic's rule: its name, its words, its mechanics) from the
lab's final numbers.    python3 tools/exotics/make_table.py tools/balance/results/<numbers>.json
"""
import json
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
S = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
KEEP = {"line": 3, "nozzle": 3, "chassis": 3, "pump": 2, "igniter": 3, "filter": 2, "shroud": 1}


def pct(x):
    return "%d%%" % round(float(x) * 100)


def num(x):
    s = ("%.2f" % float(x)).rstrip("0").rstrip(".")
    return s


def sec(x):
    return num(x) + " s"


# fuel -> slot -> (rule name, text maker, transform or None)
T = {
 "lard": {
  "line": ("Rendering", lambda m: "Lard bites armor at x%s and shields at x%s. A mutant that dies with Lard on it puts fuel back in the tank, more from a big one" % (num(m["x_floor_armor"]), num(m.get("x_floor", 1.0)))),
  "nozzle": ("Slip", lambda m: "The touch of Lard takes a mutant's feet away: stunned %s, and again every %s" % (sec(m["x_slip1"]), sec(m.get("x_slip1_cd", 6.0)))),
  "chassis": ("Greased Feed", lambda m: "Every 5 s the feed coughs grease over the cone: 4 Lard stacks and a %s slow for %s" % (pct(m["x_gout"]), sec(m.get("x_gout_len", 2.0)))),
  "pump": ("Gusher", lambda m: "Lard adds no heat, flows +%s and bites shields and armor at x%s" % (pct(m["x_gusher"]), num(m.get("x_floor", 1.0)))),
  "igniter": ("Grease Bomb", lambda m: "A mutant that dies with Lard on it bursts: 3 Lard stacks plus %s of the Lard it carried on everything around it, more and wider from a big mutant" % pct(m.get("x_bomb_share", 0.25)), {"name": "Grease Bomb", "color": "ffd060"}),
  "filter": ("Clarified", lambda m: "Lard bites shields at x%s and armor at x%s" % (num(m["x_floor_shield"]), num(m.get("x_floor", 1.0)))),
  "shroud": ("Slick", lambda m: "Whatever the gun hits, with any fuel, is slowed %s for a second" % pct(m["x_slickall"])),
 },
 "napalm": {
  "line": ("Never Dries", lambda m: "A new Napalm stack sets the burn of those already there back to full, and each one that lands makes Napalm hit that mutant %s harder (up to +%s)" % (pct(m.get("x_fresh_per", 0.02)), pct(m.get("x_fresh_cap", 2.0)))),
  "nozzle": ("Contagion", lambda m: "Each second a burning mutant passes %d Napalm stacks to every mutant touching it that carries fewer" % int(m["x_contagion"])),
  "chassis": ("Ferment", lambda m: "Napalm ferments in the tank into acid: it bites shields and armor at x%s" % num(m["x_floor"])),
  "pump": ("Glob Launcher", lambda m: "Twice a second one glob lands everything the pump would have sprayed on a %d px splat, at x%s" % (int(m.get("x_glob_r", 60)), num(m.get("x_glob_mult", 1.5)))),
  "igniter": ("Plague", lambda m: "A mutant that dies with Napalm on it passes %s of its stacks, with the time each has left, to the nearest mutant" % pct(m["x_plague"]), {"name": "Plague Napalm", "color": "a8c84a"}),
  "filter": ("Seeps Through", lambda m: "Under a shield or armor, Napalm burns the health beneath at x%s" % num(m["x_seep"])),
  "shroud": ("Tar Pit", lambda m: "Napalm slows %s a stack, up to %s. A mutant at the cap is stuck: every other hit it throws at the pig does nothing" % (pct(m["x_tar"]), pct(m.get("x_tar_cap", 0.5)))),
 },
 "thermite": {
  "line": ("Smelter", lambda m: "Thermite bites armor x%s as hard" % num(1.0 + float(m["x_armor_mult"]))),
  "nozzle": ("Lance", lambda m: "A third of the cone and 40%% more reach; armor in the line takes x%s" % num(1.0 + float(m["x_lance"]))),
  "chassis": ("Heat Sink", lambda m: "Above half heat Thermite burns the gun's heat instead of fuel, and hits +%s" % pct(m.get("x_sink_bonus", 0.0))),
  "pump": ("Forge Blast", lambda m: "The hotter the gun, the harder Thermite hits: up to +%s at full heat. It heats the gun 20%% faster" % pct(m["x_forge"])),
  "igniter": ("Spray", lambda m: "Armor Thermite breaks sprays %s of its weight onto the armor of everything within 130 px" % pct(m["x_spray"]), {"name": "Molten Slag", "color": "ff9a4a"}),
  "filter": ("Cracked Open", lambda m: "Armor Thermite breaks stuns everything within %d px for %s, and that mutant takes +%s from everything for 4 s" % (int(m.get("x_crackstun_r", 110)), sec(m.get("x_crackstun_stun", 1.0)), pct(m["x_crackstun"]))),
  "shroud": ("Tempered", lambda m: "Each armor Thermite breaks makes the next %d units of any fuel hit +%s" % (int(m.get("x_temper_units", 40)), pct(m["x_temper"]))),
 },
 "ion": {
  "line": ("Storm Line", lambda m: "Every 4 s the line throws %d Ion stacks and a %s stun on everything within 320 px of the muzzle" % (int(m["x_storm"]), sec(m.get("x_storm_stun", 0.5)))),
  "nozzle": ("Chain Lightning", lambda m: "Ion Gel hits its cone as always, then arcs to %d more mutants beyond it at x%s, each arc 10%% weaker" % (int(m["x_arc"]), num(m.get("x_arc_mult", 1.0)))),
  "chassis": ("Parallel Circuit", lambda m: "With Ion Gel in a tank, your other fuel bites shields at x%s or better" % num(m["x_parallel"])),
  "pump": ("Pulse", lambda m: "Ion Gel charges for 2 s and fires it all at once in a double cone at +%s, with a half-second stun" % pct(m["x_pulse"])),
  "igniter": ("EMP", lambda m: "A shield Ion Gel pops deals %s of what it held to everything within 120 px, shields first" % pct(m["x_emp"]), {"name": "EMP Gel", "color": "b8f8ff"}),
  "filter": ("Overload", lambda m: "A shield Ion Gel pops stuns everything within %d px for %s, and that mutant takes +%s from everything for 4 s" % (int(m.get("x_overload_r", 0)), sec(m.get("x_overload_stun", 1.0)), pct(m["x_overload"]))),
  "shroud": ("Static Field", lambda m: "Every %s, %d Ion stacks and a %s stun on everything within %d px of the pig" % (sec(m.get("x_field_s", 3.0)), int(m["x_field"]), sec(m.get("x_field_stun", 0.5)), int(m.get("x_field_r", 160)))),
 },
 "hooch": {
  "line": ("Rocket Line", lambda m: "Every 3 s a rocket lands %d Hooch stacks and a %s stun on the thickest knot of mutants in range" % (int(m["x_autorocket"]), sec(m.get("x_autorocket_stun", 0.0)))),
  "nozzle": ("Fireball", lambda m: "A mutant that dies with Hooch on it goes up: x%s of what its Hooch had left lands on everything within 90 px" % num(m["x_fireball"])),
  "chassis": ("Kick", lambda m: "Every 50 units of Hooch the tank kicks: everything in the cone takes %d extra stacks and a %s stun" % (int(m["x_kick"]), sec(m.get("x_kick_stun", 0.0)))),
  "pump": ("Redline", lambda m: "Past half heat Hooch hits harder the hotter the gun: +%s at full heat. It heats the gun 25%% faster" % pct(float(m["x_redline"]) * 0.5)),
  "igniter": ("Flashbang", lambda m: "A Hooch kill staggers everything within %d px for %s and leaves 4 stacks on it" % (int(m.get("x_killstun_r", 110)), sec(m["x_killstun"])), {"name": "Flashbang Hooch", "color": "ffe9a0"}),
  "filter": ("Door-Kicker", lambda m: "A shield or armor Hooch breaks blows in: %d stacks and a stagger on everything within %d px" % (int(m["x_doorblast"]), int(m.get("x_doorblast_r", 110)))),
  "shroud": ("Rocket Vent", lambda m: "An overheat with Hooch loaded doesn't hurt: it is dumped forward as %d stacks on everything in front, and heat drops to 30%% (every %s)" % (int(m["x_rvent"]), sec(m.get("x_rvent_cd", 20.0)))),
 },
 "rad": {
  "line": ("Half-Life", lambda m: "%s of the Rad stacks that run out start their burn again, as old as they were" % pct(m["x_half"])),
  "nozzle": ("Dirty Bomb", lambda m: "A mutant that dies with Rad Syrup on it throws %s of its stacks, at their age, onto each of %d mutants nearby" % (pct(m.get("x_dirty_share", 0.34)), int(m["x_dirty"]))),
  "chassis": ("Radiation Sickness", lambda m: "From its first dose a mutant slows %s every 2 s, down to half speed" % pct(m["x_sick"])),
  "pump": ("Dose", lambda m: "Every Rad stack that has ever landed on a mutant raises Rad Syrup's damage on it by %s (up to +%s)" % (pct(m["x_dose"]), pct(m.get("x_dose_cap", 1.5)))),
  "igniter": ("Critical Mass", lambda m: "At %d Rad stacks a mutant goes critical, once: %s of what its Rad had left hits everything within 120 px, and each gets 20 stacks" % (int(m["x_crit"]), pct(m.get("x_crit_share", 0.5))), {"name": "Critical Mass", "color": "b6ff3a"}),
  "filter": ("Hard Glow", lambda m: "Under half health a mutant with Rad Syrup on it is stunned %s, once, and puts %d stacks on everything within %d px" % (sec(m.get("x_hardglow_stun", 1.5)), int(m["x_hardglow"]), int(m.get("x_hardglow_r", 90)))),
  "shroud": ("Glow", lambda m: "Each second a mutant with Rad Syrup on it passes %d stacks to every mutant within %d px that carries fewer" % (int(m["x_aura"]), int(m.get("x_aura_touch", 40)))),
 },
 "fryer": {
  "line": ("Seasoned Oil", lambda m: "Every kill with Fryer Oil adds %s Fryer damage this run (up to +%s). Fire the tank dry and it is fresh oil again" % (("%.1f%%" % (float(m["x_season"]) * 100)).replace(".0%", "%"), pct(m.get("x_season_cap", 0.75)))),
  "nozzle": ("Fry Basket", lambda m: "The cone is %s wider, and Fryer Oil bites shields and armor at x%s" % (pct(m.get("x_wide", 0.0)), num(m["x_floor"]))),
  "chassis": ("Fry Station", lambda m: "+%s Fryer damage for each raw cut you are carrying (up to +%s)" % (pct(m["x_station"]), pct(m.get("x_station_cap", 0.6)))),
  "pump": ("Crispy", lambda m: "%s in the oil and a mutant is crispy: +%s from everything, and it shatters under %s health" % (sec(m["x_crisp"]), pct(m.get("x_crisp_bonus", 0.5)), pct(m.get("x_crisp_kill", 0.15)))),
  "igniter": ("Battered", lambda m: "Each stack of another fuel on a mutant makes Fryer Oil hit it %s harder (up to +%s). Fried cuts are worth +%s" % (pct(m["x_batter"]), pct(m.get("x_batter_cap", 1.0)), pct(m.get("fried", 0.5))), {"name": "Battered", "color": "ffcf6a"}),
  "filter": ("Tenderise", lambda m: "A shield or armor with Fryer Oil on it takes +%s from your other fuel. Fryer Oil is +30%% on bare health" % pct(m["x_tender"])),
  "shroud": ("Fried Stiff", lambda m: "A mutant Fryer Oil touched in the last %s is slowed %s" % (sec(m.get("x_stiff_s", 1.5)), pct(m["x_stiff"]))),
 },
}


def gd(v):
    if isinstance(v, dict):
        return "{" + ", ".join('"%s": %s' % (k, gd(x)) for k, x in v.items()) + "}"
    if isinstance(v, str):
        return '"' + v.replace('"', '\\"') + '"'
    if isinstance(v, float) and v == int(v):
        return "%.1f" % v
    return str(v)


def main(path: str) -> None:
    N = json.load(open(path))
    L = ["class_name ExoticTable", "extends RefCounted",
         "## v0.9.41: every exotic's rule. WRITTEN BY tools/exotics/make_table.py from the lab's numbers",
         "## (%s): edit there, not here." % Path(path).name,
         "## id -> {rule (its name), text (what the tooltip says), mechanics (run_exotic_rules.gd reads them), transform?}", "",
         "const RULES := {"]
    for w, slots in T.items():
        for si, slot in enumerate(S):
            ent = slots[slot]
            m = {k: float(v) for k, v in N[w][si].items()}
            d = {"rule": ent[0], "text": ent[1](m), "mechanics": m}
            if len(ent) > 2:
                d["transform"] = ent[2]
            L.append('\t"exo_%s_%s_%d": %s,' % (w, slot, KEEP[slot], gd(d)))
    L.append("}")
    (ROOT / "scripts/data/exotic_table.gd").write_text("\n".join(L) + "\n")
    print("wrote", len([x for x in L if x.startswith("\t")]), "rules")


if __name__ == "__main__":
    main(sys.argv[1])
