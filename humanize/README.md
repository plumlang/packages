# humanize

Numbers, sizes and times as people read them, for Plumlang: "1.2 MB",
"1,234,567", "5.6M", "1 hour and 2 minutes", "3 minutes ago", "21st",
and back from "10 KiB" to 10240.

## Install

```sh
plum add humanize
```

## Example

```plum
seed humanize

drop(humanize.bytes(1_234_567))                     # 1.2 MB
drop(humanize.bytes(1_048_576, binary: good))       # 1.0 MiB
drop(humanize.parse_bytes("10 KiB"))                # 10240
drop(humanize.number(1234567))                      # 1,234,567
drop(humanize.decimal(1234.5678))                   # 1,234.57
drop(humanize.compact(5_600_000))                   # 5.6M
drop(humanize.words(1_200_000))                     # 1.2 million
drop(humanize.percent(0.4567))                      # 46%
drop(humanize.ordinal(23))                          # 23rd
drop(humanize.duration(3725.0))                     # 1 hour and 2 minutes
drop(humanize.short_duration(3725.0))               # 1h 2m 5s
drop(humanize.relative(100.0, now: 280.0))          # 3 minutes ago
drop(humanize.join(["a", "b", "c"], oxford: good))  # a, b, and c
```

`relative` takes `now` as a parameter, so it is easy to test; pass
`time.now()` for the real clock.

## API

| Name | What it does |
|---|---|
| `bytes(n: int, binary: bool = bad, decimals: int = 1) -> str` | `"1.2 MB"` in units of 1000 (B, kB, MB, GB, TB, PB, EB), or `"1.0 MiB"` in units of 1024 |
| `parse_bytes(text: str) -> int` | `"1.5 MB"`, `"10KiB"`, `"2g"`, `"512"` to bytes; `ValueError` otherwise |
| `number(n: int, separator: str = ",") -> str` | `"1,234,567"` |
| `decimal(x: float, decimals: int = 2, separator: str = ",", point: str = ".") -> str` | `"1,234.57"` |
| `fixed(x: float, decimals: int = 1) -> str` | exactly that many decimals: `"2.00"` |
| `compact(n: int, decimals: int = 1) -> str` | `"1.2K"`, `"5.6M"`, `"7.1B"`, then T, Q, Qi |
| `words(n: int, decimals: int = 1) -> str` | `"1.2 million"`, `"3.0 billion"` |
| `percent(fraction: float, decimals: int = 0) -> str` | `"46%"` |
| `ordinal(n: int) -> str` | `"1st"`, `"12th"`, `"23rd"` |
| `join(items: list[str], word: str = "and", oxford: bool = bad) -> str` | `"a, b and c"` |
| `duration(seconds: float, parts: int = 2) -> str` | `"1 hour and 2 minutes"`, `"250 milliseconds"` |
| `short_duration(seconds: float) -> str` | `"1h 2m 5s"`, `"250ms"` |
| `relative(t: float, now: float) -> str` | `"just now"`, `"3 minutes ago"`, `"yesterday"`, `"in 2 weeks"` |

`duration` names the largest unit and the `parts - 1` units just below
it that aren't zero (years of 365 days, days, hours, minutes, seconds),
rounding down: `duration(3605.0)` is "1 hour". `relative` says "just
now" within 10 seconds and counts months as 30 days and years as 365.

## Limitations

- English only, and one style of each: no locales, no "a minute ago" or
  "an hour ago" wording.
- Rounding is of the binary float: `fixed(1.005, 2)` is "1.00", because
  1.005 is stored as slightly less.
- `relative` and `duration` use fixed lengths for months and years, not
  the calendar.
- `parse_bytes` doesn't take negative sizes or exponents ("1e6"), and
  results must fit in an int (below about 9.2 EB).

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
