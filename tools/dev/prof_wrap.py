# Dev only (v0.9.84): time functions of scripts/autoload/game_state.gd without touching them by hand.
#   python3 tools/dev/prof_wrap.py goal_plan plan_for_ad _wearable ...
# Each named function is renamed name__p and a wrapper with its name adds the time and the call count to
# GameState.PF ({name: [usec, calls]}); dev/deep_soak.gd prints the top of it for every slow frame.
# The times include the functions called (a function that calls itself is counted twice over).
# ALWAYS undo it before any other edit or a commit:  python3 tools/dev/prof_unwrap.py
import re,sys
p='scripts/autoload/game_state.gd'
names=sys.argv[1:]
s=open(p).read()
def split_params(ps):
    out=[];d=0;cur=''
    for ch in ps:
        if ch in '([{': d+=1
        if ch in ')]}': d-=1
        if ch==',' and d==0:
            out.append(cur);cur=''
        else: cur+=ch
    if cur.strip(): out.append(cur)
    return [re.split(r'[:=]',x.strip())[0].strip() for x in out]
add=[]
for n in names:
    m=re.search(r'^func %s\((.*)\)( -> ([\w\[\], ]+))?:\s*(#.*)?$'%re.escape(n),s,re.M)
    if not m:
        print('miss',n);continue
    ps=m.group(1);ret=m.group(3)
    args=', '.join(split_params(ps))
    s=s[:m.start()]+('func %s__p(%s)%s:'%(n,ps,m.group(2) or ''))+s[m.end():]
    if ret and ret!='void':
        add.append('func %s(%s) -> %s:\n\tvar __t := Time.get_ticks_usec()\n\tvar __r: %s = %s__p(%s)\n\t_pf("%s", __t)\n\treturn __r\n'%(n,ps,ret,ret,n,args,n))
    else:
        add.append('func %s(%s)%s:\n\tvar __t := Time.get_ticks_usec()\n\t%s__p(%s)\n\t_pf("%s", __t)\n'%(n,ps,m.group(2) or '',n,args,n))
s+='\n\nvar PF := {}\nfunc _pf(n: String, t0: int) -> void:\n\tvar e: Array = PF.get(n, [0, 0])\n\te[0] += Time.get_ticks_usec() - t0\n\te[1] += 1\n\tPF[n] = e\n\n'+'\n'.join(add)
open(p,'w').write(s)
