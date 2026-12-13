# ansi

Colours and styles for terminal text, with ANSI escape codes. It follows
[NO_COLOR](https://no-color.org): when colour is off, every function
gives the text back unchanged, so the same code prints cleanly into a
pipe or a log file.

> A standard `terminal` module is planned for Plumlang. This package is
> small on purpose, and will stay useful as a thin layer until then.

## Install

```sh
plum add ansi
```

## Example

```plum
seed ansi

drop(ansi.green("✔ passed") + "  " + ansi.red("✘ failed"))
drop(ansi.style(" PLUM ", ["bold", "white", "bg_magenta"]))
drop(ansi.hex("#8e44ad", "true colour") + " " + ansi.fg256(208, "256 colours"))
drop(ansi.link("https://plum.elixpo.com", "a clickable link"))

plant label = ansi.bold(ansi.cyan("name"))
drop("[" + ansi.pad_end(label, 8) + "]")   # padded by what shows, not by bytes
drop(ansi.width(label), ansi.strip(label)) # 4 name
```

`plum run .` in this package runs a demo (`example.plum`).

## When colour is on

`ansi.enabled()` decides once, the first time anything asks:

1. `NO_COLOR` set to anything but `""`: off.
2. `FORCE_COLOR` set to anything but `""` or `"0"`: on (`FORCE_COLOR=0`: off).
3. `TERM=dumb`: off.
4. Otherwise on when standard output is a terminal.

`ansi.set_enabled(good or bad)` overrides it for the rest of the program
(for a `--color` option, or in tests). `ansi.color_from_env(no_color,
force_color, term, tty)` is the rule itself, for programs that want to
apply it to other streams.

## API

| Call | Gives |
|---|---|
| `bold dim italic underline blink inverse hidden strike` | `(text: str) -> str`, a style |
| `black red green yellow blue magenta cyan white gray` | a foreground colour |
| `bright_red bright_green bright_yellow bright_blue bright_magenta bright_cyan bright_white` | a bright foreground colour |
| `bg_black bg_red bg_green bg_yellow bg_blue bg_magenta bg_cyan bg_white bg_gray` | a background colour |
| `fg256(n, text)`, `bg256(n, text)` | a colour of the 256-colour palette, `n` 0 to 255 |
| `rgb(r, g, b, text)`, `bg_rgb(r, g, b, text)` | a true (24-bit) colour, each part 0 to 255 |
| `hex(color, text)`, `bg_hex(color, text)` | a `"#rrggbb"` or `"#rgb"` colour |
| `parse_hex(color) -> list[int]` | `[r, g, b]` of a hex colour |
| `style(text, names: list[str])` | the styles and colours named, in order (`["bold", "red", "bg_white"]`) |
| `wrap(text, open, close)` | any SGR codes: `wrap(t, "1;4", "22;24")` |
| `link(url, text)` | an OSC 8 hyperlink |
| `reset() cursor_up(n) cursor_down(n) cursor_column(n) hide_cursor() show_cursor() clear_line() clear_screen()` | control sequences (`""` when colour is off) |
| `strip(text)` | the text without escape sequences (SGR, other CSI, OSC) |
| `width(text)`, `char_width(ch)` | terminal columns: escapes count 0, wide East Asian characters and emoji 2, combining marks 0 |
| `pad_end(text, columns)`, `pad_start(text, columns)` | padded with spaces up to `columns` by `width` |
| `enabled()`, `set_enabled(on)`, `color_from_env(...)` | whether colour is on (above) |
| `ESC`, `RESET` | the escape character, and the reset sequence |

Nested colours work: `red("a " + blue("b") + " c")` keeps " c" red,
because a closing code inside the text reopens the outer style.

Out-of-range numbers and bad hex colours throw a `ValueError`, as does
an unknown name in `style`.

## Limitations

- Terminal detection asks the shell (`[ -t 1 ]`), since the standard
  library has no `isatty` yet: it starts one small process the first
  time `enabled()` runs. On Windows, colour is on only in Windows
  Terminal, ConEmu or ANSICON (or with `FORCE_COLOR`).
- Detection looks at standard output only; for standard error, use
  `color_from_env` and `set_enabled`.
- `width` uses fixed tables for wide and zero-width characters, close to
  what terminals do but not the full Unicode `wcwidth` data; grapheme
  clusters (emoji with skin tones, flags) may count wider than shown.
- No colour-depth detection: 256 and true colours are sent as asked.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
