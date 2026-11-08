#!/bin/bash
# v0.9.14 confirmation: the Showroom base lab (3 seeds) and the four spend=all careers on the shipped numbers
S=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
D=$S/econ914
G=/opt/godot/Godot_v4.7.2-stable_linux.x86_64
mkdir -p $D
cd /home/claude/malevolent-meat-master
career() { [ -f $D/c_$1_$2.done ] || { $G --headless --path . --fixed-fps 30 res://dev/progression_lab.tscn -- strategy=$1 seed=$2 runs=70 spend=all out=$D/c_$1_$2.csv econ=$D/c_$1_$2.jsonl 2>&1 | grep -v WEAR_BUILD > $D/c_$1_$2.log; echo "$1 $2 exit=$? $(tail -1 $D/c_$1_$2.log)" >> $D/done.txt; touch $D/c_$1_$2.done; }; }
cd tools/balance
[ -f results/l099_i1_runs.csv ] || LAB_FPS=30 python3 lab099.py base proposals/base_v099.json h1 > $S/i1.log 2>&1
python3 targets099.py results/l099_i1_runs.csv results/l099_f1_runs.csv > $S/i1_targets.txt 2>&1
cd /home/claude/malevolent-meat-master
career lard_grease 1 & career thermite_foundry 1 & wait
career ion_tesla 1 & career napalm_glacier 1 & wait
echo CHAIN 913 DONE
