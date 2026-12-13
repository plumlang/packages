# lru-cache

A bounded least-recently-used (LRU) cache for Plumlang: a map from `str`
keys to `Json` values that holds at most a fixed number of entries, drops
the one used longest ago when a new one doesn't fit, and counts its hits,
misses and evictions. Every lookup, insert and removal takes constant time.

## Install

```sh
plum add lru-cache
```

## Example

```plum
seed lru_cache

plant cache = lru_cache.LruCache(2)
cache.put("ada", "Ada Lovelace")
cache.put("alan", "Alan Turing")
drop(cache.get_str("ada") ?? "?")              # Ada Lovelace
plant gone = cache.put("grace", "Grace Hopper")
drop("evicted {gone ?? "nothing"}")            # evicted alan
drop(cache.keys())                             # ["grace", "ada"]
drop(cache.get("alan") ?? "missing")           # missing
drop(cache)                                    # LruCache(2/2, hits 1, misses 1, evictions 1)

# Memoize: compute only on a miss.
plant squares = lru_cache.LruCache(100)
drop(squares.get_or_put("12", () => {
    return 12 * 12
}))                                            # 144
```

## API

`LruCache(capacity: int)` makes a cache; a capacity below 1 is a
`ValueError`. Values are `Json`, so anything made of plain data fits:
numbers, strings, bools, `none`, lists and `map[str, ...]`.

| Method | What it does |
|---|---|
| `get(key) -> Json?` | the value, made most recent; `none` if missing. Counts a hit or miss |
| `get_str`, `get_int`, `get_float`, `get_bool` `(key) -> T?` | `get` as that type; `none` if missing or another type |
| `peek(key) -> Json?` | the value without making it recent or counting |
| `put(key, value: Json) -> str?` | store as most recent; the evicted key, if one was |
| `get_or_put(key, make: () -> Json) -> Json` | the value, or `make()`'s, stored |
| `contains(key) -> bool` | is it there? (not counted, not made recent) |
| `remove(key) -> bool` | take it out; good if it was there |
| `len() -> int`, `capacity() -> int` | entries held, and the most it holds |
| `resize(capacity: int) -> list[str]` | change the capacity; the keys evicted, oldest first |
| `clear()` | empty it (statistics are kept) |
| `keys() -> list[str]`, `values() -> list[Json]` | most recent first |
| `newest() -> str?`, `oldest() -> str?` | the most recent key, and the next to be evicted |
| `hits()`, `misses()`, `evictions() -> int` | the counts |
| `hit_rate() -> float` | hits / (hits + misses), 0.0 before any lookup |
| `reset_stats()` | set the counts back to 0 |

## Limitations

- Keys are `str` and values `Json`: Plumlang 2.3 has no generic trees.
  Use a key like `"{x},{y}"` for composite keys, and convert values with
  `Json`'s methods (`.int()`, `.str()`, `.list()`...) or the typed getters.
  Tree objects stored as `Json` are kept as data, not as objects.
- A stored `none` (JSON null) reads as `none` from `get`, like a missing
  key; `contains` tells them apart.
- No time-based expiry and no size by weight: the bound is a count of
  entries.
- `keys`, `values` and `resize` take time in proportion to the entries.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
