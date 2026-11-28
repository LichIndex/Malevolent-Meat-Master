
(function(){
"use strict";
var SECTIONS = [{"id": "A", "title": "The first hour", "chip": "Start", "label": "What the flights showed", "intro": ["You chose the first boss at about half an hour. v0.9.90 put it at about an hour. I flew three numbers to close the rest, each on three builds for two hours. None of them does."], "today": ["v0.9.90: the first boss dies at hour 1.0 (Oven Mitts), 1.3 (Last Call) and 0.9 (Glacier Works).", "The Showroom after 5 runs, not 12: the build is ordered at 12 minutes, not 25. First boss: 1.0, 1.2, 0.8.", "That, and a tier 1 part at ◆270 (it is ◆450): 0.8, 1.1, 0.7.", "The Showroom after 5 runs and the first boss's pools at 60%: 1.0, 1.1, 0.8. At 40%: 0.8, 1.1, 0.8.", "Why: the boss dies about when the build's five pieces are on, and the pieces wait on runs (their home's material, their blueprints' favor), not on Sprinkles or on the boss's size."], "qs": [{"id": "A1", "t": "The first boss", "ctx": "Half an hour is not reachable with a number. What is left is a choice between about an hour and a little under.", "opts": [{"id": "both", "label": "The Showroom after 5 runs and a tier 1 part at ◆270: first boss at 0.7 to 1.1 hours", "desc": "The build is on the list 13 minutes sooner, and the first tier costs ◆1,260 less.", "rec": true}, {"id": "show", "label": "The Showroom after 5 runs only", "desc": "No quicker to the first boss; MY BUILD has a name 13 minutes sooner.", "rec": false}, {"id": "all", "label": "Both, and the first boss's pools at 40%", "desc": "Not flown together. Each alone moved it by 0.2 hours at most.", "rec": false}, {"id": "leave", "label": "Leave the numbers: about an hour, as v0.9.90 has it", "desc": "", "rec": false}]}, {"id": "A2", "t": "What a plain mutant drops", "ctx": "A mutant drops by its pools: armor drops Scrap, a shield drops Chemicals, a mutant with neither drops Bits. Under threat 5 nearly all have neither. Flown with a plain mutant dropping any of the three at even odds, a truck's first two hours brought (kept and turned away at the Shed): Oven Mitts 4,749 Scrap, 3,670 Bits, 2,516 Chemicals (it was 1,664, 7,139 and 641); Last Call 1,162, 926 and 1,947 (it was 295, 2,580 and 950).", "opts": [{"id": "even", "label": "Bits, Scrap or Chemicals at even odds", "desc": "As flown. Armored and shielded mutants drop as before.", "rec": true}, {"id": "half", "label": "Bits half the time, Scrap and Chemicals a quarter each", "desc": "Not flown.", "rec": false}, {"id": "leave", "label": "Leave it: v0.9.90's quicker start already brings 227 to 660 Chemicals in two hours", "desc": "", "rec": false}]}]}, {"id": "B", "title": "The middle", "chip": "Middle", "label": "What the flights showed", "intro": ["In v0.9.90 a tier step waits hours after its tier opens, because the Overseer spends each run's Sprinkles before the hands do. Your survey answer was to leave that after the first tier. I flew the stronger option to see, and it came out against it."], "today": ["Flown three ways with every other number on this page in: no saving (your answer), the next step kept back when three runs pay for it, and when six do. In the last two the exotic also waits until every part is at tier 3. The six-run flight also had C1's cheaper last tempers.", "Oven Mitts, tier 3 / tier 4 / tier 5 worn: no saving 8.0 / 9.8 / 11.8. Three runs: 4.3 / 7.0 / 11.8. Six runs: 4.3 / 6.9 / 9.9.", "Boiler Room: no saving 4.3 / 8.4 / 9.7. Three runs: 3.6 / 5.7 / 7.7. Six runs: 3.4 / 5.8 / 9.1.", "Finished: Boiler Room at hour 12.0 with no saving, 13.1 with three runs, 14.6 with six. Oven Mitts at 15.7 with no saving and not by hour 16 with either.", "Smokehouse upgrades bought by hour 8: 114 and 137 with no saving, 79 and 100 with three runs, 62 and 51 with six.", "The longest stretch with no step on the kit is 1.2 to 1.8 hours in all three, because the cheap tempers below fill the gaps.", "An earlier flight that kept back every step whatever it cost bought four Smokehouse upgrades in seven hours."], "qs": [{"id": "B1", "t": "Whose Sprinkles: the kit's next step, or the Smokehouse", "ctx": "Keeping the next step back gets tiers on two to four hours sooner and the build finished one to two and a half hours later. The Smokehouse is what pays for the end.", "opts": [{"id": "none", "label": "No saving past the first tier, as you answered", "desc": "Finished soonest in both builds flown. The middle's gaps are filled by tempers.", "rec": true}, {"id": "r3", "label": "The next step is kept back when three runs pay for it, and the exotic waits for tier 3", "desc": "Tiers and depth sooner: Boiler Room at threat 30 at hour 7.5, not 9.5. Finished about an hour later.", "rec": false}, {"id": "r6", "label": "When six runs pay for it", "desc": "Tier 5 soonest for the weaker build. Finished latest.", "rec": false}]}]}, {"id": "C", "title": "The end", "chip": "End", "label": "What the flights showed", "intro": ["Tier 5's gate at threat 22 (your C1) is in every flight here. The three numbers you asked to see are tempering's costs, the amounts tiers 4 and 5 ask, and what favor buys."], "today": ["v0.9.90: seven parts to +10 cost ◆9,519,727, all of it after tier 5. Finished at hour 15.6 (Boiler Room) and 18.1 (Oven Mitts).", "With the table below and no saving: ◆2,009,700. Finished at hour 12.0 and 15.7.", "Tempers are bought along the road: Boiler Room had spent ◆5,600 on them by hour 4 and ◆58,600 by hour 8. In v0.9.90 it had spent nothing by hour 8.", "With three-run saving, Coilworks finished at hour 11.7 (14.3 in v0.9.90) and Boiler Room at 13.1."], "qs": [{"id": "C1", "t": "Tempering", "ctx": "Tier 2 holds +4, tier 3 +6, tier 4 +8, tier 5 +10. Any quality can be tempered. The hands temper a part before its next tier step when the temper costs less, and before working its rolls. A level's Sprinkles: +1 to +4 are 300, 400, 600 and 800; +5 and +6 are 2,000 and 3,000; +7 and +8 are 8,000 and 12,000; +9 and +10 are 100,000 and 160,000. That is ◆287,100 a part (it was ◆1,359,961). Materials as today.", "opts": [{"id": "flown", "label": "This table", "desc": "◆2.0 million a build. The last two levels are about two hours at the end.", "rec": true}, {"id": "cheap", "label": "The same with +9 and +10 at 60,000 and 100,000", "desc": "◆1.3 million a build. Flown only together with six-run saving, so I cannot say what it does alone; by the Sprinkles, about half an hour to an hour sooner.", "rec": false}, {"id": "dear", "label": "The same with +9 and +10 at 160,000 and 250,000", "desc": "◆3.1 million a build. Not flown. The last stretch would be about three hours.", "rec": false}]}, {"id": "C2", "t": "What tiers 4 and 5 and the exotic ask", "ctx": "A set piece's step to tier 4 asks 1 trophy and 9 of its home's material (it asks none and 6). To tier 5: 5 trophies and 18 (it asks 3 and 9). The exotic asks 5 trophies and 20 of the material of its faction's turf (it asks none). Mutant materials as today. Flown: of about 195 runs between hour 2 and hour 16, a career flew 7 to 33 for a named material. In v0.9.90 it flew 4 to 14.", "opts": [{"id": "flown", "label": "These amounts", "desc": "About one late run in six is a hunt at a named place, for most builds.", "rec": true}, {"id": "more", "label": "Half as much again: tier 4 asks 2 and 14, tier 5 asks 8 and 27, the exotic 8 and 30", "desc": "Not flown. By the drop rates, about one late run in four.", "rec": false}, {"id": "leave", "label": "Leave the amounts as v0.9.90 has them", "desc": "", "rec": false}]}, {"id": "C3", "t": "What favor buys", "ctx": "A faction sells its place's material for 200 favor and its boss's trophy for 1,000, on the Map's place panel, once you have beaten that boss. The hands buy what MY BUILD's bill is short of and keep the favor its blueprints still ask. Flown: the hands bought 6 to 23 materials a career. It is small because a short bill is at the set's home, and the favor is where the career farms: a career still held 62,900 to 116,200 favor at hour 16.", "opts": [{"id": "flown", "label": "200 and 1,000", "desc": "A small help with a short bill. It does not empty the favor.", "rec": true}, {"id": "cheap", "label": "50 and 250", "desc": "Not flown. Four times as much bought: most of a short bill, where there is favor at that place.", "rec": false}, {"id": "out", "label": "Leave favor buying out", "desc": "", "rec": false}]}]}];
var KEY="mmm-pace0991-survey-v1", DOC="survey/pace0991", NAME="Pace numbers survey";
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
