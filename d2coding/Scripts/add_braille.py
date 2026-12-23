#!/usr/bin/env fontforge
"""Add the braille block (U+2800-28FF) from Cascadia Code to a TTF: add_braille.py SRC.ttf OUT.ttf

D2Coding has no braille (spinners, btop, lazygit graphs need it). The dot grid keeps its
shape; only the advance is fitted to the cell. Donor: CASCADIA_DIR/CascadiaCode-Regular.ttf.
"""
import os
import sys

import fontforge
import psMat

src, out = sys.argv[1:3]
donor_path = os.path.join(os.environ.get('CASCADIA_DIR', '/opt/donors'), 'CascadiaCode-Regular.ttf')

dst = fontforge.open(src)
donor = fontforge.open(donor_path)
donor.em = dst.em
W = dst['a'].width

added = 0
for cp in range(0x2800, 0x2900):
    if cp in dst or cp not in donor:
        continue
    donor.selection.select(cp)
    donor.copy()
    dst.createChar(cp)
    dst.selection.select(cp)
    dst.paste()
    g = dst[cp]
    g.transform(psMat.scale(W / g.width, 1))
    g.width = W
    added += 1

print('%s: W=%d braille added=%d' % (os.path.basename(src), W, added))
dst.generate(out)
