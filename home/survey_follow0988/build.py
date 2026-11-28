import json
src=open('/home/claude/survey0984/index.html',encoding='utf-8').read()
N=json.load(open('/home/claude/survey_follow0988/numbers.json'))
def o(i,label,desc="",rec=False): return {"id":i,"label":label,"desc":desc,"rec":rec}
def f(t): return t.format(**N)
S=[]
S.append({"id":"A","title":"The 1 : 3 : 9 note","chip":"1 : 3 : 9","label":"Your note",
 "intro":["On A2 of the Loot Overhaul Survey you wrote the note below. I can read it more than one way, and each builds differently."],
 "today":[
  "\"The plan should be a ratio 1 rare boss drop, 3 uncommon drops which are specific to maps, 9 common drops which are specific to enemy types (health, armor, shield, etc.); a ration spread of 1:3:9\"",
  "Your other answers: a trophy for each of the 16 bosses, a material for each of the 16 places (from elites), a material for each of the 5 kinds of mutant, and one rare material."],
 "qs":[
  {"id":"A1","t":"What is 1 : 3 : 9?","opts":[
    o("both","Both: a recipe asks for them 1 : 3 : 9, and a run drops them at about 1 : 3 : 9","Then none of the three is the bottleneck: the hunt runs short of all three together.",True),
    o("recipe","What a recipe asks: for each boss trophy, 3 of a place's material and 9 of a mutant's"),
    o("drops","How often they drop: about 9 mutant materials for every 3 place materials and 1 trophy; a recipe asks whatever suits the part"),
    o("other","Something else (say in the note)")]},
  {"id":"A2","t":"\"Enemy types (health, armor, shield, etc.)\"","ctx":"You answered B2 with one material for each of the five kinds of mutant. The note reads as if the common drops go by what a mutant is made of.","opts":[
    o("kinds","The five kinds, as in B2: Creeper, Drudge, Leaker, Platehide, Behemoth","A Drudge is the health one, a Leaker the shield one, a Platehide the armor one.",True),
    o("pools","Three, by what a mutant is made of: a health material, a shield material, an armor material"),
    o("themed","By kind and by the place's theme: an Armor place's Platehide drops a different material from a Health place's (twenty)")]},
  {"id":"A3","t":"Which parts ask for all three?","ctx":"A full recipe would be, say, 1 trophy, 3 of the place's material and 9 of a mutant's, times an amount for the tier, with Sprinkles and commons as now.","opts":[
    o("top","T5 set pieces, keystones and boss marks ask for all three; T3 and T4 set pieces ask 3 : 9 with no trophy; lane parts ask only the mutant's","Nothing needs a trophy before a kit can beat the first boss.",True),
    o("all","Everything from T3 up asks for all three, lane parts included"),
    o("sets","Every set piece asks for all three, at any tier")]},
  {"id":"A4","t":"The rare material","ctx":"The note calls the boss drop the rare one. You also chose one rare material (B8) for greater rolls and keystones, from deep threat and bosses.","opts":[
    o("two","Two things: every boss drops its trophy, and now and then the rare material as well","",True),
    o("one","One thing: the trophy is the rare drop; there is no other rare material, and greater rolls and keystones ask for trophies")]}]})
S.append({"id":"B","title":"Trophies, keystones and marks","chip":"Trophies",
 "intro":["You chose a trophy for each boss, keystones built from trophies, and boss marks built now. Three things follow that were not asked."],
 "qs":[
  {"id":"B1","t":"Which trophies does a keystone ask for?","ctx":"Seven keystones, sixteen bosses, four themes.","opts":[
    o("theme","Each keystone belongs to a theme and takes trophies from any boss of that theme","Four bosses to choose from. Which keystone goes with which theme is in the recipe table.",True),
    o("two","Each keystone names two particular bosses"),
    o("any","Any trophies")]},
  {"id":"B2","t":"What a boss's mark does","ctx":"A mark is set into one part with that boss's trophy. Nothing was ever decided beyond \"each boss its own\".","opts":[
    o("theme","Four effects under sixteen names, by the boss's theme: the kit hits 10% harder against that theme's pool (armor, shields or health; a Balanced boss's mark is 4% against all three)","Simple to read, and a reason to hunt a theme.",True),
    o("each","Sixteen different small rules, one a boss; I propose them with the recipe table for a yes"),
    o("place","A mark is for its boss's place: the kit hits 10% harder there and nowhere else"),
    o("later","On reflection, marks come later, after the overhaul has shipped")]},
  {"id":"B3","t":"How many marks","opts":[
    o("part","One a part; the same boss's mark counts once","Up to four of a theme: +40% against one pool for a kit marked all one way.",True),
    o("one","One mark in the whole kit"),
    o("three","Three in the kit")]}]})
S.append({"id":"C","title":"What two of your answers change","chip":"Recipes",
 "intro":["Both go against how the game works today, so I want to be sure of the reading before the recipe table."],
 "qs":[
  {"id":"C1","t":"Building the next tier","ctx":"You chose that Refine can no longer raise a tier (C12). Today the hands improve MY BUILD in place by raising its parts through Refine, and a part keeps its quality, affixes, mutation and temper on the way.","opts":[
    o("carry","The old part goes into the new one: it is used up, and its quality, affixes, mutation, temper and mark carry over","Improving in place stays. The next tier's materials are the price.",True),
    o("fresh","A new part as it comes off the bench; the old one scraps for half"),
    o("undo","On reflection, Refine raises a tier, for what the next tier's recipe asks")]},
  {"id":"C2","t":"What a mutation asks for","ctx":"You chose a mutant material (C11). There are sixteen mutations, five kinds of mutant, and sixteen places.","opts":[
    o("kinds","One of the five mutant materials each, spread evenly; which is in the recipe table","",True),
    o("places","A place's material instead: sixteen mutations, sixteen places, one each","Every place then has a mutation only it gives."),
    o("both","Both: a mutant's material and a place's")]}]})
S.append({"id":"D","title":"Balance: the second look","chip":"Balance","label":"Flown again",
 "intro":["Even bosses and three landings a mutator are in the game's code now (not released). These are the items you said to look at again once they were."],
 "today":[
  f("{rules}"),
  f("{table}")],
 "qs":[
  {"id":"D1","t":"Bandolier Thermite","ctx":f("{bando}"),"opts":N["bando_opts"]},
  {"id":"D2","t":"Feeding Frenzy","ctx":f("{frenzy}"),"opts":N["frenzy_opts"]},
  {"id":"D3","t":"The Jelly Sieve","ctx":f("{jelly}"),"opts":N["jelly_opts"]},
  {"id":"D4","t":"Last Call's exotics: I had this wrong","ctx":"In the Balance Survey I said both Last Call builds' exotics add nothing, and named the Rad one as Dirty Bomb. Both were mistakes. Last Call Rad wears Radiation Sickness, which two other builds also wear; Last Call Fryer wears Fried Stiff, which three others wear. Neither adds meat when a run is called home at a set threat, which is what I measured. But they add 2.0 and 6.8 levels of depth to those two builds, and deeper runs are where the meat is. A rule that only pays in the horn's window would take that away from five other builds.","opts":[
    o("leave","Leave both exotics as they are","",True),
    o("dirty","Leave them, and rework Dirty Bomb (one build wears it, +0.1) into a Rad exotic that pays in the horn's window; I propose the rule"),
    o("still","Change them anyway, as answered")]},
  {"id":"D5","t":"Cracked Open","ctx":"You chose to raise it until it is level with Lance. Raising its number does nothing: at 200% (as now), 400%, 600% and 800% the seven Thermite builds hold 33.8, 33.7, 33.9 and 33.8. Lance holds 35.6 and Tempered 34.5 on the same builds.","opts":[
    o("rules","Try new rules for it in the lab and bring the best back for a yes","",True),
    o("leave","Leave it: one build wears it")]}]})
S.append({"id":"M","title":"The weak mutations, flown","chip":"Mutations","label":"Flown",
 "intro":["You chose to raise each weak mutation until it measures about half a level, flown before it ships. They are flown, under the new boss rules: each one alone on the 36 finished builds, against the same kit with no mutation. I picked the numbers on two seeds and then flew them on six. A six-seed measure is good to about 0.1 of a level either way."],
 "today":[
  "As they are (two seeds): Fixated +1.3, Spread +0.8, Marked +0.8, Dregs +0.8, Chilling +0.4. The other ten are between -0.1 and +0.1. Anvil at 12 stacks adds +0.6 beside Fixated. Dregs was on the weak list; under the new rules it is not weak, so it stays as it is.",
  "Raised, on six seeds: Opportunist +30% to +90%: +0.4. Overkill carried twice over to six times: +0.4. Toxic 4 stacks a tick to 20: +0.4. Deadeye 4 stacks to 20: +0.3. Pent-Up +20% a second up to +100%, to +100% a second up to +300%: +0.3. Volatile 10% (and 0.5% of a boss) to 30% (and 3%): +0.3. Steady Aim 12 stacks to 36: +0.3. Primed +60% to +180%: +0.3. Culling under 10% of health to 30%: +0.2.",
  "So nine of the ten now measure about a third of a level, and the flights cannot tell those nine apart. None is at half. On the two seeds I picked the numbers on they read up to +0.5; four more seeds brought them down. The tenth, Backfire, measures nothing, even at 120 stacks."],
 "qs":[
  {"id":"M1","t":"A third of a level, or half","ctx":"A third puts them level with Chilling. Half takes about half as much again on each number, and some get large: Primed past +250%, Toxic near 30 a tick. Four of them are already at half a level where they work at all: Toxic, Overkill and Volatile measure +0.4 to +0.6 on the builds without Flashpoint (see the last question here), and Opportunist needs something slowed: nothing on 22 builds, +1.0 on the other 14.","opts":[
    o("third","Ship these numbers: about a third of a level each, level with Chilling","",True),
    o("half","Raise each about half as much again, fly it on six seeds, and ship what then measures half a level")]},
  {"id":"M2","t":"Culling","ctx":"A burning mutant under 10% of its health dies at once. It acts on the health pool alone, so it is worth most where mutants are mostly health and least where they are mostly armor. At 30% it measures +0.2 on six seeds. At 40% it measured +0.4 on two, so probably nearer +0.3.","opts":[
    o("30","30%","\"Under 40% of its health\" reads as broken at a Health place.",True),
    o("40","40%"),
    o("10","Leave it at 10%")]},
  {"id":"M3","t":"Backfire","ctx":"Letting go of the trigger at 70% heat or hotter blasts 12 stacks onto every mutant in the flame. At 36 and at 120 it measures nothing (two seeds). It goes off once each time the gun vents at the most, ten of the 36 builds never run hot enough to vent, and at 120 its stacks did about 1% of a run's damage.","opts":[
    o("flow","The blast lands what the gun fires in a set time (2 to 3 seconds' worth by my estimate), so it grows with the kit; I fly it to about the others' level and report before it ships","",True),
    o("flat","A flat number, as big as it has to be"),
    o("later","Leave it weak for now; it goes on the rework list")]},
  {"id":"M4","t":"How strong a landed stack is","ctx":"The stacks Toxic and Backfire land are bare: the fuel's own damage with none of the kit's bonuses. That is why Toxic needs 20 a tick on a finished kit. By the arithmetic (not flown) the same 20 is worth more on a half-built kit than on a finished one. With stacks as strong as the ones you fire, Toxic at 6 a tick measures +0.3 on six seeds; bare at 20 it measures +0.4.","opts":[
    o("full","As strong as fired stacks: Toxic at about 7 a tick","The number then means the same on any kit.",True),
    o("bare","Bare stacks: Toxic at 20 a tick")]},
  {"id":"M5","t":"Flashpoint and seven mutations","ctx":"With Flashpoint the whole burn lands at once and nothing is left burning. A mutant killed that way has no fuel on it, and nothing near it is burning. So Opportunist, Culling, Toxic, Volatile and Overkill do nothing at all on nine of the lab's thirteen Flashpoint builds: exactly the same flight with and without, on all six seeds. Spread does nothing on ten of them and Chilling on seven (two seeds). The game says so nowhere. I found it in these flights.","opts":[
    o("kill","A kill is a kill: Toxic, Volatile and Overkill work on a flash kill too, flown before it ships. Spread, Chilling, Opportunist and Culling need something burning, and say so on the mutation and on Flashpoint","Toxic's text already says \"kills\", not \"burning kills\".",True),
    o("say","Change nothing; say on all seven and on Flashpoint that they do not work together"),
    o("all","All seven work with Flashpoint; I propose how for the four that need something burning")]}]})
S.append({"id":"E","title":"Next","chip":"Next",
 "intro":["What happens after this page."],
 "qs":[
  {"id":"E1","t":"The recipe table","ctx":"You asked to see it before the build (G6). It would list every part's recipe, each material and where it drops, the mutations' and marks' materials, and what a finished build costs in runs by my estimate.","opts":[
    o("doc","A page in the project to read, with a short survey for anything you want changed","",True),
    o("go","Draw it up, build from it, and show it with the careers' hours before release")]},
  {"id":"E2","t":"The balance release","ctx":"One release, as you chose: even bosses, the mutator cap, the weak mutations raised to about half a level, Anvil at 12, Cracked Open raised to Lance, the chef waiting for the smoker, and what you pick in D. Then the score fitted again.","opts":[
    o("first","Ship it before the loot overhaul is built","",True),
    o("with","Hold it and ship it with the overhaul")]},
  {"id":"E3","t":"Anything else","text":True,"ctx":"Anything these questions missed, or a note I read wrongly."}]})

a=src.index("var SECTIONS = ["); b=src.index("var KEY=")
src=src[:a]+"var SECTIONS = "+json.dumps(S,ensure_ascii=False,indent=1)+";\n\n"+src[b:]
src=src.replace('var KEY="mmm-issues0984-survey-v1", DOC="survey/issues0984", NAME="Issues survey";','var KEY="mmm-follow0988-survey-v1", DOC="survey/follow0988", NAME="Follow-up survey";')
src=src.replace("<title>Issues Survey</title>","<title>Follow-up Survey</title>")
src=src.replace('<div class="kicker">Malevolent Meat Master · after v0.9.83 · issues, suggestions and known problems</div>','<div class="kicker">Malevolent Meat Master · after v0.9.87 · following up both surveys</div>')
src=src.replace("<h1>What needs looking at</h1>","<h1>Before I build either</h1>")
i=src.index('<p class="lede">'); j=src.index("</p>",i)
src=src[:i]+'<p class="lede">Your answers to the Balance Survey and the Loot Overhaul Survey are recorded in the project (design-decisions-v0987-balance-and-loot-surveys). A few of them need one more answer before I build: the 1 : 3 : 9 note, what follows from sixteen trophies and boss marks, two recipe choices, the balance items you said to look at again, and the weak mutations now that they are flown (added 22 November).'+src[j:]
assert 'follow0988' in src and 'issues0984' not in src
open('/home/claude/survey_follow0988/index.html','w',encoding='utf-8').write(src)
qs=[q for s in S for q in s["qs"]]
print(len(S),"sections",len(qs),"questions",sum(1 for q in qs if not q.get("text")),"counted")
