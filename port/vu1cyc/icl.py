"""icl.py <harness> [n]: non-generated functions of the last icb.sh run (warm pass = 2-pass minus 1-pass counts)"""
import sys
b = sys.argv[1]; n = int(sys.argv[2]) if len(sys.argv) > 2 else 30
def read(r):
    rows = {}
    for line in open(f'/root/vu1h/icb_{b}_{r}.txt').read().split('\n')[1:]:
        p = line.split(' ', 1)
        if len(p) == 2:
            rows[p[1].split(' [calls ')[0]] = (int(p[0]), p[1].split(' [calls ')[-1])
    return rows
r1, r2 = read(1), read(2)
d = {k: (r2.get(k, (0, ''))[0] - r1.get(k, (0, ''))[0], r2.get(k, (0, '?'))[1]) for k in set(r1) | set(r2)}
gen = sum(v for k, (v, c) in d.items() if k.startswith('b') and 'VU1NativeCtx' in k)
print(f"generated {gen/1e6:.3f}M")
for k, (v, c) in sorted(d.items(), key=lambda x: -x[1][0])[:n]:
    if not (k.startswith('b') and 'VU1NativeCtx' in k):
        print(f"  {v/1e6:8.4f}M  {k[:80]} [calls {c}")
