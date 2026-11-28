"""The archetype rubric workbook, draft 5: survey 4 agreed the Stacker's kit; it is built and flown in the lab; the Blanket's kit is drafted."""
import collections
from openpyxl import Workbook
from openpyxl.styles import PatternFill, Font, Alignment
import data as D, data2 as E, data3 as G, data4 as H, data5 as J, data6 as K, data7 as M, data8 as N8

L = H.ledger(); KITS = G.kits()
HEAD = PatternFill("solid", fgColor="F3F3F3"); B = Font(bold=True); BIG = Font(bold=True, size=14)
WRAP = Alignment(wrap_text=True, vertical="top")
def fill(c): return PatternFill("solid", fgColor=c)
def fitc(name):
    if name in G.FAM: return G.FAMC[G.FAM[name]]
    return {"Any build": "FFFFFF", E.CUT: "D9D9D9"}.get(name, "F8D0CC")
VC = {"Stays": "D9EAD3", "Stays, trimmed": "E2EFDA", "Stays, retool": "FFF2CC", "Moves": "CFE2F3", "Rewrite": "FCE5CD", "Goes": "EAD1DC", "Cut": "D9D9D9", "Out of place": "F4CCCC", "Open": "FFFFFF", "No archetype": "F8D0CC"}
def col(i): return chr(65 + i) if i < 26 else "A" + chr(65 + i - 26)
def head(ws, row, widths):
    for c in ws[row]: c.fill = HEAD; c.font = B; c.alignment = WRAP
    for i, w in enumerate(widths): ws.column_dimensions[col(i)].width = w
def wrap_from(ws, r0):
    for row in ws.iter_rows(min_row=r0, max_row=ws.max_row):
        for c in row: c.alignment = WRAP
vc = collections.Counter(p["verdict"] for p in L)
stay = vc["Stays"] + vc["Stays, trimmed"] + vc["Stays, retool"]

wb = Workbook()
# ------------------------------------------------------------ Start here
ws = wb.active; ws.title = "Start here"
ws.append(["Play archetypes: the rubric (draft 8, after survey 7)"]); ws["A1"].font = BIG
ws.append(["The Volume family (Stacker, Blanket) is settled but for Gusher, and trimmed to the target. The Burst family (Flash, Charger) was flown before anything was asked: the Burst lab tab has every piece and what it measured. Survey 8 asks about it. Nothing is released and the game is unchanged."])
ws.append([])
ws.append(["The damage sum"]); ws.cell(ws.max_row, 1).font = B
ws.append([D.SUM])
ws.append([])
ws.append(["Decided in survey 1", ""]); ws.cell(ws.max_row, 1).font = B
for i, x in enumerate(E.DECIDED, 1): ws.append([str(i), x])
ws.append([])
ws.append(["Decided in survey 2", ""]); ws.cell(ws.max_row, 1).font = B
for i, x in enumerate(G.DECIDED2, 1): ws.append([str(i), x])
ws.append([])
ws.append(["Decided in survey 3", ""]); ws.cell(ws.max_row, 1).font = B
for i, t3 in enumerate(H.DECIDED3, 1): ws.append([str(i), t3])
ws.append([])
ws.append(["Decided in survey 4", ""]); ws.cell(ws.max_row, 1).font = B
for i, t4 in enumerate(J.DECIDED4, 1): ws.append([str(i), t4])
ws.append([])
ws.append(["Decided in survey 5", ""]); ws.cell(ws.max_row, 1).font = B
for i, t5 in enumerate(K.DECIDED5, 1): ws.append([str(i), t5])
ws.append([])
ws.append(["Decided in survey 6", ""]); ws.cell(ws.max_row, 1).font = B
for i, t6 in enumerate(M.DECIDED6, 1): ws.append([str(i), t6])
ws.append([])
ws.append(["Decided in survey 7", ""]); ws.cell(ws.max_row, 1).font = B
for i, t7 in enumerate(N8.DECIDED7, 1): ws.append([str(i), t7])
ws.append([])
ws.append(["What a build is (the rules)", ""]); ws.cell(ws.max_row, 1).font = B
for i, (t, x) in enumerate(E.RULES2, 1): ws.append(["%d. %s" % (i, t), x])
ws.append([])
ws.append(["The ledger in numbers", ""]); ws.cell(ws.max_row, 1).font = B
for t, x in [("Stay", "%d of 178: %d as they are, %d trimmed (a plain stat, a loot rider, or a lane's bonus), %d retooled." % (stay, vc["Stays"], vc["Stays, trimmed"], vc["Stays, retool"])),
             ("Move", "%d set lines belong to another archetype's kit." % vc["Moves"]),
             ("Out of place", "%d exotics sit on a fuel that does not lean their way." % vc["Out of place"]),
             ("Rewrite or go", "%d pieces are rewritten for an archetype (five-piece effects with no condition, plain bite fixes, pieces that fit none); %d plain stat lines go to affixes." % (vc["Rewrite"], vc["Goes"])),
             ("Cut", "%d loot and survival lines." % vc["Cut"]),
             ("Open", "%d: Gatling Drum, which needs a home now that each archetype has one keystone." % vc["Open"]),
             ("", "Survey 3 confirmed the set homes, the fuel leans and the kit shape these verdicts rest on.")]:
    ws.append([t, x])
ws.append([])
ws.append(["The tabs", ""]); ws.cell(ws.max_row, 1).font = B
for t, x in [("Burst lab", "The Flash and the Charger, flown first: a first kit for each, every piece measured against the kit without it, and the alternatives flown. Also the two Volume kits after their trim."),
             ("Redrafts", "Survey 6 sent five dead pieces back to the lab. Every candidate flown for them, measured against the kit without it, and the pilot's result."),
             ("Kit tables", "The two kits as survey 6 saw them (before its changes): what each held at three places, what each piece was worth, and the numbers."),
             ("Stacker lab", "The first lab pass on the Stacker (before survey 5): how the fuel problem was found, and today's 36 builds on the same code."),
             ("Blanket kit", "The second kit, as agreed in survey 5, with what the lab found of each piece."),
             ("Stacker kit", "The first kit, as agreed in survey 4, with the swap from survey 5."),
             ("Archetypes", "The fifteen, settled: engine, how you play, weakness, fuel, and what each survey fixed."),
             ("Kits", "For each archetype: its set, keystone, exotics and behaviors today, and what is still to write."),
             ("Retool ledger", "Every one of the 178 pieces with a verdict: stays, trimmed, retool, moves, rewrite, goes, cut, out of place."),
             ("Sets and homes", "The 18 sets, the archetype each would serve, and what happens to each of its lines."),
             ("Fuels", "Each fuel's own archetype, its rule, the archetypes it leans to, and how its exotics fare."),
             ("Fuel pairs", "The 21 sketches from draft 2. You chose 42, one for each order; the mirrors are not written yet."),
             ("How damage scales", "The 31 ways damage grows and how the game adds each up."),
             ("Survey answers", "All seven surveys: every question and your answer.")]:
    ws.append([t, x])
ws.column_dimensions["A"].width = 34; ws.column_dimensions["B"].width = 120
wrap_from(ws, 1)

# ------------------------------------------------------------ Archetypes
ws = wb.create_sheet("Archetypes")
ws.append(["Archetype", "Family", "In one line", "Its engine (the part it grows)", "What you watch", "How it grows", "What keeps it running", "What cashes it in", "How you play it",
           "Good against", "Weak against", "Its fuel", "Fixed by survey 1", "Fixed by survey 2"])
for a in G.ARCH:
    ws.append([a["name"], a["family"], a["line"], a["engine"], a["watch"], a["grows"], a["runs"], a["pays"], a["play"], a["good"], a["bad"], a["own"] or "Any fuel", a["s1"], a["s2"]])
    r = ws.max_row
    for ci in (1, 2): ws.cell(r, ci).fill = fill(G.FAMC[a["family"]])
    ws.cell(r, 1).font = B
head(ws, 1, (15, 12, 30, 36, 24, 40, 34, 36, 36, 26, 30, 12, 44, 44)); wrap_from(ws, 2); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Burst lab
ws = wb.create_sheet("Burst lab")
ws.append(["The Burst family in the lab, flown before anything was asked. Every number is for review and none is applied."])
ws.append(["A piece's worth is the kit's level less the level of the kit without it; an alternative's worth is against the kit without that slot's piece. " + N8.NOISE])
ws.append([])
ws.append(["What the lab found"]); ws.cell(ws.max_row, 1).font = B
for i, x in enumerate(N8.FOUND8, 1): ws.append([str(i), x])
HDR = ["Slot", "What was flown", "Balanced place (Junk Bazaar)", "Health place (Sewer Delta)", "Armor place (Rust Flats)", "Worth, balanced", "Worth, health", "Worth, armor", "Verdict"]
for title, rows in (("The Flash (Hooch, Last Call, Flashpoint)", N8.flash_rows()), ("The Charger (Ion Gel, Glacier Works, the Capacitor)", N8.charger_rows())):
    ws.append([])
    ws.append([title]); ws.cell(ws.max_row, 1).font = BIG
    ws.append(HDR)
    for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
    for slot, what, lv, w, note in rows:
        ws.append([slot, what] + list(lv) + list(w) + [note])
        v = [x for x in w if x is not None]
        if v: ws.cell(ws.max_row, 9).fill = fill("D9EAD3" if max(v[:2]) >= 1.0 else "F4CCCC")
ws.append([])
ws.append(["Today's builds of these two sets, on the same code"]); ws.cell(ws.max_row, 1).font = BIG
ws.append(["Build", "", "Balanced place (Junk Bazaar)", "Health place (Sewer Delta)", "Armor place (Rust Flats)"])
for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
for name, lv in N8.TODAY: ws.append([name, ""] + list(lv))
ws.append([])
ws.append(["The Volume family after survey 7, trimmed to the target"]); ws.cell(ws.max_row, 1).font = BIG
ws.append(["Kit", "Worn", "Balanced place (Junk Bazaar)", "Health place (Sewer Delta)", "Armor place (Rust Flats)", "", "", "", "Note"])
for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
for kit, worn, lv, note in N8.volume_rows(): ws.append([kit, worn] + list(lv) + ["", "", "", note])
for i, w in enumerate((24, 80, 16, 16, 16, 14, 14, 14, 60)): ws.column_dimensions[col(i)].width = w
wrap_from(ws, 1)

# ------------------------------------------------------------ Redrafts
ws = wb.create_sheet("Redrafts")
ws.append(["Back from the lab: the candidates flown for the five pieces survey 6 sent back, and the Stacker's pilot. Every number is for review and none is applied."])
ws.append(["A candidate's worth is its level less the level of the kit without it. " + M.NOISE])
ws.append([])
ws.append(["What the lab found"]); ws.cell(ws.max_row, 1).font = B
for i, x in enumerate(M.FOUND7, 1): ws.append([str(i), x])
for title, rows in (("The Stacker (Lard's pour as fuel)", M.stacker_rows()), ("The Blanket (Mist, Head Count, fuel for every mutant lit)", M.blanket_rows())):
    ws.append([])
    ws.append([title]); ws.cell(ws.max_row, 1).font = BIG
    ws.append(["For", "What was flown", "Balanced place (Junk Bazaar)", "Health place (Sewer Delta)", "Armor place (Rust Flats)", "Worth, balanced", "Worth, health", "Worth, armor", "Verdict"])
    for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
    for r in rows:
        ws.append([r["group"], r["what"], r["a"], r["b"], r["c"], r["da"], r["db"], r["dc"], r["verdict"]])
        v = [x for x in (r["da"], r["db"], r["dc"]) if x is not None]
        if r["da"] == 0.0 and r["db"] == 0.0: continue
        ws.cell(ws.max_row, 9).fill = fill("D9EAD3" if max(v) >= 1.0 and min(v) > -1.0 else ("F4CCCC" if min(v) <= -1.0 else "FFF2CC"))
for i, w in enumerate((46, 70, 16, 16, 16, 14, 14, 14, 70)): ws.column_dimensions[col(i)].width = w
wrap_from(ws, 1)

# ------------------------------------------------------------ Kit tables
ws = wb.create_sheet("Kit tables")
ws.append(["The first two kits in the lab, at their working numbers. Built on a lab branch with their rules switched off in the game itself. Every number is for review and none is applied."])
ws.append(["Levels are the threat level held before the pig dies, with a finished kit. " + K.NOISE])
ws.append([])
ws.append(["What the lab found"]); ws.cell(ws.max_row, 1).font = B
for i, x in enumerate(K.FOUND6, 1): ws.append([str(i), x])
def kit_table(title, rows, worth, numbers, with_alight):
    ws.append([])
    ws.append([title]); ws.cell(ws.max_row, 1).font = BIG
    ws.append(["Flights", "What was flown", "Balanced place (Junk Bazaar)", "Health place (Sewer Delta)", "Armor place (Rust Flats)", "T25 boss, seconds", "Units fired a second", "Mutants alight, on average" if with_alight else "", "Note"])
    for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
    for r in rows:
        ws.append([r["group"], r["what"], r["a"], r["b"], r["c"], r["boss"], r["units"], r.get("alight") if with_alight else None, r["note"]])
        if r["note"].startswith("The sized kit"):
            for c in ws[ws.max_row]: c.fill = fill("D9EAD3")
    ws.append([])
    ws.append(["What each piece is worth, in levels", "", "Balanced place", "Health place"])
    for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
    for name, a, b in worth:
        ws.append([name, "", a, b])
        dead = (a is not None and b is not None and a < 1.0 and b < 1.0)
        ws.cell(ws.max_row, 1).fill = fill("F4CCCC" if dead else "D9EAD3")
    ws.append([])
    ws.append(["The working numbers", "", "", "", "", "", "", "", "What the lab says"])
    for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
    for p, n, w in numbers: ws.append([p, n, "", "", "", "", "", "", w])
kit_table("The Stacker (Lard, Hellmouth, Dead Man's Grip)", K.stacker_rows(), K.stacker_worth(), K.STACKER_NUMBERS, False)
kit_table("The Blanket (Napalm, Whole Hog)", K.blanket_rows(), K.blanket_worth(), K.BLANKET_NUMBERS, True)
for i, w in enumerate((46, 60, 16, 16, 16, 14, 14, 14, 70)): ws.column_dimensions[col(i)].width = w
wrap_from(ws, 1)

# ------------------------------------------------------------ Stacker lab
ws = wb.create_sheet("Stacker lab")
ws.append(["The Stacker in the lab. Built on a lab branch with its rules switched off in the game itself; flown by the lab only. Every number is for review and none is applied."])
ws.append(["Levels are the threat level the build holds before the pig dies, with a finished kit (five T5 set pieces, keystone, exotic, three affixes a part, temper 10). Seeds differ by about half a level, so a difference under one level means nothing."])
ws.append([])
ws.append(["What it found"]); ws.cell(ws.max_row, 1).font = B
for i, x in enumerate(J.FOUND, 1): ws.append([str(i), x])
ws.append([str(len(J.FOUND) + 1), J.TODAY_BAND])
ws.append([str(len(J.FOUND) + 2), "Affixes: no mix of three changed the fire. Refill is at its cap from the tank's lane and the still alone, and flow affixes do nothing for a gun the tank cannot feed. Stack damage is worth about one level."])
ws.append([])
ws.append(["The flights"]); ws.cell(ws.max_row, 1).font = B
ws.append(["Stage", "What was flown", "Balanced place (Junk Bazaar)", "Health place (Sewer Delta)", "Armor place (Rust Flats)", "T25 boss, seconds", "Units fired a second", "Note"])
for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
GC = {"T": "D9D9D9", "1": "FCE5CD", "2": "FFF2CC", "3": "F4CCCC", "4": "D9EAD3", "5": "CFE2F3"}
for r in J.lab_rows():
    ws.append([r["group"], r["what"], r["a"], r["b"], r["c"], r["boss"], r["units"], r["note"]])
    ws.cell(ws.max_row, 1).fill = fill(GC[r["group"][0]])
ws.append([])
ws.append(["The numbers tried (none applied)"]); ws.cell(ws.max_row, 1).font = B
ws.append(["Piece", "First numbers", "Second numbers", "", "", "", "", "What it is worth"])
for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
for p, n1, n2, w in J.NUMBERS: ws.append([p, n1, n2, "", "", "", "", w])
ws.append([])
ws.append(["Today's 36 finished builds on the same code, each at its own place"]); ws.cell(ws.max_row, 1).font = B
ws.append(["Build", "Place", "Level held"])
for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
for ad, place, v in J.LAB["today_ads"]: ws.append([ad.replace("_", " "), place.replace("_", " "), v])
for i, w in enumerate((44, 60, 16, 16, 16, 14, 14, 60)): ws.column_dimensions[col(i)].width = w
wrap_from(ws, 1)

# ------------------------------------------------------------ Blanket kit
ws = wb.create_sheet("Blanket kit")
ws.append(["The Blanket's kit, as agreed in survey 5. It is built in the lab and holds the target, but five of its pieces are worth nothing or less (the Kit tables tab). See the Redrafts tab for what survey 6 changed and what survey 7 asks."])
ws.append(["Engine: the number of mutants alight. How you play: sweep a wide flame across everyone and never dwell. Fuel: Napalm. Set: Whole Hog."])
ws.append([])
ws.append(["Slot", "Piece", "Today", "Draft", "Its job", "Part of the sum", "Status"])
hr = ws.max_row
BLK_LAB = {"Napalm: Clings": "Now: a mutant already alight takes two stacks a unit (survey 7)", "Fresh Ground": "Now reads: fuel for every mutant lit (survey 6)", "Catching": "Replaced by Head Count (survey 6)", "The Dead Count": "Agreed; about 1 level",
           "Whole Hog five": "Agreed; 6 levels", "Sprinkler": "Replaced by Mist (survey 6)", "Glob Launcher": "As today, with its x3 (survey 7)", "Ferment": "Agreed; 1 to 5 levels", "Seeps Through": "Now: the fire feeds itself (survey 7)",
           "Kindling": "Agreed; 2 levels with Crowd-Pleaser", "Crowd-Pleaser": "Agreed; 2 levels with Kindling", "How the Shoggoth": "Agreed; flies it as today's pilot does"}
for r in J.kit_rows():
    q = "Agreed (survey 5)" if r["q"].startswith("Survey 5") else r["q"]
    for k, v in BLK_LAB.items():
        if k in r["piece"]: q = v
    ws.append([r["slot"], r["piece"], r["today"], r["draft"], r["job"], r["part"], q])
    ws.cell(ws.max_row, 1).font = B
    ws.cell(ws.max_row, 7).fill = fill("FFF2CC" if "survey 7" in q else "D9EAD3")
for c in ws[hr]: c.fill = HEAD; c.font = B
ws.append([])
ws.append(["The options survey 5 offered"]); ws.cell(ws.max_row, 1).font = B
ws.append(["Slot", "Option", "", "What it does", "", "", "Survey 5"])
for c in ws[ws.max_row]: c.fill = HEAD; c.font = B
for key, slot in (("set2", "Set, 2 pieces"), ("set3", "Set, 3 pieces"), ("set4", "Set, 4 pieces"), ("set5", "Set, five pieces"), ("key", "Keystone"), ("own", "Behavior, its own"), ("lend", "Behavior, to lend"), ("pilot", "Pilot")):
    qid, opts = J.CH[key]
    for o in opts:
        ws.append([slot, o[1] + (" (recommended)" if o[3] else ""), "", o[2], "", "", qid])
ws.append([])
ws.append(["Where Napalm's other exotics go"]); ws.cell(ws.max_row, 1).font = B
ws.append(["", "", "", J.OTHER_NAPALM])
ws.append([])
ws.append(["The kit against the build rules"]); ws.cell(ws.max_row, 1).font = B
for t, v in J.CHECK: ws.append([t, "", "", v])
for i, w in enumerate((18, 34, 50, 70, 22, 30, 18)): ws.column_dimensions[col(i)].width = w
wrap_from(ws, 1); ws.freeze_panes = "B5"

# ------------------------------------------------------------ Stacker kit
ws = wb.create_sheet("Stacker kit")
ws.append(["The Stacker's kit, as agreed in survey 4, with survey 5's swap: Drip Tray's rule is Hellmouth's 2-piece and Banked Fire is the exotic. It holds the target; Survey 6 made Lard's pour fuel; Gusher and Banked Fire are in survey 7 (the Redrafts tab)."])
ws.append(["Engine: the number of stacks on one mutant. How you play: hold the trigger on one target and stay on it. Fuel: Lard. Set: Hellmouth."])
ws.append([])
ws.append(["Slot", "Piece", "Today", "Agreed", "Its job", "Part of the sum", "Status"])
hr = ws.max_row
for r in H.kit_rows():
    draft, q = r["draft"], r["q"]
    if q.startswith("Survey 4"): q = "Agreed (survey 4)"
    if r["slot"].startswith("Keystone"):
        k = next(o for o in H.CH["key"][1] if o[1].startswith("Dead Man"))
        r = dict(r, piece=k[1]); draft = k[2]; q = "Agreed (survey 4): your pick"
    if r["slot"].startswith("Affixes"):
        draft = "Only as far as each cap. The lab found flow affixes do nothing for it, and refill is at its cap from the tank's lane and the still alone. Stack damage is the one that counts: about one level."; q = "Corrected by the lab"
    if "Banked Fire" in r["piece"]:
        r = dict(r, piece="Hellmouth 2: Drip Tray", job="Keeps it running", part="Fuel to keep firing"); draft = "Every so many Lard stacks landed on one mutant put fuel back in the tank, up to a share of what was spent."; q = "Swapped in (survey 5); 4 to 5 levels"
    elif "Drip Tray" in r["piece"]:
        r = dict(r, piece="Banked Fire (Lard, line (Schmaltz Aorta))", job="Keeps it running", part="Heat room to keep firing"); draft = "While you hold the trigger on a mutant that already carries your stacks, the gun makes less heat, and less still the more it carries."; q = "Gone (survey 7): no Stacker exotic on the line"
    if r["piece"].startswith("Lard: Pours"): q = "Now fuel, not flow (survey 6): a held burst's units take less fuel"
    if r["piece"].startswith("Gusher"): q = "Left open (survey 7)"
    if r["slot"] == "Pilot": q = "Agreed (survey 4); stays: breaking off flew worse"
    if r["slot"].startswith("Affixes"): r = dict(r, piece="Potent first; then Cooled, Recycling, Bulging, Sticky")
    if r["slot"].startswith("Lanes"):
        draft += " The lab: the Saddle Tank and the Siphon are the ones that count; more flow does nothing until the tank is fed."; q = "Decided (survey 3); note from the lab"
    ws.append([r["slot"], r["piece"], r["today"], draft, r["job"], r["part"], q])
    ws.cell(ws.max_row, 1).font = B
    ws.cell(ws.max_row, 7).fill = fill("FFF2CC" if "survey 7" in q else "D9EAD3")
for c in ws[hr]: c.fill = HEAD; c.font = B
ws.append([])
ws.append(["The kit against the build rules"]); ws.cell(ws.max_row, 1).font = B
for t, v in H.CHECK: ws.append([t, "", "", v])
for i, w in enumerate((18, 34, 50, 70, 22, 30, 18)): ws.column_dimensions[col(i)].width = w
wrap_from(ws, 1); ws.freeze_panes = "B5"

# ------------------------------------------------------------ Kits
ws = wb.create_sheet("Kits")
ws.append(["Archetype", "Family", "Its fuel", "Its set", "Set lines that stay", "Lines coming from other sets", "Set lines to write", "Also in a hybrid set", "Keystone today",
           "Exotics that fit today", "Exotics it would have", "Behaviors today"])
for x in KITS:
    ws.append([x["name"], x["family"], x["fuel"], x["set"], ", ".join(x["stays"]) or "none", ", ".join(x["incoming"]) or "", x["to_write"], x["hybrid"], ", ".join(x["keys"]) or "none",
               ", ".join(x["exo"]) or "none", x["exo_target"] if x["exo_target"] is not None else "7 pair pieces, shared", ", ".join(x["beh"]) or "none"])
    r = ws.max_row
    ws.cell(r, 1).fill = fill(G.FAMC[x["family"]]); ws.cell(r, 1).font = B
    ws.cell(r, 7).fill = fill("D9EAD3" if x["to_write"] == 0 else "FFF2CC" if x["to_write"] <= 2 else "F8D0CC")
    if not x["keys"]: ws.cell(r, 9).fill = fill("F8D0CC")
    if not x["beh"]: ws.cell(r, 12).fill = fill("F8D0CC")
ws.append([])
nokey = [x["name"] for x in KITS if not x["keys"]]; nobeh = [x["name"] for x in KITS if not x["beh"]]
for t in ["Set lines to write for the fifteen pure sets: %d. Two of the three hybrids (Moonshine Run, Tesla Coilworks) also have a five-piece effect to rewrite. A five-piece effect that moves only fits a five-piece slot." % sum(x["to_write"] for x in KITS),
          "No keystone today (%d): %s." % (len(nokey), ", ".join(nokey)),
          "No behavior today (%d): %s." % (len(nobeh), ", ".join(nobeh)),
          "The column 'Exotics it would have' follows the split decided in survey 3: three for a fuel's own archetype, two and one for its leans, one for the pairs.",
          "Decided in survey 3: every archetype gets one keystone and two behaviors (one of its own, one to lend)."]:
    ws.append([t])
head(ws, 1, (13, 11, 11, 16, 40, 34, 10, 16, 22, 44, 14, 34)); wrap_from(ws, 2); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Retool ledger
ws = wb.create_sheet("Retool ledger")
ws.append(["Kind", "From", "Piece", "What it does", "Fits", "Its home", "Verdict", "Why", "Job"])
order = ["Set line", "Keystone", "Exotic", "Behavior", "Lane", "Affix", "Still tuning"]
for p in sorted(L, key=lambda p: order.index(p["kind"])):
    ws.append([p["kind"], p["source"], p["name"], p["text"], p["fit"], p["home"], p["verdict"], p["why"], p["role"]])
    r = ws.max_row
    ws.cell(r, 5).fill = fill(fitc(p["fit"])); ws.cell(r, 7).fill = fill(VC[p["verdict"]]); ws.cell(r, 7).font = B
head(ws, 1, (11, 14, 22, 64, 14, 26, 15, 60, 14)); wrap_from(ws, 2); ws.freeze_panes = "D2"

# ------------------------------------------------------------ Sets and homes
ws = wb.create_sheet("Sets and homes")
ws.append(["Set", "Home", "Why", "2 pieces", "Verdict", "3 pieces", "Verdict", "4 pieces", "Verdict", "Five-piece effect", "Verdict", "Lines that stay"])
for sid, sd in D.C["sets"].items():
    homes = G.SET_HOME[sid]
    row = [sd["name"], ("Hybrid: " if len(homes) == 2 else "") + " and ".join(homes), G.HOME_WHY[sid]]; n_ok = 0; vs = []
    for n in (2, 3, 4, 5):
        p = next(x for x in L if x["name"] == "%s %d" % (sd["name"], n))
        row += [p["text"], p["verdict"] + (": " + p["why"] if p["why"] else "")]; vs.append(p["verdict"]); n_ok += p["verdict"].startswith("Stays")
    row.append(n_ok); ws.append(row); r = ws.max_row
    ws.cell(r, 2).fill = fill(fitc(homes[0]) if len(homes) == 1 else "EFEFEF"); ws.cell(r, 2).font = B
    for ci, v in zip((5, 7, 9, 11), vs): ws.cell(r, ci).fill = fill(VC[v])
    ws.cell(r, 12).fill = fill("D9EAD3" if n_ok == 4 else "FFF2CC" if n_ok >= 2 else "F8D0CC")
head(ws, 1, (16, 22, 46, 36, 34, 36, 34, 40, 34, 40, 34, 9)); wrap_from(ws, 2); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Fuels
ws = wb.create_sheet("Fuels")
ws.append(["Fuel", "Its own archetype", "Its numbers", "Its rule today", "Its rule (decided in survey 3)", "It leans to",
           "Its exotics that stay", "Out of place or rewritten"])
FU = {f["name"]: f for f in E.fuels()}
for full, f in FU.items():
    nm = G.SHORT.get(full, full); today, opts = G.FUEL_RULE[nm]
    ok = [p["name"] for p in L if p["kind"] == "Exotic" and p["source"] == nm and p["verdict"].startswith("Stays")]
    bad = ["%s (%s)" % (p["name"], p["fit"]) for p in L if p["kind"] == "Exotic" and p["source"] == nm and not p["verdict"].startswith("Stays")]
    ws.append([nm, G.FUEL_OWN[nm], f["nums"], today, H.FUEL_RULE[nm], ", ".join(G.FUEL_LEAN[nm]), ", ".join(ok) or "none", ", ".join(bad) or "none"])
    r = ws.max_row; ws.cell(r, 1).font = B; ws.cell(r, 2).fill = fill(fitc(G.FUEL_OWN[nm])); ws.cell(r, 2).font = B
head(ws, 1, (11, 14, 34, 30, 56, 20, 40, 44)); wrap_from(ws, 2); ws.freeze_panes = "B2"

# ------------------------------------------------------------ Fuel pairs
ws = wb.create_sheet("Fuel pairs")
ws.append(["#", "First fuel", "Second fuel", "Today", "Sketch: its name", "Sketch: what happens"])
for i, (a, b, today, name, what) in enumerate(E.PAIRS, 1):
    ws.append([i, a, b, today, name, what])
    if not today.startswith("Only"): ws.cell(ws.max_row, 4).fill = fill("D9EAD3")
    ws.cell(ws.max_row, 5).font = B
ws.append([])
for x in ["Decided in survey 2: one system, where each effect has a pop (the Reactor's) and a mark (the Combo's); order matters, so there are 42; every two-fuel gun has them at a base strength; the seven single-fuel reactions go.",
          "These are still the 21 one-line sketches from draft 2, each in one order. The 21 mirrors are not written. Decided in survey 3: they are written on a grid (the fuel burning decides the mark, the fuel landing decides the pop), after the first kits."]:
    ws.append([x])
head(ws, 1, (5, 12, 12, 52, 20, 90)); wrap_from(ws, 2); ws.freeze_panes = "D2"

# ------------------------------------------------------------ How damage scales
ws = wb.create_sheet("How damage scales")
ws.append(["Part of the sum", "Way to scale", "In plain words", "How the game adds it up today", "Limit", "What makes it grow during a run", "Archetype that owns it", "Pieces today", "Which pieces"])
OWN = {"reach": "Blanket", "close": "Brawler", "ground": "Warden", "kills": "Frenzy", "burn": "Slow Burn; Stacker", "far": "Hunter", "loot": "Cut in survey 1", "surv": "Cut in survey 1",
       "react": "Reactor (the pop)", "mark": "Combo (the mark)", "control": "Warden", "control_pay": "Warden"}
LIM = {"far": "The plain far line stops at +100%. The Lance nozzle's is on top."}
bylev = collections.defaultdict(list)
for p in L:
    for l in p["levers"]: bylev[l].append(p["name"])
GC = {}; pal = ["FCE5CD", "FFF2CC", "F4CCCC", "D9EAD3", "D0E0E3", "D9D2E9", "CFE2F3", "EAD1DC", "E6E6E6", "EFEFEF"]
for lid, (grp, name, plain, how, lim, grow, own) in D.LEVERS.items():
    GC.setdefault(grp, pal[len(GC) % len(pal)])
    ws.append([grp, name, plain, how, LIM.get(lid, lim), grow, OWN.get(lid, own), len(bylev[lid]), ", ".join(bylev[lid])])
    ws.cell(ws.max_row, 1).fill = fill(GC[grp])
head(ws, 1, (26, 26, 46, 52, 30, 34, 30, 9, 90)); wrap_from(ws, 2); ws.freeze_panes = "C2"

# ------------------------------------------------------------ Survey answers
ws = wb.create_sheet("Survey answers")
ws.append(["Survey", "#", "Question", "Your answer", "Matched the recommendation", "Your note"])
for q, t, ans, same, note in E.S1:
    ws.append([1, q, t, ans, "Yes" if same else "No", note])
    if not same: ws.cell(ws.max_row, 5).fill = fill("FFF2CC")
for q, t, ans, same in G.S2:
    ws.append([2, q, t, ans, "Yes" if same else "No", ""])
    if not same: ws.cell(ws.max_row, 5).fill = fill("FFF2CC")
for q, t, ans, same in H.S3:
    ws.append([3, q, t, ans, "Yes" if same else "No", ""])
    if not same: ws.cell(ws.max_row, 5).fill = fill("FFF2CC")
for q, t, ans, same in J.S4:
    ws.append([4, q, t, ans, "Yes" if same else "No", ""])
    if not same: ws.cell(ws.max_row, 5).fill = fill("FFF2CC")
for q, t, ans, same in K.S5:
    ws.append([5, q, t, ans, "Yes" if same else "No", ""])
for q, t, ans, same in M.S6:
    ws.append([6, q, t, ans, "Yes" if same else "No", ""])
for q, t, ans, same in N8.S7:
    ws.append([7, q, t, ans, "Yes" if same else "No", ""])
head(ws, 1, (7, 6, 36, 70, 14, 60)); wrap_from(ws, 2)
order = ["Start here", "Burst lab", "Redrafts", "Kit tables", "Stacker lab", "Blanket kit", "Stacker kit", "Archetypes", "Kits", "Retool ledger", "Sets and homes", "Fuels", "Fuel pairs", "How damage scales", "Survey answers"]
wb._sheets = [wb[n] for n in order]
wb.save("/home/claude/arche/archetypes8.xlsx")
print("saved", [s.title for s in wb.worksheets], dict(vc), "stay", stay, "write", sum(x["to_write"] for x in KITS), "nokey", len(nokey), "nobeh", nobeh)
