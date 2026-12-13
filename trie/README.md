# trie

A prefix tree (trie) of words for Plumlang: insert and remove words, look
them up, list or count the words that start with a prefix, and
autocomplete by weight. Words are split into characters, so any UTF-8
text works.

## Install

```sh
plum add trie
```

## Example

```plum
seed trie

plant t = trie.Trie()
for word in ["car", "card", "care", "careful", "cat", "dog"] {
    t.insert(word)
}
t.insert("care", weight: 5)                     # "care" is popular
drop(t.with_prefix("car"))                      # ["car", "card", "care", "careful"]
drop(t.complete("ca", limit: 3))                # ["care", "car", "card"]
drop(t.count_prefix("ca"), t.contains("ca"))    # 5 bad
drop(t.longest_prefix_of("cardboard") ?? "none") # card

plant routes = trie.Trie()
routes.insert("/api/users", value: "users")
drop(routes.value("/api/users") ?? "?")         # users
```

## API

`Trie()` makes an empty trie; `from_words(words: list[str]) -> Trie` one
holding those words.

| Method | What it does |
|---|---|
| `insert(word, value: str? = none, weight: int = 1) -> bool` | add the word, adding `weight` (at least 1) to its weight and storing `value` if given; good if it is new |
| `contains(word) -> bool` | is it a whole word of the trie? |
| `weight(word) -> int` | its weight, 0 if absent |
| `value(word) -> str?` | the value stored with it |
| `remove(word) -> bool` | take it out (with its weight and value) |
| `len() -> int`, `is_empty() -> bool`, `clear()` | size |
| `has_prefix(prefix) -> bool`, `count_prefix(prefix) -> int` | does any word / how many words start with it |
| `with_prefix(prefix, limit: int = 0) -> list[str]` | those words in character order (0: no limit) |
| `matches(prefix, limit: int = 0) -> list[Match]` | the same, each a `Match` with `word`, `weight` and `value` |
| `complete(prefix, limit: int = 10) -> list[str]` | autocomplete: heaviest first, ties in character order |
| `words() -> list[str]` | every word, in character order |
| `longest_prefix_of(text) -> str?` | the longest word `text` starts with |
| `prefixes_of(text) -> list[str]` | every word `text` starts with, shortest first |
| `common_prefix() -> str` | the prefix all the words share |

`contains`, `weight`, `value`, `insert`, `remove` and `count_prefix` take
time in proportion to the word's length, not to the number of words.

## Limitations

- Characters are compared as code points: no case folding or Unicode
  normalisation (`"Café"` and `"café"` are different words; so are the
  composed and decomposed forms of "é"). Lower-case words first if that
  is wanted.
- Values are `str`: Plumlang 2.3 has no generic trees. Keep richer data in
  a `map[str, ...]` keyed by the word.
- `complete` ranks every match before taking the first `limit`, so on a
  very short prefix of a very large trie it visits the whole subtree.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
