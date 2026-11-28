var SECTIONS = [
{id:"A",title:"A boss clause for each mutation",chip:"Mutations",
 intro:["You asked for each mutation to keep its crowd effect and gain a clause that matters against big targets. Spreading has its clause already (one jump always lands on a boss; +1.5 threat on five builds, uneven: +6 on one, a little under zero on three). Fixated is left alone. These are the other six. Nothing here is built yet."],
 today:["On finished builds all six are worth between -0.4 and +0.3 threat today.","Fixated, the one that pays, is worth +1.1 on average and +3.5 at best. That is the size to aim for.","Three proposals reuse Spreading's idea: send it to the boss."],
 qs:[
 {id:"A1",t:"Toxic",ctx:"Today: a kill leaves a cloud that burns 2 stacks a tick for 2 s within 70 px.",
  opts:[o("boss","With a boss on the field the cloud forms on the boss instead","",true),o("both","A cloud where the mutant died and a second one on the boss"),o("big","The cloud burns three times as hard on elites and bosses that stand in it"),o("leave","Leave Toxic as it is")]},
 {id:"A2",t:"Volatile",ctx:"Today: a burning kill explodes for 10% of that mutant's health on what is near.",
  opts:[o("pct","A boss or elite caught in a blast also loses a small share of its own health","I fit the share in the lab; 0.5% is the starting point.",true),o("boss","With a boss on the field every blast goes off on the boss"),o("armor","The blast strips shield and armor from elites and bosses at triple strength"),o("leave","Leave Volatile as it is")]},
 {id:"A3",t:"Overkill",ctx:"Today: damage past a kill carries to the nearest burning mutant.",
  opts:[o("boss","With a boss on the field it carries to the boss","",true),o("elite","It carries to the toughest burning mutant in reach, boss or not"),o("double","It carries at double strength when it lands on an elite or boss"),o("leave","Leave Overkill as it is")]},
 {id:"A4",t:"Chilling",ctx:"Today: burning mutants are slowed 20%.",
  opts:[o("bite","A chilled boss or elite also bites slower, by the same 20%","The first mutation that would make you tougher, not hit harder.",true),o("take","A chilled boss or elite takes more from everything"),o("stall","A chilled boss stops for a moment each time it is lit again (with a cooldown)"),o("leave","Leave Chilling as it is")]},
 {id:"A5",t:"Marked",ctx:"Today: hitting an elite marks it, and every stack on it deals +25% for 5 s. Bosses are elites, so it already has its boss clause. It does nothing because the +25% is added to a pile of other bonuses.",
  opts:[o("mult","Make the mark a true multiplier: marked means x1.25 after everything else","The same repair Cracked Open needed.",true),o("grow","The mark grows the longer you keep an elite marked"),o("leave","Leave Marked as it is")]},
 {id:"A6",t:"Pent-Up",ctx:"Today: each second you are not firing charges the next burst, +20% up to +100%, spent over the next 30 units.",
  opts:[o("long","Against a boss the charge lasts three times as long (90 units)","",true),o("boss","The charge only spends on elites and bosses; the crowd does not use it up"),o("big","The cap doubles while a boss is on the field"),o("leave","Leave Pent-Up as it is")]},
 {id:"A7",t:"How strong should a clause be?",
  opts:[o("fixated","About what Fixated is worth: +1 on average on builds that suit it","",true),o("small","Smaller: noticeable in the lab, never a reason to pick a part"),o("big","Bigger: a mutation should be worth hunting for (+2 to +3)")]},
 {id:"A8",t:"Spreading's clause is uneven",ctx:"+6.2 and +3.4 on two builds, -0.3 to -0.9 on three (two seeds, so the small minuses may be noise).",
  opts:[o("more","Fly it on all 36 builds and more seeds before deciding anything","",true),o("keep","Keep it as it is"),o("tame","Cap what a boss can take from it so no build gets +6")]},
 {id:"A9",t:"Where should mutations be tested?",many:true,
  opts:[o("t5","Finished T5 builds, all 36","",true),o("t3","T3 and T4 kits too, where one part is more of the build","",true),o("boss","Bosses off as well, to see what the clause costs or adds in the crowd")]}
 ]},
{id:"B",title:"The 25 mechanics nothing gives",chip:"Orphans",
 intro:["Each of these still works in a fight, and nothing in the game gives it. My recommendation: seven are good rules that reward how you fire or matter against big targets, so they should find a home; four belong to keystones you asked to have replaced, so they can go; the rest are harmless and can stay, marked unused. Two more (Primer bonus, Leftovers wait) are just numbers for another rule and follow it."],
 today:["Deleting one removes its code and its tests. Old saves are safe: no part carries any of these.","'Find it a home' does not pick the home. The last question in this section asks where."],
 qs:[
 
