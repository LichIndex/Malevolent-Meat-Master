import csv, json, collections, sys
sys.path.insert(0, '.')
from synergy import SETS, KEYS, EXOS, FUEL, CONFLICTS, FEEDS, C
from openpyxl import Workbook
from openpyxl.styles import PatternFill, Font, Alignment
from openpyxl.utils import get_column_letter
R=list(csv.DictReader(open('/tmp/combo/combos.csv'))); S=json.load(open('/tmp/combo/synergy.json'))
HEAD=PatternFill("solid", fgColor="F3F3F3"); B=Font(bold=True)
F={"Skip: one piece cancels another":"F8D0CC","Weak: works against itself":"FFE0B2","Little link":"EEEEEE","Some links":"DCEDC8","Strong: feeds itself":"A5D6A7"}
ST={"Tested on today's rules":"C8E6C9","Tested, older rules only":"FFF3C4","Not tested":"F8D0CC"}
ORDER=["Strong: feeds itself","Some links","Little link","Weak: works against itself","Skip: one piece cancels another"]
wb=Workbook()
# ---- summary
ws=wb.active; ws.title="Synergy summary"
ws.append(["How the three pieces of each build feed each other, read from the game's rules (the next tab has every build, \"Synergy rules\" the reasoning)."])
ws.append([])
ws.append(["Verdict","Builds","Not tested","Tested, older rules only","Tested on today's rules","What it means"])
hr=ws.max_row
MEAN={"Strong: feeds itself":"Three or more links: each piece turns on or multiplies another.",
"Some links":"A link or two between the pieces.",
"Little link":"The pieces work side by side; none helps another much. Not broken, just no reason to test it before the others.",
"Weak: works against itself":"Pulls in different directions (close vs far, hot vs cool, narrow vs wide) with little to make up for it. A judgment call.",
"Skip: one piece cancels another":"One piece's bonus can't happen in this build (Flashpoint leaves nothing to linger; Gatling Drum never swaps; Can Opener already fixes the bite). Testing it means testing a build with a dead piece."}
cross=collections.Counter((s['verdict'],r['Status']) for s,r in zip(S,R))
for v in ORDER:
    ws.append([v, sum(n for (a,_),n in cross.items() if a==v), cross[(v,"Not tested")], cross[(v,"Tested, older rules only")], cross[(v,"Tested on today's rules")], MEAN[v]])
    ws.cell(ws.max_row,1).fill=PatternFill("solid", fgColor=F[v])
for c in ws[hr]: c.fill=HEAD; c.font=B
ws.append([])
ws.append(["Set × keystone: builds with a dead piece (Skip), out of the 42 exotics. A whole row or column of 42 means the pair never works."])
keys=sorted(C['keystones'].values(), key=lambda v:v['name'])
ws.append(["Set \\ Keystone"]+[k['name'] for k in keys])
hr2=ws.max_row
sets=sorted({r['Set'] for r in R})
for s in sets:
    row=[s]
    for k in keys:
        n=sum(1 for x,r in zip(S,R) if r['Set']==s and r['Keystone']==k['name'] and x['verdict'].startswith('Skip'))
        row.append(n)
    ws.append(row)
    for i,n in enumerate(row[1:],2):
        c=ws.cell(ws.max_row,i); c.alignment=Alignment(horizontal="center")
        if n==42: c.fill=PatternFill("solid", fgColor="E57373")
        elif n>0: c.fill=PatternFill("solid", fgColor="F8D0CC")
for c in ws[hr2]: c.fill=HEAD; c.font=B
ws.append([])
ws.append(["Checked against the lab (v0.9.86): in the 36 current ads, taking out a piece that this sheet says is cancelled costs little."])
ws.append(["Slow Cooker + Flashpoint (two ads): taking the set out costs 1.1 and 2.2 threat; Meltdown + Flashpoint: 2.4. The middle of all 36 ads is 3.3."])
ws.append(["One verdict this check overturned: Bandolier + Gatling Drum. Its swap bonus is dead, but the extra mount is worth 11.4 threat, so it is not a Skip."])
ws.append(["The links (Strong / Some / Little) are a reading of the rules, not a measurement: the 36 ads were each tuned into the same band, so they can't confirm them."])
ws.column_dimensions['A'].width=34
for col in "BCDE": ws.column_dimensions[col].width=16
ws.column_dimensions['F'].width=90
for col in "FGH": ws.column_dimensions[col].width=16
for r in ws.iter_rows(min_row=hr+1, max_row=hr+5, min_col=6, max_col=6):
    for c in r: c.alignment=Alignment(wrap_text=True, vertical="top")
# ---- the list, best untested first
ws=wb.create_sheet("Synergy by build")
cols=["Set","Keystone","Exotic","Exotic fuel","Synergy verdict","Score","Status","What feeds what","What cancels what","In a current ad"]
ws.append(cols)
for c in ws[1]: c.fill=HEAD; c.font=B
items=list(zip(S,R))
items.sort(key=lambda t:(ORDER.index(t[0]['verdict']), -t[0]['score'], t[1]['Status']!="Not tested", t[1]['Set'], t[1]['Keystone'], t[1]['Exotic']))
for s,r in items:
    feeds="; ".join(t for w,t in s['feeds'][:3] if w>0) or None
    cl="; ".join(("CANCELS: " if h=="hard" else "")+t for h,t in s['clashes'][:3]) or None
    ws.append([r['Set'],r['Keystone'],r['Exotic'],r['Exotic fuel'],s['verdict'],s['score'],r['Status'],feeds,cl,r['In a current ad'] or None])
    ws.cell(ws.max_row,5).fill=PatternFill("solid", fgColor=F[s['verdict']])
    ws.cell(ws.max_row,7).fill=PatternFill("solid", fgColor=ST.get(r['Status'],"FFFFFF"))
ws.freeze_panes="D2"
for i,w in enumerate([16,17,22,15,28,8,22,70,70,26],1): ws.column_dimensions[get_column_letter(i)].width=w
# ---- the rules
ws=wb.create_sheet("Synergy rules")
ws.append(["Piece","Kind","Feeds (provides)","Needs","What it does"])
for c in ws[1]: c.fill=HEAD; c.font=B
for s,v in sorted(SETS.items(), key=lambda t:C['sets'][t[0]]['name']):
    ws.append([C['sets'][s]['name'],"set",", ".join(v['provides']),", ".join(v['needs']) or None,v['why']])
for k,v in sorted(KEYS.items(), key=lambda t:C['keystones'][t[0]]['name']):
    ws.append([C['keystones'][k]['name'],"keystone",", ".join(v['provides']),", ".join(v['needs']) or None,v['why']])
FN=C['fuels']
for e,x in sorted(C['exotics'].items(), key=lambda t:(FN[t[1]['fuel']], t[1]['name'])):
    v=EXOS[x['rule']]
    ws.append([x['name'],"exotic (%s, %s)"%(FN[x['fuel']], x['rule']),", ".join(v['provides']+[t+" (its fuel)" for t in FUEL[x['fuel']]['provides']]),", ".join(v['needs']) or None,v['why']])
ws.append([])
ws.append(["What cancels what","","A piece that gives","clashes with one that needs or gives",""])
for c in ws[ws.max_row]: c.font=B
for a,b,sev,why in CONFLICTS:
    ws.append(["", "always" if sev=="hard" else "sometimes", a, b, why.replace("{a}","the first").replace("{b}","the second")])
ws.append(["", "", "", "", "A clash counts as \"always\" only when it hits what the other piece mainly needs (its first need); otherwise it is \"sometimes\". Glacier is the one cooler strong enough to cancel a build that needs heat."])
ws.append([])
ws.append(["What feeds what","points","A piece that gives","helps one that needs or gives",""])
for c in ws[ws.max_row]: c.font=B
for a,b,w,why in FEEDS:
    ws.append(["", w, a, b, why])
ws.append(["", "", "", "", "A link is worth one point more when it meets what the other piece needs. Each \"sometimes\" clash takes 2 points off. Specials: Meltdown + a Rad exotic +2 (it ages Rad faster); Gatling Drum + Test Kitchen +3; Gatling Drum + Bandolier +4 (a fourth tank)."])
ws.append([])
ws.append(["The words","","","",""])
for c in ws[ws.max_row]: c.font=B
for line in __import__('synergy').__doc__.split("Tags (the vocabulary):")[1].strip().splitlines():
    t=line.strip().split(None,1)
    if len(t)==2: ws.append(["","",t[0],"",t[1]])
for i,w in enumerate([24,26,40,26,90],1): ws.column_dimensions[get_column_letter(i)].width=w
for r in ws.iter_rows():
    for c in r: c.alignment=Alignment(wrap_text=True, vertical="top")
ws.freeze_panes="B2"
wb.save('/home/claude/combo/synergy.xlsx')
print("ok", len(items))
