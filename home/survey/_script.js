
(function(){
"use strict";
var SECTIONS = [{"id": "A", "title": "The pace", "chip": "Pace", "label": "What the careers measured", "intro": ["The target comes first. Every number in the later sections is tuned to it by flying the same eight careers again."], "today": ["First boss killed: hour 3.3 to 5.8.", "Best threat 15, where the first New Truck is offered: hour 4.7 to 7.6. The guide says that offer should be a decision an hour or two in.", "Six parts at tier 5: hour 10.1 to 19.8.", "Nothing left to raise: hour 16.4 to 23.9."], "qs": [{"id": "A1", "t": "How long a first build takes, left alone", "ctx": "From a fresh save to finished, with the hands doing everything. Today it is 16 to 24 hours, and about 11 of them are the dead start and the tempering stretch.", "opts": [{"id": "h12", "label": "About 12 hours, with a step at least every hour", "desc": "Today's middle kept as it is, with a start of about an hour and a finish of about three. First boss inside the first hour, five set pieces by hour 2, tier 5 by hour 8.", "rec": true}, {"id": "h8", "label": "About 8 hours", "desc": "Everything quicker, the middle too. A build is one long day left running.", "rec": false}, {"id": "h20", "label": "About 20 hours, as today, with the empty hours filled", "desc": "The same length. The start and the tempering stretch get steps of their own.", "rec": false}]}, {"id": "A2", "t": "When the first boss dies, left alone", "ctx": "Fixing what the hands do first (section B) gets it to about hour 1.5: a player who crafted by hand from the first minute got there. Sooner than that takes a number, a cheaper first tier or a softer first boss.", "opts": [{"id": "m30", "label": "About half an hour", "desc": "The fixes in B, and I bring you the number that closes the rest before it goes in.", "rec": true}, {"id": "m60", "label": "About an hour", "desc": "The fixes in B and a smaller number.", "rec": false}, {"id": "m90", "label": "About an hour and a half: the fixes in B and no number changed", "desc": "", "rec": false}]}]}, {"id": "B", "title": "The start", "chip": "Start", "label": "The first four hours of eight careers", "intro": ["Hours 0 to 4. The starter kit cannot kill the first boss (threat 5), and for four hours nothing the hands do changes that."], "today": ["970 runs. 951 left before the first boss. 7 killed one.", "790 of the 1,027 runs before a career's first kill were flown for a boss drop or a blueprint threat they could not reach.", "At hour 2 no kit had changed. By hour 4 the Smokehouse had taken ◆4,800 to ◆20,000 and the kit ◆1,560 to ◆3,770.", "Chemicals: 21 to 190 came in over the four hours in seven careers of eight. An igniter or a filter costs 30 and a still 35 to 90."], "qs": [{"id": "B1", "t": "What the hands buy first", "ctx": "Today: the four armors (◆3,750), then the ◆5,000 reserve fills, then the Overseer buys the cheapest Smokehouse upgrade every 4 seconds and the 8-Ball gets what is over the reserve between runs. A build's first tier is twelve parts at ◆450: ◆5,400.", "opts": [{"id": "tier1", "label": "The first two armors (◆600), then MY BUILD's first tier and the still for its fuel. After that the reserve, the last two armors and the Overseer, as today", "desc": "", "rec": true}, {"id": "always", "label": "MY BUILD's next step is saved for at every tier: the Overseer spends only what is over it", "desc": "Stronger. It may slow the Smokehouse in the middle hours, so I would fly it before it goes in.", "rec": false}, {"id": "keep1k", "label": "Leave the order. THE HANDS KEEP starts at ◆1,000 on a new game", "desc": "", "rec": false}, {"id": "leave", "label": "Leave it", "desc": "", "rec": false}]}, {"id": "B2", "t": "Quality on a part that is going to be replaced", "ctx": "In four careers of eight all seven starter parts were still worn at hour 4, five of them with quality bought.", "opts": [{"id": "none", "label": "The hands buy no quality, lane or affix work on a part MY BUILD will replace", "desc": "", "rec": true}, {"id": "leave", "label": "Leave it: quality on a starter part still helps until its replacement comes", "desc": "", "rec": false}]}, {"id": "B3", "t": "The keystone's slot before the keystone", "ctx": "That slot keeps its starter part until the keystone is built, and the keystone asks 5 trophies and a Black Ichor: boss kills. With two to five set pieces around a starter nozzle, the first boss died in 8 runs of 57.", "opts": [{"id": "plain", "label": "A plain tier 1 part of the build's lane sits there until the keystone is built (◆450). The keystone stays a prize for killing bosses", "desc": "", "rec": true}, {"id": "early", "label": "The keystone asks no boss drops: 15 place materials and 45 mutant materials", "desc": "The build has its keystone before its first boss.", "rec": false}, {"id": "leave", "label": "Leave it", "desc": "", "rec": false}]}, {"id": "B4", "t": "The truck and a kit the Shoggoth does not know", "ctx": "With a kit it has not beaten a boss with, AUTO leaves two threat levels under what the sheet says the kit holds. Its memory is kept by the exact kit, so every new set piece, mutation or keystone makes a kit it does not know. In the hand-crafting career one new part sent it back to leaving at threat 4.3, and the next 84 runs killed no boss.", "opts": [{"id": "build", "label": "It remembers by build: the same fuel, set and keystone keep what it has learned when a piece, a tier or a mutation is added. A build it has never flown starts careful, as today", "desc": "", "rec": true}, {"id": "margin", "label": "The same, and the careful margin is one level, not two", "desc": "More boss fights early, and more deaths: with the truck set to threat 6 the starter kit died 12 times in 154 runs and killed nothing for six hours.", "rec": false}, {"id": "leave", "label": "Leave it", "desc": "", "rec": false}]}, {"id": "B5", "t": "What the 8-Ball flies for before the kit can reach it", "ctx": "639 runs were flown for trophies or Black Ichor while the truck left before the boss. 151 were flown for a still blueprint's threat: Fry Station flew 107 runs to reach threat 12 at the Flesh Farms, and they ended at 3.7 on average.", "opts": [{"id": "reach", "label": "Only what its runs can reach. A boss drop waits until the truck stays past that boss, and a blueprint's threat waits until the kit holds it. Until then it flies for the next pieces' place materials and for Sprinkles, and its line says what it is waiting on", "desc": "", "rec": true}, {"id": "stay", "label": "It flies for them as today, and on those runs the truck stays to meet the boss", "desc": "Deaths, as in B4.", "rec": false}, {"id": "leave", "label": "Leave it", "desc": "", "rec": false}]}, {"id": "B6", "t": "Chemicals in the first hours", "ctx": "A career held 3 to 6 Chemicals for most of hours 1 to 4, while 1,400 to 10,700 Bits were turned away at the Shed's cap. The two Ion builds had their fuel's blueprint at hour 3.6 and its still (35 Chemicals) at hour 6.0 and 6.8. Some of the shortage is my test player's doing: it spent up to 90 Chemicals a career on still attachments.", "opts": [{"id": "even", "label": "Chemicals come in at about the rate of Bits from the start. I find where the shortfall is (the drops or the first costs) and bring you the number", "desc": "", "rec": true}, {"id": "swap", "label": "The Shed trades: what it turns away of one common comes back as a fifth as much of the one you are shortest of", "desc": "", "rec": false}, {"id": "leave", "label": "Leave it", "desc": "", "rec": false}]}]}, {"id": "C", "title": "The middle", "chip": "Middle", "label": "What the careers measured", "intro": ["Hours 4 to 13 work. From the first boss kill to six parts at tier 5 takes 6 to 10 hours in seven careers of eight, with something new every half hour to an hour. Two things in it do not work."], "today": ["Tier 5 opens at best threat 24. Boiler Room sat at threat 22 and 23 with everything at tier 4 for 6.8 hours. Oven Mitts did for 2.3 hours in one career and 6.9 in another.", "Seven careers of eight built the exotic and never wore it. The hands had put a set piece in the exotic's slot, so wearing it would drop the fifth piece.", "The one career that wore its exotic (Walk-In Freezer, from hour 8) went deepest: threat 42.", "In the lab, Oven Mitts without its exotic holds 7 levels less."], "qs": [{"id": "C1", "t": "Tier 5's gate", "ctx": "Strong builds pass threat 24 before they have tier 4 and never see the gate. While a weak build waits, the 8-Ball farms Sprinkles for tempers, and its line does not say what tier 5 is waiting on.", "opts": [{"id": "t22", "label": "Tier 5 opens at threat 22, and the 8-Ball's line says what the next tier waits on (TIER 5 OPENS AT THREAT 22: BEST 21)", "desc": "", "rec": true}, {"id": "say", "label": "Keep 24. The line says so, and the 8-Ball flies the build's best place for depth until it opens", "desc": "", "rec": false}, {"id": "parts", "label": "No threat gate: tier 5 opens when every part of MY BUILD is at tier 4", "desc": "", "rec": false}, {"id": "leave", "label": "Leave it", "desc": "", "rec": false}]}, {"id": "C2", "t": "Where the exotic sits", "ctx": "The Showroom's builds were tested as five set pieces, a keystone and an exotic, one slot each, with the exotic built on the build's own lane. The hands build a set piece into the exotic's slot, and build a chassis exotic on its own lane (Carousel).", "opts": [{"id": "lab", "label": "As tested: the exotic's slot is kept free of set pieces (a plain part sits there until the exotic is built), the exotic is built on the build's lane, raised and tempered with the rest, and worn", "desc": "", "rec": true}, {"id": "last", "label": "The same, and the exotic is the build's last step: the hands ask for its blueprint once six parts are at tier 5", "desc": "A capstone to work towards. Today its blueprint comes with a faction's reputation, in the middle hours.", "rec": false}]}]}, {"id": "D", "title": "The long stretch", "chip": "Late", "label": "What the careers measured", "intro": ["Hours 13 to 20, and what piles up."], "today": ["Tempering cost ◆9,519,727 in every career: seven parts to +10. Income is flat at ◆0.7 to ◆1.2 million an hour by then, so it takes about seven hours, for 1 to 5 threat levels.", "The Smokehouse is bought out between hour 11 and hour 17.", "A whole build asks about 570 named materials. From hour 8 runs bring about 2,400 an hour.", "Left over at the end: ◆1.6 to ◆17.8 million, 95,000 to 206,000 favor, 47,000 to 77,000 named materials."], "qs": [{"id": "D1", "t": "Tempering", "ctx": "Today only Malevolent tier 4 and tier 5 parts can be tempered, and each level costs half as much again as the last: +1 is ◆12,000 and +10 is ◆461,000. The 8-Ball farms Sprinkles for it for seven hours.", "opts": [{"id": "spread", "label": "Spread along the road: tempering opens with tier 2 and each tier allows two more levels, up to +10 at tier 5. The Sprinkles are spent as the build grows and the stretch at the end is short. I bring you the cost curve from careers first", "desc": "", "rec": true}, {"id": "third", "label": "Kept at the end, at about a third of the cost: two to three hours", "desc": "", "rec": false}, {"id": "worth", "label": "Kept at the end at today's cost, and each level is worth twice as much, so those hours move the threat", "desc": "", "rec": false}, {"id": "leave", "label": "Leave it: the long tail is on purpose", "desc": "", "rec": false}]}, {"id": "D2", "t": "Named materials after the first hours", "ctx": "Parts are built and materials are hunted, but the hunt is over by hour 8. After that every bill is paid from stock and the 8-Ball's runs go to whichever place pays the most Sprinkles. The one scale for every amount that you chose earlier (Next Steps C1) cannot fix this: the early cost is a boss and the late cost is ten minutes of drops.", "opts": [{"id": "late", "label": "Tier 4, tier 5 and the exotic ask real amounts of the build's own place materials and trophies, so the late runs are a hunt at named places. Tiers 1 to 3 stay as they are. I size it by careers to fit the hours chosen in A1", "desc": "", "rec": true}, {"id": "temper", "label": "Tempering asks for them too: a trophy of the build's home for each level", "desc": "", "rec": false}, {"id": "scale", "label": "One number scales every amount, as first decided", "desc": "", "rec": false}, {"id": "leave", "label": "Leave the amounts: materials are for the early game", "desc": "", "rec": false}]}, {"id": "D3", "t": "Favor", "ctx": "A build spends 30 favor on each set blueprint and 360 on its exotic's. A career ends holding 95,000 to 206,000. In Last Call's, 129,000 of 133,000 was with one faction.", "opts": [{"id": "buy", "label": "A faction sells its place's material and its boss's trophy for favor, on the Map's place panel. A second way to fill a short bill, and somewhere for favor to go", "desc": "", "rec": true}, {"id": "scale", "label": "Blueprints cost more: a set's five pieces 30, 60, 120, 240 and 480, an exotic's 3,000", "desc": "", "rec": false}, {"id": "leave", "label": "Leave it", "desc": "", "rec": false}]}]}, {"id": "E", "title": "The finish and after", "chip": "Finish", "label": "What the careers measured", "intro": ["What finished means, what the game does when you get there, and what there is to work towards after."], "today": ["26 of the 36 builds are never called finished: their chassis has one tank and the ad names two fuels. All seven such careers ended on \"it still lacks\" the second fuel.", "Last Call, on the three-tank chassis, was called finished at hour 21.5 with its exotic unworn in the stash.", "A second build, ordered after the first, was complete in 3.7 hours. The hands re-forged two of the first build's set pieces to the second's lanes.", "A New Truck pays Harry Berries for depth alone. Sold at hour 8 a career paid 6 to 28, at hour 16 it paid 20 to 33 (one paid 64), at the end 23 to 37 (one paid 67). The Emporium is 824 Berries."], "qs": [{"id": "E1", "t": "What finished means", "ctx": "Today the exotic is an extra: a build is finished without it.", "opts": [{"id": "full", "label": "Five set pieces, the keystone and the exotic, every part at its top tier, Malevolent and +10, with as many of the ad's fuels loaded as the chassis has tanks", "desc": "", "rec": true}, {"id": "noexo", "label": "The same without the exotic, as today", "desc": "", "rec": false}]}, {"id": "E2", "t": "When MY BUILD is finished", "many": true, "ctx": "Today nothing marks it.", "opts": [{"id": "card", "label": "A card says so: MY BUILD IS FINISHED, with the hours it took and its best threat, and the journal keeps it as a milestone", "desc": "", "rec": true}, {"id": "next", "label": "The 8-Ball starts the next build on the wish list by itself", "desc": "Your v0.9.89 decision. Today it can fire for 10 builds of 36.", "rec": true}, {"id": "deep", "label": "With no next build on the list, the 8-Ball flies the finished build for depth at its best place, not for Sprinkles", "desc": "", "rec": true}, {"id": "truck", "label": "The card offers the New Truck and shows what it would pay", "desc": "", "rec": false}]}, {"id": "E3", "t": "Something that lasts", "ctx": "A New Truck sells every part, so a finished build leaves nothing behind. The last eight hours of a career, where the build is finished, add 0 to 4 Berries.", "opts": [{"id": "count", "label": "The Showroom keeps count across trucks: FINISHED 3 OF 36, each ad stamped with the best threat you took it to. A build's first finish pays Harry Berries at the next New Truck. I bring you the number", "desc": "", "rec": true}, {"id": "stamp", "label": "The count and the stamp, and no Berries", "desc": "", "rec": false}, {"id": "cross", "label": "A finished build crosses the New Truck: its set and exotic blueprints stay learned, so the next truck builds it sooner", "desc": "", "rec": false}, {"id": "none", "label": "Nothing: the next build is the goal", "desc": "", "rec": false}]}, {"id": "E4", "t": "A second build and the first one's parts", "ctx": "When Coilworks became MY BUILD the hands changed the lane of two Oven Mitts set pieces to suit it, and one of them is worn in the Coilworks kit. The Oven Mitts build no longer exists as it was.", "opts": [{"id": "alone", "label": "A set piece, keystone or exotic that belongs to another of your builds is left alone, and a finished build is saved as a loadout by itself", "desc": "", "rec": true}, {"id": "leave", "label": "Leave it: parts are parts, and the hands use what is there", "desc": "", "rec": false}]}, {"id": "E5", "t": "The New Truck on this road", "ctx": "None of these careers sold a truck. I cannot tell you what a second and a third truck look like, or whether it pays to finish a build before selling.", "opts": [{"id": "fly", "label": "Fly them next: three trucks each, sold at the first offer, at hour 8 and at the finish, with what each pays and how long each truck takes. Nothing about Berries is set before that", "desc": "", "rec": true}, {"id": "skip", "label": "Not now: the first truck's road first", "desc": "", "rec": false}]}]}, {"id": "F", "title": "Left over from v0.9.89", "chip": "Open", "intro": ["Three answers the last release is still waiting on. The lab report is in the project (reports-v0989-oven-mitts-hooch-walls)."], "qs": [{"id": "F1", "t": "Oven Mitts", "ctx": "In the lab both Oven Mitts builds hold 47.4 where the other builds hold 37. Most of the gap is a boss missing 3 bites in 5 while it carries COOKED stacks. In these careers the hands' Oven Mitts kit, with its exotic in the stash, reached threat 29.", "opts": [{"id": "one", "label": "A boss misses 1 bite in 5: both builds hold 41.6", "desc": "", "rec": true}, {"id": "two", "label": "A boss misses 2 bites in 5: 43.9", "desc": "", "rec": false}, {"id": "wait", "label": "Wait: fly Oven Mitts as a career with its exotic worn, then decide", "desc": "", "rec": false}, {"id": "leave", "label": "Leave it at 3 in 5", "desc": "", "rec": false}]}, {"id": "F2", "t": "Whole Hog's fourth bonus", "ctx": "It gave one more crate, and nothing drops crates since v0.9.88. In v0.9.89 I made it one more of the place's trophy for each boss killed.", "opts": [{"id": "keep", "label": "Keep it: a trophy a boss", "desc": "", "rec": true}, {"id": "other", "label": "Something else (say what in the note)", "desc": "", "rec": false}]}, {"id": "F3", "t": "Boiler Room Hooch", "ctx": "Boiler Room Fireball holds 29.8 in the lab, the lowest of the 36, and in these careers it waited longest at tier 5's gate. The best kit found holds 34.4: Moonshine Bellows for Rocket Throat, Feeding Frenzy for Fever Grip, Lard beside the Hooch, a Siphon pump and a Catalyst filter. It loses the Fireball, so it needs a new name and pitch.", "opts": [{"id": "new", "label": "Take the new kit. I write the new ad and show it to you", "desc": "", "rec": true}, {"id": "leave", "label": "Leave it: one build can be the weakest", "desc": "", "rec": false}]}]}, {"id": "G", "title": "The order", "chip": "Order", "intro": ["The same eight careers are flown again after each step, so you see before and after."], "qs": [{"id": "G1", "t": "What comes first", "ctx": "", "opts": [{"id": "two", "label": "Two releases. First what is broken and the start (B, C2, E1, E2, E4), flown again. Then the pace: tier 5's gate, tempering, amounts and favor (C1, D), with every number brought to you first", "desc": "", "rec": true}, {"id": "one", "label": "One release with everything", "desc": "", "rec": false}, {"id": "bugs", "label": "Only what is broken now (C2, E1, E4). The rest after the New Truck careers", "desc": "", "rec": false}]}, {"id": "G2", "t": "Anything else", "text": true, "ctx": "A step of the road I missed, a number that looks wrong, or what you would want to be working towards at hour 20."}]}];
var KEY="mmm-careers0989-survey-v1", DOC="survey/careers0989", NAME="Career progression survey";
var state={answers:{},submitted:false,updated:0};
var QS=[],COUNTED;
SECTIONS.forEach(function(s){s.qs.forEach(function(q){q.sec=s.id;QS.push(q);});});
COUNTED=QS.filter(function(q){return !q.text;});
function loadLocal(){try{var r=localStorage.getItem(KEY);if(r){var d=JSON.parse(r);if(d&&d.answers)state=d;}}catch(e){}}
function saveLocal(){try{localStorage.setItem(KEY,JSON.stringify(state));}catch(e){}}
function ans(id){return state.answers[id]||(state.answers[id]={});}
function isAnswered(q){var a=state.answers[q.id];if(!a)return false;if(q.text)return !!(a.note&&a.note.trim());if(q.many)return !!(a.picks&&a.picks.length);return !!a.pick;}
function el(t,c,x){var e=document.createElement(t);if(c)e.className=c;if(x!=null)e.textContent=x;return e;}
function takeRec(q){var a=ans(q.id);if(q.many){a.picks=q.opts.filter(function(p){return p.rec;}).map(function(p){return p.id;});}else{var r=q.opts.filter(function(p){return p.rec;})[0];if(r)a.pick=r.id;}}

var noteT={};
function renderQ(q){
  var card=el("section","q");card.id="q-"+q.id;
  var h=el("div","qh");h.appendChild(el("span","qid",q.id));
  var t=el("h3",null,q.t);if(q.many)t.appendChild(el("span","multi","pick any"));h.appendChild(t);
  h.appendChild(el("span","check",q.text?"✓ written":"✓ answered"));card.appendChild(h);
  if(q.ctx)card.appendChild(el("p","ctx",q.ctx));
  var body=el("div","body");
  if(!q.text){
    var opts=el("div","opts");opts.setAttribute("role",q.many?"group":"radiogroup");opts.setAttribute("aria-label",q.t);
    q.opts.forEach(function(op){
      var lab=el("label","opt"+(q.many?" many":""));
      var inp=document.createElement("input");inp.type=q.many?"checkbox":"radio";inp.name="r-"+q.id;inp.value=op.id;
      inp.addEventListener("change",function(){
        var a=ans(q.id);
        if(q.many){var s=(a.picks||[]).slice(),i=s.indexOf(op.id);if(inp.checked&&i<0)s.push(op.id);if(!inp.checked&&i>=0)s.splice(i,1);a.picks=s;}
        else a.pick=op.id;
        changed(q);
      });
      lab.appendChild(inp);
      var ob=el("span","ob");ob.appendChild(el("span","ol",op.label));
      if(op.rec)ob.appendChild(el("span","rec","Recommended"));
      if(op.desc)ob.appendChild(el("span","od",op.desc));
      lab.appendChild(ob);opts.appendChild(lab);
    });
    body.appendChild(opts);
    var tools=el("div","tools");
    var rb=el("button","link",q.many?"Take the recommended ones":"Take the recommendation");rb.type="button";
    rb.addEventListener("click",function(){takeRec(q);applyQ(q);changed(q);});
    var cb=el("button","link clear","Clear");cb.type="button";cb.hidden=true;
    cb.addEventListener("click",function(){var a=ans(q.id);delete a.pick;delete a.picks;applyQ(q);changed(q);});
    tools.appendChild(rb);tools.appendChild(cb);body.appendChild(tools);
  }
  var nw=el("div","note-wrap");var ta=document.createElement("textarea");ta.className="note";ta.rows=q.text?4:1;
  ta.placeholder=q.text?"Write here…":"Note (optional)";ta.setAttribute("aria-label","Note for "+q.id);
  ta.addEventListener("input",function(){
    ans(q.id).note=ta.value;state.updated=Date.now();if(ref)dirty=true;
    markCard(q);progress();saveLocal();setStatus(ref?"pending":"local",ref?"Unsaved":"Kept in this browser");
    clearTimeout(noteT[q.id]);noteT[q.id]=setTimeout(function(){changed(q,true);},900);
  });
  nw.appendChild(ta);body.appendChild(nw);card.appendChild(body);return card;
}
function render(){
  var main=document.getElementById("main"),chips=document.getElementById("chips");
  SECTIONS.forEach(function(sec){
    var s=el("section","sec");s.id="sec-"+sec.id;
    var hd=el("div","sec-head");hd.appendChild(el("span","sec-letter",sec.id));hd.appendChild(el("h2",null,sec.title));s.appendChild(hd);
    var it=el("div","sec-intro");(sec.intro||[]).forEach(function(p){it.appendChild(el("p",null,p));});s.appendChild(it);
    if(sec.today){var td=el("div","today");td.appendChild(el("b",null,sec.label||"How it is today"));var ul=el("ul");sec.today.forEach(function(x){ul.appendChild(el("li",null,x));});td.appendChild(ul);s.appendChild(td);}
    sec.qs.forEach(function(q){s.appendChild(renderQ(q));});
    main.appendChild(s);
    var ch=el("button","chip");ch.type="button";ch.dataset.sec=sec.id;
    ch.addEventListener("click",function(){document.getElementById("sec-"+sec.id).scrollIntoView({behavior:"smooth",block:"start"});});
    chips.appendChild(ch);
  });
}
function markCard(q){
  var card=document.getElementById("q-"+q.id);if(!card)return;
  card.classList.toggle("answered",isAnswered(q));
  var c=card.querySelector(".clear");if(c){var a=state.answers[q.id]||{};c.hidden=!(a.pick||(a.picks&&a.picks.length));}
}
function applyQ(q){
  var a=state.answers[q.id]||{},card=document.getElementById("q-"+q.id);
  card.querySelectorAll("input").forEach(function(i){i.checked=q.many?(a.picks||[]).indexOf(i.value)>=0:a.pick===i.value;});
  var ta=card.querySelector("textarea");if(document.activeElement!==ta)ta.value=a.note||"";
  markCard(q);
}
function applyState(){QS.forEach(applyQ);document.getElementById("sent").classList.toggle("on",!!state.submitted);progress();}
function progress(){
  var n=COUNTED.filter(isAnswered).length;
  document.getElementById("pc").textContent=n;document.getElementById("pt").textContent=COUNTED.length;
  document.getElementById("pf").style.width=(n/COUNTED.length*100)+"%";
  document.querySelectorAll(".chip").forEach(function(ch){
    var sec=SECTIONS.filter(function(s){return s.id===ch.dataset.sec;})[0];
    var qs=sec.qs.filter(function(q){return !q.text;}),k=qs.filter(isAnswered).length;
    ch.textContent="";ch.appendChild(el("b",null,sec.id+" "));ch.appendChild(document.createTextNode(sec.chip+" · "+k+"/"+qs.length));
    ch.classList.toggle("done",k===qs.length);
  });
}

var ref=null,writing=false,dirty=false,saveT=null,failed=false;
function setStatus(s,t){var e=document.getElementById("status");e.dataset.s=s;document.getElementById("st").textContent=t;
  document.getElementById("savenow").hidden=!(ref&&(s==="error"||(s==="pending"&&failed)));}
function changed(q,quiet){
  state.updated=Date.now();if(q)markCard(q);progress();saveLocal();
  if(!ref){setStatus("local","Kept in this browser");return;}
  dirty=true;setStatus("pending","Unsaved");clearTimeout(saveT);saveT=setTimeout(flush,quiet?0:600);
}
function payload(){return {answers:state.answers,submitted:!!state.submitted,updated:state.updated,answered:COUNTED.filter(isAnswered).length,total:COUNTED.length};}
function flush(){
  if(!ref||writing||!dirty)return;
  writing=true;dirty=false;setStatus("pending","Saving…");
  ref.set(payload()).then(function(){failed=false;setStatus("saved","Saved");})
   .catch(function(e){failed=true;dirty=true;setStatus("error","Not saved ("+((e&&e.code)||"error")+"). Kept in this browser.");})
   .then(function(){writing=false;if(dirty&&!failed){clearTimeout(saveT);saveT=setTimeout(flush,600);}});
}
function connect(){
  var c=window.claude;
  if(!c||typeof c.use!=="function"){setStatus("local","Kept in this browser (not connected)");return;}
  c.use("db").then(function(db){
    if(!db){setStatus("local","Kept in this browser (saving unavailable)");return;}
    ref=db.doc(DOC);setStatus("pending","Connecting…");
    var loadT=setTimeout(function(){setStatus("error","Can't reach saved answers yet. Kept in this browser.");},10000);
    var first=true;
    ref.onSnapshot(function(snap){
      if(!snap.fromCache)clearTimeout(loadT);
      if(snap.hasPendingWrites)return;
      if(snap.exists){
        var d=snap.data()||{},newer=(d.updated||0)>=(state.updated||0);
        if(!dirty&&!writing&&newer&&d.answers){state={answers:JSON.parse(JSON.stringify(d.answers)),submitted:!!d.submitted,updated:d.updated||0};saveLocal();applyState();}
        if(first&&!newer){dirty=true;failed=true;setStatus("pending","This browser has newer answers");}
        else if(!dirty&&!writing&&!snap.fromCache)setStatus("saved","Saved");
      }else if(first){
        if(Object.keys(state.answers).length>0){dirty=true;failed=true;setStatus("pending","Draft in this browser, not saved yet");}
        else if(!snap.fromCache)setStatus("saved","Ready: answers save as you go");
      }
      if(!snap.fromCache)first=false;
    },function(e){clearTimeout(loadT);setStatus("error","Saving stopped ("+((e&&e.code)||"error")+"). Kept in this browser.");});
  }).catch(function(){setStatus("local","Kept in this browser (saving unavailable)");});
}
function asText(){
  var L=[NAME+" answers ("+COUNTED.filter(isAnswered).length+"/"+COUNTED.length+")"];
  SECTIONS.forEach(function(sec){
    L.push("");L.push(sec.id+". "+sec.title);
    sec.qs.forEach(function(q){
      var a=state.answers[q.id]||{},line=q.id+" "+q.t+": ";
      if(q.text){L.push(line+((a.note||"").trim()||"(blank)"));return;}
      var ids=q.many?(a.picks||[]):(a.pick?[a.pick]:[]);
      var labs=ids.map(function(id){var op=q.opts.filter(function(x){return x.id===id;})[0];return op?op.label:id;});
      line+=labs.length?labs.join("; "):"(blank)";
      if(a.note&&a.note.trim())line+="  | note: "+a.note.trim();
      L.push(line);
    });
  });
  return L.join("\n");
}
loadLocal();render();applyState();setStatus("local","Kept in this browser");connect();
document.getElementById("next").addEventListener("click",function(){
  var q=COUNTED.filter(function(x){return !isAnswered(x);})[0];
  (q?document.getElementById("q-"+q.id):document.getElementById("end")).scrollIntoView({behavior:"smooth",block:"start"});
});
document.getElementById("savenow").addEventListener("click",function(){failed=false;dirty=true;flush();});
document.getElementById("recall").addEventListener("click",function(){
  COUNTED.forEach(function(q){if(!isAnswered(q)){takeRec(q);applyQ(q);}});changed(null,true);
});
document.getElementById("done").addEventListener("click",function(){
  state.submitted=true;changed(null,true);
  var s=document.getElementById("sent");s.classList.add("on");
  if(!ref)s.textContent="Saved in this browser only. Use \"Copy answers as text\" and paste them into the chat.";
});
var dlg=document.getElementById("dlg");
document.getElementById("copy").addEventListener("click",function(){
  var txt=asText();
  var show=function(){document.getElementById("dlgt").value=txt;try{dlg.showModal();}catch(e){dlg.setAttribute("open","");}document.getElementById("dlgt").select();};
  if(navigator.clipboard&&navigator.clipboard.writeText){
    navigator.clipboard.writeText(txt).then(function(){var b=document.getElementById("copy");b.textContent="Copied";setTimeout(function(){b.textContent="Copy answers as text";},1600);}).catch(show);
  }else show();
});
document.getElementById("dlgc").addEventListener("click",function(){try{dlg.close();}catch(e){dlg.removeAttribute("open");}});
})();
