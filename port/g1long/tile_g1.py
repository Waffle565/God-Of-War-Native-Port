"""fair-long (2026-12-26): home-menu tile check for GoW 1 sessions. The home menu lists the most recently run apps
first, so GoW 1 is not always the first tile (after a GoW II session it was the 4th). For each of the 4 visible tile
slots (1280x720 shot; slot k spans x 560+150k .. 709+150k, y 557..706) this prints the icon's difference to GoW 1's
icon (ref/icon_gow1.png, taken from GoW II run r37's tile shot) and the cyan-ness of the selection border, then:
  g1=<slot of GoW 1, or -1 if none matches> sel=<slot with the selection border, or -1 if unclear>
Exit 0 when GoW 1's icon is found AND it is the selected slot, 1 otherwise, 2 unreadable.
usage: python tile_g1.py <shot.jpg> [icon diff threshold, default 18]
ICON=icon_gow2.png in the environment: GoW II's icon instead (fair-long2, ref taken from a home shot 2026-12-26;
GoW II sessions when GoW 1 is the first tile)."""
import os
import sys

import numpy as np
from PIL import Image, ImageChops, ImageStat

HERE = os.path.dirname(os.path.abspath(__file__))


def main(argv):
    thr = float(argv[2]) if len(argv) > 2 else 18.0
    try:
        im = Image.open(argv[1]).convert('RGB').resize((1280, 720))
        ref = Image.open(os.path.join(HERE, 'ref', os.environ.get('ICON', 'icon_gow1.png'))).convert('L').resize((48, 48))
    except Exception as e:
        print(f'tile_g1: unreadable ({e})')
        return 2
    a = np.asarray(im).astype(int)
    diffs, cyan = [], []
    for k in range(4):
        x0 = 560 + 150 * k
        icon = im.crop((x0 + 12, 569, x0 + 138, 695)).convert('L').resize((48, 48))
        diffs.append(ImageStat.Stat(ImageChops.difference(icon, ref)).mean[0])
        cols = np.concatenate([a[580:680, x0:x0 + 2], a[580:680, x0 + 148:x0 + 150]], axis=1).reshape(-1, 3)
        cyan.append(float(np.mean((cols[:, 1] > 180) & (cols[:, 1] - cols[:, 0] > 70) & (cols[:, 2] - cols[:, 0] > 70))))
    g1 = int(np.argmin(diffs)) if min(diffs) <= thr else -1
    order = sorted(range(4), key=lambda k: -cyan[k])
    sel = order[0] if cyan[order[0]] >= 0.45 and cyan[order[1]] <= 0.15 else -1  # the border pulses: the caller retries
    print('tile_g1: icon diff ' + ' '.join(f'{d:.1f}' for d in diffs) + ' | border ' +
          ' '.join(f'{c:.2f}' for c in cyan) + f' | g1={g1} sel={sel}')
    return 0 if g1 >= 0 and g1 == sel else 1


sys.exit(main(sys.argv))
