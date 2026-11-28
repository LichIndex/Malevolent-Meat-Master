#!/usr/bin/env python3
"""testcut.py FILE name [name...]   remove test sections: the function and its call line(s) "\t[await ]name()"."""
import re, sys, subprocess
path=sys.argv[1]; names=sys.argv[2:]
subprocess.run([sys.executable,'/home/claude/tools/gdcut.py',path]+names,check=True)
L=open(path).read().split('\n')
out=[l for l in L if not any(re.fullmatch(r'\t+(await )?%s\(\)(\s*#.*)?' % re.escape(n), l) for n in names)]
open(path,'w').write('\n'.join(out))
print(path, 'cut', len(L)-len(out), 'call lines')
