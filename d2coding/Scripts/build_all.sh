#!/usr/bin/env bash
# Pipeline (runs in the container, or locally with the same env vars):
#  1. take the D2Coding TTFs from the release (D2CODING_DIR), plain and ligature
#  2. add braille (the release has none)
#  3. patch with Nerd Fonts (single width)
#  4. restore the original family name and tune terminal metrics
set -euo pipefail
cd "$(dirname "$0")/.."

src=${D2CODING_DIR:-/opt/d2coding}
work=.font-build
rm -rf "$work" export/nerd
mkdir -p "$work/braille" export/nerd
PATCHER_DIR=${PATCHER_DIR:-/opt/patcher}

# family name to restore -> files
for f in "$src"/D2Coding/*.ttf "$src"/D2CodingLigature/*.ttf; do
    base=$(basename "$f")
    fontforge -quiet -lang=py -script Scripts/add_braille.py "$f" "$work/braille/$base"
done

for f in "$work"/braille/*.ttf; do
    (
        tmp=$(mktemp -d)
        fontforge -lang=py -script "$PATCHER_DIR/font-patcher" --complete --mono \
            --no-progressbars --makegroups 0 -out "$tmp" "$f" >"$tmp/log" 2>&1 || { cat "$tmp/log"; exit 1; }
        mv "$tmp"/*.ttf "export/nerd/$(basename "$f")"
        rm -rf "$tmp"
    ) &
done
wait

# names: the family is read from the source file, so each file gets back its own
for f in export/nerd/*.ttf; do
    fam=$(python3 -c "import sys;from fontTools.ttLib import TTFont;print(TTFont(sys.argv[1])['name'].getDebugName(1))" "$src/$( [[ $f == *ligature* ]] && echo D2CodingLigature || echo D2Coding )/$(basename "$f")")
    python3 Scripts/rename_family.py "$fam" "$f"
done
python3 Scripts/terminal_tune.py export/nerd/*.ttf
