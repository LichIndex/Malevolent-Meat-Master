#!/bin/bash
# v0.9.9: the Showroom screens, resumable (run_jobs skips finished runs; a finished step is skipped)
cd /home/claude/malevolent-meat-master/tools/balance
L=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
P=proposals/base_v099.json
step() { [ -f results/l099_$1_runs.csv ] || python3 lab099.py "${@:2}" > $L/$1.log 2>&1; }
step ex exo $P ex
step mu mut $P mu
step exc confirm exo $P ex f1
step muc confirm mut $P mu f1
step af aff $P af
step ad affdrop $P ad
echo CHAIN DONE
