"""fair-long (2026-12-26): one GoW 1 session's log.txt as a long-run summary: fps (guest_flip_hz of the 5-s [gow-perf]
lines) per minute (mean / min of the 5-s windows), the GPU image pool ([gs-dk-img] used_kb / slots) at start and end and
its maximum, the windows under 20 fps (loads, menus, stalls) as spans, and every line with an error keyword.
usage: python -I g1_report.py <run dir>"""
import os
import re
import sys

ERR = re.compile(r'error|fail|out of|abort|panic|guard|assert|exception|overflow|stall|timeout', re.I)
SKIP = re.compile(r'^\[switch\] env ')


def main(argv):
    d = argv[1]
    t, rows, img, errs, lows = 0.0, [], [], {}, []
    for ln in open(os.path.join(d, 'log.txt'), encoding='utf-8', errors='replace'):
        if ln.startswith('[gow-perf] t='):
            m = re.search(r't=([\d.]+).*guest_flip_hz=([\d.]+)', ln)
            if m:
                t, hz = float(m.group(1)), float(m.group(2))
                rows.append((t, hz))
        elif ln.startswith('[gs-dk-img]'):
            m = re.search(r'used_kb=(\d+).*? slots=(\d+)', ln)
            if m:
                img.append((t, int(m.group(1)), int(m.group(2))))
        elif ERR.search(ln) and not SKIP.search(ln):
            k = re.sub(r'\d+', '#', ln.strip())[:140]
            errs.setdefault(k, [0, t])[0] += 1
    if not rows:
        print('no [gow-perf] lines'); return 1
    print(f'{os.path.basename(os.path.normpath(d))}: log to t={rows[-1][0]:.0f} s ({len(rows)} windows)')
    per = {}
    for tt, hz in rows:
        per.setdefault(int(tt // 60), []).append(hz)
    line = []
    for mnt in sorted(per):
        v = per[mnt]
        line.append(f'{mnt:>3}: {sum(v) / len(v):5.1f}/{min(v):4.1f}')
    print('fps per minute (mean/min of 5-s windows):')
    for i in range(0, len(line), 6):
        print('  ' + '   '.join(line[i:i + 6]))
    span = None
    for tt, hz in rows:
        if hz < 20:
            span = [tt - 5, tt] if span is None else [span[0], tt]
        elif span:
            lows.append(span); span = None
    if span:
        lows.append(span)
    if lows:
        print('windows < 20 fps (loads / menus / stalls): ' + ', '.join(f'{a:.0f}-{b:.0f}' for a, b in lows))
    if img:
        mx = max(img, key=lambda r: r[1])
        print(f'GPU image pool: start {img[0][1] / 1024:.1f} MB / {img[0][2]} slots (t={img[0][0]:.0f}), '
              f'end {img[-1][1] / 1024:.1f} MB / {img[-1][2]} slots (t={img[-1][0]:.0f}), max {mx[1] / 1024:.1f} MB at t={mx[0]:.0f}')
    print(f'error-keyword lines: {sum(v[0] for v in errs.values())}')
    for k, (n, first) in sorted(errs.items(), key=lambda kv: -kv[1][0])[:15]:
        print(f'  {n:>5} x (first t~{first:.0f}) {k}')
    return 0


sys.exit(main(sys.argv))
