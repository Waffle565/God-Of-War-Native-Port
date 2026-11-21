#!/bin/bash
# tr.sh <harness> <records> <record#>: block dispatch profile (2 passes) and the dispatch trace of one record
cd /root/vu1h
GOW_VU1N_BLOCKPROF=/root/vu1h/bp_$1_$2.txt ./$1 $2 2 > /dev/null 2>&1
awk '{n+=$2} END {print "dispatches", n}' bp_$1_$2.txt
GOW_VU1N_BLOCKPROF=/root/vu1h/bpt.txt GOW_VU1N_TRACEREC=$3 ./$1 $2 1 2>&1 | grep vu1n-trace > /root/vu1h/trace_$1_$2_$3.txt
wc -l /root/vu1h/trace_$1_$2_$3.txt
