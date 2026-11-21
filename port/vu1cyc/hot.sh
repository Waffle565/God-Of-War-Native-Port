#!/bin/bash
# hot.sh <harness> <records> <function substring> [n]: hottest qemu translation blocks of one function (2 replay passes)
cd /root/vu1h
H="/mnt/c/Users/lovas/Claude/God Of War/tools/vu1_harness"
[ -f $1.dis ] || { aarch64-linux-gnu-objdump -d --no-show-raw-insn -C $1 > $1.dis; sed -i 's/^\s*\([0-9a-f]*\):\t/  \1:\t00000000 /' $1.dis; }
qemu-aarch64 -d in_asm,exec,nochain -D qh_$1.log ./$1 $2 2 > /dev/null 2>&1
python3 "$H/hottb.py" qh_$1.log $1.dis "$3" ${4:-12}
rm -f qh_$1.log
