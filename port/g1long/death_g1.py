"""fair-series (2026-12-26): is a GoW 1 console shot the death screen ("SEI MORTO" in red over black, then "Riparti
dall'ultimo checkpoint" / "Abbandona partita")? Feature: fraction of strong-red pixels (R > 120, G < 70, B < 70) in the
title band x 340-940, y 205-290 of a 1280x720 shot, and a dark surround (mean of the top band y 20-150 < 25).
Calibration: g1l_t1/stay_0192.jpg (death screen) vs every other g1l_* shot (see README). Exit 0 = death screen, 1 = not.
usage: python death_g1.py <shot.jpg>"""
import sys

import numpy as np
from PIL import Image

RED_MIN = 0.04


def main(path):
    a = np.asarray(Image.open(path).convert('RGB').resize((1280, 720)), dtype=int)
    band = a[205:290, 340:940]
    red = ((band[..., 0] > 120) & (band[..., 1] < 70) & (band[..., 2] < 70)).mean()
    dark = a[20:150].mean()
    ok = red >= RED_MIN and dark < 25
    print(f'death_g1: red {red:.3f} dark {dark:.1f} -> {"DEATH SCREEN" if ok else "no"}')
    return 0 if ok else 1


sys.exit(main(sys.argv[1]))
