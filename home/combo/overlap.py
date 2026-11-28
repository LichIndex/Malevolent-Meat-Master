"""Overlap sweep: effects that do the same job, or where the game keeps only the strongest of two.
Reads /tmp/combo/combos.csv, writes /home/claude/combo/overlap.xlsx (two tabs) and overlap.json."""
import csv, json, collections
from openpyxl import Workbook
from openpyxl.styles import PatternFill, Font, Alignment

R = list(csv.DictReader(open('/tmp/combo/combos.csv')))

SLOW_EXO = {"Fried Stiff": "60%", "Greased Feed": "60%", "Slick": "50%", "Tar Pit": "up to 55%", "Radiation Sickness": "up to 50%"}
LONG_STUN = {"Hard Glow": "2.5 s", "Rocket Vent": "2 s", "Cracked Open": "2 s", "Slip": "1.5 s", "Storm Line": "1.5 s", "Static Field": "1.5 s"}

# kind: Dead line (one piece's line does nothing), Same job (two pieces do one job), Bug, Name clash
def tags(r):
    s, k, x = r['Set'], r['Keystone'], r['Exotic rule']
    out = []
    if s == "Deep Fryer" and k == "Feeding Frenzy":
        out.append(("Dead line", "Deep Fryer's 3-piece (+150% within 220 px) does nothing: the game keeps only the strongest close-range bonus, and Feeding Frenzy's is +220% within 280 px"))
    if s == "Glacier Works" and x in SLOW_EXO:
        out.append(("Same job" if x == "Fried Stiff" else "Dead line",
                    "Glacier's 3-piece slow (30%%) does nothing: slows don't add, the strongest wins, and %s slows %s%s" % (x, SLOW_EXO[x], ". Fried Stiff does nothing else, so both pieces spend themselves on one slow" if x == "Fried Stiff" else "")))
    if s == "Walk-In Freezer" and x in SLOW_EXO:
        out.append(("Same job" if x == "Fried Stiff" else "Partly dead",
                    "Freezer's chill slow (up to 40%%) is covered by %s (%s); its freeze still builds on its own meter%s" % (x, SLOW_EXO[x], ". Fried Stiff's only job, a slow that turns on Cold Snap, the Freezer already does" if x == "Fried Stiff" else "")))
    if s == "Hot Plate" and x in SLOW_EXO:
        out.append(("Partly dead", "Hot Plate's 3-piece patch slow (30%%) is covered by %s (%s); the patch's burn still counts" % (x, SLOW_EXO[x])))
    if k == "Can Opener" and x in ("Fry Basket", "Gusher", "Rendering"):
        out.append(("Partly dead", "Can Opener already gives every pool the fuel's best bite x1.3, so %s's bite fix does nothing (its other half still works)" % x))
    if s == "Hellmouth" and x == "Never Dries":
        out.append(("Partly dead", "Hellmouth's 4-piece already stops stacks expiring in the cone, so Never Dries' reset only matters outside it (its +3% a stack still works)"))
    if s == "Hellmouth" and x == "Half-Life":
        out.append(("Partly dead", "Hellmouth's 4-piece already stops stacks expiring in the cone, so Half-Life's x4 duration only matters outside it"))
    if s == "Bandolier" and k == "Gatling Drum":
        out.append(("Partly dead", "Gatling Drum never swaps: Bandolier's 3-piece (swap bonus) and 4-piece (Quick Draw) do nothing; the 2-piece mount is why it still flies"))
    if s == "Potluck" and x == "Contagion":
        out.append(("Same job", "Potluck already passes 10 stacks a second to every mutant within 40 px; Contagion passes 4 a second to touching mutants carrying fewer, which Potluck has already evened out"))
    if s == "Potluck" and x == "Glow":
        out.append(("Same job", "Potluck and Glow both pass stacks to neighbours each second; Glow reaches further (90 px) but only Rad Syrup and only to mutants carrying fewer"))
    if s == "Tesla Coilworks" and x in LONG_STUN:
        out.append(("Bug", "Tesla's 3-piece sets a mutant's stun to 1 s when its shield breaks, even if %s already stunned it for %s: it cuts the longer stun short" % (x, LONG_STUN[x])))
    if s == "Deep Fryer" and x == "Battered":
        out.append(("Name clash", "Two different effects both called Battered: Deep Fryer's 4-piece (+8% a stack within 220 px) and the Deep-Fry Crown (+50% a second in the oil)"))
    if s == "Meltdown" and x == "Critical Mass":
        out.append(("Name clash", "Two different effects both called Critical Mass: Meltdown's 4-piece (+50% at 30 stacks of one fuel) and the Half-Life Crown (bursts at 60 Rad stacks)"))
    return out

rows = []
for r in R:
    for kind, why in tags(r):
        rows.append((r['Set'], r['Keystone'], r['Exotic'], r['Exotic rule'], r['Exotic fuel'], kind, why, r['Status'], r['In a current ad']))
cnt = collections.Counter(x[5] for x in rows)
pairs = collections.Counter((x[5], x[6].split(':')[0][:60]) for x in rows)
print(len(rows), cnt)
json.dump(rows, open('/home/claude/combo/overlap.json', 'w'))

# findings: what the game does with two of a kind, and the pieces that share a job
FIND = [
 # (group, finding, pieces, how the game combines them, builds affected, what to do)
 ("Dead in a build", "Two close-range damage bonuses", "Deep Fryer 3-piece; Feeding Frenzy; a Bloom nozzle", "Strongest wins (one number per tank)", "42 (Deep Fryer + Feeding Frenzy), and any Deep Fryer build on a Bloom nozzle", "Deep Fryer's 3-piece is dead on the Brawler's own nozzle and keystone. Give it a different job, or let it add to the other."),
 ("Dead in a build", "Two or more slows", "Walk-In Freezer 2, Glacier 3, Hot Plate 3, Hot Handle; Fried Stiff, Greased Feed, Slick, Tar Pit, Radiation Sickness; Chilling", "Strongest wins (capped at 80%)", "90 (Glacier, Freezer or Hot Plate with a slowing exotic)", "Fried Stiff is only a slow, so with Glacier or the Freezer it does almost nothing. Opportunist and Cold Snap only need some slow, so one source is enough."),
 ("Dead in a build", "Two stuns", "Every stun (sets' five-piece effects, Tesla 3, Lard, Ion, Hooch, Rad and Thermite exotics)", "Longest wins, except Tesla 3, which overwrites", "All stun builds; Tesla with a long-stun exotic is a bug (36)", "Fix Tesla 3 to keep the longer stun (a one-word change). Short stuns add little next to a big periodic one."),
 ("Dead in a build", "Two shatter thresholds", "Culling (30%); Crispy (25%); Freezer 4 (15% when frozen)", "Each checks on its own; the highest threshold does the work", "Behavior-dependent", "Freezer's 15% break is dead with Culling on a part."),
 ("Dead in a build", "Bite fixes under Can Opener", "Can Opener; Clarified, Ferment (pure), Fry Basket, Gusher, Rendering (half)", "Can Opener gives every pool the best bite x1.3", "72 (36 already Skip: Clarified, Ferment)", "Known. Parallel Circuit is the exception: it raises the best bite, so Can Opener multiplies it."),
 ("Dead in a build", "Burns that last vs stacks that never expire", "Hellmouth 4; Never Dries, Half-Life", "Both act; in the cone only Hellmouth's matters", "12", "Partial, not a skip."),
 ("Dead in a build", "Swap bonuses with no swaps", "Gatling Drum; Bandolier 3 and 4 (Moonshine Run already Skip)", "Gatling fires every tank at once", "42", "Bandolier still flies for the mount (11.4 threat in the lab)."),
 ("Dead in a build", "Chilling under Glacier", "Chilling behavior (20%); Glacier 3 (30%)", "Strongest wins (same key)", "Any Glacier build with Chilling on a part", "Chilling is a wasted behavior roll on Glacier."),
 ("Same job", "Five pairs of sets share one five-piece effect", "Bandolier = Moonshine Run (Fresh Tank); Boiler Room = Hellmouth (Blowoff); Deep Fryer = Grease Fire (Flare-up); Glacier = Slow Cooker (Second Helping); Meltdown = Tesla (Long Shot)", "Never in one build (a build wears one set)", "Design", "By design (one effect per style), but each pair's difference rests on the 2 to 4 pieces."),
 ("Same job", "Long Shot, Second Helping and Fresh Tank are one shape", "x2 on a random volley, plus reach / free / no heat", "v0.9.42 removed their conditions (they never rolled)", "Design", "Three of the twelve five-piece effects differ only by a small perk. Blowoff keeps its heat condition. Comments in balance.gd still describe the old conditions."),
 ("Same job", "Four five-piece perks are 'makes no heat'", "Fresh Tank, Heaped Plate, Eureka, One More Round (and Last Call 3, Gusher)", "Never in one build except Last Call 3 + One More Round", "Design", "Plenty of no-heat; few that are hot-side."),
 ("Same job", "Two 'x2 on what is close' five-piece effects", "Flare-up (Deep Fryer, Grease Fire); Hot Handle (Oven Mitts)", "Never in one build", "Design", "Same target rule (six nearest, or 220 px); Flare-up is free, Hot Handle stuns."),
 ("Same job", "Stacks passed to neighbours each second", "Potluck 2/3; Contagion (Napalm); Glow (Rad)", "All act, but each passes to mutants carrying fewer, so the second has little left to do", "12", "Potluck + Contagion is the clearest overlap."),
 ("Same job", "Fuel back on a kill", "Rendering, Crispy, Smelter", "One exotic a build: never together", "None", "Fine."),
 ("Same job", "Extra against elites and bosses", "Meltdown 2/3; Prime Cut (Whole Hog); Deadeye, Marked", "Add (Marked multiplies)", "None dead", "Fine, but Meltdown 3 (every stack x2 on elites) is close to an always-on Prime Cut."),
 ("Name clash", "Battered", "Deep Fryer 4-piece; Deep-Fry Crown", "Different effects", "6", "Rename one."),
 ("Name clash", "Critical Mass", "Meltdown 4-piece; Half-Life Crown", "Different effects", "6", "Rename one."),
]

wb = Workbook()
HEAD = PatternFill("solid", fgColor="F3F3F3"); B = Font(bold=True)
GC = {"Dead in a build": "F8D0CC", "Same job": "FFF3C4", "Name clash": "E1E8F5"}
ws = wb.active; ws.title = "Overlaps"
ws.append(["Effects that do the same job, or where the game keeps only the strongest of two. The next tab lists every build affected."])
ws.append(["How the game adds things up: slows, close-range bonuses and stuns take the strongest one; set, keystone and behavior effects with the same name in the code take the strongest; damage bonuses add."])
ws.append([])
ws.append(["Kind", "Finding", "Pieces", "How the game combines them", "Builds affected", "What it means"])
hr = ws.max_row
for f in FIND:
    ws.append(list(f))
    ws.cell(ws.max_row, 1).fill = PatternFill("solid", fgColor=GC[f[0]])
for c in ws[hr]: c.fill = HEAD; c.font = B
for col, w in zip("ABCDEF", (16, 36, 52, 34, 24, 60)):
    ws.column_dimensions[col].width = w
for row in ws.iter_rows(min_row=hr + 1, max_row=ws.max_row):
    for c in row: c.alignment = Alignment(wrap_text=True, vertical="top")

ws = wb.create_sheet("Overlaps by build")
ws.append(["Set", "Keystone", "Exotic", "Exotic rule", "Exotic fuel", "Overlap", "What overlaps", "Status", "In a current ad"])
KC = {"Dead line": "F8D0CC", "Same job": "FFE0B2", "Partly dead": "FFF3C4", "Bug": "E57373", "Name clash": "E1E8F5"}
order = ["Bug", "Dead line", "Same job", "Partly dead", "Name clash"]
for x in sorted(rows, key=lambda x: (order.index(x[5]), x[0], x[1], x[2])):
    ws.append(list(x))
    ws.cell(ws.max_row, 6).fill = PatternFill("solid", fgColor=KC[x[5]])
for c in ws[1]: c.fill = HEAD; c.font = B
ws.freeze_panes = "D2"
for col, w in zip("ABCDEFGHI", (18, 16, 22, 18, 14, 13, 90, 24, 12)):
    ws.column_dimensions[col].width = w
wb.save('/home/claude/combo/overlap.xlsx')
for k, v in sorted(pairs.items()): print(v, k)
