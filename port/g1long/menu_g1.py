"""fair-series (2026-12-26): which entry the GoW 1 title menu shows selected (it shows one entry at a time, Italian
build: "Nuova partita", "Carica", ...). After g1l_t1, where A landed on "Nuova partita" (the menu had not reacted to
DDOWN yet), g1_sess.sh presses A on the title menu only after this check names the wanted entry.
Feature: the white menu text (min(R, G, B) > 150) in the band y 465-505, x 230-700 of a 1280x720 shot, correlated
against reference masks ref/menu_carica.png (g1l_s5/1_carica.jpg) and ref/menu_nuova.png (g1l_t1/1_carica.jpg).
Prints e.g. "menu: carica 0.97 nuova 0.41 -> carica"; the entry is named only when its score >= 0.80 and beats the
other by >= 0.25, else "unknown". Exit 0 if the named entry equals the wanted one (argv[2], default carica), else 1,
2 unreadable. usage: python menu_g1.py <shot.jpg> [carica|nuova]
--mkref: rebuild the reference masks from the two calibration shots."""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
BOX = (230, 465, 700, 505)  # x0, y0, x1, y1 in a 1280x720 shot
REFS = {'carica': 'ref/menu_carica.png', 'nuova': 'ref/menu_nuova.png'}
CAL = {'carica': 'g1l_s5/1_carica.jpg', 'nuova': 'g1l_t1/1_carica.jpg'}
MIN_SCORE, MIN_MARGIN = 0.80, 0.25


def mask(path):
    a = np.asarray(Image.open(path).convert('RGB').resize((1280, 720)).crop(BOX), dtype=int)
    return (a.min(axis=2) > 150).astype(float)


def corr(a, b):
    a, b = a - a.mean(), b - b.mean()
    n = np.linalg.norm(a) * np.linalg.norm(b)
    return float((a * b).sum() / n) if n else 0.0


def main(argv):
    if len(argv) > 1 and argv[1] == '--mkref':
        for k, p in CAL.items():
            Image.fromarray((mask(os.path.join(HERE, p)) * 255).astype(np.uint8)).save(os.path.join(HERE, REFS[k]))
        return 0
    if len(argv) < 2:
        sys.exit(__doc__)
    want = argv[2] if len(argv) > 2 else 'carica'
    try:
        m = mask(argv[1])
        sc = {k: corr(m, np.asarray(Image.open(os.path.join(HERE, p)), dtype=float) / 255.0) for k, p in REFS.items()}
    except Exception as e:
        print(f'menu: unreadable ({e})')
        return 2
    best = max(sc, key=sc.get)
    other = max(v for k, v in sc.items() if k != best)
    name = best if sc[best] >= MIN_SCORE and sc[best] - other >= MIN_MARGIN else 'unknown'
    print('menu: ' + ' '.join(f'{k} {v:.2f}' for k, v in sc.items()) + f' -> {name}')
    return 0 if name == want else 1


sys.exit(main(sys.argv))
