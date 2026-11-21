#!/bin/bash
# hr.sh <reps> <harness...>: replay the three recordings, timing + recorded-hash check; dumps to /root/vu1h/<b>_<rec>.dump
cd /root/vu1h
reps=$1; shift
for r in ship seq game; do
  for b in "$@"; do
    out=$(GOW_VU1N_REPLAY_DUMP=/root/vu1h/${b}_$r.dump ./$b $r.rec $reps 2>&1 | grep -E "timing|differ|fast" | tr '\n' ' ')
    echo "$b $r: $out"
  done
done
