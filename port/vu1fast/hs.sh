#!/bin/bash
# hs.sh <stats harness>: per recording, the replay check, fast/exact entry counts and the entry lanes that failed most
cd /root/vu1h
for r in ship seq game; do
  ./$1 $r.rec 2 > /root/vu1h/o_$r.txt 2>&1
  echo "== $r: $(grep -E 'differ|fast [0-9]' /root/vu1h/o_$r.txt | tr '\n' ' ')"
  grep why /root/vu1h/o_$r.txt | cut -d" " -f3,4 | sort | uniq -c | sort -rn | head -${2:-8}
done
