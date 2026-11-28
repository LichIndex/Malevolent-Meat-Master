import json,re
src=open('/home/claude/survey0980/index.html',encoding='utf-8').read()
def o(i,label,desc="",rec=False): return {"id":i,"label":label,"desc":desc,"rec":rec}
ALL=[o("all","Do all of them","",True),o("some","Do them, except what I name in the note")]
S=[]
S.append({"id":"A","title":"Freezes and loot bursts","chip":"Freezes","label":"What the log and a test show",
 "intro":["Found in the v0.9.83 session (3 h 20 m, runs 196 to 217). This is the most urgent thing on the page."],
 "today":[
  "Five elite kills dropped 2,500 to 3,000 parts each, and the game froze for 34 to 61 seconds each time. Twelve single moments made 16,491 of the session's 28,137 dropped parts. Run 204 brought home 5,210 parts from 149 kills.",
  "Why so many parts: past threat 21 a run gains one mutator for every threat level, picked from five. Elite Pack triples what an elite's loot counts for every time it lands, with no limit. The 8-Ball now starts runs at threat 30 to 39 and reaches 38 to 47, so several packs stack.",
  "Why it freezes: for each dropped part the game asks whether a build on the 8-Ball's list wants it. In a test that took 54 ms a part with six builds on the list and 1,000 parts in the stash, and under 1 ms with either alone. 2,500 parts at that speed is about a minute.",
  "Why the logs under-counted it: the engine never reports a frame longer than about 150 ms (a 900 ms stall read as 149 ms in a test). Every \"140 ms hitch\" in your logs was at least that long. The 9-hour v0.9.81 session logged 523 of them.",
  "The other four mutators stack the same way. Five Heat Waves leave the gun cooling at 17% of its speed. One elite in the log had 5.46 billion hit points while most in that run had 0.5 to 17 million."],
 "qs":[
  {"id":"A1","t":"Fixes that need no decision","ctx":"The keep-or-scrap check made fast, so a drop costs the same however full the stash is. Hitches timed by the wall clock, with any frame over a second logged as a freeze. A hard limit on the work one frame may do for drops, so nothing can freeze the game again whatever the numbers do.","opts":ALL},
  {"id":"A2","t":"How many parts may one kill drop?","ctx":"Whatever is over the limit would be paid as materials and Sprinkles at scrap value, so the kill is worth the same.","opts":[
    o("6","Up to 6 parts","",True),o("12","Up to 12 parts"),o("3","Up to 3 parts","Closest to the drops survey's \"fewer parts, each worth a look\"."),o("none","No limit on parts: only make it fast")]},
  {"id":"A3","t":"Elite Pack landing more than once","ctx":"Today each pack multiplies by 3: two packs pay 9 times the loot, five pay 243 times. Elites themselves are held to 40% of a wave, so all of the extra is loot.","opts":[
    o("add","Each pack adds: 3 times, then 5, 7, 9","Loot at depth still grows, in a line instead of a curve.",True),
    o("cap","Keep multiplying, but only the first three packs count (27 times at most)"),
    o("once","A mutator lands once a run: a second Elite Pack does nothing"),
    o("leave","Leave it: runaway loot at depth is the reward")]},
  {"id":"A4","t":"The other four mutators stacking","ctx":"Heat Wave (the gun cools 30% slower), Swarm (half again as many mutants, each with 30% less health), Armored Season (armor grows 6% faster a level) and Static Front. This is difficulty, not loot, and balance is parked.","opts":[
    o("report","Leave them for now; fly it in the lab and report what stacking costs at threat 30, 40 and 50","",True),
    o("cap3","Limit every mutator to three landings a run now"),
    o("leave","Leave them for good: the deep end should turn brutal")]},
  {"id":"A5","t":"Sprinkles at depth","ctx":"The bank went from 3.1 million to 22.6 million in 2 hours 24 minutes of that session, with MY BUILD already at the top and nothing left to buy.","opts":[
    o("slow","Too fast: take the Elite Pack change and look again after","",True),
    o("fine","Fine as it is"),
    o("sink","Keep the pace and add things to spend it on at the top")]}]})
S.append({"id":"B","title":"The hands and MY BUILD","chip":"The hands","label":"What the logs show",
 "intro":["v0.9.81's one build, improved in place. It worked, and it has faults. The faults are mine."],
 "today":[
  "It worked: your Can Opener Jelly Sieve build went from mixed T3 and T4 parts to all Malevolent T5 +10 in about 4.5 hours (runs 117 to 180), on the same parts.",
  "MY BUILD: NONE is forgotten when the game restarts. You set it at 03:27 and restarted at 03:36, and New Kitchen was MY BUILD again.",
  "The hands change the kit during a run: they dress it whenever a cat is sent out. At 03:38, about a minute and a half into run 196, they put the New Kitchen build over your finished kit, a Tuned Pipette Line included. You abandoned the next run, set NONE again and put your saved loadout back.",
  "The hands swap in a weaker part. On the new truck they replaced a T4 Mutated Hydrant Trunk with a T1 Scavenged Pipette Line because it was the build's set piece. Peak DPS fell from 1,613 to 450 and stayed there for the last 40 runs of that night.",
  "The hands never raise an exotic's quality: the code leaves exotics out. The Jelly Sieve sat at Scavenged for 9 hours; you took it to Malevolent +10 by hand in 7 seconds.",
  "With nothing left that it can raise, the 8-Ball keeps saying \"Sprinkles and materials to raise it\" and keeps farming: 15 runs with 2 to 3.7 million Sprinkles banked.",
  "With every worn piece at +10 the 8-Ball still re-forged spare copies of the same pieces after runs (a Tuned Meltdown Housing at 02:19, a Hazmat and a Coolant Pump at 02:28)."],
 "qs":[
  {"id":"B1","t":"Fixes that need no decision","ctx":"MY BUILD: NONE is kept. The kit is never changed while a run is on. Exotics are raised like any other part. The 8-Ball names what is missing, or says the build is done. Spare copies of a piece already at the top are left alone.","opts":ALL},
  {"id":"B2","t":"When may the hands put MY BUILD's piece on over what you wear?","ctx":"This only happens on IMPROVE AND SWAP.","opts":[
    o("match","Only when it is at least as good, or the hands can pay to raise it to match there and then, and do","As good means tier, half-step, quality and temper. A T1 set piece waits in the stash until then.",True),
    o("empty","Only into an empty slot, or over another copy of the same piece"),
    o("always","Always, as now: the build's piece goes on and is raised over the next runs")]},
  {"id":"B3","t":"Marking a build as MY BUILD","ctx":"On IMPROVE AND SWAP the kit changes the moment you mark it.","opts":[
    o("ask","Show what would change and ask first","",True),
    o("now","At once, as now, with UNDO")]},
  {"id":"B4","t":"When MY BUILD is finished","ctx":"Every piece on and everything at the top.","opts":[
    o("income","Say so once on the FIGHT button, then farm wherever pays best","",True),
    o("list","Say so once, then work the other builds on the list in turn"),
    o("stop","Say so and stop the 8-Ball")]},
  {"id":"B5","t":"The other builds on the list","ctx":"The survey made them a wish list: pieces kept, never put on. With no build marked, the 8-Ball works every build in turn and crafts, re-forges and tempers for each. In the last session it finished two that way (Grease Monkey Heat Sink and Potluck Fried Stiff).","opts":[
    o("finish","With no build marked, finish each build in turn, as now","It is how you used it in the last session.",True),
    o("wish","A wish list always: keep pieces, spend nothing on them"),
    o("each","A switch on each build: FINISH IT or KEEP PIECES")]},
  {"id":"B6","t":"You set MY BUILD: NONE twice. What were you trying to make the game do?","text":True,"ctx":"So the fix matches what you wanted and not my guess."}]})
S.append({"id":"C","title":"The 8-Ball and its runs","chip":"8-Ball","label":"What the logs show",
 "intro":["Rules that work against each other."],
 "today":[
  "A feast is cooked before every 8-Ball run. It costs 50 times the best threat to the power 1.5 in Sprinkles: about 3,900 at best threat 19, when a run was bringing in about 3,700. While the 8-Ball said it was saving 7,000 for a still plot and that \"the hands spend nothing meanwhile\", the bank fell from 6,896 to 5,027 over four runs.",
  "A run cannot start deeper than the best threat this truck has reached at that place. At three places this truck had barely been to (best threat 0, 0 and 7) the run started at threat 0, whatever the kit holds elsewhere: those three runs took 18 to 23 minutes each.",
  "A kit the Shoggoth has not flown at a place it knows starts from the kit sheet's estimate. The sheet says your kit holds about threat 21.6; it reaches 45.",
  "With no build marked, builds still get \"better rolls\" runs. The One Build survey settled that rolls are bought, not farmed, for MY BUILD. New Kitchen's \"parts with the rolls it asks for\" read 0 of 5 on each of its five visits to the Food Court.",
  "A pig with no armor that is called home at 5 HP can still die in the 30 seconds the truck takes (open since v0.9.77). It is rare now: 3 deaths in about 210 runs over the last four sessions."],
 "qs":[
  {"id":"C1","t":"A feast while Sprinkles are short","opts":[
    o("both","Skip it while a goal is saving Sprinkles, and whenever it costs more than the last run earned","",True),
    o("saving","Skip it only while a goal is saving Sprinkles"),
    o("cost","Skip it only when it costs more than the last run earned"),
    o("now","As now: every run")]},
  {"id":"C2","t":"The first run at a place the truck hardly knows","ctx":"Today it starts no deeper than the truck's best there, so from 0 at a new place.","opts":[
    o("marks","Start 10 under the lowest threat this kit has lasted to anywhere else","Your kit lasted to 34 at the Sewer Delta, so a first visit elsewhere would start at 24.",True),
    o("six","Start 6 under, the same as at a place it knows","Faster, and riskier where a place is harder."),
    o("now","As now: from 0, safe and slow")]},
  {"id":"C3","t":"\"Better rolls\" runs for the other builds","opts":[
    o("buy","Rolls are bought, never farmed, for every build","As the survey settled for MY BUILD.",True),
    o("now","As now")]},
  {"id":"C4","t":"The hurt call","opts":[
    o("leave","Leave it: it is rare","",True),
    o("work","Work on it: call the truck sooner for a pig with no armor")]}]})
S.append({"id":"D","title":"Loot, the stash and materials","chip":"Loot","label":"What the logs show",
 "intro":["Where what a run brings home goes."],
 "today":[
  "The stash sat at 1,000 parts, the 8-Ball's limit. In the 9-hour v0.9.81 session 9,493 parts dropped: the loot filter scrapped 4,533, and the stash-full rule scrapped 5,382 more. In the v0.9.83 session the stash-full rule scrapped 10,924.",
  "After every run the 8-Ball locks parts for the builds on its list and lets others go (\"6 new parts for the orders\", \"let go of 3\"). Most of what it keeps is trimmed later.",
  "The game's own note says the Smokehouse gets slower past 500 parts.",
  "Scrap, Bits and Chemicals are capped at 4,950 each (the Storage Shed at its top level) and sat there all session. One run hauls about 2,800 Scrap, 9,300 Bits and 2,300 Chemicals.",
  "The smoker cooks 680 cuts a load. A run in the v0.9.81 session hauled about 1,700 cuts (the middle run), and in the v0.9.83 session, with the loot bursts, about 18,000. Sauced meat waiting for the smoker grew from 149,547 cuts to 249,275 in a day and a half.",
  "Almost nothing that drops is ever worn. That is the drops build from the One Build survey, still to come."],
 "qs":[
  {"id":"D1","t":"What the 8-Ball keeps for a build that is not MY BUILD","opts":[
    o("best","The best copy of each piece the build names, and nothing else","",True),
    o("now","As now: anything the build could use"),
    o("none","Nothing: I keep what I want with the loot filter")]},
  {"id":"D2","t":"Materials at the cap","ctx":"The drops survey chose fewer parts and more materials, which would overflow the cap further.","opts":[
    o("drops","Settle it in the drops build","",True),
    o("raise","Raise the cap now (more Shed levels)"),
    o("cash","Past the cap, pay Sprinkles now"),
    o("leave","Leave the cap as it is")]},
  {"id":"D3","t":"The meat pile","opts":[
    o("report","Look into it and report: what the pile is worth, whether it can ever sell, and what the smoker costs you at depth","",True),
    o("smoker","Add smoker levels so depth pays more"),
    o("leave","Leave it")]}]})
S.append({"id":"E","title":"Numbers that do not match the fight","chip":"The score","label":"What the logs show",
 "intro":["The kit sheet's figures, and everything that leans on them."],
 "today":[
  "The sheet says peak DPS 12,693. The run summary says the same kit killed 1,758,826 hit points a second.",
  "The sheet says the kit holds about threat 21.6. Runs with it ended between 38 and 47.",
  "Those figures set a new kit's first 8-Ball start, COMFORT starts and the career log.",
  "The One Build survey chose one score, \"holds threat N\", fitted to lab runs. It is not built. The lab has never flown a kit with a mutation on every slot, which is how you play, and nothing since v0.9.76 has been flown in the lab at all."],
 "qs":[
  {"id":"E1","t":"The score","opts":[
    o("next","Build it straight after the fixes and before drops, as the survey ordered","",True),
    o("drops","Drops first, the score after")]},
  {"id":"E2","t":"Flying fully mutated kits in the lab","opts":[
    o("with","Do it as the first step of the score build","",True),
    o("now","Do it now, before anything else"),
    o("logs","Skip it: fit the score to my logs","Your logs hold several hundred real runs with the kit worn and the threat reached.")]}]})
S.append({"id":"F","title":"The new fire","chip":"Fire","label":"What I could measure",
 "intro":["v0.9.82 and v0.9.83 changed how the fire is drawn. I tuned all of it on still pictures and could not measure the cost on a real graphics card. These need your eyes, so only the last one has a recommendation."],
 "today":[
  "Runs averaged 131 frames a second in the v0.9.83 session against 143 in the v0.9.81 one. The runs were also deeper and busier, so the fire's share of that is unknown.",
  "Five of the 22 runs had a ten-second stretch under 60 frames a second (the lowest 35); none of the 110 runs in the v0.9.81 session did. Four of those five had no loot burst in them, so the bursts do not explain it."],
 "qs":[
  {"id":"F1","t":"Detail that rides the flow (v0.9.82)","ctx":"The wisps and veins travel with the fire where they used to scroll past in place.","opts":[
    o("good","Looks right"),o("busy","Too busy"),o("pulse","It crawls or pulses about once a second"),o("cant","Could not tell the difference")]},
  {"id":"F2","t":"The flame shaded as rolls (v0.9.82)","opts":[
    o("good","Looks right"),o("stripes","Too stripy"),o("less","Less of it"),o("cant","Could not tell the difference")]},
  {"id":"F3","t":"The wider pool of light on the ground (v0.9.83)","many":True,"opts":[
    o("good","Looks right"),o("bright","Too bright"),o("dim","Could be brighter"),o("grain","I can see a grain in it"),o("cant","Did not notice it")]},
  {"id":"F4","t":"Shadows behind mutants at the fire's edge (v0.9.83)","opts":[
    o("like","Saw them, and they look right"),o("wrong","Saw them, and they look wrong"),o("never","Never noticed one")]},
  {"id":"F5","t":"Embers riding the fire's air (v0.9.83)","opts":[
    o("good","Looks right"),o("much","Distracting"),o("never","Did not notice")]},
  {"id":"F6","t":"Frame rate since v0.9.82","opts":[
    o("same","Feels the same"),o("worse","Noticeably worse"),o("stutter","New stutters, apart from the loot freezes")]},
  {"id":"F7","t":"HALF AIR GRID (the new setting)","opts":[
    o("untried","Have not tried it"),o("fine","Tried it: looks fine and runs faster"),o("thin","Tried it: the flame is too thin"),o("same","Tried it: no faster")]},
  {"id":"F8","t":"What next for the fire","opts":[
    o("leave","Leave the fire alone until the game fixes are in","",True),
    o("cascades","Radiance cascades proper: full-resolution light and shadow"),
    o("half","Find why the half grid narrows the flame, so it can be the default"),
    o("books","Baked flipbooks for blasts and for LIVE LOW")]}]})
S.append({"id":"G","title":"Left undone by earlier builds","chip":"Undone",
 "intro":["Everything I found promised, parked or half-done in the build notes back to v0.9.67. Most of it was parked on purpose. Tick what should come back onto the list."],
 "qs":[
  {"id":"G1","t":"Cheap cleanups","many":True,"opts":[
    o("guide","The guide says Elite Pack means three times as many elites. Elites are held to 40% of a wave and the rest is paid as loot. It also does not say that mutators repeat","",True),
    o("dead","Shards and Mutagen still print in the log's money line. Both went away in v0.9.26","",True),
    o("sauce","\"Sauce ready\" notes: 118 in the last session, one about every 100 seconds"),
    o("window","In a bigger window the yard and the map do not show more, the sky above the backdrop is one flat colour, and the Showroom shows a wider ad instead of more ads")]},
  {"id":"G2","t":"Open reports","many":True,"opts":[
    o("keystone","A player's report that keep-all-keystones scrapped some: never reproduced, and it waits on his full log"),
    o("rep","Whether an order could have gone for reputation sooner (in the v0.9.77 log it sat at 4 of 5 parts for 38 runs first)"),
    o("death","The nature of death: question B5 of the gameplay audit, never answered"),
    o("none","None of these","",True)]},
  {"id":"G3","t":"Parked balance work","many":True,"ctx":"You parked balance on 15 November.","opts":[
    o("weak","Bandolier Thermite is the weakest Showroom build (it held 25.0 in v0.9.70)"),
    o("lastcall","Last Call Rad and its exotic: measured weak in v0.9.67 and not fixed"),
    o("clauses","Six mutations are worth nothing on finished builds: Pent-Up, Backfire, Primed, Steady Aim, Culling, Deadeye"),
    o("cracked","The Cracked Open exotic is 1 to 1.5 threat short of the best Thermite exotics"),
    o("saddle","Five Showroom builds are held back by the Saddle Tank (one mount means no fuel reactions)"),
    o("pool","The Showroom has 36 builds; 60 were planned"),
    o("walls","The walls before T5: a plain T3 kit cannot reach T4's line from a cold start"),
    o("ticks","Stack tick multipliers, and the audit of Spreading and gear stacks"),
    o("crew","The crew's traits and Crew Training numbers were first guesses (v0.9.29) and have had no lab round of their own"),
    o("unused","Twelve mechanics kept in the code and marked unused"),
    o("none","None: balance stays parked","",True)]},
  {"id":"G4","t":"Parked art","many":True,"opts":[
    o("rig","The rig and gun art"),
    o("glows","Elite and boss glows, the shield effect and per-boss icons (removed \"for now\")"),
    o("icons","Part icons and the unused part drawings"),
    o("land","A horizon landmark for each map"),
    o("none","None: art stays parked","",True)]},
  {"id":"G5","t":"The leaderboard endgame","ctx":"Your long-term goal: perfect a build to climb a leaderboard. Nothing is built toward it yet.","opts":[
    o("later","Later: after drops","",True),
    o("plan","Write a plan for it now, build it later"),
    o("drop","Not a goal any more")]}]})
S.append({"id":"H","title":"Order of work","chip":"Order",
 "intro":["What ships next, and how it is checked."],
 "qs":[
  {"id":"H1","t":"v0.9.84","ctx":"The no-decision fixes in A and B, what you choose in A, B and C, and LOCK SHOWN and UNLOCK SHOWN.","opts":[
    o("one","One release, tested together","",True),
    o("two","The freeze fixes at once, the rest in a second release")]},
  {"id":"H2","t":"LOCK SHOWN and UNLOCK SHOWN","ctx":"On the Loadout tab beside SCRAP SHOWN. They set your own lock on every part the list shows. A lock that an order holds is left alone.","opts":[
    o("two","Two buttons, each showing how many parts it would change","",True),
    o("toggle","One button: LOCK SHOWN while anything shown is unlocked, UNLOCK SHOWN otherwise")]},
  {"id":"H3","t":"After v0.9.84","opts":[
    o("score","The score, then drops (the survey's order)","",True),
    o("drops","Drops, then the score"),
    o("other","Something else (say in the note)")]},
  {"id":"H4","t":"A deep unattended run before every release","ctx":"You found the freeze; no test did. The check would fly the 8-Ball and the Shoggoth for 30 minutes of game time from a save with a full stash and six builds on the list, and fail on any frame over a second.","opts":[
    o("every","Yes, before every release","",True),
    o("some","Only for releases that touch runs, loot or the 8-Ball"),
    o("no","No")]},
  {"id":"H5","t":"What did I miss?","text":True,"ctx":"Anything you have hit in play that is not on this page."}]})

a=src.index("var SECTIONS = ["); b=src.index("var KEY=")
src=src[:a]+"var SECTIONS = "+json.dumps(S,ensure_ascii=False,indent=1)+";\n\n"+src[b:]
src=src.replace('var KEY="mmm-item0980-survey-v1", DOC="survey/item0980", NAME="One build survey";','var KEY="mmm-issues0984-survey-v1", DOC="survey/issues0984", NAME="Issues survey";')
src=src.replace("<title>One Build Survey</title>","<title>Issues Survey</title>")
src=src.replace('<div class="kicker">Malevolent Meat Master · after v0.9.80 · itemization and auto-equip</div>','<div class="kicker">Malevolent Meat Master · after v0.9.83 · issues, suggestions and known problems</div>')
src=src.replace("<h1>One build, improved in place</h1>","<h1>What needs looking at</h1>")
i=src.index('<p class="lede">'); j=src.index("</p>",i)
src=src[:i]+'<p class="lede">An audit of the game as it stands: the v0.9.81 and v0.9.83 logs, the code, and every open item I could find in the build notes back to v0.9.67. A and B are faults that hurt play now. C to E are rules that work against each other. F needs your eyes on the new fire. G is what earlier builds left undone. H is the order of work. Nothing here is built yet.'+src[j:]
src=src.replace('td.appendChild(el("b",null,"How it is today"))','td.appendChild(el("b",null,sec.label||"How it is today"))')
assert 'sec.label||' in src and 'issues0984' in src
open('index.html','w',encoding='utf-8').write(src)
qs=[q for s in S for q in s["qs"]]
print(len(S),"sections",len(qs),"questions",sum(1 for q in qs if not q.get("text")),"counted")
