#!/bin/bash
# compile every script; print the distinct errors (file:line message)
cd /home/claude/mmm2
G=~/godot/Godot_v4.7.2-stable_linux.x86_64
XDG_DATA_HOME=/tmp/ltc timeout 280 $G --headless --path . res://dev/compile_all.tscn > /tmp/compile2.out 2>&1
grep -A1 "SCRIPT ERROR" /tmp/compile2.out | grep -v "^--" | paste - - | sed 's/SCRIPT ERROR: //; s/ *at: GDScript::reload (res:\/\//  @ /; s/)$//' | sort | uniq -c | sort -rn | cut -c1-230 | head -${1:-40}
grep "^COMPILE" /tmp/compile2.out
