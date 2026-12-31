# fonts

Custom builds of programming fonts, each built in a container (podman or docker)
with extra symbols, braille, Nerd Fonts (single width) and terminal metric tuning.

| Dir | Base | Ligatures | Family name |
|---|---|---|---|
| `monofoki/` | [monofoki](https://github.com/datMaffin/monofoki) (Mononoki fork) | Fira Code, baked into the sources | `monofoki` |
| `fantasque-sans/` | [Fantasque Sans Mono](https://github.com/belluzj/fantasque-sans) | the font's own | `Fantasque Sans Mono` |
| `code-new-roman/` | [Code New Roman](https://github.com/sdwolf/CodeNewRoman) | Fira Code, added at build | `Code New Roman` |
| `maple-mono/` | [Maple Mono](https://github.com/subframe7536/maple-font) 8.004 | its own, plus generic tags | `Maple Mono SL NFM CN` |
| `d2coding/` | [D2Coding](https://github.com/naver/d2-coding-font) VER1.4.0 | its own (ligature variant) | `D2Coding`, `D2Coding ligature` |

Build any of them with `./build.sh` inside its directory (`--install` copies the
result to `~/.local/share/fonts/`; close Emacs first). Output goes to `export/nerd/`.

Each font keeps its own license (SIL OFL 1.1); see the `LICENSE*` files in each dir.
Donor glyphs come from DejaVu Sans Mono and Cascadia Code; icons from Nerd Fonts.

The built fonts (Nerd Font mono, original family names) are committed in `<dir>/dist/` for
monofoki, fantasque-sans, code-new-roman and d2coding. Maple Mono is not (76 MB for the CN
build): run its `./build.sh`.

`maple-mono/dist/` holds something else: upstream Maple Mono 8.0, unpatched, slim width
with Nerd Font mono icons (`Maple Mono SL NFM`), built by `maple-mono/build_nfmono.sh`. `dist/SL-NFM-CN/` adds CJK (`Maple Mono SL NFM CN`,
default ligature profile only).
