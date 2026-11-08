#!/bin/bash
# v0.9.9: Backfire blasting every mutant in the flame's cone, at 3, 10 and 30 stacks
L=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
cd /home/claude/malevolent-meat-master/tools/balance
P=proposals/base_v099.json
step() { [ -f results/l099_$1_runs.csv ] || env "${@:2}" > $L/$1.log 2>&1; }
step bk LAB_BEH=backfire python3 lab099.py mut $P bk
step bkc LAB_BEH=backfire python3 lab099.py confirm mut $P bk f1
step bt LAB_BEH=backfire python3 lab099.py mut proposals/v099_backfire10.json bt
step btc LAB_BEH=backfire python3 lab099.py confirm mut proposals/v099_backfire10.json bt f1
step bh LAB_BEH=backfire python3 lab099.py mut proposals/v099_backfire30.json bh
step bhc LAB_BEH=backfire python3 lab099.py confirm mut proposals/v099_backfire30.json bh f1
echo CHAIN H DONE
