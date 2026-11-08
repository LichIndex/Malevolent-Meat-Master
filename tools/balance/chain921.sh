#!/bin/bash
# v0.9.21 check: spend=all careers three ways (no Emporium, a first truck's 40 Berries, the whole shop), two builds
S=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
D=$S/econ921
G=/opt/godot/Godot_v4.7.2-stable_linux.x86_64
mkdir -p $D
cd /home/claude/malevolent-meat-master
career() { [ -f $D/c_$1_$2_$3.done ] || { $G --headless --path . --fixed-fps 30 res://dev/progression_lab.tscn -- strategy=$1 seed=$2 runs=60 spend=all legacy=$3 out=$D/c_$1_$2_$3.csv 2>&1 | grep -v WEAR_BUILD > $D/c_$1_$2_$3.log; echo "$1 $2 $3 exit=$? $(tail -1 $D/c_$1_$2_$3.log)" >> $D/done.txt; touch $D/c_$1_$2_$3.done; }; }
career lard_grease 1 none & career lard_grease 1 first & wait
career lard_grease 1 full & career thermite_foundry 1 none & wait
career thermite_foundry 1 first & career thermite_foundry 1 full & wait
echo CHAIN 921 DONE
