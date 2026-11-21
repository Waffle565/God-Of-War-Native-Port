#!/bin/bash
# armic.sh <name> <gen dir>: build the aarch64 harness, replay the three recordings (dumps), qemu cost on s30 and g30
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1disp"
cd "$H"; REBUILD=1 bash hb.sh arm $1 $2
cd /root/vu1h
bash "$H/hr.sh" 1 $1
for r in s30 g30; do bash "$H/icb.sh" $r.rec $1 | head -8; rm -f $1.dis; done
