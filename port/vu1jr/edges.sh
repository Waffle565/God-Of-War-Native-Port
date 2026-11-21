#!/bin/bash
# edges.sh <harness> <records> [n]: remaining dispatches (default env, warm pass), top edges
cd /root/vu1h
GOW_VU1N_BLOCKPROF=/root/vu1h/ed_$1.txt ./$1 $2 2 > /dev/null 2>&1
awk '$1!="e"{n+=$2} END {print "dispatches", n}' ed_$1.txt
awk '$1=="e"' ed_$1.txt | sort -k4 -n -r | head -${3:-30} | tr '\n' ';'
