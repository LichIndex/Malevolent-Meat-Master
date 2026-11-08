#!/bin/bash
# v0.9.9: the four new affixes pooled with stack damage (COND_AFFIX_POOLED), after chain C
OUT=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/tasks/b104uqs0s.output
L=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
until grep -q "CHAIN C DONE" $OUT 2>/dev/null; do sleep 30; done
cd /home/claude/malevolent-meat-master/tools/balance
step() { [ -f results/l099_$1_runs.csv ] || env "${@:2}" > $L/$1.log 2>&1; }
step an LAB_AFF=searing,far_reaching,headhunting,point_blank python3 lab099.py aff proposals/v099_pooled.json an
echo CHAIN D DONE
