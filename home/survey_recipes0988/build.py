import json
src=open('/home/claude/survey0984/index.html',encoding='utf-8').read()
def o(i,label,desc="",rec=False): return {"id":i,"label":label,"desc":desc,"rec":rec}
S=[]
S.append({"id":"A","title":"What I had wrong, and what I found","chip":"Corrections","label":"Corrections",
 "intro":["Two of my earlier statements were wrong, and one thing turned up while putting your answers into the code. Each changes a choice you made, so I am asking again with the facts right."],
 "qs":[
  {"id":"A1","t":"The first boss","ctx":"I said the first boss comes at threat 20, and you chose to leave it there. Bosses come every five levels from threat 5: at 5, 10, 15 and on. (The lab's flights start at threat 20, and I wrote the lab's number as the game's.) With a trophy from every boss, trophies would come from a truck's first run.","opts":[
    o("five","Leave bosses as they are: from threat 5, each with its trophy","No recipe below T5 asks for a trophy, so early ones pile up for later.",True),
    o("twenty","Trophies start at threat 20: the bosses at 5, 10 and 15 stay but drop none"),
    o("move","Move the first boss to threat 20, as the question read: no bosses at 5, 10 and 15")]},
  {"id":"A2","t":"Toxic with Flashpoint","ctx":"I said the game tells you nowhere that some mutations do nothing with Flashpoint. Flashpoint's own text says \"Nothing lingers: Spreading, Toxic and Hellmouth do nothing\". It does not name Chilling, Opportunist, Culling, Volatile or Overkill. You chose that Toxic, Volatile and Overkill work on a flash kill. For Toxic that means a cloud that leaves fuel burning on a Flashpoint build.","opts":[
    o("keep","Keep it: Toxic works on a flash kill, and Flashpoint's text is changed to say so","That is how it is in the code now.",True),
    o("out","Toxic stays out, as Flashpoint's text said; Volatile and Overkill still work on a flash kill")]},
  {"id":"A3","t":"Grease Fire's own bonuses","ctx":"Grease Fire's three- and four-piece bonuses splash stacks on \"burning kills\". Both Grease Fire builds in the Showroom wear Flashpoint, whose kills are not burning kills. By the rule that silenced the mutations, the set's own bonuses have been doing nothing on those two builds. Not flown on its own yet.","opts":[
    o("kill","A kill is a kill here too: the splash goes off on a flash kill, flown before it ships","",True),
    o("builds","Leave the set; I look for a better keystone for its two builds and report"),
    o("leave","Leave both as they are")]}]})
S.append({"id":"B","title":"The recipe table","chip":"Recipes","label":"The table",
 "intro":["The page is in the project: recipe-table-v0988-loot-overhaul. It has every material, where it drops, every recipe and what a finished build costs. These are the choices in it that you have not seen before."],
 "today":[
  "48 materials. Every five threat levels a run brings 1 trophy, 3 of the place's material and about 9 mutant materials.",
  "A set piece: T3 asks 3 place and 9 mutant; T4 6 and 18; T5 3 trophies, 9 place and 27 mutant. A keystone: 5 trophies, 15 place, 45 mutant and 1 Black Ichor. A mark: 1, 3 and 9. A mutation: 9 of its mutant material.",
  "A finished build with five marks and seven mutations: 25 trophies, 135 place materials, about 420 mutant materials. By this first setting that is about 12 runs from threat 20 to 35. The careers set the final amounts to what a build takes today."],
 "qs":[
  {"id":"B1","t":"The names","ctx":"Five mutant materials (Creeper Sinew, Drudge Knuckle, Leaker Gland, Platehide Scute, Behemoth Tusk), sixteen place materials (Sewer Pearl, Fulgurite, Bog Cap and so on), sixteen trophies (The Matriarch's Crown, The Velvet Rope, Golem Core and so on), and Black Ichor. All 38 are in the page.","opts":[
    o("ok","Build with these","A name is one line in a table; any of them can change later.",True),
    o("some","Mostly; the ones I want changed are in the note"),
    o("plain","Plainer: name each after where it comes from (Creeper material, Sewer Delta material, The Bloated Matriarch's trophy)")]},
  {"id":"B2","t":"Who asks for what","ctx":"The slot decides the mutant material (line and filter Creeper, nozzle and igniter Drudge, pump Leaker, shroud Platehide, chassis Behemoth). Keystones by theme: Can Opener and Fever Grip Armor; Flashpoint and Reaction Chamber Shield; Double Distill and Gatling Drum Balanced; Feeding Frenzy Health. Mutations by material: Creeper has Opportunist, Steady Aim, Deadeye; Drudge has Dregs, Primed, Pent-Up; Leaker has Toxic, Volatile, Spreading, Chilling; Platehide has Anvil, Marked, Backfire; Behemoth has Culling, Overkill, Fixated.","opts":[
    o("ok","As in the table","",True),
    o("some","Changes in the note")]},
  {"id":"B3","t":"Hellmouth's home","ctx":"Hellmouth is the one set with no home; it drops anywhere today. A set piece's recipe needs a home for its material and trophy. The Neon Strip and The Junk Bazaar are the two places that are home to no set.","opts":[
    o("neon","The Neon Strip","",True),
    o("bazaar","The Junk Bazaar"),
    o("any","No home: any place's material and any boss's trophy")]},
  {"id":"B4","t":"Depth gives more","ctx":"You chose that depth gives more of a material, not a better one. Proposed: from threat 30 every trophy, place material and mutant material that drops is two; from threat 40, three. A run from 20 to 35 brings 5 trophies; from 20 to 45, 11.","opts":[
    o("steps","Two from threat 30, three from 40","",True),
    o("ten","Smoother: one more for every ten levels from threat 20 (two from 20, three from 30, four from 40)"),
    o("none","No more than the extra levels already give")]},
  {"id":"B5","t":"Black Ichor","ctx":"It sets a greater roll into one affix (one each) and a keystone asks for one. Proposed: a boss drops one, one time in four; from threat 30 one time in two; from threat 40 every time. That is about one a run for a kit that kills the bosses at 25, 30 and 35.","opts":[
    o("one","About one a deep run, as proposed","A greater roll on every affix of five parts is fifteen of them.",True),
    o("rarer","Rarer: about one every three runs"),
    o("more","Commoner: every boss from threat 20 drops one")]}]})
S.append({"id":"C","title":"Places and the crew","chip":"Places",
 "intro":["Both were put off to the overhaul by your Balance Survey answers (A3 and B11)."],
 "qs":[
  {"id":"C1","t":"Which way to level the places","ctx":"Measured on six seeds, the 36 builds hold the same depth whatever the theme of their place (36.5 to 37.4), because each is flown where it was made for. The difference is for one kit taken elsewhere: by the game's own measure a Health place's mutants toughen 13.0% a level and the others 15.2% to 15.9%. Levelled upward, a kit that holds 37 at Sewer Delta holds about 31 there.","opts":[
    o("up","The Health places come up to the others (and the Armor places a little)","The other twelve places keep their numbers. Flown before it ships; the Health places' builds are looked at again.",True),
    o("down","The others come down to the Health places: kits hold about seven levels deeper everywhere but there"),
    o("middle","Meet in the middle"),
    o("leave","On reflection, leave the places: builds made for their place are already level")]},
  {"id":"C2","t":"The crew","ctx":"Proposed: each hour of a trip a cat brings 1 of the place's material and 3 mutant materials, never a trophy or Black Ichor. Three cats out for eight hours bring about a sixth of a finished build. The coats and the trait that were about parts and crates become about materials (the table is in the page). Cats hold up to threat 34 (24 today, where kits hold 30 to 40), and Brave gives +3.","opts":[
    o("all","All of it, as proposed","",True),
    o("hold","The materials and the coats, but cats still hold 24 at the top"),
    o("half","Half that rate of materials; the rest as proposed")]},
  {"id":"C3","t":"Anything else","text":True,"ctx":"Anything in the page you want changed, or that I read wrongly."}]})

S.append({"id":"D","title":"What the build and the lab turned up","chip":"Balance","label":"Flown",
 "intro":["Added late on 22 November. The balance work from the Follow-up Survey is in the code (not released) and flown. Three items you asked to see before they ship are here, with two things the build ran into."],
 "today":[
  "With a flash kill counting, on six seeds: Overkill +0.5, Volatile +0.5, Toxic (7 a tick, full-strength stacks) +0.4. They work on Flashpoint builds now (+0.4 to +0.7 there).",
  "Bandolier Thermite: 29.5 as it was. The best kit found holds 34.7 on six seeds: Lance for its exotic, Flashpoint in place of the Gatling Drum, Rad and Lard beside the Thermite, a Bloom lane on the nozzle and a Siphon pump.",
  "The Jelly Sieve is down to about a tenth of its strength in the code. Its final number is set last, against the next best build once everything else is in."],
 "qs":[
  {"id":"D1","t":"Feeding Frenzy","ctx":"As it was, the keystone held a level LESS than the plain Bloom nozzle it replaces (41.3 against 42.3 on its three builds, six seeds): Bloom gives cone x2, +220% within 280 px and -20% heat, and the keystone gave cone +80% and the streak. Reworked: it is a Bloom nozzle with the streak on top, and the streak holds 6 seconds without a kill (it was 2). That measures 45.1: +2.9 over the plain nozzle. You asked for about +2.5.","opts":[
    o("ship","Ship it as measured: +2.9","By the last measure Gatling Drum is +3.7 and Flashpoint +2.9, so it sits with them. A streak twice as big on top measured the same (+3.0).",True),
    o("less","Bring it to +2.5 with a shorter hold; one more flight")]},
  {"id":"D2","t":"Backfire","ctx":"The blast now lands what the gun fires in a set time, as full-strength stacks, on every mutant in the flame. On six seeds: 3 seconds' worth measures +0.2, 5 seconds' worth +0.3. At 3 seconds' worth it is 5% to 25% of the damage of the builds that vent; ten builds never vent and get nothing.","opts":[
    o("five","5 seconds' worth: +0.3, level with the others","",True),
    o("three","3 seconds' worth: +0.2"),
    o("eight","More: fly 8 seconds' worth")]},
  {"id":"D3","t":"Cracked Open","ctx":"Ten rules flown on the seven Thermite builds: a boss cracked open at Thermite's first touch; everything armored cracked at first touch, or after a quarter of its armor; a stun twice as long, half again as wide, twice as far along the chain; and mixes. None moves the builds by more than 0.4, which is inside what two seeds can tell. More damage does not get these builds past where they stop. The one build that wears it, Whole Hog Thermite, holds 37.7 with it and 37.8 with Lance. Lance's lead over the seven comes from two other builds (Hot Plate +3, Nutcracker +4).","opts":[
    o("leave","Leave Cracked Open as it is","Where it is worn it is level with Lance.",True),
    o("look","Keep looking: I bring a rule of another kind (reach, or fuel back) for a yes"),
    o("why","Leave it, and look at what stops the Thermite builds instead; I report")]},
  {"id":"D4","t":"Bandolier Thermite's new kit","ctx":"You asked for the best kit found to go in the Showroom. It is no longer a Gatling Drum build: Flashpoint, Lance, Thermite with Rad and Lard, Bloom on the nozzle, a Siphon pump. 34.7 against 29.5. With the Gatling Drum kept, nothing I tried beat 30.","opts":[
    o("put","Put it in the Showroom","",True),
    o("drum","Keep the Gatling Drum on it and leave it weak"),
    o("both","Put it in, and look at why a Gatling Drum with Thermite cannot get past 30")]},
  {"id":"D5","t":"Lane blueprints","ctx":"A truck starts knowing one lane for each slot. The other fourteen are learned today by scrapping a dropped part of that lane. With no drops there is no way to learn them. This was not in any survey; I missed it.","opts":[
    o("all","Every lane is known from the start: the materials are the gate now","",True),
    o("tier","A slot's second lane opens at threat 6 and its third at threat 12, the lines T2 and T3 already use"),
    o("favor","A lane's blueprint is bought with favor, like a set piece's")]},
  {"id":"D6","t":"A mutation is chosen","ctx":"You chose that each mutation asks for a mutant material. A roll cannot ask for the material of what it has not rolled yet, so I made it a choice: at Refine you pick Fixated and pay 9 Behemoth Tusks and the Chemicals. Until now a mutation was a roll among all sixteen.","opts":[
    o("choice","A choice, as built","",True),
    o("roll","A roll among the mutations of the material you pay (three or four each)")]}]})

a=src.index("var SECTIONS = ["); b=src.index("var KEY=")
src=src[:a]+"var SECTIONS = "+json.dumps(S,ensure_ascii=False,indent=1)+";\n\n"+src[b:]
src=src.replace('var KEY="mmm-issues0984-survey-v1", DOC="survey/issues0984", NAME="Issues survey";','var KEY="mmm-recipes0988-survey-v1", DOC="survey/recipes0988", NAME="Recipe survey";')
src=src.replace("<title>Issues Survey</title>","<title>Recipe Survey</title>")
src=src.replace('<div class="kicker">Malevolent Meat Master · after v0.9.83 · issues, suggestions and known problems</div>','<div class="kicker">Malevolent Meat Master · after v0.9.87 · the recipe table, before the loot overhaul is built</div>')
src=src.replace("<h1>What needs looking at</h1>","<h1>The recipe table</h1>")
i=src.index('<p class="lede">'); j=src.index("</p>",i)
src=src[:i]+'<p class="lede">You asked to read the recipe table before the build. It is a page in the project (recipe-table-v0988-loot-overhaul). These are the choices in it that are new, three things I need to put right first, and (added late on 22 November) what the lab and the build have turned up since. After your yes the overhaul is built as one release with the balance work.'+src[j:]
assert 'recipes0988' in src and 'issues0984' not in src
open('/home/claude/survey_recipes0988/index.html','w',encoding='utf-8').write(src)
qs=[q for s in S for q in s["qs"]]
print(len(S),"sections",len(qs),"questions",sum(1 for q in qs if not q.get("text")),"counted")
