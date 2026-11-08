#!/bin/bash
# v0.9.9, after the lane pass (chain F): the Showroom builds with re-picked affixes (pooled rule, Catalytic at
# a third; 3 seeds), then Backfire centred on the flame at 3 and at 10 stacks
OUT=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/tasks/bo709nq2c.output
L=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
until grep -q "CHAIN F DONE" $OUT 2>/dev/null; do sleep 30; done
cd /home/claude/malevolent-meat-master/tools/balance
P=proposals/base_v099.json
step() { [ -f results/l099_$1_runs.csv ] || env "${@:2}" > $L/$1.log 2>&1; }
step bk LAB_BEH=backfire python3 lab099.py mut $P bk
step bkc LAB_BEH=backfire python3 lab099.py confirm mut $P bk f1
step bt LAB_BEH=backfire python3 lab099.py mut proposals/v099_backfire10.json bt
step btc LAB_BEH=backfire python3 lab099.py confirm mut proposals/v099_backfire10.json bt f1
step rp POOL_STATE=results/pool_state_rp.json python3 lab099.py base proposals/v099_pooled_cat3.json rp
echo CHAIN G DONE
