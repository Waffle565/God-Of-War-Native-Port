#!/bin/bash
# hot2.sh <arm harness> <records> <function substring> [n]: hottest TBs of one function in one warm pass (2-pass minus 1-pass logs)
cd /root/vu1h
H="/mnt/c/Users/lovas/Claude/God Of War/tools/vu1_harness"
[ -f $1.dis ] || { aarch64-linux-gnu-objdump -d --no-show-raw-insn -C $1 > $1.dis; sed -i 's/^\s*\([0-9a-f]*\):\t/  \1:\t00000000 /' $1.dis; }
for r in 1 2; do
  qemu-aarch64 -d in_asm,exec,nochain -D qh2_$r.log ./$1 $2 $r > /dev/null 2>&1
  python3 "$H/hottb.py" qh2_$r.log $1.dis "$3" 400 | grep "^--- tb" > hh_$r.txt
  rm -f qh2_$r.log
done
python3 - <<'PY'
import re
def rd(f):
    d = {}
    for l in open(f):
        m = re.match(r'--- tb (\w+): (\d+) x (\d+) insns', l)
        if m: d[m.group(1)] = (int(m.group(2)), int(m.group(3)))
    return d
a, b = rd('/root/vu1h/hh_1.txt'), rd('/root/vu1h/hh_2.txt')
rows = []
for k in set(a) | set(b):
    c1 = a.get(k, (0, 0)); c2 = b.get(k, (0, 0))
    n = c2[1] or c1[1]
    rows.append(((c2[0] - c1[0]) * n, k, c2[0] - c1[0], n))
rows.sort(reverse=True)
print("warm pass total", sum(r[0] for r in rows))
for r in rows[:15]: print(r)
PY
