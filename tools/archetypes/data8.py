"""Draft 8: survey 7 settled the Volume family's redrafts. The Burst family (the Flash and the Charger) was flown before anything was asked."""
import json, os
LAB = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lab8.json")))
FL, CH, R2 = LAB["flash"], LAB["charger"], LAB["round2"]
P = ("junk_bazaar", "sewer_delta", "rust_flats")

S7 = [
 ("A1", "Napalm's rule", "Clings: a mutant already alight takes two stacks from every unit", True),
 ("A2", "Glob Launcher", "As today, with its x3 back", True),
 ("A3", "Seeps Through", "The fire feeds itself: with eight alight, every mutant alight takes Napalm stacks each second with no fuel spent", True),
 ("B1", "Gusher", "Leave Gusher open until other kits show what else earns a place", True),
 ("B2", "Banked Fire, and the exotic on the line", "Banked Fire goes, and the Stacker has no exotic on the line", True),
]
DECIDED7 = [
 "Napalm's rule, Clings, reads: a mutant already alight takes two stacks from every unit.",
 "Glob Launcher stays as it is today, with its x3.",
 "Seeps Through becomes the fire feeding itself: with eight alight, every mutant alight takes Napalm stacks each second with no fuel spent.",
 "Gusher is left open until other kits show what else earns a place.",
 "Banked Fire goes. The Stacker has no exotic on the line.",
]
def _v(t, lab): return [t[lab].get(p) for p in P]
def _w(a, b): return [None if (x is None or y is None) else round(x - y, 1) for x, y in zip(a, b)]
def volume_rows():
    s, b = LAB["stk_trim"], LAB["blk_trim"]
    return [
     ("Stacker", "Clarified worn", _v(s, "wd50_clarified"), "Well Done trimmed from x1.7 to x1.5 a step."),
     ("Stacker", "No exotic", _v(s, "wd50_none"), "Gusher is open; Banked Fire is gone."),
     ("Blanket", "Ferment worn", _v(b, "hog20_ferment"), "Whole Hog trimmed from +30% to +20% a mutant alight. Halving it again changes nothing at the balanced place."),
     ("Blanket", "Glob Launcher worn", _v(b, "hog20_glob"), ""),
     ("Blanket", "Seeps Through worn", _v(b, "hog20_seeps"), "At 160 stacks a second."),
     ("Blanket", "No exotic", _v(b, "hog20_none"), ""),
    ]
def flash_rows():
    kit = _v(FL, "kit")
    r = [("The kit", "The kit as first flown, no exotic", kit, [None, None, None], "Four seeds."),
         ("The kit", "With Kick worn", _v(FL, "exo_kick"), _w(_v(FL, "exo_kick"), kit), "")]
    def piece(slot, what, without, note): r.append((slot, what, kit, _w(kit, _v(FL, without)), note))
    def alt(slot, what, lab, without, note): r.append((slot, what, _v(FL, lab), _w(_v(FL, lab), _v(FL, without)), note))
    def r2(slot, what, lab, ref, note):
        a = [R2[lab].get(p) for p in P]; b = [R2[ref].get(p) for p in P]
        r.append((slot, what, a, _w(a, b), note + " Two seeds."))
    piece("Hooch's rule", "Goes up: half of every stack's burn lands at once as well", "no_rule", "Works.")
    piece("Keystone", "Flashpoint, as today: the whole burn lands at once, harder up close", "no_keystone", "Works.")
    piece("Last Call 2", "The first 60 units after a pause take no fuel", "no_2", "Under the noise at this size.")
    r2("Last Call 2", "The same, 200 units", "fl_opener200", "fl_ref_no_2", "Works.")
    piece("Last Call 3", "A mutant the flame has not touched for a second takes the volley twice as hard", "no_3", "Nothing.")
    alt("Last Call 3", "The first second of a burst hits twice as hard", "alt3_front", "no_3", "Works.")
    piece("Last Call 4", "A volley that leaves a mutant (not an elite) under 15% of its health kills it", "no_4", "Nothing.")
    r2("Last Call 4", "The same at 30%", "fl_alt4_exec30", "fl_ref_no_4", "Nothing.")
    r2("Last Call 4", "What lands at once lands twice over", "fl_alt4_twice", "fl_ref_no_4", "Works.")
    piece("Last Call five", "The last quarter of the tank hits three times as hard", "no_five", "Works.")
    alt("Last Call five", "For a second after a kill, volleys hit twice as hard", "alt5_encore", "no_five", "Works, less.")
    for lab, name, note in [("exo_kick", "Kick, as today (chassis)", "Works."), ("exo_rocket", "Rocket Line, as today (line)", "About a level, after giving up the flow part."),
                            ("exo_redline", "Redline, as today (pump)", "Under the noise. It is a heat piece."), ("exo_door", "Door-Kicker, as today (filter)", "Nothing."),
                            ("exo_fireball", "Fireball, as today (nozzle)", "Nothing.")]:
        alt("Exotic", name, lab, "kit", note)
    for b, name, note in [("overkill", "Overkill, as today", "Shows at the health place."), ("volatile", "Volatile, as today", "The same."), ("marked", "Marked, as today", "Under the noise."),
                          ("primed", "Primed, as today", "Nothing."), ("cull", "Cull, as today", "Nothing."), ("spread", "Spread, as today", "Nothing.")]:
        r2("Behavior, worn alone", name, "fl_beh_" + b, "fl_ref_no_behaviors", note)
    alt("Pilot", "Today's pilot", "todays_pilot", "kit", "The Flash was flown by today's pilot, which already fires in bursts.")
    return r
def charger_rows():
    kit = _v(CH, "kit")
    r = [("The kit", "The kit as first flown, no exotic", kit, [None, None, None], "Four seeds."),
         ("The kit", "With Pulse worn", _v(CH, "exo_pulse"), _w(_v(CH, "exo_pulse"), kit), "")]
    def piece(slot, what, without, note): r.append((slot, what, kit, _w(kit, _v(CH, without)), note))
    def alt(slot, what, lab, without, note): r.append((slot, what, _v(CH, lab), _w(_v(CH, lab), _v(CH, without)), note))
    def r2(slot, what, lab, ref, note):
        a = [R2[lab].get(p) for p in P]; b = [R2[ref].get(p) for p in P]
        r.append((slot, what, a, _w(a, b), note + " Two seeds."))
    r.append(("Ion Gel's rule", "Holds a charge: held fire fills it in 4 s; a full charge hits five times as hard and is spent over 3 s of fire", _v(CH, "no_keystone"), _w(_v(CH, "no_keystone"), _v(CH, "no_rule_no_keystone")), "Works. Measured without the keystone."))
    piece("Keystone", "Capacitor: the gun fires only from a full charge, fires it out, and the charge hits twice as hard", "no_keystone", "Works.")
    piece("Glacier Works 2", "The tank refills twice as fast while fire is held", "no_2", "Works at the health place.")
    alt("Glacier Works 2", "Held fire on a full tank overfills it by as much again", "alt2_overfill", "no_2", "Nothing.")
    piece("Glacier Works 3", "A kill gives a tenth of a charge back", "no_3", "Shows at the health place.")
    r2("Glacier Works 3", "A kill gives three tenths of a charge back", "ch_kill30", "ch_ref_no_3", "Works.")
    alt("Glacier Works 3", "The charge fills twice as fast", "alt3_fast", "no_3", "Under the noise.")
    piece("Glacier Works 4", "The charge lasts twice as long", "no_4", "Works at the health place.")
    alt("Glacier Works 4", "Cold Start, as today: Pent-Up without the behavior", "alt4_cold_start", "no_4", "Nothing: its charge is gone in 30 units.")
    piece("Glacier Works five", "While the gun holds any charge, Ion Gel bites every pool as it bites shields", "no_five", "Works everywhere.")
    for lab, name, note in [("exo_pulse", "Pulse, as today (pump)", "Works."), ("exo_chain", "Chain Lightning, as today (nozzle)", "Works."), ("exo_parallel", "Parallel Circuit, as today (chassis)", "Works.")]:
        alt("Exotic", name, lab, "kit", note)
    for b, name, note in [("pent_up", "Pent-Up, as today", "Shows at the health place."), ("cull", "Cull, as today", "Shows at the health place."), ("marked", "Marked, as today", "Shows at the health place."),
                          ("overkill", "Overkill, as today", "Under the noise."), ("primed", "Primed, as today", "Nothing."), ("opportunist", "Opportunist, as today", "Nothing: it needs slows.")]:
        r2("Behavior, worn alone", name, "ch_beh_" + b, "ch_ref_no_behaviors", note)
    alt("Pilot", "Today's pilot", "todays_pilot", "kit", "The same: with the Capacitor the gun holds its own fire. Without it the Charger's pilot and today's also fly it the same.")
    return r
TODAY = [("Last Call, the Fryer Oil build", _v(LAB["flash_today"], "today_last_call_fryer")), ("Last Call, the Rad Syrup build", _v(LAB["flash_today"], "today_last_call_rad")),
         ("Glacier Works, the Napalm build", _v(LAB["charger_today"], "today_glacier_napalm")), ("Glacier Works, the Thermite build", _v(LAB["charger_today"], "today_glacier_thermite"))]
FOUND8 = [
 "Survey 7's picks are in and both Volume kits are trimmed to the target. Stacker with Clarified: 34.9 at the balanced place, 33.9 at the health place, 28.7 at the armor place. Blanket with Ferment: 35.8, 35.0, 28.2.",
 "The Flash and the Charger were flown before anything was asked: a first kit for each from pieces that exist, then every piece measured against the kit without it, with an alternative flown for each slot that came up weak.",
 "The Flash as first flown holds 34.6, 32.2, 28.2 with no exotic and 35.9, 34.8, 29.0 with Kick. Today's two Last Call builds hold 32.7 and 31.6 at the balanced place.",
 "What carries the Flash: the Flashpoint keystone (4 to 5 levels), the last quarter of the tank hitting three times as hard (4), Hooch going up (1.5 to 2).",
 "Three of the Flash's first set lines were weak, and a flown alternative works for each: 200 free units after a pause (1 to 2), the first second of a burst twice as hard (1 to 2.5), and what lands at once landing twice over (1.5 to 3). The execute was worth nothing at 15% or 30%.",
 "The Charger as first flown holds 31.8, 29.9, 27.7 with no exotic and 35.2, 33.6, 28.5 with Pulse. Today's two Glacier Works builds hold 34.6 and 33.6.",
 "What carries the Charger: the charge itself (5 levels), charged Ion Gel biting every pool as it bites shields (4.5), the Capacitor keystone (1 to 3). All three of its exotics work as they are today: Pulse, Chain Lightning, Parallel Circuit (2 to 3.5 each).",
 "The Charger's set lines are small at the balanced place and one to two levels at the health place: the tank refilling twice as fast while fire is held, a kill giving charge back, the charge lasting twice as long. Today's Cold Start is worth nothing: its charge is gone in 30 units.",
 "Behaviors: most of today's do nothing in either kit. Overkill and Volatile show for the Flash, Pent-Up, Cull and Marked for the Charger, each about one level at the health place and under the noise at the balanced place. Primed does nothing in either.",
 "All four kits hold about 28 at the armor place, as today's builds do. None of these four fuels bites armor.",
 "A fault of mine, caught: the Flash's execute first dealt endless damage, which the Overkill behavior carried on to everything nearby, and the first table showed 43. Every Flash number here is from after the fix.",
]
NOISE = "Four seeds a cell unless a row says two. Seeds differ by about three quarters of a level, so a difference under one level means nothing."
if __name__ == "__main__":
    for row in volume_rows(): print(row)
    for row in flash_rows() + charger_rows(): print(row[0][:18].ljust(18), row[1][:58].ljust(58), row[2], row[3])
    print(TODAY)
