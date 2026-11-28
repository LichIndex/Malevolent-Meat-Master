"""Draft 5: survey 4 agreed the Stacker's kit; it is built in the lab. The Blanket's kit is the second one written."""
import data4 as H

S4 = [
 ("A1", "Hellmouth 2: what keeps a Stacker running", "Banked Fire: less heat while you hold on a mutant carrying your stacks", True),
 ("A2", "Hellmouth 3: the engine", "Dig In: the longer you stay on one mutant, the more stacks each unit lands on it", True),
 ("A3", "Hellmouth five: the payoff", "Well Done: at every so many stacks, all your stacks on it hit harder; each step multiplies the last", True),
 ("A4", "How a five-piece effect works", "Always on with five pieces; each T5 piece among them makes it stronger", True),
 ("B1", "The Stacker's keystone", "Dead Man's Grip (shroud): the trigger locks until the tank is dry or the gun locks out; more stacks a unit the longer the burst runs", False),
 ("B2", "The four exotics", "As drafted: Gusher, Clarified, Drip Tray, Dose", True),
 ("B3", "The behavior it lends", "Fixated, as its own multiplier", True),
 ("B4", "Its own behavior", "Anvil, as drafted", True),
 ("C1", "What the Stacker's pilot aims at", "The mutant already carrying the most of your stacks; if none, the toughest in reach", True),
 ("C2", "Once a kit is agreed", "Build each kit in the lab as it is agreed, and release them all together at the end", False),
 ("C3", "The kit after this one", "The Blanket", True),
 ("D1", "How many hybrid sets", "Seven, in two waves: twenty-two sets in the end", True),
]
DECIDED4 = [
 "The Stacker's kit is agreed. Hellmouth: 2 Banked Fire, 3 Dig In, 4 as today, five Well Done. Keystone: Dead Man's Grip. Exotics: Gusher, Clarified, Drip Tray, Dose. Behaviors: Anvil (its own), Fixated (lent). Pilot: stay on the mutant carrying the most stacks.",
 "A five-piece effect is always on with five pieces, and stronger with each T5 piece among them. This holds for every set.",
 "Each kit is built in the lab as it is agreed. Nothing is released until all of them are, together.",
 "The Blanket is written next.",
 "Seven hybrid sets in two waves: Tesla Coilworks, Hot Plate and Moonshine Run first; four new sets last. Twenty-two sets in the end.",
]

CH = {
 "set2": ("A1", [("fresh", "Fresh Ground", "A volley that lights a mutant that was not alight costs no fuel.", True),
                 ("open", "Wide Open", "The more mutants are alight, the less heat the gun makes.", False),
                 ("both", "A little of each", "Some fuel back for lighting new ones, some heat off for the count.", False)]),
 "set3": ("A2", [("catching", "Catching", "Each volley also lights the nearest mutants just outside the flame that are not alight yet.", True),
                 ("mouth", "Wide Mouth", "The flame widens as more mutants are alight.", False),
                 ("afterglow", "Afterglow", "A mutant goes on counting as alight for a few seconds after its fire runs out.", False)]),
 "set4": ("A3", [("dead", "The Dead Count", "A mutant that dies alight goes on counting for a while. Killing no longer thins the count.", True),
                 ("heads", "Head Count", "An elite counts as three and a boss as ten.", False),
                 ("wildfire", "Wildfire", "While most of the field is alight, fire on every mutant stops running out.", False)]),
 "set5": ("A4", [("line", "Whole Hog", "Every mutant alight makes all your fire hit harder, in a straight line up to a cap.", True),
                 ("steps", "Whole Hog, in steps", "At five, ten, fifteen alight and so on, all your fire hits harder; each step multiplies the last.", False),
                 ("all", "The Lot", "A large bonus while every mutant on the field is alight, and nothing before that.", False)]),
 "key": ("B1", [("sprinkler", "Sprinkler (nozzle)", "The flame sweeps by itself. While the trigger is held it swings back and forth across a wide arc around where you aim. Cost: the nozzle's slot, and it is on any one mutant only part of the time.", True),
                ("ring", "Ring Main (chassis)", "Fire goes out all round the pig in a ring at short reach, and aiming no longer matters. Cost: the chassis's slot, and nothing far away is touched.", False),
                ("mist", "Mist (igniter)", "Fire hangs in the air where it was sprayed for a moment and lights whatever walks into it. Cost: the igniter's slot.", False)]),
 "own": ("B3", [("kindling", "Kindling", "A mutant that catches for the first time takes a handful of extra stacks.", True),
                ("rollcall", "Roll Call", "For every so many mutants alight, each volley lands one more stack on everything in the flame.", False)]),
 "lend": ("B4", [("crowd", "Crowd-Pleaser", "A volley that touches five or more mutants hits harder. Any build with a wide flame can borrow it.", True),
                 ("sweeper", "Sweeper", "Stacks hit harder on a mutant that was not in your flame a moment ago. Any build that keeps the flame moving can borrow it.", False)]),
 "pilot": ("C1", [("unlit", "Where the most mutants not yet alight are", "It moves on as soon as everything in the flame is alight, and comes back for those about to go out.", True),
                  ("steady", "A steady sweep back and forth across the whole field", "Simple to read. It wastes time on empty ground.", False),
                  ("today", "Today's pilot: whatever is most urgent", "It protects the truck best and lights the fewest.", False)]),
}
def rec(key): return next(o for o in CH[key][1] if o[3])

EXOTICS = [
 ("Glob Launcher", "Napalm, pump (Jelly Bellows)", "Twice a second one glob lands everything the pump would have sprayed on a 150 px splat, at x3, and sticks what it lands on for 0.3 s.", "Stays, retool",
  "As today without the x3: a splat lights everything it lands on, at any range. (The x3 was a plain bonus; the stick is the Warden's.)", "Engine"),
 ("Ferment", "Napalm, chassis (Swamp-King Altar)", "Napalm bites shields and armor at x1.3.", "Rewrite",
  "While enough mutants are alight, Napalm bites shields and armor as well as it bites health. (A bite fix the engine has to earn, as Clarified is for the Stacker.)", "Payoff"),
 ("Seeps Through", "Napalm, filter (Jelly Sieve)", "Under a shield or armor, Napalm also burns the health beneath at 15%. On bare health it hits +40%.", "Rewrite",
  "Napalm that lands on a mutant already alight seeps on to the nearest one that is not.", "Engine"),
]
OTHER_NAPALM = "Contagion and Plague go to the Spreader, Tar Pit to the Warden, and Never Dries becomes Napalm's piece for the pairs."

def kit_rows():
    r = []
    def add(slot, piece, today, draft, job, part, q=""):
        r.append(dict(slot=slot, piece=piece, today=today, draft=draft, job=job, part=part, q=q))
    add("Fuel rule", "Napalm: Clings", "Napalm has no rule today.", H.FUEL_RULE["Napalm"], "Engine", "Mutants it reaches", "Decided (survey 3)")
    o = rec("set2"); add("Set, 2 pieces", "Whole Hog 2: " + o[1], "Every kill drops its materials. Loot: cut.", o[2], "Keeps it running", "Fuel to keep firing", "Survey 5, A1")
    o = rec("set3"); add("Set, 3 pieces", "Whole Hog 3: " + o[1], "Elites and bosses drop their hoard twice. Loot: cut.", o[2], "Engine", "Mutants it reaches", "Survey 5, A2")
    o = rec("set4"); add("Set, 4 pieces", "Whole Hog 4: " + o[1], "Nose to Tail: one more trophy for every boss killed. Loot: cut.", o[2], "The engine's big rule", "Mutants it reaches", "Survey 5, A3")
    o = rec("set5"); add("Set, five pieces", "Whole Hog five: " + o[1], "Prime Cut: x2 on elites and bosses. A Hunter's payoff: it moves to Meltdown.", o[2], "Payoff", "What the mutant takes", "Survey 5, A4")
    o = rec("key"); add("Keystone", o[1], "The Blanket has no keystone.", o[2], "Changes how you fire", "Mutants it reaches", "Survey 5, B1")
    for name, where, today, verdict, draft, job in EXOTICS:
        add("Exotic", "%s (%s)" % (name, where), today, draft, job, "The bite" if name == "Ferment" else "Mutants it reaches", "Survey 5, B2")
    o = rec("own"); add("Behavior, its own", o[1], "The Blanket has no behavior today.", o[2], "Payoff", "Fire leaving the gun: extra stacks", "Survey 5, B3")
    o = rec("lend"); add("Behavior, to lend", o[1], "", o[2], "Multiplier any build can borrow", "Mutants it reaches", "Survey 5, B4")
    add("Lanes that suit it", "Fan nozzle, Gusher line, Saddle Tank, Siphon, Heatsink", "The Fan carries +90% on every stack today.", "Handling only: the widest flame, flow, one big tank, fast cooling. It shares all but the nozzle with the Stacker.", "Keeps it running", "Flow, fuel, heat room, cone", "Decided (survey 3)")
    add("Affixes to top up", "Pressurized, Sticky, Recycling, Bulging, Cooled", "", "Only as far as each cap. Burn matters here with any fuel but Napalm: it is what keeps a mutant alight between sweeps.", "Filler", "Capped sums", "Decided (survey 1)")
    o = rec("pilot"); add("Pilot", "How the Shoggoth flies it", "One pilot for every build.", "Aim " + o[1][0].lower() + o[1][1:] + ". " + o[2] + " It never dwells on one mutant.", "The way to play", "", "Survey 5, C1")
    add("Weakness", "One big target", "", "Few stacks land on any one mutant, and a lone boss is a count of one. At boss fights it holds a few threat levels lower.", "", "", "Decided (survey 1)")
    return r
CHECK = [
 ("One engine", "The number of mutants alight. Clings keeps them alight, Catching and Seeps Through light more, the keystone covers more ground, The Dead Count stops kills thinning it."),
 ("Every piece has a job", "One keeps it running (the 2-piece), six grow the engine, three cash it in (the five-piece, Ferment, Kindling), one is lent out."),
 ("No job done twice", "Clings holds one Napalm stack on a mutant; nothing else in the kit stops fire running out, which is why Wildfire is not the recommended 4-piece. Catching lights from the gun and Seeps Through from a volley's overflow; neither passes fire between mutants, which is the Spreader's engine."),
 ("Nothing over a cap", "The kit holds no plain stat. The cone is capped at 150 degrees and comes from the nozzle and its lane."),
 ("Nothing against the engine", "Nothing rewards staying on one mutant."),
 ("One way to play", "Sweep a wide flame across everyone and never dwell."),
 ("A stated weakness", "One big target."),
 ("The tick is fixed", "Nothing here touches the tick."),
]
if __name__ == "__main__":
    for r in kit_rows(): print(r["slot"], "|", r["piece"], "|", r["draft"][:100])


# ---------------------------------------------------------------- the Stacker in the lab
import json as _json, os as _os
LAB = _json.load(open(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "lab5.json")))
def _l(stage, label, place="junk_bazaar"): return LAB[stage][label][place]
FOUND = [
 "As agreed, with first-guess numbers, the Stacker held 27 where today's two Hellmouth builds hold 32 and 35.",
 "The reason is fuel. Its gun can spray about 440 units a second, and one tank gives back 40 (its refill is at the cap). A held trigger on one fuel empties the tank in seconds and then sputters.",
 "So flow and heat were never its limit. Lard's pour, Gusher, Banked Fire, Dig In and the keystone each measured under one level. Drip Tray, the one piece that gives fuel back, tripled the fire (40 units a second to 129).",
 "With fuel back for stacks as part of the kit, every piece counts. Taking out the fuel line costs 5 to 7 levels; Dig In, the keystone, the behaviors or Well Done 3 to 6 each; Banked Fire 0 to 3; the pour 1 to 2.",
 "Fed, and with doubled numbers, the kit holds 37 at the balanced place and 38 at the health place, and kills the T25 boss in 20 s. Today's better Hellmouth build holds 35 and 34 and takes 32 s. Those numbers are too big: sizing brings them down.",
 "Fuel back grows with the stacks landed, so with Dig In and the keystone at full it nearly pays for itself. Sizing puts a ceiling on it.",
 "Well Done is sized at a step that needs a mutant that lives (300 stacks). At 100 it was on for everything in the flame within seconds, which made it a plain multiplier.",
 "The agreed pilot and today's pilot fly it equally well: the difference is inside the noise (about half a level between seeds).",
]
TODAY_BAND = "Today's 36 finished builds, flown on the same code, each at its own place: 30 at the bottom, 33 in the middle, 35 at the upper quarter, 39 at the top."
# what the lab flew, in the order it found things out. (label, what it is, balanced, health, armor, boss s at T25, units a second)
def lab_rows():
    L = LAB; r = []
    def add(group, what, a=None, b=None, c=None, boss=None, units=None, note=""):
        r.append(dict(group=group, what=what, a=a, b=b, c=c, boss=boss, units=units, note=note))
    t = L["today"]
    add("Today", "Hellmouth, the Hooch build", t["today_hellmouth_hooch"]["junk_bazaar"], t["today_hellmouth_hooch"]["sewer_delta"], t["today_hellmouth_hooch"]["rust_flats"], L["today_boss"]["today_hellmouth_hooch"][0], None, "One fuel, fired in bursts: its trigger is down a third of the time, where the Stacker's is down 87%.")
    add("Today", "Hellmouth, the Napalm build", t["today_hellmouth_napalm"]["junk_bazaar"], t["today_hellmouth_napalm"]["sewer_delta"], t["today_hellmouth_napalm"]["rust_flats"], L["today_boss"]["today_hellmouth_napalm"][0], None, "It loses a third of its T25 boss fights.")
    s = L["second"]
    add("1. The kit as agreed, first numbers", "Gusher worn", s["gusher"]["junk_bazaar"], s["gusher"]["sewer_delta"], s["gusher"]["rust_flats"], None, None, "Dig In x2 over 6 s; keystone up to x2 over 10 s; Well Done x1.4 a step, step 300.")
    add("1. The kit as agreed, first numbers", "Clarified worn", s["clarified_boss"]["junk_bazaar"], s["clarified_boss"]["sewer_delta"], s["clarified_boss"]["rust_flats"], None, None, "Lard bites shells at a quarter without it.")
    add("1. The kit as agreed, first numbers", "Drip Tray worn", s["drip_boss"]["junk_bazaar"], s["drip_boss"]["sewer_delta"], s["drip_boss"]["rust_flats"], None, None, "")
    w = L["worth"]; wb = L["worth_boss"]
    add("2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100)", "The whole kit, Clarified worn", w["full"]["junk_bazaar"], w["full"]["sewer_delta"], L["sweep"]["s2_double_clar"]["rust_flats"], wb["full"][0], L["fuel"]["full"]["units_s"], "Today's band, but see what carries it.")
    for k, name in [("no_five", "without Well Done"), ("no_behaviors", "without Anvil and Fixated"), ("no_exotic", "without Clarified"), ("no_keystone", "without Dead Man's Grip"),
                    ("no_2_and_3", "without Banked Fire and Dig In"), ("no_pour", "without Lard's pour"), ("todays_pilot", "flown by today's pilot")]:
        add("2. As agreed, second numbers (ramps of 2 s, sizes doubled, Well Done's step at 100)", "... " + name, w[k]["junk_bazaar"], w[k]["sewer_delta"], None, wb[k][0], None, "")
    li = L["limit"]; lb = L["limit_boss"]
    add("3. What limits it", "Well Done's step at 300 (it needs a mutant that lives)", li["deep"]["junk_bazaar"], li["deep"]["sewer_delta"], None, lb["deep"][0], None, "At 100 it was a plain multiplier on everything in the flame.")
    add("3. What limits it", "A kill keeps Dig In's time", li["keep"]["junk_bazaar"], li["keep"]["sewer_delta"], None, lb["keep"][0], None, "No gain.")
    add("3. What limits it", "A Fan nozzle (handling only) in place of the Lance", li["fan"]["junk_bazaar"], li["fan"]["sewer_delta"], None, lb["fan"][0], None, "No gain: a wider flame is not what it lacks.")
    fu = L["fuel"]
    add("3. What limits it", "Lard's pour at four times the size", fu["pour_x4"]["level"], None, None, None, fu["pour_x4"]["units_s"], "The units fired do not change: the tank is empty.")
    add("3. What limits it", "Drip Tray worn in place of Clarified", fu["drip"]["level"], None, None, None, fu["drip"]["units_s"], "Three times the fire.")
    f = L["fed"]; fb = L["fed_boss"]; fu2 = L["fed_units"]; g = L["fed2"]; gb = L["fed2_boss"]; gu = L["fed2_units"]
    G4 = "4. Fed: fuel back for stacks is part of the kit (second numbers, Well Done's step at 300, Clarified worn)"
    add(G4, "Fuel back and Banked Fire both in the kit", g["both"]["junk_bazaar"], g["both"]["sewer_delta"], None, gb["both"][0], gu["both"], "Above today's band: the numbers come down.")
    add(G4, "Fuel back in the kit, no Banked Fire", f["set2_drip_deep"]["junk_bazaar"], f["set2_drip_deep"]["sewer_delta"], None, fb["set2_drip_deep"][0], fu2["set2_drip_deep"], "")
    for k, name in [("deep_no_2_piece", "without the fuel line"), ("deep_no_dig_in", "without Dig In"), ("deep_no_keystone", "without Dead Man's Grip"), ("deep_no_five", "without Well Done"), ("deep_no_behaviors", "without Anvil and Fixated")]:
        add(G4, "... " + name, f[k]["junk_bazaar"], f[k]["sewer_delta"], None, fb[k][0], fu2[k], "")
    add(G4, "... both in the kit, without Lard's pour", g["both_no_pour"]["junk_bazaar"], g["both_no_pour"]["sewer_delta"], None, gb["both_no_pour"][0], gu["both_no_pour"], "Once the tank is fed the pour counts.")
    add(G4, "... both in the kit, twice the fuel back", g["both_fuel_x2"]["junk_bazaar"], g["both_fuel_x2"]["sewer_delta"], None, gb["both_fuel_x2"][0], gu["both_fuel_x2"], "No more level: the gun cannot spray faster.")
    add(G4, "The tank simply refills three times as fast while firing", f["tank_x3_deep"]["junk_bazaar"], f["tank_x3_deep"]["sewer_delta"], None, fb["tank_x3_deep"][0], fu2["tank_x3_deep"], "The same result by a plain route.")
    add("5. Fed, with the first numbers", "Fuel back in the kit, first numbers", g["first_fed"]["junk_bazaar"], g["first_fed"]["sewer_delta"], None, gb["first_fed"][0], gu["first_fed"], "Too small: the fuel never builds. The right numbers lie between these and the second ones.")
    return r
NUMBERS = [
 ("Lard's pour", "Flow up to +50% after 4 s of holding", "Flow up to +100% after 2 s", "Worth nothing until the tank is fed; 1 to 2 levels after."),
 ("Gusher", "The pour climbs twice as high", "The same", "Nothing unfed. Not flown fed."),
 ("Banked Fire", "5% less heat per 100 stacks on the mutant, up to 50%", "The same", "0 to 3 levels, fed."),
 ("Dig In", "Up to x2 stacks a unit after 6 s on one mutant", "Up to x3 after 2 s", "3 to 5.5 levels, fed."),
 ("Well Done", "x1.4 at every 300 stacks, four steps (x3.8 at 1,200)", "x1.8 a step, four steps (x10.5); step 100, then 300", "About 4 levels at a step of 300."),
 ("Dead Man's Grip", "+10% stacks a unit for each second of the burst, up to x2", "+50% a second, up to x3", "3 to 6 levels, fed."),
 ("Anvil", "Every tenth unit lands 12 stacks on the most-stacked mutant", "The same", "About 3 levels with Fixated."),
 ("Clarified", "From 100 Lard stacks on a mutant, Lard bites its shell as it bites health", "The same", "Up to 3 levels where there are shells."),
 ("Drip Tray (fuel back)", "20 fuel for every 200 stacks landed on one mutant", "The same", "5 to 7 levels as part of the kit. It needs a ceiling."),
]
FOUND_SHORT = [
 "As agreed, with first-guess numbers, it held 27. Today's two Hellmouth builds hold 32 and 35.",
 "The reason is fuel. Its gun can spray about 440 units a second and one tank gives back 40. A held trigger empties the tank in seconds, then sputters.",
 "So Lard's pour, Gusher, Banked Fire, Dig In and the keystone each measured under one level. Drip Tray, the one piece that gives fuel back, tripled the fire.",
 "With fuel back as part of the kit, every piece counts: 3 to 7 levels each. The kit then holds 37 and kills the T25 boss in 20 s, against 35 and 32 s for today's better Hellmouth build. Those numbers are too big and come down in sizing.",
]
