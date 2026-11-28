
(function(){
"use strict";
var SECTIONS = [{"id": "A", "title": "The Brawler", "chip": "Brawler", "label": "What flew", "intro": ["Oven Mitts on Lard, with Slip and today's pilot. Figures are levels at the balanced place and the health place. Four seeds unless it says two. Nothing is released."], "today": ["It holds 35.2 and 32.8, and 33.0 at the armor place. On the target.", "From today's pieces it held 27.0 and 23.8 (two seeds). A fixed close bonus did not fix that: +600% within 280 px held 29.9. The gun fired a fifth of the time.", "2-piece, Close Fuel, with a mutant within 200 px half of a volley's fuel comes back. It is a cliff: at half the kit is fine, at 80% it runs away to 45, because Lard's own rule already makes held fire cheap.", "3-piece, Brawl, the gun hits +10% harder for every second a mutant has stood within 200 px, up to +150%, and loses it twice as fast with none there. It beats a fixed close bonus by 2.9 and 2.0 (two seeds).", "4-piece, Cooked as today. Five, Hot Handle as today. Keystone, a close bonus of +220% within 280 px, which is the bonus Feeding Frenzy gave up.", "Rough worth of each piece, two seeds against a bigger kit: Close Fuel 6, Brawl 5.5, Hot Handle 5.5, the keystone 4.5, Slip 4, Cooked 3.5.", "Lard's exotics on a smaller kit, two seeds: Greased Feed 5.7 and 5.9, Slip 3.4 and 2.6, Clarified 2.7 and 0.1, Gusher 2.5 and -0.1. Rendering, which puts fuel back on a death, ran away to 44.2 on top of Close Fuel."], "qs": [{"id": "A1", "t": "The Brawler's rules", "ctx": "Oven Mitts 2: Close Fuel. 3: Brawl. 4: Cooked. Five: Hot Handle. Keystone: the close bonus.", "opts": [{"id": "take", "label": "Take these five, as sized", "desc": "On the target at 35.2.", "rec": true}, {"id": "note", "label": "Change something (in the note)", "desc": "", "rec": false}]}, {"id": "A2", "t": "Cooked", "ctx": "Survey 2 cut survival lines, and asked for something to stop the bites. Cooked is both: a mutant carrying 30 stacks does no damage when it reaches you.", "opts": [{"id": "keep", "label": "Keep Cooked as the 4-piece", "desc": "Flown: worth about 3.5.", "rec": true}, {"id": "redraft", "label": "Redraft the 4-piece: I fly candidates", "desc": "", "rec": false}]}, {"id": "A3", "t": "The Brawler's exotics on Lard", "ctx": "The Stacker has Clarified.", "opts": [{"id": "slip", "label": "Slip and Greased Feed, as today", "desc": "Flown: 3.4 and 2.6, 5.7 and 5.9. I size the kit again with Greased Feed.", "rec": true}, {"id": "note", "label": "Your idea (in the note)", "desc": "", "rec": false}]}]}, {"id": "B", "title": "The Warden", "chip": "Warden", "label": "What flew", "intro": ["Freezer on Lard, with Rendering and today's pilot. No keystone yet. Four seeds unless it says two."], "today": ["It holds 35.5 and 34.3, and 30.6 at the armor place. On the target, and even across the places.", "Freezer's four lines all work as today (two seeds): the chill 3.5 and 4.9, the freeze 1.2 and 2.1, Shatter 0.2 and 1.6, the five-piece 0.7 and 2.1. As today the kit held 27.2.", "The lines sized up half way: chill 9% a second up to 55%, a 2.5 second freeze every 5 seconds, Shatter at 50% within 150 px, a frozen mutant under 20% health breaks.", "What it lacked was fuel. The gun fired a fifth of the time, and with bigger lines alone it stuck at 33.5 whatever else was added. Rendering, a death with Lard on it puts fuel back, lifts the half-way kit to 35.5. With Greased Feed or Slick instead it held about 29 (two seeds).", "On Napalm it was uneven: 33.5 at the balanced place against 36 to 42 at the health place. On Lard it is even.", "Two seeds, little or nothing: Greased Feed 0.7, Slick 0.5, Tar Pit on Napalm 0.2 at the balanced place and 6 at the health place, a kill putting fuel back on Napalm."], "qs": [{"id": "B1", "t": "The Warden's rules", "ctx": "Freezer 2: the chill. 3: the freeze. 4: Shatter. Five: as today. All at the half-way sizes.", "opts": [{"id": "take", "label": "Take these four, as sized", "desc": "On the target at 35.5 with Rendering.", "rec": true}, {"id": "note", "label": "Change something (in the note)", "desc": "", "rec": false}]}, {"id": "B2", "t": "The Warden's fuel and its keystone", "ctx": "Its fuel now rests on one exotic, and it has no keystone.", "opts": [{"id": "key", "label": "I draft and fly a keystone that feeds it, so the exotic is a choice again", "desc": "Then the kit is sized again around it.", "rec": true}, {"id": "exo", "label": "Leave it: Rendering is the Warden's exotic, and the keystone is drafted on its own", "desc": "", "rec": false}, {"id": "note", "label": "Your idea (in the note)", "desc": "", "rec": false}]}]}, {"id": "C", "title": "What comes next", "chip": "Next", "label": "Where it stands", "intro": ["Twelve of fifteen archetypes have a kit on the target."], "today": ["Since survey 14: Kick keeps its stacks and cannot stun the same mutant again for 2 seconds. The Flash is back on the target at 35.3 and the Hunter at 35.1. The Spreader's Carrier sits on the chassis, where it costs nothing.", "Still open: the Detonator's five-piece and exotic, Contagion, Gusher, the Flash's own behavior and pilot.", "Left: Target (Breaker) and Two fuels (Reactor, Combo)."], "qs": [{"id": "C1", "t": "The next family", "ctx": "Flown first, then surveyed.", "opts": [{"id": "target", "label": "Target: the Breaker", "desc": "One archetype. Two fuels and its 42 pair effects come last.", "rec": true}, {"id": "two", "label": "Two fuels: the Reactor and the Combo", "desc": "", "rec": false}]}, {"id": "C2", "t": "Anything else", "text": true, "ctx": "A piece to try, a number that looks wrong."}]}];
var KEY="mmm-archetypes15-survey-v1", DOC="survey/archetypes15", NAME="Archetype survey 15";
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
      if(op.mock){var mk=el("span","mock");mk.innerHTML=op.mock;ob.appendChild(mk);}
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
