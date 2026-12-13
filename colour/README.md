# colour

Colours for Plumlang: read any CSS colour (hex, `rgb()`, `hsl()` or one of
the 148 names), convert between RGB, HSL and HSV, make lighter, darker,
mixed or inverted colours, and check text contrast against WCAG 2.

## Install

```sh
plum add colour
```

## Example

```plum
seed colour

plant brand = colour.parse("rebeccapurple")
drop(brand)                          # #663399
drop(brand.css_rgb())                # rgb(102, 51, 153)
drop(brand.css_hsl())                # hsl(270, 50%, 40%)
drop(brand.lighten(0.1))             # #8040bf
drop(brand.with_alpha(0.5).css_rgb())  # rgba(102, 51, 153, 0.5)
drop(colour.mix(brand, colour.parse("white"), 0.25))  # #8c66b3

plant white = colour.parse("#fff")
drop(colour.contrast(colour.parse("#777"), white))    # 4.478089453577214
drop(colour.readable(colour.parse("#777"), white))    # bad
drop(colour.text_on(brand))                           # #ffffff
drop(colour.nearest_name(colour.parse("hsl(9, 100%, 64%)")))  # tomato
```

## API

Hue is in degrees (0 up to 360); saturation, lightness, value, alpha and
amounts are from 0 to 1.

| Name | What it does |
|---|---|
| `Colour(r, g, b, a = 1.0)` | a colour: channels 0 to 255, alpha 0 to 1 (`ValueError` outside); `==` compares channels and alpha |
| `rgb(r, g, b, a = 1.0)` | the same as `Colour(...)` |
| `from_hsl(h, s, l, a = 1.0)`, `from_hsv(h, s, v, a = 1.0)` | a colour from HSL or HSV; any hue, read around the wheel |
| `parse(text) -> Colour` | `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa` (`#` optional), `rgb()`/`rgba()`, `hsl()`/`hsla()` (comma or space form, `/ alpha`, `deg`/`turn`/`rad`/`grad`), a CSS name or `transparent`; `ValueError` says what is wrong |
| `is_valid(text) -> bool` | would `parse` accept it? |
| `named(name) -> Colour?` | a CSS named colour, any case |
| `names() -> list[str]` | the 148 CSS names, alphabetically |
| `name_of(c) -> str?` | the CSS name of exactly this colour |
| `nearest_name(c) -> str` | the CSS name of the nearest colour by `distance` |
| `c.hex()`, `str(c)` | `#rrggbb`, or `#rrggbbaa` when not opaque |
| `c.css_rgb()`, `c.css_hsl()` | `rgb(...)`/`rgba(...)`, `hsl(...)`/`hsla(...)` |
| `c.hsl() -> Hsl`, `c.hsv() -> Hsv` | the colour as `Hsl(h, s, l, a)` or `Hsv(h, s, v, a)`; each has `to_colour()` |
| `c.with_alpha(a)` | the same colour with another alpha |
| `c.lighten(x)`, `c.darken(x)` | lightness up or down by `x`, as Sass's `lighten`/`darken` |
| `c.saturate(x)`, `c.desaturate(x)` | saturation up or down by `x` |
| `c.rotate(degrees)`, `c.complement()` | the hue turned; the complement is 180 degrees |
| `c.invert()`, `c.greyscale()` | 255 minus each channel; a grey of the same Rec. 709 luma |
| `c.luminance() -> float` | WCAG 2 relative luminance, 0 to 1 |
| `c.is_dark() -> bool` | does white text contrast more with it than black? |
| `mix(a, b, amount = 0.5)` | `amount` of `b` mixed into `a`, channel by channel |
| `contrast(a, b) -> float` | WCAG 2 contrast ratio, 1 to 21 |
| `readable(fg, bg, level = "AA", large = bad) -> bool` | meets WCAG AA (4.5, large 3) or AAA (7, large 4.5)? |
| `text_on(bg) -> Colour` | black or white, whichever reads better on `bg` |
| `distance(a, b) -> float` | CIE76 Delta E in CIELAB: 0 same, about 2.3 just noticeable, 100 black to white |

## Limitations

- sRGB only, 8 bits a channel. CSS Color 4's other spaces and functions
  (`hwb()`, `lab()`, `lch()`, `oklch()`, `color()`, `color-mix()`) aren't
  read, and HSL to RGB rounds to whole channels, so a round trip through
  `lighten` and back can move a channel by one.
- Contrast, luminance, `distance` and `nearest_name` ignore alpha; blend
  a translucent colour over its background with `mix` first.
- `mix` is a straight line in sRGB, like Sass's for opaque colours, not
  a perceptual mix. `distance` is CIE76, not the newer CIEDE2000.
- Comparing an optional colour with `==` (`colour.named("navy") ==
  colour.rgb(0, 0, 128)`) compares identity in plum 2.3.0; unwrap it
  first with `??` or `if plant`.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
