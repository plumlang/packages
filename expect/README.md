# expect

Fluent assertions for `plum test`, with failure messages that show both
values and exactly where they differ.

```text
user: expected values to be equal
at $.langs[1]: the strings differ
  expected: "rust"
  actual:   "c"
whole value:
  expected: {"name":"Ada","langs":["plum","rust"]}
  actual:   {"name":"Ada","langs":["plum","c"]}
```

## Install

```sh
plum add expect
```

## Example

```plum
# shop_test.plum
seed expect

branch test_cart() {
    plant items = ["pear", "plum"]
    expect.that(items).to_contain("plum").to_have_length(2)
    expect.that(0.1 + 0.2).to_be_close_to(0.3)
    expect.that("order 66").to_match("^order \\d+$")
    expect.that({"id": 7, "tags": ["new"]}).to_equal({"tags": ["new"], "id": 7})
    expect.calling(() => {
        int("seven")
    }).to_throw("ParseError", containing: "seven")
}
```

`plum test` runs it. Every matcher that fails throws an `AssertError`, so
the test fails with the message; one that passes returns the expectation,
so matchers chain.

## API

`expect.that(actual, label = "")` takes any data value: `int`, `float`,
`str`, `bool`, `none`, and lists and maps (with `str` keys) of them,
nested. (It takes a `Json`; every such value converts to one.) A `label`
starts each failure message: `expect.that(n, "user count")`.

| Matcher | Passes when the value |
|---|---|
| `to_equal(expected)` / `not_to_equal(other)` | is (not) equal: lists item by item, maps key by key in any order, numbers by value (`1` equals `1.0`, NaN equals NaN) |
| `to_be_none()` / `not_to_be_none()` | is (not) `none` |
| `to_be_true()`, `to_be_false()` | is the bool `good` / `bad` |
| `to_be_a(type_name)` | is an `"int"`, `"float"`, `"number"` (either), `"str"`, `"bool"`, `"list"`, `"map"` or `"none"` |
| `to_be_greater_than(n)`, `to_be_at_least(n)`, `to_be_less_than(n)`, `to_be_at_most(n)` | is a number compared so |
| `to_be_between(low, high)` | is a number from `low` to `high`, both included |
| `to_be_close_to(x, tolerance = 1e-9, relative = 0.0)` | is a number within `tolerance` of `x`, or within `relative * abs(x)` if that is larger |
| `to_contain(item)` / `not_to_contain(item)` | is a list holding an item equal to `item`, a string containing it, or a map with it as a key |
| `to_have_entry(key, value)` | is a map whose `key` equals `value` |
| `to_have_length(n)` | is a list, string (in characters) or map of `n` |
| `to_be_empty()` | is an empty list, string or map |
| `to_start_with(prefix)`, `to_end_with(suffix)` | is a string so |
| `to_match(regex)` / `not_to_match(regex)` | is a string the regular expression matches somewhere (anchor with `^` and `$`) |
| `to_satisfy(check, description = "the check")` | gives `good` from `check: (Json) -> bool` |

Errors:

| Call | |
|---|---|
| `expect.calling(f, label = "").to_throw(type_name = "", containing = "") -> Error` | runs `f: () -> none`; passes if it throws an error whose tree is `type_name` (any error if `""` or `"Error"`) and whose message contains `containing`; gives the error |
| `expect.calling(f).not_to_throw()` | passes if `f` throws nothing |

Also: `expect.fail(message)` fails the test now, and `expect.equal(a,
b) -> bool` compares as `to_equal` does.

### Regular expressions

`to_match` uses a small backtracking engine: literals, `.`, classes
`[a-z]` and `[^...]`, `\d \w \s \D \W \S`, `\b \B`, `\n \t \r`, escaped
punctuation, `^ $`, groups `( )` and `(?: )`, `|`, and `* + ? {n} {n,}
{n,m}` (add `?` for lazy). A bad pattern is a `ValueError`. Plumlang
strings interpolate `{...}`, so write `\\d` for `\d` and `\{3\}` for
`{3}`: `"^\\d\{4\}$"`.

## Limitations

- Plumlang has no generic functions, so values go through `Json`: tree
  objects can't be passed to `that`. Compare their fields, or what
  `to_str()` gives.
- `to_throw` matches the error's tree by its exact name: `"ValueError"`
  doesn't accept a subtree of `ValueError` (only `"Error"` accepts all).
  For anything finer, check the returned error with `is`.
- The regular expressions have no captures, lookaround or backreferences,
  and classes like `[\W]` are not supported. A pattern with deeply
  nested repetition can take exponential time, as in most backtracking
  engines.
- Messages show numbers as JSON does, so an int and a float that are equal
  pass `to_equal`; use `to_be_a` to check the type as well.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
