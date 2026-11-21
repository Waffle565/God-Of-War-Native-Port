#!/bin/bash
# ab.sh <arm harness> <x86 harness>: remaining dispatches (s30, x86) and qemu VU1 functions with GOW_VU1N_JR=0 (s30, g30)
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1jr"
bash "$H/edges.sh" $2 s30.rec 30; echo
bash "$H/edges.sh" $2 g30.rec 20; echo
for r in s30 g30; do GOW_VU1N_JR=0 bash "$H/icb.sh" $r.rec $1 | head -1; done
