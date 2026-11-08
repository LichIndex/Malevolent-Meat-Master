#!/bin/bash
# v0.9.9: re-screen Volatile (no chains; also at 5%) and Backfire (the pilot rides it) once chain099 is done
OUT=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/tasks/bs4riujzy.output
L=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
until grep -q "CHAIN DONE" $OUT 2>/dev/null || [ -f /home/claude/malevolent-meat-master/tools/balance/results/l099_ad_runs.csv ]; do sleep 30; done
cd /home/claude/malevolent-meat-master
grep -q blast_killed scripts/run/enemy.gd || git diff 3d9e13a~1 3d9e13a | git apply
cd tools/balance
P=proposals/base_v099.json
V=proposals/v099_vol5.json
step() { [ -f results/l099_$1_runs.csv ] || env "${@:2}" > $L/$1.log 2>&1; }
step mv LAB_BEH=volatile,backfire python3 lab099.py mut $P mv
step mvc LAB_BEH=volatile,backfire python3 lab099.py confirm mut $P mv f1
step m5 LAB_BEH=volatile python3 lab099.py mut $V m5
step m5c LAB_BEH=volatile python3 lab099.py confirm mut $V m5 f1
echo CHAIN B DONE
