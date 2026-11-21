#!/bin/bash
# base.sh <x86 harness> <arm harness>: replay the three recordings (x86, dumps vs vf4x) and qemu cost on s30 / g30
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1disp"
cd /root/vu1h
bash "$H/hr.sh" 2 $1
bash "$H/dc.sh" $1 vf4x
for r in s30 g30; do bash "$H/icb.sh" $r.rec $2 | head -16; done
