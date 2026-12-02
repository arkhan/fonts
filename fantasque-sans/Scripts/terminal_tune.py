#!/usr/bin/env python3
"""Make fonts safe for terminal grids: terminal_tune.py FILE...

Enforces (idempotent): monospace flags, one advance width, consistent vertical
metrics (hhea == typo, win covers them, USE_TYPO_METRICS), and an underline that
is thin, clear of the glyph bottoms and identical in every style.
"""
import sys

from fontTools.ttLib import TTFont

for path in sys.argv[1:]:
    f = TTFont(path)
    upm = f['head'].unitsPerEm
    os2, hhea, post, hmtx = f['OS/2'], f['hhea'], f['post'], f['hmtx']
    adv = hmtx['a'][0]

    post.isFixedPitch = 1
    os2.panose.bProportion = 9
    os2.xAvgCharWidth = adv

    asc, desc = os2.sTypoAscender, os2.sTypoDescender  # design values are the source of truth
    hhea.ascent, hhea.descent, hhea.lineGap = asc, desc, 0
    os2.sTypoLineGap = 0
    os2.usWinAscent = max(os2.usWinAscent, asc)
    os2.usWinDescent = max(os2.usWinDescent, -desc)
    os2.fsSelection |= 1 << 7  # USE_TYPO_METRICS

    # Underline: one fixed geometry for every style of every family (fractions of the em), so it
    # does not jump when a terminal or rofi mixes Regular and Bold. Sources disagree wildly
    # (position -77 vs -192, thickness 96-213 in Fantasque alone).
    thick = round(0.045 * upm)
    pos = -(round(0.075 * upm) + thick // 2)
    pos = max(pos, desc + thick // 2 + 1)  # stay inside the descent
    post.underlinePosition, post.underlineThickness = pos, thick

    f.save(path)
    print('%s: adv=%d metrics=%d/%d underline=%d/%d' % (path, adv, asc, desc, pos, thick))
