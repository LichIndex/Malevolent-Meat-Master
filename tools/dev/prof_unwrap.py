# Dev only (v0.9.84): takes out what tools/dev/prof_wrap.py put into scripts/autoload/game_state.gd.
import re
p='scripts/autoload/game_state.gd'
s=open(p).read()
i=s.find('\n\nvar PF := {}\nfunc _pf(')
if i>=0:
    s=s[:i]
    s=re.sub(r'^func (\w+)__p\(',r'func \1(',s,flags=re.M)
    if not s.endswith('\n'): s+='\n'
    open(p,'w').write(s)
    print('uninstrumented')
assert '__p(' not in s
