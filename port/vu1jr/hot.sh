#!/bin/bash
# hot.sh <arm harness> <records> <function substring> [n]: hottest translation blocks of one function (qemu, 1 pass)
cd /root/vu1h
H="/mnt/c/Users/lovas/Claude/God Of War/tools/vu1_harness"
b=$1
if [ ! -f $b.dis ]; then
  aarch64-linux-gnu-objdump -d --no-show-raw-insn -C $b > $b.dis
  sed -i 's/^\s*\([0-9a-f]*\):\t/  \1:\t00000000 /' $b.dis
fi
[ -f qh_${b}_$2.log ] || qemu-aarch64 -d in_asm,exec,nochain -D qh_${b}_$2.log ./$b $2 1 > /dev/null 2>&1
python3 "$H/hottb.py" qh_${b}_$2.log $b.dis "$3" ${4:-12}
