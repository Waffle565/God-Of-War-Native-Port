#!/bin/bash
# full.sh <name> <ref x86 harness>: replay the three recordings on <name>x (2 passes) and <name>a (1 pass), dumps vs ref, qemu on s30/g30
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1jr"
cd /root/vu1h
bash "$H/hr.sh" 2 ${1}x
bash "$H/dc.sh" ${1}x $2
bash "$H/hr.sh" 1 ${1}a
bash "$H/dc.sh" ${1}a ${1}x
rm -f ${1}a.dis
for r in s30 g30; do bash "$H/icb.sh" $r.rec ${1}a | head -14; done
