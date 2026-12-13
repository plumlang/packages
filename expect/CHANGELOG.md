# Changelog

## 1.0.1 - 2026-12-13

- Works the same on Plumlang 2.3 and 2.4. From 2.4, `type_of` on a
  `Json` value gives "Json", so `to_be_a("int")` failed on every value
  and ints past 2^53 compared as floats (`9007199254740993` equalled
  `9007199254740992`). `to_be_a` and number comparison now ask the
  value itself (`type_name`, `int()`, and the JSON text to tell an int
  from a float).
- `to_be_a` knows only the kinds it documents: a tree object no longer
  passes `to_be_a` with its tree's name, as it did on 2.3.

## 1.0.0 - 2026-12-13

- First release: `expect.that(value)` with `to_equal` (path to the first
  difference, line diff for multi-line strings), `to_contain`,
  `to_have_length`, `to_have_entry`, comparisons, `to_be_close_to`,
  `to_match` (regular expressions), `to_satisfy` and more;
  `expect.calling(f).to_throw(...)` and `not_to_throw()`.
