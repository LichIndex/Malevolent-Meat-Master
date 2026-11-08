#!/bin/bash
# v0.9.9: Backfire at 10 stacks, after chain D
OUT=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/tasks/b9n8ejx0d.output
L=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
until grep -q "CHAIN D DONE" $OUT 2>/dev/null; do sleep 30; done
cd /home/claude/malevolent-meat-master/tools/balance
step() { [ -f results/l099_$1_runs.csv ] || env "${@:2}" > $L/$1.log 2>&1; }
step bf LAB_BEH=backfire python3 lab099.py mut proposals/v099_backfire10.json bf
step bfc LAB_BEH=backfire python3 lab099.py confirm mut proposals/v099_backfire10.json bf f1
echo CHAIN E DONE
