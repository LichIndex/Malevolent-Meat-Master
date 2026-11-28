import re
s=open('/home/claude/survey_four/index.html').read()
CSS='''
.mock,.omock{margin:10px 0 2px 0}
.q>.mock{margin-left:36px}
.hud{font:700 11px/1.25 ui-monospace,Menlo,Consolas,monospace;letter-spacing:.04em;text-transform:uppercase;color:#e8dfcf;background:#141c26;border:2px solid #b06a2c;border-radius:4px;box-shadow:inset 0 0 0 1px #3a2413,0 2px 6px rgba(0,0,0,.35);padding:8px 9px;width:268px;max-width:100%;box-sizing:border-box}
.hud.wide{width:560px}
.hud .hd{display:flex;justify-content:space-between;align-items:baseline;margin-bottom:6px;color:#f1c27a}
.hud .hd b{font-size:15px;color:#fff}
.hud .tabs span{padding:1px 5px;border:1px solid #5a4630;margin-left:3px;color:#9a8f80}.hud .tabs span.on{background:#b06a2c;color:#141c26;border-color:#b06a2c}
.hud .row{position:relative;height:17px;margin:2px 0;background:#0d131b;overflow:hidden}
.hud .row i{position:absolute;left:0;top:0;bottom:0;opacity:.85}
.hud .row i.b2{top:auto;height:4px;background:#fff!important;opacity:.9}
.hud .row span{position:relative;display:flex;justify-content:space-between;padding:2px 5px;text-shadow:0 1px 0 #000,0 0 3px #000}
.hud .strip{display:flex;height:14px;margin:4px 0 6px;background:#0d131b}.hud .strip i{display:block;height:100%}
.hud .lg{display:flex;justify-content:space-between;margin:1px 0}.hud .lg em{display:inline-block;width:9px;height:9px;margin-right:5px;vertical-align:-1px}
.hud .big{font-size:26px;color:#fff;line-height:1}.hud .dim{color:#9a8f80}
.hud svg{display:block;width:100%;height:34px;margin:4px 0}
.hud .cols{display:flex;gap:14px}.hud .cols>div{flex:1;min-width:0}
.hud .loot{color:#e8dfcf;margin-bottom:0}
.stackhud{display:flex;flex-direction:column;gap:6px;width:268px;max-width:100%}
@media (max-width:640px){.q>.mock{margin-left:0}.hud.wide{width:100%}.hud .cols{flex-direction:column;gap:8px}}
'''
s=s.replace('</style>',CSS+'</style>',1)
s=s.replace('  if(q.ctx)card.appendChild(el("p","ctx",q.ctx));','  if(q.ctx)card.appendChild(el("p","ctx",q.ctx));\n  if(q.mock){var mk=el("div","mock");mk.innerHTML=q.mock;card.appendChild(mk);}',1)
s=s.replace('      if(op.desc)ob.appendChild(el("span","od",op.desc));','      if(op.desc)ob.appendChild(el("span","od",op.desc));\n      if(op.mock){var om=el("div","omock");om.innerHTML=op.mock;ob.appendChild(om);}',1)
JS=open('sections.js').read()
i=s.index('var SECTIONS = ['); j=s.index('\n];',i)+3
s=s[:i]+JS+s[j:]
s=s.replace('<title>Four Decisions Survey</title>','<title>DPS Meter Survey</title>').replace('<h1>Four decisions, then a long night in the lab</h1>','<h1>A damage meter for the fight</h1>')
a=s.index('<p class="lede">'); b=s.index('</p>',a)
s=s[:a]+'<p class="lede">The DAMAGE text on the result screen becomes a meter with bars, shown under the loot readout during the fight and again at the end. Below are four looks for the fight and three for the end. The numbers in the pictures are made up.'+s[b:]
s=s.replace('KEY="mmm-four0970-survey-v1", DOC="survey/four0970"','KEY="mmm-dps0971-survey-v1", DOC="survey/dps0971"')
open('index.html','w').write(s)
print(len(re.findall(r'\{id:"[A-E]\d+"',s)))
