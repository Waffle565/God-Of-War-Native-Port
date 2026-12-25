"""Positive launch check for GoW 1 console runs (sw-cpu2ab 2026-12-25, after GoW II run r22_t_T where the Homebrew menu
took over the game's title id at launch, so tile / picker / title-id checks all passed): is a console screenshot the
GoW 1 title menu? The logo's dark letter outlines over the fire: correlation of clip(90 - luminance) in the logo box
against tools/switch_titlecheck_gow1.jpg (bench_d26nb3 g1.jpg, update_dips40s era). The logo is the same in every
language; the menu text below it is outside the box.
Calibration (all 1457 GoW 1 console shots >= 640 px in port/, PC only): 279 title-menu shots 0.656-1.0 (sweep s001_15 /
s002_30, boot t25-t75, saves_test m1), all others <= 0.213 (highest: the "no save data" message on the same fire, then
gameplay); GoW II title menu -0.048, hbmenu 0.035. Threshold 0.45. Exit 0 = GoW 1 title menu, 1 = not, 2 = unreadable.
GoW II has its own check: G2 port/cpu2ab/gamecheck.py.
usage: python tools/switch_titlecheck.py <shot.jpg> [threshold, default 0.45]"""
import os
import sys

import numpy as np
from PIL import Image

REF = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'switch_titlecheck_gow1.jpg')
BOX = (70, 210, 860, 315)  # the GOD OF WAR logo in a 1280x720 shot


def feat(path):
    im = Image.open(path).convert('L').resize((1280, 720)).crop(BOX).resize((198, 26))
    a = np.clip(90.0 - np.asarray(im, dtype=float), 0.0, 90.0)
    a = a - a.mean()
    n = np.linalg.norm(a)
    return a / (n if n else 1.0)


def main(argv):
    if len(argv) < 2:
        sys.exit(__doc__)
    thr = float(argv[2]) if len(argv) > 2 else 0.45
    try:
        score = float((feat(argv[1]) * feat(REF)).sum())
    except Exception as e:
        print(f'titlecheck: unreadable ({e})')
        return 2
    ok = score >= thr
    print(f'titlecheck GoW 1 title menu: score {score:.3f} (threshold {thr:g}) {"match" if ok else "NOT the GoW 1 title menu"}')
    return 0 if ok else 1


sys.exit(main(sys.argv))
