#!/bin/bash
# run.sh jobsfile [procs]: each line "name arg=val ..."; output /tmp/car/${OUT:-b1}/<name>.csv/.jsonl/.log
G=~/godot/Godot_v4.7.2-stable_linux.x86_64
cd /home/claude/malevolent-meat-master
grep -v '^#' "$1" | grep -v '^$' | xargs -P ${2:-2} -L 1 sh -c 'n=$0; [ -f /tmp/car/${OUT:-b1}/$n.done ] && exit 0; '$G' --headless --path . --fixed-fps 60 res://dev/career_lab.tscn -- "$@" out=/tmp/car/${OUT:-b1}/$n.csv events=/tmp/car/${OUT:-b1}/$n.jsonl save=/tmp/car/${OUT:-b1}/$n.json > /tmp/car/${OUT:-b1}/$n.log 2>&1; touch /tmp/car/${OUT:-b1}/$n.done'
echo "exit $?" >> /tmp/car/run_$(basename $1).out
