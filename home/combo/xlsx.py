import csv, json, collections
from openpyxl import Workbook
from openpyxl.styles import PatternFill, Font, Alignment
R=list(csv.DictReader(open('/tmp/combo/combos.csv')))
SK=list(csv.reader(open('/tmp/combo/set_key.csv')))
BE=list(csv.reader(open('/tmp/combo/by_exotic.csv')))
BS=list(csv.reader(open('/tmp/combo/by_set.csv')))
HEAD=PatternFill("solid", fgColor="F3F3F3")
GREEN=PatternFill("solid", fgColor="C8E6C9"); YEL=PatternFill("solid", fgColor="FFF3C4"); RED=PatternFill("solid", fgColor="F8D0CC"); BLUE=PatternFill("solid", fgColor="D6E4F5")
B=Font(bold=True)
wb=Workbook()
# ---- Overview
ws=wb.active; ws.title="Overview"
st=collections.Counter(r['Status'] for r in R)
ws.append(["Every full build: five pieces of one set, a keystone and an exotic (a keystone and an exotic can't share a slot)."])
ws.append(["Combinations", len(R)])
ws.append(["Tested on today's rules (v0.9.86 or later)", st["Tested on today's rules"]])
ws.append(["Tested, older rules only", st["Tested, older rules only"]])
ws.append(["Never tested", st["Not tested"]])
ws.append([])
ws.append(["Set × keystone: how many of its 42 exotics have been tested (on today's rules in brackets). \"set+key only\": flown with that set and keystone but the exotic isn't recorded. \"-\": never."])
start=ws.max_row+1
for row in SK:
    ws.append([int(c) if c.isdigit() else c for c in row])
for c in ws[start]: c.fill=HEAD; c.font=B
for r in ws.iter_rows(min_row=start+1, max_row=ws.max_row, min_col=2, max_col=len(SK[0])-1):
    for c in r:
        v=str(c.value)
        c.fill = RED if v=='-' else (YEL if v=='set+key only' or '(0 today)' in v else GREEN)
        c.alignment=Alignment(horizontal="center")
ws.column_dimensions['A'].width=40
for col in "BCDEFGHI": ws.column_dimensions[col].width=17
for r in range(2,6): ws.cell(r,1).font=B
# ---- All combinations
ws=wb.create_sheet("All combinations")
cols=list(R[0].keys())
ws.append(cols)
for c in ws[1]: c.fill=HEAD; c.font=B
FILL={"Tested on today's rules":GREEN,"Tested, older rules only":YEL,"Not tested":RED,"In an ad, not flown":BLUE}
si=cols.index("Status")+1
for r in R:
    ws.append([int(r[k]) if k=="Lab flights" else r[k] for k in cols])
    ws.cell(ws.max_row, si).fill=FILL[r["Status"]]
ws.freeze_panes="D2"
W={"Set":16,"Keystone":17,"Keystone slot":13,"Exotic":22,"Exotic rule":16,"Exotic slot":13,"Exotic fuel":15,"Status":24,"In a current ad":28,"In a past ad":14,"Lab flights":11,"Lab versions":30,"Career flights (finished)":14,"Your playtests":20,"Fuels used":40,"Set + keystone flown (any exotic)":14}
from openpyxl.utils import get_column_letter
for i,k in enumerate(cols,1): ws.column_dimensions[get_column_letter(i)].width=W.get(k,15)
# ---- By set
ws=wb.create_sheet("By set")
for row in BS: ws.append(row)
for c in ws[1]: c.fill=HEAD; c.font=B
for i,w in enumerate([18,45,45,40,50],1): ws.column_dimensions[get_column_letter(i)].width=w
for r in ws.iter_rows(min_row=2):
    for c in r: c.alignment=Alignment(wrap_text=True, vertical="top")
ws.freeze_panes="B2"
# ---- By exotic
ws=wb.create_sheet("By exotic")
for row in BE: ws.append([int(c) if c.isdigit() else c for c in row])
for c in ws[1]: c.fill=HEAD; c.font=B
for r in range(2,ws.max_row+1):
    n=ws.cell(r,5).value; t=ws.cell(r,6).value
    ws.cell(r,6).fill = RED if t==0 else GREEN
    ws.cell(r,5).fill = RED if n==0 else (YEL if t==0 else GREEN)
for i,w in enumerate([22,16,15,13,12,12,30,60],1): ws.column_dimensions[get_column_letter(i)].width=w
ws.freeze_panes="B2"
# ---- Notes
ws=wb.create_sheet("How this was made")
for line in [
 ["Where \"tested\" comes from"],
 ["Lab flights","Every run in the balance lab's saved results (tools/balance/results, 240 files back to v0.8). A run counts for a combination when it wore five or more pieces of the set and the keystone, as the run's own record says. The exotic is the one the run named, or else the exotic of the ad it flew as that ad stood in that version; runs labelled without an exotic are left out."],
 ["","682 runs had a five-piece set and a keystone but no exotic I could tell; they show as \"set+key only\" on the Overview and in the last column of All combinations."],
 ["Career flights","The career lab's hour-by-hour careers (v0.9.89 on). \"Finished\" means the career ended wearing the five pieces, the keystone and the exotic."],
 ["Your playtests","The kit at the end of each career log in your Logs folder (v0.9.72 to v0.9.96)."],
 ["Today's rules","Flown in v0.9.86 or later (the loot overhaul and after). Older flights flew older set bonuses, exotic rules or keystones of the same name, so they count only as a hint."],
 ["Fuels used","The fuels loaded in the runs that tested it, most used first, plus the ad's fuels where it is in an ad."],
 ["In a past ad","The Showroom's earlier line-ups (v0.9.24 on). Only shown when the combination isn't in a current ad."],
 [],
 ["What this does not cover"],
 ["","Lab runs from before the exotic rework (v0.9.41) flew exotics with other rules; their exotic is mapped to today's exotic of the same fuel and slot."],
 ["","Mutations, affixes and lanes are not part of a combination here, so a tested combination may have been flown with one kit only."],
]:
    ws.append(line)
ws.column_dimensions['A'].width=22; ws.column_dimensions['B'].width=120
for r in ws.iter_rows():
    for c in r: c.alignment=Alignment(wrap_text=True, vertical="top")
ws['A1'].font=B; ws['A10'].font=B
wb.save('/tmp/combo/build_combinations.xlsx')
print(sum(ws.max_row*ws.max_column for ws in wb.worksheets))
