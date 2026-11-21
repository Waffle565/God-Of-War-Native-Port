#!/bin/bash
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1disp"
cd "$H"; REBUILD=1 bash hb.sh arm d8a port/vu1disp/g6
cd /root/vu1h
bash "$H/hr.sh" 1 d8a
bash "$H/dc.sh" d8a d7x
for r in s30 g30; do bash "$H/rerun.sh" $r.rec d8a vf4a; done
