#!/bin/bash
# icb.sh <records> <harness...>: per-function (generated blocks separately) dynamic aarch64 cost of one warm pass
# (qemu logs of 1 and 2 replay passes, difference), plus the totals without the replay's own hashing
cd /root/vu1h
H="/mnt/c/Users/lovas/Claude/God Of War/tools/vu1_harness"
rec=$1; shift
for b in "$@"; do
  if [ ! -f $b.dis ]; then
    aarch64-linux-gnu-objdump -d --no-show-raw-insn -C $b > $b.dis
    sed -i 's/^\s*\([0-9a-f]*\):\t/  \1:\t00000000 /' $b.dis
  fi
  for r in 1 2; do
    qemu-aarch64 -d in_asm,exec,nochain -D qb_${b}_$r.log ./$b $rec $r > /dev/null 2>&1
    python3 "$H/icount.py" qb_${b}_$r.log $b.dis --blocks --all > icb_${b}_$r.txt
    rm -f qb_${b}_$r.log
  done
  python3 - "$b" <<'PY'
import sys
b = sys.argv[1]
def read(r):
    rows = {}
    for line in open(f'/root/vu1h/icb_{b}_{r}.txt').read().split('\n')[1:]:
        p = line.split(' ', 1)
        if len(p) == 2:
            rows[p[1].split(' [calls ')[0]] = int(p[0])
    return rows
r1, r2 = read(1), read(2)
d = {k: r2.get(k, 0) - r1.get(k, 0) for k in set(r1) | set(r2)}
tot = sum(d.values()) or 1
hash_ = sum(v for k, v in d.items() if 'silentNativeHash' in k or 'recordReplay' in k)
gen = sum(v for k, v in d.items() if k.startswith('b') and 'VU1NativeCtx' in k)
neg = sum(v for v in d.values() if v < 0)
vu = sum(v for k, v in d.items() if v > 0 and ('VU1NativeCtx' in k or 'runNative' in k or 'VU1NativeAccess' in k or 'VU1Interpreter' in k) and 'silentNativeHash' not in k and 'recordReplay' not in k)
gen = sum(v for k, v in d.items() if k[:1] in ('b', 't') and 'VU1NativeCtx' in k)
print(f"{b}: a57 cost per warm pass {tot / 1e6:.3f}M, without replay hashing {(tot - hash_) / 1e6:.3f}M, generated blocks {gen / 1e6:.3f}M; VU1 functions {vu / 1e6:.3f}M (negative entries {neg / 1e6:.3f}M)")
for k, v in sorted(d.items(), key=lambda x: -x[1])[:12]:
    print(f"  {v / 1e6:8.3f}M {100 * v / tot:5.1f}%  {k[:90]}")
PY
done
