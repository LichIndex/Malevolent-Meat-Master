#!/bin/bash
# tn.sh name...: run tests four at a time with t2.sh (240 s each), print each summary
printf '%s\n' "$@" | xargs -P 4 -I{} sh -c '/home/claude/tools/t2.sh {} 240 8 > /tmp/tn2_{}.sum 2>&1'
for n in "$@"; do cat /tmp/tn2_$n.sum; done
