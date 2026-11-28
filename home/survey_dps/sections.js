var CH=[["GUN STACKS","#e8792b",49,9.1],["REACTIONS","#c44fd0",21,3.9],["SET STACKS","#2fb5a0",14,2.6],["BLASTS","#d8433a",9,1.7],["EXOTIC","#e6c14a",5,0.9],["OTHER","#7d8894",2,0.4]];
var BOSS=[62,8,20,4,6,0];
function loot(){return '<div class="hud loot">🥩 412 RAW CUTS<br><span class="dim">⚙ 38 &nbsp;◆ 12 &nbsp;🧪 9</span><br>UNSECURED - EXTRACT!</div>';}
function bars(n,o){o=o||{};var h='<div class="hud'+(o.wide?' wide':'')+'"><div class="hd"><span>'+(o.title||'DAMAGE')+(o.tabs?' <span class="tabs"><span class="on">ALL</span><span>BOSS</span></span>':'')+'</span><b>'+(o.total||'18.6K/S')+'</b></div>';
 for(var i=0;i<n;i++){var c=CH[i];var w=Math.round(c[2]/49*100);h+='<div class="row"><i style="width:'+w+'%;background:'+c[1]+'"></i>'+(o.dual?'<i class="b2" style="width:'+Math.round(BOSS[i]/62*100)+'%"></i>':'')+'<span><span>'+c[0]+'</span><span>'+(o.nums==='pct'?c[2]+'%':c[3]+'K &nbsp;'+c[2]+'%')+'</span></span></div>';}
 return h+(o.foot?'<div class="dim" style="margin-top:5px">'+o.foot+'</div>':'')+'</div>';}
function strip(){var h='<div class="hud"><div class="hd"><span>DAMAGE</span><b>18.6K/S</b></div><div class="strip">';CH.forEach(function(c){h+='<i style="width:'+c[2]+'%;background:'+c[1]+'"></i>';});h+='</div>';
 for(var i=0;i<3;i++){h+='<div class="lg"><span><em style="background:'+CH[i][1]+'"></em>'+CH[i][0]+'</span><span>'+CH[i][2]+'%</span></div>';}return h+'</div>';}
function spark(w){return '<svg viewBox="0 0 260 34" preserveAspectRatio="none"><polyline fill="none" stroke="#e8792b" stroke-width="2" points="0,30 20,26 40,27 60,20 80,22 100,14 120,17 140,9 160,12 180,6 200,10 220,4 240,8 260,5"/><line x1="140" y1="0" x2="140" y2="34" stroke="#fff" stroke-dasharray="2 3"/></svg>';}
function mini(){return '<div class="hud"><div class="hd"><span>DAMAGE / S</span><span class="dim">LAST 30 S</span></div><div class="big">18.6K</div>'+spark()+'<div class="lg"><span><em style="background:#e8792b"></em>MOSTLY GUN STACKS</span><span>49%</span></div></div>';}
function under(m){return '<div class="stackhud">'+loot()+m+'</div>';}
function endTwo(){return '<div class="hud wide"><div class="hd"><span>DAMAGE &nbsp;<span class="dim">7:42 &nbsp; 6.9M DEALT</span></span><b>14.9K/S</b></div><div class="cols"><div><div class="dim" style="margin-bottom:3px">THE WHOLE RUN</div>'+rowsOnly(5,CH.map(function(c){return c[2];}))+'</div><div><div class="dim" style="margin-bottom:3px">ON BOSSES &nbsp; 2.1M</div>'+rowsOnly(5,BOSS)+'</div></div></div>';}
function rowsOnly(n,vals){var mx=Math.max.apply(null,vals),h='';for(var i=0;i<n;i++){h+='<div class="row"><i style="width:'+Math.round(vals[i]/mx*100)+'%;background:'+CH[i][1]+'"></i><span><span>'+CH[i][0]+'</span><span>'+vals[i]+'%</span></span></div>';}return h;}
function endBoss(){var h='<div class="hud wide"><div class="hd"><span>DAMAGE &nbsp;<span class="dim">7:42 &nbsp; 6.9M DEALT</span></span><b>14.9K/S</b></div>'+rowsOnly(4,CH.map(function(c){return c[2];}));
 [["BOSS 1 &nbsp; THREAT 5","KILLED IN 0:38","9.8K/S",[70,5,15,6]],["BOSS 2 &nbsp; THREAT 10","KILLED IN 1:12","13.1K/S",[58,12,22,4]],["BOSS 3 &nbsp; THREAT 15","IT KILLED YOU AT 61%","15.4K/S",[61,6,24,3]]].forEach(function(b){
  h+='<div class="lg" style="margin-top:7px"><span>'+b[0]+' &nbsp;<span class="dim">'+b[1]+'</span></span><span>'+b[2]+'</span></div><div class="strip" style="height:9px;margin:2px 0">';b[3].forEach(function(v,i){h+='<i style="width:'+v+'%;background:'+CH[i][1]+'"></i>';});h+='</div>';});
 return h+'</div>';}
function endLine(){return '<div class="hud wide"><div class="hd"><span>DAMAGE &nbsp;<span class="dim">7:42 &nbsp; 6.9M DEALT</span></span><b>PEAK 22.4K/S</b></div><svg viewBox="0 0 520 60" preserveAspectRatio="none" style="height:60px"><polyline fill="none" stroke="#e8792b" stroke-width="2" points="0,56 40,50 80,46 120,30 150,44 190,38 230,24 270,36 310,30 350,14 390,22 430,10 470,16 520,6"/><g stroke="#fff" stroke-dasharray="2 3"><line x1="110" y1="0" x2="110" y2="60"/><line x1="225" y1="0" x2="225" y2="60"/><line x1="345" y1="0" x2="345" y2="60"/></g></svg><div class="dim" style="margin:-2px 0 5px">▏BOSS 1 &nbsp;&nbsp; ▏BOSS 2 &nbsp;&nbsp; ▏BOSS 3</div>'+rowsOnly(4,CH.map(function(c){return c[2];}))+'</div>';}
function om(id,label,desc,rec,mock){var x=o(id,label,desc,rec);x.mock=mock;return x;}
var SECTIONS = [
{id:"A",title:"The meter during the fight",chip:"In the fight",
 intro:["It sits under the loot readout at the top right and updates through the fight. Each picture shows the loot readout with the meter under it, at the size it would be on a 1080p screen."],
 today:["The game already counts every point of damage by how it landed, and separately what bosses took. No new counting is needed for any of these.","Channels: gun stacks, set stacks, exotic stacks, reaction stacks, gear stacks, spread stacks, Flashpoint, blasts, reactions, the exotic's own hits, the set's own hits, gear, overkill."],
 qs:[
 {id:"A1",t:"Which look?",opts:[
  om("bars","Bars, one a channel","The classic meter: longest bar on top, the name on it, damage a second and share at the right.",true,under(bars(5))),
  om("dual","Bars with the boss marked","The same, and a thin white line in each bar shows that channel's share of what the boss is taking.",false,under(bars(5,{dual:true,tabs:true}))),
  om("strip","One strip and a short legend","Smallest. One bar cut into colours, and the top three named.",false,under(strip())),
  om("mini","A number and a trace","The damage a second as a big number, its last 30 seconds as a line, and the top channel named.",false,under(mini()))]},
 {id:"A2",t:"What is a bar?",opts:[
  o("channel","A channel: how the damage landed","What the pictures show. It answers 'what is my build doing'.",true),
  o("fuel","A fuel: one bar a tank, in the fuel's colour","It answers 'which tank is doing the work'. Needs a little new counting."),
  o("both","Channels, and a key flips it to fuels")]},
 {id:"A3",t:"What does the number mean?",opts:[
  o("mix","Bars show the share of the whole fight; the number at the top is damage a second over the last 5 s","The bars stay steady and the number moves.",true),
  o("now","Everything over the last 5 s","Lively. Bars jump around as channels fire."),
  o("fight","Everything over the whole fight","Calm. A late change in what you are doing barely shows.")]},
 {id:"A4",t:"When a boss is on the field",opts:[
  o("switch","The meter switches to what the boss is taking, and its title says so","Bosses decide the run, so this is the reading that matters then.",true),
  o("mark","Keep the whole-fight meter and mark the boss's share in each bar (the second picture)"),
  o("tab","Two tabs, ALL and BOSS; a key flips them"),
  o("none","Nothing special during the fight; bosses are shown at the end")]},
 {id:"A5",t:"How many bars?",opts:[
  o("five","The top five, and the rest as OTHER","",true),
  o("three","The top three"),
  o("all","Every channel that has dealt anything")]},
 {id:"A6",t:"Showing and hiding it",many:true,opts:[
  o("key","A key shows and hides it, and the game remembers","",true),
  o("small","Hidden while the HUD is in SMALL mode","",true),
  o("setting","A setting for it on the Settings page"),
  o("always","Always shown, no switch")]}
 ]},
{id:"B",title:"The meter at the end",chip:"At the end",
 intro:["The same meter, stopped, on the result screen. There is room there for more."],
 today:["The result screen has two text lines today: DAMAGE and ON BOSSES."],
 qs:[
 {id:"B1",t:"Which look?",opts:[
  om("two","Two meters side by side: the whole run, and on bosses","Side by side in the game; this page stacks them on a narrow screen.",true,endTwo()),
  om("boss","The run's bars, then one strip for each boss","Says how each boss fight went and which one ended the run.",false,endBoss()),
  om("line","Damage a second across the run, bosses marked, then the bars","Needs the game to keep a sample every few seconds.",false,endLine())]},
 {id:"B2",t:"The two text lines",opts:[
  o("drop","Remove them; the meter replaces them","",true),
  o("keep","Keep them under the meter")]},
 {id:"B3",t:"Numbers at the end",many:true,opts:[
  o("total","Total damage dealt","",true),
  o("avg","Average damage a second","",true),
  o("peak","Peak damage a second, and when"),
  o("over","Damage wasted on mutants already dead (overkill), as its own figure")]},
 {id:"B4",t:"Elsewhere",many:true,opts:[
  o("none","Only the fight and the result screen","",true),
  o("journal","The career journal keeps each run's meter"),
  o("crew","The crew's run reports show theirs"),
  o("best","The Loadout tab shows the meter from your last run with the kit you are wearing")]}
 ]},
{id:"C",title:"Small things",chip:"Details",
 intro:["Choices that are easier to make now than to change later."],
 today:["The meter would be drawn by the game, in the HUD's own font and frame. The pictures here are close, not exact."],
 qs:[
 {id:"C1",t:"Colours",opts:[
  o("fixed","Each channel has its own colour, always the same","You learn them once: orange is the gun, purple is reactions.",true),
  o("fuel","Stacks take the colour of the fuel that placed them; the rest have fixed colours")]},
 {id:"C2",t:"The Shoggoth's fights",opts:[
  o("same","The same meter, whoever is firing","",true),
  o("off","Hidden while the Shoggoth flies")]},
 {id:"C3",t:"Anything else about the meter",text:true,ctx:"Something from a meter you liked, something that annoys you about them."}
 ]}
];
