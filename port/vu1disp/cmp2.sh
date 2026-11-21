#!/bin/bash
# cmp2.sh <records> <arm harness a> <arm harness b>: per-function warm-pass cost of both, side by side (top 30)
cd /root/vu1h
for b in $2 $3; do TOPN=30 bash "/mnt/c/Users/lovas/Claude/God Of War/port/vu1disp/icbn.sh" $1 $b > /root/vu1h/cmp_$b.txt 2>&1; done
paste -d"|" cmp_$2.txt cmp_$3.txt | cut -c1-210
