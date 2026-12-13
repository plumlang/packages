# ascii-chart

Charts for the terminal from lists of numbers: line charts with a
labelled y axis, several series on one chart, and one-line sparklines.

## Install

```sh
plum add ascii-chart
```

Seed it as `ascii_chart` (a `-` in a package name is `_` in `seed`).

## Example

```plum
seed math
seed ascii_chart

plant wave: list[float] = []
for i in 0..60 {
    wave.push(15.0 * math.sin(float(i) * math.PI * 4.0 / 60.0))
}
drop(ascii_chart.line(wave, height: 8))
drop(ascii_chart.sparkline([1.0, 5.0, 22.0, 13.0, 5.0]))   # ▁▂█▅▂
drop(ascii_chart.line([1.0, 3.0, 2.0, 5.0, 4.0], height: 4, decimals: 0))
```

```text
 14.92 ┤     ╭───╮                         ╭───╮
 11.19 ┤   ╭─╯   ╰─╮                     ╭─╯   ╰─╮
  7.46 ┤ ╭─╯       ╰─╮                 ╭─╯       ╰─╮
  3.73 ┤╭╯           ╰╮               ╭╯           ╰╮
  0.00 ┤╯             ╰╮             ╭╯             ╰╮
 -3.73 ┤               ╰╮           ╭╯               ╰╮           ╭─
 -7.46 ┤                ╰─╮       ╭─╯                 ╰─╮       ╭─╯
-11.19 ┤                  ╰─╮   ╭─╯                     ╰─╮   ╭─╯
-14.92 ┤                    ╰───╯                         ╰───╯

▁▂█▅▂
5 ┤  ╭╮
4 ┤  │╰─
3 ┤╭╮│
2 ┤│╰╯
1 ┤╯
```

## API

| Name | What it does |
|---|---|
| `line(series: list[float], height = 10, decimals = 2, low: float? = none, high: float? = none) -> str` | a line chart, one column per value, `height` + 1 rows, each ending in `\n` |
| `lines(series: list[list[float]], ...) -> str` | several series on the same axes, drawn in order (a later one is on top where they cross); they may differ in length |
| `sparkline(values: list[float], low: float? = none, high: float? = none) -> str` | one bar per value, `▁` for the lowest to `█` for the highest |
| `from_ints(values: list[int]) -> list[float]` | a `list[int]` as floats, for the charts |
| `BARS` | the eight sparkline bars |

- The y axis spans the lowest to the highest value; `low` and `high`
  widen it to include those (`low: 0.0` starts it at zero). Labels have
  `decimals` decimals, rounded half away from zero.
- For `sparkline`, `low` and `high` fix the scale, so sparklines of
  different data compare; values outside it are clamped.
- A flat series is one line (`2.00 ┤───`); equal sparkline values all
  give the middle bar `▄`.
- `NAN` is a gap: nothing is drawn for it.
- An empty series, one that is all `NAN`, an infinite value, a `height`
  below 1 or `high` below `low` is a `ValueError`.

## Limitations

- One column per value: a series wider than the terminal wraps. Average
  or sample long series down first.
- No colours, no x-axis labels, no legend.
- Box-drawing and block characters need a UTF-8 terminal and a font that
  has them.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
