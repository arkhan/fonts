#!/usr/bin/env bash
# Upstream Maple Mono, unpatched: slim width with one-cell Nerd Font icons, which
# upstream releases only for the default width.  Output: dist/*.zip
set -euo pipefail
dist=$(cd "$(dirname "$0")" && pwd)/dist
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git clone -q --depth 1 -b v8.0 https://github.com/subframe7536/maple-font "$work"
cat > "$work/run.sh" <<'RUN'
set -euo pipefail
export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt UV_PYTHON_PREFERENCE=only-managed
uv sync -q --locked --no-dev --python 3.13
for args in "--liga" "--normal --liga" "--no-liga" "--normal --no-liga"; do
    uv run --no-sync python build.py $args --width slim --nf-mono --no-hinted --format ttf --archive
done
# CN, default ligature profile only.  Too big for git (over 100 MB): the zip is
# a release asset of arkhan/fonts, tag maple-mono-8.0.
uv run --no-sync python build.py --liga --width slim --nf-mono --cn --no-hinted --format ttf --archive
RUN
cd "$work"
guix shell -C -F -N uv fontforge coreutils bash findutils grep sed git nss-certs gcc-toolchain zlib -- bash run.sh
mkdir -p "$dist"
find "$work" -name '*SL-NFMono-unhinted.zip' -exec cp -t "$dist" {} +
find "$work" -name '*SL-NFMono-CN-unhinted.zip' -exec cp -t "$dist/.." {} +
