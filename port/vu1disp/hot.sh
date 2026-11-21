#!/bin/bash
# hot.sh <arm harness> <records> <function substring> [n]: hottest qemu translation blocks of one function (1 pass)
cd /root/vu1h
H="/mnt/c/Users/lovas/Claude/God Of War/tools/vu1_harness"
[ -f $1.dis ] || { aarch64-linux-gnu-objdump -d --no-show-raw-insn -C $1 > $1.dis; sed -i 's/^\s*\([0-9a-f]*\):\t/  \1:\t00000000 /' $1.dis; }
[ -f qh_$1_$2.log ] || qemu-aarch64 -d in_asm,exec,nochain -D qh_$1_$2.log ./$1 $2 1 > /dev/null 2>&1
python3 "$H/hottb.py" qh_$1_$2.log $1.dis "$3" ${4:-12}
