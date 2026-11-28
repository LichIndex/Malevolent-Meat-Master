import json,re
o=json.load(open('/tmp/orph.json'))
home={"deadeye","deadeye_pause","anvil","primer_units","dregs","slowed_bonus","shatter"}
dele={"afterburner","blood_line","blood_mult","ring_radius"}
skip={"primer_bonus","leftovers_cd"}
js=json.dumps
qs=[];n=0
for x in o:
    if x['id'] in skip: continue
    n+=1
    rec='home' if x['id'] in home else ('delete' if x['id'] in dele else 'keep')
    extra=""
    if x['id']=="primer_units": extra=" (Primer bonus is its number and goes with it.)"
    if x['id']=="leftovers": extra=" (Leftovers wait is its number and goes with it.)"
    if x['id'] in dele: extra=" From a keystone you asked to have replaced with something totally different."
    t=lambda k: 'true' if rec==k else 'false'
    qs.append('{id:"B%d",t:%s,ctx:%s,opts:[o("home","Find it a home","On a mutation, an exotic or a set.",%s),o("keep","Keep it, marked unused","",%s),o("delete","Delete it","",%s)]}'%(n,js(x['label']),js(x['desc']+extra),t('home'),t('keep'),t('delete')))
orph=",\n ".join(qs)
S=open('head.js').read()+orph+open('tail.js').read()
s=open('/home/claude/survey_open/index.html').read()
i=s.index('var SECTIONS = ['); j=s.index('\n];',i)+3
s=s[:i]+S+s[j:]
s=s.replace('<title>Open Items Survey</title>','<title>Four Decisions Survey</title>').replace('<h1>What is left, and how to handle it</h1>','<h1>Four decisions, then a long night in the lab</h1>')
a=s.index('<p class="lede">'); b=s.index('</p>',a)
s=s[:a]+"<p class=\"lede\">What v0.9.69 left waiting on you: a boss clause for six mutations, the 25 mechanics nothing gives, Refine's step up to Malevolent, and Cracked Open. The last section sets how far I go with testing while you sleep."+s[b:]
s=s.replace('KEY="mmm-open0969-survey-v1", DOC="survey/open0969"','KEY="mmm-four0970-survey-v1", DOC="survey/four0970"')
open('index.html','w').write(s)
print(len(re.findall(r'\{id:"[A-E]\d+"',s)), n)
