#!/bin/bash
# v0.9.12 check: the hold and the loot across a toughness x density x waves grid (one seed, 60 builds a cell)
S=/tmp/claude-0/-home-claude/7aae6281-69b9-5983-b70c-35f58d911b82/scratchpad
cd /home/claude/malevolent-meat-master/tools/balance
for p in proposals/grid912_*.json; do t=$(basename $p .json | sed 's/grid912_//'); [ -f results/l099_grid_${t}_runs.csv ] || LAB_FPS=30 python3 lab099.py base $p grid_$t 601 > $S/grid_$t.log 2>&1; done
echo GRID DONE
