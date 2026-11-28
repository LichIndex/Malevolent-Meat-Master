#!/usr/bin/env python3
"""List uses of GameState members (functions, vars, consts, signals) that game_state.gd no longer defines."""
import re, glob, sys, collections
root='/home/claude/malevolent-meat-master/'
src=open(root+'scripts/autoload/game_state.gd').read()
defs=set(re.findall(r'^(?:static )?func (\w+)\(', src, re.M))
defs|=set(re.findall(r'^(?:static )?var (\w+)', src, re.M))
defs|=set(re.findall(r'^const (\w+)', src, re.M))
defs|=set(re.findall(r'^signal (\w+)', src, re.M))
defs|=set(re.findall(r'^enum (\w+)', src, re.M))
node=set("get_tree add_child call set get has_method connect emit_signal queue_free get_node name is_inside_tree process_mode has_signal get_instance_id set_process call_deferred get_parent tr notification is_connected disconnect get_script free has_meta get_meta set_meta get_children propagate_call print_tree reparent".split())
bad=collections.defaultdict(list)
dirs=sys.argv[1:] or ['scripts','dev','tests']
for d in dirs:
    for f in glob.glob(root+d+'/**/*.gd', recursive=True):
        if f.endswith('game_state.gd'): continue
        t=open(f).read()
        uses_g = bool(re.search(r'\bG\s*(?::=|=|: \w+ =)\s*GameState\b', t)) or bool(re.search(r'^var G\b', t, re.M))
        pats=[r'\bGameState\.(\w+)']
        if uses_g: pats.append(r'(?<![\w.])G\.(\w+)')
        for i,l in enumerate(t.split('\n')):
            if l.strip().startswith('#'): continue
            for p in pats:
                for m in re.finditer(p,l):
                    n=m.group(1)
                    if n not in defs and n not in node:
                        bad[n].append('%s:%d'%(f.replace(root,''),i+1))
for n in sorted(bad, key=lambda k:-len(bad[k])):
    print('%-28s %3d  %s'%(n,len(bad[n]),' '.join(bad[n][:6])))
print(len(bad),'dangling names')
