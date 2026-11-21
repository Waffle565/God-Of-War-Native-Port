#!/bin/bash
# xr.sh <name> <gen dir>: build the x86 harness, replay the three recordings (5 warm passes), compare dumps with vf4x
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1disp"
cd "$H"; REBUILD=1 bash hb.sh x86 $1 $2
cd /root/vu1h
bash "$H/hr.sh" 5 $1
bash "$H/dc.sh" $1 vf4x
