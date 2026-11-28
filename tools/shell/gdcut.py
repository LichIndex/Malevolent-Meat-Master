#!/usr/bin/env python3
"""gdcut.py FILE name [name...]   remove top-level functions (and their doc comments) from a GDScript file.
   gdcut.py --list FILE pattern    list top-level functions whose name matches the regex."""
import re, sys

def cut(path, names):
    L = open(path).read().split('\n')
    out_missing = []
    for name in names:
        idx = [i for i, l in enumerate(L) if re.match(r'(static )?func %s\(' % re.escape(name), l)]
        if len(idx) != 1:
            out_missing.append((name, len(idx)))
            continue
        i = idx[0]
        a = i
        while a > 0 and (L[a - 1].startswith('##') or (L[a - 1].startswith('#') and not L[a - 1].startswith('# ---') and not L[a - 1].startswith('# ==='))):
            a -= 1
        b = i + 1
        while b < len(L) and (L[b] == '' or L[b][0] in '\t '):
            b += 1
        # keep the blank lines structure: drop the block and the blank lines after it
        while a > 0 and L[a - 1] == '' and b < len(L) and (b - 1 >= 0 and L[b - 1] == ''):
            break
        L[a:b] = []
    open(path, 'w').write('\n'.join(L))
    for n, c in out_missing:
        print("NOT CUT %s (%d matches)" % (n, c))

if __name__ == '__main__':
    if sys.argv[1] == '--list':
        pat = re.compile(sys.argv[3])
        for i, l in enumerate(open(sys.argv[2]).read().split('\n')):
            m = re.match(r'(static )?func (\w+)\(', l)
            if m and pat.search(m.group(2)):
                print(i + 1, m.group(2))
    else:
        cut(sys.argv[1], sys.argv[2:])
