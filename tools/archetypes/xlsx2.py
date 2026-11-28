"""The archetype rubric workbook, draft 2 (after survey 1)."""
import collections
from openpyxl import Workbook
from openpyxl.styles import PatternFill, Font, Alignment
import data as D, data2 as E

P = E.pieces()
HEAD = PatternFill("solid", fgColor="F3F3F3"); B = Font(bold=True); BIG = Font(bold=True, size=14)
WRAP = Alignment(wrap_text=True, vertical="top")
def fill(c): return PatternFill("solid", fgColor=c)
def fitc(name):
    if name in E.FAM: return E.FAMC[E.FAM[name]]
    return {"Any build": "FFFFFF", E.CUT: "D9D9D9"}.get(name, "F8D0CC")
def col(i): return chr(65 + i) if i < 26 else "A" + chr(65 + i - 26)
def head(ws, row, widths):
    for c in ws[row]: c.fill = HEAD; c.font = B; c.alignment = WRAP
    for i, w in enumerate(widths): ws.column_dimensions[col(i)].width = w
def wrap_from(ws, r0):
    for row in ws.iter_rows(min_row=r0, max_row=ws.max_row):
        for c in row: c.alignment = WRAP
SHORT = {"Rendered Lard": "Lard", "Swamp Napalm": "Napalm", "Thermite Slurry": "Thermite", "Rocket Hooch": "Hooch"}

wb = Workbook()
# ------------------------------------------------------------ Start here
ws = wb.active; ws.title = "Start here"
ws.append(["Play archetypes: the rubric (draft 2, after survey 1)"]); ws["A1"].font = BIG
ws.append(["Still a draft, and still no builds or item changes. Survey 1 settled the idea and most of the list. Survey 2 asks what those answers opened."])
ws.append([])
ws.append(["The damage sum"]); ws.cell(ws.max_row, 1).font = B
ws.append([D.SUM])
ws.append([])
ws.append(["Decided in survey 1", ""]); ws.cell(ws.max_row, 1).font = B
for i, x in enumerate(E.DECIDED, 1): ws.append([str(i), x])
ws.append([])
ws.append(["What a build is (rules so far)", ""]); ws.cell(ws.max_row, 1).font = B
for i, (t, x) in enumerate(E.RULES2, 1): ws.append(["%d. %s" % (i, t), x])
ws.append([])
ws.append(["Open, and in survey 2", ""]); ws.cell(ws.max_row, 1).font = B
for t, x in [("Fuels", "What 'each fuel gets an archetype' means, whether every fuel gets a rule of its own, and which archetype is each fuel's."),
             ("The list", "What the Blanket pays for, how Slow Burn stands with the Hunter, the Brawler's engine and what keeps it standing, what a Frenzy's streak raises, how far the tick rule reaches, the merged Warden, the families, and the count (15)."),
             ("The 21 pairs", "One system or two, whether order matters, and who gets them."),
             ("Sets", "Loot riders, the three sets the cut emptied, how many sets, and what a hybrid bridges.")]:
    ws.append([t, x])
ws.append([])
ws.append(["The tabs", ""]); ws.cell(ws.max_row, 1).font = B
for t, x in [("Archetypes", "The fifteen, in eight families, with what survey 1 fixed and what is still open for each."),
             ("Fuels", "Each fuel's numbers, rule and reaction today, where its seven exotics lean, and the archetype proposed as its own."),
             ("Fuel pairs", "All 21 pairs: what happens today, and a one-line sketch of a named effect for each. A sketch to argue with."),
             ("Sets, first fit", "Where each of today's 18 sets would land on the new list. A first look, not a decision."),
             ("Coverage", "Today's 178 pieces counted against the new list."),
             ("Pieces today", "Every piece with its part of the sum, the archetype it fits and its job."),
             ("How damage scales", "The 31 ways damage grows and how the game adds each up."),
             ("Survey 1 answers", "Every question, your answer, and whether it matched the recommendation.")]:
    ws.append([t, x])
ws.column_dimensions["A"].width = 34; ws.column_dimensions["B"].width = 120
wrap_from(ws, 1)

# ------------------------------------------------------------ Archetypes
ws = wb.create_sheet("Archetypes")
ws.append(["Archetype", "Family", "From", "In one line", "Its engine (the part it grows)", "What you watch", "How it grows", "What keeps it running", "What cashes it in", "How you play it",
           "Good against", "Weak against", "Its own fuel (proposed)", "Fuels that lean to it (proposed)", "Pieces that fit today", "set lines", "keystones", "exotics", "behaviors", "Fixed by survey 1", "Open in survey 2"])
cnt = collections.defaultdict(collections.Counter)
for p in P: cnt[p["fit"]][p["kind"]] += 1
for a in E.ARCH:
    c = cnt[a["name"]]
    ws.append([a["name"], a["family"], a["by"], a["line"], a["engine"], a["watch"], a["grows"], a["runs"], a["pays"], a["play"], a["good"], a["bad"], a["own"] or "Any fuel", a["lean"],
               sum(c.values()), c["Set line"], c["Keystone"], c["Exotic"], c["Behavior"], a["s1"], a["open"]])
    r = ws.max_row
    for ci in (1, 2): ws.cell(r, ci).fill = fill(E.FAMC[a["family"]])
    ws.cell(r, 1).font = B
head(ws, 1, (15, 12, 9, 30, 34, 24, 40, 34, 36, 36, 26, 30, 14, 20, 9, 8, 9, 8, 9, 44, 36)); wrap_from(ws, 2); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Fuels
ws = wb.create_sheet("Fuels")
ws.append(["Fuel", "Its numbers today", "Its own rule today", "Its reaction today", "Where its seven exotics lean today", "The seven", "Proposed: its own archetype", "Why", "Proposed: it also leans to", "A rule it could have (sketch)"])
for f in E.fuels():
    ws.append([SHORT.get(f["name"], f["name"]), f["nums"], f["rule"], f["react"], f["exo"], f["exo_list"], f["own"], f["why"], f["leans"], f["sketch"]])
    ws.cell(ws.max_row, 1).font = B; ws.cell(ws.max_row, 7).fill = fill(fitc(f["own"])); ws.cell(ws.max_row, 7).font = B
ws.append([])
for x in ["Seven of the fifteen archetypes would be a fuel's own: Stacker, Blanket, Breaker, Charger, Flash, Slow Burn, Frenzy. The other eight (Hunter, Furnace, Spreader, Detonator, Brawler, Warden, Reactor, Combo) would work with any fuel.",
          "Today only Rad Syrup has a rule of its own. Fryer Oil's was a loot rule, which survey 1 cut. The last column is one line each on what a rule could be; survey 2 asks whether fuels should have them at all."]:
    ws.append([x])
head(ws, 1, (12, 36, 34, 40, 34, 56, 16, 50, 40, 50)); wrap_from(ws, 2); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Fuel pairs
ws = wb.create_sheet("Fuel pairs")
ws.append(["#", "First fuel", "Second fuel", "Today", "Sketch: its name", "Sketch: what happens"])
for i, (a, b, today, name, what) in enumerate(E.PAIRS, 1):
    ws.append([i, a, b, today, name, what])
    if not today.startswith("Only"): ws.cell(ws.max_row, 4).fill = fill("D9EAD3")
    ws.cell(ws.max_row, 5).font = B
ws.append([])
for x in ["Today every fuel has one reaction that any second fuel sets off, and four pairs have a named effect of their own (green).",
          "The sketches are one line each, with no numbers, and none is decided. The order shown (first fuel, then second) is the order the picture suggests; survey 2 asks whether order should matter.",
          "Names already used by a set, exotic or reaction were avoided."]:
    ws.append([x])
head(ws, 1, (5, 12, 12, 52, 20, 90)); wrap_from(ws, 2); ws.freeze_panes = "D2"

# ------------------------------------------------------------ Sets, first fit
ws = wb.create_sheet("Sets, first fit")
ws.append(["Set", "First fit", "Why", "2 pieces", "serves", "3 pieces", "serves", "4 pieces", "serves", "Five-piece effect", "serves", "Lines that already fit"])
for sid, sd in D.C["sets"].items():
    home, why = E.SETFIT[sid]
    row = [sd["name"], home, why]; fits = []
    for n in (2, 3, 4, 5):
        p = next(x for x in P if x["name"] == "%s %d" % (sd["name"], n))
        row += [p["text"], p["fit"]]; fits.append(p["fit"])
    homes = [h for h in E.NAMES if h in home]
    n_ok = sum(1 for f in fits if f in homes)
    row.append(n_ok); ws.append(row); r = ws.max_row
    ws.cell(r, 2).fill = fill(fitc(homes[0]) if len(homes) == 1 else "EFEFEF"); ws.cell(r, 2).font = B
    for ci, f in zip((5, 7, 9, 11), fits): ws.cell(r, ci).fill = fill(fitc(f))
    ws.cell(r, 12).fill = fill("D9EAD3" if n_ok == 4 else "FFF2CC" if n_ok >= 2 else "F8D0CC")
ws.append([])
for x in ["Fifteen sets, one an archetype, and three hybrids make eighteen: the number of sets and places there is today. Survey 2 asks whether that is the plan.",
          "This is where each set's lines already point, not a decision. Assigning and rewriting sets comes after the list is settled."]:
    ws.append([x])
head(ws, 1, (16, 22, 50, 40, 13, 40, 13, 46, 13, 46, 13, 10)); wrap_from(ws, 2); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Coverage
ws = wb.create_sheet("Coverage")
kinds = ["Set line", "Keystone", "Exotic", "Behavior", "Lane", "Affix", "Still tuning"]
ws.append(["Fits", "Family", "Set lines", "Keystones", "Exotics", "Behaviors", "Lanes", "Affixes", "Still tuning", "All pieces", "Engines", "Payoffs", "Keeps it running", "Also fits (second home)"])
role = collections.defaultdict(collections.Counter); also = collections.Counter()
for p in P:
    role[p["fit"]][p["role"]] += 1
    for x in p["also"]: also[x] += 1
order = E.NAMES + ["Any build", "No archetype", E.CUT]
for name in order:
    c = cnt[name]
    ws.append([name, E.FAM.get(name, "")] + [c[k] for k in kinds] + [sum(c.values()), role[name]["Engine"], role[name]["Payoff"], role[name]["Keeps it running"], also[name]])
    ws.cell(ws.max_row, 1).fill = fill(fitc(name)); ws.cell(ws.max_row, 1).font = B
ws.append(["All", ""] + [sum(cnt[n][k] for n in order) for k in kinds] + [len(P), sum(role[n]["Engine"] for n in order), sum(role[n]["Payoff"] for n in order), sum(role[n]["Keeps it running"] for n in order), sum(also.values())])
for c in ws[ws.max_row]: c.font = B
ws.append([])
nokey = [n for n in E.NAMES if cnt[n]["Keystone"] == 0]
for x in ["The Blanket is new and has %d piece today. Flash has %d, Frenzy %d, the Brawler %d, Combo %d, Charger %d." % (cnt["Blanket"].total(), cnt["Flash"].total(), cnt["Frenzy"].total(), cnt["Brawler"].total(), cnt["Combo"].total(), cnt["Charger"].total()),
          "%d pieces are cut by survey 1 (loot and survival lines). %d fit any build, and by survey 1 those belong on affixes and tuning only." % (cnt[E.CUT].total(), cnt["Any build"].total()),
          "No keystone today: %s." % ", ".join(nokey),
          "The tags are my reading of each rule."]:
    ws.append([x])
head(ws, 1, (18, 12, 10, 10, 9, 10, 8, 8, 11, 10, 9, 9, 12, 14)); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Pieces today
ws = wb.create_sheet("Pieces today")
ws.append(["Kind", "From", "Piece", "What it does", "Part of the sum it moves", "Fits", "Also fits", "Job", "Note"])
for p in P:
    ws.append([p["kind"], SHORT.get(p["source"], p["source"]), p["name"], p["text"], "; ".join(D.LEVERS[l][1] for l in p["levers"]), p["fit"], ", ".join(p["also"]), p["role"], p["note"]])
    ws.cell(ws.max_row, 6).fill = fill(fitc(p["fit"]))
head(ws, 1, (12, 14, 24, 70, 34, 16, 20, 16, 50)); wrap_from(ws, 2); ws.freeze_panes = "D2"

# ------------------------------------------------------------ How damage scales
ws = wb.create_sheet("How damage scales")
ws.append(["Part of the sum", "Way to scale", "In plain words", "How the game adds it up today", "Limit", "What makes it grow during a run", "Archetype that owns it", "Pieces today", "Which pieces"])
OWN = {"reach": "Blanket", "close": "Brawler", "ground": "Warden", "kills": "Frenzy", "burn": "Slow Burn; Stacker", "far": "Hunter", "loot": "Cut in survey 1", "surv": "Cut in survey 1"}
LIM = {"far": "The plain far line stops at +100%. The Lance nozzle's is on top."}
bylev = collections.defaultdict(list)
for p in P:
    for l in p["levers"]: bylev[l].append(p["name"])
GC = {}; pal = ["FCE5CD", "FFF2CC", "F4CCCC", "D9EAD3", "D0E0E3", "D9D2E9", "CFE2F3", "EAD1DC", "E6E6E6", "EFEFEF"]
for lid, (grp, name, plain, how, lim, grow, own) in D.LEVERS.items():
    GC.setdefault(grp, pal[len(GC) % len(pal)])
    ws.append([grp, name, plain, how, LIM.get(lid, lim), grow, OWN.get(lid, own), len(bylev[lid]), ", ".join(bylev[lid])])
    ws.cell(ws.max_row, 1).fill = fill(GC[grp])
head(ws, 1, (26, 26, 46, 52, 30, 34, 30, 9, 90)); wrap_from(ws, 2); ws.freeze_panes = "C2"

# ------------------------------------------------------------ Survey 1 answers
ws = wb.create_sheet("Survey 1 answers")
ws.append(["#", "Question", "Your answer", "Matched the recommendation", "Your note"])
for q, t, ans, same, note in E.S1:
    ws.append([q, t, ans, "Yes" if same else "No", note])
    if not same: ws.cell(ws.max_row, 4).fill = fill("FFF2CC")
head(ws, 1, (6, 36, 70, 14, 70)); wrap_from(ws, 2)
wb.save("/home/claude/arche/archetypes2.xlsx")
print("saved", [s.title for s in wb.worksheets], {k: v.total() for k, v in cnt.items()}, "nokey", nokey)
