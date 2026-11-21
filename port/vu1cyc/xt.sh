#!/bin/bash
# xt.sh <rounds> <harness...>: x86 replay timing (5 warm passes), harnesses alternated per round, per recording
cd /root/vu1h
for i in $(seq $1); do
  for r in ship seq game; do
    line="$r:"
    for b in "${@:2}"; do line="$line $b=$(./$b $r.rec 6 2>&1 | grep timing | awk '{print $3}')"; done
    echo "$line"
  done
done
