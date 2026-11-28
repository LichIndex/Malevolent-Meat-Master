#!/bin/bash
# tn.sh name...: run tests four at a time with t1.sh (240 s each), print each summary
printf '%s\n' "$@" | xargs -P 4 -I{} sh -c '/home/claude/tools/t1.sh {} 240 8 > /tmp/tn_{}.sum 2>&1'
for n in "$@"; do cat /tmp/tn_$n.sum; done
