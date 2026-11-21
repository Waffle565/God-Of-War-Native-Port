#!/bin/bash
# xt.sh <rounds> <x86 harnesses...>: replay timing (5 warm passes) of the three recordings, harnesses alternating per round
cd /root/vu1h
n=$1; shift
for k in $(seq 1 $n); do
  for r in ship seq game; do
    for b in "$@"; do
      t=$(./$b $r.rec 5 2>&1 | grep timing | sed 's/.*timing: \([0-9.]*\) ms.*/\1/')
      echo "round $k $r $b $t"
    done
  done
done
