import json
src=open('/home/claude/survey0984/index.html',encoding='utf-8').read()
def o(i,label,desc="",rec=False): return {"id":i,"label":label,"desc":desc,"rec":rec}
S=[]
S.append({"id":"A","title":"The core","chip":"Core","label":"What the logs show",
 "intro":["Your note on the Issues Survey: the items stay the same, mutants drop only materials, and the materials build the items, as in Monster Hunter. This section asks how far that goes."],
 "today":[
  "Of 217 logged runs on the last truck, 184 were at Sewer Delta. Twelve of the sixteen places had 1 or 2 runs each.",
  "9,493 parts dropped in the nine-hour session. The loot filter scrapped 4,533 and the stash-full rule 5,382. Nearly every part is thrown away, and scrapped parts become materials anyway.",
  "Exotics already work the way you describe: a blueprint from a faction and a material that comes from one place."],
 "qs":[
  {"id":"A1","t":"Do mutants drop parts at all?","opts":[
    o("none","No. Materials only, bosses included","It is what the note says, and it is what lets the whole loot filter go.",True),
    o("boss","Only a boss drops a part: one piece of the place's set"),
    o("key","Only keystones still drop, as rarely as now")]},
  {"id":"A2","t":"How close to Monster Hunter?","ctx":"There a weapon's recipe names four or five materials, each one monster's, and planning the hunts is the game. Here the 8-Ball flies most runs.","opts":[
    o("light","Lighter: a recipe names one or two named materials, and the 8-Ball does the bookkeeping","",True),
    o("full","The full thing: recipes name three to five materials and you plan hunts from a list"),
    o("one","Lightest: never more than one named material a part")]},
  {"id":"A3","t":"One switch or two?","opts":[
    o("one","One switch: the release that adds the materials turns part drops off","Two loot systems side by side is the convolution you want gone.",True),
    o("two","Two steps: materials drop alongside parts for one release, then parts stop")]},
  {"id":"A4","t":"The loot burst","ctx":"A deep elite kill covers the field in drops. Nearly all of it is scrapped, but it is a reward to look at.","opts":[
    o("mats","Materials burst out and are swept up as parts are now; the rare one flashes and has a sound","",True),
    o("rare","Only the rare material and a boss's trophies show on the field; the rest is counted on the HUD"),
    o("quiet","Nothing on the field: counts on the HUD and in the run summary")]}]})
S.append({"id":"B","title":"The materials","chip":"Materials",
 "intro":["What exists to be hunted. The more kinds, the more reasons to go somewhere, and the more to keep track of."],
 "today":[
  "Three common materials: Scrap, Bits and Chemicals, capped at 4,950 each. Every mutant drops them.",
  "Seven exotic materials, each from one place, from threat 10.",
  "Five kinds of mutant (Creeper, Drudge, Leaker, Platehide, Behemoth). Sixteen places in four themes, a boss at each, fifteen factions, eighteen sets with one home each."],
 "qs":[
  {"id":"B1","t":"How many materials?","ctx":"Counting the three commons and the seven exotic materials that exist already.","opts":[
    o("med","About 36: five mutant materials, one for each of the 16 places, four boss trophies (one a theme), one rare","Sixteen place materials make sixteen places matter; trophies by theme keep the boss hunt from being sixteen grinds.",True),
    o("few","About 20: five mutant materials, four place materials (one a theme), one trophy"),
    o("many","About 65: mutant materials in three grades, 16 place materials, 16 trophies, several rares")]},
  {"id":"B2","t":"Mutant materials","ctx":"One for each kind: a Creeper's, a Drudge's, a Leaker's, a Platehide's, a Behemoth's.","opts":[
    o("one","One each, the same at any depth","Going deeper gives more of them, not a different one.",True),
    o("grade","Graded by depth: a plain one, a better one from threat 16, the best from threat 24","Ties the tiers to the hunt, and triples the count."),
    o("none","None: places and bosses are enough")]},
  {"id":"B3","t":"Who drops a place's material?","opts":[
    o("elite","Elites there","An elite kill stays an event.",True),
    o("all","Every mutant there, at a low rate"),
    o("end","Nobody: it is paid at the end of the run by how deep you got")]},
  {"id":"B4","t":"Boss trophies","ctx":"Bosses come every 5 threat levels from 20.","opts":[
    o("theme","One a theme: any armor place's boss gives the armor trophy","",True),
    o("each","One a boss: sixteen trophies"),
    o("one","One kind of trophy from every boss")]},
  {"id":"B5","t":"When the first boss comes","ctx":"If keystones and T5 set pieces ask for trophies, nothing before the first boss can earn one.","opts":[
    o("keep","Keep threat 20: trophies are for the late game","",True),
    o("ten","From threat 10, so trophies start early")]},
  {"id":"B6","t":"What depth does for materials","opts":[
    o("more","More: every threat level adds to what a kill gives","",True),
    o("gate","Gates: some materials only drop past a threat line"),
    o("both","Both")]},
  {"id":"B7","t":"The three commons","opts":[
    o("keep","Keep Scrap, Bits and Chemicals as they are","",True),
    o("one","One common material in place of three")]},
  {"id":"B8","t":"The rare material","ctx":"From the One Build survey: a drop worth stopping for, about one a run, from deep threat and bosses.","opts":[
    o("one","One rare material, for greater rolls and keystones","",True),
    o("theme","Four, one a theme"),
    o("none","None")]},
  {"id":"B9","t":"Names","ctx":"I would name them from the butcher's world: Platehide Plate, Leaker Sac, Delta Sludge, the Matriarch's Crown.","opts":[
    o("go","Name them; I will say if one is wrong","",True),
    o("list","Show me the list before it is built")]}]})
S.append({"id":"C","title":"The recipes","chip":"Recipes",
 "intro":["What each thing takes to build. Amounts come later, from unattended careers (section G)."],
 "today":[
  "A lane part costs Sprinkles and 6, 15, 35, 80 or 180 of its slot's common material at T1 to T5. T1 to T4 also drop.",
  "A set piece needs its blueprint, bought with favor; 5% of drops at the set's home are its pieces.",
  "A keystone cannot be built: it only drops (0.15% to 0.4% from threat 15, and boss hoards). A greater roll cannot be built either.",
  "Refine raises tier and quality, rerolls and optimizes affixes, adds a mutation for Chemicals, and tempers."],
 "qs":[
  {"id":"C1","t":"Lane parts","opts":[
    o("t3","T1 and T2 from commons as now; T3 to T5 also need a mutant material","The first hour stays simple.",True),
    o("all","Every tier needs a mutant material"),
    o("commons","Lane parts stay commons only; named materials are for sets, keystones and exotics")]},
  {"id":"C2","t":"Which mutant material does a lane part need?","ctx":"Seven slots, three lanes a slot, five kinds of mutant.","opts":[
    o("slot","Its slot decides: every pump asks for the same mutant's material","Seven things to remember. The set, exotic and keystone are what name a place.",True),
    o("lane","Its lane decides: each of the 21 lanes has its mutant","A build's lanes name its hunt; more to look up."),
    o("tier","Its tier decides: T3 one mutant's, T4 another's, T5 a Behemoth's")]},
  {"id":"C3","t":"Set pieces","ctx":"Each of the 18 sets has one home.","opts":[
    o("home","The home's material; at T5 a boss trophy as well","",True),
    o("only","The home's material only, at every tier"),
    o("two","The home's material and a second place's, so a set names two places")]},
  {"id":"C4","t":"Set blueprints","opts":[
    o("keep","Keep: favor buys the blueprint, materials build the piece","",True),
    o("known","Every recipe is known from the start; favor is for other things"),
    o("drop","The blueprint drops from elites at the set's home")]},
  {"id":"C5","t":"Keystones","ctx":"Seven of them. The cats' keystone hunt and keystone orders exist because they only drop.","opts":[
    o("build","Built: boss trophies of its theme and the rare material","",True),
    o("drop","Still a drop, the one part that is, from bosses only"),
    o("both","Both: a boss can drop one, and it can be built")]},
  {"id":"C6","t":"Exotics","opts":[
    o("same","As now: the faction's blueprint and its exotic material","",True),
    o("trophy","As now, and a boss trophy")]},
  {"id":"C7","t":"What comes off the bench","ctx":"Today a built part rolls its quality inside the Workbench's band and its affixes at random; Refine then fixes it.","opts":[
    o("roll","As now: it rolls, and Refine fixes it","Changes least, and the items stay exactly as they are.",True),
    o("half","You choose the quality and pay for it; affixes still roll"),
    o("exact","You choose everything and pay for exactly that part","Closest to Monster Hunter. Refine's rerolls would go.")]},
  {"id":"C8","t":"Affixes","ctx":"Eight of them. Refine rerolls one at random for Chemicals, or optimizes its number.","opts":[
    o("same","As now","",True),
    o("pick","Pick the affix you want and pay a named material for it")]},
  {"id":"C9","t":"Greater rolls","ctx":"Today only a dropped part can carry one. Your answer in the One Build survey was to make it movable.","opts":[
    o("rare","The rare material sets a greater roll into one affix of a part you own","",True),
    o("chance","Every built part has a small chance of one"),
    o("gone","Greater rolls go")]},
  {"id":"C10","t":"Boss marks","ctx":"From the One Build survey: each boss has its own mark, set into one part. Not built.","opts":[
    o("later","Later, as its own build after this one","",True),
    o("now","With this overhaul: a trophy sets the mark"),
    o("drop","Drop the idea")]},
  {"id":"C11","t":"Mutations","ctx":"Sixteen. Refine adds one for Chemicals.","opts":[
    o("same","As now","",True),
    o("mat","Each mutation asks for a mutant material")]},
  {"id":"C12","t":"Raising a tier at Refine","ctx":"If a T5 part needs a mutant material to build but Refine raises a T4 to T5 for commons, the recipe has a way round it.","opts":[
    o("diff","It costs what the higher tier's recipe asks, less what the lower one did","",True),
    o("same","As now: Sprinkles and commons"),
    o("gone","Refine cannot raise a tier: build the next one")]},
  {"id":"C13","t":"Tempering","opts":[
    o("same","As now","",True),
    o("trophy","The last steps (+8 to +10) ask for boss trophies")]}]})
S.append({"id":"D","title":"Places","chip":"Places",
 "intro":["\"There is little reason to go to specific maps at this stage.\" This section is the answer to that."],
 "today":[
  "A place's own today: its faction's favor and market, its theme, its boss, the set whose home it is, and for seven places an exotic material.",
  "A place leans to some kinds of mutant and some common materials (Rust Flats gives double Scrap). Deeper places pay more of everything, so the early ones are left behind."],
 "qs":[
  {"id":"D1","t":"How many places should a finished build have sent you to?","opts":[
    o("3","Three or four: the set's home, the exotic's place, a boss of the keystone's theme, and where its mutants are thick","",True),
    o("2","One or two"),
    o("many","Most of the map")]},
  {"id":"D2","t":"The Map","opts":[
    o("needs","Each place shows what it drops, with a mark on what MY BUILD still needs from it","",True),
    o("list","That, and a list beside the map: every missing material, how many, and where"),
    o("plain","Only what it drops")]},
  {"id":"D3","t":"Rosters","ctx":"All five kinds of mutant show up everywhere today; a place only leans.","opts":[
    o("measure","Leave the lean; I report the mix of mutant materials a run gives at each place before anything changes","",True),
    o("strong","Lean hard: a place's two kinds are most of what you meet")]},
  {"id":"D4","t":"A place of the day","ctx":"A rotating bonus: one place pays double named materials for a while.","opts":[
    o("no","No: the recipes are reason enough","",True),
    o("yes","Yes")]}]})
S.append({"id":"E","title":"The 8-Ball and the hands","chip":"8-Ball",
 "intro":["Who does the bookkeeping."],
 "today":[
  "An order today is a keep list: the 8-Ball farms where the build's pieces drop and the filter keeps them.",
  "With MY BUILD marked, the hands improve it in place and the 8-Ball names what is missing."],
 "qs":[
  {"id":"E1","t":"How the 8-Ball picks a run","opts":[
    o("scarce","It totals what the build still needs and flies where the scarcest missing material drops","",True),
    o("piece","It works the build piece by piece, in the plan's order")]},
  {"id":"E2","t":"Building","opts":[
    o("auto","The 8-Ball builds a piece the moment its materials are in, for MY BUILD and for the other builds","",True),
    o("mine","Only for MY BUILD; other builds wait for you"),
    o("tell","It says a piece is ready and you build it")]},
  {"id":"E3","t":"What the FIGHT button says","opts":[
    o("full","The place, the material, the count and the piece: \"Sewer Delta: 14 more Delta Sludge for the Hazmat\"","",True),
    o("short","Only the place and the piece")]},
  {"id":"E4","t":"With no build marked","ctx":"Your answer last time: finish each build on the list in turn.","opts":[
    o("turn","The same: each build's bill of materials in turn","",True),
    o("stock","Stockpile: fly wherever the stock of named materials is lowest")]},
  {"id":"E5","t":"The order of a plan","ctx":"A plan puts the keystone before the exotic today. The reputation report found that order cost about three hours once.","opts":[
    o("soon","Whatever can be finished soonest goes first","",True),
    o("exo","Exotic first, then the keystone"),
    o("key","Keystone first, as now")]}]})
S.append({"id":"F","title":"What goes away","chip":"Removals",
 "intro":["\"The loot filters and the rest are just too convoluted.\""],
 "today":[
  "Built to cope with part drops: the loot filter and its rules, ONLY UPGRADES, the stash cap and its trim, SCRAP SHOWN, LOCK SHOWN and UNLOCK SHOWN, orders as keep lists, six parts a kill, the one-copy rule, the drop queue, the drop feed."],
 "qs":[
  {"id":"F1","t":"Removed with part drops","ctx":"The loot filter and every rule in it, ONLY UPGRADES, six parts a kill, the one-copy rule, the stash-full scrapping, the drop queue.","opts":[
    o("all","Remove all of them","",True),
    o("some","Remove them, except what I name in the note")]},
  {"id":"F2","t":"The stash","opts":[
    o("free","No cap: it only holds what you built","",True),
    o("cap","Keep a cap and a warning")]},
  {"id":"F3","t":"SCRAP SHOWN, LOCK SHOWN and UNLOCK SHOWN","opts":[
    o("keep","Keep them: old saves have full stashes","",True),
    o("go","Remove them")]},
  {"id":"F4","t":"Scrapping a part you built","opts":[
    o("half","Half its named materials and commons come back","",True),
    o("commons","Commons only"),
    o("all","Everything comes back: building is never a mistake")]},
  {"id":"F5","t":"The drop feed","opts":[
    o("rare","Only the rare material and trophies, with a sound","",True),
    o("named","Every named material"),
    o("none","No feed: the run summary lists it")]},
  {"id":"F6","t":"The run summary","opts":[
    o("needs","Materials by name, and how far each brings MY BUILD (\"Delta Sludge 9, 14 to go\")","",True),
    o("plain","Materials by name only")]}]})
S.append({"id":"G","title":"The economy","chip":"Economy",
 "intro":["Where the Sprinkles come from once nothing is scrapped, and how long the hunt lasts."],
 "today":[
  "Income on the last truck: meat 38%, materials sold past the cap 29%, the cats 25%, the hatch 9%.",
  "The cats bring home 45% of the materials.",
  "With the 8-Ball flying, a build went from mixed T3 and T4 to all Malevolent T5 +10 in about 4.5 hours."],
 "qs":[
  {"id":"G1","t":"Caps on named materials","opts":[
    o("none","No cap on named materials; commons capped as now","",True),
    o("shed","The Storage Shed caps them all"),
    o("free","No caps at all, commons included")]},
  {"id":"G2","t":"Commons past the cap","ctx":"This settles D2 of the Issues Survey.","opts":[
    o("sell","Sold, as now","",True),
    o("stop","Not sold: meat should be the business","Income falls by about a quarter unless meat pays more.")]},
  {"id":"G3","t":"The cats","opts":[
    o("less","They bring a place's named materials too, at a lower rate than you","",True),
    o("commons","Commons only: the hunt is yours"),
    o("same","The same as you would")]},
  {"id":"G4","t":"Trading one named material for another","opts":[
    o("no","No: going to the place is the point","",True),
    o("poor","Yes, at the Salvage Yard, 5 for 1"),
    o("favor","Yes, bought with that place's favor")]},
  {"id":"G5","t":"How long should a finished build take?","opts":[
    o("same","About what it takes now","",True),
    o("fast","Faster"),
    o("slow","Slower: the hunt should last")]},
  {"id":"G6","t":"How the amounts are set","opts":[
    o("both","I show you the recipe table, then fly unattended careers from nothing and report the hours to each milestone before release","",True),
    o("career","Careers only: set the amounts and report the hours"),
    o("table","The table only")]}]})
S.append({"id":"H","title":"Old saves and the order of the build","chip":"Order",
 "intro":["How it lands on the truck you have."],
 "qs":[
  {"id":"H1","t":"Old saves","opts":[
    o("keep","Every part stays; spare parts scrap into the new materials","",True),
    o("conv","Worn and locked parts stay; the rest becomes materials on load"),
    o("fresh","A fresh start is fine")]},
  {"id":"H2","t":"Releases","opts":[
    o("two","Two: first the materials, recipes and the 8-Ball with part drops off; then the removals and the rare material","The game is whole after the first.",True),
    o("one","One release with everything, tested together"),
    o("each","A release for each compartment in the brief (five)")]},
  {"id":"H3","t":"When","ctx":"The order you gave: the score, balance, the fire, then this.","opts":[
    o("after","After the fire, as ordered","",True),
    o("next","Next, before the fire")]},
  {"id":"H4","t":"What did I miss?","text":True,"ctx":"Anything about the hunt you have in mind that is not on this page."}]})

a=src.index("var SECTIONS = ["); b=src.index("var KEY=")
src=src[:a]+"var SECTIONS = "+json.dumps(S,ensure_ascii=False,indent=1)+";\n\n"+src[b:]
src=src.replace('var KEY="mmm-issues0984-survey-v1", DOC="survey/issues0984", NAME="Issues survey";','var KEY="mmm-loot0986-survey-v1", DOC="survey/loot0986", NAME="Loot overhaul survey";')
src=src.replace("<title>Issues Survey</title>","<title>Loot Overhaul Survey</title>")
src=src.replace('<div class="kicker">Malevolent Meat Master · after v0.9.83 · issues, suggestions and known problems</div>','<div class="kicker">Malevolent Meat Master · at v0.9.86 · the loot acquisition overhaul</div>')
src=src.replace("<h1>What needs looking at</h1>","<h1>Parts are built, materials are hunted</h1>")
i=src.index('<p class="lede">'); j=src.index("</p>",i)
src=src[:i]+'<p class="lede">Mutants stop dropping parts and drop materials; every part is built from a recipe; a material comes from one kind of mutant, one place or one boss. The items stay as they are. The brief is in the project (design-brief-v0986-loot-overhaul). Every question has my pick marked; nothing here is built until you answer.'+src[j:]
assert 'loot0986' in src and 'Parts are built' in src and 'issues0984' not in src
open('/home/claude/survey_loot0986/index.html','w',encoding='utf-8').write(src)
qs=[q for s in S for q in s["qs"]]
print(len(S),"sections",len(qs),"questions",sum(1 for q in qs if not q.get("text")),"counted")
