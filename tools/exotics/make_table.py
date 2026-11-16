"""v0.9.41 (v0.9.42: the balance pass): write scripts/data/exotic_table.gd (every exotic's rule: its name, its words, its mechanics) from the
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
  "chassis": ("Greased Feed", lambda m: "Every %s the feed coughs grease over the cone: %d Lard stacks, a %s stun and a %s slow for %s" % (sec(m.get("x_gout_s", 5.0)), int(m.get("x_gout_stacks", 4)), sec(m.get("x_gout_stun", 0.0)), pct(m["x_gout"]), sec(m.get("x_gout_len", 2.0)))),
  "pump": ("Gusher", lambda m: "Lard adds no heat, flows +%s and bites shields and armor at x%s" % (pct(m["x_gusher"]), num(m.get("x_floor", 1.0)))),
  "igniter": ("Grease Bomb", lambda m: "A mutant that dies with Lard on it bursts: %d Lard stacks plus %s of the Lard it carried on everything around it, more and wider from a big mutant" % (int(m["x_bomb"]), pct(m.get("x_bomb_share", 0.25))), {"name": "Grease Bomb", "color": "ffd060"}),
  "filter": ("Clarified", lambda m: "Lard bites shields at x%s and armor at x%s" % (num(m["x_floor_shield"]), num(m.get("x_floor", 1.0)))),
  "shroud": ("Slick", lambda m: "Whatever the gun hits, with any fuel, is slick for %s: slowed %s, and it takes +%s from everything" % (sec(m.get("x_slickall_s", 1.0)), pct(m["x_slickall"]), pct(m.get("x_slickall_bonus", 0.0)))),
 },
 "napalm": {
  "line": ("Never Dries", lambda m: "A new Napalm stack sets the burn of those already there back to full, and each one that lands makes Napalm hit that mutant %s harder (up to +%s)" % (pct(m.get("x_fresh_per", 0.02)), pct(m.get("x_fresh_cap", 2.0)))),
  "nozzle": ("Contagion", lambda m: "Each second a burning mutant passes %d Napalm stacks to every mutant touching it that carries fewer" % int(m["x_contagion"])),
  "chassis": ("Ferment", lambda m: "Napalm ferments in the tank into acid: it bites shields and armor at x%s" % num(m["x_floor"])),
  "pump": ("Glob Launcher", lambda m: "Twice a second one glob lands everything the pump would have sprayed on a %d px splat, at x%s, and sticks what it lands on for %s" % (int(m.get("x_glob_r", 60)), num(m.get("x_glob_mult", 1.5)), sec(m.get("x_glob_stun", 0.0)))),
  "igniter": ("Plague", lambda m: "A mutant that dies with Napalm on it passes %s of its stacks, with the time each has left, to the nearest mutant" % pct(m["x_plague"]), {"name": "Plague Napalm", "color": "a8c84a"}),
  "filter": ("Seeps Through", lambda m: "Under a shield or armor, Napalm burns the health beneath at x%s. On bare health it hits +%s" % (num(m["x_seep"]), pct(m.get("x_seep_health", 0.0)))),
  "shroud": ("Tar Pit", lambda m: "Napalm slows %s a stack, up to %s. A mutant at the cap is stuck: every other hit it throws at the pig does nothing" % (pct(m["x_tar"]), pct(m.get("x_tar_cap", 0.5)))),
 },
 "thermite": {
  "line": ("Smelter", lambda m: "Thermite hits +%s. Armor it breaks is smelted: %d fuel back in the tank, %d stacks on everything within 120 px, and that mutant takes +%s from everything for the rest of its life" % (pct(m.get("x_heavy", 0.0)), int(m["x_smelt"]), int(m.get("x_smelt_splash", 0)), pct(m.get("x_wound", 0.0)))),
  "nozzle": ("Lance", lambda m: "The cone narrows to %s of its width and reaches 40%% further; everything in the line takes +%s, and its armor x%s" % (pct(1.0 / float(m.get("x_lance_cone", 3.0))), pct(m.get("x_lance_hit", 0.0)), num(1.0 + float(m["x_lance"])))),
  "chassis": ("Heat Sink", lambda m: "Above half heat Thermite burns the gun's heat instead of fuel, and hits +%s" % pct(m.get("x_sink_bonus", 0.0))),
  "pump": ("Forge Blast", lambda m: "The hotter the gun, the harder Thermite hits: up to +%s at full heat. It heats the gun 20%% faster" % pct(m["x_forge"])),
  "igniter": ("Spray", lambda m: "Armor Thermite breaks sprays %s of its weight onto the armor of everything within 130 px" % pct(m["x_spray"]), {"name": "Molten Slag", "color": "ff9a4a"}),
  "filter": ("Cracked Open", lambda m: "Armor Thermite breaks stuns everything within %d px for %s, and that mutant is cracked open for good: it takes %s more from everything, after every other bonus. A boss is cracked open as soon as Thermite has its armor under %s. The break jumps: the weakest armor within reach breaks the same way, up to %d in a row (a boss's armor loses %s instead, and stops it)" % (int(m.get("x_crackstun_r", 110)), sec(m.get("x_crackstun_stun", 1.0)), pct(m["x_crackstun"]), pct(m.get("x_crackstun_at", 0.0)), int(m.get("x_crackstun_links", 0)), pct(m.get("x_crackstun_boss", 0.0)))),
  "shroud": ("Tempered", lambda m: "Each armor Thermite breaks makes the next %d units of any fuel hit +%s" % (int(m.get("x_temper_units", 40)), pct(m["x_temper"]))),
 },
 "ion": {
  "line": ("Storm Line", lambda m: "Every %s the line throws %d Ion stacks and a %s stun on everything within 320 px of the muzzle" % (sec(m.get("x_storm_s", 4.0)), int(m["x_storm"]), sec(m.get("x_storm_stun", 0.5)))),
  "nozzle": ("Chain Lightning", lambda m: "Ion Gel hits its cone +%s, then arcs to %d more mutants beyond it at x%s, each arc 10%% weaker. Each mutant an arc reaches is jolted: stunned %s" % (pct(m.get("x_arc_cone", 0.0)), int(m["x_arc"]), num(m.get("x_arc_mult", 1.0)), sec(m.get("x_arc_stun", 0.0)))),
  "chassis": ("Parallel Circuit", lambda m: "Ion Gel bites armor and health at x%s its bite on shields, and with Ion Gel in a tank your other fuel bites shields at x%s or better" % (num(m.get("x_parallel_own", 0.0)), num(m["x_parallel"]))),
  "pump": ("Pulse", lambda m: "Ion Gel charges for 2 s and fires it all at once in a double cone at +%s, with a half-second stun" % pct(m["x_pulse"])),
  "igniter": ("EMP", lambda m: "A shield Ion Gel pops deals %s of what it held to everything within %d px, shields first" % (pct(m["x_emp"]), int(m.get("x_emp_r", 120))), {"name": "EMP Gel", "color": "b8f8ff"}),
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
  "shroud": ("Rocket Vent", lambda m: "An overheat with Hooch loaded doesn't hurt: it is dumped forward as %d stacks and a %s stun on everything in front, and heat drops to 30%% (every %s)" % (int(m["x_rvent"]), sec(m.get("x_rvent_stun", 0.0)), sec(m.get("x_rvent_cd", 20.0)))),
 },
 "rad": {
  "line": ("Half-Life", lambda m: "Rad Syrup burns x%s as long and ages x%s as fast" % (num(1.0 + float(m["x_halflife"])), num(1.0 + float(m.get("x_halflife_age", 0.0))))),
  "nozzle": ("Dirty Bomb", lambda m: "A mutant that dies with Rad Syrup on it throws %s of its stacks, at their age, and %d fresh ones onto each of %d mutants nearby" % (pct(m.get("x_dirty_share", 0.34)), int(m.get("x_dirty_stacks", 0)), int(m["x_dirty"]))),
  "chassis": ("Radiation Sickness", lambda m: "From its first dose a mutant sickens every 2 s: %s slower and +%s from everything each time, down to half speed and +%s" % (pct(m["x_sick"]), pct(float(m["x_sick"]) * float(m.get("x_sick_dmg", 0.0))), pct(0.5 * float(m.get("x_sick_dmg", 0.0))))),
  "pump": ("Dose", lambda m: "Every Rad stack that has ever landed on a mutant raises Rad Syrup's damage on it by %s (up to +%s)" % (pct(m["x_dose"]), pct(m.get("x_dose_cap", 1.5)))),
  "igniter": ("Critical Mass", lambda m: "At %d Rad stacks a mutant goes critical, once: %s of what its Rad had left hits everything within 120 px, and each gets %d stacks" % (int(m["x_crit"]), pct(m.get("x_crit_share", 0.5)), int(m.get("x_crit_stacks", 20))), {"name": "Critical Mass", "color": "b6ff3a"}),
  "filter": ("Hard Glow", lambda m: "Under half health a mutant with Rad Syrup on it glows hard, once: stunned %s, +%s from everything for %s, and %d stacks on everything within %d px" % (sec(m.get("x_hardglow_stun", 1.5)), pct(m.get("x_hardglow_bonus", 0.0)), sec(m.get("x_hardglow_s", 6.0)), int(m["x_hardglow"]), int(m.get("x_hardglow_r", 90)))),
  "shroud": ("Glow", lambda m: "Each second a mutant with Rad Syrup on it passes %d stacks to every mutant within %d px that carries fewer" % (int(m["x_aura"]), int(m.get("x_aura_touch", 40)))),
 },
 "fryer": {
  "line": ("Seasoned Oil", lambda m: "Every kill with Fryer Oil adds %s Fryer damage this run (up to +%s). Fire the tank dry and half the seasoning goes with the old oil" % (pct(m["x_season"]), pct(m.get("x_season_cap", 0.75)))),
  "nozzle": ("Fry Basket", lambda m: "The cone is %s wider, and Fryer Oil bites shields and armor at x%s" % (pct(m.get("x_wide", 0.0)), num(m["x_floor"]))),
  "chassis": ("Fry Station", lambda m: "Fryer Oil hits +%s, and +%s more for each raw cut you are carrying (up to +%s in all)" % (pct(m.get("x_station_base", 0.0)), pct(m["x_station"]), pct(m.get("x_station_cap", 0.6)))),
  "pump": ("Crispy", lambda m: "%s in the oil and a mutant is crispy: +%s from everything, it shatters under %s health, and a crispy mutant that dies puts %s fuel back in the tank" % (sec(m["x_crisp"]), pct(m.get("x_crisp_bonus", 0.5)), pct(m.get("x_crisp_kill", 0.15)), num(m.get("x_crisp_fuel", 0.0)))),
  "igniter": ("Battered", lambda m: "The longer a mutant has been in the oil, the harder Fryer Oil hits it: +%s a second, up to +%s. Fried cuts are worth +%s" % (pct(m["x_batter"]), pct(m.get("x_batter_cap", 1.0)), pct(m.get("fried", 0.5))), {"name": "Battered", "color": "ffcf6a"}),
  "filter": ("Tenderise", lambda m: "A shield or armor Fryer Oil has touched takes +%s from every fuel. Fryer Oil is +%s on bare health" % (pct(m["x_tender"]), pct(m.get("x_tender_health", 0.3)))),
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
         "## v0.9.42: every exotic's rule. WRITTEN BY tools/exotics/make_table.py from the lab's numbers",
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
