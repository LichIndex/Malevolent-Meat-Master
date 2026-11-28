"""The archetype rubric workbook (draft 1)."""
import collections
from openpyxl import Workbook
from openpyxl.styles import PatternFill, Font, Alignment
import data as D

P = D.pieces()
HEAD = PatternFill("solid", fgColor="F3F3F3"); B = Font(bold=True); BIG = Font(bold=True, size=14)
WRAP = Alignment(wrap_text=True, vertical="top")
FAMC = {"Volume": "FCE5CD", "Burst": "FFF2CC", "State": "F4CCCC", "Crowd": "D9EAD3", "Two fuels": "CFE2F3", "Target": "D9D2E9", "Field": "D0E0E3", "Where you stand": "EFEFEF", "Not damage": "EFEFEF"}
FAM = {a["name"]: a["family"] for a in D.ARCH}
def fitc(name):
    return FAMC.get(FAM.get(name, ""), "EFEFEF" if name in ("Close stance", "Loot", "Survival") else "FFFFFF" if name == D.ANY else "F8D0CC")

def head(ws, row, widths):
    for c in ws[row]:
        c.fill = HEAD; c.font = B; c.alignment = WRAP
    for i, w in enumerate(widths):
        ws.column_dimensions[chr(65 + i) if i < 26 else "A" + chr(65 + i - 26)].width = w
def wrap_from(ws, r0):
    for row in ws.iter_rows(min_row=r0, max_row=ws.max_row):
        for c in row: c.alignment = WRAP

wb = Workbook()
# ------------------------------------------------------------ Start here
ws = wb.active; ws.title = "Start here"
ws.append(["Play archetypes: the rubric (draft 1)"]); ws["A1"].font = BIG
ws.append(["Nothing here is decided. It is a first draft to argue with: the survey asks about every part of it. No builds, no item changes."])
ws.append([])
ws.append(["The damage sum"]); ws.cell(ws.max_row, 1).font = B
ws.append([D.SUM])
ws.append(["A build is a tool for making one part of that sum very large. The part it grows is its engine, and the engine is its archetype. The tab 'How damage scales' lists every part and how the game adds it up today."])
ws.append([])
ws.append(["What a build is (draft rules)", ""]); ws.cell(ws.max_row, 1).font = B
for i, (t, x) in enumerate(D.RULES, 1):
    ws.append(["%d. %s" % (i, t), x])
ws.append([])
ws.append(["The jobs a piece can do", ""]); ws.cell(ws.max_row, 1).font = B
for t, x in D.ROLES:
    ws.append([t, x])
ws.append([])
ws.append(["The test for an item", ""]); ws.cell(ws.max_row, 1).font = B
for i, x in enumerate(D.TEST, 1):
    ws.append([str(i), x])
ws.append([])
ws.append(["The tabs", ""]); ws.cell(ws.max_row, 1).font = B
for t, x in [("How damage scales", "Every way damage grows in the game, grouped by the part of the sum it moves, with how the code combines it and what limits it."),
             ("Archetypes", "Fourteen candidate archetypes in seven families: your five and nine more. For each: its engine, how you play it, what it is weak to, and what is missing today."),
             ("Coverage", "How many of today's 178 pieces fit each archetype, by kind."),
             ("Sets today", "Each set's four lines and the archetype each one serves."),
             ("Pieces today", "All 178 pieces (set lines, keystones, exotics, behaviors, lanes, affixes, still tuning) tagged with the part of the sum they move, the archetype they fit and their job.")]:
    ws.append([t, x])
ws.column_dimensions["A"].width = 34; ws.column_dimensions["B"].width = 120
wrap_from(ws, 1)

# ------------------------------------------------------------ How damage scales
ws = wb.create_sheet("How damage scales")
ws.append(["Part of the sum", "Way to scale", "In plain words", "How the game adds it up today", "Limit", "What makes it grow during a run", "Archetype that would own it", "Pieces today", "Which pieces"])
bylev = collections.defaultdict(list)
for p in P:
    for l in p["levers"]: bylev[l].append(p["name"])
GC = {}
pal = ["FCE5CD", "FFF2CC", "F4CCCC", "D9EAD3", "D0E0E3", "D9D2E9", "CFE2F3", "EAD1DC", "E6E6E6", "EFEFEF"]
for lid, (grp, name, plain, how, lim, grow, own) in D.LEVERS.items():
    GC.setdefault(grp, pal[len(GC) % len(pal)])
    ws.append([grp, name, plain, how, lim, grow, own, len(bylev[lid]), ", ".join(bylev[lid])])
    ws.cell(ws.max_row, 1).fill = PatternFill("solid", fgColor=GC[grp])
head(ws, 1, (26, 26, 46, 52, 30, 34, 30, 9, 90)); wrap_from(ws, 2); ws.freeze_panes = "C2"

# ------------------------------------------------------------ Archetypes
ws = wb.create_sheet("Archetypes")
cols = ["Archetype", "Family", "Proposed by", "In one line", "Its engine (the part it grows)", "What you watch", "How it grows", "What keeps it running", "What cashes it in", "How you play it",
        "Good against", "Weak against", "Fuels that lean this way", "Pieces that fit today", "of which set lines", "keystones", "exotics", "behaviors", "What is missing today", "Closest neighbour", "Old style nearest to it", "My first call"]
ws.append(cols)
cnt = collections.defaultdict(collections.Counter)
for p in P: cnt[p["fit"]][p["kind"]] += 1
for a in D.ARCH:
    c = cnt[a["name"]]
    ws.append([a["name"], a["family"], a["by"], a["line"], a["engine"], a["watch"], a["grows"], a["runs"], a["pays"], a["play"], a["good"], a["bad"], a["fuels"],
               sum(c.values()), c["Set line"], c["Keystone"], c["Exotic"], c["Behavior"], a["missing"], a["near"], a["old"], a["rec"]])
    r = ws.max_row
    ws.cell(r, 1).fill = PatternFill("solid", fgColor=FAMC[a["family"]]); ws.cell(r, 1).font = B
    ws.cell(r, 2).fill = PatternFill("solid", fgColor=FAMC[a["family"]])
ws.append([])
ws.append(["Not archetypes in this draft"]); ws.cell(ws.max_row, 1).font = B
for a in D.STANCE:
    key = "Close stance" if a["name"].startswith("Close") else "Loot" if a["name"].startswith("Loot") else "Survival"
    c = cnt[key]
    ws.append([a["name"], a["family"], a["by"], a["line"], a["engine"], "", "", "", "", a["play"], "", "", "", sum(c.values()), c["Set line"], c["Keystone"], c["Exotic"], c["Behavior"], a["note"], "", "", "Survey"])
head(ws, 1, (16, 14, 11, 30, 34, 24, 42, 36, 42, 36, 28, 44, 26, 9, 9, 9, 9, 9, 56, 18, 16, 24)); wrap_from(ws, 2); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Coverage
ws = wb.create_sheet("Coverage")
kinds = ["Set line", "Keystone", "Exotic", "Behavior", "Lane", "Affix", "Still tuning"]
ws.append(["Fits", "Family"] + ["Set lines", "Keystones", "Exotics", "Behaviors", "Lanes", "Affixes", "Still tuning"] + ["All pieces", "Engines", "Payoffs", "Keeps it running", "Also fits (second home)"])
role = collections.defaultdict(collections.Counter); also = collections.Counter()
for p in P:
    role[p["fit"]][p["role"]] += 1
    for x in p["also"]: also[x] += 1
order = D.ARCH_NAMES + ["Close stance", "Loot", "Survival", D.ANY, D.NONE]
for name in order:
    c = cnt[name]
    ws.append([name, FAM.get(name, "")] + [c[k] for k in kinds] + [sum(c.values()), role[name]["Engine"], role[name]["Payoff"], role[name]["Keeps it running"], also[name]])
    ws.cell(ws.max_row, 1).fill = PatternFill("solid", fgColor=fitc(name)); ws.cell(ws.max_row, 1).font = B
ws.append(["All"] + [""] + [sum(cnt[n][k] for n in order) for k in kinds] + [len(P), sum(role[n]["Engine"] for n in order), sum(role[n]["Payoff"] for n in order), sum(role[n]["Keeps it running"] for n in order), sum(also.values())])
for c in ws[ws.max_row]: c.font = B
nset = sum(1 for sid in D.SET_TAGS if len({D.SET_TAGS[sid][n]["fit"] for n in (2, 3, 4, 5)}) == 1)
ws.append([])
notes = [
 "%d of the 18 sets have all four lines working for one archetype. The other %d mix two or three, or carry a line that fits any build." % (nset, 18 - nset),
 "%d of the 178 pieces fit any build: plain stack damage, fuel, cooling and five-piece effects with no condition." % cnt[D.ANY].total(),
 "Keystones exist for Frenzy, Furnace, Flash and Reactor (two). Stacker, Slow Burn, Charger, Spreader, Detonator, Combo, Breaker, Hunter, Warden and Trapper have none.",
 "Flash has %d pieces, Frenzy %d, Combo %d, Charger %d. Stacker has %d, but its four set lines sit in four different sets." % (cnt["Flash"].total(), cnt["Frenzy"].total(), cnt["Combo"].total(), cnt["Charger"].total(), cnt["Stacker"].total()),
 "No exotic and no behavior touches reactions.",
 "The tags are my reading of each rule. A piece gets one main archetype and up to two second homes.",
]
for x in notes: ws.append([x])
head(ws, 1, (18, 14, 10, 10, 9, 10, 8, 8, 11, 10, 9, 9, 12, 14)); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Sets today
ws = wb.create_sheet("Sets today")
ws.append(["Set", "2 pieces", "serves", "3 pieces", "serves", "4 pieces", "serves", "Five-piece effect", "serves", "Lines for one archetype", "Archetypes in the set"])
SETC = D.C["sets"]
for sid, sd in SETC.items():
    row = [sd["name"]]
    fits = []
    for n in (2, 3, 4, 5):
        p = next(x for x in P if x["name"] == "%s %d" % (sd["name"], n))
        row += [p["text"], p["fit"]]; fits.append(p["fit"])
    c = collections.Counter(f for f in fits)
    top = max((v for k, v in c.items() if k != D.ANY), default=0)
    row += [top, ", ".join(dict.fromkeys(fits))]
    ws.append(row); r = ws.max_row
    for ci, f in zip((3, 5, 7, 9), fits): ws.cell(r, ci).fill = PatternFill("solid", fgColor=fitc(f))
    ws.cell(r, 10).fill = PatternFill("solid", fgColor="D9EAD3" if top == 4 else "FFF2CC" if top == 3 else "F8D0CC")
head(ws, 1, (16, 44, 13, 44, 13, 52, 13, 52, 13, 11, 34)); wrap_from(ws, 2); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Pieces today
ws = wb.create_sheet("Pieces today")
ws.append(["Kind", "From", "Piece", "What it does", "Part of the sum it moves", "Fits", "Also fits", "Job", "Note"])
for p in P:
    ws.append([p["kind"], p["source"], p["name"], p["text"], "; ".join(D.LEVERS[l][1] for l in p["levers"]), p["fit"], ", ".join(p["also"]), p["role"], p["note"]])
    ws.cell(ws.max_row, 6).fill = PatternFill("solid", fgColor=fitc(p["fit"]))
head(ws, 1, (12, 16, 24, 70, 34, 14, 20, 16, 50)); wrap_from(ws, 2); ws.freeze_panes = "D2"
wb.save("/home/claude/arche/archetypes.xlsx")
print("saved", len(P), "sets one-way:", nset, {k: v.total() for k, v in cnt.items()})
