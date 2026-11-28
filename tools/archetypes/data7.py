"""Draft 7: survey 6 fixed the two kits' dead pieces where a flown replacement existed, and sent the rest back to the lab. This is what the lab flew."""
import json, os
LAB = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lab7.json")))
SR, SR2 = LAB["arch_stacker_redraft"], LAB["arch_stacker_redraft2"]
BR, BR2, BRO = LAB["arch_blanket_redraft"], LAB["arch_blanket_redraft2"], LAB["arch_blanket_roast"]
BRO["none"] = BR2["none"]

S6 = [
 ("A1", "The numbers on the two tables", "Hold them as the lab's working numbers", True),
 ("B1", "Lard's rule: what the pour is", "Fuel: the longer the trigger is held, the less fuel each unit takes", True),
 ("B2", "Gusher and Banked Fire", "I redraft both, fly the candidates, and bring you the ones that work", True),
 ("B3", "The Stacker's pilot", "Keep its own pilot, and teach it to break off for a mutant about to bite", True),
 ("C1", "The Blanket's keystone", "Mist (igniter): fire hangs where it was sprayed and lights what walks in", True),
 ("C2", "Fresh Ground: how it reads", "Every mutant lit that was not alight puts fuel back in the tank", True),
 ("C3", "Whole Hog's 3-piece", "Head Count: an elite alight counts as three and a boss as ten", True),
 ("C4", "Clings, Glob Launcher and Seeps Through", "I redraft all three, fly the candidates, and bring you the ones that work", True),
 ("D1", "The order of work from here", "Lab first: every option is flown before it goes in a survey", True),
 ("D2", "The next family", "Burst: Flash and Charger", True),
]
DECIDED6 = [
 "The two kits' numbers stand as the lab's working numbers.",
 "Lard's pour is fuel: the longer the trigger is held, the less fuel each unit takes.",
 "The Blanket's keystone is Mist, on the igniter. The Sprinkler goes.",
 "Fresh Ground reads: every mutant lit that was not alight puts fuel back in the tank.",
 "Whole Hog's 3-piece is Head Count: an elite alight counts as three and a boss as ten. Catching goes.",
 "Gusher, Banked Fire, Clings, Glob Launcher and Seeps Through are redrafted in the lab, and only what flies well comes back.",
 "The Stacker keeps its own pilot, taught to break off for a mutant about to bite, if that flies better.",
 "Lab first: every option is flown before it goes in a survey.",
 "The next family is Burst: the Flash and the Charger.",
]
def _d(a, b): return None if a is None or b is None else round(a - b, 1)
def _row(t, lab, base, what, verdict):
    v, b = t[lab], t[base]
    return dict(what=what, a=v.get("junk_bazaar"), b=v.get("sewer_delta"), c=v.get("rust_flats"),
                da=_d(v.get("junk_bazaar"), b.get("junk_bazaar")), db=_d(v.get("sewer_delta"), b.get("sewer_delta")), dc=_d(v.get("rust_flats"), b.get("rust_flats")), verdict=verdict)
def stacker_rows():
    r = []
    def add(group, *a): x = _row(*a); x["group"] = group; r.append(x)
    add("The kit with the pour as fuel", SR2, "clarified", "none", "Clarified worn", "The kit. A little over the target: trimmed when the exotics settle.")
    add("The kit with the pour as fuel", SR2, "none", "none", "No exotic", "What every candidate is measured against.")
    add("For Gusher (on the pump)", SR, "gusher_flow", "none", "Flow climbs while the trigger is held (Lard's old rule)", "Nothing.")
    add("For Gusher (on the pump)", SR, "pump_banked", "none", "Banked Fire's rule: less heat on a stacked mutant", "Nothing.")
    add("For Gusher (on the pump)", SR, "pump_carry", "none", "A kill hands half the dead mutant's stacks to the next one", "Nothing: at this rate of fire a new mutant is deep within a second anyway.")
    add("For Gusher (on the pump)", SR2, "pump_splash2", "none", "The volley also lands on the two mutants nearest your target", "Under the noise.")
    add("For Gusher (on the pump)", SR2, "pump_splash4", "none", "The same, on four", "Under the noise.")
    add("For Gusher (on the pump)", SR2, "pump_deep2", "none", "From 1,000 Lard stacks on a mutant, Lard hits twice as hard", "Shows at the balanced place only. It is a fifth step of Well Done.")
    add("On the line (Banked Fire's part)", SR, "line_banked", "none", "Banked Fire on the line", "Costs 2 to 4 levels: an exotic part is weaker than the part it replaces, and the line is the flow part.")
    add("On the line (Banked Fire's part)", SR, "line_carry", "none", "The carry rule on the line", "The same cost.")
    add("The pilot", SR, "pilot_bite15", "clarified", "Its own pilot, breaking off for a mutant 1.5 s from biting", "Worse.")
    add("The pilot", SR, "pilot_bite30", "clarified", "Breaking off at 3 s", "Worse still.")
    add("The pilot", SR, "pilot_today", "clarified", "Today's pilot", "Level with its own pilot now that the pour is fuel.")
    return r
def blanket_rows():
    r = []
    def add(group, *a): x = _row(*a); x["group"] = group; r.append(x)
    add("The kit with Mist and Head Count", BR2, "ferment", "none", "Ferment worn", "The kit. A little over the target at the balanced place.")
    add("The kit with Mist and Head Count", BR2, "none", "none", "No exotic", "What every exotic candidate is measured against.")
    add("For Napalm's rule (measured on top of the full kit, where little shows)", BR, "rule_none", "rule_none", "No rule at all", "")
    add("For Napalm's rule (measured on top of the full kit, where little shows)", BR, "ferment", "rule_none", "Clings as agreed: the last stack does not run out", "Nothing.")
    add("For Napalm's rule (measured on top of the full kit, where little shows)", BR, "rule_fuel2", "rule_none", "Every mutant alight trickles 2 fuel a second back", "Nothing.")
    add("For Napalm's rule (measured on top of the full kit, where little shows)", BR, "rule_hold8", "rule_none", "With eight alight, Napalm does not run out", "Nothing.")
    add("For Napalm's rule (measured on top of the full kit, where little shows)", BR2, "rule_double", "ferment", "A mutant already alight takes two stacks from every unit", "Shows at the health place.")
    add("For Napalm's rule, with no exotic worn", BR2, "rule_double_none", "none", "A mutant already alight takes two stacks from every unit", "1 to 3 levels where the kit is not already at its ceiling.")
    add("For Glob Launcher (on the pump)", BR2, "glob_today_x3", "none", "As today, with its x3 back: the pump's fire lands as a splat, three times as hard", "Works. The x3 is a plain multiplier.")
    add("For Glob Launcher (on the pump)", BR, "glob_light6", "none", "The flame stays; twice a second a glob lights the thickest knot not alight, anywhere", "Nothing, though the count nearly doubles: Whole Hog stops paying at twenty.")
    add("For Seeps Through (on the filter)", BR2, "seeps_roast80", "none", "With eight alight, every mutant alight takes 80 Napalm stacks a second, no fuel spent", "Under the noise at this size.")
    add("For Seeps Through (on the filter)", BRO, "seeps_roast160", "none", "The same at 160 a second", "1 to 2.5 levels.")
    add("For Seeps Through (on the filter)", BRO, "seeps_roast320", "none", "The same at 320 a second", "1.5 to 3.5 levels.")
    return r
FOUND7 = [
 "Your survey 6 picks are in. The Stacker with the pour as fuel and Clarified holds 35.8 at the balanced place, 35.5 at the health place, 29.7 at the armor place. The Blanket with Mist, Head Count and Ferment holds 35.9, 33.9, 28.2. Both are a little over the target and get trimmed once their exotics settle.",
 "The pilot: breaking off for a mutant about to bite made the Stacker's pilot worse by 1 to 4 levels. With the pour as fuel its own pilot is level with today's (35.8 against 36.2), so it stays as you agreed it.",
 "Eleven candidate rules were flown for the five pieces sent back. Three work: Napalm landing double on what is already alight (1 to 3 levels), today's Glob Launcher with its x3 back (1 to 3), and the fire feeding itself (1 to 3.5, by size).",
 "Nothing flown for Gusher earns its place. Flow on a held trigger, less heat, stacks carried over a kill and splash onto neighbours are each under the noise. The one that shows, twice as hard from 1,000 stacks, is Well Done's job done twice.",
 "An exotic part is weaker than the part it replaces. On the pump it costs a tenth of the gun's sheet damage, on the filter a sixth, and on the line almost half, because the line is the flow part (flow 237 against 444). The Stacker's line exotic so starts 2 to 4 levels down, more than any rule flown there gives back. Banked Fire has no good home on the line.",
 "A method fault, found and fixed: near threat 36 the level barely answers to more damage. A candidate flown on top of a kit already there shows nothing even when it doubles the damage. Candidates are now measured against the kit without that piece, well under 36.",
 "That fault does not rescue the pieces called dead in survey 6. They were measured by taking them out of the full kit, and a piece worth under one level cannot be told from nothing either way.",
]
NOISE = "Four seeds a cell. Seeds differ by about three quarters of a level, so a difference under one level means nothing."
if __name__ == "__main__":
    for r in stacker_rows() + blanket_rows(): print(r["group"][:26], "|", r["what"][:60], r["a"], r["b"], r["c"], "|", r["da"], r["db"], r["dc"])
