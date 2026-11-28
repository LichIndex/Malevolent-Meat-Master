#!/usr/bin/env python3
"""build.py: writes index.html, the fifth archetype survey (the same page as the earlier surveys)."""
import json, sys
sys.path.insert(0, "/home/claude/arche/survey5")
from sections import SECTIONS

TITLE = "Play archetypes: the Blanket's kit, and the Stacker in the lab"
KICKER = 'Malevolent Meat Master · after v0.9.99 · built in the lab only, nothing released'
H1 = "The Blanket's kit, and the Stacker in the lab"
LEDE = ("Survey 4 agreed the Stacker's kit and sent it to the lab. Sections A to C are the second kit, the Blanket's: Whole Hog's four lines, a keystone, three exotics, two behaviors and a pilot. Section D is what the lab found when it built the Stacker, and it needs one change to the kit you agreed. The sheet \"Play archetypes: the rubric\" has both on its Blanket kit and Stacker lab tabs. The recommended answer is marked on every question, and every question takes a note.")
KEY, DOC, NAME = "mmm-archetypes5-survey-v1", "survey/archetypes5", "Archetype survey 5"

CSS = r'''
:root{
  --bg:#f3ede4; --surface:#fffaf3; --surface-2:#f8f1e7; --ink:#1f1a15; --ink-2:#5a4f46; --ink-3:#85786c;
  --line:#e1d6c8; --line-2:#cfc1b0; --accent:#b8421a; --accent-ink:#ffffff; --accent-soft:#f9e2d5;
  --rec:#2c6e45; --rec-soft:#dfefe4; --warn:#8a5a00; --warn-soft:#f7ebcf;
  --shadow:0 1px 0 rgba(60,40,20,.06),0 2px 10px rgba(60,40,20,.05);
  color-scheme:light; box-sizing:border-box;
  padding-top:env(safe-area-inset-top,0px); padding-bottom:env(safe-area-inset-bottom,0px);
}
@media (prefers-color-scheme:dark){
  :root{
    --bg:#14100d; --surface:#1e1814; --surface-2:#251e19; --ink:#f2e9de; --ink-2:#c4b6a7; --ink-3:#8f8173;
    --line:#342a23; --line-2:#4a3d33; --accent:#ff7b40; --accent-ink:#1a0e07; --accent-soft:#3b2216;
    --rec:#7fd39c; --rec-soft:#1c2e22; --warn:#f0c060; --warn-soft:#352a12;
    --shadow:none; color-scheme:dark;
  }
}
*{box-sizing:border-box}
html{-webkit-text-size-adjust:100%;scroll-padding-top:env(safe-area-inset-top,0px)}
body{margin:0;background:var(--bg);color:var(--ink);font:15px/1.5 "IBM Plex Sans",system-ui,sans-serif}
[hidden]{display:none!important}
.wrap{max-width:820px;margin:0 auto;padding:0 max(16px,env(safe-area-inset-right,0px)) 96px max(16px,env(safe-area-inset-left,0px))}
header.top{padding:36px 0 18px}
.kicker{font:600 12px/1.3 "IBM Plex Sans",sans-serif;letter-spacing:.14em;text-transform:uppercase;color:var(--accent)}
h1{font:800 44px/1 "Big Shoulders Display",sans-serif;letter-spacing:.01em;margin:10px 0 12px;text-transform:uppercase;text-wrap:balance}
.lede{color:var(--ink-2);margin:0 0 10px;max-width:64ch}
.howto{display:flex;flex-wrap:wrap;gap:6px 18px;color:var(--ink-3);font-size:13px;margin-top:12px}
.howto b{color:var(--ink-2);font-weight:600}
.bar{position:sticky;top:0;z-index:5;background:color-mix(in srgb,var(--bg) 92%,transparent);backdrop-filter:blur(6px);-webkit-backdrop-filter:blur(6px);border-bottom:1px solid var(--line);margin:0 calc(-1 * max(16px,env(safe-area-inset-left,0px)));padding:10px max(16px,env(safe-area-inset-left,0px)) 8px}
.bar-row{display:flex;align-items:center;gap:12px;flex-wrap:wrap}
.prog{flex:1 1 200px;min-width:160px}
.prog-txt{font-size:13px;color:var(--ink-2);display:flex;justify-content:space-between;gap:8px}
.prog-txt b{color:var(--ink);font-weight:600}
.track{height:6px;border-radius:3px;background:var(--line);margin-top:5px;overflow:hidden}
.fill{height:100%;width:0;background:var(--accent);border-radius:3px;transition:width .25s}
.status{font-size:12px;color:var(--ink-3);display:flex;align-items:center;gap:6px}
.dot{width:8px;height:8px;border-radius:50%;background:var(--ink-3);flex:0 0 auto}
.status[data-s="saved"] .dot{background:var(--rec)}
.status[data-s="pending"] .dot{background:var(--warn)}
.status[data-s="error"] .dot,.status[data-s="local"] .dot{background:var(--accent)}
.btn{font:600 13px/1 "IBM Plex Sans",sans-serif;border:1px solid var(--line-2);background:var(--surface);color:var(--ink);border-radius:8px;padding:8px 12px;cursor:pointer;min-height:36px}
.btn:hover{border-color:var(--ink-3)}
.btn.primary{background:var(--accent);border-color:var(--accent);color:var(--accent-ink)}
.btn:focus-visible,.chip:focus-visible,.opt input:focus-visible+.ob{outline:2px solid var(--accent);outline-offset:2px}
.chips{display:flex;gap:6px;overflow-x:auto;margin-top:8px;padding-bottom:2px;scrollbar-width:none}
.chips::-webkit-scrollbar{display:none}
.chip{flex:0 0 auto;font:500 12px/1 "IBM Plex Sans",sans-serif;border:1px solid var(--line);background:var(--surface);color:var(--ink-2);border-radius:999px;padding:7px 10px;cursor:pointer;white-space:nowrap}
.chip b{font-weight:600;color:var(--ink)}
.chip.done{border-color:var(--rec);color:var(--rec)}
.chip.done b{color:var(--rec)}
section.sec{margin-top:40px}
.sec-head{display:flex;align-items:baseline;gap:12px;border-bottom:2px solid var(--ink);padding-bottom:6px}
.sec-letter{font:800 30px/1 "Big Shoulders Display",sans-serif;color:var(--accent)}
.sec-head h2{font:800 28px/1.05 "Big Shoulders Display",sans-serif;text-transform:uppercase;margin:0;letter-spacing:.01em}
.sec-intro{color:var(--ink-2);margin:12px 0 0;max-width:68ch}
.sec-intro p{margin:0 0 8px}
.today{margin-top:12px;border-left:3px solid var(--warn);background:var(--warn-soft);padding:10px 12px;border-radius:0 8px 8px 0;font-size:13.5px;color:var(--ink)}
.today b{display:block;font-size:11.5px;letter-spacing:.08em;text-transform:uppercase;color:var(--warn);margin-bottom:4px}
.today ul{margin:0;padding-left:18px}
.today li{margin:2px 0}
.q{background:var(--surface);border:1px solid var(--line);border-radius:12px;padding:16px 16px 14px;margin-top:14px;box-shadow:var(--shadow);scroll-margin-top:120px}
.q.answered{border-color:var(--line-2)}
.qh{display:flex;gap:10px;align-items:baseline}
.qid{font:600 12px/1 "IBM Plex Sans",sans-serif;color:var(--ink-3);min-width:26px}
.q h3{margin:0;font-size:16px;line-height:1.35;font-weight:600}
.q .ctx{margin:6px 0 0 36px;color:var(--ink-2);font-size:14px}
.q .multi{display:inline-block;margin-left:6px;font-size:11px;font-weight:600;color:var(--ink-3);text-transform:uppercase;letter-spacing:.06em}
.check{margin-left:auto;font-size:12px;color:var(--rec);font-weight:600;white-space:nowrap;visibility:hidden}
.q.answered .check{visibility:visible}
.body{margin-left:36px}
.opts{display:grid;gap:8px;margin-top:12px}
.opt{display:block;position:relative;cursor:pointer}
.opt input{position:absolute;opacity:0;width:1px;height:1px}
.ob{display:block;border:1px solid var(--line);border-radius:10px;padding:10px 12px 10px 38px;background:var(--surface-2);transition:border-color .12s,background .12s;position:relative}
.ob::before{content:"";position:absolute;left:12px;top:13px;width:16px;height:16px;border:2px solid var(--line-2);border-radius:50%;background:var(--surface)}
.opt.many .ob::before{border-radius:4px}
.opt:hover .ob{border-color:var(--ink-3)}
.opt input:checked+.ob{border-color:var(--accent);background:var(--accent-soft)}
.opt input:checked+.ob::before{border-color:var(--accent);background:var(--accent);box-shadow:inset 0 0 0 3px var(--surface)}
.opt.many input:checked+.ob::before{box-shadow:none;background:var(--accent) url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%3E%3Cpath d='M3.5 8.5l3 3 6-7' fill='none' stroke='white' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'/%3E%3C/svg%3E") center/12px no-repeat}
.ol{font-weight:600;display:inline}
.rec{display:inline-block;margin-left:8px;font:600 10.5px/1 "IBM Plex Sans",sans-serif;letter-spacing:.06em;text-transform:uppercase;color:var(--rec);background:var(--rec-soft);border-radius:4px;padding:4px 6px;vertical-align:2px}
.od{display:block;color:var(--ink-2);font-size:13.5px;margin-top:3px}
.mock{display:block;margin-top:10px;background:#16191f;border:1px solid #c98a4b;border-radius:4px;padding:6px;aspect-ratio:16/9;font:600 9px/1.25 ui-monospace,Menlo,monospace;color:#cfd3da;text-transform:uppercase;letter-spacing:.02em;overflow:hidden}
.mock .g{display:grid;gap:5px;height:100%}
.mock .b{border:1px solid #3a4250;border-radius:2px;padding:4px 5px;overflow:hidden;min-width:0;min-height:0;background:#1c2028}
.mock .b>i{display:block;font-style:normal;color:#ffb43b;margin-bottom:3px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mock .b u{display:block;text-decoration:none;height:3px;border-radius:2px;background:#48505e;margin:3px 0}
.mock .b u.s{width:60%} .mock .b u.t{background:#3fd0b0;width:75%} .mock .b u.p{background:#c070ff;width:45%} .mock .b u.h{background:#ff7b40;width:55%} .mock .b u.g{background:#8fe06a;width:80%}
.mock .hd{color:#ffb43b;font-size:10px;display:flex;gap:8px;align-items:center;white-space:nowrap;overflow:hidden}
.mock .hd span{color:#9aa3b0}
.mock .tabs{display:flex;gap:4px} .mock .tabs b{border:1px solid #3a4250;padding:2px 6px;border-radius:2px;font-weight:600;color:#9aa3b0} .mock .tabs b.on{border-color:#ffb43b;color:#ffb43b}
.mock .rig{background:#232a35 radial-gradient(circle at 50% 55%,#5a3a2a 0 18%,transparent 19%);}
.mock .kp{display:flex;gap:5px} .mock .kp .b{flex:1;text-align:center;color:#ff7b40;font-size:11px} .mock .kp .b small{display:block;color:#9aa3b0;font-size:8px}
.tools{display:flex;gap:14px;margin-top:8px}
.link{font-size:12px;color:var(--ink-3);background:none;border:0;padding:6px 0;cursor:pointer;text-decoration:underline;text-underline-offset:2px}
.note-wrap{margin-top:8px}
.note{width:100%;min-height:38px;resize:vertical;font:14px/1.45 "IBM Plex Sans",sans-serif;color:var(--ink);background:var(--surface);border:1px dashed var(--line-2);border-radius:8px;padding:8px 10px}
.note:focus{outline:none;border-style:solid;border-color:var(--accent)}
.note::placeholder{color:var(--ink-3)}
.end{margin-top:40px;background:var(--surface);border:1px solid var(--line);border-radius:12px;padding:18px 16px;box-shadow:var(--shadow)}
.end h2{font:800 26px/1 "Big Shoulders Display",sans-serif;text-transform:uppercase;margin:0 0 8px}
.end p{margin:0 0 12px;color:var(--ink-2)}
.end .row{display:flex;gap:8px;flex-wrap:wrap}
.sent{margin-top:12px;color:var(--rec);font-weight:600;display:none}
.sent.on{display:block}
dialog{border:1px solid var(--line-2);border-radius:12px;background:var(--surface);color:var(--ink);max-width:min(680px,calc(100vw - 32px));width:100%;padding:16px}
dialog::backdrop{background:rgba(0,0,0,.45)}
dialog textarea{width:100%;height:50vh;font:12.5px/1.45 ui-monospace,Menlo,monospace;background:var(--surface-2);color:var(--ink);border:1px solid var(--line);border-radius:8px;padding:10px}
@media (max-width:560px){
  h1{font-size:34px}
  .q .ctx,.body{margin-left:0}
  .q{padding:14px 12px 12px}
}
'''

JS = r'''
(function(){
"use strict";
var SECTIONS = __SECTIONS__;
var KEY=__KEY__, DOC=__DOC__, NAME=__NAME__;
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
'''

def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")

def js(v):
    return json.dumps(v, ensure_ascii=False).replace("<", "\\u003c")

script = JS.replace("__SECTIONS__", js(SECTIONS)).replace("__KEY__", js(KEY)).replace("__DOC__", js(DOC)).replace("__NAME__", js(NAME))
html = f'''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title>{esc(TITLE)}</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Big+Shoulders+Display:wght@700;800&family=IBM+Plex+Sans:wght@400;500;600&display=swap" rel="stylesheet">
<style>{CSS}</style></head><body>
<div class="wrap">
  <header class="top">
    <div class="kicker">{esc(KICKER)}</div>
    <h1>{esc(H1)}</h1>
    <p class="lede">{esc(LEDE)}</p>
    <div class="howto">
      <span><b>Pick one</b> per question</span>
      <span><b>Recommended</b> options are marked</span>
      <span><b>Take the recommendation</b> fills a question in one tap</span>
      <span><b>Notes</b> anywhere</span>
      <span><b>Saves</b> as you go</span>
    </div>
  </header>
  <div class="bar" id="bar">
    <div class="bar-row">
      <div class="prog">
        <div class="prog-txt"><span><b id="pc">0</b> of <b id="pt">0</b> answered</span><span class="status" id="status" data-s="local"><span class="dot"></span><span id="st">Loading…</span></span></div>
        <div class="track"><div class="fill" id="pf"></div></div>
      </div>
      <button class="btn" id="next" type="button">Next unanswered</button>
      <button class="btn" id="savenow" type="button" hidden>Save now</button>
    </div>
    <nav class="chips" id="chips" aria-label="Sections"></nav>
  </div>
  <main id="main"></main>
  <div class="end" id="end">
    <h2>Done?</h2>
    <p>Press the button, then say "done" in the chat. Claude reads your answers from here and redrafts the archetype sheet from them.</p>
    <div class="row">
      <button class="btn primary" id="done" type="button">I'm done: send my answers</button>
      <button class="btn" id="recall" type="button">Take every recommendation I left blank</button>
      <button class="btn" id="copy" type="button">Copy answers as text</button>
    </div>
    <div class="sent" id="sent">Sent. Say "done" in the chat and Claude will pick them up.</div>
  </div>
</div>
<dialog id="dlg">
  <p style="margin:0 0 8px">Your answers as text. Copy them and paste them into the chat.</p>
  <textarea id="dlgt" readonly></textarea>
  <div style="display:flex;justify-content:flex-end;margin-top:10px"><button class="btn" id="dlgc" type="button">Close</button></div>
</dialog>
<script>{script}</script>
</body></html>
'''
open("/home/claude/arche/survey5/index.html", "w").write(html)
open("/home/claude/survey2/_script.js", "w").write(script)
print(len(html))
