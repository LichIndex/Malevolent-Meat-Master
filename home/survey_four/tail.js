,
 {id:"B24",t:"Where do the ones you send home go?",many:true,
  opts:[o("mut","New mutations (the pool of nine grows)","Mutations are the part of gear that does least today.",true),o("exo","Onto weak exotics, Cracked Open first","",true),o("set","Onto set bonuses"),o("key","New keystones"),o("ask","Propose a home for each and ask me again")]}
 ]},
{id:"C",title:"Refine's step up to Malevolent",chip:"Refine",
 intro:["Since v0.9.69 the Workbench cannot craft a Malevolent part until your best threat is past 21, the same line salvage has. Refine can still lift a Mutated part to Malevolent for Sprinkles and materials at any point."],
 today:["Elites drop Malevolent parts from threat 19, so a player can own one before 21 either way.","Tempering needs a Malevolent part, so this step is also the door to tempering."],
 qs:[
 {id:"C1",t:"Should Refine have the same line?",
  opts:[o("same","Yes: no step up to Malevolent until best threat is past 21, and the button says why","",true),o("cost","No line, but the step costs much more before 21"),o("open","Leave it open: it is a paid shortcut and that is fine")]},
 {id:"C2",t:"Parts crafted Malevolent before v0.9.69",
  opts:[o("keep","They stay as they are","",true),o("drop","Drop them to Mutated on load for saves that have never been past 21")]}
 ]},
{id:"D",title:"Cracked Open, again",chip:"Exotic",
 intro:["More than a dozen versions have been flown. All of them act on armor or on the crowd, and none moves a run by a full threat level. What does move a Thermite build is a multiplier that is always on (Lance: +60% to everything in the line, about +2 threat on the same kit). So the choice is between giving it that kind of rule or letting it stay a flavour exotic."],
 today:["The chain reaction is in the game: a break breaks the weakest armor in reach, 4 in a row.","One ad wears it: Whole Hog Thermite."],
 qs:[
 {id:"D1",t:"What should it become?",
  opts:[
   o("open","Keep the chain, and make 'cracked open' last: once Thermite has broken a mutant's armor, that mutant takes more from everything for good, as a true multiplier","Pays most on bosses, which is where runs are decided. Still the same exotic.",true),
   o("deadeye","Keep the chain and give it Deadeye from the orphan list: the first unit to hit an elite each second lands extra stacks"),
   o("anvil","Keep the chain and give it Anvil: at full focus every 10th unit lands extra stacks"),
   o("three","Bring me three new rules, each flown in the lab, and I pick"),
   o("flavour","Leave it as the chain and accept that it is weak")]},
 {id:"D2",t:"If the chain stays, how visible should it be?",
  opts:[o("fx","Give each link a spark between the two mutants and a word over the last one","Right now nothing shows it happened.",true),o("plain","No effect")]},
 {id:"D3",t:"When is it done?",
  opts:[o("par","When it is level with the other Thermite exotics on the same kits","",true),o("half","When it is worth at least +1 over no exotic on every kit that suits it"),o("try","After one more honest try, whatever the number")]}
 ]},
{id:"E",title:"How thorough, and what happens when a number disappoints",chip:"Testing",
 intro:["You said to go as far as I like with testing. These set the limits, so I do not have to stop and ask in the middle of the night."],
 today:["A lab run takes about 8 seconds on this machine; a thousand runs is a bit over two hours.","The suite takes about ten minutes and passes clean."],
 qs:[
 {id:"E1",t:"How many seeds?",
  opts:[o("six","Six seeds for anything that ships, four for exploring","Two seeds have misled us twice this week.",true),o("four","Four everywhere"),o("eight","Eight for anything that ships")]},
 {id:"E2",t:"When a clause or rule misses its target",
  opts:[o("iterate","Try up to three more versions of the same idea, then ship the best one that does no harm and say plainly where it landed","",true),o("hold","Do not ship that one; report and wait for you"),o("ship","Ship the first version whatever the number")]},
 {id:"E3",t:"When something makes a build stronger than the best build today (37)",
  opts:[o("cap","Tune it down until no build passes 37","",true),o("allow","Allow it up to 40"),o("report","Leave it and report")]},
 {id:"E4",t:"Extra checks while I am in there",many:true,
  opts:[o("perf","Frame time: a crowd of 20 with every new effect going off, against today's","",true),o("shots","Screenshots of every screen that changed, looked at","",true),o("saves","Saves from the last three releases load and play","",true),o("soak","A long unattended run with the Shoggoth and the 8-Ball, watching the log for errors","",true),o("allads","All 36 ads flown again at the end, so the Showroom's numbers are true on release","",true)]},
 {id:"E5",t:"Releases",
  opts:[o("one","One release when all of it is done and checked","",true),o("two","Two: the safe parts first (Refine, orphans), the rules after"),o("wait","Build and test everything, release nothing until you have read the report")]},
 {id:"E6",t:"Anything else for the night shift",text:true,ctx:"Things to test that I have not listed, things I must not touch."}
 ]}
];
