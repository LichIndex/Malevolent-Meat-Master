import json
src=open('/home/claude/survey0984/index.html',encoding='utf-8').read()
def o(i,label,desc="",rec=False): return {"id":i,"label":label,"desc":desc,"rec":rec}
S=[]
S.append({"id":"A","title":"What goes","chip":"Removal","label":"What goes",
 "intro":["You decided these go (Loot Survey): the loot filter and its rules, ONLY UPGRADES, six parts a kill, the one-copy rule, stash-full scrapping, the drop queue, the stash cap. In v0.9.88 they are still in the menus and the code, with nothing left to do. The Map already hides the featured slot."],
 "qs":[
  {"id":"A1","t":"How they go","ctx":"Taking them out touches the Loadout tab, the 8-BALL tab's LOOT FILTERS page, the 8-Ball's A PART HUNT instruction, about forty tests and several pages of the guide.","opts":[
    o("one","One release takes all of it out: menus, rules, code, tests, the guide's old pages","",True),
    o("two","Two steps: the menus are hidden first, the code comes out a release later"),
    o("wait","Leave it until the amounts are set")]},
  {"id":"A2","t":"An old save's filters and keep lists","ctx":"A save from before holds your filter rules and each order's keep list. Neither does anything now.","opts":[
    o("drop","Dropped on load, with one line in the note that already tells you what changed","",True),
    o("file","Written to a text file beside the save first, then dropped")]},
  {"id":"A3","t":"The stash list's tools","ctx":"SCRAP SHOWN, LOCK SHOWN and UNLOCK SHOWN stay (your decision). The stash list can also show \"what fails the loot filter\", \"what no order wants\", \"found, not crafted\" and parts with a coloured mark the filter put on them.","opts":[
    o("go","Those four go with the filter","",True),
    o("mark","They go, but the coloured mark stays as a tag you put on a part by hand")]}]})
S.append({"id":"B","title":"The bill of materials on screen","chip":"Screens","label":"Screens",
 "intro":["Built in v0.9.88: a build's plan lists what it lacks, the 8-Ball flies for it, and the Map's place panel shows what a place drops, what you hold and what your builds need there. These are the parts of your earlier decisions that are not built yet. Each question is how you want it to read."],
 "qs":[
  {"id":"B1","t":"The FIGHT button's line","ctx":"You decided it names the place, the material, the count and the piece.","opts":[
    o("full","FIGHT · RUST FLATS · 12 BARON'S RIVET FOR THE OVEN MITTS LINE","One line under the button; with the 8-Ball off it is what the 8-Ball would fly for.",True),
    o("short","FIGHT · RUST FLATS · BARON'S RIVET (the count and the piece on hover)")]},
  {"id":"B2","t":"The run summary","ctx":"Today it has one MATERIALS line with what the run banked. You decided it also says how far each brings MY BUILD.","opts":[
    o("each","A line a material MY BUILD needs: BARON'S RIVET +9 (21 OF 98), and one line under them: 2 PIECES CAN BE RAISED NOW","",True),
    o("one","Only the one line: MY BUILD: 21% OF ITS MATERIALS, 2 PIECES CAN BE RAISED NOW"),
    o("both","Both, and the materials no build needs in a dimmer line")]},
  {"id":"B3","t":"Marks on the Map","ctx":"You decided the Map marks what MY BUILD needs, with a list. The list is in the place panel now; the pins carry no mark.","opts":[
    o("mine","A mark on every pin where MY BUILD needs something, with the count","",True),
    o("all","The same for every build on the 8-Ball's list (MY BUILD's in a brighter colour)"),
    o("none","The panel is enough")]},
  {"id":"B4","t":"Building a keystone by hand","ctx":"A keystone is built by an order whose build wears it, by CRAFT WHAT I CAN, or by the 8-Ball's A KEYSTONE instruction. There is no button of your own.","opts":[
    o("list","A KEYSTONES page on the Craft tab: each keystone with its recipe, what you hold toward it, and BUILD","",True),
    o("leave","The three ways are enough")]},
  {"id":"B5","t":"Seeing what you hold","ctx":"The 38 materials show only inside a cost, on the result screen and in the Map's place panel. There is no one place that lists them all.","opts":[
    o("bench","A MATERIALS page on the Craft tab: every material, how many, where it drops, which of your builds need it","",True),
    o("shed","In the Shed's panel, under Scrap, Bits and Chemicals"),
    o("no","Not needed")]}]})
S.append({"id":"C","title":"The amounts and the 8-Ball","chip":"Amounts","label":"Amounts",
 "intro":["The recipes' amounts are a first setting. No unattended career has been flown with them, so I cannot tell you how long a finished build takes. One number scales every amount."],
 "today":[
  "A finished build with five marks and seven mutations asks 25 trophies, 135 place materials and about 420 mutant materials.",
  "By the drop rates that is about 12 runs from threat 20 to 35. That is arithmetic, not a measurement.",
  "Three cats out for eight hours bring about a sixth of it."],
 "qs":[
  {"id":"C1","t":"The target","ctx":"You decided: one number scales every amount until a finished build takes what it takes today. I fly careers on v0.9.87 and on v0.9.88 to get both numbers.","opts":[
    o("same","As decided: the same time as before the overhaul","",True),
    o("see","Show me the two numbers first, then I choose"),
    o("faster","About two thirds of the old time: building should feel quicker than waiting on drops")]},
  {"id":"C2","t":"The other builds on the list","ctx":"The 8-Ball's runs are for MY BUILD; the other builds on its list were a wish list whose pieces were kept when they dropped. Nothing drops now, so they get nothing.","opts":[
    o("next","MY BUILD first. When it is finished the 8-Ball works the next build on the list, in order","",True),
    o("only","Only MY BUILD, ever. The others are a shopping list you read on the Map"),
    o("turn","Every build in turn, a run each")]},
  {"id":"C3","t":"CRAFT FOR THE ORDERS","ctx":"With no drops an order never moves unless the 8-Ball builds. v0.9.88 switched it on once for old saves. The switch can still be turned off.","opts":[
    o("gone","The switch goes: the 8-Ball always builds for its builds. The Sprinkles LIMIT and the switch for each kind of work stay","",True),
    o("keep","Keep the switch, on by default")]}]})
S.append({"id":"D","title":"What the lab turned up","chip":"Balance","label":"Flown",
 "intro":["Flown for v0.9.88: the 36 Showroom builds as finished kits, six seeds each, with every change of this release in."],
 "today":[
  "The 36 hold threat 37.3 on average, from 29.9 to 48.1. By theme: Armor 37.7, Shield 37.7, Balanced 37.2, Health 36.8.",
  "Levelling cost finished Health builds 1.5 levels and Armor builds 0.4. I had predicted about six for Health.",
  "Grease Fire's splash on a flash kill: no gain, no loss.",
  "The Jelly Sieve's build holds 42.9 and is third. I left its numbers where they were."],
 "qs":[
  {"id":"D1","t":"Oven Mitts","ctx":"Oven Mitts Rad holds 48.1 and Oven Mitts Lard 46.6. The next three are 42.9, 41.5 and 41.1. Before the mutations were raised they held 44.1 and 41.7. I have not looked at which change lifts them.","opts":[
    o("find","I find what lifts them and bring a number, as with the Jelly Sieve. Nothing changes before your yes","",True),
    o("leave","Leave them: a set that keeps you alive may be the best"),
    o("level","Bring both to about 42 without asking again")]},
  {"id":"D2","t":"The weakest builds","ctx":"Boiler Room Hooch holds 29.9. Three more are under 34: Boiler Room Lard 33.4, Hot Plate Thermite 33.4, Nutcracker Ion 33.5. Bandolier Thermite was 29.5 and its best kit found holds 34.4.","opts":[
    o("one","The same search for Boiler Room Hooch; I report the kit","",True),
    o("four","For all four"),
    o("leave","Leave them")]},
  {"id":"D3","t":"What levelling did to unfinished kits","ctx":"Finished Health builds are level with the rest. Bare T5 kits at Health places lost 3.4 levels on average (two seeds) and now hold 32.3 against about 34 elsewhere. And a starter kit holds about threat 3 at Sewer Delta where it held 4, one short of the Swamp Napalm still blueprint (threat 4).","opts":[
    o("bp","Leave the growth. The Swamp Napalm blueprint moves to threat 3","A T2 line and nozzle reach threat 4 as it is.",True),
    o("ease","Health places keep their old growth up to threat 10 and the new growth after"),
    o("leave","Leave both: a T2 line is not much to ask"),
    o("back","Halve the levelling for Health places (22% / 13% / 11.5%)")]},
  {"id":"D4","t":"What stops a finished kit","ctx":"More damage barely moves where a finished kit dies: a mutation worth +50% to its stacks measures +0.3 levels, and pools a fifth harder cost 1.5. Something else is the wall. I have not measured what.","opts":[
    o("report","A report: what kills a finished kit at its wall, by build. No change","",True),
    o("skip","Not now")]}]})
S.append({"id":"E","title":"What comes first","chip":"Order",
 "intro":["Three pieces of work are open. Two were promised and are late: the unattended careers were to be flown before the release, and the score (\"holds threat N\") was to be fitted again after it. The score in v0.9.88 is v0.9.87's, from before every balance change."],
 "qs":[
  {"id":"E1","t":"The order","ctx":"The careers and the score are lab flights: hours of them. What goes and the screens are building.","opts":[
    o("build","What goes and the screens first, then the careers and amounts, then the score","The half-removed menus are what you see every day.",True),
    o("numbers","The careers and the score first, then the building"),
    o("score","The score first, on its own: it is wrong today")]},
  {"id":"E2","t":"Anything else","text":True,"ctx":"The cats' amounts, a name you want changed, something that reads wrong in v0.9.88, or anything I missed."}]})

a=src.index("var SECTIONS = ["); b=src.index("var KEY=")
src=src[:a]+"var SECTIONS = "+json.dumps(S,ensure_ascii=False,indent=1)+";\n\n"+src[b:]
src=src.replace('var KEY="mmm-issues0984-survey-v1", DOC="survey/issues0984", NAME="Issues survey";','var KEY="mmm-rest0988-survey-v1", DOC="survey/rest0988", NAME="Next steps survey";')
src=src.replace("<title>Issues Survey</title>","<title>Next Steps Survey</title>")
src=src.replace('<div class="kicker">Malevolent Meat Master · after v0.9.83 · issues, suggestions and known problems</div>','<div class="kicker">Malevolent Meat Master · after v0.9.88 · what is left of the loot overhaul</div>')
src=src.replace("<h1>What needs looking at</h1>","<h1>What is left</h1>")
i=src.index('<p class="lede">'); j=src.index("</p>",i)
src=src[:i]+'<p class="lede">v0.9.88 is released with the loot overhaul as far as it was built, the cats on materials, and the balance work. This is what is not built, what the lab turned up on the way, and the order to do it in. Sixteen questions, each with a recommended answer.'+src[j:]
assert 'rest0988' in src and 'issues0984' not in src
open('/home/claude/survey_rest0988/index.html','w',encoding='utf-8').write(src)
qs=[q for s in S for q in s["qs"]]
print(len(S),"sections",len(qs),"questions",sum(1 for q in qs if not q.get("text")),"counted")
