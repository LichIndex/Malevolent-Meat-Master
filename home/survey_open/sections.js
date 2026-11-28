var SECTIONS = [
{id:"A",title:"How we run through it",chip:"Order",
 intro:["Balance is parked and the art is parked. What is left is a list of rough edges, cleanup, a few design holes and some things nobody has measured. This survey asks how you want each one handled; I then work through them in the order you pick here."],
 today:["Every release gets a Windows build, as always.","Sections B to H each cover one group. Each question has a 'leave it' answer, so you can park anything."],
 qs:[
 {id:"A1",t:"What order do I work in?",
  opts:[
   o("safe","Small and safe first: the result screen, then cleanup, then the design holes, then the Showroom","Each step is checked before the next is built on it.",true),
   o("design","Design holes first (Cracked Open, mutations, Saddle Tank), cleanup last"),
   o("showroom","The Showroom first")]},
 {id:"A2",t:"How do I ship it?",
  opts:[
   o("groups","One release per group","Easier to playtest and to roll back.",true),
   o("one","One release with everything"),
   o("each","A release per item")]},
 {id:"A3",t:"When a fix turns out bigger than it looked",ctx:"For example a cleanup that would change how a build plays.",
  opts:[
   o("stop","Stop and ask before going on","",true),
   o("judge","Use my judgement and report it after")]}
 ]},
{id:"B",title:"The result screen's DAMAGE line",chip:"Result screen",
 intro:["v0.9.67 added a line to the result screen: the share of the run's damage that landed as stacks, Flashpoint, blasts, reactions, the exotic, the set, gear and overkill. Its text is tested. I have not looked at it on the screen."],
 today:["It is one line of text, largest channel first, channels under 1% left out.","'Stacks' lumps together stacks the gun placed with stacks a set, an exotic or a reaction placed. The lab can tell those apart; the game's tally cannot yet."],
 qs:[
 {id:"B1",t:"Checking how it looks",
  opts:[
   o("shots","Take screenshots of the result screen with short and long lines and fix what breaks","",true),
   o("you","Leave it for your own playtest")]},
 {id:"B2",t:"How much should it say?",
  opts:[
   o("split","Split stacks by who placed them (gun, set, exotic, reaction, gear)","The same breakdown the lab uses.",true),
   o("asis","Keep it as it is"),
   o("boss","Also add a second line: what the bosses took, by channel","Bosses decide the run, so this is the line that explains a death.")],many:true},
 {id:"B3",t:"Should it show anywhere else?",many:true,
  opts:[
   o("only","Only the result screen","",true),
   o("journal","The career journal, per run"),
   o("crew","The crew's run reports")]}
 ]},
{id:"C",title:"Cracked Open",chip:"Exotic",
 intro:["The Thermite filter exotic. When Thermite breaks a mutant's armor it stuns what is near and that mutant takes +200% for 6 s. No number I changed moved it by a full threat level. It fails for two reasons: its +200% is added to a pile of other bonuses, and it only pays once the armor is gone, which on armored maps is when the fight is over."],
 today:["v0.9.68 added: a break also cracks 30% of the armor off everything within 160 px. Worth +0.2 to +0.9 threat.","No Showroom build wears it now.","The other Thermite exotics all do their work while the armor is still on."],
 qs:[
 {id:"C1",t:"What should Cracked Open become?",
  opts:[
   o("chain","A chain reaction: a break breaks the weakest armor nearby too, which can break the next","Its own identity: armored crowds fall like dominoes. Needs a cap so it cannot clear a screen.",true),
   o("opener","An opener: the first Thermite to touch a mutant strips a share of its armor at once","Pays at the start of the fight instead of the end."),
   o("mult","Keep the rule, make the +200% a true multiplier and let it last on bosses","The smallest change. The lab says it still does little on armored maps."),
   o("replace","Replace it with a different rule entirely","Say what in the notes, or leave it to me and I bring three candidates."),
   o("leave","Leave it weak")]},
 {id:"C2",t:"How strong should it be when it works?",
  opts:[
   o("par","Level with the other Thermite exotics on the same kit","",true),
   o("best","The best Thermite exotic on armored maps, weak elsewhere"),
   o("lab","Whatever the rule gives; do not tune it")]},
 {id:"C3",t:"The 30% armor crack added in v0.9.68",
  opts:[
   o("fold","Fold it into the new rule or drop it, whichever the new rule needs","",true),
   o("keep","Keep it whatever else changes"),
   o("drop","Take it back out")]}
 ]},
{id:"D",title:"Mutations",chip:"Mutations",
 intro:["The nine behaviors a part can roll: Spreading, Toxic, Volatile, Overkill, Backfire, Chilling, Marked, Fixated, Pent-Up. On ten finished builds eight of them are worth nothing. Only Fixated pays (+1.1 on average, +3.5 at best). Spreading, Volatile and Overkill do move 3 to 8% of a build's damage, and it buys no threat, because it lands on the crowd and the boss is what ends a run."],
 today:["Turning Toxic and Volatile up five times changed nothing.","Spreading at five times its share made stacks multiply until 12 of 20 runs stalled.","Backfire was a loss of 3.3 threat because the Shoggoth rode the heat into the lockout to set it off. That is fixed; Backfire is now worth zero.","The audit only flew finished builds. Mutations may matter more early, when a part is most of a build."],
 qs:[
 {id:"D1",t:"What are mutations for?",
  opts:[
   o("early","Early and mid game power: measure them on T1 to T3 kits first, then decide","We do not know yet whether they already do this job.",true),
   o("boss","End game power: rework them so each does something to elites and bosses"),
   o("both","Both: a crowd effect that also has a boss clause"),
   o("flavour","Flavour: leave them, and stop the 8-Ball and orders chasing them")]},
 {id:"D2",t:"If they are reworked, how far?",
  opts:[
   o("clause","Keep each rule and add a clause that matters against big targets","For example Spreading: when the target is a boss, the stacks come back onto it instead.",true),
   o("numbers","Numbers only"),
   o("new","New rules where the old one cannot be saved"),
   o("wait","Decide after the early game measurement")]},
 {id:"D3",t:"Fixated is the only one that pays",
  opts:[
   o("leave","Leave it: it is the model for what a mutation should be worth","",true),
   o("trim","Trim it toward the others"),
   o("lift","Lift the others to it")]},
 {id:"D4",t:"Backfire",ctx:"Locking out at 100% heat blasts 3 stacks onto everything in the flame. A lockout costs far more than that.",
  opts:[
   o("rework","Rework it so the trigger is not a lockout","For example: venting from high heat sets it off.",true),
   o("bigger","Keep the lockout, make the blast worth it"),
   o("leave","Leave it at zero"),
   o("cut","Remove it from the game")]},
 {id:"D5",t:"Spreading can run away",ctx:"At 20% a death it is safe. Nothing stops a future part, set or tuning change from pushing it past the point where stacks multiply.",
  opts:[
   o("cap","Add a hard ceiling on spread stacks per mutant and a test that fails if a run stalls","",true),
   o("test","Just the test"),
   o("leave","Leave it")]}
 ]},
{id:"E",title:"The Saddle Tank",chip:"Chassis",
 intro:["The chassis lane that gives one mount with three times the capacity and regen. Thirteen finished builds wear it. The lab found by accident how much it costs: the two Oven Mitts builds hold about 30 on a Saddle Tank, 40 to 50 on a Rack and about 70 on a Carousel, with the same parts otherwise."],
 today:["That was measured on two builds only, both carrying a second fuel that the Saddle Tank cannot mount.","Balance is parked, so the default here is to learn, not to change."],
 qs:[
 {id:"E1",t:"What do I do about it?",
  opts:[
   o("measure","Measure it on every Saddle Tank build, change nothing, report","Then we know if this is two builds or thirteen.",true),
   o("park","Park it with the rest of balance"),
   o("fix","Measure it and bring the lane level with the other chassis lanes")]},
 {id:"E2",t:"Carousel at about 70 with those parts",ctx:"That is twice what any Showroom build holds.",
  opts:[
   o("look","Find out why before anything else: it may be a bug or one bad interaction","",true),
   o("park","Park it")]}
 ]},
{id:"F",title:"The Showroom",chip:"Showroom",
 intro:["36 ads, 10 shown at a time (two per style). Their numbers and rule text are current. 29 of the 36 kits are still what the build search picked in v0.9.41, before the new waves, bosses and reactions. Your earlier plan was a pool of about 60."],
 today:["Re-running the search for all 36 is 1,500 to 2,000 lab runs and would move the field's average.","Taglines and pitches are the v0.9.41 copy. They still match the builds."],
 qs:[
 {id:"F1",t:"The 29 old kits",
  opts:[
   o("park","Leave them: balance is parked","",true),
   o("search","Run the search again now"),
   o("worst","Only re-search the bottom third")]},
 {id:"F2",t:"The size of the pool",
  opts:[
   o("keep","Keep 36","Two builds a set, 18 sets.",true),
   o("grow","Grow to about 60 (a third build for most sets)","Needs the search, so it waits for balance."),
   o("fewer","Cut to the best 20 to 24")]},
 {id:"F3",t:"The ad copy",
  opts:[
   o("pass","A fresh pass over taglines and pitches for all 36","No lab time; it is writing.",true),
   o("changed","Only the 7 whose kits changed"),
   o("leave","Leave it")]},
 {id:"F4",t:"What an ad tells you",many:true,ctx:"Small additions to the ad's page.",
  opts:[
   o("channel","Its damage channels, from the lab (for example: stacks 70%, blasts 30%)","",true),
   o("boss","How many bosses it kills in the lab","",true),
   o("how","A line on how to fire it (hold, short volleys, swap)"),
   o("none","Nothing new")]}
 ]},
{id:"G",title:"Cleanup",chip:"Cleanup",
 intro:["Things that do no harm today and make every later change slower or riskier."],
 today:["About 25 mechanics exist in the code that no part, set, keystone or exotic uses.","The lab's damage ledger and channel dial live inside the game's own scripts, switched off outside the lab.","One test (v0711, nozzle drops) has failed for a long time. Four more fail only when the suite runs four at a time.","A comment in the balance file says tempering is T4 only; the game and the wiki say T4 and T5."],
 qs:[
 {id:"G1",t:"The orphan mechanics",
  opts:[
   o("list","List each one with what it does and where it came from, then you choose","Some are probably good ideas waiting for a home.",true),
   o("delete","Delete them all"),
   o("keep","Keep them all, mark them unused"),
   o("reuse","Find each a home on a part or set")]},
 {id:"G2",t:"Lab code inside the game",
  opts:[
   o("keep","Keep it there, clearly marked, with a test that it costs nothing in a real fight","Moving it out risks the lab and the game drifting apart.",true),
   o("move","Move it out into the lab's own scripts"),
   o("leave","Leave it as it is")]},
 {id:"G3",t:"The test that always fails",
  opts:[
   o("find","Find out whether the test or the game is wrong and fix that one","",true),
   o("retire","Retire the test")]},
 {id:"G4",t:"Tests that fail only in parallel",
  opts:[
   o("fix","Give each test its own save folder so they cannot collide","",true),
   o("serial","Run those four on their own"),
   o("leave","Leave it")]},
 {id:"G5",t:"Stale comments and old lab files",many:true,
  opts:[
   o("comments","Fix comments I know are wrong (tempering) as I meet them","",true),
   o("results","Move lab result files older than v0.9.60 into an archive folder","The repo carries every lab run since v0.6."),
   o("readme","Split the README: the last ten releases stay, the rest move to a history file","It is over 2,000 lines.")]}
 ]},
{id:"H",title:"Older items and things never measured",chip:"Loose ends",
 intro:["Two items from your earlier notes that I have not re-checked, and three questions nobody has asked the lab."],
 today:["Your note: crafting can roll Malevolent before Infested runs are reached. Salvage is capped before Infested; I have not checked crafting.","Your note: the automation settings felt disjointed. The 8-BALL tab (v0.9.51) and the loot filter, orders and instructions rebuilds (v0.9.46 to 48) came after that note.","Every lab since v0.9.63 flew finished T5 builds. Nothing from T1 to T4 has been measured under the new waves.","The Shoggoth fires each build its own way. Nobody has tested whether firing more, or holding back for bosses, is better."],
 qs:[
 {id:"H1",t:"Crafting Malevolent before Infested",
  opts:[
   o("check","Check it; if it is true, cap crafting the way salvage is capped","",true),
   o("report","Check it and report only"),
   o("leave","Leave it")]},
 {id:"H2",t:"Automation",
  opts:[
   o("audit","A short audit: every automation setting, which tab it lives on, and what still feels split","Then a survey if there is anything to decide.",true),
   o("done","It is fine now"),
   o("notes","I will say what bothers me in the notes")]},
 {id:"H3",t:"The game before T5",
  opts:[
   o("measure","Measure the ladder: a typical kit at each tier under the new waves, report only","Tells us whether a new player hits a wall. No changes.",true),
   o("park","Park it with balance"),
   o("first","Measure only the first hour")]},
 {id:"H4",t:"How the Shoggoth fires",
  opts:[
   o("test","Test three pilots on the finished builds: as now, trigger held, and saving heat and fuel for bosses","If one is clearly better the Shoggoth learns it; that is not a balance change to the game's numbers.",true),
   o("park","Park it")]},
 {id:"H5",t:"Stack tick multipliers",ctx:"From the channel lab: most stack ticks land at x1.00 while Flashpoint volleys land at x3.0 to x4.8.",
  opts:[
   o("park","Park it: it is balance","",true),
   o("note","Write up options for later, change nothing")]},
 {id:"H6",t:"Anything I have missed",text:true,ctx:"Rough edges you have hit while playing, things your playtester said, items you thought were on the list."}
 ]}
];
