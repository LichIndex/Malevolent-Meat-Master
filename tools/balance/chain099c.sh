#!/bin/bash
# v0.9.9: Fixated and Pent-Up lifted (Furnace's behaviors), after chain B
OUT=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/tasks/b24elphsk.output
L=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
until grep -q "CHAIN B DONE" $OUT 2>/dev/null; do sleep 30; done
cd /home/claude/malevolent-meat-master/tools/balance
F=proposals/v099_furnace_beh.json
step() { [ -f results/l099_$1_runs.csv ] || env "${@:2}" > $L/$1.log 2>&1; }
step mf LAB_BEH=fixated,pent_up python3 lab099.py mut $F mf
step mfc LAB_BEH=fixated,pent_up python3 lab099.py confirm mut $F mf f1
echo CHAIN C DONE
