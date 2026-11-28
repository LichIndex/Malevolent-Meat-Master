#!/bin/bash
# fetch every job in jobs.txt that has not been fetched yet (parallel)
cd /home/claude/mm
while read n j; do
  [ -f frames/$n/8.png ] && continue
  tools/fetch.sh $n $j frames &
done < jobs.txt
wait
