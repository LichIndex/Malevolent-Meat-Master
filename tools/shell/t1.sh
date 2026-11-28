#!/bin/bash
# t1.sh name [secs]: run one test, print its failures, script errors and result line
cd /home/claude/malevolent-meat-master
G=~/godot/Godot_v4.7.2-stable_linux.x86_64
d=$(mktemp -d)
XDG_DATA_HOME=$d timeout ${2:-240} $G --headless --path . res://tests/${1}_test.tscn > /tmp/t1_$1.out 2>&1
echo "$1 rc $? pass $(grep -c '^PASS\|^  ok' /tmp/t1_$1.out)"
grep -E "^ *FAIL|passed, [0-9]+ failed|HUB TEST DONE|^RESULT extracted" /tmp/t1_$1.out | cut -c1-260 | head -${3:-14}
grep -A1 "SCRIPT ERROR" /tmp/t1_$1.out | grep -v "^--" | paste - - | sort | uniq -c | cut -c1-260 | head -6
rm -rf $d
