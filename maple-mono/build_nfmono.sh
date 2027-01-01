#!/usr/bin/env bash
# Upstream Maple Mono, unpatched: slim width with one-cell Nerd Font icons, which
# upstream releases only for the default width.  Output: dist/*.zip
set -euo pipefail
dist=$(cd "$(dirname "$0")" && pwd)/dist
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git clone -q --depth 1 -b v8.1 https://github.com/subframe7536/maple-font "$work"
cat > "$work/run.sh" <<'RUN'
set -euo pipefail
export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt UV_PYTHON_PREFERENCE=only-managed
uv sync -q --locked --no-dev --python 3.13
for args in "--liga" "--normal --liga" "--no-liga" "--normal --no-liga"; do
    uv run --no-sync python build.py $args --width slim --nf-mono --no-hinted --format ttf --archive
done
# CN, default ligature profile only.  The zip is over GitHub's 100 MB file limit,
# so dist/SL-NFM-CN/ holds the unpacked fonts.
uv run --no-sync python build.py --liga --width slim --nf-mono --cn --no-hinted --format ttf --archive
RUN
cd "$work"
guix shell -C -F -N uv fontforge coreutils bash findutils grep sed git nss-certs gcc-toolchain zlib -- bash run.sh
mkdir -p "$dist"
find "$work" -name '*SL-NFMono-unhinted.zip' -exec cp -t "$dist" {} +
mkdir -p "$dist/SL-NFM-CN"
unzip -qo "$(find "$work" -name '*SL-NFMono-CN-unhinted.zip')" '*.ttf' LICENSE.txt -d "$dist/SL-NFM-CN"
