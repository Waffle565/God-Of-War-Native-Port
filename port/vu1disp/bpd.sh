#!/bin/bash
# bpd.sh <harness> <records>: runNative dispatches per block pc and the most frequent dispatch edges (2 passes)
cd /root/vu1h
GOW_VU1N_BLOCKPROF=/root/vu1h/bpd_$1.txt ./$1 $2 2 > /dev/null 2>&1
awk '$1!="e" {n+=$2} END {print "dispatches", n}' bpd_$1.txt
awk '$1!="e"' bpd_$1.txt | sort -k2 -n -r | head -12 | tr '\n' ';'; echo
awk '$1=="e"' bpd_$1.txt | sort -k4 -n -r | head -12 | tr '\n' ';'; echo
