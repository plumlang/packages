# bloom-filter

Bloom filters for Plumlang: a set of strings in a fixed number of bits
that answers "certainly not here" or "probably here". Size one from the
number of items you expect and the false-positive rate you accept; add
items; ask about them; combine filters; save one as text and load it
again.

## Install

```sh
plum add bloom-filter
```

Seed it as `bloom_filter` (a `-` in a package name is `_` in `seed`).

## Example

```plum
seed bloom_filter

plant seen = bloom_filter.create(10_000, 0.01)   # 10,000 items, 1% false positives
drop(seen)                                       # BloomFilter(bits: 95851, hashes: 7, added: 0)

seen.add("alice@example.com")
seen.add_all(["bob@example.com", "carol@example.com"])
drop(seen.contains("alice@example.com"))         # good
drop(seen.contains("mallory@example.com"))       # bad (about 1 time in 100: good)

plant saved = seen.export()                      # bloom1:95851:7:3:0000...
plant again = bloom_filter.load(saved)
drop(again == seen)                              # good
```

## API

| Name | What it does |
|---|---|
| `create(expected: int, rate: float) -> BloomFilter` | an empty filter for `expected` items at false-positive rate `rate` (0 to 1, exclusive) |
| `with_size(bits: int, hashes: int) -> BloomFilter` | an empty filter with exactly this many bits and hash functions |
| `load(text: str) -> BloomFilter` | a filter from what `export()` gave |
| `optimal_bits(expected: int, rate: float) -> int` | m = -n ln p / (ln 2)^2 |
| `optimal_hashes(bits: int, expected: int) -> int` | k = (m / n) ln 2, rounded |
| `rate_for(bits: int, hashes: int, items: int) -> float` | (1 - e^(-kn/m))^k |
| `MAX_BITS`, `MAX_HASHES` | 2^32 bits, 64 hash functions |

A `BloomFilter` has the fields `bits` and `hashes`, and:

| Method | What it does |
|---|---|
| `add(item: str)`, `add_all(items: list[str])` | add items |
| `contains(item: str) -> bool` | bad: certainly never added; good: probably added |
| `check_and_add(item: str) -> bool` | `contains`, then `add` |
| `added() -> int` | how many times `add` was called |
| `estimate_count() -> int` | about how many distinct items, from the bits set |
| `set_bits() -> int`, `fill_ratio() -> float` | bits set, and their share |
| `false_positive_rate() -> float` | the rate to expect now: fill ratio ^ k |
| `is_empty() -> bool`, `clear()`, `copy() -> BloomFilter` | |
| `union(other) -> BloomFilter` | everything in either; the same as adding all to one filter |
| `intersection(other) -> BloomFilter` | "probably" only where both say so |
| `export() -> str` | `bloom1:BITS:HASHES:ADDED:HEX`, for `load` |

`==` compares shapes and bits. Combining filters of different shapes,
and bad sizes or saved text, throw a `ValueError` that says why.

## How it hashes

Each item's SHA-256 (the standard `hash` module) gives two 32-bit
numbers, h1 and h2 (made odd); the k bit positions are h1 + i·h2 mod m
for i from 0 to k - 1, the double hashing of Kirsch and Mitzenmacher,
which keeps the false-positive rate of k independent hashes. Items are
hashed as their UTF-8 bytes, so the same string sets the same bits on
every platform, and a saved filter loads anywhere.

## Limitations

- Items are strings: turn other values into text first (`str(42)`).
- No removing items (that needs a counting Bloom filter).
- At most 2^32 bits (the hashes are 32 bits). A filter is held as a list
  of 32-bit words, about 8 bytes of memory per 32 bits, so very large
  filters use more memory than their bit count suggests.
- The intersection of two filters can give more false positives than a
  filter of just the shared items would.
- One SHA-256 per `add` or `contains`: fine for thousands of items a
  second, not for millions.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
