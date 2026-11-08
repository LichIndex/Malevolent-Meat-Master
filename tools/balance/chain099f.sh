#!/bin/bash
# v0.9.9: Backdraft Ring on the Brawlers, Afterburner on the Furnaces (3 seeds), and the lane pass, after chain E
OUT=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/tasks/b6w0043cg.output
L=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
until grep -q "CHAIN E DONE" $OUT 2>/dev/null; do sleep 30; done
cd /home/claude/malevolent-meat-master/tools/balance
P=proposals/base_v099.json
step() { [ -f results/l099_$1_runs.csv ] || env "${@:2}" > $L/$1.log 2>&1; }
step kb LAB_KEY=nozzle,backdraft_ring,Brawler python3 lab099.py keyalt $P kb
step ka LAB_KEY=pump,afterburner,Furnace python3 lab099.py keyalt $P ka
step ln python3 lab099.py lane $P ln
echo CHAIN F DONE
