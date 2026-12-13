# roman

Roman numerals for Plumlang: write a number from 1 to 3999 as a Roman
numeral, read one back, and find out exactly why a string isn't one.

## Install

```sh
plum add roman
```

## Example

```plum
seed roman

drop(roman.encode(1994))                 # MCMXCIV
drop(roman.encode(2026, lower: good))    # mmxxvi
drop(roman.decode("MDCLXVI"))            # 1666
drop(roman.is_valid("IIII"))             # bad
drop(roman.problem("IIII") ?? "valid")   # it is not in standard form: 4 is written IV
drop(roman.decode_lenient("IIII"))       # 4
```

## API

| Name | What it does |
|---|---|
| `encode(n: int, lower: bool = bad) -> str` | the numeral for 1 to 3999; `ValueError` outside that range |
| `decode(text: str) -> int` | the value of a standard numeral (either case); `ValueError` saying why otherwise |
| `is_valid(text: str) -> bool` | is `text` a standard numeral? |
| `problem(text: str) -> str?` | why `text` isn't a standard numeral, or `none` |
| `decode_lenient(text: str) -> int` | any string of Roman digits by the subtractive rule, unchecked (`IIII` is 4, `IC` is 99) |
| `MIN`, `MAX` | 1 and 3999 |

"Standard" is the form `encode` writes: I, X, C and M at most three
times in a row, V, L and D once, and only the subtractive pairs IV, IX,
XL, XC, CD and CM. A numeral is standard exactly when `encode(decode(x))`
gives it back.

## Limitations

- Only 1 to 3999. There is no zero, no negatives, and no vinculum
  (overline) or apostrophus forms for larger numbers;
  `decode_lenient("MMMM")` reads 4000 but `encode(4000)` refuses.
- Only the ASCII letters I V X L C D M, not the Unicode Roman numeral
  characters (U+2160 to U+2188).

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
