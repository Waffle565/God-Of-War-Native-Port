#!/bin/bash
# tbis.sh <harness> <records>: per trace head pc (tpcs.txt), the number of differing records with only that trace
cd /root/vu1h
for pc in $(cat "/mnt/c/Users/lovas/Claude/God Of War/port/vu1disp/tpcs.txt"); do
  r=$(GOW_VU1N_TRACE_ENTRY=0 GOW_VU1N_TRACE_PC=$pc ./$1 $2 1 2>&1 | tail -1 | awk '{print $4}')
  [ "$r" != "0" ] && echo "$pc $r"
done
echo done
