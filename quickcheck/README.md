# quickcheck

Property-based testing for `plum test`. Instead of picking examples by
hand, say what must hold for every input; quickcheck tries 100 random
inputs, small ones first, and when one fails it **shrinks** it to a
small counterexample and prints the **seed** that makes it again:

```text
property "every list is sorted" failed after 4 runs (seed 2841637548)
  counterexample: [0,-1]
  shrunk from:    [813,478,-656] in 11 steps
  reason: the property returned bad
  run it again with QUICKCHECK_SEED=2841637548
```

## Install

```sh
plum add quickcheck
```

## Example

```plum
# sort_test.plum
seed quickcheck as qc

branch test_sorting_keeps_every_item() {
    qc.for_all_ints((xs) => len(xs.sorted()) == len(xs))
}

branch test_sorting_twice_changes_nothing() {
    qc.for_all_ints((xs) => xs.sorted().sorted() == xs.sorted())
}

branch test_trim_is_idempotent() {
    qc.for_all_str((s) => s.trim().trim() == s.trim())
}

branch test_ages() {
    plant person = qc.record({"name": qc.text(qc.LOWERCASE, min_len: 1), "age": qc.integers(0, 120)})
    qc.check(person, (p) => {
        assert((p.get("age").int() ?? -1) >= 0, "age is never negative")
        return len(p.get("name").str() ?? "") >= 1
    }, name: "people have names")
}
```

A property fails by returning `bad` or by throwing, so `assert` (and the
`expect` package) work inside it.

## API

### Running properties

| Call | |
|---|---|
| `qc.check(gen, prop, name = "property", config = Config())` | run `prop: (Json) -> bool` on values from `gen`; on a failure, throw an `AssertError` with the shrunk counterexample and the seed |
| `qc.run(gen, prop, name, config) -> Outcome` | the same without throwing: `passed`, `runs`, `seed_value`, `counterexample`, `original`, `shrinks`, `reason`, and `report()` |
| `qc.for_all_int(prop, low = -1000, high = 1000, name, config)` | `check` with `prop: (int) -> bool` |
| `qc.for_all_float(prop, low = -1000.0, high = 1000.0, name, config)` | `(float) -> bool` |
| `qc.for_all_str(prop, alphabet = PRINTABLE, name, config)` | `(str) -> bool` |
| `qc.for_all_ints(prop, low, high, name, config)` | `(list[int]) -> bool` |
| `qc.for_all_strs(prop, alphabet, name, config)` | `(list[str]) -> bool` |
| `qc.Config(runs = none, seed_value = none, max_size = 100, max_shrink_tries = 2000)` | how many cases (default `QUICKCHECK_RUNS`, else 100), the seed (default `QUICKCHECK_SEED`, else random), the largest size, and the shrinking budget |
| `qc.sample(gen, count = 10, seed_value = 1, max_size = 100) -> list[Json]` | some values of a generator, to see what it makes |

`qc.ints_of(v)` and `qc.strs_of(v)` turn a `Json` list into a
`list[int]` or `list[str]` inside a property.

**Sizes.** Case `i` of `n` is made at size `i * max_size / (n - 1)`, so
the first cases are empty lists and short strings and later ones grow.

**Reproducing.** Every run uses one seed, shown in the report. Set
`QUICKCHECK_SEED` to it (or `Config(seed_value: ...)`) and the same cases
come again, in the same order.

### Generators

A `Gen` makes `Json` values, so generators nest freely.

| Generator | Makes | Shrinks toward |
|---|---|---|
| `qc.integers(low = -1000, high = 1000)` | ints, both ends included | the one nearest 0 |
| `qc.small_integers()` | ints from `-size` to `size` | 0 |
| `qc.any_integer()` | ints up to about ±2.3e18, with 0, ±1 and the extremes more often | 0 |
| `qc.floats(low = -1000.0, high = 1000.0)` | floats | the one nearest 0, then whole numbers |
| `qc.booleans()` | `good` or `bad` | `bad` |
| `qc.text(alphabet = PRINTABLE, min_len = 0, max_len = 100)` | strings | shorter, then the alphabet's first character |
| `qc.lists(item, min_len = 0, max_len = 100)` | lists of `item`'s values | fewer items, then smaller items |
| `qc.tuple([g1, g2, ...])` | a list with one value from each | each position |
| `qc.record({"key": gen, ...})` | a map with a value for each key | each field |
| `qc.one_of([v1, v2, ...])` | one of the values | the first |
| `qc.any_of([g1, g2, ...])` | a value from one of the generators | with each of them |
| `qc.constant(v)` | always `v` | |
| `qc.such_that(gen, keep)` | values `keep: (Json) -> bool` accepts (100 tries each, then a `ValueError`) | kept values only |
| `qc.from_fn(name, make)` | your own: `make: (Random, size) -> Json` | (no shrinking) |
| `qc.Gen(name, make, shrink)` | your own, with `shrink: (Json) -> list[Json]`, simplest first | |

In your own `make`, the `Random` has `int_between(low, high)`,
`unit()` (a float from 0 to 1), `coin()` and `next_u32()`. Write the
lambda with a block body, `(r, size) => { return r.int_between(1, 6) }`,
so its result is taken as `Json`.

Alphabets: `qc.PRINTABLE` (printable ASCII), `qc.LOWERCASE`,
`qc.UNICODE_SAMPLE` (accented letters, Cyrillic, Hebrew, CJK, emoji, tab
and newline), or `qc.alphabet("printable" | "lowercase" | "digits" |
"unicode")`.

Bad arguments (`integers(5, 1)`, an empty alphabet, `one_of([])`) are a
`ValueError` when the generator is made.

## Limitations

- Plumlang has no generic functions, so generated values are `Json` and
  properties read them with `v.int()`, `v.list()`, `v.get("key")`; the
  `for_all_*` functions cover the common typed cases. Tree objects can't
  be generated directly: generate their fields with `record` and build
  the object in the property.
- `integers` and `int_between` take ranges up to 2^62 wide.
- The random numbers come from a 32-bit xorshift generator: good enough
  to find bugs, not for anything that needs real randomness.
- Shrinking is greedy and stops after `max_shrink_tries` candidates, so
  the counterexample is small but not always the smallest possible.
- There is no stateful (model-based) testing and no statistics about the
  generated cases.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
