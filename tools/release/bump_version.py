#!/usr/bin/env python3
"""Bump the build from one version to the next: project.godot, the save folder and file, the list
of older saves, and the main menu's footer.
  python3 tools/release/bump_version.py 0.9.99 1.0.0 "RELEASE" "Description..."
The description is put in front of project.godot's."""
import re, sys
old, new, footer, desc = sys.argv[1:5]
o, n = old.replace('.', ''), new.replace('.', '')
p = open('project.godot', encoding='utf-8').read()
p = p.replace('Malevolent Meat Master v%s"' % old, 'Malevolent Meat Master v%s"' % new)
p = p.replace('config/description="', 'config/description="v%s: %s ' % (new, desc.replace('"', "'")), 1)
p = p.replace('MalevolentMeatMaster_v%s' % o, 'MalevolentMeatMaster_v%s' % n)
open('project.godot', 'w', encoding='utf-8').write(p)
g = open('scripts/autoload/game_state.gd', encoding='utf-8').read()
g = g.replace('meatmaster_v%s_save.json"' % o, 'meatmaster_v%s_save.json"' % n, 1)
m = re.search(r'const OLD_SAVES := \[\n', g)
g = g[:m.end()] + '\t["v%s", "MalevolentMeatMaster_v%s", "meatmaster_v%s_save.json", 3, 3],\n' % (old, o, o) + g[m.end():]
open('scripts/autoload/game_state.gd', 'w', encoding='utf-8').write(g)
mm = open('scenes/main_menu.tscn', encoding='utf-8').read()
mm = re.sub(r'text = "v%s  ·  [^"]*"' % re.escape(old), 'text = "v%s  ·  %s"' % (new, footer), mm)
open('scenes/main_menu.tscn', 'w', encoding='utf-8').write(mm)
print('bumped %s -> %s' % (old, new))
