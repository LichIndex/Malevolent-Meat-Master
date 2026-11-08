#!/bin/bash
# v0.9.12 check: four full-spend careers (spend=all: every sink to date) and the Showroom base lab
S=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
D=$S/econ912
G=/opt/godot/Godot_v4.7.2-stable_linux.x86_64
cd /home/claude/malevolent-meat-master
career() { [ -f $D/c_$1_$2.done ] || { $G --headless --path . --fixed-fps 30 res://dev/progression_lab.tscn -- strategy=$1 seed=$2 runs=70 spend=all out=$D/c_$1_$2.csv econ=$D/c_$1_$2.jsonl 2>&1 | grep -v WEAR_BUILD > $D/c_$1_$2.log; echo "$1 $2 exit=$? $(tail -1 $D/c_$1_$2.log)" >> $D/done.txt; touch $D/c_$1_$2.done; }; }
career lard_grease 1 & career thermite_foundry 1 & wait
career ion_tesla 1 & career napalm_glacier 1 & wait
cd tools/balance
[ -f results/l099_g1_runs.csv ] || python3 lab099.py base proposals/base_v099.json g1 > $S/g1.log 2>&1
python3 lab099.py report g1 f1 > $S/g1_report.txt 2>&1
echo CHAIN 912 DONE
