#!/bin/bash
# chk.sh <x86 harness> [reps]: replay the three recordings (recorded hashes + warm passes), dumps compared with vf4x
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1disp"
cd /root/vu1h
bash "$H/hr.sh" ${2:-2} $1
bash "$H/dc.sh" $1 vf4x
