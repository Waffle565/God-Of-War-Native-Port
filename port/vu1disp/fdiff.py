"""fdiff.py <harness>...: per-function warm-pass cost (icb_<h>_2 - icb_<h>_1, from icb.sh --all) side by side"""
import sys
def rd(f):
    rows = {}
    for line in open(f).read().split('\n')[1:]:
        p = line.split(' ', 1)
        if len(p) == 2:
            rows[p[1].split(' [calls ')[0].replace('(VU1NativeCtx&)', '')[:60]] = int(p[0])
    return rows
ds = []
for h in sys.argv[1:]:
    a, b = rd(f'/root/vu1h/icb_{h}_1.txt'), rd(f'/root/vu1h/icb_{h}_2.txt')
    ds.append({k: b.get(k, 0) - a.get(k, 0) for k in set(a) | set(b)})
keys = sorted(set().union(*ds), key=lambda k: -max(d.get(k, 0) for d in ds))
for k in keys[:28]:
    print(" ".join(f"{d.get(k, 0) / 1e6:7.3f}" for d in ds), k)
print(" ".join(f"{sum(v for kk, v in d.items() if kk[:1] in 'bt' and kk[1:2] in '0123') / 1e6:7.3f}" for d in ds), "generated b*/t*")
