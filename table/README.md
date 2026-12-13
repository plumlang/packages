# table

Render rows as aligned text tables: box-drawing, ASCII or Markdown
borders, alignment per column, and wrapping to fit a width. Widths are
terminal columns, so cells with colour codes (from the `ansi` package, say)
and wide characters (日本語, emoji) still line up.

## Install

```sh
plum add table
```

## Example

```plum
seed table

plant t = table.new(["Fruit", "Season", "Price", "Notes"])
t.add_row(["Plum", "late summer", "2.40", "sweet, dark purple skin"])
t.add_row(["Damson", "autumn", "3.10", "sharp; best in jam"])
t.add_row(["Greengage", "summer", "12.00", ""])
t.align(2, table.Align.Auto)
drop(t)
```

```text
╭───────────┬─────────────┬───────┬─────────────────────────╮
│ Fruit     │ Season      │ Price │ Notes                   │
├───────────┼─────────────┼───────┼─────────────────────────┤
│ Plum      │ late summer │  2.40 │ sweet, dark purple skin │
│ Damson    │ autumn      │  3.10 │ sharp; best in jam      │
│ Greengage │ summer      │ 12.00 │                         │
╰───────────┴─────────────┴───────┴─────────────────────────╯
```

Narrower, in ASCII:

```plum
t.border(table.Border.Ascii).width(44)
drop(t)
```

```text
+-----------+----------+-------+-----------+
| Fruit     | Season   | Price | Notes     |
+-----------+----------+-------+-----------+
| Plum      | late     |  2.40 | sweet,    |
|           | summer   |       | dark      |
|           |          |       | purple    |
|           |          |       | skin      |
| Damson    | autumn   |  3.10 | sharp;    |
|           |          |       | best in   |
|           |          |       | jam       |
| Greengage | summer   | 12.00 |           |
+-----------+----------+-------+-----------+
```

In one call, as Markdown:

```plum
drop(table.render(["key", "value"], [["a", "1"], ["b", "2"]], table.Border.Markdown))
```

```text
| key | value |
| --- | ----- |
| a   | 1     |
| b   | 2     |
```

`plum run .` in this package runs a demo (`example.plum`).

## API

| Call | |
|---|---|
| `table.new(headers = [])` | a `Table`; no header row when `headers` is empty |
| `table.render(headers, rows, style = Border.Rounded) -> str` | a table in one call |
| `table.from_records(records: list[map[str, str]])` | a `Table` with a column per key, in the order keys first appear |
| `table.is_number(cell) -> bool` | what `Align.Auto` counts as a number: `42`, `-1.5`, `1,200`, `2.5e3`, `50%` |

A `Table` has these methods; the ones that change it return it, so they
chain:

| Method or field | |
|---|---|
| `add_row(cells)`, `add_rows(rows)` | add rows (`list[str]` each); short rows are filled with `""` |
| `align(column, how)` | `Align.Left` (default), `Right`, `Center`, or `Auto`: right if every cell below the header is a number |
| `border(style)` | `Border.Rounded` (default), `Light`, `Heavy`, `Double`, `Ascii`, `Markdown`, `Blank` |
| `column_width(column, columns)` | wrap that column's text at that width |
| `width(columns)` | fit the whole table in that many columns (0: no limit) |
| `render() -> str`, `to_str()` | the text, with no line break at the end (`""` for an empty table) |
| `column_count() -> int` | the number of columns |
| `headers`, `rows`, `style`, `padding` (1), `row_lines` (`bad`), `max_width` (0) | fields you can set directly |

Columns count from 0. Cells may hold line breaks (`"two\nlines"`). Text
wraps at spaces, and inside a word only when the word is longer than the
column. `width(n)` narrows the widest columns first, preferring columns
that can still wrap between words; it stops when every column is one
character wide. Header cells are always left-aligned (except in
Markdown, where the separator row carries the alignment). In Markdown,
`|` is escaped and line breaks become `<br>`; widths are not limited.

A negative column, width or padding is a `ValueError`.

## Limitations

- Cells are text: format numbers before adding them (`"{price:.2}"`).
- Character widths use fixed tables for wide and zero-width characters,
  close to what terminals do but not the full Unicode data; emoji
  sequences joined with ZWJ may be measured wider than they show.
- When a coloured cell wraps, each line is reset at its end and the colour
  reopened on the next; only SGR (colour and style) sequences are tracked.
- No column spans, footers or titles.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
