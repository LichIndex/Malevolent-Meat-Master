import json
src=open('/home/claude/survey0984/index.html',encoding='utf-8').read()
N=json.load(open('/home/claude/survey_balance0987/numbers.json'))      # the lab's figures, filled in by fill.py
def o(i,label,desc="",rec=False): return {"id":i,"label":label,"desc":desc,"rec":rec}
def f(t): return t.format(**N)
S=[]
S.append({"id":"A","title":"Bosses decide it","chip":"Bosses","label":"What the lab found",
 "intro":["Balance is back on the table (G3 of the Issues Survey), so I measured all ten items on finished, fully mutated kits. Every measurement ran into the same thing first, and it is not one of the ten."],
 "today":[
  "Where a finished kit stops is a boss. The four weakest builds in the score's flights all died to the first boss they met, at threat 25, and killed none.",
  "A boss is one of the place's mutants grown huge, and its size follows that mutant. Drawn as a Behemoth it starts with 21 times the pools it has drawn as a Creeper. Growth then works on each pool at the place's own rate, so at an Armor place at threat 25 a Behemoth boss is about 157 times a Creeper boss.",
  f("Flown: {boss25}"),
  f("All four weakest builds live at Armor places. On six seeds: {six}"),
  f("With the lab's knob for even bosses (a boss the same size whatever it is drawn as: the middle of the place's mutants): {even}"),
  "Because the walls are that uneven, a change in damage shows only when it carries a kit over one. Feeding Frenzy with a streak that never drains (stacks +250% all run) moved its three builds by nothing.",
  "Armored Season adds 6 points to armor's growth every time it lands. At an Armor place at threat 30 that is armor x4 after one landing, x15 after two, x52 after three. A mutator lands every level from 22, so by threat 40 it has landed about four times."],
 "qs":[
  {"id":"A1","t":"A boss's size","ctx":"Flown, even bosses come out a little easier than today's on average: the 36 builds hold 38.1 against 36.9.","opts":[
    o("even","The same whatever mutant it is drawn as: the middle of that place's mutants","Then everything below can be measured, and a run's depth stops being the draw.",True),
    o("big","The same whatever it is drawn as, and sized like today's bigger ones"),
    o("now","As now: the draw is part of the game")]},
  {"id":"A2","t":"Mutators landing again and again","ctx":"A4 of the Issues Survey, left blank then. This is what it costs.","opts":[
    o("three","Each mutator lands at most three times a run","Depth still gets harder with every level; it stops getting harder faster after the fifteenth mutator.",True),
    o("armor","Only Armored Season changes: 6 points the first time, 2 after"),
    o("now","As now")]},
  {"id":"A3","t":"Places are not equally hard","ctx":"Mutants' pools grow 13.9% a level on average at Health places, 16.4% at Armor, 17.0% at Balanced, 17.2% at Shield. By threat 40 a Health place's mutants are about a third as tough as a Balanced place's. 184 of your 217 logged runs were at Sewer Delta, a Health place.","opts":[
    o("loot","Level them when the loot overhaul lands, so the reason to go somewhere is what it drops","Levelling now would only make your farm harder.",True),
    o("now","Level them now"),
    o("leave","Leave it: easy places and hard places are fine")]},
  {"id":"A4","t":"Then what","opts":[
    o("refly","With bosses even, fly all 36 builds again and decide the items in B from that","Several of them may not be problems at all.",True),
    o("both","Change bosses and the items you pick in B together, flown before and after")]}]})
S.append({"id":"B","title":"The ten items","chip":"The ten",
 "intro":["What each measures at today, with bosses as they are. My pick on most is to wait for even bosses and look again; where a change is safe either way I say so."],
 "qs":[
  {"id":"B1","t":"Bandolier Thermite","ctx":f("{bando}"),"opts":[
    o("wait","Look again after bosses are even","It dies to a boss, not to its set.",True),
    o("mix","Add Molotov Mix 30% to its four-piece bonus now"),
    o("both","Both")]},
  {"id":"B2","t":"Last Call Rad","ctx":f("{lastcall}"),"opts":[
    o("leave","Leave the set: it trades depth for meat, and the meat is there","",True),
    o("meat","More meat still"),
    o("depth","More depth, less meat")]},
  {"id":"B3","t":"Last Call's exotics","ctx":f("{lcexo}"),"opts":[
    o("horn","Give both a rule that pays inside the horn's window; I propose the rules for a yes","",True),
    o("swap","Move both builds to exotics that work, and leave these two weak"),
    o("leave","Leave them")]},
  {"id":"B4","t":"The mutations worth little on finished builds","ctx":f("{mutx}"),"opts":[
    o("half","After bosses are even, raise each weak one until it measures about half a level, flown before it ships","",True),
    o("x3","Triple the ones the table shows responding, now"),
    o("leave","Leave them: a mutation is flavour")]},
  {"id":"B5","t":"Anvil","ctx":f("{anvil}"),"opts":[
    o("x3","12 stacks, not 4","",True),
    o("leave","Leave it")]},
  {"id":"B6","t":"Cracked Open","ctx":f("{cracked}"),"opts":[
    o("raise","Raise it until it is level with Lance on the lab's Thermite builds; I report the number","",True),
    o("rule","A new rule from the unused mechanics; I propose it for a yes"),
    o("leave","Leave it: one build uses it")]},
  {"id":"B7","t":"The Saddle Tank builds","ctx":f("{saddle}"),"opts":[
    o("leave","Leave them all on the Saddle","On a Carousel Oven Mitts Rad would be the strongest build in the game by five levels.",True),
    o("move","Move the two Oven Mitts builds to a Rack"),
    o("carousel","Move them to a Carousel")]},
  {"id":"B8","t":"The pool of 60 Showroom builds","ctx":"36 today. Growing it means a search: thousands of flights, and every balance change moves the answer.","opts":[
    o("after","After the loot overhaul, when a build's recipe is known","",True),
    o("soon","After the balance changes, before the overhaul"),
    o("drop","Drop it: 36 is enough")]},
  {"id":"B9","t":"The tier walls","ctx":f("{tiers}"),"opts":[
    o("leave","Leave the lines: the first boss is where sets, keystones and exotics start to matter","",True),
    o("t5","T5 unlocks at 21, with Infested, so the first boss opens both"),
    o("boss25","The first boss comes at 25, not 20")]},
  {"id":"B10","t":"Stack tick multipliers, and the Spreading audit","ctx":f("{stacks}"),"opts":[
    o("close","Close both: nothing to fix","",True),
    o("mult","Add multipliers to a stack's tick anyway")]},
  {"id":"B11","t":"The crew's numbers","ctx":"Three cats, trips of 15 minutes to 8 hours, a cat holds threat 4 + 2 a level of Crew Training (24 at the top) while your kits now hold 30 to 40. Traits: Brave +2 levels, Glutton +50% meat for 1 level, Sprinter +50% kills on short trips, Nightcat +34% on long ones, three that hold 3 more on one theme. Four of the twelve coats and one trait are about parts and crates, which the loot overhaul removes.","opts":[
    o("loot","Settle them in the loot overhaul, where what a cat brings is decided anyway","",True),
    o("now","Now: Brave to +3 and a cat's hold to 3 a level"),
    o("leave","Leave them")]},
  {"id":"B12","t":"The twelve unused mechanics","ctx":"All-rounder, Kill refill, Hit vent, Burning Man, Running hot, Leftovers, Cocktail, Molotov Mix (two of them), Rack regen, One-fuel focus, Hit burst. They work and nothing gives them.","opts":[
    o("keep","Keep them for the reworks above (Molotov Mix for Bandolier, one for Cracked Open); the rest stay unused","",True),
    o("delete","Delete the ones not used after this balance pass"),
    o("homes","Find every one a home; I propose them for a yes")]}]})
S.append({"id":"C","title":"Found on the way","chip":"Also",
 "intro":["Four things that are not on the list of ten."],
 "qs":[
  {"id":"C1","t":"Feeding Frenzy","ctx":f("{frenzy}"),"opts":[
    o("wait","Look again after bosses are even","A streak that never drained changed nothing, so the keystone may be fine and the wall the problem.",True),
    o("hold","The streak holds 6 seconds before it drains, now"),
    o("leave","Leave it")]},
  {"id":"C2","t":"The meat pile","ctx":"From the last report: the pots sauce about 29,800 cuts an hour and the smoker smokes about 4,800, so the pile only grows; raw meat waiting over an hour goes down the hatch at 5% of its worth, which was 87% of the meat.","opts":[
    o("chef","The chef stops saucing while the pile is more than the smoker can get through in an hour","Nothing piles up and nothing is thrown away sauced.",True),
    o("run","The smoker keeps loading itself during a run"),
    o("sell","Sell sauced meat wholesale past a pile size, at a discount"),
    o("big","A bigger smoker: more levels"),
    o("leave","Leave it")]},
  {"id":"C3","t":"The Jelly Sieve","ctx":f("{jelly}"),"opts":[
    o("wait","Look again after bosses are even, with the rest","",True),
    o("leave","Leave it: one exotic may be the best by a mile"),
    o("level","Bring it down to the next best")]},
  {"id":"C4","t":"The score after this","ctx":f("{score}"),"opts":[
    o("refit","Fit it again after every balance release, on six seeds","About two and a half hours of flying each time.",True),
    o("two","Two seeds is enough")]}]})
S.append({"id":"D","title":"Order","chip":"Order",
 "intro":["How it ships."],
 "qs":[
  {"id":"D1","t":"Releases","opts":[
    o("two","Bosses and mutators first as their own release, flown before and after; then the items, after the second look","",True),
    o("one","One balance release with everything you pick here")]},
  {"id":"D2","t":"What did I miss?","text":True,"ctx":"Anything that feels off in play that these numbers do not show."}]})

a=src.index("var SECTIONS = ["); b=src.index("var KEY=")
src=src[:a]+"var SECTIONS = "+json.dumps(S,ensure_ascii=False,indent=1)+";\n\n"+src[b:]
src=src.replace('var KEY="mmm-issues0984-survey-v1", DOC="survey/issues0984", NAME="Issues survey";','var KEY="mmm-balance0987-survey-v1", DOC="survey/balance0987", NAME="Balance survey";')
src=src.replace("<title>Issues Survey</title>","<title>Balance Survey</title>")
src=src.replace('<div class="kicker">Malevolent Meat Master · after v0.9.83 · issues, suggestions and known problems</div>','<div class="kicker">Malevolent Meat Master · at v0.9.87 · balance: the ten items, measured</div>')
src=src.replace("<h1>What needs looking at</h1>","<h1>Balance, measured first</h1>")
i=src.index('<p class="lede">'); j=src.index("</p>",i)
src=src[:i]+'<p class="lede">The ten balance items from the Issues Survey, each measured in the lab on finished kits before anything is changed. The measuring turned up something bigger than any of them: how uneven the bosses are. Nothing here is applied until you answer. The full tables are in the project (balance-report-v0987).'+src[j:]
assert 'balance0987' in src and 'issues0984' not in src
open('/home/claude/survey_balance0987/index.html','w',encoding='utf-8').write(src)
qs=[q for s in S for q in s["qs"]]
print(len(S),"sections",len(qs),"questions",sum(1 for q in qs if not q.get("text")),"counted")
