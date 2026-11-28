#!/bin/bash
# fetch.sh <name> <job_id> <outdir>  -> outdir/name/NN.png (frames 0..8)
n=$1; j=$2; o=$3/$n; mkdir -p "$o"
for i in 0 1 2 3 4 5 6 7 8; do
  for try in $(seq 1 40); do
    c=$(curl -sS -m 60 -L -o "$o/$i.png" -w "%{http_code}" "https://api.pixellab.ai/mcp/images/$j/download?index=$i")
    [ "$c" = "200" ] && break
    [ "$c" = "423" ] && sleep 8 || { sleep 4; }
  done
  [ "$c" = "200" ] || { echo "$n frame $i FAILED $c"; rm -f "$o/$i.png"; }
done
echo "$n done $(ls $o | wc -l)"
