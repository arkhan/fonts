#!/usr/bin/env bash
# Build D2Coding (+ braille, Nerd Fonts mono, original family names) in a container.
# Output: export/nerd/. ./build.sh --install copies it to ~/.local/share/fonts/d2coding
# (close Emacs first: replacing fonts in use crashes it).
set -euo pipefail
cd "$(dirname "$0")"

engine=$(command -v podman || command -v docker) || { echo "podman or docker required" >&2; exit 1; }
opts=()
[ "$(basename "$engine")" = podman ] && opts+=(--userns=keep-id)

"$engine" build -t d2coding-build -f Containerfile .
"$engine" run --rm "${opts[@]}" -v "$PWD:/work:Z" d2coding-build

if [ "${1:-}" = --install ]; then
    dest=$HOME/.local/share/fonts/d2coding
    mkdir -p "$dest"
    rm -f "$dest"/*
    cp export/nerd/*.ttf "$dest"/
    fc-cache -f "$dest"
fi
