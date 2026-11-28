"""Draft 6: survey 5 agreed the Blanket's kit and the swap in the Stacker's. Both are built in the lab and sized to 35 at the balanced place."""
import json, os
import data5 as J
LAB = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lab6.json")))

S5 = [
 ("A1", "Whole Hog 2: what keeps a Blanket running", "Fresh Ground: a volley that lights a mutant that was not alight costs no fuel", True),
 ("A2", "Whole Hog 3: the engine", "Catching: each volley also lights the nearest mutants just outside the flame", True),
 ("A3", "Whole Hog 4: the engine's big rule", "The Dead Count: a mutant that dies alight goes on counting for a while", True),
 ("A4", "Whole Hog five: the payoff", "Whole Hog: every mutant alight makes all your fire hit harder, in a straight line up to a cap", True),
 ("B1", "The Blanket's keystone", "Sprinkler (nozzle): the flame sweeps by itself across a wide arc", True),
 ("B2", "The three exotics", "As drafted: Glob Launcher, Ferment, Seeps Through", True),
 ("B3", "Its own behavior", "Kindling: a mutant that catches for the first time takes a handful of extra stacks", True),
 ("B4", "The behavior it lends", "Crowd-Pleaser: a volley that touches five or more mutants hits harder", True),
 ("C1", "What the Blanket's pilot aims at", "Where the most mutants not yet alight are", True),
 ("D1", "Where the Stacker's fuel line lives", "Swap them: Drip Tray becomes Hellmouth's 2-piece, Banked Fire becomes the exotic", True),
 ("D2", "What a finished kit should hold", "35: today's upper quarter", True),
 ("D3", "The next kit to build in the lab", "Size the Stacker and build the Blanket together, and show me both tables", True),
]
DECIDED5 = [
 "The Blanket's kit is agreed as drafted. Whole Hog: 2 Fresh Ground, 3 Catching, 4 The Dead Count, five Whole Hog. Keystone: Sprinkler. Exotics: Glob Launcher, Ferment, Seeps Through. Behaviors: Kindling (its own), Crowd-Pleaser (lent). Pilot: aim where the most mutants not yet alight are.",
 "The Stacker's fuel line is its 2-piece: Drip Tray moves into Hellmouth 2 and Banked Fire becomes the exotic.",
 "Every finished kit is sized to hold threat 35 at the balanced place. Its weakness costs it a few levels where it is punished.",
 "The Stacker is sized and the Blanket built together.",
]

def _r(stage, label):
    v = LAB[stage][label]
    return v.get("junk_bazaar"), v.get("sewer_delta"), v.get("rust_flats"), (v["boss"][0] if v.get("boss") else None), v.get("units_s")
def _d(a, b):
    return None if a is None or b is None else round(a - b, 1)

def stacker_rows():
    r = []
    def add(group, what, stage, label, note=""):
        a, b, c, boss, u = _r(stage, label); r.append(dict(group=group, what=what, a=a, b=b, c=c, boss=boss, units=u, note=note))
    add("The kit", "Clarified worn", "stk_final", "exo_clarified", "The sized kit: 35 at the balanced place.")
    add("The kit", "No exotic", "stk_final", "exo_none", "")
    add("The kit", "Gusher worn", "stk_final", "exo_gusher", "No better than no exotic.")
    add("The kit", "Banked Fire worn", "stk_final", "exo_banked", "No better than no exotic.")
    for k, name in [("no_2_piece", "the fuel line (Hellmouth 2)"), ("no_five", "Well Done"), ("no_behaviors", "Anvil and Fixated"), ("no_keystone", "Dead Man's Grip"), ("no_dig_in", "Dig In"), ("no_pour", "Lard's pour")]:
        add("Without one piece (Clarified worn)", "Without " + name, "stk_final", k, "")
    add("Pilot", "Flown by today's pilot", "stk_final", "todays_pilot", "A level more than the agreed pilot.")
    add("The pour as fuel (a held burst's units take 30% less fuel)", "Clarified worn", "stk_fix", "pourfuel30_clarified", "")
    add("The pour as fuel (a held burst's units take 30% less fuel)", "No exotic", "stk_fix", "pourfuel30_none", "")
    add("The pour as fuel (a held burst's units take 30% less fuel)", "Gusher worn (the saving doubled)", "stk_fix", "pourfuel30_gusher", "Still no better than no exotic: by then the gun is no longer short of fuel.")
    return r
def stacker_worth():
    f = LAB["stk_final"]; full = f["exo_clarified"]; none = f["exo_none"]
    w = []
    for k, name in [("no_2_piece", "The fuel line (Hellmouth 2, Drip Tray's rule)"), ("no_five", "Well Done (five pieces)"), ("no_behaviors", "Anvil and Fixated"), ("no_keystone", "Dead Man's Grip"), ("no_dig_in", "Dig In (Hellmouth 3)"), ("no_pour", "Lard's pour")]:
        w.append((name, _d(full["junk_bazaar"], f[k]["junk_bazaar"]), _d(full["sewer_delta"], f[k]["sewer_delta"])))
    w.append(("Clarified (over no exotic)", _d(full["junk_bazaar"], none["junk_bazaar"]), _d(full["sewer_delta"], none["sewer_delta"])))
    w.append(("Gusher (over no exotic)", _d(f["exo_gusher"]["junk_bazaar"], none["junk_bazaar"]), _d(f["exo_gusher"]["sewer_delta"], none["sewer_delta"])))
    w.append(("Banked Fire (over no exotic)", _d(f["exo_banked"]["junk_bazaar"], none["junk_bazaar"]), _d(f["exo_banked"]["sewer_delta"], none["sewer_delta"])))
    return w
STACKER_NUMBERS = [
 ("Lard's pour", "Flow up to +90% after 2.5 s of holding", "Worth nothing: the gun is short of fuel, not flow."),
 ("Hellmouth 2, the fuel line", "20 fuel back for every 200 stacks landed on one mutant; never more than 75% of the fuel the volley spent", ""),
 ("Hellmouth 3, Dig In", "Up to x2.75 stacks a unit after 3 s on one mutant", ""),
 ("Hellmouth 4", "As today: stacks do not run out in the flame", ""),
 ("Hellmouth five, Well Done", "x1.7 at every 300 stacks on a mutant, four steps (x8.4 at 1,200)", ""),
 ("Dead Man's Grip", "+40% stacks a unit for each second of the burst, up to x2.75", ""),
 ("Anvil", "Every tenth unit lands 12 stacks on the most-stacked mutant", ""),
 ("Fixated", "As today (+8% a second, up to +160%), as its own multiplier", ""),
 ("Clarified", "From 100 Lard stacks on a mutant, Lard bites its shell as it bites health", ""),
 ("Gusher", "The pour climbs twice as high", "Worth nothing."),
 ("Banked Fire", "5% less heat per 100 stacks on the mutant, up to 50%", "Worth nothing: heat is not what stops it."),
 ("Dose (Rad Syrup)", "As today", "Not flown yet: it needs a Rad Syrup tank beside the Lard."),
]

def blanket_rows():
    r = []
    def add(group, what, stage, label, note=""):
        a, b, c, boss, u = _r(stage, label)
        r.append(dict(group=group, what=what, a=a, b=b, c=c, boss=boss, units=u, alight=LAB[stage][label].get("blk_avg"), note=note))
    add("Today", "Whole Hog, the Napalm build", "blk_first", "today_whole_hog_napalm", "A loot set today: its damage is a Flashpoint keystone and lanes.")
    add("Today", "Whole Hog, the Thermite build", "blk_first", "today_whole_hog_thermite", "")
    add("As agreed, first numbers", "The kit with the Sprinkler, Ferment worn", "blk_first", "kit_ferment", "Whole Hog at +5% a mutant; the fuel line gave back 20 units in a whole run.")
    add("The kit, second numbers, a Fan nozzle in the keystone's place", "Ferment worn", "blk_final", "exo_ferment", "The sized kit: 35 at the balanced place.")
    add("The kit, second numbers, a Fan nozzle in the keystone's place", "No exotic", "blk_final", "exo_none", "")
    add("The kit, second numbers, a Fan nozzle in the keystone's place", "Glob Launcher worn", "blk_final", "exo_glob", "Worse than no exotic: a splat reaches fewer mutants than the flame.")
    add("The kit, second numbers, a Fan nozzle in the keystone's place", "Seeps Through worn", "blk_final", "exo_seeps", "No better than no exotic.")
    add("Keystones (Ferment worn)", "Sprinkler, a 60 degree swing", "blk_final", "key_sprinkler60", "Worse than no keystone. Wider swings were worse still (120 degrees: 31.8, 180: 30.3).")
    add("Keystones (Ferment worn)", "Mist, hanging 2 s", "blk_final", "key_mist_2s", "Better than no keystone.")
    for k, name in [("no_five", "Whole Hog (five pieces)"), ("no_behaviors", "Kindling and Crowd-Pleaser"), ("no_2", "Fresh Ground (the fuel line)"), ("no_4", "The Dead Count"), ("no_3", "Catching"), ("no_clings", "Napalm's Clings")]:
        add("Without one piece (Ferment worn, no keystone)", "Without " + name, "blk_final", k, "")
    add("Pilot", "Flown by today's pilot", "blk_final", "todays_pilot", "The same as the Blanket's pilot.")
    add("Head Count in Catching's place", "An elite counts as three, a boss as ten", "blk_heads", "heads", "")
    return r
def blanket_worth():
    f = LAB["blk_final"]; full = f["exo_ferment"]; none = f["exo_none"]
    w = []
    for k, name in [("no_five", "Whole Hog (five pieces)"), ("no_behaviors", "Kindling and Crowd-Pleaser"), ("no_2", "Fresh Ground (the fuel line)"), ("no_4", "The Dead Count (Whole Hog 4)"), ("no_3", "Catching (Whole Hog 3)"), ("no_clings", "Napalm's Clings")]:
        w.append((name, _d(full["junk_bazaar"], f[k]["junk_bazaar"]), _d(full["sewer_delta"], f[k]["sewer_delta"])))
    w.append(("Ferment (over no exotic)", _d(full["junk_bazaar"], none["junk_bazaar"]), _d(full["sewer_delta"], none["sewer_delta"])))
    w.append(("Glob Launcher (over no exotic)", _d(f["exo_glob"]["junk_bazaar"], none["junk_bazaar"]), _d(f["exo_glob"]["sewer_delta"], none["sewer_delta"])))
    w.append(("Seeps Through (over no exotic)", _d(f["exo_seeps"]["junk_bazaar"], none["junk_bazaar"]), _d(f["exo_seeps"]["sewer_delta"], none["sewer_delta"])))
    w.append(("Sprinkler (over no keystone)", _d(f["key_sprinkler60"]["junk_bazaar"], full["junk_bazaar"]), _d(f["key_sprinkler60"]["sewer_delta"], full["sewer_delta"])))
    w.append(("Mist (over no keystone)", _d(f["key_mist_2s"]["junk_bazaar"], full["junk_bazaar"]), _d(f["key_mist_2s"]["sewer_delta"], full["sewer_delta"])))
    w.append(("Head Count (over Catching)", _d(LAB["blk_heads"]["heads"]["junk_bazaar"], full["junk_bazaar"]), _d(LAB["blk_heads"]["heads"]["sewer_delta"], full["sewer_delta"])))
    return w
BLANKET_NUMBERS = [
 ("Napalm's Clings", "A mutant's last Napalm stack does not run out", "Worth nothing: in a fight Napalm outlasts the gaps between sweeps."),
 ("Whole Hog 2, Fresh Ground", "40 fuel back for every mutant lit that was not alight", "As worded (the volley costs no fuel) it gave back 20 units a run: a volley is one or two units."),
 ("Whole Hog 3, Catching", "Each volley lights up to 3 mutants within 20 degrees and a quarter more reach of the flame", "Worth nothing: the flame reaches them a moment later anyway."),
 ("Whole Hog 4, The Dead Count", "A mutant that dies alight counts for 6 s more", ""),
 ("Whole Hog five", "+30% for every mutant alight, up to +600% at twenty", "At the first guess of +5% it was worth under a level."),
 ("Sprinkler", "The flame swings across 60 degrees, there and back in 2 s", "Costs a level: it takes the Fan's slot, and a flame that leaves a mutant lands fewer stacks on it."),
 ("Mist (not agreed; tried)", "Where the flame was hangs for 2 s; a mutant not alight that walks in takes 4 stacks", "Worth up to a level and a half."),
 ("Kindling", "A mutant catching for the first time takes 12 extra stacks", ""),
 ("Crowd-Pleaser", "+100% once a volley has touched five mutants", ""),
 ("Ferment", "With 8 mutants alight, Napalm bites shells as it bites health", "Carries the kit where there are shells."),
 ("Glob Launcher", "As today without the x3", "Worth less than nothing."),
 ("Seeps Through", "Half of what lands on a mutant already alight lands on the nearest that is not, up to 3 a volley", "Worth nothing."),
]
FOUND6 = [
 "Both kits hold the target with their best exotic worn. The Stacker with Clarified: 34.9 at the balanced place, 32.3 at the health place, 29.3 at the armor place. The Blanket with Ferment and no keystone: 35.5, 32.4, 28.1.",
 "Their weaknesses show where they should. The Stacker kills the T25 boss in 21 s and the Blanket in 32 s.",
 "The Stacker's working pieces: the fuel line (4 to 5 levels), Well Done (4 to 5), the behaviors (3 to 4), the keystone (2 to 3.5), Dig In (1.5 to 3), Clarified (2 where there are shells).",
 "The Stacker's dead pieces: Lard's pour, Gusher and Banked Fire. Each is worth nothing, because the gun is short of fuel, not of flow or heat room. The pour rewritten as fuel (a held burst's units take 30% less) is worth 1 to 3 levels.",
 "The Blanket's working pieces: Whole Hog's five-piece (6 levels), Ferment (5 at the balanced place, 1 at the health place), the behaviors (2), the fuel line (1.5), The Dead Count (1).",
 "The Blanket's dead pieces: Clings, Catching, Seeps Through, Glob Launcher (which costs about a level) and the Sprinkler (which costs a level at a 60 degree swing and more at wider ones). The reason is the same for all five: the field is small, and a Fan nozzle aimed by the pilot already lights almost every mutant in reach. Lighting more has nowhere to go.",
 "Two things tried in their place did a little better: Mist as the keystone (0.6 to 1.5 levels over no keystone) and Head Count as the 3-piece (0 to 1.4 over Catching). Both gains are close to the noise.",
 "The Stacker's own pilot holds a level less than today's pilot. The Blanket's pilot and today's fly it the same.",
 "Eight of the twenty-two pieces picked from words alone turned out to be worth nothing in the lab. Each option should be flown before it is put to you.",
]
NOISE = "Four seeds a cell. Seeds differ by about three quarters of a level, so a difference under one level means nothing."
if __name__ == "__main__":
    for r in stacker_rows(): print(r["group"][:30], "|", r["what"], r["a"], r["b"], r["c"], r["boss"], r["units"])
    for w in stacker_worth(): print(w)
    for r in blanket_rows(): print(r["group"][:30], "|", r["what"], r["a"], r["b"], r["c"], r["boss"], r["units"], r["alight"])
    for w in blanket_worth(): print(w)

FOUND6_SHORT = [
 "Both kits hold the target with their best exotic. Stacker with Clarified: 34.9 at the balanced place, 32.3 at the health place, 29.3 at the armor place. Blanket with Ferment: 35.5, 32.4, 28.1.",
 "The weaknesses show where they should: the Stacker kills the T25 boss in 21 s, the Blanket in 32 s.",
 "But eight of the twenty-two pieces are worth nothing. Stacker: Lard's pour, Gusher, Banked Fire. Blanket: Clings, Catching, Seeps Through, Glob Launcher, and the Sprinkler, which costs a level.",
 "The Stacker's three fail for one reason: the gun is short of fuel, so more flow and less heat change nothing. The Blanket's five fail for another: the field is small, and a Fan nozzle already lights almost everything in reach.",
 NOISE,
]
