#!/bin/bash
# cf0.sh <harness>: GOW_VU1N_CHAIN_FLAGS=0 replay of the three recordings, dumps compared with vf4x
cd /root/vu1h
for r in ship seq game; do
  echo "$r: $(GOW_VU1N_CHAIN_FLAGS=0 GOW_VU1N_REPLAY_DUMP=/root/vu1h/cf0_$r.dump ./$1 $r.rec 2 2>&1 | grep differ)"
  cmp -s cf0_$r.dump vf4x_$r.dump && echo "  dump identical" || echo "  dump DIFFER"
done
