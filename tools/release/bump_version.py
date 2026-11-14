#!/usr/bin/env python3
"""Bump the build from one version to the next: project.godot, the save folder and file, the list
of older saves, the main menu's footer, and every test's list of builds it still holds for.
  python3 tools/release/bump_version.py 0.9.45 0.9.46 "THE LOOT FILTER" "The loot filter, rebuilt as rules. ..."
The description is put in front of project.godot's. The new build's own test, the README section and
the guide's lines are written by hand."""
import glob, re, sys
old, new, footer, desc = sys.argv[1:5]
o, n = old.replace('.', ''), new.replace('.', '')
def bump(s):
    def rep(m):
        body = m.group(1); items = re.findall(r'"[^"]*"', body)
        if not items: return m.group(0)
        last = items[-1]
        if old in last or ('_v' + o) in last:
            return '[' + body + ', ' + last.replace(old, new).replace('v' + o, 'v' + n) + ']'
        return m.group(0)
    return re.sub(r'\[((?:"[^"\]]*"(?:,\s*)?)+)\]', rep, s)
k = 0
for f in glob.glob('tests/*.gd'):
    if f.endswith('v%s_test.gd' % n): continue
    s = open(f).read(); t = bump(s)
    # the build before is offered first: a list ending at the version before `old` gains `old`
    prev = re.findall(r'OLD_SAVES\[0\]\[0\]\) in \[[^\]]*\]', t)
    for pm in prev:
        if not pm.endswith('"v%s"]' % old):
            t = t.replace(pm, pm[:-1] + ', "v%s"]' % old)
    if t != s: open(f, 'w').write(t); k += 1
p = open('project.godot').read()
p = p.replace('Malevolent Meat Master v%s"' % old, 'Malevolent Meat Master v%s"' % new)
p = p.replace('config/description="', 'config/description="v%s: %s ' % (new, desc.replace('"', "'")), 1)
p = p.replace('MalevolentMeatMaster_v%s' % o, 'MalevolentMeatMaster_v%s' % n)
open('project.godot', 'w').write(p)
g = open('scripts/autoload/game_state.gd').read()
g = g.replace('meatmaster_v%s_save.json"' % o, 'meatmaster_v%s_save.json"' % n, 1)
m = re.search(r'const OLD_SAVES := \[\n', g)
g = g[:m.end()] + '\t["v%s", "MalevolentMeatMaster_v%s", "meatmaster_v%s_save.json", 3, 3],\n' % (old, o, o) + g[m.end():]
open('scripts/autoload/game_state.gd', 'w').write(g)
mm = open('scenes/main_menu.tscn').read()
mm = re.sub(r'text = "v%s  ·  [^"]*"' % re.escape(old), 'text = "v%s  ·  %s"' % (new, footer), mm)
open('scenes/main_menu.tscn', 'w').write(mm)
print('tests bumped', k)
