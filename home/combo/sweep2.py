"""Overlap sweep 2: effects that land in one shared sum or under one cap, so the second one adds little.
Reads piles/piles.json (the 36 ads' finished kits, caps on and lifted), /tmp/combo/combos.csv, /tmp/combo/combo.json.
Writes sweep2.xlsx (three tabs) and sweep2.json."""
import csv, json, collections
from openpyxl import Workbook
from openpyxl.styles import PatternFill, Font, Alignment

P = json.load(open('/home/claude/combo/piles/piles.json'))
C = json.load(open('/tmp/combo/combo.json'))
R = list(csv.DictReader(open('/tmp/combo/combos.csv')))
SETN = {k: v['name'] for k, v in C['sets'].items()}
KEYN = {k: v['name'] for k, v in C['keystones'].items()}
EXO = C['exotics']
HEAT = 0.6            # the heat share the sums are worked at (a hot build sits between half and full)

SET_MULT = {"hellmouth": 0.0, "grease": 0.0, "deep_fryer": 0.3, "moonshine_run": 0.3, "glacier": 1.2, "meltdown": 1.2, "slow_cooker": 1.4, "boiler_room": 1.6,
            "bandolier": 1.2, "tesla": 2.0, "hot_plate": 1.0, "nutcracker": 0.5, "whole_hog": 1.0, "last_call": 1.0, "freezer": 0.0, "potluck": 0.0, "test_kitchen": 0.0, "oven_mitts": 0.0}
SETPLAIN = {SETN[k]: 4 * 0.14 * v for k, v in SET_MULT.items()}       # four T5 pieces
# what an exotic adds to the per-mutant burn sum (the same sum as Opportunist, Critical Mass, Stoker, Slow Cooker's outside bonus)
TICK = {"Crispy": (4.0, "+400% on a crispy mutant"), "Smelter": (4.0, "+300% on smelted armor's owner and +100% Thermite"), "Dose": (4.0, "up to +400%"),
        "Radiation Sickness": (2.0, "up to +200%"), "Never Dries": (2.0, "up to +200%"), "Hard Glow": (1.0, "+100% for 6 s"), "Overload": (1.0, "+100% for 4 s"),
        "Parallel Circuit": (1.0, "+100% Ion Gel"), "Tenderise": (0.5, "+50% on bare health"), "Seeps Through": (0.4, "+40% on bare health"), "Slick": (0.3, "+30%")}
NOHEAT5 = {"Bandolier": 0.72, "Moonshine Run": 0.72, "Potluck": 0.36, "Test Kitchen": 0.30}

def pct(x): return "%+d%%" % round(x * 100)

# ---------------------------------------------------------------- the 36 ads
ads = []
for r in P:
    t = r['tanks'][0]
    beh = r['beh']; tb = t['beh']
    muts = r['muts']
    def over(key, base_i=2):
        a, b, base = t[key][0], t[key][1], (t[key][2] if len(t[key]) > 2 else None)
        return a, b, base
    burn_c, burn_r = t['burn'][0] / t['burn'][2] - 1, t['burn'][1] / t['burn'][2] - 1
    pot_c, pot_r = t['dmg'][0] / t['dmg'][2] - 1, t['dmg'][1] / t['dmg'][2] - 1
    reg_w = 1 - t['regen'][0] / t['regen'][1]
    cap_w = 1 - t['capacity'][0] / t['capacity'][1]
    n_aff = {a: sum(v['aff'].get(a, 0) for v in r['prim'].values()) for a in r['aff']}
    exo_rule = EXO[r['exo']]['rule'] if r['exo'] in EXO else ''
    flash = 'flashpoint' in tb
    # the plain sum on every unit (flamethrower.unit_bonus): always-on parts, at HEAT
    A = {}
    for k, lab in (("fan_bonus", "Fan nozzle"), ("flash_bonus", "Flash igniter"), ("set_bonus", "the set's plain bonus")):
        if tb.get(k, 0) > 0: A[lab] = tb[k]
    if tb.get('fever', 0) > 0: A["Fever Grip"] = tb['fever'] * HEAT
    if tb.get('heat_damage', 0) > 0: A["Boiler Room 3"] = tb['heat_damage'] * HEAT
    if 'fixated' in muts: A["Fixated"] = tb.get('fixated_cap', 1.6)
    Asum = sum(A.values())
    notes = []
    # the per-mutant burn sum
    T = {}
    if not flash:
        if tb.get('stoker', 0) > 0: T["Stoker igniter"] = tb.get('stoker_cap', 0.2)
        if tb.get('critical_mass', 0) > 0: T["Critical Mass (Meltdown 4)"] = 0.5
        if tb.get('outside_bonus', 0) > 0: T["Slow Cooker's outside bonus"] = tb['outside_bonus']
    if exo_rule in TICK: T[exo_rule] = TICK[exo_rule][0]
    Tsum = sum(T.values())
    dead, thin = [], []
    slow_src = any(k in tb for k in ("chill", "fz_chill", "hp_slow")) or exo_rule in ("Fried Stiff", "Greased Feed", "Slick", "Tar Pit", "Radiation Sickness")
    for m in muts:
        if flash and m in ("chill", "cull", "opportunist", "spread"):
            dead.append("%s (nothing burns under Flashpoint)" % {"chill": "Chilling", "cull": "Culling", "opportunist": "Opportunist", "spread": "Spreading"}[m])
        elif m == "anvil" and "fixated" not in muts:
            dead.append("Anvil (needs Fixated)")
        elif m == "opportunist" and not slow_src:
            dead.append("Opportunist (nothing in the build slows)")
        elif m == "chill" and (tb.get('chill', 0) > 0.2 or 'fz_chill' in tb):
            dead.append("Chilling (the set's slow is stronger; only its slower boss bite is left)")
        elif m == "opportunist" and Tsum > 0:
            thin.append("Opportunist +90%% lands as %s" % pct(0.9 / (1 + Tsum)))
        elif m in ("dregs", "primed", "pent_up") and Asum > 0.5:
            v = {"dregs": 0.8, "primed": 1.8, "pent_up": 3.0}[m]
            thin.append("%s %s lands as %s" % ({"dregs": "Dregs", "primed": "Primed", "pent_up": "Pent-Up"}[m], pct(v), pct(v / (1 + Asum))))
    ads.append(dict(ad=r['ad'], set=SETN.get(r['set'], r['set']), key=KEYN.get(r['key'], r['key']), exo=exo_rule, aff=", ".join(r['aff']),
                    burn_r=burn_r, burn_c=burn_c, pot_r=pot_r, pot_c=pot_c, reg_w=reg_w, cap_w=cap_w, n_aff=n_aff, A=A, Asum=Asum, T=T, Tsum=Tsum, dead=dead, thin=thin, capped=r['capped']))

n = len(ads)
st = dict(burn=sum(a['burn_r'] > a['burn_c'] + 0.005 or 'burn_pct' in a['capped'] for a in ads), burn_over=sum(a['burn_r'] > a['burn_c'] + 0.05 for a in ads), regen=sum(a['reg_w'] > 0.005 for a in ads), cap=sum(a['cap_w'] > 0.005 for a in ads),
          pot=sum(a['pot_r'] > a['pot_c'] + 0.005 for a in ads), dead=sum(bool(a['dead']) for a in ads), deadn=sum(len(a['dead']) for a in ads))
print(st)
for a in ads[:0]:
    print(a['ad'], 'burn %.2f/%.2f' % (a['burn_r'], a['burn_c']), 'pot %.2f/%.2f' % (a['pot_r'], a['pot_c']), 'regw %.0f%% capw %.0f%%' % (a['reg_w'] * 100, a['cap_w'] * 100), 'A', {k: round(v, 2) for k, v in a['A'].items()}, 'T', a['T'], a['dead'], a['thin'])

# ---------------------------------------------------------------- the 5,292 combinations
def tags(r):
    s, k, x = r['Set'], r['Keystone'], r['Exotic rule']
    out = []
    if k == "Fever Grip" and s == "Boiler Room":
        f, b = 5.0 * HEAT, 1.2 * HEAT
        out.append(("Thinned", "Boiler Room's 3-piece (+1.2%% a point of heat) goes into the same sum as Fever Grip (+5%% a point). At %d%% heat the 3-piece's %s lands as %s" % (HEAT * 100, pct(b), pct(b / (1 + f)))))
    if k == "Fever Grip" and SETPLAIN.get(s, 0) >= 0.5:
        f = 5.0 * HEAT
        out.append(("Thinned", "%s's plain bonus for wearing the set (%s on every stack) goes into the same sum as Fever Grip. At %d%% heat it lands as %s" % (s, pct(SETPLAIN[s]), HEAT * 100, pct(SETPLAIN[s] / (1 + f)))))
    if k != "Flashpoint" and x in TICK and TICK[x][0] >= 2.0:
        if s == "Meltdown":
            out.append(("Thinned", "Meltdown's 4-piece (Critical Mass, +50%%) goes into the same sum as %s (%s). Next to it the +50%% lands as %s" % (x, TICK[x][1], pct(0.5 / (1 + TICK[x][0])))))
        if s == "Slow Cooker":
            out.append(("Thinned", "Slow Cooker's bonus outside the cone (+70%%) goes into the same sum as %s (%s). Next to it the +70%% lands as %s" % (x, TICK[x][1], pct(0.7 / (1 + TICK[x][0])))))
    if x == "Gusher" and k == "Fever Grip":
        out.append(("Cancels", "Gusher: Lard adds no heat. With Lard as the gun's only fuel the gun never warms, and Fever Grip (damage for heat) gives nothing"))
    if x == "Gusher" and s in ("Boiler Room", "Hellmouth"):
        out.append(("Cancels", "Gusher: Lard adds no heat. With Lard as the only fuel, %s never fires: its five-piece Blowoff needs 50%% heat%s" % (s, ", and its 3-piece and Pressure Cooker need heat too" if s == "Boiler Room" else "")))
    if k == "Fever Grip" and s in NOHEAT5:
        out.append(("Works against", "%s's five-piece perk takes the heat out of %d%% of volleys; Fever Grip pays for heat" % (s, NOHEAT5[s] * 100)))
    if x == "Heat Sink" and k == "Fever Grip":
        out.append(("Works against", "Heat Sink burns the gun's heat above half; Fever Grip pays for heat, so it is held near half its bonus (it also never locks out)"))
    return out

rows = []
for r in R:
    for kind, why in tags(r):
        rows.append((r['Set'], r['Keystone'], r['Exotic'], r['Exotic rule'], r['Exotic fuel'], kind, why, r['Status'], r['In a current ad']))
cnt = collections.Counter(x[5] for x in rows)
builds = len({(x[0], x[1], x[2]) for x in rows})
print(len(rows), cnt, builds)
json.dump({"rows": rows, "ads": ads, "st": st}, open('/home/claude/combo/sweep2.json', 'w'), default=str)

# ---------------------------------------------------------------- findings
FIND = [
 ("One cap", "Burn duration", "Sticky (parts), Thickener (still), the igniter's own burn, Smoulder, Lance nozzle, Hellmouth 3, Slow Cooker 2", "Added up, then cut off at +200%",
  "All %d finished ads sit on the cap; %d are over it" % (n, st['burn_over']), "On a finished kit with Sticky on its parts, every other burn source is dead: Hellmouth 3's +20%, Slow Cooker 2's +25%, the Thickener, most of Smoulder. Sticky on seven parts is +157% alone."),
 ("One cap", "Fuel regen", "Recycling (parts), Saddle Tank (+200%)", "Added up, then cut off at +300%", "%d of %d" % (st['regen'], n), "Saddle Tank plus Recycling on seven parts is +399%: a quarter of the regen is thrown away. Half the Recycling rolls do nothing on a Saddle Tank build."),
 ("One cap", "Tank capacity", "Bulging (parts), Saddle Tank (+200%), the chassis's own size, Moonshine Run 2", "Added up, then cut off at +300%", "%d of %d" % (st['cap'], n), "Saddle Tank builds lose about 45% of their uncapped tank. Moonshine Run 2's +25% capacity is dead on a Saddle Tank."),
 ("One cap", "Stack damage", "Potent (parts), Potency Mixer, the filter's own, Distiller, Capillary, every set's '+x% stack damage' line", "Added up, then cut off at +350%", "%d of %d (both Hellmouth ads, both Grease Fire ads)" % (st['pot'], n),
  "Hellmouth's own +250% leaves room for +100%. A Distiller filter fills that alone, so Potent on the parts and the Potency Mixer add nothing on Hellmouth."),
 ("One sum", "Plain bonuses on every unit", "Fever Grip, Boiler Room 3, Fan, Flash, each set's plain bonus, Fixated, Pent-Up, Primed, Dregs, swap bonuses, Searing", "Added into one bracket: x(1 + all of them)",
  "42 Boiler Room + Fever Grip builds; 378 Fever Grip builds with a set that has a plain bonus", "Fever Grip is +300% at 60% heat. Next to it Boiler Room 3's +72% lands as +18%, Tesla's plain +112% as +28%, Dregs' +80% as +20%. Two heat-scaling pieces are one job done once."),
 ("One sum", "Extra damage on a burning mutant", "Crispy, Smelter, Dose, Radiation Sickness, Never Dries, Hard Glow, Overload, Slick; Opportunist; Critical Mass (Meltdown 4); Slow Cooker 3 and 4; Stoker igniter", "Added into one bracket per mutant",
  "50 Meltdown or Slow Cooker builds with a +200% or bigger exotic", "Next to Crispy, Smelter or Dose (+400%), Opportunist's +90% lands as +18%, Critical Mass's +50% as +10%, Slow Cooker's +70% as +14%."),
 ("One sum", "Conditional affixes (Searing and the like)", "Searing; far, close and elite lines", "Divided by the build's stack damage before they count", "Every build", "On a +300% stack damage build, Searing's +38% lands as about +9%. It is the weakest affix on any finished kit."),
 ("Multiplies (not redundant)", "Close-range, far, elite, five-piece, flare, Marked, Double Distill, Flashpoint, Cracked Open", "", "Each is its own multiplier", "", "These stack fully with each other and with the sums above. Pairs from different groups are where the real combinations are."),
 ("Dead picks", "Behaviors on the lab's finished kits", "Chilling, Culling, Opportunist, Spreading under Flashpoint", "The lab picked each ad's seven behaviors from two-seed flights; a dead one could land in seventh place",
  "%d of the 36 lab kits wear one (%d dead picks)" % (st['dead'], st['deadn']), "The ads in the game ask for no behaviors, so players are not misled. But these nine kits' lab figures were flown with six live behaviors. Swap the dead one before the next flights."),
 ("Dead picks", "Anvil", "Anvil needs Fixated on another part", "", "Measured +0.0 on all 36 ads when worn alone", "Fine by design, but it is a roll that is dead on its own."),
 ("Short openers", "Primed, Pent-Up, Steady Aim, Accumulator, Cold Start (Glacier 4)", "All pay on the first units after a pause", "Each has its own window", "Primed measured +0.2 threat on average across the 36 ads", "A finished kit fires 100+ units a second, so Primed's 25 units last a quarter of a second. Four behaviors and a set line share the 'stop, then burst' job; Primed is the dead one."),
 ("Cancels (found on the way)", "Gusher (Lard adds no heat) with heat builds", "Gusher; Fever Grip, Boiler Room, Hellmouth's Blowoff", "No heat, no bonus", "18 Fever Grip builds, 12 Boiler Room or Hellmouth builds", "With Lard as the only fuel these are Skip. The synergy tab had them as Weak."),
 ("Cancels (found on the way)", "No-heat five-piece perks with Fever Grip", "Bandolier and Moonshine Run (72% of volleys), Potluck, Test Kitchen; Heat Sink", "The perk removes the heat the keystone pays for", "182 builds", "Not a skip, but the set's five-piece works against the keystone."),
]

# ---------------------------------------------------------------- the workbook
wb = Workbook()
HEAD = PatternFill("solid", fgColor="F3F3F3"); B = Font(bold=True)
GC = {"One cap": "F8D0CC", "One sum": "FFE0B2", "Dead picks": "E57373", "Short openers": "FFF3C4", "Multiplies (not redundant)": "D9EAD3", "Cancels (found on the way)": "E1E8F5"}
ws = wb.active; ws.title = "Shared sums"
ws.append(["Sweep 2. Effects that do the same job because the game adds them into one sum, or cuts the sum off at a cap. The second one in adds little or nothing."])
ws.append(["Measured on the 36 ads' finished kits (five T5 set pieces, keystone, exotic, the ad's three affixes on every part, stills at 10). Heat sums are worked at 60% heat."])
ws.append([])
ws.append(["Kind", "The shared job", "Pieces that share it", "How the game combines them", "How many builds", "What it means"])
hr = ws.max_row
for f in FIND:
    ws.append(list(f)); ws.cell(ws.max_row, 1).fill = PatternFill("solid", fgColor=GC[f[0]])
for c in ws[hr]: c.fill = HEAD; c.font = B
for col, w in zip("ABCDEF", (22, 34, 56, 34, 34, 70)): ws.column_dimensions[col].width = w
for row in ws.iter_rows(min_row=hr + 1, max_row=ws.max_row):
    for c in row: c.alignment = Alignment(wrap_text=True, vertical="top")

ws = wb.create_sheet("Shared sums by ad")
ws.append(["Ad", "Set", "Keystone", "Exotic", "Affixes", "Burn duration (uncapped)", "Burn kept", "Regen thrown away", "Capacity thrown away", "Stack damage (uncapped)", "Stack damage kept",
           "Always-on plain bonus", "What is in it", "Burning-mutant sum", "Dead behaviors on the lab kit", "Thinned behaviors on the lab kit (at full Fixated where it has it)"])
for a in ads:
    ws.append([a['ad'], a['set'], a['key'], a['exo'], a['aff'], round(a['burn_r'], 2), round(a['burn_c'], 2), round(a['reg_w'], 2), round(a['cap_w'], 2), round(a['pot_r'], 2), round(a['pot_c'], 2),
               round(a['Asum'], 2), ", ".join("%s %s" % (k, pct(v)) for k, v in a['A'].items()), ", ".join("%s %s" % (k, pct(v)) for k, v in a['T'].items()), "; ".join(a['dead']), "; ".join(a['thin'])])
    rr = ws.max_row
    for ci in (6, 7, 8, 9, 10, 11, 12): ws.cell(rr, ci).number_format = "0%"
    if a['burn_r'] > a['burn_c'] + 0.005: ws.cell(rr, 6).fill = PatternFill("solid", fgColor="F8D0CC")
    if a['pot_r'] > a['pot_c'] + 0.005: ws.cell(rr, 10).fill = PatternFill("solid", fgColor="F8D0CC")
    if a['dead']: ws.cell(rr, 15).fill = PatternFill("solid", fgColor="F8D0CC")
for c in ws[1]: c.fill = HEAD; c.font = B; c.alignment = Alignment(wrap_text=True, vertical="top")
ws.freeze_panes = "B2"
for col, w in zip("ABCDEFGHIJKLMNOP", (24, 16, 16, 18, 24, 12, 10, 11, 11, 12, 10, 11, 44, 40, 60, 50)): ws.column_dimensions[col].width = w

ws = wb.create_sheet("Shared sums by build")
ws.append(["Set", "Keystone", "Exotic", "Exotic rule", "Exotic fuel", "Overlap", "What overlaps", "Status", "In a current ad"])
KC = {"Cancels": "E57373", "Thinned": "FFE0B2", "Works against": "FFF3C4"}
order = ["Cancels", "Thinned", "Works against"]
for x in sorted(rows, key=lambda x: (order.index(x[5]), x[0], x[1], x[2])):
    ws.append(list(x)); ws.cell(ws.max_row, 6).fill = PatternFill("solid", fgColor=KC[x[5]])
for c in ws[1]: c.fill = HEAD; c.font = B
ws.freeze_panes = "D2"
for col, w in zip("ABCDEFGHI", (18, 16, 22, 18, 14, 14, 100, 24, 12)): ws.column_dimensions[col].width = w
wb.save('/home/claude/combo/sweep2.xlsx')
print("saved", ws.max_row)
