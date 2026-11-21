#!/bin/bash
# dc.sh <harness a> <harness b>: compare the replay dumps of hr.sh byte for byte (state incl. cycles, memory, packets)
cd /root/vu1h
for r in ship seq game; do
  if cmp -s ${1}_$r.dump ${2}_$r.dump; then echo "$r: identical"; else echo "$r: DIFFER"; python3 "/mnt/c/Users/lovas/Claude/God Of War/tools/vu1_harness/dumpdiff.py" ${1}_$r.dump ${2}_$r.dump 5; fi
done
