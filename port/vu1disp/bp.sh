#!/bin/bash
# bp.sh <harness> <records>: dispatches per block pc (GOW_VU1N_BLOCKPROF, warm passes)
cd /root/vu1h
GOW_VU1N_BLOCKPROF=/root/vu1h/bp_$1.txt ./$1 $2 2 > /dev/null 2>&1
awk '{n+=$2} END {print "dispatches", n}' bp_$1.txt
sort -k2 -n -r bp_$1.txt | head -${3:-25} | tr '\n' ';'
