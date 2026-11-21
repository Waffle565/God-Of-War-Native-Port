#!/bin/bash
# full.sh <name> <gen dir relative to the root>: build x86 <name>x and aarch64 <name>a harnesses, replay the three
# recordings on both (recorded hashes, warm passes; x86 dumps vs vf4x, aarch64 dumps vs x86), qemu cost on s30 / g30
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1disp"
cd "$H"
REBUILD=1 bash hb.sh x86 ${1}x $2
REBUILD=1 bash hb.sh arm ${1}a $2
cd /root/vu1h
bash "$H/hr.sh" 2 ${1}x
bash "$H/dc.sh" ${1}x vf4x
bash "$H/hr.sh" 1 ${1}a
bash "$H/dc.sh" ${1}a ${1}x
rm -f ${1}a.dis
for r in s30 g30; do bash "$H/icb.sh" $r.rec ${1}a | head -14; done
