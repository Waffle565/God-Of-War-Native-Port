#!/bin/bash
# prof.sh <x86 harness> <out file>: edge profile (dispatches a -> b, one warm pass, no direct chaining or traces) of the
# three recordings, summed: "e <from pc> <to pc> <count>" lines for vu1n_gen.py --profile
cd /root/vu1h
for r in ship seq game; do
  GOW_VU1N_DIRECT=0 GOW_VU1N_TRACES=0 GOW_VU1N_BLOCKPROF=/root/vu1h/ep_$r.txt ./$1 $r.rec 2 > /dev/null 2>&1
done
cat ep_ship.txt ep_seq.txt ep_game.txt | awk '$1=="e" {c[$2" "$3]+=$4} END {for (k in c) print "e", k, c[k]}' | sort > "$2"
wc -l "$2"
