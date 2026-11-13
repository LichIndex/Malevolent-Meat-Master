"""LAB (exotics0940): the latest figure for every exotic across the rounds -> results/exo0940_summary.csv"""
import json
import pandas as pd
from pathlib import Path
R = Path(__file__).resolve().parent / "results"
ROUNDS = ["r3", "r4", "r5", "r6", "r7", "r8", "r9", "r10"]
S = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
FN = {"lard": "Rendered Lard", "napalm": "Swamp Napalm", "thermite": "Thermite Slurry", "ion": "Ion Gel", "hooch": "Rocket Hooch", "rad": "Rad Syrup", "fryer": "Fryer Oil"}
FORM = {
 "x_floor_armor": "Rendering: Lard bites armor at x2.0 and shields at x1.0; a Lard kill refills the tank",
 "x_slip1": "Slip: Lard takes a mutant's feet away (stunned 1.5 s, again every 3 s)",
 "x_gout": "Greased feed: every 5 s the feed coughs grease over the cone: 4 Lard stacks and a 50% slow for 2 s",
 "x_gusher": "Gusher: Lard adds no heat, flows +50% and bites shields and armor at x1.0",
 "x_bomb": "Grease Bomb, by weight: a mutant that dies with Lard on it bursts; the blast grows with its size and its Lard",
 "x_floor_shield": "Clarified: Lard bites shields at x2.0 and armor at x1.0",
 "x_slickall": "Slick: whatever the gun hits, with any fuel, is slowed 30% for a second",
 "x_fresh": "Never dries: a new Napalm stack resets the burn of those already there, and each landing makes them hit 2% harder (to +200%)",
 "x_contagion": "Contagion: each second a burning mutant passes 3 Napalm stacks to each mutant touching it that has fewer",
 "x_floor": "bites shields and armor at a floor",
 "x_glob": "Glob launcher: twice a second one glob lands everything on a 150 px splat at x2.5",
 "x_plague": "Plague: a mutant that dies with Napalm passes every stack to the nearest mutant",
 "x_seep": "Seeps through: under a shell, Napalm burns the health beneath at x1.5",
 "x_tar": "Tar pit: Napalm slows 5% a stack to 50%; a mutant at the cap can't hit the pig",
 "x_armor_mult": "Smelter: Thermite bites armor twice as hard",
 "x_lance": "Lance: a third of the cone, 40% more reach, and armor in the line takes x3.5",
 "x_sink": "Heat sink: above half heat Thermite burns heat instead of fuel and hits +100%",
 "x_forge": "Forge blast: Thermite hits up to +300% as the gun heats, and heats it 20% faster",
 "x_spray": "Spray: armor Thermite breaks sprays its own weight onto the armor of everything within 130 px",
 "x_crackstun": "Cracked open: armor Thermite breaks stuns everything within 160 px for 2 s, and that mutant takes +100% for 4 s",
 "x_temper": "Tempered: each armor break makes the next 160 units of any fuel hit x4",
 "x_storm": "Storm line: every 4 s, 20 Ion stacks and a 1 s stun on everything within 320 px of the muzzle",
 "x_arc": "Chain lightning: the cone as always, plus 8 arcs beyond it at x6",
 "x_parallel": "Parallel circuit: with Ion Gel in a tank, the other fuel bites shields at x3.0 or better",
 "x_pulse": "Pulse: Ion Gel charges for 2 s and fires it all at once in a double cone at +80%, with a half-second stun",
 "x_emp": "EMP: a shield Ion Gel pops deals 20% of what it held to everything within 120 px",
 "x_overload": "Overload: a shield Ion Gel pops stuns everything within 110 px for 1 s, and that mutant takes +100% for 4 s",
 "x_field": "Static field: every 2.5 s, 15 Ion stacks and a 1.5 s stun on everything within 300 px of the pig",
 "x_autorocket": "Rocket line: every 3 s a rocket lands 40 Hooch stacks and a 1 s stun on the thickest knot in range",
 "x_fireball": "Fireball: a mutant that dies with Hooch on it lands twice what its Hooch had left on everything within 90 px",
 "x_kick": "Kick: every 50 units of Hooch, everything in the cone takes 24 extra stacks and a 0.4 s stun",
 "x_redline": "Redline: past half heat Hooch hits up to +300%, and heats the gun 25% faster",
 "x_killstun": "Flashbang: a Hooch kill staggers everything within 80 px (0.1 s) and leaves 4 stacks on it",
 "x_doorblast": "Door-kicker: a shell Hooch breaks blows in: 30 stacks and a stagger on everything within 120 px",
 "x_rvent": "Rocket vent: an overheat with Hooch loaded is dumped forward as 60 stacks; heat drops to 30% (every 8 s)",
 "x_half": "Half-life: nine in ten Rad stacks that run out start their burn again, as old as they were",
 "x_dirty": "Dirty bomb: a mutant that dies with Rad Syrup throws its stacks, at their age, onto 3 mutants (split three ways)",
 "x_sick": "Radiation sickness: from its first dose a mutant slows 10% every 2 s, to half speed",
 "x_dose": "Dose: every Rad stack that ever landed on a mutant raises Rad Syrup's damage on it 8% (to +400%)",
 "x_crit": "Critical Mass: at 60 Rad stacks a mutant goes critical once: what its Rad had left hits everything within 120 px, and each gets 20 stacks",
 "x_hardglow": "Hard glow: under half health a mutant with Rad Syrup is stunned 2.5 s once and puts 25 stacks on everything within 120 px",
 "x_aura": "Glow: each second a mutant with Rad Syrup passes 2 stacks to each mutant within 70 px that has fewer",
 "x_season": "Seasoned oil: every Fryer kill adds 2% Fryer damage this run (to +200%); firing the tank dry resets it",
 "x_station": "Fry station: +4% Fryer damage for each raw cut you carry (to +150%)",
 "x_crisp": "Crispy: 2 s in the oil and a mutant is crispy: +150% from everything, and it shatters under 25% health",
 "x_batter": "Battered, then fried: each stack of another fuel on a mutant makes Fryer Oil hit it 8% harder (to +200%); fried cuts +50%",
 "x_tender": "Tenderise: a shell with Fryer Oil on it takes x3.5 from the other fuel; Fryer Oil is +30% on bare health",
 "x_stiff": "Fried stiff: a mutant Fryer Oil touched in the last 2.5 s is slowed 50%",
}
SPECIAL = {"exo_fryer_nozzle_3": "Fry basket: 25% more cone, 12% more reach, and Fryer Oil bites shields and armor at x1.4",
           "exo_napalm_chassis_3": "Ferment: Napalm bites shields and armor at x1.2",
           "exo_rad_filter_2": None}


def main() -> pd.DataFrame:
    names = json.load(open("/home/claude/survey/exotics.json")) if Path("/home/claude/survey/exotics.json").exists() else json.load(open(R / "exo0940_names.json"))
    json.dump(names, open(R / "exo0940_names.json", "w"))
    r1 = pd.read_csv(R / "exo0940_r1_report.csv").set_index("exo")
    rep = {t: pd.read_csv(R / f"exo0940_{t}_report.csv").set_index("exo") for t in ROUNDS}
    raw = {t: pd.read_csv(R / f"exo0940_{t}_runs.csv") for t in ROUNDS}
    num = {t: json.load(open(R / f"exo0940_{t}_numbers.json")) for t in ROUNDS}
    W = {"fuel_lard": "lard", "fuel_napalm": "napalm", "fuel_thermite": "thermite", "fuel_ion": "ion", "fuel_hooch": "hooch", "fuel_rad": "rad", "fuel_fryer": "fryer"}
    rows = []
    for xid, v in names.items():
        w = W[v["fuel"]]
        si = S.index(v["slot"])
        src = [t for t in ROUNDS if raw[t]["id"].str.contains(f"new-{xid}_").any()][-1]
        a = rep[src].loc[xid]
        mech = num[src][w][si]
        key = next((k for k in mech if k in FORM and k != "x_floor"), "x_floor")
        form = SPECIAL.get(xid) or FORM[key]
        rows.append((FN[w], v["name"], v["slot"], xid, form, r1.loc[xid, "old"], a["blank"], a["rule"], a["new"], src, json.dumps(mech)))
    df = pd.DataFrame(rows, columns=["fuel", "exotic", "slot", "id", "form", "old_net", "bare", "rule", "net", "round", "numbers"])
    df.to_csv(R / "exo0940_summary.csv", index=False)
    return df


if __name__ == "__main__":
    d = main()
    print((d["rule"] >= 1.5).sum(), ((d["rule"] >= 0.8) & (d["rule"] < 1.5)).sum(), (d["rule"] < 0.8).sum(), d["rule"].mean().round(2), d["rule"].min())
    print(d.sort_values("rule")[["exotic", "slot", "rule", "net", "round"]].head(16).to_string(index=False))
