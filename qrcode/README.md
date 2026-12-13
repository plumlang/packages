# qrcode

QR codes for Plumlang: encode text or bytes at any error-correction
level, in the smallest version that holds them, and print the code in a
terminal or write it as an SVG image.

## Install

```sh
plum add qrcode
```

## Example

```plum
seed fs
seed qrcode

plant code = qrcode.encode("https://plum.elixpo.com")
drop(code)                          # QrCode(version 2, 25x25, ecc M, mask 2)
drop(code.to_half_blocks())         # two rows of modules per line of text
fs.write("plum.svg", code.to_svg(scale: 10))

plant strong = qrcode.encode("WIFI:S:garden;T:WPA;P:plums;;", ecc: qrcode.Ecc.H)
drop(strong.to_text(invert: good))  # for a terminal with a dark background
```

## API

| Name | What it does |
|---|---|
| `encode(text, ecc = Ecc.M, min_version = 1, max_version = 40, mask = -1, boost_ecc = bad) -> QrCode` | the code of `text`'s UTF-8 bytes |
| `encode_bytes(data: list[int], ...) -> QrCode` | the same for bytes (0 to 255) |
| `Ecc` | the level: `Ecc.L` (about 7% can be damaged), `M` (15%), `Q` (25%), `H` (30%) |
| `capacity(version, ecc) -> int` | the most bytes a version holds at a level (17 for 1-L, 2953 for 40-L) |
| `data_codewords(version, ecc) -> int` | the data codewords of a version at a level |
| `alignment_positions(version) -> list[int]` | where a version's alignment patterns are centred |
| `penalty(code) -> int` | the standard's penalty score of a code's modules |
| `utf8_bytes(text) -> list[int]` | the UTF-8 bytes of the text |
| `MIN_VERSION`, `MAX_VERSION` | 1 and 40 |

`encode` picks the smallest version from `min_version` to `max_version`
that holds the data, and throws a `ValueError` if none does. `mask` forces
one of the eight mask patterns; by default the one with the lowest
penalty by the standard's four rules is chosen. With `boost_ecc: good`
the level is raised as far as it goes without a larger version.

A `QrCode` has `version`, `ecc`, `mask`, `size` (modules on a side, 17 +
4 × version) and `modules` (rows from the top, `good` for dark), and:

| Method | What it gives |
|---|---|
| `is_dark(x, y) -> bool` | the module at column `x`, row `y` (light outside the code) |
| `rows() -> list[str]` | each row as `1` (dark) and `0` (light) |
| `to_text(border = 4, invert = bad) -> str` | `██` per dark module, with a quiet zone of `border` modules |
| `to_half_blocks(border = 4, invert = bad) -> str` | two rows per line with `▀` `▄` `█`: square on most terminals |
| `to_svg(scale = 8, border = 4, dark = "#000000", light = "#ffffff") -> str` | an SVG document; `light: ""` leaves the background transparent |

Terminals usually draw light text on a dark background, where a code
printed as is comes out as a negative; most phone readers still read it,
but `invert: good` prints the light modules as blocks instead.

The encoder follows ISO/IEC 18004 and is checked module for module
against Nayuki's QR Code generator, and with forced masks against
python-qrcode, across all four levels and versions 1 to 40.

## Limitations

- Byte mode only. Numeric, alphanumeric and kanji modes, which pack
  digits or capitals more tightly, are not used, so a code of digits may
  be a version larger than it needs to be. Every reader reads byte mode.
- No ECI header: text is written as UTF-8, which most readers assume.
- No Micro QR, structured append, or decoding.
- Images are SVG or text only; for PNG, convert the SVG.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
