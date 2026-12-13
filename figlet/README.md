# figlet

Big letters made of small ones, for banners in a terminal, in Plumlang.
Two fonts are built in and cover every printable ASCII character, with
lowercase letters and descenders; any FIGlet font file (`.flf`) can be
read too, and is put together with full width, kerning or smushing the
way the `figlet` program does it.

## Install

```sh
plum add figlet
```

## Example

```plum
seed figlet

drop(figlet.render("Plum!"))
```

```text
####  #             #
#   # #             #
####  #  #  # ####  #
#     #  #  # # # #
#      #  ### # # # #

```

```plum
drop(figlet.render("2.3", font_name: "block"))
```

```text
 ███    ████
█   █       █
  ██     ███
 █          █
█████ █ ████

```

With a FIGlet font file, such as `standard.flf` from the figlet
distribution:

```plum
seed fs
seed figlet

plant standard = figlet.parse_font(fs.read("standard.flf"), name: "standard")
drop(standard.render("Hello"))
```

```text
 _   _      _ _
| | | | ___| | | ___
| |_| |/ _ \ | |/ _ \
|  _  |  __/ | | (_) |
|_| |_|\___|_|_|\___/

```

## API

| Name | What it does |
|---|---|
| `render(text: str, font_name: str = "standard", layout: str = "", width: int = 0) -> str` | `text` as a banner in a built-in font |
| `fonts() -> list[str]` | the built-in fonts: `["standard", "block"]` |
| `font(name: str) -> Font` | a built-in font; `ValueError` for another name |
| `parse_font(text: str, name: str = "font") -> Font` | a font from the text of a `.flf` file; `ValueError` saying where it isn't one |
| `Font.render(text: str, layout: str = "", width: int = 0) -> str` | `text` in that font |
| `Font.has(ch: str) -> bool` | has the font a glyph for `ch`? |
| `Font` fields | `name`, `height`, `hardblank`, `layout`, `rules`, `glyphs` (each character's rows) |

- **`layout`**: `"full"` puts every glyph at its full width, `"fit"`
  moves glyphs together until they touch (FIGlet's kerning), `"smush"`
  moves them one column further where the two characters that meet can
  merge (FIGlet's smushing, with the font's rules: equal characters,
  underscore, hierarchy, opposite pairs, big X and hardblanks, or
  universal smushing for a font that names none). `""`, the default,
  uses the font's own layout: "full" for the built-in fonts, and what the
  `.flf` header says for the others.
- **`width`**: above 0, words that would make a banner wider than
  `width` columns start a new banner below. A single word wider than
  `width` is not broken.
- Each line of `text` becomes its own banner, one under the other.
  Characters the font has no glyph for are left out, and lines end
  without trailing spaces.

The built-in fonts are six rows high (five above the baseline and one
for descenders), drawn with `#` ("standard") or `█` ("block").

## Limitations

- Only horizontal layout, left to right. The vertical smushing rules,
  right-to-left fonts and FIGlet control files (`.flc`) aren't
  supported.
- Compressed (`.flf` inside zip) fonts aren't read: give `parse_font` the
  plain text.
- No FIGlet fonts are shipped besides the two built-in ones; FIGlet's own
  fonts come with the figlet program under their own licences.
- `width` counts characters, so wide (East Asian) characters in a font
  make lines look wider than they count.

The built-in fonts were drawn for this package.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
